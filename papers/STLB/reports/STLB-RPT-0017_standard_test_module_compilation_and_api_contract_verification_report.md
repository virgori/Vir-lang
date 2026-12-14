---
id: "STLB-RPT-0017"
type: "REPORT"
domain: "STLB"
title: "Standard test module compilation and API contract verification report"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0017"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "test"
  - "verification"
  - "api-contract"
  - "vps"
---

# STLB-RPT-0017 — Standard test module compilation and API contract verification report

## 1. Executive Summary

This report verifies the successful repair and standardization of the Vir
standard library `test` module (`stdlib/vir/test/test.vri`) and the publication
of its canonical API contract at `stdlib/registry/test.md`. The module compiles
with zero diagnostics under the active self-hosted compiler. An external
consumer test suite (`tests/spec_gap_contract/test_stdlib_test_contract.vri`)
was authored and verified across all four optimization tiers (`-O0`, `-O1`, `-O2`,
`-O3`), confirming expected execution output and exit code 0. Both `STLB-ISS-0009`
and `STLB-ISS-0022` are fully satisfied and ready for closure.

## 2. Source Issues

- `STLB-ISS-0009` — The test module retains unsupported case syntax.
- `STLB-ISS-0022` — The test module lacks a canonical API specification.

## 3. Source Plans

- `STLB-PLN-0017` — Repair standard test module compilation and define canonical API contract.

## 4. Implementation Summary

1. Refactored `stdlib/vir/test/test.vri` to eliminate redundant/conflicting `include`
   and `import` headers that triggered `E2115`.
2. Replaced the unsupported legacy repeated `case` statement construct in `suite_run`
   with standard `if / eif / else` branching against `TestResult` enum variants.
3. Fixed entity instantiation syntax to use standard colon separators (`name: ...`).
4. Renamed `func skip` to `func test_skip` to prevent parser rejection from colliding
   with the Vir loop keyword `skip`.
5. Replaced transitive formatting calls with direct `string.legacy.i64_to_str`
   invocations, decoupling `test.vri` from `format` and preventing entity definition
   conflicts with `string_rt`.
6. Stored monotonic timestamps into explicit local variables (`var suite_end = time.now()`)
   before arithmetic and casting, ensuring clean AST-to-MIR lowering.
7. Authored `stdlib/registry/test.md` adhering strictly to `stdlib/registry/SCHEMA.md`,
   defining public types, signatures, parameters, return values, and lifecycle contracts.
8. Authored and executed `tests/spec_gap_contract/test_stdlib_test_contract.vri`.

## 5. Changes by Component

### Standard Library Test Module (`stdlib/vir/test/test.vri`)

- Replaced mixed `include`/`import` statements with explicit imports.
- Replaced illegal `case` syntax with `if / eif / else` branching.
- Modernized entity initializations with colon separators.
- Exported `TestResult`, `TestCase`, `TestSuite`, `TestReport`, builders, runners,
  and assertion functions.

### API Registry (`stdlib/registry/test.md`)

- Created new registry document for namespace `test`.
- Documented all exported data types, functions, parameter contracts, and boundaries.

### Test Harness (`tests/spec_gap_contract/test_stdlib_test_contract.vri`)

- Created external contract test verifying suite creation, test registration,
  assertion helpers (`expect_true`, `expect_false`, `expect_eq_i64`, `expect_eq_str`,
  `expect_ne_i64`, `pass`), execution reporting, and summary verification.

## 6. Deviations from Plan

None. Implementation strictly followed the design decisions and phases of `STLB-PLN-0017`.

## 7. Verification

### Tests

| Test | Level | Result | Output Summary |
|---|---|---|---|
| `stdlib/vir/test/test.vri --check --json` | Check | PASS | `error_count: 0, warning_count: 0` |
| `test_stdlib_test_contract.vri` | -O0 | PASS | `TEST_CONTRACT_OK, total: 6, passed: 6, failed: 0` |
| `test_stdlib_test_contract.vri` | -O1 | PASS | `TEST_CONTRACT_OK, total: 6, passed: 6, failed: 0` |
| `test_stdlib_test_contract.vri` | -O2 | PASS | `TEST_CONTRACT_OK, total: 6, passed: 6, failed: 0` |
| `test_stdlib_test_contract.vri` | -O3 | PASS | `TEST_CONTRACT_OK, total: 6, passed: 6, failed: 0` |

### Regression

The canonical collections Vec suite (`collections_vec_consumer_e2e`, `canonical_vec_facade_e2e`,
`vec_json_push_vec_first_e2e`, `vec_json_push_json_first_e2e`) and Tensor math suites
continue to pass 100% cleanly without regressions.

### Conformance

`stdlib/registry/test.md` conforms to `SCHEMA.md` with closed front matter and valid
API anchors. The implementation adheres strictly to Vir 2.0 language specifications.

## 8. Acceptance Criteria

### STLB-ISS-0009 Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/test/test.vri --check --json`
  with zero diagnostics on active compiler.
- [x] Public exports resolve from a consumer outside the module source directory
  through `stdlib/stdlib.vri`.
- [x] A focused regression test fails before the repair and passes afterward,
  including relevant error paths.
- [x] The repair uses current Vir syntax and explicitly exported dependency names.
- [x] Existing module/resolver and relevant stdlib test groups remain green.
- [x] API contract changes are linked to the applicable API specification issue.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

### STLB-ISS-0022 Criteria

- [x] Decide and record whether `test` is public stable, public experimental, deferred,
  or internal (formally standardized and published as `stable` in `stdlib/registry/test.md`).
- [x] Add a schema-conforming API document at `stdlib/registry/test.md` with complete migration map and 17 stable API entries.
- [x] Define exported types, functions, parameter/return contracts, error model,
  and lifecycle behavior.
- [x] Align `stdlib/stdlib.vri`, source exports, registry documentation, and specifications.
- [x] Add external consumer contract test verified with exact oracle match under native runner across `-O0..-O3`.
- [x] Keep implementation buildability independently traceable.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 9. Known Limitations

`test` provides in-process sequential test execution. Distributed parallel execution
remains partitioned in `stdlib/vir/test/parallel.vri`.

## 10. Remaining Work

None within the scope of `STLB-ISS-0009` and `STLB-ISS-0022`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0009`: The test module retains unsupported case syntax
- `STLB-ISS-0022`: The test module lacks a canonical API specification
- `STLB-PLN-0017`: Repair standard test module compilation and define canonical API contract

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Accepted verification report confirming zero compiler diagnostics for test.vri, verified test_stdlib_test_contract across -O0 to -O3, published stdlib/registry/test.md, and concluded READY_FOR_CLOSE |
