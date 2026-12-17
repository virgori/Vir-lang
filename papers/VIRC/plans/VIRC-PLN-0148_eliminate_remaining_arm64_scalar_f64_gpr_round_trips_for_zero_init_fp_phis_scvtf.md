---
id: "VIRC-PLN-0148"
type: "PLAN"
domain: "VIRC"
title: "Eliminate remaining ARM64 scalar f64 GPR round-trips for zero-init FP PHIs, scvtf, and indexed f64 loads"
status: "COMPLETED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/lir"
  - "regalloc"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0169"
  plans: []
  reports:
    - "VIRC-RPT-0178"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "f64"
  - "fp"
  - "regalloc"
  - "codegen"
---

# VIRC-PLN-0148 — Eliminate remaining ARM64 scalar f64 GPR round-trips for zero-init FP PHIs, scvtf, and indexed f64 loads

## 1. Objective

Eliminate all remaining ARM64 cross-domain `fmov d↔x` round-trips in scalar `f64` reduction loops (such as Spectral Norm `_multAv` / `_multAtv`) by extending `fp_alloc.vri` FP register classification to `MIR_INTR_CAST` (`int ↔ f64`) and 64-bit `Load`/`Store`, lowering them directly to `scvtf`/`ldr d`/`str d`, and folding scaled-index `lsl #3 + add` into `ARM64_LDR_D_REG_LSL3` / `ARM64_STR_D_REG_LSL3`.

## 2. Source Issues

- `VIRC-ISS-0169`

## 3. Scope

### In scope
- `compiler/src/ir/lir/regalloc/fp_alloc.vri`
- `compiler/src/lower/lir_to_mc/arm64/intrinsics_core.vri`
- `compiler/src/lower/lir_to_mc/arm64/alu_mem.vri`
- `compiler/src/lower/lir_to_mc/arm64/peephole.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.91`)
- `tests/strict_v2/arm64_fp_phi_scvtf_indexed_mem_e2e.vri`

### Out of scope
- Inlining `evalA` (`VIRC-ISS-0170`).
- Auto-vectorization of multi-load `f64` loops (`VIRC-ISS-0173`).

## 4. Current Architecture

`lir_allocate_fp_registers` (`fp_alloc.vri`) currently disqualifies (`fp_ok = 0`) any VReg touched by `LirOp.Load`, `LirOp.Store`, or `MIR_INTR_CAST`. As a result, `0.0`-initialized accumulators stored at loop exit, `int as f64` conversions, and `native_load/store of (f64)` values bounce through integer GPRs with 5 `fmov d↔x` instructions per loop iteration.

## 5. Proposed Architecture

1. Permit 64-bit `Load`/`Store` (`aux == 0 || aux == 8`) value operands and `MIR_INTR_CAST` (`int ↔ f64`) FP endpoints in `fp_alloc.vri`, plus fixed-point `LirOp.Mov` FP-class propagation.
2. Emit direct `ARM64_SCVTF_DX(d_dst, x_src)` and direct `d_src` `fcvtzs` in `intrinsics_core.vri`.
3. Emit `ARM64_LDR_D_UOFF` / `ARM64_STR_D_UOFF` for FP 64-bit `Load`/`Store` in `alu_mem.vri`.
4. Fold offset-0 `ARM64_LDR_D_UOFF` / `ARM64_STR_D_UOFF` into `ARM64_LDR_D_REG_LSL3` / `ARM64_STR_D_REG_LSL3` in `peephole.vri` (`arm64_peep_fold_scaled_lsl3`).

## 6. Design Decisions

- Keep address operands (`Load.src1`, `Store.src2`), narrow loads/stores (`aux != 0 & aux != 8`), and integer ALU operands disqualified (`fp_ok = 0`) so bitcasted integers never mis-allocate into FP registers.
- Reuse existing `ARM64_LDR_D_REG_LSL3` and `ARM64_STR_D_REG_LSL3` MC opcodes introduced in `VIRC-ISS-0167`.

## 7. Implementation Plan

1. Update `fp_alloc.vri`, `intrinsics_core.vri`, `alu_mem.vri`, `peephole.vri`, and bump `config.vri` to `2026.2.91`.
2. Build Stage 1, inspect `spectral_inline.vri` `-O3 -S` for `0` `fmov d↔x` in `_multAv`, and verify output `1274224152`.
3. Add `tests/strict_v2/arm64_fp_phi_scvtf_indexed_mem_e2e.vri`, register in `run_tests.sh` Group 6, and verify across `-O0/-O2/-O3`.
4. Run 3-stage bit-exact self-host bootstrap, `./run_tests.sh 6`, and interleaved Spectral Norm (`N = 2000`) benchmark.

## 8. Compatibility

Fully backward-compatible with Vir ABI (`x0..x7` / `d0..d7` calling conventions) and existing `fp_alloc` / `peephole` contracts.

## 9. Migration

No user-code migration required; existing Vir `f64` code automatically benefits at `-O2`/`-O3`.

## 10. Validation Plan

- Registered E2E test `tests/strict_v2/arm64_fp_phi_scvtf_indexed_mem_e2e.vri` across `-O0`, `-O2`, `-O3`.
- Assembly check verifying 0 `fmov d↔x` and `ldr/str d, [base, idx, lsl #3]` in `_multAv`.
- Group 6 full regression suite + 3-stage bit-exact self-host bootstrap + Spectral Norm (`N = 2000`) benchmark.

## 11. Risks

- **Integer bitcast aliasing**: Mitigated by disqualifying any VReg used by integer ops or non-64-bit loads/stores (`fp_ok = 0`).
- **FP register `d31` range**: Mitigated by checking `r_val <= 31` for FP regs in `arm64_peep_fold_scaled_lsl3` and never invalidating GPR tables on FP destinations.

## 12. Rollback Strategy

Revert the 5 compiler files and Group 6 test entry if any bootstrap or numeric regression occurs.

## 13. Exit Criteria

- 0 `fmov d↔x` in `_multAv` inner loop of `spectral_inline.vri`.
- Bit-exact `1274224152` and `>= 3.5×` speedup over `1151.07 ms` baseline.
- `cmp -s ./bin/virc_s2 ./bin/virc_s3` bit-exact and `./run_tests.sh 6` 100% PASS.

## 14. Related Papers

- `VIRC-ISS-0169`
- `VIRC-RPT-0178`
- `VIRC-ISS-0157`
- `VIRC-ISS-0167`
- `VIRC-ISS-0170`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Created, executed, and completed `VIRC-PLN-0148` for `VIRC-ISS-0169`. |
