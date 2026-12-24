---
id: "VIRC-ISS-0192"
type: "ISSUE"
domain: "VIRC"
title: "x86-64 32-bit ror/shr bitwise lowering, loop-depth spill weighting, bottom-tested loops, and SIB integer addressing parity with ARM64"
status: "RESOLVED"
severity: "S1"
priority: "P1"
created: "2026-12-21"
updated: "2026-12-22"
owners:
  - "compiler-team"
components:
  - "compiler/src/lower/lir_to_mc"
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/ir/lir"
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
  - "regalloc"
  - "bitwise"
  - "parity"
---

# VIRC-ISS-0192 — x86-64 32-bit ror/shr bitwise lowering, loop-depth spill weighting, bottom-tested loops, and SIB integer addressing parity with ARM64

## 1. Summary

Integer, bitwise, and branch-heavy benchmarks on x86-64 (`virc 2026.2.112`) lag ARM64 significantly — most notably `BCH-011 sha256` at `4.00x` vs C `-O3` (compared to `1.23x` on macOS ARM64 and `1.48x` on Linux ARM64) — because 32-bit rotate (`rorl`), loop-depth-weighted register allocation, SIB `[base + idx*scale]` integer addressing, and bottom-tested loop lowering (`VIRC-ISS-0158`, `VIRC-ISS-0168`, `VIRC-ISS-0171`) were implemented primarily for ARM64.

## 2. Context

Following 100.0% 4-target test parity (`VIRC-ISS-0190`), bringing x86-64 integer/bitwise codegen up to ARM64 quality closes the second major performance gap on Linux and Windows x86-64.

## 3. Expected Behavior

x86-64 emits native 32-bit `rorl`/`shrl` for masked rotate idioms, prioritizes inner-loop virtual registers in x86-64 register allocation (reducing stack spills in 8-state SHA-256 rounds), uses `[base + idx*scale]` addressing in array loops, and eliminates redundant `setcc` spills on short-circuit branches.

## 4. Actual Behavior

Measured on Intel Core i5-1235U (`virc 2026.2.112`, `-O3`) vs ARM64:
- `BCH-011 sha256`: Linux x86-64 `745.0 ms (4.00x C)` / Windows `715.7 ms` vs macOS ARM64 `1.23x` / Linux ARM64 `1.48x`.
- `BCH-014 wordcount`: Linux x86-64 `289.5 ms (1.85x C)` / Windows `281.0 ms` vs Linux ARM64 `1.33x`.
- `BCH-008 fannkuch`: Linux x86-64 `284.9 ms (1.61x C)` / Windows `283.9 ms` vs macOS ARM64 `1.03x` / Linux ARM64 `1.17x`.
- `BCH-005 qsort`: Linux x86-64 `655.7 ms (1.60x C)` / Windows `607.9 ms` vs macOS ARM64 `1.08x` / Linux ARM64 `1.08x`.
- `BCH-013 collatz`: Linux x86-64 `1526.0 ms (1.56x C)` / Windows `1557.3 ms` vs macOS ARM64 `0.98x` / Linux ARM64 `0.97x`.

## 5. Reproduction

Run `python3 benchmarks/run.py --bench sha256,qsort,fannkuch,collatz,wordcount` on Linux x86-64 (WSL2) or Windows x86-64 with `virc 2026.2.112`.

## 6. Evidence

- Linux x86-64 JSON: `/tmp/bench_linux_x86_64_112.json` (`virc 2026.2.112`).
- Windows x86-64 JSON: `/tmp/bench_win_x86_64_112.json` (`virc 2026.2.112`).
- macOS/Linux ARM64 baselines: `.benchmarks/results/run_20261221_152012.json` and `/tmp/bench_linux_arm64_112.json`.

## 7. Scope

- `compiler/src/lower/lir_to_mc/x86_64/` (`rorl` pattern matching, SIB integer load/store, `test` + `cmov`/`jcc` branch fusion).
- `compiler/src/ir/lir/` and `compiler/src/lower/lir_codegen_x86/` (x86-64 register allocator loop-depth spill weights and bottom-tested loop emission).

## 8. Impact

Eliminates the `4.00x` `sha256` outlier and brings integer/branch workloads on x86-64 down to `~1.05x–1.35x` vs C `-O3`.

## 9. Preliminary Analysis

x86-64 has fewer allocatable GPRs than ARM64, making loop-depth spill weighting and immediate/SIB folding critical to avoid inner-loop stack traffic in `sha256`, `fannkuch`, and `qsort`.

## 10. Acceptance Criteria

- [x] `BCH-011 sha256` improves from `4.00x` to `<= 1.60x` vs C `-O3` on Linux x86-64 (`1.58x`, `288.2 ms` vs `182.8 ms` on i5-1235U, `virc 2026.2.126`, `VIRC-RPT-0215`).
- [x] `BCH-005 qsort`, `BCH-008 fannkuch`, and `BCH-013 collatz` each improve to `<= 1.25x` vs C `-O3` on Linux x86-64 (`1.22x`, `1.11x`, `1.23x`, `VIRC-RPT-0215`).
- [x] 100.0% zero-regression suite & cross-target verification (`tail_call_test` 16/16, Group 27 184/184, 14/14 Win64 PE32+ `.exe`, 3-stage bit-exact bootstrap).

## 11. Related Papers

- `VIRC-ISS-0190`
- `VIRC-PLN-0182`
- `VIRC-RPT-0215`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Opened from 4-target `virc 2026.2.112` benchmark data. |
| 2026-12-22 | compiler-team | Resolved in `virc 2026.2.126` (`VIRC-PLN-0182`, `VIRC-RPT-0215`): all 10/10 SHA-256 `rorl` matched, `K_max=10` caller-saved GPRs + CFG-exact `crosses_call`, SIB8 & branch-inversion peepholes, `sha256` `1.58x`, `qsort` `1.22x`, `fannkuch` `1.11x`, `collatz` `1.23x`. |
