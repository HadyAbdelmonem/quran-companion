# ADR-008: CI is build source of truth; owner Windows for devices

- **Status:** Proposed (§42), awaiting owner phase-gate confirmation
- **Date:** 23 December 2026
- **Spec:** `MASTER_SPECIFICATION.md` v4.1

## Decision

GitHub Actions: Linux for Android + tests, macOS runner for iOS no-codesign. Agent VM: code, docs, unit tests when toolchain present. Owner Windows: device testing and final Android builds. Workflow files are added by the owner himself (§41).

## Consequences

Unredistributable datasets never enter the public repo or public release assets; CI fetches them per §42.2.
