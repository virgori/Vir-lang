---
id: "VIRC-RPT-0202"
type: "REPORT"
domain: "VIRC"
title: "x86-64 f64 XMM Register Allocation, Immediate Shifts, Power-of-2 Division, and SIB8 Addressing"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/ir/lir/regalloc"
  - "compiler/lower/lir_to_mc/x86_64"
  - "compiler/backend/x86_64"
related:
  issues:
    - "VIRC-ISS-0191"
  plans:
    - "VIRC-PLN-0171"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "f64"
  - "xmm"
  - "sib"
  - "performance"
  - "verification"
---

# VIRC-RPT-0202 — x86-64 f64 XMM Register Allocation, Immediate Shifts, Power-of-2 Division, and SIB8 Addressing

## 1. Executive Summary

Enabled native scalar `f64`/`f32` XMM register allocation, immediate shift encoding, branchless power-of-2 signed division, and SIB8/`[base+imm]` addressing on x86-64 (`virc 2026.2.115`). On Intel Core i5-1235U, `BCH-012 spectral` improved **3.78x** (`9.39x -> 1.77x` C), `BCH-006 mandelbrot` dropped from `3.48x -> 1.42x` C, `BCH-009 nbody` dropped from `3.71x -> 1.99x` C, `BCH-017 raytrace` dropped from `4.41x -> 2.73x` C, and VirAI Gemma-2 2B-it `--cpu` prefill sped up ~2x (~12–15 s/tok -> ~7.5 s/tok single-threaded).

## 2. Source Issues

- `VIRC-ISS-0191`

## 3. Source Plans

- `VIRC-PLN-0171`

## 4. Implementation Summary

Extended `fp_alloc.vri` to `TargetArch.X86_64`, fixed REX prefix emission for `xmm8..xmm15`, lowered `PhysRegFloat` natively across `x86_64` ALU/Mov/Cmp/Load/Store/Cast/Sqrt/SetArg/Ret with Win64 callee-saved `xmm6..xmm15` save/restore, added `shl`/`shr`/`sar imm8` and power-of-2 signed division strength reduction, and added `x86_mc_peephole_sib8` folding `[base + idx*8]` and `[base + imm]`.

## 5. Changes by Component

### `compiler/src/ir/lir/regalloc/fp_alloc.vri`

- change: Enabled scalar FP graph-coloring and loop-invariant float immediate hoisting for `TargetArch.X86_64` (SysV `xmm2..xmm15`, Win64 `xmm2..xmm5` + callee-saved `xmm6..xmm15`).
- reason: Eliminate cross-domain `movq` roundtrips and GPR spill pressure on x86-64.
- impact: Scalar `f64` loops remain resident in XMM registers.

### `compiler/src/ir/mc/` & `compiler/src/backend/{codegen_x86,mc_encoder_x86_64}.vri`

- change: Fixed REX prefixes for `xmm8..xmm15` on scalar SSE2 ops; added `MOVAPD_XX`, `MOVSD_LOAD`, `MOVSD_STORE`, `SAR_IMM`, `MOV_LOAD_SIB8`, `MOV_STORE_SIB8`, `MOVSD_LOAD_SIB8`, `MOVSD_STORE_SIB8`.
- reason: Support full 16-register XMM encoding, branchless power-of-2 division, and 1-instruction scaled array access.
- impact: Smaller, faster x86-64 machine code on both ELF and PE32+.

### `compiler/src/lower/lir_to_mc/x86_64*.vri` & `x86_arith.vri`

- change: Native `is_fp_reg` lowering, Win64 `xmm6..xmm15` `movdqu` prologue/epilogue, immediate shifts, power-of-2 signed division, and `x86_mc_peephole_sib8`.
- reason: Mirror ARM64 `f64` and addressing optimizations onto x86-64.
- impact: 1.5x–3.78x speedups across x86-64 FP and array benchmarks.

## 6. Deviations from Plan

`BCH-019 stream` on WSL2 compares against `gcc -O3`, which eliminates the outer `p < 20` loop (running 1 pass vs Vir's 20 passes); Vir's Triad loop is already SSE2-vectorized (`mulpd`/`addpd`).

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 3-stage bit-exact bootstrap (`-O2 -j 8`) | PASS | `3STAGE_BITEXACT_115_OK` |
| macOS ARM64 `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | PASS | `1679159690` across all 4 opt levels |
| WSL2 Linux x86-64 `BCH-012 spectral` (`virc 2026.2.115`) | PASS | `9.39x -> 1.77x` (`385.7 ms`, oracle `1274224152`) |
| WSL2 Linux x86-64 `BCH-006 mandelbrot` | PASS | `3.48x -> 1.42x` (`1497.8 ms`, oracle `6358035`) |
| WSL2 Linux x86-64 `BCH-009 nbody` | PASS | `3.71x -> 1.99x` (`735.7 ms`, oracle `-169075163 \| -169083133`) |
| WSL2 Linux x86-64 `BCH-017 raytrace` | PASS | `4.41x -> 2.73x` (`58.0 ms`, oracle `652620 \| 99516626`) |
| Native Windows x86-64 `virai_115.exe` & `main_tests_115.exe` | PASS | 100% PASS, 3.05 GB `.vwm` mmap active |

## 8. Acceptance Criteria

- [x] `f64` XMM register allocation + REX `xmm8..xmm15` + Win64 callee-save verified.
- [x] `shl`/`shr`/`sar imm8`, power-of-2 division, and SIB8/`[base+imm]` verified.
- [x] Major speedups confirmed with 100% oracle parity on Linux and Windows x86-64.

## 9. Known Limitations

Remaining x86-64 integer (`sha256`, `wordcount`) and allocation (`raytrace`, `bintrees`, `fib`) gaps are tracked separately under `VIRC-ISS-0192` and `VIRC-ISS-0193`.

## 10. Remaining Work

Implement `VIRC-ISS-0192` and `VIRC-ISS-0193`.

## 11. Conclusion

- [x] `READY_FOR_CLOSE`

## 12. Related Papers

- `VIRC-ISS-0191`
- `VIRC-PLN-0171`

## 13. Revision History

| Date | Author | Change |
|---|---|---|
| 2026-12-22 | @antigravity | Verification report (`virc 2026.2.115`). |
