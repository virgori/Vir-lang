---
id: "STLB-PLN-0035"
type: "PLAN"
domain: "STLB"
title: "Define canonical API specification for PostgreSQL module"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "database"
  - "postgresql"
  - "network"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0024"
  plans: []
  reports:
    - "STLB-RPT-0035"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "postgresql"
  - "api-registry"
  - "database"
---

# STLB-PLN-0035 — Define canonical API specification for PostgreSQL module

## 1. Objective

Establish an authoritative, schema-conforming standard library API specification for the
PostgreSQL client module (`net.postgres` at `stdlib/vir/net/postgres.vri`) at `stdlib/registry/postgres.md`,
documenting its boundary, entities, wire protocol v3 message encoders, backend parser functions,
and tabular result builder to resolve `STLB-ISS-0024`.

## 2. Source Issues

- `STLB-ISS-0024`: The PostgreSQL module lacks a canonical API specification (Status: OPEN).

## 3. Scope

### In Scope
- Authoring a schema-conforming API registry document `stdlib/registry/postgres.md` adhering to `stdlib/registry/SCHEMA.md`.
- Classification of `net.postgres` as public experimental (`status: draft`).
- Documenting complete public entities (`PgConnParams`, `PgMessage`, `PgColumn`, `PgRow`, `PgResult`).
- Documenting protocol constants (message types, response codes, PostgreSQL OIDs).
- Documenting protocol serialization and deserialization functions (`pg_startup_message`, `pg_simple_query`, `pg_parse`, `pg_bind`, `pg_execute`, `pg_sync`, `pg_terminate`, `pg_password_message`, `pg_parse_message`, `pg_parse_row_desc`, `pg_parse_data_row`, `pg_result_new`, `pg_result_column_index`, `pg_row_get`).
- Verifying the existing external consumer contract test `tests/spec_gap_contract/test_stdlib_postgres_contract.vri` across `-O0..-O3`.
- Linking reciprocal VPS papers and updating registry.

### Out of Scope
- Implementation of higher-level connection pooling or ORM layers (belongs in application ecosystem).
- TLS tunnel transport implementation (provided by standalone `tls` module).

## 4. Current Architecture

`stdlib/vir/net/postgres.vri` was remediated under `STLB-PLN-0027` and `STLB-RPT-0027` to eliminate keyword collisions and syntax issues. It exports pure-Vir PostgreSQL Wire Protocol v3 message framing, but lacked an entry in `stdlib/registry/`, leaving its public/internal boundary and API stability undefined.

## 5. Proposed Architecture

1. **Registry Document (`stdlib/registry/postgres.md`)**:
   Author the specification matching `SCHEMA.md` with:
   - Frontmatter defining module `postgres`, title, summary, source mapping `net.postgres`, and `status: draft`.
   - Clear architectural boundary table distinguishing wire protocol framing from socket transport.
   - Comprehensive migration map and API index tables.
   - Per-symbol markdown specifications for entities and protocol routines.
2. **Verification Suite**:
   Rely on `tests/spec_gap_contract/test_stdlib_postgres_contract.vri` verifying wire-level encoding, v3 startup packets, query framing, parse/bind extended queries, and tabular row parsing across `-O0..-O3`.

## 6. Design Decisions

- **Pure-Vir Wire Protocol**: Does not bind `libpq`, allowing zero-dependency portable compilation on macOS, Linux, and future embedded/WASM targets.
- **Flat Namespace Representation**: Registered under module `postgres` in `stdlib/registry/` while maintaining physical source path `stdlib/vir/net/postgres.vri`.

## 7. Implementation Plan

1. Author `stdlib/registry/postgres.md` conforming to `SCHEMA.md`.
2. Verify contract test `tests/spec_gap_contract/test_stdlib_postgres_contract.vri` across `-O0`, `-O1`, `-O2`, `-O3`.
3. Author verification report `STLB-RPT-0035`.
4. Update `STLB-ISS-0024` status to `RESOLVED`.
5. Validate paper registry with `./paper registry --write && ./paper validate`.

## 8. Compatibility

- Fully backward-compatible with existing consumers importing from `net.postgres`.

## 9. Migration

- External consumers continue importing from `net.postgres`; future namespace alias `postgres` will map identically.

## 10. Validation Plan

- `./paper registry --check` and `./paper validate` pass without schema or broken link errors.
- Contract test passes 7/7 checks across all four optimization tiers.

## 11. Risks

- None. Documents existing tested source without altering runtime bytecode.

## 12. Rollback Strategy

- Revert `stdlib/registry/postgres.md` via Git revision tracking if documentation changes are rejected.

## 13. Exit Criteria

- [x] Canonical registry specification `stdlib/registry/postgres.md` created.
- [x] All exported entities and functions documented.
- [x] External consumer contract tests pass across `-O0..-O3`.
- [x] Reciprocal paper links verified via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0024`: The PostgreSQL module lacks a canonical API specification.
- `STLB-ISS-0011`: The PostgreSQL module fails compilation on reserved keywords.

### Plans
- None.

### Reports
- `STLB-RPT-0035`: Verified canonical API specification for PostgreSQL module.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0035 for PostgreSQL canonical API specification |
