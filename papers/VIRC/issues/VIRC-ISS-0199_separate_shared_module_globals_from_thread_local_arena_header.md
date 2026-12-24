---
id: "VIRC-ISS-0199"
type: "ISSUE"
domain: "VIRC"
title: "Separate process-shared module globals (.data/.bss) from per-thread bump-arena runtime header (x28/r15)"
status: "RESOLVED"
severity: "S1"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/src/lower/lir_to_mc"
  - "compiler/src/backend"
  - "stdlib/vir/thread"
related:
  issues:
    - "VIRC-ISS-0196"
  plans:
    - "VIRC-PLN-0179"
  reports:
    - "VIRC-RPT-0211"
supersedes: null
superseded_by: null
tags:
  - "concurrency"
  - "globals"
  - "arena"
  - "abi"
  - "architecture"
---

# VIRC-ISS-0199 — Separate process-shared module globals (.data/.bss) from per-thread bump-arena runtime header (x28/r15)

## 1. Summary

Vir currently stores module-level global variables (`var g_foo = ...`) at `[x28 + 32 + slot*8]` (ARM64) and `[r15 + 32 + slot*8]` (x86-64) inside the same 32 KB runtime header block that holds the **per-thread** bump-allocator state (`bump_curr`, `heap_end`, `stack_limit`). Because each spawned worker thread receives its own private 4 MB arena in `x28`/`r15` to avoid racing on `bump_curr`, module globals inadvertently become isolated per-thread copies rather than process-shared globals.

## 2. Context

Exposed during `VIRC-ISS-0196` on native Windows x86-64: `test_tpool.exe` updated `var g_sum: int = 0` from worker threads, and the main thread still observed `0` because workers mutated their own private `r15` arena copy instead of shared process memory. While `VIRC-ISS-0196` snapshotted parent globals at spawn time (unblocking read-only Win32 function pointer tables), true shared mutable globals and cross-thread atomic globals require separating process-shared `.data`/`.bss` storage from thread-local arena storage.

## 3. Expected Behavior

- Module-level globals live in a dedicated process-shared `.data`/`.bss` segment (addressed RIP-relative / ADRP+ADD) or a single shared globals base pointer stored in the runtime header, visible to all threads in the process.
- `x28` (ARM64) and `r15` (x86-64) remain purely **thread-local** runtime/arena state (`bump_curr`, `heap_end`, `stack_limit`, `argc`/`argv` pointer, shared globals pointer).

## 4. Actual Behavior

Module globals are addressed directly at `[x28 + 32 + off]` / `[r15 + 32 + off]`, making them per-thread snapshots rather than shared across threads.

## 5. Reproduction

Spawn a worker thread (or `ThreadPool` worker) that mutates a module-level `var g_counter: int = 0` (even under a `Mutex`), join the thread, and read `g_counter` on the main thread -> main thread still reads `0`.

## 6. Evidence

- `VIRC-ISS-0196` (`test_tpool.exe` printed `0` for `g_sum` while `test_tpool_heap.exe` using heap `alloc(8)` printed `100`).
- `compiler/src/ir/mc/mc.vri:90`: `const ABI_GLOBALS_BASE: 32; # module global slots start at base + 32`.

## 7. Scope

- `compiler/src/lower/lir_to_mc/{arm64,x86_64}/` (`MIR_INTR_GLOBAL_LOAD` / `MIR_INTR_GLOBAL_STORE` lowering).
- `compiler/src/backend/{macho,elf,pe}/` (dedicated `.bss`/`.data` globals section or shared globals pointer slot in runtime header).
- `stdlib/vir/thread/thread.vri` (remove 32 KB `memcpy` workaround once globals are genuinely shared).

## 8. Impact

Fixes fundamental multi-threaded global visibility across macOS, Linux, and Windows, removes the 32 KB per-thread spawn `memcpy` overhead, and removes the 4092-slot fixed header limit on module globals.

## 9. Preliminary Analysis

Two clean architectural options:
1. **Option A (fastest, zero linker reloc churn):** Store a single `ABI_GLOBALS_PTR_OFFSET` pointer in `[x28/r15 + 32]` pointing to a single process-wide heap/mmap globals block; worker threads copy only that 8-byte pointer so all threads read/write the exact same globals memory.
2. **Option B (canonical native ABI):** Emit a dedicated `__vir_globals` symbol in `.bss`/`.data` across Mach-O, ELF, and PE32+ and address globals via PC-relative `ADRP+ADD` / `RIP+disp32`.

## 10. Acceptance Criteria

- [ ] A worker thread mutating a module-level `var g_sum: int` under a `Mutex` is observed by the main thread across macOS ARM64, Linux ARM64, Linux x86-64, and Windows x86-64.
- [ ] Per-thread bump-arena allocation (`arena:`) remains lock-free and race-free per thread.
- [ ] 3-stage bit-exact self-host bootstrap and full multi-target `vir-test` suite pass.

## 11. Related Papers

- `VIRC-ISS-0196`

## 12. Revision History

| 2026-12-22 | Linked VIRC-PLN-0179 |
| 2026-12-22 | Linked VIRC-RPT-0211 |
- 2026-12-22: Opened following `VIRC-ISS-0196` multi-threaded global visibility audit.
