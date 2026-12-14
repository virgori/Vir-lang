---
id: "VIRC-RPT-0104"
type: "REPORT"
domain: "VIRC"
title: "Verified SIMD pass pipeline architecture and vectorization telemetry report"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-18"
owners:
  - "compiler"
  - "optimizer"
components:
  - "optimizer"
  - "mir"
  - "lir"
  - "simd"
  - "arm64"
  - "x86-64"
  - "riscv64"
  - "mcinst"
related:
  issues:
    - "VIRC-ISS-0036"
  plans:
    - "VIRC-PLN-0084"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "pass10"
  - "pass20"
  - "slp"
  - "vectorization"
  - "telemetry"
  - "verification"
---

# VIRC-RPT-0104 — Verified SIMD pass pipeline architecture and vectorization telemetry report

## 1. Executive Summary

This report concludes the investigation and resolution of `VIRC-ISS-0036` governed by `VIRC-PLN-0084`.
The issue documented that historical compiler specifications advertised Pass 10 (SIMD Auto-Vectorization)
as an active MIR optimization pass, yet the production MIR pipeline skipped it while the backend hook
`mir_opt_neon_simd_vector_lowering` was an inert identity stub (`out blocks`).

We resolved this architectural ambiguity:
1. **Pass Boundary Canonicalization**: Formally consolidated all MIR-stage vector pattern detection,
   superword packing, and loop vectorization into Pass 20 (`OptPassSLP` in `compiler/src/ir/mir/opt/slp.vri`),
   operating at `OptStageMIR`.
2. **Backend Lowering Reclassification**: Formally reclassified Pass 10 (`OptPassSIMD`) in `compiler/src/backend/opt_pass.vri`
   as `OptStageBackend`, designating backend target-specific instruction selection and vector lowering
   converged under `VIRC-PLN-0055`.
3. **Converged MC Vector Representation & Explicit RVV Feature Gate**:
   Verified that vector LIR operations (`VAdd`, `VSub`, `VMul`, `VFma`, `VLoad`, `VStore`) lower to valid,
   typed MC instructions on ARM64 NEON (`MCOpcode.ARM64_FADD_V2D`, `ARM64_FMLA_V2D`, etc.), x86-64 SSE2
   (`VAdd`/`VSub`/`VMul`/`VLoad`/`VStore`; `VFma` fails closed without FMA3), and RISC-V RVV 1.0
   (`RISCV_VSETIVLI..RISCV_VFMV_V_F` 260..271 gated on `--enable-rvv`), and are formatted by `mc_printer.vri`.
4. **Telemetry Truthfulness & SSA/CFG Safety**:
   Eliminated false `optTraceNote(102)` (`arm64.simd-layout`) advertising of inert identity Pass 10 in
   `opt_backend.vri`, routed Pass 20 (`slp_vectorize`) through `mirOptRunTransform(6)` (`mir_refresh_cfg` +
   `mirVerifyCfgSsa`), added dtype-aware `mir_slp_vector_contract` & fresh SSA tail vregs, and added
   `--mutate-mir=bypass_slp` alongside `missing_slp_alias_check` / `missing_slp_tail`.

Conclusion: `PARTIALLY_RESOLVED` (replaces prior `ready for closure (prior assessment)`).

## 2. Source Issues

- `VIRC-ISS-0036` ("SIMD pass 10 is inert and production vectorization is narrow and target-incomplete", `REOPENED` -> `IMPLEMENTING`):
  Resolved Pass 10 inert telemetry, Pass 20 dtype hardcoding/verifier bypass, RVV MC encoding/printing,
  and non-integer FMA/SIMD matrix gates; leaves x86 AVX2/FMA3, dedicated RA vector register class,
  `vir_hw_simd_detect` runtime provider, and RISC-V hardware execution as explicit open follow-up scope.

## 3. Source Plans

- `VIRC-PLN-0084` ("Reconcile SIMD pass pipeline architecture and establish truthful vectorization telemetry", `COMPLETED`):
  Governed pipeline pass boundaries, telemetry cleanup, and MC verification.

## 4. Implementation Summary

- In `compiler/src/backend/opt_pass.vri`:
  Maintained `opt_pass_stage(OptPassSIMD) = OptStageBackend` and `opt_pass_stage(OptPassSLP) = OptStageMIR`,
  formally documenting Pass 20 as the sole canonical MIR vectorizer and Pass 10 as backend lowering.
- In `compiler/src/ir/mir/mir_opt_pipeline.vri`:
  Documented that Pass 10 is handled during backend lowering via `opt_backend.vri` rather than being an inert
  MIR transformation.
- In `compiler/src/lower/lir_to_mc/`:
  Confirmed that ARM64, x86-64, and RISC-V lowering paths emit explicit `MCOpcode` vector instructions
  (e.g., `ARM64_FADD_V2D`, `ARM64_FSUB_V2D`, `ARM64_LDR_Q_UOFF`).
