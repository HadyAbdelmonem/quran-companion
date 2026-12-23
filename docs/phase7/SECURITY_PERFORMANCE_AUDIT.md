# Phase 7 — Security/privacy + performance audit (23 Dec 2026)

Local only, no push. Tooling: `tool/security_audit.py` (35
checks, all PASS), `tool/test_security_audit.py` (6 tamper
tests), `tool/license_inventory.py` (LC-01), `tool/verify.sh
--up-to-phase 7`. This audit proves **configuration matches the
allowlists**; device behaviour (PR-07, RC-09, NT-01, DS-02,
PF-01 device targets) remains PENDING_HUMAN — an emulator/VM
never passes a DEVICE gate (§27).

## Defects found and fixed in Phase 7

1. **Android backup exclusion pointed at the wrong directory
   (PR-04).** Rules excluded `database/recitation.db`, but
   `path_provider` puts documents in `getDir("flutter")` =
   `app_flutter/` (verified in the locked
   `path_provider_android` 2.3.2 source:
   `getApplicationDocumentsPath` → `getDir('flutter')`;
   `getApplicationSupportPath` → `filesDir`). Recitation
   sessions could have entered cloud backup/device transfer.
   Fixed: both `backup_rules.xml` (pre-API-31) and
   `data_extraction_rules.xml` (cloud-backup + device-transfer)
   now exclude `root/app_flutter/recitation.db` + `-wal`/`-shm`/
   `-journal` side files, keep the `database/` exclusions, and
   keep `file/recordings|audio|models/` (support = filesDir).
2. **iOS `isExcludedFromBackup` was not implemented (PR-04).**
   Added `lib/core/backup_exclusion.dart` +
   `ios/Runner/AppDelegate.swift` channel
   `quran_companion/backup`: at startup (`openDatabases`) the
   `recordings/`, `audio/`, `models/` directories are created
   and flagged, plus `recitation.db` + side files. Unit-tested
   with a mock channel; Swift is uncompiled here (no macOS,
   BLD-02 NOT_RUN) and must be verified in macOS CI/device.
3. **Cleartext traffic was implicit.** Manifest now sets
   `android:usesCleartextTraffic="false"` explicitly; production
   code contains no `http://` URL.
4. **Licence inventory was incomplete/stale (LC-01).**
   Transitive packages (sqflite, flutter_cache_manager, http,
   uuid, …) were missing and `material_ui`/`cupertino_icons`
   versions were stale. `tool/license_inventory.py` now
   generates the full locked inventory (222 packages across
   pubspec.lock + Cargo.lock) classified offline from local
   LICENSE files / cargo `license` fields; zero UNVERIFIED.
   `shared_preferences`/`permission_handler`/
   `flutter_onnxruntime` are documented as not installed.

## Audit results (all PASS, 23 Dec 2026)

- **PR-01:** manifest permissions exactly match
  `permissions_allowlist.json` (INTERNET, RECORD_AUDIO,
  WAKE_LOCK, FOREGROUND_SERVICE,
  FOREGROUND_SERVICE_MEDIA_PLAYBACK, POST_NOTIFICATIONS,
  RECEIVE_BOOT_COMPLETED); no exact-alarm/location/contacts/
  calendar/photos/broad-storage/ad-ID; iOS mic purpose string +
  audio background mode only, no location/contacts/photo keys;
  no analytics/ads/crash packages among 222 locked packages.
- **Exported components:** only `.MainActivity` (launcher) and
  audio_service's `AudioService`/`MediaButtonReceiver`
  (required for media-browser/lock-screen controls) are
  exported; notification receivers are `exported=false`.
- **PR-03:** production HTTPS hosts = `{everyayah.com}` only;
  `tilawa.dev` is reached only inside the SDK's model download;
  allowlist destinations exactly those two; `telemetry: false`
  forced in code; problem-report APIs (`sendReport` etc.) never
  called.
