---
id: "STLB-RPT-0005"
type: "REPORT"
domain: "STLB"
title: "JSON public export boundary and compatibility migration verification report"
status: "ACCEPTED"
created: "2026-10-15"
updated: "2026-10-15"
owners:
  - "Antigravity Pair Programmer"
components:
  - "stdlib.json"
  - "stdlib.lsp"
  - "conformance.iching"
related:
  issues:
    - "STLB-ISS-0003"
    - "STLB-ISS-0038"
  plans:
    - "STLB-PLN-0006"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "json"
  - "export-boundary"
  - "compatibility"
  - "verification"
---

# STLB-RPT-0005 — JSON public export boundary and compatibility migration verification report

## 1. Executive Summary

This report verifies the successful implementation and closure of `STLB-ISS-0038` and `STLB-PLN-0006`.
The public standard library module `include json` now strictly enforces its canonical export boundary, exposing only `json: JsonNamespace`, public types (`JsonValue`, `JsonType`, `JsonNamespace`), `JSON_MAX_DOCUMENT_BYTES`, and approved constructor functions.
Raw storage implementation helpers (`json_obj_set`, `json_arr_push`, `json_arr_get`, `json_obj_get`, etc.) and generic free functions (`set`, `push`, `get`, `at`, `len`, `clear`, etc.) are eliminated from the public `data/json.vri` export surface.
Unmigrated consumers calling raw helpers under `include json` now predictably fail with compiler diagnostic `E2002: Undefined function or symbol`.
Legacy helpers have been relocated to the compatibility module `stdlib/vir/json/json.vri` (`json.json`), preserving identical semantics including `json_arr_get` returning `JsonValue` (`json_null()` on out-of-bounds) during the deprecation window.
Maintained stdlib callers (`stdlib/vir/lsp/lsp.vri`) and external downstream callers (`Desktop/Repo/iching-vir`) have been migrated to the canonical `json.*` namespace API, verified with zero diagnostics and 100% test passage.

## 2. Source Issues

- `STLB-ISS-0038` — Raw JSON implementation helpers remain exported from the public stdlib surface.
- `ICH-ISS-0006` — Downstream I Ching consumer migration (in `iching-vir`).

## 3. Source Plans

- `STLB-PLN-0006` — Enforce canonical JSON public export boundary and compatibility migration.

## 4. Implementation Summary

1. **Internal Engine (`stdlib/vir/data/json.vri`)**:
   - Internalized raw storage primitives (`_json_obj_set`, `_json_obj_get`, `_json_arr_push`, `_json_arr_get`, `_json_arr_len`, `_json_obj_len`, `_json_deep_equal`, `_json_deep_clone`, etc.).
   - Removed top-level generic free functions (`set`, `push`, `get`, `at`, `clear`, `remove`, `len`, `count`, `size`, `kind`, `contains`, `insert`, etc.) that previously leaked into global consumer scope.
   - Fixed `_json_deep_equal` for `JsonType.Str` to compare string contents via `json_internal_streq` instead of pointer identity.
   - Trimmed public export list to canonical types, `json` namespace instance, and approved constructors.

2. **Compatibility Shim (`stdlib/vir/json/json.vri`)**:
   - Implemented complete compatibility layer for `json.json` module mapping legacy camelCase and snake_case helpers to canonical methods.
   - Preserved `json_arr_get` signature returning `JsonValue` (and `json_null()` on out-of-bounds) to prevent semantic divergence.
   - Added to `tests/test_stdlib_modules.sh` verification matrix.

3. **Internal LSP Server Caller (`stdlib/vir/lsp/lsp.vri`)**:
   - Migrated 35 `json_obj_set` call sites and 2 `json_arr_push` call sites to `json.set` and `json.push`.
   - Updated variable declarations to `var` where mutated via `ref`.
   - Replaced `json_null()`, `json_string()`, etc., with canonical constructor access.

