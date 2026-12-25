# Content source notes — where the shipped text came from (25 Dec 2026)

Status: `assets/content/seed.json` was generated from the King Fahd Complex's
own Hafs package **UthmanicHafs_v2-0** (data v2.0, 2022-09-07, update 13.0),
including the basmala header strings extracted from the same package's Word
document. Nothing was typed, retyped, normalised or "filled in".

## 1. How the official package was obtained

- The Complex's developer page is still not reachable for downloads:
  `https://qurancomplex.gov.sa/quran-dev` returns 404 (checked again
  25 Dec 2026), as recorded in `docs/phase0/CONTENT_SOURCE.md` §1.2.
- The package was taken from **KFGQPC Website Files Archive**
  (`https://quran-ws.github.io/kfgqpc-resources/`, files served from
  `https://cdn.quran.ws/KFGQPC/resources/quran-dev/uthmanic-hafs/`). That
  archive states, for every file, that it is an **unmodified, byte-for-byte
  copy of a file published on the Complex's own site**, that it is not
  affiliated with the Complex, and that all rights remain with the Complex.
  It publishes a `SHA256SUMS` list so copies can be verified.
- Downloaded file: `UthmanicHafs_v2-0.zip`, **10,729,285 bytes**,
  SHA-256 `a7b0e5591945712ec5e4d6142938ae4d1e9b49bdc89dff06222789bfebdfd72c`
  — **matches the archive's published `SHA256SUMS` entry** for
  `resources/quran-dev/uthmanic-hafs/UthmanicHafs_v2-0.zip`.
- Package contents used (all from inside that verified zip):

| File in the zip | Bytes | SHA-256 |
|---|---:|---|
| `UthmanicHafs_v2-0 data/hafsData_v2-0.csv` | 2,435,043 | `7e259a10b02be2ab905d0a62ffa28f62a605cad2be9428323c09bd5a57181c75` |
| `UthmanicHafs_v2-0 font/uthmanic_hafs_v2-0.docx` | 860,404 | `68c1aabff9a7b0b60cd66c07e218faf3b94815fda5d30b329edf1281a6d9fa58` |
| `UthmanicHafs_v2-0 font/uthmanic_hafs_v20.ttf` | 795,444 | `d560bbbc7a90a4f4d416d206a5ac48bd8a1ad00273d64d232f16ca54941bd041` |
| `UthmanicHafs_v2-0 data/read.me` | 2,302 | `d334f9ad7c70c3a95778509ba7b705b25bcc7a76fea51af135559b93ee60cdb8` |

- Version as stated by the package's own `read.me`: `Version: 2.0`,
  `Date: 2022-09-07`, `Update: 13.0`. Its changelog lists, among others, the
  fixes that matter here: the `كـَلَّا` kashida form, 2:72, 2:285, 2:286, and
  two juz corrections (27:56-59 and id 1328).
- The font's own name table reports family `kfgqpc_hafs_uthmanic _script`,
  Version 2.0, with the Complex's electronic EULA embedded (free use, copy,
  distribute; no selling, modifying or subsetting).

## 2. What the dataset contains (and what it does not)

- 6,236 ayah rows, fields: `id`, `jozz`, `page`, `sura_no`, `sura_name_en`,
  `sura_name_ar`, `line_start`, `line_end`, `aya_no`, `aya_text`,
  `aya_text_emlaey`. The display field is **`aya_text`** (D-02's
  `aya_text_unicode` name does not exist in any published version so far;
  the pipeline records the mapping explicitly).
- **No hizb field** → hizb boundaries come from Tanzil metadata (D-02).
- **No basmala header rows** → headers were extracted from the package's own
  Word document (see §3).
- The ayah-number mark in `aya_text` is a **glyph**, not digits: every row
  ends with U+00A0 + one codepoint in **U+FC00–U+FD1D** (U+FC00 + ayah
  number − 1, i.e. 286 glyphs for the longest surah). That is why the Qur'an
  text must be drawn with this package's own font — a general-purpose Arabic
  font would show the wrong glyph at the end of every ayah.
- One source quirk, left untouched: row `id` 293 (2:285) has the mark with no
  U+00A0 before it. Stored byte-identical; never patched by hand.

## 3. Basmala headers — extracted, not typed

`data/source/basmala_headers.json` was produced by reading
`word/document.xml` inside `uthmanic_hafs_v2-0.docx` and collecting the
paragraph that follows each `سُورَةُ …` heading line. Result:

- 112 headers, one for every surah except 1 and 9 (surah 1's basmala is ayah
  1:1 and carries the ayah mark, so it is not a header; surah 9 has none).
- Two distinct forms only: the standard form for 110 surahs, and the
  **shadda-on-the-ba form** for **surahs 95 and 97** (`بِّسۡمِ …`, i.e.
  U+0628 U+0651 U+0650), exactly as printed in the Madinah Mushaf.
- No header carries an ayah-number mark and none was edited. This resolves
  the CT-06 "BLOCKED (95/97)" item in `docs/phase0/CONTENT_SOURCE.md` §3 by
  the route that document predicted: the official archive's font/Word folder.

## 4. Hizb boundaries and the Tanzil cross-check

