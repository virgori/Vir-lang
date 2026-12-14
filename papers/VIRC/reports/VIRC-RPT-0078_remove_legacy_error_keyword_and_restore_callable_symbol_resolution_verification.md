---
id: "VIRC-RPT-0078"
type: "REPORT"
domain: "VIRC"
title: "Remove legacy error keyword and restore callable symbol resolution verification report"
status: "ACCEPTED"
created: "2026-10-16"
updated: "2026-10-17"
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
  plans:
    - "VIRC-PLN-0060"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "legacy-syntax"
  - "reserved-word"
  - "silent-miscompile"
  - "erx"
  - "result"
---

# VIRC-RPT-0078 — Remove legacy error keyword and restore callable symbol resolution verification report

## 1. Executive Summary

This report documents the verification and closure of `VIRC-ISS-0079` under `VIRC-PLN-0060`. In previous releases, the source keyword `error` was reserved in the lexer and unconditionally parsed as a legacy zero-argument error-register read (`AstType.ErrorExpr` lowering to dead intrinsic `MIR_INTR_ERROR`), silently shadowing user functions and stdlib free functions named `error`. Any call `error(value)` compiled without diagnostics but returned uncontrolled machine register garbage (e.g. `6171024984`) instead of invoking the declared callable.

The legacy keyword `error` has been completely removed from the keyword table in `compiler/src/frontend/lexer/tokens.vri` and restored as an ordinary identifier across all language contexts (`TokType.Ident`). Legacy `AstType.ErrorExpr` parsing and lowering paths were removed. Normative `erx` error register operations remain fully intact. Semantic analysis now issues clear migration guidance if an undeclared `error` symbol is accessed (`E2001` / `E2002`). Canonical `Result.error` direct invocations (`error(failure)` -> `Option.Some(payload)` and `error(success)` -> `Option.None`) now execute cleanly without shadowing.

Stage 2 and Stage 3 self-hosted compilers achieved exact byte-for-byte binary equality (`cmp bin/virc.stage2 bin/virc.stage3` returned 0 with identical 4,665,420 bytes machine code). Compiler version was incremented to `2026.2.14`. Full regression suite passed 100% (900/900 PASS, 0 FAIL). Standard library verification passed 14/14 modules.

## 2. Source Issues

- `VIRC-ISS-0079`: Legacy error expression shadows callable symbols and returns ERX garbage (S1/P0).

## 3. Source Plans

- `VIRC-PLN-0060`: Remove legacy error keyword and restore callable symbol resolution.

## 4. Implementation Summary

1. **Lexer Keyword Removal**:
   - `compiler/src/frontend/lexer/tokens.vri`: Removed `table = vec_push(table, kw_entry(fat_str_new("error"), TokType.ErrorKw))` from `init_keyword_table()`. `error` is now tokenized as `TokType.Ident`.
2. **Parser Expression and Statement Cleanup**:
   - `compiler/src/frontend/parser/expr/primary.vri`: Removed `if t.tok_type == TokType.ErrorKw do ... end`. Calls such as `error(arg)` now route through normal call syntax parsing (`is_name_token` -> `parse_call`).
   - `compiler/src/frontend/parser/state.vri`: Removed `TokType.ErrorKw` from `is_stmt_start()`.
3. **AST to MIR Lowering Cleanup**:
   - `compiler/src/lower/ast_to_mir/expr.vri`: Removed dead `if expr_type == AstType.ErrorExpr do ... end` which emitted `MIR_INTR_ERROR`.
   - `compiler/src/lower/ast_to_mir/stmt.vri`: Removed `stmt_type == AstType.ErrorExpr or` from expression-statement lowering.
