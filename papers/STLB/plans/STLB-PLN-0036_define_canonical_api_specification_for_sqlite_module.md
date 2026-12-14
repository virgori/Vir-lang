---
id: "STLB-PLN-0036"
type: "PLAN"
domain: "STLB"
title: "Define canonical API specification for SQLite module"
status: "COMPLETED"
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
  plans: []
  reports:
    - "STLB-RPT-0036"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "sqlite"
  - "api-registry"
  - "database"
---

# STLB-PLN-0036 — Define canonical API specification for SQLite module

## 1. Objective

Provide an authoritative classification, implementation boundary, and schema-conforming
API specification in `stdlib/registry/sqlite.md` for both deployment profiles of the SQLite
surface in Vir—the pure Vir experimental database engine (`sqlite`) and the native POSIX FFI
wrapper (`db.sqlite` at `stdlib/vir/db/sqlite.vri`)—to resolve `STLB-ISS-0025`.

## 2. Source Issues

- `STLB-ISS-0025`: The SQLite module lacks a canonical API specification (Status: OPEN).

## 3. Scope

### In Scope
- Authoritative classification of `db.sqlite` as supported native FFI adapter (`status: draft`).
- Alignment of `stdlib/registry/sqlite.md` to document both `sqlite` (pure Vir) and `db.sqlite` (native FFI) under unified namespace `sqlite` per `stdlib/registry/SCHEMA.md`.
- Documenting complete `db.sqlite` entities (`SqliteDb`, `SqliteStmt`, `SqliteRow`, `SqliteValue`).
- Documenting `db.sqlite` operations (`sqlite_open`, `sqlite_open_memory`, `sqlite_close`, `sqlite_exec`, `sqlite_prepare`, `sqlite_bind_*`, `sqlite_step`, `sqlite_column_*`, `sqlite_reset`, `sqlite_finalize`, `sqlite_query`, `sqlite_begin`, `sqlite_commit`, `sqlite_rollback`, `sqlite_last_insert_id`, `sqlite_changes`).
- Verification of external consumer contract test `tests/spec_gap_contract/test_stdlib_sqlite_contract.vri` across `-O0..-O3`.
- Linking reciprocal VPS papers and updating registry.

### Out of Scope
- Full SQLite 3.x compliance certification for the pure Vir engine (tracked separately under `STLB-ISS-0050`).

## 4. Current Architecture

`stdlib/vir/db/sqlite.vri` provides the native libsqlite3 FFI bridge, remediated under `STLB-PLN-0028` and `STLB-RPT-0028`. Meanwhile, `stdlib/vir/sqlite/sqlite.vri` provides the pure Vir B-tree and pager engine. However, `stdlib/registry/sqlite.md` previously only mapped `sqlite.vri`, leaving `db.sqlite` omitted from the canonical registry and its interface boundary undefined.

## 5. Proposed Architecture

1. **Unified Registry Specification (`stdlib/registry/sqlite.md`)**:
   - Update frontmatter `source:` to include both `sqlite` (`vir/sqlite/sqlite.vri`) and `db.sqlite` (`vir/db/sqlite.vri`).
   - Define clear implementation profiles in `## Boundary` comparing pure Vir and native FFI backends.
   - Document the complete `db.sqlite` API table, signatures, parameters, return types, and usage examples.
2. **Multi-Tier Contract Testing**:
   - Utilize existing `tests/spec_gap_contract/test_stdlib_sqlite_contract.vri` verifying database initialization, statements, parameters, rows, and in-memory execution across `-O0..-O3`.

## 6. Design Decisions

- **Single Canonical Registry Entry**: `SCHEMA.md` requires flat namespace documents (`sqlite.md`). Rather than introducing divergent documents, `sqlite.md` explicitly specifies both implementation backends (pure Vir vs. native C FFI).
- **Clear Profile Boundary**: Callers seeking zero-dependency portable compilation choose `sqlite`; callers requiring full SQLite compatibility and performance choose `db.sqlite`.

## 7. Implementation Plan

1. Update `stdlib/registry/sqlite.md` frontmatter, boundary, and `db.sqlite` API specification.
2. Verify contract test `tests/spec_gap_contract/test_stdlib_sqlite_contract.vri` across `-O0`, `-O1`, `-O2`, `-O3`.
3. Author verification report `STLB-RPT-0036`.
4. Update `STLB-ISS-0025` status to `RESOLVED`.
5. Validate paper registry with `./paper registry --write && ./paper validate`.

## 8. Compatibility

- Fully backward-compatible. Preserves all existing imports from `sqlite` and `db.sqlite`.

## 9. Migration

- No code changes required for consumers. Documentation now accurately reflects both available modules.

## 10. Validation Plan

- `./paper registry --check` and `./paper validate` pass without schema or broken link errors.
- Contract test passes 5/5 check groups across all four optimization tiers.

## 11. Risks

- None. Documentation update reflecting existing verified source code.

## 12. Rollback Strategy

- Revert `stdlib/registry/sqlite.md` via Git revision tracking if changes are rejected.

## 13. Exit Criteria

- [x] Canonical registry specification in `stdlib/registry/sqlite.md` covers `db.sqlite`.
- [x] Boundary between pure Vir and native FFI profiles explicitly documented.
- [x] External consumer contract tests pass across `-O0..-O3`.
- [x] Reciprocal paper links verified via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0025`: The SQLite module lacks a canonical API specification.
- `STLB-ISS-0012`: The SQLite module uses unsupported enum payload syntax.
- `STLB-ISS-0050`: Pure Vir SQLite engine full specification.

### Plans
- None.

### Reports
- `STLB-RPT-0036`: Verified canonical API specification for SQLite module.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0036 for SQLite canonical API specification |
