import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/app_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/sync_transport.dart';

/// Nearby discovery & sync diagnostics screen (FR-6.6, FR-6.7, FR-7.9).
class SyncStatusScreen extends ConsumerWidget {
  const SyncStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider).value ?? const AppSettings();
    final status = ref.watch(peerSyncStatusProvider).value ??
        const PeerSyncStatus(state: PeerSyncState.idle);
    final logsAsync = ref.watch(syncLogsStreamProvider);
    final isSupported = ref.watch(syncTransportProvider).isSupported;
    final nowMs = ref.read(clockProvider).nowUtcMs();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.syncTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!isSupported)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(AppStrings.syncStatusDisabledPlatform),
                    ),
                  ],
                ),
              ),
            ),
          SwitchListTile(
            title: const Text(AppStrings.syncSharingToggle),
            subtitle: Text('State: ${status.state.name}'),
            value: settings.sharingEnabled,
            onChanged: isSupported
                ? (enabled) async {
                    await ref.read(appSettingsProvider.notifier).updateSettings(
                          settings.copyWith(sharingEnabled: enabled),
                        );
                    final engine = ref.read(syncEngineProvider);
                    if (enabled) {
                      final ok = await ref
                          .read(permissionServiceProvider)
                          .requestNearbyPermissions();
                      if (ok) await engine.start();
                    } else {
                      await engine.stop();
                    }
                  }
                : null,
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Diagnostics',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 10),
                  _StatRow('Connected peers', '${status.connectedPeers}'),
                  _StatRow('Peers met (session)', '${status.peersMetTotal}'),
                  _StatRow('Posts sent', '${status.postsSentTotal}'),
                  _StatRow('Posts received', '${status.postsReceivedTotal}'),
                  _StatRow('Rejected / dropped', '${status.droppedTotal}'),
                  _StatRow(
                    'Last sync',
                    status.lastSyncAtMs == null
                        ? 'Never'
                        : TextSanitizer.formatRelativeAgo(
                            status.lastSyncAtMs!,
                            nowMs,
                          ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('Recent sync sessions',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          logsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (logs) {
              if (logs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No sync sessions recorded yet.'),
                );
              }
              return Column(
                children: [
                  for (final log in logs)
                    ListTile(
                      dense: true,
                      leading: Icon(
                        log.outcome == 'completed'
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        size: 20,
                      ),
                      title: Text(
                        'Peer ${log.peerToken} · ${log.outcome}',
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                      subtitle: Text(
                        '↑${log.postsSent} ↓${log.postsReceived} drop:${log.dropped} · '
                        '${TextSanitizer.formatRelativeAgo(log.startedAt, nowMs)}',
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
