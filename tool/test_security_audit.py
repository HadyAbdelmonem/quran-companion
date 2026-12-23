#!/usr/bin/env python3
"""Tamper tests for tool/security_audit.py (Phase 7).

Copies the tracked tree to a temp dir, then proves the audit
FAILs when: an exact-alarm permission appears, cleartext is
enabled, a backup exclusion is removed, a secret-shaped string
is committed, or an analytics package enters the lockfile.
The untampered tree must PASS. Run: python3 tool/test_security_audit.py
"""
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AUDIT = ROOT / "tool" / "security_audit.py"


def copy_tree(dst: Path) -> None:
    tracked = subprocess.run(
        ["git", "ls-files", "-z"], cwd=ROOT,
        capture_output=True, check=True,
    ).stdout.decode().split("\0")
    # Include Phase 7 files not yet committed.
    extra = [
        "docs/release/privacy-policy.md",
        "docs/release/data-safety-and-privacy-labels.md",
        "lib/core/backup_exclusion.dart",
        "tool/security_audit.py",
    ]
    for rel in [t for t in tracked if t] + extra:
        src = ROOT / rel
        if src.is_file():
            target = dst / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src, target)
    subprocess.run(["git", "init", "-q"], cwd=dst, check=True)
    subprocess.run(["git", "add", "-A"], cwd=dst, check=True)


def run_audit(root: Path) -> subprocess.CompletedProcess:
    return subprocess.run(
        [sys.executable, str(AUDIT), str(root)],
        capture_output=True, text=True,
    )


class SecurityAuditTamperTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        copy_tree(self.root)

    def tearDown(self):
        self.tmp.cleanup()

    def tamper(self, rel: str, old: str, new: str) -> None:
        p = self.root / rel
        text = p.read_text()
        self.assertIn(old, text)
        p.write_text(text.replace(old, new, 1))
        subprocess.run(["git", "add", "-A"], cwd=self.root, check=True)

    def test_untampered_passes(self):
        r = run_audit(self.root)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)

    def test_exact_alarm_permission_fails(self):
        self.tamper(
            "android/app/src/main/AndroidManifest.xml",
            '<uses-permission android:name="android.permission.INTERNET"/>',
            '<uses-permission android:name="android.permission.INTERNET"/>\n'
            '    <uses-permission '
            'android:name="android.permission.SCHEDULE_EXACT_ALARM"/>',
        )
        self.assertNotEqual(run_audit(self.root).returncode, 0)

    def test_cleartext_enabled_fails(self):
        self.tamper(
            "android/app/src/main/AndroidManifest.xml",
            'android:usesCleartextTraffic="false"',
            'android:usesCleartextTraffic="true"',
        )
        self.assertNotEqual(run_audit(self.root).returncode, 0)

    def test_backup_exclusion_removed_fails(self):
        self.tamper(
            "android/app/src/main/res/xml/data_extraction_rules.xml",
            '<exclude domain="root" path="app_flutter/recitation.db"/>',
            "",
        )
        self.assertNotEqual(run_audit(self.root).returncode, 0)

    def test_secret_string_fails(self):
        fake = "ghp_" + "A" * 36  # synthetic, not a real token
        p = self.root / "docs" / "tamper-secret.md"
        p.write_text(fake)
        subprocess.run(["git", "add", "-A"], cwd=self.root, check=True)
        self.assertNotEqual(run_audit(self.root).returncode, 0)

    def test_analytics_package_fails(self):
        self.tamper(
            "pubspec.lock",
            "  async:\n",
            "  firebase_analytics:\n"
            "    dependency: transitive\n"
            "    description:\n"
            "      name: firebase_analytics\n"
            "      sha256: \"00\"\n"
            "      url: \"https://pub.dev\"\n"
            "    source: hosted\n"
            "    version: \"0.0.1\"\n"
            "  async:\n",
        )
        self.assertNotEqual(run_audit(self.root).returncode, 0)


if __name__ == "__main__":
    unittest.main(verbosity=2)
