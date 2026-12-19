import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pass_it_on/core/di/app_providers.dart';
import 'package:pass_it_on/core/l10n/app_strings.dart';
import 'package:pass_it_on/core/theme/app_theme.dart';
import 'package:pass_it_on/features/posts/domain/post_models.dart';
import 'package:pass_it_on/features/posts/presentation/feed_screen.dart';
import 'package:pass_it_on/features/settings/domain/app_settings.dart';
import 'package:pass_it_on/features/sync/domain/sync_transport.dart';

void main() {
  testWidgets('FeedScreen shows empty state explanation when no posts exist (FR-3.7)',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          feedStreamProvider.overrideWith((ref) => Stream.value([])),
          peerSyncStatusProvider.overrideWith(
            (ref) => Stream.value(
              const PeerSyncStatus(state: PeerSyncState.searching),
            ),
          ),
          clockSkewWarningProvider.overrideWith((ref) async => false),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const FeedScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.feedEmptyTitle), findsOneWidget);
    expect(find.text(AppStrings.syncStatusSearching), findsOneWidget);
  });

  testWidgets('FeedScreen pins urgent Alert above normal notice (FR-3.2)',
      (tester) async {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final alertItem = FeedPostItem(
      post: PostRecord(
        id: '3f2b8a9e-6c1d-4e0a-9b7f-1a2c3d4e5f60',
        protocolVersion: 1,
        authorKey: Uint8List(32),
        authorName: 'Warden',
        category: PostCategory.alert,
        title: 'Water off',
        body: 'Tank cleaning 2-5pm',
        urgent: true,
        createdAt: now - 60000,
        expiresAt: now + 3600000,
        signature: Uint8List(64),
        receivedAt: now,
        source: PostSource.received,
      ),
      fingerprint: 'a1b2 c3d4',
      isOwnPost: false,
      isTrustedAuthor: false,
      hasNameCollision: false,
      isResolved: false,
    );

    final noticeItem = FeedPostItem(
      post: PostRecord(
        id: '8c41d2f0-27ab-4c19-a3d5-6e0f9b1c7a22',
        protocolVersion: 1,
        authorKey: Uint8List(32),
        authorName: 'Maya',
        category: PostCategory.notice,
        title: 'Book swap',
        body: 'Library lobby at 5pm',
        urgent: false,
        createdAt: now,
        expiresAt: now + 3600000,
        signature: Uint8List(64),
        receivedAt: now,
        source: PostSource.received,
      ),
      fingerprint: 'e5f6 7890',
      isOwnPost: false,
      isTrustedAuthor: true,
      hasNameCollision: false,
      isResolved: false,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          feedStreamProvider
              .overrideWith((ref) => Stream.value([alertItem, noticeItem])),
          peerSyncStatusProvider.overrideWith(
            (ref) => Stream.value(
              const PeerSyncStatus(state: PeerSyncState.idle),
            ),
          ),
          clockSkewWarningProvider.overrideWith((ref) async => false),
          appSettingsProvider.overrideWith(_StaticSettingsNotifier.new),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const FeedScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.feedPinnedHeader), findsOneWidget);
    expect(find.text('Water off'), findsOneWidget);
    expect(find.text(AppStrings.untrustedAlertNote), findsOneWidget);
    expect(find.text('Book swap'), findsOneWidget);
    expect(find.text('Trusted'), findsOneWidget);
  });
}

class _StaticSettingsNotifier extends AppSettingsNotifier {
  @override
  Future<AppSettings> build() async => const AppSettings(onboardingComplete: true);
}
