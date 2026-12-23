# Qur'an Content Source — Phase 0 Research (Stream B)

- **Project:** Quran Companion, spec v4.1 (owner-approved 23 December 2026)
- **Locked decisions in scope:** D-01 (Hafs, 604-page Madinah Mushaf), D-02
  (King Fahd Complex developer data; display text with the Hafs font issued
  for the same dataset version; search `aya_text_emlaey`; Tanzil cross-check
  only), D-03 (v1 Unicode text paginated by dataset page numbers; no
  line-for-line claim), §26.1 (basmala rules, incl. surahs 95/97), D-05
  (adhkar candidate), §44 (acquisition runbook).
- **Access date for every source below:** 23 December 2026.
- **Method:** public web pages read directly; small public files fetched to
  `/tmp/qc-phase0/` for metadata inspection only (sizes, field names, counts,
  embedded font licence). Nothing was committed, bundled, or re-hosted. No
  Qur'an, hadith, or dhikr text is reproduced in this document; dataset rows
  were inspected programmatically (counts/codepoints only).
- **Status vocabulary:** `VERIFIED` = seen at the cited source on the access
  date. `UNVERIFIED` = secondary source only, or not checked. `BLOCKED` =
  cannot proceed without the owner or the rights holder.

## 0. Executive summary

| Question | Answer | Status |
|---|---|---|
| Can the King Fahd Complex developer dataset be downloaded from the official site today? | **No.** The spec URL `https://qurancomplex.gov.sa/quran-dev/` returns **404**, the older English developer path also returns 404, the old fonts subdomain redirects to the homepage, and the homepage lists the developer platform as «قريباً» (coming soon) with no download link. | **BLOCKED** (official acquisition) |
| What was the last known developer dataset? | Per-riwayah packages (Hafs data/font **v18 / 0.18**, dated 2021-10-25 in its README) in CSV, HTML, JSON, SQL, XLSX, XML, with matching TTF/WOFF2 fonts. Seen only via an unofficial public mirror. | `UNVERIFIED` against the official source |
| Does the dataset have a field literally named `aya_text_unicode` (D-02)? | **Not in v18.** The display field is named **`aya_text`**; the search field is `aya_text_emlaey` as D-02 expects. D-02's field name needs a one-word correction, or a newer dataset version must be obtained and checked. | `VERIFIED` for the mirrored v18 files; `UNVERIFIED` for any newer version |
| Page / line / juz / hizb fields? | `page` (1–604), `line_start`, `line_end` (1–15), `jozz` (1–30) exist. **There is no hizb field.** | `VERIFIED` (mirror inspection) |
| Basmala headers in the dataset? | **No header rows.** 6,236 rows, `aya_no` starts at 1 for every surah, no `aya_no = 0` rows. The surah 95/97 shadda form is therefore **not obtainable from this dataset**; copying 1:1 is forbidden by §26.1. | **BLOCKED** (basmala headers, esp. 95/97) |
| Text licence (separate from font)? | No licence text for the developer data was found on the official site (it is currently unreachable for this product). A secondary source states no licence has been published for this data. The Complex's published free-use terms cover a *different* product (the digital Madinah Mushaf copy: Illustrator/PDF/images/TTF), not explicitly the developer dataset. | `UNVERIFIED` / permission advisable |
| Font licence? | Embedded EULA in the v18 Hafs font: free of cost to use, copy, distribute; must not be sold, modified, altered, translated, reverse-engineered, decompiled, disassembled, or reproduced; provided "AS IS". Ship unmodified, never subset. | `VERIFIED` (embedded text read from the font file) |
| Tanzil role? | Cross-check text + hizb-quarter boundaries only (D-02). Text v1.1 (Feb 2021), CC BY 3.0 with verbatim-only terms; metadata v1.0, CC BY 3.0, includes hizb quarters. | `VERIFIED` |

