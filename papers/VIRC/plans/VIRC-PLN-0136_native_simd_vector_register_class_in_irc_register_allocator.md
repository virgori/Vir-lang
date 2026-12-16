---
id: "VIRC-PLN-0136"
type: "PLAN"
domain: "VIRC"
title: "Native SIMD Vector Register Class in IRC Register Allocator"
status: "COMPLETED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/lir"
  - "regalloc"
  - "lower/lir_to_mc"
  - "simd"
related:
  issues:
    - "VIRC-ISS-0156"
  plans: []
  reports:
    - "VIRC-RPT-0165"
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "regalloc"
  - "arm64"
  - "x86-64"
  - "performance"
---

# VIRC-PLN-0136 — Native SIMD Vector Register Class in IRC Register Allocator

## 1. Objective

Introduce a first-class SIMD vector register class into LIR and the Iterated Register Coalescing (IRC) register allocator so live vector values (`flux` and auto-vectorized SLP/loop SIMD values) stay resident in architectural SIMD registers (`v16..v31` on ARM64 NEON, `xmm6..xmm15`/`ymm6..ymm15` on x86-64 SSE2/AVX2) across chained vector operations, eliminating redundant scratch-register memory reloads and eliminating stores for non-escaping intermediate vectors, with zero compile-time or RAM regression on non-vector functions.

## 2. Source Issues

- `VIRC-ISS-0156`

## 3. Scope

### In Scope
1. **LIR & Target Register Bank (`lir.vri`, `lir_target_desc.vri`):**
   - Add `LirOperandType.VRegVec = 7`.
   - Extend `LirFunc` with arena-backed optional vector allocation tables (`vec_phys_lo`, `vec_phys_hi`, `vec_escape`, default `0` for non-vector functions).
   - Add target vector register bank descriptors (`target_desc_vec_k()`, `target_desc_vec_phys_reg(color)`):
     - ARM64 NEON: `K_vec = 16` (`v16..v31`, caller-saved on AAPCS64, disjoint from FP args `v0..v7` and scratch `v2..v5`).
     - x86-64 SSE2/AVX2: `K_vec = 10` (`xmm6..xmm15` / `ymm6..ymm15`, disjoint from FP args/scratch `xmm0..xmm5`).
     - RISC-V RVV: `K_vec = 16` (`v8..v23`).
2. **Vector IRC Graph-Coloring Pass (`compiler/src/ir/lir/regalloc/vec_alloc.vri`):**
   - Fast zero-allocation pre-scan skipping non-vector functions (`0` allocations on scalar self-host functions).
   - Identify vector-valued vregs from static-lane `VAdd`/`VSub`/`VMul`/`VFma`/`Splat`, compute escape status (`Call`, `SetArg`, `Ret`, `Store`, `VStore`, `Shuffle`, `Intrinsic`, cross-block use), compute live ranges & interference graph, and color via Chaitin–Briggs/IRC over `K_vec` registers (`1` reg for 2-lane or 4-lane AVX2 `ymm`; `2` regs `lo`/`hi` for 4-lane 128-bit NEON/SSE2; graceful spill fallback to handle memory when `degree >= K_vec`).
   - Invoke `lir_allocate_vector_registers(final_func, n_nodes)` from `lir_allocate_registers_color` in `lir_regalloc_color.vri`.
3. **Register-Resident Vector Lowering (`arm64/vector.vri` + `arm64.vri`, `x86_64/helpers.vri` + `x86_64.vri`):**
   - Track per-block physical vector register residency bitmask (`vec_resident_mask`), resetting cleanly at block boundaries, `Call`, `TailCall`, `Store`, `VStore`, `Shuffle`, `MIR_INTR_INDEX_STORE`, and branches.
   - Reuse already-resident allocated SIMD registers on `src1`/`src2` without reloading (`ldr q` / `vmovupd` / `movdqu`), compute directly into the destination's allocated SIMD register, and omit backing-handle stores (`str q` / `vmovupd` / `movdqu`) when `vec_escape[dst] == 0`.
   - Preserve exact AVX2 `vzeroupper` hygiene on call/exit boundaries.
4. **Verification & Benchmarks:**
   - Add a chained-vector + >32-live-vector pressure regression & disassembly gate checking reduced `ldr q`/`str q` and `vmovupd` counts and exact runtime parity across `-O0..-O3` and `--no-simd` on ARM64 and `linux-x86_64` (SSE2 + AVX2).
   - Verify 3-stage bit-exact self-host bootstrap and zero compile-time/RAM regression.

### Out of Scope
- Wasm32 SIMD128 (already uses typed `v128` virtual stack/locals).
- RISC-V standalone ELF execution (tracked separately by `VIRC-ISS-0116`).

## 4. Current Architecture

`compiler/src/lower/lir_to_mc/arm64/vector.vri` and `compiler/src/lower/lir_to_mc/x86_64/helpers.vri` always load `src1` and `src2` from `[r_ptr + 16 + vi*8]` into fixed scratch registers (`v2`/`v3` or `xmm0`/`xmm1`/`ymm0`/`ymm1`), compute into scratch (`v4` or `xmm0`/`ymm0`), and immediately store back to `[r_dst + 16 + vi*8]` on every vector instruction.

