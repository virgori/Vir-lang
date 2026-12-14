---
id: "STLB-PLN-0028"
type: "PLAN"
domain: "STLB"
title: "Remediate SQLite module syntax and enum payload definitions"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "database"
  - "sqlite"
  - "enum"
  - "syntax-migration"
related:
  issues:
    - "STLB-ISS-0012"
  plans: []
  reports:
    - "STLB-RPT-0028"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "sqlite"
  - "syntax"
  - "enum-payload"
---

# STLB-PLN-0028 — Remediate SQLite module syntax and enum payload definitions

## 1. Objective

Restore buildability, semantic conformance, and full execution capability for
the registered standard library module `db.sqlite` (`stdlib/vir/db/sqlite.vri`).
The module previously failed compilation due to invalid enum payload syntax in
`SqliteValue`, conflicting include/import directives, noncanonical comment tokens,
and unlinked extern symbol declarations.

## 2. Source Issues

- `STLB-ISS-0012`: The SQLite module uses unsupported enum payload syntax (`E1001` in `sqlite.vri:67`).

## 3. Scope

### In Scope
- Remediation of `stdlib/vir/db/sqlite.vri` to canonical Vir v2.0 syntax.
- Replacement of legacy un-named or nested enum payload declarations with canonical Vir typed slots (`val: Type`).
- Elimination of redundant include/import conflicts (`E2115`).
- Correction of single-line block comment toggles (`##`) to canonical comments (`#`).
- Native FFI bridging using `/usr/lib/libsqlite3.dylib` via canonical `extern from`.
- Authoring comprehensive contract test `tests/spec_gap_contract/test_stdlib_sqlite_contract.vri`.
- Verification across optimization tiers `-O0`, `-O1`, `-O2`, `-O3`.

### Out of Scope
- Pure-Vir engine implementation independent of `libsqlite3` (tracked under `STLB-ISS-0050`).
- Unified database interface specification redesign (tracked under `STLB-ISS-0025`).

## 4. Current Architecture

The `db.sqlite` module in `stdlib/vir/db/sqlite.vri` provided convenience wrappers
around SQLite3 C routines. However:
1. `SqliteValue` declared untyped or nested enum payloads (`ValBlob(Vec of (int))`)
   which choked the parser at nested parentheses.
2. Directives combined `include result` and `import ... from result` causing `E2115`.
3. Single-line comments starting with `##` triggered block-comment state machine toggles.
4. Extern C functions were declared as un-located `native_sqlite3_*` without dylib providers.

## 5. Proposed Architecture

1. **Canonical Enum Payloads**:
   ```vir
   enum SqliteValue:
       ValNull
       ValInt(val: int)
       ValFloat(val: float)
       ValText(val: string)
       ValBlob(val: Vec)
   end.
   ```
2. **Canonical Include & Import Layout**:
   Use `include types`, `include alloc`, `include result`, `include option`, `include vec`,
   and selective imports from `string.legacy` (`str_byte_len`) and `string.bridge` (`stringFromCString`).
3. **Native Dynamic FFI Layer**:
   Declare exact C symbols from `/usr/lib/libsqlite3.dylib` (`sqlite3_open`, `sqlite3_close`,
   `sqlite3_exec`, `sqlite3_prepare_v2`, `sqlite3_step`, etc.) and provide safe Vir wrapper
   functions `native_sqlite3_*` matching the expected internal surface.
4. **Complete Public Export Surface**:
   Export all SQLite constants, entities (`SqliteDb`, `SqliteStmt`, `SqliteRow`),
   enum `SqliteValue`, and public lifecycle/query functions.

## 6. Design Decisions

- **In-process Native Dylib Binding**: Binding `/usr/lib/libsqlite3.dylib` directly enables
  end-to-end execution of SQLite queries on macOS without external C build dependencies.
- **Typed Enum Slots**: Canonical slot typing `(val: Type)` conforms to active compiler
  expectations and ensures robust AST representation.
- **Single Allocator Paradigm**: All temporary pointer buffers use `vir_alloc` / `vir_free`
  consistent with memory management guidelines.

## 7. Implementation Plan

1. Edit `stdlib/vir/db/sqlite.vri`:
   - Fix module dependencies and import headers.
   - Refactor `SqliteValue` enum variants to named typed slots.
   - Convert `##` single-line comments to `#`.
   - Wire `native_sqlite3_*` to `/usr/lib/libsqlite3.dylib`.
   - Export all public types, constants, and functions.
2. Author `tests/spec_gap_contract/test_stdlib_sqlite_contract.vri`:
   - Validate constants, entities, enums, pattern matching, and in-memory database execution.
3. Verify compilation and execution across `-O0`, `-O1`, `-O2`, `-O3`.
4. Validate paper registry with `./paper registry --write && ./paper validate`.

## 8. Compatibility

- Fully preserves the existing public function names (`sqlite_open`, `sqlite_close`,
  `sqlite_prepare`, `sqlite_step`, `sqlite_query`, `sqlite_begin`, etc.).
- Backwards-compatible `native_sqlite3_*` functions ensure zero breakage for existing callers.

## 9. Migration

- No user code changes required. Consumers importing `db.sqlite` gain working buildability
  and real in-memory/file SQLite database access.

## 10. Validation Plan

- `./bin/virc stdlib/vir/db/sqlite.vri --check --json` must return 0 errors.
- Contract suite `tests/spec_gap_contract/test_stdlib_sqlite_contract.vri` must pass
  at `-O0`, `-O1`, `-O2`, and `-O3`.

## 11. Risks

- **Platform Availability of libsqlite3**: On macOS, `/usr/lib/libsqlite3.dylib` is universally
  available via dyld shared cache. On Linux, `libsqlite3.so` may require package installation
  if tested outside macOS (engine replacement tracked in `STLB-ISS-0050`).

## 12. Rollback Strategy

- Restore previous `stdlib/vir/db/sqlite.vri` via Git revision tracking if unforeseen regressions occur.

## 13. Exit Criteria

- [x] `stdlib/vir/db/sqlite.vri` passes `./bin/virc --check --json` with zero diagnostics.
- [x] External consumer can import and use `db.sqlite` symbols.
- [x] Contract suite executes and passes across all 4 optimization levels (`-O0..-O3`).
- [x] Reciprocal paper links established and validated via `./paper validate`.

## 14. Related Papers

### Issues
- `STLB-ISS-0012`: The SQLite module uses unsupported enum payload syntax.

### Plans
- None.

### Reports
- `STLB-RPT-0028`: Verified remediation of SQLite module syntax and enum payload definitions.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0028 for SQLite module syntax remediation |
