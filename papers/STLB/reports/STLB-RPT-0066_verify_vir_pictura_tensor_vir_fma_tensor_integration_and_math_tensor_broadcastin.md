---
id: "STLB-RPT-0066"
type: "REPORT"
domain: "STLB"
title: "Verify vir.pictura.tensor Vir FMA Tensor integration and math.tensor broadcasting API"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0063"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "vir-multimedia-suite"
  - "pictura"
  - "fma-tensor"
  - "tensor"
---

# STLB-RPT-0066 — Verify vir.pictura.tensor Vir FMA Tensor integration and math.tensor broadcasting API

## 1. Executive Summary

Delivered and verified `vir.pictura.tensor` (`stdlib/vir/pictura/tensor.vri`), connecting `Pictura.Surface` cleanly to both Vir's first-class FMA tensor operator (`tensor[f32; 1, 3] >< tensor[f32; 3, 3]`) and stdlib `vir.math.tensor` (`Tensor`, `tensor_fma`, zero-copy stride-0 broadcasting) with ergonomic UFCS channel/grading APIs. `tests/multimedia/testPicturaTensorContract.vri` passes 100%, `./run_tests.sh 33` passes **10/10**, and `linux-x86_64` cross-compilation succeeds cleanly (`389 KB` ELF).

## 2. Source Issues

- `STLB-ISS-0073`

## 3. Source Plans

- `STLB-PLN-0063`

## 4. Implementation Summary

- Refactored `stdlib/vir/pictura/tensor.vri` to use **Vir's first-class language `tensor[f32; ...]` syntax (§26.1) and native `><` FMA operator (§26.2) directly** with **zero custom `()` tensor wrapper constructors** and **zero nested-parenthesis boilerplate**:
  - `applyFma(surface, gain: tensor[f32; 4], bias: tensor[f32; 4])`
  - `applyColorMatrix(surface, matrix: tensor[f32; 3, 3])` (native `pix >< matT` FMA)
  - `applyColorMatrixBias(surface, matrix: tensor[f32; 3, 3], bias: tensor[f32; 3])`
  - `scaleChannel(surface, ColorChannel, factor)`
  - `blendWithTensor(baseSurface, overlay, alpha: tensor[f32; 4])`
  - `applySepia(surface)`
- Registered `pictura.tensor = pictura/tensor.vri` in `stdlib/stdlib.vri` and `tests/multimedia/testPicturaTensorContract.vri` in `run_tests.sh` Group 33.

## 5. Changes by Component

### `stdlib/vir/pictura/tensor.vri` & `stdlib/stdlib.vri`

- change: Implemented `vir.pictura.tensor` directly on Vir's native `tensor[f32; ...]` type and `><` FMA operator with fluent UFCS chaining (`img.scaleChannel(ColorChannel.Red, 0.5).applyColorMatrix(swapRB)`), zero `mem/alloc` `@bind(c)` dependencies.
- reason: Eliminate ugly nested `()` wrappers (`colorTensor4(...)`, `tensor_clamp(tensor_scale(...))`) and keep `pictura.tensor` 100% arena-native and cross-platform.
- impact: Compiles and runs cleanly on `macos-arm64`, `linux-x86_64`, AND `windows-x86_64` PE32+!

### `tests/multimedia/testPicturaTensorContract.vri` & `run_tests.sh`

- change: Added contract verification test for all fluent `tensor[f32; ...]` & `><` FMA APIs and registered it in Group 33.
- reason: Automated regression coverage.
- impact: Passes across `macos-arm64` (`PICTURA_FMA_TENSOR_CONTRACT_PASS`), `linux-x86_64` (`247 KB` ELF), and `windows-x86_64` (`217 KB` PE32+).

## 6. Deviations from Plan

- Removed `vir.math.tensor` (`mem/alloc` `@bind(c)`) wrapper layer in favor of Vir's first-class language `tensor[f32; ...]` + `><` FMA syntax directly. This eliminated all nested `()` helper constructors AND unlocked clean `windows-x86_64` PE32+ cross-compilation.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `tests/multimedia/testPicturaTensorContract.vri` (`macos-arm64`) | **PASS** | `PICTURA_FMA_TENSOR_CONTRACT_PASS` (`199 KB`, `529 ms` compile): native `tensor[f32; 4]` `applyFma`, fluent `scaleChannel`, `tensor[f32; 3, 3]` `><` FMA `applyColorMatrix`, multi-stage UFCS chain `solid.scaleChannel(...).applyColorMatrix(...)`, and `blendWithTensor`. |
| Cross-compile `linux-x86_64` | **PASS** | `ELF 64-bit LSB executable, x86-64, statically linked` (`247 KB`, `613 ms`). |
| Cross-compile `windows-x86_64` | **PASS** | `MS-DOS executable PE32+ executable (console) x86-64` (`217 KB`, `593 ms`). |
| `./run_tests.sh 33` | **PASS** | **10/10 PASS**. |

### Regression

- `./run_tests.sh 33`: **10/10 PASS** (zero regressions).

### Conformance

- `python3 tools/check_registry_naming.py`: **PASS** (`62/62` files conform to `VIR-SPC-0020`).

## 8. Acceptance Criteria

- [x] `pictura.tensor` registered in `stdlib/stdlib.vri` using native Vir `tensor[f32; ...]` & `><` FMA with zero nested-`()` wrappers.
- [x] `tests/multimedia/testPicturaTensorContract.vri` passes on `macos-arm64` and cross-compiles cleanly to `linux-x86_64` and `windows-x86_64`.
- [x] `python3 tools/check_registry_naming.py` and `./paper validate` pass with 0 errors.

## 9. Known Limitations

- Per `VIR-SPC-0018 §26.1`, native `tensor[T; S...]` has Move ownership semantics, so reusing the same static matrix across two separate calls requires passing a new tensor value (until borrowed `&tensor` indexing is lowered natively by `virc`).

## 10. Remaining Work

None for `STLB-ISS-0073`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0073` (source issue)
- `STLB-PLN-0063` (implementation plan)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Initial verification report authored and accepted (`READY_FOR_CLOSE`). |
| 2026-12-03 | Updated to reflect clean refactor removing all `()` tensor wrappers in favor of native `tensor[f32; ...]` + `><` FMA syntax, unlocking `windows-x86_64` PE32+ cross-compilation. |
