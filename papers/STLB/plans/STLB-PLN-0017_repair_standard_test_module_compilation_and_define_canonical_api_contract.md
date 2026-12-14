---
id: "STLB-PLN-0017"
type: "PLAN"
domain: "STLB"
title: "Repair standard test module compilation and define canonical API contract"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "test"
  - "test-runner"
  - "syntax-migration"
  - "developer-tooling"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0009"
    - "STLB-ISS-0022"
  plans: []
  reports:
    - "STLB-RPT-0017"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "test"
  - "api-contract"
  - "vps"
---

# STLB-PLN-0017 — Repair standard test module compilation and define canonical API contract

## 1. Objective

Restore buildability and semantic conformance to the registered standard
library `test` module (`stdlib/vir/test/test.vri`) by replacing deprecated
syntax with canonical Vir 2.0 constructs, fixing module imports, and
authoring a complete, schema-compliant public API specification in
`stdlib/registry/test.md` to resolve `STLB-ISS-0009` and `STLB-ISS-0022`.

## 2. Source Issues

- `STLB-ISS-0009` — The test module retains unsupported case syntax (P0/S2).
- `STLB-ISS-0022` — The test module lacks a canonical API specification (P0/S4).

## 3. Scope

### In Scope

- eliminate conflicting include/import headers in `stdlib/vir/test/test.vri`;
- replace legacy repeated `case` statement syntax with canonical `if / eif / else`
  result branching;
- rename collision-prone `func skip` helper to `func test_skip` to prevent parser
  collision with the reserved control-flow keyword `skip`;
- ensure entity constructor syntax uses colon separators (`name: ...`);
- decouple `test.vri` from `format` by utilizing canonical `i64_to_str` from
  `string.legacy` to prevent `StringBuilder` entity collisions with `string_rt`;
- ensure safe monotonic time measurement via `time.now()`;
- add schema-conforming API registry contract at `stdlib/registry/test.md`;
- create end-to-end regression test `tests/spec_gap_contract/test_stdlib_test_contract.vri`.

### Out of Scope

- changing compiler grammar or adding new language keywords;
- altering distributed test scheduling in `stdlib/vir/test/parallel.vri`;
- redesigning unrelated standard library modules.

## 4. Current Architecture

`stdlib/stdlib.vri:51` publishes `test = test/test.vri`. The source implementation
retained pre-2.0 syntax, specifically combining `include` and `import` for
dependencies causing `E2115`, repeated `case` keyword within match blocks
causing `E1001`, and defining `func skip` which collides with loop control keyword
`skip`. Additionally, `stdlib/registry/test.md` was absent, leaving the API
unclassified.

## 5. Proposed Architecture

`test` remains the canonical in-process test framework. It exports `TestResult`,
`TestCase`, `TestSuite`, `TestReport`, along with suite builders (`suite_new`,
`suite_add`), runners (`suite_run`, `run_all_suites`), and assertion helpers
(`pass`, `fail`, `test_skip`, `expect_true`, `expect_false`, `expect_eq_i64`,
`expect_eq_str`, `expect_ne_i64`). The module is documented under `stdlib/registry/test.md`
with draft public status.

## 6. Design Decisions

### Decision 1 — Resolve keyword conflict for skip helper

**Decision:** Rename the test result skip constructor to `test_skip()`.

**Rationale:** `skip` is a reserved control-flow keyword in the Vir language
specification (§11) used for loop iteration advances. The parser rejects `func skip`.
`test_skip` avoids keyword collisions while providing clear intent.

### Decision 2 — Avoid cross-module StringBuilder collision

**Decision:** Use `i64_to_str` from `string.legacy` rather than importing `format`.

**Rationale:** The `format` module transitively includes `builder.vri` which declares
a single-field `StringBuilder`, while `time.vri` includes `string_rt.vri` which declares
a three-field `StringBuilder`. Eliminating the unused `format` dependency avoids this
pre-existing entity collision entirely.

## 7. Implementation Plan

### Phase 1 — Implementation repair

- files/modules: `stdlib/vir/test/test.vri`;
- changes: clean import headers, canonical colon entity constructors, `if/eif/else`
  branching, `test_skip` helper, decoupled formatting;
- dependencies: active `./bin/virc`;
- expected result: `./bin/virc stdlib/vir/test/test.vri --check --json` passes with 0 diagnostics.

### Phase 2 — API registry specification

- files/modules: `stdlib/registry/test.md`;
- changes: create schema-compliant API contract with stable IDs, type definitions,
  signatures, parameter/return contracts, and boundaries;
- dependencies: `stdlib/registry/SCHEMA.md`;
- expected result: valid registry entry reflecting exact public surface.

### Phase 3 — Verification and VPS closure

- files/modules: `tests/spec_gap_contract/test_stdlib_test_contract.vri`, `STLB-RPT-0017`;
- changes: run suite across all optimization levels (-O0, -O1, -O2, -O3), validate
  paper registry, and link reciprocal artifacts;
- dependencies: `./paper registry --write`, `./paper validate`;
- expected result: 100% green verification, clean VPS validation.

## 8. Compatibility

- Preserves existing public export names (`suite_new`, `suite_add`, `suite_run`,
  `pass`, `fail`, `expect_*`).
- Replaces unparseable `skip` with `test_skip`.
- Retains compatibility exports for `Pass`, `Fail`, `Skip`, `Error`.

## 9. Migration

Consumers migrating from legacy test syntax replace `skip()` calls with `test_skip()`.
Existing assertion functions remain identical.

## 10. Validation Plan

- Verify module check: `./bin/virc stdlib/vir/test/test.vri --check --json` exits 0 with 0 errors.
- Verify consumer compilation and execution: `tests/spec_gap_contract/test_stdlib_test_contract.vri`
  at `-O0`, `-O1`, `-O2`, `-O3`.
- Verify VPS integrity: `./paper registry --write && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Existing code imports `skip` | Medium | Low | `skip` was unparseable anyway under active compiler; `test_skip` provides the working symbol |
| Transitive `string_rt` collision | Low | Medium | Decoupled from `format` by using `string.legacy.i64_to_str` |

## 12. Rollback Strategy

Revert changes to `stdlib/vir/test/test.vri` and delete `stdlib/registry/test.md`.
Leave issues `STLB-ISS-0009` and `STLB-ISS-0022` in `OPEN` state.

## 13. Exit Criteria

- [x] `stdlib/vir/test/test.vri` compiles cleanly with zero diagnostics.
- [x] `stdlib/registry/test.md` authored according to SCHEMA.md.
- [x] External consumer contract test passes across all four optimization levels.
- [x] `STLB-RPT-0017` accepted with conclusion `READY_FOR_CLOSE`.
- [x] VPS validation succeeds with 0 errors.

## 14. Related Papers

- `STLB-ISS-0009`: The test module retains unsupported case syntax
- `STLB-ISS-0022`: The test module lacks a canonical API specification
- `STLB-RPT-0017`: Standard test module compilation and API contract verification report

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored and completed plan resolving STLB-ISS-0009 and STLB-ISS-0022 with verified test module implementation and canonical API registry |
