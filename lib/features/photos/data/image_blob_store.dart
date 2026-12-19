import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_clock.dart';
import '../../identity/domain/crypto_service.dart';
import '../../posts/data/app_database.dart';

/// Stores verified full-image blobs in the app's private files dir keyed by SHA-256 (FR-12.5, FR-12.9).
class ImageBlobStore {
  ImageBlobStore({
    required Directory baseDir,
    required AppDatabase db,
    required CryptoService crypto,
    required AppClock clock,
  })  : _baseDir = baseDir,
        _db = db,
        _crypto = crypto,
        _clock = clock;

  final Directory _baseDir;
  final AppDatabase _db;
  final CryptoService _crypto;
  final AppClock _clock;

  Future<Directory> _ensureDir() async {
    final dir = Directory(p.join(_baseDir.path, 'images'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _hashToHex(Uint8List hash) =>
      hash.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// Stores [bytes] ONLY if its SHA-256 matches [expectedHashHex].
  /// Returns the file path if accepted, or `null` if hash verification fails (FR-12.5).
  Future<String?> storeVerifiedBlob({
    required String expectedHashHex,
    required Uint8List bytes,
  }) async {
    final actualHash = await _crypto.sha256Bytes(bytes);
    final actualHex = _hashToHex(actualHash);
    if (actualHex != expectedHashHex.toLowerCase()) {
      return null;
    }

    final dir = await _ensureDir();
    final file = File(p.join(dir.path, '$actualHex.bin'));
    await file.writeAsBytes(bytes, flush: true);

    await _db.into(_db.images).insertOnConflictUpdate(
          ImagesCompanion.insert(
            hashHex: actualHex,
            path: file.path,
            size: bytes.length,
            lastUsedAt: _clock.nowUtcMs(),
            state: 'stored',
          ),
        );

    await evictIfOverCap();
    return file.path;
  }

  /// Reads raw bytes for a stored image blob and updates its `lastUsedAt` timestamp.
  Future<Uint8List?> readBlob(String hashHex) async {
    final row = await (_db.select(_db.images)
          ..where((t) =>
              t.hashHex.equals(hashHex.toLowerCase()) &
              t.state.equals('stored')))
        .getSingleOrNull();
    if (row == null || row.path.isEmpty) return null;
    final file = File(row.path);
    if (!await file.exists()) return null;

    await (_db.update(_db.images)..where((t) => t.hashHex.equals(row.hashHex)))
        .write(ImagesCompanion(lastUsedAt: Value(_clock.nowUtcMs())));

    return file.readAsBytes();
  }

  /// Enforces the 150 MB full-image cap by evicting oldest blobs first (FR-12.9).
  /// Text and thumbnails remain intact in the `posts` table.
  Future<int> evictIfOverCap({int? capBytes}) async {
    final limit = capBytes ?? AppConstants.maxTotalImageStorageBytes;
    final stored = await (_db.select(_db.images)
          ..where((t) => t.state.equals('stored'))
          ..orderBy([(t) => OrderingTerm.asc(t.lastUsedAt)]))
        .get();

    var totalBytes = 0;
    for (final s in stored) {
      totalBytes += s.size;
    }
    var evicted = 0;
    for (final row in stored) {
      if (totalBytes <= limit) break;
      if (row.path.isNotEmpty) {
        final f = File(row.path);
        if (await f.exists()) {
          try {
            await f.delete();
          } catch (_) {}
        }
      }
      await (_db.update(_db.images)..where((t) => t.hashHex.equals(row.hashHex)))
          .write(
        const ImagesCompanion(
          path: Value(''),
          size: Value(0),
          state: Value('missing'),
        ),
      );
      totalBytes -= row.size;
      evicted++;
    }
    return evicted;
  }
}
