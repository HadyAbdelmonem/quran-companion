# ADR-006: Self-check first; Tilawa candidate behind validation gates

- **Status:** Accepted-by-spec (§8/§30), feasible-with-risks 23 Dec 2026, adoption PENDING device spike + thresholds
- **Date:** 23 December 2026
- **Spec:** `MASTER_SPECIFICATION.md` v4.1

## Decision

Build self-check mode with no model first. Tilawa V5 is a candidate only; integration requires the Phase 0 feasibility report, a real-device spike, and the §30 thresholds on a consented corpus. Pronunciation/Tajweed flag off by default (D-13); analysis after recording is baseline (D-14).

## Consequences

Phase 0: current Tilawa code+weights MIT (NPL-1.2 only retired 0.x assets, never use); tilawa_sdk 2.5.1 experimental, Flutter ≥3.41, Android API 24, iOS 15.4; telemetry ON by default must be disabled and problem-report upload never wired; accuracy claims near thresholds but phone performance unmeasured. Uncertain output is never a confirmed error. No recording leaves the device; any problem-report feature that can send audio stays disabled.
