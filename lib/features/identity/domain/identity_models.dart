import 'dart:convert';
import 'dart:typed_data';

/// Device identity backed by an Ed25519 key pair (FR-1).
class DeviceIdentity {
  const DeviceIdentity({
    required this.publicKey,
    required this.privateKeySeed,
    required this.fingerprint,
    required this.displayName,
  });

  final Uint8List publicKey;
  final Uint8List privateKeySeed;

  /// First 8 hex characters of SHA-256(publicKey) formatted in groups of four, e.g. "a1b2 c3d4" (FR-1.4).
  final String fingerprint;
  final String displayName;

  String get publicKeyBase64 => base64Encode(publicKey);

  DeviceIdentity copyWith({String? displayName}) => DeviceIdentity(
        publicKey: publicKey,
        privateKeySeed: privateKeySeed,
        fingerprint: fingerprint,
        displayName: displayName ?? this.displayName,
      );
}

/// Abstract key storage interface (Android Keystore via flutter_secure_storage in prod, in-memory in tests).
abstract interface class KeyStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}
