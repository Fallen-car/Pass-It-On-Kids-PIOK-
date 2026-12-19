import 'dart:convert';
import 'dart:typed_data';

/// Canonical byte encoding for signing and wire transport (FR-8.1, FR-12.4, FR-13.2).
///
/// Uses explicit fixed field ordering with no whitespace and UTF-8 encoding so
/// every device derives identical bytes regardless of Map iteration order.
abstract final class CanonicalEncoder {
  /// Builds the canonical unsigned payload bytes for a post.
  static Uint8List postPayloadBytes({
    required int protocolVersion,
    required String id,
    required Uint8List authorKey,
    required String authorName,
    required int categoryCode,
    required String? title,
    required String body,
    required bool urgent,
    required int createdAt,
    required int expiresAt,
    Uint8List? imageHash,
    int? imageWidth,
    int? imageHeight,
    String? imageMime,
    Uint8List? imageThumb,
  }) {
    final buf = StringBuffer()
      ..write('{"v":')
      ..write(protocolVersion)
      ..write(',"id":')
      ..write(jsonEncode(id))
      ..write(',"author":')
      ..write(jsonEncode(base64Encode(authorKey)))
      ..write(',"name":')
      ..write(jsonEncode(authorName))
      ..write(',"cat":')
      ..write(categoryCode)
      ..write(',"title":')
      ..write(title == null ? 'null' : jsonEncode(title))
      ..write(',"body":')
      ..write(jsonEncode(body))
      ..write(',"urgent":')
      ..write(urgent ? 'true' : 'false');

    if (imageHash != null) {
      buf
        ..write(',"image":{"hash":')
        ..write(jsonEncode(base64Encode(imageHash)))
        ..write(',"w":')
        ..write(imageWidth ?? 0)
        ..write(',"h":')
        ..write(imageHeight ?? 0)
        ..write(',"mime":')
        ..write(jsonEncode(imageMime ?? 'image/jpeg'))
        ..write(',"thumb":')
        ..write(jsonEncode(base64Encode(imageThumb ?? Uint8List(0))))
        ..write('}');
    }

    buf
      ..write(',"created":')
      ..write(createdAt)
      ..write(',"expires":')
      ..write(expiresAt)
      ..write('}');

    return Uint8List.fromList(utf8.encode(buf.toString()));
  }

  /// Builds the canonical unsigned payload bytes for a deletion tombstone (FR-4.1, FR-4.3).
  static Uint8List tombstonePayloadBytes({
    required int protocolVersion,
    required String postId,
    required Uint8List authorKey,
    required int deletedAt,
    required int expiresAt,
  }) {
    final buf = StringBuffer()
      ..write('{"v":')
      ..write(protocolVersion)
      ..write(',"type":"tombstone","post":')
      ..write(jsonEncode(postId))
      ..write(',"author":')
      ..write(jsonEncode(base64Encode(authorKey)))
      ..write(',"deleted":')
      ..write(deletedAt)
      ..write(',"expires":')
      ..write(expiresAt)
      ..write('}');
    return Uint8List.fromList(utf8.encode(buf.toString()));
  }

  /// Builds the canonical unsigned payload bytes for a reaction record (FR-13.2).
  static Uint8List reactionPayloadBytes({
    required int protocolVersion,
    required String postId,
    required Uint8List reactorKey,
    required String typeWireName,
    required int createdAt,
  }) {
    final buf = StringBuffer()
      ..write('{"v":')
      ..write(protocolVersion)
      ..write(',"post":')
      ..write(jsonEncode(postId))
      ..write(',"reactor":')
      ..write(jsonEncode(base64Encode(reactorKey)))
      ..write(',"type":')
      ..write(jsonEncode(typeWireName))
      ..write(',"created":')
      ..write(createdAt)
      ..write('}');
    return Uint8List.fromList(utf8.encode(buf.toString()));
  }

  /// Computes a deterministic 64-bit FNV-1a hex digest over sorted `(reactorKeyB64, createdAt)` pairs (FR-13.6).
  static String computeReactionDigest(List<(String, int)> pairs) {
    final sorted = List<(String, int)>.from(pairs)
      ..sort((a, b) {
        final c = a.$1.compareTo(b.$1);
        return c != 0 ? c : a.$2.compareTo(b.$2);
      });

    // FNV-1a 64-bit using BigInt for exact 64-bit overflow behavior across all platforms.
    final fnvPrime = BigInt.parse('1099511628211');
    final mask64 = BigInt.parse('ffffffffffffffff', radix: 16);
    var hash = BigInt.parse('cbf29ce484222325', radix: 16);

    for (final (key, ts) in sorted) {
      final bytes = utf8.encode('$key:$ts;');
      for (final b in bytes) {
        hash = ((hash ^ BigInt.from(b)) * fnvPrime) & mask64;
      }
    }
    return hash.toRadixString(16).padLeft(16, '0');
  }
}
