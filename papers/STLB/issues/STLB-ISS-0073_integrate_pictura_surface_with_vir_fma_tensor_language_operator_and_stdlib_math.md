---
id: "STLB-ISS-0073"
type: "ISSUE"
domain: "STLB"
title: "Integrate Pictura Surface with Vir FMA Tensor language operator and stdlib math.tensor broadcasting API"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-03"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "pictura"
  - "math-tensor"
related:
  issues: []
  plans:
    - "STLB-PLN-0063"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0066"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "vir-multimedia-suite"
  - "pictura"
  - "fma-tensor"
  - "tensor"
  - "ufcs"
---

# STLB-ISS-0073 — Integrate Pictura Surface with Vir FMA Tensor language operator and stdlib math.tensor broadcasting API

## 1. Summary

Vir natively provides first-class multi-dimensional tensors (`tensor[T; ...]`), the FMA operator (`><`), MatMul (`**`), and `vir.math.tensor` (`Tensor`, `tensor_fma`, zero-copy stride-0 broadcasting). `vir.pictura` previously left `Surface` isolated from Vir's FMA Tensor standard and lacked ergonomic UFCS channel/FMA grading APIs (`img.surfaceChannel(ch)`, `img.surfaceApplyFma(gain, bias)`, `surfaceApplyColorMatrix3x3`).

## 2. Context

Image/video color grading, alpha mask compositing, and channel manipulation are library-level API responsibilities owned by `vir.pictura` (not language gaps). Exposing a dedicated `vir.pictura.tensor` module lets Vir video/image code leverage both Vir's built-in `><` FMA Tensor operator and `vir.math.tensor`'s broadcasted `tensor_fma` cleanly via UFCS.

## 3. Expected Behavior

- `vir.pictura.tensor` is registered in `stdlib/stdlib.vri` and provides:
  - Lossless `Surface <-> Tensor` (`[H, W, 4]`, `[H, W, 3]`, `[H, W]`) conversion (`surfaceToTensor`, `surfaceFromTensor`, `colorTensor4`).
  - Ergonomic UFCS channel slicing & mutation (`surfaceChannel`, `surfaceSetChannel`).
  - Broadcasted FMA color grading and alpha compositing via `vir.math.tensor.tensor_fma` (`surfaceApplyFma`, `surfaceBlendFma`).
  - Native Vir first-class `tensor[f32; 1, 3] >< tensor[f32; 3, 3]` 3×3 color matrix transform (`surfaceApplyColorMatrix3x3`).

## 4. Actual Behavior

`vir.pictura` had no `tensor.vri` bridge to `vir.math.tensor` or Vir's first-class `><` FMA tensor operator.

## 5. Reproduction

Attempt to call `img.surfaceToTensor()`, `img.surfaceChannel(0)`, `img.surfaceApplyFma(gain, bias)`, or `surfaceApplyColorMatrix3x3(...)` on a `Pictura` `Surface`.

## 6. Impact

Without `vir.pictura.tensor`, callers had to write manual per-pixel loops for channel slicing, broadcasted gain/bias grading, and 3×3 color matrices instead of using Vir's standard FMA Tensor ecosystem.

## 7. Scope

### In Scope
- `stdlib/vir/pictura/tensor.vri` + registration in `stdlib/stdlib.vri`
- `tests/multimedia/testPicturaTensorContract.vri` registered in `run_tests.sh` Group 33

### Out of Scope
- Migrating legacy `stdlib/vir/math/tensor.vri` off `mem/alloc` (`@bind(c)`).

## 8. Constraints

- Conform to `VIR-SPC-0020` (`camelCase` public APIs) and keep `vir.pictura` core free of `mem/alloc` shadowing via selective `import ... from math.tensor`.

## 9. Evidence

- `CONFIRMED`: Vir's spec §26 (`tests/strict_v2/test_spec26_ai_huge_proof.vri`, `tests/strict_v2/fma_float_rectangular_e2e.vri`) and `stdlib/vir/math/tensor.vri` already implement native `tensor[T; ...]`, `><` FMA, and stride-0 broadcasting `tensor_fma`.

## 10. Preliminary Analysis

Adding an opt-in `vir.pictura.tensor` module selectively importing `math.tensor` bridges `Pictura.Surface` cleanly to both `vir.math.tensor` and first-class `><` FMA tensors without polluting `pictura.model`'s arena allocator.

## 11. Acceptance Criteria

- [x] `pictura.tensor` registered in `stdlib/stdlib.vri` with `colorTensor4`, `surfaceToTensor`, `surfaceFromTensor`, `surfaceChannel`, `surfaceSetChannel`, `surfaceApplyFma`, `surfaceBlendFma`, and `surfaceApplyColorMatrix3x3` (using `tensor[f32; ...] >< tensor[f32; ...]`).
- [x] `tests/multimedia/testPicturaTensorContract.vri` passes in `./run_tests.sh 33` (`10/10 PASS`).
- [x] `python3 tools/check_registry_naming.py` and `./paper validate` pass with 0 errors.

## 12. Related Papers

### Issues
- Historical baseline (CLOSED): `STLB-ISS-0069` (`vir.pictura` foundation).

### Plans
- `STLB-PLN-0063` (`COMPLETED`)

### Reports
- `STLB-RPT-0066` (`ACCEPTED`, `READY_FOR_CLOSE`)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0073). |
| 2026-12-03 | Opened `STLB-ISS-0073`, implemented `vir.pictura.tensor`, verified `10/10` Group 33 PASS (`STLB-RPT-0066`), and closed (`CLOSED`). |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
