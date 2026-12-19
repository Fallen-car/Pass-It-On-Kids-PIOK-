# Pass It On: Software Requirements Specification

Offline peer-to-peer noticeboard for Android. Version 1.0 (draft). Prepared by Fallen-Car December 2026.

## 1. Introduction

### 1.1 Purpose

This document specifies the functional and non-functional requirements of **Pass It On**, an Android application that lets phones in the same physical area share notices, lost-and-found posts, help requests and emergency alerts directly with each other, without internet access, accounts or any central server. It is intended for the developer, testers, and anyone reviewing the project as a portfolio piece.

### 1.2 Scope

Pass It On is a store-and-forward (“gossip”) system. Each phone keeps a local database of posts. Whenever two phones running the app come within radio range, they automatically exchange the posts the other is missing. A post therefore travels across a community hop by hop as people move around, even though no two phones may ever be online at the same time as the author’s.

In scope for version 1: post creation, local storage, automatic peer discovery and synchronisation, expiry, feed display with urgent pinning, cryptographic signing, blocking, local notifications for urgent posts, photo attachments, post reactions, and a background sync service.

Out of scope for version 1: iOS support, internet relay, end-to-end private messaging, audio and video attachments, moderation by central administrators, and post editing.

### 1.3 Definitions and abbreviations

| Term | Meaning |
| --- | --- |
| Post | A single announcement record created by one user |
| Peer | Another phone running Pass It On within radio range |
| Sync session | One connection between two peers during which posts are exchanged |
| Urgent post | A post in the Alert category (and optionally Help) that is pinned and triggers a notification |
| Tombstone | A signed record stating that the author deleted a post, so deletion spreads too |
| Author key | The Ed25519 key pair identifying a user, generated on first launch |
| Fingerprint | A short human-readable hash of an author’s public key |
| TTL | Time to live: how long a post stays valid after creation |

### 1.4 References

- IEEE 830 / ISO/IEC/IEEE 29148 structure for requirements documents
- Google Nearby Connections API documentation
- Android 12, 13 and 14 permission model documentation
- Package documentation for `nearby_connections`, `drift`, `uuid`, `cryptography`, `flutter_local_notifications`

### 1.5 Document conventions

Requirements are numbered **FR-x** (functional), **NFR-x** (non-functional), **SEC-x** (security) and **IR-x** (interface). “Shall” marks a mandatory requirement and “should” a desirable one.

## 2. Overall Description

### 2.1 Product perspective

The app is self-contained. There is no backend. The only external dependency at run time is the Google Play Services Nearby Connections layer on the device, which uses Bluetooth and Wi-Fi to find and connect to nearby phones.

### 2.2 Product functions (summary)

1. Create, view and delete posts.
2. Discover nearby peers automatically, in the background while the app is active.
3. Synchronise posts with each peer using an ID-exchange protocol so only missing posts are transferred.
4. Expire old posts automatically.
5. Sign every post and verify signatures on receipt.
6. Block authors and discard their posts.
7. Notify the user of urgent posts.

### 2.3 User classes

| User class | Description | Needs |
| --- | --- | --- |
| Poster | Resident, student or organiser who writes notices | Fast post creation, control over expiry |
| Reader | Anyone who only reads the feed | Clean feed, urgent items visible first |
| Community admin (informal) | A trusted person who posts alerts | Posts clearly marked with a stable identity |
| Trekker or festival-goer | Uses the app in a temporary, high-churn group | Quick sync, low battery use |

No user class requires an account, phone number or email.

### 2.4 Operating environment

- Android 8.0 (API 26) or later; target the latest stable API level.
- Device must have Bluetooth and Wi-Fi hardware and Google Play Services (required by `nearby_connections`).
- Built with Flutter (Dart). Android is the only supported platform in v1.

### 2.5 Design and implementation constraints

- No internet or server may be required for any feature.
- The Nearby Connections API is Android-only through the chosen plugin; iOS is excluded.
- Local storage uses SQLite via `drift`.
- Android requires user-granted runtime permissions for nearby discovery; the app must work with minimal permissions and explain each.
- Android may restrict background Bluetooth and Wi-Fi activity; v1 syncs while the app is in the foreground or running a foreground service.

### 2.6 Assumptions and dependencies

- Users carry their phones and move around, which is what spreads posts.
- Device clocks are roughly correct (within a few minutes). Clock drift is handled in section 5.3.
- Users accept that delivery is eventual and not guaranteed.
- Package versions are pinned in `pubspec.lock`.

### 2.7 Pilot context and planning assumptions

