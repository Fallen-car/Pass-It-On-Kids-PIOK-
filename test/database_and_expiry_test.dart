import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pass_it_on/core/constants/app_constants.dart';
import 'package:pass_it_on/core/utils/app_clock.dart';
import 'package:pass_it_on/features/identity/domain/crypto_service.dart';
import 'package:pass_it_on/features/posts/data/app_database.dart';
import 'package:pass_it_on/features/posts/data/post_repository.dart';
import 'package:pass_it_on/features/posts/domain/post_models.dart';
import 'package:uuid/uuid.dart';

class _MutableClock implements AppClock {
  _MutableClock(this._now);
  DateTime _now;

  @override
  DateTime nowUtc() => _now;

  @override
  int nowUtcMs() => _now.millisecondsSinceEpoch;

  void advance(Duration d) => _now = _now.add(d);
}

void main() {
  late AppDatabase db;
  late _MutableClock clock;
  late CryptoService crypto;
  late PostRepository repo;
  const uuid = Uuid();

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    clock = _MutableClock(DateTime.utc(2026, 12, 19, 10, 0));
    crypto = CryptoService();
    repo = PostRepository(db: db, clock: clock, crypto: crypto);
  });

  tearDown(() async {
    await db.close();
  });

  Future<PostRecord> createPost({
    required Uint8List seed,
    required Uint8List pub,
    String name = 'Aarav',
    PostCategory category = PostCategory.notice,
    String body = 'Test notice',
    bool urgent = false,
    Duration ttl = const Duration(hours: 2),
    int? createdAt,
  }) async {
    final c = createdAt ?? clock.nowUtcMs();
    final unsigned = PostRecord(
      id: uuid.v4(),
      protocolVersion: 1,
      authorKey: pub,
      authorName: name,
      category: category,
      body: body,
      urgent: urgent,
      createdAt: c,
      expiresAt: c + ttl.inMilliseconds,
      signature: Uint8List(64),
      receivedAt: c,
      source: PostSource.own,
    );
    return crypto.signPost(unsignedPost: unsigned, privateKeySeed: seed);
  }

  test('insert is idempotent and deduplicates by UUID (FR-7.2)', () async {
    final (seed, pub) = await crypto.generateKeyPair();
    final post = await createPost(seed: seed, pub: pub);

    expect(await repo.insertPost(post), isTrue);
    expect(await repo.insertPost(post), isFalse);
  });

  test('feed pins urgent Alerts above newer normal posts (FR-3.2)', () async {
    final (seed, pub) = await crypto.generateKeyPair();
    final alert = await createPost(
      seed: seed,
      pub: pub,
      category: PostCategory.alert,
      urgent: true,
      body: 'Urgent alert',
      createdAt: clock.nowUtcMs() - 60000,
    );
    final notice = await createPost(
      seed: seed,
      pub: pub,
      category: PostCategory.notice,
      body: 'Newer notice',
      createdAt: clock.nowUtcMs(),
    );

    await repo.insertPost(notice);
    await repo.insertPost(alert);

    final feed = await repo.getFeedItems(ownAuthorKeyBase64: base64Encode(pub));
    expect(feed.length, 2);
    expect(feed.first.post.id, alert.id);
    expect(feed.last.post.id, notice.id);
  });

  test('expiry hides posts and cleanup deletes them & keeps tombstones +24h (FR-4.5, FR-5)', () async {
    final (seed, pub) = await crypto.generateKeyPair();
    final post = await createPost(
      seed: seed,
      pub: pub,
      ttl: const Duration(hours: 1),
    );
    await repo.insertPost(post);

    // Advance past expiry + 2m grace.
    clock.advance(const Duration(hours: 1, minutes: 5));
    expect(await repo.getFeedItems(ownAuthorKeyBase64: base64Encode(pub)), isEmpty);
    expect(await repo.runCleanup(), 1);
    expect(await repo.getPostById(post.id), isNull);

    // Tombstone retained until expiry + 24h.
    final tomb = await crypto.signTombstone(
      postId: uuid.v4(),
      authorKey: pub,
      privateKeySeed: seed,
      deletedAt: clock.nowUtcMs(),
      expiresAt: clock.nowUtcMs() +
          AppConstants.tombstoneRetentionAfterExpiry.inMilliseconds,
    );
    await repo.applyTombstone(tomb);
    await repo.runCleanup();
    expect(await repo.hasPostOrTombstone(tomb.postId), isTrue);

    clock.advance(const Duration(hours: 25));
    await repo.runCleanup();
    expect(await repo.hasPostOrTombstone(tomb.postId), isFalse);
  });

  test('blocking hides author posts and name collision is detected (FR-9.2, FR-15.6)', () async {
    final (seedA, pubA) = await crypto.generateKeyPair();
    final (seedB, pubB) = await crypto.generateKeyPair();
    final pA = await createPost(seed: seedA, pub: pubA, name: 'Warden');
    final pB = await createPost(seed: seedB, pub: pubB, name: 'Warden');
    await repo.insertPost(pA);
    await repo.insertPost(pB);

    final feed1 = await repo.getFeedItems(ownAuthorKeyBase64: base64Encode(pubA));
    expect(feed1.every((item) => item.hasNameCollision), isTrue);

    await repo.setAuthorBlocked(
      authorKeyBase64: base64Encode(pubB),
      name: 'Warden',
      blocked: true,
    );
    final feed2 = await repo.getFeedItems(ownAuthorKeyBase64: base64Encode(pubA));
    expect(feed2.length, 1);
    expect(feed2.first.post.id, pA.id);
  });

  test('hide count increments for block suggestion (FR-15.5)', () async {
    final (seed, pub) = await crypto.generateKeyPair();
    final p1 = await createPost(seed: seed, pub: pub);
    final p2 = await createPost(seed: seed, pub: pub);
    await repo.insertPost(p1);
    await repo.insertPost(p2);

    expect(await repo.hidePostLocally(p1.id), 1);
    expect(await repo.hidePostLocally(p2.id), 2);
  });
}
