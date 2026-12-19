import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/di/app_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../reactions/domain/reaction_models.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/post_models.dart';

/// Full post detail screen with reactions, image reveal/fullscreen, delete tombstone,
/// local hide (+ block suggestion after 2 hides), block author, report spam, trust toggle (FR-3.4, FR-4, FR-13, FR-15).
class PostDetailScreen extends ConsumerStatefulWidget {
  const PostDetailScreen({super.key, required this.postId});
  final String postId;

  @override
  ConsumerState<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends ConsumerState<PostDetailScreen> {
  bool _photoRevealed = false;
  FeedPostItem? _item;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final identity = ref.read(identityProvider).value;
    if (identity == null) return;
    final loaded = await ref.read(postRepositoryProvider).getFeedItemById(
          widget.postId,
          ownAuthorKeyBase64: identity.publicKeyBase64,
        );
    if (mounted) {
      setState(() {
        _item = loaded;
        _loading = false;
      });
    }
  }

  Future<void> _toggleReaction(ReactionType type) async {
    final item = _item;
    final identity = ref.read(identityProvider).value;
    if (item == null || identity == null) return;

    final posts = ref.read(postRepositoryProvider);
    final usedThisHour =
        await posts.countOwnReactionsLastHour(identity.publicKeyBase64);
    if (usedThisHour >= AppConstants.maxLocalReactionsPerHour) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reaction limit reached (30/hour).')),
      );
      return;
    }

    final nextType =
        item.myReaction == type.wireName && type != ReactionType.resolved
            ? ReactionType.none
            : type;
    final signed = await ref.read(cryptoServiceProvider).signReaction(
          postId: item.post.id,
          reactorKey: identity.publicKey,
          privateKeySeed: identity.privateKeySeed,
          type: nextType,
          createdAt: ref.read(clockProvider).nowUtcMs(),
        );
    await posts.upsertReaction(signed);
    await _reload();
  }

  Future<void> _deleteOwnPost() async {
    final item = _item;
    final identity = ref.read(identityProvider).value;
    if (item == null || identity == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.detailDelete),
        content: const Text(
          'A signed deletion tombstone will be stored and shared with nearby phones.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final nowMs = ref.read(clockProvider).nowUtcMs();
    final tombstone = await ref.read(cryptoServiceProvider).signTombstone(
          postId: item.post.id,
          authorKey: identity.publicKey,
          privateKeySeed: identity.privateKeySeed,
          deletedAt: nowMs,
          expiresAt: item.post.expiresAt +
              AppConstants.tombstoneRetentionAfterExpiry.inMilliseconds,
        );
    await ref.read(postRepositoryProvider).applyTombstone(tombstone);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _hidePost() async {
    final item = _item;
    if (item == null) return;
    final posts = ref.read(postRepositoryProvider);
    final hiddenCount = await posts.hidePostLocally(item.post.id);
    if (!mounted) return;

    // FR-15.5: Suggest blocking after hiding 2 posts from the same author key.
    if (hiddenCount >= AppConstants.hideCountToSuggestBlock && !item.isOwnPost) {
      final block = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Block this author?'),
          content: Text(
            'You have hidden $hiddenCount posts from ${item.post.authorName} (${item.fingerprint}). Would you like to block them?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Block author'),
            ),
          ],
        ),
      );
      if (block == true) {
        await posts.setAuthorBlocked(
          authorKeyBase64: item.post.authorKeyBase64,
          name: item.post.authorName,
          blocked: true,
        );
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _blockAuthor({bool isSpamReport = false}) async {
    final item = _item;
    if (item == null) return;
    final posts = ref.read(postRepositoryProvider);
    if (isSpamReport) {
      await posts.hidePostLocally(item.post.id);
    }
    await posts.setAuthorBlocked(
      authorKeyBase64: item.post.authorKeyBase64,
      name: item.post.authorName,
      blocked: true,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isSpamReport
                ? 'Reported as spam, hidden, and author blocked locally.'
                : 'Blocked ${item.post.authorName}.',
          ),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  Future<void> _toggleTrust() async {
    final item = _item;
    if (item == null) return;
    await ref.read(postRepositoryProvider).setAuthorTrusted(
          authorKeyBase64: item.post.authorKeyBase64,
          name: item.post.authorName,
          trusted: !item.isTrustedAuthor,
        );
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider).value ?? const AppSettings();
    final nowMs = ref.read(clockProvider).nowUtcMs();

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final item = _item;
    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.detailTitle)),
        body: const Center(child: Text('This post is no longer available.')),
      );
    }

    final post = item.post;
    final shouldBlur = settings.blurUntrustedPhotos &&
        !item.isTrustedAuthor &&
        !item.isOwnPost &&
        !_photoRevealed;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.detailTitle),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'delete':
                  _deleteOwnPost();
                case 'hide':
                  _hidePost();
                case 'block':
                  _blockAuthor();
                case 'spam':
                  _blockAuthor(isSpamReport: true);
                case 'trust':
                  _toggleTrust();
              }
            },
            itemBuilder: (_) => [
              if (item.isOwnPost)
                const PopupMenuItem(
                  value: 'delete',
                  child: Text(AppStrings.detailDelete),
                ),
              const PopupMenuItem(
                value: 'hide',
                child: Text(AppStrings.detailHide),
              ),
              if (!item.isOwnPost) ...[
                PopupMenuItem(
                  value: 'trust',
                  child: Text(
                    item.isTrustedAuthor
                        ? AppStrings.detailUntrustAuthor
                        : AppStrings.detailTrustAuthor,
                  ),
                ),
                const PopupMenuItem(
                  value: 'block',
                  child: Text(AppStrings.detailBlock),
                ),
                const PopupMenuItem(
                  value: 'spam',
                  child: Text(AppStrings.detailReportSpam),
                ),
              ],
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Chip(label: Text(post.category.label)),
              if (item.isResolved)
                const Chip(
                  avatar: Icon(Icons.check_circle, color: Colors.green, size: 18),
                  label: Text(AppStrings.resolvedBadge),
                ),
              if (item.isTrustedAuthor)
                const Chip(
                  avatar: Icon(Icons.star, color: Colors.amber, size: 18),
                  label: Text('Trusted'),
                ),
            ],
          ),
          if (post.title != null && post.title!.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              post.title!,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SelectableText(post.body, style: theme.textTheme.bodyLarge),
          if (post.image != null) ...[
            const SizedBox(height: 16),
            if (settings.receivePhotosMode == ReceivePhotosMode.never)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(AppStrings.photoNotDownloaded),
              )
            else
              GestureDetector(
                onTap: () {
                  if (shouldBlur) {
                    setState(() => _photoRevealed = true);
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => _FullscreenPhotoPage(item: item),
                      ),
                    );
                  }
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Builder(builder: (_) {
                        final fullPath = item.fullImagePath;
                        final imgWidget = fullPath != null &&
                                File(fullPath).existsSync()
                            ? Image.file(
                                File(fullPath),
                                fit: BoxFit.cover,
                                width: double.infinity,
                                cacheWidth: 1024,
                              )
                            : Image.memory(
                                post.image!.thumbBytes,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              );
                        return shouldBlur
                            ? ImageFiltered(
                                imageFilter:
                                    ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                                child: imgWidget,
                              )
                            : imgWidget;
                      }),
                      if (shouldBlur)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            AppStrings.tapToRevealPhoto,
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          ],
          const SizedBox(height: 18),
          if (item.hasNameCollision)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '⚠ ${AppStrings.nameCollisionWarning}',
                style: theme.textTheme.bodySmall,
              ),
            ),
          // Author & verification card (FR-8.6, FR-8.7)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user_outlined, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        '${post.authorName} · ${item.fingerprint}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Posted ${TextSanitizer.formatRelativeAgo(post.createdAt, nowMs)} · '
                    '${TextSanitizer.formatTimeRemaining(Duration(milliseconds: post.expiresAt - nowMs))}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.detailSignatureNote,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Reactions bar (FR-13.1, FR-13.4, FR-13.5, FR-13.10)
          Text('Reactions', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            AppStrings.detailReactionsNote,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ReactionChip(
                label:
                    '${AppStrings.reactionNoted} (${item.reactionCounts['noted'] ?? 0})',
                selected: item.myReaction == 'noted',
                onTap: () => _toggleReaction(ReactionType.noted),
              ),
              _ReactionChip(
                label:
                    '${AppStrings.reactionHelpful} (${item.reactionCounts['helpful'] ?? 0})',
                selected: item.myReaction == 'helpful',
                onTap: () => _toggleReaction(ReactionType.helpful),
              ),
              if (post.category.allowsICanHelp)
                _ReactionChip(
                  label:
                      '${AppStrings.reactionICanHelp} (${item.reactionCounts['i_can_help'] ?? 0})',
                  selected: item.myReaction == 'i_can_help',
                  onTap: () => _toggleReaction(ReactionType.iCanHelp),
                ),
              if (item.isOwnPost && !item.isResolved)
                ActionChip(
                  avatar: const Icon(Icons.check_circle_outline, size: 16),
                  label: const Text(AppStrings.detailMarkResolved),
                  onPressed: () => _toggleReaction(ReactionType.resolved),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReactionChip extends StatelessWidget {
  const _ReactionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _FullscreenPhotoPage extends StatelessWidget {
  const _FullscreenPhotoPage({required this.item});
  final FeedPostItem item;

  @override
  Widget build(BuildContext context) {
    final fullPath = item.fullImagePath;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: InteractiveViewer(
          child: fullPath != null && File(fullPath).existsSync()
              ? Image.file(File(fullPath))
              : Image.memory(item.post.image!.thumbBytes),
        ),
      ),
    );
  }
}
