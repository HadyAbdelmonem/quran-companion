# Phase 10 — Release candidate + complete-upload rehearsal

23 December 2026, local only. Nothing pushed, published, or sent
anywhere. This packet is the exact state the single approved push
after Phase 10 will carry (§41, Appendix B). Arabic summary:
`docs/phase10/ملخص-المرحلة-10.md`. Full file inventory:
`docs/phase10/UPLOAD_INVENTORY.md` (generated, fixed point).

## Verdict

- **Ready to push** (complete upload rehearsed and proven below),
  on the owner's explicit word. The push happens once, after
  Phase 10, carrying Phases 0–10 together; partial upload was
  rejected by the owner and is not offered.
- **Not ready for public release.** External blockers unchanged:
  official Mushaf archive/font (CT-02 BLOCKED), audio written
  permission, approved adhkar seed + teacher review (AD-02/03),
  ayah-of-day seed (WI-05), Tilawa device/teacher gates
  (RC-04/05/09), device checks (EN-02/AU-03/NT-01/DS-02/PF-01/
  PR-07, widget rendering WG-01, SAF/document pickers EX-01),
  signed builds (BLD-03), store accounts, and owner decisions
  (distribution D-18, code licence D-19, name D-20, bundle IDs
  D-23, repo visibility D-24, iOS floor, icon visual approval).
  See `HUMAN_TASKS.md`.

## Version

- Applied: `0.1.0+1` → **`0.2.0+2`** in `pubspec.yaml`, per the
  documented scheme in
  `docs/release/versioning-and-release-checklist.md` (MINOR for
  new user-visible features — Phase 8 identity, Phase 9 v1.1
  features; build number +1, never reused; stay 0.x while gates
  are blocked). No release was cut and nothing was published;
  `1.0.0` and any store submission remain owner actions.
- CHANGELOG: Phase 10 entry added under Unreleased (Arabic first).

## Full verification (all phases, this host)

Command (toolchains on PATH): `bash tool/verify.sh` — **PASS**,
23 Dec 2026, on the Phase 10 tree:

- cargo fmt + clippy `-D warnings` clean; cargo test 13 passed.
- dart format clean; `flutter analyze` no issues;
  `flutter test` 204 passed.
- Python: content pipeline 19, adhkar seed 10, security-audit
  tamper 6, icons/binaries 14, tafsir pipeline 5, upload
  rehearsal 4 — all passed.
- Security/privacy audit PASS (35 checks, see re-audit below);
  licence inventory current (LC-01); icon dimensions PASS;
  binary mirrors in sync (40); English completeness audit PASS;
  complete-upload rehearsal PASS (BIN-01).
- Content integrity: BLOCKED honestly (no official seed, CT-02) —
  reported, not hidden; the check itself passes as designed.
- Android build (BLD-01) BLOCKED/NOT_RUN: Android SDK platform 37
  not on this host (compileSdk 37). iOS build (BLD-02) NOT_RUN:
  no macOS. CI (`docs/ci/ci.yml`, now running full
  `tool/verify.sh`) or owner Windows must cover both after the
  push. No device claim is made from this VM (§27).

## Security / privacy re-audit

Re-run in full for Phase 10 (`tool/security_audit.py`, 35 checks,
all PASS; tamper tests 6/6):

- Permissions exactly the allowlist (7 Android permissions; no
  exact-alarm, location, contacts, storage, or ad-ID). Exported
  components reviewed: launcher, audio service + media button,
  home widget; notification receivers not exported.
- Cleartext off; production https hosts subset of allowlist
  (`everyayah.com` in code; `tilawa.dev` model download only);
  no `http://` in production code.
- Tilawa telemetry forced off; problem-report never wired.
- No analytics/ads/crash packages among 222 locked packages;
  every locked package in `LICENSES.md`, no UNVERIFIED rows.
- Backup exclusions (§26.2) present in pre-API-31, cloud-backup
  and device-transfer rules; iOS `isExcludedFromBackup` wired and
  applied at startup.
- No signing-key/secret files tracked; no secret-shaped strings
  in tracked files (scanned the whole selected tree).
- Release privacy declarations name both hosts, every permission,
  no-data-collected/shared, recordings-never-uploaded (RL-02).
- Phase 9 surfaces re-checked: export excludes recordings,
  downloads, models, session links, device settings and paths
  (EX-01 tests); widget payload carries local numbers only, no
  ayah text (WG-01); tafsir pipeline persists nothing (TF-01).
- Limits, honestly: dependency vulnerability scan
  (`cargo audit` / `flutter pub outdated` / Dependabot) was not
  run offline; it is a pre-launch owner/network step in
  `HUMAN_TASKS.md`. No penetration test was run.

## Performance (measurable here; device PF-01 unchanged)

VM measurements, labelled synthetic/host proxies only — §29 device
targets (cold start, swipe, audio start, 30-min session, install
size) remain PENDING_HUMAN on reference devices (PF-01):

