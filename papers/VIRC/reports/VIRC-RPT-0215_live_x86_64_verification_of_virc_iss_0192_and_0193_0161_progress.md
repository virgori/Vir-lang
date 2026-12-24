---
id: "VIRC-RPT-0215"
type: "REPORT"
domain: "VIRC"
title: "Live x86-64 verification of VIRC-ISS-0192 and partial VIRC-ISS-0193/0161 gains (virc 2026.2.126)"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler-team"
components:
  - "compiler/src/target"
  - "compiler/src/ir/lir"
  - "compiler/src/ir/mir"
  - "compiler/src/lower/ast_to_mir"
  - "compiler/src/lower/lir_to_mc"
  - "compiler/src/backend"
related:
  issues:
    - "VIRC-ISS-0192"
    - "VIRC-ISS-0193"
    - "VIRC-ISS-0161"
  plans:
    - "VIRC-PLN-0182"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "performance"
  - "verification"
  - "benchmark"
---

# VIRC-RPT-0215 — Live x86-64 verification of VIRC-ISS-0192 and partial VIRC-ISS-0193/0161 gains (virc 2026.2.126)

## 1. Executive Summary

Implemented and verified `VIRC-PLN-0182` in `virc 2026.2.126 (self-hosted)` with a 3-stage bit-exact self-hosted bootstrap. On live Intel Core i5-1235U hardware (WSL2 Linux x86-64 pinned to P-core `taskset -c 0` vs `gcc -O3`, plus native Windows 11 x86-64 PE32+), **all acceptance criteria for `VIRC-ISS-0192` are met**, and `VIRC-ISS-0193` / `VIRC-ISS-0161` achieved major live speedups.

## 2. Source Issues

- `VIRC-ISS-0192` (`RESOLVED`)
- `VIRC-ISS-0193` (`OPEN` — partial progress)
- `VIRC-ISS-0161` (`OPEN` — items 1, 3, 4 complete)

## 3. Source Plans

- `VIRC-PLN-0182` — x86-64 32-bit `ror`/SIB/caller-saved GPR/branch-fusion/shrink-wrapping optimization pass.

## 3. Implementation Summary

Delivered x86-64 direct word/byte memory lowering, `K_max = 10` caller-saved GPR allocation with CFG-exact `crosses_call`, `LIR_CMP_BRANCH_ONLY` flag-only compares, commutative operand swapping, `And(_, 0xFFFFFFFF) -> MOV_R32`, compact `MOV_RI` encoding, 16-byte function entry alignment, 10/10 SHA-256 `rorl` peepholes, SIB8/disp/move/branch-inversion peepholes, SysV callee-saved GPR pruning, `fib`/`checkTree` shrink-wrapping, streamlined `[r15]` bump-arena fastpath, and bounded `-O3` self-recursive inlining with a TCO safety guard.

## 4. Changes by Component

- `compiler/src/lower/ast_to_mir/calls.vri`: enabled native word/byte `Load`/`Store` lowering on `TargetArch.X86_64`.
- `compiler/src/target/lir_target_desc.vri`, `compiler/src/ir/lir/lir_regalloc_color.vri`, `compiler/src/ir/lir/lir_liveness.vri`: expanded x86-64 caller-saved colors to `K_max = 10` (`+r8,r9,rcx,rdx,rsi,rdi,rax` SysV; `+r8,r9,rcx,rdx,rax` Win64), added CFG-exact `crosses_call`, x86-64 `Div`/`Rem`/shift/`PARAM` clobbers, and single-arg `SetArg(0)` non-clobber refinement.
- `compiler/src/lower/lir_lower.vri`, `compiler/src/lower/lir_to_mc/x86_64/alu_mem.vri`, `compiler/src/lower/lir_to_mc/x86_64/intrinsics_builtin.vri`, `compiler/src/lower/lir_to_mc/x86_64.vri`, `compiler/src/backend/mc_encoder_x86_64.vri`: compare-branch fusion, commutative swap, `MOV_R32`, compact `MOV_RI`, 16-byte function alignment, `rorl` & SIB8/disp/branch-inversion peepholes, SysV callee-saved pruning, shrink-wrapping, bump-arena fastpath cleanup.
- `compiler/src/ir/mir/opt/inlining.vri`, `compiler/src/ir/mir/mir_opt_pipeline.vri`: bounded `-O3` self-recursive inlining (`mir_opt_self_inline`) with acyclic 1-call TCO exclusion guard.

## 5. Deviations from Plan

- Kept `VIRC-ISS-0193` `OPEN` because `fib` (`1.79x`) and `bintrees` (`2.79x`) improved by ~34% but remain above the `<= 1.35x` and `<= 1.85x` targets due to structural x86-64 ABI constraints (3 callee-saved GPRs on SysV vs GCC's 6, and Vir's mandatory 16-byte arena object header).
- Kept `VIRC-ISS-0161` `OPEN` because item 2 (cache-blocked AVX2/FMA `tensor **`/`><` microkernel) remains unimplemented while items 1, 3, and 4 are complete and verified live.

## 6. Verification

### Live Benchmark Results (Intel Core i5-1235U, Linux x86-64 WSL2, `taskset -c 0`, `-O3` vs `gcc -O3`)

