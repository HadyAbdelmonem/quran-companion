# Tilawa Recitation Engine — Phase 0 Feasibility (Stream C)

- **Project:** Quran Companion, spec v4.1 approved by owner Hady, 23 Dec 2026
- **Spec sections:** §8 / §30 (Tilawa V5 candidate, self-check fallback mandatory)
- **Access date for all sources below:** 23 Dec 2026
- **Method:** primary sources only (project repo/docs/blog, pub.dev). No model/toolchain
  installed, nothing pushed, nobody contacted. No device was tested by this research —
  see §9, DEVICE spike = **PENDING_HUMAN**.
- **Labelling:** every accuracy/performance number is a **project claim** unless stated
  otherwise. Anything not confirmed in a primary source is marked **UNVERIFIED**.

## 1. Verdict

**FEASIBLE-WITH-RISKS** — as a *candidate behind the mandatory self-check fallback*,
not as a proven component.

Why not plain "feasible":

1. The Flutter/iOS/Android SDKs are explicitly **experimental** (project's own word,
   in README, blog and pub.dev), first published on pub.dev **9 Dec 2026** — two weeks
   before this research. Phone performance is, by the project's own support doc,
   **not yet measured** on phones/browsers; device floor is a target, not a result.
2. **iOS minimum is 15.4, not spec D-06's iOS 15** (Android API 24 matches exactly).
   Owner decision needed: raise floor to 15.4, or accept self-check-only on 15.0–15.3.
3. **Telemetry is ON by default** and a **problem-report feature can upload audio**
   if the app wires it up. Both are avoidable by configuration/omission, but both
   must be *proven off* in our build (spec: no recording upload ever; no analytics).
4. Published accuracy (project claims) clears spec thresholds on the project's own
   held-out learner clips, but only just on recall (81–83% vs ≥80% bar), and
   deliberate-mistake / added-word / skipped-passage behaviour on real phones is
   not independently verified. Open GitHub issues dated 19–22 Dec 2026 describe
   real checker defects (e.g. a wrong final word of a passage never flagged).
5. App-size cost is large: ONNX Runtime adds ~38 MB per Android ABI (example arm64
   APK 54 MB) and a 52 MB prebuilt binary on iOS/macOS, *plus* a 25–68 MB model
   download and 8.5 MB reference. Installed-size impact on iOS is UNVERIFIED.

Why not "not feasible": licensing of the *current* code+weights is MIT (commercial
use allowed — see §3, the NPL-1.2 trap applies only to retired 0.x assets), the
engine is genuinely designed for on-device/offline use with sha256-checked model
downloads and a documented self-hosting path, the four spec error classes
(omission/substitution/addition/skipped) are exactly its default memorization
checker, pronunciation/Tajweed is opt-in and off by default (matching spec), and
maintenance activity in Dec 2026 is intense. No alternative-engine research was
done, per task scope (only required if feasibility fails); the self-check fallback
remains the safety net either way.

**Conditions if adopted (all mandatory):**

- Pin exact versions (SDK 2.5.1 / model ids below); never float. Re-verify licence
  notices at every upgrade — this project changed model licences and retired the
  v2 models within the last month (see §3/§7).
- `telemetry: false` everywhere; never create a recorder, never call
  `sendReport`/`Tilawa.sendReport`; add a network-traffic test proving no audio
  and no telemetry leaves the device.
- Pronunciation Mode **off** in v1 (spec); if the V5 verifier download can be
  skipped in Flutter (`wordVerifier: false` is documented for JS; Flutter
  equivalent UNVERIFIED — confirm in spike), skip it.
- Self-host or bundle the model/reference (documented for web; Flutter/native
  bundling UNVERIFIED — confirm in spike) so first use does not depend on
  tilawa.dev being up, and so the app can work fully offline after install if
  the owner wants that.
- Ship the notices: MIT copyright/permission notice + third-party credits
  (Tanzil, tlog CC-BY-4.0, etc. — §3) in the app's licences screen.
- Pass the §9 device spike and the spec thresholds on Hady's own phones/voice
  before any release claim; keep self-check as the always-available path.

## 2. What Tilawa currently is (23 Dec 2026)

