import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/di/app_providers.dart';
import '../../../core/l10n/app_strings.dart';

/// About screen with app version, protocol version, own fingerprint,
/// and identity backup export/import (FR-1.5, FR-11.3).
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  Future<void> _exportBackup(BuildContext context, WidgetRef ref) async {
    final identity = ref.read(identityProvider).value;
    if (identity == null) return;
    final json = ref.read(identityServiceProvider).exportBackupJson(identity);
    await Clipboard.setData(ClipboardData(text: json));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Identity backup JSON copied to clipboard. Keep it private!',
          ),
        ),
      );
    }
  }

  Future<void> _importBackup(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import identity backup'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Paste exported backup JSON',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final restored = await ref
          .read(identityServiceProvider)
          .importBackupJson(raw.trim());
      await ref.read(identityProvider.notifier).replaceIdentity(restored);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Restored identity: ${restored.fingerprint}'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final identity = ref.watch(identityProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.settingsAbout)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('App'),
            subtitle: const Text(AppConstants.appName),
          ),
          ListTile(
            title: const Text('App version'),
            subtitle: const Text(AppConstants.appVersion),
          ),
          ListTile(
            title: const Text('Protocol version'),
            subtitle: const Text('v${AppConstants.protocolVersion}'),
          ),
          ListTile(
            title: const Text('Your author fingerprint'),
            subtitle: Text(
              identity?.fingerprint ?? '—',
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('Export key backup'),
            subtitle: const Text('Copy JSON backup of your Ed25519 key pair'),
            onTap: () => _exportBackup(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.restore_outlined),
            title: const Text('Import key backup'),
            subtitle: const Text('Restore an exported Ed25519 identity'),
            onTap: () => _importBackup(context, ref),
          ),
        ],
      ),
    );
  }
}
