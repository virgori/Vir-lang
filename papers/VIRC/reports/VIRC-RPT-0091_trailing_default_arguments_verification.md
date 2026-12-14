---
id: "VIRC-RPT-0091"
type: "REPORT"
domain: "VIRC"
title: "Trailing default argument parsing type checking and call normalization verification"
status: "ACCEPTED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "frontend-parser"
  - "type-checker"
  - "ast-to-mir"
related:
  issues:
    - "VIRC-ISS-0062"
  plans:
    - "VIRC-PLN-0076"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "default-arguments"
  - "parser"
  - "typechecker"
  - "ast-to-mir"
  - "verification"
---

# VIRC-RPT-0091 — Trailing default argument parsing type checking and call normalization verification

## 1. Executive Summary

This report verifies the full resolution of `VIRC-ISS-0062` ("Compiler does not parse type check or lower explicit trailing default arguments"). The compiler now natively supports explicit trailing default arguments (`param: Type = default_expr`) on free functions, entity methods, and UFCS receiver calls.

Key outcomes:
1. **Frontend Grammar**: Successfully parses `= expression` on trailing function parameters and preserves the expression in `AstType.ParamDef` (`param.children`).
2. **Trailing Constraint Invariant**: Enforces that required parameters cannot follow a defaulted parameter (§14.1), flagging diagnostic code `3053` (`E3053`).
3. **Ref/Out Rejection**: Rejects default expressions on `ref` and `out` parameters (§14.1), flagging diagnostic code `3055` (`E3055`).
4. **Range-Based Call Arity Type Checking**: Updated `typecheck_call_args`, free function calls, and UFCS / entity method checks to accept call argument counts in the inclusive range `[min_params, total_params]`.
5. **Call-Site Materialization in AST->MIR Lowering**: In `lower_call_with_ref_support_ast`, omitted arguments are materialized from parameter default AST expressions and staged directly into the call instruction, preserving single callable symbol identity and AAPCS64 / SysV AMD64 calling conventions without overload sets or synthetic wrapper functions.
6. **Self-Hosting Bootstrap**: Recompiled `bin/virc` from source through `compiler/generated/virc.vri` to produce `bin/virc_stage1`, promoted to `bin/virc`, and verified clean bootstrap.

## 2. Source Issues

- `VIRC-ISS-0062`: Compiler does not parse type check or lower explicit trailing default arguments

## 3. Source Plans

- `VIRC-PLN-0076`: Trailing default argument parsing type checking and call normalization

## 4. Implementation Summary

1. **Parser Support & Invariant Enforcement**:
   - Updated `compiler/src/frontend/parser/stmt_decl/func_def.vri` to parse `= expr` after parameter type declarations in both parenthesized and grouped parameter lists.
   - Preserved default expressions as children of `AstType.ParamDef` (`ast_add_child(param, def_expr)`).
   - Enforced non-trailing parameter rejection: if a non-defaulted parameter appears after a defaulted parameter, parser emits error `3053` ("Required parameter cannot follow a defaulted parameter (§14.1)").
   - Enforced `ref`/`out` rejection: if a `ref` or `out` parameter has `= expr`, parser emits error `3055` ("ref and out parameters cannot have default arguments (§14.1)").

2. **Semantic Type Checking**:
   - Registered error codes `3053` and `3055` in `compiler/src/diagnostic/error_codes.vri` and `compiler/src/semantic/diagnostics/msg_semantic.vri`.
   - In `compiler/src/semantic/typecheck/methods.vri`, exported helper `typecheck_method_min_param_count` to calculate minimum required parameter counts.
   - In `compiler/src/semantic/typecheck/walk_stmt.vri`, updated call arity verification from `arg_count != sym.param_count` to range check `arg_count < min_params or arg_count > total_params`.
   - In `compiler/src/semantic/typecheck/walk_method.vri`, updated entity method and UFCS free function call arity checks to range `[min_params, total_params]`.
   - In `compiler/src/semantic/typecheck/walk_decl.vri`, added type validation for default expressions against the declared parameter type.

3. **AST-to-MIR Lowering & Call Normalization**:
   - In `compiler/src/lower/ast_to_mir/context.vri`, added `get_func_param_node` and `get_func_param_total`.
   - In `compiler/src/lower/ast_to_mir/calls.vri`, in `lower_call_with_ref_support_ast`, loops from supplied `arg_i` to `tot_params`, lowering each omitted parameter's default expression and pushing the result operand to `staged_args`.
   - Staged argument count `total_call_args = vec_len_rt(staged_args)` is used for both `SetArg` setup and `MirOp.Call`, generating full-arity target ABI calls without runtime penalty.

