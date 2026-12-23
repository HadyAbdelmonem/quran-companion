# Verification Report

Generated skeleton 23 December 2026 (Phase 0); updated through Phase 10 and the Phase 11 acceptance audit, 23 December 2026. Source: `MASTER_SPECIFICATION.md` §28 + §46.
Statuses allowed (§27): `PASS` / `FAIL` / `NOT_RUN` / `PENDING_HUMAN` / `BLOCKED`.
`PASS` requires command/procedure, date, commit hash and log/screenshot path. No check is PASS at Phase 0 skeleton creation except where evidence is recorded below; `tool/verify.sh` (§35) runs the checks; this file is updated by hand with the evidence (it is not regenerated).

| ID | Phase | Gate | Status | Evidence | Criterion (from spec) |
|----|-------|------|--------|----------|----------|
| CT-01 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): pipeline validation logic PASS on synthetic fixture (tool/test_content_pipeline.py 14 tests); real counts cannot run — official archive absent (data/source/ empty, King Fahd dev link 404). Smallest resolution: owner archive in data/source/ + basmala_headers.json + hizb metadata, then tool/content_pipeline.py | 114 surahs, 6,236 ayahs, 30 juz, 60 hizb, 604 pages. |
| CT-02 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): seeder hash-verifies every ayah + dataset SHA-256 and refuses tampered/synthetic seeds (flutter test [CT-02]/[CT-04]); no official dataset to record yet. Resolution: owner archive in data/source/ (docs/phase0/CONTENT_SOURCE.md) | Stored ayahs are byte-identical to the source; dataset version and SHA-256 are recorded in `docs/content-provenance/` and match. If the agent cannot download the source, `BLOCKED` until the owner puts the archive in `data/source/`. |
| CT-03 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): spot-check logic PASS on synthetic mapping; real page mapping needs the official dataset. Resolution: as CT-01 | Pages: 1:1→1, 2:1→2, 2:255→42, 18:1→293, 36:1→440, 67:1→562, 78:1→582, 114:6→604. A mismatch is investigated, never patched by hand. |
| CT-04 | 2 | AUTO | PASS | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): python3 tool/test_content_pipeline.py: altering one character in a test copy fails check_content_integrity (14 tests OK); Dart seeder likewise refuses tampered seed ([CT-04] flutter test). Shipped-seed integrity itself reports BLOCKED (no seed, CT-02) | Altering one character in a test copy makes the integrity check fail. |
| CT-05 | 2 | HUMAN | PENDING_HUMAN | Needs licensed dataset + printed Madinah Mushaf comparison by owner/teacher | At least 20 sampled pages compared with a printed Madinah Mushaf. |
| CT-06 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): rules implemented + PASS on synthetic headers (none for 1/9, no ayah mark, 95/97 shadda form required, missing header fails loudly; [CT-06] tests both sides); real source-form headers absent. Resolution: basmala_headers.json from a font-compatible source with the archive | Basmala headers follow §26.1: none for surahs 1 and 9, no ayah number, and surahs 95 and 97 match the source form. |
| RD-01 | 2 | AUTO | PASS | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): [RD-01] flutter test: last page/ayah restored after DB close/reopen (process-kill simulation); reader saves on page change. Real-content/device confirmation still pending dataset | Last page and ayah are restored after the process is killed. |
| RD-02 | 2 | AUTO | PASS | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): [RD-02] flutter test: every surah/juz/hizb/page/ayah jump resolves on synthetic mapping; real mapping re-verified by CT-03 once dataset lands | Every surah, juz, hizb and page jump lands correctly (test all). |
| RD-03 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): screenshot tests need real pages 1/2/42/293/604 + bundled Hafs font; neither available (CT-02). Resolution: dataset + font from same version | Screenshot tests of pages 1, 2, 42, 293, 604 (light/dark, scale 1.0 and 2.0) show no clipping. Run in one pinned environment with bundled fonts. |
| RD-04 | 2 | DEVICE | PENDING_HUMAN | DEVICE: needs real dataset/font on Android + iPhone | Diacritics and pause marks render correctly on Android and iPhone. |
| RD-05 | 2 | AUTO | PASS | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): [RD-05] widget test: left-to-right drag page 1 -> page 2 (RTL PageView forced, D-17, both languages by construction); synthetic content | In Arabic and English interfaces, a left-to-right drag goes from page 1 to page 2. |
| BM-01 | 2 | AUTO | PASS | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): [BM-01] flutter tests: add/edit/remove + note CRUD survive DB reopen; ayah-sheet bookmark widget test | Bookmarks and notes can be added, edited, removed, and survive restart. |
| SH-01 | 2 | AUTO | PASS | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): [SH-01] unit test on synthetic text: unmodified canonical_text + surah name + ayah number + attribution; share copies via clipboard. Real-text confirmation pending dataset | Sharing an ayah gives unmodified `canonical_text`, surah name, ayah number and attribution. |
| SH-02 | 2 | DEVICE | PENDING_HUMAN | DEVICE: needs real dataset encoding shared into a messaging app | Shared text is readable in a common messaging app. If the dataset's encoding is not, ask the owner before sharing a labelled imlaei text instead. |
| SR-01 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): matching logic PASS on synthetic words ([SR-01-logic] order); criterion names real 2:3 — needs dataset | «الصلاة» returns results including 2:3. |
| SR-02 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): phrase logic PASS synthetic ([SR-02-logic]); real 112:1 needs dataset | «قل هو الله احد» (no hamza) returns 112:1. |
| SR-03 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): hamza-insensitive logic PASS synthetic ([SR-03-logic]); real 2:124 needs dataset | «ابراهيم» and «إبراهيم» give identical results, including 2:124. |
| SR-04 | 2 | AUTO | PASS | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): [SR-04-logic] no-match empty + canonical unchanged; search screen empty state implemented. Real-text recheck pending dataset | No match shows an empty state; canonical text is unchanged after searching. |
| SR-05 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): attached-و logic PASS synthetic ([SR-05-logic] + Rust sr_05); real 2:45 needs dataset | «الصلاة» also returns 2:45, where it has an attached «و». |
| SR-06 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): short-word exactness PASS synthetic ([SR-06-logic] + Rust sr_06); real 1:2 exclusion needs dataset | «له» does not match «لله» (1:2 is not returned). |
| SR-07 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): ال→لل logic PASS synthetic ([SR-07-logic] + Rust sr_07); real 1:2 needs dataset | «الله» returns 1:2, where it is written «لله». |
| AU-01 | 3 | AUTO | PASS | 23 Dec 2026 Phase 3 (local commit in PROJECT_STATUS): flutter test 41 passed incl. audio_test.dart — [AU-01] fake-server cut at 50% resumes via Range (header asserted), server-ignoring-Range restarts cleanly, MD5 mismatch deletes + never ready, duplicate calls join one transfer; duration probe faked | Against a fake server: a cut at 50% resumes or restarts cleanly. A file is ready only if its size is above 0, matches `Content-Length` when given, and decodes with a valid duration. |
| AU-02 | 3 | AUTO | PASS | 23 Dec 2026 Phase 3 (local commit in PROJECT_STATUS): flutter test 41 passed incl. audio_test.dart — [AU-02] delete surah removes files, DB rows reset, storage accounting empties | Deleting downloads removes files and updates the database. |
| AU-03 | 3 | DEVICE | PENDING_HUMAN | 23 Dec 2026 Phase 3: just_audio+audio_service wired (background service, lock-screen controls, iOS audio mode) but NOT device-tested — airplane mode/lock screen/call interruption/headphone removal/basmala-by-ear remain DEVICE checks for owner | Airplane-mode playback, lock-screen controls, call interruption and headphone removal work; the basmala is heard once at surah start for each reciter. |
| AU-04 | 3 | AUTO | PASS | 23 Dec 2026 Phase 3 (local commit in PROJECT_STATUS): flutter test 41 passed incl. audio_test.dart — [AU-04] fake engine exact sequence: ayah repeat x2, range repeat x2 with pause, no-repeat | Ayah repeat, range repeat and pauses play the exact expected sequence. |
| AU-05 | 3 | AUTO | PASS | 23 Dec 2026 Phase 3 (local commit in PROJECT_STATUS): flutter test 41 passed incl. audio_test.dart — [AU-05] both reciters, surahs 1/9/mid-surah start; by-ear confirmation still AU-03 PENDING_HUMAN | Surah-start playlists follow the per-reciter basmala rule in §26.1. |
| AU-06 | 3 | AUTO | PASS | 23 Dec 2026 Phase 3 (local commit in PROJECT_STATUS): flutter test 41 passed incl. audio_test.dart — [AU-06] deleted ready file resets to not_downloaded at startup reconcile | A missing audio file is reset to "not downloaded" at startup. |
| RC-01 | 4 | AUTO | PASS | 23 Dec 2026 Phase 4 (local commit in PROJECT_STATUS): flutter test 56 passed incl. recitation_test.dart + recitation_screen_test.dart — [RC-01] fake recorder/player: hidden-by-default, record, replay, self-mark ayah/word, grade; widget setup/recording/summary; no model installed. Real-device recording is RC-04 | Self-check mode (hide text, record, replay, self-mark) works with no model installed. |
| RC-02 | 4 | AUTO | PASS | 23 Dec 2026 Phase 4 (local commit in PROJECT_STATUS): flutter test 56 passed incl. recitation_test.dart + recitation_screen_test.dart — [RC-02] mock outputs: 4 categories correct; low-confidence/uncertain/resolved/unknown = uncertain «غير مؤكد», never mistake; cautious «قد تكون» wording | Event classification is correct on deterministic mock outputs; low confidence is `uncertain`, never a mistake. Real audio is tested under RC-04. |
| RC-03 | 4 | AUTO | PASS | 23 Dec 2026 Phase 4 (local commit in PROJECT_STATUS): flutter test 56 passed incl. recitation_test.dart + recitation_screen_test.dart — [RC-03] HttpOverrides zone records zero Dart-layer requests through a full session + code scan: no HttpClient in recitation layer. Native layer is RC-09 DEVICE | A session makes no Dart-layer network requests. |
| RC-04 | 4 | DEVICE | PENDING_HUMAN | DEVICE: §30 thresholds (false warnings ≤1/5min, ≥80% deliberate caught, ≥90% warnings real, analysis faster than recording; corpus ≥10 speakers/2h/200 mistakes) not measured; spike steps docs/phase0/TILAWA_FEASIBILITY.md §9. UI states «المحرك بانتظار تجربة الجهاز», no accuracy claimed | §30 thresholds are met, or the owner has approved the self-check fallback. |
| RC-05 | 4 | HUMAN | PENDING_HUMAN | HUMAN: qualified teacher to approve categories + Arabic wording (cautious «قد تكون…»/«غير مؤكد» + disclaimer shipped meanwhile) | A qualified teacher approves the categories and Arabic wording. |
| RC-06 | 4 | AUTO | PASS | 23 Dec 2026 Phase 4 (local commit in PROJECT_STATUS): flutter test 56 passed incl. recitation_test.dart + recitation_screen_test.dart — [RC-06] wrong SHA-256 and interrupted (size-mismatch) model files deleted, never registered; registry remove deletes rows+files and returns to self-check. SDK-side integrity (ModelIntegrityError) + pinned id/SHA check in adapter; native cache deletion unverified (no SDK API) — spike question | A model with a wrong SHA-256 or an interrupted download is deleted and never registered. Removing a model returns to self-check mode. |
| RC-07 | 4 | AUTO | PASS | 23 Dec 2026 Phase 4 (local commit in PROJECT_STATUS): flutter test 56 passed incl. recitation_test.dart + recitation_screen_test.dart — [RC-07] kPronunciationEnabled=false, disclaimer on setup/recording/summary + widget-asserted; adapter code scan: telemetry:false, no sendReport/startRecording/pronunciation | The pronunciation/Tajweed flag is off and the disclaimer is shown. |
| RC-08 | 4 | AUTO | PASS | 23 Dec 2026 Phase 4 (local commit in PROJECT_STATUS): flutter test 56 passed incl. recitation_test.dart + recitation_screen_test.dart — [RC-08] recording plays on summary, deleted on leave + retry + next-start cleanup incl. orphans; keep-recordings setting preserves | With default retention, the recording plays on the summary screen and is deleted on leaving it, on retry, or at next start after a crash. |
| RC-09 | 4 | DEVICE | PENDING_HUMAN | DEVICE: airplane-mode analysis + traffic capture (native incl., telemetry off proof) on real phones; spike §9 steps 7-8 | In airplane mode analysis works; a traffic capture with network on shows no requests from any layer, native included. |
| PR-02 | 4 | AUTO | PASS | 23 Dec 2026 Phase 4 (local commit in PROJECT_STATUS): flutter test 56 passed incl. recitation_test.dart + recitation_screen_test.dart — [PR-02] delete session removes events+session rows and audio file | Deleting a session removes its rows and audio file. |
| PR-05 | 4 | AUTO | PASS | 23 Dec 2026 Phase 4 (local commit in PROJECT_STATUS): flutter test 56 passed incl. recitation_test.dart + recitation_screen_test.dart — [PR-05] permission requested only at session start (0 on setup), denial = usable setup state with explanation, widget-asserted; RECORD_AUDIO/NSMicrophoneUsageDescription in allowlists | Microphone permission is requested only when a session starts; denial shows a usable state without crashing. |
| MM-01 | 5 | AUTO | PASS | 23 Dec 2026 Phase 5 (local, commit in PROJECT_STATUS): flutter test 100 passed incl. phase5_test.dart + phase5_widget_test.dart; cargo quran_core 10; analyze clean — [MM-01] full §32 matrix in Rust (mm_01_full_matrix_all_boxes_and_grades: boxes 0-5 x grades x due/overdue/early/override + worst-grade orders) and identical Dart-mirror matrix test; production path is Rust via bridge (init in main), mirror only when native lib absent (host tests) | All scheduling cases in §32 pass. |
| MM-02 | 5 | AUTO | PASS | 23 Dec 2026 Phase 5 (local, commit in PROJECT_STATUS): flutter test 100 passed incl. phase5_test.dart + phase5_widget_test.dart; cargo quran_core 10; analyze clean — [MM-02] targets resolved by surah/range/page on synthetic content, edit keeps schedule/history, pause leaves queue + resume due-today, delete removes reviews, overlap hint, status lifecycle table, every attempt kept; widget stats/grade/history | Targets by surah, range and page work; each attempt is kept in history. |
| MM-03 | 5 | AUTO | PASS | 23 Dec 2026 Phase 5 (local, commit in PROJECT_STATUS): flutter test 100 passed incl. phase5_test.dart + phase5_widget_test.dart; cargo quran_core 10; analyze clean — [MM-03] manual queue grading with no engine: deterministic overdue order + limit, forgot-then-good stays box 0, early good unchanged / override advances; widget grade tap reschedules | Manual review works without the recitation engine. |
| MM-04 | 5 | AUTO | PASS | 23 Dec 2026 Phase 5 (local, commit in PROJECT_STATUS): flutter test 100 passed incl. phase5_test.dart + phase5_widget_test.dart; cargo quran_core 10; analyze clean — [MM-04] controller test: summary grade on exact-range target adds self_check review linked to sessionId and reschedules (box1/+3d), same-grade re-tap adds no duplicate, change to forgot logs attempt and worst-of-day wins (box0/+1d); summary UI note + create-target button | A grade on the session summary of a memorization target adds a review and reschedules it. |
| AD-01 | 6 | AUTO | PASS | 23 Dec 2026 Phase 6 (local, commit in PROJECT_STATUS): flutter test 125 passed (25 new: 18 unit phase6_test.dart + 7 widget phase6_widget_test.dart); analyze clean; cargo 10; python content 14 + adhkar seed 8 — [AD-01] counter stops at target, persists per item+local date across DB reopen, date rollover starts fresh, manual reset with confirm + undo restoring exact count (widget), completion history kept, favourites toggle | The counter stops at the repeat count, survives restart, resets manually and on a new date. |
| AD-02 | 6 | AUTO | BLOCKED | 23 Dec 2026 Phase 6 (local, commit in PROJECT_STATUS): flutter test 125 passed (25 new: 18 unit phase6_test.dart + 7 widget phase6_widget_test.dart); analyze clean; cargo 10; python content 14 + adhkar seed 8 — D-16 references-only seed pipeline + in-app importer enforce mandatory source_reference + provenance (source/licence/reviewer/version/SHA-256), reject any embedded dhikr/hadith/Qur'an text, refuse import without Mushaf ayahs; synthetic labelled references pass. No owner-approved real seed shipped (D-05/D-16) and no Mushaf content, so criterion cannot pass yet. Resolution: owner-approved reference list + official archive | Every item, including seed entries, has a source reference. |
| AD-03 | 6 | HUMAN | PENDING_HUMAN | HUMAN: adhkar list/wording/counts/references/rights need owner + qualified teacher approval; no Hisn al-Muslim or non-Qur'anic content shipped; honest waiting state in app | Adhkar list, wording, counts, references and rights are approved. |
| AD-04 | 6 | AUTO | PASS | 23 Dec 2026 Phase 6 (local, commit in PROJECT_STATUS): flutter test 125 passed (25 new: 18 unit phase6_test.dart + 7 widget phase6_widget_test.dart); analyze clean; cargo 10; python content 14 + adhkar seed 8 — [AD-04] fake-gateway tests: permission requested only on first reminder creation, never on app-start sync, denied permission saves reminder and is never re-asked; real flutter_local_notifications 23.2.0 gateway initializes with no permission request. Real OS prompt is NT-01 device check | Notification permission is requested only when a reminder is created. |
| PR-01 | 1 | AUTO | PASS | 23 Dec 2026 Phase 7 (local, commit in PROJECT_STATUS): flutter test 132, analyze clean, cargo 10, python 14+8+6, tool/security_audit.py 35 checks PASS — manifest permissions == allowlist exactly, no exact-alarm/location/ad-id, cleartext off, exported components reviewed, iOS mic+audio-only, no analytics/ads among 222 locked packages | Permissions match `docs/security/permissions_allowlist.json`; no analytics or ad packages in lockfiles. |
| PR-03 | 1 | AUTO | PASS | 23 Dec 2026 Phase 7 (local, commit in PROJECT_STATUS): flutter test 132, analyze clean, cargo 10, python 14+8+6, tool/security_audit.py 35 checks PASS — production https hosts={everyayah.com}, no http://, allowlist={everyayah.com,tilawa.dev}, telemetry:false forced, problem-report APIs never called | Network destinations match `docs/security/network_allowlist.json`. |
| PR-04 | 1 | AUTO | PASS | 23 Dec 2026 Phase 7 (local, commit in PROJECT_STATUS): flutter test 132, analyze clean, cargo 10, python 14+8+6, tool/security_audit.py 35 checks PASS — DEFECT FIXED: Android rules excluded database/recitation.db but path_provider documents=app_flutter/; both backup_rules + data_extraction (cloud+transfer) now exclude root/app_flutter/recitation.db+side files and file/recordings|audio|models; iOS isExcludedFromBackup implemented (Dart+Swift channel, unit-tested, Swift uncompiled no-macOS). Restore behaviour itself is PR-07 DEVICE | Android backup rules and iOS flags match §26.2. |
| DB-01 | 1 | AUTO | PASS | 23 Dec 2026 Phase 7 (local, commit in PROJECT_STATUS): flutter test 132, analyze clean, cargo 10, python 14+8+6, tool/security_audit.py 35 checks PASS — migration matrix complete: app v1->v4, v2->v4, v3->v4 (new Phase 7 test), recitation v1->v2; user data kept both DBs | Migrations from every earlier schema keep user data, in both databases. |
| LC-01 | 1 | AUTO | PASS | 23 Dec 2026 Phase 7 (local, commit in PROJECT_STATUS): flutter test 132, analyze clean, cargo 10, python 14+8+6, tool/security_audit.py 35 checks PASS — tool/license_inventory.py generates full locked inventory in LICENSES.md (222 pub+cargo packages, offline licence classification, zero UNVERIFIED); audit enforces coverage; assets/fonts/model inventoried with caveats | Every locked dependency and bundled asset appears in `LICENSES.md`. |
| BLD-01 | 1 | AUTO | BLOCKED | 23 Dec 2026 Phase 7: APK debug attempted once — Gradle wrapper download SSLException via VM proxy (broken pipe) and VM SDK platform 36 only vs compileSdk 37. CI (docs/ci final, platform 37) / owner Windows must run | Android release build succeeds from a clean clone with a debug/CI keystore. |
| BLD-02 | 1 | AUTO | NOT_RUN | No macOS in VM; macOS CI job prepared in docs/ci/ci.yml, not run | iOS no-codesign build succeeds on macOS. |
| UI-01 | 6 | AUTO | PASS | 23 Dec 2026 Phase 6 (local, commit in PROJECT_STATUS): flutter test 125 passed (25 new: 18 unit phase6_test.dart + 7 widget phase6_widget_test.dart); analyze clean; cargo 10; python content 14 + adhkar seed 8 — [UI-01] widget route matrix: 15 routes (home/mushaf/reader/search/bookmarks/recitation/audio/player/more/adhkar/memorization/wird-setup/settings/storage/about) pumped in Arabic RTL and English LTR with direction + translation assertions; onboarding language switch flips direction | Every screen in §33 has tests for its states in RTL and LTR. |
| UI-02 | 6 | AUTO | PASS | 23 Dec 2026 Phase 6 (local, commit in PROJECT_STATUS): flutter test 125 passed (25 new: 18 unit phase6_test.dart + 7 widget phase6_widget_test.dart); analyze clean; cargo 10; python content 14 + adhkar seed 8 — [UI-02] androidTapTargetGuideline + labeledTapTargetGuideline pass on adhkar list, counter and settings; 200% text scale at 360x640 scrolled with no overflow on home/more/adhkar/settings/storage/mushaf in Arabic and English. Real TalkBack/VoiceOver remains DS-02 PENDING_HUMAN | All controls have semantic labels and touch targets of at least 48 dp. |
| ST-01 | 6 | AUTO | PASS | 23 Dec 2026 Phase 6 (local, commit in PROJECT_STATUS): flutter test 125 passed (25 new: 18 unit phase6_test.dart + 7 widget phase6_widget_test.dart); analyze clean; cargo 10; python content 14 + adhkar seed 8 — [ST-01] settings survive DB close/reopen (language, theme, UI text scale, reader font size, retention, Hijri adjustment, quiet hours/action, vibration); storage screen shows real audio/model/recording sizes+counts with scoped delete (widget + unit) | Language, theme, text scale and retention settings survive restart. |
| PR-06 | 6 | AUTO | PASS | 23 Dec 2026 Phase 6 (local, commit in PROJECT_STATUS): flutter test 125 passed (25 new: 18 unit phase6_test.dart + 7 widget phase6_widget_test.dart); analyze clean; cargo 10; python content 14 + adhkar seed 8 — [PR-06] full clear test: notifications cancelled, all user tables empty (bookmarks/notes/progress/khatma/achievements/memorization/adhkar favourites+counters+history/reminders/settings/audio tracks/model assets/recitation sessions), audio/model/recording files deleted, settings reset, Qur'an ayahs + adhkar content rows remain | "Clear all local data" removes bookmarks, notes, progress, reviews, sessions, recordings, downloads, models, reminders and their notifications, adhkar history, favorites and counters, and resets settings. It also clears the v4/v4.1 user tables: `reading_days`, `reading_events`, `khatma_plans`, `khatma_read_pages`, `completed_pages`, `achievements` and `favorite_surahs`. Qur'an text and adhkar content stay. |
| PF-01 | 7 | DEVICE | PENDING_HUMAN | 23 Dec 2026 Phase 7 VM proxies only (docs/phase7/SECURITY_PERFORMANCE_AUDIT.md): synthetic search median 66.4ms (<300ms), DB open+page query 8ms; cold-start/swipe/audio-start/30-min/size need reference devices + builds — DEVICE targets unmeasured | All targets in §29 are measured and met. |
| PR-07 | 7 | DEVICE | PENDING_HUMAN | 23 Dec 2026 Phase 7: automated part done (rules/flags fixed+audited PR-04, restore-simulation test, PR-06 clear-all re-verified); real backup/restore/device-transfer on phones still DEVICE | After backup/restore or device transfer, study data returns and nothing excluded in §26.2 does. |
| BLD-03 | 7 | HUMAN | PENDING_HUMAN | HUMAN/DEVICE: no production signing keys, store accounts or signed builds exist; signing guide prepared (docs/release/), owner creates and keeps keys | Production-signed builds install and run on real devices. |
| WI-01 | 2 | AUTO | PASS | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): [WI-01] flutter tests: dwell >=3s counts, quick flip does not, same page once/day, ayah-unit credit, repository persistence | Wird progress counts only pages meeting the dwell rule; quick flipping does not complete the wird. |
| WI-02 | 2 | AUTO | PASS | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): [WI-02] flutter tests: month/year/leap/DST-boundary streak math over reading_days keys | Streak/longest-streak math passes month, year and DST boundary cases over `reading_days`. |
| WI-03 | 5 | AUTO | PASS | 23 Dec 2026 Phase 5 (local, commit in PROJECT_STATUS): flutter test 100 passed incl. phase5_test.dart + phase5_widget_test.dart; cargo quran_core 10; analyze clean — [WI-03] 30/60/90/custom (days, pages/day, target date, start page), expected page, ahead/behind + due-today neutral math, projected finish, pause excludes days from expected/projected, khatma_count_out_of_order true/false (out-of-order still counts wird/streak), completion records history + new plan offered | A 30-day khatma plan computes daily target, ahead/behind and projected finish correctly from reading history. |
| WI-04 | 5 | AUTO | PASS | 23 Dec 2026 Phase 5 (local, commit in PROJECT_STATUS): flutter test 100 passed incl. phase5_test.dart + phase5_widget_test.dart; cargo quran_core 10; analyze clean — [WI-04] exact thresholds 0/1, 6/7, 29/30, 99/100, any-juz completion, first khatma; sync idempotent, first unlock time preserved | Achievement rules unlock exactly at their thresholds and never twice. |
| WI-05 | 2 | AUTO | BLOCKED | 23 Dec 2026 Phase 2 (local, commit in PROJECT_STATUS): mechanism PASS with temporary test fixture only ([WI-05]: stable in day, changes next day, shipped seed empty, home honest-empty); criterion needs owner-approved >=90 references (§36) + dataset text | Ayah of the day is stable within a local day, changes next day, and its text comes from `ayahs`. |
| DS-01 | 1 | HUMAN | PASS | Owner approval 23 Dec 2026: Hady approved DS-01 v3 design («تمام اعتمد وكمل علي التصميم»); Phase 2 screens implement v3 literally. DS-02 (TalkBack/VoiceOver DEVICE, Phase 6) NOT approved/passed by this | Owner approves the §40.1 design deliverable before Phase 2 screens are built. |
| DS-02 | 6 | DEVICE | PENDING_HUMAN | DEVICE: TalkBack/VoiceOver scripted flows (reader/player/counter) not run — no device in VM; automated semantics/tap-target/200% evidence under UI-02 only | TalkBack and VoiceOver scripted flows pass for reader, player and counter. |
| GT-01 | 1 | HUMAN | PENDING_HUMAN | HUMAN: snapshot push + CI run are coordinator-owned (23 Dec 2026); the owner-approval record for that push must be entered by the coordinator/owner — this audit does not claim a HUMAN gate (§27) | Owner approval recorded before the first push; no push exists without it. |
| EN-01 | 0 | AUTO | PASS | docs/phase0/TOOLCHAIN_MATRIX.md (checked official sources 23 Dec 2026; Flutter 3.50.4 verified via official releases JSON; VM audit commands run 23 Dec 2026; build-location decision §42) | Toolchain matrix and build-location decision (§42) are documented with checked sources. |
| EN-02 | 1 | HUMAN | PENDING_HUMAN | HUMAN/DEVICE: owner has not yet run the app on his Android phone via docs/setup-windows-ar.md (needs Windows + Android SDK platform 37) | Owner runs the app on his Android phone following `docs/setup-windows-ar.md`. |
| RL-01 | 7 | HUMAN | PENDING_HUMAN | Distribution intent (D-18) + code licence (D-19) + name/bundle-ID (D-20/D-23) undecided; release docs prepared, nothing published | Distribution intent and code licence decided and recorded (§43) before any public release. |
| RL-02 | 7 | AUTO | PASS | 23 Dec 2026 Phase 7 (local, commit in PROJECT_STATUS): flutter test 132, analyze clean, cargo 10, python 14+8+6, tool/security_audit.py 35 checks PASS — docs/release/data-safety-and-privacy-labels.md + privacy-policy.md name both allowlisted hosts and every allowlisted permission, no-data-collected/shared; security_audit enforces the match | Store privacy declarations match the network/permission allowlists (PR-01/PR-03). |
| NT-01 | 6 | DEVICE | PENDING_HUMAN | 23 Dec 2026 Phase 6 (local, commit in PROJECT_STATUS): flutter test 125 passed (25 new: 18 unit phase6_test.dart + 7 widget phase6_widget_test.dart); analyze clean; cargo 10; python content 14 + adhkar seed 8 — logic AUTO evidence: days_mask/multiple-per-type, quiet-hours skip/defer incl. overnight + Sunday wrap, wall-clock next occurrence, TZDateTime DST cases (America/New_York, Africa/Cairo), weekly dayOfWeekAndTime scheduling in device IANA zone, app-start re-sync. DEVICE still required: real reminder firing after a time-zone change on owner's phone | Reminder fires at the set local time after a time-zone change; permission asked only on creation. |

