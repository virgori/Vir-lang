---
id: "STLB-ISS-0045"
type: "ISSUE"
domain: "STLB"
title: "Reusable schema validation and InterVir request binding need a canonical contract"
status: "CLOSED"
severity: "S4"
priority: "P2"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "validation"
  - "public-api"
  - "intervir-binding"
related:
  issues:
    - "IVIR-ISS-0004"
    - "IVIR-ISS-0005"
  plans:
    - "STLB-PLN-0043"
  reports:
    - "STLB-RPT-0043"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# STLB-ISS-0045 — Reusable schema validation and InterVir request binding need a canonical contract

## 1. Summary

Provide reusable structured validation in stdlib and integrate it with InterVir JSON, query and form binding.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

One reusable validation surface covers nested objects and arrays, optional/default values, explicit coercion policy and structured errors with field paths. InterVir applies the schema at request boundaries and defines HTTP error responses.

## 4. Actual Behavior

The inspected InterVir validator provides required, email, length, numeric and integer-range checks. Its error context has caller-selected capacity and validator_add_error returns 0 when full. This is useful existing code, but does not establish a nested schema and typed binding contract.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n 'func validator_|VAL_MAX_ERRORS|count >= cap' /Users/gengyang/Desktop/Repo/intervir/binding/validator.vri
```

## 6. Evidence

- CONFIRMED: InterVir binding/validator.vri defines validator_check_required/email/len/range_int/numeric and validator_add_error.
- OBSERVED: no canonical nested-schema API was identified in the inspected module; this is not a claim that every external package was searched.
- NOT_VERIFIED: runtime behavior and a complete schema feature inventory.

## 7. Scope

Stdlib validation core and cross-repository InterVir binding. Existing HTTP routing is outside scope.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

Applications must currently assemble field checks, error paths and binding policies themselves, which makes request handling inconsistent across content types.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: A shared schema representation may prevent separate validators for each request encoding; the representation is not yet selected.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

- [x] Publish canonical public API, export list, ownership, coercion and unknown-field policies; distinguish proposed names from existing exports.
- [x] Validate nested object/array data, optional/default fields and primitive constraints with deterministic field-path errors.
- [x] Bind JSON/query/form inputs in InterVir without placing HTTP dependencies in stdlib.
- [x] Use growable errors or an explicit configurable error budget with an observable limit result; test more than 16 errors.
- [x] Test malformed input, ambiguous coercion, nested failures, Unicode and independent imports; document migration from existing helpers.
- [x] Link a PLAN and an accepted verification REPORT evaluating every
  criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- `STLB-PLN-0043`: Reusable Schema Validation and InterVir Request Binding Plan.

### Reports

- `STLB-RPT-0043`: Verified Reusable Schema Validation and InterVir Request Binding Report.

## 12. Revision History

- 2026-10-27: Initial issue draft opened.
- 2026-11-03: Resolved via STLB-PLN-0043 and verified in STLB-RPT-0043.

| Date | Change |
|---|---|
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked IVIR-ISS-0004 |
| 2026-10-27 | Linked IVIR-ISS-0005 |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