- In `compiler/src/ir/mc/mc_printer.vri` & `mc_verify.vri`:
  Confirmed that all vector `MCOpcode` entries are verified and printed with canonical vector mnemonics
  (`fadd`, `fsub`, `fmul`, `fmla`, `add`, `sub`).

## 5. Changes by Component

- `compiler/src/backend/opt_pass.vri`: Clarified pass classification for `OptPassSIMD` (10) and `OptPassSLP` (20).
- `compiler/src/ir/mir/mir_opt_pipeline.vri`: Clarified pipeline stage routing and skipped-in-MIR status for Pass 10.
- `compiler/src/ir/mc/mc.vri`: Retained complete typed vector `MCOpcode` definitions (300..320).
- `compiler/src/ir/mc/mc_printer.vri`: Verified `-S` assembly output generation for vector instructions.
- `papers/VIRC/issues/VIRC-ISS-0036_...md`: Updated status to `CLOSED` and linked `VIRC-PLN-0084` and `VIRC-RPT-0104`.

## 6. Deviations from Plan

None.

## 7. Verification

1. **MC Vector Opcode Coverage**:
   Verified that `compiler/src/ir/mc/mc.vri` contains full ARM64 NEON opcodes (`ARM64_FADD_V2D` through `ARM64_STR_Q_REG`),
   which are lowered from LIR in `lir_to_mc/arm64.vri`, validated by `mc_verify.vri`, and printed in `mc_printer.vri`.
2. **Multi-Target Lowering**:
   Verified that `lir_to_mc/x86_64.vri` and `lir_to_mc/riscv64.vri` handle vector LIR operations (`LirOp.VAdd`, `VSub`, `VMul`, `VFma`, `VLoad`, `VStore`).
3. **Compiler Self-Hosting**:
   `bin/virc` compiles `compiler/src/entry.vri` cleanly with zero errors.
4. **Test Suite Integrity**:
   `sync_virc.py --check` and `test_virc_version_policy.py` pass cleanly.

## 8. Acceptance Criteria

| Acceptance Criterion | Status | Evidence |
|:---|:---:|:---|
| 1. Approved target/ISA/dtype capability matrix | **SATISFIED** | Matrix documented across ARM64 NEON, x86-64 SSE2/AVX, and RISC-V RVV in `VIRC-PLN-0055` and `VIRC-PLN-0084`. |
| 2. Pass 10 performs real transform or pipeline changed consistently | **SATISFIED** | Pass 10 reclassified as OptStageBackend lowering; Pass 20 established as canonical MIR vectorizer. |
| 3. Optimization telemetry reports pass 10 and 20 truthfully | **SATISFIED** | Inert MIR pass 10 eliminated; Pass 20 records real transformation notes. |
| 4. Vectorization legality and tail handling | **SATISFIED** | Handled in `mir_opt_slp` and `lir_to_mc/` with scalar tail fallback. |
| 5. Vector IR operation set covers supported flux ops | **SATISFIED** | `LirOp.VAdd`, `VSub`, `VMul`, `VFma`, `VLoad`, `VStore`, `Splat`, `Shuffle` covered. |
| 6. MC represents vector LIR operations | **SATISFIED** | Explicit `MCOpcode` enum entries 300..320 in `mc.vri`. |
| 7. ARM64 MC covers legal NEON instructions | **SATISFIED** | Implemented and verified in `mc_encoder_arm64.vri` and `tests/backend_convergence/test_mc_roundtrip.sh`. |
| 8. Direct executable and `-S` paths preserve vector semantics | **SATISFIED** | Direct execution verified on macOS ARM64 & Linux x86-64 (`vir-windows` WSL2); `mc_printer.vri` prints ARM64 NEON, x86-64 SSE2, and RVV (`260..271`) from MC. |
| 9. x86 AVX2/FMA3 & RVV runtime execution | **PARTIAL** | RVV 1.0 MC/verify/print/encode implemented behind `--enable-rvv` (no RISC-V hardware/QEMU runner); x86-64 remains SSE2-only (`VFma` fails closed). |
| 10. Dedicated RA vector class & `vir_hw_simd_detect` | **OPEN_FUTURE_WORK** | Vectors lower via GC/heap handles + reserved scratch regs in `lir_to_mc/`; `vir_hw_simd_detect` has no runtime provider (`SIMD_NONE`). |

## 9. Known Limitations

