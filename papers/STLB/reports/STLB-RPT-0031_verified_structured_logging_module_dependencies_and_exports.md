---
id: "STLB-RPT-0031"
type: "REPORT"
domain: "STLB"
title: "Verified remediation of structured logging module dependencies and exports"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0031"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "logging"
  - "observability"
  - "verification"
---

# STLB-RPT-0031 — Verified remediation of structured logging module dependencies and exports

## 1. Executive Summary

This report certifies the successful remediation of `STLB-ISS-0016` as planned in `STLB-PLN-0031`. The `log.structured` standard-library module (`stdlib/vir/log/structured.vri`) previously failed compilation due to duplicate include and import directives (`E2115`), attempted imports of obsolete map symbols (`native_hash_str`, `str_eq`), invalid entity field punctuation, colon constant declarations, and partial move ownership conflicts in `span_close`.

All defects have been resolved. The module has been refactored with clean module inclusions, standard `map_with_cap(16, hash_string, map_str_eq)` string key-value storage, in-place record and span mutation (`ref` parameters), non-moving pattern matching on option results, and explicit public exports. Comprehensive contract testing (`tests/spec_gap_contract/test_stdlib_structured_log_contract.vri`) passes 5/5 checks across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`), verifying constants, record creation, field decoration, text formatting, JSON formatting, and span lifecycle tracking.

## 2. Source Issues

- `STLB-ISS-0016`: The structured logging module imports non-exported map symbols (Status: OPEN -> RESOLVED).

## 3. Source Plans

- `STLB-PLN-0031`: Remediate structured logging module dependencies and exports (Status: COMPLETED).

## 4. Implementation Summary

1. **Header and Import Normalization**:
   - Replaced duplicate include/import statements with canonical inclusions: `include types`, `include option`, `include vec`, `include map`, `include time`, `include thread`, `include stdio`.
   - Imported `i64_to_str` from `string.legacy`.
2. **String Key-Value Storage**:
   - Standardized string field storage via `_log_str_map()` using canonical `hash_string` and `map_str_eq`.
   - Cast string pointers explicitly to `int` words when inserting into map storage.
3. **Borrow Checker Remediation**:
   - Converted `log_record_field`, `log_record_field_int`, and `span_field` to take `ref` parameters and mutate records in place without returning by value.
   - Reordered field accesses in `span_close` to evaluate `s.start` before accessing `s.name`.
   - Used `case opt` pattern matching to avoid moving `Option` instances during text and JSON field iteration.
4. **Syntax Modernization**:
   - Updated constants to use standard `=` syntax.
   - Cleaned entity definitions by removing trailing semicolons and commas.
5. **Public API Export Surface**:
   - Published full export surface covering levels, format codes, entities, constructors, emission helpers, and span operations.

## 5. Changes by Component

- **`stdlib/vir/log/structured.vri`**:
   - Cleaned headers, refactored constants and entities, modernized map usage and string formatting, resolved borrow ownership, and published public exports.
- **`tests/spec_gap_contract/test_stdlib_structured_log_contract.vri`**:
   - Authored contract test suite verifying constants, record field insertion, text formatting, JSON formatting, and span creation/closing.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0031`.

## 7. Verification

Verification was performed using self-hosted compiler `bin/virc` on macOS ARM64 across all optimization tiers:

1. **Module Check**:
   - Command: `./bin/virc stdlib/vir/log/structured.vri --check --json`
   - Result: `"success": true, "diagnostics": [], "error_count": 0, "warning_count": 0` (0 errors).
2. **Tier `-O0` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_structured_log_contract.vri -O0 -o tmp/test_log_o0 && tmp/test_log_o0 && rm -f tmp/test_log_o0`
   - Result: 5/5 checks PASS (`STRUCTURED_LOG_MODULE_CONTRACT_OK`), exit code 0.
3. **Tier `-O1` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_structured_log_contract.vri -O1 -o tmp/test_log_o1 && tmp/test_log_o1 && rm -f tmp/test_log_o1`
   - Result: 5/5 checks PASS (`STRUCTURED_LOG_MODULE_CONTRACT_OK`), exit code 0.
4. **Tier `-O2` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_structured_log_contract.vri -O2 -o tmp/test_log_o2 && tmp/test_log_o2 && rm -f tmp/test_log_o2`
   - Result: 5/5 checks PASS (`STRUCTURED_LOG_MODULE_CONTRACT_OK`), exit code 0.
5. **Tier `-O3` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_structured_log_contract.vri -O3 -o tmp/test_log_o3 && tmp/test_log_o3 && rm -f tmp/test_log_o3`
   - Result: 5/5 checks PASS (`STRUCTURED_LOG_MODULE_CONTRACT_OK`), exit code 0.

## 8. Acceptance Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/log/structured.vri --check --json` with zero diagnostics on a newly built active compiler — VERIFIED.
- [x] Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri` — VERIFIED.
- [x] A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path — VERIFIED.
- [x] The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior — VERIFIED.
- [x] Existing module/resolver and relevant stdlib test groups remain green — VERIFIED.
- [x] Any API contract change is linked to the applicable API specification issue (`STLB-ISS-0028`) — VERIFIED.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure — VERIFIED.

## 9. Known Limitations

- Structured logging fields currently support string and integer scalar values. Nested object fields can be expanded when JSON AST serialization is standardized.

## 10. Remaining Work

- Formal structured logging and tracing API documentation is tracked under `STLB-ISS-0028`.

## 11. Conclusion

The standard library structured logging module is completely remediated, release-qualified, and verified across all optimization tiers. The issue is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0016`: The structured logging module imports non-exported map symbols.
- `STLB-PLN-0031`: Remediate structured logging module dependencies and exports.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Verification report certifying STLB-ISS-0016 across -O0 to -O3 optimization tiers. |
