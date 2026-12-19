import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/background/data/background_sync_controller.dart';
import '../../features/identity/data/identity_service.dart';
import '../../features/identity/domain/crypto_service.dart';
import '../../features/identity/domain/identity_models.dart';
import '../../features/notifications/data/local_notification_service.dart';
import '../../features/notifications/domain/notification_service.dart';
import '../../features/photos/data/dart_photo_processor.dart';
import '../../features/photos/data/image_blob_store.dart';
import '../../features/photos/domain/photo_processor.dart';
import '../../features/posts/data/app_database.dart';
import '../../features/posts/data/post_repository.dart';
import '../../features/posts/domain/post_models.dart';
import '../../features/posts/domain/post_validator.dart';
import '../../features/reactions/domain/reaction_validator.dart';
import '../../features/settings/data/settings_repository.dart';
import '../../features/settings/domain/app_settings.dart';
import '../../features/sync/data/nearby_connections_transport.dart';
import '../../features/sync/data/noop_sync_transport.dart';
import '../../features/sync/data/permission_service.dart';
import '../../features/sync/data/sync_protocol_engine.dart';
import '../../features/sync/domain/sync_transport.dart';
import '../constants/app_constants.dart';
import '../utils/app_clock.dart';

final clockProvider = Provider<AppClock>((ref) => const SystemClock());
final cryptoServiceProvider = Provider<CryptoService>((ref) => CryptoService());
final permissionServiceProvider =
    Provider<PermissionService>((ref) => PermissionService());

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final postRepositoryProvider = Provider<PostRepository>((ref) {
  return PostRepository(
    db: ref.watch(appDatabaseProvider),
    clock: ref.watch(clockProvider),
    crypto: ref.watch(cryptoServiceProvider),
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(appDatabaseProvider));
});

final keyStorageProvider = Provider<KeyStorage>((ref) => FlutterSecureKeyStorage());

final identityServiceProvider = Provider<IdentityService>((ref) {
  return IdentityService(
    storage: ref.watch(keyStorageProvider),
    crypto: ref.watch(cryptoServiceProvider),
  );
});

final postValidatorProvider = Provider<PostValidator>((ref) {
  return PostValidator(
    crypto: ref.watch(cryptoServiceProvider),
    clock: ref.watch(clockProvider),
  );
});

final reactionValidatorProvider = Provider<ReactionValidator>((ref) {
  return ReactionValidator(
    crypto: ref.watch(cryptoServiceProvider),
    clock: ref.watch(clockProvider),
  );
});

final photoProcessorProvider = Provider<PhotoProcessor>((ref) {
  return DartPhotoProcessor(crypto: ref.watch(cryptoServiceProvider));
});

final imageBlobStoreProvider = FutureProvider<ImageBlobStore>((ref) async {
  final dir = await getApplicationDocumentsDirectory();
  return ImageBlobStore(
    baseDir: dir,
    db: ref.watch(appDatabaseProvider),
    crypto: ref.watch(cryptoServiceProvider),
    clock: ref.watch(clockProvider),
  );
});

final syncTransportProvider = Provider<SyncTransport>((ref) {
  final SyncTransport transport = Platform.isAndroid
      ? NearbyConnectionsTransport()
      : NoopSyncTransport();
  ref.onDispose(transport.dispose);
  return transport;
});

final batteryMonitorProvider =
    Provider<DeviceBatteryMonitor>((ref) => DeviceBatteryMonitor());

/// Holds reactive app settings loaded from drift.
class AppSettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    return ref.watch(settingsRepositoryProvider).load();
  }

  Future<void> updateSettings(AppSettings next) async {
    await ref.read(settingsRepositoryProvider).save(next);
    state = AsyncData(next);
  }
}

final appSettingsProvider =
    AsyncNotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

/// Holds the loaded device identity (Ed25519 key pair + display name).
class IdentityNotifier extends AsyncNotifier<DeviceIdentity> {
  @override
  Future<DeviceIdentity> build() async {
    final name = await ref.watch(settingsRepositoryProvider).getDisplayName();
    return ref.watch(identityServiceProvider).loadOrCreate(displayName: name);
  }

  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    await ref.read(settingsRepositoryProvider).setDisplayName(trimmed);
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.copyWith(displayName: trimmed));
    }
  }

  Future<void> replaceIdentity(DeviceIdentity identity) async {
    await ref.read(settingsRepositoryProvider).setDisplayName(identity.displayName);
    state = AsyncData(identity);
  }

  Future<void> reload() async {
    final name = await ref.read(settingsRepositoryProvider).getDisplayName();
    state = AsyncData(
      await ref.read(identityServiceProvider).loadOrCreate(displayName: name),
    );
  }
}

