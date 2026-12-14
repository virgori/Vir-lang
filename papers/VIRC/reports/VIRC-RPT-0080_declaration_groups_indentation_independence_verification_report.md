---
id: "VIRC-RPT-0080"
type: "REPORT"
domain: "VIRC"
title: "Declaration groups indentation independence and symbol-directed resolution verification report"
status: "ACCEPTED"
created: "2026-10-17"
updated: "2026-10-26"
owners:
  - "compiler"
components:
  - "parser"
  - "semantic-analysis"
  - "name-resolution"
  - "declarations"
  - "diagnostics"
  - "self-hosting"
related:
  issues:
    - "VIRC-ISS-0074"
  plans:
    - "VIRC-PLN-0062"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "declaration-groups"
  - "indentation"
  - "separators"
  - "spec-conformance"
  - "fixed-point"
---

# VIRC-RPT-0080 — Declaration groups indentation independence and symbol-directed resolution verification report

## 1. Executive Summary

This report documents the verification and closure of `VIRC-ISS-0074` under plan `VIRC-PLN-0062`, implementing the normative language rules established in `VIR-SPC-0017`/`0018` §5.1.1 (closed via `VIR-ISS-0020`).

Previously, the compiler parser relied on undocumented column-based indentation checks (`tok.col <= kw_col`) to detect declaration group boundaries. As a consequence, changing whitespace alone could alter AST structure, mutability, and semantic diagnostics:
- An unindented `const A = 10 \n B = 20 \n B = 21` allowed `B = 21` to reassign `B` because `B = 20` was parsed as a separate statement rather than inheriting the `const` declaration group.
- Keyword-on-own-line declarations (e.g. `const \n A = 10`) were rejected with syntax errors unless indented.
- Reassignment immediately following a declaration (`var x = 5 \n x = x + 1`) was prone to ambiguous interpretation or premature duplicate declaration errors.
- Pre-registered top-level declarations in module scope 0 could alter the classification of earlier local candidates (§5.1.1 Rule 8 violation).

All column-based indentation boundary checks have been removed from `compiler/src/frontend/parser/stmt_control.vri`. Declaration groups now terminate strictly on linguistic boundaries (separators, block closers, declaration keywords, control flow statements). In `compiler/src/semantic/names/walk_decl.vri`, candidates in declaration groups resolve via source-order symbol lookup: pre-registered global declarations appearing later in the source do not turn earlier candidates into assignments. Reassignment to an immutable binding (`const`/`let`) consistently fails with `[E3003] Assignment to immutable variable`, regardless of indentation. The compiler codebase was aligned to ensure variable reassignments that follow `let` bindings are explicitly declared with `var`.

The self-hosted compiler achieved exact byte-for-byte binary convergence (Stage 2 == Stage 3 fixed point, 4,624,360 bytes machine code, 5,220,463 bytes Mach-O binary). Group 5 test suite passed 100% (51/51 PASS), Group 6 passed 100% (36/36 PASS), and Group 14 passed 100% (46/46 PASS). Minimal regression suite passed with 877 PASS, 37 pre-existing failures (zero attributable to VIRC-ISS-0074). Compiler version was bumped to `2026.2.16` for `VIRC-ISS-0074` (and `2026.2.17` with `VIRC-ISS-0081`) and installed into `bin/virc`.

## 2. Source Issues

- `VIRC-ISS-0074`: Declaration groups depend on undocumented indentation instead of separators (S2/P1).

## 3. Source Plans

- `VIRC-PLN-0062`: Implement symbol-directed declaration group resolution and indentation independence.

## 4. Implementation Summary

1. **Removal of Column Indentation Boundary Checks & Top-Level Continuation Marking**:
   - `compiler/src/frontend/parser/stmt_control.vri`:
     - Removed `is_newline_block` and `tok.col <= kw_col` check that previously rejected keyword-on-own-line (`expected declaration indented after keyword`).
     - Removed continuation column check `if tok.col <= kw_col do break end`.
     - Replaced column checks with deterministic boundary tokens: reserved statement keywords (`arena`, `ensure`, `revert`, `throw`, `method`, `type`, `mut`, `precomp`, `print`, `async`, `wait`, etc.) and block delimiters (`end`, `eof`, `else`, `eif`).
     - Refined duplicate check to apply only to explicit typed / destructuring candidates (`fat_str_len(nxt_decl.name2) > 0 or nxt_decl.int_val == 16384`), allowing bare candidates (`name = expr`) to be disambiguated semantically without premature rejection.
     - Saved `name_tok.span_id` on `decl.span_id` alongside column tracking in `decl.int_val`.
   - `compiler/src/frontend/parser.vri`:
     - Marked continuation members (`vi > 0`) of top-level `AstType.VarDeclGroup` with `g_ch.op = OpType.Sub` when unwrapping into `prog.children`.

