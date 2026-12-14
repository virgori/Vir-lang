---
id: "VIRC-PLN-0062"
type: "PLAN"
domain: "VIRC"
title: "Implement symbol-directed declaration group resolution and indentation independence"
status: "COMPLETED"
created: "2026-10-17"
updated: "2026-10-26"
owners:
  - "compiler"
components:
  - "parser"
  - "semantic-analysis"
  - "name-resolution"
  - "declarations"
related:
  issues:
    - "VIRC-ISS-0074"
  plans: []
  reports:
    - "VIRC-RPT-0080"
supersedes: null
superseded_by: null
tags:
  - "declaration-groups"
  - "indentation"
  - "symbol-resolution"
  - "reassignment"
  - "spec-conformance"
---

# VIRC-PLN-0062 — Implement symbol-directed declaration group resolution and indentation independence

## 1. Objective

Resolve `VIRC-ISS-0074` by aligning compiler declaration-group parsing and semantic analysis with normative language specifications `VIR-SPC-0017`/`0018` §5.1.1 (v3.7.0, closed via `VIR-ISS-0020`). Specifically, remove parser-level token column comparisons (`tok.col <= kw_col`) that enforce undocumented indentation constraints, preserve declaration group context in the AST, disambiguate bare candidates (`name = expr`) in semantic analysis based on source-position lexical visibility into either assignment (`AstType.Assign`) or declaration (`AstType.VarDecl`/`AstType.ConstDecl`), and ensure that formatting and whitespace never alter AST structure, mutability, diagnostics, or runtime behavior.

## 2. Source Issues

- `VIRC-ISS-0074` — Declaration groups depend on undocumented indentation instead of separators

## 3. Scope

### In Scope

- `compiler/src/frontend/parser/stmt_control.vri`:
  - Remove keyword-on-own-line indentation check (`tok.col <= kw_col`).
  - Remove continuation loop column check (`tok.col <= kw_col`).
  - Refine duplicate check in declaration group to apply only to explicit typed/destructuring declarations, allowing bare candidates to be disambiguated semantically.
- `compiler/src/frontend/parser.vri`:
  - Preserve `VarDeclGroup` at top-level program AST rather than flattening it before semantic passes, ensuring identical source-order visibility handling across module and function scopes.
- `compiler/src/semantic/names/walk_decl.vri`:
  - In `pass3_walk_decl` for `VarDeclGroup`, classify bare candidates (`name = expr`) via source-order `pass3_lookup_chain`:
    - Accessible symbol exists -> convert node to `AstType.Assign`.
    - No accessible symbol -> inherit active group declaration kind (`VarDecl`/`ConstDecl`).
    - Resolve initializers before registering new bindings into scope.
    - Check duplicates for declarations in scope.
- `compiler/src/semantic/symbols/walk.vri`:
  - In `pass2_walk_node` for `VarDeclGroup` at module scope, recognize bare candidates targeting already-registered module symbols as `AstType.Assign` to prevent spurious duplicate registration or forward-reference pollution.
- `compiler/src/lower/ast_to_mir/context.vri`:
  - Handle `VarDeclGroup` in `set_global_prog_ast` so global variables in unflattened top-level groups are properly registered.
- Conformance test coverage:
  - Unindented and indented `const` mutability parity (reproducing and verifying E3003 fix).
  - Valid reassignment (`var x = 5 \n x = x + 1`) without spurious duplicate errors.
  - Keyword-on-own-line (`var \n x: int = 10`) without indentation error.
  - Mixed declarations and assignments in declaration groups.
  - Outer-scope assignment vs explicit keyword shadowing.
  - Module-level declaration groups and source-order pre-registration boundaries.
  - Semicolon vs newline separator behavior.
- Synchronization of canonical compiler sources and generated bundle (`python3 tools/sync_virc.py`).
- Single internal compiler version bump to `2026.2.16`.
- Self-hosted bootstrap stage2 == stage3 fixed point verification.
- Verification report `VIRC-RPT-0080` and VPS validation.

### Out of Scope

- Changes to language normative specification (`VIR-SPC-0017`/`0018` §5.1.1 is already authoritative).
- Parameter groups (`in`/`ref`/`out`).
- Unrelated backend, PE/COFF, or tensor issues.

## 4. Current Architecture

