---
id: "VIRC-PLN-0110"
type: "PLAN"
domain: "VIRC"
title: "Fix Logical & Short-Circuit, Pass 4 Global Shadowing, and Global Ref Writeback (2026.2.48)"
status: "COMPLETED"
created: "2026-12-02"
updated: "2026-12-02"
owners:
  - "compiler"
components:
  - "parser"
  - "semantic"
  - "ast-to-mir"
  - "lowering"
related:
  issues:
    - "VIRC-ISS-0125"
    - "VIRC-ISS-0126"
    - "VIRC-ISS-0127"
  plans: []
  reports:
    - "VIRC-RPT-0130"
supersedes: null
superseded_by: null
tags:
  - "short-circuit"
  - "scope"
  - "globals"
  - "ref"
  - "self-host"
---

# VIRC-PLN-0110 — Fix Logical & Short-Circuit, Pass 4 Global Shadowing, and Global Ref Writeback (2026.2.48)

## 1. Objective

Resolve three S1 compiler correctness bugs in `virc 2026.2.48`:
1. `VIRC-ISS-0125`: Enable short-circuiting for logical `&` while keeping bitwise `and`/`or` eager and preserving legacy integer-mask compatibility.
2. `VIRC-ISS-0126`: Prevent Pass 4 type annotation from climbing out of function/local scopes into global scope and overwriting global namespace bindings.
3. `VIRC-ISS-0127`: Load global slots before `ref` calls and write back via `MIR_INTR_GLOBAL_STORE` after `ref`/`out` calls to eliminate runtime `SIGBUS`.

## 2. Source Issues

- `VIRC-ISS-0125`
- `VIRC-ISS-0126`
- `VIRC-ISS-0127`

## 3. Scope

- In scope: `pratt.vri`, `semantic/infer/expr.vri`, `semantic/typecheck/{inference,walk_expr}.vri`, `semantic/types/walk.vri`, `lower/ast_to_mir/calls.vri`, positive & negative regression tests in `tests/strict_v2/` registered in `run_tests.sh`, 3-stage bit-exact `2026.2.48` bootstrap, LSP rebuild, and VPS closure.
- Out of scope: Surface syntax changes or removing bitwise `and`/`or`.

## 4. Current Architecture

- `pratt.vri` collapses `TokType.BitAnd` to `OpType.AndOp`, bypassing `expr_ops.vri`'s existing short-circuit `OpType.Land` CFG lowering.
- `pass4_update_symbol_type`, `pass4_update_func_return`, and `pass4_update_func_ast` climb to `curr == 0` when `scopes.current_id > 0` misses in an empty Pass 4 scope, overwriting global symbols.
- `lower_call_with_ref_support_ast` only checks local `get_var_vreg`, leaving stack slots uninitialized when passing globals by `ref` and failing to write back to `MIR_INTR_GLOBAL_STORE`.

## 5. Proposed Architecture

- Parse infix `&` as `OpType.Land`; in Pass 5/6 inference and `pass6WalkBinOp`, lower pure integer-like `int & int` masks to `OpType.AndOp` while keeping boolean conjunctions as short-circuiting `OpType.Land`.
- Restrict Pass 4 symbol/function updates to `curr == 0` only when invoked at top-level scope (`scopes.current_id == 0`), and loop strictly over `curr > 0` otherwise.
- In `lower_call_with_ref_support_ast`, fall back to `global_slot_lookup` + `MIR_INTR_GLOBAL_LOAD` for `ref` staging and `MIR_INTR_GLOBAL_STORE` for post-call writeback.

## 6. Design Decisions

- Type-directed `int & int -> OpType.AndOp` fallback in Pass 6 guarantees zero regressions across legacy compiler/stdlib bitmask expressions while delivering 100% short-circuiting for all boolean `&` guards and value expressions.
- Isolating `curr == 0` in Pass 4 preserves legitimate top-level global annotation while eliminating all cross-function and cross-module shadowing leaks.

## 7. Implementation Plan

1. Update `pratt.vri`, `infer/expr.vri`, `typecheck/inference.vri`, and `typecheck/walk_expr.vri` for `VIRC-ISS-0125`.
2. Update `types/walk.vri` (`pass4_update_symbol_type`, `pass4_update_func_return`, `pass4_update_func_ast`) for `VIRC-ISS-0126`.
3. Update `ast_to_mir/calls.vri` staging & writeback for `VIRC-ISS-0127`.
4. Add 1 positive regression test and 1 negative test per issue in `tests/strict_v2/` and register them in `run_tests.sh`.
5. Bump to `2026.2.48`, run 3-stage bit-exact fixpoint, promote `./bin/virc`, rebuild `./bin/vir-lsp`, and run gates/suites.

## 8. Compatibility

- Full ABI, CLI, LSP, and legacy bitwise compatibility maintained; no breaking changes.

## 9. Migration

- None required.

## 10. Validation Plan

- 3-stage bit-exact fixpoint (`2026.2.48`), `entry.vri --check` (`0 errors`), `test_virc_version_policy.py`, `test_no_raw_struct_offsets.sh`, `test_arena_and_codegen_perf.sh`, `./bin/vir-lsp-test` (`121/121`), `./run_tests.sh` Groups `1, 5, 10, 14` including all 6 new compiler tests.

## 11. Risks

| Risk | Mitigation |
|---|---|
| Legacy `int & 0xFF` masks broken by `Land` lowering | Type-directed fallback to `AndOp` when both operands are integer-like; verified by full self-host fixpoint and Group 10 (`63/63 PASS`). |
| Borrow checker move error on `wb_name` in `calls.vri` | Reuse raw handle from `writeback_vnames` cleanly across branches. |

## 12. Rollback Strategy

- Retain `./bin/virc 2026.2.47` until `2026.2.48` passes bit-exact `Stage-2 === Stage-3` fixpoint.

## 13. Exit Criteria

- All acceptance criteria of `VIRC-ISS-0125`, `VIRC-ISS-0126`, and `VIRC-ISS-0127` pass with both positive regression and negative tests registered in `run_tests.sh`, `2026.2.48` fixpoint verified, and `VIRC-RPT-0130` accepted.

## 14. Related Papers

- `VIRC-ISS-0125`
- `VIRC-ISS-0126`
- `VIRC-ISS-0127`
- `VIRC-RPT-0130`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-02 | Created and completed plan for `2026.2.48` compiler correctness fixes. |
