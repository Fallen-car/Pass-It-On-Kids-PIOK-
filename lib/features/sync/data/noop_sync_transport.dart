import 'dart:async';
import 'dart:typed_data';

import '../domain/sync_transport.dart';

/// Graceful no-op transport used on iOS and desktop platforms (SRS §2.5, D-13).
class NoopSyncTransport implements SyncTransport {
  final _controller = StreamController<TransportEvent>.broadcast();

  @override
  Stream<TransportEvent> get events => _controller.stream;

  @override
  bool get isSupported => false;

  @override
  Future<void> start({required String sessionToken}) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> sendBytes(String peerId, Uint8List bytes) async {}

  @override
  Future<void> sendImageBlob(
    String peerId,
    String imageHashHex,
    Uint8List bytes,
  ) async {}

  @override
  Future<void> disconnect(String peerId) async {}

  @override
  Future<void> dispose() async => _controller.close();
}