4. **External Downstream Consumer (`iching-vir`)**:
   - Migrated `libiching/presentation/hexagram_json.vri`, `libiching/engine.vri`, `libiching/presentation/ai_prompt.vri`, and `libiching/infra/iching_handler.vri` to canonical `json.set`, `json.push`, and direct `JsonValue` tag inspection.
   - Ran full test suite `tests/test_json_stdlib.vri` with `virc`, passing all 9/9 test categories.

5. **Test Fixtures & Registry**:
   - Created positive E2E test `tests/strict_v2/json_canonical_consumer_e2e.vri`.
   - Created negative rejection test `tests/strict_v2/json_raw_helpers_rejected.vri` verifying `E2002`.
   - Created compatibility test `tests/strict_v2/json_compat_consumer_e2e.vri` verifying `include json.json`.
   - Integrated all tests into `run_tests.sh` Group 3 (min and full modes).
   - Updated `stdlib/registry/json.md` with migration map and compatibility source entries, passing `tools/check_registry_naming.py`.

## 5. Changes by Component

### `stdlib/vir/data/json.vri`
- change: Prefixed raw storage helpers with `_json_...`, removed free generic functions (`set`, `push`, etc.), fixed string comparison in `_json_deep_equal`, and trimmed export declaration.
- reason: Prevent unqualified symbol leakage through `include json` into external consumer scope.
- impact: Strict export boundary; external callers must use `json.*` namespace.

### `stdlib/vir/json/json.vri`
- change: Expanded compatibility wrappers for legacy callers during deprecation window.
- reason: Preserve backward compatibility for callers using `include json.json`.
- impact: Downstream callers can smoothly transition without broken builds.

### `stdlib/vir/lsp/lsp.vri`
- change: Migrated from raw `json_obj_set`/`json_arr_push` to canonical `json.set`/`json.push`.
- reason: Internal stdlib caller must eat its own dogfood and adhere to canonical public surface.
- impact: Clean compilation without deprecated helper usage.

### `stdlib/registry/json.md`
- change: Updated source entries to include `json.json` compatibility module and added migration map mappings for `json_obj_set`, `json_arr_push`, and `json_arr_get`.
- reason: Complete governance documentation matching verified code state.
- impact: Conforms to `tools/check_registry_naming.py`.

### `run_tests.sh` & `tests/test_stdlib_modules.sh`
- change: Added `json.vri` and `json/json.vri` to stdlib module check; added `json_canonical_consumer_e2e.vri`, `json_compat_consumer_e2e.vri`, and `json_raw_helpers_rejected.vri` to Group 3.
- reason: Automated regression protection across test suites.
- impact: Permanent verification coverage.

## 6. Deviations from Plan

No material architectural deviations from `STLB-PLN-0006`. During testing of canonical deep equality, `_json_deep_equal` string comparison was identified as using pointer equality `==` rather than `json_internal_streq`. This bug was resolved inline, ensuring full fidelity for cloned and parsed string comparisons.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `tests/strict_v2/json_canonical_consumer_e2e.vri` | PASS | 10/10 assertions `true` (object ops, array ops, getInt/getBool, deepClone, deepEqual, parse round-trip) |
| `tests/strict_v2/json_raw_helpers_rejected.vri` | PASS | Diagnostics match `# EXPECT_DIAGNOSTIC: E2002` |
| `tests/strict_v2/json_compat_consumer_e2e.vri` | PASS | 6/6 assertions `true` under `include json.json` (including OOB returning `JsonType.Null`) |
| `stdlib/vir/test/json_matrix_vtest.vri` | PASS | Comprehensive test matrix compiles and runs with exit code 0 |
| `tests/test_stdlib_modules.sh` | PASS | All 14 stdlib modules (including `json.vri` and `json/json.vri`) compile to LIR |
| `tools/check_registry_naming.py stdlib/registry/json.md` | PASS | 0 naming violations detected |
| Downstream `iching-vir` `tests/test_json_stdlib.vri` | PASS | All 9/9 test categories pass (exit code 0) |

### Regression

