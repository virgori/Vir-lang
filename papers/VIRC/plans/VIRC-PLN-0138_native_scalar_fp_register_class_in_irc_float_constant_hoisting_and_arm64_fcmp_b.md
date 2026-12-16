---
id: "VIRC-PLN-0138"
type: "PLAN"
domain: "VIRC"
title: "Native scalar FP register class in IRC, float constant hoisting, and ARM64 fcmp+b.cc fusion"
status: "COMPLETED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/lir"
  - "regalloc"
  - "lower/lir_to_mc"
  - "backend"
related:
  issues:
    - "VIRC-ISS-0157"
  plans: []
  reports:
    - "VIRC-RPT-0167"
supersedes: null
superseded_by: null
tags:
  - "fp"
  - "f64"
  - "regalloc"
  - "codegen"
  - "performance"
  - "arm64"
---

# VIRC-PLN-0138 — Native scalar FP register class in IRC, float constant hoisting, and ARM64 fcmp+b.cc fusion

## 1. Objective

Add a dedicated scalar floating-point physical register class (`LirOperandType.PhysRegFloat`, ARM64 `d16..d31` caller-saved + `d8..d15` callee-saved) to LIR and IRC register allocation, hoist loop-invariant float immediates out of hot loops (with 1-instruction `fmov d, #imm8` / `fmov d, xzr` encoding), and fuse ARM64 `fcmp` + `b.<cc>` with exact IEEE-754 NaN semantics — eliminating per-op `fmov x↔d` round-trips and redundant FP stack spills.

## 2. Source Issues

- `VIRC-ISS-0157`

## 3. Scope

### In Scope
- Add `LirOperandType.PhysRegFloat = 8` and `LirFunc.used_fp_callee_mask` in `compiler/src/ir/lir/lir.vri`.
- Add modular scalar FP graph-coloring register allocator `compiler/src/ir/lir/regalloc/fp_alloc.vri` (zero-overhead fast pre-scan on non-FP functions; colors pure scalar FP vregs into `d16..d31` + call-live `d8..d15` before integer IRC so FP values never contend with GPRs).
- Hoist loop-invariant float immediates used in loop-body FP arithmetic/comparisons into free `d16..d31` registers in loop preheaders, and add 1-instruction `fmov d, #imm8` / `fmov d, xzr` helper in `arm64/alu_mem.vri`.
- Update ARM64 lowering (`arm64.vri`, `arm64/alu_mem.vri`, `mc.vri`, `mc_encoder_arm64/inst.vri`, `mc_printer/inst_arm64_hi.vri`, `backend/codegen.vri`) to:
  - Operate directly on `PhysRegFloat` operands in `fadd`/`fsub`/`fmul`/`fdiv`/`fcmp`/`fmov`/`ldr d`/`str d` with 0 `fmov x↔d` round-trips.
  - Save/restore used `d8..d15` pairs in prologue/epilogue (`stp d, d, [sp, #-16]!` / `ldp d, d, [sp], #16`) and account for them in stack-overflow probe.
  - Fuse `fcmp` + `b.<cc>` (`beq`/`bne`/`bgt`/`bge`/`bmi`/`bls` and inverted `bne`/`beq`/`ble`/`blt`/`bpl`/`bhi`) with exact NaN ordering.
- Add registered regression tests in `./run_tests.sh` covering FP register pressure, `d8..d15` call preservation, NaN `fcmp` branches, and Mandelbrot scalar `f64` performance.

### Non-Goals
- Changing `VIRC-ISS-0156` SIMD vector register allocation (scalar FP allocator coordinates with `vec_alloc` to avoid register collisions).
- Changing `x86_64`, `riscv64`, or `wasm32` scalar FP lowering in this plan (can be tracked separately if needed).

## 4. Current Architecture

All scalar `f64`/`f32` virtual registers are allocated in integer GPRs (`x19..x27`) or stack slots. Every scalar FP op in `arm64/alu_mem.vri` moves operands via `ARM64_FMOV_DX` into scratch `d0`/`d1`, executes the FP instruction, and moves the result back via `ARM64_FMOV_XD`. Float constants emit 4-instruction `movz`/`movk` + `fmov` inside loops, and `arm64.vri:329` disables `fcmp`+`b.<cc>` fusion via `last_cmp_is_float == 0`.

## 5. Proposed Architecture

1. **Scalar FP Register Allocation (`fp_alloc.vri`)** runs before integer IRC inside `lir_allocate_registers` on ARM64:
   - Identifies vregs whose defs and uses are all FP-register-safe (`Add`/`Sub`/`Mul`/`Div`/`Cmp` with `F64|F32`, `Mov`, `Load`/`Store` with `F64|F32`, and `Intrinsic` float converts/loads/stores).
   - Builds liveness & interference graph for FP vregs + call-crossing detection.
   - Colors non-call-crossing FP vregs first into `d16..d31` (16 caller-saved regs, zero prologue cost), then call-crossing FP vregs into `d8..d15` (8 callee-saved regs, saved/restored in prologue/epilogue). Any excess spills gracefully back to normal integer/stack IRC.
   - Rewrites colored FP vregs to `LirOperandType.PhysRegFloat(d_reg)` before integer IRC runs, freeing integer GPRs completely.
