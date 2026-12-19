import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/app_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../sync/domain/sync_transport.dart';
import '../../sync/presentation/sync_status_screen.dart';
import '../domain/post_models.dart';
import 'create_post_screen.dart';
import 'post_detail_screen.dart';

/// Home feed screen with pinned urgent section, category filter chips,
/// live peer status bar, and empty state (FR-3.1 – FR-3.7).
class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(feedStreamProvider);
    final selectedCategory = ref.watch(feedCategoryFilterProvider);
    final syncStatus = ref.watch(peerSyncStatusProvider).value ??
        const PeerSyncStatus(state: PeerSyncState.idle);
    final settings = ref.watch(appSettingsProvider).value ?? const AppSettings();
    final clockSkew = ref.watch(clockSkewWarningProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appTitle),
        actions: [
          IconButton(
            tooltip: AppStrings.syncTitle,
            icon: Icon(
              syncStatus.state == PeerSyncState.syncing
                  ? Icons.sync
                  : syncStatus.state == PeerSyncState.searching
                      ? Icons.wifi_tethering
                      : Icons.wifi_tethering_off_outlined,
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SyncStatusScreen()),
            ),
          ),
          IconButton(
            tooltip: AppStrings.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _PeerStatusBar(
            status: syncStatus,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SyncStatusScreen()),
            ),
          ),
          if (clockSkew)
            MaterialBanner(
              content: const Text(AppStrings.feedClockWarning),
              leading: const Icon(Icons.schedule_outlined),
              actions: [
                TextButton(
                  onPressed: () => ref.invalidate(clockSkewWarningProvider),
                  child: const Text('Dismiss'),
                ),
              ],
            ),
          _CategoryFilterBar(
            selected: selectedCategory,
            onSelected: (cat) =>
                ref.read(feedCategoryFilterProvider.notifier).setCategory(cat),
          ),
          Expanded(
            child: feedAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error loading feed: $e')),
              data: (items) {
                if (items.isEmpty) {
                  return _EmptyFeedView(status: syncStatus);
                }
                final pinned = items.where((i) => i.isPinned).toList();
                final regular = items.where((i) => !i.isPinned).toList();
                final nowMs = ref.read(clockProvider).nowUtcMs();

                return ListView(
                  padding: const EdgeInsets.only(bottom: 88, top: 4),
                  children: [
                    if (pinned.isNotEmpty) ...[
                      const _SectionHeader(
                        label: AppStrings.feedPinnedHeader,
                        icon: Icons.push_pin_outlined,
                      ),
                      for (final item in pinned)
                        PostCard(
                          item: item,
                          nowMs: nowMs,
                          blurUntrusted: settings.blurUntrustedPhotos,
                          receivePhotosMode: settings.receivePhotosMode,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  PostDetailScreen(postId: item.post.id),
                            ),
                          ),
                        ),
                    ],
                    if (regular.isNotEmpty) ...[
                      if (pinned.isNotEmpty)
                        const _SectionHeader(
                          label: AppStrings.feedRecentHeader,
                          icon: Icons.forum_outlined,
                        ),
                      for (final item in regular)
                        PostCard(
                          item: item,
                          nowMs: nowMs,
                          blurUntrusted: settings.blurUntrustedPhotos,
                          receivePhotosMode: settings.receivePhotosMode,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  PostDetailScreen(postId: item.post.id),
                            ),
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CreatePostScreen()),
        ),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Post'),
      ),
    );
  }
}

