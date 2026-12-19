import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_clock.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../identity/domain/crypto_service.dart';
import 'post_models.dart';

/// Rejection reasons returned by [PostValidator] in exact FR-8.3 order.
enum PostValidationFailure {
  sizeLimitExceeded,
  fieldLimitExceeded,
  unsupportedProtocolVersion,
  invalidIdFormat,
  duplicate,
  futureDated,
  expiredOrTtlExceeded,
  authorBlocked,
  invalidSignature,
  authorActiveCapExceeded,
  alertDailyLimitExceeded,
}

class PostValidationResult {
  const PostValidationResult.valid() : failure = null;
  const PostValidationResult.rejected(this.failure);

  final PostValidationFailure? failure;
  bool get isValid => failure == null;
}

/// Executes the strict FR-8.3 validation pipeline and stops at the first failure.
class PostValidator {
  PostValidator({
    required CryptoService crypto,
    required AppClock clock,
  })  : _crypto = crypto,
        _clock = clock;

  final CryptoService _crypto;
  final AppClock _clock;

  /// Validates an incoming [post] given its serialized [rawByteLength] and local state checks.
  Future<PostValidationResult> validateIncoming({
    required PostRecord post,
    required int rawByteLength,
    required bool isDuplicateOrTombstoned,
    required bool isAuthorBlocked,
    required int authorActivePostCount,
    required int authorRecentAlertCount24h,
  }) async {
    // 1. Size limits (FR-7.6, FR-12.10)
    final maxSize = post.image != null
        ? AppConstants.maxPostWithPhotoRecordBytes
        : AppConstants.maxPostTextRecordBytes;
    if (rawByteLength > maxSize) {
      return const PostValidationResult.rejected(
        PostValidationFailure.sizeLimitExceeded,
      );
    }
    if (post.image != null) {
      if (post.image!.hash.length != AppConstants.sha256Length ||
          post.image!.thumbBytes.length > AppConstants.thumbMaxBytes) {
        return const PostValidationResult.rejected(
          PostValidationFailure.sizeLimitExceeded,
        );
      }
    }

    // 2. Field limits (FR-1.3, FR-2.1, FR-2.2)
    if (post.authorName.trim().length < AppConstants.minDisplayNameLength ||
        post.authorName.length > AppConstants.maxDisplayNameLength ||
        post.body.trim().length < AppConstants.minBodyLength ||
        post.body.length > AppConstants.maxBodyLength ||
        (post.title != null && post.title!.length > AppConstants.maxTitleLength) ||
        post.authorKey.length != AppConstants.ed25519PublicKeyLength ||
        post.signature.length != AppConstants.ed25519SignatureLength) {
      return const PostValidationResult.rejected(
        PostValidationFailure.fieldLimitExceeded,
      );
    }

    // 3. Protocol version (FR-7.4)
    if (post.protocolVersion != AppConstants.protocolVersion) {
      return const PostValidationResult.rejected(
        PostValidationFailure.unsupportedProtocolVersion,
      );
    }

    // 4. ID format (UUID v4) (FR-2.4)
    if (!UuidValidator.isValidV4(post.id)) {
      return const PostValidationResult.rejected(
        PostValidationFailure.invalidIdFormat,
      );
    }

    // 5. Duplicate check (idempotent) (FR-7.2)
    if (isDuplicateOrTombstoned) {
      return const PostValidationResult.rejected(
        PostValidationFailure.duplicate,
      );
    }

    // 6. createdAt not more than 5 minutes in the future (§5.3)
    final nowMs = _clock.nowUtcMs();
    if (post.createdAt > nowMs + AppConstants.clockFutureTolerance.inMilliseconds) {
      return const PostValidationResult.rejected(
        PostValidationFailure.futureDated,
      );
    }

    // 7. TTL limits (not already expired w/ 2m grace, and TTL <= max for category) (FR-5.4, FR-2.3)
    if (post.expiresAt <= post.createdAt) {
      return const PostValidationResult.rejected(
        PostValidationFailure.expiredOrTtlExceeded,
      );
    }
    if (post.isExpiredAt(nowMs, grace: AppConstants.expiryGracePeriod)) {
      return const PostValidationResult.rejected(
        PostValidationFailure.expiredOrTtlExceeded,
      );
    }
    final ttlMs = post.expiresAt - post.createdAt;
    if (ttlMs > post.category.maxTtl.inMilliseconds) {
      return const PostValidationResult.rejected(
        PostValidationFailure.expiredOrTtlExceeded,
      );
    }

    // 8. Author not blocked (FR-9.2)
    if (isAuthorBlocked) {
      return const PostValidationResult.rejected(
        PostValidationFailure.authorBlocked,
      );
    }

    // Anti-spam author limits (FR-9.4, FR-15.2)
    if (authorActivePostCount >= AppConstants.maxActivePostsPerAuthor) {
      return const PostValidationResult.rejected(
        PostValidationFailure.authorActiveCapExceeded,
      );
    }
    if (post.category == PostCategory.alert &&
        authorRecentAlertCount24h >= AppConstants.maxAlertsPerAuthorPer24h) {
      return const PostValidationResult.rejected(
        PostValidationFailure.alertDailyLimitExceeded,
      );
    }

    // 9. Signature verification (FR-8.2, SEC-2)
    final validSig = await _crypto.verifyPost(post);
    if (!validSig) {
      return const PostValidationResult.rejected(
        PostValidationFailure.invalidSignature,
      );
    }

    return const PostValidationResult.valid();
  }

  /// Validates a deletion tombstone against the original post's author key (FR-4.3).
  Future<bool> validateTombstone({
    required TombstoneRecord tombstone,
    PostRecord? originalPost,
  }) async {
    if (tombstone.protocolVersion != AppConstants.protocolVersion) return false;
    if (!UuidValidator.isValidV4(tombstone.postId)) return false;
    if (tombstone.authorKey.length != AppConstants.ed25519PublicKeyLength ||
        tombstone.signature.length != AppConstants.ed25519SignatureLength) {
      return false;
    }
    if (originalPost != null &&
        !CryptoService.bytesEqual(tombstone.authorKey, originalPost.authorKey)) {
      return false;
    }
    return _crypto.verifyTombstone(tombstone);
  }
}
