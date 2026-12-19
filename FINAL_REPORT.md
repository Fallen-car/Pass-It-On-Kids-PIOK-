# Pass It On — Final Report

## Summary
Built **Pass It On** end-to-end from the SRS (`Pass It On Software Requirements Specification.md`) using Flutter 3.41.6 / Dart 3.11.4, Riverpod, drift (SQLite), Ed25519 signing (`cryptography` + `flutter_secure_storage`), `nearby_connections`, `flutter_local_notifications`, and Material 3.

## Quality Gates
| Gate | Status | Result |
| --- | --- | --- |
| `flutter analyze` | PASS | `No issues found!` |
| `flutter test` | PASS | **30 / 30 passed** (crypto, validation, DB/expiry/eviction, multi-hop sync A→B→C, photo compression/blob store, background duty cycle, widget tests) |
| `flutter build apk --debug` | PASS | `build\app\outputs\flutter-apk\app-debug.apk` built cleanly |
| Offline-first architecture | PASS | UI reads exclusively from local drift SQLite streams; each received record stored in its own transaction |
| Zero hardcoded secrets | PASS | Keys generated at runtime and stored in Keystore-backed `flutter_secure_storage` |

## SRS Coverage Table

| Requirement Group | Key Requirements | Status | Code / Test Mapping |
| --- | --- | --- | --- |
| Identity | FR-1.1 – FR-1.5 | Done | `lib/features/identity/` · `test/crypto_and_validation_test.dart` |
| Post Creation | FR-2.1 – FR-2.7 | Done | `lib/features/posts/presentation/create_post_screen.dart`, `post_repository.dart` |
| Feed | FR-3.1 – FR-3.7 | Done | `lib/features/posts/presentation/feed_screen.dart` · `test/widget_test.dart`, `test/database_and_expiry_test.dart` |
| Deleting & Tombstones | FR-4.1 – FR-4.5 | Done | `post_detail_screen.dart`, `post_repository.dart` · `test/sync_protocol_test.dart` |
| Expiry & Clock | FR-5.1 – FR-5.4, §5.3 | Done | `post_repository.dart`, `post_validator.dart`, `feed_screen.dart` · `test/database_and_expiry_test.dart` |
| Peer Discovery | FR-6.1 – FR-6.7 | Done (Android; disabled gracefully on iOS) | `nearby_connections_transport.dart`, `noop_sync_transport.dart`, `sync_status_screen.dart` |
| Sync Protocol | FR-7.1 – FR-7.9 | Done | `sync_protocol_engine.dart` · `test/sync_protocol_test.dart` (multi-hop A→B→C, version close, dedup) |
| Signing & Validation | FR-8.1 – FR-8.7, SEC-1 – SEC-7 | Done | `crypto_service.dart`, `post_validator.dart`, `canonical_encoder.dart`, `text_sanitizer.dart` · `test/crypto_and_validation_test.dart` |
| Blocking & Spam | FR-9.1 – FR-9.6 | Done | `post_repository.dart`, `blocked_trusted_screen.dart` · `test/database_and_expiry_test.dart` |
| Notifications | FR-10.1 – FR-10.6 | Done | `local_notification_service.dart`, `permission_service.dart` |
| Settings & Onboarding | FR-11.1 – FR-11.3 | Done | `onboarding_screen.dart`, `settings_screen.dart`, `about_screen.dart` |
| Photo Attachments | FR-12.1 – FR-12.13 | Done | `dart_photo_processor.dart`, `image_blob_store.dart`, `create_post_screen.dart`, `feed_screen.dart`, `post_detail_screen.dart` · `test/photos_and_background_test.dart` |
| Reactions | FR-13.1 – FR-13.10 | Done | `reaction_models.dart`, `reaction_validator.dart`, `sync_protocol_engine.dart`, `post_detail_screen.dart` · `test/crypto_and_validation_test.dart`, `test/sync_protocol_test.dart` |
| Background Sync | FR-14.1 – FR-14.10 | Done (policy + manifest service type) | `background_sync_controller.dart`, `battery_guidance_screen.dart`, `AndroidManifest.xml` · `test/photos_and_background_test.dart` |
| Open Posting Controls | FR-15.1 – FR-15.8 | Done | `post_validator.dart`, `post_detail_screen.dart`, `blocked_trusted_screen.dart` |
| Interfaces & NFRs | IR-1 – IR-3, NFR-1 – NFR-18 | Done | `SyncTransport` / `TransportService`, `AppStrings`, Material 3 light/dark themes, `minSdk 26`, minimal Android permissions |

## Bug Caught & Fixed During QA
1. **Symmetric `DONE` handshake race condition** (`sync_protocol_engine.dart`): Receiving a peer's `DONE` previously closed the session immediately even if the local side had not yet received the peer's `TRANSFER` payload. Fixed so both peers must send and receive `DONE` before closing.
2. **Gradle Kotlin DSL mismatch** (`permission_handler_android-14.1.1`): Pinned `permission_handler: ^12.0.0` (resolved `12.0.3` / `permission_handler_android 13.0.1`) for compatibility with Flutter 3.41.6's Kotlin/Gradle toolchain.

## Open Issues / Next Steps
- **Two-device hardware verification:** Run M3–M9 acceptance scenarios on physical Android 8/12/13/14 devices in airplane mode with Bluetooth + Wi-Fi enabled.
- **QR camera scanning UI:** `mobile_scanner` is included in `pubspec.yaml`; the current Blocked & Trusted screen supports QR display (`qr_flutter`) and JSON paste import — add a live camera scanner modal when testing on physical hardware.
- **Localization:** Add Hindi and Marathi implementations behind `AppStrings`.