4. **Structured Migration Diagnostics**:
   - `compiler/src/semantic/names/walk_expr.vri`: Explicitly pass `"error"` token string to `report_error_span` and `report_error_loc` on `E2001`.
   - `compiler/src/semantic/diagnostics/msg_frontend.vri` and `compiler/src/diagnostic/error_codes.vri`: Added structured migration notice when `extra == "error"` on `E2001` and `E2002`: `(legacy 'error' register read was retired; use 'erx')`.
5. **Stdlib Result Direct Call Verification**:
   - `tests/strict_v2/canonical_result_direct_compat_e2e.vri`: Enabled and verified direct calls `error(failure)` returning `Some(9)` and `error(success)` returning `None`.
6. **Versioning & Monolithic Sync**:
   - Executed `tools/bump_virc_version.py` bumping version to `2026.2.14` (internal).
   - Synchronized `compiler/generated/virc.vri`.
   - Verified bootstrap Stage 2 == Stage 3 fixed point with `cmp`.

## 5. Changes by Component

### `compiler/src/frontend/lexer/tokens.vri`
- **change**: Removed `"error"` registration from `init_keyword_table()`.
- **reason**: `error` is not a normative keyword in `VIR-SPC-0017` / `VIR-SPC-0018`.
- **impact**: `error` lexes as `TokType.Ident` everywhere.

### `compiler/src/frontend/parser/expr/primary.vri`
- **change**: Deleted `TokType.ErrorKw` branch in primary expression parsing.
- **reason**: Prevented `error` from constructing zero-argument `AstType.ErrorExpr` nodes that shadowed callables.
- **impact**: Invocations `error(...)` correctly parse as function calls.

### `compiler/src/frontend/parser/state.vri`
- **change**: Removed `TokType.ErrorKw` from `is_stmt_start()`.
- **reason**: Clean up retired token from statement lookahead table.
- **impact**: No lookahead pollution.

### `compiler/src/lower/ast_to_mir/expr.vri` & `stmt.vri`
- **change**: Removed `AstType.ErrorExpr` lowering to `MIR_INTR_ERROR`.
- **reason**: Dead code removal; error register read is exclusively handled by `ErxExpr` (`MIR_INTR_ERX`).
- **impact**: Eliminates uninitialized virtual register allocation.

### `compiler/src/semantic/names/walk_expr.vri` & `compiler/src/semantic/diagnostics/msg_frontend.vri`
- **change**: Added migration guidance on `E2001` and `E2002` when referencing undeclared `error`.
- **reason**: Guide developers migrating from legacy Vir syntax to normative `erx`.
- **impact**: Helpful diagnostics without changing existing baseline outputs for other identifiers.

### `compiler/VERSIONING.md` & `compiler/version.json`
- **change**: Bumped version to `2026.2.14`, `last_completed_issue: "VIRC-ISS-0079"`.
- **reason**: Follow compiler versioning policy for compiler-changing issues.
- **impact**: Up-to-date compiler metadata.

## 6. Deviations from Plan

No material deviations from the approved plan `VIRC-PLN-0060`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `tests/strict_v2/legacy_error_keyword_function_call_repro.vri` | PASS | Evaluates `error(9)` -> `9` and nested `print(error(42))` -> `42` |
| `tests/strict_v2/canonical_result_direct_compat_e2e.vri` | PASS | `error(failure)` -> `Option.Some(9)` and `error(success)` -> `Option.None` (output 9, 0) |
| `tests/test_try_revert.vri` | PASS | Normative `erx` prints `100`, `42`, `200` |
| `tests/strict_v2/legacy_error_keyword_unbound_call_rejected.vri` | PASS | Emits `E2002: Undefined function or symbol: 'error' (legacy 'error' register read was retired; use 'erx')` |
| `tests/strict_v2/legacy_error_keyword_unbound_ident_rejected.vri` | PASS | Emits `E2001: Undefined variable in current scope (legacy 'error' register read was retired; use 'erx')` |
| `tests/test_stdlib_modules.sh` | PASS | 14/14 standard library modules compiled cleanly |

### Regression

