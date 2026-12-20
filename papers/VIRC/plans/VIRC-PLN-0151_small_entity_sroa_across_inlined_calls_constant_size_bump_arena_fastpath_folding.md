---
id: "VIRC-PLN-0151"
type: "PLAN"
domain: "VIRC"
title: "Small entity SROA across inlined calls, constant-size bump-arena fastpath folding, and ARM64 base-immediate field addressing"
status: "COMPLETED"
created: "2026-12-18"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "opt/sroa"
  - "opt/inlining"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0172"
  plans: []
  reports:
    - "VIRC-RPT-0181"
supersedes: null
superseded_by: null
tags:
  - "sroa"
  - "entity"
  - "arena"
  - "arm64"
  - "codegen"
  - "performance"
---

# VIRC-PLN-0151 — Small entity SROA across inlined calls, constant-size bump-arena fastpath folding, and ARM64 base-immediate field addressing

## 1. Objective

Eliminate the three codegen bottlenecks identified in `VIRC-ISS-0172` that make small `entity`-based Vir abstractions (`Vec3` Raytracer at `5.92×` vs C++) and struct-array loops (Bytecode VM at `1.79×`) significantly slower than C++/Rust/Go:
1. Fold positive compile-time constant allocation sizes in the ARM64 bump-arena fastpath so zero runtime `cmp #0` / `b.eq` / `b.lt` / `add #31` / `lsr #4` / `lsl #4` / `cmp #0` / `b.le` guards are emitted.
2. Fold ARM64 `add x_tmp, x_base, #imm` + `ldr/str r, [x_tmp, #off]` into single-instruction `[x_base, #imm+off]` addressing for GPR (`x*`) and FP (`d*`) registers, and handle adjacent in-place `add rd, rd, r_lsl; ldr/str` folding in Pattern 5c.
3. Extend MIR inlining to small entity-constructing leaf helpers (`MIR_INTR_BUILTIN` alloc/mem builtins with `region == 0`, reachable-block-bounded multi-block callees) and implement sound non-escaping entity SROA in `sroa.vri` to scalarize small entities into SSA VRegs and remove dead heap/arena allocations.

## 2. Source Issues

- `VIRC-ISS-0172` — Small entity SROA across inlined calls, constant-size bump-arena fastpath folding, and ARM64 base-immediate field addressing.

## 3. Scope

### In Scope
- `compiler/src/lower/lir_to_mc/arm64/intrinsics_builtin.vri`: constant-size bump-arena fastpath folding for `bid == 3 || bid == 49 || bid == 50`.
- `compiler/src/lower/lir_to_mc/arm64/peephole.vri`: Pattern 5f (`arm64_peep_fold_base_imm_addr`) for GPR/FP `[base, #imm]` offset folding + Pattern 5c in-place `add rd, rd, r_lsl; ldr/str` adjacent fold, respecting `jt_mask` jump-table protection.
- `compiler/src/ir/mir/opt/inlining.vri`: allow safe `MIR_INTR_BUILTIN` (`3, 5, 6, 7, 8, 10, 37, 38, 46, 47, 50`, requiring `region == 0` for alloc builtins) and bound multi-block inlining by reachable blocks (`<= 12`, total array `<= 64`) and `real_instrs <= 64`.
- `compiler/src/ir/mir/opt/sroa.vri`: sound single-def non-escaping small-entity SROA supporting `alloc(const_sz <= 128)`, `write_word`/`read_word` (`bid == 8`/`7`), and 64-bit `Store`/`Load` through `v_alloc` and `Add(v_alloc, Imm(off))`.
- `compiler/src/main/driver/config.vri`: version bump to `2026.2.94`.
- `tests/strict_v2/arm64_entity_sroa_bump_fold_imm_addr_e2e.vri` + `run_tests.sh` Group 6 registration.

### Out of Scope
- Escaping entities returned from non-inlined functions or stored into heap containers.
- `x86_64` / `riscv64` base-immediate folding.

## 4. Current Architecture

