import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/di/app_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/text_sanitizer.dart';
import '../../photos/domain/photo_processor.dart';
import '../domain/post_models.dart';

/// Create post screen with category selector, Alert quota indicator, expiry
/// presets/custom picker, photo attachment with EXIF stripping, and validation (FR-2, FR-12, FR-15.2).
class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _picker = ImagePicker();
  final _uuid = const Uuid();

  PostCategory _category = PostCategory.notice;
  bool _urgentHelp = false;
  Duration _selectedTtl = const Duration(hours: 24);
  DateTime? _customExpiry;
  ProcessedPhoto? _photo;
  bool _processingPhoto = false;
  bool _saving = false;
  String? _photoError;
  int _remainingAlerts = AppConstants.maxAlertsPerAuthorPer24h;

  @override
  void initState() {
    super.initState();
    _loadAlertQuota();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _loadAlertQuota() async {
    final identity = ref.read(identityProvider).value;
    if (identity == null) return;
    final used = await ref
        .read(postRepositoryProvider)
        .countAlertsByAuthorLast24h(identity.publicKeyBase64);
    if (mounted) {
      setState(() {
        _remainingAlerts =
            (AppConstants.maxAlertsPerAuthorPer24h - used).clamp(0, 2);
      });
    }
  }

  List<Duration> get _availablePresets {
    final maxTtl = _category.maxTtl;
    return AppConstants.expiryPresets.where((d) => d <= maxTtl).toList();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    setState(() {
      _processingPhoto = true;
      _photoError = null;
    });
    try {
      final picked = await _picker.pickImage(source: source);
      if (picked == null) return;
      final rawBytes = await picked.readAsBytes();
      final processed =
          await ref.read(photoProcessorProvider).processPhoto(rawBytes);
      if (mounted) {
        setState(() => _photo = processed);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _photoError = 'Could not process photo: $e');
      }
    } finally {
      if (mounted) setState(() => _processingPhoto = false);
    }
  }

  Future<void> _pickCustomExpiry() async {
    final now = ref.read(clockProvider).nowUtc().toLocal();
    final maxDate = now.add(_category.maxTtl);
    final date = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(hours: 24)).isAfter(maxDate)
          ? maxDate
          : now.add(const Duration(hours: 24)),
      firstDate: now,
      lastDate: maxDate,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (time == null || !mounted) return;
    final chosen = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (chosen.isAfter(now) && chosen.difference(now) <= _category.maxTtl) {
      setState(() => _customExpiry = chosen);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Choose a time within ${TextSanitizer.formatDurationPreset(_category.maxTtl)}.',
          ),
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final identity = ref.read(identityProvider).value;
    if (identity == null) return;

    final posts = ref.read(postRepositoryProvider);
    final usedThisHour = await posts.countOwnPostsLastHour();
    if (usedThisHour >= AppConstants.maxLocalPostsPerHour) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.createRateLimitError)),
      );
      return;
    }

    if (_category == PostCategory.alert) {
      final usedAlerts =
          await posts.countAlertsByAuthorLast24h(identity.publicKeyBase64);
      if (usedAlerts >= AppConstants.maxAlertsPerAuthorPer24h) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.createAlertLimitError)),
        );
        return;
      }
    }

    setState(() => _saving = true);
    try {
      final clock = ref.read(clockProvider);
      final nowMs = clock.nowUtcMs();
      final effectiveTtl = _selectedTtl > _category.maxTtl
          ? _category.maxTtl
          : _selectedTtl;
      final expiresAtMs = _customExpiry != null
          ? _customExpiry!.toUtc().millisecondsSinceEpoch
          : nowMs + effectiveTtl.inMilliseconds;

      final cleanTitle = TextSanitizer.sanitize(_titleController.text);
      final cleanBody = TextSanitizer.sanitize(_bodyController.text);

      PostImageMeta? imageMeta;
      if (_photo != null) {
        final blobStore = await ref.read(imageBlobStoreProvider.future);
        final hashHex = _photo!.fullHash
            .map((b) => b.toRadixString(16).padLeft(2, '0'))
            .join();
        await blobStore.storeVerifiedBlob(
          expectedHashHex: hashHex,
          bytes: _photo!.fullBytes,
        );
        imageMeta = PostImageMeta(
          hash: _photo!.fullHash,
          width: _photo!.width,
          height: _photo!.height,
          mime: _photo!.mime,
          thumbBytes: _photo!.thumbBytes,
        );
      }

      final isUrgent = _category == PostCategory.alert ||
          (_category == PostCategory.help && _urgentHelp);

      final unsigned = PostRecord(
        id: _uuid.v4(),
        protocolVersion: AppConstants.protocolVersion,
        authorKey: identity.publicKey,
        authorName: identity.displayName.isEmpty
            ? 'Anonymous'
            : identity.displayName,
        category: _category,
        title: cleanTitle.isEmpty ? null : cleanTitle,
        body: cleanBody,
        urgent: isUrgent,
        createdAt: nowMs,
        expiresAt: expiresAtMs,
        signature: Uint8List(AppConstants.ed25519SignatureLength),
        receivedAt: nowMs,
        source: PostSource.own,
        image: imageMeta,
      );

      final signed = await ref.read(cryptoServiceProvider).signPost(
            unsignedPost: unsigned,
            privateKeySeed: identity.privateKeySeed,
          );

      await posts.insertPost(signed);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final presets = _availablePresets;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.createTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(AppStrings.createPostButton),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Public notice warning (SRS §5.4)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.public, size: 18, color: theme.colorScheme.onSecondaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.createPublicWarning,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Category', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cat in PostCategory.values)
                  ChoiceChip(
                    label: Text(cat.label),
                    selected: _category == cat,
                    onSelected: (_) {
                      setState(() {
                        _category = cat;
                        _customExpiry = null;
                        if (_selectedTtl > cat.maxTtl) {
                          _selectedTtl = cat.maxTtl;
                        }
                      });
                    },
                  ),
              ],
            ),
            if (_category == PostCategory.alert) ...[
              const SizedBox(height: 8),
              Text(
                'Alert allowance remaining (24h): $_remainingAlerts / ${AppConstants.maxAlertsPerAuthorPer24h}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: _remainingAlerts > 0
                      ? theme.colorScheme.error
                      : theme.colorScheme.outline,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (_category == PostCategory.help)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(AppStrings.createUrgentHelpLabel),
                value: _urgentHelp,
                onChanged: (v) => setState(() => _urgentHelp = v),
              ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleController,
              maxLength: AppConstants.maxTitleLength,
              decoration: const InputDecoration(
                labelText: AppStrings.createTitleLabel,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _bodyController,
              maxLength: AppConstants.maxBodyLength,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: AppStrings.createBodyLabel,
                hintText: AppStrings.createBodyHint,
                alignLabelWithHint: true,
              ),
              validator: (value) {
                final clean = TextSanitizer.sanitize(value ?? '');
                if (clean.isEmpty) return 'Message cannot be empty.';
                if (clean.length > AppConstants.maxBodyLength) {
                  return 'Message must be ${AppConstants.maxBodyLength} characters or fewer.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Text(AppStrings.createExpiryLabel, style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in presets)
                  ChoiceChip(
                    label: Text(TextSanitizer.formatDurationPreset(d)),
                    selected: _customExpiry == null && _selectedTtl == d,
                    onSelected: (_) => setState(() {
                      _customExpiry = null;
                      _selectedTtl = d;
                    }),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                  label: Text(
                    _customExpiry == null
                        ? 'Custom…'
                        : '${_customExpiry!.month}/${_customExpiry!.day} ${_customExpiry!.hour}:${_customExpiry!.minute.toString().padLeft(2, '0')}',
                  ),
                  onPressed: _pickCustomExpiry,
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Photo attachment (FR-12.1 – FR-12.3)
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _processingPhoto
                      ? null
                      : () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text(AppStrings.createAttachPhoto),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: _processingPhoto
                      ? null
                      : () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text(AppStrings.createTakePhoto),
                ),
              ],
            ),
            if (_processingPhoto)
              const Padding(
                padding: EdgeInsets.all(12),
                child: LinearProgressIndicator(),
              ),
            if (_photoError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _photoError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            if (_photo != null) ...[
              const SizedBox(height: 10),
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(
                      _photo!.thumbBytes,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton.filledTonal(
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _photo = null),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${AppStrings.createExifStrippedNotice} '
                'Thumb: ${TextSanitizer.formatBytes(_photo!.thumbBytes.length)}, '
                'Full: ${TextSanitizer.formatBytes(_photo!.fullBytes.length)}.',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