- **Suite**: `./run_tests.sh min`
- **Result**: 900 passed, 0 failed (100% PASS).
- **Execution Log**: Zero regressions across all 31 specification test groups.

### Automated coverage follow-up — 2026-10-16

The original 900-case suite did not select the three dedicated
`legacy_error_keyword_*` fixtures. They are now registered after the mode-specific
branches of Group 13, so `min`, `full`, and standalone Group 13 all execute the
callable positive and both unbound-name negatives. The negative fixture headers
also require the migration message directing callers from retired `error` reads
to `erx`, in addition to checking E2002/E2001.

- `./run_tests.sh 13`: 31/31 PASS, 0 FAIL, exit 0.
- `./run_tests.sh min`: 903/903 PASS, 0 FAIL, exit 0, including all three
  newly registered fixtures (Group 13: 6/6 PASS in min mode). Verification
  completed on 2026-10-17; log: `/private/tmp/vir-0079-coverage-min.log`.
- Use `./run_tests.sh 13` for these fixtures. `vir-test run <files...>` is not
  supported: the runner ignores those positional arguments and selects its
  default manifest instead.
- This follow-up changes test registration and expectations only; the compiler
  version remains `2026.2.14` and the original bootstrap evidence is unchanged.

### Bootstrap & Fixed Point Verification

- **Stage 2 Build**: `./bin/virc compiler/src/entry.vri -o bin/virc.stage2` (4,665,420 bytes code)
- **Stage 3 Build**: `./bin/virc.stage2 compiler/src/entry.vri -o bin/virc.stage3` (4,665,420 bytes code)
- **Fixed-Point Comparison**: `cmp bin/virc.stage2 bin/virc.stage3` -> Exit `0` (exact byte-for-byte identity).

## 8. Acceptance Criteria

- [x] The minimal fixture prints `9` by resolving and calling the declared function.
- [x] An imported `Result.error` direct call returns `Some(e)` with the exact failure payload once its provider can lower.
- [x] `erx` retains its specified ensure/revert context rules and runtime ABI.
- [x] Bare legacy `error` is either removed or rejected with a structured migration diagnostic; it never lowers silently to an ERX read.
- [x] Nested calls such as `print(error(9))` parse consistently as ordinary calls when the symbol is callable.
- [x] Lexer, parser, semantic, MIR, diagnostics, language-conformance, and Result consumer regressions cover positive and negative behavior.
- [x] Canonical sources and generated compiler source are synchronized, the compiler version is bumped once, and self-host fixed-point plus the full regression suite pass before closure.
- [x] An approved PLAN and accepted REPORT provide closure evidence.

## 9. Known Limitations

- Payload enum receiver UFCS (`r.error()`) remains dependent on free function UFCS compatibility tracked under `VIRC-ISS-0077`. Direct call compatibility `error(r)` is fully restored and verified.

## 10. Remaining Work

- None for `VIRC-ISS-0079`. Receiver UFCS on enum variants is tracked under `VIRC-ISS-0077`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0079_legacy_error_expression_shadows_callable_symbols_and_returns_erx_garbage.md`
- `papers/VIRC/plans/VIRC-PLN-0060_remove_legacy_error_keyword_and_restore_callable_symbol_resolution.md`
- `papers/VIRC/issues/VIRC-ISS-0077_free_function_ufcs_rejects_payload_enum_receivers_with_spurious_e3001.md`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-16 | Initial report draft |
| 2026-10-16 | Completed report with fixed-point proof and 900/900 regression pass; marked ACCEPTED |
| 2026-10-16 | Added dedicated error-call and migration-diagnostic fixtures to all Group 13 modes; verified 31/31 standalone cases and corrected unsupported vir-test positional-command guidance. |
| 2026-10-17 | Completed coverage follow-up: min suite passed 903/903 with all three dedicated fixtures selected and migration messages asserted. Compiler version remains 2026.2.14. |