2. **Loop-Invariant Float Immediate Hoisting** in `fp_alloc.vri`:
   - For natural loops (identified by back-edge `B_tail -> B_hdr` where `B_hdr` has a single preheader block `B_pre`), hoists repeated float `Imm` operands in `Add`/`Sub`/`Mul`/`Div`/`Cmp` into unused `d16..d31` registers initialized in `B_pre` (only when the loop body contains no calls or when a free `d8..d15` is available).
3. **ARM64 MC Lowering (`arm64.vri`, `arm64/alu_mem.vri`)**:
   - Direct `PhysRegFloat` operand handling in `Add`/`Sub`/`Mul`/`Div`/`Cmp`/`Mov` (`ARM64_FMOV_DD`, `ARM64_FMOV_DIMM`, `ARM64_LDR_D_UOFF`, `ARM64_STR_D_UOFF`).
   - Exact NaN-preserving `fcmp` + `b.<cc>` fusion (`BEQ`, `BNE`, `BGT`, `BGE`, `BMI`, `BLS`, `BLE`, `BLT`, `BPL`, `BHI`).

## 6. Design Decisions

- **Run `fp_alloc` BEFORE integer IRC**: Keeps `lir_regalloc_color.vri` untouched on non-FP functions (0 risk to self-host) and prevents FP values from ever competing for `x20..x27` GPRs.
- **Keep `d0`, `d1`, `d2`, `d3` reserved as scratch/ABI registers**: Guarantees spill reloads, float immediates, and helper bridges never clobber colored FP registers (`d8..d31`).
- **Coordinate with `vec_alloc`**: If a function contains static SIMD ALU ops (`VAdd`/`VSub`/`VMul`/`VFma`), restrict scalar FP caller-saved bank so `v16..v31` never collide.

## 7. Implementation Plan

- **Phase 1:** Add `ARM64_FMOV_DD`, `ARM64_BMI`/`BLS`/`BPL`/`BHI`, `ARM64_STP_D_PRE`/`ARM64_LDP_D_POST`, `LirOperandType.PhysRegFloat`, and `LirFunc.used_fp_callee_mask` across `codegen.vri`, `mc.vri`, `mc_encoder_arm64/inst.vri`, `mc_printer/inst_arm64_hi.vri`, `lir.vri`.
- **Phase 2:** Implement `compiler/src/ir/lir/regalloc/fp_alloc.vri` (classification, liveness/interference, graph coloring `d16..d31` + `d8..d15`, loop-invariant float constant hoisting), register in `compiler/module.list`, and wire into `lir_regalloc_color.vri`.
- **Phase 3:** Update `arm64.vri` (prologue/epilogue `d8..d15` save/restore, `fcmp`+`b.<cc>` fusion, `PhysRegFloat` in `Ret`/`SetArg`/`Select`) and `arm64/alu_mem.vri` (direct `PhysRegFloat` in `Mov`/`Add`/`Sub`/`Mul`/`Div`/`Cmp`, 1-inst `fmov d, xzr` for `0.0`).
- **Phase 4:** 3-stage bit-exact bootstrap (`virc 2026.2.81`), registered regression tests (`d8..d15` call preservation, FP pressure, NaN `fcmp` branches, Mandelbrot), and Apple M2 Mandelbrot 4000×4000 benchmark.

## 8. Compatibility

100% ABI- and IEEE-754-compatible (exact NaN branch predicates, full AAPCS64 `d8..d15` preservation).

## 9. Migration

None required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`S2 == S3`).
- Registered regression test covering: (a) 12+ live `f64` variables across function calls (`d8..d15` preservation), (b) NaN comparisons (`<`, `<=`, `>`, `>=`, `==`, `!=` in `if` branches), (c) Mandelbrot checksum correctness.
- `-O3 -S` disassembly verification of Mandelbrot inner loop (0 `fmov x↔d`, 0 stack accesses, 0 inline float constant materializations, `fcmp`+`b.gt` fused).
- Apple M2 Mandelbrot 4000×4000 benchmark confirming `>= 3×` speedup over `4580.6 ms` baseline.

## 11. Risks

- Unhandled `PhysRegFloat` operand in an exotic LIR instruction (e.g. `Intrinsic` or `SetArg`): mitigated by strict eligibility check in `fp_alloc.vri` (only promote a vreg if EVERY def and use op of that vreg is explicitly whitelisted as `PhysRegFloat`-safe!).
- Stack frame offset drift when `d8..d15` are pushed in prologue: mitigated by saving `d8..d15` AFTER `mov fp, sp` (below `fp`, just like `x20..x27` callee-saved GPRs!) so all `[fp, #off]` spill/local offsets remain completely unchanged!

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0157` commit via `git revert`.

## 13. Exit Criteria

- All acceptance criteria in `VIRC-ISS-0157` met with direct evidence.
- `./paper registry --check` and `./paper validate` clean.

## 14. Related Papers

- `VIRC-ISS-0157`
- `VIRC-ISS-0156`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Initial plan created and approved for `VIRC-ISS-0157`. |
| 2026-12-16 | Completed and verified in `virc 2026.2.81` (`VIRC-RPT-0167`). |
| 2026-12-16 | Linked VIRC-RPT-0167 |
