import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_clock.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../identity/domain/crypto_service.dart';
import '../../posts/domain/post_models.dart';
import 'reaction_models.dart';

/// Validates incoming signed reaction records (FR-13.2, FR-13.4, FR-13.7, FR-13.8).
class ReactionValidator {
  ReactionValidator({
    required CryptoService crypto,
    required AppClock clock,
  })  : _crypto = crypto,
        _clock = clock;

  final CryptoService _crypto;
  final AppClock _clock;

  Future<bool> validateIncoming({
    required ReactionRecord reaction,
    required int rawByteLength,
    required PostRecord? targetPost,
    required bool isReactorBlocked,
    required int currentReactionCountForPost,
    ReactionRecord? existingFromSameReactor,
  }) async {
    // Size cap (FR-13.2)
    if (rawByteLength > AppConstants.maxReactionRecordBytes) return false;
    if (reaction.protocolVersion != AppConstants.protocolVersion) return false;
    if (!UuidValidator.isValidV4(reaction.postId)) return false;
    if (reaction.reactorKey.length != AppConstants.ed25519PublicKeyLength ||
        reaction.signature.length != AppConstants.ed25519SignatureLength) {
      return false;
    }

    // Must target a verified, non-expired post already held locally (FR-13.7)
    if (targetPost == null || targetPost.deleted) return false;
    final nowMs = _clock.nowUtcMs();
    if (targetPost.isExpiredAt(nowMs, grace: AppConstants.expiryGracePeriod)) {
      return false;
    }

    // Reject blocked authors
    if (isReactorBlocked) return false;

    // Future-dated check (§5.3)
    if (reaction.createdAt >
        nowMs + AppConstants.clockFutureTolerance.inMilliseconds) {
      return false;
    }

    // Category / author restrictions (FR-13 table, FR-13.4)
    if (reaction.type == ReactionType.iCanHelp &&
        !targetPost.category.allowsICanHelp) {
      return false;
    }
    if (reaction.type == ReactionType.resolved &&
        !CryptoService.bytesEqual(reaction.reactorKey, targetPost.authorKey)) {
      return false;
    }

    // LWW check (FR-13.3): older records are discarded
    if (existingFromSameReactor != null &&
        !reaction.winsOver(existingFromSameReactor)) {
      return false;
    }

    // Per-post reaction storage cap (FR-13.8)
    if (existingFromSameReactor == null &&
        currentReactionCountForPost >= AppConstants.maxReactionsPerPost) {
      return false;
    }

    // Verify Ed25519 signature
    return _crypto.verifyReaction(reaction);
  }
}