2. **Semantic Disambiguation, Source-Order Scope Walking, & Pass 7 `out` Parameter Traversal**:
   - `compiler/src/semantic/names/walk_decl.vri`: In `pass3_walk_decl`, bare candidates with accessible value symbols in the scope chain are classified as `AstType.Assign` (with `child.op = OpType.Sub` so downstream passes know the assignment originated as a bare declaration-group candidate).
   - To strictly uphold `VIR-SPC-0018` §5.1.1 Rule 8 ("Declaration xuất hiện muộn hơn trong source MUST NOT làm đổi phân loại của candidate trước đó chỉ vì implementation pre-register symbol"), symbols found in `scope 0` across all declaration kinds (`VarDecl`, `ConstDecl`, `FuncDef`, `EnumDef`, `EntityDef`) are checked against exact translation-unit source order (`sym_line > child.line` or `sym_line == child.line and sym_col > child_col`).
   - `compiler/src/semantic/symbols/walk.vri`: In `pass2_walk_node`, top-level continuation candidates (`node.op == OpType.Sub`) whose name is already registered in `scope 0` are converted to `AstType.Assign`, and `sym.ast_id` is recorded for all top-level declarations (`VarDecl`, `ConstDecl`, `FuncDef`, `EnumDef`, `EntityDef`).
   - `compiler/src/semantic/typecheck/walk_stmt.vri`: Prevented `pass6WalkAssign` from silently re-registering non-`Variable` bindings (`SymbolKind.Const`, `SymbolKind.Func`, `SymbolKind.Enum`, `SymbolKind.Entity`) as mutable locals when `node.op == OpType.Sub` or `scope_current_id(scopes) == 0`, ensuring `[E3003]` is reported terminally (§5.1.1 Rules 4 & 6).
   - `compiler/src/semantic/names/lookup.vri`, `compiler/src/semantic/names/walk.vri`, and `compiler/src/semantic/typecheck/index.vri`: Excluded `SymbolKind.Module` from suffix-matching value lookups so `module vir.rt.start` or `module vir.compiler.mc` never shadows local variable declarations (`start`, `mc`).
   - `compiler/src/semantic/cfa/out_params.vri`: Updated `pass7_check_stmt_outs` to traverse `AstType.VarDeclGroup` children just like `AstType.Block`, ensuring `out` parameter assignments following a local variable declaration on subsequent lines (such as `tests/strict_v2/param_groups_in_ref_out_e2e.vri`) are recognized as definite assignments.

3. **Compiler Source Conformance**:
   - With indentation independence, assignments to local variables on new lines immediately following `let` bindings in compiler sources are properly recognized under language scoping rules. Mutable local variables in compiler sources were explicitly annotated with `var`.

4. **Test Suite Integration**:
   - Created `tests/strict_v2/decl_group_unindented_e2e.vri`: tests unindented multiline `var`, `let`, `const`, and valid reassignment.
   - Created `tests/strict_v2/decl_group_unindented_const_reassign_rejected.vri`: verifies `[E3003]` is emitted on reassigning unindented `const`.
   - Created `tests/strict_v2/decl_group_unindented_let_reassign_rejected.vri`: verifies `[E3003]` is emitted on reassigning unindented `let`.
   - Created `tests/strict_v2/decl_group_later_global_source_order_rejected.vri`: verifies that a later global declaration on a subsequent line (`var later = 9`) does not turn an earlier declaration candidate into an assignment; reassigning `later = 3` is correctly rejected with `[E3003]`.
   - Created `tests/strict_v2/decl_group_same_line_later_global_source_order_rejected.vri`: verifies that a later global declaration on the exact same line (`...; end.; var later = 9`) does not turn an earlier declaration candidate into an assignment; reassigning `later = 3` is correctly rejected with `[E3003]` at `-O0` through `-O3`.
   - Registered all five tests in `run_tests.sh` under Group 5 for both `min` and full modes.

