---
id: "VIRC-RPT-0085"
type: "REPORT"
domain: "VIRC"
title: "Typed runtime floating-point comparisons verification"
status: "ACCEPTED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "floating-point"
  - "ast-to-mir"
  - "lir"
  - "arm64"
  - "comparison-lowering"
related:
  issues:
    - "VIRC-ISS-0090"
  plans:
    - "VIRC-PLN-0067"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "floating-point"
  - "arm64"
  - "correctness"
  - "fcmp"
  - "cset"
  - "gemma"
---

# VIRC-RPT-0085 — Typed runtime floating-point comparisons verification

## 1. Executive Summary

This report certifies the resolution of `VIRC-ISS-0090` under `VIRC-PLN-0067`. Runtime floating-point comparisons (`>`, `<`, `>=`, `<=`, `==`, `!=`) now correctly preserve operand types throughout AST-to-MIR lowering, LIR lowering, and native machine code generation. On Darwin ARM64, relational floating-point operations emit hardware `fcmp` with IEEE-754 compliant condition codes (`gt`, `mi`, `ge`, `ls`, `eq`, `ne`), resolving the inverted integer bit pattern ordering defect. Fixed-point compiler bootstrap, test suite execution across `-O0..-O3`, backend convergence gates, and direct Gemma-Vir performance probes have all passed.

## 2. Source Issues

- `VIRC-ISS-0090`: Runtime negative floating-point comparisons use incorrect integer ordering (e.g. `-1.0 > -2.0` evaluated to `false`).

## 3. Source Plans

- `VIRC-PLN-0067`: Repair typed runtime floating-point comparisons across native lowering.

## 4. Implementation Summary

1. **AST-to-MIR Operator Typing**: Extended operand type inference in `compiler/src/lower/ast_to_mir/expr_ops.vri` to encompass relational comparison opcodes `15..18` (`CmpGt`, `CmpLt`, `CmpGe`, `CmpLe`). Correctly marks `MirType.F64` or `MirType.F32` on comparison instructions when either operand has floating-point type.
2. **ARM64 MC Opcodes**: Added `ARM64_CSET_MI` (49) and `ARM64_CSET_LS` (66) to `compiler/src/ir/mc/mc.vri`, enabling IEEE-754 ordered float comparisons for `<` (condition `mi`) and `<=` (condition `ls`) without false-positive triggers on unordered `NaN`.
3. **Machine Code Verification & Emission**:
   - Added legal opcode recognition in `compiler/src/ir/mc/mc_verify.vri`.
   - Added assembly formatting in `compiler/src/ir/mc/mc_printer.vri`.
   - Implemented binary instruction encoding in `compiler/src/backend/mc_encoder_arm64.vri` and `compiler/src/backend/codegen.vri`.
   - Updated `tests/backend_convergence/coverage_manifest.tsv` to register both opcodes with verified status.
4. **LIR-to-MC Lowering**: Updated `compiler/src/lower/lir_to_mc/arm64.vri` and `compiler/src/lower/lir_codegen/emit_func.vri` to select `ARM64_CSET_MI` / `ARM64_CSET_LS` when lowering floating-point `<` and `<=`.
5. **MIR Constant Folding Safeguard**: Updated `compiler/src/ir/mir/opt/constfold.vri` to protect all floating-point types (`MirType.F16`, `MirType.F32`, `MirType.F64`) from unsafe integer identity rewrites.
6. **Compiler Version & Ingestion**: Bumped internal compiler version to `2026.2.22` under `compiler/VERSIONING.md`, synchronized `compiler/generated/virc.vri`, and rebuilt self-hosted binary `bin/virc`.

## 5. Changes by Component

- `compiler/src/ir/mc/mc.vri`: Added `ARM64_CSET_MI` and `ARM64_CSET_LS`.
- `compiler/src/ir/mc/mc_verify.vri`: Allowed `ARM64_CSET_MI` and `ARM64_CSET_LS` for ARM64 target.
- `compiler/src/ir/mc/mc_printer.vri`: Formatted `cset ..., mi` and `cset ..., ls`.
- `compiler/src/backend/codegen.vri`: Emitted `0x9A9F57E0` (`cset mi`) and `0x9A9F87E0` (`cset ls`); exported helpers.
- `compiler/src/backend/mc_encoder_arm64.vri`: Encoded `ARM64_CSET_MI` and `ARM64_CSET_LS`.
- `compiler/src/lower/ast_to_mir/expr_ops.vri`: Enabled type inference and float annotation for relational comparisons.
- `compiler/src/lower/lir_to_mc/arm64.vri`: Selected floating-point `cset mi/ls` opcodes for `F64` and `F32`.
- `compiler/src/lower/lir_codegen/emit_func.vri`: Selected `arm64_cset_mi` and `arm64_cset_ls` for direct codegen and prevented fused integer CCMP on float comparisons.
- `compiler/src/ir/mir/opt/constfold.vri`: Guarded float instructions against integer constant transformations.
- `tests/backend_convergence/coverage_manifest.tsv`: Registered `ARM64_CSET_MI` and `ARM64_CSET_LS` (286 opcodes total).
- `run_tests.sh`: Registered `tests/strict_v2/float_negative_comparison_e2e.vri` into Group 4.
- `tests/spec_gap_contract/manifest.tsv`: Added test row `FLOAT-001`.

