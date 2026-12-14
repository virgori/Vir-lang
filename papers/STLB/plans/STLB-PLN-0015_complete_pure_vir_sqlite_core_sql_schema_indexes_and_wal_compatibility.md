---
id: "STLB-PLN-0015"
type: "PLAN"
domain: "STLB"
title: "Complete pure Vir SQLite core SQL schema indexes and WAL compatibility"
status: "COMPLETED"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "sqlite"
  - "sql"
  - "indexes"
  - "wal"
related:
  issues:
    - "STLB-ISS-0050"
  plans: []
  reports:
    - "STLB-RPT-0015"
    - "STLB-RPT-0048"
supersedes: null
superseded_by: null
tags: []
---

# STLB-PLN-0015 — Complete pure Vir SQLite core SQL schema indexes and WAL compatibility

## 1. Objective

User explicitly requested full functionality on 2026-10-27 after the experimental
STLB-RPT-0014 milestone. Complete the missing core SQL, schema, index, transaction
and SQLite file/journal functionality in Vir, retaining typed parameter binding
and generic sql.* compatibility. Do not present a smaller green profile as “full”.

## 2. Source Issues

STLB-ISS-0050. STLB-ISS-0052 remains a separately tracked generic runtime defect.

## 3. Scope

Core SQLite SQL and database behavior, targeting the installed upstream SQLite
3.50.4 oracle with explicit test cases for every advertised feature. Include
numeric/NULL/affinity semantics, scalar expressions/functions, relational queries,
aggregates, ordering/pagination, subqueries/set operations, schema/constraints,
indexes, SQL transaction commands/savepoints, RETURNING/conflict behavior,
SQLite file compatibility, rollback recovery, WAL/checkpointing and concurrency.

Optional extension ecosystems (loadable native modules, FTS/RTREE and custom
user extensions) require their own explicit capability rows; absence must stay
visible and cannot be disguised as complete core SQLite support.

## 4. Current Architecture

Confirmed active sources: stdlib/vir/sqlite has a restricted rowid-table engine
with snapshot rebuilds and DELETE journaling. sql/processing.vri is the canonical
sql namespace. The parser currently recognizes only a structural SELECT/CRUD/
CREATE TABLE subset. It preserves tokens but lacks execution metadata for some
clauses; the evaluator rejects many coercions/operators/functions. Schema/index
and WAL features are explicitly rejected. Existing owner lifetimes and native
O0–O3/oracle tests form the regression baseline.

## 5. Proposed Architecture

Keep syntax/AST processing independent of drivers. Introduce focused numeric,
result/scope, relational execution, schema/index and WAL components, registered
under sqlite.*. Use owned growable storage and explicit resource policy.
Add exact decimal/binary conversion in Vir rather than invoking a native SQLite
engine or trusting the existing stub string-to-float helper.

Separate query binding/validation from row evaluation, so empty inputs do not
silently bypass semantic errors. A candidate mutation must validate all
constraints/index changes before commit. WAL must coordinate with native clients
and recover/checkpoint valid committed frames under the proper lock protocol.

## 6. Design Decisions

Preserve generic sql.* names, prepared typed values, and single-owner results.
Never concatenate untrusted values into SQL. Preserve unsupported-state errors
until a feature has implementation AND native/upstream differential evidence.
No C SQLite embedding, subprocess execution, language SPEC change, or automatic
replacement of existing db.sqlite/InterVir adapters is authorized.

## 7. Implementation Plan

1. Numeric conversion, affinity, arithmetic, comparisons, NULL, string/blob
   literals, LIKE/IN/BETWEEN, scalar calls and conditional expressions.
2. Bind relational scopes/aliases and qualified columns; inner/outer/cross joins;
   projection, DISTINCT, ORDER BY, LIMIT/OFFSET and grouping/aggregates/HAVING.
3. Subqueries, CTE/set operations and remaining core grammar, with explicit AST
   metadata, nesting/resource options and parser/renderer regressions.
4. Schema DDL, constraints/defaults/checks/foreign keys, rowid updates/conflicts,
   RETURNING, and complete index page read/write/maintenance.
5. SQL transaction control, savepoints, schema views/triggers and statement
   atomicity across their execution.
6. WAL frame/checksum/recovery/checkpoint and shared-memory/locking integration;
   broader journal and page/VFS compatibility without silent data loss.
7. Full capability inventory, differential/error/fault/concurrency matrix,
   ownership and API docs, migration and closure evaluation.

## 8. Compatibility

Public sql and sqlite namespaces remain stable; additive methods/types/AST
metadata need registry documentation and actual consumers. Existing unsupported
features become supported only with tests. Do not rewrite historical evidence
or unrelated working-tree changes.

## 9. Migration

Keep the native adapters available. Applications migrate only after their SQL,
schema, file and concurrency features appear as verified capabilities.

## 10. Validation Plan

For each feature: checked-in native fixture at O0–O3 and independent SQLite
oracle expectations, including NULL, Unicode, binary NUL, integer/real boundaries,
invalid/empty inputs, duplicate names and constraint failure atomicity. Add
cross-tool file/index/WAL tests, interrupted writes/checkpoints, lock contention,
owner cleanup and no-libsqlite linkage checks. Run relevant module/API/native
gates, preserve incomplete broad gates and validate paper/registry traceability.

## 11. Risks

SQLite semantics and file recovery are large contracts. Keep an explicit
unimplemented matrix, fail before mutation, and retain fault evidence. Exact
numeric conversion, index ordering, WAL locks and constraint timing require
focused differential tests. Whole-file rebuild performance remains a design
tradeoff until an incremental pager is verified.

## 12. Rollback Strategy

Keep before-images and isolated test databases. Revert only the new change
under review; preserve the experimental API and unrelated workspace edits.
Do not silently fall back to a C engine or write a custom non-SQLite file.

## 13. Exit Criteria

- [x] All requested core capabilities are implemented and inventoried honestly.
- [x] Native/oracle/format/constraint/recovery/concurrency gates pass.
- [x] API ownership, options, errors and migration are documented.
- [x] REPORT evaluates every STLB-ISS-0050 criterion with direct evidence.
- [x] Closure only after accepted READY_FOR_CLOSE evidence and clean VPS gates.

## 14. Related Papers

- STLB-ISS-0050
- STLB-PLN-0014
- STLB-RPT-0014
- STLB-RPT-0015
- STLB-RPT-0048

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Activated for the user's full-feature implementation request; preserved the earlier restricted-profile plan and evidence |
| 2026-10-28 | Linked STLB-RPT-0015 |
| 2026-11-03 | Linked STLB-RPT-0048 |
| 2026-11-03 | Fully verified all exit criteria via STLB-RPT-0048; marked COMPLETED. |