**Smallest resolution for the two BLOCKED items:** the owner supplies the
official Complex archive (dataset + font + any Word document folder) into
`data/source/` (gitignored), or writes to the Complex
(`info@qurancomplex.gov.sa`, as published on its homepage) asking for the
current developer-data download and written usage terms. Until then, no
dataset file from any mirror may be committed to the public repository or
shipped, and Phase 2 content import cannot start from an official source.
Work that does not depend on the dataset (Phase 0/1 foundation) can continue.

## 1. King Fahd Complex — official site today

Sources: https://qurancomplex.gov.sa/ and https://qurancomplex.gov.sa/fonts
(both fetched 23 Dec 2026; SHA-256 of fetched HTML in §8).

### 1.1 What exists now (`VERIFIED`)

- The homepage presents the Complex's publications and technical services.
  The card «منصة مطوري برمجيات القرآن الكريم» (Qur'an Software Developers
  Platform) is badged «قريباً» (coming soon) and has **no link**. Its
  description (translated): a digital copy of the Madinah Mushaf as a
  computer font for displaying the Qur'anic text matching the Uthmani script
  for several riwayat, built to the Unicode standard, usable in developing
  applications and software, supporting several formats
  **(Excel, CSV, HTML5, SQL, XML, JSON and PDF)**.
- The same homepage describes a Unicode computer font supporting several
  riwayat (Hafs, Shu'bah, Warsh, Qalun, al-Susi, al-Duri named) and other
  font families (Naskh, Kingdom, Kufi, screens/smart devices, etc.).
- https://qurancomplex.gov.sa/fonts lists **22 fonts** (Naskh regular/bold,
  Kufi regular/extended, Kingdom ×5, screens/smart-devices ×4, dotted and
  outlined Naskh, Sindhi ×2, decorative ×3, Jalil ×2), each downloadable as
  a direct TTF/OTF file under `/files/fonts/…` (e.g.
  `/files/fonts/naskh-regular-2.0.ttf`). **No Hafs/Uthmani riwayah font is
  listed on this page today.**
- Contact published on the homepage footer: `info@qurancomplex.gov.sa`,
  phones +966 14 861 5600 / +966 14 861 5700, Madinah, Tabuk Road.

### 1.2 What does not resolve today (`VERIFIED` by HTTP status, 23 Dec 2026)

| URL | Result |
|---|---|
| `https://qurancomplex.gov.sa/quran-dev/` (the D-02 URL) | 308 → `/quran-dev` → **404** |
| `https://qurancomplex.gov.sa/en/techquran/dev/` (older developer path cited by mirrors) | 308 → **404** |
| `https://fonts.qurancomplex.gov.sa/` (old fonts site) | 307 → homepage |

Consequences:

- **Download method today: none.** There is no direct automated download,
  no form, no account flow, and no licence-acceptance step reachable for
  the developer dataset, because the product page itself is gone/coming
  soon. Whether the historical download required a form or acceptance is
  `UNVERIFIED` (no evidence found either way).
- CI option (a) in §42.2 (automated download from source) is therefore
  **not currently available** for this dataset. Options (b)/(c) (private
  authenticated location / encrypted archive with CI-secret key, if the
  licence permits) or owner-supplied `data/source/` remain.
- This is a change from the assumption behind D-02's URL. It does **not**
  change the decision itself (Complex data + matching font, Tanzil
  cross-check only); it changes acquisition. Per §44, the agent must not
  substitute a different text source silently.

## 2. King Fahd Complex — historical developer dataset (mirror evidence)

Because the official download is unreachable, the dataset structure below
was inspected in a public unofficial mirror,
https://github.com/thetruetruth/quran-data-kfgqpc (created 2022-02-13;
README cites the old official developer URL). **Everything in this section
is `UNVERIFIED` against the Complex** and is recorded so the import pipeline
can be designed and so the owner-supplied archive can be checked field by
field when it arrives. Mirror files must not be committed or shipped.

### 2.1 Packages, versions, formats

Nine packages (eight riwayat + Hafs-for-smart-devices), each with data in
**CSV, HTML, JSON, SQL, XLSX, XML** and a matching font in **TTF + WOFF2**
(mirror README table):