The first pilot runs in a hostel or college campus with open posting. The figures below are planning assumptions to confirm with the hostel before the pilot; they drive the limits in sections 3 and 6.

- **Population:** 300 to 2,000 students across several hostel blocks, mostly on Android phones.
- **Movement:** students meet daily in mess halls, classrooms, libraries and corridors, so a post should reach most active users within a day without any internet.
- **Volume:** roughly 50 to 200 new posts per day across the campus, mostly notices, lost and found, and help requests. Alerts are rare.
- **Seeding:** the pilot starts with 10 to 20 devices (block representatives and early users), so sync must work with few devices.
- **Connectivity:** campus Wi-Fi may exist but is unreliable and shall never be required.
- **Posting policy:** anyone may post in any category. There is no approval step and no administrator role in v1; abuse is handled by the controls in section 3.15.
- **Success measures:** median time for a post to reach 50 percent of active devices under 6 hours; over 70 percent of active devices synced at least once a day; over 99 percent crash-free sessions.

## 3. System Features (Functional Requirements)

### 3.1 Identity

**Description:** Each installation owns an Ed25519 key pair that identifies the author of its posts.

- **FR-1.1** On first launch the system shall generate an Ed25519 key pair.
- **FR-1.2** The private key shall be stored in Android Keystore-backed secure storage and shall never leave the device.
- **FR-1.3** The user shall set a display name (1 to 30 characters) during onboarding and may change it later.
- **FR-1.4** The system shall compute a fingerprint (first 8 hex characters of the SHA-256 of the public key, shown in groups of four) and display it next to every author name.
- **FR-1.5** The system should let the user export and import their key backup as a file, so identity survives reinstalling.

### 3.2 Post creation

- **FR-2.1** The user shall be able to create a post containing: body text (1 to 500 characters), an optional title (up to 80 characters), a category, an expiry, and optionally one photo (section 3.12).
- **FR-2.2** Categories shall be exactly: Notice, Lost and Found, Alert, Help.
- **FR-2.3** The user shall choose expiry from presets (1 hour, 6 hours, 24 hours, 3 days, 7 days) or a custom date and time. The maximum allowed TTL shall be 14 days; Alert posts shall have a maximum of 48 hours.
- **FR-2.4** On save the system shall assign a UUID v4 as the post ID, record `createdAt` in UTC milliseconds, compute `expiresAt`, sign the post, and store it locally with state `active`.
- **FR-2.5** The system shall reject empty text and text above the length limit with a visible validation message.
- **FR-2.6** A new post shall be available for syncing immediately after saving.
- **FR-2.7** The system shall rate-limit local post creation to 10 posts per hour to prevent accidental flooding.

### 3.3 Feed

- **FR-3.1** The home screen shall show all non-expired, non-blocked posts.
- **FR-3.2** Urgent posts (Alert category, and Help category when marked urgent) shall be pinned above all others, ordered newest first within the pinned group.
- **FR-3.3** Remaining posts shall be sorted by `createdAt` descending.
- **FR-3.4** Each post card shall show category chip, title or first line, body, author name and fingerprint, signature status (verified), created time, and time remaining until expiry.
- **FR-3.5** The user shall be able to filter the feed by category.
- **FR-3.6** The feed shall update live when new posts arrive from a sync session, without manual refresh.
- **FR-3.7** An empty feed shall show a short explanation of how the app works and the current peer status.

### 3.4 Deleting posts

- **FR-4.1** An author shall be able to delete their own post. The post is marked deleted locally and a signed tombstone is created.
- **FR-4.2** Tombstones shall be shared during sync like posts, so peers also remove the post.
- **FR-4.3** A tombstone shall be accepted only if its signature verifies against the same author key as the original post.
- **FR-4.4** A user shall be able to hide any post locally (this does not propagate).
- **FR-4.5** Tombstones shall be kept until the original post’s expiry plus 24 hours, then removed.

### 3.5 Expiry

- **FR-5.1** A post shall be hidden from the feed once the current time passes `expiresAt`.
- **FR-5.2** Expired posts shall not be offered to peers during sync.
- **FR-5.3** A cleanup job shall physically delete expired posts at app start, every 15 minutes while the app is open, and after each sync session.
- **FR-5.4** Received posts whose `expiresAt` is already in the past, or whose TTL exceeds the maximum, shall be discarded.

### 3.6 Peer discovery

