import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_clock.dart';
import '../../../core/utils/canonical_encoder.dart';
import '../../identity/domain/crypto_service.dart';
import '../../reactions/domain/reaction_models.dart';
import '../domain/post_models.dart';
import 'app_database.dart';

/// Inventory entry exchanged during sync step 2 (FR-7, FR-13.6).
class InventoryEntry {
  const InventoryEntry({
    required this.id,
    required this.expiresAt,
    required this.kind,
    this.reactionCount = 0,
    this.reactionDigest = '',
  });

  final String id;
  final int expiresAt;

  /// `'post'` or `'tombstone'`.
  final String kind;
  final int reactionCount;
  final String reactionDigest;

  Map<String, dynamic> toJson() => {
        'id': id,
        'exp': expiresAt,
        'k': kind,
        if (kind == 'post') 'rc': reactionCount,
        if (kind == 'post') 'rd': reactionDigest,
      };

  static InventoryEntry fromJson(Map<String, dynamic> json) => InventoryEntry(
        id: json['id'] as String,
        expiresAt: json['exp'] as int,
        kind: json['k'] as String,
        reactionCount: (json['rc'] as int?) ?? 0,
        reactionDigest: (json['rd'] as String?) ?? '',
      );
}

/// Repository backed by drift SQLite (SRS §5.1, NFR-9).
///
/// The UI reads exclusively from reactive streams returned here.
class PostRepository {
  PostRepository({
    required AppDatabase db,
    required AppClock clock,
    required CryptoService crypto,
  })  : _db = db,
        _clock = clock,
        _crypto = crypto;

  final AppDatabase _db;
  final AppClock _clock;
  final CryptoService _crypto;

  // --- Mapping helpers ---

  PostRecord _rowToPost(Post row) {
    PostImageMeta? image;
    if (row.imageHash != null && row.imageThumb != null) {
      image = PostImageMeta(
        hash: row.imageHash!,
        width: row.imageW ?? 0,
        height: row.imageH ?? 0,
        mime: row.imageMime ?? 'image/jpeg',
        thumbBytes: row.imageThumb!,
      );
    }
    return PostRecord(
      id: row.id,
      protocolVersion: row.protocolVersion,
      authorKey: base64Decode(row.authorKey),
      authorName: row.authorName,
      category: PostCategory.fromCode(row.category) ?? PostCategory.notice,
      title: row.title,
      body: row.body,
      urgent: row.urgent,
      createdAt: row.createdAt,
      expiresAt: row.expiresAt,
      signature: row.signature,
      receivedAt: row.receivedAt,
      source: PostSource.fromCode(row.source),
      hidden: row.hidden,
      deleted: row.deleted,
      image: image,
    );
  }

  TombstoneRecord _rowToTombstone(Tombstone row) => TombstoneRecord(
        postId: row.postId,
        protocolVersion: row.protocolVersion,
        authorKey: base64Decode(row.authorKey),
        deletedAt: row.deletedAt,
        expiresAt: row.expiresAt,
        signature: row.signature,
      );

  ReactionRecord _rowToReaction(Reaction row) => ReactionRecord(
        postId: row.postId,
        protocolVersion: row.protocolVersion,
        reactorKey: base64Decode(row.reactorKey),
        type: ReactionType.fromWireName(row.type) ?? ReactionType.none,
        createdAt: row.createdAt,
        signature: row.signature,
      );

  AuthorRecord _rowToAuthor(Author row) => AuthorRecord(
        authorKey: base64Decode(row.authorKey),
        lastKnownName: row.lastKnownName,
        blocked: row.blocked,
        trusted: row.trusted,
        hiddenPostCount: row.hiddenPostCount,
      );

  // --- Reactive Feed Stream (FR-3.1 to FR-3.6, FR-13.4, FR-15.6) ---

