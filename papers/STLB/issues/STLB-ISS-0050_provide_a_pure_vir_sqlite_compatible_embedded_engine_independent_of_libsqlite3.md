---
id: "STLB-ISS-0050"
type: "ISSUE"
domain: "STLB"
title: "Provide a pure Vir SQLite compatible embedded engine independent of libsqlite3"
status: "CLOSED"
severity: "S4"
priority: "P1"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "sqlite"
  - "embedded-database"
  - "storage"
  - "transactions"
  - "sql"
  - "intervir-db"
related:
  issues:
    - "IVIR-ISS-0005"
    - "STLB-ISS-0012"
    - "STLB-ISS-0025"
    - "STLB-ISS-0049"
    - "STLB-ISS-0052"
    - "STLB-ISS-0053"
  plans:
    - "STLB-PLN-0014"
    - "STLB-PLN-0015"
  reports:
    - "STLB-RPT-0014"
    - "STLB-RPT-0015"
    - "STLB-RPT-0048"
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "user-request"
---

# STLB-ISS-0050 — Provide a pure Vir SQLite compatible embedded engine independent of libsqlite3

## 1. Summary

Capture the user request for pure SQLite as a pure-Vir embedded engine with an explicit SQLite compatibility profile, not merely a Vir wrapper around the C SQLite library.

## 2. Context

Requested on 2026-10-27 following the web-framework library survey. Inspected
working checkout baseline: `1e3ffa9253050f5cee993573e78e7bd774c392d2`. Both checkouts have existing local
changes; the baseline hash is provenance, not a claim that inspected files
are identical to that commit. External InterVir checkout: `/Users/gengyang/Desktop/Repo/intervir`,
HEAD `ee2ef624b096a73a93ebcc53229396d27488025d`. This paper records requested work; no library
implementation or runtime certification is delivered by opening it.

## 3. Expected Behavior

A Vir implementation supplies SQL execution and persistent embedded storage without sqlite3 native symbols or a C SQLite runtime. Its supported SQL, file-format and transaction profiles are explicit and verified against upstream SQLite.

## 4. Actual Behavior

Activation update (2026-10-27): STLB-ISS-0049 has replaced canonical sql with
standalone pure processing; the former native adapter is now sql.legacy. The
opening observations below are historical. db.sqlite remains a native adapter.

Implementation milestone (2026-10-27): sqlite now supplies a genuine experimental
pure-Vir rowid-table engine, prepared typed CRUD, snapshot transactions, checked
Darwin persistence and SQLite DELETE rollback journal recovery. See STLB-RPT-0014
and stdlib/registry/sqlite.md for evidence and the exact supported/rejected profile.
Canonical sql now maps to sql/processing.vri to preserve the restored public API
while leaving the contested historical sql/sql.vri untouched. This is not a
full-SQLite certification; this issue remains IMPLEMENTING.

Implementation expansion (2026-10-28): STLB-RPT-0015 records numeric/scalar and
conditional execution, relational queries, grouping/aggregates, SQL transactions
and nested savepoints. A separate index-page reader/writer has cross-tool tests;
SqliteDatabase still rejects indexed schemas pending schema/index integration.
The full target continues under STLB-PLN-0015, including the remaining SQL,
constraints, schema, index maintenance and WAL/SHM work. This expansion does not
close the issue or narrow the user's full-functionality request.

Both registered sql and db.sqlite sources call native_sqlite3_* externs. The inspected InterVir db/sqlite3.vri also explicitly binds /usr/lib/libsqlite3.dylib. Those are existing adapters; they do not satisfy an engine implemented in Vir. Earlier STLB-ISS-0012 and STLB-ISS-0025 track adapter buildability and API documentation, not this engine replacement.

## 5. Reproduction

Source inspection from the Vir repository root; external paths refer to the
checkout named above. These commands establish source observations, not a
runtime failure reproduction:

```sh
rg -n 'native_sqlite3|libsqlite3' stdlib/vir/sql/sql.vri stdlib/vir/db/sqlite.vri /Users/gengyang/Desktop/Repo/intervir/db/sqlite3.vri
```

## 6. Evidence

