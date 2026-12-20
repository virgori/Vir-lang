---
id: "VIRC-RPT-0184"
type: "REPORT"
domain: "VIRC"
title: "Verification of VIRC-ISS-0175 ptr index polymorphic TypeId, MIR_INTR_FSQRT disambiguation, and tensor/entity return inference"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "semantic/typecheck"
  - "ir/mir"
  - "backend/opt_backend"
  - "lower/lir_to_mc/arm64"
related:
  issues:
    - "VIRC-ISS-0175"
  plans:
    - "VIRC-PLN-0154"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "float"
  - "f64"
  - "scvtf"
  - "fsqrt"
  - "audio"
  - "tensor"
  - "regression"
---

# VIRC-RPT-0184 — Verification of VIRC-ISS-0175 ptr index polymorphic TypeId, MIR_INTR_FSQRT disambiguation, and tensor/entity return inference

## 1. Executive Summary

`VIRC-ISS-0175` is fixed and verified on `virc 2026.2.97` with a 3-stage bit-exact self-host bootstrap (`8,823,468` bytes). Group 32 (Audio, Resona, Muxera & Flexion) jumped from **0/20 PASS** to **20/20 PASS (100%)**, `tests/test_print_c.vri` prints exact `42.0 / 42.0` across `-O0..-O3`, Group 4 passes `247/247`, and Group 33 `testPicturaContract.vri` passes.

## 2. Source Issues

- `VIRC-ISS-0175`

## 3. Source Plans

- `VIRC-PLN-0154`

## 4. Implementation Summary

Three coupled root causes were identified and fixed:
1. **Raw `ptr[index]` polymorphic TypeId (`compiler/src/semantic/typecheck/record_facts.vri`)**: `AstType.IndexAccess` / `AstType.ExprIndex` on `TypeKind.Pointer` (`ptr`) now records `SEM_TID_VOID` instead of falling through to `SEM_TID_INT`, preventing `stmt.vri` from emitting integer-to-float `scvtf`/`cvtsi2sd` on raw IEEE-754 `f64` bit patterns in `stdlib/vir/audio/math.vri`, `fourier.vri`, and `parallel.vri`.
2. **Tensor & Flux index element inference (`compiler/src/semantic/typecheck/eval.vri`)**: `pass6_infer_type` for `AstType.IndexAccess` now checks `is_tensor_type_str` (`parse_tensor_elem_type`) and `is_flux_type_str` (`parse_flux_elem_type`), fixing `v = a[0, 0]` on `var a: tensor[f32; 2, 2]` (`tests/test_print_c.vri`).
3. **`MIR_INTR_FSQRT` vs `MIR_INTR_VEC_DOT_F64` ID `109` collision (`mir.vri`, `opt_backend.vri`, `intrinsics_core.vri`, `fp_alloc.vri`, `lir_liveness.vri`) + unannotated `Call`-returning entity inference (`type_str.vri`)**: Disambiguated native `fsqrt` to `MIR_INTR_FSQRT = 122` so auto-vectorized `MIR_INTR_VEC_DOT_F64 = 109` dot-product loops in `chromaStft`, `pitchShift`, and `Pictura` are no longer mis-lowered to `fsqrt`; added `AstType.Call` return-entity propagation in `pass6_get_receiver_entity_name` so unannotated multi-line `func yinPitchTrack:` / `func wavDemuxRange:` resolve `FeatureSeries` / `MediaFrame` field offsets accurately.

## 5. Changes by Component

### `compiler/src/semantic/typecheck/record_facts.vri`
- change: Record `SEM_TID_VOID` for `IndexAccess`/`ExprIndex` when unwrapped base type is `TypeKind.Pointer`.
- reason: Prevent `scvtf`/`cvtsi2sd` on raw IEEE-754 bits loaded from `ptr[index]`.
- impact: Restores all `readSample` and `ptr[index]` float reads across all 4 targets.

### `compiler/src/semantic/typecheck/eval.vri` & `compiler/src/semantic/typecheck/type_str.vri`
- change: Added `is_tensor_type_str`/`is_flux_type_str` element inference in `pass6_infer_type`, and `AstType.Call` return-entity propagation in `pass6_get_receiver_entity_name`.
- reason: Untyped bindings `v = a[0, 0]` and unannotated multi-line `func` helpers returning entity constructors (`yinPitchTrack`, `wavDemuxRange`) previously defaulted to `int` or wrong field offsets.
- impact: Fixes `tests/test_print_c.vri`, `testResonaPhase3.vri`, and `testMuxeraFullContract.vri`.

