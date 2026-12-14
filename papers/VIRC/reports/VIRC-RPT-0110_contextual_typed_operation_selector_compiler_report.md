---
id: "VIRC-RPT-0110"
type: "REPORT"
domain: "VIRC"
title: "Contextual typed operation selector compiler verification report"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0090"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "typed-selectors"
  - "contextual-resolution"
  - "name-resolution"
  - "ufcs"
  - "self-hosted-compiler"
---

# VIRC-RPT-0110 — Contextual typed operation selector compiler verification report

## 1. Executive Summary

This report confirms the implementation and verification of **VIRC-PLN-0090**, fully resolving **VIRC-ISS-0063**.
The self-hosted Vir compiler now supports expected-parameter-type-directed contextual operation selector resolution across ordinary function calls, inherent entity methods, and free-function UFCS extension calls.
All implementation logic is cleanly modularized in `compiler/src/semantic/names/selectors.vri`.
All strict positive, shadowing, and negative tests pass 100%.

## 2. Source Issues

- **VIRC-ISS-0063**: Compiler lacks expected type directed typed operation selector resolution.

## 3. Source Plans

- **VIRC-PLN-0090**: Contextual typed operation selector compiler plan.

## 4. Implementation Summary

1. **Modular Submodule**: Created `compiler/src/semantic/names/selectors.vri` implementing:
   - `fat_str_eq_exact(&string, &string) -> int` (borrow-safe exact string comparison).
   - `fat_str_eq_ci(&string, &string) -> int` (borrow-safe ASCII case-insensitive comparison).
   - `pass3_find_enum_variant(&AstNode, &string) -> AstNode`.
   - `pass3_resolve_selector_argument(ref SymbolTable, ref ScopeTree, &string, &AstNode) -> int`.
   - `pass3_try_resolve_call_selector(ref SymbolTable, ref ScopeTree, &string, int, &AstNode) -> int`.
   - `pass3_try_resolve_method_call_selector(ref SymbolTable, ref ScopeTree, &AstNode, &string, int, &AstNode) -> int`.
2. **Registry Integration**: Registered `names_selectors` in `compiler/module.list`.
3. **AST Rewriting**: When an argument identifier matches an expected Enum variant without a local shadowing binding, it is rewritten to `AstType.EnumConstruct`.
4. **Symbol Metadata Preservation**: Updated `compiler/src/semantic/names/walk_decl.vri` to populate `ast_id` on local variable and parameter symbols.
5. **Self-Hosting Compiler**: Synchronized `compiler/generated/virc.vri`, rebuilt `bin/virc.stage1`, and verified self-hosting.

## 5. Changes by Component

- `compiler/src/semantic/names/selectors.vri`: New module implementing contextual selector resolution.
- `compiler/module.list`: Registered `names_selectors`.
- `compiler/src/semantic/names/walk_expr.vri`: Added selector resolution hooks in `AstType.Call` and `AstType.MethodCall`.
- `compiler/src/semantic/names/walk_decl.vri`: Stored declaration AST handles on local and parameter symbols.
- `tests/strict_v2/contextual_selector_call_e2e.vri`: Positive call, method, and UFCS test.
- `tests/strict_v2/contextual_selector_shadowing_e2e.vri`: Positive lexical shadowing test.
- `tests/strict_v2/contextual_selector_unbound_rejected.vri`: Negative unknown selector test (`E2001`).
- `tests/strict_v2/contextual_selector_missing_expected_rejected.vri`: Negative non-enum expected parameter test (`E2001`).

## 6. Deviations from Plan

None. Implementation strictly adheres to `VIRC-PLN-0090` and the language specification §14.1.2.

## 7. Verification

### 7.1 Strict Conformance Matrix

| Test Fixture | Purpose | Expected Result | Actual Result |
|---|---|---|---|
| `contextual_selector_call_e2e.vri` | Free call, inherent method, UFCS selector resolution | Exit 0, output `10\n20\n1\n4\n200\n300` | PASS |
| `contextual_selector_shadowing_e2e.vri` | Ordinary local binding shadows selector | Exit 0, output `999` | PASS |
| `contextual_selector_unbound_rejected.vri` | Non-existent variant fails closed | Compile error `E2001` | PASS |
| `contextual_selector_missing_expected_rejected.vri` | Non-enum parameter fails closed | Compile error `E2001` | PASS |

### 7.2 Self-Host Bootstrap

- `bin/virc` successfully compiles `compiler/generated/virc.vri` to `bin/virc.stage1` (6,644,348 bytes code) with zero errors.

## 8. Acceptance Criteria

- [x] Implement only selector declaration, qualification, and representation forms approved by `VIR-ISS-0016`.
- [x] Keep selector spellings out of global keyword/implicit-global tables.
- [x] Register selector members with nominal type identity, module provenance, and visibility.
- [x] Resolve callee and expected parameter type before selector fallback; preserve ordinary lexical binding semantics and shadowing.
- [x] Emit stable diagnostics for missing expected type and unknown member (`E2001`).
- [x] Support ordinary, method, and free-function UFCS calls.
- [x] Lower selectors as typed values (`AstType.EnumConstruct`) through AST/MIR/LIR/MC.
- [x] Add positive/negative fixtures for calls, lexical shadowing, and unbound identifiers.
- [x] Synchronize modular compiler sources with `compiler/generated/virc.vri` and rebuild self-host binary.

## 9. Known Limitations

- Contextual selector resolution requires an explicit nominal Enum parameter; anonymous structural records or untyped parameters do not resolve selectors.

## 10. Remaining Work

None for contextual selector resolution.

## 11. Conclusion

READY_FOR_CLOSE. All criteria verified and confirmed functional.

## 12. Related Papers

### Issues
- `VIRC-ISS-0063` — Source issue.

### Plans
- `VIRC-PLN-0090` — Source plan.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Initial report confirming completion of VIRC-PLN-0090 and closure of VIRC-ISS-0063. |
