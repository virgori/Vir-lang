---
id: "VIRC-PLN-0179"
type: "PLAN"
domain: "VIRC"
title: "Separate process-shared module globals pointer from per-thread bump arena (VIRC-ISS-0199)"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0211"
supersedes: null
superseded_by: null
tags:
  - "concurrency"
  - "globals"
  - "arena"
  - "abi"
---

# VIRC-PLN-0179 — Separate process-shared module globals pointer from per-thread bump arena (VIRC-ISS-0199)

## 1. Objective

Separate process-shared module global storage from the per-thread bump-arena runtime header (`x28`/`r15`) so worker threads observe and mutate the same module-level global variables while retaining private lock-free per-thread bump arenas across macOS, Linux, and Windows.

## 2. Source Issues

- `VIRC-ISS-0199` (follow-up to `VIRC-ISS-0196`).

## 3. Scope

- Define `ABI_GLOBALS_PTR_OFFSET = 32` and move main-thread backing globals start to `ABI_GLOBALS_BASE = 64` in `compiler/src/ir/mc/mc.vri`.
- Initialize `[hdr + 32] = hdr + 64` at startup in ARM64 Mach-O/ELF (`finalize.vri`), x86-64 ELF (`mc_encoder_x86_64.vri`), Windows PE x86-64 (`entry_io.vri`), Windows PE ARM64 (`stubs_arm64.vri`), and ARM64 asm stubs (`mc_printer/stubs_arm64.vri`).
- Indirect `MIR_INTR_GLOBAL_LOAD` / `MIR_INTR_GLOBAL_STORE` through `[hdr + 32]` on ARM64 and Windows x86-64 (Linux/FreeBSD x86-64 already use RIP-relative `_vir_globals`).
- Replace the 32 KB `memcpy` workaround in `stdlib/vir/thread/thread.vri` with copying the 8-byte shared globals pointer `[parent_hdr + 32] -> [worker_arena + 32]`, placing worker `ctx` at `arena + 64`.

## 4. Current Architecture

ARM64 and Windows x86-64 addressed module globals directly at `[x28/r15 + 32 + slot*8]`. Because `native_thread_spawn` gave each worker thread its own 4 MB arena in `x28`/`r15` and copied 32 KB at spawn time, globals were isolated per-thread snapshots rather than shared process state.

## 5. Proposed Architecture

Adopt Option A from `VIRC-ISS-0199`: store a single 8-byte pointer `ABI_GLOBALS_PTR_OFFSET` at `[x28/r15 + 32]` pointing to the process-wide shared globals table (`hdr_main + 64` on startup). Worker threads copy only that 8-byte pointer so all threads read/write the exact same globals backing memory while keeping `bump_curr`, `heap_end`, `active_mark`, `perm_end`, and `stack_limit` strictly thread-local.

## 6. Design Decisions

- Choose Option A (`ABI_GLOBALS_PTR_OFFSET = 32`) for uniform zero-relocation cross-target support across Mach-O, ELF, and PE32+ (ARM64 + x86-64) with zero extra startup syscalls.
- Compact redundant zero-store `[r15 + 8] = 0` in PE x86-64 `_start` (already guaranteed zero by `VirtualAlloc`) so the entry stub stays within the strict 256-byte PE slot budget.
- Move worker trampoline `ctx` from `arena + 32704` to `arena + 64` so it never overlaps Windows API cache slots `[32680..32736]`.

## 7. Implementation Plan

1. Update `mc.vri` ABI constants and exports.
2. Update entry-point initializers across ARM64, x86-64 ELF, PE x86-64, PE ARM64, and ARM64 asm printer.
3. Update `MIR_INTR_GLOBAL_LOAD` / `MIR_INTR_GLOBAL_STORE` in `lir_to_mc` and `lir_codegen`.
4. Update `stdlib/vir/thread/thread.vri` spawn setup.
5. Bump `virc` to `2026.2.124`, complete 3-stage bit-exact self-hosting bootstrap, and verify `MEM-THREAD-GLOB-001` on macOS ARM64, live Windows 11 x86-64, and Linux cross-targets.

## 8. Compatibility

Binary-internal ABI change absorbed transparently during 3-stage bootstrap (`Stage-2 == Stage-3` bit-exact). No Vir source syntax or public API breaking changes.

## 9. Migration

None required; existing single-threaded and multi-threaded Vir code gains true shared module globals automatically upon recompilation.

## 10. Validation Plan

- 3-stage bit-exact self-hosting bootstrap (`virc 2026.2.124`).
- `MEM-THREAD-GLOB-001` (`tests/memory_contract/thread_shared_globals_and_per_thread_arena.vri`): 4 threads x 100 iterations mutating shared `g_sum` under `Mutex` + per-thread `arena:` allocations, run on macOS ARM64 and live Windows 11 x86-64, and cross-compiled for Linux ARM64 & x86-64.
- Full `./run_tests.sh 27` and `./run_tests.sh 34`.

## 11. Risks

- PE `_start` 256-byte slot overflow — enforced at compile time by `pe_verify_and_pad_slot` and resolved by removing redundant zero write.

## 12. Rollback Strategy

Revert the `ABI_GLOBALS_PTR_OFFSET` edits in `mc.vri`, backend entry stubs, global load/store lowering, and `thread.vri`, re-sync `virc.vri`, and rebuild.

## 13. Exit Criteria

- [x] `MEM-THREAD-GLOB-001` outputs `400 / 400` on macOS ARM64 and live Windows 11 x86-64, and compiles cleanly for Linux ARM64 & x86-64.
- [x] 3-stage self-hosting bootstrap is bit-exact (`virc 2026.2.124`).
- [x] Group 27 and Group 34 suites pass 100%.

## 14. Related Papers

### Issues

- `VIRC-ISS-0199`

### Plans

- None

### Reports

- `VIRC-RPT-0211`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Plan created and completed for VIRC-ISS-0199 on virc 2026.2.124 |
