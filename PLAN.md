# Pass It On — Implementation Plan

Source of truth: [Pass It On Software Requirements Specification.md](Pass%20It%20On%20Software%20Requirements%20Specification.md)

## Architecture Overview
- Feature-first layout under `lib/`:
  - `lib/core/` — constants, l10n strings, errors, clock, canonical encoding, theme, utilities
  - `lib/features/identity/` — Ed25519 keypair management, secure storage, fingerprint, display name, key backup export/import, onboarding
  - `lib/features/posts/` — domain models, validation pipeline, drift schema/DAOs/repositories, feed, create post, post detail, expiry cleanup, tombstones
  - `lib/features/reactions/` — signed reaction records, digest calculation, LWW merge, UI chips & summary
  - `lib/features/photos/` — EXIF stripping, dual-tier compression (256px/24KB thumb, 1280px/250KB full), SHA-256 blob store, LRU eviction, blur-by-default UI
  - `lib/features/sync/` — abstract `SyncTransport` interface, `NearbyConnectionsTransport` (Android), `NoopSyncTransport` (iOS/fallback), 5-step gossip sync protocol, peer discovery controller, sync diagnostics
  - `lib/features/moderation/` — blocked & trusted authors, per-author caps, name collision detection, hide/report spam, QR trust anchor
  - `lib/features/notifications/` — `flutter_local_notifications` wrapper, Alert & default channels, category mutes, dedup, `i_can_help` throttling
  - `lib/features/background/` — background sync foreground service config, duty cycling, battery saver pause/resume, 7-day reminder, OEM battery guidance
  - `lib/features/settings/` — settings screen, storage usage, erase all data, about screen
- Layers inside each feature: `domain/`, `data/`, `presentation/`.
- UI reads reactively from drift streams via Riverpod providers, never from the network.

## Phases

### Phase 1: Project Setup, Dependencies & Planning Docs
- Scaffold Flutter project (`com.passiton.pass_it_on`), configure `pubspec.yaml`, Android permissions/manifest, minSdk 26.
- Write `PLAN.md`, `DECISIONS.md`, `PROGRESS.md`, `BLOCKERS.md`, `BACKLOG.md`.
- Initialize git repo and initial commit.
- **Acceptance criteria:** `pub get` succeeds, project structure created.

### Phase 2: Core Domain Models, Constants & Interfaces
- Define `Post`, `PostCategory`, `Tombstone`, `AuthorRecord`, `Reaction`, `ReactionType`, `ImageMeta`, `SyncLogEntry`, `AppSettings`, `PeerStatus`.
- Define abstract interfaces: `SyncTransport`, `KeyStorage`, `PhotoProcessor`, `NotificationService`, `BatteryMonitor`, `Clock`.
- Canonical byte serialization for posts, tombstones, and reactions (FR-8.1, FR-12.4, FR-13.2).
- **Acceptance criteria:** Pure Dart domain models compile with zero warnings; deterministic canonical encoding verified.

### Phase 3: Security, Identity, Signing & Validation Pipeline
- `IdentityService` (Ed25519 via `cryptography`, `flutter_secure_storage`, fingerprint, export/import JSON backup).
- `PostSigner` / `SignatureVerifier` for posts, tombstones, reactions.
- `PostValidator` executing exact FR-8.3 pipeline order + FR-9.4 / FR-15.2 limits + control-char sanitization (SEC-5).
- `ReactionValidator` & LWW tie-breaking + digest calculation (FR-13.3, FR-13.6).
- **Acceptance criteria:** Unit tests cover valid/tampered signatures, all FR-8.3 rejection reasons, fingerprint format, tombstone verification, reaction LWW & auth checks.

