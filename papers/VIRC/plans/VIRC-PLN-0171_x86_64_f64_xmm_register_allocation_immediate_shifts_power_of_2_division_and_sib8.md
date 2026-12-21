---
id: "VIRC-PLN-0171"
type: "PLAN"
domain: "VIRC"
title: "x86-64 f64 XMM Register Allocation, Immediate Shifts, Power-of-2 Division, and SIB8 Addressing"
status: "COMPLETED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/ir/lir/regalloc"
  - "compiler/lower/lir_to_mc/x86_64"
  - "compiler/backend/x86_64"
related:
  issues:
    - "VIRC-ISS-0191"
  plans: []
  reports:
    - "VIRC-RPT-0202"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "f64"
  - "xmm"
  - "sib"
  - "performance"
---

# VIRC-PLN-0171 — x86-64 f64 XMM Register Allocation, Immediate Shifts, Power-of-2 Division, and SIB8 Addressing

## 1. Objective

Eliminate cross-domain GPR<->XMM `movq` roundtrips, `movabs rcx, imm` shift sequences, 35-cycle `idiv` for power-of-2 divisors, and 4-instruction array address arithmetic on x86-64 (both Linux SysV AMD64 and Windows AMD64).

## 2. Source Issues

- `VIRC-ISS-0191`

## 3. Scope

### In Scope

- Enable `fp_alloc.vri` for `TargetArch.X86_64` (SysV: `xmm2..xmm15` caller-saved; Win64: `xmm2..xmm5` caller-saved, `xmm6..xmm15` callee-saved with `movdqu` prologue/epilogue save/restore).
- Fix REX prefix emission for `xmm8..xmm15` in `codegen_x86.vri` (`addsd`/`subsd`/`mulsd`/`divsd`/`sqrtsd`/`ucomisd`).
- Add `X86_64_MOVAPD_XX`, `X86_64_MOVSD_LOAD`, `X86_64_MOVSD_STORE`, `X86_64_SAR_IMM`, `X86_64_MOV_LOAD_SIB8`, `X86_64_MOV_STORE_SIB8`, `X86_64_MOVSD_LOAD_SIB8`, `X86_64_MOVSD_STORE_SIB8`.
- Immediate `shl`/`shr` (`0..63`) in `x86_64/alu_mem.vri`, signed power-of-2 division strength reduction in `x86_arith.vri`, and MC-level SIB8 + `[base+imm]` peephole in `x86_64.vri`.

### Out of Scope

- 32-bit `rorl`/`shrl` and loop-depth spill weighting (`VIRC-ISS-0192`).
- Shrink-wrapping, nothrow `r12` elision, and bump-arena fast-path (`VIRC-ISS-0193`).

## 4. Current Architecture

`fp_alloc.vri` was gated to `TargetArch.ARM64`, forcing every x86-64 scalar `f64` operation through 3 `movq` cross-domain transfers. Constant shifts emitted `movabs rcx, imm + shl reg, cl`, and `/ 2` emitted signed `idiv`.

## 5. Proposed Architecture

Mirror ARM64's `PhysRegFloat` graph-coloring allocator onto x86-64 XMM registers with ABI-exact Win64 callee-save handling, native SSE2 load/store/ALU/cmp/cast/sqrt lowering, immediate shift encoding, branchless power-of-2 signed division, and SIB8/`[base+imm]` MC peephole folding.

## 6. Design Decisions

### Decision 1

**Decision:** Reserve `xmm0..xmm1` as scratch and allocate `xmm2..xmm15` on SysV (non-call-crossing) and `xmm2..xmm5` (caller-saved) + `xmm6..xmm15` (callee-saved via `movdqu`) on Win64.

**Rationale:** Zero prologue/epilogue overhead on Linux x86-64 and full 128-bit ABI compliance on Windows x86-64.

## 7. Implementation Plan

1. Add SSE2/SAR/SIB8 MC opcodes, verifier, printer, and encoder entries.
2. Enable `fp_alloc.vri` for `TargetArch.X86_64` and wire `is_fp_reg` in `x86_64` lowering.
3. Add immediate shifts, power-of-2 division strength reduction, and `x86_mc_peephole_sib8`.
4. Bootstrap 3-stage bit-exact and benchmark on `vir-windows` (WSL2 Linux x86-64 + native Windows x86-64).

## 8. Compatibility

Fully compatible with all existing SysV AMD64 and Windows AMD64 ABI boundaries, FFI, and SIMD intrinsics.

## 9. Migration

No user-code migration required.

## 10. Validation Plan

1. macOS ARM64 3-stage bit-exact self-host (`virc 2026.2.115`) and `vm.vri -O0..-O3 = 1679159690`.
2. WSL2 Linux x86-64 benchmark suite (`spectral`, `mandelbrot`, `nbody`, `raytrace`, `sha256`, `qsort`, `fannkuch`) with 100% oracle parity.
3. Native Windows x86-64 `virai_115.exe` + `main_tests_115.exe` + `test_m1_115.exe`.

## 11. Risks

Missing REX prefix on `xmm8..xmm15` — audited and fixed across all scalar SSE2 emitters in `codegen_x86.vri`.

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0191` commit.

## 13. Exit Criteria

Verified speedups with 100% oracle parity on Linux x86-64 and native Windows x86-64.

## 14. Related Papers

- `VIRC-ISS-0191`
- `VIRC-RPT-0202`

## 15. Revision History

| Date | Author | Change |
|---|---|---|
| 2026-12-22 | @antigravity | Created and completed (`virc 2026.2.115`). |