final identityProvider = AsyncNotifierProvider<IdentityNotifier, DeviceIdentity>(
  IdentityNotifier.new,
);

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return LocalNotificationService(
    postRepository: ref.watch(postRepositoryProvider),
    settingsProvider: () =>
        ref.read(appSettingsProvider).value ?? const AppSettings(),
  );
});

final syncEngineProvider = Provider<SyncProtocolEngine>((ref) {
  final transport = ref.watch(syncTransportProvider);
  final posts = ref.watch(postRepositoryProvider);
  final postValidator = ref.watch(postValidatorProvider);
  final rxValidator = ref.watch(reactionValidatorProvider);
  final clock = ref.watch(clockProvider);
  final notifier = ref.watch(notificationServiceProvider);
  final blobStore = ref.watch(imageBlobStoreProvider).value;

  final engine = SyncProtocolEngine(
    transport: transport,
    postRepository: posts,
    postValidator: postValidator,
    reactionValidator: rxValidator,
    clock: clock,
    imageBlobStore: blobStore,
    receivePhotosModeProvider: () =>
        ref.read(appSettingsProvider).value?.receivePhotosMode ??
        ReceivePhotosMode.full,
    onNewPostStored: (post) {
      notifier.showPostNotification(post);
    },
    onNewReactionStored: (rx) async {
      final ownKey = ref.read(identityProvider).value?.publicKeyBase64;
      if (ownKey == null) return;
      final post = await posts.getPostById(rx.postId);
      if (post != null &&
          post.authorKeyBase64 == ownKey &&
          rx.reactorKeyBase64 != ownKey &&
          rx.type.wireName == 'i_can_help') {
        await notifier.showHelpReactionNotification(
          post: post,
          reactorName: 'A nearby user',
        );
      }
    },
  );

  // Schedule periodic cleanup every 15 minutes while app is open (FR-5.3).
  final cleanupTimer = Timer.periodic(
    AppConstants.cleanupInterval,
    (_) => posts.runCleanup(),
  );

  ref.onDispose(() {
    cleanupTimer.cancel();
    engine.dispose();
  });
  return engine;
});

final peerSyncStatusProvider = StreamProvider<PeerSyncStatus>((ref) {
  final engine = ref.watch(syncEngineProvider);
  return (() async* {
    yield engine.currentStatus;
    yield* engine.statusStream;
  })();
});

final feedCategoryFilterProvider =
    NotifierProvider<FeedCategoryFilterNotifier, PostCategory?>(
  FeedCategoryFilterNotifier.new,
);

class FeedCategoryFilterNotifier extends Notifier<PostCategory?> {
  @override
  PostCategory? build() => null;

  void setCategory(PostCategory? category) => state = category;
}

final feedStreamProvider = StreamProvider<List<FeedPostItem>>((ref) {
  final identity = ref.watch(identityProvider).value;
  if (identity == null) return const Stream.empty();
  final filter = ref.watch(feedCategoryFilterProvider);
  return ref.watch(postRepositoryProvider).watchFeed(
        ownAuthorKeyBase64: identity.publicKeyBase64,
        categoryFilter: filter,
      );
});

final authorsStreamProvider = StreamProvider<List<AuthorRecord>>((ref) {
  return ref.watch(postRepositoryProvider).watchAuthors();
});

final syncLogsStreamProvider = StreamProvider<List<SyncLog>>((ref) {
  return ref.watch(postRepositoryProvider).watchSyncLogs();
});

final clockSkewWarningProvider = FutureProvider<bool>((ref) async {
  final newest =
      await ref.watch(postRepositoryProvider).getNewestReceivedPostTimestamp();
  if (newest == null) return false;
  final nowMs = ref.watch(clockProvider).nowUtcMs();
  return newest - nowMs > AppConstants.clockSkewWarningThreshold.inMilliseconds;
});
