---
id: "VIRC-ISS-0164"
type: "ISSUE"
domain: "VIRC"
title: "ARM64 bottom-tested binary TRE, caller-saved scratch allocation, x0 coalescing, and lean epilogue"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-16"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0163"
    - "VIRC-ISS-0165"
    - "VIRC-ISS-0171"
  plans:
    - "VIRC-PLN-0143"
  reports:
    - "VIRC-RPT-0173"
supersedes: null
superseded_by: null
tags:
  - "tre"
  - "arm64"
  - "peephole"
  - "performance"
---

# VIRC-ISS-0164 — ARM64 bottom-tested binary TRE, caller-saved scratch allocation, x0 coalescing, and lean epilogue

## 1. Summary

Eliminate remaining general-purpose ARM64 codegen inefficiencies in recursive loops and function prologues/epilogues: top-tested binary TRE loops, redundant `x0` register copies, critical-edge self-loop trampolines, excess callee-saved `stp`/`ldp` pairs, post-fastpath redundant entry checks, and redundant `add sp, fp, #0` in stackless epilogues.

## 2. Context

After `VIRC-ISS-0163`, `virc 2026.2.85 -O3` executed `fib(40)` in `405.55 ms` median on Apple M2 versus `280.90 ms` for `clang -O3`. Disassembly of `_fib` showed 2 branches per loop iteration, 2 callee-saved register pairs (`x20..x23`), redundant `mov x0, x20` / `mov x20, x0` copies, a redundant entry `cmp + b.le` in `LBB_0`, and a redundant `add sp, fp, #0` in the epilogue.

## 3. Expected Behavior

- Binary TRE emits a bottom-tested do-while loop with 1 branch per iteration.
- ARM64 MC peephole coalesces `x0` copies, eliminates self-loop trampolines and fallthrough `b` instructions, and compacts callee-saved pairs so `_fib` uses a single `stp x20, x21` (32-byte frame).
- Post-fastpath entry checks and stackless `add sp, fp, #0` are omitted on non-Windows ARM64.

## 4. Actual Behavior

`virc 2026.2.85` emitted a 5-block top-tested loop, 2 callee-saved pairs (`48`-byte frame), redundant `x0` copies, and `add sp, fp, #0`.

## 5. Reproduction

Compile `fib(40)` with `./bin/virc -O3 -S` and inspect `_fib` assembly and runtime latency on Apple M2.

## 6. Evidence

- `virc 2026.2.85 -O3` baseline: `fib(40) = 102334155` in `405.55 ms` median (`clang -O3`: `280.90 ms`).

## 7. Impact

Hot recursive loops and small ARM64 functions pay unnecessary branch, copy, and stack-save overhead (~45% gap behind `clang -O3` on `fib(40)`).

## 8. Scope

- `compiler/src/ir/mir/opt/recursion_reduce.vri`
- `compiler/src/lower/lir_to_mc/arm64/peephole.vri`, `helpers.vri`, `arm64.vri`
- `compiler/module.list`

## 8. Preliminary Analysis

All four optimizations are general-purpose and apply across all non-Windows ARM64 functions without hardcoding `_fib` or weakening Vir's controlled stack-overflow guard (`VIRC-ISS-0053`).

## 9. Acceptance Criteria

- Bottom-tested binary TRE (1 branch per loop iteration).
- ARM64 lean epilogue, post-fastpath guard elision, `x0` coalescing, trampoline coalescing, and 1-pair 32-byte frame in `_fib`.
- 3-stage bit-exact self-host bootstrap (`virc 2026.2.86`) and `./run_tests.sh 6` `100% PASS`.

## 10. Related Papers

- `VIRC-ISS-0163`
- `VIRC-PLN-0143`
- `VIRC-RPT-0173`

## 11. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-16 | compiler | Opened, implemented, verified, and closed `VIRC-ISS-0164` (`virc 2026.2.86`) |
| 2026-12-17 | Linked VIRC-ISS-0171 |