## Phase 0 assessment (23 December 2026)

- `EN-01` (Phase 0, AUTO): PASS 23 Dec 2026 — toolchain matrix + build-location decision documented with checked sources in `docs/phase0/TOOLCHAIN_MATRIX.md`; commit hash recorded in PROJECT_STATUS.md.
- All other IDs belong to Phases 1–7 and are honestly `NOT_RUN` / `PENDING_HUMAN` at Phase 0.

## Phase 2 assessment (23 December 2026, local only, no push)

- Evidence run: `cargo test --workspace` 9 passed; `flutter analyze`
  no issues; `flutter test` 31 passed; `python3
  tool/test_content_pipeline.py` 14 passed; `tool/verify.sh
  --up-to-phase 2` all PASS except Android build (BLD-01 BLOCKED in
  VM, Gradle wrapper download broken pipe) and iOS NOT_RUN (no macOS).
- PASS above is only where the criterion itself was exercised.
  Criteria naming real Qur'an text/references (CT-01/02/03/06,
  RD-03, SR-01/02/03/05/06/07, WI-05) are BLOCKED/PENDING_HUMAN
  until the owner supplies the official archive; their logic passes
  on clearly-labelled synthetic fixtures that never ship.
- DS-01 PASS by owner approval of v3 (23 Dec 2026). DS-02 remains
  PENDING_HUMAN (DEVICE, Phase 6).

