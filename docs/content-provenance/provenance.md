# Content provenance report

- Source version: `King Fahd Complex Uthmanic Hafs data v2.0 (2022-09-07, update 13.0)`
- Display field mapping: `aya_text` (source) → `canonical_text`
  (recorded explicitly; D-02 names `aya_text_unicode`, v18 files use
  `aya_text` — see docs/phase0/CONTENT_SOURCE.md §2.2)
- Dataset SHA-256: `a0ddb5c46586d29527eaa544df098d2c63590f7415a1a034129feb67b464c62b`
- Counts: 114 surahs, 6236 ayahs,
  30 juz, 60 hizb, 604 pages
  (CT-01 expected {'surahs': 114, 'ayahs': 6236, 'juz': 30, 'hizb': 60, 'pages': 604})
- Basmala headers: 112 supplied from source form;
  none for surahs 1 and 9; 95/97 shadda form checked (CT-06)
- Tanzil cross-check (compare only): 783 differing references (investigate; never auto-correct from Tanzil).
- Per-ayah SHA-256 values are in the seed JSON (`content_hash`);
  altering one character makes `tool/check_content_integrity.py` fail
  (CT-04).

## CT-03 page spot checks

| Ref | Expected page | Actual page |
|---|---|---|
| 1:1 | 1 | 1 |
| 2:1 | 2 | 2 |
| 2:255 | 42 | 42 |
| 18:1 | 293 | 293 |
| 36:1 | 440 | 440 |
| 67:1 | 562 | 562 |
| 78:1 | 582 | 582 |
| 114:6 | 604 | 604 |
