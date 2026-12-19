import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_clock.dart';
import '../../photos/data/image_blob_store.dart';
import '../../posts/data/post_repository.dart';
import '../../posts/domain/post_models.dart';
import '../../posts/domain/post_validator.dart';
import '../../reactions/domain/reaction_models.dart';
import '../../reactions/domain/reaction_validator.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/sync_transport.dart';

class _ActivePeerSession {
  _ActivePeerSession({
    required this.peerId,
    required this.endpointToken,
    required this.sessionId,
    required this.startedAtMs,
  });

  final String peerId;
  final String endpointToken;
  final String sessionId;
  final int startedAtMs;

  int postsSent = 0;
  int postsReceived = 0;
  int reactionsReceived = 0;
  int imageBytesReceived = 0;
  int dropped = 0;
  bool localDoneSent = false;
  bool remoteDoneReceived = false;
  bool closed = false;
  Timer? timeoutTimer;

  // Remote inventory buffered across chunks
  final Map<String, InventoryEntry> remoteInventory = {};
  final Set<String> remoteReactionDiffPosts = {};
  final Set<String> requestedImages = {};
  bool transferFinalReceived = false;
}

/// Symmetric 5-step gossip sync protocol engine (FR-7, FR-12.6, FR-13.6).
///
/// Steps:
/// 1. `HELLO` — protocol version, app version, post count
/// 2. `INVENTORY` — chunked list of `(postId, expiresAt, kind, reactionCount, reactionDigest)`
/// 3. `REQUEST` — missing post/tombstone IDs + posts with differing reaction digests
/// 4. `TRANSFER` — urgent-first batches of full signed posts, tombstones, reaction pairs/records
/// 5. `IMAGE_REQUEST` / `IMAGE_TRANSFER` — full image blobs (only after text & thumbnails)
/// 6. `DONE` — graceful session close
class SyncProtocolEngine {
  SyncProtocolEngine({
    required SyncTransport transport,
    required PostRepository postRepository,
    required PostValidator postValidator,
    required ReactionValidator reactionValidator,
    required AppClock clock,
    ImageBlobStore? imageBlobStore,
    ReceivePhotosMode Function()? receivePhotosModeProvider,
    void Function(PostRecord post)? onNewPostStored,
    void Function(ReactionRecord reaction)? onNewReactionStored,
    void Function(int peerCount)? onActivePeersChanged,
    void Function()? onSessionCompleted,
    Duration inactivityTimeout = AppConstants.syncInactivityTimeout,
    bool autoDisconnectOnDone = true,
  })  : _transport = transport,
        _posts = postRepository,
        _postValidator = postValidator,
        _reactionValidator = reactionValidator,
        _clock = clock,
        _imageBlobStore = imageBlobStore,
        _receivePhotosMode =
            receivePhotosModeProvider ?? (() => ReceivePhotosMode.full),
        _onNewPostStored = onNewPostStored,
        _onNewReactionStored = onNewReactionStored,
        _onActivePeersChanged = onActivePeersChanged,
        _onSessionCompleted = onSessionCompleted,
        _inactivityTimeout = inactivityTimeout,
        _autoDisconnectOnDone = autoDisconnectOnDone;

  final SyncTransport _transport;
  final PostRepository _posts;
  final PostValidator _postValidator;
  final ReactionValidator _reactionValidator;
  final AppClock _clock;
  final ImageBlobStore? _imageBlobStore;
  final ReceivePhotosMode Function() _receivePhotosMode;
  final void Function(PostRecord post)? _onNewPostStored;
  final void Function(ReactionRecord reaction)? _onNewReactionStored;
  final void Function(int peerCount)? _onActivePeersChanged;
  final void Function()? _onSessionCompleted;
  final Duration _inactivityTimeout;
  final bool _autoDisconnectOnDone;

  final Map<String, _ActivePeerSession> _sessions = {};
  final Map<String, int> _lastSyncedAtByPeer = {};
  StreamSubscription<TransportEvent>? _sub;
  final _uuid = const Uuid();

  final _statusController = StreamController<PeerSyncStatus>.broadcast();
  PeerSyncStatus _status = const PeerSyncStatus(state: PeerSyncState.idle);