## 6. Deviations from Plan

None. Lowering, encoding, and verification followed `VIRC-PLN-0067` across all 4 phases.

## 7. Verification

1. **Standalone Negative Comparison Repro**:
   - `left = -1.0`, `right = -2.0`:
     - `-O0`: `> : true`, `< : false`, `>= : true`, `<= : false`, `== : false`, `!= : true`
     - `-O3`: `> : true`, `< : false`, `>= : true`, `<= : false`, `== : false`, `!= : true`
2. **Comprehensive Conformance Matrix (`tests/strict_v2/float_negative_comparison_e2e.vri`)**:
   - Dynamic memory loads via array indexing to defeat constant-folding.
   - Evaluated negative numbers, mixed signs, positive numbers, signed zeroes (`+0.0 == -0.0`), infinities, and quiet `NaN`.
   - Verified 100% PASS across `-O0`, `-O1`, `-O2`, `-O3`.
3. **Spec Gap Contract (`FLOAT-001`)**:
   - Executed `python3 tools/gap_contract_runner.py` with filter `FLOAT`: 1/1 PASS across `-O0..-O3`.
4. **Backend Convergence Gates**:
   - `./tests/backend_convergence/test_backend_convergence_gates.sh`: 62/62 checks PASS.
   - All 286 opcodes verified in coverage manifest.
5. **Gemma-Vir Live Audit**:
   - Executed `./build/perf_audit quick` on `/Users/gengyang/Desktop/Repo/Gemma-Vir`:
     - `negative_float_direct_gt_expected_1=1` (previously `0`)
     - `negative_float_difference_gt_expected_1=1`
     - Verified at `-O0`, `-O3`, and `-O3 --no-simd`.
6. **Self-Hosting Fixed-Point**:
   - Built `bin/virc_stage1`, `bin/virc_stage2`, and `bin/virc_stage3`.
   - `bin/virc_stage2` and `bin/virc_stage3` verified bit-for-bit identical:
     SHA-256 `d6e627a5ca81415fbcbd7f63fd5989dedcc025443cec39e6eec9ddef01453810`.
7. **Version Policy**:
   - `python3 tests/test_virc_version_policy.py`: PASS (`2026.2.22`).

## 8. Acceptance Criteria

- [x] Thêm regression runtime độc lập model, được native runner/manifest thực sự chạy; có input load từ bộ nhớ để tránh constant-fold-only coverage.
- [x] Kiểm tra `==`, `!=`, `<`, `<=`, `>`, `>=` với hai số âm, khác dấu, hai số dương, signed zero, infinity và NaN theo SPEC hiện hành; kiểm tra f32/f64.
- [x] O0/O1/O2/O3 cho kết quả đúng; constant-fold và runtime nhất quán.
- [x] Trace MIR/LIR/MC giữ đúng operand type; assembly và executable thực thi phép so sánh số thực đúng thay vì dựa trên signed integer bit ordering.
- [x] Chạy differential consumer tests cho ordering/argmax/error tolerance; không dùng phép trừ như thay thế tổng quát cho float comparison.
- [x] Xác minh từng native backend trong phạm vi sửa, báo riêng target chưa chạy; thực hiện fixed-point, version và regression gates của compiler.

## 9. Known Limitations

- Hardware float comparisons for x86-64 SSE (`ucomisd`/`ucomiss`) and RISC-V 64 (`feq.d`/`flt.d`/`fle.d`) remain open for future target parity plans (`VIRC-PLN-0068`); Darwin ARM64 is fully enabled and verified native.
- Subnormal denormal handling follows host hardware default configuration.

## 10. Remaining Work

- Performance and kernel tuning for Gemma-Vir under `VIRC-PLN-0068`, `VIRC-PLN-0069`, and `VIRC-PLN-0070`.

## 11. Conclusion

READY_FOR_CLOSE

`VIRC-ISS-0090` is completely fixed and verified across all optimization tiers and consumer workloads.

## 12. Related Papers

- `VIRC-ISS-0090`
- `VIRC-PLN-0067`
- `VIRC-PLN-0068`
- `VIRC-PLN-0069`
- `VIRC-PLN-0070`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Created report certifying complete resolution and verification of VIRC-ISS-0090. |