## Phase 4 assessment (23 December 2026, local only, no push)

- Evidence run: `cargo test --workspace` 9 passed; `flutter analyze`
  no issues; `flutter test` 56 passed (15 new Phase 4);
  `python3 tool/test_content_pipeline.py` 14 passed.
- Self-check is complete and model-independent (RC-01/RC-08/PR-05/
  PR-02 PASS). Engine adapter + tilawa_sdk 2.5.1 compile in
  analyze/test with telemetry forced off and report APIs unwired
  (RC-02/RC-03/RC-06/RC-07 PASS at logic/UI level).
- RC-04/RC-05/RC-09 remain PENDING_HUMAN: §30 thresholds
  (≤1 false warning/5 min, ≥80% deliberate mistakes caught, ≥90%
  warnings real, analysis faster than recording) are unmeasured on
  devices; teacher approval pending; iOS floor decided 15.4 by owner
  23 December 2026 and applied (build proof pending next CI run). Android APK build BLOCKED in VM (Gradle wrapper
  broken pipe, BLD-01); iOS NOT_RUN (no macOS).

## DS-01 T-review amendments assessment (23 December 2026, local only, no push)

- Evidence run: `flutter analyze` no issues; `flutter test` 81
  passed (25 new T tests: grammar T-05, surah search T-06, Hijri
  T-10, khatma consistency T-08, counter T-02/T-03, memorization
  T-25/T-26/T-27, reminders/quiet T-31/T-48, onboarding T-35,
  200% text scale T-04, reader T-13/T-44, adhkar design
  T-28/T-29, wird setup T-11, delete-all T-32/font preview T-33);
  `cargo test --workspace` 9 passed;
  `python3 tool/test_content_pipeline.py` 14 passed.
