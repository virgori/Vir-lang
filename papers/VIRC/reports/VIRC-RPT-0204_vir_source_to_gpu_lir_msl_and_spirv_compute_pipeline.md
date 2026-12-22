---
id: "VIRC-RPT-0204"
type: "REPORT"
domain: "VIRC"
title: "Verification of Vir Source to GPU LIR Compute Shader Pipeline (MSL and SPIR-V 1.3)"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/backend/gpu"
  - "compiler/target"
  - "compiler/driver"
related:
  issues:
    - "VIRC-ISS-0134"
    - "VIR-ISS-0026"
  plans:
    - "VIRC-PLN-0173"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "msl"
  - "spirv"
  - "verification"
---

# VIRC-RPT-0204 — Verification of Vir Source to GPU LIR Compute Shader Pipeline (MSL and SPIR-V 1.3)

## 1. Executive Summary

Implemented and verified the end-to-end Vir compute shader pipeline (`AST -> Typed HIR -> MIR -> GPU LIR -> { Apple Metal MSL, Khronos SPIR-V 1.3 }`) in `virc 2026.2.117`. Verified live Apple M2 GPU hardware execution of Vir-emitted MSL (1024/1024 exact match), Khronos `spirv-val` validation of Vir-emitted SPIR-V 1.3 across `-O0..-O3`, fail-closed negative diagnostics (`E7100`, `E7101`, `E7103`), and 3-stage bit-exact self-host bootstrap.

## 2. Source Issues

- `VIRC-ISS-0134`
- `VIR-ISS-0026`

## 3. Source Plans

- `VIRC-PLN-0173`

## 4. Implementation Summary

- Added `@gpu(compute)` kernel registration and 11 GPU compute builtins (`gpu_global_id_x/y/z`, `gpu_local_id_x`, `gpu_group_id_x`, `gpu_group_size_x`, `gpu_barrier`, `gpu_load_f32`, `gpu_store_f32`, `gpu_load_i32`, `gpu_store_i32`).
- Added `--target metal-msl` and `--target vulkan-spirv` device targets in `mc.vri`, `target_spec.vri`, and driver pipeline.
- Added shared GPU LIR verifier (`gpu_verify.vri`), Apple Metal MSL emitter (`msl_emitter.vri`), and Khronos SPIR-V 1.3 binary emitter (`spirv_emitter.vri`) with RPO block ordering and structured `OpSelectionMerge`.

## 5. Changes by Component

- `compiler/src/backend/gpu/{gpu_verify.vri,msl_emitter.vri,spirv_emitter.vri}`
- `compiler/src/frontend/parser/builtins.vri`, `compiler/src/semantic/{symbols/builtins.vri,typecheck/inference.vri}`
- `compiler/src/lower/{ast_to_mir.vri,ast_to_mir/builder.vri}`, `compiler/src/pipeline.vri`
- `compiler/src/ir/mc/mc.vri`, `compiler/src/target/target_spec.vri`
- `compiler/src/main/driver/{args.vri,config.vri,pipeline.vri,pipeline/step_lower.vri,pipeline/step_backend.vri}`
- `compiler/module.list`, `compiler/generated/virc.vri`

## 6. Deviations from Plan

None; phased graphics (vertex/fragment) and legacy SPIR/OpenCL remain separate future phases as designed in `VIRC-SPC-0009`.

## 7. Verification

- **Apple M2 Metal GPU Hardware Execution (`vec_add_f32` from `/tmp/vec_add_gpu.vri`):**
  `METAL_HW_EXEC: device=Apple M2 n=1024 mismatches=0 out[0]=0.00 out[1023]=1790.25`
- **Khronos `spirv-val` Validation (`vec_add_f32` SPIR-V 1.3 binary):**
  `-O0`, `-O1`, `-O2`, `-O3` -> **100% PASS (0 errors, 0 warnings)**.
- **Fail-Closed Negative Diagnostics:**
  - `E7100`: file without `@gpu(compute)` rejected.
  - `E7101`: `@gpu(compute)` calling `print(...)` rejected.
  - `E7103`: conflicting `f32`/`i32` buffer element types rejected.
- **3-stage self-host bootstrap (`virc 2026.2.117`, `-O2 -j 8`):** bit-exact (`cmp -s virc_s2_raw virc_s3_raw`).
- **`benchmarks/suite/vm/vm.vri` (`-O0..-O3`):** `1679159690` across all 4 levels.

## 8. Acceptance Criteria

- [x] `@gpu(compute)` Vir kernels lower through canonical AST -> Typed HIR -> MIR -> GPU LIR.
- [x] Separate MSL and SPIR-V 1.3 emitters produce valid device artifacts verified on Apple M2 GPU hardware and Khronos `spirv-val`.
- [x] Unsupported host calls and type conflicts fail closed with deterministic diagnostics (`E7100`–`E7103`).

## 9. Known Limitations

Compute-first baseline (`f32`/`i32` storage buffers, uniform scalars, invocation builtins, workgroup barrier, structured control flow). Graphics stages and legacy SPIR/OpenCL are deferred to subsequent phases.

## 10. Remaining Work

None for compute MSL/SPIR-V baseline; graphics and legacy SPIR/OpenCL tracked in future phases.

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- Issues: `VIRC-ISS-0134`, `VIR-ISS-0026`
- Plan: `VIRC-PLN-0173`

## 13. Revision History

- 2026-12-22: Created and accepted.
