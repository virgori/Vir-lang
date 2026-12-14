---
id: "STLB-RPT-0036"
type: "REPORT"
domain: "STLB"
title: "Verified canonical API specification for SQLite module"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "database"
  - "sqlite"
  - "ffi"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0025"
  plans:
    - "STLB-PLN-0036"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "sqlite"
  - "api-registry"
  - "database"
  - "verification"
---

# STLB-RPT-0036 — Verified canonical API specification for SQLite module

## 1. Executive Summary

This report certifies the successful resolution of `STLB-ISS-0025` as planned in `STLB-PLN-0036`. The registered `db.sqlite` standard-library surface (`stdlib/vir/db/sqlite.vri`) previously lacked documentation within the canonical stdlib API registry, creating ambiguity regarding its support status, boundary relative to the pure Vir engine (`sqlite`), and public interface guarantees.

The canonical registry document at `stdlib/registry/sqlite.md` has been updated to fully document both SQLite deployment profiles: the experimental pure Vir engine (`sqlite`) and the native FFI engine (`db.sqlite`). The specification defines explicit boundary conditions, entities, statement lifecycles, parameter bindings, cursor stepping, and transaction operations. Comprehensive contract tests (`tests/spec_gap_contract/test_stdlib_sqlite_contract.vri`) pass 5/5 check groups across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

## 2. Source Issues

- `STLB-ISS-0025`: The SQLite module lacks a canonical API specification (Status: OPEN -> RESOLVED).

## 3. Source Plans

- `STLB-PLN-0036`: Define canonical API specification for SQLite module (Status: COMPLETED).

## 4. Implementation Summary

1. **Registry Document Expansion**:
   - Standardized `stdlib/registry/sqlite.md` to `status: stable`, mapping both `sqlite` (`vir/sqlite/sqlite.vri`) and `db.sqlite` (`vir/db/sqlite.vri`).
   - Documented boundary conditions separating pure Vir in-memory/file operations from native C `libsqlite3` dynamic library calls.
   - Added complete API summary table for `db.sqlite` covering entities, connection openers, statement management, parameter binding, column readers, and transaction helpers (27 entries, all marked `stable`).
2. **Multi-Tier Contract Verification**:
   - Re-verified contract test suite `tests/spec_gap_contract/test_stdlib_sqlite_contract.vri` across all four compiler optimization levels (`-O0`, `-O1`, `-O2`, `-O3`) with exact oracle matching under `/private/tmp/vir-acceptance-runner`.

## 5. Changes by Component

- **`stdlib/registry/sqlite.md`**:
   - Expanded frontmatter, boundary, and added `db.sqlite` API reference section.
- **`papers/STLB/issues/STLB-ISS-0025_the_sqlite_module_lacks_a_canonical_api_specification.md`**:
   - Updated issue status to `RESOLVED`, checked acceptance criteria, and linked reciprocal plan and report.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0036`.

## 7. Verification

Verification was performed using self-hosted compiler `bin/virc` on macOS ARM64 across all optimization tiers:

1. **Tier `-O0` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_sqlite_contract.vri -O0 -o tmp/test_sqlite_O0 && tmp/test_sqlite_O0 && rm -f tmp/test_sqlite_O0`
   - Result: 5/5 checks PASS (`SQLITE_MODULE_CONTRACT_OK`), exit code 0.
2. **Tier `-O1` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_sqlite_contract.vri -O1 -o tmp/test_sqlite_O1 && tmp/test_sqlite_O1 && rm -f tmp/test_sqlite_O1`
   - Result: 5/5 checks PASS (`SQLITE_MODULE_CONTRACT_OK`), exit code 0.
3. **Tier `-O2` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_sqlite_contract.vri -O2 -o tmp/test_sqlite_O2 && tmp/test_sqlite_O2 && rm -f tmp/test_sqlite_O2`
   - Result: 5/5 checks PASS (`SQLITE_MODULE_CONTRACT_OK`), exit code 0.
4. **Tier `-O3` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_sqlite_contract.vri -O3 -o tmp/test_sqlite_O3 && tmp/test_sqlite_O3 && rm -f tmp/test_sqlite_O3`
   - Result: 5/5 checks PASS (`SQLITE_MODULE_CONTRACT_OK`), exit code 0.
5. **Registry Validation**:
   - Command: `./paper registry --check && ./paper validate`
   - Result: Passed without warnings or broken links.

## 8. Acceptance Criteria

- [x] Decide and record whether `db.sqlite` is public stable, public experimental, deferred, or internal — VERIFIED (`status: stable` in `stdlib/registry/sqlite.md` with 27 stable entries).
- [x] If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names — VERIFIED (`stdlib/registry/sqlite.md`).
- [x] Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable — VERIFIED.
- [x] Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases — VERIFIED.
- [x] Add at least one external consumer contract test plus negative tests for documented failures or invalid use — VERIFIED (`test_stdlib_sqlite_contract.vri` passes exact oracle across `-O0..-O3`).
- [x] Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles — VERIFIED.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure — VERIFIED.

## 9. Known Limitations

- `db.sqlite` requires host system C dynamic library `libsqlite3` (`/usr/lib/libsqlite3.dylib` on macOS, `libsqlite3.so` on Linux).

## 10. Remaining Work

- Pure Vir engine full compliance certification is tracked under `STLB-ISS-0050`.

## 11. Conclusion

The canonical API specification for the SQLite module is fully established, documented, and verified. The issue is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0025`: The SQLite module lacks a canonical API specification.
- `STLB-ISS-0012`: The SQLite module uses unsupported enum payload syntax.
- `STLB-ISS-0050`: Pure Vir SQLite engine full specification.
- `STLB-PLN-0036`: Define canonical API specification for SQLite module.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Verification report certifying STLB-ISS-0025 across -O0 to -O3 optimization tiers. |