- Per-item audit: `docs/phase2/T-REVIEW-STATUS.md` (T-01..T-48:
  done-in-app with commit, design-only, design-v4, Phase 5/6,
  blocked). Adhkar content stays BLOCKED (D-05/D-16, AD-02/AD-03
  PENDING — placeholder slots, no dhikr text typed); reminder
  scheduling engine + AD-04 permission Phase 6; IBM Plex font file
  not embedded yet (T-38, no verified asset in repo, no external
  link); memorization is basics ahead of Phase 5 (MM-04 NOT_RUN).
- No criterion above was upgraded to PASS by this pass beyond its
  existing evidence; notes record partial progress honestly.

## Phase 5 assessment (23 December 2026, local only, no push)

- Evidence run: `flutter test` 100 passed (19 new Phase 5: 15 unit
  + 4 widget); `flutter analyze` no issues; `cargo test
  --workspace` quran_core 10 passed (full MM-01 matrix) + clippy
  `-D warnings` clean; `python3 tool/test_content_pipeline.py` 14.
- MM-01/MM-02/MM-03/MM-04/WI-03/WI-04 PASS (AUTO logic/UI on
  labelled synthetic fixtures). Schema v3 (`paused`) migration
  v1->v3 and v2->v3 tested (DB-01 evidence grows; status stays
  NOT_RUN until every-earlier-schema matrix incl. recitation.db
  is complete). Persistence across DB reopen + clear-data wipe
  (content kept) tested.
