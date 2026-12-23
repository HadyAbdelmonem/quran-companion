#!/usr/bin/env python3
"""Content integrity check (spec §5.3, CT-04).

Recomputes every per-ayah SHA-256 and the dataset SHA-256 from a seed
JSON and compares them with the stored values. Altering one character
in a test copy makes this fail (CT-04).

With no seed present the honest state is BLOCKED (official dataset not
yet supplied, CT-02): the script says so and exits 0 only in that
explicit no-seed case, so `tool/verify.sh` can run while content is
blocked without pretending integrity passed. Pass `--require-seed` in
release CI to make absence a failure.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path


def check_seed(doc: dict) -> list[str]:
    errors: list[str] = []
    if doc.get("format") != "quran-companion-seed/1":
        errors.append(f"unknown seed format: {doc.get('format')!r}")
    h = hashlib.sha256()
    for ayah in sorted(doc.get("ayahs", []), key=lambda a: a["id"]):
        actual = hashlib.sha256(ayah["canonical_text"].encode("utf-8")).hexdigest()
        if actual != ayah["content_hash"]:
            errors.append(
                f"ayah {ayah['surah_id']}:{ayah['ayah_number']} hash mismatch "
                f"(stored {ayah['content_hash'][:12]}…, actual {actual[:12]}…)"
            )
        h.update(actual.encode("ascii"))
        h.update(b"\n")
    for header in sorted(doc.get("basmala_headers", []), key=lambda x: x["surah_id"]):
        actual = hashlib.sha256(header["header_text"].encode("utf-8")).hexdigest()
        if actual != header["content_hash"]:
            errors.append(f"basmala header surah {header['surah_id']} hash mismatch")
        h.update(f"header:{header['surah_id']}:".encode("ascii"))
        h.update(actual.encode("ascii"))
        h.update(b"\n")
    if h.hexdigest() != doc.get("dataset_sha256"):
        errors.append(
            f"dataset SHA-256 mismatch (stored {str(doc.get('dataset_sha256'))[:12]}…, "
            f"actual {h.hexdigest()[:12]}…)"
        )
    counts = doc.get("counts", {})
    if counts.get("ayahs") != len(doc.get("ayahs", [])):
        errors.append("counts.ayahs does not match ayah rows")
    if counts.get("surahs") != len(doc.get("surahs", [])):
        errors.append("counts.surahs does not match surah rows")
    return errors


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--seed", default="assets/content/seed.json")
    ap.add_argument("--require-seed", action="store_true")
    args = ap.parse_args(argv)

    seed = Path(args.seed)
    if not seed.exists():
        print(
            f"CONTENT INTEGRITY: BLOCKED — no seed at {seed} "
            "(official dataset not supplied yet, CT-02; see "
            "docs/phase0/CONTENT_SOURCE.md). Nothing was verified."
        )
        return 1 if args.require_seed else 0
    doc = json.loads(seed.read_text(encoding="utf-8"))
    if doc.get("synthetic_test_only"):
        print(
            "CONTENT INTEGRITY: FAIL — synthetic TEST ONLY seed found at "
            f"{seed}; it must never ship as content",
            file=sys.stderr,
        )
        return 1
    errors = check_seed(doc)
    if errors:
        print("CONTENT INTEGRITY: FAIL", file=sys.stderr)
        for e in errors:
            print(f"  - {e}", file=sys.stderr)
        return 1
    print(
        f"CONTENT INTEGRITY: PASS — {len(doc['ayahs'])} ayahs, "
        f"dataset SHA-256 {doc['dataset_sha256']}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
