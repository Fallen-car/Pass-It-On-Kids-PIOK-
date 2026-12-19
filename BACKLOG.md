# Backlog (Post-v1 / Out of Scope)

Good ideas that are explicitly out of scope for v1 per the SRS. Not implemented in v1.

- **iOS peer sync transport**: Add BLE / MultipeerConnectivity implementation behind `SyncTransport` when iOS support is prioritized.
- **Hindi & Marathi translations**: Plug real ARB/localized strings into `AppStrings` (strings are already externalized per NFR-15).
- **Web-of-trust / admin endorsement**: Multi-hop trust signatures to mitigate Sybil key-creation spam beyond local trusted lists.
- **Encrypted key backup**: Password-protected (Argon2id + AES-GCM) export file for FR-1.5 key backups.
- **Boot auto-restart option**: Optional `RECEIVE_BOOT_COMPLETED` receiver for background sync service (explicitly excluded in FR-14.8 for v1).
- **Multi-device pilot telemetry export**: Opt-in local CSV export of `SyncLog` for hostel pilot measurement (without any internet upload).
- **Adaptive battery interval tuning**: Auto-adjust duty-cycle constants based on observed battery drain over time.
- **Unit test coverage LCOV dashboard**: Automated CI check enforcing NFR-17 ≥ 80% coverage threshold.