- Honest blockers unchanged: Mushaf content BLOCKED (target
  creation/repeat-listen resolve through content tables; waiting
  state shown, add disabled), audio public-release licence
  BLOCKED, DS-02 device check PENDING_HUMAN (Phase 6), BLD-01
  BLOCKED in VM / BLD-02 NOT_RUN.
- Summary: `docs/phase5/ملخص-المرحلة-5.md`.

## Phase 6 assessment (23 December 2026, local only, no push)

- Evidence run: `flutter test` 125 passed (25 new Phase 6: 18 unit
  + 7 widget); `flutter analyze` no issues; `dart format` applied;
  `cargo test --workspace` 10 passed;
  `python3 tool/test_content_pipeline.py` 14 passed;
  `python3 tool/test_adhkar_seed_pipeline.py` 8 passed.
- AD-01/AD-04/UI-01/UI-02/ST-01/PR-06 PASS (AUTO). Adhkar counter
  D-12 complete (stop at target, per item+date, reset confirm/undo,
  rollover, history, favourites); D-16 references-only seed pipeline
  (Python + in-app importer, provenance + SHA-256, embedded text
  refused, synthetic labelled fixtures only); reminders engine on
  flutter_local_notifications 23.2.0 (opt-in, permission only on
  first creation, quiet-hours skip/defer incl. overnight, wall-clock
  weekly scheduling, inexact alarms); full English LTR (270-string
  layer + inline strings, direction-aware icons); Hijri ±2 wired
  with calculated label, dates day/month/year; storage management
  screen; PR-06 full clear incl. files/notifications.
