import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/di/app_providers.dart';
import 'core/l10n/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/identity/presentation/onboarding_screen.dart';
import 'features/posts/presentation/feed_screen.dart';
import 'features/posts/presentation/post_detail_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: PassItOnApp()));
}

class PassItOnApp extends ConsumerStatefulWidget {
  const PassItOnApp({super.key});

  @override
  ConsumerState<PassItOnApp> createState() => _PassItOnAppState();
}

class _PassItOnAppState extends ConsumerState<PassItOnApp>
    with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();
  bool _bootstrapped = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final settings = ref.read(appSettingsProvider).value;
    if (settings == null || !settings.onboardingComplete) return;
    final engine = ref.read(syncEngineProvider);
    if (state == AppLifecycleState.resumed && settings.sharingEnabled) {
      _maybeStartSync();
    } else if (state == AppLifecycleState.paused &&
        !settings.backgroundSharingEnabled) {
      engine.stop();
    }
  }

  Future<void> _bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;

    // Initialize local notifications with tap-to-open-post routing (FR-10.3).
    await ref.read(notificationServiceProvider).initialize(
      onTapPost: (postId) {
        _navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => PostDetailScreen(postId: postId),
          ),
        );
      },
    );

    // Run startup expiry cleanup (FR-5.3).
    await ref.read(postRepositoryProvider).runCleanup();

    // Start foreground sync if enabled.
    await _maybeStartSync();
  }

  Future<void> _maybeStartSync() async {
    final settings = ref.read(appSettingsProvider).value;
    if (settings == null || !settings.sharingEnabled) return;
    final engine = ref.read(syncEngineProvider);
    final perms = ref.read(permissionServiceProvider);
    if (!ref.read(syncTransportProvider).isSupported) {
      await engine.start(); // Sets disabledPlatform status
      return;
    }
    if (await perms.hasNearbyPermissions()) {
      await engine.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(appSettingsProvider);
    final identityAsync = ref.watch(identityProvider);

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: settingsAsync.when(
        loading: () => const _SplashScreen(),
        error: (e, _) => _ErrorScreen(message: '$e'),
        data: (settings) {
          return identityAsync.when(
            loading: () => const _SplashScreen(),
            error: (e, _) => _ErrorScreen(message: '$e'),
            data: (identity) {
              if (!settings.onboardingComplete) {
                return const OnboardingScreen();
              }
              Future.microtask(_bootstrap);
              return const FeedScreen();
            },
          );
        },
      ),
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Failed to initialize app:\n$message'),
        ),
      ),
    );
  }
}
