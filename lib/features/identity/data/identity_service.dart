import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/crypto_service.dart';
import '../domain/identity_models.dart';

/// Android Keystore-backed key storage using `flutter_secure_storage` (FR-1.2, SEC-1).
class FlutterSecureKeyStorage implements KeyStorage {
  FlutterSecureKeyStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

/// In-memory key storage for unit tests.
class InMemoryKeyStorage implements KeyStorage {
  final Map<String, String> _map = {};

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> write(String key, String value) async => _map[key] = value;

  @override
  Future<void> delete(String key) async => _map.remove(key);
}

/// Manages the local device's Ed25519 identity and key backup export/import (FR-1).
class IdentityService {
  IdentityService({
    required KeyStorage storage,
    required CryptoService crypto,
  })  : _storage = storage,
        _crypto = crypto;

  final KeyStorage _storage;
  final CryptoService _crypto;

  /// Loads the existing device key pair from secure storage, or generates and stores one (FR-1.1, FR-1.2).
  Future<DeviceIdentity> loadOrCreate({String displayName = ''}) async {
    final seedB64 = await _storage.read(AppConstants.privateKeyStorageKey);
    final pubB64 = await _storage.read(AppConstants.publicKeyStorageKey);

    Uint8List seed;
    Uint8List pub;
    if (seedB64 != null && pubB64 != null) {
      seed = base64Decode(seedB64);
      pub = base64Decode(pubB64);
    } else {
      final pair = await _crypto.generateKeyPair();
      seed = pair.$1;
      pub = pair.$2;
      await _storage.write(
        AppConstants.privateKeyStorageKey,
        base64Encode(seed),
      );
      await _storage.write(
        AppConstants.publicKeyStorageKey,
        base64Encode(pub),
      );
    }

    final fingerprint = await _crypto.computeFingerprint(pub);
    return DeviceIdentity(
      publicKey: pub,
      privateKeySeed: seed,
      fingerprint: fingerprint,
      displayName: displayName,
    );
  }

  /// Exports a portable JSON backup string (FR-1.5, D-11).
  String exportBackupJson(DeviceIdentity identity) {
    return jsonEncode({
      'v': 1,
      'type': 'pass_it_on_identity_backup',
      'name': identity.displayName,
      'privateKeySeed': base64Encode(identity.privateKeySeed),
      'publicKey': base64Encode(identity.publicKey),
    });
  }

  /// Imports and persists a key backup JSON string (FR-1.5, D-11).
  Future<DeviceIdentity> importBackupJson(String jsonText) async {
    final decoded = jsonDecode(jsonText);
    if (decoded is! Map<String, dynamic> ||
        decoded['type'] != 'pass_it_on_identity_backup' ||
        decoded['v'] != 1) {
      throw const FormatException('Invalid identity backup file format.');
    }
    final seedB64 = decoded['privateKeySeed'];
    final pubB64 = decoded['publicKey'];
    final name = decoded['name'];
    if (seedB64 is! String || pubB64 is! String || name is! String) {
      throw const FormatException('Backup file is missing required fields.');
    }
    final seed = base64Decode(seedB64);
    final pub = base64Decode(pubB64);
    if (seed.length != 32 || pub.length != AppConstants.ed25519PublicKeyLength) {
      throw const FormatException('Backup keys have invalid length.');
    }

    // Sanity check: verify the private key seed can sign & verify with the public key.
    final testPayload = Uint8List.fromList(utf8.encode('pass_it_on_backup_check'));
    final sig = await _crypto.sign(
      payload: testPayload,
      privateKeySeed: seed,
      publicKey: pub,
    );
    final ok = await _crypto.verify(
      payload: testPayload,
      signature: sig,
      publicKey: pub,
    );
    if (!ok) {
      throw const FormatException('Backup private and public keys do not match.');
    }

    await _storage.write(AppConstants.privateKeyStorageKey, base64Encode(seed));
    await _storage.write(AppConstants.publicKeyStorageKey, base64Encode(pub));
    final fingerprint = await _crypto.computeFingerprint(pub);
    return DeviceIdentity(
      publicKey: pub,
      privateKeySeed: seed,
      fingerprint: fingerprint,
      displayName: name,
    );
  }

  /// Generates QR payload for sharing public identity as a trusted author anchor (FR-15.8).
  String exportTrustedAuthorQr(DeviceIdentity identity) {
    return jsonEncode({
      'v': 1,
      'type': 'pass_it_on_author',
      'key': identity.publicKeyBase64,
      'name': identity.displayName,
    });
  }

  /// Parses a trusted author QR payload (FR-15.8).
  static ({Uint8List publicKey, String name}) parseTrustedAuthorQr(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> ||
        decoded['type'] != 'pass_it_on_author' ||
        decoded['v'] != 1) {
      throw const FormatException('Not a valid Pass It On author QR code.');
    }
    final keyB64 = decoded['key'];
    final name = decoded['name'];
    if (keyB64 is! String || name is! String || name.trim().isEmpty) {
      throw const FormatException('QR code is missing author key or name.');
    }
    final key = base64Decode(keyB64);
    if (key.length != AppConstants.ed25519PublicKeyLength) {
      throw const FormatException('QR code has invalid public key length.');
    }
    return (publicKey: key, name: name.trim());
  }

  /// Deletes stored keys (used on "Erase all data").
  Future<void> clear() async {
    await _storage.delete(AppConstants.privateKeyStorageKey);
    await _storage.delete(AppConstants.publicKeyStorageKey);
  }
}