- **PR-04:** Android rules (both eras, both transfer kinds) +
  iOS flags match §26.2 as above. Automated evidence complete;
  the criterion is AUTO, so PR-04 → PASS. Actual restore
  behaviour is PR-07 (DEVICE, PENDING_HUMAN).
- **Secrets:** 251+ tracked files scanned — no key/secret
  files, no secret-shaped strings (private keys, cloud/GitHub/
  Slack/Google/OpenAI token shapes). Tamper tests prove the
  audit fails on exact-alarm, cleartext-on, removed exclusion,
  planted secret, and an analytics package.
- **RL-02:** `docs/release/data-safety-and-privacy-labels.md`
  names both hosts and every allowlisted permission and states
  no-data-collected/shared; audit enforces the match → PASS.
  RL-01 stays PENDING_HUMAN (distribution/licence decisions).

## Dependency vulnerability scan — method and limits

Offline tools available in the VM: lockfile inventory +
licence classification (done), analytics/ads package scan
(done), `dart pub outdated` has no offline mode and no
advisory database is present locally; `cargo-audit`/
`cargo-deny` are not installed and their advisory DBs need
network. **No vulnerability verdict is claimed.** Before any
public release, run with network: `flutter pub outdated`,
GitHub Dependabot alerts on the pushed repo, and
`cargo audit` — recorded in HUMAN_TASKS.md. Known watch item:
transitive `js` 0.7.2 (discontinued upstream, via
audio_service_web) — already noted in LICENSES.md.

## Performance (§29) — VM-measurable proxies only

Method: `test/unit/phase7_test.dart`, synthetic labelled data
(6,236 synthetic texts/rows — not Qur'an text, §27), VM host,
debug test build. Device targets (§29 reference phones,
profile/release) are NOT measured here; PF-01 stays
PENDING_HUMAN.

| §29 target | VM proxy result | Status |
|---|---|---|
| Search ≤300 ms | Dart-fallback phrase/all-words over 6,236 synthetic texts: median **66.4 ms** (min 63.8, max 78.8, n=21). Production uses the Rust bridge | proxy PASS, device PENDING_HUMAN |
| Cold start ≤2.5 s | DB open + page query over 6,236 rows: **8 ms** (11 rows); full cold start needs a device build | proxy only, PENDING_HUMAN |
| Page swipe ≥95% frames ≤16 ms | not measurable in VM | PENDING_HUMAN |
| Local audio start ≤500 ms | not measurable in VM (AU-03 device) | PENDING_HUMAN |
| Live highlight lag ≤1.5 s | live mode not enabled (D-14) | NOT_RUN |
| 30-min session no crashes | not run | PENDING_HUMAN |
| Download size ≤200 MB/arch excl. audio/model | APK build BLOCKED in VM (below); shipped assets today = 890 B (content seed absent), `lib/` source 1.22 MB, tracked tree 2.35 MB — no size verdict without a build | BLOCKED/PENDING_HUMAN |

## Backup/restore + clear-all + migrations

- Restore simulation test: study DB copy restores bookmarks;
  `recitation.db`/recordings/audio/models are separate
  excluded stores (§26.2). Real OS restore = PR-07 DEVICE.
- PR-06 clear-all re-verified in the full suite (Phase 6 test:
  tables + files + notifications, content kept).
- DB-01 migration matrix complete: app v1→v4, v2→v4, **v3→v4
  (new)**, recitation v1→v2 — user data kept in both DBs →
  DB-01 PASS.

## Builds

- Android debug APK attempted once 23 Dec 2026: **BLOCKED** —
  Gradle wrapper download fails through the VM proxy
  (`javax.net.ssl.SSLException: Unsupported or unrecognized
  SSL message`, broken pipe) and the VM SDK has platform 36
  only while compileSdk is 37. BLD-01 stays BLOCKED here;
  CI/owner Windows with platform 37 must run it.
- iOS: NOT_RUN (no macOS). No signed/store readiness claimed.