- **FR-6.1** The system shall advertise and discover simultaneously using Nearby Connections with the `P2P_CLUSTER` strategy and a fixed service ID unique to this app.
- **FR-6.2** Discovery shall start automatically when the app is in the foreground and a user toggle “Share with nearby phones” is on.
- **FR-6.3** The advertised endpoint name shall be an anonymous random session token, not the user’s real name or fingerprint, to avoid tracking.
- **FR-6.4** The system shall connect automatically to discovered peers without requiring the user to accept, because only signed public notices are exchanged.
- **FR-6.5** The system shall avoid connection storms: at most 3 simultaneous connections, and a peer synced within the last 5 minutes shall not be reconnected until that cooldown passes.
- **FR-6.6** The UI shall show a status indicator: searching, connected to N peers, syncing, idle, or permissions missing.
- **FR-6.7** The user shall be able to turn sharing off completely and still use the app as a local reader.

### 3.7 Synchronisation protocol

Sync is a four-step exchange over a connected endpoint using Nearby Connections byte payloads.

1. **HELLO:** each side sends protocol version, app version and its post count.
2. **INVENTORY:** each side sends a compact list of `(postId, expiresAt, kind)` for all non-expired posts and tombstones it holds. If the list exceeds one payload, it is sent in chunks.
3. **REQUEST:** each side computes the set of IDs it lacks and sends a list of those IDs.
4. **TRANSFER:** each side sends the full signed records for the requested IDs, in batches, ordered urgent first, then newest first.

Requirements:

- **FR-7.1** The system shall implement the four steps above and then close the connection with a DONE message.
- **FR-7.2** Only missing posts shall be transferred. A post whose ID already exists locally shall be ignored without error, giving idempotent re-sharing.
- **FR-7.3** Both sides shall act symmetrically; there is no client or server role.
- **FR-7.4** Each message shall carry a type tag and protocol version. Messages from an unsupported newer version shall cause a graceful close, not a crash.
- **FR-7.5** A sync session shall time out after 60 seconds of inactivity, and partial results already stored shall be kept.
- **FR-7.6** The maximum size of one transferred post shall be 2 KB; larger records shall be rejected.
- **FR-7.7** A peer shall accept at most 200 posts per session, to bound spam and storage use.
- **FR-7.8** Each received record shall pass the validation pipeline in section 3.8 before being stored.
- **FR-7.9** The system should record sync statistics (peers met, posts sent and received) for display on a diagnostics screen.

### 3.8 Signing and verification

- **FR-8.1** The signed bytes of a post shall be a canonical encoding of: protocol version, post ID, author public key, display name, category, title, body, `createdAt`, `expiresAt` and urgent flag. Field order and encoding shall be fixed so that every device derives identical bytes.
- **FR-8.2** The signature shall be Ed25519, produced with the `cryptography` package.
- **FR-8.3** On receipt, the validation pipeline shall run in this order and stop at the first failure: size limits, field limits, protocol version, ID format, duplicate check, `createdAt` not more than 5 minutes in the future, TTL limits, author not blocked, signature verification.
- **FR-8.4** Posts that fail any check shall be dropped silently and counted in diagnostics; they shall not be stored or forwarded.
- **FR-8.5** Only posts that verified successfully shall be forwarded to other peers.
- **FR-8.6** The UI shall show a verified badge on posts that passed verification, and the author fingerprint so users can recognise a stable identity.
- **FR-8.7** Signing proves that the same key wrote the post. It does not prove the real-world identity of the author, and the UI shall not imply that it does.

### 3.9 Blocking and spam control

- **FR-9.1** The user shall be able to block an author from any post. Blocking is by public key.
- **FR-9.2** Blocking shall remove that author’s existing posts from the feed and prevent storage of future ones.
- **FR-9.3** A blocked posts screen shall let the user review and unblock authors.
- **FR-9.4** The system shall apply per-author receive limits: at most 20 active posts per author key.
- **FR-9.5** The system should offer a “trusted authors” list; posts from trusted authors are marked with a star and are never evicted by storage limits.
- **FR-9.6** When local storage exceeds 1,000 active posts, the system shall evict in this order: expired, then oldest non-urgent from non-trusted authors.

### 3.10 Notifications

- **FR-10.1** When a new urgent post is stored from a sync session, the system shall show a local notification using `flutter_local_notifications`.
- **FR-10.2** Notifications shall use a dedicated high-importance channel for Alerts and a default channel for everything else (opt-in).
- **FR-10.3** Tapping a notification shall open the app at that post.
- **FR-10.4** The user shall be able to mute notification categories in settings.
- **FR-10.5** The system shall not notify twice for the same post ID.
- **FR-10.6** The system shall ask for the notification permission on Android 13 and above at a sensible moment, with an explanation.

