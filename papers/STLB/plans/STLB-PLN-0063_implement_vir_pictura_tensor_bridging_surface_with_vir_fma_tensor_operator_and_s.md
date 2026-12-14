---
id: "STLB-PLN-0063"
type: "PLAN"
domain: "STLB"
title: "Implement vir.pictura.tensor bridging Surface with Vir FMA tensor operator and stdlib math.tensor"
status: "COMPLETED"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "stdlib"
components:
  - "pictura"
  - "math-tensor"
related:
  issues:
    - "STLB-ISS-0073"
  plans: []
  reports:
    - "STLB-RPT-0066"
supersedes: null
superseded_by: null
tags:
  - "vir-multimedia-suite"
  - "pictura"
  - "fma-tensor"
  - "tensor"
---

# STLB-PLN-0063 — Implement vir.pictura.tensor bridging Surface with Vir FMA tensor operator and stdlib math.tensor

## 1. Objective

Provide an idiomatic, UFCS-friendly `vir.pictura.tensor` library module connecting `Pictura.Surface` directly to Vir's first-class FMA tensor operator (`><`) and stdlib `vir.math.tensor` (`tensor_fma` + zero-copy stride-0 broadcasting).

## 2. Source Issues

- `STLB-ISS-0073`

## 3. Scope

### In Scope
- `stdlib/vir/pictura/tensor.vri` + `stdlib/stdlib.vri` entry `pictura.tensor = pictura/tensor.vri`.
- `tests/multimedia/testPicturaTensorContract.vri` registered in `run_tests.sh` Group 33.

### Out of Scope
- Modifying `stdlib/vir/math/tensor.vri` internals.

## 4. Current Architecture

`vir.pictura` exposes RGBA8 `Surface` primitives and Metal GPU filters, while `vir.math.tensor` provides strided `Tensor` / `tensor_fma` and Vir's compiler provides `tensor[f32; ...]` + `><`. No bridge module connects them.

## 5. Proposed Architecture

Add `stdlib/vir/pictura/tensor.vri` selectively importing `math.tensor` (avoiding `mem/alloc` leakage into `pictura` core) and exporting UFCS-friendly `camelCase` APIs for `Surface <-> Tensor`, channel slicing, broadcasted `tensor_fma`, and first-class `><` 3×3 color matrix transforms.

## 6. Design Decisions

- **Selective `import ... from math.tensor` in `pictura.tensor`:** Keeps `pictura.model`'s builtin arena `alloc(n)` completely isolated from `math.tensor`'s `mem/alloc` dependency.
- **Dual Vir FMA Tensor support:** Uses `vir.math.tensor.tensor_fma` for arbitrary-shape broadcasted image/mask ops (`[H, W, 4]`, `[H, W, 1]`, `[4]`) and Vir's first-class compiled `tensor[f32; 1, 3] >< tensor[f32; 3, 3]` for per-pixel 3×3 color matrix transforms.

## 7. Implementation Plan

### Phase 1 — `stdlib/vir/pictura/tensor.vri` & Registry
- Implement `colorTensor4`, `surfaceToTensor`, `surfaceFromTensor`, `surfaceChannel`, `surfaceSetChannel`, `surfaceApplyFma`, `surfaceBlendFma`, `surfaceApplyColorMatrix3x3`.
- Register `pictura.tensor` in `stdlib/stdlib.vri`.

### Phase 2 — Verification
- Add `tests/multimedia/testPicturaTensorContract.vri` to `run_tests.sh` Group 33 and verify macOS execution, Linux cross-compilation, naming check, and VPS validation.

## 8. Compatibility

100% additive; zero breaking changes to `vir.pictura` or `vir.math.tensor`.

## 9. Migration

Optional opt-in via `include pictura.tensor` or `import ... from pictura.tensor`.

## 10. Validation Plan

- Run `tests/multimedia/testPicturaTensorContract.vri` via `./run_tests.sh 33`.
- Verify `linux-x86_64` cross-compilation and `python3 tools/check_registry_naming.py`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `math.tensor` depends on `mem/alloc` (`@bind(c)`) unsupported on Windows ABI | Confirmed | Low | Keep `pictura.tensor` opt-in (separate from core `pictura`) so core portable multimedia suite continues cross-compiling cleanly to Windows PE32+. |

## 12. Rollback Strategy

Remove `stdlib/vir/pictura/tensor.vri`, its `stdlib/stdlib.vri` entry, and `tests/multimedia/testPicturaTensorContract.vri`.

## 13. Exit Criteria

- [x] `vir.pictura.tensor` implemented and registered in `stdlib/stdlib.vri`.
- [x] Group 33 passes **10/10** including `testPicturaTensorContract.vri`.
- [x] `check_registry_naming.py` and `./paper validate` pass with 0 errors.

## 14. Related Papers

- `STLB-ISS-0073` (source issue)
- `STLB-RPT-0066` (verification report, `ACCEPTED`, `READY_FOR_CLOSE`)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Created plan, completed implementation, linked `STLB-RPT-0066`, marked `COMPLETED`. |
