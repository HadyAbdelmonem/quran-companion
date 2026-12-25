#!/usr/bin/env python3
"""Qur'an content seed pipeline (spec v4.1 §5, §26.1, §39, §44).

Ingests the OWNER-SUPPLIED official archive (extracted files placed in
``data/source/``), validates it, and emits a seeded-content JSON plus a
provenance report. It never downloads anything and never substitutes a
different text source: without the official archive it fails loudly
(CT-02 BLOCKED, see docs/phase0/CONTENT_SOURCE.md).

Expected source files (Phase 0 findings, CONTENT_SOURCE.md §2.2 — Hafs
developer dataset field names; a newer official version must be
re-checked field by field before use):

* ayah rows in CSV or JSON with fields:
  ``id``, ``jozz`` (juz 1-30), ``sora``/``sora_no``/``sura_no`` (1-114),
  ``sora_name_ar``/``sura_name_ar``, ``sora_name_en``/``sura_name_en``,
  ``page`` (1-604),
  ``line_start``/``line_end`` (1-15), ``aya_no``,
  ``aya_text`` (display text; D-02 calls it ``aya_text_unicode`` —
  either name is accepted and the mapping is recorded, never renamed
  silently), ``aya_text_emlaey`` (search text, §31).
  The dataset has NO hizb field, so hizb boundaries come from Tanzil
  metadata (D-02) supplied as ``--tanzil-metadata`` JSON:
  ``{"hizb_quarters": [[surah, ayah], ...]}`` with 240 quarter starts
  in Mushaf order (or rows may carry an explicit ``hizb`` field).
* ``basmala_headers.json``: per-surah header strings taken from a
  source compatible with the dataset font (§26.1), shaped
  ``{"source": "...", "headers": {"2": "...", ..., "95": "..."}}``.
  Headers for surahs 1 and 9 must be ABSENT; the other 112 must be
  present, must not carry an ayah-number mark, and surahs 95/97 must
  be the source form (shadda on the ba — checked structurally for
  U+0651; the exact glyphs still get the HUMAN check CT-05/CT-06).
  Copying 1:1 to every surah is forbidden and cannot pass the 95/97
  check unless the source form really is supplied.

Tanzil text (``--tanzil-text``, ``surah|ayah|text`` lines) is a
cross-check ONLY (§44): differences are counted and reported, never
displayed, never auto-corrected from Tanzil.

Validation (CT-01/CT-03/CT-06): 114 surahs, 6,236 ayahs, 30 juz,
60 hizb, 604 pages; page spot checks; basmala rules. Per-ayah and
dataset SHA-256 are computed over the canonical display text exactly
as stored (UTF-8, no normalization — §5.3).

The ``--synthetic-test`` mode exists ONLY so the validation logic can
be exercised on generated non-Qur'anic placeholder strings in tests.
It refuses to write into ``assets/`` and stamps every output
``TEST ONLY — SYNTHETIC, NOT QUR'AN TEXT``.
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
import re
import sys
import zipfile
from dataclasses import dataclass, field
from pathlib import Path

REAL_EXPECTED = {"surahs": 114, "ayahs": 6236, "juz": 30, "hizb": 60, "pages": 604}
# CT-03 page mapping spot checks: (surah, ayah) -> page.
REAL_SPOT_CHECKS = {
    (1, 1): 1, (2, 1): 2, (2, 255): 42, (18, 1): 293,
    (36, 1): 440, (67, 1): 562, (78, 1): 582, (114, 6): 604,
}
SHADDA = "\u0651"
# Trailing ayah-number mark: optional NBSP/space + Arabic-Indic or
# Western digits at end of string (dataset appends NBSP + digits).
AYAH_MARK_RE = re.compile(r"[\u00a0\s]*[\u0660-\u0669\u06f0-\u06f90-9]+\s*$")


class ContentError(Exception):
    """Validation failure — always loud, never patched by hand."""


@dataclass
class AyahRow:
    id: int
    surah: int
    ayah: int
    canonical_text: str
    search_text: str  # aya_text_emlaey, indexed after §31 normalization
    juz: int
    hizb: int | None
    page: int
    line_start: int | None
    line_end: int | None
    surah_name_ar: str
    surah_name_en: str

    @property
    def content_hash(self) -> str:
        return hashlib.sha256(self.canonical_text.encode("utf-8")).hexdigest()


@dataclass
class Dataset:
    rows: list[AyahRow]
    basmala_headers: dict[int, str]
    source_version: str
    display_field: str  # 'aya_text' or 'aya_text_unicode' as found
    synthetic: bool = False
    tanzil_diff_count: int | None = None
    warnings: list[str] = field(default_factory=list)

    @property
    def dataset_hash(self) -> str:
        h = hashlib.sha256()
        for r in sorted(self.rows, key=lambda r: r.id):
            h.update(r.content_hash.encode("ascii"))
            h.update(b"\n")
        for surah in sorted(self.basmala_headers):
            h.update(f"header:{surah}:".encode("ascii"))
            h.update(
                hashlib.sha256(
                    self.basmala_headers[surah].encode("utf-8")
                ).hexdigest().encode("ascii")
            )
            h.update(b"\n")
        return h.hexdigest()


def _int(value, name: str, row_no: int) -> int:
    # Strict (Cycle 2): booleans and floats are not integers here,
    # however Python would coerce them.
    if isinstance(value, bool) or isinstance(value, float):
        raise ContentError(f"row {row_no}: field {name!r} not an integer: {value!r}")
    try:
        return int(str(value).strip())
    except (TypeError, ValueError):
        raise ContentError(f"row {row_no}: field {name!r} not an integer: {value!r}")


def parse_rows(raw_rows: list[dict]) -> tuple[list[AyahRow], str]:
    if not raw_rows:
        raise ContentError("no ayah rows in source")
    if len(raw_rows) > 20000:
        raise ContentError(
            f"{len(raw_rows)} ayah rows beyond the structural cap (6236 expected)"
        )
    for i, raw in enumerate(raw_rows, start=1):
        if not isinstance(raw, dict):
            raise ContentError(f"row {i}: not an object: {raw!r:.80}")
    keys = set(raw_rows[0].keys())
    if "aya_text_unicode" in keys:
        display_field = "aya_text_unicode"
    elif "aya_text" in keys:
        display_field = "aya_text"
    else:
        raise ContentError(
            "display text field missing: expected 'aya_text' (v18) or "
            "'aya_text_unicode' (D-02); found " + ", ".join(sorted(keys))
        )
    for required in ("aya_text_emlaey", "page", "aya_no"):
        if required not in keys:
            raise ContentError(f"required field {required!r} missing")
    if not ({"sora", "sora_no", "sura_no", "surah"} & keys):
        raise ContentError(
            "surah field missing: expected 'sora'/'sora_no'/'sura_no'"
        )
    if not ({"jozz", "juz"} & keys):
        raise ContentError("juz field missing: expected 'jozz'")

    rows: list[AyahRow] = []
    for i, raw in enumerate(raw_rows, start=1):
        def get(*names, default=None):
            for n in names:
                if n in raw and raw[n] not in (None, ""):
                    return raw[n]
            return default

        canonical = get(display_field)
        emlaey = get("aya_text_emlaey")
        if not isinstance(canonical, str) or not canonical.strip():
            raise ContentError(f"row {i}: display text must be non-empty text")
        if not isinstance(emlaey, str) or not emlaey.strip():
            raise ContentError(f"row {i}: aya_text_emlaey must be non-empty text")
        rows.append(
            AyahRow(
                id=_int(get("id", default=i), "id", i),
                surah=_int(
                    get("sora", "sora_no", "sura_no", "surah"), "sora", i
                ),
                ayah=_int(get("aya_no", "ayah"), "aya_no", i),
                canonical_text=str(canonical),
                search_text=str(emlaey),
                juz=_int(get("jozz", "juz"), "jozz", i),
                hizb=_int(raw["hizb"], "hizb", i) if raw.get("hizb") not in (None, "") else None,
                page=_int(get("page"), "page", i),
                line_start=_int(raw["line_start"], "line_start", i) if raw.get("line_start") not in (None, "") else None,
                line_end=_int(raw["line_end"], "line_end", i) if raw.get("line_end") not in (None, "") else None,
                surah_name_ar=str(
                    get("sora_name_ar", "sura_name_ar", default="") or ""
                ),
                surah_name_en=str(
                    get("sora_name_en", "sura_name_en", default="") or ""
                ),
            )
        )
    return rows, display_field


def apply_hizb_quarters(rows: list[AyahRow], quarters: list[list[int]]) -> None:
    """Assign hizb_number from 240 hizb-quarter starts (Tanzil metadata).

    Quarter q (1..240) belongs to hizb ceil(q/4). Each ayah takes the
    hizb of the latest quarter start at or before it in Mushaf order.
    """
    if len(quarters) != 240:
        raise ContentError(
            f"hizb-quarter metadata must have 240 starts, got {len(quarters)}"
        )
    starts = []
    for q in quarters:
        if (
            not isinstance(q, (list, tuple))
            or len(q) != 2
            or any(isinstance(v, bool) or not isinstance(v, int) for v in q)
        ):
            raise ContentError(f"hizb-quarter start malformed: {q!r:.80}")
        surah, ayah = q
        if not (1 <= surah <= 114 and 1 <= ayah <= 286):
            raise ContentError(f"hizb-quarter start out of range: {q!r}")
        starts.append((surah, ayah))
    if starts != sorted(starts):
        raise ContentError("hizb-quarter starts are not in Mushaf order")
    idx = 0
    for r in sorted(rows, key=lambda r: (r.surah, r.ayah)):
        while idx + 1 < len(starts) and starts[idx + 1] <= (r.surah, r.ayah):
            idx += 1
        if (r.surah, r.ayah) < starts[0]:
            raise ContentError("first hizb quarter starts after first ayah")
        r.hizb = idx // 4 + 1


def validate(
    ds: Dataset,
    expected: dict = REAL_EXPECTED,
    spot_checks: dict = REAL_SPOT_CHECKS,
) -> dict:
    """Run CT-01/CT-03/CT-06 + structural checks. Returns a report dict."""
    rows = ds.rows
    errors: list[str] = []

    surahs = sorted({r.surah for r in rows})
    report = {
        "surahs": len(surahs),
        "ayahs": len(rows),
        "juz": len({r.juz for r in rows}),
        "hizb": len({r.hizb for r in rows if r.hizb is not None}),
        "pages": len({r.page for r in rows}),
        "expected": expected,
    }
    for key in ("surahs", "ayahs", "juz", "hizb", "pages"):
        if report[key] != expected[key]:
            errors.append(f"CT-01: {key}={report[key]}, expected {expected[key]}")

    # Ordering / duplicates / ranges.
    ids = [r.id for r in rows]
    if len(set(ids)) != len(ids):
        errors.append("duplicate ayah id values")
    refs = [(r.surah, r.ayah) for r in rows]
    if len(set(refs)) != len(refs):
        errors.append("duplicate (surah, ayah) references")
    if refs != sorted(refs):
        errors.append("ayah rows are not in Mushaf order")
    for r in rows:
        if not (1 <= r.page <= expected["pages"]):
            errors.append(f"{r.surah}:{r.ayah} page {r.page} out of range")
            break
    # Structural ranges (Cycle 2): distinct-count checks alone would
    # accept juz {2..31} or surahs {2..115}.
    for r in rows:
        if not (1 <= r.surah <= 114 and 1 <= r.ayah <= 286):
            errors.append(f"ayah ref {r.surah}:{r.ayah} out of range")
            break
        if not (1 <= r.juz <= 30):
            errors.append(f"{r.surah}:{r.ayah} juz {r.juz} out of range")
            break
        if r.hizb is not None and not (1 <= r.hizb <= 60):
            errors.append(f"{r.surah}:{r.ayah} hizb {r.hizb} out of range")
            break
        if r.id < 1:
            errors.append(f"{r.surah}:{r.ayah} id {r.id} out of range")
            break
        if (
            r.line_start is not None
            and r.line_end is not None
            and r.line_start > r.line_end
        ):
            errors.append(
                f"{r.surah}:{r.ayah} line_start {r.line_start} after "
                f"line_end {r.line_end}"
            )
            break
    for r in rows:
        if r.hizb is None:
            errors.append(
                "hizb missing: dataset has no hizb field — supply Tanzil "
                "metadata via --tanzil-metadata (D-02)"
            )
            break
    # Per-surah ayah numbering starts at 1 and is contiguous.
    by_surah: dict[int, list[int]] = {}
    for r in rows:
        by_surah.setdefault(r.surah, []).append(r.ayah)
    for s, ayahs in by_surah.items():
        if ayahs != list(range(1, len(ayahs) + 1)):
            errors.append(f"surah {s}: ayah numbers not contiguous from 1")
    # Page/juz monotonic non-decreasing in Mushaf order.
    for attr in ("page", "juz"):
        vals = [getattr(r, attr) for r in rows]
        if vals != sorted(vals):
            errors.append(f"{attr} is not monotonic in Mushaf order")
    for r in rows:
        for line in (r.line_start, r.line_end):
            if line is not None and not (1 <= line <= 15):
                errors.append(f"{r.surah}:{r.ayah} line {line} outside 1..15")
                break

    # CT-03 page spot checks.
    page_of = {(r.surah, r.ayah): r.page for r in rows}
    report["spot_checks"] = {}
    for (s, a), page in spot_checks.items():
        actual = page_of.get((s, a))
        report["spot_checks"][f"{s}:{a}"] = {"expected": page, "actual": actual}
        if actual != page:
            errors.append(
                f"CT-03: {s}:{a} on page {actual}, expected {page} "
                "(investigate; never patch by hand)"
            )

    # CT-06 basmala headers (§26.1).
    headers = ds.basmala_headers
    if not ds.synthetic:
        want = set(range(1, 115)) - {1, 9}
    else:
        want = set(surahs) - {1, 9}
    if 1 in headers:
        errors.append("CT-06: surah 1 must have NO basmala header (it is ayah 1:1)")
    if 9 in headers:
        errors.append("CT-06: surah 9 must have NO basmala header")
    extra = sorted(set(headers) - want - {1, 9})
    if extra:
        errors.append(
            "CT-06: basmala header for unknown surahs "
            + ", ".join(map(str, extra[:10]))
        )
    missing = sorted(want - set(headers))
    if missing:
        errors.append(
            "CT-06: basmala header missing for surahs "
            + ", ".join(map(str, missing[:10]))
            + ("…" if len(missing) > 10 else "")
            + " — source-form headers are required (§26.1); copying 1:1 "
            "is forbidden, esp. surahs 95/97"
        )
    for s in (95, 97):
        if s in want:
            if s not in headers:
                errors.append(f"CT-06: surah {s} header absent (source form required)")
            elif SHADDA not in headers[s]:
                errors.append(
                    f"CT-06: surah {s} header lacks the shadda (U+0651) of "
                    "the source form — a copied 1:1 header is not acceptable"
                )
    for s, text in headers.items():
        if not text.strip():
            errors.append(f"CT-06: surah {s} header is empty")
        elif AYAH_MARK_RE.search(text.strip()) and text.strip()[-1].isdigit() is False and any(
            ch in text for ch in "\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669"
        ):
            errors.append(f"CT-06: surah {s} header carries an ayah-number mark")
        elif re.search(r"[\u00a0 ][\u0660-\u0669]+$", text.strip()):
            errors.append(f"CT-06: surah {s} header carries an ayah-number mark")

    report["errors"] = errors
    report["dataset_sha256"] = ds.dataset_hash
    report["display_field"] = ds.display_field
    report["source_version"] = ds.source_version
    report["synthetic"] = ds.synthetic
    if errors:
        raise ContentError("\n".join(errors))
    return report


def cross_check_tanzil(ds: Dataset, tanzil_text: str) -> int:
    """Compare-only hook (§44): count refs whose imlaei text differs.

    Tanzil text is never emitted or displayed; only the count and the
    differing references are reported for investigation.
    """
    theirs: dict[tuple[int, int], str] = {}
    for line in tanzil_text.splitlines():
        parts = line.strip().split("|", 2)
        if len(parts) == 3 and parts[0].isdigit() and parts[1].isdigit():
            theirs[(int(parts[0]), int(parts[1]))] = parts[2]
    diffs = 0
    for r in ds.rows:
        other = theirs.get((r.surah, r.ayah))
        if other is not None and other.strip() != r.search_text.strip():
            diffs += 1
    ds.tanzil_diff_count = diffs
    return diffs


def seed_json(ds: Dataset, report: dict) -> dict:
    surah_rows: dict[int, dict] = {}
    for r in ds.rows:
        entry = surah_rows.setdefault(
            r.surah,
            {
                "id": r.surah,
                "name_ar": r.surah_name_ar,
                "name_transliteration": r.surah_name_en,
                # Revelation type is not in the v18 fields; left empty
                # until a verified metadata source supplies it. The UI
                # hides it when empty — never guessed.
                "revelation_type": "",
                "ayah_count": 0,
                "source_version": ds.source_version,
            },
        )
        entry["ayah_count"] += 1
    pages: dict[int, dict] = {}
    for r in ds.rows:
        p = pages.setdefault(
            r.page,
            {
                "page_number": r.page,
                "first_ayah_id": r.id,
                "last_ayah_id": r.id,
                "layout_asset_reference": None,
                "edition_id": ds.source_version,
            },
        )
        p["first_ayah_id"] = min(p["first_ayah_id"], r.id)
        p["last_ayah_id"] = max(p["last_ayah_id"], r.id)
    return {
        "format": "quran-companion-seed/1",
        "synthetic_test_only": ds.synthetic,
        "source_version": ds.source_version,
        "display_field_mapping": f"{ds.display_field} (source) -> canonical_text",
        "dataset_sha256": ds.dataset_hash,
        "counts": {k: report[k] for k in ("surahs", "ayahs", "juz", "hizb", "pages")},
        "surahs": [surah_rows[s] for s in sorted(surah_rows)],
        "ayahs": [
            {
                "id": r.id,
                "surah_id": r.surah,
                "ayah_number": r.ayah,
                "canonical_text": r.canonical_text,
                "search_text": r.search_text,
                "juz_number": r.juz,
                "hizb_number": r.hizb,
                "page_number": r.page,
                "line_start": r.line_start,
                "line_end": r.line_end,
                "content_hash": r.content_hash,
            }
            for r in ds.rows
        ],
        "mushaf_pages": [pages[p] for p in sorted(pages)],
        "basmala_headers": [
            {
                "surah_id": s,
                "header_text": ds.basmala_headers[s],
                "source_version": ds.source_version,
                "content_hash": hashlib.sha256(
                    ds.basmala_headers[s].encode("utf-8")
                ).hexdigest(),
            }
            for s in sorted(ds.basmala_headers)
        ],
    }


def provenance_markdown(ds: Dataset, report: dict) -> str:
    label = (
        "\n> **TEST ONLY — SYNTHETIC PLACEHOLDER STRINGS, NOT QUR'AN TEXT.**\n"
        if ds.synthetic
        else ""
    )
    spots = "\n".join(
        f"| {ref} | {v['expected']} | {v['actual']} |"
        for ref, v in report["spot_checks"].items()
    )
    tanzil = (
        f"Tanzil cross-check (compare only): {ds.tanzil_diff_count} differing "
        "references (investigate; never auto-correct from Tanzil)."
        if ds.tanzil_diff_count is not None
        else "Tanzil cross-check: not run (no --tanzil-text supplied)."
    )
    return f"""# Content provenance report
{label}
- Source version: `{ds.source_version}`
- Display field mapping: `{ds.display_field}` (source) → `canonical_text`
  (recorded explicitly; D-02 names `aya_text_unicode`, v18 files use
  `aya_text` — see docs/phase0/CONTENT_SOURCE.md §2.2)