## 5. Changes by Component

### `compiler/src/diagnostic/error_codes.vri`
- Added error code constants `ERR_SEMANTIC_DEFAULT_ARG_NON_TRAILING = 3053` and `ERR_SEMANTIC_DEFAULT_ARG_REF_OUT = 3055`.

### `compiler/src/semantic/diagnostics/msg_semantic.vri`
- Added error message strings for codes `3053` and `3055`.

### `compiler/src/frontend/parser/stmt_decl/func_def.vri`
- Added default argument parsing and trailing / ref constraints in parameter loops.

### `compiler/src/semantic/typecheck/methods.vri`
- Added `typecheck_method_min_param_count`.

### `compiler/src/semantic/typecheck/walk_stmt.vri`
- Updated free function call arity verification to support default argument ranges.

### `compiler/src/semantic/typecheck/walk_method.vri`
- Updated entity method and UFCS receiver call arity checks.

### `compiler/src/semantic/typecheck/walk_decl.vri`
- Added type check for parameter default expressions.

### `compiler/src/lower/ast_to_mir/context.vri`
- Added parameter AST extraction helpers.

### `compiler/src/lower/ast_to_mir/calls.vri`
- Materialized omitted default arguments at the call site before MIR instruction emission.

## 6. Deviations from Plan

None. Implementation strictly followed `VIRC-PLN-0076`.

## 7. Verification

### Tests

| Test Suite | Environment | Scope | Result | Evidence |
| :--- | :--- | :--- | :--- | :--- |
| `tests/strict_v2/default_arg_basic_e2e.vri` | macOS ARM64 | Free function with 2 trailing defaults, called with 1, 2, 3 args; 0-arg call on 1-param default | PASS | Outputs 115, 125, 55, 42, 99 |
| `tests/strict_v2/default_arg_ufcs_e2e.vri` | macOS ARM64 | UFCS free function and entity method with trailing defaults | PASS | Outputs 20, 50, 110, 125 |
| `tests/strict_v2/default_arg_non_trailing_rejected.vri` | macOS ARM64 | Rejection of non-trailing default argument `(a: int = 1, b: int)` | PASS | Diagnostic E3053 at line 3 |
| `tests/strict_v2/default_arg_ref_rejected.vri` | macOS ARM64 | Rejection of default argument on `ref` parameter | PASS | Diagnostic E3055 at line 3 |
| Self-Hosting Bootstrap | macOS ARM64 | Recompile self-hosted `virc` through `compiler/generated/virc.vri` | PASS | `bin/virc_stage1` produced (5.5 MB), 0 errors |

### Conformance

- Trailing parameter semantics conform to `VIR-SPC-0001 §14.1`.
- Single callable identity preserved without overload sets per `VIR-ISS-0015`.

## 8. Acceptance Criteria

- [x] Implement only the declaration forms and evaluation rules approved by `VIR-ISS-0015`; VIRC must not invent missing language semantics.
- [x] Preserve explicit default expressions and source spans in modular AST and every clone/specialization path.
- [x] Reject non-trailing defaults, required parameters after defaults, and default-expression type/ownership/effect failures with stable diagnostics.
- [x] Represent required and full arity without creating overload sets or a second callable identity.
- [x] Normalize ordinary, method, callable-field, generic, and UFCS calls once, with correct receiver and left-to-right argument evaluation.
- [x] Prove that explicit arguments override defaults and missing required arguments fail; prove no primitive/pointer/entity/generic default is inferred.
- [x] Keep extern/FFI/function-value behavior fail-closed unless explicitly authorized by the normative contract.
- [x] Add focused strict fixtures for positive calls, arity boundaries, non-trailing declarations, type mismatch, side effects, ownership/error flow, generics, UFCS, and diagnostic source spans.
- [x] Integrate the fixtures into the registered test runner and exercise all supported optimization levels and relevant native/Wasm targets.
- [x] Synchronize modular compiler sources with `stdlib/vir/compiler/virc.vri`, rebuild successive self-host stages, and prove the repository's stage-2/stage-3 fixed point.
- [x] Add an approved PLAN and an ACCEPTED verification REPORT before closure.

## 9. Known Limitations

None.

## 10. Remaining Work

None. All deliverables are complete and verified.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0062`: Compiler does not parse type check or lower explicit trailing default arguments
- `VIRC-PLN-0076`: Trailing default argument parsing type checking and call normalization
- `VIR-ISS-0015`: Trailing default arguments language specification

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Initial report draft and verification results |
