---
id: "STLB-PLN-0020"
type: "PLAN"
domain: "STLB"
title: "Repair snapshot test module and define canonical API contract"
status: "COMPLETED"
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
  plans: []
  reports:
    - "STLB-RPT-0020"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "snapshot"
  - "api-contract"
  - "vps"
---

# STLB-PLN-0020 — Repair snapshot test module and define canonical API contract

## 1. Objective

Restore buildability and semantic conformance to the registered standard library
`test.snapshot` module (`stdlib/vir/test/snapshot.vri`) by updating import paths to
canonical builder and map symbols, replacing invalid parameter block syntax with
canonical signatures, resolving loop string slicing affine move violations, adding
module export declarations, and authoring a canonical API specification in
`stdlib/registry/snapshot.md` to resolve `STLB-ISS-0010` and `STLB-ISS-0023`.

## 2. Source Issues

- `STLB-ISS-0010` — The snapshot test module references unavailable builder functions (P1/S2).
- `STLB-ISS-0023` — The snapshot test module lacks a canonical API specification (P1/S4).

## 3. Scope

### In Scope

- eliminate conflicting include/import headers in `stdlib/vir/test/snapshot.vri`;
- import `StringBuilder` and `sb_*` helpers from `builder`;
- initialize string hash map with `hash_string` and `map_str_eq` from `map`;
- replace affine string slicing in `_split_lines` with non-moving pointer byte scanning
  and `str_from_bytes`;
- export public snapshot types and functions;
- author schema-conforming API registry contract at `stdlib/registry/snapshot.md`;
- create external consumer contract test `tests/spec_gap_contract/test_stdlib_snapshot_contract.vri`.

### Out of Scope

- modifying compiler borrow checker or parser syntax;
- persistent disk filesystem interactions (reserved for `fs`);
- altering general test suite scheduling in `test.vri`.

## 4. Current Architecture

`stdlib/stdlib.vri:209` registers `test.snapshot = test/snapshot.vri`. The source implementation
referenced a non-existent `str` module for `StringBuilder`, had conflicting includes/imports
for `option`, `vec`, and `map`, used semicolon syntax in entity definitions, lacked module exports,
and triggered `E5001` borrow check failures on loop string slicing. Furthermore, no canonical API
specification existed under `stdlib/registry/`.

## 5. Proposed Architecture

`test.snapshot` provides an in-process snapshot store and comparison utility. It models
`SnapshotStore` over a hash map (`Map`), captures diffs line-by-line via `snapshot_diff`,
records mismatches or updates golden files in `update_mode`, and formats summary statistics.
The module is documented in `stdlib/registry/snapshot.md` conforming to `SCHEMA.md`.

## 6. Design Decisions

### Decision 1 — Canonical builder dependency from `builder`

**Decision:** Import `StringBuilder`, `sb_new`, `sb_append`, `sb_build`, and `sb_free` from `builder`.

**Rationale:** `stdlib/vir/str/builder.vri` (registered as `builder`) is the standard mutable string
construction utility in the Vir standard library.

### Decision 2 — Non-moving byte scanning for line splitting

**Decision:** Use `(s as ptr) as int` and `native_read_u8` inside `_split_lines` combined with
`str_from_bytes`.

**Rationale:** Passing `s` to `str_byte_at` or `str_slice` within a loop moves the affine string value,
triggering `E5001`. Scanning raw address bytes eliminates borrow moves while cleanly generating line tokens.

## 7. Implementation Plan

### Phase 1 — Implementation repair

- files/modules: `stdlib/vir/test/snapshot.vri`;
- changes: update import headers, standardize entity fields with comma separators, fix function
  parameter blocks, modernize line splitting, export public symbols;
- dependencies: active `./bin/virc`;
- expected result: `./bin/virc stdlib/vir/test/snapshot.vri --check --json` passes with 0 diagnostics.

### Phase 2 — API registry specification

- files/modules: `stdlib/registry/snapshot.md`;
- changes: author schema-conforming specification defining exported symbols, lifecycle,
  parameters, and migration mapping;
- dependencies: `stdlib/registry/SCHEMA.md`;
- expected result: complete and valid API specification.

### Phase 3 — Verification and VPS closure

- files/modules: `tests/spec_gap_contract/test_stdlib_snapshot_contract.vri`, `STLB-RPT-0020`;
- changes: execute consumer test across `-O0`, `-O1`, `-O2`, `-O3`, validate paper registry,
  and update linked issues;
- dependencies: `./paper registry --write`, `./paper validate`;
- expected result: 100% green verification, 0 paper validation errors.

## 8. Compatibility

- Fully preserves existing public identifiers: `SnapshotStore`, `snapshot_store_new`,
  `snapshot_load`, `snapshot_assert`, `snapshot_diff`, `snapshot_serialize`, `snapshot_summary`.

## 9. Migration

Consumers replace unparseable legacy parameter block conventions with standard calls.

## 10. Validation Plan

- Verify module check: `./bin/virc stdlib/vir/test/snapshot.vri --check --json` exits 0 with 0 diagnostics.
- Verify consumer contract execution: `tests/spec_gap_contract/test_stdlib_snapshot_contract.vri`
  at `-O0`, `-O1`, `-O2`, `-O3`.
- Verify VPS integrity: `./paper registry --write && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Map string key hashing mismatch | Low | High | Preconfigured with `hash_string` and `map_str_eq` |
| Memory leaks on `StringBuilder` | Low | Medium | Explicit `sb_free` invoked after `sb_build` in all diff and summary paths |

## 12. Rollback Strategy

Revert changes to `stdlib/vir/test/snapshot.vri` and remove `stdlib/registry/snapshot.md`.
Leave issues `STLB-ISS-0010` and `STLB-ISS-0023` in `OPEN` status.

## 13. Exit Criteria

- [x] `stdlib/vir/test/snapshot.vri` compiles with zero diagnostics under active `./bin/virc`.
- [x] `stdlib/registry/snapshot.md` authored according to `SCHEMA.md`.
- [x] External consumer contract test passes across `-O0`, `-O1`, `-O2`, and `-O3`.
- [x] `STLB-RPT-0020` accepted with conclusion `READY_FOR_CLOSE`.
- [x] VPS validation succeeds with 0 errors.

## 14. Related Papers

- `STLB-ISS-0010`: The snapshot test module references unavailable builder functions
- `STLB-ISS-0023`: The snapshot test module lacks a canonical API specification
- `STLB-RPT-0020`: Snapshot test module and API contract verification report

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored and completed plan resolving STLB-ISS-0010 and STLB-ISS-0023 with verified snapshot test implementation and canonical API registry |
