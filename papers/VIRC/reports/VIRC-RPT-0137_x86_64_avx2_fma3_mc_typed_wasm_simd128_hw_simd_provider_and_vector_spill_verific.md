---
id: "VIRC-RPT-0137"
type: "REPORT"
domain: "VIRC"
title: "x86-64 AVX2 FMA3 MC, Typed Wasm SIMD128, hw.simd Provider and Vector Spill Verification Report"
status: "ACCEPTED"
created: "2026-12-08"
updated: "2026-12-08"
owners:
  - "compiler"
components:
  - "simd"
  - "x86-64"
  - "wasm"
  - "mcinst"
  - "stdlib"
  - "tests"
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
  - "avx2"
  - "fma3"
  - "wasm-simd"
  - "verification"
---

# VIRC-RPT-0137 — x86-64 AVX2 FMA3 MC, Typed Wasm SIMD128, hw.simd Provider and Vector Spill Verification Report

## 1. Executive Summary

Completed the x86-64 AVX2/FMA3 MC opcode tier (`--enable-avx2`, `--enable-fma`), typed verified Wasm32 SIMD128 emitter with live Node WASI runtime execution, compiler `vir_hw_simd_detect` runtime provider + single-rounding `math.fma` in `stdlib/vir/hw/simd.vri`, and 16-live-vector register-pressure/spill/call-preservation ABI verification on `virc 2026.2.53` (`13/15` ACs of `VIRC-ISS-0036` satisfied). Only external RISC-V/x86-64 hardware runtime execution remains blocked locally due to host architecture (`macos-arm64`).

## 2. Source Issues

- `VIRC-ISS-0036` — SIMD pass 10 is inert and production vectorization is narrow and target-incomplete.

## 3. Source Plans

- `VIRC-PLN-0084` — Reconcile SIMD pass pipeline architecture and telemetry.

## 4. Implementation Summary

- **x86-64 AVX2 & FMA3 MC Tier:** Added `--enable-avx2` and `--enable-fma` CLI flags, `target_has_avx2()`/`target_has_fma()` (`target_simd_width_bytes() = 32` under AVX2, disabled under `--no-simd`), 11 typed MC opcodes (`X86_64_VMOVUPD_LOAD`..`X86_64_VZEROUPPER`, `275..285`), strict feature-gated MC verification rejecting AVX2/FMA3 under SSE2 baseline, Intel-dialect assembly printing, VEX3 machine encoding, and 256-bit YMM / fused `VFMADD213PD` lowering in `lir_to_mc/x86_64/helpers.vri`.
- **Typed Wasm32 SIMD128 Emitter:** Replaced unchecked raw `0xfd` emission in `compiler/src/lower/lir_codegen_wasm/emit_vec.vri` with `enum WasmSimdOp`, `wasm_simd_op_is_legal`, `wasm_emit_simd_op`, and `wasm_emit_simd_mem` enforcing `target_has_wasm_simd128() == 1`.
- **Stdlib `hw.simd` & `vir_hw_simd_detect` Provider:** Registered `BuiltinId.SimdDetect = 107` (`vir_hw_simd_detect`) returning the target SIMD tier (`0=NONE`, `1=NEON`, `2=SSE42`, `3=AVX2`, `5=RVV`, `6=WASM128`), registered `hw.simd = hw/simd.vri` in `stdlib/stdlib.vri`, updated `stdlib/vir/hw/simd.vri` to canonical syntax with camelCase exports, and replaced unfused `a*b+c` in `f32x4Fma`/`f64x2Fma` with single-rounding `math.fma`.
- **Vector Spill & Call-Preservation Verification:** Added `SIMD-015` exercising 16 simultaneously live float/int `flux` vectors across multiple helper calls under register pressure and stack spills (`-O0`..`-O3` and `--no-simd`).

## 5. Changes by Component

- **Target & CLI:** `compiler/src/target/target.vri`, `compiler/src/main/driver/args.vri`, `compiler/src/main/driver/cli_output.vri`.
- **MC IR, Verifier, Printer & x86-64 Encoder/Lowering:** `compiler/src/ir/mc/mc.vri`, `compiler/src/ir/mc/mc_verify.vri`, `compiler/src/ir/mc/mc_printer/regs.vri`, `compiler/src/ir/mc/mc_printer/inst_arm64.vri`, `compiler/src/ir/mc/mc_printer/inst_x86.vri`, `compiler/src/backend/codegen_x86.vri`, `compiler/src/backend/mc_encoder_x86_64.vri`, `compiler/src/lower/lir_to_mc/x86_64/helpers.vri`.
- **Wasm SIMD128:** `compiler/src/lower/lir_codegen_wasm/emit_vec.vri`.
- **Builtin & Stdlib:** `compiler/src/frontend/parser/builtins.vri`, `compiler/src/lower/ast_to_mir/builder.vri`, `compiler/src/lower/ast_to_mir/calls.vri`, `stdlib/stdlib.vri`, `stdlib/vir/hw/simd.vri`.
- **Toolchain & Versioning:** `compiler/generated/virc.vri`, `compiler/src/main/driver/config.vri`, `compiler/version.json`, `./bin/virc` (`2026.2.53`), `./bin/vir-lsp` (`1.3.2`), `./bin/viron` (`2.1.0`).
- **Tests:** `tests/backend_convergence/test_mc_roundtrip.vri`, `tests/backend_convergence/test_simd_matrix_contract.sh`, `tests/strict_v2/simd_hw_detect_fma_e2e.vri`, `tests/strict_v2/simd_vector_spill_call_preserve_e2e.vri`, `tests/spec_gap_contract/manifest.tsv` (`SIMD-012`..`SIMD-015`).