- Dataset SHA-256: `{ds.dataset_hash}`
- Counts: {report['surahs']} surahs, {report['ayahs']} ayahs,
  {report['juz']} juz, {report['hizb']} hizb, {report['pages']} pages
  (CT-01 expected {report['expected']})
- Basmala headers: {len(ds.basmala_headers)} supplied from source form;
  none for surahs 1 and 9; 95/97 shadda form checked (CT-06)
- {tanzil}
- Per-ayah SHA-256 values are in the seed JSON (`content_hash`);
  altering one character makes `tool/check_content_integrity.py` fail
  (CT-04).

## CT-03 page spot checks

| Ref | Expected page | Actual page |
|---|---|---|
{spots}
"""


def load_source_dir(source: Path) -> tuple[list[dict], dict[int, str], str]:
    """Find ayah rows + basmala headers in an extracted archive dir/zip."""
    files: dict[str, bytes] = {}
    # Bounded ingest (Cycle 2): a hostile/corrupt archive must not
    # exhaust memory (zip bombs, giant files).
    max_total = 256 * 1024 * 1024
    total = 0

    def _add(name: str, blob: bytes) -> None:
        nonlocal total
        total += len(blob)
        if total > max_total:
            raise ContentError("source archive beyond the 256 MiB ingest cap")
        files[name] = blob

    try:
        if source.is_file() and source.suffix.lower() == ".zip":
            with zipfile.ZipFile(source) as zf:
                for info in zf.infolist():
                    if info.is_dir():
                        continue
                    if info.file_size > max_total:
                        raise ContentError(
                            f"{info.filename} beyond the ingest cap"
                        )
                    _add(Path(info.filename).name, zf.read(info.filename))
        elif source.is_dir():
            for p in sorted(source.rglob("*")):
                if p.is_file():
                    _add(p.name, p.read_bytes())
        elif source.is_file():
            _add(source.name, source.read_bytes())
    except ContentError:
        raise
    except (OSError, zipfile.BadZipFile, RuntimeError) as e:
        raise ContentError(f"cannot read source archive {source}: {e}")
    if not files:
        raise ContentError(
            f"no source files in {source} — CT-02 BLOCKED: the owner must "
            "place the official archive in data/source/ (see "
            "docs/phase0/CONTENT_SOURCE.md); no substitute source is used"
        )

    raw_rows: list[dict] | None = None
    headers: dict[int, str] | None = None
    header_source = ""
    for name, blob in files.items():
        lower = name.lower()
        try:
            if lower == "basmala_headers.json":
                doc = json.loads(blob.decode("utf-8-sig"))
                if not isinstance(doc, dict) or not isinstance(
                    doc.get("headers"), dict
                ):
                    raise ContentError(
                        "basmala_headers.json must be an object with a "
                        '"headers" object'
                    )
                header_source = str(doc.get("source", ""))
                headers = {}
                for k, v in doc["headers"].items():
                    try:
                        surah_id = int(k)
                    except (TypeError, ValueError):
                        raise ContentError(
                            f"basmala header key not a surah number: {k!r}"
                        )
                    if not isinstance(v, str):
                        raise ContentError(
                            f"basmala header for surah {k} must be text"
                        )
                    headers[surah_id] = v
            elif lower.endswith(".csv") and raw_rows is None:
                text = blob.decode("utf-8-sig")
                raw_rows = list(csv.DictReader(io.StringIO(text)))
            elif lower.endswith(".json") and raw_rows is None:
                doc = json.loads(blob.decode("utf-8-sig"))
                if isinstance(doc, list):
                    raw_rows = doc
                elif isinstance(doc, dict) and isinstance(doc.get("ayahs"), list):
                    raw_rows = doc["ayahs"]
        except ContentError:
            raise
        except (ValueError, UnicodeDecodeError, csv.Error) as e:
            # Truncated/malformed source files fail cleanly (Cycle 2),
            # never with a traceback.
            raise ContentError(f"malformed source file {name}: {e}")
    if raw_rows is None:
        raise ContentError("no ayah CSV/JSON found in source archive")
    if headers is None:
        raise ContentError(
            "basmala_headers.json missing — CT-06 BLOCKED: source-form "
            "headers (incl. 95/97) are required (§26.1); see tool/README.md"
        )
    if not header_source:
        raise ContentError("basmala_headers.json must name its source")
    return raw_rows, headers, header_source


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--source", default="data/source",
                    help="owner archive dir or .zip (default data/source)")
    ap.add_argument("--source-version", required=True,
                    help="exact dataset version stated by the source")
    ap.add_argument("--out", default="assets/content/seed.json")
    ap.add_argument("--provenance-dir", default="docs/content-provenance")
    ap.add_argument("--tanzil-metadata", help="JSON with hizb_quarters (240 starts)")
    ap.add_argument("--tanzil-text", help="Tanzil text file, cross-check only")
    ap.add_argument("--synthetic-test", action="store_true",
                    help="TEST ONLY: relax counts to the fixture's own "
                         "declared expectations; refuses assets/ output")
    ap.add_argument("--expected", help="JSON counts (synthetic-test only)")
    ap.add_argument("--spot-checks", help="JSON {'s:a': page} (synthetic-test only)")
    args = ap.parse_args(argv)

    out = Path(args.out)
    if args.synthetic_test and "assets" in out.parts:
        print("REFUSED: synthetic test seed must never land in assets/",
              file=sys.stderr)
        return 2
    if args.expected and not args.synthetic_test:
        print("REFUSED: --expected is synthetic-test only; real counts are "
              "fixed by CT-01", file=sys.stderr)
        return 2

    try:
        raw_rows, headers, _ = load_source_dir(Path(args.source))
        rows, display_field = parse_rows(raw_rows)
        if any(r.hizb is None for r in rows):
            if not args.tanzil_metadata:
                raise ContentError(
                    "hizb boundaries missing: dataset has no hizb field — "
                    "supply --tanzil-metadata (D-02)"
                )
            try:
                meta = json.loads(Path(args.tanzil_metadata).read_text("utf-8"))
                quarters = meta["hizb_quarters"]
            except (OSError, ValueError, KeyError, TypeError) as e:
                raise ContentError(f"malformed --tanzil-metadata: {e}")
            apply_hizb_quarters(rows, quarters)
        ds = Dataset(rows=rows, basmala_headers=headers,
                     source_version=args.source_version,
                     display_field=display_field,
                     synthetic=args.synthetic_test)
        if args.tanzil_text:
            cross_check_tanzil(ds, Path(args.tanzil_text).read_text("utf-8"))
        expected = json.loads(args.expected) if args.expected else REAL_EXPECTED
        spots = REAL_SPOT_CHECKS
        if args.spot_checks:
            spots = {
                tuple(int(x) for x in k.split(":")): v
                for k, v in json.loads(args.spot_checks).items()
            }
        report = validate(ds, expected=expected, spot_checks=spots)
    except ContentError as e:
        print(f"CONTENT PIPELINE FAILED:\n{e}", file=sys.stderr)
        return 1

    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(
        json.dumps(seed_json(ds, report), ensure_ascii=False, indent=1),
        encoding="utf-8",
    )
    prov = Path(args.provenance_dir)
    prov.mkdir(parents=True, exist_ok=True)
    name = "synthetic-test-provenance.md" if ds.synthetic else "provenance.md"
    (prov / name).write_text(provenance_markdown(ds, report), encoding="utf-8")
    print(f"seed written: {out}")
    print(f"provenance:   {prov / name}")
    print(f"dataset SHA-256: {ds.dataset_hash}")
    print(f"counts: {report['surahs']} surahs, {report['ayahs']} ayahs, "
          f"{report['juz']} juz, {report['hizb']} hizb, {report['pages']} pages")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
