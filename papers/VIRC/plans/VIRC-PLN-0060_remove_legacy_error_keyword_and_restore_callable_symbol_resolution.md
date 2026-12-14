---
id: "VIRC-PLN-0060"
type: "PLAN"
domain: "VIRC"
title: "Remove legacy error keyword and restore callable symbol resolution"
status: "COMPLETED"
created: "2026-10-16"
updated: "2026-10-16"
owners:
  - "compiler"
components:
  - "lexer"
  - "parser"
  - "name-resolution"
  - "ast-to-mir"
  - "stdlib-result"
related:
  issues:
    - "VIRC-ISS-0079"
  plans: []
  reports:
    - "VIRC-RPT-0078"
supersedes: null
superseded_by: null
tags:
  - "legacy-syntax"
  - "reserved-word"
  - "silent-miscompile"
  - "erx"
  - "result"
---

# VIRC-PLN-0060 — Remove legacy error keyword and restore callable symbol resolution

## 1. Objective

Eliminate the silent miscompilation documented in `VIRC-ISS-0079` where invocations of callables named `error` (including canonical `Result.error` and user functions) are silently hijacked by legacy error-register keyword parsing, returning uninitialized machine register garbage (ERX) instead of evaluating the declared function. Reclaim `error` as an ordinary identifier across all language positions while maintaining `erx` as the sole normative error register keyword with helpful migration diagnostics.

## 2. Source Issues

- **VIRC-ISS-0079**: Legacy error expression shadows callable symbols and returns ERX garbage (S1/P0).

## 3. Scope

### In Scope

- **Lexer**: Remove `"error"` keyword entry (`TokType.ErrorKw`) from `init_keyword_table()` in `compiler/src/frontend/lexer/tokens.vri`.
- **Parser**:
  - Remove `TokType.ErrorKw` handling and `AstType.ErrorExpr` construction in `compiler/src/frontend/parser/expr/primary.vri`.
  - Remove `TokType.ErrorKw` from statement start lookahead `is_stmt_start()` in `compiler/src/frontend/parser/state.vri`.
- **AST to MIR Lowering**:
  - Remove `AstType.ErrorExpr` lowering in `compiler/src/lower/ast_to_mir/expr.vri` (which previously emitted `MIR_INTR_ERROR`).
  - Clean up `AstType.ErrorExpr` dispatch in `compiler/src/lower/ast_to_mir/stmt.vri`.
- **Semantic Diagnostics**:
  - Pass the identifier name in `compiler/src/semantic/names/walk_expr.vri` for `E2001` (undefined variable) and `E2002` (undefined function/symbol).
  - Add structured migration hints in `compiler/src/semantic/diagnostics/msg_frontend.vri`, `actions.vri`, and `error_codes.vri` when an undeclared `error` symbol is referenced, guiding developers to normative `erx`.
- **Standard Library and Consumers**:
  - Enable and verify direct call compatibility for `error(failure)` and `error(success)` in `tests/strict_v2/canonical_result_direct_compat_e2e.vri`.
- **Verification & Bootstrap**:
  - Verify positive repro fixture `tests/strict_v2/legacy_error_keyword_function_call_repro.vri` evaluates to `9`.
  - Add negative test ensuring undeclared bare `error` produces `E2002` / `E2001` with migration guidance.
  - Synchronize monolithic generated compiler `compiler/generated/virc.vri`.
  - Stage 2 == Stage 3 fixed point bootstrap check and single version bump.

### Out of Scope

- Other pending issues in the workspace (`VIRC-ISS-0074` through `0078`, `0080`, `STLB-ISS-*`, `VIR-ISS-*`).
- Free function UFCS receiver type resolution for payload enums (`VIRC-ISS-0077`).
- Changes to the normative `erx` instruction, AST node `ErxExpr`, or runtime ABI.

## 4. Current Architecture

1. `compiler/src/frontend/lexer/tokens.vri`:
   - Registers `"error"` in the keyword lookup table mapping to `TokType.ErrorKw` (enum value 151).
2. `compiler/src/frontend/parser/expr/primary.vri`:
   - Checks `if t.tok_type == TokType.ErrorKw do` before name tokens (`is_name_token`), advancing the token and unconditionally producing `AstType.ErrorExpr`.
   - When a call `error(9)` occurs, `error` is consumed as a zero-argument `ErrorExpr`, and trailing arguments are ignored or cause parsing irregularities.
