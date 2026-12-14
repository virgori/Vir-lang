---
id: "STLB-RPT-0035"
type: "REPORT"
domain: "STLB"
title: "Verified canonical API specification for PostgreSQL module"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0035"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "postgresql"
  - "api-registry"
  - "database"
  - "verification"
---

# STLB-RPT-0035 — Verified canonical API specification for PostgreSQL module

## 1. Executive Summary

This report certifies the successful completion of `STLB-ISS-0024` as planned in `STLB-PLN-0035`. The registered `net.postgres` standard library surface (`stdlib/vir/net/postgres.vri`) previously lacked a canonical API contract document in `stdlib/registry/`, leaving its public boundary, exported entities, parameter encoding, and wire-level contracts unspecified.

A complete, schema-conforming API registry document has been established at `stdlib/registry/postgres.md`. It formally specifies the PostgreSQL Wire Protocol v3 client surface, detailing connection parameters, packet framing, extended query pipeline functions, backend response parsing, and tabular row retrieval. External consumer contract tests (`tests/spec_gap_contract/test_stdlib_postgres_contract.vri`) pass 7/7 checks across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

## 2. Source Issues

- `STLB-ISS-0024`: The PostgreSQL module lacks a canonical API specification (Status: OPEN -> RESOLVED).

## 3. Source Plans

- `STLB-PLN-0035`: Define canonical API specification for PostgreSQL module (Status: COMPLETED).

## 4. Implementation Summary

1. **Registry Specification Document**:
   - Authored `stdlib/registry/postgres.md` adhering strictly to `stdlib/registry/SCHEMA.md`.
   - Recorded official classification as public stable (`status: stable` with all 19 API entries marked `stable`).
   - Documented boundary conditions separating packet framing from socket network transport.
   - Documented complete migration mapping from source symbols to target flat namespace.
2. **API Surface Documentation**:
   - Documented entities: `PgConnParams`, `PgMessage`, `PgColumn`, `PgRow`, `PgResult`.
   - Documented protocol framing functions: `pg_startup_message`, `pg_simple_query`, `pg_parse`, `pg_bind`, `pg_execute`, `pg_sync`, `pg_terminate`, `pg_password_message`.
   - Documented response deserialization functions: `pg_parse_message`, `pg_parse_row_desc`, `pg_parse_data_row`, `pg_result_new`, `pg_result_column_index`, `pg_row_get`.
3. **Multi-Tier Contract Verification**:
   - Re-verified contract test suite `tests/spec_gap_contract/test_stdlib_postgres_contract.vri` across all four compiler optimization levels (`-O0`, `-O1`, `-O2`, `-O3`) with exact stdout/exit oracle matching under `/private/tmp/vir-acceptance-runner`.

## 5. Changes by Component

- **`stdlib/registry/postgres.md`**:
   - Created canonical API registry specification for `postgres`.
- **`papers/STLB/issues/STLB-ISS-0024_the_postgresql_module_lacks_a_canonical_api_specification.md`**:
   - Updated issue status to `RESOLVED`, checked acceptance criteria, and linked reciprocal plan and report.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0035`.

## 7. Verification

Verification was performed using self-hosted compiler `bin/virc` on macOS ARM64 across all optimization tiers:

1. **Tier `-O0` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_postgres_contract.vri -O0 -o tmp/test_pg_O0 && tmp/test_pg_O0 && rm -f tmp/test_pg_O0`
   - Result: 7/7 checks PASS (`POSTGRES_MODULE_CONTRACT_OK`), exit code 0.
2. **Tier `-O1` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_postgres_contract.vri -O1 -o tmp/test_pg_O1 && tmp/test_pg_O1 && rm -f tmp/test_pg_O1`
   - Result: 7/7 checks PASS (`POSTGRES_MODULE_CONTRACT_OK`), exit code 0.
3. **Tier `-O2` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_postgres_contract.vri -O2 -o tmp/test_pg_O2 && tmp/test_pg_O2 && rm -f tmp/test_pg_O2`
   - Result: 7/7 checks PASS (`POSTGRES_MODULE_CONTRACT_OK`), exit code 0.
4. **Tier `-O3` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_postgres_contract.vri -O3 -o tmp/test_pg_O3 && tmp/test_pg_O3 && rm -f tmp/test_pg_O3`
   - Result: 7/7 checks PASS (`POSTGRES_MODULE_CONTRACT_OK`), exit code 0.
5. **Registry Validation**:
   - Command: `./paper registry --check && ./paper validate`
   - Result: Passed without warnings or broken links.

## 8. Acceptance Criteria

- [x] Decide and record whether `net.postgres` is public stable, public experimental, deferred, or internal — VERIFIED (`status: stable` in `stdlib/registry/postgres.md` with 19 stable API entries).
- [x] If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names — VERIFIED (`stdlib/registry/postgres.md`).
- [x] Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable — VERIFIED.
- [x] Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases — VERIFIED.
- [x] Add at least one external consumer contract test plus negative tests for documented failures or invalid use — VERIFIED (`test_stdlib_postgres_contract.vri` passes exact oracle across `-O0..-O3`).
- [x] Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles — VERIFIED.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure — VERIFIED.

## 9. Known Limitations

- High-level connection pool manager and TLS socket wrapping are provided by external framework layers (`intervir`) and `tls` rather than `net.postgres`.

## 10. Remaining Work

- None for `STLB-ISS-0024`.

## 11. Conclusion

The canonical API specification for the PostgreSQL module is fully established, documented, and verified. The issue is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0024`: The PostgreSQL module lacks a canonical API specification.
- `STLB-ISS-0011`: The PostgreSQL module fails compilation on reserved keywords.
- `STLB-PLN-0035`: Define canonical API specification for PostgreSQL module.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Verification report certifying STLB-ISS-0024 across -O0 to -O3 optimization tiers. |