1. `emit_arm64_builtin_intrinsic_mc` emits the full variable-size bump-arena guard sequence (`cmp #0`, `b.eq`, `b.lt`, `add #31`, `lsr #4`, `lsl #4`, `cmp #0`, `b.le`) for every allocation even when the immediately preceding instruction is `ARM64_MOVZ(x0, #const_sz)`.
2. `arm64_mc_peephole` folds `lsl #3 + add + ldr/str` (Pattern 5c, excluding `b == rd`) but has no pass folding `add x_tmp, x_base, #imm` into `[x_base, #imm]` on subsequent `ldr/str` (GPR or FP).
3. `mir_inline_intrinsic_safe` rejects all `MIR_INTR_BUILTIN` instructions, preventing `vecSub`/`vecAdd`/`vecScale` from inlining; `mir_callee_multi_block_eligible` counts dead/empty blocks against `n_cb <= 12`, rejecting `hitSphere` (`16` array slots, `5` reachable); `mir_opt_sroa` only checks `MIR_INTR_FIELD` after `SetArg` and does not scalarize `alloc` + `write_word` + `Load` entities.

## 5. Proposed Architecture

1. **Constant-Size Bump-Arena Fastpath Folding**: In `intrinsics_builtin.vri`, peek the immediately preceding emitted `MCInst` in `insts_slot`. If it is `ARM64_MOVZ(x0, raw_sz)` (for `bid == 3 || 49`) or `ARM64_MOVZ(x1, raw_sz)` (for `bid == 50`) with `0 < raw_sz <= 65504`, compute `total = ((raw_sz + 31) shr 4) shl 4` at compile time, hoist `movz x0, #raw_sz` into `cold_alloc:` (removing it from the fastpath for `bid == 3 || 49`), drop `zero_alloc` and all 8 guard/rounding instructions, and use `ARM64_ADD_IMM` when `total <= 4095`.
2. **ARM64 Base-Immediate Addressing Fold (Pattern 5f) & Pattern 5c In-Place Fold**: Add `arm64_peep_fold_base_imm_addr` in `peephole.vri` tracking `imm_base[r]` / `imm_off[r]` per basic block, folding valid scaled unsigned offsets into `LDR/STR` (`x`, `d`, `w`, `h`, `b`), handling adjacent `add r, r, #imm; ldr/str` when `r` is overwritten or dead, and pruning dead `ARM64_ADD_IMM`. Also allow adjacent `add rd, rd, r_lsl; ldr/str` in Pattern 5c when `rd` is overwritten or dead.
3. **Inlining & Entity SROA**:
   - Extend `mir_inline_intrinsic_safe` to accept pure/alloc/mem `MIR_INTR_BUILTIN` (`region == 0` for `bid == 3, 50`).
   - Bound `mir_callee_multi_block_eligible` by reachable block count (`<= 12`, `n_cb <= 64`) and `real_instrs <= 64`.
   - Implement `mir_opt_sroa_entities` in `sroa.vri` inside an `arena:` block: identify `v_alloc = alloc(const_sz)` (`8 <= sz <= 128`, 8-byte aligned), verify zero escaping uses across all blocks and PHIs, verify all stores to `v_alloc` happen in straight-line order in `v_alloc`'s defining block before any branch, verify every read slot is initialized before read and every stored value is SSA-single-def, replace every `Load`/`read_word` with typed `Move(dst, field_val)`, and replace `alloc`, `SetArg`, `write_word`, and `Store` with `Nop`.

## 6. Design Decisions

- **Peeking `insts_slot` for constant alloc size**: Guarantees exact CFG safety (any intervening `LABEL_DEF` or branch prevents matching) and avoids threading extra metadata through LIR.
- **Straight-line initialization requirement for SROA**: Requiring all stores to `v_alloc` to occur in `B_def` with no intervening branch between `ins_alloc` and the last store guarantees every load in `B_def` and every load in any other block sees a unique, dominating SSA value without needing inter-block alias analysis.
- **Conservative escape checks**: Any PHI use, `Call`, non-`7/8` `SetArg`, `Return`, `Store` as value, `MIR_INTR_ADDR_OF`, `MIR_MEM_DROP`, non-8-byte load/store, or dynamic offset immediately disqualifies `v_alloc`.

## 7. Implementation Plan

