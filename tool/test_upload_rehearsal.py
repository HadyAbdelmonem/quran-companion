#!/usr/bin/env python3
"""Tests for tool/upload_rehearsal.py (Phase 10, BIN-01 rehearsal)."""

import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import upload_rehearsal as ur  # noqa: E402


class SyncRecordTest(unittest.TestCase):
    def test_sync_records_excluded_at_any_depth(self):
        self.assertTrue(ur.is_sync_record("x.muse-github-snapshot-sync.json"))
        self.assertTrue(ur.is_sync_record(
            "a/b/x.muse-github-snapshot-sync.json.tmp-123"))
        self.assertFalse(ur.is_sync_record("docs/sync.json"))
        self.assertFalse(ur.is_sync_record("README.md"))


class RepoRehearsalTest(unittest.TestCase):
    def test_selection_classification_and_mirrors(self):
        rels = ur.selected_files(ur.ROOT)
        snapshot, binaries, problems = ur.classify(ur.ROOT, rels)
        self.assertEqual(problems, [])
        self.assertEqual(len(snapshot) + len(binaries), len(rels))
        self.assertLessEqual(len(snapshot), ur.MAX_FILES)
        total = sum((ur.ROOT / r).stat().st_size for r in snapshot)
        self.assertLessEqual(total, ur.MAX_BYTES)
        self.assertEqual(ur.check_mirrors(ur.ROOT, snapshot, binaries), [])
        self.assertIn("binary-mirrors/MANIFEST.json", snapshot)
        self.assertIn("tool/restore_binaries.py", snapshot)
        # 40 generated icons plus the bundled Hafs font (D-02).
        self.assertTrue(all(b.endswith((".png", ".ttf")) for b in binaries))

    def test_restore_proof_from_snapshot_alone(self):
        rels = ur.selected_files(ur.ROOT)
        snapshot, binaries, problems = ur.classify(ur.ROOT, rels)
        self.assertEqual(problems, [])
        self.assertEqual(ur.restore_proof(ur.ROOT, snapshot, binaries), [])

    def test_cli_writes_nul_manifest_outside_repo(self):
        with tempfile.TemporaryDirectory() as td:
            paths = Path(td) / "paths.txt"
            proc = subprocess.run(
                [sys.executable, "tool/upload_rehearsal.py",
                 "--no-inventory", "--paths-file", str(paths)],
                cwd=ur.ROOT, capture_output=True, text=True, timeout=300)
            self.assertEqual(proc.returncode, 0, proc.stdout + proc.stderr)
            data = paths.read_bytes()
            self.assertTrue(data.endswith(b"\x00"))
            entries = [p for p in data.split(b"\x00") if p]
            self.assertLessEqual(len(entries), ur.MAX_FILES)
            self.assertIn(b"binary-mirrors/MANIFEST.json", entries)
            self.assertFalse(any(e.endswith(b".png") for e in entries))


if __name__ == "__main__":
    unittest.main()
