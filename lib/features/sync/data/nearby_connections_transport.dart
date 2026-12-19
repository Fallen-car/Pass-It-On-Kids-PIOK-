import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:nearby_connections/nearby_connections.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/sync_transport.dart';

/// Android `nearby_connections` implementation using `P2P_CLUSTER` (FR-6.1 – FR-6.5, IR-1).
class NearbyConnectionsTransport implements SyncTransport {
  NearbyConnectionsTransport({Nearby? nearby}) : _nearby = nearby ?? Nearby();

  final Nearby _nearby;
  final _events = StreamController<TransportEvent>.broadcast();

  final Set<String> _connectedPeers = {};
  final Map<String, int> _lastDisconnectedAtMs = {};
  bool _active = false;

  // Envelope prefix for distinguishing image blobs from JSON protocol frames over bytes payload.
  static const int _frameJson = 0x01;
  static const int _frameImage = 0x02;

  @override
  Stream<TransportEvent> get events => _events.stream;

  @override
  bool get isSupported => Platform.isAndroid;

  @override
  Future<void> start({required String sessionToken}) async {
    if (!isSupported || _active) return;
    _active = true;

    try {
      await _nearby.startAdvertising(
        sessionToken,
        Strategy.P2P_CLUSTER,
        serviceId: AppConstants.nearbyServiceId,
        onConnectionInitiated: _onConnectionInitiated,
        onConnectionResult: _onConnectionResult,
        onDisconnected: _onDisconnected,
      );
      await _nearby.startDiscovery(
        sessionToken,
        Strategy.P2P_CLUSTER,
        serviceId: AppConstants.nearbyServiceId,
        onEndpointFound: (endpointId, endpointName, serviceId) {
          _handleEndpointFound(endpointId, endpointName, sessionToken);
        },
        onEndpointLost: (_) {},
      );
    } catch (e) {
      _active = false;
      _events.add(TransportError(message: 'Nearby start failed: $e'));
    }
  }

  void _handleEndpointFound(
    String endpointId,
    String endpointName,
    String myToken,
  ) {
    if (_connectedPeers.contains(endpointId)) return;
    if (_connectedPeers.length >= AppConstants.maxSimultaneousConnections) {
      return;
    }
    final last = _lastDisconnectedAtMs[endpointId];
    if (last != null &&
        DateTime.now().toUtc().millisecondsSinceEpoch - last <
            AppConstants.peerReconnectCooldown.inMilliseconds) {
      return;
    }
    // Deterministic tie-breaker to prevent simultaneous request collisions.
    if (myToken.compareTo(endpointName) >= 0) return;

    _nearby.requestConnection(
      myToken,
      endpointId,
      onConnectionInitiated: _onConnectionInitiated,
      onConnectionResult: _onConnectionResult,
      onDisconnected: _onDisconnected,
    );
  }

  void _onConnectionInitiated(String endpointId, ConnectionInfo info) {
    if (_connectedPeers.length >= AppConstants.maxSimultaneousConnections) {
      _nearby.rejectConnection(endpointId);
      return;
    }
    // Auto-accept per FR-6.4 (only signed public notices are exchanged).
    _nearby.acceptConnection(
      endpointId,
      onPayLoadRecieved: (id, payload) {
        if (payload.type == PayloadType.BYTES && payload.bytes != null) {
          _handleIncomingBytes(id, payload.bytes!);
        }
      },
    );
  }

  void _onConnectionResult(String endpointId, Status status) {
    if (status == Status.CONNECTED) {
      _connectedPeers.add(endpointId);
      _events.add(
        PeerConnected(peerId: endpointId, endpointToken: endpointId),
      );
    }
  }

  void _onDisconnected(String endpointId) {
    _connectedPeers.remove(endpointId);
    _lastDisconnectedAtMs[endpointId] =
        DateTime.now().toUtc().millisecondsSinceEpoch;
    _events.add(PeerDisconnected(peerId: endpointId));
  }

  void _handleIncomingBytes(String peerId, Uint8List raw) {
    if (raw.isEmpty) return;
    final tag = raw[0];
    final body = Uint8List.sublistView(raw, 1);

    if (tag == _frameJson) {
      _events.add(BytesReceived(peerId: peerId, bytes: body));
    } else if (tag == _frameImage) {
      // Format: [2-byte hashLen][utf8 hashHex][image bytes]
      if (body.length < 2) return;
      final hashLen = (body[0] << 8) | body[1];
      if (body.length < 2 + hashLen) return;
      final hashHex = utf8.decode(Uint8List.sublistView(body, 2, 2 + hashLen));
      final imgBytes = Uint8List.sublistView(body, 2 + hashLen);
      _events.add(
        ImageBlobReceived(
          peerId: peerId,
          imageHashHex: hashHex,
          bytes: Uint8List.fromList(imgBytes),
        ),
      );
    }
  }

  @override
  Future<void> sendBytes(String peerId, Uint8List bytes) async {
    final framed = Uint8List(1 + bytes.length);
    framed[0] = _frameJson;
    framed.setRange(1, framed.length, bytes);
    await _nearby.sendBytesPayload(peerId, framed);
  }

  @override
  Future<void> sendImageBlob(
    String peerId,
    String imageHashHex,
    Uint8List bytes,
  ) async {
    final hashBytes = utf8.encode(imageHashHex);
    final framed = Uint8List(1 + 2 + hashBytes.length + bytes.length);
    framed[0] = _frameImage;
    framed[1] = (hashBytes.length >> 8) & 0xff;
    framed[2] = hashBytes.length & 0xff;
    framed.setRange(3, 3 + hashBytes.length, hashBytes);
    framed.setRange(3 + hashBytes.length, framed.length, bytes);
    await _nearby.sendBytesPayload(peerId, framed);
  }

  @override
  Future<void> disconnect(String peerId) async {
    _connectedPeers.remove(peerId);
    _lastDisconnectedAtMs[peerId] =
        DateTime.now().toUtc().millisecondsSinceEpoch;
    try {
      await _nearby.disconnectFromEndpoint(peerId);
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    _active = false;
    _connectedPeers.clear();
    try {
      await _nearby.stopAdvertising();
    } catch (_) {}
    try {
      await _nearby.stopDiscovery();
    } catch (_) {}
    try {
      await _nearby.stopAllEndpoints();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _events.close();
  }
}