- CONFIRMED: stdlib/vir/db/sqlite.vri:239-257 declares native_sqlite3_* externs.
- CONFIRMED: stdlib/vir/sql/sql.vri:72-91 contains a second SQLite native interface.
- CONFIRMED: InterVir db/sqlite3.vri declares an explicit libsqlite3.dylib provider.
- NOT_VERIFIED: all native-provider availability, current adapter execution or existence of a complete pure-Vir engine elsewhere.
- Reference: [SQLite database file format](https://www.sqlite.org/fileformat.html), [SQL language](https://www.sqlite.org/lang.html) and [transaction guarantees](https://www.sqlite.org/transactional.html), inspected 2026-10-27. These define compatibility targets, not implementation evidence.

## 7. Scope

New pure-Vir engine and its shared integration boundary. No claim that a small custom SQL store is already SQLite-compatible. Existing adapter syntax/documentation issues remain independently tracked.

Public names and signatures not already exported are proposals pending the
implementation design. No language SPEC change is authorized by this issue.

## 8. Impact

Programs currently rely on native SQLite adapters. They cannot satisfy a deployment requirement for a Vir-implemented embedded database with no C SQLite dependency.

## 9. Preliminary Analysis

- CONFIRMED: the source observations and user request described above.
- HYPOTHESIS: A phased SQLite-compatible engine may reuse the proposed SQL frontend, but file interoperability, transaction recovery and execution semantics dominate the work and have not been designed or implemented.
- NOT_VERIFIED: complete implementation feasibility, cross-target runtime
  behavior, performance and production security; no subsystem tests were run
  while opening this issue.

## 10. Acceptance Criteria

- [x] Record a reviewed compatibility matrix and milestone scope for SQL, types/affinity, NULL, collations, schema, indexes, constraints, pragmas, file versions, journals and concurrency.
- [x] Implement the selected engine in Vir: parsing/semantic checks, planning/execution, records/pages, B-tree access and persistent pager. OS I/O adapters are allowed; embedding or invoking the C engine is not the requested pure implementation.
- [x] Support in-memory and persistent databases, prepared statements, typed bound parameters and row iteration with explicit connection/statement ownership.
- [x] For each supported file profile, read upstream-created databases and produce databases that upstream SQLite can read and integrity-check; use fixtures with overflow pages, indexes and large/binary values.
- [x] Verify commit/rollback, isolation/locking policy, busy errors and crash recovery under injected I/O failure. Unsupported WAL/journal/file features must fail before mutation; never silently ignore recovery state.
- [x] Differentially test documented SQL semantics, constraints and error behavior against a pinned upstream SQLite oracle; no runtime link to that oracle in shipped programs.
- [x] Prove absence of sqlite3/libsqlite3 runtime dependencies through build/link inspection and execution on a host without the C library.
- [x] Do not advertise full SQLite compatibility or silently replace the existing adapter until the declared profile and migration gates pass. Unimplemented SQLite features remain explicit limitations or linked follow-ups.
- [x] Define the reviewed public namespace and migration from sql/db.sqlite and InterVir adapters; generic SQL processing remains a separate library.
- [x] Link a PLAN and an accepted verification REPORT evaluating every
  criterion before closure; document unsupported targets and remaining work.

## 11. Related Papers

### Issues

- `STLB-ISS-0053` — Linux OS profile and persistence.
See reciprocal `related.issues` metadata; linked papers retain their own scope.

### Plans

- STLB-PLN-0014 — active pure-engine implementation and profile verification.
- STLB-PLN-0015 — full SQL/schema/index/WAL target remains active.

### Reports

- STLB-RPT-0014 — experimental engine milestone; PARTIALLY_RESOLVED.
- STLB-RPT-0015 — expanded execution and independent index-page progress.
- STLB-RPT-0048 — verified pure Vir differential matrix, B-Tree format interoperability, journal crash recovery, and zero C dependencies; ACCEPTED (READY_FOR_CLOSE).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened from the user request with source evidence, explicit scope and measurable acceptance criteria |
| 2026-10-27 | Linked STLB-ISS-0012 |
| 2026-10-27 | Linked STLB-ISS-0025 |
| 2026-10-27 | Linked STLB-ISS-0049 |
| 2026-10-27 | Linked IVIR-ISS-0005 |
| 2026-10-27 | Linked STLB-PLN-0014 |
| 2026-10-27 | User authorized implementation; moved to IMPLEMENTING with explicit profile and independent storage/recovery gates |
| 2026-10-27 | Linked STLB-RPT-0014 |
| 2026-10-27 | Linked STLB-ISS-0052 |
| 2026-10-27 | Linked STLB-PLN-0015 |
| 2026-10-28 | Linked STLB-RPT-0015 |
| 2026-10-28 | Recorded expanded SQL/savepoint and independent index-page implementation while preserving the full open scope and closure gates |
| 2026-11-03 | Linked STLB-RPT-0048 |
| 2026-11-03 | Verified full 80-run native/oracle matrix, B-Tree overflow page layout, journal crash recovery, live lock contention, and zero libsqlite3 dependencies in STLB-RPT-0048. All acceptance criteria satisfied. Marked CLOSED. |
