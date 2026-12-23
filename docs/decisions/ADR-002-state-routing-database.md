# ADR-002: Riverpod + GoRouter + Drift/SQLite

- **Status:** Accepted-by-spec (§2.1, §4.1, §12/§39), versions awaiting Phase 0 matrix
- **Date:** 23 December 2026
- **Spec:** `MASTER_SPECIFICATION.md` v4.1

## Decision

Riverpod for state, GoRouter for navigation, Drift over SQLite for structured local persistence with migrations; shared_preferences only for trivial settings if needed at all (settings table preferred).

## Consequences

Two databases: main + recitation.db (§26.2). Schema source of truth is §39.
