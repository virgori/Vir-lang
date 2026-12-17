---
id: "VIRC-PLN-0147"
type: "PLAN"
domain: "VIRC"
title: "ARM64 32-bit rotate and uxtw mask lowering, post-inlining CFG block merging, and loop-depth-weighted IRC spill costs"
status: "COMPLETED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "ir/lir"
  - "ir/mc"
  - "backend/codegen"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0168"
  plans: []
  reports:
    - "VIRC-RPT-0177"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "bitwise"
  - "rotate"
  - "cfg"
  - "regalloc"
---

# VIRC-PLN-0147 — ARM64 32-bit rotate and uxtw mask lowering, post-inlining CFG block merging, and loop-depth-weighted IRC spill costs

## 1. Objective

Eliminate the `2.60×` SHA-256 performance gap on ARM64 via three general-purpose compiler improvements: (1) `ARM64_UXTW` for `bit_and 0xFFFFFFFF` and `ARM64_ROR_W_IMM` / `ARM64_ROR_X_IMM` rotate folding, (2) MIR post-inlining linear CFG block merging and unreachable-block compaction, and (3) accurate block-index-mapped loop-depth-weighted IRC spill costs.

## 2. Source Issues

- `VIRC-ISS-0168`

## 3. Scope

- `compiler/src/ir/mc/mc.vri`, `mc_verify.vri`, `mc_printer/inst_arm64.vri`, `mc_printer/inst_arm64_hi.vri`
- `compiler/src/backend/codegen.vri`, `mc_encoder_arm64/inst.vri`
- `compiler/src/lower/lir_to_mc/arm64/alu_mem.vri`, `peephole.vri`
- `compiler/src/ir/mir/opt/cfg.vri`, `compiler/src/ir/mir/mir_opt_pipeline.vri`
- `compiler/src/ir/lir/lir_regalloc_color.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.90`)
- `tests/strict_v2/arm64_ror_uxtw_and_cfg_merge_e2e.vri`

## 4. Current Architecture

- `LirOp.And` with `0xFFFFFFFF` materializes `movz #65535; movk #65535, lsl #16; and`.
- No `ARM64_ROR_W_IMM` / `ARM64_ROR_X_IMM` MC opcodes or rotate peephole exist.
- `mir_opt_cfg_simplification` only nops instructions after terminators; it never merges linear `A -> B` single-pred chains or removes unreachable blocks left by inlining.
- `lir_regalloc_color.vri` compares branch target **block IDs** directly against **block vector indices** (`tgt_b <= bdi`), corrupting loop-depth estimation after CFG/inlining transforms, and underweights bitwise/shift ops (`mult = 1` vs `32/64` for `Add`/`Sub`).

## 5. Proposed Architecture

1. **ARM64 `UXTW` and `ROR` (`mc.vri`, `codegen.vri`, `inst.vri`, `alu_mem.vri`, `peephole.vri`)**:
   - Lower `LirOp.And(s1, Imm(0xFFFFFFFF))` directly to `MCOpcode.ARM64_UXTW`.
   - Add `ARM64_ROR_W_IMM` (`0x13800000`) and `ARM64_ROR_X_IMM` (`0x93C00000`).
   - Add `arm64_peep_fold_rotates` in `peephole.vri` folding 32-bit `lsr(x, n) | uxtw(lsl(x, 32-n))` into `ror w_d, w_x, #n` and 64-bit `lsr(x, n) | lsl(x, 64-n)` into `ror x_d, x_x, #n`, then reverse-pruning dead `uxtw`/`lsl`/`lsr`.
2. **MIR linear CFG block merging (`cfg.vri`, `mir_opt_pipeline.vri`)**:
   - Add `mir_opt_merge_linear_blocks(blocks)`: BFS reachability from block 0, iterative merging of `A -> B` when `A` ends with unconditional `Jump(B_id)` (no other branch in `A`), `B` has `in_deg == 1`, `B != 0`, and `B` has no PHIs, updating PHI `incoming_blocks` indices from `b_idx` to `a_idx`, then compacting unreachable/absorbed blocks and remapping all PHI `incoming_blocks` indices, followed by `mir_refresh_cfg`.
3. **Loop-depth-weighted IRC spill costs (`lir_regalloc_color.vri`)**:
   - Map branch target block IDs to block vector indices before marking `block_depths[tgt_idx..bdi]`.
   - Scale by `16^depth` (`1, 16, 256, 4096`) and weight bitwise/shift/ALU operands symmetrically (including `s2`).

## 6. Design Decisions

- Keep `mir_opt_merge_linear_blocks` conservative on blocks with PHIs (`n_phis == 0`) and never delete block `0`, preserving strict MIR/SSA verifier invariants.
- Validate `ARM64_ROR_W_IMM` and `ARM64_ROR_X_IMM` encodings directly against Apple `clang` / `objdump`.

## 7. Implementation Plan

1. Add `ARM64_ROR_W_IMM` / `ARM64_ROR_X_IMM` and `LirOp.And(0xFFFFFFFF) -> ARM64_UXTW`.
2. Add `arm64_peep_fold_rotates` in `arm64/peephole.vri`.
3. Add `mir_opt_merge_linear_blocks` in `cfg.vri` and wire it into `mir_opt_pipeline.vri`.
4. Fix block-index loop-depth calculation and operand weights in `lir_regalloc_color.vri`.
5. Add E2E test, bump `virc` to `2026.2.90`, run 3-stage bit-exact bootstrap, benchmark SHA-256 (`1M` blocks), and run regression tests.

## 8. Compatibility

- 100% backwards-compatible; upper 32 bits are zeroed by both `ARM64_UXTW` and `ARM64_ROR_W_IMM`.

## 9. Migration

- Automatic at `-O2`/`-O3`.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`virc 2026.2.90`).
- SHA-256 (`1,000,000` blocks) output (`394436047 1652673552 573606844`), disassembly (`ror w`, `uxtw`, reduced spills & merged blocks), and benchmark (`>= 1.8×` speedup over `651.32 ms`).
- `tests/strict_v2/arm64_ror_uxtw_and_cfg_merge_e2e.vri` at `-O0/-O2/-O3` and `./run_tests.sh 6`.

## 11. Risks

- PHI incoming block index corruption if block compaction doesn't remap every PHI; mitigated by explicit `old_to_new` remapping + `mir_refresh_cfg` + `mirVerifyCfgSsa`.

## 12. Rollback Strategy

- Revert the single commit for `VIRC-ISS-0168`.

## 13. Exit Criteria

- All acceptance criteria in `VIRC-ISS-0168` verified and passed.

## 14. Related Papers

- `VIRC-ISS-0168`

## 15. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Approved implementation plan for `VIRC-ISS-0168` |
| 2026-12-17 | Linked VIRC-RPT-0177 |
