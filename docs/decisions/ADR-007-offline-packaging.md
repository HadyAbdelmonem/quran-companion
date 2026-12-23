# ADR-007: Bundled text; audio and model downloaded on request

- **Status:** Accepted-by-spec (§14, D-07)
- **Date:** 23 December 2026
- **Spec:** `MASTER_SPECIFICATION.md` v4.1

## Decision

Qur'an text, search, bookmarks, progress, adhkar and settings work offline from install. Audio downloads per reciter/surah/juz; recitation model downloads once on request, pinned version + SHA-256, no automatic updates.

## Consequences

App must not describe recitation AI as offline-available before its model is installed (§14.3).