- Repo: `yazinsai/tilawa` (formerly offline-tarteel), public, not archived,
  1,422 commits, 945 stars, 192 forks, 5 releases, 34 tags, default branch `main`,
  HEAD commit `50baa990f6b705ecba25a689c0f8a1c8c3c3c3d732` at access time.
  Repo created 25 Feb 2026 (GitHub metadata). [S1]
- Product shape: offline, streaming, word-by-word Quran recitation tracker.
  Default **memorization checker** flags `wrong_word` (substitution),
  `omitted_word`, `added_word`, `skipped_passage` — exactly spec v1's four
  classes. Events are versioned (`v: 1`): `capabilities`, `position`, `checker`
  (suspected → confirmed / resolved / uncertain). Sessions: free recitation or
  declared passage (`startMemorization({surah, fromAyah, toAyah})`). [S1]
- **"Tilawa V5" is not a new tracker.** It is a small *word verifier*
  (`tilawa-v5-word-microscope-int8@1`, 2.19 MB, 2.1M params, int8 ONNX) added in
  SDK 2.5, used only by opt-in **Pronunciation Mode** (vowels, shadda, madd,
  tafkheem, ghunna, qalqalah). The tracker underneath is the **v3** model set.
  Pronunciation is off by default in every SDK (`pronunciation: true` /
  `Pronunciation.all` to enable). [S1][S2][S5]
- Hafs only. Fast hadr and children's voices explicitly not supported yet;
  children's voices not evaluated. [S1][S4]
- Platforms claimed: browser, Node, React Native, iOS, Android, Flutter.
  Native SDKs (Swift, Android, Flutter) and React Native are all labelled
  **experimental**; React Native additionally "not yet validated on devices"
  (simulator/emulator only, with four upstream build fixes needed). [S1][S2][S6]
- Live demo at tilawa.dev; blog post "Tilawa v5" published 17 Dec 2026 invites
  trying it then switching to airplane mode. [S2]

## 3. Licensing — code vs weights vs corpus (the critical question)

**Current stack (what we would ship): MIT, commercial use allowed.**

| Artefact | Licence (primary source) | Obligation |
|---|---|---|
| SDK code (`@tilawa/core`, Swift, Android, Flutter `tilawa_sdk`) | MIT [S1][S3][S5] | Include copyright + permission notice |
| v3 tracker weights `tilawa-v3-full-c16-l256-int8@1`, `tilawa-v3-lite-c16-l256-int8@1` | MIT (model card + NOTICE "Tilawa v5" section; earlier CC BY 4.0 grant for v3 "remains available") [S3][S4] | Include copyright/permission notice when redistributing |
| V5 verifier weights `tilawa-v5-word-microscope-int8@1` | MIT [S3][S4] | Same |
| Quran reference `ref-v3.json` (Hafs Uthmani, phonemized) | Derived from Tanzil text (verbatim + credit + link to tanzil.net) via `quran-transcript` (MIT) [S3] | Credit Tanzil; reproduce text verbatim |
| Training-data credits for v3/v2 (tlog CC-BY-4.0; several MIT sets; fawazahmed0 CC0-1.0; two Apache-2.0 sets; consented contributor recordings, not redistributed) | Per-source terms; "attribution terms apply to redistributions of the models" [S1][S3] | Keep the credits list in app notices |
| ONNX Runtime | MIT (Microsoft) [S3] | Standard notice |
| k2-fsa icefall architecture/recipe (1.0 models) | Apache-2.0 [S3] | Notice if those models used — we would not use 1.0 |