Currently, `parse_var_decl` in `compiler/src/frontend/parser/stmt_control.vri` relies on token column values (`kw_col` and `tok.col`):
1. Line 266 rejects keyword-on-own-line unless indented: `if is_newline_block and tok.col <= kw_col do parse_error_at(...)`.
2. Lines 333-341 terminate declaration groups whenever a candidate is not indented deeper than the keyword: `if tok.col <= kw_col do break end`.
3. Lines 371-386 reject any candidate whose name matches an earlier member in the same group as duplicate (`E1001`), even if the candidate is a valid reassignment.
4. `compiler/src/frontend/parser.vri` flattens top-level `VarDeclGroup` into `prog.children` at parse time, destroying group identity for module-level declarations.
5. In semantic pass 3 (`compiler/src/semantic/names/walk_decl.vri`), `VarDeclGroup` assumes every child is a declaration, throwing duplicate symbol errors on reassignment and unable to propagate `let`/`const` immutability to unindented candidates.

## 5. Proposed Architecture

1. **Parser Indentation Independence**:
   - `parse_var_decl` treats whitespace and indentation as purely presentational per §1.0. Candidates continue across newlines and semicolons without checking `tok.col`.
   - The loop terminates strictly on group boundaries: boundary keywords (`end`, `func`, `if`, etc.), new declaration keywords (`var`, `let`, `const`), non-binding statements (compound assignments, calls, etc.), or lack of separator.
   - Bare candidates (`name = expr`) are admitted into `VarDeclGroup` without premature duplicate rejection.

2. **AST Group Preservation**:
   - Top-level `VarDeclGroup` nodes are retained in `prog.children` consistently with block-level groups.
   - `set_global_prog_ast` in AST-to-MIR lowering is updated to inspect children of top-level `VarDeclGroup`.

3. **Symbol-Directed Disambiguation (Pass 3 & Pass 2)**:
   - In `compiler/src/semantic/names/walk_decl.vri`, when traversing `VarDeclGroup`:
     - The first member (which follows the keyword) is always a declaration in current scope.
     - For subsequent members:
       - Typed (`name: type = expr`) or destructuring (`(a, b) = expr`) candidates are unconditionally declarations inheriting the group's kind (`VarDecl` or `ConstDecl`).
       - Bare candidates (`name = expr`):
         - Perform lexical lookup via `pass3_lookup_chain` in the current scope chain.
         - If an accessible symbol exists: convert node to `AstType.Assign`. Pass 3 walks it as an assignment, and Pass 6 typecheck enforces mutability (emitting E3003 if immutable).
         - If no accessible symbol exists: retain declaration kind (`VarDecl`/`ConstDecl`), resolve initializer, and register into the current scope so later candidates can see it.

4. **Module Scope Source-Order Pre-registration (Pass 2)**:
   - In `compiler/src/semantic/symbols/walk.vri`, when walking `VarDeclGroup` at module scope:
     - For bare candidates, inspect `pass2_lookup_name_in_scope(symbols, scopes, 0, child.name)`.
     - If already registered earlier in source: classify as `AstType.Assign` (do not re-register as symbol).
     - If not registered: register as module symbol so later candidates see it.
     - Later module declarations (e.g. `func foo:` appearing after `foo = 20`) do not affect earlier classification.

## 6. Design Decisions

### Decision 1: Disambiguation in Semantic Analysis (Pass 3 / Pass 2) vs Parser
**Decision:** Keep the parser purely syntactic and perform candidate disambiguation in Semantic Pass 3 (and Pass 2 for top-level).
**Rationale:** The parser lacks full lexical scope trees, parent scope chains, parameter lists, and imported symbols. Semantic Pass 3 already maintains lexical scopes in exact source order, performs identifier resolution, and correctly resolves outer bindings and shadowed declarations.

### Decision 2: Preservation of `VarDeclGroup` across AST passes
**Decision:** Do not flatten `VarDeclGroup` at module level in `parser.vri`. Preserve it consistently across top-level program and block nodes.
**Rationale:** Passes 2, 3, 4, 5, 6, 8, and lowering all already contain handlers for `AstType.VarDeclGroup`. Preserving the group ensures uniform semantic disambiguation regardless of whether declarations occur at module, function, or nested-block scope.

## 7. Implementation Plan

### Phase 1 — Parser & AST Alignment
- Remove indentation checks (`tok.col <= kw_col`) in `stmt_control.vri:parse_var_decl`.
- Refine duplicate check in `parse_var_decl` to apply only to typed/destructuring members.
- Keep `VarDeclGroup` unflattened in `parser.vri:parse_program`.
- Support `VarDeclGroup` in `ast_to_mir/context.vri:set_global_prog_ast`.

### Phase 2 — Semantic Name Resolution & Pre-registration
- Implement symbol-directed candidate classification in `names/walk_decl.vri:pass3_walk_decl`.
- Implement source-order classification in `symbols/walk.vri:pass2_walk_node`.
- Verify terminal E3003 assignment error behavior when target is immutable.

