#!/usr/bin/env python3
"""Pipeline tests on a SYNTHETIC fixture.

TEST ONLY: every string here is a generated placeholder
(«نص اختبار…»), never Qur'an/hadith/dhikr text, never shipped.
Run: python3 -m unittest tool.test_content_pipeline  (from repo root)
or:  python3 tool/test_content_pipeline.py
"""

import copy
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import check_content_integrity as integrity
import content_pipeline as cp

AR_DIGITS = "٠١٢٣٤٥٦٧٨٩"


def synthetic_rows():
    """TEST ONLY placeholder rows: surahs 1, 2, 9, 95, 97."""
    plan = [  # (surah, ayah_count, page, juz, hizb)
        (1, 2, 1, 1, 1),
        (2, 3, 2, 1, 1),
        (9, 2, 3, 2, 2),
        (95, 2, 4, 3, 3),
        (97, 2, 5, 3, 3),
    ]
    rows, next_id = [], 1
    for surah, count, page, juz, hizb in plan:
        for ayah in range(1, count + 1):
            rows.append({
                "id": next_id, "jozz": juz, "sora": surah,
                "sora_name_ar": f"سورة اختبار {surah}",
                "sora_name_en": f"Test Surah {surah}",
                "page": page, "line_start": 1, "line_end": 2,
                "aya_no": ayah, "hizb": hizb,
                # Placeholder + NBSP + Arabic-Indic mark, mimicking the
                # dataset's trailing ayah-number mark structurally.
                "aya_text": f"نص اختبار صفحة {page} آية {ayah}\u00a0{AR_DIGITS[ayah]}",
                "aya_text_emlaey": f"نص اختبار صفحة {page} اية {ayah}",
            })
            next_id += 1
    return rows


def synthetic_headers():
    # TEST ONLY placeholder headers; 95/97 carry a shadda (U+0651) to
    # exercise the CT-06 source-form structural check.
    return {
        2: "عنوان اختبار سورة اثنين",
        95: "عنوانّ اختبار سورة خمسة وتسعين",
        97: "عنوانّ اختبار سورة سبعة وتسعين",
    }


EXPECTED = {"surahs": 5, "ayahs": 11, "juz": 3, "hizb": 3, "pages": 5}
SPOTS = {(1, 1): 1, (97, 2): 5}


def synthetic_dataset(headers=None):
    rows, field = cp.parse_rows(synthetic_rows())
    return cp.Dataset(
        rows=rows,
        basmala_headers=synthetic_headers() if headers is None else headers,
        source_version="synthetic-test-0",
        display_field=field,
        synthetic=True,
    )


