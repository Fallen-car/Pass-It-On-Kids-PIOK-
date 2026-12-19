import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Posts table (SRS §5.1 + §3.12 data additions).
@TableIndex(name: 'idx_posts_expires_at', columns: {#expiresAt})
@TableIndex(name: 'idx_posts_urgent_created', columns: {#urgent, #createdAt})
@TableIndex(name: 'idx_posts_author_key', columns: {#authorKey})
class Posts extends Table {
  TextColumn get id => text()();
  IntColumn get protocolVersion => integer().withDefault(const Constant(1))();
  TextColumn get authorKey => text()(); // base64 32-byte Ed25519 pubkey
  TextColumn get authorName => text()();
  IntColumn get category => integer()(); // 0 notice, 1 lost&found, 2 alert, 3 help
  TextColumn get title => text().nullable()();
  TextColumn get body => text()();
  BoolColumn get urgent => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()(); // UTC ms
  IntColumn get expiresAt => integer()(); // UTC ms
  BlobColumn get signature => blob()(); // 64 bytes
  IntColumn get receivedAt => integer()(); // local UTC ms
  IntColumn get source => integer()(); // 0 own, 1 received
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  // Photo attachment metadata (FR-12)
  BlobColumn get imageHash => blob().nullable()(); // 32-byte SHA-256
  BlobColumn get imageThumb => blob().nullable()();
  IntColumn get imageW => integer().nullable()();
  IntColumn get imageH => integer().nullable()();
  TextColumn get imageMime => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Signed deletion tombstones table (FR-4).
@TableIndex(name: 'idx_tombstones_expires_at', columns: {#expiresAt})
class Tombstones extends Table {
  TextColumn get postId => text()();
  IntColumn get protocolVersion => integer().withDefault(const Constant(1))();
  TextColumn get authorKey => text()(); // base64
  IntColumn get deletedAt => integer()();
  IntColumn get expiresAt => integer()(); // original expiry + 24h
  BlobColumn get signature => blob()();

  @override
  Set<Column> get primaryKey => {postId};
}

/// Authors table for blocked / trusted / collision tracking (FR-9, FR-15).
class Authors extends Table {
  TextColumn get authorKey => text()(); // base64
  TextColumn get lastKnownName => text()();
  BoolColumn get blocked => boolean().withDefault(const Constant(false))();
  BoolColumn get trusted => boolean().withDefault(const Constant(false))();
  IntColumn get hiddenPostCount => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {authorKey};
}

/// Reactions table (FR-13).
@TableIndex(name: 'idx_reactions_post_id', columns: {#postId})
class Reactions extends Table {
  TextColumn get postId => text()();
  TextColumn get reactorKey => text()(); // base64
  IntColumn get protocolVersion => integer().withDefault(const Constant(1))();
  TextColumn get type => text()(); // noted, helpful, i_can_help, resolved, none
  IntColumn get createdAt => integer()();
  BlobColumn get signature => blob()();

  @override
  Set<Column> get primaryKey => {postId, reactorKey};
}

/// Full-image blobs stored on disk, tracked here by SHA-256 hash (FR-12).
class Images extends Table {
  TextColumn get hashHex => text()();
  TextColumn get path => text()();
  IntColumn get size => integer()();
  IntColumn get lastUsedAt => integer()();
  TextColumn get state => text()(); // missing, requested, stored

  @override
  Set<Column> get primaryKey => {hashHex};
}

/// Sync diagnostics log table (FR-7.9).
class SyncLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId => text()();
  IntColumn get startedAt => integer()();
  TextColumn get peerToken => text()();
  IntColumn get postsSent => integer().withDefault(const Constant(0))();
  IntColumn get postsReceived => integer().withDefault(const Constant(0))();
  IntColumn get dropped => integer().withDefault(const Constant(0))();
  TextColumn get outcome => text()();
}

/// Tracks notified post IDs to guarantee never notifying twice (FR-10.5).
class NotifiedPosts extends Table {
  TextColumn get postId => text()();
  IntColumn get notifiedAt => integer()();

  @override
  Set<Column> get primaryKey => {postId};
}

/// Tracks last "I can help" notification timestamp per post (FR-13.9).
class HelpNotifyThrottles extends Table {
  TextColumn get postId => text()();
  IntColumn get lastNotifiedAt => integer()();

  @override
  Set<Column> get primaryKey => {postId};
}

/// Key-value settings table.
class SettingsKv extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Posts,
    Tombstones,
    Authors,
    Reactions,
    Images,
    SyncLogs,
    NotifiedPosts,
    HelpNotifyThrottles,
    SettingsKv,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          // Schema migrations for future versions go here (NFR-12).
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'pass_it_on.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
