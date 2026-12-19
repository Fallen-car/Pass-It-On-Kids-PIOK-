import 'dart:async';
import 'dart:typed_data';

/// High-level state of nearby peer discovery / sync (FR-6.6).
enum PeerSyncState {
  idle,
  searching,
  connected,
  syncing,
  permissionsMissing,
  disabledPlatform,
}

/// Status snapshot shown in the Feed bar and Nearby screen (FR-6.6).
class PeerSyncStatus {
  const PeerSyncStatus({
    required this.state,
    this.connectedPeers = 0,
    this.peersMetTotal = 0,
    this.postsSentTotal = 0,
    this.postsReceivedTotal = 0,
    this.droppedTotal = 0,
    this.lastSyncAtMs,
    this.message,
  });

  final PeerSyncState state;
  final int connectedPeers;
  final int peersMetTotal;
  final int postsSentTotal;
  final int postsReceivedTotal;
  final int droppedTotal;
  final int? lastSyncAtMs;
  final String? message;

  PeerSyncStatus copyWith({
    PeerSyncState? state,
    int? connectedPeers,
    int? peersMetTotal,
    int? postsSentTotal,
    int? postsReceivedTotal,
    int? droppedTotal,
    int? lastSyncAtMs,
    String? message,
  }) =>
      PeerSyncStatus(
        state: state ?? this.state,
        connectedPeers: connectedPeers ?? this.connectedPeers,
        peersMetTotal: peersMetTotal ?? this.peersMetTotal,
        postsSentTotal: postsSentTotal ?? this.postsSentTotal,
        postsReceivedTotal: postsReceivedTotal ?? this.postsReceivedTotal,
        droppedTotal: droppedTotal ?? this.droppedTotal,
        lastSyncAtMs: lastSyncAtMs ?? this.lastSyncAtMs,
        message: message ?? this.message,
      );
}

/// Events emitted by a [SyncTransport] implementation.
sealed class TransportEvent {
  const TransportEvent();
}

final class PeerConnected extends TransportEvent {
  const PeerConnected({required this.peerId, required this.endpointToken});
  final String peerId;
  final String endpointToken;
}

final class PeerDisconnected extends TransportEvent {
  const PeerDisconnected({required this.peerId});
  final String peerId;
}

final class BytesReceived extends TransportEvent {
  const BytesReceived({required this.peerId, required this.bytes});
  final String peerId;
  final Uint8List bytes;
}

final class ImageBlobReceived extends TransportEvent {
  const ImageBlobReceived({
    required this.peerId,
    required this.imageHashHex,
    required this.bytes,
  });
  final String peerId;
  final String imageHashHex;
  final Uint8List bytes;
}

final class TransportError extends TransportEvent {
  const TransportError({required this.message});
  final String message;
}

/// Abstract peer-to-peer transport interface (prompt rule + SRS NFR-16).
///
/// Implemented by `NearbyConnectionsTransport` on Android, `NoopSyncTransport`
/// on iOS/desktop, and `InMemoryLoopbackTransport` in tests.
abstract interface class SyncTransport {
  /// Stream of peer connection, disconnection, and payload events.
  Stream<TransportEvent> get events;

  /// Whether this transport is supported on the current platform.
  bool get isSupported;

  /// Starts advertising & discovery using an anonymous [sessionToken] (FR-6.1, FR-6.3).
  Future<void> start({required String sessionToken});

  /// Stops advertising, discovery, and closes all active endpoints.
  Future<void> stop();

  /// Sends a framed byte payload to [peerId].
  Future<void> sendBytes(String peerId, Uint8List bytes);

  /// Sends a full image blob for [imageHashHex] to [peerId] (FR-12.6).
  Future<void> sendImageBlob(String peerId, String imageHashHex, Uint8List bytes);

  /// Disconnects from a specific peer after sync completes or times out.
  Future<void> disconnect(String peerId);

  /// Releases all resources.
  Future<void> dispose();
}

/// SRS NFR-16 alias for [SyncTransport].
typedef TransportService = SyncTransport;