class PipelineTest(unittest.TestCase):
    def test_ct01_ct03_ct06_synthetic_validation_passes(self):
        report = cp.validate(synthetic_dataset(), EXPECTED, SPOTS)
        self.assertEqual(report["ayahs"], 11)
        self.assertEqual(report["errors"], [])

    def test_ct01_wrong_counts_fail_loudly(self):
        with self.assertRaises(cp.ContentError) as ctx:
            cp.validate(synthetic_dataset(), cp.REAL_EXPECTED, SPOTS)
        self.assertIn("CT-01", str(ctx.exception))

    def test_ct03_wrong_page_fails(self):
        with self.assertRaises(cp.ContentError) as ctx:
            cp.validate(synthetic_dataset(), EXPECTED, {(1, 1): 2})
        self.assertIn("CT-03", str(ctx.exception))

    def test_ct06_header_for_1_and_9_forbidden(self):
        for bad in (1, 9):
            headers = synthetic_headers()
            headers[bad] = "عنوان اختبار ممنوع"
            with self.assertRaises(cp.ContentError) as ctx:
                cp.validate(synthetic_dataset(headers), EXPECTED, SPOTS)
            self.assertIn("CT-06", str(ctx.exception))

    def test_ct06_missing_95_header_fails_loudly(self):
        headers = synthetic_headers()
        del headers[95]
        with self.assertRaises(cp.ContentError) as ctx:
            cp.validate(synthetic_dataset(headers), EXPECTED, SPOTS)
        self.assertIn("95", str(ctx.exception))

    def test_ct06_95_without_shadda_fails(self):
        headers = synthetic_headers()
        headers[95] = "عنوان اختبار بلا شدة"
        with self.assertRaises(cp.ContentError) as ctx:
            cp.validate(synthetic_dataset(headers), EXPECTED, SPOTS)
        self.assertIn("shadda", str(ctx.exception))

    def test_ct06_header_with_ayah_mark_fails(self):
        headers = synthetic_headers()
        headers[2] = "عنوان اختبار\u00a0٢"
        with self.assertRaises(cp.ContentError) as ctx:
            cp.validate(synthetic_dataset(headers), EXPECTED, SPOTS)
        self.assertIn("ayah-number mark", str(ctx.exception))

    def test_ct04_one_character_change_fails_integrity(self):
        ds = synthetic_dataset()
        report = cp.validate(ds, EXPECTED, SPOTS)
        seed = cp.seed_json(ds, report)
        self.assertEqual(integrity.check_seed(seed), [])
        tampered = copy.deepcopy(seed)
        text = tampered["ayahs"][0]["canonical_text"]
        tampered["ayahs"][0]["canonical_text"] = "X" + text[1:]
        errors = integrity.check_seed(tampered)
        self.assertTrue(any("hash mismatch" in e for e in errors), errors)

    def test_display_field_unicode_alias_recorded(self):
        rows = synthetic_rows()
        for r in rows:
            r["aya_text_unicode"] = r.pop("aya_text")
        _, field = cp.parse_rows(rows)
        self.assertEqual(field, "aya_text_unicode")

    def test_missing_emlaey_fails(self):
        rows = synthetic_rows()
        del rows[0]["aya_text_emlaey"]
        # DictReader-style: key absent from first row entirely.
        with self.assertRaises(cp.ContentError):
            cp.parse_rows(rows)

    def test_hizb_quarters_assignment(self):
        rows, _ = cp.parse_rows(synthetic_rows())
        for r in rows:
            r.hizb = None
        # 240 quarter starts, all at/before the fixture refs in order.
        quarters = [[1, 1]] * 4 + [[2, 1]] * 4 + [[9, 1]] * 4 + [[95, 1]] * 228
        cp.apply_hizb_quarters(rows, quarters)
        by_ref = {(r.surah, r.ayah): r.hizb for r in rows}
        self.assertEqual(by_ref[(1, 1)], 1)
        self.assertEqual(by_ref[(2, 1)], 2)
        self.assertEqual(by_ref[(9, 1)], 3)
        self.assertEqual(by_ref[(95, 1)], 60)
        with self.assertRaises(cp.ContentError):
            cp.apply_hizb_quarters(rows, [[1, 1]] * 10)

    def test_tanzil_cross_check_counts_only(self):
        ds = synthetic_dataset()
        lines = []
        for r in ds.rows:
            text = r.search_text if r.ayah != 1 else "نص مختلف للاختبار"
            lines.append(f"{r.surah}|{r.ayah}|{text}")
        diffs = cp.cross_check_tanzil(ds, "\n".join(lines))
        self.assertEqual(diffs, 5)  # one per surah, compare only

    def test_cli_synthetic_end_to_end_and_assets_refusal(self):
        with tempfile.TemporaryDirectory() as tmp:
            src = Path(tmp) / "source"
            src.mkdir()
            (src / "ayahs.json").write_text(
                json.dumps(synthetic_rows(), ensure_ascii=False), "utf-8")
            (src / "basmala_headers.json").write_text(json.dumps({
                "source": "synthetic test fixture",
                "headers": {str(k): v for k, v in synthetic_headers().items()},
            }, ensure_ascii=False), "utf-8")
            out = Path(tmp) / "seed.json"
            cmd = [sys.executable, str(Path(__file__).parent / "content_pipeline.py"),
                   "--source", str(src), "--source-version", "synthetic-test-0",
                   "--out", str(out), "--provenance-dir", str(Path(tmp) / "prov"),
                   "--synthetic-test", "--expected", json.dumps(EXPECTED),
                   "--spot-checks", json.dumps({"1:1": 1, "97:2": 5})]
            result = subprocess.run(cmd, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            seed = json.loads(out.read_text("utf-8"))
            self.assertTrue(seed["synthetic_test_only"])
            self.assertEqual(integrity.check_seed(seed), [])
            # Synthetic seed must be refused by the integrity gate path
            # used for shipped content, and by assets/ output.
            gate = subprocess.run(
                [sys.executable,
                 str(Path(__file__).parent / "check_content_integrity.py"),
                 "--seed", str(out)], capture_output=True, text=True)
            self.assertEqual(gate.returncode, 1)
            refused = subprocess.run(
                cmd[:-6] + ["--out", "assets/content/seed.json",
                            "--provenance-dir", str(Path(tmp) / "prov"),
                            "--synthetic-test", "--expected", json.dumps(EXPECTED)],
                capture_output=True, text=True)
            self.assertEqual(refused.returncode, 2)

    def test_cli_empty_source_is_blocked_loudly(self):
        with tempfile.TemporaryDirectory() as tmp:
            result = subprocess.run(
                [sys.executable, str(Path(__file__).parent / "content_pipeline.py"),
                 "--source", tmp, "--source-version", "x",
                 "--out", str(Path(tmp) / "seed.json")],
                capture_output=True, text=True)
            self.assertEqual(result.returncode, 1)
            self.assertIn("BLOCKED", result.stderr)


    def test_cycle2_malformed_rows_refused_cleanly(self):
        # Non-object rows, wrong types, booleans, floats: always a
        # clean ContentError, never a traceback type.
        for bad in (
            ["not-a-dict"],
            [dict(synthetic_rows()[0], page=True)],
            [dict(synthetic_rows()[0], page=1.5)],
            [dict(synthetic_rows()[0], aya_text=123)],
            [dict(synthetic_rows()[0], sora=115)],
            [dict(synthetic_rows()[0], jozz=31)],
        ):
            with self.assertRaises(cp.ContentError, msg=repr(bad)[:80]):
                rows, _ = cp.parse_rows(bad)
                ds = cp.Dataset(rows=rows, basmala_headers=synthetic_headers(),
                                source_version="test", display_field="aya_text",
                                synthetic=True)
                cp.validate(ds, expected=EXPECTED, spot_checks={})

    def test_cycle2_range_and_header_extras_refused(self):
        rows, _ = cp.parse_rows(synthetic_rows())
        headers = synthetic_headers()
        headers[115] = "عنوان اختبار زائد"
        ds = cp.Dataset(rows=rows, basmala_headers=headers,
                        source_version="test", display_field="aya_text",
                        synthetic=True)
        with self.assertRaises(cp.ContentError):
            cp.validate(ds, expected=EXPECTED, spot_checks={})
        # line_start after line_end
        bad = synthetic_rows()
        bad[0]["line_start"], bad[0]["line_end"] = 9, 2
        rows, _ = cp.parse_rows(bad)
        ds = cp.Dataset(rows=rows, basmala_headers=synthetic_headers(),
                        source_version="test", display_field="aya_text",
                        synthetic=True)
        with self.assertRaises(cp.ContentError):
            cp.validate(ds, expected=EXPECTED, spot_checks={})

    def test_cycle2_malformed_source_files_refused_cleanly(self):
        import tempfile
        cases = {
            "truncated.json": b'{"ayahs": [',
            "rows.json": b'[1, 2, 3]',
            "basmala_headers.json": b'{"source": "x", "headers": {"abc": "y"}}',
        }
        for name, blob in cases.items():
            with tempfile.TemporaryDirectory() as tmp:
                Path(tmp, name).write_bytes(blob)
                # A valid companion file so the malformed one is reached.
                if name != "basmala_headers.json":
                    Path(tmp, "basmala_headers.json").write_text(
                        json.dumps({"source": "test", "headers": {"2": "عنوان اختبار"}}),
                        encoding="utf-8")
                else:
                    Path(tmp, "rows.json").write_text(
                        json.dumps(synthetic_rows()), encoding="utf-8")
                with self.assertRaises(cp.ContentError, msg=name):
                    raw, _, _ = cp.load_source_dir(Path(tmp))
                    cp.parse_rows(raw)

    def test_cycle2_hizb_quarters_malformed_refused(self):
        rows, _ = cp.parse_rows(synthetic_rows())
        good = [[1, 1]] + [[2, a] for a in range(1, 240)]
        for bad in (
            [[0, 1]] + good[1:],            # surah out of range
            [[1, 0]] + good[1:],            # ayah out of range
            [["1", 1]] + good[1:],          # wrong type
            [[1]] + good[1:],               # wrong arity
            [[1.5, 1]] + good[1:],          # float
        ):
            with self.assertRaises(cp.ContentError, msg=repr(bad[0])):
                cp.apply_hizb_quarters(copy.deepcopy(rows), bad)

    def test_cycle2_tanzil_malformed_lines_ignored(self):
        rows, _ = cp.parse_rows(synthetic_rows())
        ds = cp.Dataset(rows=rows, basmala_headers=synthetic_headers(),
                        source_version="test", display_field="aya_text",
                        synthetic=True)
        # Non-numeric ayah field must not crash the cross-check.
        diffs = cp.cross_check_tanzil(ds, "1|x|نص اختبار\n1|1|نص مختلف\n")
        self.assertEqual(diffs, 1)


if __name__ == "__main__":
    unittest.main(verbosity=2)
