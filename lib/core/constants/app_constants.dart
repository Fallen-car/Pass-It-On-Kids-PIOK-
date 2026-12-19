/// Protocol, limit, and tuning constants derived directly from the SRS.
abstract final class AppConstants {
  // App & Protocol metadata
  static const String appName = 'Pass It On';
  static const String appVersion = '1.0.0';
  static const int protocolVersion = 1;
  static const String nearbyServiceId = 'com.passiton.app.v1';

  // Identity (FR-1)
  static const int minDisplayNameLength = 1;
  static const int maxDisplayNameLength = 30;
  static const int ed25519PublicKeyLength = 32;
  static const int ed25519SignatureLength = 64;
  static const int sha256Length = 32;

  // Post limits (FR-2, FR-5, FR-7, FR-12)
  static const int minBodyLength = 1;
  static const int maxBodyLength = 500;
  static const int maxTitleLength = 80;
  static const Duration maxPostTtl = Duration(days: 14);
  static const Duration maxAlertTtl = Duration(hours: 48);
  static const Duration clockFutureTolerance = Duration(minutes: 5);
  static const Duration expiryGracePeriod = Duration(minutes: 2);
  static const Duration tombstoneRetentionAfterExpiry = Duration(hours: 24);
  static const Duration cleanupInterval = Duration(minutes: 15);
  static const int maxLocalPostsPerHour = 10;
  static const int maxAlertsPerAuthorPer24h = 2;

  // Sync limits (FR-6, FR-7, FR-12)
  static const int maxSimultaneousConnections = 3;
  static const Duration peerReconnectCooldown = Duration(minutes: 5);
  static const Duration syncInactivityTimeout = Duration(seconds: 60);
  static const int maxPostTextRecordBytes = 2 * 1024; // 2 KB
  static const int maxPostWithPhotoRecordBytes = 26 * 1024; // 26 KB
  static const int maxPostsPerSyncSession = 200;
  static const int maxChunkPayloadBytes = 28 * 1024; // Safe under Nearby 32 KB limit
  static const int inventoryBatchSize = 200;
  static const int transferBatchSize = 10;

  // Moderation & storage caps (FR-9, FR-15)
  static const int maxActivePostsPerAuthor = 20;
  static const int maxTotalActivePosts = 1000;
  static const int hideCountToSuggestBlock = 2;

  // Photo attachment limits (FR-12)
  static const int thumbMaxDimensionPx = 256;
  static const int thumbMaxBytes = 24 * 1024; // 24 KB
  static const int fullMaxDimensionPx = 1280;
  static const int fullMaxBytes = 250 * 1024; // 250 KB
  static const int maxImageBytesPerSession = 20 * 1024 * 1024; // 20 MB
  static const int maxTotalImageStorageBytes = 150 * 1024 * 1024; // 150 MB

  // Reaction limits (FR-13)
  static const int maxReactionRecordBytes = 256;
  static const int maxReactionsPerPost = 500;
  static const int maxLocalReactionsPerHour = 30;
  static const int maxReactionsPerSyncSession = 1000;
  static const Duration helpReactionNotifyThrottle = Duration(hours: 1);

  // Background service duty-cycle constants (FR-14.4, FR-14.5, FR-14.6)
  static const Duration bgActiveDuration = Duration(seconds: 20);
  static const Duration bgRestDuration = Duration(minutes: 2);
  static const Duration bgIdleRestDuration = Duration(minutes: 5);
  static const Duration bgIdleThreshold = Duration(minutes: 30);
  static const int bgMinBatteryPercent = 15;
  static const Duration bgReminderInterval = Duration(days: 7);

  // Foreground discovery duty-cycle (NFR-6)
  static const Duration fgActiveDuration = Duration(seconds: 15);
  static const Duration fgRestDuration = Duration(seconds: 45);

  // Notification channels (FR-10.2)
  static const String alertChannelId = 'pass_it_on_alerts';
  static const String alertChannelName = 'Alerts';
  static const String alertChannelDescription =
      'High-priority community alerts shared by nearby phones.';
  static const String defaultChannelId = 'pass_it_on_general';
  static const String defaultChannelName = 'Notices & Help';
  static const String defaultChannelDescription =
      'Optional notifications for nearby notices, lost & found, and help requests.';
  static const String bgServiceChannelId = 'pass_it_on_bg_sync';
  static const String bgServiceChannelName = 'Background Sharing';
  static const String bgServiceChannelDescription =
      'Shows status while Pass It On exchanges posts in the background.';

  // Expiry presets (FR-2.3)
  static const List<Duration> expiryPresets = [
    Duration(hours: 1),
    Duration(hours: 6),
    Duration(hours: 24),
    Duration(days: 3),
    Duration(days: 7),
  ];

  // Clock sanity banner threshold (DECISIONS D-14)
  static const Duration clockSkewWarningThreshold = Duration(minutes: 10);

  // Secure storage keys
  static const String privateKeyStorageKey = 'pass_it_on_ed25519_private_seed';
  static const String publicKeyStorageKey = 'pass_it_on_ed25519_public_key';
}