**The NPL-1.2 trap — real, but confined to retired 0.x assets.** NOTICE.md is
explicit: the 0.x engine/lab used Quran-Lab's `zipformer_p-arabic-v3` model,
251-token vocabulary and phoneme corpus under **NPL-1.2** (non-commercial,
share-alike: derivatives — including models trained/fine-tuned/*evaluated* with
it — must be distributed under NPL-1.2; charging for the work or features it
powers is prohibited; hosted use free or cost-recovery only). Those artefacts
"are not covered by this repository's MIT licence" and "**Nothing from them
ships in `@tilawa/core` 1.x or 2.x**." The v2/v3/v5 models state no Quran-Lab
code, weights, audio, labels or outputs were used in training (design credit
only: phoneme alphabet/head layout/confirmation rule informed by Quran Lab's
public TajweedFormer V4 model-card description). [S3][S4]

Practical consequences for Quran Companion:

- We must use **only** the current default model set (v3 tracker; V5 verifier
  only if pronunciation is ever enabled) and **never** the 0.x models, the
  `zipformer-a0w-ep1-a0.5` release, or any Quran-Lab-derived asset. Pin model
  ids + sha256 (§4) so this cannot drift silently.
- Older-but-not-NPL sets exist and should also be avoided to keep notices
  simple: v2 weights CC BY 4.0 — and v2 was **retired 20 Dec 2026**,
  `models: "v2"` "no longer loads" per NOTICE.md (note: model-card.md still
  says v2 loads — docs are inconsistent/stale in places, see §7). 1.0 weights
  (`spliced-clean*`) CC BY 4.0. [S3][S4]
- This is a research summary, not legal advice. Before release, the owner
  should have the notices screen checked against NOTICE.md as of the pinned
  version. Licence terms changed during Dec 2026 (v3 CC BY → MIT), so
  re-checking at pin time is essential.

## 4. Models, sizes, download/packaging, runtime

### Models (exact, from model card + self-hosting doc)

| Piece | Id | Size | Notes |
|---|---|---|---|
| Tracker `full` | `tilawa-v3-full-c16-l256-int8@1` | 68,114,094 B (~68 MB) | Default on browser/Node; sha256 `411d8e8b…c4f6b0` [S4] |
| Tracker `lite` | `tilawa-v3-lite-c16-l256-int8@1` | 24,869,045 B (~25 MB) | Auto-picked on phones/tablets, iPhone/iPad, <4 GB devices; sha256 `532f6195…9533a` [S4] |
| V5 verifier | `tilawa-v5-word-microscope-int8@1` | 2,293,351 B (~2.2 MB) | Pronunciation Mode only; JS can skip via `wordVerifier: false` [S1][S7] |
| Reference | `ref-v3.json` | 8,517,268 B (~8.5 MB) | Hafs phoneme reference; bundled on Node, downloaded elsewhere [S7] |

So a phone first-run download is roughly **33 MB** (lite + reference, no
verifier) to **79 MB** (full + reference + verifier), before ONNX Runtime.
Downloads are length- and sha256-checked against a bundled registry;
mismatch → `ModelIntegrityError`, nothing cached. Model URLs are immutable
(new model = new path). Cache budget 200 MiB across tiers. [S1][S7]

### Runtime / architecture

- **ONNX Runtime everywhere** (not sherpa-onnx): `onnxruntime-web` ≥1.19 /
  `onnxruntime-node` ≥1.20 as peer deps for JS; native SDKs bundle/wrap ONNX
  Runtime binaries. No API key, no server. [S1]
- Tracker: **streaming Zipformer2** (10 output heads), 16 kHz mono, 80-bin
  log-mel, phoneme posteriors every 40 ms over a 38-token inventory
  (`tilawa-atomic-v3`), int8 quantized. [S4]
- Flutter plugin adds no engine: wraps Swift SDK (iOS/macOS), Android SDK
  (`dev.tilawa:tilawa-android` from Maven Central), `@tilawa/core/web` (web).
  Dart↔host via method/event channels; engine runs off UI thread. [S5]
- Size cost of the runtime itself: Android **~38 MB per ABI** (ship App Bundle
  or split-per-ABI; example arm64 APK is 54 MB); iOS/macOS ONNX Runtime is a
  **52 MB prebuilt binary** "downloaded once" at build time — final installed
  app-size delta on iOS is **UNVERIFIED** and must be measured in the spike. [S5]

### Download / hosting / offline behaviour

- Default: models + reference (+ web WASM) download once from
  `https://tilawa.dev/v3/…`, then cached (browser Cache API; Node
  `~/.cache/tilawa`; native cache location/behaviour **UNVERIFIED** in sources
  read). After first download, tracking/checking run locally; blog explicitly
  invites airplane-mode recitation after download. [S1][S2][S7]
- **Self-hosting is documented**: mirror the `/v3/` layout, pass `assetBase`
  (also a `TilawaOptions` field in Flutter). Fully-offline bundling (serve
  files from the app itself + bundle the reference) is documented **for web**;
  whether the Flutter/native SDKs can load a model bundled as an app asset
  with zero first-run network is **UNVERIFIED** — a spike question (§9).
  This matters for spec offline-first: if bundling is impossible, first use of
  recitation check needs one ~33 MB download (acceptable only if owner agrees
  and UI explains it; self-check covers the gap). [S5][S7]
- Browser caveats (not our target, recorded for completeness): WASM backend by
  default (WebGPU mis-runs a node), 1 thread default, Safari-iOS/Chrome-Android
  "not yet tested on a device" in the (stale, 2.0-era) support doc. [S6]

## 5. Platforms, minimum OS vs spec D-06, Flutter maturity

| Platform | Tilawa minimum [S5] | Spec D-06 | Match? |
|---|---|---|---|
| Android | API 24 | API 24 | ✅ exact |
| iOS | **15.4** (deployment target must be set) | iOS 15 | ⚠️ excludes 15.0–15.3 |
| macOS | 14 | — (not a target) | n/a |
| Flutter | **3.41 or later** | (toolchain TBD Phase 0) | ⚠️ very new Flutter required |
| Web | WASM browser | — | n/a |

- **iOS reality check:** an iOS SDK *exists and ships* (Swift Package Manager,
  product `Tilawa`; Flutter plugin is a Swift package with **no CocoaPods
  podspec** — requires Flutter's SPM plugin support, default in Flutter 3.50
  per pub.dev). But it is labelled **experimental** in README, blog and
  pub.dev, and the support doc contains no iOS device measurements. Treat iOS
  as "shipped but unproven on real devices" until our spike. It is **not**
  React-Native/web-only — native Swift/Kotlin/Flutter paths are real. [S1][S2][S5][S6]
- **Flutter SDK (`tilawa_sdk`) maturity:** exists on pub.dev, verified
  publisher `tilawa.dev`, MIT, deps only `flutter`, `flutter_web_plugins`,
  `web`. Versions: 2.3.0 first release → 2.5.0 → **2.5.1** (current);
  first published 9 Dec 2026, updated 17 Dec 2026; ~680 downloads, 150/160 pub
  points, 1 like at access. Has an example app (downloads lite model, mic
  listen, bundled Ya-Sin clip incl. a skipped-ayah debug input) and an
  integration test description. Two weeks old, experimental, tiny adoption —
  expect breaking changes; pin and wrap behind our own interface. [S5][S8]
- Android needs `RECORD_AUDIO` permission declared; iOS needs
  `NSMicrophoneUsageDescription`. `listen()` asks on first use; alternatively
  push our own 16 kHz mono float samples via `pushAudio` (preferred for us:
  we control capture, and 16 kHz avoids costly resampling). [S5]

## 6. Privacy: telemetry + problem reports (spec: no upload ever)

Two separate network features exist. Neither sends audio *by default*, but both
need explicit handling:

1. **Telemetry — ON by default** (`TilawaOptions.telemetry` default `true` in
   Flutter; same on other platforms). Sends anonymous counts to
   `https://tilawa.dev/api/v1/telemetry`: random install id, app id
   (bundle/package/hostname), platform, SDK/model versions, session
   start/end + recited duration, load/inference errors (message/stack trimmed,
   paths/URLs scrubbed). Project states: never audio, text, Quran positions,
   mistakes or identity; server doesn't store IPs, deletes events after
   90 days. **Off switch:** `telemetry: false` (Node also
   `TILAWA_TELEMETRY=0`); test/CI environments never send. [S1][S5][S9]
   - ⚠️ Doc inconsistency: `docs/telemetry.md` opens "From 3.0,
     `createTilawa` sends…" while README/pub.dev (2.5.1) describe it as
     current and on by default. Which versions actually send is therefore
     **UNVERIFIED** from docs alone — another reason to set `telemetry: false`
     *and* verify with a traffic capture in the spike.
   - Spec has no analytics and offline-first: telemetry **must be off**,
     full stop. Also note App Store / Play data-safety declarations must
     reflect reality after our configuration.
2. **Problem reports — opt-in, off by default, but audio-capable.**
   `@tilawa/core/report` / Flutter recorder: only if the app creates a
   recorder does it retain audio (~45 s ring in memory, or whole take ≤5 min);
   a report is `report.json` + `audio.wav` (16 kHz PCM16); nothing is sent
   unless the app calls `sendReport` (default endpoint = Tilawa team;
   consent object required, `send: true`). Flutter mirrors this
   (`startRecording`, `Tilawa.sendReport`, delete token). [S5][S10]
   - For Quran Companion v1: **do not create a recorder, do not expose any
     report UI, do not call sendReport.** Then, per docs, no audio is kept
     by Tilawa and no report network call exists. Verify by code review +
     traffic capture. (A future "help improve" feature would need a spec
     change and explicit owner/user consent design — out of scope here.)
3. Model/reference downloads from tilawa.dev (or our mirror) are the only
   other network use; inference itself is on-device. "Audio never leaves the
   device unless your app sends a report." [S1]

## 7. Accuracy claims vs spec thresholds; maintenance; known defects

### Project claims (not independently verified)

Memorization checker (v3 tracker), held-out Phase 5 evaluation, 388 learner
clips: **98.3% of warnings were real** (1 false positive; 0 false warnings on
225 clean clips), catching **81.4% (`full`) / 82.9% (`lite`)** of mistakes;
free-recitation precision 100% on same set; median word-start timing 68–70 ms.
7.5 h continuous clean recitation: `lite` 23 raw warnings (0.256 per 5 min);
`full` 34 raw, 21 after a post-hoc skip-burst dedup fix shipped in SDK 2.2
(≈0.23 per 5 min by our arithmetic). [S1][S4]

Pronunciation verifier (V5), phone benchmark: 96.2% of internal wrong vowels
detected, 92.8% heavy/light ر/ل, ~1 false alarm per 100 correct examples;
letter swaps 58.8%, qalqalah 61.4% (weak). Real learner recordings: 9/15
mistakes caught, 0 false alarms on 15 correct — project itself calls this too
small to be a final score. Blog FAQ also discloses much weaker edited-audio
results for final vowels (5/29 audible final-vowel changes; 0/45 short-vowel
changes on one dev set at 1% false-alarm target). ~2 ms/word, 1 CPU thread
(desktop claim). [S1][S2]

### Against spec §8/§30 thresholds

| Spec threshold | Project claim | Assessment |
|---|---|---|
| False warnings ≤1 / 5 min | 0 on 225 clean learner clips; ~0.23–0.26/5 min on 7.5 h clean studio-ish recitation | Plausibly met **on their data**; learner-phone conditions UNVERIFIED |
| ≥80% deliberate mistakes caught | 81.4% / 82.9% of mistakes in held-out learner clips | Barely above bar, and those are *natural* learner mistakes; deliberate/scripted mistakes (incl. added words, skipped passages — measured only on lab set in 1.0 eval) UNVERIFIED for v3 on phones |
| ≥90% warnings real | 98.3% precision (declared), 100% (free) | Plausibly met on their data |
| Analysis faster than recording | Streaming design; desktop RTF ~0.037–0.055 (1.0 models, M4); verifier ~2 ms/word | Desktop only; **phone latency/memory not measured** by project [S6]; spike must measure |
| v1 classes only; pronunciation off by default | Default checker = exactly the 4 classes; pronunciation opt-in | ✅ matches spec |
| No recording upload ever | Achievable by configuration (§6) | ⚠️ must be proven in our build |

Caveats the project itself states: warnings are prompts, not verdicts; not for
grading/certifying without a teacher; Hafs only; noise/echo/distance/hadr
reduce accuracy; repeated ayahs ambiguous in free mode (declared passage
helps); `lite` less accurate than `full` (yet `lite` is what phones get by
default — note the claim above where lite recall slightly beat full; treat
tier choice as a spike variable). [S4]

### Maintenance activity / churn risk

- Very active, very young: repo created Feb 2026; SDK 2.0→2.5.1, v2 models
  retired 20 Dec 2026, V5 launched 17 Dec 2026, Flutter package born
  9 Dec 2026 — all within weeks of this research. Last-commit *date* is
  UNVERIFIED (HEAD hash seen; search metadata suggested repo updated
  ~20 Dec 2026). [S1][S3][S8]
- Open issues 19–22 Dec 2026 (examples found, not exhaustive): wrong final
  word of a memorization passage never flagged (#87, 19 Dec); pronunciation
  final-vowel misses + false notes on clean recitation (#110, 22 Dec);
  several tracker/checker lifecycle defects with fork fixes (#98–#102,
  21 Dec). This is a fast-moving engine with known checker bugs — pinning +
  our own regression clips are essential; do not auto-upgrade. [S11]
- Docs lag reality in places (support.md is 2.0-era: v2 sizes, "phone
  performance not measured", Safari/Chrome mobile untested; model-card still
  describes v2 as loadable after retirement; telemetry "From 3.0" vs
  on-by-default in 2.5.1). Trust code/pinned behaviour + spike over prose. [S4][S6][S9]
- Maintainer count / bus factor / funding: **UNVERIFIED** from sources read.
  MIT licence means we could fork if abandoned, but a Zipformer/ONNX engine
  is not something to maintain lightly — self-check fallback must never rot.

## 8. Evidence table

| Question | Finding | Evidence |
|---|---|---|
| Code licence | MIT | README, NOTICE, pub.dev [S1][S3][S5] |
| Current weights licence | v3 trackers + V5 verifier MIT, commercial OK | NOTICE "Tilawa v5", model card Licence, blog FAQ [S2][S3][S4] |
| NPL-1.2 obligations | Apply only to retired 0.x Quran-Lab derivatives; nothing ships in 1.x/2.x; no Quran-Lab material in v2/v3/v5 training | NOTICE.md [S3] |
| Model sizes | lite 24.87 MB, full 68.11 MB, verifier 2.29 MB, reference 8.52 MB | Model card, self-hosting [S4][S7] |
| Runtime | ONNX Runtime (peer/bundled per platform); streaming Zipformer2 int8, 16 kHz | README, model card [S1][S4] |
| Offline | After one download, cached + local inference; self-host via `assetBase`; web bundling documented; native bundling UNVERIFIED | README, blog, self-hosting [S1][S2][S7] |
| iOS support | Real Swift SDK + Flutter plugin, **experimental**, min iOS 15.4, SPM-only (no CocoaPods), ORT 52 MB binary | README, blog, pub.dev [S1][S2][S5] |
| Flutter SDK | `tilawa_sdk` 2.5.1, pub.dev since 9 Dec 2026, experimental, Flutter ≥3.41, Android API 24 | pub.dev [S5][S8] |
| Telemetry | On by default, anonymous counts to tilawa.dev, no audio claimed; `telemetry:false` disables; version scope inconsistent in docs | README, pub.dev, telemetry.md [S1][S5][S9] |
| Problem reports | Off by default; recorder retains audio only if app creates it; `sendReport` uploads clip+JSON to app endpoint or Tilawa team | reporting.md, pub.dev [S5][S10] |
| Accuracy | 98.3% precision, 81–83% recall, 0 false/225 clean (project claims, held-out learner clips) | README, model card [S1][S4] |
| Maintenance | Intense Dec 2026 activity; v2 retired 20 Dec; open checker-bug issues 19–22 Dec; docs partly stale | NOTICE, issues, pub.dev [S3][S8][S11] |
| Min OS vs D-06 | Android API 24 ✅; iOS 15.4 vs spec 15 ⚠️ | pub.dev [S5] |

## 9. DEVICE spike — PENDING_HUMAN (owner: Hady, Android phone + iPhone)

Goal: prove/disprove, on *your* phones and *your* voice, (a) it installs and
runs via Flutter, (b) offline after download, (c) accuracy vs spec thresholds,
(d) size/latency cost, (e) nothing leaves the phone. Two tiers: Tier A needs
no toolchain (15 min/phone). Tier B is the real Flutter test and needs the
Flutter toolchain on your Windows machine — do Tier A first; Tier B can wait
until Phase 0 toolchain setup, but the verdict stays conditional until B passes.

### Tier A — web demo sanity (both phones)

1. On Wi-Fi, open `https://tilawa.dev` in Chrome (Android) / Safari (iPhone).
   Note the time; allow microphone when asked. Wait for model download to
   finish — record: download duration, any error text (screenshot it).
2. Leave **Pronunciation & Tajweed (v5) OFF** (spec v1 behaviour). Recite
   Al-Fatiha (1:1–7) at normal pace, phone ~30 cm away, quiet room. Record:
   does highlighting follow word-by-word? Lag (instant / ~1 word / worse)?
   Any false warnings? Count them.
3. Recite Al-Fatiha again with **3 deliberate mistakes**: skip one word,
   substitute one word with a wrong word, add an extra word. Record which of
   the 3 were flagged, and any extra false warnings.
4. Turn on **airplane mode**. Fully close and reopen the browser tab/page,
   recite Al-Fatiha again (clean + 1 deliberate skip). Record: does it still
   work offline? Any "download required" error? (Browser cache may be
   evicted — a failure here does not kill the native SDK, but note it.)
5. Optional, curiosity only: turn Pronunciation ON, recite 1:2 with a
   deliberate wrong vowel (e.g. *al-hamda*), note if flagged. Turn it back off.
6. Record phone model, OS version, browser version for each run.

### Tier B — Flutter example on real devices (the decisive test)

Prereqs: Flutter ≥3.41 installed (note exact `flutter --version`), Android
phone with USB debugging, iPhone + Mac/Xcode for iOS build (if no Mac is
available, mark iOS Tier B as BLOCKED_NO_MAC and report that — do not skip
silently). Work in a scratch folder, **not** the app repo.

1. `flutter create tilawa_spike && cd tilawa_spike`
2. `flutter pub add tilawa_sdk` — confirm it resolves **2.5.1**; record
   `pubspec.lock` entry. If it resolves anything else, stop and report.
3. Android: set `minSdk = 24` in `android/app/build.gradle(.kts)`; add
   `<uses-permission android:name="android.permission.RECORD_AUDIO" />` to
   `AndroidManifest.xml`. Build release, split per ABI:
   `flutter build apk --release --split-per-abi`. Record each APK size
   (expect arm64 ≈54 MB per pub.dev). Install the arm64 APK on the phone.
4. iOS: set deployment target **15.4** in Xcode Runner target; add
   `NSMicrophoneUsageDescription` to `Info.plist` with honest text
   ("listens to your recitation on this device to flag mistakes; audio stays
   on this device"). Build/run on the iPhone. Record: build errors verbatim
   (SPM/ONNX issues are a known-risk area), app size from
   Settings → General → iPhone Storage after install + after model download.
5. In the spike app (or the package's example app from the repo's
   `packages/tilawa-flutter/example` if easier), configure **exactly** as we
   would ship: `TilawaOptions(telemetry: false)`, default tier (auto→lite on
   phone), **no pronunciation**, **no recorder/report code at all**.
   Record first-run: download size shown/progress, time to ready, storage
   used before/after (Android: Settings → Apps → storage; iOS as above).
6. Accuracy run (each phone, quiet room, normal pace, declared-passage mode
   if the example supports it, else free recitation):
   a. Clean: Al-Fatiha + Ayat al-Kursi (2:255) + Al-Ikhlas/Al-Falaq/An-Nas,
      twice. Count false warnings and total minutes → false warnings per
      5 min (spec: ≤1).
   b. Deliberate mistakes, 10 total, written down *before* reciting:
      3 omissions, 3 substitutions, 2 additions, 2 skipped passages
      (skip a whole ayah). Count caught /10 (spec: ≥80% → ≥8/10) and count
      warnings that were not real (spec: ≥90% of warnings real).
   c. Note latency feel: warning appears during the word / next word /
      seconds later; highlighting lag. Note phone heat/battery drop over
      ~10 min continuous use, and any crash/freeze (screenshot + exact text).
7. **Airplane-mode test (critical):** after step 6, enable airplane mode,
   force-close the app, reopen, recite clean Al-Fatiha + 1 deliberate skip.
   Must work fully offline. Then reboot the phone, still airplane mode,
   repeat once. Record pass/fail each time.
8. **No-upload proof:** with Wi-Fi on, recite for 2 min while watching
   router/phone data usage (Android: Settings → Network → app data usage;
   or a packet-capture app if available). Expected: zero/near-zero traffic
   after model download, and specifically **no** calls to
   `tilawa.dev/api/v1/telemetry` (telemetry off) and no audio upload.
   Record bytes sent during the session.
9. Edge cases (quick): deny microphone permission → error message quality;
   recite with TV/fan noise; recite fast (hadr); lock screen mid-session;
   incoming-call interruption if feasible. Note behaviour, don't fix.
10. Fill the results table and send it back (photos/screenshots welcome):

| Item | Android | iPhone |
|---|---|---|
| Phone model / OS version | | |
| Flutter / tilawa_sdk version | | |
| Install size (APK/IPA + after model) | | |
| First download: size + time | | |
| Clean run: false warnings / minutes | | |
| Deliberate mistakes caught /10 | | |
| Warnings real / total warnings | | |
| Latency feel + heat/battery | | |
| Airplane mode after download | pass/fail | pass/fail |
| Airplane mode after reboot | pass/fail | pass/fail |
| Bytes sent while reciting (telemetry off) | | |
| Crashes / exact error texts | | |

**Spike pass criteria:** both phones complete steps 6–8; false warnings
≤1/5 min; ≥8/10 deliberate mistakes caught; ≥90% warnings real; offline
passes; no telemetry/audio traffic. Any failure → Tilawa stays out or stays
behind self-check with the failure documented; do not lower the bar silently.

Open questions the spike (or a code read during it) must also answer:
Flutter/native model bundling without first-run download (UNVERIFIED, §4);
Flutter equivalent of `wordVerifier: false` (UNVERIFIED, §1); native model
cache location/eviction behaviour (UNVERIFIED, §4); iOS installed-size delta
(UNVERIFIED, §4); whether 2.5.1 actually sends telemetry when enabled
(doc inconsistency, §6) — test only if safe, our build keeps it off regardless.

## 10. Sources (all accessed 23 Dec 2026)

- [S1] Tilawa repo + README — https://github.com/yazinsai/tilawa
- [S2] Tilawa v5 launch post (published 17 Dec 2026) — https://tilawa.dev/blog/tilawa-v5
- [S3] NOTICE.md — https://github.com/yazinsai/tilawa/blob/main/NOTICE.md
- [S4] Model card — https://github.com/yazinsai/tilawa/blob/main/docs/model-card.md
- [S5] pub.dev `tilawa_sdk` — https://pub.dev/packages/tilawa_sdk
  (install: https://pub.dev/packages/tilawa_sdk/install ;
  changelog: https://pub.dev/packages/tilawa_sdk/changelog ;
  licence: https://pub.dev/packages/tilawa_sdk/license)
- [S6] Support matrix — https://github.com/yazinsai/tilawa/blob/main/docs/support.md
- [S7] Self-hosting / offline — https://github.com/yazinsai/tilawa/blob/main/docs/self-hosting.md
- [S8] pub.dev versions/publisher — https://pub.dev/packages/tilawa_sdk/versions ,
  https://pub.dev/publishers/tilawa.dev/packages
- [S9] Telemetry doc — https://github.com/yazinsai/tilawa/blob/main/docs/telemetry.md
- [S10] Reporting doc — https://github.com/yazinsai/tilawa/blob/main/docs/reporting.md
- [S11] Example open issues (19–22 Dec 2026) —
  https://github.com/yazinsai/tilawa/issues/87 ,
  https://github.com/yazinsai/tilawa/issues/110 ,
  https://github.com/yazinsai/tilawa/issues/98 ,
  https://github.com/yazinsai/tilawa/issues/101

*Not consulted / not done: no source-code audit of the engine, no model
download, no device test, no contact with the Tilawa team, no alternative
engine evaluation (not required — feasibility did not fail).*