- `data/source/hizb_quarters.json` — Tanzil Quran Metadata v1.0
  (`https://tanzil.net/res/text/metadata/quran-data.js`, 25,096 bytes,
  SHA-256 `9e9930c592aaa34b5c7a79ff4e99ffdc782263a266090bfe2c49e4ed4bac4ca4`,
  CC BY 3.0), `QuranData.HizbQaurter`: the 240 quarter starts in Mushaf
  order. The file's trailing `[115, 1]` end-of-Qur'an sentinel was dropped.
- `data/source/tanzil.txt` — Tanzil Simple v1.1 text, used **only** for the
  §44 cross-check against `aya_text_emlaey`; diacritics were removed so the
  comparison is like-for-like (search text vs search text). It is never
  displayed, never shipped, and never used to correct the Complex text.
- Cross-check result: **783 references differ** after that normalisation.
  They are orthographic conventions, not different words — Tanzil's basmala
  prefix on ayah 1 (93 of them), word splitting (`ياأيها` vs `يا أيها`,
  `أو لا` vs `أولا`), and spelling (`السموات` vs `السماوات`, `يحي` vs
  `يحيي`). Counted and reported only; nothing was changed.

## 5. Verification actually run (25 Dec 2026, local)

| Check | Result |
|---|---|
| CT-01 counts | 114 surahs, 6,236 ayahs, 30 juz, 60 hizb, 604 pages — PASS |
| CT-03 page spot checks | 1:1→1, 2:1→2, 2:255→42, 18:1→293, 36:1→440, 67:1→562, 78:1→582, 114:6→604 — PASS |
| CT-06 basmala rules | 112 headers, none for 1/9, no ayah mark, 95/97 shadda form — PASS |
| Ordering / duplicates / ranges | ids contiguous 1–6236, refs unique and in Mushaf order, no empty text — PASS |
| Surah ayah counts vs Tanzil metadata | 114/114 identical, total 6,236 — PASS |
| Round-trip to source CSV | 6,236/6,236 `canonical_text` and `search_text` byte-identical — PASS |
| Dataset SHA-256 (seed) | `a0ddb5c46586d29527eaa544df098d2c63590f7415a1a034129feb67b464c62b` |
| `tool/check_content_integrity.py` | PASS (6,236 per-ayah hashes + dataset hash) |
| `tool/test_content_pipeline.py` | 19 tests OK |
| v18 → v2.0 text difference | 35 ayahs, all explained by the v2.0 changelog; juz/page/line/emlaey identical, so v2.0 supersedes the v18 mirror Phase 0 inspected |

## 6. What still needs the owner / the Complex

1. **Written terms for the dataset text.** No licence text has ever been
   published for the developer data; it stays "all rights reserved" for
   repository purposes. The seed is generated locally and is **not committed**
   pending that decision (the repo is public). The font's EULA does cover
   redistribution of the font unmodified.
2. **CT-05 (HUMAN):** compare 20 pages against a printed Madinah Mushaf.
3. **CT-06 (HUMAN):** eyeball surahs 95/97 headers and a few pages rendered
   with the bundled font on a real device.
4. **Build + device checks:** no Flutter/Rust toolchain was available in this
   environment, so `flutter analyze`, `flutter test`, the Android build and
   every DEVICE gate still have to run on the owner's machine or CI.

## 7. How to regenerate

```bash
# data/source/ is gitignored: put these there
#   hafsData_v2-0.csv, basmala_headers.json, hizb_quarters.json, tanzil.txt
python3 tool/content_pipeline.py \
  --source data/source \
  --source-version "King Fahd Complex Uthmanic Hafs data v2.0 (2022-09-07, update 13.0)" \
  --tanzil-metadata data/source/hizb_quarters.json \
  --tanzil-text data/source/tanzil.txt
python3 tool/check_content_integrity.py
```

`tool/content_pipeline.py` accepts the official v2.0 field names
(`sura_no`, `sura_name_ar`, `sura_name_en`) in addition to the v18 names.

## 4. Printed page layout — `assets/content/mushaf_layout.json` (25 Dec 2026)

The reader reproduces the printed Madinah page: 15 lines a page, the words of
each line, the surah banner line and the basmala line where the print has them.

- **Source**: the *same* verified package as the text and the font, no other
  source and no third-party API. Inside `UthmanicHafs_v2-0.zip` (SHA-256
  `a7b0e559…fd72c`, §1) the file `UthmanicHafs_v2-0 font/uthmanic_hafs_v2-0.docx`
  (SHA-256 `68c1aabf…fa58`) is the Complex's own document of the 604 printed
  pages, one Word paragraph per printed line, 603 page breaks.
- **Derivation** (`tool/mushaf_layout.py`): each paragraph is one printed line;
  lines starting with «سُورَةُ» are surah banners, the source-form basmala
  paragraph is the basmala line, the rest are text lines. Every token of every
  text line is matched, in order, to the canonical text of the ayah it belongs
  to, so the asset stores only `[line, kind, [[surah, ayah, token count], …]]`
  — geometry and word grouping, never a second copy of the text. The ayah
  number in the document is an Arabic-Indic digit while `seed.json` carries the
  package's number glyph; the matcher normalises that one difference.
- **Verification**: 604/604 pages align with **0 unmatched tokens**. 602 pages
  are exactly 15 printed lines; pages 1 and 2 have 8 in the source document
  (Al-Fatiha and the opening of Al-Baqarah). Page 262 (Al-Hijr) was checked
  line by line against a photograph of the printed page, and every page is
  re-rendered in `test/golden/screenshots_test.dart`, which asserts that each
  printed line's word count matches the layout (604/604 pass).