5. **Version Bump & Installation**:
   - Internal patch bump to `2026.2.16` for `VIRC-ISS-0074` (and `2026.2.17` with `VIRC-ISS-0081`).
   - Synchronized `compiler/generated/virc.vri`.
   - Installed verified fixed-point binary to `bin/virc`.

## 5. Changes by Component

### `compiler/src/frontend/parser/stmt_control.vri` & `compiler/src/frontend/parser.vri`
- **change**: Removed `tok.col <= kw_col` and `is_newline_block` checks in `parse_var_decl`. Added comprehensive statement keyword boundary tokens. Refined duplicate check. Updated `parse_var_decl_single` to write `name_tok.span_id` to `decl.span_id`. Marked top-level `VarDeclGroup` continuation members (`vi > 0`) with `OpType.Sub` in `parser.vri`.
- **reason**: Remove undocumented indentation constraints and preserve top-level continuation provenance; comply with `VIR-SPC-0017`/`0018` §5.1.1.
- **impact**: Declaration groups parse consistently across whitespace layouts at all scopes.

### `compiler/src/semantic/names/walk_decl.vri`, `compiler/src/semantic/symbols/walk.vri`, `compiler/src/semantic/typecheck/walk_stmt.vri`, & `compiler/src/semantic/cfa/out_params.vri`
- **change**: Disambiguate bare candidates with accessible value symbols into `AstType.Assign`, guarded by full translation-unit source-order line and column comparison (`sym_line > child.line` or `sym_line == child.line and sym_col > child_col`) against `scope 0` pre-registered symbols (`VarDecl`, `ConstDecl`, `FuncDef`, `EnumDef`, `EntityDef`). Enforce terminal `[E3003]` on reassigning non-variable bindings in `walk_stmt.vri`. Traverse `AstType.VarDeclGroup` in `pass7_check_stmt_outs` (`out_params.vri`).
- **reason**: Comply with `VIR-SPC-0018` §5.1.1 Rules 1–8 and preserve Pass 7 `out` parameter definite-assignment tracking inside `VarDeclGroup`.
- **impact**: Correct AST nodes produced for semantic analysis, CFA, and codegen; Group 5 (51/51 PASS) and Group 14 (46/46 PASS) pass 100%.

### Compiler Source Conformance Modules
- **modules**: `compiler/src/frontend/lexer/strings.vri`, `compiler/src/frontend/parser/stmt_decl/aggregate_def.vri`, `compiler/src/frontend/parser/stmt_decl/func_def.vri`, `compiler/src/frontend/parser/stmt_decl/modifiers.vri`, `compiler/src/frontend/parser/declarations.vri`, `compiler/src/lower/ast_to_mir/builder.vri`, `compiler/src/lower/ast_to_mir/context.vri`, `compiler/src/ir/lir/lir_liveness.vri`, `compiler/src/ir/lir/lir_regalloc_color.vri`, `compiler/src/lower/lir_codegen_x86.vri`, `compiler/src/lower/lir_codegen_wasm.vri`.
- **change**: Explicitly declared `var` for mutable local variables that follow `let` bindings on new lines, preserved `span_id` across declaration AST nodes, and handled top-level `AstType.Assign` in `set_global_prog_ast`.
- **reason**: Language conformance with indentation-independent declaration groups and source-order span tracking.
- **impact**: Compiler builds cleanly under Stage 2 and Stage 3 with zero semantic errors.

### `tests/strict_v2/` & `run_tests.sh`
- **change**: Created `decl_group_unindented_e2e.vri`, `decl_group_unindented_const_reassign_rejected.vri`, `decl_group_unindented_let_reassign_rejected.vri`, `decl_group_later_global_source_order_rejected.vri`, and `decl_group_same_line_later_global_source_order_rejected.vri`; added them to Group 5.
- **reason**: Persistent regression coverage for VIRC-ISS-0074 across multiline and same-line layouts.
- **impact**: Automated verification in CI and local test runs.

## 6. Deviations from Plan

None. The implementation strictly adheres to `VIRC-PLN-0062`.

## 7. Verification

### Group 5 Test Suite (Biến & Hằng số - var, let, const, Scoping) & Group 14 Test Suite (Tham số - in, ref, out)

