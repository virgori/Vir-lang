---
id: "VIRC-PLN-0181"
type: "PLAN"
domain: "VIRC"
title: "Preserve MIR_INTR_THROW terminators across MIR CFG merging and inlining (VIRC-ISS-0204)"
status: "COMPLETED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "compiler/mir-opt"
  - "compiler/mir-cfg"
related:
  issues:
    - "VIRC-ISS-0204"
  plans: []
  reports:
    - "VIRC-RPT-0213"
supersedes: null
superseded_by: null
tags:
  - "mir-opt"
  - "arena"
  - "cfg-merge"
  - "e6001"
  - "throw"
---

# VIRC-PLN-0181 — Preserve MIR_INTR_THROW terminators across MIR CFG merging and inlining (VIRC-ISS-0204)

## 1. Objective

Fix the `-O2`/`-O3` post-optimizer `E6001` (*arena active state disagrees at CFG merge*) failure on `MEM-DEEP-004` (`tests/memory_contract/arena_cross_function_nested_escape.vri`) by ensuring all MIR CFG passes treat `MIR_INTR_THROW` as a control-flow terminator consistently with `mir_instr_is_tail_terminator`.

## 2. Source Issues

- `VIRC-ISS-0204`

## 3. Scope

- `compiler/src/ir/mir/opt/cfg.vri` (`mir_opt_cfg_simplification`, `mir_opt_merge_linear_blocks`, `mir_opt_thread_short_circuit_branches`).
- `compiler/src/ir/mir/opt/inlining.vri` (`tail_has_term`, `c_has_term`).
- `compiler/src/ir/mir/mir_cfg.vri` (`mir_rebuild_successors` empty absorbed dead tail block handling).

## 4. Current Architecture

`mir.vri` defines `mir_instr_is_tail_terminator(ins)` recognizing `Jump`, `Return`, `JumpTable`, and `MIR_INTR_THROW`, used by `mir_rebuild_successors`. However, `mir_opt_merge_linear_blocks` in `cfg.vri` used `mir_terminates_control(op)` (which checks only `Jump`/`Return`/`JumpTable`), so absorbing an unwind block ending in `MIR_INTR_THROW` (`block 4 -> block 2`) erroneously appended a fallthrough `Jump -> block 3` after `MIR_INTR_THROW`. That bogus edge merged the post-reset error path (`curr_st=0`) into the pre-reset normal path (`curr_st=1`) at `block 3`.

## 5. Proposed Architecture

Replace op-only terminator checks in `cfg.vri` and `inlining.vri` with `mir_instr_is_tail_terminator(ins as i64)`, ignore empty absorbed blocks in `in_deg` fallthrough counting, and allow empty dead tail blocks in `mir_rebuild_successors` without aborting CFG refresh.

## 6. Design Decisions

- Keep `compiler/src/ir/mir/opt/verifier.vri` completely unchanged (strict invariant preserved).
- Audit and unify all `has_term` checks across `cfg.vri` and `inlining.vri` so `MIR_INTR_THROW` cannot synthesize bogus fallthrough edges anywhere in the `-O2`/`-O3` pipeline.

## 7. Implementation Plan

1. Update `cfg.vri` (`mir_opt_cfg_simplification`, `mir_opt_merge_linear_blocks`, `mir_opt_thread_short_circuit_branches`).
2. Update `inlining.vri` (`tail_has_term`, `c_has_term`).
3. Update `mir_cfg.vri` (`mir_rebuild_successors` empty dead tail block).
4. Bump `virc` to `2026.2.125`, sync `virc.vri`, complete 3-stage bit-exact self-host bootstrap.
5. Verify `MEM-DEEP-004` and all 162 memory contract tests across `-O0`, `-O1`, `-O2`, and `-O3`.

## 8. Compatibility

Pure compiler bugfix; no language or ABI breaking changes.

## 9. Migration

None required.

## 10. Validation Plan

- 3-stage bit-exact self-hosting bootstrap (`virc 2026.2.125`).
- `MEM-DEEP-004` prints `1597` at `-O0`, `-O1`, `-O2`, `-O3`.
- Full 162-test `tests/memory_contract/manifest.tsv` passes 100% across `-O0`, `-O1`, `-O2`, and `-O3`.

## 11. Risks

- Dropping `JumpTable` edge counting when refactoring `in_deg` — explicitly preserved `eif op == MirOp.JumpTable` before `eif mir_instr_is_tail_terminator`.

## 12. Rollback Strategy

Revert edits in `cfg.vri`, `inlining.vri`, and `mir_cfg.vri`, re-sync `virc.vri`, and rebuild.

## 13. Exit Criteria

- [x] `MEM-DEEP-004` prints `1597` across `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Full 162/162 memory contract suite passes at `-O0`, `-O1`, `-O2`, and `-O3`.
- [x] 3-stage bit-exact bootstrap (`virc 2026.2.125`) clean.

## 14. Related Papers

### Issues

- `VIRC-ISS-0204`

### Plans

- None

### Reports

- `VIRC-RPT-0213`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Plan created and completed for VIRC-ISS-0204 on virc 2026.2.125 |
