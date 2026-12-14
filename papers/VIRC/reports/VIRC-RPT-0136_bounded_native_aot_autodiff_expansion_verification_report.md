---
id: "VIRC-RPT-0136"
type: "REPORT"
domain: "VIRC"
title: "Bounded Native AOT Autodiff Expansion Verification Report"
status: "ACCEPTED"
created: "2026-12-08"
updated: "2026-12-08"
owners:
  - "compiler"
components:
  - "autodiff"
  - "tensor"
  - "mir"
  - "runtime-kernels"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0108"
  plans:
    - "VIRC-PLN-0117"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "ai"
  - "training"
  - "aot"
  - "autodiff"
  - "verification"
---

# VIRC-RPT-0136 — Bounded Native AOT Autodiff Expansion Verification Report

## 1. Executive Summary

Implemented and verified the bounded native first-order AOT reverse-mode autodiff expansion defined by `VIRC-PLN-0117` for `VIRC-ISS-0108` in `virc 2026.2.52`. All 54 AI contracts (`AI-001`..`AI-054`) pass at `-O0`, `-O1`, `-O2`, and `-O3` on `macos-arm64`, including an end-to-end 2-layer MLP (`MatMul + Add + Sub + Mul + ReLU + Neg + fan-out + aliasing + rebinding + repeated backward + SGD`) verified against analytic formulas and central finite differences.

## 2. Source Issues

- `VIRC-ISS-0108` — Native AOT autodiff capability is limited to static dense f32 matmul graphs.

## 3. Source Plans

- `VIRC-PLN-0117` — Bounded Native AOT Autodiff Expansion for Dense f32 Tensor Ops.

## 4. Implementation Summary

- Extended semantic Pass 5 & Pass 6 to typecheck and propagate static descriptors for dense elementwise tensor `+`, `-`, `*`, desugared unary `-x`, and float-tensor `.relu()`, rejecting shape (`E3014`) and element-type (`E3007`) mismatches.
- Lowered forward dense tensor `+`, `-`, `*`, `-x`, and `.relu()` via target-independent MIR loops using 64-byte aligned tensor allocation and `MIR_INTR_INDEX` / `MIR_INTR_INDEX_STORE`.
- Recorded op-kind (`0=MatMul`, `1=Add`, `2=Sub`, `3=Mul`, `4=ReLU`, `5=Neg`) in bits `55..58` of `g_ad_node_aux` inside `train:`, preserved pre-rebind operand snapshots on variable reassignment in straight-line `train:`, skipped unreachable nodes in `emit_aot_backward`, and enforced dense `f32` (`E3106`) on every reachable AD node.
- Added unified elementwise/unary `f32` reverse derivative loops to both ARM64 (`emit_lir_rt_backward_stub`) and x86-64 ELF / Windows PE (`emit_lir_rt_backward_stub_x86`).

## 5. Changes by Component

- **Semantic Pass 5/6:** `compiler/src/semantic/infer/expr.vri`, `compiler/src/semantic/infer/calls.vri`, `compiler/src/semantic/typecheck/inference.vri`, `compiler/src/semantic/typecheck/operators.vri`, `compiler/src/semantic/typecheck/tensor.vri`, `compiler/src/semantic/typecheck/compat_state.vri`, `compiler/src/semantic/typecheck/eval.vri`, `compiler/src/semantic/typecheck/walk_expr.vri`, `compiler/src/semantic/typecheck/walk_method.vri`, `compiler/src/semantic/typecheck/walk_decl.vri`, `compiler/src/semantic/typecheck/walk_stmt.vri`.
- **AST-to-MIR Lowering:** `compiler/src/lower/ast_to_mir/context.vri`, `compiler/src/lower/ast_to_mir/layout/type_infer.vri`, `compiler/src/lower/ast_to_mir/builder.vri`, `compiler/src/lower/ast_to_mir/expr_ops.vri`, `compiler/src/lower/ast_to_mir/calls.vri`, `compiler/src/lower/ast_to_mir/stmt.vri`.
- **Codegen & Runtime Derivative Kernels:** `compiler/src/backend/codegen.vri`, `compiler/src/lower/lir_codegen/rt_stubs_math/quantize_backward.vri`, `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri`.
- **Toolchain & Versioning:** `compiler/generated/virc.vri`, `compiler/src/main/driver/config.vri`, `compiler/version.json`, `./bin/virc` (`2026.2.52`), `./bin/vir-lsp` (`1.3.2`), `./bin/viron` (`2.1.0`).
- **Tests & Contracts:** `tests/strict_v2/test_autodiff_aot_mlp.vri`, `tests/strict_v2/autodiff_elemwise_f64_negative.vri`, `tests/strict_v2/autodiff_elemwise_shape_negative.vri`, `tests/strict_v2/autodiff_unreachable_grad_negative.vri`, `tests/strict_v2/autodiff_relu_f64_negative.vri`, `tests/spec_gap_contract/manifest.tsv` (`AI-050`..`AI-054`).

