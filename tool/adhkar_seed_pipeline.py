#!/usr/bin/env python3
"""Qur'anic adhkar seed validation pipeline (spec D-16, §11, AD-02).

Validates an OWNER-SUPPLIED or OWNER-APPROVED reference list and
emits the versioned seed JSON the app imports
(``assets/content/adhkar_seed.json``) plus a provenance report.

References ONLY: ``surah_id``, ``start_ayah``, ``end_ayah``,
``repeat_count``, ``category``, ``source_reference``. No dhikr,
hadith or Qur'an text is accepted, generated or filled from
memory — any embedded text field refuses the whole seed. The
displayed text resolves at runtime from the seeded ``ayahs``
table (D-05: Qur'anic adhkar only until a licensed, reviewed
source — e.g. Hisn al-Muslim with written permission — is
approved, AD-03).

Usage:
    python3 tool/adhkar_seed_pipeline.py INPUT.json \
        [--ayah-counts counts.json] [--out assets/content/adhkar_seed.json]

Input shape (the same shape the app validates on import):
    {
      "format": "quran-companion-adhkar-seed/1",
      "version": "1",
      "source": "where the reference list came from",
      "licence": "rights basis for shipping the list",
      "reviewed_by": "who reviewed counts/references (AD-03)",
      "entries": [
        {"surah_id": 1, "start_ayah": 1, "end_ayah": 2,
         "repeat_count": 3, "category": "morning",
         "source_reference": "..."}
      ]
    }

``--ayah-counts`` is an optional JSON object {surah_id: ayah_count}
(from the licensed content dataset) bounding every reference.
Without it only structural bounds apply here, and the app still
resolves every reference against ``ayahs`` before writing.
"""

import argparse
import hashlib
import json
import sys
from pathlib import Path

FORMAT = "quran-companion-adhkar-seed/1"
CATEGORIES = {
    "morning",
    "evening",
    "after_prayer",
    "after_fajr_maghrib",
    "general",
    "sleep",
}
FORBIDDEN_TEXT_FIELDS = {"arabic_text", "text", "translation", "dhikr", "hadith"}
ENTRY_FIELDS = {
    "surah_id",
    "start_ayah",
    "end_ayah",
    "repeat_count",
    "category",
    "source_reference",
}


class SeedRefused(Exception):
    pass


def _required_string(doc, key):
    value = doc.get(key)
    if not isinstance(value, str) or not value.strip() or len(value) > 1000:
        raise SeedRefused(
            f'missing, empty or oversized "{key}" (provenance is required, D-16)'
        )
    return value.strip()