3. `compiler/src/lower/ast_to_mir/expr.vri`:
   - Lowers `AstType.ErrorExpr` to `emit_intrinsic(b1, MIR_INTR_ERROR, mir_opnd_vreg(dst), mir_opnd_none())`.
   - In `lir_codegen`, `MIR_INTR_ERROR` is treated as a dead / no-op marker, leaving the destination register unassigned, which at runtime outputs arbitrary stack/register contents (e.g. `6171024984`).
4. `VIR-SPC-0017` / `VIR-SPC-0018`:
   - Standardizes `erx` as the sole error-register reading expression. `error` is not a keyword.

## 5. Proposed Architecture

1. **Identifier Restoration**:
   - Removing `"error"` from the lexer keyword table causes the lexer to classify the text `error` as `TokType.Ident`.
   - `error` now behaves like any other identifier in declaration, binder, function call, and UFCS member positions.
2. **Parser Simplification**:
   - Eliminate `TokType.ErrorKw` handling from `primary.vri` and `state.vri`. Calls like `error(...)` flow naturally through `is_name_token` -> `parse_call()`.
3. **MIR Pipeline Cleanup**:
   - Remove dead lowering logic for `AstType.ErrorExpr`. `ErxExpr` (`erx`) remains the sole path emitting error register access.
4. **Structured Migration Guidance**:
   - When semantic analysis encounters an unbound identifier or function `error`, Pass 10 diagnostics explicitly note: `(legacy 'error' register read was retired; use 'erx')`.

## 6. Design Decisions

### Decision 1: Complete Removal vs Contextual Keyword

**Decision:** Completely remove `"error"` from the keyword table rather than treating it as a contextual keyword.

**Rationale:** The active language specification (`VIR-SPC-0017`, `VIR-SPC-0018`) defines `erx` as the error register keyword and does not include `error`. Keeping `error` as a keyword causes ambiguities with functions and entities named `error` (such as `stdlib/vir/core/result.vri`'s `error(r: Result)` and `stdlib/vir/error/error.vri`'s `entity Error`).

**Alternatives considered:**
- Parsing `error` as a keyword only when not followed by `(`. Rejected because bare variable references or properties named `error` would still fail or miscompile.

### Decision 2: Helpful Diagnostic on Undefined `error`

**Decision:** When `error` is undefined (E2001 or E2002), include a migration note directing developers to `erx`.

**Rationale:** Provides a friendly migration path for any legacy code attempting to use the old `error` syntax while preserving standard compiler error code categories.

## 7. Implementation Plan

### Phase 1 — Lexer and Parser Updates

- `compiler/src/frontend/lexer/tokens.vri`: Remove `table = vec_push(table, kw_entry(fat_str_new("error"), TokType.ErrorKw))` from `init_keyword_table()`.
- `compiler/src/frontend/parser/expr/primary.vri`: Remove `if t.tok_type == TokType.ErrorKw do ... end`.
- `compiler/src/frontend/parser/state.vri`: Remove `t == TokType.ErrorKw or` from `is_stmt_start()`.

### Phase 2 — Lowering and Semantic Diagnostics

- `compiler/src/lower/ast_to_mir/expr.vri`: Remove `if expr_type == AstType.ErrorExpr do ... end`.
- `compiler/src/lower/ast_to_mir/stmt.vri`: Remove `stmt_type == AstType.ErrorExpr or`.
- `compiler/src/semantic/names/walk_expr.vri`: Pass `saved_node_name as string` to `report_error_span` and `report_error_loc` on `E2001`.
- `compiler/src/semantic/diagnostics/msg_frontend.vri`: Append migration guidance when `extra == "error"` on `E2001` and `E2002`.
- `compiler/src/semantic/diagnostics/actions.vri` and `compiler/src/diagnostic/error_codes.vri`: Add migration bullet in causes/actions for `E2001` and `E2002`.

### Phase 3 — Result Direct Call Test Integration

