#!/usr/bin/env python3
"""Build the printed page layout from the King Fahd package's own document.

The package's ``UthmanicHafs_v2-0 font/uthmanic_hafs_v2-0.docx`` is the
Complex's document of the 604 printed Madinah pages: one Word paragraph per
printed line, separated by page breaks. This script turns it into
``assets/content/mushaf_layout.json``: for every page the printed lines, each
stored as ``[line, kind, segments]`` with ``kind`` 0 = text, 1 = surah banner,
2 = basmala, and ``segments`` = ``[surah, ayah, token count]`` aligned to the
canonical text in ``seed.json``.

Nothing is typed by hand and no other source is used: the text drawn by the app
stays ``seed.json``; this file only says which words go on which printed line.

Usage:
  python3 tool/mushaf_layout.py --docx <path to uthmanic_hafs_v2-0.docx> \
      --seed assets/content/seed.json --out assets/content/mushaf_layout.json
"""

from __future__ import annotations

import argparse
import json
import re
import sys
import xml.etree.ElementTree as ET
import zipfile

W = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
ARABIC_DIGITS = "٠١٢٣٤٥٦٧٨٩"
MARKS = set("\u06de\u06e9\u06dd")
PAGE_LINES = 15


def _digits(value: int) -> str:
    return "".join(ARABIC_DIGITS[int(d)] for d in str(value))


def tokens(text: str, ayah_number: int | None = None) -> list[str]:
    """Split a line into printed tokens.

    Standalone Mushaf marks belong to the word that follows them, and the
    package writes the ayah number as the last codepoint of the last token,
    while the document writes it as an Arabic-Indic number: normalise both so a
    token can be matched against ``seed.json``.
    """
    out: list[str] = []
    pending = ""
    for raw in re.split(r"[\s\u00a0]+", text):
        if not raw:
            continue
        if all(ch in MARKS for ch in raw):
            pending += raw
            continue
        out.append(pending + raw)
        pending = ""
    if pending:
        if out:
            out[-1] += pending
        else:
            out.append(pending)
    if ayah_number is not None and out:
        last = out[-1]
        if last and 0xFC00 <= ord(last[-1]) <= 0xFD1D:
            out[-1] = last[:-1]
            out.append(_digits(ayah_number))
    return [t for t in out if t]


def document_pages(docx_path: str) -> list[list[str]]:
    """Every page of the document as a list of printed lines."""
    with zipfile.ZipFile(docx_path) as archive:
        xml = archive.read("word/document.xml")
    body = ET.fromstring(xml).find(f"{W}body")
    if body is None:
        raise SystemExit("no document body in the docx")

    pages: list[list[str]] = []
    lines: list[str] = []
    buffer: list[str] = []

    def flush_line() -> None:
        lines.append("".join(buffer).strip())
        buffer.clear()

    def flush_page() -> None:
        flush_line()
        if lines:
            pages.append(list(lines))
        lines.clear()

    def walk(node: ET.Element) -> None:
        for child in node:
            if child.tag == f"{W}t":
                buffer.append(child.text or "")
            elif child.tag == f"{W}br":
                if child.get(f"{W}type") == "page":
                    flush_page()
                else:
                    flush_line()
            elif child.tag == f"{W}tab":
                buffer.append(" ")
            elif child.tag == f"{W}p":
                walk(child)
                flush_line()
            else:
                walk(child)

    walk(body)
    flush_page()
    return pages


def build(pages: list[list[str]], seed: dict) -> tuple[dict, list[tuple[int, int]]]:
    headers = {b["header_text"] for b in seed["basmala_headers"]}
    by_page: dict[int, list[dict]] = {}
    for ayah in seed["ayahs"]:
        by_page.setdefault(ayah["page_number"], []).append(ayah)

    layout: dict[str, list[list]] = {}
    problems: list[tuple[int, int]] = []
    for page in range(1, len(pages) + 1):
        lines = [line for line in pages[page - 1]]
        while lines and not lines[-1].strip():
            lines.pop()
        own = by_page.get(page, [])
        previous = by_page.get(page - 1, [])
        verses = []
        # A verse that ran to the last line of the previous page continues here.
        if previous and (previous[-1]["line_end"] or 0) >= PAGE_LINES:
            verses.append(previous[-1])
        verses.extend(own)

        cursors: dict[tuple[int, int], int] = {}
        verse_tokens: dict[tuple[int, int], list[str]] = {}
        for verse in verses:
            key = (verse["surah_id"], verse["ayah_number"])
            verse_tokens[key] = tokens(verse["canonical_text"], verse["ayah_number"])
            # Tokens of a continuing verse that the previous page already shows.
            cursors[key] = len(verse_tokens[key]) if verse["page_number"] == page - 1 else 0

        result: list[list] = []
        unmatched = 0
        for index, line in enumerate(lines):
            text = line.strip()
            if not text:
                result.append([index + 1, 0, []])
                continue
            if text.startswith("سُورَةُ"):
                result.append([index + 1, 1, []])
                continue
            if text in headers:
                result.append([index + 1, 2, []])
                continue
            segments: list[list[int]] = []
            for word in tokens(text):
                matched = False
                for key, stream in verse_tokens.items():
                    cursor = cursors[key]
                    for probe in range(cursor, min(cursor + 3, len(stream))):
                        if stream[probe] != word:
                            continue
                        cursors[key] = probe + 1
                        if segments and segments[-1][0] == key[0] and segments[-1][1] == key[1]:
                            segments[-1][2] += 1
                        else:
                            segments.append([key[0], key[1], 1])
                        matched = True
                        break
                    if matched:
                        break
                if not matched:
                    unmatched += 1
                    segments.append([0, 0, 1])
            result.append([index + 1, 0, segments])
        if unmatched:
            problems.append((page, unmatched))
        layout[str(page)] = result
    return layout, problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--docx", required=True, help="UthmanicHafs_v2-0 .docx")
    parser.add_argument("--seed", default="assets/content/seed.json")
    parser.add_argument("--out", default="assets/content/mushaf_layout.json")
    args = parser.parse_args()

    with open(args.seed, encoding="utf-8") as handle:
        seed = json.load(handle)
    pages = document_pages(args.docx)
    if len(pages) != 604:
        print(f"expected 604 pages, found {len(pages)}", file=sys.stderr)
        return 2
    layout, problems = build(pages, seed)
    if problems:
        print(f"pages with unmatched tokens: {problems[:10]}", file=sys.stderr)
        return 3
    asset = {
        "format": "mushaf_layout_v3",
        "line_count": PAGE_LINES,
        "source": (
            "King Fahd Complex UthmanicHafs_v2-0 package: printed pages from "
            "UthmanicHafs_v2-0 font/uthmanic_hafs_v2-0.docx (one paragraph per "
            "printed line), aligned to seed.json canonical text by "
            "tool/mushaf_layout.py"
        ),
        "pages": layout,
    }
    with open(args.out, "w", encoding="utf-8") as handle:
        json.dump(asset, handle, ensure_ascii=False, separators=(",", ":"))
    print(f"wrote {args.out}: {len(layout)} pages")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
