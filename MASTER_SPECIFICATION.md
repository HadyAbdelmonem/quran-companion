# Quran Companion --- Master Build Specification

**Document type:** Product Requirements + Technical Architecture + AI
Agent Execution Instructions\
**Target platforms:** Android and iOS\
**Publication model:** Personal / non-commercial\
**Primary language:** Arabic (RTL-first), with English support\
**Qur'an edition:** Madinah Mushaf\
**Recitation mode:** Advanced\
**Connectivity:** Offline-first; internet is optional and used primarily
to download audio/model assets\
**Audio:** Downloadable for local playback\
**Rust:** Mandatory core technology\
**Revision:** v4.1 (23 December 2026)

> Sections 26--36 add default decisions, verification gates and
> measurable acceptance criteria. Where they differ from earlier
> sections, Sections 26--36 take precedence.
>
> **v4 additions (Sections 37--48)** were added after the owner's review
> of v3 on 23 December 2026. They do not change any locked decision in
> Section 1.1. They add: the daily-reading habit and khatma system
> (§37), an explicit tafsir/translation decision (§38), one consolidated
> database schema (§39), a design system with an owner design-approval
> gate (§40), owner approval gates that override the commit/push
> instruction in §24 (§41), a practical toolchain and environment plan
> (§42), release/store/legal completion (§43), a content and audio
> acquisition runbook (§44), notifications/widgets/Hijri scope (§45),
> additional acceptance criteria (§46), risk register and MVP cut line
> (§47), and the owner's remaining decisions with defaults (§48).
> Where Sections 37--48 differ from earlier sections, Sections 37--48
> take precedence.
>
> **v4.1 corrections** (owner-reviewed addendum, merged into this single
> file 23 December 2026): the first instruction in §24 is replaced;
> reading-history pruning, wird and khatma rules are fixed (§37/§39);
> quiet-hours storage is defined (§45); the verification report and
> clear-all-data scope cover the v4 tables (§28/§35); the owner's
> ayah-of-the-day seed task, design screens and phase mapping are
> added (§20/§33/§36/§40); clean-clone CI handling of unredistributable
> datasets is defined (§41/§42/§44); and the MVP cut line is clarified
> (§47). This file is the single master specification; there is no
> separate addendum to consult.

------------------------------------------------------------------------

## 1. Mission and Product Outcome

Build a complete, polished Qur'an companion application for Android and
iOS. The app must provide a reliable Madinah Mushaf reading experience,
locally stored Qur'an content, downloadable recitations, memorization
and revision tools, adhkar, and an advanced recitation-practice
assistant.

The finished product must be a usable application---not merely a
prototype, static UI, clickable mockup, or starter scaffold.

The application must prioritize:

1.  Correctness and trustworthiness of Qur'anic text.
2.  Offline availability of core functionality.
3.  Privacy: recordings remain on the device.
4.  Clear distinction between verified recognition and uncertain AI
    feedback.
5.  Excellent Arabic typography, RTL behavior, accessibility, and
    usability.
6.  No mandatory account, subscription, paid API, or hosted backend.

### 1.1 Locked product decisions

Treat these as fixed unless the product owner explicitly changes them:

-   Personal / non-commercial publication.
-   Android and iOS.
-   Madinah Mushaf.
-   Hafs \`an Asim as the initial recitation riwayah, subject to source
    verification.
-   Downloadable audio stored locally.
-   Rust is mandatory, not optional.
-   Advanced recitation practice.
-   Offline-first operation for all core features.
-   Internet may be used to download audio, application updates, and
    explicitly requested model/content updates.
-   No user account, cloud sync, analytics, advertising, subscription,
    paid API, or required backend.
-   No audio recording upload. User recordings and recognition
    processing remain local.

------------------------------------------------------------------------

## 2. Required Engineering Behavior for the AI Coding Agent

You are the lead software architect, Flutter/Dart engineer, Rust
engineer, ML integration engineer, UI/UX engineer, QA engineer, and
release engineer for this project.

Do not stop after generating a folder structure, README, design mockup,
or home screen. Continue implementing, testing, fixing, and documenting
the application through the defined phases.

### 2.1 Non-negotiable rules

-   Flutter and Dart are the primary application stack.
-   Rust must be used for meaningful core logic, not added as an unused
    demonstration.
-   Use `flutter_rust_bridge` or another technically justified,
    maintained bridge to connect Flutter and Rust.
-   Keep UI code separate from domain logic, persistence, audio, and ML
    integration.
-   Use a local database. Prefer SQLite with Drift unless a documented
    technical reason justifies another choice.
-   Use Riverpod for state management and GoRouter for navigation unless
    compatibility research shows a material blocker.
-   Do not invent package APIs, SDK methods, model capabilities, or
    command-line options. Inspect the actual package version and
    official documentation before implementation.
-   Pin compatible dependency versions and commit the lockfile.
-   Do not silently replace a required technology. If a dependency is
    incompatible, document the evidence and propose the smallest
    compliant alternative.
-   No paid APIs, mandatory hosted services, or proprietary service
    dependencies.
-   No network requirement for reading the Qur'an, browsing the Mushaf,
    bookmarks, memorization tracking, adhkar, or local audio playback.
-   Never modify, normalize, paraphrase, or silently correct the
    canonical Qur'anic text.
-   Never label uncertain model output as a confirmed recitation error.
-   Do not claim complete Tajweed assessment unless the implemented
    model demonstrably supports the relevant rules and has been
    validated.
-   Do not store or transmit recordings without explicit, separate user
    consent. The default is local-only processing.
-   Every significant feature must have tests and documented acceptance
    criteria.

### 2.2 Work discipline

Before implementing a phase:

1.  Read this entire specification.
2.  Inspect the existing repository and toolchain.
3.  Verify current package versions, platform minimums, licenses, and
    model availability.
4.  Write or update the phase plan and acceptance tests.
5.  Implement the smallest complete vertical slice.
6.  Run formatting, static analysis, unit tests, integration tests, and
    relevant platform builds.
7.  Fix failures before proceeding.
8.  Update `PROJECT_STATUS.md`, `TASKS.md`, and the decision log.
9.  Record any limitation honestly.

Never report a test as passed unless it was actually run and its result
was observed.

------------------------------------------------------------------------

## 3. Product Scope

### 3.1 Core modules

1.  Qur'an text and content package.
2.  Madinah Mushaf reader.
3.  Surah, Juz, Hizb, page, and Ayah navigation.
4.  Search and bookmarks.
5.  Audio library, downloads, and player.
6.  Advanced recitation practice and feedback.
7.  Memorization plans and revision tracking.
8.  Adhkar and daily worship tools.
9.  Settings, accessibility, privacy, and local data management.
10. Diagnostics, backup/export where safe and useful, and release
    infrastructure.

### 3.2 Explicitly out of scope for the initial release

-   User accounts and social profiles.
-   Cloud synchronization.
-   Online community or public leaderboards.
-   Subscription plans or in-app purchases.
-   Paid AI APIs or remote speech recognition.
-   Uploading voice recordings to a server.
-   A mandatory web dashboard or backend.
-   Unsupported claims that AI can replace a qualified Qur'an teacher.
-   Any feature that compromises the correctness or provenance of
    Qur'anic text.

------------------------------------------------------------------------

## 4. Recommended Technology Architecture

Use a maintainable, offline-first architecture with clear boundaries.

### 4.1 Flutter application

-   Flutter stable channel, selected after checking the current stable
    release and plugin compatibility.
-   Dart null safety.
-   Riverpod for state management.
-   GoRouter for routing.
-   Drift + SQLite for structured local persistence.
-   `just_audio` for playback.
-   `audio_service` for background playback and media controls, if
    current compatibility is verified.
-   `record` for microphone capture, subject to platform permission and
    recording lifecycle tests.
-   `audio_session` for audio focus and interruptions.
-   Local notifications only where required for user-created reminders.
-   `path_provider` for app-managed storage paths.
-   `shared_preferences` only for simple non-relational settings; not as
    the primary database.
-   `flutter_rust_bridge` for the Rust boundary.
-   ONNX Runtime or another supported local inference runtime only after
    platform, binary-size, and license verification.

These are candidate dependencies, not permission to use an unverified or
incompatible version. Check current official documentation and platform
support before pinning.

### 4.2 Rust core

Rust is mandatory and must provide real product value. Implement
suitable responsibilities such as:

-   Qur'anic text integrity and content validation.
-   Search normalization and indexing helpers, without changing
    canonical stored text.
-   Memorization/revision scheduling calculations.
-   Audio file integrity checks and metadata validation.
-   Recitation-session data processing and alignment utilities where
    appropriate.
-   Deterministic domain rules that benefit from a strongly typed,
    testable core.

Do not move trivial UI state into Rust merely to claim Rust usage. Keep
Flutter responsible for presentation and platform UI.

### 4.3 Suggested logical layers

-   `presentation`: screens, widgets, themes, localization,
    accessibility.
-   `application`: controllers, providers, use cases, orchestration.
-   `domain`: entities, value objects, repository contracts, business
    rules.
-   `data`: Drift database, local files, content repositories,
    importers.
-   `audio`: playback, downloads, queue, background controls.
-   `recitation`: recording sessions, model adapter, alignment,
    feedback.
-   `rust`: Rust crates and Flutter bridge.
-   `platform`: Android/iOS-specific configuration and permissions.

### 4.4 Suggested repository structure

Adapt this to the actual project, but preserve clear modular boundaries:

``` text
quran_companion/
  README.md
  MASTER_SPECIFICATION.md
  AGENTS.md
  PROJECT_STATUS.md
  TASKS.md
  CHANGELOG.md
  LICENSES.md
  docs/
    architecture/
    decisions/
    testing/
    release/
    content-provenance/
  assets/
    fonts/
    icons/
    images/
    seed/
  lib/
    app/
    core/
      database/
      errors/
      localization/
      navigation/
      theme/
      utils/
    features/
      quran/
      mushaf/
      search/
      bookmarks/
      audio/
      recitation/
      memorization/
      adhkar/
      settings/
    services/
      downloads/
      permissions/
      notifications/
      storage/
    rust_bridge/
  rust/
    Cargo.toml
    crates/
  test/
    unit/
    widget/
    integration/
  android/
  ios/