### 3.11 Settings and onboarding

- **FR-11.1** First launch shall show a short onboarding: what the app does, display name entry, and permission requests with reasons.
- **FR-11.2** Settings shall include: display name, sharing toggle, notification toggles per category, blocked authors, trusted authors, storage usage, and an “erase all data” action.
- **FR-11.3** An About screen shall show the app version, protocol version and the user’s own fingerprint.

### 3.12 Photo attachments

**Description:** A post may carry one photo. Every phone stores and forwards posts, so photos are the main cost driver. They travel in two tiers: a small thumbnail inside the signed post record, and a full-size image fetched separately.

- **FR-12.1** The create screen shall let the user attach at most one photo, chosen with the Android Photo Picker or taken with the camera. No broad storage permission shall be requested.
- **FR-12.2** On attach, the system shall strip all EXIF metadata, including GPS location and device model, before anything is stored or shared, and shall tell the user it did so.
- **FR-12.3** The system shall create two JPEG or WebP versions: a thumbnail with longest side 256 px and at most 24 KB, and a full image with longest side 1280 px and at most 250 KB. Quality shall be lowered stepwise until both limits are met; if they cannot be met the photo is rejected with a message.
- **FR-12.4** The post record shall carry the thumbnail bytes, image width and height, MIME type, and the SHA-256 hash of the full image. All of these shall be part of the signed bytes in FR-8.1, so a forwarding phone cannot swap the photo.
- **FR-12.5** The full image shall be stored as a separate blob keyed by its hash. A receiver shall accept it only if its SHA-256 equals the hash in a verified post; otherwise it is discarded.
- **FR-12.6** Sync shall add a fifth step after TRANSFER: IMAGE REQUEST and IMAGE TRANSFER. A phone requests only the full images for posts it holds and lacks images for, urgent first then newest, and receives them as file payloads over the same connection.
- **FR-12.7** Text and thumbnails shall always sync before any full image, so a short encounter still delivers the notice.
- **FR-12.8** A setting “Receive photos” shall offer Full images (default), Thumbnails only, and Never. With Never, no image data is stored and the card shows “Photo not downloaded”.
- **FR-12.9** At most 20 MB of image data shall be accepted per sync session and at most 150 MB of full images stored in total. When the cap is reached, the oldest full images are evicted first (text and thumbnail stay) and may be fetched again later.
- **FR-12.10** FR-7.6 is amended for photo posts: a post record may hold up to 2 KB of text fields plus the thumbnail, at most 26 KB in total.
- **FR-12.11** The feed card shall show the thumbnail at once, switch to the full image when it arrives, and open it full screen on tap. Images shall be decoded at display size to keep memory low.
- **FR-12.12** Photos from authors who are not trusted shall appear blurred until tapped (setting, default on), so no one is shown an unwanted image without a choice.
- **FR-12.13** Deleting or expiring a post shall delete its thumbnail and its full-image blob, unless another live post references the same hash.

**Data additions.** The posts table gains `image_hash` (BLOB, 32 bytes, nullable), `image_thumb` (BLOB, nullable), `image_w`, `image_h` and `image_mime`. A new `images` table holds `hash` (primary key), `path`, `size`, `last_used_at` and `state` (missing, requested, stored). Full images live in the app’s private files directory, not in the database, so NFR-7 (20 MB database) still holds; image storage has its own 150 MB cap.

**Dependencies.** `image_picker` (uses the Photo Picker where available), `flutter_image_compress`, and the existing `cryptography` package for SHA-256.

### 3.13 Reactions and acknowledgements

**Description:** Readers can respond to a post with a small signed reaction, and the author can mark a post resolved. Reactions spread by the same gossip mechanism as posts, so counts are eventually consistent and approximate.

| Reaction | Who can send | Meaning |
| --- | --- | --- |
| Noted | Any reader | “I have seen this” |
| Helpful | Any reader | The notice was useful |
| I can help | Any reader, on Help and Lost and Found posts only | Offers help, or “I have it” |
| Resolved | Post author only | The need is met or the item is returned |

