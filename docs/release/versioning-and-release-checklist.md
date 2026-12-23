# Versioning + release checklist (§43)

## Versioning scheme

- Semantic versioning `MAJOR.MINOR.PATCH` + monotonic build
  number: `version: X.Y.Z+N` in `pubspec.yaml` (Flutter maps it
  to Android `versionName`/`versionCode` and iOS
  `CFBundleShortVersionString`/`CFBundleVersion`).
- `N` (build number) increases by at least 1 for **every**
  build uploaded anywhere (internal, closed, production), never
  reused, never decreased.
- `PATCH`: fixes only. `MINOR`: new user-visible features.
  `MAJOR`: breaking data/behaviour changes (with migration
  tests, DB-01).
- Pre-release while gates are blocked: stay `0.x.y`. First
  public release is `1.0.0` only when the launch blockers in
  `docs/phase7/ملخص-المرحلة-7.md` are resolved.
- `CHANGELOG.md` updated per release, Arabic first (§43);
  store release notes derived from it, claims matching the
  tested build.
- Git tag per release `vX.Y.Z` on the exact released commit,
  created only on owner instruction (§41).

Current version: `0.2.0+2` (Phase 10 release-candidate bump,
23 Dec 2026: MINOR for the Phase 8 identity + Phase 9 v1.1
features, build +1, still 0.x pre-release — no release was cut,
nothing published; the 1.0.0/public bump remains an owner
release action gated on the blockers below).

## Release checklist (owner + agent, in order)

### Gates that must be green before any public release

- [ ] RL-01: distribution intent + code licence decided/recorded
- [ ] Content: official Mushaf archive + Hafs font seeded,
      CT-01/02/03/05/06 + RD-03/04 + SR real-reference checks PASS
- [ ] Audio: written permission for public release (or source
      replaced / feature removed by owner decision)
- [ ] Adhkar: approved sourced seed + teacher review AD-02/03
- [ ] Ayah-of-the-day seed ≥90 owner-approved references (WI-05)
- [ ] Recitation: RC-04/05/09 device + teacher gates, or
      owner-approved self-check-only release stated in app (§47)
- [ ] Device checks: AU-03, NT-01, DS-02, PR-07, PF-01 on
      reference devices (§29), EN-02
- [ ] BLD-01/02 green in CI; BLD-03 signed builds installed
      and run on real Android + iPhone
- [ ] Bundle ID + app name confirmed (D-20/D-23); IBM Plex font
      file documented/embedded or fallback accepted (T-38)
- [ ] Privacy policy published at owner URL; support email live
- [ ] Store listings: every claim true in the build; screenshots
      real; Data Safety / privacy labels re-checked in consoles
- [ ] `tool/verify.sh` (full, no phase flag) PASS locally + CI
- [ ] Version bumped, CHANGELOG + release notes (Arabic first),
      tag on owner instruction

### Build + submit (owner-held signing, see signing-guide-ar.md)

- [ ] Android: `flutter build appbundle --release` with owner
      upload key; Play App Signing enabled; internal-track
      smoke test on a real phone first
- [ ] iOS: signed archive via Xcode/macOS CI with owner
      certificates; TestFlight smoke test first
- [ ] Staged rollout; monitor store reviews/support email
      manually (no analytics/crash SDK by design, §15)

### Support documentation (§20 Phase 7)

- In-app About screen states content/audio/model provenance and
  licence caveats; `docs/release/privacy-policy.md` is the
  support-facing privacy text; known limitations are listed in
  `PROJECT_STATUS.md` and the phase summaries. A public support
  page/FAQ is created by the owner with the support email —
  none is invented here.
