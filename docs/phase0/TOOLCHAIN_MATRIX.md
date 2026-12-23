# Quran Companion — Phase 0 Toolchain & Package Matrix

- **Research stream:** A (toolchain / packages)
- **Access date for all web sources:** 23 December 2026
- **Spec baseline:** v4.1 approved by owner Hady Abdelmonem on 23 Dec 2026; Flutter + Rust mandatory; Android + iOS; default minimum OS **Android API 24 / iOS 15** (decision D-06); offline-first; no backend, no analytics.
- **Method:** Web search + opening official pages (Flutter docs, Rust blog, Apple Developer, pub.dev). Secondary trackers (packagetrack.dev, gitranks.com, dartmonitor.dev, blogs) were used only to corroborate dates/latest-version pointers and are labelled *secondary* where relied on. Anything not confirmed on an official page is marked **UNVERIFIED** — no version in this file is invented.
- **Scope limits honoured:** Local work only. Nothing pushed, nobody contacted, no toolchain installed, none of the owner's downloaded skills used.

---

## 1. Executive verdict

1. **API 24 / iOS 15 (D-06) is exactly Flutter 3.50's own floor.** Flutter's supported-platforms page (3.50) lists Android **24–37** supported (23 and earlier unsupported) and iOS **15–27** supported (14 and earlier unsupported). D-06 therefore needs no raising for Flutter itself, and cannot go lower on current stable.
2. **One candidate forces a raise: ONNX.** The maintained ONNX plugin, `flutter_onnxruntime` 1.10.0, states on its official pub.dev page: *"ONNX Runtime requires at least iOS 16 and macOS 14."* Adopting it as-is raises the iOS floor to **16**, breaking D-06. The older `onnxruntime` package (1.4.1, last updated 27 Mar 2024) is effectively unmaintained. Alternatives seen (`lib_onnx` 0.3.1, iOS 15.1+; `fonnx`, iOS 15.1+) still exceed iOS 15.0 exactly and are young/small. **This is the single biggest Phase 0 decision from this stream:** raise iOS to 16, defer ONNX/recitation-model work, run the model in Rust (e.g. via the Rust core) instead of a Flutter plugin, or accept a 15.1 floor. No option was chosen here — owner/coordinator decision.
3. **Everything else in the candidate set is compatible with API 24 / iOS 15** at its latest stable, subject to the build-time (not runtime) requirements in §5–§7 — notably `flutter_local_notifications` 23.x requiring compileSdk 37 + core-library desugaring + AGP ≥ 9.1.1 with built-in Kotlin (secondary-sourced, see §7), and several packages now requiring Flutter ≥ 3.44 / Dart ≥ 3.12.
4. **Do not add `sqlite3_flutter_libs`.** It is end-of-life (`0.6.0+eol`, "Not used anymore, update to version 3.x of package:sqlite3 instead" — official pub.dev publisher page). Drift 2.36.0 + `sqlite3` 3.9.3 is the current path.
5. **Exact Flutter patch VERIFIED by coordinator 23 Dec 2026** from Flutter's official releases JSON (https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json): current stable = **Flutter 3.50.4 / Dart 3.14.4**, released 2026-12-21, archive `stable/linux/flutter_linux_3.50.4-stable.tar.xz` (1,523,115,192 bytes). Pin 3.50.4 in CI/VM/owner setup.

---

## 2. VM audit (coordinator-verified 23 Dec 2026)

> The coordinator verified on **23 December 2026** by running `command -v` for each tool that this build VM has **none** of: `flutter`, `dart`, `rustc`, `cargo`, `java`, `adb` (git 2.43.0 and node present; Linux x86_64, 4 cores, ~7.8 GiB RAM, 147 GB disk free). Phase 0 installed nothing. Owner then authorized Phase 1 immediately after Phase 0, including a scripted toolchain install attempt in the VM (§42); results are recorded in PROJECT_STATUS.md. Consequences for this matrix:
>
> - No local `flutter --version`, `pub get`, codegen, or build verification was possible in this stream. Every compatibility claim below is documentary, not build-proven.
> - First real verification must happen in CI (see §3) or on the owner's Windows machine.