  Stream<PeerSyncStatus> get statusStream => _statusController.stream;
  PeerSyncStatus get currentStatus => _status;

  int get activeSessionCount => _sessions.length;
  bool get isRunning => _sub != null;

  String _generateSessionToken() {
    final rand = Random.secure();
    final bytes = List<int>.generate(6, (_) => rand.nextInt(256));
    return 'pio-${bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}';
  }

  void _updateStatus(PeerSyncStatus next) {
    _status = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  Future<void> start() async {
    if (!_transport.isSupported) {
      _updateStatus(
        _status.copyWith(state: PeerSyncState.disabledPlatform),
      );
      return;
    }
    if (_sub != null) return;
    _sub = _transport.events.listen(_handleTransportEvent);
    _updateStatus(_status.copyWith(state: PeerSyncState.searching));
    await _transport.start(sessionToken: _generateSessionToken());
  }

  Future<void> stop() async {
    for (final s in _sessions.values.toList()) {
      s.timeoutTimer?.cancel();
      s.closed = true;
    }
    _sessions.clear();
    await _sub?.cancel();
    _sub = null;
    await _transport.stop();
    _updateStatus(_status.copyWith(state: PeerSyncState.idle, connectedPeers: 0));
    _onActivePeersChanged?.call(0);
  }

  Future<void> dispose() async {
    await stop();
    await _statusController.close();
  }

  /// Whether [peerId] is still inside the 5-minute reconnect cooldown (FR-6.5).
  bool isPeerOnCooldown(String peerId) {
    final last = _lastSyncedAtByPeer[peerId];
    if (last == null) return false;
    return _clock.nowUtcMs() - last <
        AppConstants.peerReconnectCooldown.inMilliseconds;
  }

  void _resetInactivityTimer(_ActivePeerSession s) {
    s.timeoutTimer?.cancel();
    s.timeoutTimer = Timer(_inactivityTimeout, () {
      _closeSession(s, outcome: 'timeout');
    });
  }

  Future<void> _sendJson(String peerId, Map<String, dynamic> msg) async {
    final encoded = utf8.encode(jsonEncode(msg));
    await _transport.sendBytes(peerId, Uint8List.fromList(encoded));
  }

  Future<void> _handleTransportEvent(TransportEvent event) async {
    switch (event) {
      case PeerConnected(:final peerId, :final endpointToken):
        await _onPeerConnected(peerId, endpointToken);
      case PeerDisconnected(:final peerId):
        final s = _sessions[peerId];
        if (s != null) {
          await _closeSession(s, outcome: s.remoteDoneReceived ? 'completed' : 'disconnected');
        }
      case BytesReceived(:final peerId, :final bytes):
        final s = _sessions[peerId];
        if (s != null && !s.closed) {
          _resetInactivityTimer(s);
          await _handleMessage(s, bytes);
        }
      case ImageBlobReceived(:final peerId, :final imageHashHex, :final bytes):
        final s = _sessions[peerId];
        if (s != null && !s.closed) {
          _resetInactivityTimer(s);
          await _handleImageBlob(s, imageHashHex, bytes);
        }
      case TransportError(:final message):
        _updateStatus(_status.copyWith(message: message));
    }
  }

  Future<void> _onPeerConnected(String peerId, String endpointToken) async {
    if (_sessions.containsKey(peerId)) return;
    if (_sessions.length >= AppConstants.maxSimultaneousConnections) {
      await _transport.disconnect(peerId);
      return;
    }

    final session = _ActivePeerSession(
      peerId: peerId,
      endpointToken: endpointToken,
      sessionId: _uuid.v4(),
      startedAtMs: _clock.nowUtcMs(),
    );
    _sessions[peerId] = session;
    _resetInactivityTimer(session);
    _onActivePeersChanged?.call(_sessions.length);

    _updateStatus(
      _status.copyWith(
        state: PeerSyncState.syncing,
        connectedPeers: _sessions.length,
        peersMetTotal: _status.peersMetTotal + 1,
      ),
    );

    // Step 1: Send HELLO
    final inventory = await _posts.buildInventory();
    await _sendJson(peerId, {
      't': 'HELLO',
      'v': AppConstants.protocolVersion,
      'app': AppConstants.appVersion,
      'count': inventory.length,
    });
  }

  Future<void> _handleMessage(_ActivePeerSession s, Uint8List bytes) async {
    Map<String, dynamic> msg;
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic>) return;
      msg = decoded;
    } catch (_) {
      s.dropped++;
      return;
    }