### Phase 3 — Verification & Conformance Coverage
- Run reproduction tests (unindented `const`, keyword-on-own-line, reassignment).
- Update and add strict-v2 conformance fixtures.
- Run Group 5 test suite and full regression (`./run_tests.sh min`).

### Phase 4 — Synchronization, Versioning & Governance
- Synchronize canonical sources (`python3 tools/sync_virc.py`).
- Bootstrap Stage 2 -> Stage 3 -> verify binary fixed point.
- Bump calendar version to `2026.2.16`.
- Draft verification report `VIRC-RPT-0080` and validate papers via `./paper validate`.

## 8. Compatibility

- Full backwards compatibility with correctly written, indented Vir programs.
- Unindented and reindented declaration groups now compile and behave identically to indented groups.
- Fixes latent bug where unindented `const` members were silently treated as mutable implicit locals.
- Preserves single-form dependency enforcement and existing language semantics.

## 9. Migration

No manual source code migration is required for valid Vir programs. Programs with previously indented declarations continue to compile identically, while unindented declarations now properly conform to §5.1.1.

## 10. Validation Plan

- Verify unindented `const A = 10 \n B = 20 \n B = 21` fails with E3003 (matching indented form).
- Verify keyword-on-own-line `const \n A = 10` compiles cleanly without indentation errors.
- Verify §5.4 reassignment `var x = 5 \n x = x + 1` compiles and executes cleanly.
- Verify module-level declaration groups and outer-scope shadowing semantics.
- Re-run Group 5 (`./run_tests.sh 5`) and full regression suite (`./run_tests.sh min`).
- Bootstrap stage2 == stage3 fixed point verification.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Existing tests expecting premature duplicate parser error | Med | Low | Update strict-v2 fixtures to test duplicate typed declarations per normative §5.1.1 |
| Global variable lowering misses top-level groups | Low | High | Update `set_global_prog_ast` in `context.vri` and verify with module-level tests |

## 12. Rollback Strategy

Revert changes in `stmt_control.vri`, `parser.vri`, `walk_decl.vri`, `symbols/walk.vri`, and `context.vri`, resync generated sources, and restore previous binary if unexpected regressions occur.

## 13. Exit Criteria

- [x] Parser indentation checks (`tok.col <= kw_col`) removed.
- [x] Symbol-directed candidate resolution implemented in Pass 3 and Pass 2 with source-order rule (§5.1.1 Rule 8) across all declaration kinds.
- [x] Top-level `VarDeclGroup` preserved and handled in lowering and Pass 7 CFA `out` parameter checking (`cfa/out_params.vri`).
- [x] Unindented and indented `const` reproduction verified.
- [x] Keyword-on-own-line verified.
- [x] Valid §5.4 reassignment verified.
- [x] Group 5 100% PASS (51/51 PASS), Group 14 100% PASS (46/46 PASS), and minimum regression suite verified (877 PASS, 37 pre-existing failures).
- [x] Stage 2 == Stage 3 fixed point verified (4,624,360 bytes machine code, 5,220,463 bytes Mach-O binary).
- [x] Compiler version bumped and verified (2026.2.16 for 0074; 2026.2.17 with 0081).
- [x] Verification report `VIRC-RPT-0080` completed and `VIRC-ISS-0074` CLOSED.

## 14. Related Papers

- `VIRC-ISS-0074`
- `VIR-ISS-0020`
- `VIR-SPC-0017`
- `VIR-SPC-0018`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-17 | Initial plan drafted in ACTIVE status for VIRC-ISS-0074. |
| 2026-10-18 | Completed implementation and verification including multiline and same-line source-order candidate disambiguation (§5.1.1 Rule 8), top-level `VarDeclGroup` handling, Pass 7 `out` parameter traversal, regression tests, Stage 2 == Stage 3 fixed point parity, and marked COMPLETED. |
| 2026-10-26 | Extended implementation to fix parameter-block newline continuation defect in `func_def.vri` and `type_expr.vri` where a keyword on its own line (`let\n`, `var\n`, `const\n`, `loop\n`, `out\n`) following parameter blocks (`in`/`ref`/`out`) was misidentified as an untyped parameter member due to unhandled newline continuation in `is_name_token`. Guarded parameter group continuation with `not is_reserved_keyword()`, filtered reserved keywords in `tok_cur`, `is_end_of_group`, `is_orphan_param`, and `is_param_group_out`. Added `tests/strict_v2/decl_group_param_block_e2e.vri`. Verified Stage 2 == Stage 3 100% byte-for-byte binary convergence (5,557,204 bytes machine code), passed Group 5 (51/51 PASS), Group 14 (46/46 PASS), Group 6 (36/36 PASS), and minimal regression suite (946/946 PASS, 100% green). Accepted VIRC-RPT-0080 and CLOSED VIRC-ISS-0074. |
