---
id: "VIRC-ISS-0193"
type: "ISSUE"
domain: "VIRC"
title: "x86-64 prologue/epilogue shrink-wrapping, nothrow r12 error-channel elision, and constant-size fast-path bump-arena lowering"
status: "OPEN"
severity: "S1"
priority: "P1"
created: "2026-12-21"
updated: "2026-12-22"
owners:
  - "compiler-team"
components:
  - "compiler/src/lower/lir_to_mc"
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/backend"
related:
  issues: []
  plans:
    - "VIRC-PLN-0182"
  reports:
    - "VIRC-RPT-0215"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "performance"
  - "shrink-wrapping"
  - "nothrow"
  - "arena"
  - "parity"
---

# VIRC-ISS-0193 — x86-64 prologue/epilogue shrink-wrapping, nothrow r12 error-channel elision, and constant-size fast-path bump-arena lowering

## 1. Summary

Recursive and allocation-heavy benchmarks on x86-64 (`virc 2026.2.112`) show a large gap vs ARM64 — `BCH-004 bintrees` is `4.31x` vs C `-O3` (ARM64 `1.59x–1.78x`) and `BCH-003 fib` is `2.74x` vs C `-O3` (ARM64 `1.19x–1.22x`) — because x86-64 unconditionally executes the full callee-saved prologue/epilogue + stack-overflow check on base-case exits, emits redundant `r12` error-channel checks after nothrow calls, and has not folded constant-size bump-arena allocations into compact `[r15]` fast-paths (`VIRC-ISS-0172`).

## 2. Context

Both `fib` and `bintrees` execute tens to hundreds of millions of small recursive calls and/or small fixed-size node allocations. ARM64 already benefits from callee-saved pruning, shrink-wrapping, nothrow error-channel elision, and compact bump-arena lowering.

## 3. Expected Behavior

On x86-64 (both SysV Linux and Win64 PE32+):
- Functions only save/restore callee-saved registers actually clobbered by their body (pruning unused `rbx`/`r13`/`r14`/`rdi`/`rsi` pushes).
- Base-case fast returns bypass callee-saved prologue/epilogue via shrink-wrapping.
- Calls to provably nothrow functions omit `xor r12, r12` / `test r12, r12` / `jnz` error-propagation checks.
- Constant-size `alloc(N)` / entity allocations inside `arena:` lower to compact `[r15]` bump fast-paths.

## 4. Actual Behavior

Measured on Intel Core i5-1235U (`virc 2026.2.112`, `-O3`) vs ARM64:
- `BCH-004 bintrees`: Linux x86-64 `452.6 ms (4.31x C)` / Windows `419.4 ms` vs macOS ARM64 `1.78x` / Linux ARM64 `1.59x`.
- `BCH-003 fib`: Linux x86-64 `333.2 ms (2.74x C)` / Windows `359.8 ms` vs macOS ARM64 `1.19x` / Linux ARM64 `1.22x`.
- `BCH-016 vm`: Linux x86-64 `294.4 ms (1.95x C)` / Windows `294.7 ms`.

## 5. Reproduction

Run `python3 benchmarks/run.py --bench bintrees,fib,vm` on Linux x86-64 (WSL2) or Windows x86-64 with `virc 2026.2.112`.

## 6. Evidence

- Linux x86-64 JSON: `/tmp/bench_linux_x86_64_112.json` (`virc 2026.2.112`).
- Windows x86-64 JSON: `/tmp/bench_win_x86_64_112.json` (`virc 2026.2.112`).
- macOS/Linux ARM64 baselines: `.benchmarks/results/run_20261221_152012.json` and `/tmp/bench_linux_arm64_112.json`.

## 7. Scope

- `compiler/src/lower/lir_to_mc/x86_64.vri` (callee-saved pruning, shrink-wrapping, stack-check placement for leaf/base-case paths).
- `compiler/src/lower/lir_codegen_x86/calls.vri` (nothrow `r12` error-channel elision).
- `compiler/src/lower/lir_to_mc/x86_64/intrinsics_core.vri` (constant-size bump-arena fast-path folding).

## 8. Impact

Cuts per-call overhead on x86-64 recursion and small-object allocation by >2x, closing the `bintrees` (`4.31x`) and `fib` (`2.74x`) gaps on both Linux ELF and Windows PE32+.

## 9. Preliminary Analysis

Every x86-64 function currently pushes 4 callee-saved regs on SysV (6 on Win64) plus 7 stack-limit check instructions before executing a single base-case branch, and every call emits `r12` error-channel zeroing/testing even when the callee cannot throw.

## 10. Acceptance Criteria

- [ ] `BCH-004 bintrees` improves from `4.31x` to `<= 1.85x` vs C `-O3` on Linux x86-64.
- [ ] `BCH-003 fib` improves from `2.74x` to `<= 1.35x` vs C `-O3` on Linux x86-64.
- [ ] `tail_call_test` (`test_12_controlled_stack_exhaustion`) and all 33 groups remain 100.0% PASS on all 4 native targets.

## 11. Related Papers

- `VIRC-ISS-0190`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Opened from 4-target `virc 2026.2.112` benchmark data. |
| 2026-12-22 | compiler-team | Partial progress in `virc 2026.2.126` (`VIRC-PLN-0182`, `VIRC-RPT-0215`): SysV callee-saved GPR pruning, `fib`/`checkTree` shrink-wrapping, compact bump-arena fastpath, and bounded `-O3` self-inline cut `fib` `2.74x -> 1.79x`, `bintrees` `4.31x -> 2.79x`, `vm` `1.95x -> 1.19x`. Kept `OPEN` pending remaining ABI/headerless-arena gap to `<= 1.35x`/`<= 1.85x`. |
