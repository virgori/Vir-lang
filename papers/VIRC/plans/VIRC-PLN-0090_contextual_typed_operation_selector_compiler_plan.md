---
id: "VIRC-PLN-0090"
type: "PLAN"
domain: "VIRC"
title: "Contextual typed operation selector compiler plan"
status: "COMPLETED"
created: "2026-11-11"
updated: "2026-11-11"
owners:
  - "compiler"
components:
  - "frontend-parser"
  - "semantic-analysis"
  - "name-resolution"
  - "type-checker"
  - "call-resolution"
  - "ufcs"
  - "ast-to-mir"
related:
  issues:
    - "VIRC-ISS-0063"
  plans: []
  reports:
    - "VIRC-RPT-0110"
supersedes: null
superseded_by: null
tags:
  - "typed-selectors"
  - "contextual-resolution"
  - "name-resolution"
  - "ufcs"
  - "self-hosted-compiler"
---

# VIRC-PLN-0090 — Contextual typed operation selector compiler plan

## 1. Objective

Implement contextual typed operation selector resolution in the self-hosted Vir compiler resolving `VIRC-ISS-0063`.
The implementation must:
1. Provide a dedicated modular component `compiler/src/semantic/names/selectors.vri`.
2. Perform expected-parameter-type-directed selector resolution for function calls, inherent method calls, and free-function UFCS calls.
3. Preserve ordinary lexical identifier bindings and shadowing.
4. Atomically rewrite resolved argument AST nodes to `AstType.EnumConstruct`.
5. Maintain zero keyword additions and zero library-specific special cases.

## 2. Source Issues

- **VIRC-ISS-0063**: Compiler lacks expected type directed typed operation selector resolution.

## 3. Scope

### In Scope
- `compiler/src/semantic/names/selectors.vri`: New dedicated submodule implementing selector matching, variant search, and AST node rewriting.
- `compiler/module.list`: Register `names_selectors`.
- `compiler/src/semantic/names/walk_expr.vri`: Integrate selector resolution hooks into `AstType.Call` and `AstType.MethodCall`.
- `compiler/src/semantic/names/walk_decl.vri`: Populate `ast_id` on registered local variables and parameters to expose static type metadata in Pass 3.
- `compiler/generated/virc.vri`: Synchronize and rebuild self-hosting compiler.
- Strict positive and negative test fixtures in `tests/strict_v2/`.

### Out of Scope
- Adding new global keywords.
- Overload resolution.

## 4. Current Architecture

Previously, argument expressions were processed purely as ordinary expressions in Pass 3. An argument identifier such as `swap` was looked up only in the lexical scope chain, failing with `E2001` when no local or global variable matched that spelling.

## 5. Proposed Architecture

1. **Submodule Isolation**: Place all selector-specific helper logic in `compiler/src/semantic/names/selectors.vri`.
2. **Resolution Hook**: During Pass 3 walk of `AstType.Call` and `AstType.MethodCall` arguments, if an argument is an `AstType.Identifier`:
   - Check if an ordinary lexical binding exists. If so, leave the identifier untouched to let ordinary identifier lookup and shadowing take effect.
   - If no lexical binding exists, retrieve the expected parameter type from the callee AST.
   - If the parameter type is an `Enum`, find the matching variant (exact or ASCII case-insensitive).
   - Atomically rewrite the argument AST node to `AstType.EnumConstruct`.
3. **Downstream Lowering**: Pass 6 (type check) and MIR lowering process `AstType.EnumConstruct` as a normal nominal typed value.

## 6. Design Decisions

1. **Borrow Safety**: Declare all string helper parameters as `&string` and use `fat_str_eq_exact` to prevent borrow checker moves (`E5001`).
2. **Lexical Shadowing Priority**: Ordinary local variables strictly shadow selector lookup.
3. **UFCS Parity**: Both inherent entity methods and free-function UFCS parameter lists participate in expected-type selector resolution.

## 7. Implementation Plan

1. Create `compiler/src/semantic/names/selectors.vri`.
2. Register in `compiler/module.list`.
3. Update `compiler/src/semantic/names/walk_expr.vri` and `walk_decl.vri`.
4. Run `python3 tools/sync_virc.py` and rebuild `bin/virc.stage1`.
5. Verify positive and negative test suites in `tests/strict_v2/`.

## 8. Compatibility

100% backward compatible. No existing syntax or valid programs are modified or broken.

## 9. Migration

APIs can immediately begin accepting bare selector identifiers where Enum parameters are defined.

## 10. Validation Plan

1. Positive test `tests/strict_v2/contextual_selector_call_e2e.vri`: Verifies calls, inherent methods, and UFCS calls.
2. Shadowing test `tests/strict_v2/contextual_selector_shadowing_e2e.vri`: Verifies that a local variable shadows the selector.
3. Negative test `tests/strict_v2/contextual_selector_unbound_rejected.vri`: Fails closed with `E2001`.
4. Negative test `tests/strict_v2/contextual_selector_missing_expected_rejected.vri`: Fails closed with `E2001`.

## 11. Risks

- *Risk*: Self-host compiler compilation cycle time.
  *Mitigation*: Pre-verified modular changes and borrow semantics with incremental stage1 builds.

## 12. Rollback Strategy

Changes are isolated to `compiler/src/semantic/names/selectors.vri` and call site hooks; reverting them restores previous behavior cleanly.

## 13. Exit Criteria

- [x] Dedicated submodule registered and integrated.
- [x] All 4 strict fixtures pass with expected exit codes and outputs.
- [x] Stage1 compiler rebuilds and self-hosts successfully.
- [x] Accepted verification report `VIRC-RPT-0110`.

## 14. Related Papers

### Issues
- `VIRC-ISS-0063` — Source issue.

### Reports
- `VIRC-RPT-0110` — Verification report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Initial plan for compiler contextual typed operation selector resolution. |
| 2026-11-11 | Plan executed and verified via VIRC-RPT-0110. Status OPEN -> COMPLETED. |