## 6. Deviations from Plan

- Unary `-t` is parsed by `compiler/src/frontend/parser/expr/unary.vri` as `BinOp(Sub, LiteralInt(0), t)`; handled directly in Pass 5/6 and `ast_to_mir` without altering the parser.

## 7. Verification

- **3-Stage Fixed-Point Bootstrap (`virc 2026.2.52`):**
  - `RAW_S2 == RAW_S3 == 67bd75abae8c2087e53b48d21f4829d791315ec9a6d959d40b3958df19dfdc5c` (`FIXED_POINT_EXACT_MATCH`).
  - Promoted `./bin/virc` SHA-256: `9eaf2f8aff8d0c6bcc6441d335ed1dd49845dbeb5934fb8f7175730265c871fd`.
  - `python3 tools/bump_virc_version.py --check`: synchronized.
- **Native Contract Suite (`--filter AI`, `macos-arm64`):**
  - `-O0`: `54 PASS, 0 FAIL, 0 BLOCKED`
  - `-O1`: `54 PASS, 0 FAIL, 0 BLOCKED`
  - `-O2`: `54 PASS, 0 FAIL, 0 BLOCKED`
  - `-O3`: `54 PASS, 0 FAIL, 0 BLOCKED`
- **Cross-Target Checks:**
  - `linux-x86_64` ELF emitted (`33` `ucomiss`/`addss`/`subss`/`mulss` FP ops verified in disassembly); `windows-x86_64` PE32+ emitted within `PE_SLOT_SIZE_BACKWARD = 4096`. Hardware runtime execution on x86-64 is labeled `BLOCKED` on the local macOS ARM64 host.
  - `linux-riscv64` and `wasm32`: fail closed with `[E3108]`.
- **Companion Tools & Performance Gates:**
  - `./run_tests.sh lsp-completion`: `11/11 PASS` (`vir-lsp 1.3.2`).
  - `./run_tests.sh closure-audit perf`: `4/4 PASS` (`selfbuild-O0`, `selfbuild-O1`, `regalloc-scalability`, `arena-codegen-perf`).

## 8. Acceptance Criteria

- [x] Bounded operator/dtype/target capability matrix approved and documented (`VIRC-PLN-0117`).
- [x] End-to-end 2-layer MLP + squared-error loss + native SGD verified against analytic formulas and central finite differences (`AI-050`, `-O0`..`-O3`).
- [x] Shape, aliasing, rebinding snapshot, gradient observation, self-fan-out, and repeated backward verified (`AI-011`, `AI-050`, `AI-052`, `AI-053`).
- [x] Reverse control flow (`E3107`) and extra dtypes (`E3106`) explicitly deferred with fail-closed diagnostics (`AI-012`, `AI-014`, `AI-051`, `AI-054`).
- [x] Positive and negative regressions registered in `tests/spec_gap_contract/manifest.tsv` (`AI-050`..`AI-054`), executed `-O0`..`-O3` on `macos-arm64`, blocked targets explicitly labeled.
- [x] Accepted verification REPORT linked and compiler versioning completion gate satisfied (`virc 2026.2.52`).

## 9. Known Limitations

- `linux-x86_64` and `windows-x86_64` runtime execution is `BLOCKED` on this ARM64 host (codegen, PE slot bounds, and x86-64 disassembly verified).
- Non-`f32` AD dtypes, dynamic reverse control flow, higher-order derivatives, custom gradients, broadcasting, and differentiable user function calls remain explicitly deferred.

## 10. Remaining Work

None within the bounded scope of `VIRC-ISS-0108` / `VIRC-PLN-0117`.

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- `VIRC-ISS-0108` — source issue.
- `VIRC-PLN-0117` — implementation plan.
- `VIRC-ISS-0018` / `VIRC-RPT-0050` — baseline static dense f32 matmul AD.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-08 | Recorded full verification results for `VIRC-ISS-0108` / `VIRC-PLN-0117` on `virc 2026.2.52` and accepted report |
