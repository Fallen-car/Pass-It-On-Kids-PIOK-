# Pass It On

Offline peer-to-peer noticeboard for Android built with Flutter, Riverpod, drift (SQLite), Ed25519 signing, and Google Nearby Connections.

No internet, accounts, or central server are required. Phones within Bluetooth/Wi-Fi range automatically exchange missing signed posts, deletion tombstones, reactions, and photos using a store-and-forward ("gossip") protocol.

## Architecture Overview

Feature-first folders under `lib/`, separated into `data`, `domain`, and `presentation` layers:

- `lib/core/` — protocol constants, clock abstraction, canonical encoder, text sanitizer, externalized UI strings (`AppStrings`), Material 3 light/dark theme, Riverpod providers.
- `lib/features/identity/` — Ed25519 key pair generation, Keystore-backed storage (`flutter_secure_storage`), SHA-256 fingerprint (`xxxx xxxx`), onboarding, backup export/import.
- `lib/features/posts/` — post models, strict FR-8.3 validation pipeline, drift SQLite database & repositories, expiry cleanup, tombstones, Feed, Create Post, and Post Detail screens.
- `lib/features/reactions/` — signed reactions (`noted`, `helpful`, `i_can_help`, `resolved`, `none`), LWW conflict resolution, and 64-bit FNV-1a digest sync.
- `lib/features/photos/` — EXIF-stripping + stepwise JPEG compression (`≤256px/24KB` thumbnail, `≤1280px/250KB` full), SHA-256 blob store with 150 MB LRU eviction, blur-by-default preview.
- `lib/features/sync/` — abstract `SyncTransport` interface (`TransportService` alias), `NearbyConnectionsTransport` (Android `P2P_CLUSTER`), `NoopSyncTransport` (iOS/desktop), `InMemoryLoopbackTransport` (tests), and 5-step `SyncProtocolEngine`.
- `lib/features/moderation/` — blocked & trusted authors, per-author caps, name-collision detection, local hide (+ block suggestion after 2 hides), report spam, QR trust anchor.
- `lib/features/notifications/` — `flutter_local_notifications` with high-importance Alert channel, default channel, dedup per post ID, category mute, `i_can_help` 1/hr/post throttle.
- `lib/features/background/` — duty-cycle policy (20s active / 2m rest; 5m after 30m idle), battery <15% & Battery Saver pause/resume, 7-day reminder, OEM battery optimization guidance.
- `lib/features/settings/` — settings screen, storage usage, erase all data, about screen.

The UI reads exclusively from reactive local drift streams via Riverpod.

## How Sync Works

Symmetric 5-step exchange over `SyncTransport`:

1. **HELLO** — protocol version, app version, post count.
2. **INVENTORY** — chunked `(postId, expiresAt, kind, reactionCount, reactionDigest)` for non-expired posts and tombstones.
3. **REQUEST** — each side asks only for missing posts/tombstones and posts with differing reaction digests.
4. **TRANSFER** — signed tombstones first, then urgent-first post batches (max 200 posts/session), plus reaction pairs/records.
5. **IMAGE_REQUEST / IMAGE_TRANSFER** — full-image blobs fetched only after text and thumbnails arrive, verified by SHA-256 before saving.
6. **DONE** — graceful close, cooldown tracking (5 min), diagnostics logged to `SyncLogs`, expiry cleanup triggered.

Every received record passes the strict FR-8.3 validation pipeline (size limits, field limits, protocol version, UUID v4, dedup, future-dated tolerance, TTL caps, blocked author check, Ed25519 signature verification) in its own SQLite transaction.

## Setup & Running

Requirements:
- Flutter stable (verified on `3.41.6`, Dart `3.11.4`)
- Android SDK (minSdk `26`, compileSdk/targetSdk from Flutter config)

```bash
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter build apk --debug
```

## Known Limitations

- **iOS peer sync disabled:** `nearby_connections` is Android-only. On iOS (and desktop), `NoopSyncTransport` is selected automatically, peer sync controls are disabled with an explanatory message, and all local features continue to work.
- **No background restart on reboot:** per FR-14.8, background sharing is started manually by the user after reboot.
- **Device clocks:** offline phones have no NTP; posts >5 min in the future are dropped, expiry uses a 2-minute grace window, and a skew banner warns if local time appears behind received posts.
- **Single-device verification:** full two-phone radio testing over Nearby Connections requires physical Android devices with Google Play Services.