1. Implement constant-size bump-arena fastpath folding in `compiler/src/lower/lir_to_mc/arm64/intrinsics_builtin.vri`.
2. Implement Pattern 5f (`arm64_peep_fold_base_imm_addr`) and Pattern 5c adjacent in-place fold in `compiler/src/lower/lir_to_mc/arm64/peephole.vri`.
3. Update `compiler/src/ir/mir/opt/inlining.vri` and implement entity SROA in `compiler/src/ir/mir/opt/sroa.vri` (plus `mir_opt_copy_propagation` before SROA in `mir_opt_ipo_inline_cascade`).
4. Bump `compiler/src/main/driver/config.vri` to `2026.2.94`, add `tests/strict_v2/arm64_entity_sroa_bump_fold_imm_addr_e2e.vri` to Group 6.
5. Run 3-stage bit-exact self-host bootstrap, `./run_tests.sh 6`, verify `vm.vri` (`-O0..-O3`), and benchmark `raytrace.vri` + `vm.vri`.

## 8. Compatibility

Fully backward-compatible with Vir language semantics, ABI, and MIR memory contract (`mir_verify_memory_contract`). Escaping entities preserve exact heap/arena semantics.

## 9. Migration

No user-facing migration required; optimizations apply transparently under `-O2` / `-O3`.

## 10. Validation Plan

1. 3-stage bit-exact self-host bootstrap (`cmp -s ./bin/virc_s2 ./bin/virc_s3`).
2. `./run_tests.sh 6` (all Group 6 tests + new `arm64_entity_sroa_bump_fold_imm_addr_e2e.vri` covering constant-size alloc folding, `[base, #imm]` addressing, inlined entity SROA, and escaping-entity negative test).
3. `benchmarks/suite/vm/vm.vri` verified bit-exact `1679159690` across `-O0, -O1, -O2, -O3` (JumpTable guard invariant).
4. Disassembly verification on `raytrace.vri` (`-O3 -S`): zero `cmp #0` / `lsr #4` / `lsl #4` in `_vecSub`, `[x*, #8]`/`[x*, #16]` in `_vecDot`, zero `bl _vec*` / `bl _hitSphere` in `_main`, dramatic reduction in `bl _rt_alloc` and `fmov`.
5. Interleaved benchmark on Apple M2: Raytracer `1024×1024` (`652620 | 99516626`) achieves `>= 3×` speedup over `76.87 ms`, and Bytecode VM (`1679159690`) improves over `197.41 ms`.

## 11. Risks

- **SROA soundness on compiler self-host**: Any missed escape path (e.g., `Move` alias, `write_word` with non-contiguous `SetArg`, or store after branch) could corrupt self-host compilation. Mitigated by strict conservative escape checks, verifying exact contiguous `SetArg` slots, and mandatory 3-stage bit-exact bootstrap.
- **FP/GPR register pressure after aggressive inlining**: Inlining 4× `hitSphere` into `main` increases live FP values; mitigated by SROA eliminating intermediate `Vec3` pointers and `d8..d15` callee-saved FP registers.
- **Peephole jump-table or self-modifying register bugs**: Mitigated by checking `jt_mask` and validating `r_val != rd` for GPR stores on adjacent in-place folding.

## 12. Rollback Strategy

Revert the single commit for `VIRC-ISS-0172` and re-bootstrap `virc 2026.2.93`.

## 13. Exit Criteria

- All 4 acceptance criteria in `VIRC-ISS-0172` are verified and checked.
- 3-stage bit-exact self-host bootstrap succeeds.
- `./run_tests.sh 6` passes 100%, `vm.vri` passes across `-O0..-O3`, and Raytracer achieves `>= 3×` speedup over `76.87 ms`.
- `VIRC-RPT-0181` accepted, `VIRC-ISS-0172` closed, VPS validation passes, and 1 dedicated local commit created.

## 14. Related Papers

- `VIRC-ISS-0172` — Small entity SROA across inlined calls, constant-size bump-arena fastpath folding, and ARM64 base-immediate field addressing.
- `VIRC-RPT-0181` — Verification report for `VIRC-ISS-0172` (`ACCEPTED`, `READY_FOR_CLOSE`).
- `VIRC-ISS-0169` — Remaining scalar `f64` GPR round-trip elimination.
- `VIRC-ISS-0170` — Multi-block and `f64`-returning leaf function inlining.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-18 | Initial plan approved for `VIRC-ISS-0172`. |
| 2026-12-21 | Marked `COMPLETED` after `VIRC-RPT-0181` verified `3.39×` Raytracer speedup, `49/49` Group 6 PASS, and bit-exact 3-stage bootstrap on `virc 2026.2.94`. |