### Phase 4: Local Storage (drift SQLite), Repositories & Expiry
- Drift database with tables: `Posts`, `Tombstones`, `Authors`, `Reactions`, `Images`, `SyncLogs`, `NotifiedPosts`, `SettingsKv`.
- Proper indexes: `expires_at`, `(urgent, created_at)`, `author_key`.
- DAOs & repositories with reactive `watchFeed()`, `watchPost()`, `watchReactions()`, `watchAuthors()`, `watchSyncLogs()`.
- Expiry cleanup job (posts, tombstones +24h, unreferenced image blobs, LRU 1,000 post eviction, 150 MB image cap).
- Rate limiting helpers (10 posts/hr local, 2 Alerts/24h per key, 30 reactions/hr local).
- **Acceptance criteria:** In-memory drift unit tests pass for CRUD, dedup, expiry, tombstones, eviction, blocking, name-collision detection, reaction LWW merge.

### Phase 5: Sync Protocol & Transport Abstraction
- `SyncProtocolEngine`: symmetric 5-step exchange (`HELLO`, `INVENTORY`, `REQUEST`, `TRANSFER`, `IMAGE_REQUEST`/`IMAGE_TRANSFER`, `DONE`).
- Chunking, urgent-first ordering, 60s timeout, 200 posts/session cap, 1,000 reactions/session cap, 20 MB image/session cap, graceful newer-version close.
- `NearbyConnectionsTransport` (Android `P2P_CLUSTER`, random session token endpoint, max 3 peers, 5-min cooldown).
- `NoopSyncTransport` for iOS / non-Android.
- `SyncCoordinator` managing foreground discovery, duty cycling, and `SyncLog` persistence.
- **Acceptance criteria:** Two-engine in-memory loopback transport tests verify full sync, deduplication, multi-hop A→B→C, tombstone propagation, reaction digest diff sync, image hash verification, and mid-sync interruption safety.

### Phase 6: Photos, Notifications & Background Service
- `ImageBlobStore` (private app files dir keyed by SHA-256) + `PhotoProcessor` (EXIF stripping, stepwise compression ≤ 256px/24KB thumb & ≤ 1280px/250KB full).
- `LocalNotificationService` (Alert high-importance channel, default channel, dedup via `NotifiedPosts`, category mute, `i_can_help` 1/hr/post throttle, payload tap navigation).
- `BackgroundSyncManager` (foreground service integration via `flutter_foreground_task` / config, duty cycle constants 20s/2m/5m, battery <15% & Battery Saver pause/resume, 7-day reminder, Android 14 manifest service type).
- **Acceptance criteria:** Unit tests cover blob hash mismatch rejection, cap eviction, notification dedup & mute, and background duty-cycle/pause logic.

### Phase 7: Material 3 UI Screens & Wiring
- Light & dark Material 3 themes with high-contrast Alert styling (color + icon).
- Centralized externalized strings (`AppStrings`) ready for localization (Hindi/Marathi).
- Screens:
  1. Onboarding (explainer, community code, display name, permission requests w/ reasons)
  2. Feed (pinned urgent Alerts/Help, category filter chips, peer status bar, empty state, live updates)
  3. Create Post (category, Alert quota indicator, title/body counters, expiry presets/custom, photo attach w/ EXIF strip notice, public notice warning)
  4. Post Detail (full text, image viewer w/ blur-by-default for untrusted, author fingerprint & verified badge, name-collision warning, reactions, delete/hide/block/report spam)
  5. Nearby / Sync Status (sharing toggle, peer count, diagnostics counters, sync log)
  6. Settings (display name, sharing toggle, background sharing toggle, receive photos mode, blur untrusted photos, notification category toggles, storage usage, erase all data, battery guidance link)
  7. Blocked & Trusted Authors (list, unblock/untrust, QR export own identity, QR scan to trust)
  8. About (app version, protocol version, own fingerprint, key backup export/import)
  9. OEM Battery Optimization Guidance
- **Acceptance criteria:** Widget tests verify feed rendering, urgent pinning, empty state, create post validation, and reaction chips.

### Phase 8: Quality Gates & Final Deliverables
- Run `dart run build_runner build --delete-conflicting-outputs`.
- Run `flutter analyze` (zero errors, zero warnings).
- Run `flutter test` (all pass).
- Run `flutter build apk --debug` (must succeed).
- Write `README.md` and `FINAL_REPORT.md` with full SRS traceability matrix.
- Clean git commit history.
