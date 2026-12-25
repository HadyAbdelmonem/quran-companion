#!/usr/bin/env python3
"""Phase 7 privacy/security audit (PR-01/PR-03/PR-04/RL-02, §15/§26.2).

Offline, deterministic checks against the real files:
permissions vs allowlist, cleartext, exact-alarm, exported
components, Android backup/data-extraction rules, iOS plist +
isExcludedFromBackup wiring, network hosts in production code,
Tilawa telemetry/report wiring, analytics/ads packages in
lockfiles, secrets in tracked files, licence inventory coverage
(LC-01), and store privacy declarations vs allowlists (RL-02).

Exit non-zero on any FAIL. This proves configuration matches the
allowlists; it does NOT prove device behaviour (PR-07/RC-09 stay
DEVICE/PENDING_HUMAN).
"""
import binascii
import json
import re
import subprocess
import sys
import tomllib
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
ANDROID = "{http://schemas.android.com/apk/res/android}"
FAILURES: list[str] = []


def check(name: str, ok: bool, detail: str = "") -> None:
    print(f"{'PASS' if ok else 'FAIL'}: {name}" + (f" — {detail}" if detail else ""))
    if not ok:
        FAILURES.append(name)


def read(rel: str) -> str:
    return (ROOT / rel).read_text(errors="ignore")


