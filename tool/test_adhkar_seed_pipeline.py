#!/usr/bin/env python3
"""Adhkar seed pipeline tests (D-16/AD-02) on SYNTHETIC references.

TEST ONLY: every reference/source string here is a labelled
placeholder («مرجع اختبار…»), never a real dhikr reference, count
or text, and never shipped. Run: python3 tool/test_adhkar_seed_pipeline.py
"""

import copy
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import adhkar_seed_pipeline as asp


def synthetic_seed():
    return {
        "format": asp.FORMAT,
        "version": "test-1",
        "source": "مصدر اختبار اصطناعي — TEST ONLY",
        "licence": "ترخيص اختبار — TEST ONLY",
        "reviewed_by": "مراجع اختبار — TEST ONLY",
        "synthetic_test_only": True,
        "entries": [
            {
                "surah_id": 1,
                "start_ayah": 1,
                "end_ayah": 2,
                "repeat_count": 3,
                "category": "morning",
                "source_reference": "مرجع اختبار ١ — TEST ONLY",
            },
            {
                "surah_id": 2,
                "start_ayah": 1,
                "end_ayah": 1,
                "repeat_count": 1,
                "category": "sleep",
                "source_reference": "مرجع اختبار ٢ — TEST ONLY",
            },
        ],
    }


class AdhkarSeedPipelineTest(unittest.TestCase):
    def test_valid_synthetic_seed_and_provenance(self):
        seed = asp.validate_seed(synthetic_seed(), ayah_counts={1: 7, 2: 286})
        self.assertEqual(len(seed["entries"]), 2)
        report = asp.provenance_report(seed)
        self.assertEqual(report["by_category"], {"morning": 1, "sleep": 1})
        self.assertEqual(len(report["entries_sha256"]), 64)
        self.assertTrue(report["synthetic_test_only"])

    def test_missing_provenance_refused(self):
        for key in ("version", "source", "licence", "reviewed_by"):
            doc = synthetic_seed()
            del doc[key]
            with self.assertRaises(asp.SeedRefused, msg=key):
                asp.validate_seed(doc)

    def test_embedded_text_refused(self):
        for field in ("arabic_text", "text", "translation", "hadith"):
            doc = synthetic_seed()
            doc["entries"][0][field] = "نص اختبار — TEST ONLY"
            with self.assertRaises(asp.SeedRefused, msg=field):
                asp.validate_seed(doc)

    def test_missing_source_reference_refused_ad02(self):
        doc = synthetic_seed()
        doc["entries"][0]["source_reference"] = "  "
        with self.assertRaises(asp.SeedRefused):
            asp.validate_seed(doc)

    def test_bad_ranges_and_category_refused(self):
        cases = [
            {"surah_id": 115},
            {"start_ayah": 3, "end_ayah": 2},
            {"repeat_count": 0},
            {"repeat_count": 1001},
            {"category": "unknown"},
        ]
        for change in cases:
            doc = synthetic_seed()
            doc["entries"][0].update(change)
            with self.assertRaises(asp.SeedRefused, msg=str(change)):
                asp.validate_seed(doc)

    def test_reference_beyond_ayah_count_refused(self):
        doc = synthetic_seed()
        doc["entries"][0]["end_ayah"] = 8
        with self.assertRaises(asp.SeedRefused):
            asp.validate_seed(doc, ayah_counts={1: 7})

    def test_cli_refuses_synthetic_seed(self):
        import json
        import tempfile

        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "seed.json"
            path.write_text(json.dumps(synthetic_seed()), encoding="utf-8")
            self.assertEqual(asp.main([str(path)]), 1)

    def test_unknown_entry_field_refused(self):
        doc = copy.deepcopy(synthetic_seed())
        doc["entries"][0]["grade"] = "اختبار"
        with self.assertRaises(asp.SeedRefused):
            asp.validate_seed(doc)


    def test_after_fajr_maghrib_category_accepted(self):
        # Owner decision 25 Dec 2026: the three Quls are three times
        # after Fajr and Maghrib, once after the other prayers. The
        # count is carried by a dedicated category because the seed
        # has no per-item label field.
        doc = synthetic_seed()
        doc["entries"][0]["category"] = "after_fajr_maghrib"
        seed = asp.validate_seed(doc)
        self.assertEqual(seed["entries"][0]["category"], "after_fajr_maghrib")

    def test_cycle2_duplicates_and_huge_refused(self):
        doc = synthetic_seed()
        doc["entries"].append(dict(doc["entries"][0]))
        with self.assertRaises(asp.SeedRefused):
            asp.validate_seed(doc)
        doc = synthetic_seed()
        doc["entries"][0]["end_ayah"] = 10 ** 9
        with self.assertRaises(asp.SeedRefused):
            asp.validate_seed(doc)
        doc = synthetic_seed()
        doc["entries"] = [dict(doc["entries"][0], start_ayah=1, end_ayah=1)
                          for _ in range(10001)]
        with self.assertRaises(asp.SeedRefused):
            asp.validate_seed(doc)

    def test_cycle2_malformed_ayah_counts_refused(self):
        for bad_counts in ([1, 2], {"1": "seven"}, {1: True}, {1: -3}):
            with self.assertRaises(asp.SeedRefused, msg=repr(bad_counts)):
                asp.validate_seed(synthetic_seed(), ayah_counts=bad_counts)


if __name__ == "__main__":
    unittest.main()
