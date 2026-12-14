---
id: "STLB-PLN-0031"
type: "PLAN"
domain: "STLB"
title: "Remediate structured logging module dependencies and exports"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "logging"
  - "map"
  - "imports"
  - "observability"
related:
  issues:
    - "STLB-ISS-0016"
  plans: []
  reports:
    - "STLB-RPT-0031"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "logging"
  - "observability"
  - "module-resolution"
---

# STLB-PLN-0031 — Remediate structured logging module dependencies and exports

## 1. Objective

Restore compilation, module integrity, and multi-tier runtime execution for the registered
standard library structured logging module `log.structured` (`stdlib/vir/log/structured.vri`).
The module previously failed with `E2115` due to conflicting include and import directives,
attempted to import non-exported and obsolete map symbols (`native_hash_str`, `str_eq`),
used obsolete colon constant syntax, suffered borrow-checker invalidations when accessing
partially moved entity fields, and lacked a public export statement.

## 2. Source Issues

- `STLB-ISS-0016`: The structured logging module imports non-exported map symbols (Status: OPEN).

## 3. Scope

### In Scope
- Normalization of module inclusions in `stdlib/vir/log/structured.vri` (`types`, `option`, `vec`, `map`, `time`, `thread`, `stdio`, `string.legacy`).
- Elimination of redundant `import ... from X` declarations following `include X`.
- Adoption of canonical `map_with_cap(16, hash_string, map_str_eq)` for string key-value logging fields.
- Standardization of constant declarations with `=` (`LOG_TRACE`, `FORMAT_TEXT`, etc.).
- Normalization of entity definitions (`LogRecord`, `Logger`, `Span`) removing legacy semicolons and commas.
- Resolution of borrow checker errors by in-place record mutation (`ref rec: LogRecord`) and ordering span field reads prior to moving `s.name`.
- Removal of dependency on broken `builder` module by utilizing language-native string concatenation (`+`) and `i64_to_str`.
- Publication of comprehensive public export surface for all entities, constructors, formatters, and log levels.
- Creation of contract test suite `tests/spec_gap_contract/test_stdlib_structured_log_contract.vri`.
- Multi-tier validation across optimization levels `-O0`, `-O1`, `-O2`, and `-O3`.

### Out of Scope
- Formal API specification documentation paper for structured logging (tracked separately under `STLB-ISS-0028`).

## 4. Current Architecture

`stdlib/vir/log/structured.vri` implemented leveled, span-aware, thread-safe structured logging
with JSON and text formatting modes. However:
1. It simultaneously included and imported from `option`, `vec`, `map`, `builder`, and `thread`, triggering `E2115`.
2. It attempted to import non-exported identifiers `native_hash_str` and `str_eq` from `map`.
3. Entity field definitions used obsolete trailing commas and semicolons.
4. Constants used colon syntax (`const LOG_TRACE: 0`).
5. In `span_close`, `s.name` was accessed before `s.start`, moving `s.name` and invalidating `s` before `s.start` could be read.
6. The module had no `export` statement, preventing any external consumer from accessing log functions.

## 5. Proposed Architecture

1. **Clean Inclusions**:
   Include standard library dependencies directly without redundant imports:
   `include types`, `include option`, `include vec`, `include map`, `include time`, `include thread`, `include stdio`.
   Import `i64_to_str` from `string.legacy`.
2. **String Map Storage**:
   Provide helper `_log_str_map()` using canonical `hash_string` and `map_str_eq`.
   Pass string pointers as `int` words `((s as ptr) as int)` into `map_insert`.
3. **In-Place Entity Mutation**:
   Functions modifying `LogRecord` and `Span` (`log_record_field`, `log_record_field_int`, `span_field`)
   take `ref` parameters and mutate records in place without returning by value, preserving variable ownership.
4. **Field Access Order Invariance**:
   In `span_close`, read integer scalar field `s.start` before accessing string field `s.name`.
5. **Full Export Surface**:
   Publish all log level constants, output format constants, entities (`LogRecord`, `Logger`, `Span`),
   constructors, emission functions (`log_info`, `log_error`, `log_info_f`, etc.), and span helpers.

## 6. Design Decisions

- **Direct String Concatenation**: Using language-native `+` with `i64_to_str` completely decouples
  the structured logger from external string builder internal representations, improving reliability
  and reducing compile times.
- **Reference Semantics for Mutating Helpers**: In-place mutation via `ref rec: LogRecord` avoids
  allocating intermediate wrapper records during multi-field chaining.

## 7. Implementation Plan

1. Remediate `stdlib/vir/log/structured.vri`:
   - Replace conflicting headers with canonical module inclusions.
   - Refactor constants to standard `=` syntax.
   - Refactor entities to canonical field layout.
   - Use `_log_str_map()` with `hash_string` and `map_str_eq`.
   - Implement `_format_text` and `_format_json` with non-moving pattern matching (`case opt`).
   - Fix field read order in `span_close`.
   - Add comprehensive `export` statement.
2. Author contract test `tests/spec_gap_contract/test_stdlib_structured_log_contract.vri`.
3. Validate compilation and execution across `-O0..-O3`.
4. Update VPS papers and validate registry.

## 8. Compatibility

- Fully backward-compatible with intended tracing and structured logging API conventions.
- Eliminates non-compiling syntax and unresolved imports.

## 9. Migration

- External consumers import `log.structured` and access canonical functions directly.

## 10. Validation Plan

- `./bin/virc stdlib/vir/log/structured.vri --check --json` passes with 0 diagnostics.
- Contract test passes 5/5 assertions (`STRUCTURED_LOG_MODULE_CONTRACT_OK`) across `-O0`, `-O1`, `-O2`, `-O3`.

## 11. Risks

- None. Fixes existing non-compiling source and adheres strictly to Vir 2.0 language specifications.

## 12. Rollback Strategy

- Revert `stdlib/vir/log/structured.vri` via Git revision tracking if regressions occur.

## 13. Exit Criteria

- [x] Zero diagnostics on `./bin/virc stdlib/vir/log/structured.vri --check --json`.
- [x] All public exports accessible from external consumer.
- [x] Multi-tier build passes `-O0..-O3`.
- [x] Reciprocal paper links established and verified via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0016`: The structured logging module imports non-exported map symbols.

### Plans
- None.

### Reports
- `STLB-RPT-0031`: Verified remediation of structured logging module dependencies and exports.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0031 for structured logging module remediation |
