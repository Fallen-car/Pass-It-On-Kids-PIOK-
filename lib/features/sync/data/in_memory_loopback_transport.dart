import 'dart:async';
import 'dart:typed_data';

import '../domain/sync_transport.dart';

/// In-memory loopback transport pair for unit & multi-hop integration tests.
class InMemoryLoopbackTransport implements SyncTransport {
  InMemoryLoopbackTransport(this.id);

  final String id;
  final _controller = StreamController<TransportEvent>.broadcast();
  final Map<String, InMemoryLoopbackTransport> _peers = {};
  bool dropTraffic = false;

  @override
  Stream<TransportEvent> get events => _controller.stream;

  @override
  bool get isSupported => true;

  @override
  Future<void> start({required String sessionToken}) async {}

  @override
  Future<void> stop() async {
    for (final p in _peers.keys.toList()) {
      await disconnect(p);
    }
  }

  /// Connects two transports symmetrically to simulate two phones meeting.
  Future<void> connectTo(InMemoryLoopbackTransport other) async {
    _peers[other.id] = other;
    other._peers[id] = this;
    _controller.add(PeerConnected(peerId: other.id, endpointToken: other.id));
    other._controller.add(PeerConnected(peerId: id, endpointToken: id));
  }

  @override
  Future<void> sendBytes(String peerId, Uint8List bytes) async {
    if (dropTraffic) return;
    final peer = _peers[peerId];
    if (peer == null) return;
    scheduleMicrotask(() {
      if (!peer._controller.isClosed) {
        peer._controller.add(BytesReceived(peerId: id, bytes: bytes));
      }
    });
  }

  @override
  Future<void> sendImageBlob(
    String peerId,
    String imageHashHex,
    Uint8List bytes,
  ) async {
    if (dropTraffic) return;
    final peer = _peers[peerId];
    if (peer == null) return;
    scheduleMicrotask(() {
      if (!peer._controller.isClosed) {
        peer._controller.add(
          ImageBlobReceived(
            peerId: id,
            imageHashHex: imageHashHex,
            bytes: bytes,
          ),
        );
      }
    });
  }

  @override
  Future<void> disconnect(String peerId) async {
    final peer = _peers.remove(peerId);
    if (peer != null) {
      peer._peers.remove(id);
      if (!_controller.isClosed) {
        _controller.add(PeerDisconnected(peerId: peerId));
      }
      if (!peer._controller.isClosed) {
        peer._controller.add(PeerDisconnected(peerId: id));
      }
    }
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }
}
