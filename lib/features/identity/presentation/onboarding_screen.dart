import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/di/app_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../settings/domain/app_settings.dart';

/// First-launch onboarding: explainer, community code, display name, permissions (FR-11.1, FR-15.7).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _permissionsRequested = false;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    final perms = ref.read(permissionServiceProvider);
    await perms.requestNearbyPermissions();
    await perms.requestNotificationPermission();
    if (mounted) {
      setState(() => _permissionsRequested = true);
    }
  }

  Future<void> _finish() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      final cleanName = TextSanitizer.sanitize(_nameController.text);
      await ref.read(identityProvider.notifier).updateDisplayName(cleanName);
      final current =
          ref.read(appSettingsProvider).value ?? const AppSettings();
      await ref.read(appSettingsProvider.notifier).updateSettings(
            current.copyWith(onboardingComplete: true),
          );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final identity = ref.watch(identityProvider).value;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Icon(
                  Icons.wifi_tethering_rounded,
                  size: 64,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.appTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.onboardingWelcomeTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  AppStrings.onboardingWelcomeBody,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  maxLength: AppConstants.maxDisplayNameLength,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: AppStrings.onboardingNameLabel,
                    hintText: AppStrings.onboardingNameHint,
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    final clean = TextSanitizer.sanitize(value ?? '');
                    if (clean.length < AppConstants.minDisplayNameLength ||
                        clean.length > AppConstants.maxDisplayNameLength) {
                      return AppStrings.onboardingNameError;
                    }
                    return null;
                  },
                ),
                if (identity != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Your key fingerprint: ${identity.fingerprint}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Card(
                  margin: EdgeInsets.zero,
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.groups_outlined,
                                size: 20, color: theme.colorScheme.primary),
                            const SizedBox(width: 8),
                            Text(
                              AppStrings.onboardingCommunityTitle,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.onboardingCommunityBody,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (Platform.isAndroid) ...[
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.onboardingPermissionsTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppStrings.onboardingPermissionsBody,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: _requestPermissions,
                            icon: Icon(
                              _permissionsRequested
                                  ? Icons.check_circle_outline
                                  : Icons.security_outlined,
                            ),
                            label: Text(
                              _permissionsRequested
                                  ? 'Permissions requested'
                                  : AppStrings.onboardingGrantButton,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                FilledButton.icon(
                  onPressed: _submitting ? null : _finish,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text(AppStrings.onboardingStartButton),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
