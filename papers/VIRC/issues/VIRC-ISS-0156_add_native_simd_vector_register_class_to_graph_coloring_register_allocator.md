---
id: "VIRC-ISS-0156"
type: "ISSUE"
domain: "VIRC"
title: "Add native SIMD vector register class to graph-coloring register allocator"
status: "CLOSED"
severity: "S3"
priority: "P2"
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
    - "VIRC-ISS-0036"
    - "VIRC-ISS-0157"
    - "VIRC-ISS-0160"
  plans:
    - "VIRC-PLN-0136"
  reports:
    - "VIRC-RPT-0165"
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "regalloc"
  - "performance"
  - "arm64"
  - "x86-64"
  - "riscv64"
---

# VIRC-ISS-0156 — Add native SIMD vector register class to graph-coloring register allocator

## 1. Summary

Vector values (`flux` and auto-vectorized SLP/loop SIMD values) are currently allocated as general-purpose register handles pointing to lane storage and repeatedly loaded into fixed scratch SIMD registers (`v0..v3` / `xmm0..xmm3` / `ymm0..ymm3`) on every vector instruction. While semantically correct and verified under 16-live-vector call-preservation/spill pressure (`SIMD-015` in `VIRC-RPT-0137` / `VIRC-RPT-0163`), this handle-plus-scratch lowering leaves substantial SIMD throughput on the table by emitting redundant memory loads/stores around every vector operation.

## 2. Context

This issue is a focused follow-up split out from the deviation recorded in `VIRC-RPT-0137` §6 and closed `VIRC-ISS-0036`. All SIMD correctness, MC opcode coverage, single-rounding FMA, `-S` parity, and multi-target feature-gate requirements are already verified in `VIRC-ISS-0036` (`virc 2026.2.78`). This issue tracks the performance architecture upgrade to first-class vector register allocation inside the Iterated Register Coalescing (IRC) allocator.

## 3. Expected Behavior

- The LIR operand model and IRC register allocator support a dedicated vector register class (`VRegVec128` / `VRegVec256` or target-mapped vector class) distinct from integer GPRs and scalar FP registers.
- Live vector values remain resident in architectural SIMD registers (`v0..v31` on ARM64, `xmm0..xmm15` / `ymm0..ymm15` on x86-64, and `v0..v31` on RISC-V RVV) across adjacent vector operations without intermediate memory round-trips.
- Callee-saved vector ABI conventions are preserved across function calls (`v8..v15` low 64-bit / caller-save spills on AAPCS64, SysV/Win64 `xmm`/`ymm` ABI, and `vzeroupper` transitions on AVX2).
- Vector spills use properly aligned 16-byte / 32-byte stack slots without aliasing scalar spill slots.

## 4. Actual Behavior

- `compiler/src/ir/lir/` and `compiler/src/lower/lir_to_mc/` represent vector values as GPR pointers to heap/stack lane storage, loading operands into fixed scratch vector registers before each `VAdd`/`VSub`/`VMul`/`VFma` and storing the result back immediately afterward.
- `SIMD-015` (`tests/strict_v2/simd_vector_spill_call_preserve_e2e.vri`) passes functionally on ARM64 and `linux-x86_64`, but disassembly shows repeated `ldr q` / `str q` (or `vmovupd` load/store) pairs between consecutive vector instructions even when values are only used in registers.

## 5. Reproduction

```sh
./bin/virc -O2 -S tests/strict_v2/simd_vector_spill_call_preserve_e2e.vri -o /tmp/simd_spill.s
grep -E 'ldr q|str q|fadd v|fmul v' /tmp/simd_spill.s | head -n 40
```

Observe that each `fadd`/`fmul` is bracketed by scratch-register `ldr q` and `str q` memory traffic instead of keeping live vectors in allocated `v` registers.

## 6. Evidence

- CONFIRMED (`VIRC-RPT-0137` §6): vector values use handle-in-GPR + scratch-SIMD-register ABI rather than a dedicated SIMD register class in IRC.
- CONFIRMED (`VIRC-RPT-0163`, `virc 2026.2.78`): functional correctness under 16-live-vector pressure is verified on ARM64 and `linux-x86_64` (`-O0..-O3`, `--no-simd`, `--enable-avx2`, `--enable-avx2 --enable-fma`), establishing a clean baseline for performance comparison.

## 7. Scope

### Affected
- `compiler/src/ir/lir/` (vector virtual register class & interference/liveness)
- `compiler/src/ir/lir/lir_regalloc*` (IRC vector register coloring, coalescing, 16/32-byte vector spill slots, call-clobber interference)
- `compiler/src/lower/lir_to_mc/arm64/`, `compiler/src/lower/lir_to_mc/x86_64/`, `compiler/src/lower/lir_to_mc/riscv64/`

### Not affected / Unknown
- Wasm32 SIMD128 (stack/local virtual machine model; already uses typed `v128` locals/stack ops).
- Scalar integer/float IRC allocation behavior and self-host compiler correctness.

## 8. Impact

Vector-heavy numeric loops and explicit `flux` kernels incur avoidable L1 load/store traffic on every vector operation, limiting peak NEON/AVX2 throughput compared to register-resident SIMD codegen.

## 9. Preliminary Analysis

- OBSERVED: Keeping vector values in a dedicated IRC register class eliminates redundant scratch load/store pairs between chained vector ops (`a + b`, `b * c`, `fma`) and lets live loop-invariant vectors stay in registers across iterations.
- HYPOTHESIS: Extending the existing sparse liveness (`VIRC-ISS-0144`) and IRC graph coloring with a separate vector register bank (with call-clobber masks and 16/32-byte aligned spill slots) can be rolled out target-by-target starting with ARM64 NEON, then x86-64 SSE2/AVX2.

## 10. Acceptance Criteria

- [x] A dedicated vector register class is represented in LIR and allocated by IRC without breaking scalar IRC allocation or self-host bit-exact determinism.
- [x] Chained vector operations (e.g. `a + b`, `b - a`, `a * b` in `SIMD-015` and loop-vectorized kernels) stay register-resident without redundant per-op memory reloads/stores in `-S` / disassembly on ARM64 and x86-64.
- [x] Call-clobber handling and 16/32-byte aligned vector spills pass 16-live-vector and >32-live-vector pressure tests across `-O0..-O3` and `--no-simd`.
- [x] Measurable reduction in vector memory traffic and runtime on a registered SIMD microbenchmark, with zero regression in self-host compile time or peak RAM.

## 11. Related Papers

- `VIRC-ISS-0036` — Closed SIMD breadth/correctness issue from which this RA performance optimization was split.
- `VIRC-RPT-0137` — Recorded the handle-in-GPR + scratch-SIMD ABI deviation.
- `VIRC-RPT-0163` — Verified multi-target SIMD runtime baseline on `virc 2026.2.78`.

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-16 | compiler | Opened follow-up performance issue split from `VIRC-ISS-0036` / `VIRC-RPT-0137` §6 for native SIMD vector register class in IRC register allocator. |
| 2026-12-16 | Linked VIRC-ISS-0036 |
| 2026-12-16 | Linked VIRC-PLN-0136 |
| 2026-12-16 | Linked VIRC-RPT-0165 |
| 2026-12-16 | Linked VIRC-ISS-0157 |
| 2026-12-16 | Linked VIRC-ISS-0160 |