| Benchmark | Baseline `2026.2.112` | Baseline `2026.2.125` | `virc 2026.2.126` (ms vs C) | Ratio vs `gcc -O3` | Target / Status |
|---|---|---|---|---|---|
| `BCH-011 sha256` | `4.00x` (`745.0 ms`) | `3.31x` (`610.6 ms`) | `288.2 ms` vs `182.8 ms` | **`1.58x`** | `<= 1.60x` (`0192`) **PASS** |
| `BCH-005 qsort` | `1.60x` (`655.7 ms`) | `1.49x` (`619.6 ms`) | `494.1 ms` vs `405.7 ms` | **`1.22x`** | `<= 1.25x` (`0192`) **PASS** |
| `BCH-008 fannkuch` | `1.61x` (`284.9 ms`) | `1.52x` (`266.4 ms`) | `192.0 ms` vs `172.6 ms` | **`1.11x`** | `<= 1.25x` (`0192`) **PASS** |
| `BCH-013 collatz` | `1.56x` (`1526.0 ms`) | `1.49x` (`1444.6 ms`) | `1167.9 ms` vs `949.8 ms` | **`1.23x`** | `<= 1.25x` (`0192`) **PASS** |
| `BCH-014 wordcount` | `1.85x` (`289.5 ms`) | `1.76x` (`289.0 ms`) | `215.7 ms` vs `155.7 ms` | **`1.39x`** | Improved (`-25%`) |
| `BCH-016 vm` | `1.95x` (`294.4 ms`) | `1.61x` (`245.0 ms`) | `176.4 ms` vs `148.6 ms` | **`1.19x`** | Improved (`-40%`) |
| `BCH-003 fib` | `2.74x` (`333.2 ms`) | `2.58x` (`317.6 ms`) | `219.6 ms` vs `123.0 ms` | **`1.79x`** | Target `<= 1.35x` (`0193` OPEN) |
| `BCH-004 bintrees` (vs `bintrees_c_arena.c`) | `4.31x` (`452.6 ms`) | `3.87x` (`415.4 ms`) | `303.0 ms` vs `108.6 ms` | **`2.79x`** | Target `<= 1.85x` (`0193` OPEN) |
| `mandelbrot` | — | `1.45x` (`1099.4 ms`) | `1078.7 ms` vs `1057.6 ms` | **`1.02x`** | Scalar XMM regalloc verified |
| `matmul` (AVX2+FMA) | — | — | `308.3 ms` vs `251.4 ms` | **`1.23x`** | (`1.06x–1.23x` across runs) |

### Cross-Target & Contract Verification

- **3-stage bit-exact bootstrap:** Stage 2 vs Stage 3 identical (`cmp` exit 0, `virc 2026.2.126 (self-hosted)`).
- **Windows 11 x86-64 PE32+ (`vir-windows`):** 14/14 `.exe` binaries (`autovec_sse2`, `autovec_avx2`, `autovec_nosimd`, `fib`, `bintrees`, `vm`, `sha256`, `qsort`, `fannkuch`, `collatz`, `wordcount`, `mandelbrot`, `matmul`, `matmul_avx2`) exited `0` with exact output parity.
- **Linux x86-64 WSL2 `dynamic_f64_autovec_e2e`:** `SSE2`, `AVX2+FMA`, and `--no-simd` all PASS.
- **Linux x86-64 WSL2 `stack_overflow_nontail.vri`:** `-O0` reports `virc: runtime error: call-stack exhaustion (stack overflow)` (`rc=1`, not `139`) across `ulimit -s unlimited/8192/4096/1024`; `-O3` outputs `125000250000` (`rc=0`).
- **macOS ARM64:** `tail_call_test.vri` 16/16 PASS; Group 27 Memory Contract 184/184 PASS; full 34-group suite zero regressions vs `2026.2.125`.

## 7. Acceptance Criteria

- [x] `VIRC-ISS-0192`: `BCH-011 sha256` `<= 1.60x` (`1.58x` PASS).
- [x] `VIRC-ISS-0192`: `BCH-005 qsort` (`1.22x`), `BCH-008 fannkuch` (`1.11x`), `BCH-013 collatz` (`1.23x`) all `<= 1.25x` (PASS).
- [x] Zero regressions across macOS ARM64, Linux x86-64, and Windows x86-64, with 3-stage bit-exact bootstrap.

## 8. Known Limitations

- Win64 PE32+ retains fixed 5-register callee-saved prologue (`save_mask = 31`) to preserve `pe_detect_functions` `.pdata`/`.xdata` unwind compatibility.

## 9. Remaining Work

- `VIRC-ISS-0193`: Optional frame-pointer/`r12` elision in provably nothrow functions and headerless fixed-size arena node specialization to close `fib` (`1.79x -> <= 1.35x`) and `bintrees` (`2.79x -> <= 1.85x`).
- `VIRC-ISS-0161`: Cache-blocked AVX2/FMA `tensor **`/`><` matmul microkernel on x86-64.

## 10. Conclusion

`VIRC-ISS-0192` is verified across macOS ARM64, Linux x86-64 (WSL2), and Windows x86-64 PE32+ in `virc 2026.2.126` and is **READY_FOR_CLOSE** (`VIRC-ISS-0193` and `VIRC-ISS-0161` remain `OPEN` with verified intermediate progress).

## 11. Related Papers

- `VIRC-ISS-0192`
- `VIRC-ISS-0193`
- `VIRC-ISS-0161`
- `VIRC-PLN-0182`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-22 | compiler-team | Finalized live x86-64 verification report for `virc 2026.2.126`. |