- In `tests/strict_v2/canonical_result_direct_compat_e2e.vri`:
  - Uncomment `printOptionValue(error(failure))` (expects `9`).
  - Add `printOptionValue(error(success))` (expects `0` / None).
  - Update expected output block.

### Phase 4 — Synchronization, Versioning & Self-Hosted Bootstrap

- Synchronize `compiler/generated/virc.vri` via `python3 tools/sync_virc.py`.
- Bump version in `compiler/VERSIONING.md` and related headers (from `2026.2.13` to `2026.2.14`).
- Compile Stage 2 compiler using current binary: `./bin/virc compiler/src/entry.vri -o bin/virc.stage2`.
- Codesign `bin/virc.stage2`.
- Compile Stage 3 compiler using Stage 2 binary: `./bin/virc.stage2 compiler/src/entry.vri -o bin/virc.stage3`.
- Codesign `bin/virc.stage3`.
- Verify fixed-point: `cmp bin/virc.stage2 bin/virc.stage3` (must be identical).
- Promote Stage 2 to `bin/virc`.

### Phase 5 — Full Regression & Verification

- Run focused repro test `tests/strict_v2/legacy_error_keyword_function_call_repro.vri`.
- Run `tests/strict_v2/canonical_result_direct_compat_e2e.vri`.
- Run negative migration test.
- Run `./run_tests.sh min` (must be 900/900 PASS).
- Generate verification report and close `VIRC-ISS-0079`.

## 8. Compatibility

- **Source compatibility**: Fully restores conformance to `VIR-SPC-0017` / `VIR-SPC-0018`. Any valid function or variable named `error` now compiles and resolves correctly.
- **ABI**: No change to function calling ABI or `erx` runtime representation.
- **Parser compatibility**: No syntax regressions; `erx` continues to work identically.
- **Stdlib behavior**: Enables direct call compatibility for `Result.error` without shadowing.

## 9. Migration

Legacy code using bare `error` to inspect the error register must replace `error` with normative `erx`. The compiler will issue `E2001` or `E2002` with explicit migration notes pointing to `erx`.

## 10. Validation Plan

- Positive unit / e2e tests:
  - `tests/strict_v2/legacy_error_keyword_function_call_repro.vri`
  - `tests/strict_v2/canonical_result_direct_compat_e2e.vri`
  - Nested call `print(error(9))`
- Negative tests:
  - Undeclared `error` expression producing `E2001` with migration note.
  - Undeclared `error()` call producing `E2002` with migration note.
- Regression suite:
  - Full `./run_tests.sh min` (900/900 tests).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Existing code relying on bare `error` keyword | Very Low | Low | Audited all repository tests; all use `erx`. Diagnostic guides migration. |
| Stage2 vs Stage3 divergence | Low | High | Verified sync workflow and bytecode/binary equality check with `cmp`. |

## 12. Rollback Strategy

Revert changes to `tokens.vri`, `primary.vri`, `state.vri`, and `expr.vri` from Git history, re-sync `compiler/generated/virc.vri`, and re-bootstrap.

## 13. Exit Criteria

- [x] `tests/strict_v2/legacy_error_keyword_function_call_repro.vri` outputs `9` and exits `0`.
- [x] `canonical_result_direct_compat_e2e.vri` evaluates `error(failure)` to `Some(9)` and `error(success)` to `None`.
- [x] `erx` expressions continue to function as specified.
- [x] Full `./run_tests.sh min` passes (100%).
- [x] Self-hosted stage2 == stage3 fixed point verified.
- [x] Verification report generated and `VIRC-ISS-0079` closed.

## 14. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0079_legacy_error_expression_shadows_callable_symbols_and_returns_erx_garbage.md`
- `papers/VIRC/plans/VIRC-PLN-0060_remove_legacy_error_keyword_and_restore_callable_symbol_resolution.md`
- `papers/VIRC/reports/VIRC-RPT-0078_remove_legacy_error_keyword_and_restore_callable_symbol_resolution_verification.md`
- `papers/VIRC/issues/VIRC-ISS-0077_free_function_ufcs_rejects_payload_enum_receivers_with_spurious_e3001.md`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-16 | Initial draft created |
| 2026-10-16 | Completed plan and transitioned to ACTIVE status |
| 2026-10-16 | Implementation and verification complete; marked COMPLETED |
