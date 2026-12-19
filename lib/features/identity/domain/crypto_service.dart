import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../../core/constants/app_constants.dart';
import '../../posts/domain/post_models.dart';
import '../../reactions/domain/reaction_models.dart';

/// Ed25519 signing, verification, and SHA-256 fingerprinting (FR-1.4, FR-8.2, SEC-2).
class CryptoService {
  CryptoService()
      : _ed25519 = Ed25519(),
        _sha256 = Sha256();

  final Ed25519 _ed25519;
  final Sha256 _sha256;

  /// Generates a fresh Ed25519 key pair returning `(privateKeySeed, publicKey)`.
  Future<(Uint8List, Uint8List)> generateKeyPair() async {
    final keyPair = await _ed25519.newKeyPair();
    final seed = await keyPair.extractPrivateKeyBytes();
    final pub = await keyPair.extractPublicKey();
    return (Uint8List.fromList(seed), Uint8List.fromList(pub.bytes));
  }

  /// Computes the 32-byte SHA-256 digest of [bytes].
  Future<Uint8List> sha256Bytes(Uint8List bytes) async {
    final digest = await _sha256.hash(bytes);
    return Uint8List.fromList(digest.bytes);
  }

  /// Computes fingerprint: first 8 hex characters of SHA-256(publicKey) grouped in fours (FR-1.4).
  Future<String> computeFingerprint(Uint8List publicKey) async {
    final digest = await sha256Bytes(publicKey);
    final hex8 = digest
        .take(4)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex8.substring(0, 4)} ${hex8.substring(4, 8)}';
  }

  /// Signs [payload] using the 32-byte Ed25519 [privateKeySeed].
  Future<Uint8List> sign({
    required Uint8List payload,
    required Uint8List privateKeySeed,
    required Uint8List publicKey,
  }) async {
    final keyPair = SimpleKeyPairData(
      privateKeySeed,
      publicKey: SimplePublicKey(publicKey, type: KeyPairType.ed25519),
      type: KeyPairType.ed25519,
    );
    final sig = await _ed25519.sign(payload, keyPair: keyPair);
    return Uint8List.fromList(sig.bytes);
  }

  /// Verifies an Ed25519 [signature] over [payload] using [publicKey].
  Future<bool> verify({
    required Uint8List payload,
    required Uint8List signature,
    required Uint8List publicKey,
  }) async {
    if (publicKey.length != AppConstants.ed25519PublicKeyLength ||
        signature.length != AppConstants.ed25519SignatureLength) {
      return false;
    }
    try {
      final pub = SimplePublicKey(publicKey, type: KeyPairType.ed25519);
      return await _ed25519.verify(
        payload,
        signature: Signature(signature, publicKey: pub),
      );
    } catch (_) {
      return false;
    }
  }

  /// Signs a post's canonical bytes and returns a new [PostRecord] with the signature attached.
  Future<PostRecord> signPost({
    required PostRecord unsignedPost,
    required Uint8List privateKeySeed,
  }) async {
    final payload = unsignedPost.canonicalPayloadBytes();
    final sig = await sign(
      payload: payload,
      privateKeySeed: privateKeySeed,
      publicKey: unsignedPost.authorKey,
    );
    return PostRecord(
      id: unsignedPost.id,
      protocolVersion: unsignedPost.protocolVersion,
      authorKey: unsignedPost.authorKey,
      authorName: unsignedPost.authorName,
      category: unsignedPost.category,
      title: unsignedPost.title,
      body: unsignedPost.body,
      urgent: unsignedPost.urgent,
      createdAt: unsignedPost.createdAt,
      expiresAt: unsignedPost.expiresAt,
      signature: sig,
      receivedAt: unsignedPost.receivedAt,
      source: unsignedPost.source,
      hidden: unsignedPost.hidden,
      deleted: unsignedPost.deleted,
      image: unsignedPost.image,
    );
  }

  /// Verifies a [PostRecord]'s signature (FR-8.2, SEC-2).
  Future<bool> verifyPost(PostRecord post) => verify(
        payload: post.canonicalPayloadBytes(),
        signature: post.signature,
        publicKey: post.authorKey,
      );

  /// Signs a deletion tombstone (FR-4.1).
  Future<TombstoneRecord> signTombstone({
    required String postId,
    required Uint8List authorKey,
    required Uint8List privateKeySeed,
    required int deletedAt,
    required int expiresAt,
  }) async {
    final unsigned = TombstoneRecord(
      postId: postId,
      protocolVersion: AppConstants.protocolVersion,
      authorKey: authorKey,
      deletedAt: deletedAt,
      expiresAt: expiresAt,
      signature: Uint8List(AppConstants.ed25519SignatureLength),
    );
    final sig = await sign(
      payload: unsigned.canonicalPayloadBytes(),
      privateKeySeed: privateKeySeed,
      publicKey: authorKey,
    );
    return TombstoneRecord(
      postId: postId,
      protocolVersion: AppConstants.protocolVersion,
      authorKey: authorKey,
      deletedAt: deletedAt,
      expiresAt: expiresAt,
      signature: sig,
    );
  }

  /// Verifies a deletion tombstone against its own `authorKey` (FR-4.3).
  Future<bool> verifyTombstone(TombstoneRecord tombstone) => verify(
        payload: tombstone.canonicalPayloadBytes(),
        signature: tombstone.signature,
        publicKey: tombstone.authorKey,
      );

  /// Signs a reaction record (FR-13.2).
  Future<ReactionRecord> signReaction({
    required String postId,
    required Uint8List reactorKey,
    required Uint8List privateKeySeed,
    required ReactionType type,
    required int createdAt,
  }) async {
    final unsigned = ReactionRecord(
      postId: postId,
      protocolVersion: AppConstants.protocolVersion,
      reactorKey: reactorKey,
      type: type,
      createdAt: createdAt,
      signature: Uint8List(AppConstants.ed25519SignatureLength),
    );
    final sig = await sign(
      payload: unsigned.canonicalPayloadBytes(),
      privateKeySeed: privateKeySeed,
      publicKey: reactorKey,
    );
    return ReactionRecord(
      postId: postId,
      protocolVersion: AppConstants.protocolVersion,
      reactorKey: reactorKey,
      type: type,
      createdAt: createdAt,
      signature: sig,
    );
  }

  /// Verifies a reaction record's signature (FR-13.2).
  Future<bool> verifyReaction(ReactionRecord reaction) => verify(
        payload: reaction.canonicalPayloadBytes(),
        signature: reaction.signature,
        publicKey: reaction.reactorKey,
      );

  /// Constant-time-style byte list equality helper.
  static bool bytesEqual(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