| Package | Version | README date |
|---|---|---|
| Hafs | 18 (font 0.18) | 2021-10-25 |
| Hafs smart (verse-level display on smart devices; explicitly *not* whole-page Madinah layout) | 8 (0.8) | 2021-08-04 |
| Warsh | 10 (0.10) | 2021-08-05 |
| Shu'bah ("Shouba") | 8 (0.8) | 2021-06-17 |
| Qalun ("Qaloon") | 10 (0.10) | 2021-08-08 |
| al-Duri ("Doori") | 9 (0.9) | 2020-12-28 |
| al-Susi ("Soosi") | 9 (0.9) | 2020-12-27 |
| al-Bazzi | 7 (0.7) | 2021-01-03 |
| Qunbul ("Qumbul") | 7 (0.7) | 2021-08-08 |

Only **Hafs** and **Hafs smart** include `aya_text_emlaey`; the other
riwayat packages have 10 columns ending at `aya_text`. For this project
(D-01/D-02) the candidate is **Hafs v18** (page/line-faithful), not Hafs
smart (verse-level only). Whether a version newer than v18 exists is
`UNVERIFIED`: secondary sites in Dec 2026 still cite "Hafs, data v18" with
"font v0.18" (e.g. https://mus7af.com/en/sources/), while other secondary
sites cite a "v22" Hafs font (e.g. https://fitrah-app.com/en/licenses,
which names a file `uthmanic_hafs_v22.ttf` from a `hafs-2.2.zip`). Font
version numbering (0.18 vs 2.2/v22) is inconsistent across secondary
sources and **must be settled from the owner-supplied archive's own
metadata**, never by mixing a text file from one version with a font from
another (D-02).

Hafs v18 file sizes in the mirror (GitHub API listing, 23 Dec 2026):
`hafsData_v18.csv` 2,441,337 B; `.html` 5,022,255 B; `.json` 3,582,144 B;
`.sql` 3,370,176 B; `.xlsx` 1,051,637 B; `.xml` 4,056,092 B;
`hafs.18.ttf` 242,368 B; `hafs.18.woff2` 87,760 B. The original package
also contained a font folder with a Microsoft Word document of the whole
Qur'an (per the package README: "It includes two folders: 1- Uthmanic Hafs
Ver18 font — font file and whole Qur'an data in MS document file; 2-
Uthmanic Hafs Ver18 data — files for developers"). The mirror does not
carry the Word document. That document matters for §3 below.

### 2.2 Exact fields (Hafs v18)

README column list, confirmed against the CSV header and SQL `INSERT`
column list actually present in the files:

| # | Field (file) | README name | Type | Meaning |
|---|---|---|---|---|
| 1 | `id` | `id` | int | Auto-increment row number (1–6,236) |
| 2 | `jozz` | `jozz` | int | Juz number (1–30) |
| 3 | `sora` | `sora_no` | int | Surah number (1–114). **Name differs:** files use `sora`, README says `sora_no` |
| 4 | `sora_name_en` | `sora_name_en` | varchar | Surah name in English |
| 5 | `sora_name_ar` | `sora_name_ar` | varchar | Surah name in Arabic, set for the UthmanicHafs font |
| 6 | `page` | `page` | int | Madinah Mushaf page (1–604) |
| 7 | `line_start` | `line_start` | int | First printed line of the ayah on its page (1–15) |
| 8 | `line_end` | `line_end` | int | Last printed line of the ayah |
| 9 | `aya_no` | `aya_no` | int | Ayah number within the surah |
| 10 | `aya_text` | `aya_text` | text | Display text in the UthmanicHafs font encoding |
| 11 | `aya_text_emlaey` | `aya_text_emlaey` | text | Imla'i (ordinary-spelling) text "used for search purpose" |

Discrepancies and absences the import must handle:

1. **No `aya_text_unicode` field exists in v18.** D-02's display field is
   `aya_text`. Either D-02 is amended (one word) or a newer official
   version is obtained and re-checked. Do not rename silently in code
   comments/docs; record the mapping `aya_text` (source) → display column.
2. **No hizb / hizb-quarter field.** Hizb boundaries must come from Tanzil
   metadata (§5) as D-02 anticipated, or be derived and verified.
3. **No sajda, ruku, manzil, revelation-order, or ayah-count fields.**
   Tanzil metadata covers these if needed.
4. `aya_text` **includes the ayah-number mark**: every one of the 6,236
   rows ends with U+00A0 (non-breaking space) + an Arabic-Indic digit
   sequence (verified programmatically). The v18 changelog confirms this
   is deliberate ("Adding non-breaking space before aya mark for aya_text
   column", likewise after juz/hizb symbols). Display code must therefore
   either show the embedded mark as-is or strip it in a tested display
   function (§26.1 already requires this care for headers); the stored
   text stays byte-identical to the source.
5. `aya_text_emlaey` is present and non-empty for all 6,236 rows
   (verified). Search indexes this field only (D-02, §31).

### 2.3 Structural verification of the mirrored v18 CSV

Programmatic inspection of `hafsData_v18.csv` in `/tmp` (2,441,337 B,
SHA-256 in §8): 6,236 data rows; 114 distinct surahs; pages 1–604 all
present; `jozz` values exactly 1–30; `aya_no` minimum 1, zero rows with
`aya_no = 0`; `line_start` within 1–15. First-row line positions are
consistent with printed surah plates/headers occupying lines the dataset
does not contain as rows (e.g. surah 2 ayah 1 starts at page 2 line 3;
surah 9 ayah 1 at page 187 line 2; surah 1 ayah 1 at page 1 line 2).

These checks describe the mirror copy only. They become acceptance checks
(CT-01/CT-03/CT-06) to re-run on the owner-supplied official archive.

## 3. Basmala headers — BLOCKED

§26.1 requires: basmala as ayah 1:1; none for surah 9; unnumbered header
for the other 112 surahs; surahs 95 and 97 written with a shadda on the ba,
so copying 1:1 everywhere is not enough; never add marks by hand; if no
font-compatible source has them, report `BLOCKED`.

Evidence (23 Dec 2026):

- The v18 dataset contains **no header rows at all** (§2.3): there is no
  per-surah basmala string in any of the 11 fields, for any surah, let
  alone the 95/97 forms. The header exists only implicitly as a printed
  line the ayah rows skip over.
- No other Complex file of the same version was reachable officially
  (§1.2), so the §26.1 instruction to "check the Complex's other files for
  the same version" cannot be completed from the official site today.
- Secondary lead, `UNVERIFIED`: the original v18 package's Word document
  (whole Qur'an, page by page, in the Hafs font) would contain the printed
  headers including 95/97 in the same encoding; and at least one site
  references a separate "KFGQPC Basmalah" font from the Complex
  (https://read.juzzquran.com/fonts). Neither was obtained or verified
  here, and neither may be used from a mirror without licence clarity.

**Status: BLOCKED.** Smallest resolutions, in order:

1. Owner supplies the official archive **including the font/Word folder**
   in `data/source/`; headers are extracted programmatically, codepoints
   for surahs 95/97 verified against the shadda requirement, and CT-06
   tests all 114 cases. Extraction is a mechanical copy from a Complex
   source, not hand-typing.
2. Owner asks the Complex (letter route in §4.3) for the header strings /
   a dataset version that includes them, with usage terms.
3. Only if both fail: owner decision to change §26.1/D-02 (locked-decision
   change). The agent must not improvise marks or copy 1:1.

## 4. Licences — text and font are separate

### 4.1 Font (Hafs v18) — `VERIFIED` embedded EULA

Read from the font's own name table (name IDs 0/13) in the mirrored
`hafs.18.ttf` (family "KFGQPC HAFS Uthmanic Script", Version 0.18,
242,368 B, SHA-256 in §8). Faithful summary:

- Copyright (c) 2010, King Fahd Glorious Quran Printing Complex, Madinah;
  all rights reserved; the Complex retains full title/ownership of the
  typeface as artwork and as font software; no intellectual-property
  rights are granted beyond the licence.
- "Permission is hereby granted, Free of Cost, to any person obtaining a
  copy of this Font accompanying this license, the rights to Use, Copy,
  Distribute", subject to: the font software **cannot be sold, modified,
  altered, translated, reverse engineered, decompiled, disassembled,
  reproduced, or have its source code discovery attempted**; it is
  provided "AS IS" with no warranties and no liability.
- Name ID 0 additionally states the font "may not be reproduced, modified
  without the express written approval" of the Complex and carries an
  ISBN/accession number. Read together with the EULA grant, the safe
  engineering rules are exactly D-02's: **ship the font file byte-identical
  and unmodified, never subset or convert it, do not sell it, credit the
  Complex, and keep the licence text with it.** (Subsetting for app size —
  a common optimisation — would be a modification and is therefore out.)
- The EULA does not mention commercial vs non-commercial *app* use
  explicitly. One secondary source reports written permission from the
  Complex (29 Nov 2026) for a Hafs font with conditions including "no
  commercial use or income of any kind" and mandatory credit
  (https://fitrah-app.com/en/licenses). That is that project's permission,
  not a published general term: `UNVERIFIED` as a general rule, but a
  strong signal that **written permission is the expected route before any
  public/commercial release**, and that the answer may restrict income.

### 4.2 Text (developer dataset) — `UNVERIFIED`, no published licence found

- No licence text for the developer dataset was found on the official
  site, because the product page is currently absent (§1). A secondary
  source that uses the Complex's riwayah texts states plainly: "No licence
  text has been published for this data; the Complex's font agreement
  allows free use, copying and distribution", and returns the text
  unchanged with credit (https://docs.mutqin.dev/en/sources/).
- The Complex **has** published free-use terms for a different product:
  the complete digital copy of Mushaf al-Madinah (Illustrator vectors,
  PDF, high-resolution images, TrueType font). As reproduced by secondary
  sources and a 2014 Saudi Press Agency report
  (https://www.spa.gov.sa/1184590), that copy may be used free of charge
  in personal and individual work, government and private/national
  institutions, paper printing*, desktop/media publishing, websites and
  computer software, inside and outside Saudi Arabia (*printing mushafs
  inside the Kingdom other than at the Complex, and importing them for
  commercial sale, are prohibited by royal decrees). **These terms name
  that digital copy; they do not explicitly name the developer dataset**
  (CSV/JSON/SQL/…), so they must not be stretched to cover it without
  confirmation.
- Practical consequence: the dataset text is treated as **all rights
  reserved until the Complex says otherwise in writing** for repository
  purposes — never committed to the public repo, never redistributed as
  data files — while the app displaying the text with credit, unmodified,
  follows the pattern every secondary source describes. This is a
  licensing-risk position for the owner to resolve, not a legal opinion.

### 4.3 Permission route (owner action, not taken)

Write to `info@qurancomplex.gov.sa` (published on the homepage) asking, in
one letter: (1) current download location for the Hafs developer data +
matching font, exact version; (2) written usage terms for the dataset text
and the font in a free mobile app (and whether any paid/commercial use is
allowed); (3) basmala header strings incl. surahs 95/97, or a dataset
version containing them; (4) credit wording they require. A draft letter
for audio is in `AUDIO_SOURCE.md`; the same structure applies here. No
contact was made during this research.

## 5. Tanzil — cross-check and hizb boundaries only

Sources: https://tanzil.net/download/ , https://tanzil.ca/docs/text_license ,
https://tanzil.net/docs/Quran_Metadata (all 23 Dec 2026).

### 5.1 Text types and formats (`VERIFIED` on the download page)

- Latest text release: **Version 1.1, February 2021**.
- Text types: Simple, Simple (Plain), Simple (Minimal), Simple (Clean),
  **Uthmani**, Uthmani (Minimal). (Simple = imla'i spelling family;
  Uthmani = Uthmani script per the Madinah Mushaf.)
- Output formats: Text, Text (with aya numbers), XML, SQL (MySQL dump).
- Download options: pause marks, sajdah signs, rub-el-hizb signs,
  superscript alefs, tatweel below superscript alefs, plus two
  me_quran-font-specific options. The downloader must tick agreement to
  the Terms of Use. Tanzil asks app/website users to join its mailing list
  for critical text updates and to link to tanzil.net.

### 5.2 Licence (`VERIFIED`, https://tanzil.ca/docs/text_license)

Copyright (C) 2007–2021 Tanzil Project, **Creative Commons Attribution
3.0**, with these terms of use (faithful summary; short quotes):

- "Permission is granted to copy and distribute verbatim copies of this
  text, but **CHANGING IT IS NOT ALLOWED**."
- The text may be used in any website or application provided the source
  (Tanzil Project) is clearly indicated and a link is made to tanzil.net
  so users can track changes.
- The copyright notice must be included in all verbatim copies and
  reproduced appropriately in files derived from or containing a
  substantial portion of the text.

Note the tension a lawyer would flag: CC BY 3.0 normally permits
adaptation; Tanzil's terms forbid changing the text. The project complies
with the stricter reading: verbatim only, attribution + link + notice
wherever Tanzil material is used or stored.

### 5.3 Metadata and the hizb role (`VERIFIED`)

- Tanzil Quran Metadata **v1.0** (`quran-data.js`, fetched to `/tmp`,
  25,096 B, SHA-256 in §8) header: Copyright (C) 2008–2009 Tanzil.info,
  **Creative Commons Attribution 3.0**.
- Contents: sura data (start offset, ayah count, revelation order, ruku
  count, Arabic/transliterated/English names, Meccan/Medinan), and
  partitioning: **juz, hizb quarters (`HizbQaurter` in the file's own
  spelling), manzil, ruku, page**, plus sajda locations/types.
- Role in this project (D-02): (a) **cross-check** — an independent
  Uthmani text to diff against the Complex text during import validation,
  with every difference reported, never auto-corrected from Tanzil;
  (b) **hizb-quarter boundaries** (240 quarters ⇒ 60 hizb), because the
  Complex dataset has no hizb field (§2.2). Juz/page boundaries from
  Tanzil are cross-checks only; the Complex `jozz`/`page` fields are
  authoritative for display. If Tanzil metadata ships in the app, CC BY
  attribution applies; if it is only a build-time input, attribution is
  still recorded in the provenance report.

## 6. Madinah rendering strategy (D-03)

v1 renders **Unicode text paginated by the dataset's `page` field**. It
does not claim line-for-line identity with the printed mushaf.

Design rules that follow from the verified data:

1. **Page = dataset page.** Each of the 604 pages shows exactly the ayahs
   whose `page` equals that page, in `id` order, set in the matching
   unmodified Hafs font. Page breaks therefore match the Madinah Mushaf
   exactly even though line breaks reflow with screen width and text
   scale (D-17: at large scales the page scrolls vertically; page 1 is
   rightmost, drag left-to-right to advance, in both interface languages).
2. **Line data is metadata, not layout.** `line_start`/`line_end` are
   stored and used for validation (e.g. an ayah never spans pages in this
   dataset's pagination; first/last ayah of each page) and optionally for
   a future "printed line" hint. v1 does not force 15 justified lines:
   forcing them with a reflowable Unicode font would require stretching
   (kashida insertion = text modification) or shrinking below readability.
3. **Surah plates and basmala headers** are rendered as separate header
   elements above the ayah flow (plate from `sora_name_ar` in the Hafs
   font; header per §26.1 once §3 is unblocked). They are not ayah rows,
   carry no ayah number, and are excluded from search/bookmark ayah
   identity. Until headers are sourced, the reader cannot be called
   complete (CT-06) — this is a Phase 2 gate, not a cosmetic gap.
4. **Ayah-number marks:** `aya_text` already ends with NBSP + Arabic-Indic
   number (§2.2). v1 displays the stored text as-is so the mark renders in
   the Hafs font exactly as the Complex encoded it. Any alternative
   (stripping and drawing a custom medallion) happens only in a tested
   display function, never in stored data, and must be screenshot-tested
   (RD-03 pages 1, 2, 42, 293, 604).
5. **No text transformation for display:** no normalization, no mark
   insertion/removal, no kashida, no font substitution. If a glyph is
   missing on a device, that is a font-bundling bug to fix by shipping the
   correct unmodified font, not by editing text.
6. **Search** runs over `aya_text_emlaey` with the §31/D-11 matching
   rules; results display the `aya_text` form. The two fields are never
   mixed within one string.
7. **Later option (post-v1, licence permitting):** per-page QCF glyph
   fonts (one font per page, word-glyph encoding) reproduce the exact
   15-line layout including plates and basmala lines. Secondary evidence
   (23 Dec 2026): 604 page fonts, large total size (one project reports
   ~208 MB raw), glyph codes meaningless outside their page font, and
   licence routed through the Complex/Quran Foundation terms rather than
   a clear open licence (https://github.com/MihrabHQ/Mihrab/blob/HEAD/docs/mushaf-font-rendering-plan.md).
   Status: `UNVERIFIED` for this project; requires its own licence check
   and owner decision. It is not a substitute for unblocking §3, because
   search, accessibility text, and ayah identity still need the Unicode
   dataset.

## 7. Adhkar, UI font, and icons (brief)

### 7.1 Hisn al-Muslim adhkar rights — `UNVERIFIED`, permission required

- The compilation (by Dr Sa'id ibn Ali ibn Wahf al-Qahtani) is a modern
  authored/edited work: selection, ordering, chaptering, references, and
  any translation/transliteration are rights-bearing even though the
  underlying supplications are classical. No open licence for the book was
  found. Secondary evidence shows apps using it **under written
  permission** (e.g. IslamHouse edition, ISBN 978-603-01-8927-4, used
  "with the written permission of IslamHouse":
  https://unsana.app/en/licenses), while various code repositories that
  embed its data carry MIT/GPL/CC labels that cover only their own code or
  editorial layer and cannot grant rights in the book.
- Position per D-05 stands: **ship only Qur'anic adhkar referenced from
  the `ayahs` table until Hisn al-Muslim rights and review are approved**
  (AD-02/AD-03). Owner route: written permission from the publisher of
  the exact edition to be used, naming app use, languages, and commercial
  terms; counts/references taken from that edition, never from memory
  (D-16).

### 7.2 IBM Plex Sans Arabic (UI font) — OFL 1.1 `VERIFIED`

- Licence file (IBM Plex repository): "Copyright © 2017 IBM Corp. with
  Reserved Font Name 'Plex'. This Font Software is licensed under the
  **SIL Open Font License, Version 1.1**"
  (https://github.com/brief/plex/blob/4250111920289856b9f8152ad36ff2f1db7672f5/IBM-Plex-Sans-Arabic%2Ffonts%2Fttf%2Flicense.txt).
- OFL 1.1 permits use, embedding, modification, and redistribution
  (including commercial apps) provided the font is not sold by itself,
  the copyright/licence notices travel with the files, modified versions
  do not use the Reserved Font Name "Plex", and derivatives stay under
  OFL. Ship the `OFL.txt` with the fonts and list it in the app licences
  screen. UI font only — never for Qur'an text display (D-02 font rules).

### 7.3 Icon set candidate — Material Symbols, Apache 2.0 `VERIFIED`

- Google's Material Symbols (current set; Material Icons is the legacy
  set) are available "to incorporate into your products under the
  **Apache License Version 2.0**"; attribution in an about screen is
  welcomed but not required (https://github.com/google/material-design-icons).
- Apache 2.0 duties: include the licence text with redistributed copies,
  preserve copyright notices, state changes if icons are modified; no
  trademark rights. Candidate alternative Lucide is ISC-licensed
  (Feather-derived icons MIT) per secondary comparison; either is
  licence-safe. Pick one set, pin its version, and record it in the asset
  licence inventory. Icons are UI only; no icon may depict Qur'anic text.

## 8. Files fetched for inspection (all in `/tmp`, none committed)

| File | Source | Size (B) | SHA-256 |
|---|---|---|---|
| `kfgqpc-home.html` | https://qurancomplex.gov.sa/ | 279,990 | `c27d4f613029db51a91667322e921869d147ddf10e4780572ab81c79cfbf0404` |
| `kfgqpc-fonts.html` | https://qurancomplex.gov.sa/fonts | 183,426 | `3b3fd3554083c1a8aa22cc0a75a8e84febf0469701f8837277e578a012bbced0` |
| `hafsData_v18_mirror.csv` | unofficial mirror (see §2) | 2,441,337 | `e6a4df4f2dedf2ba432a3d10384a0fac30d1496e097ba21a70acec5e417bacf6` |
| `hafs.18_mirror.ttf` | unofficial mirror (see §2) | 242,368 | `a0636e68e375af9552470d67773936f54d536e6586ce2608311b2fe7f9cbec3a` |
| `tanzil-download.html` | https://tanzil.net/download/ | 7,115 | `20c5ef2033d752d45602fd3d0932df394991e4ce9b8b3c9bd00e5c581b7b307a` |
| `quran-data.js` | https://tanzil.net/res/text/metadata/quran-data.js | 25,096 | `9e9930c592aaa34b5c7a79ff4e99ffdc782263a266090bfe2c49e4ed4bac4ca4` |

Mirror hashes prove only what was inspected; they are **not** provenance
for shipping. The owner-supplied official archive gets its own SHA-256
recorded in the provenance report (§44) before any import.

## 9. Blockers and owner decisions

1. **BLOCKED — official dataset acquisition.** Owner: supply the official
   archive in `data/source/` or authorize/perform the Complex letter
   (§4.3). Until then Phase 2 import has no lawful official input.
2. **BLOCKED — basmala headers incl. 95/97** (§3). Resolved by the same
   archive if it includes the font/Word folder, or by the Complex's reply.
3. **Decision — D-02 field name.** Amend `aya_text_unicode` → `aya_text`
   for v18, or wait for a newer official version and re-verify. (Spec
   change is the owner's; the mapping must be recorded either way.)
4. **Decision — distribution intent** (§43) interacts with §4: a free
   public release vs any income changes what must be asked of the Complex
   (and of audio/adhkar rights holders). Personal/closed testing does not
   grant redistribution rights.
5. **UNVERIFIED — font version lineage** (0.18 vs 2.2/v22). Settle from
   the archive; never pair across versions.

## 10. Sources (accessed 23 December 2026)

Official / primary:

- King Fahd Complex homepage — https://qurancomplex.gov.sa/
- King Fahd Complex fonts — https://qurancomplex.gov.sa/fonts
- D-02 URL (404 on access date) — https://qurancomplex.gov.sa/quran-dev/
- Tanzil download — https://tanzil.net/download/
- Tanzil text licence — https://tanzil.ca/docs/text_license
- Tanzil metadata docs — https://tanzil.net/docs/Quran_Metadata
- Tanzil metadata file — https://tanzil.net/res/text/metadata/quran-data.js
- IBM Plex Sans Arabic licence — https://github.com/brief/plex/blob/4250111920289856b9f8152ad36ff2f1db7672f5/IBM-Plex-Sans-Arabic%2Ffonts%2Fttf%2Flicense.txt
- Material Symbols — https://github.com/google/material-design-icons

Secondary (labelled `UNVERIFIED` wherever used above):

- Unofficial KFGQPC data mirror — https://github.com/thetruetruth/quran-data-kfgqpc
- Mutqin sources/licences — https://docs.mutqin.dev/en/sources/
- Mus7af sources — https://mus7af.com/en/sources/
- Fitrah licences (reported written permission) — https://fitrah-app.com/en/licenses
- Saudi Press Agency, digital mushaf free-use report (2014) — https://www.spa.gov.sa/1184590
- QCF rendering plan (sizes/licence route) — https://github.com/MihrabHQ/Mihrab/blob/HEAD/docs/mushaf-font-rendering-plan.md
- KFGQPC Basmalah font reference — https://read.juzzquran.com/fonts
- Unsana licences (Hisn al-Muslim written permission) — https://unsana.app/en/licenses