def validate_seed(doc, ayah_counts=None):
    """Return the normalized seed dict, or raise SeedRefused."""
    if not isinstance(doc, dict):
        raise SeedRefused("root must be an object")
    if doc.get("format") != FORMAT:
        raise SeedRefused(f"unknown format: {doc.get('format')!r}")
    version = _required_string(doc, "version")
    source = _required_string(doc, "source")
    licence = _required_string(doc, "licence")
    reviewed_by = _required_string(doc, "reviewed_by")
    raw_entries = doc.get("entries")
    if not isinstance(raw_entries, list) or not raw_entries:
        raise SeedRefused('"entries" must be a non-empty list')
    if len(raw_entries) > 10000:
        raise SeedRefused('"entries" beyond the 10000-entry structural cap')
    if ayah_counts is not None:
        # Malformed bounds refuse cleanly (Cycle 2), never TypeError.
        if not isinstance(ayah_counts, dict):
            raise SeedRefused("ayah_counts must be an object {surah_id: count}")
        for k, v in ayah_counts.items():
            if isinstance(v, bool) or not isinstance(v, int) or v < 1:
                raise SeedRefused(f"ayah_counts[{k!r}] must be a positive integer")

    entries = []
    seen = set()
    for i, raw in enumerate(raw_entries):
        if not isinstance(raw, dict):
            raise SeedRefused(f"entry {i} must be an object")
        for forbidden in FORBIDDEN_TEXT_FIELDS & raw.keys():
            raise SeedRefused(
                f'entry {i} carries "{forbidden}"; the seed is references '
                "only (D-16) — text comes from the ayahs table"
            )
        unknown = set(raw) - ENTRY_FIELDS
        if unknown:
            raise SeedRefused(f"entry {i}: unknown fields {sorted(unknown)}")

        def int_field(key):
            value = raw.get(key)
            if not isinstance(value, int) or isinstance(value, bool):
                raise SeedRefused(f'entry {i}: "{key}" must be an integer')
            return value

        surah_id = int_field("surah_id")
        start_ayah = int_field("start_ayah")
        end_ayah = int_field("end_ayah")
        repeat_count = int_field("repeat_count")
        category = raw.get("category")
        source_reference = raw.get("source_reference")
        if not 1 <= surah_id <= 114:
            raise SeedRefused(f"entry {i}: surah_id {surah_id} outside 1..114")
        if start_ayah < 1 or end_ayah < start_ayah or end_ayah > 286:
            raise SeedRefused(f"entry {i}: invalid ayah range {start_ayah}..{end_ayah}")
        if ayah_counts is not None:
            max_ayah = ayah_counts.get(surah_id, ayah_counts.get(str(surah_id)))
            if max_ayah is not None and end_ayah > max_ayah:
                raise SeedRefused(
                    f"entry {i}: end_ayah {end_ayah} beyond surah {surah_id} "
                    f"ayah count {max_ayah}"
                )
        if not 1 <= repeat_count <= 1000:
            raise SeedRefused(f"entry {i}: repeat_count {repeat_count} outside 1..1000")
        if category not in CATEGORIES:
            raise SeedRefused(f"entry {i}: unknown category {category!r}")
        if (
            not isinstance(source_reference, str)
            or not source_reference.strip()
            or len(source_reference) > 1000
        ):
            raise SeedRefused(f"entry {i}: every item needs a source_reference (AD-02)")
        duplicate_key = (surah_id, start_ayah, end_ayah, category)
        if duplicate_key in seen:
            raise SeedRefused(f"entry {i}: duplicate of an earlier entry in {category}")
        seen.add(duplicate_key)
        entries.append(
            {
                "surah_id": surah_id,
                "start_ayah": start_ayah,
                "end_ayah": end_ayah,
                "repeat_count": repeat_count,
                "category": category,
                "source_reference": source_reference.strip(),
            }
        )

    seed = {
        "format": FORMAT,
        "version": version,
        "source": source,
        "licence": licence,
        "reviewed_by": reviewed_by,
        "entries": entries,
    }
    if doc.get("synthetic_test_only") is True:
        seed["synthetic_test_only"] = True
    return seed


def entries_sha256(seed):
    canonical = json.dumps(
        seed["entries"], ensure_ascii=False, separators=(",", ":"), sort_keys=False
    )
    return hashlib.sha256(canonical.encode("utf-8")).hexdigest()


def provenance_report(seed):
    by_category = {}
    for entry in seed["entries"]:
        by_category[entry["category"]] = by_category.get(entry["category"], 0) + 1
    return {
        "format": FORMAT,
        "version": seed["version"],
        "source": seed["source"],
        "licence": seed["licence"],
        "reviewed_by": seed["reviewed_by"],
        "entries": len(seed["entries"]),
        "by_category": by_category,
        "entries_sha256": entries_sha256(seed),
        "synthetic_test_only": bool(seed.get("synthetic_test_only")),
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("input", help="owner-supplied adhkar reference list JSON")
    parser.add_argument("--ayah-counts", help="JSON {surah_id: ayah_count} bounds")
    parser.add_argument("--out", help="write the validated seed JSON here")
    args = parser.parse_args(argv)

    try:
        doc = json.loads(Path(args.input).read_text(encoding="utf-8"))
        ayah_counts = None
        if args.ayah_counts:
            ayah_counts = json.loads(
                Path(args.ayah_counts).read_text(encoding="utf-8")
            )
        seed = validate_seed(doc, ayah_counts=ayah_counts)
    except (OSError, json.JSONDecodeError, SeedRefused) as exc:
        print(f"adhkar seed refused: {exc}", file=sys.stderr)
        return 1

    if seed.get("synthetic_test_only"):
        print(
            "adhkar seed refused: synthetic TEST ONLY seed must never ship",
            file=sys.stderr,
        )
        return 1

    report = provenance_report(seed)
    if args.out:
        Path(args.out).write_text(
            json.dumps(seed, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )
        print(f"wrote {args.out}")
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