- Tool timings on this host (median of 3): security audit 0.266s,
  mirror check 0.114s, upload rehearsal incl. restore proof
  0.256s, English audit 0.068s, icon check 0.055s.
- Snapshot payload: see exact totals below — about 2.9 MiB text,
  far under the 16 MiB bound; largest single file is generated
  Drift code (`lib/core/database/app_database.g.dart`, ~0.5 MiB).
- Earlier synthetic proxies stand (Phase 7 search median 66.4ms
  vs 300ms target; Cycle 1 page/juz aggregation 4.4/2.5ms) and
  were not re-claimed as device results.

## Complete-upload rehearsal (the critical proof)

Tool: `tool/upload_rehearsal.py` (stdlib only; wired into
`tool/verify.sh` for full/phase-10 runs; 4 tests). Selection and
bounds follow the GitHub snapshot-push procedure exactly:

- Selection: `git ls-files --cached --others --exclude-standard`
  (tracked + unignored untracked), excluding sync records
  (`*.muse-github-snapshot-sync.json[.tmp-*]`) at every depth.
  No sync record exists in this repo; ignored files (build output,
  `rust/target`, toolchains, secrets by .gitignore) never upload.
- Classification: every selected file read and validated — UTF-8
  text enters the snapshot; binaries (the 40 PNG icons, the only
  non-UTF-8 files) stay out of the snapshot. No duplicates, no
  symlinks, no missing/deleted tracked files.
- Coverage: the binary-mirror manifest covers **exactly** the
  binary set; every mirror, `binary-mirrors/MANIFEST.json`, and
  `tool/restore_binaries.py` are inside the snapshot. Every
  selected file is therefore either uploaded directly or
  reconstructed from an uploaded mirror — nothing omitted.
- Restore proof from the manifest/snapshot alone: only the
  snapshot files were copied to a fresh temp dir (no `.git`, zero
  binaries present), the copied `tool/restore_binaries.py` ran
  there, and all 40 reconstructed PNGs are byte-identical —
  SHA-256 equal to the manifest and to the originals.
- Exact totals are in `docs/phase10/UPLOAD_INVENTORY.md`, which
  lists every uploading file with its byte size, every binary
  with size + SHA-256 + mirror, and includes itself at a fixed
  point. Headline numbers are repeated in the Arabic summary.

### Exact push procedure (for the main agent, on owner's word)

1. Confirm the owner's explicit approval for the single complete
   push and the branch name (proposed `main`), plus D-24 repo
   visibility. Do not push before that word (§41).
2. In `~/workspace/quran-companion`: `git status` must be clean;
   note the Phase 10 commit SHA. Re-run
   `python3 tool/upload_rehearsal.py` — it must print PASS and
   regenerate the identical inventory (tree stays clean) and the
   NUL paths manifest at
   `~/workspace/quran-companion-snapshot-paths.txt` (outside the
   repo, NUL-terminated). If anything changed, commit first and
   repeat; never push a stale manifest.
3. Confirm the target repo state live (empty vs existing commits)
   and follow the snapshot-push procedure for that state
   (first-upload initialization may add a generated README that a
   selected README.md replaces; divergence checks for existing
   repos). The snapshot carries no deletions and no local Git
   history — say so to the owner before approval if not already
   agreed. Alternative the owner may choose instead: `git push`
   from his Windows machine, which carries history and the PNGs
   directly (guide: `docs/owner/04-أول-رفع-و-CI.md`). Final tree
   content is identical either way after step 5.
4. Push with the connector file-input route:
   `github push-files --owner HadyAbdelmonem --repo
   quran-companion --branch <approved-branch> --message
   <approved-message> --source-dir ~/workspace/quran-companion
   --paths-file ~/workspace/quran-companion-snapshot-paths.txt`
   (owner/repo/branch/message exactly as approved; re-check the
   live tool catalogue for `push_files` first).
5. After confirmed success with a full commit SHA: record the
   sync entry in the adjacent
   `~/workspace/quran-companion.muse-github-snapshot-sync.json`
   per procedure (never inside the repo). Then verify on GitHub:
   file count matches the inventory, mirrors + MANIFEST present,
   PNGs absent (expected), README renders.
6. Owner then adds `.github/workflows/ci.yml` himself from
   `docs/ci/ci.yml` (agent cannot push workflow files); CI
   restores binaries from mirrors before building and runs full
   `tool/verify.sh`, covering BLD-01 (Android SDK 37) and
   BLD-02 (macOS iOS). Watch the first run; fix only on the
   approved branch.

## Store assets

See `docs/phase10/STORE_ASSETS.md`: what exists (DS-01 store
icons 512/1024, opaque RGB), what is still missing (feature
graphic, real screenshots, privacy URL, support email, final
name/bundle IDs), and the claim-caveat rule for listings.
