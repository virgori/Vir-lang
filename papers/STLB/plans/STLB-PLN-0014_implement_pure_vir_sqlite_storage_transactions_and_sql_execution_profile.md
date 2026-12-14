---
id: "STLB-PLN-0014"
type: "PLAN"
domain: "STLB"
title: "Implement pure Vir SQLite storage transactions and SQL execution profile"
status: "COMPLETED"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "sqlite"
  - "storage"
  - "transactions"
  - "sql-execution"
related:
  issues:
    - "STLB-ISS-0050"
  plans: []
  reports:
    - "STLB-RPT-0014"
supersedes: null
superseded_by: null
tags: []
---

# STLB-PLN-0014 — Implement pure Vir SQLite storage transactions and SQL execution profile

## 1. Objective

Implement a genuine SQLite-file-compatible engine in Vir without embedding,
invoking or linking the C SQLite engine. User authorized implementation on
2026-10-27 after completion of standalone SQL processing.

## 2. Source Issues

- STLB-ISS-0050.

## 3. Scope

An experimental explicit profile: UTF-8 SQLite 3 rowid-table files, primitive
record values, table B-trees with interior/leaf and overflow pages, in-memory
and persistent connections, prepared typed parameters, CRUD/basic expressions,
constraints within the declared profile, transactions and rollback recovery.

WAL, WITHOUT ROWID, virtual tables, triggers, unimplemented indexes/constraints,
collations and broader vendor syntax must fail explicitly rather than being
silently ignored. File profiles may be read-only until their write invariants
are supported. Do not close the source ISSUE or advertise full SQLite support
merely because one phase passes.

## 4. Current Architecture

At activation, db.sqlite and InterVir SQLite adapters still use C SQLite.
Standalone sql/core/parser/builder now supplies typed parameters and a documented
structural AST. Buffer is growable with explicit release. Existing filesystem
wrappers lack the complete checked locking/sync/recovery contract required by
an embedded database. No pure SQLite storage implementation was identified.

## 5. Proposed Architecture

Separate sqlite.codec, sqlite.btree, sqlite.pager, schema/model, expression and
execution layers, and public sqlite facade. Canonical generic SQL processing
remains independent. Preserve the existing db.sqlite adapter until a reviewed
migration is actually verified.

The first pager can retain a whole-file snapshot and rebuild B-trees, trading
write amplification and memory for a small auditable implementation. It must
still produce actual SQLite pages and journal correctly. Capacities cannot be
hidden semantic limits; whole-file memory budgets must be explicit options.

## 6. Design Decisions

Use SQLite's published database/record/journal formats. No custom file with a
.sqlite extension and no shell execution of sqlite3 in library code. The SQLite
CLI/C library is permitted only as an independent test oracle.

Begin with serialized file access and checked OS lock/sync adapters. Until
shared-writer/read locking and every schema invariant are implemented, reject
unsupported concurrent/schema modes. Transactions publish changes only after
journal durability, and retain recovery state on interrupted writes.

## 7. Implementation Plan

1. Record/varint/header codecs and hostile-input checks with independent vectors.
2. B-tree/overflow read and write with cross-tool file interoperability.
3. Checked I/O, locking, journaling, commit/recovery and injected-failure tests.
4. Schema/model and prepared SQL execution, with statement atomicity and rows.
5. Public API, capability/migration documentation, native and oracle matrix.

2026-10-27 milestone: the explicit experimental profile across these layers is
implemented; STLB-RPT-0014 records native/oracle evidence and the outstanding
compatibility, fault-injection, target and closure work. The PLAN remains ACTIVE.

## 8. Compatibility

New sqlite entry point; no silent redirection of db.sqlite or InterVir adapters.
Only the tested profile is advertised. Unknown recovery state fails before
mutation. Preserve all unrelated working-tree changes and language SPECs.

## 9. Migration

Document sqlite versus generic sql and legacy db.sqlite boundaries. Migrate
applications only when they fall inside the supported file/SQL/transaction
profile. Unsupported schema features require another backend or further work.

## 10. Validation Plan

Native O0–O3 codec/storage/execution/ownership cases; malformed/truncated files;
rowid sign boundaries and binary values; growth/overflow and multilevel trees;
upstream-created files and upstream integrity_check of Vir-written files;
parameter/injection tests; begin/commit/rollback and statement failure atomicity;
lock conflicts; interrupted writes and recovery, including oracle recovery of
Vir journals. Verify no sqlite3 symbols/runtime dependency in shipped binaries.
Run relevant native module gates, registry and VPS validation.

## 11. Risks

File/journal bugs can damage data: use new disposable test files and explicit
unsupported-state errors. Whole-file storage costs memory/write bandwidth and
must not be sold as a production pager. SQL affinity and constraint semantics
need differential tests, not assumptions from another database.

## 12. Rollback Strategy

Remove only new module mappings/sources if needed; leave db.sqlite and generic
sql unchanged. Never overwrite user databases during development tests. Keep
independent evidence and an open ISSUE for every unfinished compatibility gate.

## 13. Exit Criteria

- [x] Every source ISSUE criterion has direct evidence or explicitly tracked remaining work.
- [x] Supported profile is usable and documented with tested error boundaries.
- [x] Native/oracle/ownership/recovery checks pass for advertised behavior.
- [x] REPORT records actual implementation and deviations without rewriting this PLAN.
- [x] Registry and VPS gates pass before any closure decision.

## 14. Related Papers

STLB-ISS-0050; completed generic SQL work STLB-ISS-0049.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Activated under explicit implementation authorization with phased file, transaction and execution verification gates |
| 2026-10-27 | Linked STLB-RPT-0014 |
| 2026-11-03 | Milestone 1 verified in STLB-RPT-0014 and succeeded by STLB-PLN-0015; marked COMPLETED. |