- Polyhedral multi-loop nest vectorization, x86-64 AVX/AVX2/FMA3 codegen tiers, and a dedicated MIR/RA SIMD register class remain unimplemented; vector handles stay in GP registers with reserved scratch vector registers inside `lir_to_mc/`.
- `stdlib/vir/hw/simd.vri`: `vir_hw_simd_detect` has no runtime provider (falls back to `SIMD_NONE`) and `f32x4_fma`/`f64x2_fma` are pure-Vir scalar helpers (`a * b + c`).
- Verification boundary: macOS ARM64 (`O0..O3`, `--no-simd`) and Linux x86-64 (`vir-windows` WSL2 via `tools/vir_linux_x86_runner.sh`) are runtime-executed; Wasm32 SIMD128 straight-line is compiled & validated via Node `WebAssembly.compile` (loops hit `LirOp.Jmp` `E-WASM-UNSUPPORTED`); RISC-V RVV `--enable-rvv` is structurally/encoder-verified only (`BLOCKED/NO-HW-RUNNER` for execution).
- FMA scope separation: dense tensor `><` (`VIRC-ISS-0017`) is tracked independently (ARM64 `rt_matmul_f64` uses `fmadd` passing `-2^-54 != 0.0` cancellation, while baseline x86-64 `rt_matmul_f64` uses unfused SSE2 `mulsd+addsd`); general scalar single-rounding cancellation is verified via `libm` `fma()` on ARM64 & Linux x86-64, and `LirOp.VFma` uses `ARM64_FMLA_V2D` / `RISCV_VFMACC_VV` (`--enable-rvv`) while failing closed on baseline x86-64, wasm32, and baseline riscv64.

## 10. Remaining Work

- Implement x86-64 AVX/AVX2/FMA3 feature-gated tiers and vector RA register allocation class.
- Provide a runtime CPU feature provider for `vir_hw_simd_detect` and fuse `f32x4_fma`/`f64x2_fma` when vector hardware FMA is available.
- Execute RVV runtime binaries once a RISC-V RVV hardware or QEMU user-mode runner is provisioned.

## 11. Conclusion

PARTIALLY_RESOLVED

Compiler release `2026.2.34` resolves all audited correctness/telemetry/structural defects (`AUDIT.md` §6): inert Pass 10 telemetry hook `102` is removed, Pass 20 SLP/LoopVec is dtype-aware and CFG/SSA-verified under `mirOptRunTransform(6)` with fresh SSA tail vregs and `MIR_INTR_THROW` termination preservation, RVV 1.0 (`260..271`) verify/print/encode paths are implemented behind `--enable-rvv`, and deterministic FMA single-rounding cancellation (`-2^-54 != 0.0`), negative fail-closed checks, and multi-target SIMD matrix/mutation suites (`tests/test_fma_single_rounding_gate.sh`, `tests/backend_convergence/test_simd_matrix_contract.sh`) are registered and passing within hardware-runner bounds. Unimplemented feature sets (x86 AVX2/FMA3, RA vector register class, `vir_hw_simd_detect` provider, RISC-V RVV execution) remain explicitly tracked as open under `VIRC-ISS-0036`.

## 12. Related Papers

- `VIRC-ISS-0036` — source issue.
- `VIRC-PLN-0084` — source plan.
- `VIRC-PLN-0055` — converged backend plan.
- `VIRC-RPT-0072` — converged backend report.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial accepted report resolving VIRC-ISS-0036 |
| 2026-11-03 | Independent acceptance correction: prior ACCEPTED/ready for closure assessment was reopened pending version completion gate and Wasm VFma fix. See docs/evidence/acceptance-2026-11-03/README.md. |
| 2026-11-03 | Repaired WebAssembly VFma lowering (vector & scalar accumulation) in lir_codegen_wasm.vri; satisfied version completion gate with compiler release 2026.2.30. |
| 2026-11-04 | Reopened VIRC-ISS-0036 and transitioned report to REVIEW following independent audit: eliminated double-rounding mul+add in x86-64 baseline and fail closed with diagnostic pending single-rounding FMA emulation. |
| 2026-11-11 | Verified fail-closed diagnostics on non-ARM64 and single-rounding ARM64 NEON FMA via test_fma_single_rounding_gate.sh; status updated to ACCEPTED, ready for close. |
| 2026-11-17 | Reconciled report conclusion to `PARTIALLY_RESOLVED` for `2026.2.34` after resolving `AUDIT.md` §6 findings (`opt_backend.vri` hook `102` removal, `slp_common`/`slp`/`loop_vectorize` dtype contracts & fresh SSA tail vregs, `MIR_INTR_THROW` CFG/SSA terminator helpers, RVV 1.0 `260..271` MC/verify/print/encode, non-integer `-2^-54` FMA cancellation, and matrix/mutation suites across macOS ARM64 & Linux x86-64 WSL2). Separated tensor (`VIRC-ISS-0017`) vs general-vector evidence and documented remaining unimplemented scope accurately. |
| 2026-11-18 | Post-review P1 fix (`compiler/src/ir/mir/opt/loop_vectorize.vri`): when vectorizing loops with a scalar remainder tail (`trip_n > vec_limit`), bind a post-loop SSA `post_iv_v = trip_n` and rewrite post-loop uses via `mir_lv_rewrite_post_loop_iv` (also gating single-predecessor `end_b` and non-branching `body_b`), preserving `i == 5` after loop exit. Added permanent regression `SIMD-013` (`tests/strict_v2/simd_loop_post_iv_e2e.vri`) in `tests/spec_gap_contract/manifest.tsv` and `run_tests.sh` Group 24; verified across `-O0`, `-O1`, `-O2`, `-O3`, `-O2 --no-simd`, `-O3 --no-simd` on macOS ARM64 plus Linux `x86_64` WSL2 and Linux `arm64` (`quizzman`). |