- Ran Group 3 full test suite under `run_tests.sh 3`: 72/72 PASS (100% PASS).
- Ran complete regression test suite under `./run_tests.sh min`: 884/884 PASS across all 31 groups (100% PASS).
- Zero broken tests, regressions, or diagnostic mismatches.

### Conformance

- Complies with RFC 8259 JSON grammar.
- Complies with VIR Paper Standard (VPS) governance.
- Zero `virc` compiler warnings or diagnostics on canonical and compatibility sources.

## 8. Acceptance Criteria

- [x] Inventory every raw/free JSON symbol reachable through `include json`, classify it as canonical, compatibility-only, or internal, and identify all maintained stdlib callers.
  *(Evidence: `STLB-PLN-0006` Section 4 & 5 inventory; `stdlib/vir/lsp/lsp.vri` identified and migrated).*
- [x] Define an explicit compatibility window and removal decision for raw object/array helpers; do not silently break consumers.
  *(Evidence: `STLB-PLN-0006` Section 6 Decision 2; `stdlib/vir/json/json.vri` retained under `include json.json`).*
- [x] Make the registered `json` entry expose only the approved canonical API after the compatibility gate, while retaining implementation access only where intentionally internal.
  *(Evidence: `stdlib/vir/data/json.vri` and `stdlib/vir/json.vri` trimmed; internal helpers prefixed with `_json_...`).*
- [x] Migrate maintained stdlib callers and at least one real external consumer to `json.*` before raw aliases are removed.
  *(Evidence: `stdlib/vir/lsp/lsp.vri` migrated; downstream `iching-vir` migrated and tested).*
- [x] Add a positive external-consumer test for `json.set`/`json.push` and a negative test proving raw helpers are not public at the removal stage.
  *(Evidence: `tests/strict_v2/json_canonical_consumer_e2e.vri` and `tests/strict_v2/json_raw_helpers_rejected.vri` created and wired).*
- [x] Preserve documented missing/null/OOB behavior, especially the semantic difference between raw `json_arr_get` and canonical `json.at`.
  *(Evidence: `json.at` returns `Option of (JsonValue)`; compatibility `json_arr_get` returns `JsonValue` with `json_null()` on OOB; verified in `json_compat_consumer_e2e.vri`).*
- [x] Update `stdlib/registry/json.md` migration status and generated API reports to match the verified source surface.
  *(Evidence: `stdlib/registry/json.md` updated and validated with `tools/check_registry_naming.py`).*
- [x] Run JSON matrix, ownership checking, registry/schema checks, representative consumer tests, and stdlib/module resolver regressions.
  *(Evidence: `json_matrix_vtest.vri`, `tests/test_stdlib_modules.sh`, and `tests/test_json_stdlib.vri` all pass).*
- [x] `./paper registry --check` and `./paper validate` pass.
  *(Evidence: Validated with `./paper validate`).*
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.
  *(Evidence: `STLB-PLN-0006` and `STLB-RPT-0005` reciprocally linked).*

## 9. Known Limitations

- Floating-point JSON number path remains gated under the float gate (`Q4`).
- Unmigrated downstream consumers with legacy `include json` calling `json_obj_set` must update to `json.set` or switch to `include json.json`.

## 10. Remaining Work

None for this issue. Future deprecation and eventual removal of `json.json` compatibility module will be scheduled after downstream migration lifecycle concludes.

## 11. Conclusion

READY_FOR_CLOSE

All acceptance criteria from `STLB-ISS-0038` and `STLB-PLN-0006` are completely met and verified.

## 12. Related Papers

- `STLB-ISS-0038` — Raw JSON implementation helpers remain exported from the public stdlib surface.
- `STLB-ISS-0003` — The public JSON module fails ownership checking.
- `STLB-PLN-0006` — Enforce canonical JSON public export boundary and compatibility migration.
- `ICH-ISS-0006` — Downstream I Ching consumer migration (in `iching-vir`).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-15 | Verification report completed and accepted for STLB-ISS-0038 / STLB-PLN-0006 |
| 2026-11-03 | Verified STLB-ISS-0003 closure evidence; linked STLB-ISS-0003 |