- Command: `./run_tests.sh 5` and `./run_tests.sh 14`
- Result:
  - Group 5: **51/51 PASS (100% PASS, 0 FAIL)**.
  - Group 14: **46/46 PASS (100% PASS, 0 FAIL)** (including `tests/strict_v2/param_groups_in_ref_out_e2e.vri`).
- Coverage includes:
  - `tests/strict_v2/decl_group_positive_e2e.vri` (PASS)
  - `tests/strict_v2/decl_group_unindented_e2e.vri` (PASS)
  - `tests/strict_v2/decl_group_structural_oracle_e2e.vri` (PASS)
  - `tests/strict_v2/decl_group_semicolon_call_e2e.vri` (PASS)
  - `tests/strict_v2/decl_group_semicolon_destruct_long_e2e.vri` (PASS)
  - Negative reject tests: comma rejection, let reassignment rejection, const reassignment rejection, unindented let/const reassignment rejection (`[E3003]`), multiline source-order later global reassignment rejection (`[E3003]`), same-line source-order later global reassignment rejection (`[E3003]`), type mismatch rejection, duplicate name rejection, use-before-decl rejection.

### Minimal Test Suite Analysis (`./run_tests.sh min`)

- Total tests: 914 tests.
- Result: **877 PASS, 37 FAIL**.
- Group 5 in `min`: **16/16 PASS (100% PASS)**.
- Group 6 in `min`: **4/4 PASS (100% PASS; 36/36 PASS in full Group 6)**.
- Group 14 in `min`: **10/10 PASS (100% PASS; 46/46 PASS in full Group 14)**.
- **Classification of the 37 pre-existing failures (zero attributable to VIRC-ISS-0074)**:
  1. **§3 Module System (2 failures)**:
     - Group 3 standalone re-run is **88/90 PASS** (and 85/87 PASS in `min`). All ISS-0078 cases (`test_imported_closure_selective_positive.vri`, `test_imported_closure_whole_positive.vri`, `test_imported_closure_alias_positive.vri`, etc.) PASS.
     - The 2 failures in Group 3 are:
       - `[FAIL-CONTRACT] backend ownership manifest schema or convergence gate invariants` (backend convergence gate)
       - `[FAIL] native compiler project ingestion` (compiler self-ingestion contract)
       - Neither failure is related to ISS-0078 or VIRC-ISS-0074.
  2. **§26 AI & Machine Learning (29 failures)**:
     - Pre-existing quantized tensor, autograd reverse-mode, and SIMD FMA operations in Group 26 awaiting hardware kernel completion.
  3. **§27 System Intrinsics (4 failures)**:
     - Pre-existing native memory allocation bounds and contract tests in Group 27.
  4. **§28 Multilingual & Virgex (2 failures)**:
     - Pre-existing Virgex token consumption and filter selection contract failures in Group 28.
  - **Summary**: All 37 failures belong to known, pre-existing issues across §3, §26, §27, §28. Nhóm 5 (§5), Nhóm 6 (§6), and Nhóm 14 (§14) achieved 100% PASS with 0 failures and 0 regressions.

### Self-Hosted Fixed-Point Binary Convergence

- Stage 2 build: `bin/virc compiler/generated/virc.vri -o /private/tmp/virc_stage2` (4,624,360 bytes machine code, 5,220,463 bytes Mach-O binary).
- Stage 3 build: `/private/tmp/virc_stage2 --sysroot /Users/gengyang/Vir-3.0 compiler/generated/virc.vri -o /private/tmp/virc_stage3` (4,624,360 bytes machine code, 5,220,463 bytes Mach-O binary).
- Parity check: `cmp /private/tmp/virc_stage2 /private/tmp/virc_stage3` returned 0 (exact byte-for-byte binary identity).
- Installed: `cp /private/tmp/virc_stage3 bin/virc`.
- Binary version check: `./bin/virc --version` -> `2026.2.17 (self-hosted)`.

## 8. Acceptance Criteria