## 6. Deviations from Plan

- Vector values continue using the verified handle-in-GP-register + stack-spill + scratch-SIMD-register ABI rather than introducing a separate SIMD register class into graph-coloring RA; call preservation and heavy spill pressure are verified end-to-end by `SIMD-015`.

## 7. Verification

- **3-Stage Fixed-Point Bootstrap (`virc 2026.2.53`):**
  - `RAW_S2 == RAW_S3 == 746938f5630185a03def7f6502b3cce7e3512c593b0ab30d47940413c098efc8` (`FIXED_POINT_EXACT_MATCH`).
  - Promoted `./bin/virc` SHA-256: `72997df610f60e316dfc1fdd5c4fd3f81ce915b79214978f2d5b727db313504f`.
  - `python3 tools/bump_virc_version.py --check`: synchronized.
- **MC Roundtrip & Feature-Gate Suite (`tests/backend_convergence/test_mc_roundtrip.vri`):**
  - `PASS: x86-64 AVX2/FMA3 MCModule roundtrip (feature-gate negative, verify, asm, encode) successful`
  - `PASS: RISCV64 RVV MCModule roundtrip (feature-gate negative, verify, asm, encode) successful`
  - `=== ALL MCModule Roundtrip & Mutation Tests PASSED ===`
- **SIMD Matrix & Mutation Gate (`tests/backend_convergence/test_simd_matrix_contract.sh`):**
  - `PASS: macOS ARM64 SIMD matrix & parity passed`
  - `PASS: x86-64 AVX2 (-S & ELF objdump) and SSE2 baseline isolation verified`
  - `PASS: Wasm32 SIMD128 runtime executed and verified via Node WASI` (`11.0`, `18.0`, `90.0`, `44`, exit `0`)
  - `PASS: telemetry clean and --mutate-mir=bypass_slp / missing_slp_tail mutations verified`
- **FMA Gate (`tests/test_fma_single_rounding_gate.sh`):** `PASS: all FMA single-rounding and fail-closed scope gates passed`.
- **SIMD Manifest Suite (`SIMD-012`..`SIMD-015`, `macos-arm64`):** `4/4 PASS` at `-O0`, `-O1`, `-O2`, `-O3`.
- **Companion Tools & Performance Gates:** `./run_tests.sh lsp-completion`: `11/11 PASS`; `./run_tests.sh closure-audit perf`: `4/4 PASS`.

## 8. Acceptance Criteria

- [x] AC #8: x86-64 AVX2/FMA3, RISC-V RVV 1.0, and typed verified Wasm SIMD128 MC/opcode tiers implemented and verified.
- [x] AC #11: Handle-based vector spill/call-preservation ABI verified under 16-live-vector register pressure (`SIMD-015`, `-O0`..`-O3` & `--no-simd`).
- [x] AC #13: `vir_hw_simd_detect` runtime provider and single-rounding `math.fma` in `stdlib/vir/hw/simd.vri` verified (`SIMD-014`).
- [ ] AC #10 & #14: ARM64 NEON and Wasm32 SIMD128 runtime-verified; RISC-V RVV & x86-64 AVX2 hardware runtime execution remains `BLOCKED` on this Apple Silicon host.

## 9. Known Limitations

- Native hardware runtime execution for `linux-x86_64` AVX2/FMA3 and `linux-riscv64` RVV requires external x86-64 AVX2/FMA3 and RISC-V RVV runners (not available on the local `macos-arm64` host).

## 10. Remaining Work

- Run hardware runtime verification for `linux-x86_64` (`--enable-avx2 --enable-fma`) and `linux-riscv64` (`--enable-rvv`) once CI/hardware runners are provisioned to close the final 2 hardware-runner ACs of `VIRC-ISS-0036`.

## 11. Conclusion

`REQUIRES_FOLLOWUP`

## 12. Related Papers

- `VIRC-ISS-0036` — source issue (`13/15` ACs satisfied; remains `IMPLEMENTING` solely for external x86-64/RISC-V hardware runtime verification).
- `VIRC-PLN-0084` — SIMD pass pipeline plan.
- `VIRC-RPT-0131` — prior SIMD pass 10 & RVV verification report.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-08 | Verified x86-64 AVX2/FMA3 MC tier, typed Wasm SIMD128 Node WASI runtime, `vir_hw_simd_detect` + fused `hw.simd` FMA, and 16-vector spill/call-preservation on `virc 2026.2.53` |