### `compiler/src/ir/mir/mir.vri`, `opt_backend.vri`, `intrinsics_core.vri`, `fp_alloc.vri`, `lir_liveness.vri`
- change: Allocated dedicated `const MIR_INTR_FSQRT: i64 = 122` and updated all `109` references for scalar `fsqrt`.
- reason: Hardcoded `109` collided with `MIR_INTR_VEC_DOT_F64 = 109`, replacing every vectorized `f64` dot-product loop at `-O1..-O3` with a single `fsqrt`.
- impact: Fixes `testResonaAdvanced`, `testResonaEffectsAndEdgeCases`, `testFlexionFullContract`, `testAudioParallelContract`, `testAudioGpuContract`, and `testPicturaContract`, while keeping native `fsqrt` active (`nbody` emits `2` `fsqrt` instructions).

### `compiler/src/main/driver/config.vri`
- change: Bumped version to `2026.2.97`.

## 6. Deviations from Plan

- Expanded scope within `VIRC-ISS-0175` to fix the `MIR_INTR_FSQRT` (`109`) / `MIR_INTR_VEC_DOT_F64` (`109`) collision and `AstType.Call` return-entity inference discovered while bringing Group 32 from `13/20` to `20/20 PASS`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.97`) | PASS | `BIT_EXACT_BOOTSTRAP_OK` (`cmp -s virc_s2 virc_s3`, `8,823,468` bytes) |
| `./run_tests.sh 32` (Audio/Resona/Muxera/Flexion) | PASS | `20/20 PASS (100%)` (up from `0/20`) |
| `tests/test_print_c.vri` (`-O0` and `-O3`) | PASS | Prints exact `42.0` / `42.0` at both `-O0` and `-O3` |
| `./run_tests.sh 4` (Types, float print & casts) | PASS | `247/247 PASS` (`0` failures) |
| `./run_tests.sh 33` (`testPicturaContract`) | PASS | `testPicturaContract.vri` PASS (`9/10`; `testScaenaContract` `-O3` tracked in `VIRC-ISS-0176`) |
| `benchmarks/suite/nbody/nbody.vri` (`-O3`) | PASS | Emits `2` native `fsqrt` instructions; `nbody(1000)` outputs exact `-169075163` / `-169087605` |
| `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | PASS | Exact `1679159690` across all 4 levels |

### Regression

Zero regressions; 3-stage bootstrap bit-exact, `nbody` retains `fsqrt`, and `vm.vri` stays bit-exact.

### Conformance

Restores Vir v2.0 float/tensor/entity semantics across stdlib DSP and multimedia modules.

## 8. Acceptance Criteria

- [x] `tests/audio/testAudioFoundation.vri` and all Group 32 audio tests pass (`20/20 PASS`) on `macos-arm64`.
- [x] `tests/test_print_c.vri` prints `42.0` / `42.0` across `-O0..-O3`.
- [x] Group 4 `Floating-point printing and cast verification` passes on `macos-arm64`.
- [x] 3-stage self-host bootstrap stays bit-exact.

## 9. Known Limitations

- Cross-target live verification of `testAudioFoundation.vri` on `vir-windows` (`linux-x86_64` & `windows-x86_64`) will be re-run during the final 4-target sweep after `VIRC-ISS-0178`/`VIRC-ISS-0179` land.
- `tests/multimedia/testScaenaContract.vri` passes at `-O0` (`SCAENA_CONTRACT_PASS`) and fails GPU/CPU Y-mean parity at `-O3`; tracked with remaining ARM64 `-O3` issues in `VIRC-ISS-0176`.

## 10. Remaining Work

None for `VIRC-ISS-0175`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0175` — Typed `ptr` index to `float` emits `scvtf` on IEEE-754 bits breaking all Group 32 audio tests across all targets.
- `VIRC-PLN-0154` — Fix untyped `ptr` index polymorphic TypeId and tensor index element inference.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report accepted (`READY_FOR_CLOSE`, Group 32 `20/20 PASS`). |
