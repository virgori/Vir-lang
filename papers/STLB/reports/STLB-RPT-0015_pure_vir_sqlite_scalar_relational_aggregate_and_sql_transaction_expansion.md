---
id: "STLB-RPT-0015"
type: "REPORT"
domain: "STLB"
title: "Pure Vir SQLite scalar relational aggregate and SQL transaction expansion"
status: "ACCEPTED"
created: "2026-10-28"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "sql"
  - "sqlite"
  - "numeric"
  - "relational"
  - "indexes"
related:
  issues:
    - "STLB-ISS-0050"
  plans:
    - "STLB-PLN-0015"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# STLB-RPT-0015 — Pure Vir SQLite scalar relational aggregate and SQL transaction expansion

## 1. Executive Summary

Expanded the experimental engine with exact numeric conversion, scalar and
conditional expressions, relational SELECT, grouped aggregates, SQL transaction
commands and nested savepoints. Added a separate index-page reader/writer with
independent SQLite file interoperability checks. This is a partial implementation
of STLB-PLN-0015; SQL index/schema integration and WAL remain incomplete.

## 2. Source Issues

- STLB-ISS-0050

## 3. Source Plans

- STLB-PLN-0015

## 4. Implementation Summary

The canonical sql namespace remains sql/processing.vri. No compiler, language
SPEC, native SQLite adapter or InterVir source was changed by this work. New
modules are registered in stdlib/stdlib.vri; fixtures remain under the existing
tests/sqlite/module.list. Database execution still uses typed bound values.

## 5. Changes by Component

- numeric.vri and compare.vri: growable exact decimal-to-binary64 conversion,
  signed integer endpoints, numeric prefixes, SQLite text formatting and exact
  mixed integer/real comparison. SQL formatting and binary conversion use their
  distinct rounding rules.
- scalar.vri and expr.vri: UTF-8/byte string operations, scalar calls, lazy
  coalesce/ifnull/iif/CASE, arithmetic, bit operations, IN/BETWEEN, LIKE/ESCAPE,
  GLOB, CAST and BLOB literals. Binding validates unreachable calls and empty
  inputs without evaluating ordinary row expressions on a dummy row.
- rows.vri, scope.vri and query.vri: independent owned results, qualified/alias
  binding, inner/outer/cross joins, DISTINCT, stable ordering/NULL placement,
  pagination, grouping/HAVING and aggregate execution. Compensated summation
  preserves small summands; integer overflow follows the aggregate rules.
- sqlite.vri: SQL transaction commands and image-backed nested savepoints,
  including duplicate names, ROLLBACK TO and outermost RELEASE commit. Added an
  explicit maximumValueBytes policy (64 MiB default, signed 32-bit upper bound).
- index.vri: separate structural index-page traversal and bulk B-tree building,
  promoted interior records, overflow, freeblock/fragment checks and page-cycle
  rejection. It preserves caller-provided key order; schema binding, key-order
  validation and SQL index maintenance are not integrated yet.
- sql/parser.vri and syntax.vri: expression/control grammar and ordering
  metadata. Rendering preserves the adjacency required by X'...' BLOB literals.

## 6. Deviations from Plan

SQL transaction/savepoint support and the index-page foundation were developed
before the full schema/index integration phase. The full plan has not been
narrowed or marked complete. Existing unsupported schema/index/WAL checks remain
active in SqliteDatabase to prevent a rebuild from discarding unknown state.

## 7. Verification

### Tests

- Generic SQL matrix: PASS, 32 executions at O0–O3. Expanded parser roundtrips
  separately PASS at O0–O3, including BLOB adjacency and CASE/CAST/order metadata.
- Index matrix: PASS, 8 native executions and 4 upstream integrity/index checks
  at O0–O3. Each direction exercises 2,000 keys, interior records and 10,008-byte
  overflow values; upstream deletion exercises free space. Invalid page types
  and cyclic child pointers are rejected and owned pending records are freed.
- Main expanded engine matrix: PASS, 80 native fixture executions at O0–O3 plus
  cross-tool files, recovery, locking, read-only and safe index rejection.
- Final immutable core matrix: PASS, 24 executions at O0–O3 (numeric, errors,
  scalars, queries, aggregates and shared-SQL oracle runner). These include final
  decimal-halfway formatting, NUL trim/ESCAPE, aggregate-alias, min/max tie types,
  string_agg arity, value budgets and LIMIT-zero corrections. Current SQL/SQLite
  sources and module registries matched this source snapshot byte-for-byte.
