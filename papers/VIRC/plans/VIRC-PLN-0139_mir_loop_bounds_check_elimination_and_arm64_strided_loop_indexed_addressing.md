---
id: "VIRC-PLN-0139"
type: "PLAN"
domain: "VIRC"
title: "MIR loop bounds-check elimination and ARM64 strided-loop indexed addressing"
status: "COMPLETED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "lower/ast_to_mir"
  - "lower/lir_to_mc"
  - "backend"
related:
  issues:
    - "VIRC-ISS-0158"
  plans: []
  reports:
    - "VIRC-RPT-0168"
supersedes: null
superseded_by: null
tags:
  - "bce"
  - "bounds-check"
  - "loops"
  - "codegen"
  - "performance"
  - "arm64"
---

# VIRC-PLN-0139 — MIR loop bounds-check elimination and ARM64 strided-loop indexed addressing

## 1. Objective

Eliminate provably-redundant loop array/slice bounds checks via a dedicated MIR induction-variable range analysis pass (`loop_bce.vri`), and eliminate redundant ABI register copies and separate base+index `add` instructions in ARM64 strided byte/word memory loops (`read_byte`, `write_byte`, `write_word`) by lowering them to typed MIR memory ops and folding `add + ldrb/strb` into ARM64 register-indexed `ldrb`/`strb [xBase, xIdx]`.

## 2. Source Issues

- `VIRC-ISS-0158`

## 3. Scope

### In Scope
- Add `lowerArm64ReadByte`, `lowerArm64WriteByte`, and `lowerArm64WriteWord` in `compiler/src/lower/ast_to_mir/calls.vri` (mirroring `lowerArm64ReadWord`), exposing base, index, and value directly to MIR LICM and register allocation.
- Add `ARM64_LDRB_REG` and `ARM64_STRB_REG` MC opcodes (using existing `arm64_ldrb_reg`/`arm64_strb_reg` in `backend/codegen.vri`) and peephole folding (`tryArm64IndexedByteLoad`/`tryArm64IndexedByteStore`) in `compiler/src/lower/lir_to_mc/arm64/alu_mem.vri`.
- Add `compiler/src/ir/mir/opt/loop_bce.vri` (registered in `compiler/module.list` and wired into `mir_opt_pipeline.vri` at `-O2`/`-O3`) to prove `0 <= iv < bound` / `0 <= iv <= bound` for canonical positive-stride loops and fold provably-redundant bounds checks (`iv < 0`, `iv >= 0`, `iv >= bound`, `iv < bound`, `iv > bound`) to constants.
- Register positive BCE/indexed-addressing and negative out-of-bounds trap preservation tests in `./run_tests.sh`.

### Non-Goals
- Removing or weakening out-of-bounds panic semantics whenever bounds cannot be statically proven safe.
- Changing `x86_64`, `riscv64`, or `wasm32` memory builtins.

## 4. Current Architecture

- `read_byte` (`bid == 5/10`), `write_byte` (`bid == 6`), and `write_word` (`bid == 8/47`) emit `SetArg(0..2)` + `MIR_INTR_BUILTIN`, forcing fixed `x0`/`x1`/`x2` shuffles and `add x9, x0, x1; strb w2, [x9]` on every loop iteration.
- `guard_facts.vri` propagates single-edge conditional facts but does not analyze loop-header induction-variable phis (`iv = phi(pre: init >= 0, latch: iv + step)` with `step > 0`).

## 5. Proposed Architecture

1. **Direct ARM64 Byte/Word Memory Lowering**: Lower `read_byte`/`write_byte`/`write_word` to `MirOp.Add(base, offset)` + `emit_load_typed`/`emit_store_typed`, enabling MIR LICM to hoist loop-invariant values (e.g., `1`) and eliminating all `mov x0/x1/x2` ABI shuffles.
2. **ARM64 Indexed Byte Load/Store Folding**: Fold `ARM64_ADD_RRR(addr, base, idx)` + `ARM64_LDRB_UOFF/STRB_UOFF(val, [addr, #0])` into `ARM64_LDRB_REG`/`ARM64_STRB_REG(val, base, idx)` when `addr` is dead after the memory op.
3. **MIR Loop BCE (`loop_bce.vri`)**: Detect single-entry natural loops with a header phi `iv = phi(pre: init, latch: iv + step)` where `init >= 0` (non-negative constant) and `step > 0` (positive constant or positive loop-invariant), guarded by `iv < bound` or `iv <= bound` at the loop header. Fold proven in-loop bounds comparisons to `0`/`1` so `constfold` + `cfg` eliminate dead bounds checks while leaving all unproven checks intact.

## 6. Design Decisions

- Only fold `ARM64_ADD_RRR` + `ARM64_STRB_UOFF` when `addr` is provably dead in the current block (redefined or not read before block end and not live-out — specifically, when `addr` is a fresh vreg whose only use is the `Store`!).
- Keep `loop_bce.vri` strictly sound: require `init >= 0`, `step > 0`, and `iv` not mutated elsewhere in the loop; never eliminate a check against an unrelated bound.

## 7. Implementation Plan

- **Phase 1:** Add `ARM64_LDRB_REG` / `ARM64_STRB_REG` in `mc.vri`, `mc_verify.vri`, `mc_encoder_arm64/inst.vri`, `mc_printer/inst_arm64_hi.vri`.
- **Phase 2:** Add `lowerArm64ReadByte`/`lowerArm64WriteByte`/`lowerArm64WriteWord` in `ast_to_mir/calls.vri` and indexed byte load/store folding in `arm64/alu_mem.vri`.
- **Phase 3:** Implement `compiler/src/ir/mir/opt/loop_bce.vri`, register in `compiler/module.list`, and wire into `mir_opt_pipeline.vri` at `-O2`/`-O3`.
- **Phase 4:** 3-stage bit-exact bootstrap (`virc 2026.2.82`), registered positive + negative OOB regression tests, and Sieve 50M + bounds-checked array benchmark.

## 8. Compatibility

100% source- and ABI-compatible; all unproven out-of-bounds traps remain unchanged.

## 9. Migration

None required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`S2 == S3`).
- Sieve 50M `-O3 -S` disassembly confirming 0 `mov x0`/`mov x1`/`movz x2` inside inner loop and `strb w, [xBase, xIdx]` indexed store.
- Sieve 50M runtime comparison (OLD vs NEW) + bounds-checked array loop benchmark.
- Registered regression test verifying positive BCE + negative out-of-bounds trap preservation.

## 11. Risks

- Signed overflow in `iv + step` if `bound` is near `INT64_MAX`: mitigated by requiring `step == 1` (cannot skip past `bound` when `iv < bound`!) or `step <= 65536` when `iv < bound` and `iv >= 0` check is only folded for `step == 1` or when `bound` is a non-overflowing loop bound. Specifically, for `iv = phi(0, iv + 1)` with `iv < bound`, `iv` can NEVER wrap negative! For general `step > 0` (`iv <= limit`), `init >= 0` + `iv` checked against `limit` only folds `iv < 0` when `step == 1` or `bound` is non-negative constant `<= INT64_MAX - step`.

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0158` commit via `git revert`.

## 13. Exit Criteria

- All acceptance criteria in `VIRC-ISS-0158` met with direct evidence.
- `./paper registry --check` and `./paper validate` clean.

## 14. Related Papers

- `VIRC-ISS-0158`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Initial plan created and approved for `VIRC-ISS-0158`. |
| 2026-12-16 | Completed and verified in `virc 2026.2.82` (`VIRC-RPT-0168`). |
| 2026-12-16 | Linked VIRC-RPT-0168 |
