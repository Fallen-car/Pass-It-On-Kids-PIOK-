import '../../posts/data/app_database.dart';
import '../domain/app_settings.dart';

/// Persists [AppSettings] and display name in the drift `SettingsKv` table.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const _kOnboarding = 'onboarding_complete';
  static const _kDisplayName = 'display_name';
  static const _kSharing = 'sharing_enabled';
  static const _kBgSharing = 'bg_sharing_enabled';
  static const _kReceivePhotos = 'receive_photos_mode';
  static const _kBlurUntrusted = 'blur_untrusted_photos';
  static const _kNotifyAlert = 'notify_alert';
  static const _kNotifyHelp = 'notify_help';
  static const _kNotifyNotice = 'notify_notice';
  static const _kNotifyLost = 'notify_lost';
  static const _kNotifyICanHelp = 'notify_i_can_help';

  Future<Map<String, String>> _readAll() async {
    final rows = await _db.select(_db.settingsKv).get();
    return {for (final r in rows) r.key: r.value};
  }

  Future<void> _write(String key, String value) =>
      _db.into(_db.settingsKv).insertOnConflictUpdate(
            SettingsKvCompanion.insert(key: key, value: value),
          );

  Future<String> getDisplayName() async {
    final row = await (_db.select(_db.settingsKv)
          ..where((t) => t.key.equals(_kDisplayName)))
        .getSingleOrNull();
    return row?.value ?? '';
  }

  Future<void> setDisplayName(String name) => _write(_kDisplayName, name.trim());

  Future<AppSettings> load() async {
    final map = await _readAll();
    bool boolOf(String key, bool fallback) {
      final v = map[key];
      if (v == null) return fallback;
      return v == 'true';
    }

    return AppSettings(
      onboardingComplete: boolOf(_kOnboarding, false),
      sharingEnabled: boolOf(_kSharing, true),
      backgroundSharingEnabled: boolOf(_kBgSharing, false),
      receivePhotosMode: ReceivePhotosMode.fromCode(map[_kReceivePhotos]),
      blurUntrustedPhotos: boolOf(_kBlurUntrusted, true),
      notifyAlert: boolOf(_kNotifyAlert, true),
      notifyHelp: boolOf(_kNotifyHelp, false),
      notifyNotice: boolOf(_kNotifyNotice, false),
      notifyLostAndFound: boolOf(_kNotifyLost, false),
      notifyICanHelp: boolOf(_kNotifyICanHelp, true),
    );
  }

  Future<void> save(AppSettings s) async {
    await _db.transaction(() async {
      await _write(_kOnboarding, '${s.onboardingComplete}');
      await _write(_kSharing, '${s.sharingEnabled}');
      await _write(_kBgSharing, '${s.backgroundSharingEnabled}');
      await _write(_kReceivePhotos, s.receivePhotosMode.code);
      await _write(_kBlurUntrusted, '${s.blurUntrustedPhotos}');
      await _write(_kNotifyAlert, '${s.notifyAlert}');
      await _write(_kNotifyHelp, '${s.notifyHelp}');
      await _write(_kNotifyNotice, '${s.notifyNotice}');
      await _write(_kNotifyLost, '${s.notifyLostAndFound}');
      await _write(_kNotifyICanHelp, '${s.notifyICanHelp}');
    });
  }

  Future<void> clear() => _db.delete(_db.settingsKv).go();
}
