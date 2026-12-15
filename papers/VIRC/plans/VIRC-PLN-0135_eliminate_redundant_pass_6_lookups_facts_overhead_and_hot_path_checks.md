---
id: "VIRC-PLN-0135"
type: "PLAN"
domain: "VIRC"
title: "Eliminate redundant Pass 6 lookups, facts overhead, and hot-path checks"
status: "COMPLETED"
created: "2026-12-15"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "semantic/typecheck"
related:
  issues:
    - "VIRC-ISS-0155"
  plans: []
  reports:
    - "VIRC-RPT-0162"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "semantic"
  - "typecheck"
---

# VIRC-PLN-0135 — Eliminate redundant Pass 6 lookups, facts overhead, and hot-path checks

## 1. Objective

Cut Semantic Pass 6 self-host wall time on `compiler/src/entry.vri` from `3,032 ms` (3-run median on `virc 2026.2.75`) to **<= 1,800 ms** (saving >= 1.2 s on every `-j 1`, `-j 4`, and `-j 8` build) with zero parallelization risk, zero peak RAM increase (<= `498.3 MiB`), and 100% bit-exact binary and diagnostic parity.

## 2. Source Issues

- `VIRC-ISS-0155`

## 3. Scope

### In Scope
Targeted algorithmic and redundant-work elimination in the five exact hotspots isolated by `PROF6`:
1. **`record_facts.vri` (`1,042 ms` / `787,218` calls):**
   - Immediate O(1) early return for non-expression statement/declaration AST kinds (`Block`, `IfStmt`, `WhileStmt`, `ReturnStmt`, `VarDecl`, `ConstDecl`, `VarDeclGroup`, `FuncDef`, `EntityDef`, `EnumDef`, `ModuleStmt`, `ExportStmt`, `ExternFunc`, `ForRange`, `ArenaBlock`, `PrintStmt`, `BreakStmt`, `ContinueStmt`).
   - On `Call` (`98,722` calls): avoid redundant `pass6_lookup_var_tid` linear local-var scans when the callee was already resolved as a function/extern, and reuse the resolved function AST / return type without re-searching all buckets 3–4 times.
   - Track deterministic Pass 6 lookup/work counter for regression gating.
2. **`walk_stmt.vri` — `pass6WalkCall` (`1,969 ms` incl. / `98,722` calls):**
   - First-byte guard (`'f'`/`'q'`) before the 7 `flux` / `q80*` `fat_cstr_eq` checks.
   - Reuse resolved `c_ast` (`sym.ast_id`) when `sym.kind == SymbolKind.Func` instead of repeating `pass6_find_free_function(node.name)` and `pass6_find_extern(node.name)` when `c_ast.node_type == AstType.FuncDef`.
   - In the argument-checking loop: skip `pass6ResolveContextualArgument` and `pass6_find_enum_ast` when `expected_ty != TypeKind.Void` (primitive parameter types like `int`/`i64`/`bool`/`string`/`float`/`ptr`) and `arg_expr.builtin_id != -3140`.
   - Avoid unnecessary `avec_new_rt()` allocations when a function has 0 parameters.
3. **`walk_expr.vri` — `pass6WalkBinOp` (`893 ms` incl. / `41,668` calls):**
   - Guard the `flux` width/element check behind `lt == TypeKind.Flux || rt_type == TypeKind.Flux` (or explicit `flux(...)` call), eliminating `~83,000` TLSF `fat_str_new("")` allocations and `~83,000` redundant `pass6_lookup_chain` scope-chain walks on ordinary scalar arithmetic/logic.
4. **`walk_stmt.vri` — `pass6WalkAssign` (`1,476 ms` incl. / `53,110` calls):**
   - Skip `pass6_extract_base_name` + `pass6_find_entity_ast` + `pass6_is_array_type_str` + `pass6_check_enum_generic_arg` when `var_ty` resolves to a primitive scalar (`pass6_resolve_ffi_type(var_ty) != TypeKind.Void` and `var_ty` is not an entity/array/enum).
5. **`sem_pass6_typecheck.vri` — `pass6_walk_body` (`787,218` calls) & `inference.vri`:**
   - Reorder the top hot AST kinds (`Block`, `Call`, `Assign`, `BinOp`, `Compare`, `IfStmt`, `ReturnStmt`, `ConstDecl`, `VarDecl`, `FieldAccess`, `CastExpr`, `FuncDef`) ahead of rare nodes (`EmitStmt`, `AtomicVarDecl`, `RegisterDef`, `QuantizeExpr`, `PercentExpr`, `SwizzleAssign`, `InferBlock`, `TrainBlock`, `ReactiveDecl`).
   - Guard `typecheck_call_returns_first_arg` and `typecheck_infer_builtin_call_return` with first-byte checks so non-matching calls skip 20+ sequential `fat_cstr_eq` scans.

### Out of Scope
- Changing any Vir language semantics, type compatibility rules, diagnostics, or `sem_facts` schema.