class _PeerStatusBar extends StatelessWidget {
  const _PeerStatusBar({required this.status, required this.onTap});
  final PeerSyncStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, text, color) = switch (status.state) {
      PeerSyncState.searching => (
          Icons.radar,
          AppStrings.syncStatusSearching,
          scheme.primary,
        ),
      PeerSyncState.connected => (
          Icons.link,
          'Connected to ${status.connectedPeers} peer(s)',
          scheme.primary,
        ),
      PeerSyncState.syncing => (
          Icons.sync,
          'Syncing (${status.connectedPeers} peer(s))…',
          scheme.primary,
        ),
      PeerSyncState.permissionsMissing => (
          Icons.warning_amber_rounded,
          AppStrings.syncStatusPermissionsMissing,
          scheme.error,
        ),
      PeerSyncState.disabledPlatform => (
          Icons.info_outline,
          AppStrings.syncStatusDisabledPlatform,
          scheme.onSurfaceVariant,
        ),
      PeerSyncState.idle => (
          Icons.wifi_tethering_off,
          AppStrings.syncStatusIdle,
          scheme.onSurfaceVariant,
        ),
    };

    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        color: scheme.surfaceContainerLow,
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: color),
              ),
            ),
            Text(
              '↓${status.postsReceivedTotal} ↑${status.postsSentTotal}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFamily: 'monospace',
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({required this.selected, required this.onSelected});
  final PostCategory? selected;
  final void Function(PostCategory?) onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          FilterChip(
            label: const Text(AppStrings.feedAllFilter),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          const SizedBox(width: 6),
          for (final cat in PostCategory.values) ...[
            FilterChip(
              label: Text(cat.label),
              avatar: Icon(_categoryIcon(cat), size: 16),
              selected: selected == cat,
              onSelected: (_) => onSelected(selected == cat ? null : cat),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _EmptyFeedView extends StatelessWidget {
  const _EmptyFeedView({required this.status});
  final PeerSyncStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.campaign_outlined,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              AppStrings.feedEmptyTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.feedEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Peer status: ${status.state.name}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable post card rendered in the Feed (FR-3.4, FR-12.11, FR-12.12, FR-15.3, FR-15.6).
class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.item,
    required this.nowMs,
    required this.blurUntrusted,
    required this.receivePhotosMode,
    required this.onTap,
  });

  final FeedPostItem item;
  final int nowMs;
  final bool blurUntrusted;
  final ReceivePhotosMode receivePhotosMode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final post = item.post;
    final isAlert = post.category == PostCategory.alert;

    final cardColor = isAlert
        ? (isDark ? AppTheme.alertContainerDark : AppTheme.alertContainerLight)
            .withValues(alpha: isDark ? 0.35 : 0.45)
        : null;
    final borderSide = isAlert
        ? BorderSide(
            color: isDark ? AppTheme.alertDark : AppTheme.alertLight,
            width: 1.5,
          )
        : null;

    final remaining = Duration(milliseconds: post.expiresAt - nowMs);
    final createdAgo = TextSanitizer.formatRelativeAgo(post.createdAt, nowMs);
    final totalReactions =
        item.reactionCounts.values.fold<int>(0, (sum, v) => sum + v);

    return Card(
      color: cardColor,
      shape: borderSide != null
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: borderSide,
            )
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category + Badges row
              Wrap(
                spacing: 6,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _CategoryChip(category: post.category),
                  if (item.isResolved)
                    const _MiniBadge(
                      label: AppStrings.resolvedBadge,
                      icon: Icons.check_circle,
                      color: Colors.green,
                    ),
                  if (post.urgent && !item.isResolved && !isAlert)
                    _MiniBadge(
                      label: 'Urgent',
                      icon: Icons.priority_high,
                      color: theme.colorScheme.error,
                    ),
                  if (item.isTrustedAuthor)
                    const _MiniBadge(
                      label: 'Trusted',
                      icon: Icons.star,
                      color: Colors.amber,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              // Title
              if (post.title != null && post.title!.trim().isNotEmpty) ...[
                Text(
                  post.title!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              // Body (plain text only, SEC-5)
              Text(
                post.body,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              // Photo thumbnail / blur preview (FR-12.11, FR-12.12)
              if (post.image != null) ...[
                const SizedBox(height: 10),
                if (receivePhotosMode == ReceivePhotosMode.never)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.image_not_supported_outlined, size: 18),
                        SizedBox(width: 8),
                        Text(AppStrings.photoNotDownloaded),
                      ],
                    ),
                  )
                else
                  _CardPhotoPreview(
                    item: item,
                    shouldBlur: blurUntrusted &&
                        !item.isTrustedAuthor &&
                        !item.isOwnPost,
                  ),
              ],
              // Warnings for untrusted Alerts & name collisions (FR-15.3, FR-15.6)
              if (isAlert && !item.isTrustedAuthor && !item.isOwnPost) ...[
                const SizedBox(height: 8),
                Text(
                  AppStrings.untrustedAlertNote,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isDark ? AppTheme.alertDark : AppTheme.alertLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (item.hasNameCollision) ...[
                const SizedBox(height: 4),
                Text(
                  '⚠ ${AppStrings.nameCollisionWarning}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.tertiary,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              // Footer: Author + fingerprint + verified + timestamps + reaction count
              Row(
                children: [
                  const Icon(Icons.verified_user_outlined, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${post.authorName} · ${item.fingerprint}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  if (totalReactions > 0) ...[
                    const Icon(Icons.thumb_up_alt_outlined, size: 13),
                    const SizedBox(width: 3),
                    Text(
                      '$totalReactions',
                      style: theme.textTheme.labelSmall,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    '$createdAgo · ${TextSanitizer.formatTimeRemaining(remaining)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardPhotoPreview extends StatelessWidget {
  const _CardPhotoPreview({required this.item, required this.shouldBlur});
  final FeedPostItem item;
  final bool shouldBlur;

  @override
  Widget build(BuildContext context) {
    final fullPath = item.fullImagePath;
    final Widget imageWidget = fullPath != null && File(fullPath).existsSync()
        ? Image.file(
            File(fullPath),
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            cacheWidth: 640,
          )
        : Image.memory(
            item.post.image!.thumbBytes,
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            cacheWidth: 512,
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        alignment: Alignment.center,
        children: [
          shouldBlur
              ? ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: imageWidget,
                )
              : imageWidget,
          if (shouldBlur)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                AppStrings.tapToRevealPhoto,
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category});
  final PostCategory category;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = switch (category) {
      PostCategory.alert => isDark ? AppTheme.alertDark : AppTheme.alertLight,
      PostCategory.help => AppTheme.helpAccentLight,
      PostCategory.lostAndFound => AppTheme.lostAccentLight,
      PostCategory.notice => AppTheme.noticeAccentLight,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_categoryIcon(category), size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            category.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({
    required this.label,
    required this.icon,
    required this.color,
  });
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

IconData _categoryIcon(PostCategory category) => switch (category) {
      PostCategory.notice => Icons.campaign_outlined,
      PostCategory.lostAndFound => Icons.search_outlined,
      PostCategory.alert => Icons.warning_amber_rounded,
      PostCategory.help => Icons.handshake_outlined,
    };
