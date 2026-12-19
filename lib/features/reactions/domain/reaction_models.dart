import 'dart:convert';
import 'dart:typed_data';

import '../../../core/utils/canonical_encoder.dart';

/// Reaction types defined in FR-13.
enum ReactionType {
  none('none', 'None'),
  noted('noted', 'Noted'),
  helpful('helpful', 'Helpful'),
  iCanHelp('i_can_help', 'I can help'),
  resolved('resolved', 'Resolved');

  const ReactionType(this.wireName, this.label);
  final String wireName;
  final String label;

  static ReactionType? fromWireName(String name) {
    for (final t in values) {
      if (t.wireName == name) return t;
    }
    return null;
  }
}

/// Signed reaction record (FR-13.2).
class ReactionRecord {
  const ReactionRecord({
    required this.postId,
    required this.protocolVersion,
    required this.reactorKey,
    required this.type,
    required this.createdAt,
    required this.signature,
  });

  final String postId;
  final int protocolVersion;
  final Uint8List reactorKey;
  final ReactionType type;
  final int createdAt;
  final Uint8List signature;

  String get reactorKeyBase64 => base64Encode(reactorKey);

  Uint8List canonicalPayloadBytes() => CanonicalEncoder.reactionPayloadBytes(
        protocolVersion: protocolVersion,
        postId: postId,
        reactorKey: reactorKey,
        typeWireName: type.wireName,
        createdAt: createdAt,
      );

  Map<String, dynamic> toWireJson() => {
        'v': protocolVersion,
        'post': postId,
        'reactor': base64Encode(reactorKey),
        'type': type.wireName,
        'created': createdAt,
        'sig': base64Encode(signature),
      };

  static ReactionRecord fromWireJson(Map<String, dynamic> json) {
    final v = json['v'];
    final postId = json['post'];
    final reactorB64 = json['reactor'];
    final typeName = json['type'];
    final created = json['created'];
    final sigB64 = json['sig'];
    if (v is! int ||
        postId is! String ||
        reactorB64 is! String ||
        typeName is! String ||
        created is! int ||
        sigB64 is! String) {
      throw const FormatException('Invalid reaction wire record fields');
    }
    final type = ReactionType.fromWireName(typeName);
    if (type == null) {
      throw FormatException('Unknown reaction type: $typeName');
    }
    return ReactionRecord(
      postId: postId,
      protocolVersion: v,
      reactorKey: base64Decode(reactorB64),
      type: type,
      createdAt: created,
      signature: base64Decode(sigB64),
    );
  }

  /// Compares whether [this] wins over [other] per FR-13.3:
  /// latest `createdAt` wins; ties broken by lower signature bytes.
  bool winsOver(ReactionRecord other) {
    if (createdAt != other.createdAt) {
      return createdAt > other.createdAt;
    }
    final len = signature.length < other.signature.length
        ? signature.length
        : other.signature.length;
    for (var i = 0; i < len; i++) {
      if (signature[i] != other.signature[i]) {
        return signature[i] < other.signature[i];
      }
    }
    return signature.length < other.signature.length;
  }
}