  /// Emits enriched, non-expired, non-blocked, non-hidden, non-deleted feed items.
  Stream<List<FeedPostItem>> watchFeed({
    required String ownAuthorKeyBase64,
    PostCategory? categoryFilter,
  }) {
    // Re-evaluate whenever posts, authors, reactions, or images change.
    final controller = StreamController<List<FeedPostItem>>();
    final subs = <StreamSubscription<dynamic>>[];

    Future<void> emit() async {
      if (controller.isClosed) return;
      final items = await getFeedItems(
        ownAuthorKeyBase64: ownAuthorKeyBase64,
        categoryFilter: categoryFilter,
      );
      if (!controller.isClosed) controller.add(items);
    }

    subs.add(_db.select(_db.posts).watch().listen((_) => emit()));
    subs.add(_db.select(_db.authors).watch().listen((_) => emit()));
    subs.add(_db.select(_db.reactions).watch().listen((_) => emit()));
    subs.add(_db.select(_db.images).watch().listen((_) => emit()));

    controller.onCancel = () async {
      for (final s in subs) {
        await s.cancel();
      }
    };
    return controller.stream;
  }

  /// Fetches current feed items sorted: pinned urgent first (newest first), then recent (newest first).
  Future<List<FeedPostItem>> getFeedItems({
    required String ownAuthorKeyBase64,
    PostCategory? categoryFilter,
  }) async {
    final nowMs = _clock.nowUtcMs();
    final minExpiry = nowMs - AppConstants.expiryGracePeriod.inMilliseconds;

    final postRows = await (_db.select(_db.posts)
          ..where((t) =>
              t.deleted.equals(false) &
              t.hidden.equals(false) &
              t.expiresAt.isBiggerThanValue(minExpiry)))
        .get();

    final authorRows = await _db.select(_db.authors).get();
    final authorsByKey = {for (final a in authorRows) a.authorKey: a};

    // Detect display name collisions across distinct author keys (FR-15.6).
    final keysByNormalizedName = <String, Set<String>>{};
    for (final p in postRows) {
      final norm = p.authorName.trim().toLowerCase();
      keysByNormalizedName.putIfAbsent(norm, () => {}).add(p.authorKey);
    }
    for (final a in authorRows) {
      final norm = a.lastKnownName.trim().toLowerCase();
      keysByNormalizedName.putIfAbsent(norm, () => {}).add(a.authorKey);
    }

    final reactionRows = await _db.select(_db.reactions).get();
    final reactionsByPost = <String, List<Reaction>>{};
    for (final r in reactionRows) {
      reactionsByPost.putIfAbsent(r.postId, () => []).add(r);
    }

    final imageRows = await _db.select(_db.images).get();
    final imagesByHex = {
      for (final img in imageRows)
        if (img.state == 'stored') img.hashHex: img.path,
    };

    final items = <FeedPostItem>[];
    for (final row in postRows) {
      final author = authorsByKey[row.authorKey];
      if (author != null && author.blocked) continue;
      final post = _rowToPost(row);
      if (categoryFilter != null && post.category != categoryFilter) continue;

      final postReactions = reactionsByPost[post.id] ?? const [];
      final counts = <String, int>{};
      String? myReaction;
      var isResolved = false;

      for (final r in postReactions) {
        if (r.type == ReactionType.none.wireName) continue;
        if (r.type == ReactionType.resolved.wireName &&
            r.reactorKey == row.authorKey) {
          isResolved = true;
          continue;
        }
        counts[r.type] = (counts[r.type] ?? 0) + 1;
        if (r.reactorKey == ownAuthorKeyBase64) {
          myReaction = r.type;
        }
      }

      final fp = await _crypto.computeFingerprint(post.authorKey);
      final normName = post.authorName.trim().toLowerCase();
      final hasCollision = (keysByNormalizedName[normName]?.length ?? 0) > 1;
      final fullImagePath =
          post.image != null ? imagesByHex[post.image!.hashHex] : null;

      items.add(
        FeedPostItem(
          post: post,
          fingerprint: fp,
          isOwnPost: row.authorKey == ownAuthorKeyBase64,
          isTrustedAuthor: author?.trusted ?? false,
          hasNameCollision: hasCollision,
          isResolved: isResolved,
          reactionCounts: counts,
          myReaction: myReaction,
          fullImagePath: fullImagePath,
        ),
      );
    }

    // Sort: pinned urgent first (newest first), then non-pinned (newest first) (FR-3.2, FR-3.3).
    items.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.post.createdAt.compareTo(a.post.createdAt);
    });

    return items;
  }

  /// Watches a single post enriched for the detail screen.
  Future<FeedPostItem?> getFeedItemById(
    String postId, {
    required String ownAuthorKeyBase64,
  }) async {
    final all = await getFeedItems(ownAuthorKeyBase64: ownAuthorKeyBase64);
    for (final item in all) {
      if (item.post.id == postId) return item;
    }
    return null;
  }

  // --- Post CRUD & Idempotent Insert (NFR-9, FR-7.2) ---

  Future<bool> hasPostOrTombstone(String postId) async {
    final p = await (_db.select(_db.posts)..where((t) => t.id.equals(postId)))
        .getSingleOrNull();
    if (p != null) return true;
    final tomb = await (_db.select(_db.tombstones)
          ..where((t) => t.postId.equals(postId)))
        .getSingleOrNull();
    return tomb != null;
  }

  Future<PostRecord?> getPostById(String postId) async {
    final row = await (_db.select(_db.posts)..where((t) => t.id.equals(postId)))
        .getSingleOrNull();
    return row == null ? null : _rowToPost(row);
  }

  /// Inserts a verified post in its own transaction (NFR-9). Returns `true` if inserted, `false` if duplicate.
  Future<bool> insertPost(PostRecord post) async {
    return _db.transaction(() async {
      final exists = await hasPostOrTombstone(post.id);
      if (exists) return false;

      await _db.into(_db.posts).insert(
            PostsCompanion.insert(
              id: post.id,
              protocolVersion: Value(post.protocolVersion),
              authorKey: post.authorKeyBase64,
              authorName: post.authorName,
              category: post.category.code,
              title: Value(post.title),
              body: post.body,
              urgent: Value(post.urgent),
              createdAt: post.createdAt,
              expiresAt: post.expiresAt,
              signature: post.signature,
              receivedAt: post.receivedAt,
              source: post.source.code,
              hidden: Value(post.hidden),
              deleted: Value(post.deleted),
              imageHash: Value(post.image?.hash),
              imageThumb: Value(post.image?.thumbBytes),
              imageW: Value(post.image?.width),
              imageH: Value(post.image?.height),
              imageMime: Value(post.image?.mime),
            ),
            mode: InsertMode.insertOrIgnore,
          );

      // Update author's last known name without clobbering blocked/trusted flags.
      final existingAuthor = await (_db.select(_db.authors)
            ..where((t) => t.authorKey.equals(post.authorKeyBase64)))
          .getSingleOrNull();
      if (existingAuthor == null) {
        await _db.into(_db.authors).insert(
              AuthorsCompanion.insert(
                authorKey: post.authorKeyBase64,
                lastKnownName: post.authorName,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      } else if (existingAuthor.lastKnownName != post.authorName) {
        await (_db.update(_db.authors)
              ..where((t) => t.authorKey.equals(post.authorKeyBase64)))
            .write(AuthorsCompanion(lastKnownName: Value(post.authorName)));
      }

      // Track missing full image blob if post carries photo metadata (FR-12.6).
      if (post.image != null) {
        await _db.into(_db.images).insert(
              ImagesCompanion.insert(
                hashHex: post.image!.hashHex,
                path: '',
                size: 0,
                lastUsedAt: _clock.nowUtcMs(),
                state: 'missing',
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }

      return true;
    });
  }

  /// Marks a post deleted locally and stores its signed tombstone (FR-4.1).
  Future<void> applyTombstone(TombstoneRecord tombstone) async {
    await _db.transaction(() async {
      await _db.into(_db.tombstones).insert(
            TombstonesCompanion.insert(
              postId: tombstone.postId,
              protocolVersion: Value(tombstone.protocolVersion),
              authorKey: base64Encode(tombstone.authorKey),
              deletedAt: tombstone.deletedAt,
              expiresAt: tombstone.expiresAt,
              signature: tombstone.signature,
            ),
            mode: InsertMode.insertOrIgnore,
          );
      await (_db.update(_db.posts)..where((t) => t.id.equals(tombstone.postId)))
          .write(const PostsCompanion(deleted: Value(true)));
      // Delete associated reactions on tombstoned post.
      await (_db.delete(_db.reactions)
            ..where((t) => t.postId.equals(tombstone.postId)))
          .go();
    });
  }

  /// Locally hides a post (does not propagate) and increments hidden count for block suggestion (FR-4.4, FR-15.5).
  /// Returns the updated hidden count for that author key.
  Future<int> hidePostLocally(String postId) async {
    return _db.transaction(() async {
      final row = await (_db.select(_db.posts)
            ..where((t) => t.id.equals(postId)))
          .getSingleOrNull();
      if (row == null) return 0;

      await (_db.update(_db.posts)..where((t) => t.id.equals(postId)))
          .write(const PostsCompanion(hidden: Value(true)));

      final author = await (_db.select(_db.authors)
            ..where((t) => t.authorKey.equals(row.authorKey)))
          .getSingleOrNull();
      final nextCount = (author?.hiddenPostCount ?? 0) + 1;
      if (author == null) {
        await _db.into(_db.authors).insert(
              AuthorsCompanion.insert(
                authorKey: row.authorKey,
                lastKnownName: row.authorName,
                hiddenPostCount: Value(nextCount),
              ),
            );
      } else {
        await (_db.update(_db.authors)
              ..where((t) => t.authorKey.equals(row.authorKey)))
            .write(AuthorsCompanion(hiddenPostCount: Value(nextCount)));
      }
      return nextCount;
    });
  }

  // --- Authors: Block / Trust (FR-9, FR-15) ---

  Stream<List<AuthorRecord>> watchAuthors() =>
      _db.select(_db.authors).watch().map((rows) => rows.map(_rowToAuthor).toList());

  Future<bool> isAuthorBlocked(String authorKeyBase64) async {
    final row = await (_db.select(_db.authors)
          ..where((t) => t.authorKey.equals(authorKeyBase64)))
        .getSingleOrNull();
    return row?.blocked ?? false;
  }

  Future<bool> isAuthorTrusted(String authorKeyBase64) async {
    final row = await (_db.select(_db.authors)
          ..where((t) => t.authorKey.equals(authorKeyBase64)))
        .getSingleOrNull();
    return row?.trusted ?? false;
  }

  Future<void> setAuthorBlocked({
    required String authorKeyBase64,
    required String name,
    required bool blocked,
  }) async {
    await _db.transaction(() async {
      final existing = await (_db.select(_db.authors)
            ..where((t) => t.authorKey.equals(authorKeyBase64)))
          .getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.authors).insert(
              AuthorsCompanion.insert(
                authorKey: authorKeyBase64,
                lastKnownName: name,
                blocked: Value(blocked),
              ),
            );
      } else {
        await (_db.update(_db.authors)
              ..where((t) => t.authorKey.equals(authorKeyBase64)))
            .write(
          AuthorsCompanion(
            blocked: Value(blocked),
            trusted: blocked ? const Value(false) : Value(existing.trusted),
          ),
        );
      }
    });
  }

  Future<void> setAuthorTrusted({
    required String authorKeyBase64,
    required String name,
    required bool trusted,
  }) async {
    await _db.transaction(() async {
      final existing = await (_db.select(_db.authors)
            ..where((t) => t.authorKey.equals(authorKeyBase64)))
          .getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.authors).insert(
              AuthorsCompanion.insert(
                authorKey: authorKeyBase64,
                lastKnownName: name,
                trusted: Value(trusted),
              ),
            );
      } else {
        await (_db.update(_db.authors)
              ..where((t) => t.authorKey.equals(authorKeyBase64)))
            .write(
          AuthorsCompanion(
            lastKnownName: Value(name),
            trusted: Value(trusted),
            blocked: trusted ? const Value(false) : Value(existing.blocked),
          ),
        );
      }
    });
  }

  // --- Rate limits & counts (FR-2.7, FR-9.4, FR-15.2, FR-13.8) ---

  Future<int> countOwnPostsLastHour() async {
    final cutoff = _clock.nowUtcMs() - const Duration(hours: 1).inMilliseconds;
    final rows = await (_db.select(_db.posts)
          ..where((t) =>
              t.source.equals(PostSource.own.code) &
              t.createdAt.isBiggerThanValue(cutoff)))
        .get();
    return rows.length;
  }

  Future<int> countActivePostsByAuthor(String authorKeyBase64) async {
    final nowMs = _clock.nowUtcMs();
    final rows = await (_db.select(_db.posts)
          ..where((t) =>
              t.authorKey.equals(authorKeyBase64) &
              t.deleted.equals(false) &
              t.expiresAt.isBiggerThanValue(nowMs)))
        .get();
    return rows.length;
  }

  Future<int> countAlertsByAuthorLast24h(String authorKeyBase64) async {
    final cutoff = _clock.nowUtcMs() - const Duration(hours: 24).inMilliseconds;
    final rows = await (_db.select(_db.posts)
          ..where((t) =>
              t.authorKey.equals(authorKeyBase64) &
              t.category.equals(PostCategory.alert.code) &
              t.createdAt.isBiggerThanValue(cutoff)))
        .get();
    return rows.length;
  }

  Future<int> countOwnReactionsLastHour(String ownAuthorKeyBase64) async {
    final cutoff = _clock.nowUtcMs() - const Duration(hours: 1).inMilliseconds;
    final rows = await (_db.select(_db.reactions)
          ..where((t) =>
              t.reactorKey.equals(ownAuthorKeyBase64) &
              t.createdAt.isBiggerThanValue(cutoff)))
        .get();
    return rows.length;
  }

  // --- Reactions (FR-13) ---

  Future<ReactionRecord?> getReaction(String postId, String reactorKeyBase64) async {
    final row = await (_db.select(_db.reactions)
          ..where((t) =>
              t.postId.equals(postId) & t.reactorKey.equals(reactorKeyBase64)))
        .getSingleOrNull();
    return row == null ? null : _rowToReaction(row);
  }

  Future<List<ReactionRecord>> getReactionsForPost(String postId) async {
    final rows = await (_db.select(_db.reactions)
          ..where((t) => t.postId.equals(postId)))
        .get();
    return rows.map(_rowToReaction).toList();
  }

  /// Stores a verified reaction using LWW conflict resolution (FR-13.3).
  Future<bool> upsertReaction(ReactionRecord reaction) async {
    return _db.transaction(() async {
      final existing = await getReaction(reaction.postId, reaction.reactorKeyBase64);
      if (existing != null && !reaction.winsOver(existing)) {
        return false;
      }
      await _db.into(_db.reactions).insertOnConflictUpdate(
            ReactionsCompanion.insert(
              postId: reaction.postId,
              reactorKey: reaction.reactorKeyBase64,
              protocolVersion: Value(reaction.protocolVersion),
              type: reaction.type.wireName,
              createdAt: reaction.createdAt,
              signature: reaction.signature,
            ),
          );
      return true;
    });
  }

  // --- Sync Inventory & Transfer Queries (FR-7, FR-12.6, FR-13.6) ---

  /// Builds inventory of non-expired posts and tombstones (FR-5.2, FR-13.6).
  Future<List<InventoryEntry>> buildInventory() async {
    final nowMs = _clock.nowUtcMs();
    final posts = await (_db.select(_db.posts)
          ..where((t) =>
              t.deleted.equals(false) & t.expiresAt.isBiggerThanValue(nowMs)))
        .get();
    final tombstones = await (_db.select(_db.tombstones)
          ..where((t) => t.expiresAt.isBiggerThanValue(nowMs)))
        .get();
    final reactions = await _db.select(_db.reactions).get();

    final rxByPost = <String, List<(String, int)>>{};
    for (final r in reactions) {
      rxByPost.putIfAbsent(r.postId, () => []).add((r.reactorKey, r.createdAt));
    }

    final entries = <InventoryEntry>[];
    for (final p in posts) {
      final pairs = rxByPost[p.id] ?? const [];
      entries.add(
        InventoryEntry(
          id: p.id,
          expiresAt: p.expiresAt,
          kind: 'post',
          reactionCount: pairs.length,
          reactionDigest: CanonicalEncoder.computeReactionDigest(pairs),
        ),
      );
    }
    for (final t in tombstones) {
      entries.add(
        InventoryEntry(
          id: t.postId,
          expiresAt: t.expiresAt,
          kind: 'tombstone',
        ),
      );
    }
    return entries;
  }

  /// Fetches posts requested by a peer, ordered urgent first then newest first (FR-7 step 4).
  Future<List<PostRecord>> getPostsForTransfer(List<String> ids) async {
    if (ids.isEmpty) return [];
    final nowMs = _clock.nowUtcMs();
    final rows = await (_db.select(_db.posts)
          ..where((t) =>
              t.id.isIn(ids) &
              t.deleted.equals(false) &
              t.expiresAt.isBiggerThanValue(nowMs)))
        .get();
    final records = rows.map(_rowToPost).toList()
      ..sort((a, b) {
        final aUrgent = a.urgent || a.category == PostCategory.alert;
        final bUrgent = b.urgent || b.category == PostCategory.alert;
        if (aUrgent != bUrgent) return aUrgent ? -1 : 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    return records;
  }

  /// Fetches tombstones requested by a peer.
  Future<List<TombstoneRecord>> getTombstonesForTransfer(List<String> ids) async {
    if (ids.isEmpty) return [];
    final rows = await (_db.select(_db.tombstones)
          ..where((t) => t.postId.isIn(ids)))
        .get();
    return rows.map(_rowToTombstone).toList();
  }

  /// Returns hashes of full images we need for live posts, urgent first then newest (FR-12.6).
  Future<List<String>> getMissingImageHashes() async {
    final nowMs = _clock.nowUtcMs();
    final postRows = await (_db.select(_db.posts)
          ..where((t) =>
              t.deleted.equals(false) &
              t.expiresAt.isBiggerThanValue(nowMs) &
              t.imageHash.isNotNull()))
        .get();
    final storedRows = await (_db.select(_db.images)
          ..where((t) => t.state.equals('stored')))
        .get();
    final storedSet = {for (final r in storedRows) r.hashHex};

    final needed = <PostRecord>[];
    for (final r in postRows) {
      final p = _rowToPost(r);
      if (p.image != null && !storedSet.contains(p.image!.hashHex)) {
        needed.add(p);
      }
    }
    needed.sort((a, b) {
      final aUrgent = a.urgent || a.category == PostCategory.alert;
      final bUrgent = b.urgent || b.category == PostCategory.alert;
      if (aUrgent != bUrgent) return aUrgent ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return needed.map((p) => p.image!.hashHex).toSet().toList();
  }

  /// Returns stored image metadata if present.
  Future<Image?> getStoredImageRow(String hashHex) async {
    final row = await (_db.select(_db.images)
          ..where((t) => t.hashHex.equals(hashHex) & t.state.equals('stored')))
        .getSingleOrNull();
    return row;
  }

  /// Marks an image blob as stored on disk.
  Future<void> markImageStored({
    required String hashHex,
    required String path,
    required int size,
  }) async {
    await _db.into(_db.images).insertOnConflictUpdate(
          ImagesCompanion.insert(
            hashHex: hashHex,
            path: path,
            size: size,
            lastUsedAt: _clock.nowUtcMs(),
            state: 'stored',
          ),
        );
  }

  // --- Notifications tracking (FR-10.5, FR-13.9) ---

  Future<bool> hasNotifiedPost(String postId) async {
    final row = await (_db.select(_db.notifiedPosts)
          ..where((t) => t.postId.equals(postId)))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> markPostNotified(String postId) async {
    await _db.into(_db.notifiedPosts).insert(
          NotifiedPostsCompanion.insert(
            postId: postId,
            notifiedAt: _clock.nowUtcMs(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  Future<bool> canNotifyHelpReaction(String postId) async {
    final row = await (_db.select(_db.helpNotifyThrottles)
          ..where((t) => t.postId.equals(postId)))
        .getSingleOrNull();
    if (row == null) return true;
    return _clock.nowUtcMs() - row.lastNotifiedAt >=
        AppConstants.helpReactionNotifyThrottle.inMilliseconds;
  }

  Future<void> markHelpReactionNotified(String postId) async {
    await _db.into(_db.helpNotifyThrottles).insertOnConflictUpdate(
          HelpNotifyThrottlesCompanion.insert(
            postId: postId,
            lastNotifiedAt: _clock.nowUtcMs(),
          ),
        );
  }

  // --- Diagnostics & SyncLog (FR-7.9) ---

  Future<void> logSyncSession({
    required String sessionId,
    required int startedAt,
    required String peerToken,
    required int postsSent,
    required int postsReceived,
    required int dropped,
    required String outcome,
  }) async {
    await _db.into(_db.syncLogs).insert(
          SyncLogsCompanion.insert(
            sessionId: sessionId,
            startedAt: startedAt,
            peerToken: peerToken,
            postsSent: Value(postsSent),
            postsReceived: Value(postsReceived),
            dropped: Value(dropped),
            outcome: outcome,
          ),
        );
  }

  Stream<List<SyncLog>> watchSyncLogs({int limit = 30}) {
    return (_db.select(_db.syncLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
          ..limit(limit))
        .watch();
  }

  // --- Expiry Cleanup & Storage Cap Eviction (FR-4.5, FR-5.3, FR-9.6, FR-12.13) ---

  /// Deletes expired posts, expired tombstones, reactions for deleted/expired posts,
  /// unreferenced image blobs, and evicts oldest non-urgent posts from non-trusted
  /// authors when active posts exceed 1,000.
  Future<int> runCleanup() async {
    final nowMs = _clock.nowUtcMs();
    final expiryCutoff = nowMs - AppConstants.expiryGracePeriod.inMilliseconds;
    var removedCount = 0;

    await _db.transaction(() async {
      // 1. Delete expired posts.
      final expired = await (_db.select(_db.posts)
            ..where((t) => t.expiresAt.isSmallerOrEqualValue(expiryCutoff)))
          .get();
      if (expired.isNotEmpty) {
        final ids = expired.map((e) => e.id).toList();
        await (_db.delete(_db.reactions)..where((t) => t.postId.isIn(ids))).go();
        await (_db.delete(_db.notifiedPosts)..where((t) => t.postId.isIn(ids))).go();
        await (_db.delete(_db.helpNotifyThrottles)..where((t) => t.postId.isIn(ids)))
            .go();
        removedCount +=
            await (_db.delete(_db.posts)..where((t) => t.id.isIn(ids))).go();
      }

      // 2. Delete expired tombstones (retained until original expiry + 24h) (FR-4.5).
      await (_db.delete(_db.tombstones)
            ..where((t) => t.expiresAt.isSmallerOrEqualValue(nowMs)))
          .go();

      // 3. Enforce 1,000 active post storage cap (FR-9.6).
      final active = await (_db.select(_db.posts)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .get();
      if (active.length > AppConstants.maxTotalActivePosts) {
        final trustedRows = await (_db.select(_db.authors)
              ..where((t) => t.trusted.equals(true)))
            .get();
        final trustedKeys = {for (final a in trustedRows) a.authorKey};
        final toEvictCount = active.length - AppConstants.maxTotalActivePosts;
        final evictIds = <String>[];
        for (final p in active) {
          if (evictIds.length >= toEvictCount) break;
          if (p.urgent || p.category == PostCategory.alert.code) continue;
          if (trustedKeys.contains(p.authorKey)) continue;
          evictIds.add(p.id);
        }
        if (evictIds.isNotEmpty) {
          await (_db.delete(_db.reactions)..where((t) => t.postId.isIn(evictIds))).go();
          removedCount +=
              await (_db.delete(_db.posts)..where((t) => t.id.isIn(evictIds))).go();
        }
      }

      // 4. Clean unreferenced image blobs (FR-12.13).
      final livePostsWithImage = await (_db.select(_db.posts)
            ..where((t) => t.deleted.equals(false) & t.imageHash.isNotNull()))
          .get();
      final liveHashes = <String>{
        for (final p in livePostsWithImage)
          p.imageHash!
              .map((b) => b.toRadixString(16).padLeft(2, '0'))
              .join(),
      };
      final allImages = await _db.select(_db.images).get();
      for (final img in allImages) {
        if (!liveHashes.contains(img.hashHex)) {
          if (img.path.isNotEmpty) {
            final f = File(img.path);
            if (await f.exists()) {
              try {
                await f.delete();
              } catch (_) {}
            }
          }
          await (_db.delete(_db.images)
                ..where((t) => t.hashHex.equals(img.hashHex)))
              .go();
        }
      }
    });

    return removedCount;
  }

  /// Returns newest `createdAt` across received posts (used for clock skew banner, D-14).
  Future<int?> getNewestReceivedPostTimestamp() async {
    final rows = await (_db.select(_db.posts)
          ..where((t) => t.source.equals(PostSource.received.code))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(1))
        .get();
    return rows.isEmpty ? null : rows.first.createdAt;
  }

  /// Returns approximate counts for Settings storage display.
  Future<({int activePosts, int tombstones, int imageBytes})> getStorageStats() async {
    final nowMs = _clock.nowUtcMs();
    final posts = await (_db.select(_db.posts)
          ..where((t) =>
              t.deleted.equals(false) & t.expiresAt.isBiggerThanValue(nowMs)))
        .get();
    final tombs = await _db.select(_db.tombstones).get();
    final imgs = await (_db.select(_db.images)
          ..where((t) => t.state.equals('stored')))
        .get();
    var imgBytes = 0;
    for (final img in imgs) {
      imgBytes += img.size;
    }
    return (
      activePosts: posts.length,
      tombstones: tombs.length,
      imageBytes: imgBytes,
    );
  }

  /// Erases all local database rows (used by Settings "Erase all data", FR-11.2).
  Future<void> eraseAllData() async {
    await _db.transaction(() async {
      await _db.delete(_db.posts).go();
      await _db.delete(_db.tombstones).go();
      await _db.delete(_db.authors).go();
      await _db.delete(_db.reactions).go();
      final imgs = await _db.select(_db.images).get();
      for (final img in imgs) {
        if (img.path.isNotEmpty) {
          final f = File(img.path);
          if (await f.exists()) {
            try {
              await f.delete();
            } catch (_) {}
          }
        }
      }
      await _db.delete(_db.images).go();
      await _db.delete(_db.syncLogs).go();
      await _db.delete(_db.notifiedPosts).go();
      await _db.delete(_db.helpNotifyThrottles).go();
    });
  }
}
