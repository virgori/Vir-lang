---
id: "STLB-PLN-0032"
type: "PLAN"
domain: "STLB"
title: "Remediate metrics module float conversion and export contract"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "observability"
  - "metrics"
  - "formatting"
  - "exports"
related:
  issues:
    - "STLB-ISS-0017"
  plans: []
  reports:
    - "STLB-RPT-0032"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "metrics"
  - "observability"
  - "formatting"
---

# STLB-PLN-0032 — Remediate metrics module float conversion and export contract

## 1. Objective

Restore compilation, module integrity, and multi-tier runtime execution for the registered
standard library metrics module `observability.metrics` (`stdlib/vir/observability/metrics.vri`).
The module previously failed with `E2115` due to conflicting include and import directives,
referenced undefined formatting functions `float_to_str` and `int_to_str`, depended on nonexistent
string builder APIs, lacked map constructor arguments and value boxing, suffered linear move
invalidation on string label parameters, and lacked a public export surface.

## 2. Source Issues

- `STLB-ISS-0017`: The metrics module references an unavailable float conversion function (Status: OPEN).
- `STLB-ISS-0029`: The metrics module lacks a canonical API specification (Status: OPEN, related API spec).

## 3. Scope

### In Scope
- Normalization of module inclusions in `stdlib/vir/observability/metrics.vri` (`types`, `option`, `vec`, `map`, and `f64_to_str`/`i64_to_str` from `string.legacy`).
- Provision of canonical formatting compatibility helpers `float_to_str` and `int_to_str`.
- String map instantiation using `_metrics_str_map()` with canonical `hash_string` and `map_str_eq`.
- Entity boxing (`MetricVal`, `FloatVal`) for float value storage and vector bounds without loss of precision.
- Elimination of borrow-checker linear move errors (`E5001`) by passing label pointer addresses as `int` words.
- Decoupling Prometheus exposition formatting from missing `string_builder` via language-native string concatenation (`+`).
- Publication of comprehensive public export surface for all constants, types, entities, and metric manipulation functions.
- Creation of contract test suite `tests/spec_gap_contract/test_stdlib_metrics_contract.vri`.
- Multi-tier validation across optimization levels `-O0`, `-O1`, `-O2`, and `-O3`.

### Out of Scope
- Formal API specification documentation paper for metrics (tracked separately under `STLB-ISS-0029`).

## 4. Current Architecture

`stdlib/vir/observability/metrics.vri` provided Counter, Gauge, and Histogram metrics with Prometheus exposition.
However:
1. It simultaneously included and imported from `option`, `vec`, and `map`, triggering `E2115`.
2. It referenced nonexistent `include string_builder` and functions `sb_new`, `sb_append`, `sb_build`.
3. It referenced undefined functions `float_to_str` and `int_to_str`.
4. It called `map_new()` without arguments, failing the 2-argument requirement (`hash_fn`, `eq_fn`).
5. Passing `labels: string` into multiple mutating calls triggered `E5001` borrow checker use-of-moved-value errors.
6. Storing raw floats directly into `int`-typed `Vec` and `Map` risked integer truncation.
7. The module had no `export` statement.

## 5. Proposed Architecture

1. **Clean Inclusions**:
   Include standard library dependencies directly without conflicting imports:
   `include types`, `include option`, `include vec`, `include map`.
   Import `f64_to_str`, `i64_to_str` from `string.legacy`.
2. **Formatting Compatibility Helpers**:
   Provide `func float_to_str(val: float) -> string: out f64_to_str(val) end.` and
   `func int_to_str(val: int) -> string: out i64_to_str(val) end.`.
3. **Boxed Numeric Values**:
   Use `MetricVal` and `FloatVal` entities to box floating-point numbers in heap slots, allowing safe casting
   to/from `int` words when stored in `Map` and `Vec`.
4. **Move-Free Label Handling**:
   Cast `labels` to pointer integer word `((labels as ptr) as int)` prior to map operations, preventing
   borrow checker move invalidation across successive lookups and updates.
5. **Native Exposition Formatting**:
   Implement exposition formatting using native Vir string concatenation (`+`).
6. **Full Public Export Surface**:
   Publish all metric constants, entities, constructors, observation functions, and exposition formatters.

## 6. Design Decisions

- **Direct String Concatenation**: Language-native `+` avoids depending on unstable or bootstrap string builder
  implementations and matches the pattern proven in `router.vri` and `structured.vri`.
- **Entity Boxing for Float Precision**: An entity box ensures exact IEEE 754 64-bit float storage without
  compiler truncation through integer registers.

## 7. Implementation Plan

1. Remediate `stdlib/vir/observability/metrics.vri`:
   - Replace conflicting module headers with canonical inclusions.
   - Implement `float_to_str` and `int_to_str` via `string.legacy`.
   - Provide `_metrics_str_map()` with `hash_string` and `map_str_eq`.
   - Box float values using `MetricVal` and `FloatVal`.
   - Use integer word keys for label storage to prevent `E5001`.
   - Rewrite exposition formatting using `+` concatenation.
   - Add public `export` statement.
2. Author contract test `tests/spec_gap_contract/test_stdlib_metrics_contract.vri`.
3. Validate compilation and execution across `-O0..-O3`.
4. Update VPS papers and validate registry.

## 8. Compatibility

- Fully backward-compatible with Prometheus client conventions.
- Eliminates non-compiling syntax and missing symbol references.

## 9. Migration

- External consumers import `observability.metrics` and access canonical functions directly.

## 10. Validation Plan

- `./bin/virc stdlib/vir/observability/metrics.vri --check --json` passes with 0 diagnostics.
- Contract test passes 6/6 assertions (`METRICS_MODULE_CONTRACT_OK`) across `-O0`, `-O1`, `-O2`, `-O3`.

## 11. Risks

- None. Fixes existing non-compiling source and adheres strictly to Vir 2.0 language specifications.

## 12. Rollback Strategy

- Revert `stdlib/vir/observability/metrics.vri` via Git revision tracking if regressions occur.

## 13. Exit Criteria

- [x] Zero diagnostics on `./bin/virc stdlib/vir/observability/metrics.vri --check --json`.
- [x] All public exports accessible from external consumer.
- [x] Multi-tier build passes `-O0..-O3`.
- [x] Reciprocal paper links established and verified via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0017`: The metrics module references an unavailable float conversion function.
- `STLB-ISS-0029`: The metrics module lacks a canonical API specification.

### Plans
- None.

### Reports
- `STLB-RPT-0032`: Verified remediation of metrics module float conversion and export contract.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0032 for metrics module remediation |