- **FR-13.1** A reader shall have at most one reaction (Noted, Helpful or I can help) per post. Choosing a different one replaces it; choosing the same one removes it.
- **FR-13.2** A reaction record shall contain the post ID, reactor public key, type (or “none” for removal), `createdAt`, and an Ed25519 signature over those fields. Its size shall not exceed 256 bytes.
- **FR-13.3** For the same post and reactor key, the record with the latest `createdAt` wins; ties are broken by the lower signature bytes. Older records shall be discarded.
- **FR-13.4** A Resolved record is valid only if the reactor key equals the post’s author key. A resolved post shows a Resolved badge and leaves the pinned group; it still expires normally.
- **FR-13.5** The card shall show counts per type (distinct reactor keys) and the user’s own reaction. The detail screen shall label counts “seen on this phone”, because no phone has met every reactor.
- **FR-13.6** Reactions shall sync through a per-post digest. INVENTORY shall add, for each post, the reaction count and a 64-bit hash of the sorted `(reactor key, createdAt)` pairs. Where digests differ, the peers swap those pairs for that post only and request the records they lack.
- **FR-13.7** A reaction shall be accepted only for a post the phone already holds and has verified, and shall expire together with its post.
- **FR-13.8** Limits: at most 500 reactions stored per post, 30 reactions created per hour on one device, and 1,000 reaction records accepted per sync session.
- **FR-13.9** The system shall notify the post’s author locally when the post receives an “I can help” reaction (setting, default on for Help posts), at most once per post per hour.
- **FR-13.10** Because keys are free to create, counts are not proof of agreement. The UI shall not present them as votes, and v1 shall not use them to rank the feed.

### 3.14 Background synchronisation service

**Description:** Without this service, phones exchange posts only while the app is open, which is rare. An optional foreground service keeps discovery and sync running with the screen off, behind a visible notification.

- **FR-14.1** A setting “Keep sharing in the background” (default off) shall start and stop the service. The user shall start it from the UI, because Android 12 and later restrict starting foreground services from the background.
- **FR-14.2** The service shall declare the connected-device foreground service type (required on Android 14 together with its permission) and show a persistent notification with the peer count, last sync time and a Stop action.
- **FR-14.3** The sync engine shall run inside the service, so a post received while the app is closed is validated and stored, and Alerts are notified as in section 3.10.
- **FR-14.4** Background discovery shall duty-cycle: 20 seconds of advertising and discovery every 2 minutes, continuous while a sync session is running, and every 5 minutes after 30 minutes without finding a peer. These values shall be tunable constants.
- **FR-14.5** The service shall pause when battery is below 15 percent or Battery Saver is on, resume when both clear, and say so in its notification.
- **FR-14.6** The service shall show a reminder notification every 7 days offering to stop it.
- **FR-14.7** The app shall explain manufacturer battery optimisation (Xiaomi, Oppo, Vivo and Samsung often kill background services) on one screen with a shortcut to the system setting. Pilot builds installed as APK files may request the battery optimisation exemption; a Play Store build shall not rely on it.
- **FR-14.8** The service shall not restart after a device reboot in v1; the user restarts it from the app.
- **FR-14.9** The UI and the service shall share one database safely (drift’s shared isolate connection or a single writer), so no write is lost or corrupted.
- **FR-14.10** Target: background sharing costs at most 2 percent battery per hour averaged over the duty cycle on a mid-range phone, measured in the pilot. If it is exceeded, the intervals in FR-14.4 are lengthened.

**Dependencies.** `flutter_foreground_task` (or `flutter_background_service`) and a battery status plugin.

### 3.15 Open posting and campus moderation

Posting is open to everyone, with no approval step and no administrator role. The controls below limit the damage an open network can take.

- **FR-15.1** Any installation may post in any category, including Alert, without an account, invite or approval.
- **FR-15.2** Each author key shall be limited to 2 Alert posts per 24 hours. Receivers drop extra Alerts from that key, and the create screen shows the remaining allowance before the user writes.
- **FR-15.3** Alerts from authors who are not trusted are still pinned and notified, but the card shall show the author’s fingerprint and the text “Author not in your trusted list”. Trusted authors (FR-9.5) get a star.
- **FR-15.4** The post detail screen shall offer Block author, Hide post, and Report as spam. Report as spam hides the post and blocks the author on this phone. Reports are local only; nothing is shared.
- **FR-15.5** After the user hides two posts from the same author key, the system shall suggest blocking that key.
- **FR-15.6** When two different keys use the same display name, each post shall show a name-collision warning, so impersonation is visible. The fingerprint is always shown.
- **FR-15.7** Onboarding shall show a short community code (no harassment, no personal data of others, no false alerts) and state that posts are public and cannot be recalled from phones that already hold them, except by the author’s signed deletion.
- **FR-15.8** The app should let a user add an official author (for example a warden) to the trusted list by scanning a QR code that carries that author’s public key and name. This gives the campus a trust anchor without an admin role.