- Honest blockers: AD-02 BLOCKED / AD-03 PENDING_HUMAN (no
  owner-approved adhkar seed, no Mushaf content — waiting state
  shipped, no dhikr/hadith text typed, no Hisn al-Muslim);
  NT-01/DS-02 PENDING_HUMAN (real device firing after time-zone
  change; TalkBack/VoiceOver); BLD-01 BLOCKED in VM (now also
  needs Android SDK platform 37 for compileSdk 37); BLD-02
  NOT_RUN; IBM Plex font file still not embedded (T-38); audio
  public-release licence BLOCKED.
- Summary: `docs/phase6/ملخص-المرحلة-6.md`.

## Phase 7 assessment (23 December 2026, local only, no push)

- Evidence run: `tool/verify.sh --up-to-phase 7` — cargo fmt/
  clippy clean, cargo test 10; dart format clean, `flutter
  analyze` no issues, `flutter test` 132 passed (7 new Phase 7);
  python content 14 + adhkar seed 8 + security-audit tamper 6;
  `tool/security_audit.py` 35 checks PASS; licence inventory
  current. Content integrity BLOCKED honestly (no seed, CT-02).
  Android build BLOCKED in VM (Gradle wrapper SSL via proxy +
  SDK platform 36 vs compileSdk 37); iOS NOT_RUN (no macOS).
