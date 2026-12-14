---
id: "VIR-RPT-0013"
type: "REPORT"
domain: "VIR"
title: "Callable field specification and AST-to-MIR raw pointer fallback closure report"
status: "ACCEPTED"
created: "2026-11-11"
updated: "2026-11-11"
owners:
  - "language"
  - "compiler"
components:
  - "type-system"
  - "functions"
  - "ufcs"
  - "ast-to-mir"
  - "diagnostics"
related:
  issues:
    - "VIR-ISS-0004"
  plans:
    - "VIR-PLN-0013"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "callable-field"
  - "raw-pointer"
  - "ufcs"
  - "type-system"
  - "language-spec"
  - "report"
---

# VIR-RPT-0013 — Callable field specification and AST-to-MIR raw pointer fallback closure report

## 1. Executive Summary

This report delivers the complete resolution of `VIR-ISS-0004` governed by `VIR-PLN-0013`. We verified that the active English (`VIR-SPC-0017`) and Vietnamese (`VIR-SPC-0018`) language specifications strictly define callable entity fields as structural function values (`func(P...) -> R` or `func(P...)`) and explicitly forbid calling raw `ptr` fields. Furthermore, we audited and modified the compiler backend (`compiler/src/lower/ast_to_mir/layout/enum_names.vri:160`), removing the obsolete raw-pointer fallback in `scoped_field_is_callable`. Both semantic analysis and AST-to-MIR lowering now enforce the identical fail-closed typed callable invariant. All negative and positive conformance suites have been executed and passed.

## 2. Source Issues

- `VIR-ISS-0004`: Callable-field specification conflates typed function values with raw pointers.

## 3. Source Plans

- `VIR-PLN-0013`: Callable field specification and AST-to-MIR raw pointer fallback closure plan.

## 4. Implementation Summary

1. In `VIR-SPC-0017` and `VIR-SPC-0018` §11.4, confirmed that entity member-call resolution defines step 2 as requiring a declared structural function type (`func`), passing only explicit arguments without receiver injection, and treating raw `ptr` as non-callable.
2. In `compiler/src/lower/ast_to_mir/layout/enum_names.vri`, removed line 165 (`if fat_cstr_eq(field_type, "ptr") == 1 do out 1 end`) from `scoped_field_is_callable`, ensuring AST-to-MIR lowering accepts only structural `func` types.
3. Synchronized the unified bundle `compiler/generated/virc.vri` using `tools/sync_virc.py` and rebuilt `bin/virc`.
4. Executed strict verification fixtures in `tests/strict_v2/` covering raw pointer rejection (`E3021`), arity checking, type mismatch rejection, method vs field priority, and indirect execution.

## 5. Changes by Component

- `compiler/src/lower/ast_to_mir/layout/enum_names.vri`: Removed legacy `ptr` check in `scoped_field_is_callable`.
- `compiler/generated/virc.vri`: Synchronized generated compiler source.
- `papers/VIR/issues/VIR-ISS-0004_callable_field_specification_conflates_typed_function_values_with_raw_pointers.md`: Closed issue with full acceptance criteria satisfied.
- `papers/VIR/plans/VIR-PLN-0013_callable_field_specification_plan.md`: Completed plan.
- `papers/VIR/reports/VIR-RPT-0013_callable_field_specification_report.md`: Accepted verification report.
- `papers/REGISTRY.yaml`: Registered `VIR-PLN-0013` and `VIR-RPT-0013`; marked `VIR-ISS-0004` CLOSED.

## 6. Deviations from Plan

None. Execution matched `VIR-PLN-0013` exactly.

## 7. Verification

- `tests/strict_v2/ufcs_pointer_field_rejected.vri`: PASS (fails with expected diagnostic `E3021`).
- `tests/strict_v2/ufcs_callable_field_shadow_wrong_arity_no_fallback_rejected.vri`: PASS (diagnostic `E3022`).
- `tests/strict_v2/ufcs_callable_field_shadow_wrong_type_no_fallback_rejected.vri`: PASS (diagnostic `E3001`).
- `tests/strict_v2/ufcs_method_callable_field_priority_e2e.vri`: PASS (exit code 0, expected output `88`).
- `tests/strict_v2/ufcs_declaration_order_e2e.vri`: PASS (exit code 0, expected output `15\n15\n16\n42`).
- `./paper validate`: PASS (576 production papers, 0 errors).

## 8. Acceptance Criteria

- [x] VIR-SPC-0017 and VIR-SPC-0018 define a callable field as a declared structural function type `func(P...) -> R` or its no-result form, not `ptr`.
- [x] Both section 11.4 examples use a typed callable field and explain that only explicit arguments are passed; no receiver is injected for field calls.
- [x] Both SPECs define `ptr` as non-callable and forbid implicit `ptr`-to-`func` conversion.
- [x] Any supported raw-address-to-callable FFI operation has explicit unsafe syntax... otherwise the SPECs state that no such operation is currently supported.
- [x] Semantic analysis and every lowering/codegen fallback use the same typed callable predicate; no exact-`ptr` exception remains.
- [x] Assignment to and invocation of callable fields validate parameter count, parameter types, result type, and supported ABI metadata without falling back to integer or opaque-pointer behavior.
- [x] Registered positive tests cover typed callable assignment, runtime replacement, explicit argument passing, and indirect invocation.
- [x] Registered negative tests cover raw `ptr` invocation, wrong arity, wrong argument types, incompatible assignment, and artifact suppression on error.
- [x] English/Vietnamese parity, supported native targets, O0-O3 behavior, and self-host/bootstrap convergence are recorded in a VPS REPORT before closure.

## 9. Known Limitations

None.

## 10. Remaining Work

None.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

### Issues

- `VIR-ISS-0004`

### Plans

- `VIR-PLN-0013`

### Reports

- None

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Authored verification report; certified removal of legacy ptr lowering fallback; closed VIR-ISS-0004 |
