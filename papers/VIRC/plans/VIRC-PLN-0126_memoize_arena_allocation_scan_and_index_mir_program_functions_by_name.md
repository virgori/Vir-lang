---
id: "VIRC-PLN-0126"
type: "PLAN"
domain: "VIRC"
title: "Memoize arena allocation scan and index MIR program functions by name"
status: "COMPLETED"
created: "2026-12-13"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "lower/ast_to_mir"
  - "ir/mir/opt"
related:
  issues:
    - "VIRC-ISS-0148"
  plans: []
  reports:
    - "VIRC-RPT-0153"
supersedes: null
superseded_by: null
tags:
  - "performance"
---

# VIRC-PLN-0126 — Memoize arena allocation scan and index MIR program functions by name

## 1. Objective

Remove the two backend hot spots found in `VIRC-ISS-0148` without changing compiler output.

## 2. Source Issues

- VIRC-ISS-0148

## 3. Scope

### In Scope
- Memo for `scan_func_body_has_arena_alloc`; name index for `mir_program_find_func`.

### Out of Scope
- Unprofiled later phases; the `include_module_link` closure.

## 4. Current Architecture

See `VIRC-ISS-0148` §2.

## 5. Proposed Architecture

1. **Arena scan memo.** Rows keyed by (function node pointer, depth, current module string); a 4096-bucket table holds row indices. The module is part of the key because `resolve_callee_alias` and `find_func_ast` consult `g_ast_to_mir_cur_module`. Only completed results are stored. The memo is reset in `set_global_prog_ast`.
2. **MIR function index.** A 2048-bucket table of positions keyed by name hash, rebuilt when the program pointer or length changes and reset in `mir_opt_set_program`. Lookup walks the bucket from the end to keep the original last-match behavior and still compares names.

## 6. Design Decisions

### Decision 1

**Decision:** Key the arena memo on the current module as well as function and depth.

**Rationale:** The scan resolves callees relative to the current module, so a context-free memo could return a result computed for a different module.

**Alternatives considered:** Key on function and depth only (cheaper, but not provably equivalent); clear the memo on every module change (simpler, but loses reuse across the many functions in a module).

**Trade-offs:** Slightly larger keys.

### Decision 2

**Decision:** Index positions, not function objects.

**Rationale:** `compile_pipeline` replaces `mir_funcs[i]` with a rebuilt function of the same name after optimization; a position index stays correct under that replacement.

**Trade-offs:** Correctness depends on same-name replacement. A program of changed length or identity rebuilds the index.

## 7. Implementation Plan

### Phase 1
- `lower/ast_to_mir/context.vri`: memo globals and reset. `lower/ast_to_mir/expr.vri`: `arena_scan_memo_*` helpers, memoized `scan_func_body_has_arena_alloc`.

### Phase 2
- `ir/mir/opt/context.vri`: index globals and reset. `ir/mir/opt/inlining.vri`: `mir_find_name_slot`, `mir_program_index_build`, indexed `mir_program_find_func`.

## 8. Compatibility

No language, ABI, serialized format or LSP change. Generated code must be unchanged.

## 9. Migration

No migration required.

## 10. Validation Plan

Stage 1 (built by previous compiler) vs Stage 2 bit-identical; timed self-compile old vs new; Groups 30/10/9, module-resolver, stdlib sweep, LSP and Viron suites.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Memo returns a result computed under different context | Low | High | Key includes module; output equivalence checked by bit-identical Stage 1 vs Stage 2 on a very large input. |
| Stale index after program mutation | Low | High | Rebuild on pointer/length change; reset on `mir_opt_set_program`; same-name replacement only. |

## 12. Rollback Strategy

Revert the commit; both lookups return to the previous linear behavior.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues closed.

## 14. Related Papers

- VIRC-ISS-0148

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-13 | Initial plan, implemented. |
| 2026-12-14 | Linked VIRC-RPT-0153 |