- Defects fixed: Android backup exclusion wrong directory
  (app_flutter/recitation.db + side files, both rule files),
  iOS isExcludedFromBackup implemented, cleartext explicitly
  off, licence inventory completed/generated (LC-01).
- PR-04/DB-01/LC-01/RL-02 PASS (AUTO evidence); PR-01/PR-03
  evidence refreshed PASS. PF-01/PR-07/BLD-03/RL-01 stay
  PENDING_HUMAN; BLD-01 BLOCKED (VM), BLD-02 NOT_RUN.
- Release preparation only — nothing published: privacy policy
  AR+EN, store listings AR+EN with blocked-claim caveats, data
  safety/privacy labels, signing guide, versioning + release
  checklist, first-push guide, final CI in docs/ci/.
- Launch verdict: NOT ready for public release. Blockers:
  Mushaf archive/font, audio licence, adhkar seed/teacher,
  Tilawa device/teacher, ayah seed >=90, Plex font file,
  bundle-ID/name/distribution/code-licence decisions, signed
  builds + device gates, owner store accounts.
- Summary: `docs/phase7/ملخص-المرحلة-7.md`; audit detail:
  `docs/phase7/SECURITY_PERFORMANCE_AUDIT.md`.

## Improvement Cycle 1 (23 December 2026, local only, no push)

- DS-01 v4 parity audit: `docs/improvement/cycle-01-parity.md`
  (tokens exact; intentional/spec differences listed; reader
  pager, recitation dropdown, about rows, English search count
  fixed with widget tests).
- Defect hunt with failing-first tests (`test/unit/cycle1_test.dart`
  21 + `test/widget/cycle1_widget_test.dart` 4): Arabic 100+
  grammar, §32 new+early-good and corrupt box (Rust+Dart),
  download delete/pause races + Content-Range + manifest cache +
  large-ID3 probe, khatma pause/resume/validation, wird midnight
  rollover, reminder daysMask + DST gap, PR-06 catalog-preserving
  clear, reader deep-link page clamp. No criterion status changed:
  MM-01/PR-06/UI-01/UI-02 evidence strengthened, still PASS;
  DS-02/NT-01/PF-01/AU-03/RC-04 stay PENDING_HUMAN; BLD-01
  BLOCKED, BLD-02 NOT_RUN.
- Accessibility: remaining screens at 200% text / 360dp in Arabic
  and English; tap-target guidelines on audio + memorization.
- Performance (synthetic labelled VM data, 6,236 rows): search
  index cached per screen session (DB load median 28.7ms avoided
  per repeat search); ayahsPerPage/juzIndex SQL aggregation
  27ms -> 4.4ms/2.5ms median. Device PF-01 unchanged.
- Owner packet: `docs/owner/` (Mushaf archive, permission
  letters not sent, phone/Tilawa trial, first push + CI/SDK 37).
- Evidence run: `flutter test` 157 passed, `flutter analyze` no
  issues, format clean, `cargo test -p quran_core` 10 passed
  (clippy/fmt clean), python 14+8+6, security audit 35/35 PASS,
  licence inventory current, content integrity BLOCKED honestly
  (CT-02). Summary: `docs/improvement/ملخص-دورة-تحسين-1.md`.

## Phase 9 — v1.1 deferred features (23 December 2026, local only)

Definition correction recorded in Appendix B: Phase 9 = v1.1
deferred features needing no owner content/licence; Phase 10 =
release candidate + complete-upload rehearsal; push once after
Phase 10 on the owner's word. Device/content/Tilawa gates remain
external blockers, unchanged.

| ID | Gate | Status | Evidence |
|---|---|---|---|
| EX-01 | AUTO | PASS | `test/unit/phase9_test.dart`: versioned+checksummed export, §26.2 scope (no recordings/downloads/models/session links/device settings/paths), replace round-trip, merge idempotent + credit-preserving, 9 tampered/foreign files refused with nothing written. Widget: settings section AR RTL + EN LTR at 200%/360dp. Android SAF picker + iOS document picker: PENDING_HUMAN (no device). |
| WG-01 | AUTO+DEVICE | PASS (data path) / PENDING_HUMAN (rendering) | Dart payload + channel mock test (local numbers only, no ayah text, missing host never throws); `HomeWidgetProvider.kt` + DS-01 layout + manifest receiver reviewed, security audit exported-component check updated with justification. Kotlin compile + launcher rendering BLOCKED here (BLD-01, SDK 37 absent); iOS widget PENDING_HUMAN. |
| TF-01 | AUTO | PASS | `tool/test_tafsir_pipeline.py` 5 + Dart validator tests: provenance/licence/owner-approval required, duplicates/range/checksum refused, ayah bound vs dataset counts; validation only — `tafsir_entries` stays empty, no text anywhere, no dead UI button. |
| SR-08 | AUTO | PASS | Rust + Dart mirrored normalization: punctuation separators, Arabic-Indic digits, bidi/zero-width stripped; query cap, clear button, live-region result count; reader ayah 48dp targets + semantics hint, EN pager digits. |
| UI-03 | AUTO | PASS | `tool/check_strings.py` in verify: S.ar/S.en parity, tr() pairs complete, no hardcoded Arabic UI literals outside Arabic sources. Six real leaks fixed (search count, teacher disclaimer, memorization history, ayah-of-day ref, ayah share, audio notification channel/album). |

