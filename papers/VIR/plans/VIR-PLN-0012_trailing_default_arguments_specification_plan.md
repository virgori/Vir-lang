---
id: "VIR-PLN-0012"
type: "PLAN"
domain: "VIR"
title: "Trailing default arguments specification plan"
status: "COMPLETED"
created: "2026-11-11"
updated: "2026-11-12"
owners:
  - "language"
  - "compiler"
components:
  - "functions"
  - "parser"
  - "type-checker"
  - "call-resolution"
  - "lowering"
related:
  issues:
    - "VIR-ISS-0015"
  plans:
    - "VIR-PLN-0015"
  reports:
    - "VIR-RPT-0012"
supersedes: null
superseded_by: null
tags:
  - "default-arguments"
  - "functions"
  - "ufcs"
  - "language-spec"
---

# VIR-PLN-0012 — Trailing default arguments specification plan

## 1. Objective

Specify and normatively document trailing default parameters (`param: Type = default_expr`) in `VIR-SPC-0017` and `VIR-SPC-0018` §14.1.1, completing the language specification requirements of `VIR-ISS-0015` aligned with the existing, verified compiler implementation (`VIRC-ISS-0062`, `VIRC-PLN-0076`, `VIRC-RPT-0091`).

## 2. Source Issues

- `VIR-ISS-0015`: Trailing default arguments are not specified or implemented.
- `VIRC-ISS-0062`: Compiler does not parse type check or lower explicit trailing default arguments.

## 3. Scope

### In Scope

- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md`:
  - Add §14.1.1 documenting syntax, trailing constraint, exclusion of `ref`/`out`, single callable symbol identity, compile-time AST materialization, and UFCS receiver handling.
- `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md`:
  - Add corresponding §14.1.1 in Vietnamese.
- Close `VIR-ISS-0015` with acceptance criteria evaluation.

### Out of Scope

- Compiler frontend and backend changes (already implemented and verified in `VIRC-RPT-0091`).

## 4. Current Architecture

The compiler implementation in `virc` natively parses, type checks, and lowers trailing default arguments, rejecting non-trailing defaults (diagnostic `E3053`) and defaults on `ref`/`out` (diagnostic `E3055`). The language specification previously lacked the dedicated §14.1.1 normative text.

## 5. Proposed Architecture

Document §14.1.1 in both active language specifications, codifying explicit `= expression` syntax, trailing positioning requirement, single symbol identity, and compile-time AST argument materialization.

## 6. Design Decisions

- Default arguments exist if and only if explicitly declared; no implicit type defaults.
- No general function overloading or name mangling; preserve single callable ABI.
- UFCS receivers do not alter trailing parameter ordering.

## 7. Implementation Plan

1. Integrate §14.1.1 into `VIR-SPC-0017`.
2. Integrate §14.1.1 into `VIR-SPC-0018`.
3. Confirm positive and negative test coverage (`tests/strict_v2/default_arg_*`).
4. Author `VIR-RPT-0012` and close `VIR-ISS-0015`.

## 8. Compatibility

Fully backward-compatible. Trailing default arguments are purely additive.

## 9. Migration

No migration needed.

## 10. Validation Plan

- Verify `./paper validate` passes cleanly.
- Verify existing default argument test fixtures pass.

## 11. Risks

Low risk. Documentation and formal specification alignment only.

## 12. Rollback Strategy

Revert specification paper edits via git if necessary.

## 13. Exit Criteria

- §14.1.1 is normative in `VIR-SPC-0017` and `VIR-SPC-0018`.
- `VIR-ISS-0015` acceptance criteria satisfied.
- `VIR-RPT-0012` accepted.

## 14. Related Papers

### Issues

- `VIR-ISS-0015`
- `VIRC-ISS-0062`

### Plans

- `VIRC-PLN-0076`

### Reports

- `VIR-RPT-0012`
- `VIRC-RPT-0091`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Completed plan for trailing default arguments specification |
| 2026-11-12 | Linked VIR-PLN-0015 |
