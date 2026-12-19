/// Externalized UI strings (NFR-15) to make Hindi / Marathi translation straightforward.
abstract final class AppStrings {
  static const String appTitle = 'Pass It On';
  static const String tagline = 'Offline nearby noticeboard';

  // Onboarding (FR-11.1, FR-15.7)
  static const String onboardingWelcomeTitle = 'Share locally, no internet needed';
  static const String onboardingWelcomeBody =
      'Pass It On lets nearby Android phones pass notices, lost-and-found items, help requests, and alerts directly to each other over Bluetooth and Wi-Fi.';
  static const String onboardingNameLabel = 'Display name';
  static const String onboardingNameHint = 'e.g. Aarav or Block C Rep';
  static const String onboardingNameError = 'Enter 1 to 30 characters.';
  static const String onboardingCommunityTitle = 'Community guidelines';
  static const String onboardingCommunityBody =
      '• No harassment or personal data of others.\n'
      '• No false emergency alerts.\n'
      '• Posts are public to everyone nearby and cannot be recalled from phones that already received them (except by your signed deletion).';
  static const String onboardingPermissionsTitle = 'Nearby permissions';
  static const String onboardingPermissionsBody =
      'Bluetooth and Wi-Fi permissions let your phone find nearby peers automatically. Notifications alert you when urgent notices arrive. You can still use the app locally if you decline.';
  static const String onboardingGrantButton = 'Allow permissions';
  static const String onboardingStartButton = 'Start using Pass It On';

  // Feed (FR-3)
  static const String feedAllFilter = 'All';
  static const String feedPinnedHeader = 'Pinned Urgent';
  static const String feedRecentHeader = 'Recent';
  static const String feedEmptyTitle = 'No notices yet';
  static const String feedEmptyBody =
      'When two phones running Pass It On come within range, they automatically exchange missing posts—even in airplane mode with Bluetooth & Wi-Fi on.';
  static const String feedClockWarning =
      'Your device clock appears to be behind recent posts. Expiry times may be inaccurate.';
  static const String verifiedBadge = 'Verified';
  static const String untrustedAlertNote = 'Author not in your trusted list';
  static const String nameCollisionWarning = 'Another author also uses this display name';
  static const String resolvedBadge = 'Resolved';
  static const String photoNotDownloaded = 'Photo not downloaded';
  static const String tapToRevealPhoto = 'Tap to reveal photo (untrusted author)';

  // Categories (FR-2.2)
  static const String catNotice = 'Notice';
  static const String catLostAndFound = 'Lost & Found';
  static const String catAlert = 'Alert';
  static const String catHelp = 'Help';

  // Create Post (FR-2)
  static const String createTitle = 'New post';
  static const String createPublicWarning =
      'This post will be public to every nearby phone.';
  static const String createTitleLabel = 'Title (optional)';
  static const String createBodyLabel = 'Message';
  static const String createBodyHint = 'Write your notice, lost item details, or alert...';
  static const String createUrgentHelpLabel = 'Mark as urgent (pins post)';
  static const String createExpiryLabel = 'Expires after';
  static const String createAttachPhoto = 'Attach photo';
  static const String createTakePhoto = 'Take photo';
  static const String createExifStrippedNotice =
      'Location (EXIF) metadata was stripped before saving.';
  static const String createPostButton = 'Post';
  static const String createRateLimitError =
      'Rate limit reached: max 10 posts per hour.';
  static const String createAlertLimitError =
      'Alert limit reached: max 2 Alert posts per 24 hours.';

  // Post Detail (FR-3.4, FR-4, FR-13, FR-15)
  static const String detailTitle = 'Post details';
  static const String detailDelete = 'Delete for everyone';
  static const String detailHide = 'Hide locally';
  static const String detailBlock = 'Block author';
  static const String detailReportSpam = 'Report as spam';
  static const String detailTrustAuthor = 'Trust author';
  static const String detailUntrustAuthor = 'Remove from trusted';
  static const String detailMarkResolved = 'Mark resolved';
  static const String detailReactionsNote = 'Counts seen on this phone';
  static const String detailSignatureNote =
      'Signature proves the same key wrote this post, not their real-world identity.';

  // Reactions (FR-13)
  static const String reactionNoted = 'Noted';
  static const String reactionHelpful = 'Helpful';
  static const String reactionICanHelp = 'I can help';
  static const String reactionResolved = 'Resolved';

  // Sync status (FR-6, FR-7)
  static const String syncTitle = 'Nearby & Sync';
  static const String syncSharingToggle = 'Share with nearby phones';
  static const String syncStatusIdle = 'Idle';
  static const String syncStatusSearching = 'Searching for nearby phones…';
  static const String syncStatusSyncing = 'Syncing with peer…';
  static const String syncStatusPermissionsMissing = 'Permissions missing';
  static const String syncStatusDisabledPlatform =
      'Peer sync is Android-only in v1 (local mode active)';

  // Settings (FR-11.2, FR-12.8, FR-14)
  static const String settingsTitle = 'Settings';
  static const String settingsBgSync = 'Keep sharing in the background';
  static const String settingsBgSyncSubtitle =
      'Runs a visible notification service to sync with the screen off.';
  static const String settingsReceivePhotos = 'Receive photos';
  static const String settingsBlurUntrusted = 'Blur photos from untrusted authors';
  static const String settingsNotifications = 'Notifications';
  static const String settingsBatteryGuide = 'Battery optimization help';
  static const String settingsBlockedTrusted = 'Blocked & Trusted authors';
  static const String settingsEraseAll = 'Erase all local data';
  static const String settingsAbout = 'About';
}
