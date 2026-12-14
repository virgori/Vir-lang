---
id: "VIR-PLN-0013"
type: "PLAN"
domain: "VIR"
title: "Callable field specification and AST-to-MIR raw pointer fallback closure plan"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIR-RPT-0013"
supersedes: null
superseded_by: null
tags:
  - "callable-field"
  - "raw-pointer"
  - "ufcs"
  - "type-system"
  - "language-spec"
---

# VIR-PLN-0013 — Callable field specification and AST-to-MIR raw pointer fallback closure plan

## 1. Objective

Formally specify and enforce that callable entity fields must be declared as typed structural function values `func(P...) -> R` or `func(P...)`, eliminate the legacy raw-pointer (`ptr`) callable fallback in AST-to-MIR lowering, and complete the full closure of `VIR-ISS-0004` across the specification, compiler implementation, and verification suites.

## 2. Source Issues

- `VIR-ISS-0004`: Callable-field specification conflates typed function values with raw pointers.

## 3. Scope

### In Scope

- Alignment of active specifications (`VIR-SPC-0017` and `VIR-SPC-0018` §11.4) ensuring callable fields require structural `func` types and that raw `ptr` is non-callable.
- Removal of the raw-`ptr` callable fallback in AST-to-MIR lowering (`compiler/src/lower/ast_to_mir/layout/enum_names.vri:165` `scoped_field_is_callable`).
- Synchronization of the compiler bundle (`compiler/generated/virc.vri`) and rebuilding `bin/virc`.
- Conformance verification via positive and negative strict test fixtures.
- Governance closure of `VIR-ISS-0004` under VPS standards.

### Out of Scope

- General function overloading (prohibited by core language invariant).
- Unsafe raw-pointer FFI cast extensions (deferred to dedicated FFI specifications).

## 4. Current Architecture

Semantic analysis in `compiler/src/semantic/typecheck/walk_method.vri` strictly enforces that callable fields must have a structural `func` signature, rejecting invocation of raw `ptr` fields with diagnostic `E3021`. However, AST-to-MIR lowering in `compiler/src/lower/ast_to_mir/layout/enum_names.vri:165` retained a legacy fallback: `if fat_cstr_eq(field_type, "ptr") == 1 do out 1 end`. Although semantic analysis rejected such calls upstream, the internal inconsistency violated defense-in-depth and specification soundness.

## 5. Proposed Architecture

1. Ensure `VIR-SPC-0017` and `VIR-SPC-0018` §11.4 explicitly define UFCS step 2 as requiring a declared structural function type, state that field calls pass only explicit call-site arguments without receiver injection, and specify that raw `ptr` is non-callable with no implicit conversion.
2. In `compiler/src/lower/ast_to_mir/layout/enum_names.vri`, eliminate `if fat_cstr_eq(field_type, "ptr") == 1 do out 1 end` so that `scoped_field_is_callable` returns 1 only for fields whose type starts with `func`.
3. Verify that both semantic type checking and MIR lowering predicates are bitwise identical and fail-closed.

## 6. Design Decisions

- **Strict Fail-Closed**: Raw `ptr` cannot be invoked directly. Invoking an entity field of type `ptr` fails compilation with `E3021` (unresolved member).
- **Explicit Arguments Only**: Indirect calls through callable fields do not inject an implicit receiver; arguments match the declared parameter list exactly.
- **Predicates Unified**: Semantic analysis and AST-to-MIR lowering share the identical definition of callable field.

## 7. Implementation Plan

1. Edit `compiler/src/lower/ast_to_mir/layout/enum_names.vri` to remove the legacy `ptr` check in `scoped_field_is_callable`.
2. Run `tools/sync_virc.py` to synchronize `compiler/generated/virc.vri`.
3. Rebuild `bin/virc`.
4. Run strict regression test suite (`tests/strict_v2/ufcs_*`).
5. Update `VIR-ISS-0004` status and create `VIR-RPT-0013`.

## 8. Compatibility

Fully backward-compatible with valid Vir code. Only programs attempting to invoke opaque `ptr` fields without signatures (which already failed semantic analysis) are affected.

## 9. Migration

Code previously attempting raw pointer calls must declare explicit typed signatures `func(Args...) -> Ret`.

## 10. Validation Plan

- Verify negative fixture `tests/strict_v2/ufcs_pointer_field_rejected.vri` produces `E3021`.
- Verify positive fixtures `tests/strict_v2/ufcs_declaration_order_e2e.vri` and `tests/strict_v2/ufcs_method_callable_field_priority_e2e.vri` execute with exit code 0 and exact expected output.
- Run `./paper validate` to verify registry integrity.

## 11. Risks

Low risk. Eliminates an unused legacy lowering fallback and aligns lowering with active semantic checking.

## 12. Rollback Strategy

Revert git commit if unexpected regressions occur.

## 13. Exit Criteria

- Zero raw `ptr` fallback paths remaining in AST-to-MIR lowering.
- All strict UFCS callable-field fixtures pass.
- `./paper validate` reports zero errors.

## 14. Related Papers

### Issues

- `VIR-ISS-0004`

### Plans

- None

### Reports

- `VIR-RPT-0013`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Completed plan for callable field specification and AST-to-MIR raw pointer fallback closure |
