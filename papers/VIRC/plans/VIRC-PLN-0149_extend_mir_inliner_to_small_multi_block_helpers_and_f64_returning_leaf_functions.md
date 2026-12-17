---
id: "VIRC-PLN-0149"
type: "PLAN"
domain: "VIRC"
title: "Extend MIR inliner to small multi-block helpers and f64-returning leaf functions"
status: "COMPLETED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "opt/inlining"
related:
  issues:
    - "VIRC-ISS-0170"
  plans: []
  reports:
    - "VIRC-RPT-0179"
supersedes: null
superseded_by: null
tags:
  - "inlining"
  - "mir"
  - "ipo"
  - "performance"
---

# VIRC-PLN-0149 — Extend MIR inliner to small multi-block helpers and f64-returning leaf functions

## 1. Objective

Extend `compiler/src/ir/mir/opt/inlining.vri` so that (1) small straight-line `f64`-returning leaf helpers containing packed `MIR_INTR_CAST` (`as f64`/`as int`) intrinsics — such as `evalA` in Spectral Norm — inline automatically at `-O2`/`-O3`, and (2) small multi-block leaf helpers with branches or short loops (`<= 12` blocks, `<= 40` meaningful instructions, zero calls) — such as `eqSlice` in Word Count, `min`/`max`, and early-return helpers — inline via sound CFG block cloning with block-ID and PHI remapping.

## 2. Source Issues

- `VIRC-ISS-0170`

## 3. Scope

### In scope
- `compiler/src/ir/mir/opt/inlining.vri`
- `compiler/src/ir/mir/mir_opt_pipeline.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.92`)
- `tests/strict_v2/mir_inline_multiblock_and_f64_leaf_e2e.vri` and `run_tests.sh` Group 6

### Out of scope
- Recursive function inlining (explicitly excluded).
- Cross-call inlining of non-leaf functions containing `MirOp.Call`.

## 4. Current Architecture

`mir_inline_intrinsic_safe` tests `ik == MIR_INTR_CAST` against raw packed intrinsic IDs (`0x4002010E`), rejecting every function containing an `as` cast (`evalA`). Meanwhile `mir_callee_block_instructions_safe` rejects every callee containing `JumpIf` or `JumpIfNot`, restricting inlining strictly to branchless 1–2 block callees and blocking `eqSlice`, `min`/`max`, and small loops.

## 5. Proposed Architecture

1. Mask packed intrinsic kind (`let base_ik = ik and 255`) in `mir_inline_intrinsic_safe` for `MIR_INTR_CAST`, `MIR_INTR_BIT_EXTRACT`, and `MIR_INTR_BIT_INSERT`.
2. Add `mir_callee_multi_block_eligible` (BFS reachability from `entry_idx`, `<= 12` total blocks, `<= 40` real instructions, zero `Call`/`JumpTable`, all intrinsics safe, entry block has no PHIs, `>= 1` reachable `Return`).
3. Add `mir_opt_inline_multi_block_at` that splits caller block `b_idx` into prefix + continuation block `cont_b`, retargets caller PHIs `b_idx -> cont_idx`, clones reachable callee blocks with remapped VRegs/branch targets/PHIs, wires single or multi-return values into `call_dst` (via `Move` or `MirPhi` on `cont_b`), and refreshes `mir_func_next_block_id`.
4. Refresh CFG right after `mir_opt_inlining` in `mir_opt_pipeline.vri` so downstream constant/copy propagation, branch folding, and `mir_opt_merge_linear_blocks` simplify cloned CFGs cleanly.

## 6. Design Decisions

- Use BFS reachability on `callee_blocks` so dead default-return blocks (e.g. `block 2` in `eqSlice`) never add spurious incoming edges to the continuation block's return PHI.
- Cap multi-block inlining on caller size (`vec_len_rt(blocks) < 256`, total inlines `< 64`) to guarantee zero self-host compile-time regression.

## 7. Implementation Plan

1. Fix `mir_inline_intrinsic_safe` packed-kind check and add multi-block eligibility/cloning in `inlining.vri`.
2. Add post-inlining `mir_refresh_cfg` in `mir_opt_pipeline.vri` and bump `config.vri` to `2026.2.92`.
3. Build Stage 1 and verify `0` `bl _evalA` in `spectral.vri` and `0` `bl _eqSlice` in `wordcount.vri`.
4. Add registered Group 6 E2E test (`mir_inline_multiblock_and_f64_leaf_e2e.vri`) covering `f64` leaf, multi-return `if`, loop helper (`eqSlice`-style), and recursion guard.
5. Run 3-stage bit-exact self-host bootstrap, `./run_tests.sh 6`, and Spectral Norm + Word Count benchmarks.

## 8. Compatibility

Pure MIR optimization; preserves Vir language semantics, recursion safety, and ABI compatibility.

## 9. Migration

None required; existing Vir programs benefit automatically at `-O2`/`-O3`.

## 10. Validation Plan

- Registered E2E test across `-O0`, `-O2`, `-O3`.
- Assembly check verifying `0` `bl _evalA` in `spectral.vri` and `0` `bl _eqSlice` in `wordcount.vri`.
- 3-stage bit-exact self-host bootstrap + `./run_tests.sh 6` + Spectral Norm (`N = 2000`) and Word Count (`32 MB`) benchmarks.

## 11. Risks

- **Stale caller PHIs after block splitting**: Mitigated by retargeting every caller PHI incoming edge `b_idx -> cont_idx` and preserving implicit fallthrough edges on `cont_b`.
- **Self-host code bloat / compile-time regression**: Mitigated by conservative callee (`<= 12` blocks, `<= 40` real instructions) and caller (`< 256` blocks) budgets.

## 12. Rollback Strategy

Revert `inlining.vri`, `mir_opt_pipeline.vri`, `config.vri`, and the new test entry.

## 13. Exit Criteria

- `0` `bl _evalA` in `spectral.vri` (`1274224152`) and `0` `bl _eqSlice` in `wordcount.vri` (`6101505 | 42705 | 4032`).
- Verified speedup on both Spectral Norm (`N = 2000`) and Word Count (`32 MB`).
- 3-stage bit-exact self-host bootstrap and `./run_tests.sh 6` 100% PASS.

## 14. Related Papers

- `VIRC-ISS-0170`
- `VIRC-ISS-0168`
- `VIRC-ISS-0169`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Created and approved `VIRC-PLN-0149` for `VIRC-ISS-0170`. |
| 2026-12-17 | Linked VIRC-RPT-0179 |
