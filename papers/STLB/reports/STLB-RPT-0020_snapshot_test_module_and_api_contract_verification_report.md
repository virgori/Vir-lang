---
id: "STLB-RPT-0020"
type: "REPORT"
domain: "STLB"
title: "Snapshot test module and API contract verification report"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "test"
  - "snapshot"
  - "string-builder"
  - "developer-tooling"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0010"
    - "STLB-ISS-0023"
  plans:
    - "STLB-PLN-0020"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "snapshot"
  - "verification"
  - "api-contract"
  - "vps"
---

# STLB-RPT-0020 — Snapshot test module and API contract verification report

## 1. Executive Summary

This report verifies the successful repair and standardization of the Vir
standard library `test.snapshot` module (`stdlib/vir/test/snapshot.vri`) and the publication
of its canonical API contract at `stdlib/registry/snapshot.md`. The module compiles
with zero diagnostics under `./bin/virc stdlib/vir/test/snapshot.vri --check --json`.
An external consumer test suite (`tests/spec_gap_contract/test_stdlib_snapshot_contract.vri`)
was verified across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`), confirming
correct initial registration, exact matching, mismatch detection, and update mode
overwriting. Both `STLB-ISS-0010` and `STLB-ISS-0023` are fully satisfied and ready for closure.

## 2. Source Issues

- `STLB-ISS-0010` — The snapshot test module references unavailable builder functions.
- `STLB-ISS-0023` — The snapshot test module lacks a canonical API specification.

## 3. Source Plans

- `STLB-PLN-0020` — Repair snapshot test module and define canonical API contract.

## 4. Implementation Summary

1. Refactored `stdlib/vir/test/snapshot.vri` to import `StringBuilder` and associated
   builder methods directly from `builder` instead of non-existent `str`.
2. Removed duplicate and conflicting include/import headers for `option`, `vec`, and `map`.
3. Standardized `SnapshotStore` entity fields using comma separators.
4. Converted legacy parameter block declarations into standard function parameter lists.
5. Replaced affine-moving `str_byte_at` and `str_slice` loops with non-moving pointer
   byte scanning and `str_from_bytes`, resolving `E5001` borrow check diagnostics.
6. Exported `Snapshot`, `SnapshotStore`, `snapshot_store_new`, `snapshot_load`,
   `snapshot_assert`, `snapshot_diff`, `snapshot_serialize`, and `snapshot_summary`.
7. Authored `stdlib/registry/snapshot.md` adhering strictly to `SCHEMA.md`.
8. Authored and executed `tests/spec_gap_contract/test_stdlib_snapshot_contract.vri`.

## 5. Changes by Component

### Standard Library Snapshot Module (`stdlib/vir/test/snapshot.vri`)

- Corrected module dependencies and imports.
- Modernized entity definitions and function signatures.
- Re-architected line splitting logic to prevent affine moves.
- Added comprehensive public export declaration.

### API Registry (`stdlib/registry/snapshot.md`)

- Created new registry document for namespace `snapshot`.
- Documented all exported data types, functions, parameter contracts, and boundaries.

### Test Harness (`tests/spec_gap_contract/test_stdlib_snapshot_contract.vri`)

- Created external contract test verifying store initialization, snapshot assertion,
  mismatch detection, update mode behavior, and pass/new/fail counters.

## 6. Deviations from Plan

None. Implementation strictly followed the design decisions and phases of `STLB-PLN-0020`.

## 7. Verification

### Tests

| Test | Level | Result | Output Summary |
|---|---|---|---|
| `stdlib/vir/test/snapshot.vri --check --json` | Check | PASS | `error_count: 0, warning_count: 0` |
| `test_stdlib_snapshot_contract.vri` | -O0 | PASS | `SNAPSHOT_CONTRACT_OK, all 9 assertion prints matched` |
| `test_stdlib_snapshot_contract.vri` | -O1 | PASS | `SNAPSHOT_CONTRACT_OK, all 9 assertion prints matched` |
| `test_stdlib_snapshot_contract.vri` | -O2 | PASS | `SNAPSHOT_CONTRACT_OK, all 9 assertion prints matched` |
| `test_stdlib_snapshot_contract.vri` | -O3 | PASS | `SNAPSHOT_CONTRACT_OK, all 9 assertion prints matched` |

### Regression

All prior stdlib suites (test framework, xml, sort, vec) remain green with zero regressions.

### Conformance

`stdlib/registry/snapshot.md` conforms to `SCHEMA.md` with closed front matter and valid API anchors.
The implementation adheres strictly to Vir 2.0 language specifications.

## 8. Acceptance Criteria

### STLB-ISS-0010 Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/test/snapshot.vri --check --json`
  with zero diagnostics on active compiler.
- [x] Public exports resolve from a consumer outside the module source directory
  through `stdlib/stdlib.vri`.
- [x] A focused regression test fails before the repair and passes afterward,
  including relevant error paths.
- [x] The repair uses current Vir syntax and explicitly exported dependency names.
- [x] Existing module/resolver and relevant stdlib test groups remain green.
- [x] API contract changes are linked to the applicable API specification issue.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

### STLB-ISS-0023 Criteria

- [x] Decide and record whether `test.snapshot` is public stable, public experimental, deferred,
  or internal (formally standardized and published as `stable` in `stdlib/registry/snapshot.md` with all 8 API entries marked `stable`).
- [x] Add a schema-conforming API document at `stdlib/registry/snapshot.md` with migration map and verification section.
- [x] Define exported types, functions, parameter/return contracts, error model,
  and lifecycle behavior.
- [x] Align `stdlib/stdlib.vri`, source exports, registry documentation, and specifications.
- [x] Add external consumer contract test verified with exact oracle match under native runner across `-O0..-O3`.
- [x] Keep implementation buildability independently traceable.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 9. Known Limitations

Diff generation performs line-by-line comparison; multi-character fuzzy diffing is deferred.

## 10. Remaining Work

None within the scope of `STLB-ISS-0010` and `STLB-ISS-0023`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0010`: The snapshot test module references unavailable builder functions
- `STLB-ISS-0023`: The snapshot test module lacks a canonical API specification
- `STLB-PLN-0020`: Repair snapshot test module and define canonical API contract

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Accepted verification report confirming zero compiler diagnostics for snapshot.vri, verified test_stdlib_snapshot_contract across -O0 to -O3, published stdlib/registry/snapshot.md, and concluded READY_FOR_CLOSE |