Evidence run: `tool/verify.sh --up-to-phase 9` — flutter test
204, analyze clean, cargo 13 (fmt/clippy clean), python suites
incl. tafsir 5, English audit PASS, security audit PASS, binary
mirrors in sync (no new binaries); BLD-01 BLOCKED (SDK 37),
BLD-02 NOT_RUN, as before. Summary:
`docs/phase9/ملخص-المرحلة-9.md`. Launch verdict unchanged:
NOT ready for public release.

## Phase 10 — release candidate + complete-upload rehearsal (23 Dec 2026, local only)

- Full `tool/verify.sh` (all phases, toolchains on PATH): PASS —
  cargo fmt/clippy clean, cargo test 13; dart format clean,
  `flutter analyze` no issues, `flutter test` 204; python content
  19 + adhkar 10 + security tamper 6 + icons/binaries 14 +
  tafsir 5 + upload rehearsal 4; security/privacy audit 35/35
  PASS; licence inventory current; English audit PASS; content
  integrity BLOCKED honestly (CT-02). BLD-01 BLOCKED/NOT_RUN
  (Android SDK platform 37 absent on host), BLD-02 NOT_RUN (no
  macOS) — CI (updated to full verify) / owner Windows cover.
- BIN-01 rehearsal PASS: `tool/upload_rehearsal.py` selected
  tracked + unignored untracked (sync records excluded),
  validated UTF-8 + 2,000-file/16MiB bounds, proved mirror
  coverage of exactly the 40 PNG binaries, and restored all 40
  byte-identically (SHA-256 vs manifest and originals) from the
  snapshot files alone in a fresh temp dir. Inventory:
  `docs/phase10/UPLOAD_INVENTORY.md`; packet + exact push
  procedure: `docs/phase10/RELEASE_CANDIDATE.md`.
- Version 0.2.0+2 (RC bump, still 0.x). No criterion status
  changed: device/content/licence gates stay PENDING_HUMAN /
  BLOCKED exactly as recorded; nothing pushed or published.
  Summary: `docs/phase10/ملخص-المرحلة-10.md`.

## Phase 11 — acceptance audit, one by one (23 Dec 2026, local)

Walked every criterion in §28 + §46 (73 IDs) against this report,
`HUMAN_TASKS.md`, `PROJECT_STATUS.md` and `TASKS.md`, then re-ran
the full verification on HEAD `13cc7b5` plus this audit's test
file. No design/behaviour change; no push/merge/publish/contact
by this audit (snapshot push + CI run #1 are coordinator-owned).

Classification of the 73 §28/§46 criteria:

- **PASS (42):** CT-04, RD-01, RD-02, RD-05, BM-01, SH-01, SR-04,
  AU-01, AU-02, AU-04, AU-05, AU-06, RC-01, RC-02, RC-03, RC-06,
  RC-07, RC-08, PR-02, PR-05, MM-01, MM-02, MM-03, MM-04, AD-01,
  AD-04, PR-01, PR-03, PR-04, DB-01, LC-01, UI-01, UI-02, ST-01,
  PR-06, WI-01, WI-02, WI-03, WI-04, DS-01 (owner approval
  recorded 23 Dec 2026), EN-01, RL-02.
- **BLOCKED licence/content/host (14):** CT-01, CT-02, CT-03,
  CT-06, RD-03, SR-01, SR-02, SR-03, SR-05, SR-06, SR-07
  (official Mushaf archive/font absent), AD-02 (no approved
  adhkar seed), WI-05 (no owner ayah-of-day seed ≥90 + dataset),
  BLD-01 (Android SDK platform 37 absent on this host; CI/owner
  Windows cover it).
- **PENDING_HUMAN/DEVICE (16):** CT-05, RD-04, SH-02, AU-03,
  RC-04, RC-05, RC-09, AD-03, PF-01, PR-07, BLD-03, DS-02,
  GT-01, EN-02, RL-01, NT-01. None claimed by this audit (§27).
- **NOT_RUN (1):** BLD-02 (no macOS here; macOS CI must run).
- **FAIL:** none remaining after the fixes below.

Appendix B criteria (7, outside §28/§46): ICON-01 PASS (auto;
owner visual approval still PENDING_HUMAN), BIN-01 PASS,
EX-01 PASS (auto; Android SAF/iOS picker PENDING_HUMAN),
WG-01 PASS data path (launcher rendering PENDING_HUMAN),
TF-01 PASS, SR-08 PASS, UI-03 PASS.

Locally-fixable FAILs found and fixed test-first:

1. **RD-05 evidence gap:** criterion names Arabic AND English
   interfaces; only Arabic was exercised. Added
   `test/widget/phase11_acceptance_test.dart` English LTR drag
   page 1 → page 2 — passes, no code change needed.
2. **UI-02 evidence gap:** criterion says ALL controls; guideline
   checks covered a few screens. Same file now runs
   androidTapTargetGuideline + labeledTapTargetGuideline on all
   15 routes in Arabic RTL and English LTR — passes, no code
   change needed.
3. **Report gaps:** no Phase 8 / Improvement Cycle 2 section,
   stale header, and empty evidence cells for BLD-03/GT-01/
   EN-02. Fixed above/in this section; `HUMAN_TASKS.md` updated
   for the pushed snapshot + queued CI without claiming GT-01.

Evidence run (23 Dec 2026, toolchains in `~/toolchains`):
`tool/verify.sh` (all phases) PASS — cargo fmt/clippy clean,
cargo test 13; dart format clean, `flutter analyze` no issues,
`flutter test` 207 (204 + 3 new Phase 11); python content 19 +
adhkar 10 + security tamper 6 + icons/binaries 14 + tafsir 5 +
upload rehearsal 4; security/privacy audit PASS (35 checks);
licence inventory current; English audit PASS; binary mirrors
in sync; upload rehearsal PASS (40 PNG restored byte-identical);
content integrity BLOCKED honestly (CT-02, no seed). BLD-01
BLOCKED/NOT_RUN (SDK 37), BLD-02 NOT_RUN (no macOS), as before.
Launch verdict unchanged: NOT ready for public release.
Summary: `docs/phase11/ملخص-مراجعة-القبول.md`.
