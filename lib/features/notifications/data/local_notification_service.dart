import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../core/constants/app_constants.dart';
import '../../posts/data/post_repository.dart';
import '../../posts/domain/post_models.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/notification_service.dart';

/// `flutter_local_notifications` implementation with Alert & general channels,
/// dedup per post ID, category mute checks, and `i_can_help` throttling (FR-10, FR-13.9).
class LocalNotificationService implements NotificationService {
  LocalNotificationService({
    required PostRepository postRepository,
    required AppSettings Function() settingsProvider,
    FlutterLocalNotificationsPlugin? plugin,
  })  : _posts = postRepository,
        _settingsProvider = settingsProvider,
        _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final PostRepository _posts;
  final AppSettings Function() _settingsProvider;
  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize({void Function(String postId)? onTapPost}) async {
    if (_initialized || !(Platform.isAndroid || Platform.isIOS)) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty && payload != 'bg_reminder') {
          onTapPost?.call(payload);
        }
      },
    );

    if (Platform.isAndroid) {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          AppConstants.alertChannelId,
          AppConstants.alertChannelName,
          description: AppConstants.alertChannelDescription,
          importance: Importance.high,
        ),
      );
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          AppConstants.defaultChannelId,
          AppConstants.defaultChannelName,
          description: AppConstants.defaultChannelDescription,
          importance: Importance.defaultImportance,
        ),
      );
    }
    _initialized = true;
  }

  @override
  Future<void> showPostNotification(PostRecord post) async {
    final settings = _settingsProvider();
    if (!settings.shouldNotifyCategory(post.category.code)) return;

    // Never notify twice for the same post ID (FR-10.5).
    if (await _posts.hasNotifiedPost(post.id)) return;
    await _posts.markPostNotified(post.id);

    if (!_initialized) return;

    final isAlert = post.category == PostCategory.alert;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        isAlert ? AppConstants.alertChannelId : AppConstants.defaultChannelId,
        isAlert ? AppConstants.alertChannelName : AppConstants.defaultChannelName,
        channelDescription: isAlert
            ? AppConstants.alertChannelDescription
            : AppConstants.defaultChannelDescription,
        importance: isAlert ? Importance.high : Importance.defaultImportance,
        priority: isAlert ? Priority.high : Priority.defaultPriority,
      ),
    );

    await _plugin.show(
      id: post.id.hashCode & 0x7fffffff,
      title: isAlert ? 'ALERT: ${post.displayTitle}' : post.displayTitle,
      body: '${post.authorName}: ${post.body}',
      notificationDetails: details,
      payload: post.id,
    );
  }

  @override
  Future<void> showHelpReactionNotification({
    required PostRecord post,
    required String reactorName,
  }) async {
    final settings = _settingsProvider();
    if (!settings.notifyICanHelp) return;

    // Throttle to at most once per post per hour (FR-13.9).
    if (!await _posts.canNotifyHelpReaction(post.id)) return;
    await _posts.markHelpReactionNotified(post.id);

    if (!_initialized) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        AppConstants.defaultChannelId,
        AppConstants.defaultChannelName,
        channelDescription: AppConstants.defaultChannelDescription,
        importance: Importance.defaultImportance,
      ),
    );

    await _plugin.show(
      id: ('help_${post.id}').hashCode & 0x7fffffff,
      title: 'Someone can help with "${post.displayTitle}"',
      body: '$reactorName responded "I can help".',
      notificationDetails: details,
      payload: post.id,
    );
  }

  @override
  Future<void> showBackgroundReminder() async {
    if (!_initialized) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        AppConstants.defaultChannelId,
        AppConstants.defaultChannelName,
        channelDescription: AppConstants.defaultChannelDescription,
        importance: Importance.low,
      ),
    );
    await _plugin.show(
      id: 990001,
      title: 'Pass It On is sharing in the background',
      body: 'Open Settings anytime if you want to pause background sharing.',
      notificationDetails: details,
      payload: 'bg_reminder',
    );
  }
}

/// No-op notification service for tests.
class NoopNotificationService implements NotificationService {
  final List<PostRecord> shownPosts = [];
  final List<String> shownHelpFor = [];

  @override
  Future<void> initialize({void Function(String postId)? onTapPost}) async {}

  @override
  Future<void> showPostNotification(PostRecord post) async {
    shownPosts.add(post);
  }

  @override
  Future<void> showHelpReactionNotification({
    required PostRecord post,
    required String reactorName,
  }) async {
    shownHelpFor.add(post.id);
  }

  @override
  Future<void> showBackgroundReminder() async {}
}