| Tool | Present on VM (23 Dec 2026) | Source |
|---|---|---|
| flutter | No | Coordinator audit 23 Dec 2026 |
| dart | No | Coordinator audit 23 Dec 2026 |
| rustc / cargo | No | Coordinator audit 23 Dec 2026 |
| java (JDK) | No | Coordinator audit 23 Dec 2026 |
| adb / Android SDK | No | Coordinator audit 23 Dec 2026 |
| Xcode / CocoaPods | N/A (Linux VM) | — |

---

## 3. Build-location decision (spec §42)

Per spec §42, as handed to this stream:

- **CI is the source of truth** for builds and tests (the VM cannot build; see §2).
- **iOS builds run on macOS CI, no-codesign** (`flutter build ios --no-codesign` style verification) until signing/TestFlight is set up.
- **Owner device testing happens on Hady's Windows machine** (Android device/emulator), with code/summary shown to him before any push, per his standing rule.
- Implication for this matrix: CI images must provide Flutter 3.50.x, Rust 1.100.1, JDK 17+, Android SDK (compileSdk 36 template default; **37 if `flutter_local_notifications` 23.x is adopted**, §7), and for iOS a macOS runner with **Xcode 26+** (App Store upload requirement since 28 Apr 2026; also Xcode 26's deployment-target range starts at iOS 15, matching D-06) and Swift Package Manager (default since Flutter 3.44; CocoaPods trunk became read-only 2 Dec 2026).

---

## 4. Core toolchain

| Component | Latest stable (23 Dec 2026) | Released | License | Notes / constraints |
|---|---|---|---|---|
| Flutter | **3.50.4** (exact patch UNVERIFIED from official archive; 3.50.3 confirmed) | 3.50.0: 11 Nov 2026; 3.50.3: 10 Dec 2026; 3.50.4: ~21 Dec 2026 (secondary) | BSD-3-Clause | Stable channel. Bundled Material/Cupertino libraries formally deprecated in 3.50 in favour of standalone `material_ui`/`cupertino_ui` packages — new code should expect `material_ui` imports (go_router 18 already migrated). |
| Dart (bundled) | **3.14.4** with Flutter 3.50.4; **3.14.3** with 3.50.3 | Dec 2026 | BSD-3-Clause | Dart is not chosen independently; it ships with Flutter. Several candidate packages require Dart ≥ 3.12 (Flutter ≥ 3.44). |
| Rust | **1.100.1** | 27 Nov 2026 (1.100.0: 12 Nov 2026) | MIT OR Apache-2.0 | Official Rust blog index lists "Nov. 27 — Announcing Rust 1.100.1" as the newest release post on 23 Dec 2026; no 1.101 post yet (secondary sources expect 1.101.0 on 24 Dec 2026 — i.e. tomorrow; re-check before pinning). Edition 2024 is current. Pin via `rust-toolchain.toml` in CI. |
| flutter_rust_bridge (pub) | **2.13.0** (prerelease 2.14.0-beta.2 exists — do not use) | 23 Aug 2026 (pub.dev "Updated") | MIT | Dart constraint: requires Dart ≥ 3.9.2 / Flutter ≥ 3.35.3 (per a dependent package's changelog, secondary). Satisfied by Flutter 3.50. |
| flutter_rust_bridge (crate) | **2.13.0** | Aug 2026 (secondary: crates.io mirrors) | MIT | **Exact-version lockstep:** codegen CLI, Dart runtime package, and Rust crate must all be *exactly* the same version, or runtime `StateError`. Pin `=2.13.0` in Cargo.toml, `2.13.0` (exact, not `^`) in pubspec, and `cargo install flutter_rust_bridge_codegen --version 2.13.0 --locked` in CI. Codegen crate MSRV ~1.74 (secondary) — far below Rust 1.100.1. |
| Android Gradle Plugin | Template default **9.3.1**; minimum **9.1.1**; **AGP 10 not supported** | With Flutter 3.50 | Apache-2.0 | Official Flutter breaking-change page (opened 23 Dec 2026). |
| Gradle | Template default **9.5.0**; minimum **9.3.1** (AGP 9.3.1 requires Gradle ≥ 9.5.0) | With Flutter 3.50 | Apache-2.0 | Official Flutter page, as above. |
| JDK | **17 minimum** (Gradle 9 requires Java 17+) | — | GPLv2+CE (OpenJDK) | Official Flutter page. CI/owner machine must not default to an older JDK; check `flutter doctor -v`. |
| Kotlin Gradle Plugin | **2.4.20** template default / **2.4.10** minimum *when applied* | With Flutter 3.50 | Apache-2.0 | AGP 9 has built-in Kotlin; Flutter 3.50 templates still write `android.builtInKotlin=false` + `android.newDsl=false` for plugin compatibility. Applying KGP is deprecated on AGP 9 and warns. Plugins that still apply KGP manually are a future AGP-10 blocker — check each plugin at scaffold time. |
| Android SDK levels (Flutter 3.50 template) | compileSdk **36**, targetSdk **36**, minSdk **24** | Nov 2026 | — | minSdk 24 = D-06 exactly. Flutter 3.50 stops the build if minSdk < 23 and rewrites hardcoded 16–23 to 24 (secondary). `flutter_local_notifications` 23.x may force compileSdk **37** (§7) — compileSdk above targetSdk is allowed. |
| Xcode | **26 or later** required for App Store Connect uploads since 28 Apr 2026 (iOS 26 SDK); Flutter add-to-app docs say Xcode 15+ minimum for integration, which is *not* sufficient for store upload | — | Apple proprietary | Official Apple "Upcoming Requirements" page (opened 23 Dec 2026). Xcode 26/27 deployment-target range starts at **iOS 15** (Apple system-requirements page, secondary snippet) — D-06 is the lowest target current Xcode accepts. Since 9 Sep 2026 uploaded apps must target iOS 13+ (Apple) — D-06's 15 satisfies this. |
| iOS dependency manager | **Swift Package Manager** (default since Flutter 3.44); CocoaPods in maintenance mode, **trunk read-only since 2 Dec 2026** | — | — | Official Flutter iOS project-setup page (opened 23 Dec 2026). New project: SPM only; verify every plugin ships `Package.swift` (audio_service score page says "Swift PM-ready"; flutter_onnxruntime recommends SPM). Do not start a Podfile-based setup. |

---

## 5. Compatibility matrix — candidate pub packages

All versions are latest **stable** on pub.dev as of 23 Dec 2026. "Min OS" is the package's own floor where found; where the package is pure Dart or follows Flutter's floor, that is stated. **UNVERIFIED** = not confirmed on an official page in this pass; verify at scaffold/`pub get` time in CI.

| Package | Latest stable | Published | License | Dart/Flutter constraint | Min Android / iOS | D-06 (API 24 / iOS 15) verdict & notes |
|---|---|---|---|---|---|---|
| `flutter_riverpod` (+ `riverpod`) | **3.5.0** | 6 Nov 2026 | MIT | Dart ≥ 3.12 reported for 3.4.x line (secondary); exact 3.5.0 constraint UNVERIFIED; analysed OK on Flutter 3.50.3 | Pure Dart/Flutter — follows Flutter floor | ✅ Compatible. Riverpod 3.x: `StateProvider` etc. moved to `legacy.dart`; codegen companions are on major **4** (`riverpod_annotation` 4.0.8, `riverpod_generator` 4.0.10, secondary) — do not assume matching majors if codegen is adopted. |
| `go_router` | **18.2.1** | Exact date UNVERIFIED (present by 12 Dec 2026; 18.1.5 was 30 Nov 2026) | BSD-3-Clause | `sdk: ^3.12.0`, `flutter: >=3.44.0` (secondary, from package pubspec) | Pure Dart/Flutter — follows Flutter floor | ✅ Compatible. 18.0.0 migrated to `material_ui`/`cupertino_ui`; app must use the new imports or lose `MaterialPage`/transitions (secondary). Package is "feature-complete" per its pub.dev page — stability, not abandonment. |
| `drift` | **2.36.0** | ~10 Dec 2026 ("13 days ago" on official publisher page, 23 Dec 2026) | MIT | UNVERIFIED exact; supports latest Dart/Flutter per pub.dev score | Follows Flutter floor; SQLite via `sqlite3` 3.x native assets | ✅ Compatible. Reactive SQLite; FTS5 support noted in 2.35 line (secondary) — relevant for Qur'an text search. |
| `drift_dev` (dev) | **2.36.0** | Same as drift | MIT | Matches drift | Dev-only | ✅ Keep drift/drift_dev versions in lockstep; needs `build_runner` (version not researched in this stream). |
| `sqlite3` (transitive/direct) | **3.9.3** | ~7 Dec 2026 ("16 days ago", official publisher page) | MIT (SQLite itself public domain) | UNVERIFIED exact | Follows Flutter floor; 16 KB page-size compatible in 3.x line (secondary) | ✅ This replaces `sqlite3_flutter_libs`. Uses Dart build hooks/native assets to bundle SQLite. |
| `sqlite3_flutter_libs` | 0.6.0+eol — **END OF LIFE, DO NOT USE** | ~Feb 2026 ("10 months ago") | MIT | — | — | ❌ Official pub.dev: "Not used anymore, update to version 3.x of package:sqlite3 instead." Any tutorial/spec text naming it is stale. Same for `sqlcipher_flutter_libs` 0.7.0+eol if encryption is later considered. |
| `just_audio` | **0.10.6** | Date UNVERIFIED | MIT + Apache-2.0 (ExoPlayer/Media3) | Flutter ≥ 3.27 / Dart ≥ 3.6 (secondary) | Android/iOS per Flutter floor; no higher floor found | ✅ Compatible. Designed to pair with `audio_service` + `audio_session` (same author). |
| `audio_service` | **0.18.19** | 29 Jun 2026 (secondary tracker; change: "Migrate Android build files to .kts") | MIT | UNVERIFIED exact; 0.18.18 analysed OK on Flutter 3.50.3, SwiftPM-ready, built-in-Kotlin-ready (official score page) | No higher floor found; iOS 14 Podfile mentioned by a wrapper package (secondary) — below D-06 | ✅ Compatible with just_audio 0.10.6 (multiple pub.dev score pages resolve both together; `audio_service` constrains `audio_session >=0.1.25 <0.3.0`, resolving 0.2.4). ⚠️ 0.18.18's score page flags a **discontinued direct dependency `js`**; whether 0.18.19 removed it is UNVERIFIED — check `pubspec.lock` at scaffold. Slow release cadence (0.18.18 Apr 2025 → 0.18.19 Jun 2026) is a maintenance-risk note, not a blocker. |
| `audio_session` | **0.2.4** | 29 Jun 2026 (secondary) | MIT | UNVERIFIED exact | **minSdk 24** reported (secondary, source-inspected claim) — equals D-06 | ✅ Compatible; its floor reinforces API 24. Configure once (music/speech category, ducking, interruptions); shared by just_audio/audio_service — do not configure twice. Note some guides still show `^0.1.24`; current is 0.2.4 and audio_service accepts it. |
| `record` | **7.2.0** | 11 Nov 2026 | BSD-3-Clause | Flutter ≥ 3.44 / Dart ≥ 3.12 (7.0.0 changelog, official pub.dev changelog page) | No higher OS floor found; platform packages: `record_android` 2.3.0, `record_darwin` 2.0.0 (replaces record_ios/macos), `record_platform_interface` 2.2.0 | ✅ Compatible, analysed OK on Flutter 3.50.3 (official score page). Mic permission still required: Android `RECORD_AUDIO`, iOS `NSMicrophoneUsageDescription`. Whether `record`'s own permission API suffices or `permission_handler` is also needed is an implementation choice (§6). Codec/sample-rate support is device-clamped — recitation capture format (e.g. 16 kHz mono PCM/WAV) must be validated on real devices. |
| `path_provider` | **2.1.7** | Date UNVERIFIED | BSD-3-Clause | UNVERIFIED exact; resolves on Flutter 3.50.3 | Follows Flutter floor | ✅ Compatible. Official Flutter-team plugin. |
| `shared_preferences` | **2.5.6** | Date UNVERIFIED | BSD-3-Clause | UNVERIFIED exact; resolves on Flutter 3.50.3 | Follows Flutter floor | ✅ Compatible. Official Flutter-team plugin. (For anything beyond small prefs, drift is already in the stack.) |
| `flutter_local_notifications` | **23.2.0** | 15 Dec 2026 (secondary tracker; official score page for 23.0.4 shows "Latest: 23.2.0") | BSD-3-Clause | UNVERIFIED exact for 23.2.0 | Runtime: older Android supported via NotificationCompat (docs); no iOS floor above 15 found. **Build-time:** 23.x reportedly requires **compileSdk 37, core-library desugaring, AGP ≥ 9.1.1 with built-in Kotlin** (secondary: dependent packages' pub.dev pages) | ✅ Runtime-compatible with D-06, ⚠️ build requirements exceed Flutter 3.50 template defaults (compileSdk 36, `builtInKotlin=false`). This is the most likely first-build failure; plan compileSdk 37 + desugaring from day one, and test `builtInKotlin=true` against all other plugins. Android 13+ needs `POST_NOTIFICATIONS` runtime permission; exact-alarm scheduling has separate Android 12+ restrictions (not verified in this pass — check before promising adhkar/prayer-time exactness). |
| `permission_handler` | **13.1.1** | 7 Dec 2026 | MIT | Dart ≥ 3.12 / Flutter ≥ 3.44 (13.1.0 changelog, secondary tracker quoting pub.dev) | No higher OS floor found; platform pkgs: android 14.2.1, apple 9.7.0 | ✅ Compatible. Needed only if mic/notification permission UX goes beyond what `record` / `flutter_local_notifications` provide natively; adding it means iOS Podfile/SPM permission macros and Play Console permission declarations must be kept minimal (mic + notifications only) for store review. |
| `flutter_onnxruntime` | **1.10.0** (ONNX Runtime 1.28.0) | 29 Nov 2026 | MIT (plugin and ONNX Runtime) | Min Dart 3.7 (official versions page) | **iOS 16 minimum** (official pub.dev page); Android floor UNVERIFIED; ≥1.5.1 needed for 16 KB page-size Play requirement | ❌ **Forces iOS 15 → 16.** Maintained and current, but breaks D-06. Also: build downloads native binaries at build time (desktop from a repackaged mirror after a Microsoft download outage, per its pub.dev page) — supply-chain/reproducibility note for CI; Android proguard rule required; SPM recommended, CocoaPods clean install currently broken per its docs. |
| `onnxruntime` (older, similarly named) | 1.4.1 | 27 Mar 2024 — **unmaintained** | MIT (secondary) | Min Dart 2.17 | API 21+ claimed (secondary) | ❌ Do not adopt: ~2.75 years without release, pre-dates SPM/AGP 9/16 KB requirements; downstream packages explicitly call it unmaintained. Its lower OS floor does not compensate. |
| `lib_onnx` (alternative) | 0.3.1 (page describes 0.3.0) | 11 Nov 2026 | MIT | Dart ≥ 3.10 | **iOS 15.1+**, Android arm64-v8a/x86_64 only (no armeabi-v7a) | ⚠️ Still breaks exact iOS 15.0, drops 32-bit Android, very young (0.3.x, Nov 2026). Not a D-06 solution as-is. |
| `fonnx` (alternative) | Version UNVERIFIED | Active through Sep 2026 (GitHub) | UNVERIFIED | UNVERIFIED | **iOS 15.1+** (ORT 1.27 Apple binaries) | ⚠️ Same 15.1 issue; not evaluated further. |

---

## 6. Permission notes (mic / notifications)

- **Microphone (recitation):** Android `RECORD_AUDIO` (runtime, API 23+ — always runtime on API 24 floor); iOS `NSMicrophoneUsageDescription` + system prompt. `record` exposes permission checks; `permission_handler` 13.1.1 is available if a unified permission UX (rationale, permanently-denied → settings) is wanted. Decide one path; do not request mic permission at first launch — only on entering recitation practice (store-review and trust reasons, consistent with no-backend/no-analytics positioning).
- **Notifications (adhkar/reminders):** Android 13+ (API 33) `POST_NOTIFICATIONS` runtime permission; media-playback notification from `audio_service` also needs it on Android 13+ or lock-screen controls may not appear (secondary). iOS: `UNUserNotificationCenter` authorization via `flutter_local_notifications`. Exact-time scheduling on Android 12+ may need `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` justification — **UNVERIFIED in this pass**, must be checked against current Play policy before design promises exact prayer/adhkar times.
- **Background audio:** Android foreground service declaration + `FOREGROUND_SERVICE` / `FOREGROUND_SERVICE_MEDIA_PLAYBACK` permissions (API 34+ typing); iOS `UIBackgroundModes: audio`. Both are manifest/plist work in Phase 0 scaffold, not package blockers.

---

## 7. Conflicts & blockers found

1. **ONNX vs D-06 (blocker, decision required).** §5: maintained plugin needs iOS 16; alternatives need iOS 15.1; old plugin unmaintained. Options: (a) raise iOS floor to 16 (owner decision, revises D-06); (b) keep iOS 15 and run inference in the Rust core (e.g. an ONNX/Tract-style Rust runtime behind flutter_rust_bridge — feasibility/performance UNVERIFIED, needs its own spike; aligns with "Rust mandatory" but is real work); (c) defer model-based recitation checking to a later phase behind the spec's self-check fallback, shipping Phase 0 without ONNX; (d) accept iOS 15.1 floor with a young plugin. This stream recommends (c) for Phase 0 scope safety, with (b) spiked before any D-06 change — but the choice is the owner's/coordinator's.
2. **`flutter_local_notifications` 23.x build requirements vs Flutter template defaults.** compileSdk 37 (template: 36), desugaring, built-in Kotlin (template: `builtInKotlin=false`). Secondary-sourced; must be confirmed by an actual CI build. If built-in Kotlin breaks another plugin, fallback is pinning notifications to 22.x (22.3.3) temporarily — not researched here.
3. **AGP 9 / built-in Kotlin transition across plugins.** Flutter 3.50 rejects AGP < 9.1.1 and AGP 10+. Every Android plugin must build under AGP 9.3.1/Gradle 9.5.0/Kotlin 2.4.20; plugins still applying KGP manually warn now and fail under AGP 10 later. `audio_service` 0.18.19 migrated to .kts (good sign); others UNVERIFIED until CI build.
4. **`audio_service` discontinued transitive `js` dependency** (0.18.18 score page). Confirm 0.18.19's lockfile; if still present, it is a maintenance liability to track, not an immediate build blocker.
5. **flutter_rust_bridge exact-version lockstep** (§4). Any future bump must move pub package, crate, and codegen together and regenerate bindings; a caret range in pubspec will eventually break the build.
6. **Material/Cupertino deprecation (Flutter 3.50) + go_router 18 `material_ui` migration.** New scaffold will use `material_ui`; any copied example code using `package:flutter/material.dart` will warn and may lose page transitions with go_router 18. Design work (owner-approved demos) must be implemented against `material_ui` widgets.
7. **CocoaPods trunk read-only (2 Dec 2026).** Any plugin without SPM support is effectively frozen on iOS. Verify `Package.swift` presence for every plugin in the final set during scaffold; prefer SPM-only configuration.
8. **Rust 1.101.0 expected 24 Dec 2026** (secondary). Pin 1.100.1 now; upgrading the pin a day later is trivial, chasing an unreleased version is not.
9. **Flutter exact patch ambiguity** (3.50.3 vs 3.50.4, §1.5). Resolve by pinning the exact version CI actually installs and recording `flutter --version` output in the Phase 0 gate evidence.

No package in the candidate set (other than ONNX options and EOL `sqlite3_flutter_libs`) was found discontinued, and none besides ONNX forces raising API 24 / iOS 15.

---

## 8. Min-OS verdict (D-06)

- **Android API 24: CONFIRMED viable and is Flutter 3.50's minimum supported API.** `audio_session` reportedly also floors at 24. Nothing requires API 25+. Note Impeller/Vulkan path needs API 29+; API 24–28 devices fall back to OpenGL rendering — performance testing on a low-end API 24–28 device/emulator should be in the Phase 0/1 test matrix, especially for Mushaf page rendering.
- **iOS 15: CONFIRMED viable for Flutter + all non-ONNX candidates, and is both Flutter 3.50's minimum and current Xcode's minimum deployment target.** There is no headroom: the next Flutter/Xcode cycle may raise it, and ONNX already exceeds it.
- **Recommendation:** Keep D-06 (API 24 / iOS 15) for Phase 0; treat ONNX as the explicit exception requiring an owner decision (§7.1) rather than silently raising the floor.

---

## 9. Recommended candidate pins (for coordinator/owner approval — not yet locked)

```yaml
# pubspec.yaml (candidate, verify with pub get in CI)
environment:
  sdk: ^3.14.0        # Dart bundled with Flutter 3.50.x
  flutter: ">=3.50.0"
dependencies:
  flutter_riverpod: ^3.5.0
  go_router: ^18.2.1
  drift: ^2.36.0
  sqlite3: ^3.9.3            # replaces sqlite3_flutter_libs (EOL — do not add)
  just_audio: ^0.10.6
  audio_service: ^0.18.19
  audio_session: ^0.2.4
  record: ^7.2.0
  path_provider: ^2.1.7
  shared_preferences: ^2.5.6
  flutter_local_notifications: ^23.2.0   # + compileSdk 37, desugaring, built-in Kotlin check
  permission_handler: ^13.1.1            # only if unified permission UX is chosen
  flutter_rust_bridge: 2.13.0            # EXACT pin, lockstep with crate + codegen
  # flutter_onnxruntime: ^1.10.0          # BLOCKED by iOS 16 requirement vs D-06 — decision required
dev_dependencies:
  drift_dev: ^2.36.0
  # build_runner: version not researched in this stream
```

```toml
# rust/Cargo.toml (candidate)
[dependencies]
flutter_rust_bridge = "=2.13.0"
# rust-toolchain.toml: channel = "1.100.1"
```

Android: AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20 (or built-in Kotlin), JDK 17+, minSdk 24, targetSdk 36, compileSdk 36 (37 if notifications 23.x requires it). iOS: deployment target 15.0, SPM, Xcode 26+ on macOS CI, no-codesign build verification.

---

## 10. Risks

- **Documentary-only verification.** No build was run (VM has no toolchain, §2). First CI scaffold build may surface plugin/AGP/SPM issues invisible to docs — budget Phase 0 time for it.
- **Fast-moving floors.** Flutter raised Android build-tool minimums, deprecated bundled Material/Cupertino, and moved to SPM within the last two releases; CocoaPods trunk closed 2 Dec 2026. Re-verify this matrix at each phase gate; do not treat it as durable beyond Phase 0.
- **Single-maintainer audio stack.** just_audio/audio_service/audio_session share one author; audio_service releases are infrequent and it may still carry a discontinued `js` dependency. Background-audio behaviour (the app's core listening feature) depends on this stack — device-test early.
- **ONNX supply chain.** flutter_onnxruntime downloads native binaries at build time, currently partly from a repackaged mirror due to a Microsoft outage. If adopted later, pin and checksum-verify in CI; offline-first app, but builds are not offline.
- **Store policy drift.** Exact-alarm, foreground-service, mic, and notification permission declarations are Play/App Store review surface; verify against current policy at submission time, not Phase 0 docs.
- **Low-end device performance** on API 24–28 (OpenGL fallback) and iOS 15 hardware is untested; Mushaf rendering + audio + (future) inference is the load case.

---

## 11. Sources (accessed 23 December 2026)

Official:

- Flutter SDK archive — https://docs.flutter.dev/install/archive (release table did not render; exact patch therefore UNVERIFIED from this page)
- Flutter supported deployment platforms (3.50: Android 24–37, iOS 15–27) — https://docs.flutter.dev/reference/supported-platforms
- Flutter raised minimum Android build tool versions (AGP/Gradle/Kotlin/JDK) — https://docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions
- Flutter iOS project setup (SPM default since 3.44, CocoaPods trunk read-only 2 Dec 2026, Xcode 15+ integration minimum) — https://docs.flutter.dev/add-to-app/ios/project-setup
- Flutter CHANGELOG (3.50.4 entry, Dart 3.14.4) — https://raw.githubusercontent.com/flutter/flutter/master/CHANGELOG.md
- Rust blog index (1.100.1, 27 Nov 2026, newest release post) — https://blog.rust-lang.org/
- Apple upcoming requirements (Xcode 26+ since 28 Apr 2026; iOS 13+ target since 9 Sep 2026) — https://developer.apple.com/support/upcoming-requirements/
- Apple Xcode system requirements (deployment-target ranges) — https://developer.apple.com/xcode/system-requirements/
- flutter_rust_bridge on pub.dev (2.13.0, MIT, updated 23 Aug 2026) — https://pub.dev/packages/flutter_rust_bridge/example
- Drift publisher page (drift/drift_dev 2.36.0, sqlite3 3.9.3, sqlite3_flutter_libs 0.6.0+eol) — https://pub.dev/publishers/simonbinder.eu/packages
- flutter_onnxruntime on pub.dev (1.10.0, ONNX Runtime 1.28.0, iOS 16 minimum) — https://pub.dev/packages/flutter_onnxruntime
- flutter_onnxruntime license (MIT) — https://pub.dev/packages/flutter_onnxruntime/license
- record score page (analysed on Flutter 3.50.3/Dart 3.14.3; platform package versions) — https://pub.dev/packages/record/score
- record changelog (Flutter 3.44/Dart 3.12 minimum in 7.0.0) — https://pub.dev/packages/record/changelog
- go_router 18.1.5 page (feature-complete note; latest 18.2.1 via score pages) — https://pub.dev/packages/go_router/versions/18.1.5
- flutter_local_notifications 23.0.4 score page (shows Latest: 23.2.0) — https://pub.dev/packages/flutter_local_notifications/versions/23.0.4/score
- audio_service 0.18.18 score page (SwiftPM/built-in-Kotlin ready; discontinued `js` dep; audio_session constraint) — https://pub.dev/packages/audio_service/versions/0.18.18/score
- onnxruntime (old) versions page (1.4.1, updated 27 Mar 2024) — https://pub.dev/packages/onnxruntime/versions
- just_audio license (MIT + Apache-2.0 ExoPlayer) — https://pub.dev/packages/just_audio/license
- lib_onnx on pub.dev (iOS 15.1+, Android arm64/x86_64) — https://pub.dev/packages/lib_onnx

Secondary (dates/latest pointers only, cross-checked against official pages where possible):

- packagetrack.dev changelogs for record, audio_service, flutter_local_notifications, permission_handler, flutter_onnxruntime — https://packagetrack.dev/pub/record , https://packagetrack.dev/pub/audio_service , https://packagetrack.dev/pub/flutter_local_notifications , https://packagetrack.dev/pub/permission_handler , https://packagetrack.dev/pub/flutter_onnxruntime
- gitranks.com pub.dev summaries for just_audio, audio_service, go_router, flutter_local_notifications, permission_handler — https://gitranks.com/package/pub/just_audio , https://gitranks.com/package/pub/audio_service
- dartmonitor.dev for flutter_riverpod 3.5.0 (6 Nov 2026) and drift 2.36.0 — https://dartmonitor.dev/packages/flutter_riverpod , https://dartmonitor.dev/packages/drift
- Flutter 3.50.4/Dart 3.14.4 stable reports dated 21–22 Dec 2026 — https://flutterreleases.com/tools/flutter-version-checker/ , https://patchletter.com/en/software/flutter
- Rust 1.100.1 / 1.101.0-expected-24-Dec reports — https://patchletter.com/en/software/rust
- flutter_local_notifications 23.x build requirements via dependent packages — https://pub.dev/packages/monitor_local_notification , https://pub.dev/packages/monitor_local_notification/changelog
- Audio stack compatibility notes (just_audio 0.10.6 / audio_service 0.18.19 / audio_session 0.2.4, audio_session minSdk 24) — https://github.com/ifchy/online-radio-app/blob/HEAD/.claude/CLAUDE.md

*End of stream A report. Open decisions for coordinator/owner: ONNX vs iOS 15 (§7.1), permission_handler inclusion (§6), exact Flutter patch pin at CI scaffold (§7.9).*