    final version = msg['v'];
    if (version is! int || version != AppConstants.protocolVersion) {
      // Unsupported newer/different protocol version: graceful close (FR-7.4).
      await _closeSession(s, outcome: 'unsupported_version');
      return;
    }

    final type = msg['t'];
    switch (type) {
      case 'HELLO':
        await _sendInventory(s);
      case 'INVENTORY':
        await _handleInventory(s, msg);
      case 'REQUEST':
        await _handleRequest(s, msg);
      case 'TRANSFER':
        await _handleTransfer(s, msg);
      case 'RX_PAIRS':
        await _handleRxPairs(s, msg);
      case 'RX_REQUEST':
        await _handleRxRequest(s, msg);
      case 'RX_TRANSFER':
        await _handleRxTransfer(s, msg);
      case 'IMAGE_REQUEST':
        await _handleImageRequest(s, msg);
      case 'DONE':
        s.remoteDoneReceived = true;
        if (s.localDoneSent) {
          await _closeSession(s, outcome: 'completed');
        }
      default:
        // Unknown message tag: ignore safely.
        break;
    }
  }

  // --- Step 2: INVENTORY ---

  Future<void> _sendInventory(_ActivePeerSession s) async {
    final inventory = await _posts.buildInventory();
    if (inventory.isEmpty) {
      await _sendJson(s.peerId, {
        't': 'INVENTORY',
        'v': AppConstants.protocolVersion,
        'entries': const [],
        'final': true,
      });
      return;
    }

    for (var i = 0; i < inventory.length; i += AppConstants.inventoryBatchSize) {
      final end = min(i + AppConstants.inventoryBatchSize, inventory.length);
      final chunk = inventory.sublist(i, end);
      await _sendJson(s.peerId, {
        't': 'INVENTORY',
        'v': AppConstants.protocolVersion,
        'entries': chunk.map((e) => e.toJson()).toList(),
        'final': end >= inventory.length,
      });
    }
  }

  Future<void> _handleInventory(_ActivePeerSession s, Map<String, dynamic> msg) async {
    final rawEntries = msg['entries'];
    if (rawEntries is List) {
      for (final item in rawEntries) {
        if (item is Map<String, dynamic>) {
          try {
            final entry = InventoryEntry.fromJson(item);
            s.remoteInventory[entry.id] = entry;
          } catch (_) {
            s.dropped++;
          }
        }
      }
    }

    final isFinal = msg['final'] == true;
    if (!isFinal) return;

    // Step 3: Compute missing posts, tombstones, and reaction digest diffs.
    final localInventory = await _posts.buildInventory();
    final localById = {for (final e in localInventory) e.id: e};

    final missingPostIds = <String>[];
    final missingTombstoneIds = <String>[];
    final rxDiffPostIds = <String>[];

    for (final remote in s.remoteInventory.values) {
      final local = localById[remote.id];
      if (remote.kind == 'tombstone') {
        if (local == null || local.kind != 'tombstone') {
          missingTombstoneIds.add(remote.id);
        }
      } else {
        if (local == null) {
          missingPostIds.add(remote.id);
        } else if (local.kind == 'post' &&
            local.reactionDigest != remote.reactionDigest) {
          rxDiffPostIds.add(remote.id);
        }
      }
    }

    s.remoteReactionDiffPosts.addAll(rxDiffPostIds);

    await _sendJson(s.peerId, {
      't': 'REQUEST',
      'v': AppConstants.protocolVersion,
      'posts': missingPostIds,
      'tombstones': missingTombstoneIds,
      'rxPosts': rxDiffPostIds,
    });
  }

  // --- Step 4: REQUEST -> TRANSFER ---

  Future<void> _handleRequest(_ActivePeerSession s, Map<String, dynamic> msg) async {
    final postIds = ((msg['posts'] as List?) ?? const []).whereType<String>().toList();
    final tombIds =
        ((msg['tombstones'] as List?) ?? const []).whereType<String>().toList();
    final rxPostIds =
        ((msg['rxPosts'] as List?) ?? const []).whereType<String>().toList();

    final posts = await _posts.getPostsForTransfer(postIds);
    final tombstones = await _posts.getTombstonesForTransfer(tombIds);

    // Send tombstones first so deleted posts aren't re-shown.
    if (tombstones.isNotEmpty) {
      await _sendJson(s.peerId, {
        't': 'TRANSFER',
        'v': AppConstants.protocolVersion,
        'posts': const [],
        'tombstones': tombstones.map((t) => t.toWireJson()).toList(),
        'final': posts.isEmpty,
      });
    }

    // Send reaction pairs for posts with differing digests BEFORE final TRANSFER (FR-13.6).
    for (final postId in rxPostIds) {
      final reactions = await _posts.getReactionsForPost(postId);
      final pairs = reactions
          .map((r) => {'r': r.reactorKeyBase64, 'c': r.createdAt})
          .toList();
      await _sendJson(s.peerId, {
        't': 'RX_PAIRS',
        'v': AppConstants.protocolVersion,
        'post': postId,
        'pairs': pairs,
      });
    }

    // Send posts urgent first, newest first, in batches (FR-7 step 4).
    if (posts.isEmpty) {
      if (tombstones.isEmpty) {
        await _sendJson(s.peerId, {
          't': 'TRANSFER',
          'v': AppConstants.protocolVersion,
          'posts': const [],
          'tombstones': const [],
          'final': true,
        });
      }
    } else {
      for (var i = 0; i < posts.length; i += AppConstants.transferBatchSize) {
        final end = min(i + AppConstants.transferBatchSize, posts.length);
        final batch = posts.sublist(i, end);
        await _sendJson(s.peerId, {
          't': 'TRANSFER',
          'v': AppConstants.protocolVersion,
          'posts': batch.map((p) => p.toWireJson()).toList(),
          'tombstones': const [],
          'final': end >= posts.length,
        });
        s.postsSent += batch.length;
      }
    }
  }

  Future<void> _handleTransfer(_ActivePeerSession s, Map<String, dynamic> msg) async {
    // Process tombstones first.
    final rawTombs = (msg['tombstones'] as List?) ?? const [];
    for (final raw in rawTombs) {
      if (raw is! Map<String, dynamic>) {
        s.dropped++;
        continue;
      }
      try {
        final tomb = TombstoneRecord.fromWireJson(raw);
        final original = await _posts.getPostById(tomb.postId);
        final ok = await _postValidator.validateTombstone(
          tombstone: tomb,
          originalPost: original,
        );
        if (!ok) {
          s.dropped++;
          continue;
        }
        await _posts.applyTombstone(tomb);
      } catch (_) {
        s.dropped++;
      }
    }

    // Process posts in their own transactions (NFR-9).
    final rawPosts = (msg['posts'] as List?) ?? const [];
    for (final raw in rawPosts) {
      if (s.postsReceived >= AppConstants.maxPostsPerSyncSession) {
        s.dropped++;
        continue;
      }
      if (raw is! Map<String, dynamic>) {
        s.dropped++;
        continue;
      }
      try {
        final rawLen = utf8.encode(jsonEncode(raw)).length;
        final post = PostRecord.fromWireJson(raw, receivedAt: _clock.nowUtcMs());

        final isDup = await _posts.hasPostOrTombstone(post.id);
        final isBlocked = await _posts.isAuthorBlocked(post.authorKeyBase64);
        final activeCount =
            await _posts.countActivePostsByAuthor(post.authorKeyBase64);
        final alertCount =
            await _posts.countAlertsByAuthorLast24h(post.authorKeyBase64);

        final result = await _postValidator.validateIncoming(
          post: post,
          rawByteLength: rawLen,
          isDuplicateOrTombstoned: isDup,
          isAuthorBlocked: isBlocked,
          authorActivePostCount: activeCount,
          authorRecentAlertCount24h: alertCount,
        );

        if (!result.isValid) {
          s.dropped++;
          continue;
        }

        final inserted = await _posts.insertPost(post);
        if (inserted) {
          s.postsReceived++;
          _onNewPostStored?.call(post);
        }
      } catch (_) {
        s.dropped++;
      }
    }

    // Step 5: Once final text+thumbnail TRANSFER arrives, request missing full images (FR-12.6, FR-12.7).
    if (msg['final'] == true) {
      s.transferFinalReceived = true;
      final mode = _receivePhotosMode();
      if (mode == ReceivePhotosMode.full && _imageBlobStore != null) {
        final missingHashes = await _posts.getMissingImageHashes();
        if (missingHashes.isNotEmpty) {
          s.requestedImages.addAll(missingHashes);
          await _sendJson(s.peerId, {
            't': 'IMAGE_REQUEST',
            'v': AppConstants.protocolVersion,
            'hashes': missingHashes,
          });
          return;
        }
      }
      if (s.remoteReactionDiffPosts.isEmpty) {
        await _sendDone(s);
      }
    }
  }

  // --- Reaction Digest Diff Sync (FR-13.6) ---

  Future<void> _handleRxPairs(_ActivePeerSession s, Map<String, dynamic> msg) async {
    final postId = msg['post'];
    final pairs = msg['pairs'];
    if (postId is! String || pairs is! List) return;

    final localReactions = await _posts.getReactionsForPost(postId);
    final localMap = {
      for (final r in localReactions) r.reactorKeyBase64: r.createdAt,
    };

    final neededReactors = <String>[];
    for (final p in pairs) {
      if (p is! Map<String, dynamic>) continue;
      final reactor = p['r'];
      final created = p['c'];
      if (reactor is! String || created is! int) continue;
      final localTs = localMap[reactor];
      if (localTs == null || created >= localTs) {
        neededReactors.add(reactor);
      }
    }

    if (neededReactors.isNotEmpty) {
      await _sendJson(s.peerId, {
        't': 'RX_REQUEST',
        'v': AppConstants.protocolVersion,
        'post': postId,
        'reactors': neededReactors,
      });
    } else {
      s.remoteReactionDiffPosts.remove(postId);
      if (s.transferFinalReceived &&
          s.remoteReactionDiffPosts.isEmpty &&
          s.requestedImages.isEmpty) {
        await _sendDone(s);
      }
    }
  }

  Future<void> _handleRxRequest(_ActivePeerSession s, Map<String, dynamic> msg) async {
    final postId = msg['post'];
    final reactors = (msg['reactors'] as List?)?.whereType<String>().toSet();
    if (postId is! String || reactors == null || reactors.isEmpty) return;

    final all = await _posts.getReactionsForPost(postId);
    final matching = all
        .where((r) => reactors.contains(r.reactorKeyBase64))
        .map((r) => r.toWireJson())
        .toList();

    if (matching.isNotEmpty) {
      await _sendJson(s.peerId, {
        't': 'RX_TRANSFER',
        'v': AppConstants.protocolVersion,
        'reactions': matching,
      });
    }
  }

  Future<void> _handleRxTransfer(_ActivePeerSession s, Map<String, dynamic> msg) async {
    final rawList = (msg['reactions'] as List?) ?? const [];
    for (final raw in rawList) {
      if (s.reactionsReceived >= AppConstants.maxReactionsPerSyncSession) {
        s.dropped++;
        continue;
      }
      if (raw is! Map<String, dynamic>) {
        s.dropped++;
        continue;
      }
      try {
        final rawLen = utf8.encode(jsonEncode(raw)).length;
        final rx = ReactionRecord.fromWireJson(raw);
        final target = await _posts.getPostById(rx.postId);
        final isBlocked = await _posts.isAuthorBlocked(rx.reactorKeyBase64);
        final existing =
            await _posts.getReaction(rx.postId, rx.reactorKeyBase64);
        final currentCount = (await _posts.getReactionsForPost(rx.postId)).length;

        final ok = await _reactionValidator.validateIncoming(
          reaction: rx,
          rawByteLength: rawLen,
          targetPost: target,
          isReactorBlocked: isBlocked,
          currentReactionCountForPost: currentCount,
          existingFromSameReactor: existing,
        );
        if (!ok) {
          s.dropped++;
          continue;
        }
        final stored = await _posts.upsertReaction(rx);
        if (stored) {
          s.reactionsReceived++;
          _onNewReactionStored?.call(rx);
        }
        s.remoteReactionDiffPosts.remove(rx.postId);
      } catch (_) {
        s.dropped++;
      }
    }
    if (s.transferFinalReceived &&
        s.remoteReactionDiffPosts.isEmpty &&
        s.requestedImages.isEmpty) {
      await _sendDone(s);
    }
  }

  // --- Step 5: IMAGE_REQUEST / IMAGE_TRANSFER (FR-12.6, FR-12.9) ---

  Future<void> _handleImageRequest(_ActivePeerSession s, Map<String, dynamic> msg) async {
    final hashes =
        ((msg['hashes'] as List?) ?? const []).whereType<String>().toList();
    if (_imageBlobStore == null) {
      await _sendDone(s);
      return;
    }

    for (final hashHex in hashes) {
      final bytes = await _imageBlobStore.readBlob(hashHex);
      if (bytes != null) {
        await _transport.sendImageBlob(s.peerId, hashHex, bytes);
      }
    }
    await _sendDone(s);
  }

  Future<void> _handleImageBlob(
    _ActivePeerSession s,
    String imageHashHex,
    Uint8List bytes,
  ) async {
    if (_imageBlobStore == null) return;
    if (_receivePhotosMode() != ReceivePhotosMode.full) return;
    if (s.imageBytesReceived + bytes.length >
        AppConstants.maxImageBytesPerSession) {
      s.dropped++;
      return;
    }
    final storedPath = await _imageBlobStore.storeVerifiedBlob(
      expectedHashHex: imageHashHex,
      bytes: bytes,
    );
    if (storedPath == null) {
      // SHA-256 mismatch: discard (FR-12.5)
      s.dropped++;
    } else {
      s.imageBytesReceived += bytes.length;
    }
    s.requestedImages.remove(imageHashHex);
    if (s.requestedImages.isEmpty && !s.localDoneSent) {
      await _sendDone(s);
    }
  }

  Future<void> _sendDone(_ActivePeerSession s) async {
    if (s.localDoneSent || s.closed) return;
    s.localDoneSent = true;
    await _sendJson(s.peerId, {
      't': 'DONE',
      'v': AppConstants.protocolVersion,
    });
    if (s.remoteDoneReceived) {
      await _closeSession(s, outcome: 'completed');
    }
  }

  Future<void> _closeSession(_ActivePeerSession s, {required String outcome}) async {
    if (s.closed) return;
    s.closed = true;
    s.timeoutTimer?.cancel();
    _sessions.remove(s.peerId);
    _lastSyncedAtByPeer[s.peerId] = _clock.nowUtcMs();

    await _posts.logSyncSession(
      sessionId: s.sessionId,
      startedAt: s.startedAtMs,
      peerToken: s.endpointToken,
      postsSent: s.postsSent,
      postsReceived: s.postsReceived,
      dropped: s.dropped,
      outcome: outcome,
    );

    if (_autoDisconnectOnDone) {
      try {
        await _transport.disconnect(s.peerId);
      } catch (_) {}
    }

    _updateStatus(
      _status.copyWith(
        state: _sessions.isEmpty ? PeerSyncState.searching : PeerSyncState.syncing,
        connectedPeers: _sessions.length,
        postsSentTotal: _status.postsSentTotal + s.postsSent,
        postsReceivedTotal: _status.postsReceivedTotal + s.postsReceived,
        droppedTotal: _status.droppedTotal + s.dropped,
        lastSyncAtMs: _clock.nowUtcMs(),
      ),
    );
    _onActivePeersChanged?.call(_sessions.length);

    // Trigger post-sync expiry cleanup (FR-5.3).
    await _posts.runCleanup();
    _onSessionCompleted?.call();
  }
}
