# ADR-003: King Fahd Complex developer data as Qur'an source

- **Status:** Accepted-by-spec (D-01/D-02), BLOCKED 23 Dec 2026: official developer URL 404, platform 'coming soon'
- **Date:** 23 December 2026
- **Spec:** `MASTER_SPECIFICATION.md` v4.1

## Decision

Display aya_text_unicode with the Hafs font from the same dataset version; search aya_text_emlaey; Tanzil cross-check only. Phase 0 finding: official acquisition BLOCKED (qurancomplex.gov.sa/quran-dev/ 404, no Hafs font on current fonts page, no published dataset licence). Historical v18 mirror inspected: display field is `aya_text` not `aya_text_unicode` (D-02 one-word amendment needed), no hizb field, no basmala header rows (95/97 BLOCKED). Owner supplies official archive in data/source/ or writes to the Complex. Evidence: docs/phase0/CONTENT_SOURCE.md.

## Consequences

Never pair text and font from different sources. If download is impossible, CT-02 is BLOCKED until owner supplies archive in data/source/.
