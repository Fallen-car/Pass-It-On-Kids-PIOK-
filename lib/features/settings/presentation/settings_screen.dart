import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/app_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../background/presentation/battery_guidance_screen.dart';
import '../../moderation/presentation/blocked_trusted_screen.dart';
import '../domain/app_settings.dart';
import 'about_screen.dart';

/// Settings screen covering FR-11.2, FR-12.8, FR-12.12, FR-14.1, FR-14.7.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  ({int activePosts, int tombstones, int imageBytes})? _stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final s = await ref.read(postRepositoryProvider).getStorageStats();
    if (mounted) setState(() => _stats = s);
  }

  Future<void> _editName(String currentName) async {
    final controller = TextEditingController(text: currentName);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Display name'),
        content: TextField(
          controller: controller,
          maxLength: 30,
          decoration: const InputDecoration(hintText: '1 to 30 characters'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != null) {
      final clean = TextSanitizer.sanitize(saved);
      if (clean.isNotEmpty) {
        await ref.read(identityProvider.notifier).updateDisplayName(clean);
      }
    }
  }

  Future<void> _eraseAllData() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.settingsEraseAll),
        content: const Text(
          'This removes all stored posts, reactions, images, blocked/trusted lists, and your local key pair. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Erase all'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(syncEngineProvider).stop();
    await ref.read(postRepositoryProvider).eraseAllData();
    await ref.read(settingsRepositoryProvider).clear();
    await ref.read(identityServiceProvider).clear();
    await ref.read(identityProvider.notifier).reload();
    await ref
        .read(appSettingsProvider.notifier)
        .updateSettings(const AppSettings());
    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider).value ?? const AppSettings();
    final identity = ref.watch(identityProvider).value;

    void update(AppSettings next) {
      ref.read(appSettingsProvider.notifier).updateSettings(next);
    }

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsTitle)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Display name'),
            subtitle: Text(
              '${identity?.displayName ?? ''} · ${identity?.fingerprint ?? ''}',
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            onTap: () => _editName(identity?.displayName ?? ''),
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.wifi_tethering),
            title: const Text(AppStrings.syncSharingToggle),
            value: settings.sharingEnabled,
            onChanged: (v) async {
              update(settings.copyWith(sharingEnabled: v));
              final engine = ref.read(syncEngineProvider);
              if (v) {
                await engine.start();
              } else {
                await engine.stop();
              }
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.sync_outlined),
            title: const Text(AppStrings.settingsBgSync),
            subtitle: const Text(AppStrings.settingsBgSyncSubtitle),
            value: settings.backgroundSharingEnabled,
            onChanged: (v) =>
                update(settings.copyWith(backgroundSharingEnabled: v)),
          ),
          ListTile(
            leading: const Icon(Icons.battery_saver_outlined),
            title: const Text(AppStrings.settingsBatteryGuide),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const BatteryGuidanceScreen(),
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.photo_outlined),
            title: const Text(AppStrings.settingsReceivePhotos),
            trailing: DropdownButton<ReceivePhotosMode>(
              value: settings.receivePhotosMode,
              onChanged: (m) {
                if (m != null) update(settings.copyWith(receivePhotosMode: m));
              },
              items: [
                for (final m in ReceivePhotosMode.values)
                  DropdownMenuItem(value: m, child: Text(m.label)),
              ],
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.blur_on),
            title: const Text(AppStrings.settingsBlurUntrusted),
            value: settings.blurUntrustedPhotos,
            onChanged: (v) => update(settings.copyWith(blurUntrustedPhotos: v)),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(AppStrings.settingsNotifications),
          ),
          SwitchListTile(
            title: const Text('Alert notifications'),
            value: settings.notifyAlert,
            onChanged: (v) => update(settings.copyWith(notifyAlert: v)),
          ),
          SwitchListTile(
            title: const Text('Help notifications'),
            value: settings.notifyHelp,
            onChanged: (v) => update(settings.copyWith(notifyHelp: v)),
          ),
          SwitchListTile(
            title: const Text('Notice notifications'),
            value: settings.notifyNotice,
            onChanged: (v) => update(settings.copyWith(notifyNotice: v)),
          ),
          SwitchListTile(
            title: const Text('Lost & Found notifications'),
            value: settings.notifyLostAndFound,
            onChanged: (v) => update(settings.copyWith(notifyLostAndFound: v)),
          ),
          SwitchListTile(
            title: const Text('"I can help" replies on my posts'),
            value: settings.notifyICanHelp,
            onChanged: (v) => update(settings.copyWith(notifyICanHelp: v)),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.shield_outlined),
            title: const Text(AppStrings.settingsBlockedTrusted),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const BlockedTrustedScreen(),
              ),
            ),
          ),
          if (_stats != null)
            ListTile(
              leading: const Icon(Icons.storage_outlined),
              title: const Text('Local storage'),
              subtitle: Text(
                '${_stats!.activePosts} active posts · '
                '${_stats!.tombstones} tombstones · '
                '${TextSanitizer.formatBytes(_stats!.imageBytes)} photos',
              ),
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text(AppStrings.settingsAbout),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined,
                color: Theme.of(context).colorScheme.error),
            title: Text(
              AppStrings.settingsEraseAll,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            onTap: _eraseAllData,
          ),
        ],
      ),
    );
  }
}