```

------------------------------------------------------------------------

## 5. Qur'anic Content and Mushaf Integrity

This is the highest-trust part of the application. Treat content
provenance and exactness as release-blocking requirements.

### 5.1 Text and edition

-   Use the Madinah Mushaf edition fixed in §26 (D-01 to D-03).
-   Start with Hafs \`an Asim only unless the product owner approves
    another riwayah.
-   Identify the exact source, edition, script type, Unicode
    conventions, and version.
-   Verify all Surah and Ayah counts against a trusted source.
-   Common reference counts such as 114 Surahs and 6,236 Ayahs must be
    validated against the exact selected dataset and counting convention
    before being used as hard-coded acceptance criteria.
-   Do not assume every dataset uses identical basmala, verse numbering,
    pause marks, or orthographic conventions.

### 5.2 Approved source investigation

Investigate and compare authoritative sources, including:

-   King Fahd Glorious Qur'an Printing Complex (official site and
    downloadable content).
-   Tanzil Project text and its published license.
-   Any official Madinah Mushaf page-layout or glyph/font assets
    available for lawful use.

Official source links to verify during implementation:

-   King Fahd Complex: https://qurancomplex.gov.sa/
-   Tanzil: https://tanzil.net/
-   Tanzil text license: https://tanzil.ca/docs/text_license

Do not assume that a source's text license also covers its fonts, page
images, audio, or other assets. Audit each asset independently.

### 5.3 Content integrity requirements

-   Store the canonical text exactly as obtained from the approved
    source.
-   Preserve diacritics, signs, and relevant Unicode characters.
-   Do not run generic Arabic normalization on canonical display text.
-   Search normalization must operate on a separate derived
    representation and must never overwrite canonical text.
-   Include source attribution and required copyright/license notices.
-   Preserve a content version and cryptographic hash for each packaged
    dataset.
-   Provide automated checks for missing, duplicated, reordered, or
    altered Ayahs.
-   Compare imported text with the source data using a reproducible
    validation script.
-   Any content mismatch blocks release until investigated.

### 5.4 Madinah Mushaf rendering

The reader should support:

-   Page-by-page Madinah Mushaf presentation.
-   Surah and Juz navigation.
-   Page number display.
-   Ayah selection and contextual actions.
-   Bookmarks and reading progress.
-   Optional text-based reading mode if page assets are unavailable or
    not licensed.
-   Portrait and landscape layouts where practical.
-   Pinch zoom or accessible text scaling without breaking navigation.
-   Dark mode that preserves legibility and does not distort Qur'anic
    glyphs.

Do not claim pixel-perfect Madinah page rendering unless the exact page
assets, fonts, shaping, and layout have been verified.

### 5.5 Typography and shaping

-   Test Arabic shaping on real Android and iOS devices.
-   Verify ligatures, diacritics, pause marks, line wrapping, baseline,
    and font fallback.
-   Use fonts only with verified redistribution rights.
-   Avoid truncating or clipping tall diacritics.
-   Test small and large text sizes.
-   Test RTL mixed with numerals, Latin text, and punctuation.

------------------------------------------------------------------------

## 6. Qur'an Reader Features

Required functionality:

-   Open to the last reading position.
-   Browse all Surahs.
-   Navigate by Surah, Juz, Hizb, page, and Ayah where the selected
    dataset supports it.
-   Jump to a specific Ayah.
-   Bookmark and remove bookmarks.
-   Add optional personal notes without modifying Qur'anic content.
-   Track reading progress locally.
-   Search Arabic text.
-   Offer search options such as exact phrase and carefully documented
    normalized search.
-   Highlight the currently selected or playing Ayah.
-   Share a reference to a Surah/Ayah as text only when the content and
    sharing behavior are safe and correctly attributed.
-   Provide accessible controls and clear empty/error states.

Acceptance tests must verify that navigation resolves to the correct
Ayah and page using the selected source's mapping.

------------------------------------------------------------------------

## 7. Audio Library and Player

### 7.1 Audio requirements

-   Users can browse available reciters and Surahs.
-   Users can download selected audio tracks for offline use.
-   Playback works without internet after the file is downloaded.
-   Show download progress, file size where known, completion, failure,
    retry, and delete actions.
-   Validate downloaded files before marking them ready.
-   Prevent duplicate downloads and handle interrupted downloads safely.
-   Keep downloads in app-managed storage.
-   Allow the user to manage storage and remove downloaded recitations.

### 7.2 Player requirements

-   Play, pause, seek, and resume.
-   Previous/next track.
-   Background playback and lock-screen/media controls where supported.
-   Audio focus and interruption handling.
-   Repeat Ayah, range, Surah, or track when supported by the source's
    timing metadata.
-   Configurable repeat count and optional pause between repetitions.
-   Playback speed only if the audio engine supports it without
    unacceptable artifacts.
-   Highlight the current Ayah only when reliable timing metadata is
    available.
-   Handle missing, corrupt, or unsupported files gracefully.

### 7.3 Audio licensing

For every reciter and audio collection:

-   Identify the original publisher/source.
-   Verify download, redistribution, and offline storage permissions.
-   Record attribution requirements.
-   Record any restrictions on commercial use, modification, or
    redistribution.
-   Do not bundle audio merely because it is publicly playable online.
-   Provide a content/license inventory in `LICENSES.md`.

------------------------------------------------------------------------

## 8. Advanced Recitation Practice

This is an assistive learning feature. It must be designed
conservatively and validated with qualified human reviewers.

### 8.1 User flow

1.  User chooses a Surah, Ayah range, or memorization target.
2.  App displays the target text.
3.  User starts a local recording session.
4.  App captures audio only after permission and explicit user action.
5.  Audio is processed locally.
6.  The engine produces recognized text/alignment and confidence
    information.
7.  The app compares the attempt with the target.
8.  The app displays confirmed differences separately from uncertain
    observations.
9.  User can replay their attempt and retry.
10. Session summary is stored locally, with audio deletion governed by a
    clear user setting.

### 8.2 Candidate recognition technology

Investigate Tilawa V5 as a leading candidate for local recitation
verification:

-   Project: https://github.com/yazinsai/tilawa
-   V5 overview: https://tilawa.dev/blog/tilawa-v5
-   Model card:
    https://github.com/yazinsai/tilawa/blob/main/docs/model-card.md
-   Flutter package documentation:
    https://pub.dev/documentation/tilawa_sdk/latest/

Important: the candidate SDK and native integrations have been described
as experimental. Before adoption, verify the current package version,
Android/iOS support, minimum OS versions, model download/packaging
behavior, inference runtime, offline operation, and license notices
directly from the current repository and package documentation.

Do not assume the SDK is production-ready merely because a demo works.

### 8.3 Model validation gate

Before integrating the candidate as a user-facing verifier:

-   Build a reproducible test corpus with permission to use the
    recordings.
-   Include different voices, ages, accents, microphones, background
    noise levels, and recitation speeds.
-   Include correct recitations and deliberately introduced mistakes.
-   Include short vowels, long vowels, shaddah, sukun, letter
    substitutions, omissions, additions, repetitions, and skipped
    passages.
-   Evaluate false positives and false negatives separately.
-   Measure performance on representative Android and iOS devices.
-   Measure memory, model size, cold-start time, inference latency, and
    battery impact.
-   Have qualified Qur'an teachers review the error taxonomy and sample
    outputs.
-   Document the test set, limitations, and known failure modes.
-   Do not claim accuracy based on a tiny demonstration sample.

Treat published accuracy figures as the project's own claims until they
are reproduced on an independent corpus. Current findings, the pass
thresholds and the fallback plan are in §30.

### 8.4 Feedback taxonomy

The engine may produce structured observations such as:

-   `correct`
-   `possible_substitution`
-   `possible_omission`
-   `possible_addition`
-   `possible_repetition`
-   `possible_skipped_passage`
-   `possible_pronunciation_issue`
-   `uncertain`
-   `not_assessed`

These are internal event categories. User-facing wording must be
understandable and cautious.

Rules:

-   A low-confidence result must be `uncertain` or `not_assessed`.
-   Never present a model guess as a definite religious or scholarly
    judgment.
-   Show the expected word/segment and the detected segment only when
    alignment is reliable.
-   Let users replay the relevant segment.
-   Provide a way to dismiss or correct a mistaken flag.
-   Keep model version and confidence metadata for local diagnostics.
-   Do not silently change the target text based on model output.

### 8.5 Privacy

-   Microphone permission is requested only when the user starts a
    recitation feature.
-   Explain why microphone access is needed.
-   Default to processing on-device.
-   Do not upload recordings, transcripts, or personal recitation
    history.
-   Do not include recordings in crash reports or analytics.
-   Give the user clear controls to delete a session and its audio.
-   If temporary files are necessary, delete them safely after
    processing or according to the selected retention setting.

------------------------------------------------------------------------

## 9. Tajweed Support

Do not market the first release as a complete automated Tajweed teacher.

-   Identify exactly which Tajweed-related phenomena the selected model
    can assess.
-   Separate pronunciation feedback from Tajweed-rule feedback.
-   Do not infer a rule violation from a low-confidence phoneme or
    alignment result.
-   Have qualified Qur'an teachers review every supported category and
    its user-facing explanation.
-   If reliable automated detection is unavailable, provide learning
    references and manual practice tools rather than false precision.
-   Clearly state that AI feedback is a practice aid and does not
    replace learning from a qualified teacher.

Any future Tajweed module must have a documented rule coverage matrix,
validated test data, and human review.

------------------------------------------------------------------------

## 10. Memorization and Revision

Required features:

-   Create a memorization target by Surah, Ayah range, or page.
-   Mark content as new, in progress, memorized, or needing revision.
-   Track memorization attempts and dates.
-   Build daily revision lists.
-   Allow the user to configure review frequency.
-   Support repeat playback for a selected range.
-   Track streaks only as a local optional aid; do not shame users for
    missed days.
-   Provide a simple progress overview.
-   Allow manual review completion even when AI recitation is not used.
-   Keep all progress local.

Scheduling logic should be deterministic, documented, and tested in Rust
where appropriate. Do not claim a scientifically validated
spaced-repetition algorithm unless the chosen algorithm has evidence and
its assumptions are explained.

------------------------------------------------------------------------

## 11. Adhkar and Daily Tools

Provide an offline collection of adhkar with verified content
provenance.

Potential features:

-   Morning and evening adhkar.
-   After-prayer adhkar.
-   General daily adhkar.
-   Tasbih counter.
-   Favorites.
-   User-configurable reminders.
-   Completion tracking stored locally.

Content requirements:

-   Verify Arabic text and source references.
-   Preserve wording exactly as approved.
-   Distinguish Qur'anic verses, prophetic supplications, and general
    invocations.
-   Do not fabricate hadith references or authenticity grades.
-   Include reliable source references for each item where available.
-   Audit rights for any translations or commentary.

Optional Qibla or prayer-time features should not block the core app. If
implemented, they must be separately validated for location permissions,
calculation method, time zone, daylight-saving behavior, and offline
operation. Do not request location unless the user enables a feature
that needs it.

------------------------------------------------------------------------

## 12. Local Database Design

Use SQLite with Drift unless a verified technical blocker requires a
change.

Suggested entities/tables:

### `surahs`

-   `id`
-   `name_ar`
-   `name_transliteration`
-   `revelation_type`
-   `ayah_count`
-   `source_version`

### `ayahs`

-   `id`
-   `surah_id`
-   `ayah_number`
-   `canonical_text`
-   `search_text` (derived only)
-   `juz_number`
-   `hizb_number`
-   `page_number`
-   `content_hash`

### `mushaf_pages`

-   `page_number`
-   `first_ayah_id`
-   `last_ayah_id`
-   `layout_asset_reference` (nullable)
-   `edition_id`

### `bookmarks`

-   `id`
-   `ayah_id`
-   `created_at`
-   `label` (nullable)
-   `note` (nullable)

### `reading_progress`

-   `id`
-   `last_ayah_id`
-   `last_page_number`
-   `updated_at`

### `reciters`

-   `id`
-   `name`
-   `source`
-   `license_reference`
-   `metadata`

### `audio_tracks`

-   `id`
-   `reciter_id`
-   `surah_id`
-   `remote_reference`
-   `local_path`
-   `download_status`
-   `file_size`
-   `checksum`
-   `duration`
-   `timing_metadata_reference`

### `memorization_progress`

-   `id`
-   `start_ayah_id`
-   `end_ayah_id`
-   `status`
-   `last_reviewed_at`
-   `next_review_at`
-   `review_count`
-   `notes`

### `recitation_sessions`

-   `id`
-   `target_start_ayah_id`
-   `target_end_ayah_id`
-   `started_at`
-   `completed_at`
-   `model_version`
-   `summary`
-   `audio_local_path` (nullable and retention-controlled)

### `recitation_events`

-   `id`
-   `session_id`
-   `event_type`
-   `expected_text`
-   `recognized_text`
-   `confidence`
-   `start_offset_ms`
-   `end_offset_ms`
-   `review_status`

### `adhkar`

-   `id`
-   `category`
-   `arabic_text`
-   `translation` (nullable)
-   `source_reference`
-   `content_version`

### `adhkar_history`

-   `id`
-   `dhikr_id`
-   `completed_at`
-   `count`

### `settings`

-   `key`
-   `value`
-   `updated_at`

### `model_assets`

-   `id`
-   `model_name`
-   `model_version`
-   `local_path`
-   `checksum`
-   `license_reference`
-   `installed_at`

Database rules:

-   Use migrations.
-   Use foreign keys and appropriate indexes.
-   Define deletion behavior explicitly.
-   Avoid storing derived data as canonical content.
-   Test database upgrades from every supported prior schema.
-   Provide safe export/import only if it can be implemented without
    leaking private data.

------------------------------------------------------------------------

## 13. UI/UX and Visual Design

### 13.1 Design direction

Create a premium, calm, respectful Islamic reading experience. Avoid
generic AI-generated dashboard styling.

Suggested visual direction:

-   Forest green as a restrained primary color.
-   Warm ivory or paper-like surfaces.
-   Muted gold as a limited accent.
-   Strong Arabic typography.
-   Generous spacing and clear hierarchy.
-   Minimal decoration around Qur'anic text.
-   Consistent iconography.
-   Subtle motion only where it improves comprehension.
-   No excessive gradients, glowing cards, or ornamental clutter.

The visual direction is a starting point; validate contrast and
accessibility.

### 13.2 Arabic-first behavior

-   Arabic is the default language.
-   RTL must be correct throughout navigation, forms, dialogs, menus,
    and player controls.
-   English localization may be included.
-   Never mirror icons whose meaning should not be mirrored.
-   Test mixed Arabic/English content and numerals.
-   Use appropriate pluralization and localized date/number formatting.

### 13.3 Required screens

1.  Onboarding and privacy explanation.
2.  Home / daily overview.
3.  Qur'an Surah list.
4.  Madinah Mushaf reader.
5.  Ayah actions and bookmark panel.
6.  Search.
7.  Audio library and reciter selection.
8.  Audio player / mini-player.
9.  Download manager.
10. Recitation practice setup.
11. Live or post-recording recitation feedback.
12. Recitation session summary.
13. Memorization plan.
14. Revision queue.
15. Progress overview.
16. Adhkar categories.
17. Dhikr detail and counter.
18. Settings.
19. Storage and downloaded content management.
20. About, content sources, licenses, and privacy.

Every screen must have loading, empty, error, and offline states where
relevant.

------------------------------------------------------------------------

## 14. Offline-First and Network Policy

Core app functions must work in airplane mode after installation.

### 14.1 Must work offline

-   Qur'an text.
-   Mushaf navigation and rendering.
-   Search.
-   Bookmarks and reading progress.
-   Memorization and revision tracking.
-   Adhkar.
-   Local audio playback.
-   Recitation analysis, once the required model/runtime assets are
    installed.
-   Settings and local data management.

### 14.2 Optional internet functions

-   Downloading recitation audio.
-   Downloading explicitly requested model or content updates.
-   Checking for application updates through the platform's normal store
    mechanism.
-   Displaying an optional source/license page if a network connection
    is available; the core source information should also be packaged
    locally.

### 14.3 First-run strategy

Decide and document what is bundled in the app versus downloaded after
installation.

At minimum, the app must not require network access to open and read the
Qur'an. If the recitation model is too large to bundle, explain that
recitation practice becomes available after a one-time model download.
Do not describe that feature as fully available offline before its model
is installed.

Test first launch in airplane mode and subsequent launches after a
successful installation.

------------------------------------------------------------------------

## 15. Privacy and Security

-   No mandatory account.
-   No analytics or advertising SDKs.
-   No telemetry by default.
-   No audio upload.
-   No remote speech recognition.
-   No unnecessary permissions.
-   No secrets or API keys embedded in the app.
-   Store private data in app-private storage.
-   Use platform-secure storage if secrets ever become necessary.
-   Explain data retention and deletion clearly.
-   Avoid logging Qur'anic practice recordings, transcripts, or personal
    notes.
-   Provide a clear local-data deletion workflow.
-   Document all network destinations and why each is needed.
-   Add a network audit test or documented manual procedure.

------------------------------------------------------------------------

## 16. Licensing and Attribution Audit

Create and maintain `LICENSES.md`.

Audit every dependency and asset, including:

-   Flutter packages.
-   Rust crates.
-   Native libraries.
-   ONNX Runtime binaries.
-   Model code and model weights.
-   Qur'anic text.
-   Mushaf page images.
-   Fonts.
-   Icons and illustrations.
-   Audio recitations.
-   Adhkar and translations.
-   Any third-party datasets used for testing.

For each item record:

-   Name and version.
-   Source URL.
-   License identifier and license text/reference.
-   Copyright holder.
-   Required attribution.
-   Redistribution permission.
-   Commercial-use restrictions.
-   Modification restrictions.
-   Whether the asset is bundled or downloaded.
-   Review date.

### 16.1 Important license cautions

-   Tanzil's text license requires preserving the text and complying
    with its attribution and distribution conditions. Verify the current
    terms before release: https://tanzil.ca/docs/text_license
-   Do not assume a text license covers a font, Mushaf image, audio
    recording, or translation.
-   Tilawa's repository/model components have distinct license and
    notice requirements. Verify the exact version and its `NOTICE` files
    before bundling.
-   Third-party datasets may retain their own terms even when the model
    code or weights use a permissive license.
-   If a license is unclear, do not bundle the asset until resolved.

Personal/non-commercial intent does not automatically grant
redistribution rights.

------------------------------------------------------------------------

## 17. Performance and Reliability

Starting targets are in §29. Change them only with profiling evidence,
and record why. At minimum:

-   App launches without network access.
-   Reader opens the last position reliably.
-   Page and Ayah navigation feels responsive.
-   Search does not freeze the UI.
-   Audio playback remains stable during navigation and screen lock.
-   Downloads recover from interruptions.
-   Database migrations preserve user data.
-   Recitation inference does not crash on low-memory devices.
-   Model loading and inference progress are visible.
-   Battery and thermal impact are measured.
-   Large text and accessibility settings do not break layouts.

Do not optimize based on guesses. Profile real builds.

------------------------------------------------------------------------

## 18. Testing Strategy

Every requirement in §28 must be traceable to a test or a documented
manual procedure (see §35).

### 18.1 Unit tests

-   Qur'an content import and integrity.
-   Surah/Ayah/page mapping.
-   Search normalization.
-   Bookmark and progress rules.
-   Memorization scheduling.
-   Download state machine.
-   Audio metadata validation.
-   Recitation event classification.
-   Rust core logic.
-   Database migrations.

### 18.2 Widget tests

-   RTL layout.
-   Reader controls.
-   Navigation.
-   Search results.
-   Bookmark flows.
-   Audio controls.
-   Download states.
-   Recitation feedback states.
-   Accessibility labels and semantics.

### 18.3 Integration tests

-   First launch offline.
-   Open and navigate the Mushaf.
-   Search and bookmark.
-   Close/reopen and preserve progress.
-   Download audio while online, then play offline.
-   Background playback and interruptions.
-   Record and process a local recitation.
-   Delete a recitation session and its audio.
-   Upgrade database schema without losing user data.

### 18.4 Platform tests

Test on actual Android and iOS devices where possible, including:

-   Microphone permission denied and granted.
-   Audio interruptions.
-   Background/foreground transitions.
-   Low storage.
-   Network loss during downloads.
-   App termination during a download.
-   Device restart.
-   Different screen sizes and text scaling.

### 18.5 Release gates

A release candidate must not ship if:

-   Qur'anic content integrity checks fail.
-   Any required license is unresolved.
-   Core reading requires internet.
-   User recordings are transmitted unexpectedly.
-   Critical navigation or data-loss bugs remain.
-   The app claims AI capabilities not supported by validation.
-   Android or iOS release builds fail.

------------------------------------------------------------------------

## 19. Build and Development Workflow

First inspect the installed toolchain and document exact versions.

Typical checks (adapt to the selected stable toolchain):

``` bash
flutter --version
flutter doctor -v
dart --version
rustc --version
cargo --version
```

Then establish reproducible project commands and document them in
`README.md`, for example:

``` bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
cargo fmt --all -- --check
cargo clippy --workspace --all-targets --all-features -- -D warnings
cargo test --workspace
```

Add platform-specific build commands after confirming the installed SDKs
and signing setup. Do not claim iOS builds can be produced on a
non-macOS environment unless the actual build system supports it.

Use CI to run formatting, static analysis, Rust tests, Flutter tests,
and supported platform builds.

------------------------------------------------------------------------

## 20. Implementation Phases

Run Phases 0 to 3 in order. A phase is *code complete* when all its AUTO
checks pass; DEVICE and HUMAN checks may remain open (see §27). Phases 5
and 6 may proceed while Phase 4 waits for human validation.

### Phase 0 --- Feasibility, source, and license verification

Deliverables:

-   Repository/toolchain audit.
-   Flutter/Dart/Rust compatibility matrix.
-   Android/iOS minimum OS decision.
-   Qur'an text source decision.
-   Madinah Mushaf rendering strategy.
-   Audio source/license investigation.
-   Tilawa V5 feasibility report.
-   Model/runtime size and offline packaging decision.
-   Dependency and asset license inventory.
-   Architecture decision records.
-   Risk register.

Acceptance:

-   Every critical dependency has verified platform compatibility.
-   Every bundled content source has a clear license path.
-   The team knows whether recitation inference can run locally on both
    platforms.
-   No unsupported SDK/API assumptions remain.

### Phase 1 --- Foundation

Deliverables:

-   Flutter project.
-   Rust workspace and bridge.
-   Architecture layers.
-   Theme, localization, RTL.
-   Navigation.
-   Drift database and migrations.
-   CI and baseline tests.
-   Privacy and permissions foundation.

Acceptance:

-   Android and iOS app shells build (iOS may use a macOS CI runner).
-   Rust is invoked through the bridge in a tested feature.
-   Database persists across restarts.
-   RTL and localization smoke tests pass.

### Phase 2 --- Qur'an content and reader

Deliverables:

-   Verified content import.
-   Content integrity script and hashes.
-   Surah list.
-   Reader and navigation.
-   Search.
-   Bookmarks.
-   Reading progress.
-   Offline-first behavior.
-   Wird counting, streak math and ayah of the day (§37; `WI-01`,
    `WI-02`, `WI-05`).

Acceptance:

-   Content validation passes.
-   Reader opens without internet.
-   Navigation and search return correct references.
-   Progress and bookmarks persist.

### Phase 3 --- Audio

Deliverables:

-   Reciter catalog.
-   Download manager.
-   Local file validation.
-   Audio player.
-   Background playback.
-   Repeat controls.
-   Optional Ayah timing/highlighting where metadata supports it.

Acceptance:

-   Downloaded audio plays in airplane mode.
-   Interrupted downloads recover safely.
-   Background controls work on supported devices.
-   License attribution is visible and documented.

### Phase 4 --- Advanced recitation engine

Deliverables:

-   Model adapter abstraction.
-   Candidate engine integration.
-   Local model management.
-   Recording UX and permissions.
-   Alignment and feedback model.
-   Confidence-aware result presentation.
-   Local session history.
-   Model performance and accuracy report.

Acceptance:

-   Inference works offline after model installation.
-   No recording is uploaded.
-   Uncertain results are never displayed as confirmed errors.
-   Validation report documents false positives, false negatives, device
    performance, and limitations.
-   Human reviewers assess supported feedback categories.

### Phase 5 --- Memorization and revision

Deliverables:

-   Memorization targets.
-   Revision queue.
-   Khatma plan math and achievements (§37; `WI-03`, `WI-04`).
-   Scheduling logic.
-   Progress screen.
-   Repeat practice integration.

Acceptance:

-   User can manage memorization without using AI.
-   Scheduling is deterministic and unit-tested.
-   All progress remains available offline.

### Phase 6 --- Adhkar and polish

Deliverables:

-   Verified adhkar content.
-   Categories and favorites.
-   Counter and optional reminders.
-   Accessibility and localization polish.
-   Storage management.
-   About, source, and license screens.

Acceptance:

-   Content references are verified.
-   Reminders are opt-in.
-   No unnecessary permissions are requested.
-   UI works in Arabic RTL and English.

### Phase 7 --- Hardening and release

Deliverables:

-   Full regression suite.
-   Security/privacy review.
-   Network audit.
-   Performance profiling.
-   License audit.
-   Android release build.
-   iOS release build.
-   Store assets and privacy disclosures.
-   Release notes and support documentation.

Acceptance:

-   All release gates pass.
-   No unresolved critical defects.
-   All claims match tested functionality.
-   Reproducible build and release instructions are documented.

------------------------------------------------------------------------

## 21. Required Project Documentation

Maintain these files throughout implementation:

### `README.md`

-   Product overview.
-   Features and limitations.
-   Requirements.
-   Setup.
-   Run and test commands.
-   Platform build instructions.
-   Troubleshooting.

### `AGENTS.md`

-   Architecture rules.
-   Coding conventions.
-   Required checks before commits.
-   Dependency and license rules.
-   Privacy and Qur'an integrity rules.
-   Instructions for future AI coding agents.

### `PROJECT_STATUS.md`

-   Current phase.
-   Completed work.
-   Active work.
-   Blockers.
-   Last verified build/test results.
-   Next concrete steps.

### `TASKS.md`

-   Phase-based tasks.
-   Stable task IDs.
-   Acceptance criteria.
-   Status and dependencies.
-   Test evidence.

### `LICENSES.md`

-   Full dependency and asset inventory.
-   License and attribution details.
-   Review status.

### `docs/decisions/`

-   Architecture decision records.
-   Content source decisions.
-   Model selection decisions.
-   Offline packaging decisions.
-   Platform compatibility decisions.

------------------------------------------------------------------------

## 22. Git and Change Management

-   Initialize Git immediately.
-   Commit the initial specification before implementation.
-   Use small, descriptive commits.
-   Never commit signing keys, secrets, private recordings, or generated
    personal data.
-   Keep dependency lockfiles under version control.
-   Do not perform broad dependency upgrades without compatibility
    tests.
-   Document breaking changes and migrations.
-   Keep generated model/content assets out of Git when their size or
    license makes that inappropriate; document reproducible acquisition
    and checksum verification.

------------------------------------------------------------------------

## 23. Final Definition of Done

There are two milestones, and the agent must say which one has been
reached:

-   **Agent-complete:** every AUTO item in §28 is PASS, and every DEVICE
    or HUMAN item is listed with exact instructions for the owner.
-   **Release-ready:** every item in §28 is PASS and all of the following
    are true:

-   [ ] Android app builds and runs.
-   [ ] iOS app builds and runs.
-   [ ] Arabic-first RTL interface is polished.
-   [ ] Madinah Mushaf content source and edition are documented.
-   [ ] Qur'anic text integrity validation passes.
-   [ ] Reader and navigation work offline.
-   [ ] Search, bookmarks, and reading progress work offline.
-   [ ] Audio can be downloaded and played offline.
-   [ ] Background playback works on supported devices.
-   [ ] Advanced recitation processing runs locally after required
    assets are installed (or the owner-approved fallback in §30).
-   [ ] Recitation feedback is confidence-aware and validated.
-   [ ] Unsupported Tajweed claims are excluded.
-   [ ] Memorization and revision work offline.
-   [ ] Adhkar content is verified and works offline.
-   [ ] Rust is used meaningfully and tested.
-   [ ] Privacy and network audits pass.
-   [ ] All dependency, model, text, font, and audio licenses are
    documented.
-   [ ] Automated tests pass.
-   [ ] Release builds and instructions are reproducible.
-   [ ] Documentation reflects the actual implemented behavior.

------------------------------------------------------------------------

## 24. First Instruction to the AI Coding Tool (v4.1)

Place this file in the repository root as `MASTER_SPECIFICATION.md`, then
paste:

> Read `MASTER_SPECIFICATION.md` completely before changing any code.
> Deliver the working Android and iOS application, not a prototype.
> Sections 26--36 override earlier sections; Sections 37--48 override
> Sections 1--36 where they differ.
>
> Start with Phase 0: inspect the toolchain (§42), re-verify every item
> marked "verify", and run the recitation spike in §30 if a physical
> device is available (otherwise mark DEVICE checks `PENDING_HUMAN`).
> Create `AGENTS.md`, `PROJECT_STATUS.md`, `TASKS.md`, `LICENSES.md`,
> `HUMAN_TASKS.md` and the decision records, and continue through the
> phases.
>
> Use defaults D-01--D-25 without asking. Stop and ask only if you need
> money, an account, a signing key, a permission from a rights holder,
> publication, a design approval (§40.1), a phase-gate approval (§41),
> a GitHub push approval (§41), or a change to a locked decision
> (§1.1). While waiting, continue with all work that does not depend on
> the answer.
>
> Commit **locally** in small descriptive commits. **Never push to
> GitHub or merge to `main` without the owner's explicit approval.**
> After each task run `tool/verify.sh --up-to-phase <current phase>`
> when the host toolchain supports it (otherwise record the exact
> verification status and note that CI/owner Windows will run it),
> commit locally, and update `PROJECT_STATUS.md` and `TASKS.md`. Never
> report PASS without evidence. Never type Qur'an, hadith, adhkar or
> ayah-of-the-day text from memory.
>
> At the start of every new session, read §26--§28, §37--§48,
> `PROJECT_STATUS.md` and `TASKS.md`, run
> `tool/verify.sh --up-to-phase <current phase>` when supported, and
> resume from the first failing or unfinished item.

------------------------------------------------------------------------

## 25. Source Links to Verify During Work

These are starting points, not a substitute for checking the current
version and license at implementation time:

-   King Fahd Glorious Qur'an Printing Complex:
    https://qurancomplex.gov.sa/
-   Tanzil: https://tanzil.net/
-   Tanzil text license: https://tanzil.ca/docs/text_license
-   Tilawa repository: https://github.com/yazinsai/tilawa
-   Tilawa V5 overview: https://tilawa.dev/blog/tilawa-v5
-   Tilawa model card:
    https://github.com/yazinsai/tilawa/blob/main/docs/model-card.md
-   Tilawa Flutter SDK docs:
    https://pub.dev/documentation/tilawa_sdk/latest/
-   Flutter documentation: https://docs.flutter.dev/
-   Rust documentation: https://www.rust-lang.org/learn
-   Flutter Rust Bridge: https://cjycode.com/flutter_rust_bridge/

**Important:** Re-check all URLs, versions, platform requirements, and
license terms immediately before implementation and release. Third-party
project documentation can change.

------------------------------------------------------------------------

## 26. Default Decisions (the owner may change them)

| ID | Topic | Default |
|----|-------|---------|
| D-01 | Edition | Hafs, 604-page Madinah Mushaf. Record the exact dataset version and print edition stated by the source. |
| D-02 | Text and font | King Fahd Complex developer data (https://qurancomplex.gov.sa/quran-dev/). Display `aya_text_unicode` with the Hafs font issued for the same dataset version; search `aya_text_emlaey`. Never pair text from one source with a font from another. Use Tanzil only as a cross-check, and as a candidate source for hizb boundaries if the dataset lacks them (verify). Ship the font unmodified and follow the licence embedded in it. |
| D-03 | Page rendering | v1: Unicode text paginated by the dataset's page numbers. Do not claim line-for-line identity with print. Later, optionally: per-page QCF fonts for the exact 15-line layout, if their licence allows. |
| D-04 | Audio | One MP3 per ayah. First reciters: Al-Husary and Al-Minshawi (Murattal). Candidate source: everyayah.com. No app-use licence was found: never bundle or re-host; written permission is required before any public release. Verify how each surah's basmala is handled. Keep the catalog data-driven so the source can be replaced. |
| D-05 | Adhkar | Candidate: Hisn al-Muslim, pending rights and review. Until approved, ship only Qur'anic adhkar, referenced from the `ayahs` table. |
| D-06 | Minimum OS | Android API 24, iOS 15.0. Raise only if the recitation runtime requires it (verify). |
| D-07 | Model | Downloaded once on request, pinned version and SHA-256, no automatic updates. |
| D-08 | Languages | Arabic by default, English interface. No Qur'an translation in v1. |
| D-09 | Deferred | App-managed export/import, Qibla and prayer times are not in v1. OS backup follows §26.2. |
| D-10 | Recording retention | Unless "Keep session recordings" is on, keep a recording only until the user leaves the session summary or retries, so it can be replayed. Delete leftovers at the next app start. |
| D-11 | Search matching | Whole normalized words, allowing attached particles (§31). |
| D-12 | Adhkar counter | Partial counts are stored in `adhkar_counters` per item and local date. A Reset button is on screen 17; the count resets when the date changes. Completed runs go to `adhkar_history`. |
| D-13 | Pronunciation/Tajweed flag | Off by default. Recitation screens state, in the interface language, that feedback is a practice aid and does not replace a qualified teacher. |
| D-14 | Analysis mode | Analysis after recording is the v1 baseline. Live highlighting is enabled only if the Phase 0 device spike shows it meets §29. |
| D-15 | Reminders | `type`: `adhkar_morning`, `adhkar_evening`, `adhkar_after_prayer`, `revision_daily`. Several rows per type are allowed (one per chosen time). `days_mask`: bit 0 (1) = Monday to bit 6 (64) = Sunday. |
| D-16 | Qur'anic adhkar seed | A versioned JSON file of `surah_id`, `start_ayah`, `end_ayah`, `repeat_count`, `category`, `source_reference`. Entries come from a source the owner supplies or approves; never fill counts or references from memory. |
| D-17 | Reader scaling and direction | At large text scales the page scrolls vertically. In both interface languages page 1 is rightmost and the next page is to the left: the user drags **from left to right** to advance. |

### 26.1 Basmala

-   In the 6,236-ayah Hafs count the basmala is ayah 1:1. Surah 9 has
    none. The other 112 surahs show it as an unnumbered header.
-   In Phase 0, find how the dataset provides these headers. Surahs 95
    and 97 write it with a shadda on the ba, so copying 1:1 to every
    surah is not enough. Check the Complex's other files for the same
    version; never add marks by hand. If no source compatible with the
    font has them, report `BLOCKED`.
-   The 1:1 field may include the ayah-number mark. A header must not show
    it; any removal happens in a tested display function, and the stored
    ayah stays unchanged.
-   Audio: when starting a surah other than 1 or 9, the basmala is heard
    exactly once. Check per reciter whether the first ayah file already
    contains it.

### 26.2 Backup and restore

-   OS backup and device transfer **include** study data: bookmarks,
    notes, reading and memorization progress, adhkar history, settings.
-   They **exclude** recordings, recitation sessions and events, downloaded
    audio and models. Keep sessions and events in a separate
    `recitation.db` inside an excluded directory.
-   Android: exclusion rules for Android 11 and lower, and
    `dataExtractionRules` covering both `cloud-backup` and
    `device-transfer` for Android 12+. `allowBackup="false"` alone is not
    enough.
-   iOS: set `isExcludedFromBackup` on the excluded directories, so SQLite
    side files are covered too.
-   At startup, reset tracks and models whose files are missing to "not
    downloaded", and reschedule enabled reminders.

------------------------------------------------------------------------

## 27. Verification Gates and Honesty Rules

Each check has a gate: **AUTO** (the agent runs it locally or in CI),
**DEVICE** (physical phone) or **HUMAN** (owner, teacher, rights holder).

Allowed statuses: `PASS`, `FAIL`, `NOT_RUN`, `PENDING_HUMAN`, `BLOCKED`.

-   `PASS` requires the command or procedure, date, commit hash and log or
    screenshot path.
-   An emulator or the agent's own judgment never passes a DEVICE or HUMAN
    check.
-   `PENDING_HUMAN` blocks release, not other development.
-   `BLOCKED` requires evidence and the smallest proposed resolution.
-   A content integrity failure stops all content-dependent work.
-   Never weaken, skip or delete a test to make it pass, and never
    hard-code expected output into production code.
-   Never type Qur'an, hadith or dhikr text from model memory, including
    in tests and sample data. Copy it programmatically from verified
    source files.
-   Without a local Mac, compile iOS on a macOS CI runner with
    `flutter build ios --no-codesign`. Signing, iPhone tests and TestFlight
    stay `PENDING_HUMAN`.

------------------------------------------------------------------------

## 28. Acceptance Criteria

`Phase` is the phase by which the check must pass (see §20 and §35).

### Content and reader

| ID | Phase | Gate | Passes when |
|----|-------|------|-------------|
| CT-01 | 2 | AUTO | 114 surahs, 6,236 ayahs, 30 juz, 60 hizb, 604 pages. |
| CT-02 | 2 | AUTO | Stored ayahs are byte-identical to the source; dataset version and SHA-256 are recorded in `docs/content-provenance/` and match. If the agent cannot download the source, `BLOCKED` until the owner puts the archive in `data/source/`. |
| CT-03 | 2 | AUTO | Pages: 1:1→1, 2:1→2, 2:255→42, 18:1→293, 36:1→440, 67:1→562, 78:1→582, 114:6→604. A mismatch is investigated, never patched by hand. |
| CT-04 | 2 | AUTO | Altering one character in a test copy makes the integrity check fail. |
| CT-05 | 2 | HUMAN | At least 20 sampled pages compared with a printed Madinah Mushaf. |
| CT-06 | 2 | AUTO | Basmala headers follow §26.1: none for surahs 1 and 9, no ayah number, and surahs 95 and 97 match the source form. |
| RD-01 | 2 | AUTO | Last page and ayah are restored after the process is killed. |
| RD-02 | 2 | AUTO | Every surah, juz, hizb and page jump lands correctly (test all). |
| RD-03 | 2 | AUTO | Screenshot tests of pages 1, 2, 42, 293, 604 (light/dark, scale 1.0 and 2.0) show no clipping. Run in one pinned environment with bundled fonts. |
| RD-04 | 2 | DEVICE | Diacritics and pause marks render correctly on Android and iPhone. |
| RD-05 | 2 | AUTO | In Arabic and English interfaces, a left-to-right drag goes from page 1 to page 2. |
| BM-01 | 2 | AUTO | Bookmarks and notes can be added, edited, removed, and survive restart. |
| SH-01 | 2 | AUTO | Sharing an ayah gives unmodified `canonical_text`, surah name, ayah number and attribution. |
| SH-02 | 2 | DEVICE | Shared text is readable in a common messaging app. If the dataset's encoding is not, ask the owner before sharing a labelled imlaei text instead. |

### Search

| ID | Phase | Gate | Passes when |
|----|-------|------|-------------|
| SR-01 | 2 | AUTO | «الصلاة» returns results including 2:3. |
| SR-02 | 2 | AUTO | «قل هو الله احد» (no hamza) returns 112:1. |
| SR-03 | 2 | AUTO | «ابراهيم» and «إبراهيم» give identical results, including 2:124. |
| SR-04 | 2 | AUTO | No match shows an empty state; canonical text is unchanged after searching. |
| SR-05 | 2 | AUTO | «الصلاة» also returns 2:45, where it has an attached «و». |
| SR-06 | 2 | AUTO | «له» does not match «لله» (1:2 is not returned). |
| SR-07 | 2 | AUTO | «الله» returns 1:2, where it is written «لله». |

### Audio

| ID | Phase | Gate | Passes when |
|----|-------|------|-------------|
| AU-01 | 3 | AUTO | Against a fake server: a cut at 50% resumes or restarts cleanly. A file is ready only if its size is above 0, matches `Content-Length` when given, and decodes with a valid duration. |
| AU-02 | 3 | AUTO | Deleting downloads removes files and updates the database. |
| AU-03 | 3 | DEVICE | Airplane-mode playback, lock-screen controls, call interruption and headphone removal work; the basmala is heard once at surah start for each reciter. |
| AU-04 | 3 | AUTO | Ayah repeat, range repeat and pauses play the exact expected sequence. |
| AU-05 | 3 | AUTO | Surah-start playlists follow the per-reciter basmala rule in §26.1. |
| AU-06 | 3 | AUTO | A missing audio file is reset to "not downloaded" at startup. |

### Recitation

| ID | Phase | Gate | Passes when |
|----|-------|------|-------------|
| RC-01 | 4 | AUTO | Self-check mode (hide text, record, replay, self-mark) works with no model installed. |
| RC-02 | 4 | AUTO | Event classification is correct on deterministic mock outputs; low confidence is `uncertain`, never a mistake. Real audio is tested under RC-04. |
| RC-03 | 4 | AUTO | A session makes no Dart-layer network requests. |
| RC-04 | 4 | DEVICE | §30 thresholds are met, or the owner has approved the self-check fallback. |
| RC-05 | 4 | HUMAN | A qualified teacher approves the categories and Arabic wording. |
| RC-06 | 4 | AUTO | A model with a wrong SHA-256 or an interrupted download is deleted and never registered. Removing a model returns to self-check mode. |
| RC-07 | 4 | AUTO | The pronunciation/Tajweed flag is off and the disclaimer is shown. |
| RC-08 | 4 | AUTO | With default retention, the recording plays on the summary screen and is deleted on leaving it, on retry, or at next start after a crash. |
| RC-09 | 4 | DEVICE | In airplane mode analysis works; a traffic capture with network on shows no requests from any layer, native included. |
| PR-02 | 4 | AUTO | Deleting a session removes its rows and audio file. |
| PR-05 | 4 | AUTO | Microphone permission is requested only when a session starts; denial shows a usable state without crashing. |

### Memorization and adhkar

| ID | Phase | Gate | Passes when |
|----|-------|------|-------------|
| MM-01 | 5 | AUTO | All scheduling cases in §32 pass. |
| MM-02 | 5 | AUTO | Targets by surah, range and page work; each attempt is kept in history. |
| MM-03 | 5 | AUTO | Manual review works without the recitation engine. |
| MM-04 | 5 | AUTO | A grade on the session summary of a memorization target adds a review and reschedules it. |
| AD-01 | 6 | AUTO | The counter stops at the repeat count, survives restart, resets manually and on a new date. |
| AD-02 | 6 | AUTO | Every item, including seed entries, has a source reference. |
| AD-03 | 6 | HUMAN | Adhkar list, wording, counts, references and rights are approved. |
| AD-04 | 6 | AUTO | Notification permission is requested only when a reminder is created. |

### Interface, privacy and build

| ID | Phase | Gate | Passes when |
|----|-------|------|-------------|
| PR-01 | 1 | AUTO | Permissions match `docs/security/permissions_allowlist.json`; no analytics or ad packages in lockfiles. |
| PR-03 | 1 | AUTO | Network destinations match `docs/security/network_allowlist.json`. |
| PR-04 | 1 | AUTO | Android backup rules and iOS flags match §26.2. |
| DB-01 | 1 | AUTO | Migrations from every earlier schema keep user data, in both databases. |
| LC-01 | 1 | AUTO | Every locked dependency and bundled asset appears in `LICENSES.md`. |
| BLD-01 | 1 | AUTO | Android release build succeeds from a clean clone with a debug/CI keystore. |
| BLD-02 | 1 | AUTO | iOS no-codesign build succeeds on macOS. |
| UI-01 | 6 | AUTO | Every screen in §33 has tests for its states in RTL and LTR. |
| UI-02 | 6 | AUTO | All controls have semantic labels and touch targets of at least 48 dp. |
| ST-01 | 6 | AUTO | Language, theme, text scale and retention settings survive restart. |
| PR-06 | 6 | AUTO | "Clear all local data" removes bookmarks, notes, progress, reviews, sessions, recordings, downloads, models, reminders and their notifications, adhkar history, favorites and counters, and resets settings. It also clears the v4/v4.1 user tables: `reading_days`, `reading_events`, `khatma_plans`, `khatma_read_pages`, `completed_pages`, `achievements` and `favorite_surahs`. Qur'an text and adhkar content stay. |
| PF-01 | 7 | DEVICE | All targets in §29 are measured and met. |
| PR-07 | 7 | DEVICE | After backup/restore or device transfer, study data returns and nothing excluded in §26.2 does. |
| BLD-03 | 7 | HUMAN | Production-signed builds install and run on real devices. |

------------------------------------------------------------------------

## 29. Performance Targets (starting values)

Reference devices: a mid-range Android phone with about 4 GB RAM, and an
iPhone 11 or newer. Measure in profile or release builds.

-   Cold start to last-read page: at most 2.5 s.
-   Page swiping: at least 95% of frames within 16 ms.
-   Search results: at most 300 ms.
-   Local audio start: at most 500 ms.
-   Live recitation highlight lag, if live mode is enabled: at most 1.5 s.
-   30-minute session of reading, playing and recording: no crashes.
-   Download size per device architecture, excluding audio and model: at most
    200 MB.

------------------------------------------------------------------------

## 30. Recitation Engine Plan

Order of work:

1.  Build self-check mode. The app must be usable without any AI model.
2.  Define the model adapter interface.
3.  In Phase 0, run a small spike on a real Android phone and iPhone:
    install the SDK, download the model, recite, go offline, recite again.
4.  Integrate fully only if the spike works; then apply the thresholds.

Findings on 23 December 2026 (verify all):

-   Tilawa (https://github.com/yazinsai/tilawa) READMEs describe on-device
    word following, memorization-mistake detection and a pronunciation
    mode, and list `flutter pub add tilawa_sdk`. One stored copy of the
    main README lists only web, Node and React Native. Confirm the Flutter
    package, its version and both platforms before relying on it.
-   Code is MIT. The Zipformer model and phoneme corpus are listed as
    NPL-1.2 (non-commercial, share-alike). Read `NOTICE.md` and record the
    obligations.
-   Do not enable any problem-report feature that can send audio.
-   Evaluate an alternative only if the spike fails, for example
    `quranlab_tajweedformer`; it needs an app key, so check offline and
    data-sharing behaviour first.

Release thresholds on our own consented corpus (at least 10 speakers,
2 hours of correct recitation and 200 deliberate mistakes):

| Measure | Threshold |
|---------|-----------|
| False warnings on correct recitation | at most 1 per 5 minutes |
| Deliberate mistakes caught | at least 80% |
| Warnings that are real mistakes | at least 90% |
| Speed on reference devices | analysis takes less time than the recording; keeps up with speech in live mode |

v1 reports only omission, substitution, addition and skipped passage.
Pronunciation and Tajweed feedback stay behind an experimental flag, off
by default, until validated separately. If the engine fails the gate,
report it to the owner; with the owner's approval, release self-check mode
only and state that clearly in the app.

------------------------------------------------------------------------

## 31. Search Specification

-   Index the source's `aya_text_emlaey`, never the Uthmani display text.
-   One Rust function normalizes both index and query: remove U+064B to
    U+065F, U+0670, U+06D6 to U+06ED and U+0640; map أ إ آ ٱ to ا, ى to ي,
    ة to ه, ؤ to و, ئ to ي; collapse spaces.
-   Offer phrase search and all-words search, ordered by Mushaf order.
-   A query word of 3 letters or more also matches a text word that adds
    attached particles (و ف ب ك ل س, including pairs such as وب), and
    «ال…» also matches «لل…». When the letter after «ال» is ل (الله، الليل),
    the form has two lams only (لله، لليل). Shorter words match exactly.
    Pronoun suffixes are not matched in v1.
-   Highlight the whole ayah. Do not assume imlaei and Uthmani word
    positions match.

------------------------------------------------------------------------

## 32. Revision Scheduling

Intervals in days for boxes 0 to 5: 1, 3, 7, 14, 30, 60. The scheduler is a
pure Rust function of the box and scheduled date **at the start of the local
day**, the worst grade of that day, today's date, and the override choice.

| Box at start of day | Grade | New box | Next review |
|---------------------|-------|---------|-------------|
| new | good | 1 | today + 3 |
| new | hesitant or forgot | 0 | today + 1 |
| b | good | min(b + 1, 5) | today + interval[new box] |
| b | hesitant | b | today + interval[b] |
| b | forgot | 0 | today + 1 |

-   Several reviews in one day: log all; the worst grade wins (`forgot`,
    then `hesitant`, then `good`), always computed from the start-of-day
    state.
-   Early review (before the scheduled date): `good` is logged but changes
    nothing unless the user chooses to override; `forgot` applies as above;
    `hesitant` keeps the box and uses the earlier of the scheduled date and
    today + interval[b].
-   Store `next_review_at` as a local date (`YYYY-MM-DD`), not a UTC time.
-   Overlapping targets are independent; show a non-blocking hint.

Required MM-01 cases: good then forgot on one day ends in box 0; forgot
then good stays in box 0; early forgot goes to box 0; early good changes
nothing; early hesitant never moves the date later.

The daily queue shows overdue items first (oldest, then Mushaf order), with
a default limit of 20. This is a simple heuristic, not a scientifically
validated method.

------------------------------------------------------------------------

## 33. Navigation, Screens and Design Tokens

Bottom navigation: الرئيسية، المصحف، التسميع، الصوتيات، المزيد. A mini-player
sits above it while audio is active.

| # | Screen | Shows | Main actions |
|---|--------|-------|--------------|
| 1 | Onboarding | privacy, offline use | start |
| 2 | Home | last position, today's revision, adhkar | continue reading |
| 3 | Surah list | surahs, juz, hizb tabs | open, jump to page |
| 4 | Reader | Mushaf page, surah, juz, page number | swipe, select ayah |
| 5 | Ayah sheet | selected ayah | play, bookmark, note, memorize, share |
| 6 | Search | query, results | open result |
| 7 | Audio library | reciters, surahs | download, play |
| 8 | Player | current ayah, progress | seek, repeat, next, previous |
| 9 | Downloads | queue and status | pause, retry, delete |
| 10 | Practice setup | range, mode | start |
| 11 | Recitation | hidden or shown text, recording state | stop, reveal |
| 12 | Session summary | flags, recording | replay, dismiss flag, retry, grade (good, hesitant, forgot) |
| 13 | Memorization plan | targets | add, edit, delete |
| 14 | Revision queue | due items | review, grade |
| 15 | Progress | counts by status, history | filter |
| 16 | Adhkar categories | categories, favorites | open |
| 17 | Dhikr | text, source, counter | count, favorite |
| 18 | Settings | language, theme, text size, retention, reminders | change |
| 19 | Storage | size by type | delete |
| 20 | About | sources, licences, privacy | read |

| Token | Light | Dark |
|-------|-------|------|
| background | #FAF6EC | #121512 |
| text | #1C1B18 | #ECE7DA |
| primary | #1F4D3A | #8CC3A6 |
| accent (decoration only) | #B08D57 | #C9A86A |

Fonts: the dataset's Hafs font for Qur'an text; IBM Plex Sans Arabic (SIL
OFL) for the interface.

------------------------------------------------------------------------

## 34. Database Changes to Section 12

-   `ayahs`: add `line_start`, `line_end`; `search_text` derives from the
    imlaei column.
-   `audio_tracks`: add `ayah_number`, `bytes_downloaded`; unique on
    (`reciter_id`, `surah_id`, `ayah_number`).
-   `adhkar`: add `repeat_count`, `sort_order`, `start_ayah_id`,
    `end_ayah_id`; `arabic_text` is null for Qur'anic items.
-   `memorization_progress`: add `box`; `next_review_at` is a local date.
-   New `memorization_reviews`: `id`, `progress_id`, `reviewed_at`,
    `local_date`, `grade`, `method` (`manual`, `self_check`,
    `ai_assisted`), `box_before`, `next_review_before`, `session_id`
    (nullable, no foreign key because sessions live in `recitation.db`).
-   New `adhkar_favorites`: `dhikr_id`, `created_at`.
-   New `adhkar_counters`: `dhikr_id`, `local_date`, `count`.
-   New `reminders`: `id`, `type`, `time_local`, `days_mask`, `enabled`.
-   `recitation_sessions` and `recitation_events` move to `recitation.db`.

------------------------------------------------------------------------

## 35. One-Command Verification

Create `tool/verify.sh`. It runs formatting, analysis, Flutter tests, Rust
fmt, clippy and tests, content integrity, licence inventory, the allow-list
checks and the builds the host supports.

-   Put the requirement ID in each test name, for example `[SR-02]`.
-   Generate `docs/testing/VERIFICATION_REPORT.md` listing every ID in
    §28 **and** §46 (`WI-01`--`WI-05`, `DS-01`--`DS-02`, `GT-01`,
    `EN-01`--`EN-02`, `RL-01`--`RL-02`, `NT-01`) with its phase, gate,
    status and evidence.
-   `--up-to-phase N`: fail if any check is `FAIL`, or if an AUTO check of
    phases 0 to N that this host can run is `NOT_RUN`.
-   Without the flag (Phase 7 and release CI), all phases are required.
-   Checks the host cannot run (BLD-02 without macOS) must be covered by CI.
-   CI runs the script on every push, plus the macOS iOS build.

------------------------------------------------------------------------

## 36. What the Owner Must Provide (`HUMAN_TASKS.md`)

-   A coding agent with terminal, Git and network access.
-   A real Android phone and an iPhone.
-   A macOS CI runner or Mac; an Apple Developer account for TestFlight or
    the App Store; a Google Play account if publishing there.
-   Written permission for audio, and rights confirmation for adhkar.
-   A qualified Qur'an teacher for review.
-   Test recordings made with consent (guardian consent for children).
-   The King Fahd Complex dataset archive in `data/source/`, if the agent
    cannot download it.
-   The adhkar source list with references and repeat counts.
-   The ayah-of-the-day seed list: at least 90 (`surah_id`,
    `ayah_number`) references, supplied or approved by the owner
    (§37.4). Until supplied, `WI-05` uses a temporary test fixture
    that must not ship, or stays `PENDING_HUMAN`/`BLOCKED`; references
    are never generated from model memory.


------------------------------------------------------------------------

## 37. Daily Reading, Wird, Khatma and Motivation (v4)

The owner's original request was an interface that is beautiful, strong
and motivating, and that makes reading easy. Sections 1--36 specify
memorization and recitation in depth but leave the daily reading habit
thin. This section closes that gap. Motivation must be gentle: the app
encourages, it never shames (§10 already forbids shaming for missed
days; that rule applies to every feature in this section).

### 37.1 Daily wird

-   The user sets a daily wird target in pages (default 1 page) or
    ayahs; the unit is switchable and the value is editable at any time.
-   Reading progress counts automatically from pages/ayahs actually
    opened in the reader for a minimum dwell time (default 3 seconds
    per page, tunable), so flipping quickly through the Mushaf does not
    inflate progress. The counting rule is documented in the app and
    unit-tested.
-   The home screen shows today's wird as a progress ring/bar with
    pages read today, target, and one clear action: «أكمل القراءة»
    (continue reading) opening the last position.
-   Completing the wird shows a calm completion state and records the
    day as completed. Partial progress is kept and shown honestly.
-   Opening the same page several times on one local date counts once
    toward `pages_read`, the wird and the khatma; `seconds_read` still
    accumulates honestly.
-   When the wird unit is ayahs, meeting the page dwell threshold
    credits the ayahs mapped to that page (`mushaf_pages`/`ayahs`),
    deduplicated per page per local date.

### 37.2 Khatma plans

-   Built-in plans: khatma in 30, 60 or 90 days, plus a custom plan
    (target date or pages per day). 604 pages is the plan basis (D-01).
-   A plan stores start date, start page, target pages per day, and
    computes expected page for today, pages ahead/behind, and projected
    finish date. Behind-schedule wording is neutral («تبقّى X صفحة
    لورد اليوم»), never punitive.
-   Only one active khatma plan at a time; finishing a plan records it
    in khatma history and offers starting a new one. Pausing a plan is
    allowed and does not break the streak logic in §37.3. Paused days
    are excluded from expected-page and projected-finish math (§39.2).
-   Out-of-order reading (for example Surah Al-Kahf on Friday) counts
    toward the daily wird and streak. For the active khatma, the
    setting `khatma_count_out_of_order` (default `true`) decides:
    `true` means every distinct page in `khatma_read_pages` advances
    the plan; `false` means only sequential progression from
    `start_page` counts. Progress is the distinct-page count either
    way; expected progress is active days elapsed times pages per day.
-   Plan progress derives from the reading-history tables in §39, not
    from a manually edited counter.

### 37.3 Streak and achievements

-   A streak day is a local calendar day on which the wird target was
    met OR any reading was recorded, per a user setting (default: wird
    met). Streak, longest streak and total reading days are computed
    locally from reading history.
-   Missing a day resets the current streak to zero but keeps the
    longest streak and history. No red warnings, no loss-framed copy.
-   Achievements are local, finite and documented: first wird, 7/30/100
    reading days, first juz completed, first khatma, 100 bookmarks is
    NOT an achievement (do not reward hoarding). Each achievement has a
    stable ID, Arabic title and the exact rule that unlocks it; rules
    are pure functions over reading history and unit-tested.
-   No leaderboards, no social comparison (already out of scope, §3.2).

### 37.4 Ayah of the day

-   One ayah per local day, selected deterministically from a versioned
    seed list of references (`surah_id`, `ayah_number`) approved by the
    owner, following the same provenance rule as D-16: references only,
    text always read from the `ayahs` table, never typed from memory.
-   The seed list ships with at least 90 references so it does not
    repeat monthly; selection is `seed[day_of_year mod seed_length]`
    unless the owner approves a different rule.
-   Tapping it opens the ayah in the reader; sharing follows SH-01.

### 37.5 Home screen composition

The home screen (screen 2 in §33) shows, in order: greeting with Hijri
and Gregorian date (§45), ayah of the day, continue-reading card with
last surah/page, today's wird progress, today's revision queue count
(§10), morning/evening adhkar shortcut by time of day, and khatma plan
summary if active. Every card is optional-hideable in settings except
continue reading. Home must render fully offline from local data.

------------------------------------------------------------------------

## 38. Tafsir and Translation Decision (v4)

v3 is silent on tafsir; D-08 excludes Qur'an translation in v1. The
decision is now explicit:

-   **v1 ships without tafsir and without translation.** The ayah sheet
    (§33 screen 5) must not show a dead tafsir button.
-   Tafsir is the first candidate for v1.1, behind the same gates as
    every content asset: named source (for example a concise Arabic
    tafsir whose publisher permits app redistribution), written licence
    path recorded in `LICENSES.md`, versioned dataset with SHA-256,
    and owner approval of the specific book. No tafsir text is typed,
    paraphrased or generated by the agent.
-   The schema in §39 reserves `tafsir_entries` so v1.1 needs no
    breaking migration, but the table ships empty and unused in v1.
-   Word-by-word meanings and translations follow the same rule and are
    not promised in any store listing until licensed and shipped.

------------------------------------------------------------------------

## 39. Consolidated Database Schema (v4)

This section is the single source of truth for the schema. It merges
§12 and §34 and adds the tables §37 needs. Where §12/§34 and this
section differ, this section wins. Two databases remain: the main
database and `recitation.db` (§26.2).

### 39.1 Content tables (seeded, read-only at runtime)

-   `surahs`: `id`, `name_ar`, `name_transliteration`,
    `revelation_type`, `ayah_count`, `source_version`.
-   `ayahs`: `id`, `surah_id`, `ayah_number`, `canonical_text`,
    `search_text` (derived from the imlaei column, §31), `juz_number`,
    `hizb_number`, `page_number`, `line_start`, `line_end`,
    `content_hash`.
-   `mushaf_pages`: `page_number`, `first_ayah_id`, `last_ayah_id`,
    `layout_asset_reference` (nullable), `edition_id`.
-   `adhkar`: `id`, `category`, `arabic_text` (null for Qur'anic
    items), `translation` (nullable), `source_reference`,
    `content_version`, `repeat_count`, `sort_order`, `start_ayah_id`,
    `end_ayah_id`.
-   `tafsir_entries` (empty in v1, §38): `id`, `ayah_id`, `source_id`,
    `text`, `content_version`.

### 39.2 User study tables (included in OS backup, §26.2)

-   `bookmarks`: `id`, `ayah_id`, `created_at`, `label`, `note`.
-   `reading_progress`: `id`, `last_ayah_id`, `last_page_number`,
    `updated_at` (single row).
-   `reading_days` (new): `local_date` (primary key, `YYYY-MM-DD`),
    `pages_read`, `ayahs_read`, `seconds_read`, `wird_unit`
    (`pages`/`ayahs`), `wird_target_value`, `wird_completed` (bool).
    One row per local day, updated by the reader; this is the source
    for streak, wird and khatma math. The unit and target are recorded
    per day so switching units (§37.1) stays accurate historically.
-   `reading_events` (new): `id`, `ayah_id` (nullable when reading is
    recorded at page level), `page_number`, `local_date`,
    `recorded_at`. Append-only evidence behind `reading_days`; pruned
    to the last 400 days by a documented job. Pruning is safe only
    because `reading_days`, `khatma_read_pages` and `completed_pages`
    are never pruned: at the default 1 page/day a khatma takes 604
    days, longer than the 400-day window.
-   `khatma_plans` (new): `id`, `started_on`, `start_page`,
    `target_days` (nullable), `pages_per_day`, `status`
    (`active`/`paused`/`completed`), `completed_on`, `paused_on`
    (nullable local date), `paused_days_total` (default 0). On resume,
    add `today - paused_on` to `paused_days_total` and clear
    `paused_on`; expected-page and projected-finish math excludes
    paused days.
-   `khatma_read_pages` (new): `khatma_id` (FK to `khatma_plans.id`,
    `ON DELETE CASCADE`), `page_number` (1..604), `first_read_on`;
    primary key (`khatma_id`, `page_number`). A page counts for a plan
    only if first read while that plan was active.
-   `completed_pages` (new): `page_number` (primary key, 1..604),
    `first_read_on`. Lifetime page completion for achievements such as
    first juz, accurate after `reading_events` pruning. Never pruned.
-   `achievements` (new): `id` (stable text ID), `unlocked_at`.
    Definitions live in code, unlock state lives here.
-   `favorite_surahs` (new): `surah_id`, `created_at`.
-   `memorization_progress`: as §12 plus `box`; `next_review_at` is a
    local date (§32).
-   `memorization_reviews`: as §34.
-   `adhkar_favorites`, `adhkar_counters`, `adhkar_history`: as §34/§12.
-   `reminders`: `id`, `type`, `time_local`, `days_mask`, `enabled`
    (D-15).
-   `settings`: `key`, `value`, `updated_at`.

### 39.3 Device tables (excluded from backup, §26.2)

-   `reciters`, `audio_tracks`: as §12 plus `ayah_number`,
    `bytes_downloaded`; unique on (`reciter_id`, `surah_id`,
    `ayah_number`).
-   `model_assets`: as §12.
-   `recitation.db`: `recitation_sessions`, `recitation_events` as §12.

### 39.4 Schema rules

-   Migrations are tested from every earlier schema (DB-01) in both
    databases. Seed content is versioned separately from user data:
    upgrading content must never delete user tables.
-   All local dates are `YYYY-MM-DD` in the device time zone; streak
    and wird math is a pure function over `reading_days` and is
    unit-tested across month, year and DST boundaries.

------------------------------------------------------------------------

## 40. Design System and Owner Design-Approval Gate (v4)

§13 and §33 give direction and four colour tokens. That is not enough
for the owner to judge the design with his own eyes before it is built,
which is how he works. This section makes design a gated deliverable.

### 40.1 Design deliverable (Phase 1, before feature screens)

Before building feature screens beyond the app shell, produce and get
owner approval on:

1.  Mockups or a clickable prototype of: home, surah list, reader
    (light and dark), ayah sheet, audio library/player, recitation
    setup and summary, memorization/revision, adhkar counter, settings,
    and views/sheets/tabs for the khatma plan, achievements and
    favorite surahs (integrated into Home, Surah list and Progress
    rather than new bottom-nav items, §33).
2.  App icon and splash screen.
3.  The token sheet in §40.2 with real rendered samples, Arabic first.

Implementation of a screen must match its approved mockup in layout,
division, labels and colours. A change to an approved design returns
to the owner before it is applied. This gate is HUMAN (§27) and blocks
Phase 2 screen work, not Phase 0/1 foundation work.

### 40.2 Tokens (starting values, owner may change at the gate)

-   Colours: §33 tokens, plus `surface`, `surface_variant`, `outline`,
    `error`, `success` for light and dark, each checked for WCAG AA
    contrast against its background; the gold accent stays decoration
    only and is never body text.
-   Type scale (IBM Plex Sans Arabic UI): display 28, headline 22,
    title 18, body 16, label 13, caption 12, all scaling with system
    text size. Qur'an text uses the dataset Hafs font (D-02) with its
    own size setting, independent of UI scale.
-   Spacing scale 4/8/12/16/24/32; corner radius 12 cards, 16 sheets,
    full for chips; touch targets at least 48dp (UI-02).
-   Motion: 200--300ms ease-out for navigation and sheets, no motion
    around Qur'anic text itself, honouring reduce-motion settings.
-   Icons: one consistent set with a verified licence recorded in
    `LICENSES.md`; no emoji as UI icons; RTL mirroring rules per §13.2.

### 40.3 Accessibility completion

-   TalkBack and VoiceOver flows for reader, player and counter are
    scripted manual checks (DEVICE) in Phase 6, not only semantic
    labels (UI-02).
-   Reader remains usable at 200% text scale (D-17 vertical scroll)
    and with bold-text and reduce-transparency settings.
-   Colour is never the only signal for wird/streak/recitation states;
    every state also has text or iconography.

------------------------------------------------------------------------

## 41. Owner Approval Gates and Git Workflow (v4)

This section overrides the commit instruction in §24 and §22 where they
conflict with the owner's standing rules.

-   The agent builds and commits **locally** in small descriptive
    commits. **Nothing is pushed to GitHub before the owner has seen a
    plain-Arabic summary of the changes and explicitly approved the
    push.** An explicit owner instruction to push a named branch is the
    approval for that push only.
-   Work happens on the branch the owner names; nothing merges to
    `main` without the owner's explicit decision.
-   Each phase (§20) ends with an owner gate: what was built, test
    evidence with IDs (§28/§46), screenshots or a runnable build where
    possible, known limitations, and the next phase plan. The next
    phase starts on the owner's word; independent work that does not
    depend on the gate may continue while waiting.
-   Design changes follow §40.1. Behaviour changes to an approved
    feature are surfaced for the owner's decision before applying.
-   The repository is currently **public**. Until the owner decides
    otherwise (§48), treat everything committed as publishable: no
    secrets, no signing keys, no personal recordings, no unlicensed
    assets, and no dataset files whose licence forbids redistribution.
-   GitHub Actions workflow files: the agent's GitHub access cannot
    push `.github/workflows/`; the owner adds workflow files himself
    from exact content the agent provides, as in his other projects.

------------------------------------------------------------------------

## 42. Toolchain and Environment Plan (v4)

Facts verified 23 December 2026: the agent's build VM has **no Flutter,
Dart, Rust, Java or Android SDK installed**, and the VM is ephemeral
(system packages can be wiped by runtime replacement). The owner's
machine is Windows with XAMPP and a pinned old system Node that must
not be upgraded; he has a portable Node for frontend work. He has no
Mac. The plan must work with these facts, not assume them away.

### 42.1 Phase 0 environment deliverables

-   A compatibility matrix with exact pinned versions: Flutter stable,
    Dart, Rust toolchain, `flutter_rust_bridge`, Android Gradle plugin,
    JDK, minimum OS (D-06), each with the official source checked.
-   A decision, with evidence, on where each build runs:
    (a) agent VM after installing Flutter/Rust (accepting reinstall
    cost after VM replacement, with a scripted, idempotent setup),
    (b) GitHub Actions (Linux for Android, macOS runner for iOS
    no-codesign per §27), (c) the owner's Windows machine for device
    testing and final Android builds.
    Default: CI is the source of truth for builds; the VM is for code,
    unit tests that do not need a device, and documentation.
-   An Arabic, step-by-step Windows setup guide for the owner
    (`docs/setup-windows-ar.md`): Flutter SDK, Android Studio or
    command-line tools, Rust, USB debugging on his phone, exact
    commands in order, and how to run the app on his device. It must
    not require changing his pinned system Node.
-   Disk/RAM budget: Flutter + Android SDK + Rust + model assets are
    several GB; record where they live on each machine and keep them
    out of Git.

### 42.2 Reproducibility

-   Lockfiles committed (`pubspec.lock`, `Cargo.lock`); toolchain
    versions pinned in CI and documented in `README.md`.
-   `tool/verify.sh` (§35) must run in CI on every push the owner
    approves, plus the macOS iOS build; checks a host cannot run are
    listed as covered-by-CI, never silently skipped.
-   Clean-clone verification (`CT-02`, `BLD-01`) with an
    unredistributable dataset: raw datasets whose licence forbids
    redistribution are never committed to this public repository, and
    GitHub Release assets of a public repository are publicly
    downloadable, so they are not private storage. CI obtains the
    pinned archive only by one of: (a) automated download from the
    source, if its terms allow, verifying SHA-256 before use; (b) an
    authenticated private location whose URL/credentials live in CI
    secrets and are masked in logs; or (c) an encrypted archive whose
    key lives in CI secrets, if the licence permits that form of
    storage. `data/source/` stays gitignored locally.
-   On ephemeral VMs lacking Flutter/Rust (§42.1), the agent either
    runs the scripted setup once per VM session or relies on the
    owner's Windows machine / approved CI runs, recording honestly
    which checks ran where.

------------------------------------------------------------------------

## 43. Release, Store and Legal Completion (v4)

§20 Phase 7 names release work; this section makes it concrete and
surfaces the decisions only the owner can make (§48).

-   **Distribution intent must be decided before Phase 7** (default
    until then: personal use and closed testing). A free public release
    changes the licence obligations for audio (D-04), the recitation
    model (§30), adhkar (D-05) and the font (D-02). Personal intent
    does not grant redistribution rights (§16).
-   **Code licence:** the public repository currently has no licence,
    which means all rights reserved by default. The owner chooses:
    keep all-rights-reserved, or add an open-source licence for the
    code only (assets keep their own licences). Record the choice in
    `LICENSE` and `LICENSES.md`; never imply asset rights the project
    does not hold.
-   **Identity:** Arabic name «رفيق القرآن», English name "Quran
    Companion" (owner may change). Bundle/application IDs are chosen
    once in Phase 1 and never changed after first store submission;
    propose IDs in Phase 1 for owner approval, do not invent a domain
    the owner does not own.
-   **Store requirements** (only if publishing): Google Play and Apple
    developer accounts in the owner's name, privacy policy at a public
    URL, Play Data Safety and Apple privacy labels matching §15 (no
    data collected), age rating, Arabic store listing, screenshots from
    the approved design, support email, target-SDK compliance at
    submission time, and Apple privacy manifest for required-reason APIs.
-   **Signing:** Android keystore and Apple certificates are created
    and held by the owner, never committed, never sent in chat; CI uses
    debug/CI signing for verification builds (BLD-01) and production
    signing stays a HUMAN gate (BLD-03).
-   **Versioning:** semantic versioning, build number monotonic,
    `CHANGELOG.md` updated per release, release notes in Arabic first.

------------------------------------------------------------------------

## 44. Content and Audio Acquisition Runbook (v4)

-   **Dataset:** Phase 0 attempts the King Fahd Complex developer data
    (D-02) and records: exact URL, version, file list, sizes, licence
    text, and SHA-256 of every archive. If download is impossible, the
    check is `BLOCKED` (CT-02) and the owner places the archive in
    `data/source/` (§36); the agent never substitutes a different text
    source silently. Tanzil remains cross-check only unless the owner
    approves a source change as a locked-decision change.
-   **Seed pipeline:** a reproducible script converts source files to
    the seeded database, emitting a provenance report (counts, page
    mapping checks CT-01/CT-03, basmala checks CT-06, hashes). The
    script and report are committed; raw source archives are committed
    only if their licence allows.
-   **Audio catalog:** for each reciter, record the exact source URL
    pattern, per-ayah file naming, basmala handling (§26.1), total
    size for 6,236 files, and whether the server supports HTTP Range
    resume (AU-01). Where the source publishes no checksums, the first
    verified download's SHA-256 is stored and later downloads must
    match it; a mismatch deletes the file and reports, never plays.
-   **Storage honesty:** the download UI shows estimated size before
    downloading a surah/juz/reciter set and total downloaded size in
    Storage (screen 19); warn before large downloads on metered
    connections.
-   **Permission letters:** Phase 0 drafts (does not send) the written
    permission requests for audio and adhkar rights for the owner to
    review and send; sending is a HUMAN action.

------------------------------------------------------------------------

## 45. Notifications, Widgets and Hijri Scope (v4)

-   Reminders (§34, D-15) are opt-in only; notification permission is
    requested when the first reminder is created (AD-04), with
    Android 13+ runtime permission and iOS authorization handled, quiet
    hours respected, and time-zone/DST changes rescheduling correctly.
    Reminder copy is gentle and never guilt-based. Quiet hours are
    stored in `settings` as `reminders_quiet_start` and
    `reminders_quiet_end` (`HH:MM` local, nullable) plus
    `reminders_quiet_action` (`skip` default, or `defer` to the next
    permitted window). Overnight ranges such as 22:00--06:00 are
    supported and unit-tested.
-   Home-screen widgets (today's wird, continue reading, ayah of the
    day) are a v1.1 candidate, not v1, and must read only local data.
-   Hijri date display is in v1 (home screen, §37.5) using a documented
    calculation with a user adjustment of ±2 days, labelled as
    calculated, not official. Ramadan-specific features are out of v1.
-   Prayer times and Qibla remain deferred (D-09); no location
    permission in v1.

------------------------------------------------------------------------

## 46. Additional Acceptance Criteria (v4)

These extend §28 with the same gates and evidence rules (§27).

| ID | Phase | Gate | Passes when |
|----|-------|------|-------------|
| WI-01 | 2 | AUTO | Wird progress counts only pages meeting the dwell rule; quick flipping does not complete the wird. |
| WI-02 | 2 | AUTO | Streak/longest-streak math passes month, year and DST boundary cases over `reading_days`. |
| WI-03 | 5 | AUTO | A 30-day khatma plan computes daily target, ahead/behind and projected finish correctly from reading history. |
| WI-04 | 5 | AUTO | Achievement rules unlock exactly at their thresholds and never twice. |
| WI-05 | 2 | AUTO | Ayah of the day is stable within a local day, changes next day, and its text comes from `ayahs`. |
| DS-01 | 1 | HUMAN | Owner approves the §40.1 design deliverable before Phase 2 screens are built. |
| DS-02 | 6 | DEVICE | TalkBack and VoiceOver scripted flows pass for reader, player and counter. |
| GT-01 | 1 | HUMAN | Owner approval recorded before the first push; no push exists without it. |
| EN-01 | 0 | AUTO | Toolchain matrix and build-location decision (§42) are documented with checked sources. |
| EN-02 | 1 | HUMAN | Owner runs the app on his Android phone following `docs/setup-windows-ar.md`. |
| RL-01 | 7 | HUMAN | Distribution intent and code licence decided and recorded (§43) before any public release. |
| RL-02 | 7 | AUTO | Store privacy declarations match the network/permission allowlists (PR-01/PR-03). |
| NT-01 | 6 | DEVICE | Reminder fires at the set local time after a time-zone change; permission asked only on creation. |

------------------------------------------------------------------------

## 47. Risk Register and MVP Cut Line (v4)

| Risk | Impact | Mitigation already in spec | Fallback |
|------|--------|----------------------------|----------|
| Tilawa SDK/model fails spike or thresholds (§30) | No AI recitation feedback | Self-check mode first (RC-01), adapter abstraction | Ship self-check only with owner approval, stated in app |
| Audio licence refused or unanswered (D-04) | No public release with bundled/hosted audio | Catalog is data-driven, permission letters (§44) | Personal-use build; replace source; or user-supplied files |
| King Fahd dataset not downloadable/licensable | Reader blocked | `BLOCKED` path, owner supplies archive (CT-02) | Owner-approved source change (locked-decision change) |
| Adhkar rights unconfirmed (D-05) | Adhkar module reduced | Qur'anic adhkar only until approved | Ship reduced module, add later |
| No Mac for iOS | iOS signing/TestFlight blocked | macOS CI no-codesign build (§27) | Android-first release, iOS when account/Mac available |
| VM toolchain wipes | Lost setup time | CI as build truth, scripted setup (§42) | Owner Windows machine builds |
| Scope size (7 phases, 20 screens) | Long time to usable app | Phase gates (§41), vertical slices (§2.2) | MVP cut line below |

**MVP cut line:** if time or a blocker forces a smaller first release,
the minimum shippable app is **Phases 0--3 plus §37 wird/khatma basics
plus self-check recitation (`RC-01`, `RC-08`, `PR-05` from Phase 4,
with no AI model required)**: verified Mushaf reader offline, search,
bookmarks, progress, wird and khatma, downloadable audio for the two
reciters, and self-check recitation. Memorization scheduling, adhkar
beyond Qur'anic items, and AI recitation feedback may move to the next
release only by owner decision at a phase gate, recorded in
`PROJECT_STATUS.md`. Correctness, privacy and licence gates never move.

------------------------------------------------------------------------

## 48. Owner Decisions Remaining, With Defaults (v4)

Work proceeds on the defaults; the owner may change any of them at a
phase gate. Changing a locked decision (§1.1) needs his explicit word.

| ID | Decision | Default until owner decides |
|----|----------|------------------------------|
| D-18 | Distribution: personal, closed testing, or free public release | Personal + closed testing; public release gated by §43 |
| D-19 | Code licence for the public repo | All rights reserved (no licence file) until owner chooses |
| D-20 | Arabic app name | «رفيق القرآن» |
| D-21 | Tafsir book for v1.1 | None in v1 (§38); owner approves a named book later |
| D-22 | Wird default target and streak rule | 1 page/day; streak needs wird met (§37) |
| D-23 | Bundle/application IDs | Proposed in Phase 1, owner approves once |
| D-24 | Repository visibility | Public as created; owner may switch to private anytime |
| D-25 | Design direction | §33/§40 tokens; final at the §40.1 approval gate |

------------------------------------------------------------------------

## Appendix: What Changed From v3 to v4 and v4.1

-   Header revision and precedence note updated.
-   Added §37 daily reading/wird/khatma/motivation, §38 tafsir
    decision, §39 consolidated schema, §40 design system and approval
    gate, §41 owner approval gates (overriding §24 push instruction),
    §42 toolchain/environment plan, §43 release/store/legal, §44
    acquisition runbook, §45 notifications/widgets/Hijri, §46 added
    acceptance criteria, §47 risks and MVP cut line, §48 owner
    decisions with defaults.
-   Nothing in §1.1 locked decisions, §26 defaults D-01--D-17, §28
    criteria, §30 thresholds, §31 search or §32 scheduling was changed.
-   v4.1 merged the owner-reviewed corrections addendum into this file:
    §24 first instruction replaced; `khatma_read_pages` and
    `completed_pages` added and pruning made safe; wird unit, same-page
    and out-of-order rules and khatma pause fields defined; quiet-hours
    storage defined; verification report and `PR-06` extended to the
    v4 tables; ayah-of-the-day seed added to owner tasks; khatma,
    achievements and favorite-surah views added to the design gate;
    `WI-01`/`WI-02`/`WI-05` mapped to Phase 2 and `WI-03`/`WI-04` to
    Phase 5; clean-clone CI dataset strategy defined with the
    public-release-asset correction; MVP cut line clarified to include
    self-check recitation from Phase 4.

-   Owner DS-01 v3 review amendments recorded 23 Dec 2026 (Phase 3
    commit, documentation only): **T-47** §33 screen list gains the
    «العلامات والملاحظات» (bookmarks & notes) screen and the
    «إعداد الورد والختمة» (wird & khatma setup) screen; **T-48**
    D-15 reminder types gain `wird_daily`. Implementation of the
    reminder type itself stays with its phase (Phase 6, NT-01).

------------------------------------------------------------------------

## Appendix B: Phases 8–10 Extension (owner-authorized, 23 Dec 2026)

The approved v4.1 specification ended at Phase 7. After Phases 0–7
and two improvement cycles completed locally, the owner rejected a
partial upload and directed that everything — icons included — be
uploaded exactly, and authorized continuing beyond Phase 7. This
appendix records that extension honestly: it changes no locked
decision (§1.1), no acceptance criterion (§28/§46), and no approval
gate (§41). `Quran_Companion_v4.1.md` remains the untouched approved
text; this appendix exists only in `MASTER_SPECIFICATION.md`.
Each phase still ends at an owner gate (§41): no push, publication,
spending, account, signing key, or rights-holder contact without
the owner's explicit approval after an Arabic summary.

### Phase 8 — Identity and complete-upload integrity

- Replace the default Flutter launcher artwork with the approved
  DS-01 identity (eight-point star + open Mushaf, deep green/gilt
  on warm paper): adaptive Android icon (foreground/background/
  monochrome), legacy mipmaps, full iOS icon set, splash/launch
  screens, and store icon assets (512/1024), generated
  deterministically with the Python standard library only.
  Small-size (48/20 px) and circular-crop legibility are tested.
- Guarantee a complete upload through the UTF-8-only GitHub
  connector: every binary file gets a base64 text mirror under
  `binary-mirrors/` with a SHA-256 manifest, and
  `tool/restore_binaries.py` reconstructs the binaries
  byte-identically before any build (CI and owner Windows).
  Mirror drift is a verification failure (`tool/verify.sh`).
- Acceptance: ICON-01 (identity present at all sizes/masks, no
  default mark), BIN-01 (mirrors cover every binary; restore
  round-trip byte-identical; tamper/drift detected). The owner's
  visual approval of the rendered icon and the push itself remain
  separate §41 gates.

### Phase 9 — v1.1 deferred features needing no owner content/licence

> **Correction (23 Dec 2026, owner-authorized):** the Phase 8 worker
> defined Phases 9/10 as device/content validation and publication.
> That definition is superseded by the owner's actual extension:
> Phase 9 is the v1.1 deferred-feature phase below, Phase 10 is the
> release-candidate + complete-upload rehearsal, and the push happens
> once, after Phase 10, on the owner's word. Device checks
> (EN-02/AU-03/NT-01/DS-02/PF-01/PR-07), Tilawa/teacher validation
> (RC-04/RC-05/RC-09), the official Mushaf archive (CT-01..CT-06),
> the approved adhkar seed (AD-02/AD-03) and the audio-permission
> outcome remain external blockers exactly as recorded in
> `PROJECT_STATUS.md`/`HUMAN_TASKS.md` — they are not Phase 9 work
> and no item may be marked PASS from the VM (§27).

Only deferred v1.1 scope that needs no owner-supplied content and no
new licence:

- App-managed export/import of study data (D-09 deferred item),
  scoped exactly as OS backup §26.2: bookmarks/notes, reading and
  memorization progress, adhkar history, reminders and settings.
  Recordings, recitation sessions/events, downloaded audio and
  models are excluded. Versioned format, strict validation,
  merge/replace import, settings UI in the DS-01 design.
- Home-screen widgets (§45 v1.1 candidate): Android widget reading
  only local data (today's wird, continue-reading page, streak).
  No ayah text until licensed content exists; iOS widget stays
  PENDING_HUMAN (no Mac/device evidence in the VM).
- Tafsir pipeline reserved (§38): schema/import validation only —
  format, provenance/licence fields, reference and checksum
  validation, refusing to persist. No tafsir text, no dead UI button.
- Search/reader/accessibility hardening and an English-completeness
  audit (no missing strings).
- No prayer times, no Qibla, no location permission (D-09 stands).

Acceptance: EX-01 (export/import round-trip, validation, exclusions),
WG-01 (Android widget data path; device rendering PENDING_HUMAN),
TF-01 (tafsir validation-only pipeline, table stays empty),
UI-03 (English completeness audit passes).

### Phase 10 — Release candidate and complete-upload rehearsal

Release-candidate hardening plus a full rehearsal of the complete
upload (binary mirrors BIN-01 restored byte-identically into a clean
tree, full verify, upload packet), so the single push after Phase 10
— on the owner's explicit word (§41) — carries everything exactly.
Publication itself (signed builds BLD-03, store accounts/listings
RL-01, distribution/licence/visibility decisions D-18/D-19/D-24)
remains gated on the external blockers above and the owner's
decisions; Phase 10 does not publish anything. No analytics,
accounts, or backend may be added without changing a locked
decision by the owner's explicit word.