**Dependencies.** A QR scanning and generating plugin (for example `mobile_scanner` and `qr_flutter`) for FR-15.8.

## 4. External Interface Requirements

### 4.1 User interface

| Screen | Purpose |
| --- | --- |
| Onboarding | Name, permissions, one-screen explainer |
| Feed | Pinned urgent section, filtered list, status bar showing peers |
| Create Post | Category selector, title, text, expiry picker, character counter |
| Post Detail | Full text, author fingerprint, verified badge, block, hide, delete (own posts) |
| Nearby / Sync Status | Peers, last sync times, counters |
| Settings | Items from FR-11.2 |
| Blocked and Trusted | Manage lists |

The UI shall follow Material 3, support light and dark themes, and be usable one-handed on a 5 to 7 inch screen. Alert posts shall use high-contrast colour plus an icon, never colour alone.

### 4.2 Hardware and communication interfaces

- **IR-1** Bluetooth and Wi-Fi radios via the Google Nearby Connections API (through `nearby_connections`).
- **IR-2** Android permissions: `BLUETOOTH_SCAN`, `BLUETOOTH_ADVERTISE`, `BLUETOOTH_CONNECT`, `NEARBY_WIFI_DEVICES` (Android 13+), `ACCESS_FINE_LOCATION` (Android 12 and below, for discovery), `POST_NOTIFICATIONS` (Android 13+), and `FOREGROUND_SERVICE` (and the connected-device service type on Android 14) for the background sync service in section 3.14.
- **IR-3** The app shall run with reduced functionality (local feed only) if permissions are denied, and shall explain what is missing.

### 4.3 Software interfaces

| Component | Use |
| --- | --- |
| `nearby_connections` | Discovery, connection, byte payload transfer |
| `drift` (SQLite) | Posts, tombstones, blocked and trusted authors, sync log |
| `uuid` | Post ID generation |
| `cryptography` | Ed25519 signing, SHA-256 fingerprints |
| `flutter_local_notifications` | Urgent alert notifications |
| Secure storage plugin (for example `flutter_secure_storage`) | Private key storage in Keystore |

## 5. Data Requirements

### 5.1 Logical data model

**Posts table**

| Field | Type | Notes |
| --- | --- | --- |
| id | TEXT (UUID) | Primary key |
| author\_key | BLOB (32 bytes) | Ed25519 public key |
| author\_name | TEXT | Self-asserted, signed |
| category | INTEGER | 0 notice, 1 lost and found, 2 alert, 3 help |
| title | TEXT | Optional |
| body | TEXT | 1 to 500 characters |
| urgent | BOOLEAN | Derived from category or flag, signed |
| created\_at | INTEGER | UTC milliseconds |
| expires\_at | INTEGER | UTC milliseconds, indexed |
| signature | BLOB (64 bytes) | Ed25519 signature |
| received\_at | INTEGER | Local time first stored |
| source | INTEGER | 0 own, 1 received |
| hidden | BOOLEAN | Local hide only |
| deleted | BOOLEAN | Set when a tombstone applies |

**Tombstones table:** post\_id, author\_key, deleted\_at, expires\_at, signature.

**Authors table:** author\_key, last\_known\_name, blocked (bool), trusted (bool).

**SyncLog table:** session\_id, started\_at, peer\_token, posts\_sent, posts\_received, outcome.

Indexes: `expires_at`, `(urgent, created_at)`, `author_key`.

### 5.2 Wire format

Messages are binary or compact JSON with a one-byte type tag, protocol version and payload. Posts are serialised with the same canonical encoding used for signing, followed by the signature. Chunking is applied when a payload exceeds the Nearby Connections byte payload limit.

### 5.3 Clock handling

Because phones have no shared time source, the system shall: accept posts with `createdAt` up to 5 minutes ahead of local time; compute display times from the signed absolute timestamps; and expire by comparing `expiresAt` to local time with a 2 minute grace. A post from a device with a badly wrong clock may therefore expire early or late on other phones; this is an accepted limitation, and the UI should warn the user when their own clock appears to be off.

### 5.4 Data retention and privacy

All data stays on the device. No analytics, telemetry or advertising identifiers are collected. Posts are public to every nearby user by design, and the create screen shall say so plainly.

## 6. Non-Functional Requirements

### 6.1 Performance

