#!/usr/bin/env python3
"""Synthetic tests for the reserved tafsir pipeline (TF-01).

Placeholder strings only — never real tafsir text (§38)."""

import copy
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from tafsir_pipeline import FORMAT, entries_checksum, validate  # noqa: E402


def synthetic_seed():
    entries = [
        {"surah_id": 1, "ayah_number": 1, "text": "SYNTHETIC-PLACEHOLDER-1"},
        {"surah_id": 1, "ayah_number": 2, "text": "SYNTHETIC-PLACEHOLDER-2"},
    ]
    return {
        "format": FORMAT,
        "source_id": "synthetic-source",
        "source_title": "Synthetic placeholder (not a real book)",
        "publisher": "Synthetic publisher",
        "licence_reference": "SYNTHETIC-LICENCE-REF",
        "content_version": "0.0.0-test",
        "owner_approval": "SYNTHETIC-APPROVAL-RECORD",
        "entries": entries,
        "entries_sha256": entries_checksum(entries),
    }


class TafsirPipelineTest(unittest.TestCase):
    def test_valid_synthetic_seed_passes(self):
        self.assertEqual(validate(synthetic_seed()), [])

    def test_missing_provenance_refused(self):
        for field in ("source_id", "licence_reference", "owner_approval",
                      "publisher", "content_version"):
            seed = synthetic_seed()
            del seed[field]
            self.assertTrue(validate(seed), field)

    def test_duplicate_and_out_of_range_refused(self):
        seed = synthetic_seed()
        seed["entries"].append(dict(seed["entries"][0]))
        seed["entries_sha256"] = entries_checksum(seed["entries"])
        self.assertTrue(any("duplicate" in e for e in validate(seed)))
        seed = synthetic_seed()
        seed["entries"][0]["surah_id"] = 115
        seed["entries_sha256"] = entries_checksum(seed["entries"])
        self.assertTrue(validate(seed))

    def test_tampered_text_fails_checksum(self):
        seed = copy.deepcopy(synthetic_seed())
        seed["entries"][0]["text"] = "SYNTHETIC-ALTERED"
        self.assertTrue(any("sha256" in e for e in validate(seed)))

    def test_unknown_keys_refused(self):
        seed = synthetic_seed()
        seed["surprise"] = True
        self.assertTrue(validate(seed))


if __name__ == "__main__":
    unittest.main(verbosity=2)
