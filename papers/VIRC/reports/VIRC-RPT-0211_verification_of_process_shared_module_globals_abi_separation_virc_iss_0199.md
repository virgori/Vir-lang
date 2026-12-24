---
id: "VIRC-RPT-0211"
type: "REPORT"
domain: "VIRC"
title: "Verification of process-shared module globals ABI separation (VIRC-ISS-0199)"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "compiler/src/lower/lir_to_mc"
  - "compiler/src/backend"
  - "stdlib/vir/thread"
related:
  issues:
    - "VIRC-ISS-0199"
  plans:
    - "VIRC-PLN-0179"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "concurrency"
  - "globals"
  - "arena"
  - "abi"
---

# VIRC-RPT-0211 — Verification of process-shared module globals ABI separation (VIRC-ISS-0199)

## 1. Executive Summary

Separated process-shared module global storage from the per-thread bump-arena runtime header (`x28`/`r15`) via `ABI_GLOBALS_PTR_OFFSET` (`[hdr + 32]`), bumped `virc` to **`2026.2.124` (self-hosted)** with a bit-exact 3-stage bootstrap, replaced the 32 KB `memcpy` spawn workaround in `stdlib/vir/thread/thread.vri` with an 8-byte pointer copy, and verified multi-threaded shared global mutation + per-thread `arena:` execution (`MEM-THREAD-GLOB-001`) on both macOS ARM64 and physical Windows 11 x86-64 (`vir-windows`), plus clean ELF cross-compiles for Linux ARM64 & Linux x86-64. Verdict: **READY_FOR_CLOSE**.

## 2. Source Issues

- `VIRC-ISS-0199`

## 3. Source Plans

- `VIRC-PLN-0179`

## 4. Implementation Summary

Introduced `ABI_GLOBALS_PTR_OFFSET = 32` pointing to the single process-wide module globals table (`hdr_main + 64`, `ABI_GLOBALS_BASE = 64`), updated startup initializers across all native backends, indirected `MIR_INTR_GLOBAL_LOAD` / `MIR_INTR_GLOBAL_STORE` through `[hdr + 32]` on ARM64 and Windows x86-64 (while preserving RIP-relative `_vir_globals` on Linux/FreeBSD x86-64), and updated `native_thread_spawn` to share the 8-byte globals pointer across worker threads.

## 5. Changes by Component

- **MC ABI (`compiler/src/ir/mc/mc.vri`):** Added and exported `ABI_GLOBALS_PTR_OFFSET = 32`; moved `ABI_GLOBALS_BASE` to `64`.
- **Entry Initialization (`compiler/src/backend/mc_encoder_arm64/finalize.vri`, `mc_encoder_x86_64.vri`, `pe/stubs_x86_64/entry_io.vri`, `pe/stubs_arm64.vri`, `ir/mc/mc_printer/stubs_arm64.vri`):** Initialized `[hdr + 32] = hdr + 64` at startup; compacted redundant zero-store `[r15 + 8] = 0` in PE x86-64 `_start` to stay within the 256-byte slot limit.
- **Global Lowering (`compiler/src/lower/lir_to_mc/{arm64,x86_64}/intrinsics_core.vri`, `compiler/src/lower/lir_codegen/intrinsics/core.vri`, `compiler/src/lower/lir_codegen_x86/intrinsics.vri`):** Indirected `MIR_INTR_GLOBAL_LOAD` and `MIR_INTR_GLOBAL_STORE` through `[x28/r15 + 32]` (`x16` / `r10` scratch).
- **Thread Runtime (`stdlib/vir/thread/thread.vri`):** Replaced 32 KB `memcpy(arena + 32, parent_hdr + 32, 32672)` with copying only `[parent_hdr + 32] -> [arena + 32]`; moved worker trampoline `ctx` from `arena + 32704` to `arena + 64` (disjoint from Win32 API caches `[32680..32736]`) and initialized `active_mark = 0`.
- **Tests (`tests/memory_contract/thread_shared_globals_and_per_thread_arena.vri`, `manifest.tsv`):** Added `MEM-THREAD-GLOB-001`.

## 6. Deviations from Plan

None.

## 7. Verification

- **3-Stage Bit-Exact Self-Host Bootstrap (`virc 2026.2.124`):**
  - Stage-1 -> Stage-2 -> Stage-3 converged bit-exact (`7160348 bytes code`, `cmp` exit 0).
  - `python3 tools/bump_virc_version.py --check`, `python3 tools/sync_virc.py --check`, `python3 tests/test_virc_version_policy.py`: **PASS**.
- **Cross-Platform Runtime Verification (`MEM-THREAD-GLOB-001` — 4 threads x 100 iters mutating shared `g_sum` under `Mutex` + per-thread `arena:`):**
  - macOS ARM64 (native): `400 / 400` — **PASS**.
  - Physical Windows 11 x86-64 (`vir-windows`): `400 / 400` — **PASS**.
  - Linux ARM64 (`--target linux-arm64`): clean ELF emission (`445032 bytes code`) — **PASS**.
  - Linux x86-64 (`--target linux-x86_64`): clean ELF emission (`295344 bytes code`, RIP-relative `_vir_globals`) — **PASS**.
- **Test Suites:**
  - `./run_tests.sh 27`: **184/184 PASS** (162/162 memory contracts at `-O0` + `LIFETIME` `-O0`..`-O3` 12/12 + intrinsics & perf contracts). *(Pre-existing `MEM-DEEP-004` at `-O2`/`-O3` remains tracked separately in `VIRC-ISS-0204`.)*
  - `./run_tests.sh 34`: **8/8 PASS**.

## 8. Acceptance Criteria

- [x] Worker threads mutating a module-level `var g_sum: int` under a `Mutex` are observed by the main thread on macOS ARM64 and live Windows 11 x86-64, with clean cross-compilation to Linux ARM64 & Linux x86-64.
- [x] Per-thread bump-arena allocation (`arena:`) remains lock-free and race-free per thread.
- [x] 3-stage bit-exact self-host bootstrap and Group 27 / Group 34 test suites pass.

## 9. Known Limitations

- Backing globals storage in main's header accommodates up to 4,076 8-byte slots (`[hdr + 64 .. hdr + 32671]`). Because globals are now addressed through the `[hdr + 32]` pointer, growing beyond 4,076 slots in the future requires only pointing `[hdr + 32]` at a larger allocation with zero codegen ABI change.
- Linux ARM64 and Linux x86-64 were cross-compile verified on this macOS host (not executed in a Linux VM during this turn).

## 10. Remaining Work

- Dedicated closure commit transitioning `VIRC-ISS-0199` from `RESOLVED` to `CLOSED` once `papers/REGISTRY.yaml` is cleanly staged.

## 11. Conclusion

`VIRC-ISS-0199` is verified and **READY_FOR_CLOSE** on `virc 2026.2.124 (self-hosted)`.

## 12. Related Papers

### Issues

- `VIRC-ISS-0199`

### Plans

- `VIRC-PLN-0179`

### Reports

- None

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Verification report accepted for VIRC-ISS-0199 on virc 2026.2.124 |