- Retained evidence: tests/sqlite/evidence/2026-10-28/SUMMARY.md and sibling logs;
  tests/sqlite/verification_2026-10-28.sha256 records final source inputs. The
  main matrix was rolling during corrections; final immutable runs supply the
  current-source evidence for changed execution paths. Prior interrupted or
  duplicate runs are excluded from these totals.
- Native module resolver: PASS 20/20. Native pass architecture checker: PASS,
  3 orchestrators and 331 dependencies. Absolute entry check from /private/tmp:
  PASS using an explicit sysroot.

### Regression

The former negative DISTINCT assertion in sqlite_engine_e2e was replaced with a
positive result-count check. The generic SQL matrix initially found an EOF token
peek in the new callable-keyword check; the bounds guard was fixed and the full
32-run matrix passed. Earlier failed/partial run logs are not counted as PASS.

### Conformance

Upstream oracle: Homebrew SQLite 3.50.4. Compiler: virc 2026.2.27,
SHA256 e8f2104a0c28e39c7c362b76f53b32f85cc2eb9357299ceed7bfd0ad677b5596.
The shared bin/virc differed from the prior milestone's hash; a temporary copy
with an explicit repository sysroot pinned this verification run. The checkout
HEAD remains 1e3ffa9253050f5cee993573e78e7bd774c392d2 with unrelated local changes;
that commit is provenance, not a clean-tree implementation hash.

## 8. Acceptance Criteria

1. Compatibility matrix/scope: PARTIAL; registry docs now describe the expanded
   SQL profile and the remaining file/schema/WAL restrictions.
2. Pure engine implementation: PARTIAL; execution is broader and index pages
   exist, but the full schema/index/query/WAL plan is still active.
3. Memory/persistent/prepared ownership: retained; existing regression fixtures
   plus independent result/aggregate/savepoint owners exercise these paths.
4. Cross-tool files including indexes: PARTIAL; the index component passes both
   directions independently, while SqliteDatabase still rejects indexed schemas.
5. Transaction/recovery/isolation: PARTIAL; SQL/savepoint tests augment the prior
   DELETE-journal profile. WAL/shared-memory and broader journal recovery remain.
6. Differential SQL/errors: PARTIAL; the checked-in oracle_core.sql is executed
   unchanged by both engines; error fixtures cover empty scopes and lazy calls.
7. Dependency independence: link checks PASS in the engine matrix;
   execution on a host without libsqlite3 remains NOT_VERIFIED.
8. Accurate advertising: satisfied; neither ISSUE nor PLAN is closed.
9. Namespace/migration: retained; sql, sqlite and native adapters remain distinct.
10. Accepted closure report: NOT_MET. This is an implementation progress report.

## 9. Known Limitations

No full SQLite claim. Subqueries/CTEs/set operations, window functions, NATURAL/
USING joins, collations, the rest of the scalar surface, complete schema and
constraints, SQL index integration/maintenance, RETURNING, views/triggers, WAL,
SHM locking, broad journal recovery and additional OS providers remain absent.
The current engine materializes rows/groups/joins and rebuilds persistent images;
this is not a query optimizer or incremental pager. Allocation failure can panic.
The 64 MiB value policy is not a total-process memory cap. Full run_tests.sh 3,
full repository tests and cross-target execution are NOT_VERIFIED in this report.

## 10. Remaining Work

Continue STLB-PLN-0015 under the still IMPLEMENTING STLB-ISS-0050. Independent
runtime defects STLB-ISS-0051/0052 retain their own evidence and are not closed
by these library changes.

## 11. Conclusion

PARTIALLY_RESOLVED

## 12. Related Papers

- STLB-ISS-0050
- STLB-PLN-0015
- STLB-RPT-0014
- STLB-RPT-0048

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Recorded expanded SQL execution and independent index-page evidence; full engine matrix remains in progress and closure gates remain unmet |
| 2026-10-28 | Main 80-run matrix, final immutable 24-run core matrix, 32-run SQL regression and 8-run index matrix passed; retained evidence/source manifest and moved report to REVIEW; full target remains incomplete |
| 2026-11-03 | Final full engine matrix completed in STLB-RPT-0048; marked ACCEPTED as intermediate milestone report. |
