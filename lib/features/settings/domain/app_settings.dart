/// User preference for receiving photos during sync (FR-12.8).
enum ReceivePhotosMode {
  full('full', 'Full images'),
  thumbnailsOnly('thumbnails', 'Thumbnails only'),
  never('never', 'Never');

  const ReceivePhotosMode(this.code, this.label);
  final String code;
  final String label;

  static ReceivePhotosMode fromCode(String? code) {
    for (final m in values) {
      if (m.code == code) return m;
    }
    return ReceivePhotosMode.full;
  }
}

/// Persistent app settings snapshot (FR-11.2, FR-12.8, FR-12.12, FR-14.1).
class AppSettings {
  const AppSettings({
    this.onboardingComplete = false,
    this.sharingEnabled = true,
    this.backgroundSharingEnabled = false,
    this.receivePhotosMode = ReceivePhotosMode.full,
    this.blurUntrustedPhotos = true,
    this.notifyAlert = true,
    this.notifyHelp = false,
    this.notifyNotice = false,
    this.notifyLostAndFound = false,
    this.notifyICanHelp = true,
  });

  final bool onboardingComplete;
  final bool sharingEnabled;
  final bool backgroundSharingEnabled;
  final ReceivePhotosMode receivePhotosMode;
  final bool blurUntrustedPhotos;
  final bool notifyAlert;
  final bool notifyHelp;
  final bool notifyNotice;
  final bool notifyLostAndFound;
  final bool notifyICanHelp;

  bool shouldNotifyCategory(int categoryCode) => switch (categoryCode) {
        0 => notifyNotice,
        1 => notifyLostAndFound,
        2 => notifyAlert,
        3 => notifyHelp,
        _ => false,
      };

  AppSettings copyWith({
    bool? onboardingComplete,
    bool? sharingEnabled,
    bool? backgroundSharingEnabled,
    ReceivePhotosMode? receivePhotosMode,
    bool? blurUntrustedPhotos,
    bool? notifyAlert,
    bool? notifyHelp,
    bool? notifyNotice,
    bool? notifyLostAndFound,
    bool? notifyICanHelp,
  }) =>
      AppSettings(
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
        sharingEnabled: sharingEnabled ?? this.sharingEnabled,
        backgroundSharingEnabled:
            backgroundSharingEnabled ?? this.backgroundSharingEnabled,
        receivePhotosMode: receivePhotosMode ?? this.receivePhotosMode,
        blurUntrustedPhotos: blurUntrustedPhotos ?? this.blurUntrustedPhotos,
        notifyAlert: notifyAlert ?? this.notifyAlert,
        notifyHelp: notifyHelp ?? this.notifyHelp,
        notifyNotice: notifyNotice ?? this.notifyNotice,
        notifyLostAndFound: notifyLostAndFound ?? this.notifyLostAndFound,
        notifyICanHelp: notifyICanHelp ?? this.notifyICanHelp,
      );
}