- **NFR-1** Local feed shall render 1,000 posts with scrolling at 60 fps on a mid-range 2020 phone.
- **NFR-2** After a connection is established, syncing 100 new posts shall complete within 10 seconds.
- **NFR-3** Post creation to local availability shall take under 300 ms.
- **NFR-4** Peer discovery shall find a phone within radio range within 30 seconds in typical conditions.
- **NFR-5** The inventory exchange shall use under 100 KB for 1,000 posts.

### 6.2 Battery and resources

- **NFR-6** The app shall not use continuous high-power scanning; discovery shall duty-cycle (for example 15 seconds active, 45 seconds rest) when no peers are found.
- **NFR-7** Database size shall stay under 20 MB with the storage cap in FR-9.6.
- **NFR-8** Foreground use with sharing on should cost no more than roughly 5 percent battery per hour on a typical device (target, to be measured).

### 6.3 Reliability

- **NFR-9** Sync shall be idempotent and crash-safe: each post is stored in its own transaction, and an interrupted session shall never corrupt the database.
- **NFR-10** Duplicate receipt of the same post shall have no visible effect.
- **NFR-11** The app shall recover automatically from connection drops and resume discovery.
- **NFR-12** Schema migrations shall be managed by `drift` and tested from every released version.

### 6.4 Usability

- **NFR-13** A new user shall be able to create their first post within 60 seconds of installation.
- **NFR-14** Primary text shall meet WCAG AA contrast and support system font scaling to 200 percent.
- **NFR-15** Strings shall be externalised to allow later translation (Hindi and Marathi are the first candidates).

### 6.5 Maintainability and portability

- **NFR-16** Code shall be layered: UI, state management, repositories, and a sync service behind an abstract `TransportService` interface, so the transport can be replaced (for example by raw BLE or Wi-Fi Direct) or faked in tests.
- **NFR-17** Unit test coverage of the validation pipeline, signing, expiry and inventory diffing shall be at least 80 percent.

### 6.6 Compatibility

- **NFR-18** The app shall run on Android 8.0 and above and on screens from 4.7 inches to tablets.

## 7. Security Requirements

| ID | Requirement |
| --- | --- |
| SEC-1 | Private keys shall be stored only in Keystore-backed secure storage |
| SEC-2 | All received posts shall be verified before storing or forwarding |
| SEC-3 | The transport shall use the encrypted channel provided by Nearby Connections, though signature verification, not the channel, establishes authorship |
| SEC-4 | Advertised names shall be random per session to reduce device tracking |
| SEC-5 | The app shall never execute or render received content as HTML, links shall be shown as plain text, and text shall be sanitised for control characters |
| SEC-6 | Size, count and rate limits (FR-7.6, FR-7.7, FR-9.4) shall bound resource-exhaustion attacks |
| SEC-7 | Replay of a deleted post shall be blocked by retaining tombstones until expiry |

### 7.1 Threat model and known limits

| Threat | Mitigation | Residual risk |
| --- | --- | --- |
| Spam flood from one device | Per-author cap, per-session cap, blocking | An attacker can generate many fresh keys; trusted-author list and local hide help |
| Forged post using another’s name | Signature bound to public key; fingerprint shown | Users must compare fingerprints to be sure |
| Tampering in transit | Signature covers all fields | None for content; metadata is visible |
| Device tracking by advertisement | Random session tokens | Radio-level tracking is not fully prevented |
| Fake alerts | Alert TTL cap, trusted-author star, visible fingerprints | Social trust is still needed |
| Clock manipulation | Future-dated limit, TTL caps | Early or late expiry is possible |

## 8. Constraints, Risks and Open Issues

- **Android background limits.** Android may stop discovery when the app is not in the foreground; a foreground service with a visible notification may be needed for a real-world pilot.
- **Nearby Connections reliability.** Behaviour varies across manufacturers, so testing on at least 4 devices from different brands is required.
- **Cold start.** The network is useful only when several people run the app; onboarding should encourage seeding a building or event.
- **Identity abuse.** Free key creation means block lists are only partly effective; a future web-of-trust or admin-endorsement scheme may be needed.
- **Open question:** should urgent Help posts notify, or only Alerts? To be decided after user testing.

Additional risks from photos, reactions, the background service and open posting:

- **Photo bloat.** Every phone becomes a photo relay. Two-tier transfer, the 150 MB cap and the Receive photos setting limit this, and only one connection at a time shall carry image files.
- **Unwanted or explicit images.** Blur-by-default, local hide and block help, but with open posting and no central moderation this cannot be fully prevented.
- **Background service killed.** Some manufacturers kill foreground services; the pilot must be tested on the brands students actually use.
- **Inflated reactions.** Throwaway keys can inflate counts, so counts are informational only.
- **Alert abuse.** Any key can trigger a loud notification, limited to 2 per day per key. Open question for the pilot: should Alerts from unknown keys notify loudly, or silently until the author is trusted?
- **Radio contention.** Large image transfers on several connections at once slow text sync; text always goes first.

