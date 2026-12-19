import 'dart:convert';
import 'dart:typed_data';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/canonical_encoder.dart';

/// Post categories defined in FR-2.2.
enum PostCategory {
  notice(0, 'Notice'),
  lostAndFound(1, 'Lost & Found'),
  alert(2, 'Alert'),
  help(3, 'Help');

  const PostCategory(this.code, this.label);
  final int code;
  final String label;

  static PostCategory? fromCode(int code) {
    for (final c in values) {
      if (c.code == code) return c;
    }
    return null;
  }

  /// Whether Alert TTL cap (48h) applies instead of general 14d cap (FR-2.3).
  Duration get maxTtl =>
      this == PostCategory.alert ? AppConstants.maxAlertTtl : AppConstants.maxPostTtl;

  /// Whether "I can help" reaction is allowed (FR-13 table).
  bool get allowsICanHelp =>
      this == PostCategory.help || this == PostCategory.lostAndFound;
}

/// Optional photo metadata embedded inside a signed post record (FR-12.4).
class PostImageMeta {
  const PostImageMeta({
    required this.hash,
    required this.width,
    required this.height,
    required this.mime,
    required this.thumbBytes,
  });

  /// 32-byte SHA-256 digest of the full image blob.
  final Uint8List hash;
  final int width;
  final int height;
  final String mime;

  /// Compressed thumbnail bytes (max 256px, max 24 KB).
  final Uint8List thumbBytes;

  String get hashBase64 => base64Encode(hash);
  String get hashHex =>
      hash.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

/// Source of a post record in the local database (SRS §5.1).
enum PostSource {
  own(0),
  received(1);

  const PostSource(this.code);
  final int code;

  static PostSource fromCode(int code) =>
      code == 0 ? PostSource.own : PostSource.received;
}

/// Full signed post domain model (FR-2, FR-3, FR-8, FR-12).
class PostRecord {
  const PostRecord({
    required this.id,
    required this.protocolVersion,
    required this.authorKey,
    required this.authorName,
    required this.category,
    this.title,
    required this.body,
    required this.urgent,
    required this.createdAt,
    required this.expiresAt,
    required this.signature,
    required this.receivedAt,
    required this.source,
    this.hidden = false,
    this.deleted = false,
    this.image,
  });

  final String id;
  final int protocolVersion;
  final Uint8List authorKey;
  final String authorName;
  final PostCategory category;
  final String? title;
  final String body;
  final bool urgent;
  final int createdAt;
  final int expiresAt;
  final Uint8List signature;
  final int receivedAt;
  final PostSource source;
  final bool hidden;
  final bool deleted;
  final PostImageMeta? image;

  String get authorKeyBase64 => base64Encode(authorKey);

  bool isExpiredAt(int nowUtcMs, {Duration grace = Duration.zero}) =>
      nowUtcMs > expiresAt + grace.inMilliseconds;

  /// Canonical bytes that were signed by the author (FR-8.1, FR-12.4).
  Uint8List canonicalPayloadBytes() => CanonicalEncoder.postPayloadBytes(
        protocolVersion: protocolVersion,
        id: id,
        authorKey: authorKey,
        authorName: authorName,
        categoryCode: category.code,
        title: title,
        body: body,
        urgent: urgent,
        createdAt: createdAt,
        expiresAt: expiresAt,
        imageHash: image?.hash,
        imageWidth: image?.width,
        imageHeight: image?.height,
        imageMime: image?.mime,
        imageThumb: image?.thumbBytes,
      );

  /// Serializes this post for wire transfer over sync (SRS §5.2, §11).
  Map<String, dynamic> toWireJson() {
    final map = <String, dynamic>{
      'v': protocolVersion,
      'id': id,
      'author': base64Encode(authorKey),
      'name': authorName,
      'cat': category.code,
      'title': title,
      'body': body,
      'urgent': urgent,
      'created': createdAt,
      'expires': expiresAt,
      'sig': base64Encode(signature),
    };
    if (image != null) {
      map['image'] = {
        'hash': base64Encode(image!.hash),
        'w': image!.width,
        'h': image!.height,
        'mime': image!.mime,
        'thumb': base64Encode(image!.thumbBytes),
      };
    }
    return map;
  }