## 5. Proposed Architecture

A dedicated vector IRC graph-coloring pass (`vec_alloc.vri`) assigns physical SIMD registers (`v16..v31` / `xmm6..xmm15` / `ymm6..ymm15`) to vector vregs and marks non-escaping intermediates. Target LIR-to-MC emitters track register residency per call/store-free basic-block region, keeping live vectors in their IRC-assigned SIMD registers and eliding dead backing stores for non-escaping intermediates.

## 6. Design Decisions

- **Caller-saved high SIMD bank (`v16..v31` on ARM64, `xmm6..xmm15`/`ymm6..ymm15` on x86-64):** Zero callee-saved prologue/epilogue overhead, completely disjoint from scalar FP `v0..v7`/`xmm0..xmm5` and scratch regs, and sound across calls via call-boundary residency invalidation.
- **Zero-cost fast path for scalar functions:** Functions with no static-lane vector ops skip vector IRC with zero allocations, guaranteeing `0` compile-time and `0` RAM regression on self-host builds.

## 7. Implementation Plan

1. Update `lir.vri` and `lir_target_desc.vri` with `LirOperandType.VRegVec`, `LirFunc` vector allocation metadata, and target vector bank helpers.
2. Implement `compiler/src/ir/lir/regalloc/vec_alloc.vri` (using `arena:` for temporary graph/liveness scratch), register it in `compiler/module.list` and `compiler/src/entry.vri`, and invoke it from `lir_regalloc_color.vri`.
3. Update `compiler/src/lower/lir_to_mc/arm64/vector.vri` + `arm64.vri` and `compiler/src/lower/lir_to_mc/x86_64/helpers.vri` + `x86_64.vri` to use IRC-assigned vector registers, track residency, and elide stores for non-escaping intermediates.
4. Add chained-vector + high-pressure (>32 live vectors) runtime and `-S` disassembly regression tests in `tests/backend_convergence/test_simd_matrix_contract.sh`.

## 8. Compatibility

100% backward compatible. Escaping `flux` handles retain identical memory layout and ABI.

## 9. Migration

None required.

## 10. Validation Plan

- `-S` disassembly comparison on chained `flux` ops proving significant reduction in `ldr q` / `str q` (ARM64) and `vmovupd` / `movdqu` (x86-64) instructions and presence of allocated `v16..v31` / `xmm6..xmm15` / `ymm6..ymm15` registers.
- 16-live-vector (`SIMD-015`) and >32-live-vector spill/call-preservation runtime parity across `-O0..-O3` and `--no-simd` on ARM64 and live `linux-x86_64` (`qemu-x86_64 -cpu max`).
- 3-stage bit-exact self-host bootstrap + full test suites (`perf-hotspots`, `test_simd_matrix_contract.sh`, `test_fma_single_rounding_gate.sh`, `run_tests.sh 24`, `module-resolver-test`, `memory_contract -O2`, `vir-pass-check`, `sync_virc.py --check`, `check_noncanonical_vir_syntax.pl`).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Stale SIMD register across aliasing memory store or function call | Medium | High | Invalidate `vec_resident_mask = 0` at every `Call`, `TailCall`, `Store`, `VStore`, `Shuffle`, `MIR_INTR_INDEX_STORE`, and block boundary; write-through any escaping vector immediately. |
| Overwriting `src` reg when `dst` aliases `src` on 2-address x86-64 SSE2 | Medium | High | On 2-address SSE2 (`addpd dst, src`), copy `src1 -> dst` (via `movdqu`/`movapd` or scratch `xmm0`) whenever `vr_d != vr_a`; on 3-address ARM64 NEON and x86-64 AVX2, `vd, vn, vm` is natively non-destructive. |

## 12. Rollback Strategy

Disable `lir_allocate_vector_registers` (leaving `vec_phys_lo == 0`), which falls back 100% to the existing scratch-register lowering path.

## 13. Exit Criteria

- [x] Dedicated vector register class in LIR + IRC coloring (`vec_alloc.vri`) implemented and verified.
- [x] ARM64 NEON and x86-64 SSE2/AVX2 emit register-resident SIMD ops using `v16..v31` / `xmm6..xmm15` / `ymm6..ymm15` with verified reduction in vector memory traffic.
- [x] 16-live and >32-live vector pressure + call-preservation tests pass across `-O0..-O3` & `--no-simd` on ARM64 and live `linux-x86_64`.
- [x] 3-stage bit-exact self-host bootstrap, zero compile-time/RAM regression, closure report accepted, `./paper validate` clean, 1 dedicated git commit.

## 14. Related Papers

- `VIRC-ISS-0156`
- `VIRC-ISS-0036`

## 15. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-16 | compiler | Initial approved implementation plan for `VIRC-ISS-0156` native SIMD vector register class in IRC. |
| 2026-12-16 | Linked VIRC-RPT-0165 |
