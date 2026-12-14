---
id: "VIR-PLN-0014"
type: "PLAN"
domain: "VIR"
title: "Contextual typed operation selector specification plan"
status: "COMPLETED"
created: "2026-11-11"
updated: "2026-11-12"
owners:
  - "language"
components:
  - "type-system"
  - "name-resolution"
  - "call-resolution"
  - "specification"
related:
  issues:
    - "VIR-ISS-0016"
  plans:
    - "VIR-PLN-0015"
  reports:
    - "VIR-RPT-0014"
supersedes: null
superseded_by: null
tags:
  - "typed-selectors"
  - "contextual-resolution"
  - "specification"
---

# VIR-PLN-0014 — Contextual typed operation selector specification plan

## 1. Objective

Standardize contextual typed operation selector resolution in the active Vir language specifications (`VIR-SPC-0017` English, `VIR-SPC-0018` Vietnamese) resolving `VIR-ISS-0016`.
The language contract locks:
1. Expected-parameter-type-directed selector resolution.
2. Nominal Enum typed identity without synthesizing ad-hoc types or magic integers.
3. Strict lexical binding precedence and shadowing.
4. Absolute exclusion of selector spellings (`swap`, `preserve`, `nearest`) from global keyword reservation.

## 2. Source Issues

- **VIR-ISS-0016**: Typed operation selectors lack contextual resolution semantics.

## 3. Scope

### In Scope
- `VIR-SPC-0017_language_specification_english.md`: Add section §14.1.2 defining contextual typed operation selector syntax and semantics.
- `VIR-SPC-0018_language_specification_vietnamese.md`: Add section §14.1.2 with identical normative invariants in Vietnamese.
- Resolution order, lexical shadowing rules, ambiguity handling, and AST lowering constraints.

### Out of Scope
- Function overloading.
- Keyword additions.

## 4. Current Architecture

Active specs previously described only ordinary identifier resolution. An argument spelling such as `swap` was evaluated strictly as an ordinary lexical identifier, failing with `E2001` when no lexical binding was present in scope.

## 5. Proposed Architecture

Introduce Section §14.1.2 ("Contextual Typed Operation Selectors"):
1. The compiler resolves the callee function and its parameter signature before evaluating selector arguments.
2. If an argument position expects an Enum/selector type, an ordinary identifier lookup is performed first.
3. If no lexical variable matches, the compiler looks for an explicitly declared variant in the expected Enum type.
4. If exactly one variant matches, the AST node is lowered as a typed Enum construct (`AstType.EnumConstruct`).

## 6. Design Decisions

1. **No Keyword Contamination**: Selector names remain open identifiers, usable anywhere as variables, fields, or functions.
2. **Lexical Precedence**: Local variables and parameters shadow selector candidates to prevent silent semantic hijacks.
3. **Nominal Identity**: Selectors carry real enum typed identity into MIR/LIR, avoiding backend magic or runtime string matching.

## 7. Implementation Plan

1. Author §14.1.2 in `VIR-SPC-0017` and `VIR-SPC-0018`.
2. Coordinate with compiler implementation `VIRC-PLN-0090`.
3. Verify test fixtures in `tests/strict_v2/`.

## 8. Compatibility

Fully backward-compatible. Existing valid Vir programs with variables or methods named `swap` retain identical semantics.

## 9. Migration

No code migration required. Existing APIs can progressively adopt contextual selectors where clean Enum parameter interfaces exist.

## 10. Validation Plan

1. Verify specification text consistency across English and Vietnamese versions.
2. Verify reciprocal traceability in papers registry.
3. Validate against `./paper validate`.

## 11. Risks

- *Risk*: Users might expect selector resolution without an explicit callee parameter type.
  *Mitigation*: Section §14.1.2 explicitly specifies that an expected nominal Enum type is strictly required; untyped or missing expected types fail closed.

## 12. Rollback Strategy

Specification edits can be reverted cleanly via git without affecting unrelated language chapters.

## 13. Exit Criteria

- [x] §14.1.2 incorporated into `VIR-SPC-0017` and `VIR-SPC-0018`.
- [x] Traceable report `VIR-RPT-0014` accepted.
- [x] `./paper validate` passes with zero errors.

## 14. Related Papers

### Issues
- `VIR-ISS-0016` — Source issue.

### Reports
- `VIR-RPT-0014` — Verification report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Initial plan for contextual typed operation selector specification. |
| 2026-11-11 | Completed specification update and verified via VIR-RPT-0014. |
| 2026-11-12 | Linked VIR-PLN-0015 |
