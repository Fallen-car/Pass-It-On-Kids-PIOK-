import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pass_it_on/core/constants/app_constants.dart';
import 'package:pass_it_on/core/utils/app_clock.dart';
import 'package:pass_it_on/core/utils/canonical_encoder.dart';
import 'package:pass_it_on/core/utils/text_sanitizer.dart';
import 'package:pass_it_on/features/identity/data/identity_service.dart';
import 'package:pass_it_on/features/identity/domain/crypto_service.dart';
import 'package:pass_it_on/features/posts/domain/post_models.dart';
import 'package:pass_it_on/features/posts/domain/post_validator.dart';
import 'package:pass_it_on/features/reactions/domain/reaction_models.dart';
import 'package:pass_it_on/features/reactions/domain/reaction_validator.dart';
import 'package:uuid/uuid.dart';

class _FakeClock implements AppClock {
  _FakeClock(this._now);
  DateTime _now;

  @override
  DateTime nowUtc() => _now;

  @override
  int nowUtcMs() => _now.millisecondsSinceEpoch;

  void advance(Duration d) => _now = _now.add(d);
}

void main() {
  late CryptoService crypto;
  late _FakeClock clock;
  late PostValidator postValidator;
  late ReactionValidator reactionValidator;
  const uuid = Uuid();

  setUp(() {
    crypto = CryptoService();
    clock = _FakeClock(DateTime.utc(2026, 12, 19, 12, 0));
    postValidator = PostValidator(crypto: crypto, clock: clock);
    reactionValidator = ReactionValidator(crypto: crypto, clock: clock);
  });

  Future<PostRecord> makeSignedPost({
    required Uint8List seed,
    required Uint8List pub,
    String? id,
    int protocolVersion = 1,
    String authorName = 'Aarav',
    PostCategory category = PostCategory.notice,
    String? title = 'Hello',
    String body = 'Water tank cleaning today.',
    bool urgent = false,
    int? createdAt,
    int? expiresAt,
  }) async {
    final now = clock.nowUtcMs();
    final unsigned = PostRecord(
      id: id ?? uuid.v4(),
      protocolVersion: protocolVersion,
      authorKey: pub,
      authorName: authorName,
      category: category,
      title: title,
      body: body,
      urgent: urgent,
      createdAt: createdAt ?? now,
      expiresAt: expiresAt ?? now + const Duration(hours: 24).inMilliseconds,
      signature: Uint8List(64),
      receivedAt: now,
      source: PostSource.own,
    );
    return crypto.signPost(unsignedPost: unsigned, privateKeySeed: seed);
  }

  group('IdentityService & fingerprints (FR-1)', () {
    test('generates, persists, exports, and restores Ed25519 identity', () async {
      final storage = InMemoryKeyStorage();
      final service = IdentityService(storage: storage, crypto: crypto);

      final id1 = await service.loadOrCreate(displayName: 'Maya');
      expect(id1.fingerprint, matches(RegExp(r'^[0-9a-f]{4} [0-9a-f]{4}$')));

      final id2 = await service.loadOrCreate(displayName: 'Maya');
      expect(id2.publicKeyBase64, id1.publicKeyBase64);

      final backupJson = service.exportBackupJson(id1);
      final storage2 = InMemoryKeyStorage();
      final service2 = IdentityService(storage: storage2, crypto: crypto);
      final restored = await service2.importBackupJson(backupJson);
      expect(restored.publicKeyBase64, id1.publicKeyBase64);
      expect(restored.displayName, 'Maya');
    });

    test('exports and parses trusted author QR payload (FR-15.8)', () async {
      final service =
          IdentityService(storage: InMemoryKeyStorage(), crypto: crypto);
      final id = await service.loadOrCreate(displayName: 'Hostel Warden');
      final qr = service.exportTrustedAuthorQr(id);
      final parsed = IdentityService.parseTrustedAuthorQr(qr);
      expect(parsed.name, 'Hostel Warden');
      expect(base64Encode(parsed.publicKey), id.publicKeyBase64);
    });
  });

  group('TextSanitizer & CanonicalEncoder (SEC-5, FR-8.1)', () {
    test('strips control and bidi override characters', () {
      const dirty = 'Hello\x00\x07\u202EWorld\nLine2';
      expect(TextSanitizer.hasControlChars(dirty), isTrue);
      expect(TextSanitizer.sanitize(dirty), 'HelloWorld\nLine2');
    });

    test('reaction digest is order-independent', () {
      final d1 = CanonicalEncoder.computeReactionDigest([
        ('bKey', 200),
        ('aKey', 100),
      ]);
      final d2 = CanonicalEncoder.computeReactionDigest([
        ('aKey', 100),
        ('bKey', 200),
      ]);
      expect(d1, d2);
      expect(d1.length, 16);
    });
  });

  group('PostValidator FR-8.3 pipeline', () {
    test('accepts a valid signed post', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final post = await makeSignedPost(seed: seed, pub: pub);
      final rawLen = utf8.encode(jsonEncode(post.toWireJson())).length;
      final res = await postValidator.validateIncoming(
        post: post,
        rawByteLength: rawLen,
        isDuplicateOrTombstoned: false,
        isAuthorBlocked: false,
        authorActivePostCount: 0,
        authorRecentAlertCount24h: 0,
      );
      expect(res.isValid, isTrue);
    });

    test('rejects oversized post first', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final post = await makeSignedPost(seed: seed, pub: pub);
      final res = await postValidator.validateIncoming(
        post: post,
        rawByteLength: AppConstants.maxPostTextRecordBytes + 1,
        isDuplicateOrTombstoned: true,
        isAuthorBlocked: true,
        authorActivePostCount: 99,
        authorRecentAlertCount24h: 99,
      );
      expect(res.failure, PostValidationFailure.sizeLimitExceeded);
    });

    test('rejects unsupported protocol version', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final post = await makeSignedPost(seed: seed, pub: pub, protocolVersion: 2);
      final res = await postValidator.validateIncoming(
        post: post,
        rawByteLength: 300,
        isDuplicateOrTombstoned: false,
        isAuthorBlocked: false,
        authorActivePostCount: 0,
        authorRecentAlertCount24h: 0,
      );
      expect(res.failure, PostValidationFailure.unsupportedProtocolVersion);
    });

    test('rejects invalid UUID v4', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final post = await makeSignedPost(seed: seed, pub: pub, id: 'not-a-uuid');
      final res = await postValidator.validateIncoming(
        post: post,
        rawByteLength: 300,
        isDuplicateOrTombstoned: false,
        isAuthorBlocked: false,
        authorActivePostCount: 0,
        authorRecentAlertCount24h: 0,
      );
      expect(res.failure, PostValidationFailure.invalidIdFormat);
    });

    test('rejects duplicate post', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final post = await makeSignedPost(seed: seed, pub: pub);
      final res = await postValidator.validateIncoming(
        post: post,
        rawByteLength: 300,
        isDuplicateOrTombstoned: true,
        isAuthorBlocked: false,
        authorActivePostCount: 0,
        authorRecentAlertCount24h: 0,
      );
      expect(res.failure, PostValidationFailure.duplicate);
    });

    test('rejects post created more than 5 minutes in the future', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final future = clock.nowUtcMs() + const Duration(minutes: 6).inMilliseconds;
      final post = await makeSignedPost(
        seed: seed,
        pub: pub,
        createdAt: future,
        expiresAt: future + const Duration(hours: 1).inMilliseconds,
      );
      final res = await postValidator.validateIncoming(
        post: post,
        rawByteLength: 300,
        isDuplicateOrTombstoned: false,
        isAuthorBlocked: false,
        authorActivePostCount: 0,
        authorRecentAlertCount24h: 0,
      );
      expect(res.failure, PostValidationFailure.futureDated);
    });

    test('rejects Alert with TTL > 48 hours (FR-2.3, FR-5.4)', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final now = clock.nowUtcMs();
      final post = await makeSignedPost(
        seed: seed,
        pub: pub,
        category: PostCategory.alert,
        urgent: true,
        createdAt: now,
        expiresAt: now + const Duration(hours: 49).inMilliseconds,
      );
      final res = await postValidator.validateIncoming(
        post: post,
        rawByteLength: 300,
        isDuplicateOrTombstoned: false,
        isAuthorBlocked: false,
        authorActivePostCount: 0,
        authorRecentAlertCount24h: 0,
      );
      expect(res.failure, PostValidationFailure.expiredOrTtlExceeded);
    });

    test('rejects blocked author', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final post = await makeSignedPost(seed: seed, pub: pub);
      final res = await postValidator.validateIncoming(
        post: post,
        rawByteLength: 300,
        isDuplicateOrTombstoned: false,
        isAuthorBlocked: true,
        authorActivePostCount: 0,
        authorRecentAlertCount24h: 0,
      );
      expect(res.failure, PostValidationFailure.authorBlocked);
    });

    test('rejects 3rd Alert in 24h from same author key (FR-15.2)', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final post = await makeSignedPost(
        seed: seed,
        pub: pub,
        category: PostCategory.alert,
        urgent: true,
      );
      final res = await postValidator.validateIncoming(
        post: post,
        rawByteLength: 300,
        isDuplicateOrTombstoned: false,
        isAuthorBlocked: false,
        authorActivePostCount: 2,
        authorRecentAlertCount24h: 2,
      );
      expect(res.failure, PostValidationFailure.alertDailyLimitExceeded);
    });

    test('rejects tampered post body (signature verification)', () async {
      final (seed, pub) = await crypto.generateKeyPair();
      final valid = await makeSignedPost(seed: seed, pub: pub, body: 'Original');
      final tampered = PostRecord(
        id: valid.id,
        protocolVersion: valid.protocolVersion,
        authorKey: valid.authorKey,
        authorName: valid.authorName,
        category: valid.category,
        title: valid.title,
        body: 'Tampered!',
        urgent: valid.urgent,
        createdAt: valid.createdAt,
        expiresAt: valid.expiresAt,
        signature: valid.signature,
        receivedAt: valid.receivedAt,
        source: valid.source,
      );
      final res = await postValidator.validateIncoming(
        post: tampered,
        rawByteLength: 300,
        isDuplicateOrTombstoned: false,
        isAuthorBlocked: false,
        authorActivePostCount: 0,
        authorRecentAlertCount24h: 0,
      );
      expect(res.failure, PostValidationFailure.invalidSignature);
    });

    test('rejects tombstone signed by wrong author key (FR-4.3)', () async {
      final (seedA, pubA) = await crypto.generateKeyPair();
      final (seedB, pubB) = await crypto.generateKeyPair();
      final postA = await makeSignedPost(seed: seedA, pub: pubA);
      final forgedTomb = await crypto.signTombstone(
        postId: postA.id,
        authorKey: pubB,
        privateKeySeed: seedB,
        deletedAt: clock.nowUtcMs(),
        expiresAt: postA.expiresAt + 86400000,
      );
      expect(
        await postValidator.validateTombstone(
          tombstone: forgedTomb,
          originalPost: postA,
        ),
        isFalse,
      );

      final realTomb = await crypto.signTombstone(
        postId: postA.id,
        authorKey: pubA,
        privateKeySeed: seedA,
        deletedAt: clock.nowUtcMs(),
        expiresAt: postA.expiresAt + 86400000,
      );
      expect(
        await postValidator.validateTombstone(
          tombstone: realTomb,
          originalPost: postA,
        ),
        isTrue,
      );
    });
  });

  group('ReactionValidator (FR-13)', () {
    test('rejects Resolved reaction from non-author (FR-13.4)', () async {
      final (seedA, pubA) = await crypto.generateKeyPair();
      final (seedB, pubB) = await crypto.generateKeyPair();
      final post = await makeSignedPost(seed: seedA, pub: pubA);

      final badResolved = await crypto.signReaction(
        postId: post.id,
        reactorKey: pubB,
        privateKeySeed: seedB,
        type: ReactionType.resolved,
        createdAt: clock.nowUtcMs(),
      );
      final ok = await reactionValidator.validateIncoming(
        reaction: badResolved,
        rawByteLength: 180,
        targetPost: post,
        isReactorBlocked: false,
        currentReactionCountForPost: 0,
      );
      expect(ok, isFalse);
    });

    test('rejects i_can_help on Notice category', () async {
      final (seedA, pubA) = await crypto.generateKeyPair();
      final (seedB, pubB) = await crypto.generateKeyPair();
      final post = await makeSignedPost(
        seed: seedA,
        pub: pubA,
        category: PostCategory.notice,
      );
      final rx = await crypto.signReaction(
        postId: post.id,
        reactorKey: pubB,
        privateKeySeed: seedB,
        type: ReactionType.iCanHelp,
        createdAt: clock.nowUtcMs(),
      );
      final ok = await reactionValidator.validateIncoming(
        reaction: rx,
        rawByteLength: 180,
        targetPost: post,
        isReactorBlocked: false,
        currentReactionCountForPost: 0,
      );
      expect(ok, isFalse);
    });

    test('LWW tie-breaking picks latest createdAt then lower signature bytes', () {
      final a = ReactionRecord(
        postId: uuid.v4(),
        protocolVersion: 1,
        reactorKey: Uint8List(32),
        type: ReactionType.noted,
        createdAt: 1000,
        signature: Uint8List.fromList(List.filled(64, 5)),
      );
      final b = ReactionRecord(
        postId: a.postId,
        protocolVersion: 1,
        reactorKey: Uint8List(32),
        type: ReactionType.helpful,
        createdAt: 1000,
        signature: Uint8List.fromList(List.filled(64, 2)),
      );
      final c = ReactionRecord(
        postId: a.postId,
        protocolVersion: 1,
        reactorKey: Uint8List(32),
        type: ReactionType.noted,
        createdAt: 1001,
        signature: Uint8List.fromList(List.filled(64, 9)),
      );
      expect(b.winsOver(a), isTrue);
      expect(a.winsOver(b), isFalse);
      expect(c.winsOver(b), isTrue);
    });
  });
}