### Phase 2 Extension (Triggered After Phase 1 Profiling)
Phase 1 algorithmic cleanups cut Pass 6 by ~10% and peak RAM by ~22 MiB because 97.4% of Pass 6 time (`3,438 ms / 3,530 ms`) was evenly distributed across `8,576` independent top-level `FuncDef`s (max single function `45 ms`). Per Section 3's trigger ("unless algorithmic cleanup leaves Pass 6 above target"), Phase 2 added POSIX COW `sys_fork` + `MAP_SHARED` parallel Pass 6 (`compiler/src/semantic/typecheck/parallel.vri` + `sem_facts` delta-log hooks in `compiler/src/semantic/sem_facts.vri`):
- Non-`FuncDef` top-level declarations run sequentially before fork; `FuncDef`s are partitioned into up to `32` dynamic chunks (`PASS6_PAR_CHUNK_CAP = 2 MiB` demand-paged) stolen via `atomic_add64`.
- Each worker snapshots the 6 mutable `AstNode` fields (`node_type`, `op`, `int_val`, `builtin_id`, `name`, `name2`), records `sem_facts` node/binding deltas, newly interned types, AST field diffs, and all 16 `Diagnostic` fields into its chunk slot.
- Parent replays chunks strictly in order `0..n_chunks-1` (remapping worker type IDs and reconstructing parent-owned `tdesc_from_annotation` pointers), with automatic serial fallback per chunk on buffer overflow or worker failure (zero hard limits).

## 4. Current Architecture

`PROF6` nanosecond instrumentation of `pass6_typecheck` on `compiler/src/entry.vri` (`virc 2026.2.75`, 787,218 `pass6_walk` calls across 8,576 top-level `FuncDef`s, slowest single function 45 ms):
- `rebuild_index` = `12 ms`, `collect` = `18 ms`, `finalize` = `11 ms`, `walk` = `3,530 ms` (~`3,032 ms` uninstrumented).
- `pass6_record_node_fact` alone = `1,042 ms` (~34% of Pass 6).
- Top inclusive node buckets: `Call` (`98,722` calls, `1,969 ms`), `Assign` (`53,110`, `1,476 ms`), `BinOp` (`41,668`, `893 ms`), `VarDeclGroup` (`5,730`, `680 ms`), `Compare` (`43,417`, `453 ms`), `ConstDecl` (`20,235`, `426 ms`), `CastExpr` (`19,440`, `362 ms`), `ReturnStmt` (`20,858`, `218 ms`), `VarDecl` (`11,982`, `174 ms`), `FieldAccess` (`21,014`, `171 ms`).

## 5. Proposed Architecture

Keep Pass 6 strictly single-pass and deterministic, eliminating every proven-redundant lookup, TLSF string allocation, and cold-path scan while preserving identical control flow, error codes, `sem_facts`, and emitted machine code.

## 6. Design Decisions

- **Algorithmic elimination before fork-parallelization:** Profiling proved Pass 6 spends >50% of its time in redundant lookups/checks rather than irreducible work. Fixing those cuts both `-j 1` and `-j 8` wall time with zero fork/IPC complexity and zero RAM regression.

## 7. Implementation Plan

1. Optimize `record_facts.vri`, `walk_expr.vri`, `walk_stmt.vri`, `inference.vri`, and `sem_pass6_typecheck.vri` per Scope items 1–5.
2. Bump `compiler/src/main/driver/config.vri` to `2026.2.76` and sync `compiler/generated/virc.vri`.
3. Verify 3-stage bit-exact self-host bootstrap (`Stage 2 == Stage 3`, `-j 8`) and re-measure per-pass semantic timings (3-run median via `timestamps.rb`) and self-host `-j 8`/`-j 4`/`-j 1` wall time and peak footprint.
4. Add deterministic Pass 6 hot-path lookup/scaling regression probe `compiler/tests/pass6TypecheckProbe.vri` registered in `tests/perf_contract/test_hotspots.sh` (`./run_tests.sh perf-hotspots`).
5. Rebuild `vir-lsp` & `viron`, run full verification suites, close `VIRC-ISS-0155` with `VIRC-RPT-0162`, and create 1 dedicated local git commit.

## 8. Compatibility

100% backward compatible. Diagnostics, `sem_facts`, AST annotations, and emitted code remain identical.

## 9. Migration

None required.

## 10. Validation Plan

- 3-run median per-pass semantic timing (`timestamps.rb`) confirming Pass 6 <= `1,800 ms`.
- 3-stage bit-exact self-host bootstrap + peak footprint <= `498.3 MiB`.
- Registered `compiler/tests/pass6TypecheckProbe.vri` via `./run_tests.sh perf-hotspots`.
- Full verification suites (`module-resolver-test`, `memory_contract -O2`, Groups 30/10/9/22, `lsp-completion`, `vir-stdlib-check`, `viron-web`, syntax/sync/pass-check).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Skipping contextual enum resolution on an enum parameter whose name also matches an FFI type | Low | Medium | Only skip when `pass6_resolve_ffi_type(param_ty_str) != TypeKind.Void` (built-in primitive keywords cannot be enum names) AND `arg_expr.builtin_id != -3140`. |
| Skipping `pass6_find_extern` when a symbol is both extern and function | Low | High | Only skip `pass6_find_extern` when `c_ast != 0 & c_ast.node_type == AstType.FuncDef`; if `c_ast == 0` or `c_ast.node_type == AstType.ExternFunc`, keep exact extern path. |

## 12. Rollback Strategy

Revert the 5 touched Pass 6 files cleanly in isolation.

## 13. Exit Criteria

- [x] Pass 6 3-run median wall time <= `1,800 ms` on `compiler/src/entry.vri` (`-O2 -j 8`).
- [x] Self-host peak footprint <= `498.3 MiB` and 3-stage bootstrap bit-exact.
- [x] Registered regression probe passing in `./run_tests.sh perf-hotspots` and all verification suites passing.
- [x] Closure report accepted, `./paper validate` clean, 1 dedicated git commit created.

## 14. Related Papers

- `VIRC-ISS-0155`
- `VIRC-RPT-0162`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-15 | Created and approved plan based on `PROF6` nanosecond profile of `virc 2026.2.75`. |
| 2026-12-16 | Linked VIRC-RPT-0162 |