  /// Parses a post from wire JSON; throws [FormatException] on missing/bad fields.
  static PostRecord fromWireJson(Map<String, dynamic> json, {required int receivedAt}) {
    final v = json['v'];
    final id = json['id'];
    final authorB64 = json['author'];
    final name = json['name'];
    final catCode = json['cat'];
    final title = json['title'];
    final body = json['body'];
    final urgent = json['urgent'];
    final created = json['created'];
    final expires = json['expires'];
    final sigB64 = json['sig'];

    if (v is! int ||
        id is! String ||
        authorB64 is! String ||
        name is! String ||
        catCode is! int ||
        (title != null && title is! String) ||
        body is! String ||
        urgent is! bool ||
        created is! int ||
        expires is! int ||
        sigB64 is! String) {
      throw const FormatException('Invalid post wire record fields');
    }

    final category = PostCategory.fromCode(catCode);
    if (category == null) {
      throw FormatException('Unknown post category code: $catCode');
    }

    PostImageMeta? image;
    final rawImage = json['image'];
    if (rawImage != null) {
      if (rawImage is! Map<String, dynamic>) {
        throw const FormatException('Invalid image metadata object');
      }
      final hashB64 = rawImage['hash'];
      final w = rawImage['w'];
      final h = rawImage['h'];
      final mime = rawImage['mime'];
      final thumbB64 = rawImage['thumb'];
      if (hashB64 is! String ||
          w is! int ||
          h is! int ||
          mime is! String ||
          thumbB64 is! String) {
        throw const FormatException('Invalid image metadata fields');
      }
      image = PostImageMeta(
        hash: base64Decode(hashB64),
        width: w,
        height: h,
        mime: mime,
        thumbBytes: base64Decode(thumbB64),
      );
    }

    return PostRecord(
      id: id,
      protocolVersion: v,
      authorKey: base64Decode(authorB64),
      authorName: name,
      category: category,
      title: title as String?,
      body: body,
      urgent: urgent,
      createdAt: created,
      expiresAt: expires,
      signature: base64Decode(sigB64),
      receivedAt: receivedAt,
      source: PostSource.received,
      image: image,
    );
  }

  /// First line summary used in cards/notifications.
  String get displayTitle {
    final t = title?.trim();
    if (t != null && t.isNotEmpty) return t;
    final firstLine = body.split('\n').first.trim();
    return firstLine.length > 60 ? '${firstLine.substring(0, 60)}…' : firstLine;
  }
}

/// Signed deletion tombstone record (FR-4.1 – FR-4.5).
class TombstoneRecord {
  const TombstoneRecord({
    required this.postId,
    required this.protocolVersion,
    required this.authorKey,
    required this.deletedAt,
    required this.expiresAt,
    required this.signature,
  });

  final String postId;
  final int protocolVersion;
  final Uint8List authorKey;
  final int deletedAt;

  /// Original post expiry + 24 hours retention target (FR-4.5).
  final int expiresAt;
  final Uint8List signature;

  Uint8List canonicalPayloadBytes() => CanonicalEncoder.tombstonePayloadBytes(
        protocolVersion: protocolVersion,
        postId: postId,
        authorKey: authorKey,
        deletedAt: deletedAt,
        expiresAt: expiresAt,
      );

  Map<String, dynamic> toWireJson() => {
        'v': protocolVersion,
        'type': 'tombstone',
        'post': postId,
        'author': base64Encode(authorKey),
        'deleted': deletedAt,
        'expires': expiresAt,
        'sig': base64Encode(signature),
      };

  static TombstoneRecord fromWireJson(Map<String, dynamic> json) {
    final v = json['v'];
    final postId = json['post'];
    final authorB64 = json['author'];
    final deletedAt = json['deleted'];
    final expiresAt = json['expires'];
    final sigB64 = json['sig'];
    if (v is! int ||
        postId is! String ||
        authorB64 is! String ||
        deletedAt is! int ||
        expiresAt is! int ||
        sigB64 is! String) {
      throw const FormatException('Invalid tombstone wire record fields');
    }
    return TombstoneRecord(
      postId: postId,
      protocolVersion: v,
      authorKey: base64Decode(authorB64),
      deletedAt: deletedAt,
      expiresAt: expiresAt,
      signature: base64Decode(sigB64),
    );
  }
}

/// Author reputation / block / trust state (SRS §5.1, FR-9, FR-15).
class AuthorRecord {
  const AuthorRecord({
    required this.authorKey,
    required this.lastKnownName,
    this.blocked = false,
    this.trusted = false,
    this.hiddenPostCount = 0,
  });

  final Uint8List authorKey;
  final String lastKnownName;
  final bool blocked;
  final bool trusted;
  final int hiddenPostCount;

  String get keyBase64 => base64Encode(authorKey);
}

/// Enriched post item for the feed UI (includes derived flags).
class FeedPostItem {
  const FeedPostItem({
    required this.post,
    required this.fingerprint,
    required this.isOwnPost,
    required this.isTrustedAuthor,
    required this.hasNameCollision,
    required this.isResolved,
    this.reactionCounts = const {},
    this.myReaction,
    this.fullImagePath,
  });

  final PostRecord post;
  final String fingerprint;
  final bool isOwnPost;
  final bool isTrustedAuthor;
  final bool hasNameCollision;
  final bool isResolved;
  final Map<String, int> reactionCounts;
  final String? myReaction;
  final String? fullImagePath;

  /// Pinned if urgent and NOT resolved (FR-3.2, FR-13.4).
  bool get isPinned =>
      (post.urgent || post.category == PostCategory.alert) && !isResolved;
}
