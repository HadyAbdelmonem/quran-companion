#!/usr/bin/env bash
# One-command verification (spec §35).
# Usage: tool/verify.sh [--up-to-phase N]
# Runs what this host supports and reports honestly what it cannot.
# Exit non-zero if any run check FAILs. Checks the host cannot run
# (e.g. iOS build without macOS, Android build without SDK) are
# reported NOT_RUN here and must be covered by CI.
set -u
cd "$(dirname "$0")/.."

UP_TO=""
if [ "${1:-}" = "--up-to-phase" ]; then UP_TO="${2:-}"; fi
echo "== Quran Companion verify (up-to-phase: ${UP_TO:-all}) =="
FAIL=0
run() {
  local name="$1"; shift
  echo "-- $name: $*"
  if "$@"; then echo "   PASS: $name"; else echo "   FAIL: $name"; FAIL=1; fi
}
skip() { echo "-- $1: NOT_RUN ($2)"; }

# Rust core (always, if cargo present)
if command -v cargo >/dev/null 2>&1; then
  run "cargo fmt" cargo fmt --manifest-path rust/Cargo.toml --all -- --check
  run "cargo clippy quran_core" cargo clippy --manifest-path rust/Cargo.toml -p quran_core --all-targets -- -D warnings
  run "cargo test quran_core" cargo test --manifest-path rust/Cargo.toml -p quran_core
else
  skip "cargo checks" "cargo not installed on this host"
fi

# Flutter / Dart
if command -v flutter >/dev/null 2>&1; then
  run "dart format" dart format --output=none --set-exit-if-changed lib test
  run "flutter analyze" flutter analyze
  run "flutter test" flutter test
else
  skip "flutter analyze/test" "flutter not installed on this host; CI/owner Windows must run"
fi

# Content pipeline + integrity (Phase 2): synthetic-fixture tests
# prove CT-04/CT-06 logic; integrity on the shipped seed reports
# BLOCKED honestly while the official dataset is absent (CT-02).
run "content pipeline tests (synthetic)" python3 tool/test_content_pipeline.py
run "adhkar seed pipeline tests (synthetic, D-16)" python3 tool/test_adhkar_seed_pipeline.py
run "content integrity" python3 tool/check_content_integrity.py
for f in LICENSES.md docs/security/permissions_allowlist.json docs/security/network_allowlist.json docs/testing/VERIFICATION_REPORT.md; do
  if [ -f "$f" ]; then echo "-- exists: $f PASS"; else echo "-- exists: $f FAIL"; FAIL=1; fi
done
python3 -c "import json; json.load(open('docs/security/permissions_allowlist.json')); json.load(open('docs/security/network_allowlist.json'))" \
  && echo "-- allowlist JSON valid PASS" || { echo "-- allowlist JSON FAIL"; FAIL=1; }

# Phase 7 hardening (§20/§35): privacy/security audit (PR-01/
# PR-03/PR-04/RL-02, secrets, LC-01 coverage) + generated licence
# inventory freshness. Runs for --up-to-phase 7 and full runs.
if [ -z "$UP_TO" ] || [ "$UP_TO" -ge 7 ] 2>/dev/null; then
  run "security/privacy audit (PR-01/PR-03/PR-04/RL-02/LC-01)" python3 tool/security_audit.py
  run "security audit tamper tests" python3 tool/test_security_audit.py
  # LC-01 classifies from local pub/cargo caches; fetch locked cargo
  # deps first so a cold CI cache does not report false staleness.
  if command -v cargo >/dev/null 2>&1; then
    run "cargo fetch (locked, for LC-01)" cargo fetch --locked --manifest-path rust/Cargo.toml
  fi
  run "licence inventory current (LC-01)" python3 tool/license_inventory.py --check
fi

# Phase 8 identity + binary mirrors (ICON-01/BIN-01): DS-01 icon
# dimensions, mirror/manifest/binary sync (fails on drift, tamper,
# or an unmirrored binary), and the icon/mirror test suite.
if [ -z "$UP_TO" ] || [ "$UP_TO" -ge 8 ] 2>/dev/null; then
  run "DS-01 icon dimensions (ICON-01)" python3 tool/generate_icons.py --check
  run "binary mirrors in sync (BIN-01)" python3 tool/restore_binaries.py --check --require-present
  run "icon + binary mirror tests (ICON-01/BIN-01)" python3 tool/test_icons_binaries.py
fi

# Phase 9 v1.1 deferred features (EX-01/WG-01/TF-01/UI-03):
# tafsir validation-only pipeline tests + English completeness
# audit. Export/import + widget data path are covered by
# flutter test (phase9_test / phase9_widget_test); Android widget
# rendering and SAF picking are DEVICE/PENDING_HUMAN (BLD-01).
if [ -z "$UP_TO" ] || [ "$UP_TO" -ge 9 ] 2>/dev/null; then
  run "tafsir pipeline tests (TF-01, validation only)" python3 tool/test_tafsir_pipeline.py
  run "English completeness audit (UI-03)" python3 tool/check_strings.py
fi

# Phase 10 release candidate + complete-upload rehearsal:
# snapshot selection/UTF-8/bounds, mirror coverage, and restore
# proof from the snapshot files alone (BIN-01). --no-inventory so
# verify never rewrites the committed inventory; the rehearsal
# tool itself regenerates it to a fixed point when run directly.
if [ -z "$UP_TO" ] || [ "$UP_TO" -ge 10 ] 2>/dev/null; then
  run "complete-upload rehearsal (BIN-01)" python3 tool/upload_rehearsal.py --no-inventory
  run "upload rehearsal tests" python3 tool/test_upload_rehearsal.py
fi

# Platform builds this host supports
# compileSdk 37 (flutter_local_notifications) needs SDK platform
# 37; without it the build cannot run on this host (§35: report
# honestly, CI/owner Windows must cover BLD-01).
SDK37=""
for d in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" "$HOME/Android/Sdk" "$HOME/toolchains/android-sdk"; do
  [ -n "$d" ] && { [ -d "$d/platforms/android-37" ] || [ -d "$d/platforms/android-37.0" ]; } && SDK37="$d"
done
if command -v flutter >/dev/null 2>&1 && [ -n "$SDK37" ]; then
  run "android debug build" flutter build apk --debug
else
  skip "android build (BLD-01) BLOCKED" "Android SDK platform 37 not on this host (compileSdk 37); CI/owner Windows must run"
fi
if [ "$(uname)" = "Darwin" ] && command -v flutter >/dev/null 2>&1; then
  run "ios no-codesign build" flutter build ios --no-codesign
else
  skip "ios build (BLD-02)" "no macOS on this host; macOS CI must run"
fi

echo "== verify done: $([ $FAIL -eq 0 ] && echo PASS || echo FAIL) =="
exit $FAIL
