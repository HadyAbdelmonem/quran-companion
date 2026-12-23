# ADR-005: Per-ayah MP3 catalog, Husary + Minshawi murattal, data-driven source

- **Status:** Accepted-by-spec (D-04), permission PENDING_HUMAN before public release
- **Date:** 23 December 2026
- **Spec:** `MASTER_SPECIFICATION.md` v4.1

## Decision

One MP3 per ayah, downloadable for offline playback, catalog data-driven so the source can be replaced. EveryAyah verified: pattern everyayah.com/data/{folder}/{SSS}{AAA}.mp3, Range/resume works, MD5 manifests published. Husary basmala inside first-ayah file (no SSS000); Minshawi separate SSS000 except surah 9. Totals approx Husary128 2.47GB / Husary64 1.23GB / Minshawi128 1.67GB. No app-use licence found: BLOCKED for public release; draft permission letter in docs/phase0/AUDIO_SOURCE.md §9.

## Consequences

Never bundle or re-host audio without written permission. Basmala heard exactly once at surah start (§26.1).
