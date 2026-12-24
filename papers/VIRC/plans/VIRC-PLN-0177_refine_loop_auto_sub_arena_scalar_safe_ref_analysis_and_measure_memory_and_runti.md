---
id: "VIRC-PLN-0177"
type: "PLAN"
domain: "VIRC"
title: "Refine loop auto sub-arena scalar-safe ref analysis and measure memory and runtime benchmarks"
status: "COMPLETED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "arena-scan"
  - "memory"
related:
  issues:
    - "VIRC-ISS-0202"
  plans: []
  reports:
    - "VIRC-RPT-0209"
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "arena"
  - "loop-sub-arena"
  - "benchmark"
  - "vir-spc-0005"
  - "vir-spc-0017"
---

# VIRC-PLN-0177 — Refine loop auto sub-arena scalar-safe ref analysis and measure memory and runtime benchmarks

## 1. Objective

Resolve `VIRC-ISS-0202` by:
1. Refining `scan_func_has_indirect_escape_depth` in `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri` so scalar-only `ref` parameter callees no longer disable implicit loop auto sub-arenas.
2. Implementing per-function arena watermark reset (`MIR_MEM_MARK` / `MIR_MEM_RESET`) in `compiler/src/lower/ast_to_mir/func.vri` for eligible non-entry, non-async, scalar/void-returning functions (`VIR-SPC-0017` §4 lines 1122–1131).
3. Verifying zero regressions across memory contracts (`./run_tests.sh 27`) and measuring before/after memory & runtime benchmarks (`benchmarks/run.py --smoke --rss` + dedicated loop-`ref` arena benchmark).

## 2. Source Issues

- `VIRC-ISS-0202`

## 3. Scope

### In Scope

- `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri`: refine `is_arena_known_scalar_expr`, `scan_func_has_indirect_escape_depth`, and `scan_node_has_indirect_escape_depth` (`in_helper == 1`).
- `compiler/src/lower/ast_to_mir/func.vri`: emit per-function `MIR_MEM_MARK` / `MIR_MEM_RESET` for scalar/void-returning functions with local arena allocations and zero indirect escapes.
- `compiler/generated/virc.vri` synced via `python3 tools/sync_virc.py` and rebuilt `bin/virc`.
- `tests/memory_contract/loop_ref_scalar_auto_arena.vri` + `tests/memory_contract/manifest.tsv` registration (Group 27).
- Before/after benchmark comparison (`virc 2026.2.121` vs bumped `virc 2026.2.122`).

### Out of Scope

- Full compile-time raw-`ptr` sub-arena escape rejection in `sem_pass8_borrow.vri` (tracked separately by `VIRC-ISS-0203` / `VIR-SPC-0029`).
- Aggressive inter-procedural SROA across non-inlined `-O0` calls (existing `-O3` SROA already eliminates eligible scalarized entities; `-O0` is now reclaimed in O(1) by loop/function auto-arena).

## 4. Current Architecture

- `arena_scan.vri:166` unconditionally returns `1` on any `AstType.RefParam` or `AstType.OutParam`, disabling `should_enable_loop_auto_arena` for any loop calling a `ref` helper.
- `func.vri` emits zero `MIR_MEM_MARK` / `MIR_MEM_RESET` intrinsics for function bodies.
- Baseline (`virc 2026.2.121`) on `tests/memory_contract/loop_ref_scalar_auto_arena.vri` at `-O0`: `loopDelta = 960,000` bytes (960 KB leaked across 20,000 iterations), `RSS = 2.46 MB`.

## 5. Proposed Architecture

- Inspect `RefParam` callee bodies through `scan_node_has_indirect_escape_depth(..., in_helper = 1)`, rejecting any non-scalar `Assign`, `FieldAssign`, `IndexAssign`, `AddrOf`, or unknown/`extern` call while allowing scalar-only `ref` mutations.
- Emit `MIR_MEM_MARK` / `MIR_MEM_RESET` in `ast_lower_func` for non-entry, non-async, scalar/void-returning functions with local arena allocations and zero indirect escapes.

## 6. Design Decisions

### Decision 1 — Keep `OutParam` conservative and require known-scalar RHS for all writes in `ref` helpers
**Decision:** Return `1` (suppress auto-arena) for any `OutParam`, and inside `ref` helpers (`in_helper == 1`) return `1` on any `Assign`, `FieldAssign`, or `IndexAssign` whose RHS is not provably scalar (`is_arena_known_scalar_expr`).
**Rationale:** Guarantees 100% memory soundness — a `ref` helper storing a newly allocated entity/string/pointer can never dangle after loop/function arena reset.

## 7. Implementation Plan

### Phase 1 — Compiler Implementation & Self-Build
- Files: `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri`, `compiler/src/lower/ast_to_mir/func.vri`, `compiler/generated/virc.vri`.
- Expected result: Clean self-build and Stage-2 sanity verification.

### Phase 2 — Regression Suite & Benchmarks
- Files: `tests/memory_contract/loop_ref_scalar_auto_arena.vri`, `tests/memory_contract/manifest.tsv`.
- Run `./run_tests.sh 27`, `./run_tests.sh 34`, and `python3 benchmarks/run.py --smoke --rss --allow-low-power`.

### Phase 3 — Versioning & Reporting
- Bump compiler version via `python3 tools/bump_virc_version.py --bump-internal VIRC-ISS-0202 --official-baseline 2026.2`, rebuild `bin/virc`, run version checks, and write `VIRC-RPT`.

## 8. Compatibility

- 100% source and ABI compatible; strictly improves memory reclamation without breaking any existing valid escape or `ref` mutation.

## 9. Migration

No migration required.

## 10. Validation Plan

- `tests/memory_contract/loop_ref_scalar_auto_arena.vri` at `-O0` and `-O3` (verifies `loopDelta == 0` vs baseline `960,000` bytes, plus non-scalar `ref` escape safety).
- `./run_tests.sh 27` (full memory contract & perf scaling suite) and `./run_tests.sh 34` (`vir.ui`).
- Before/after `benchmarks/run.py --smoke --rss --allow-low-power` comparison.
- `python3 tools/bump_virc_version.py --check`, `python3 tools/sync_virc.py --check`, `python3 tests/test_virc_version_policy.py`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| False-safe `ref` callee causes dangling pointer on reset | Low | High | Reject any non-scalar `Assign`/`FieldAssign`/`IndexAssign` in `in_helper == 1` and verify with Phase 3 negative safety check in regression test |
| Per-function arena interacts with early `out` | Low | Medium | Push mark on `g_arena_mark_stack` so `jumps.vri` resets all active marks on every early `out`; restrict to scalar/void return types only |

## 12. Rollback Strategy

Revert `arena_scan.vri` and `func.vri`, re-run `python3 tools/sync_virc.py`, and rebuild `bin/virc`.

## 13. Exit Criteria

- [x] Self-built `virc` compiles and passes `loop_ref_scalar_auto_arena.vri` with `loopDelta == 0` at `-O0` and `-O3`.
- [x] `./run_tests.sh 27` and `./run_tests.sh 34` pass 100%.
- [x] Before/after benchmark comparison recorded in `VIRC-RPT`.
- [x] Compiler version bumped and all version/paper checks pass.

## 14. Related Papers

- `VIRC-ISS-0202`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial plan approved for `VIRC-ISS-0202` |
| 2026-12-22 | Linked VIRC-RPT-0209 |