## 9. Acceptance Criteria and Verification

| Milestone | Acceptance test |
| --- | --- |
| M1: Local feed | Create, list and delete posts offline with persistence across restarts |
| M2: IDs and expiry | Expired posts vanish; duplicate IDs are rejected on insert |
| M3: Two-phone send | A post created on phone A appears on phone B in airplane mode with Bluetooth and Wi-Fi on |
| M4: Auto-sync | Phones exchange inventories and send only the missing posts; a third phone receives A’s post via B when A is gone |
| M5: Trust and alerts | Tampered post is rejected; blocked author’s posts vanish; an Alert triggers a notification once |

Additional test scenarios: 5 or more devices in one room; interrupted connection mid-transfer; clock set 1 hour wrong; 1,000 post stress test; permission denial paths; Android 8, 12, 13 and 14 devices.

Acceptance tests for the extended features:

| Milestone | Acceptance test |
| --- | --- |
| M6: Reactions | Phone A reacts to B’s post; after A leaves, phone C receives the reaction via B; counts match after sync; a Resolved record from a non-author is rejected |
| M7: Photos | A photo with GPS data is attached and the shared file has no EXIF; an image with a wrong hash is discarded; in a 10-second encounter the text and thumbnail arrive before the full image; the storage cap evicts only the oldest full image |
| M8: Background sync | With the screen off and the app swiped away, two phones exchange a post within 5 minutes; the service pauses at 14 percent battery; a 1-hour run on 3 phone brands keeps the service alive on Android 14 |
| M9: Open posting | A third Alert from one key in 24 hours is dropped by peers; two keys with one display name show a collision warning |

## 10. Build Plan (traceability)

| Step | Deliverable | Requirements covered |
| --- | --- | --- |
| 1 | Local feed with drift (create, list, delete) | FR-2, FR-3, FR-4.1, FR-4.4 |
| 2 | UUID and expiry logic | FR-2.4, FR-5 |
| 3 | Two-phone connection, single post send | FR-6, IR-1, IR-2 |
| 4 | Auto-sync with ID exchange | FR-7, NFR-2, NFR-9 |
| 5 | Signing, blocking, notifications | FR-1, FR-8, FR-9, FR-10, SEC-1 to SEC-7 |
| 6 | Hardening, tests, pilot in a hostel or society | NFR, section 9 |

Before step 6 (hardening and pilot), the extended features are built in this order, each reusing the one before: step 5a reactions (FR-13), which reuse signed records and the inventory digest; step 5b photos (FR-12), which add the blob transfer step; step 5c the foreground service (FR-14), once sync is stable enough to leave running. The open-posting controls (FR-15) are built alongside step 5a.

## 11. Appendix: Example Post Record

```json
{
  "v": 1,
  "id": "3f2b8a9e-6c1d-4e0a-9b7f-1a2c3d4e5f60",
  "author": "<base64 Ed25519 public key>",
  "name": "Shubham",
  "cat": 2,
  "title": "Water supply off",
  "body": "Water tank cleaning today, supply off 2 to 5 pm.",
  "urgent": true,
  "created": 1766102400000,
  "expires": 1766188800000,
  "sig": "<base64 Ed25519 signature>"
}
```

### 11.1 Example post with a photo

```json
{
  "v": 1,
  "id": "8c41d2f0-27ab-4c19-a3d5-6e0f9b1c7a22",
  "author": "<base64 Ed25519 public key>",
  "name": "Shubham",
  "cat": 1,
  "title": "Black wallet found",
  "body": "Found near Block C mess. Describe it to claim.",
  "urgent": false,
  "image": {
    "hash": "<base64 SHA-256 of full image>",
    "w": 1280,
    "h": 960,
    "mime": "image/webp",
    "thumb": "<base64 256 px thumbnail>"
  },
  "created": 1766102400000,
  "expires": 1766707200000,
  "sig": "<base64 Ed25519 signature>"
}
```

### 11.2 Example reaction record

```json
{
  "v": 1,
  "post": "8c41d2f0-27ab-4c19-a3d5-6e0f9b1c7a22",
  "reactor": "<base64 Ed25519 public key>",
  "type": "i_can_help",
  "created": 1766103000000,
  "sig": "<base64 Ed25519 signature>"
}
```
