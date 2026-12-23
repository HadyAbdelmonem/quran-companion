# ADR-009: Minimum Android API 24 / iOS 15.4

- **Status:** Amended 23 December 2026 by owner decision: iOS floor raised 15.0 → 15.4 (Tilawa requirement, proven by CI run #1 failure); Android API 24 unchanged. Historical: D-06 default was iOS 15, flutter_onnxruntime would need iOS 16 if ever adopted.
- **Date:** 23 December 2026
- **Spec:** `MASTER_SPECIFICATION.md` v4.1

## Decision

Raise only if the recitation runtime or a critical dependency requires it, with documented evidence and owner decision. That happened: CI run #1 (51393992924) failed because tilawa-sdk requires iOS 15.4; owner chose 15.4 on 23 December 2026, applied to all IPHONEOS_DEPLOYMENT_TARGET entries.

## Consequences

See docs/phase0/TOOLCHAIN_MATRIX.md and TILAWA_FEASIBILITY.md. Recommendation: keep API24/iOS15 for foundation; decide raise only after device spike.
