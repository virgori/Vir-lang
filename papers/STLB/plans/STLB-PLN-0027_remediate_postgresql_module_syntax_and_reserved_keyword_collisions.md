---
id: "STLB-PLN-0027"
type: "PLAN"
domain: "STLB"
title: "Remediate PostgreSQL module syntax and reserved keyword collisions"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "database"
  - "postgresql"
  - "network"
  - "syntax-migration"
related:
  issues:
    - "STLB-ISS-0011"
  plans: []
  reports:
    - "STLB-RPT-0027"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "postgresql"
  - "syntax"
  - "wire-protocol"
---

# STLB-PLN-0027 — Remediate PostgreSQL module syntax and reserved keyword collisions

## 1. Objective

Remediate compilation failures and modern syntax mismatches in `stdlib/vir/net/postgres.vri` (`net.postgres`) so that the registered standard-library module passes parser, semantic, borrow, and codegen validation without errors, exports its full wire protocol surface cleanly, and can be imported and executed by external stdlib consumers across all optimization tiers (`-O0` to `-O3`).

## 2. Source Issues

- `STLB-ISS-0011`: The PostgreSQL module uses a reserved keyword as a field name.
- `STLB-ISS-0024`: The PostgreSQL module lacks a canonical API specification (tracked as related API specification).

## 3. Scope

### In Scope
- Eliminate conflicting module dependencies (`include` combined with `import` for the same modules).
- Resolve reserved keyword collision on `port` field in `PgConnParams` by standardizing to `port_num: int`.
- Replace legacy `%` operator with Vir canonical `mod` operator.
- Replace text-oriented `StringBuilder` with binary-safe `Buffer` framing to support embedded NUL bytes and arbitrary packet payloads.
- Ensure correct borrow semantics (`ref` parameters, immutable `let` vs mutable `var`).
- Provide explicit public exports for protocol constants, entity types, wire builders, and response parsers.
- Add comprehensive contract verification test in `tests/spec_gap_contract/test_stdlib_postgres_contract.vri` verified at `-O0`, `-O1`, `-O2`, and `-O3`.

### Out of Scope
- Full interactive TCP network client loop or TLS encryption (covered by higher-level database adapters or `net.pool`).
- Modifying compiler parser keywords or compiler CSP `port` channel implementation.

## 4. Current Architecture

The `net.postgres` module implements the PostgreSQL Frontend/Backend Protocol (v3) wire format in pure Vir. Previously, the module suffered from multiple syntax and compiler compatibility issues:
1. `E2115`: Conflicted `include` and `import` directives for core preludes.
2. `E1001`: Used reserved language keyword `port` as an entity field name in `PgConnParams`.
3. `E1001`: Used `%` for modulo remainder instead of canonical `mod`.
4. Runtime abort: `StringBuilder.build` panics on embedded NUL characters, which are pervasive in PostgreSQL binary protocol headers and strings.
5. Incomplete export surface: Missing `export` statements, preventing external consumers from referencing module symbols through `stdlib/stdlib.vri`.

## 5. Proposed Architecture

1. **Clean Prelude Inclusion**:
   Use canonical `include` directives for fundamental preludes (`types`, `option`, `result`, `vec`), and import only external helper modules (`buffer`, `string.legacy`, `map`).
2. **Identifier Standardization**:
   Standardize network port configuration to `port_num: int` across entity definitions, consistent with `net.url` (`Url.port_num`).
3. **Binary Framing with Buffer**:
   Replace `StringBuilder` with `Buffer` from `mem/buffer.vri`. All outgoing wire packets (`pg_startup_message`, `pg_simple_query`, `pg_parse`, `pg_bind`, `pg_execute`, `pg_sync`, `pg_terminate`, `pg_password_message`) construct binary payloads into a growable buffer, patch packet length headers via `_pg_patch_i32`, and produce length-bearing strings via `str_from_bytes(b.data, b.len)` before releasing buffer memory.
4. **Explicit Public Surface**:
   Publish explicit `export` lists for all message tags, response types, type OIDs, entity models, and protocol encoding/decoding functions.

## 6. Design Decisions

- **Buffer over StringBuilder for Binary Wire**: PostgreSQL protocol messages contain binary big-endian lengths with embedded zero bytes (`0x00`). `StringBuilder` is strictly validated for text without embedded NULs, whereas `Buffer` accommodates arbitrary octet sequences safely.
- **`port_num` Field Naming**: Matches the active standard convention established in `stdlib/vir/net/url.vri`.
- **Zero-Allocation Byte Reading**: Wire parsers (`_pg_read_i32`, `_pg_read_i16`) read directly from raw memory pointers using `native_read_u8` to avoid moving strings or heap allocation.

## 7. Implementation Plan

1. Update imports in `stdlib/vir/net/postgres.vri`: remove redundant `import from option/result/vec`, import `Buffer` routines from `buffer`.
2. Rename `port` to `port_num` in `PgConnParams`.
3. Update `_pg_put_i32` and `_pg_put_i16` to take `ref b: Buffer` and use `mod 256`.
4. Implement `_pg_patch_i32`, `_pg_append_str`, and `_pg_buf_finish` helpers.
5. Refactor all protocol encoders to construct packets using `Buffer`.
6. Add explicit `export` directives at the end of `stdlib/vir/net/postgres.vri`.
7. Author `tests/spec_gap_contract/test_stdlib_postgres_contract.vri` covering connection params, startup packet, simple query, extended query, password authentication, row description decoding, and result container operations.
8. Validate across `-O0`, `-O1`, `-O2`, and `-O3`.

## 8. Compatibility

Changes to `PgConnParams.port_num` align with Vir naming guidelines and avoid the reserved language keyword `port`. Existing code previously could not compile due to `E1001`, so no working consumer code is broken.

## 9. Migration

Consumers referencing `params.port` must use `params.port_num`. All protocol encoding and parsing functions retain their existing signatures.

## 10. Validation Plan

1. Verify `./bin/virc stdlib/vir/net/postgres.vri --check` returns 0 diagnostics.
2. Compile and run `tests/spec_gap_contract/test_stdlib_postgres_contract.vri` across `-O0`, `-O1`, `-O2`, and `-O3`.
3. Ensure all 7 contract checks pass and output ends with `POSTGRES_MODULE_CONTRACT_OK`.
4. Validate that existing stdlib and module resolver tests remain green.

## 11. Risks

- **Risk**: Packet length calculation mismatch when encoding strings with multi-byte UTF-8 sequences.
- **Mitigation**: Packet lengths are patched using actual buffer byte counts (`b.len`) rather than character counts.

## 12. Rollback Strategy

If regressions occur, `stdlib/vir/net/postgres.vri` can be reverted to its previous commit state without affecting unrelated stdlib modules.

## 13. Exit Criteria

- [x] Registered module passes `./bin/virc stdlib/vir/net/postgres.vri --check` with 0 diagnostics.
- [x] Public exports resolve from external consumer through `stdlib/stdlib.vri`.
- [x] Dedicated multi-tier contract test passes across `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Completed PLAN and accepted REPORT linked to STLB-ISS-0011.

## 14. Related Papers

### Issues
- `STLB-ISS-0011`: The PostgreSQL module uses a reserved keyword as a field name.
- `STLB-ISS-0024`: The PostgreSQL module lacks a canonical API specification.

### Reports
- `STLB-RPT-0027`: Verified Remediation of PostgreSQL Module Syntax and Reserved Keyword Collisions.

## 15. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Initial authored implementation plan for STLB-ISS-0011. |
