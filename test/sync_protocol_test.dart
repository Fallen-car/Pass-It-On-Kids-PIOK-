import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pass_it_on/core/utils/app_clock.dart';
import 'package:pass_it_on/features/identity/domain/crypto_service.dart';
import 'package:pass_it_on/features/posts/data/app_database.dart';
import 'package:pass_it_on/features/posts/data/post_repository.dart';
import 'package:pass_it_on/features/posts/domain/post_models.dart';
import 'package:pass_it_on/features/posts/domain/post_validator.dart';
import 'package:pass_it_on/features/reactions/domain/reaction_models.dart';
import 'package:pass_it_on/features/reactions/domain/reaction_validator.dart';
import 'package:pass_it_on/features/sync/data/in_memory_loopback_transport.dart';
import 'package:pass_it_on/features/sync/data/sync_protocol_engine.dart';
import 'package:uuid/uuid.dart';

class _TestPeer {
  _TestPeer({
    required this.name,
    required this.clock,
    required this.crypto,
  }) {
    db = AppDatabase(NativeDatabase.memory());
    repo = PostRepository(db: db, clock: clock, crypto: crypto);
    transport = InMemoryLoopbackTransport(name);
    engine = SyncProtocolEngine(
      transport: transport,
      postRepository: repo,
      postValidator: PostValidator(crypto: crypto, clock: clock),
      reactionValidator: ReactionValidator(crypto: crypto, clock: clock),
      clock: clock,
    );
  }

  final String name;
  final AppClock clock;
  final CryptoService crypto;
  late final AppDatabase db;
  late final PostRepository repo;
  late final InMemoryLoopbackTransport transport;
  late final SyncProtocolEngine engine;

  Future<void> close() async {
    await engine.dispose();
    await transport.dispose();
    await db.close();
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  const uuid = Uuid();

  Future<void> pumpUntil(Future<bool> Function() cond, String label) async {
    for (var i = 0; i < 60; i++) {
      if (await cond()) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    fail('Condition not met within timeout: $label');
  }

  test('multi-hop gossip A -> B -> C, deduplication, and tombstone sync', () async {
    final clock = const SystemClock();
    final crypto = CryptoService();
    final a = _TestPeer(name: 'A', clock: clock, crypto: crypto);
    final b = _TestPeer(name: 'B', clock: clock, crypto: crypto);
    final c = _TestPeer(name: 'C', clock: clock, crypto: crypto);

    await a.engine.start();
    await b.engine.start();
    await c.engine.start();

    final (seedA, pubA) = await crypto.generateKeyPair();
    final now = clock.nowUtcMs();
    final unsigned = PostRecord(
      id: uuid.v4(),
      protocolVersion: 1,
      authorKey: pubA,
      authorName: 'Alice',
      category: PostCategory.help,
      title: 'Need charger',
      body: 'USB-C charger needed in Block B',
      urgent: true,
      createdAt: now,
      expiresAt: now + const Duration(hours: 6).inMilliseconds,
      signature: Uint8List(64),
      receivedAt: now,
      source: PostSource.own,
    );
    final post =
        await crypto.signPost(unsignedPost: unsigned, privateKeySeed: seedA);
    await a.repo.insertPost(post);

    // Step 1: A meets B.
    await a.transport.connectTo(b.transport);
    await pumpUntil(() async => (await b.repo.getPostById(post.id)) != null, 'B got post');
    await pumpUntil(() async => a.engine.activeSessionCount == 0 && b.engine.activeSessionCount == 0, 'AB closed');

    // A leaves. Add a reaction on B.
    final (seedB, pubB) = await crypto.generateKeyPair();
    final rx = await crypto.signReaction(
      postId: post.id,
      reactorKey: pubB,
      privateKeySeed: seedB,
      type: ReactionType.iCanHelp,
      createdAt: clock.nowUtcMs(),
    );
    await b.repo.upsertReaction(rx);

    // Step 2: B meets C (A is gone!). Post and reaction spread A -> B -> C.
    await b.transport.connectTo(c.transport);
    await pumpUntil(() async => (await c.repo.getPostById(post.id)) != null, 'C got post');
    await pumpUntil(() async => b.engine.activeSessionCount == 0 && c.engine.activeSessionCount == 0, 'BC1 closed');

    // Sync B and C again so reaction digest diff exchanges reaction cleanly.
    await b.transport.connectTo(c.transport);
    await pumpUntil(() async =>
        (await c.repo.getReactionsForPost(post.id)).isNotEmpty, 'C got rx');
    await pumpUntil(() async => b.engine.activeSessionCount == 0 && c.engine.activeSessionCount == 0, 'BC2 closed');

    final cFeed = await c.repo.getFeedItems(ownAuthorKeyBase64: base64Encode(pubA));
    expect(cFeed.length, 1);
    expect(cFeed.first.post.id, post.id);
    expect(cFeed.first.reactionCounts['i_can_help'], 1);

    // Step 3: A creates a signed tombstone and syncs to B, then B to C.
    final tomb = await crypto.signTombstone(
      postId: post.id,
      authorKey: pubA,
      privateKeySeed: seedA,
      deletedAt: clock.nowUtcMs(),
      expiresAt: post.expiresAt + 86400000,
    );
    await a.repo.applyTombstone(tomb);
    await a.transport.connectTo(b.transport);
    await pumpUntil(() async => (await b.repo.getPostById(post.id))?.deleted == true, 'B deleted');
    await pumpUntil(() async => a.engine.activeSessionCount == 0 && b.engine.activeSessionCount == 0, 'AB2 closed');

    await b.transport.connectTo(c.transport);
    await pumpUntil(() async => (await c.repo.getPostById(post.id))?.deleted == true, 'C deleted');

    expect(
      await c.repo.getFeedItems(ownAuthorKeyBase64: base64Encode(pubA)),
      isEmpty,
    );

    await a.close();
    await b.close();
    await c.close();
  });

  test('unsupported newer protocol version triggers graceful close (FR-7.4)', () async {
    final clock = const SystemClock();
    final crypto = CryptoService();
    final a = _TestPeer(name: 'A2', clock: clock, crypto: crypto);
    final b = _TestPeer(name: 'B2', clock: clock, crypto: crypto);

    await a.engine.start();
    await b.engine.start();
    await a.transport.connectTo(b.transport);

    // Inject unsupported version HELLO from B to A.
    final futureMsg = utf8.encode(jsonEncode({'t': 'HELLO', 'v': 99}));
    await b.transport.sendBytes(a.transport.id, Uint8List.fromList(futureMsg));
    await pumpUntil(() async => a.engine.activeSessionCount == 0, 'version close');

    await a.close();
    await b.close();
  });
}
