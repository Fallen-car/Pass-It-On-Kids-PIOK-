import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/di/app_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../identity/data/identity_service.dart';

/// Manages blocked and trusted authors plus QR trust anchor import/export (FR-9.3, FR-9.5, FR-15.8).
class BlockedTrustedScreen extends ConsumerWidget {
  const BlockedTrustedScreen({super.key});

  Future<void> _showMyQr(BuildContext context, WidgetRef ref) async {
    final identity = ref.read(identityProvider).value;
    if (identity == null) return;
    final payload =
        ref.read(identityServiceProvider).exportTrustedAuthorQr(identity);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('My trusted author QR'),
        content: SizedBox(
          width: 240,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              QrImageView(data: payload, size: 200),
              const SizedBox(height: 8),
              Text(
                '${identity.displayName} · ${identity.fingerprint}',
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _addTrustedFromJson(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add trusted author payload'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Paste JSON from author QR code',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Trust'),
          ),
        ],
      ),
    );
    if (raw == null || raw.trim().isEmpty) return;
    try {
      final parsed = IdentityService.parseTrustedAuthorQr(raw.trim());
      await ref.read(postRepositoryProvider).setAuthorTrusted(
            authorKeyBase64: base64Encode(parsed.publicKey),
            name: parsed.name,
            trusted: true,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added ${parsed.name} to trusted authors.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid author payload: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authorsAsync = ref.watch(authorsStreamProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.settingsBlockedTrusted),
          actions: [
            IconButton(
              tooltip: 'Show my QR',
              icon: const Icon(Icons.qr_code_2),
              onPressed: () => _showMyQr(context, ref),
            ),
            IconButton(
              tooltip: 'Add trusted author',
              icon: const Icon(Icons.person_add_outlined),
              onPressed: () => _addTrustedFromJson(context, ref),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Blocked'),
              Tab(text: 'Trusted'),
            ],
          ),
        ),
        body: authorsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (authors) {
            final blocked = authors.where((a) => a.blocked).toList();
            final trusted = authors.where((a) => a.trusted).toList();

            return TabBarView(
              children: [
                blocked.isEmpty
                    ? const Center(child: Text('No blocked authors.'))
                    : ListView.builder(
                        itemCount: blocked.length,
                        itemBuilder: (_, i) {
                          final a = blocked[i];
                          return ListTile(
                            leading: const Icon(Icons.block),
                            title: Text(a.lastKnownName),
                            subtitle: Text(
                              a.keyBase64.substring(0, 16),
                              style: const TextStyle(fontFamily: 'monospace'),
                            ),
                            trailing: TextButton(
                              onPressed: () => ref
                                  .read(postRepositoryProvider)
                                  .setAuthorBlocked(
                                    authorKeyBase64: a.keyBase64,
                                    name: a.lastKnownName,
                                    blocked: false,
                                  ),
                              child: const Text('Unblock'),
                            ),
                          );
                        },
                      ),
                trusted.isEmpty
                    ? const Center(
                        child: Text(
                          'No trusted authors yet.\nTap + or QR to add one.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        itemCount: trusted.length,
                        itemBuilder: (_, i) {
                          final a = trusted[i];
                          return ListTile(
                            leading: const Icon(Icons.star, color: Colors.amber),
                            title: Text(a.lastKnownName),
                            subtitle: Text(
                              a.keyBase64.substring(0, 16),
                              style: const TextStyle(fontFamily: 'monospace'),
                            ),
                            trailing: TextButton(
                              onPressed: () => ref
                                  .read(postRepositoryProvider)
                                  .setAuthorTrusted(
                                    authorKeyBase64: a.keyBase64,
                                    name: a.lastKnownName,
                                    trusted: false,
                                  ),
                              child: const Text('Remove'),
                            ),
                          );
                        },
                      ),
              ],
            );
          },
        ),
      ),
    );
  }
}
