---
id: "VIRC-PLN-0173"
type: "PLAN"
domain: "VIRC"
title: "Vir Source to GPU LIR Compute Shader Pipeline for Apple Metal MSL and Khronos SPIR-V 1.3"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0204"
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "msl"
  - "spirv"
  - "compute"
---

# VIRC-PLN-0173 — Vir Source to GPU LIR Compute Shader Pipeline for Apple Metal MSL and Khronos SPIR-V 1.3

## 1. Objective

Implement the compute-first end-to-end Vir device shader pipeline (`AST -> Typed HIR -> MIR -> pre-RA GPU LIR -> { Apple Metal MSL, Khronos SPIR-V 1.3 }`) with `@gpu(compute)` source annotation, fail-closed device legality verification, and independent hardware/validator qualification.

## 2. Source Issues

- `VIRC-ISS-0134`
- `VIR-ISS-0026`

## 3. Scope

- Frontend/semantic/MIR registration for `@gpu(compute)` and device compute builtins (`gpu_global_id_x/y/z`, `gpu_local_id_x`, `gpu_group_id_x`, `gpu_group_size_x`, `gpu_barrier`, `gpu_load_f32`, `gpu_store_f32`, `gpu_load_i32`, `gpu_store_i32`).
- Target profiles `--target metal-msl` and `--target vulkan-spirv`.
- Shared GPU LIR verifier (`compiler/src/backend/gpu/gpu_verify.vri`), MSL emitter (`msl_emitter.vri`), and SPIR-V 1.3 binary emitter (`spirv_emitter.vri`).

## 4. Current Architecture

`virc` only lowered to host CPU and Wasm32 targets; GPU shaders were handwritten MSL strings in `stdlib/vir/gpu/metal.vri` or external GLSL-compiled SPIR-V blobs.

## 5. Proposed Architecture

Skip CPU physical register allocation for `TargetArch.MetalMSL` and `TargetArch.VulkanSPIRV` to preserve typed virtual-register GPU LIR, run fail-closed eligibility/type/resource verification (`E7100`–`E7103`), and emit MSL source and SPIR-V 1.3 binary from the same verified GPU LIR.

## 6. Design Decisions

- Reused Vir's existing `parseAttributeStatement` (`AstType.BindAttr`) for `@gpu(compute)` so host `@entry`/`main` semantics remain completely unchanged.
- Explicit typed buffer access builtins (`gpu_load_f32`/`gpu_store_f32`/`gpu_load_i32`/`gpu_store_i32`) enforce strict width preservation without silent `f64 -> f32` narrowing.
- Reverse Post-Order (RPO) block ordering + structured `OpSelectionMerge` ensures `spirv-val` conformance.

## 7. Implementation Plan

1. Add GPU compute builtins (`BuiltinId` 109–119) and `@gpu` kernel registry in `ast_to_mir.vri`.
2. Add `TargetArch.MetalMSL` / `TargetArch.VulkanSPIRV` and `ObjectFormat.MSL` / `ObjectFormat.SPIRV` in `mc.vri`, `target_spec.vri`, and driver pipeline.
3. Implement `gpu_verify.vri`, `msl_emitter.vri`, and `spirv_emitter.vri`.
4. Bootstrap `virc 2026.2.117` bit-exact across 3 stages and verify on Apple M2 GPU hardware and Khronos `spirv-val`.

## 8. Compatibility

Zero impact on existing host CPU or Wasm32 targets.

## 9. Migration

None required; GPU kernels opt in via `@gpu(compute)` and `--target metal-msl` / `--target vulkan-spirv`.

## 10. Validation Plan

- Execute emitted `.metal` shader on live Apple M2 GPU (`MTLDevice.newLibraryWithSource:`) and verify 1024/1024 exact parity against CPU reference.
- Validate emitted `.spv` binary with Khronos `spirv-val` across `-O0`, `-O1`, `-O2`, `-O3`.
- Verify fail-closed diagnostics `E7100`, `E7101`, `E7103`.
- 3-stage bit-exact self-host bootstrap and `vm.vri` regression checks.

## 11. Risks

Vendor runtime/driver compilation is still required to lower MSL/SPIR-V to native GPU ISA, as documented in `VIRC-SPC-0009`.

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0134` commit.

## 13. Exit Criteria

Hardware Metal execution passes 1024/1024, `spirv-val` passes across `-O0..-O3`, negative tests fail closed, and 3-stage bootstrap is bit-exact.

## 14. Related Papers

- Issues: `VIRC-ISS-0134`, `VIR-ISS-0026`
- Report: `VIRC-RPT-0204`

## 15. Revision History

- 2026-12-22: Created and completed.