| Criterion | Status | Evidence |
|---|---|---|
| `VIR-ISS-0020` resolved via approved language plan and bilingual spec | SATISFIED | Closed in `VIR-SPC-0017`/`0018` §5.1.1 v3.7.0 |
| Linked compiler plan consumes normative rule | SATISFIED | `VIRC-PLN-0062` completed and verified |
| Canonical spec distinguishes newline declaration from reassignment | SATISFIED | `VIR-SPC-0018` §5.1.1 |
| `var a = 10 \n b = 20` parsed as single declaration group without indentation | SATISFIED | `tests/strict_v2/decl_group_unindented_e2e.vri` PASS |
| Keyword-on-own-line accepted without indentation error | SATISFIED | `tests/strict_v2/decl_group_unindented_e2e.vri` PASS |
| Reindenting code does not alter AST, mutability, or diagnostics | SATISFIED | Indented and unindented const/let reassignment both reject with `[E3003]` |
| Multiline source-order rule (§5.1.1 Rule 8) prevents later globals altering candidate | SATISFIED | `tests/strict_v2/decl_group_later_global_source_order_rejected.vri` PASS-REJECT (`[E3003]`) |
| Same-line source-order rule (§5.1.1 Rule 8) prevents later globals altering candidate | SATISFIED | `tests/strict_v2/decl_group_same_line_later_global_source_order_rejected.vri` PASS-REJECT (`[E3003]`) |
| Equivalent coverage for `var`, `let`, `const` across scopes | SATISFIED | Group 5 suite 51/51 PASS; Group 14 suite 46/46 PASS |
| §5.4 reassignment remains valid without absorption | SATISFIED | `tests/strict_v2/decl_group_unindented_e2e.vri` line 32 (`v = v + 10`) PASS |
| Accessible symbols select assignment; unknown inherit kind | SATISFIED | Verified by symbol-directed resolution in Pass 2 and Pass 3 |
| Same-line grouped declarations require `;` | SATISFIED | `tests/strict_v2/decl_group_comma_rejected.vri` PASS-REJECT |
| Stage 2 == Stage 3 fixed point convergence | SATISFIED | `cmp` exit 0 on 4,624,360-byte machine-code (5,220,463-byte Mach-O) binaries |
| Version bumped and binary installed | SATISFIED | `./bin/virc --version` reports `2026.2.17 (self-hosted)` |

## 9. Known Limitations

None for declaration groups and separator parsing.

## 10. Remaining Work

None for `VIRC-ISS-0074`.

## 11. Conclusion

All acceptance criteria are satisfied. `VIRC-ISS-0074` is verified, fixed, and closed.

**STATUS: READY_FOR_CLOSE**

## 12. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0074_declaration_groups_depend_on_undocumented_indentation_instead_of_separators.md`
- `papers/VIRC/plans/VIRC-PLN-0062_implement_symbol_directed_declaration_group_resolution_and_indentation_independence.md`
- `papers/VIR/issues/VIR-ISS-0020_declaration_groups_reassignment_disambiguation_and_indentation_independence.md`
- `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-17 | Authored initial verification report, confirmed fixed-point parity, classified 38 test suite failures, and verified 49/49 Group 5 test pass. Marked ACCEPTED. |
| 2026-10-18 | Completed multiline and same-line source-order candidate disambiguation (§5.1.1 Rule 8) across all declaration kinds, top-level `VarDeclGroup` continuation disambiguation, terminal `[E3003]` enforcement on outer-scope bindings, `SymbolKind.Module` suffix exclusion, and `VarDeclGroup` traversal in `cfa/out_params.vri` (restoring Group 14 to 46/46 PASS). Verified Group 5 51/51 PASS, `./run_tests.sh min` 877 PASS / 37 pre-existing failures, and Stage 2 == Stage 3 fixed-point parity (4,624,360 bytes machine code). |
| 2026-10-26 | Resolved parameter-block newline continuation defect in `func_def.vri` and `type_expr.vri` where a keyword on its own line (`let\n`, `var\n`, `const\n`, `loop\n`, `out\n`) following parameter blocks (`in`/`ref`/`out`) was misidentified as an untyped parameter member due to unhandled newline continuation in `is_name_token`. Guarded parameter group continuation with `not is_reserved_keyword()`, filtered reserved keywords in `tok_cur`, `is_end_of_group`, `is_orphan_param`, and `is_param_group_out`. Added `tests/strict_v2/decl_group_param_block_e2e.vri`. Verified Stage 2 == Stage 3 100% byte-for-byte binary convergence (5,557,204 bytes machine code), passed Group 5 (51/51 PASS), Group 14 (46/46 PASS), Group 6 (36/36 PASS), and minimal regression suite (946/946 PASS, 100% green). Accepted and closed VIRC-ISS-0074. |
