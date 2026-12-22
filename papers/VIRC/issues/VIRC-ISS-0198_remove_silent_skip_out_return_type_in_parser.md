---
id: "VIRC-ISS-0198"
type: "ISSUE"
domain: "VIRC"
title: "Parser silently discards legacy out(TYPE)/out TYPE return annotations via skip_out_return_type without typechecking or diagnostics"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/src/frontend/parser"
related:
  issues: []
  plans:
    - "VIRC-PLN-0175"
  reports:
    - "VIRC-RPT-0206"
supersedes: null
superseded_by: null
tags:
  - "parser"
  - "diagnostics"
  - "syntax"
  - "fail-closed"
---

# VIRC-ISS-0198 — Parser silently discards legacy out(TYPE)/out TYPE return annotations via skip_out_return_type without typechecking or diagnostics

## 1. Summary

In `compiler/src/frontend/parser/stmt_decl/func_def.vri:253`, `parse_func_def_mode` calls `skip_out_return_type(p2)`, which consumes `out(TYPE)` or `out TYPE` on function headers and discards it without storing the return type in `fn_node.name2` or emitting a diagnostic. A user who writes `func f(x: int) out int:` gets zero type checking on the declared return type and no error.

## 2. Context

Canonical Vir function headers use `func name[(params)] [-> retType]:` (with `fn_node.name2` populated and type-checked by Pass 6). Silently skipping `out(TYPE)` / `out TYPE` creates a trap where developers believe their return type is enforced when it is actually ignored.

## 3. Expected Behavior

Either remove `skip_out_return_type` entirely or emit a clear compile-time error directing the author to use `-> Type` on the function header (or `out` parameter groups inside the function body). Never silently discard a return type annotation.

## 4. Actual Behavior

`skip_out_return_type(p2)` consumes tokens and drops the type silently.

## 5. Reproduction

Inspect `compiler/src/frontend/parser/stmt_decl/func_def.vri:253` and `compiler/src/frontend/parser/stmt_decl/type_expr.vri:189`, or compile `func f() out string: out 123 end.` (succeeds despite mismatched return type).

## 6. Evidence

- `compiler/src/frontend/parser/stmt_decl/func_def.vri:253`: `p2 = skip_out_return_type(p2)`
- `compiler/src/frontend/parser/stmt_decl/type_expr.vri:189`: `# Skip optional out(TYPE) / out TYPE return annotation (§6).`

## 7. Scope

- `compiler/src/frontend/parser/stmt_decl/func_def.vri`
- `compiler/src/frontend/parser/stmt_decl/type_expr.vri`
- Any legacy test fixtures/stdlib files still using `out(TYPE)` / `out TYPE` on function headers (migrate to `-> Type`).

## 8. Impact

Prevents silent type-checking bypass on function return annotations and keeps function signature parsing strictly fail-closed.

## 9. Preliminary Analysis

Audit all occurrences of `out(` / `out <Type>` on `func` headers across `compiler/`, `stdlib/`, and `tests/`, migrate any remaining legacy uses to `-> Type`, and replace `skip_out_return_type` with a diagnostic error.

## 10. Acceptance Criteria

- [ ] No function header return annotation is silently discarded by the parser.
- [ ] Writing `out(TYPE)` or `out TYPE` on a `func` header produces a clear diagnostic pointing to `-> Type`.
- [ ] 3-stage self-host bootstrap and full `vir-test` suite pass with 0 regressions.

## 11. Related Papers

- None yet.

## 12. Revision History

- 2026-12-22: Opened from `func_def.vri` parser audit.