def main() -> int:
    perm_allow = json.loads(read("docs/security/permissions_allowlist.json"))
    net_allow = json.loads(read("docs/security/network_allowlist.json"))

    # ---- Android manifest vs permission allowlist (PR-01) ----
    manifest = ET.parse(ROOT / "android/app/src/main/AndroidManifest.xml")
    mroot = manifest.getroot()
    perms = {
        el.get(f"{ANDROID}name")
        for el in mroot.iter("uses-permission")
    }
    allowed = {e["permission"] for e in perm_allow["android"]}
    check("PR-01 manifest permissions == allowlist", perms == allowed,
          f"manifest={sorted(perms)}")
    forbidden = [
        "SCHEDULE_EXACT_ALARM", "USE_EXACT_ALARM", "ACCESS_FINE_LOCATION",
        "ACCESS_COARSE_LOCATION", "READ_CONTACTS", "READ_CALENDAR",
        "AD_ID", "READ_EXTERNAL_STORAGE", "WRITE_EXTERNAL_STORAGE",
    ]
    check("PR-01 no exact-alarm/location/contacts/storage/ad-id",
          not any(any(f in p for f in forbidden) for p in perms))
    app = mroot.find("application")
    check("cleartext traffic explicitly off",
          app.get(f"{ANDROID}usesCleartextTraffic") == "false")
    check("allowBackup with §26.2 rules wired",
          app.get(f"{ANDROID}allowBackup") == "true"
          and app.get(f"{ANDROID}fullBackupContent") == "@xml/backup_rules"
          and app.get(f"{ANDROID}dataExtractionRules")
          == "@xml/data_extraction_rules")
    exported = {}
    for tag in ("activity", "service", "receiver", "provider"):
        for el in app.iter(tag):
            exported[el.get(f"{ANDROID}name")] = el.get(f"{ANDROID}exported")
    known_exported = {
        ".MainActivity",  # launcher
        "com.ryanheise.audioservice.AudioService",  # media browser
        "com.ryanheise.audioservice.MediaButtonReceiver",
        # Phase 9 WG-01: launcher must reach the widget provider;
        # it only renders local study numbers from app-private
        # SharedPreferences and opens MainActivity on tap.
        ".HomeWidgetProvider",
    }
    unexpected = {n for n, v in exported.items()
                  if v == "true" and n not in known_exported}
    check("exported components reviewed (launcher + audio + widget)",
          not unexpected, f"exported={exported}")

    # ---- Android backup rules (§26.2 / PR-04) ----
    required_excludes = {
        ("root", "app_flutter/recitation.db"),
        ("root", "app_flutter/recitation.db-wal"),
        ("root", "app_flutter/recitation.db-shm"),
        ("root", "app_flutter/recitation.db-journal"),
        ("file", "recordings/"), ("file", "audio/"), ("file", "models/"),
    }

    def excludes_of(el) -> set:
        return {(e.get("domain"), e.get("path")) for e in el.iter("exclude")}

    pre31 = ET.parse(ROOT / "android/app/src/main/res/xml/backup_rules.xml")
    check("PR-04 pre-API-31 backup rules exclude §26.2 set",
          required_excludes <= excludes_of(pre31.getroot()))
    der = ET.parse(
        ROOT / "android/app/src/main/res/xml/data_extraction_rules.xml")
    for section in ("cloud-backup", "device-transfer"):
        el = der.getroot().find(section)
        check(f"PR-04 data-extraction {section} excludes §26.2 set",
              el is not None and required_excludes <= excludes_of(el))

    # ---- iOS plist + backup exclusion wiring (PR-01/PR-04) ----
    plist = read("ios/Runner/Info.plist")
    check("PR-01 iOS mic purpose string present",
          "NSMicrophoneUsageDescription" in plist)
    check("PR-01 iOS background mode is audio only",
          plist.count("<string>audio</string>") == 1
          and "fetch" not in plist and "remote-notification" not in plist)
    check("PR-01 iOS no location/contacts/photo usage keys",
          not re.search(r"NS(Location|Contacts|Photo|Camera|Calendar)"
                        r"\w*UsageDescription", plist))
    swift = read("ios/Runner/AppDelegate.swift")
    dart = read("lib/core/backup_exclusion.dart")
    check("PR-04 iOS isExcludedFromBackup wired (Swift+Dart channel)",
          "isExcludedFromBackup" in swift
          and "quran_companion/backup" in swift
          and "quran_companion/backup" in dart
          and "excludeFromBackup" in swift and "excludeFromBackup" in dart)
    providers = read("lib/core/database/providers.dart")
    check("PR-04 exclusions applied at startup (openDatabases)",
          "ensureBackupExclusions" in providers)

    # ---- Network destinations (PR-03) ----
    lib_text = "\n".join(
        p.read_text(errors="ignore")
        for p in (ROOT / "lib").rglob("*.dart")
    )
    hosts = set(re.findall(r"https://([a-z0-9.-]+)", lib_text))
    check("PR-03 production https hosts subset of allowlist",
          hosts <= {d["host"] for d in net_allow["destinations"]},
          f"hosts={sorted(hosts)}")
    check("PR-03 no cleartext http:// in production code",
          "http://" not in lib_text)
    check("PR-03 allowlist destinations are exactly the two §15 hosts",
          {d["host"] for d in net_allow["destinations"]}
          == {"everyayah.com", "tilawa.dev"})
    check("Tilawa telemetry forced off in code",
          "telemetry: false" in lib_text)
    check("Tilawa problem-report never wired",
          not re.search(r"\.(sendReport|startRecording|reportProblem)\s*\("
                        r"|ProblemReport\s*\(", lib_text))

    # ---- No analytics/ads in lockfiles (PR-01) ----
    import yaml

    pub = yaml.safe_load(read("pubspec.lock"))["packages"]
    cargo = tomllib.loads(read("rust/Cargo.lock"))["package"]
    locked = set(pub) | {p["name"] for p in cargo}
    banned = re.compile(
        r"firebase|crashlytics|sentry|admob|analytics|amplitude|"
        r"mixpanel|appsflyer|adjust|segment|facebook_audience|"
        r"google_mobile_ads|posthog|matomo|telemetry", re.I)
    check("PR-01 no analytics/ads/crash packages in lockfiles",
          not [n for n in locked if banned.search(n)],
          f"{len(locked)} locked packages scanned")

    # ---- Licence inventory coverage (LC-01) ----
    licenses = read("LICENSES.md")
    missing = [n for n in sorted(locked) if f"`{n}`" not in licenses]
    check("LC-01 every locked package appears in LICENSES.md",
          not missing, f"missing={missing[:10]}")
    check("LC-01 no UNVERIFIED licence rows",
          "| UNVERIFIED" not in licenses)

    # ---- Secrets scan of tracked files ----
    tracked = subprocess.run(
        ["git", "ls-files"], cwd=ROOT, capture_output=True, text=True,
    ).stdout.splitlines()
    secret_re = re.compile(
        r"-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|"
        r"ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|"
        r"xox[baprs]-[A-Za-z0-9-]{10,}|AIza[0-9A-Za-z_-]{35}|"
        r"sk-[A-Za-z0-9]{32,}")
    bad_files, bad_names = [], []
    for rel in tracked:
        if re.search(r"\.(jks|keystore|p12|pfx|pem|key)$", rel):
            bad_names.append(rel)
        p = ROOT / rel
        if p.is_file() and p.stat().st_size < 2_000_000:
            # Base64 mirrors are text encodings of binaries (BIN-01):
            # scan the bytes they carry, not the encoding, so an
            # ordinary base64 run cannot look like a key. Nothing else
            # in a mirror ever ships; its payload does.
            if rel.startswith("binary-mirrors/") and rel.endswith(".b64"):
                try:
                    payload = binascii.a2b_base64(
                        "".join(p.read_text(errors="ignore").split())
                    )
                except (binascii.Error, ValueError):
                    payload = p.read_bytes()
                body = payload.decode("utf-8", "ignore")
            else:
                body = p.read_text(errors="ignore")
            if secret_re.search(body):
                bad_files.append(rel)
    check("no signing-key/secret files tracked", not bad_names,
          f"{bad_names}")
    check("no secret-shaped strings in tracked files", not bad_files,
          f"{bad_files} ({len(tracked)} files scanned)")

    # ---- Store privacy declarations vs allowlists (RL-02) ----
    safety_path = ROOT / "docs/release/data-safety-and-privacy-labels.md"
    policy_path = ROOT / "docs/release/privacy-policy.md"
    check("RL-02 release privacy docs exist",
          safety_path.is_file() and policy_path.is_file())
    if safety_path.is_file() and policy_path.is_file():
        safety = safety_path.read_text()
        policy = policy_path.read_text()
        for host in ("everyayah.com", "tilawa.dev"):
            check(f"RL-02 declarations name {host}",
                  host in safety and host in policy)
        for perm in sorted(allowed):
            short = perm.rsplit(".", 1)[-1]
            check(f"RL-02 declarations cover permission {short}",
                  short in safety)
        check("RL-02 no-data-collected/shared stated",
              "No data collected" in safety
              and "No data shared" in safety)
        check("RL-02 recordings-never-uploaded stated",
              "never uploaded" in policy and "never uploaded" in safety)

    print(f"== security audit: "
          f"{'FAIL ' + str(FAILURES) if FAILURES else 'PASS'} ==")
    return 1 if FAILURES else 0


if __name__ == "__main__":
    sys.exit(main())
