import '../../posts/domain/post_models.dart';

/// Abstract local notification service (FR-10, FR-13.9).
abstract interface class NotificationService {
  Future<void> initialize({void Function(String postId)? onTapPost});

  Future<void> showPostNotification(PostRecord post);

  Future<void> showHelpReactionNotification({
    required PostRecord post,
    required String reactorName,
  });

  Future<void> showBackgroundReminder();
}
