# ADR-001: Flutter + Rust core via flutter_rust_bridge

- **Status:** Accepted-by-spec (§1.1, §2.1, §4)
- **Date:** 23 December 2026
- **Spec:** `MASTER_SPECIFICATION.md` v4.1

## Decision

Flutter/Dart UI with a mandatory Rust core for text integrity, search normalization (§31), revision scheduling (§32) and deterministic domain rules, bridged with flutter_rust_bridge (version pinned from Phase 0 toolchain matrix).

## Consequences

Rust must carry real, tested logic, never a demo. Bridge code is generated and committed per bridge guidance; versions of the Dart package and Rust crate must match.
