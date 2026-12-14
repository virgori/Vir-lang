---
id: "STLB-RPT-0014"
type: "REPORT"
domain: "STLB"
title: "Pure Vir SQLite experimental storage CRUD and rollback journal verification"
status: "ACCEPTED"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "sqlite"
  - "sql-execution"
  - "rollback-journal"
related:
  issues:
    - "STLB-ISS-0050"
  plans:
    - "STLB-PLN-0014"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# STLB-RPT-0014 — Pure Vir SQLite experimental storage CRUD and rollback journal verification

## 1. Executive Summary

CONFIRMED: a new pure Vir experimental sqlite module implements an explicit
rowid-table SQL/storage profile without SQLite C calls or subprocesses. Typed
prepared CRUD, materialized rows, statement atomicity, snapshot transactions,
SQLite-compatible records/B-trees/overflow pages and DELETE rollback journals
are implemented. This is a substantial implementation milestone, not complete
SQLite compatibility. STLB-ISS-0050 remains IMPLEMENTING and PLN-0014 ACTIVE.

## 2. Source Issues

- STLB-ISS-0050.
- Related independent runtime defect: STLB-ISS-0052 (portable open flag ambiguity).

## 3. Source Plans

- STLB-PLN-0014.

## 4. Implementation Summary

The public sqlite entry point exports SqliteDatabase, SqliteStatement,
SqliteRows, SqliteOptions, SqliteRunResult and SqliteError. It borrows generic
sql processing and typed values; values never become SQL source. A statement
runs against an owned candidate model, which replaces the connection image
only after semantic checks and a successful persistent commit (or a private
transaction update). Result snapshots are independent owners.

Native files have actual SQLite headers, record serial types, rowid table
interior/leaf pages, balanced trees and overflow chains. The reader validates
bounds, sorted signed rowids, tree depth, cell/freeblock overlap, fragmentation,
UTF-8, overflow termination and page ownership across schema and tables.
Unsupported schemas fail before rewriting; indexes are never silently dropped.

Darwin I/O uses canonical paths, regular single-link files, checked short
reads/writes, native create flags, POSIX SQLite byte-range locks, a same-process
inode registry, fsync/F_FULLFSYNC and parent-directory sync. A complete
before-image journal is durable before database writes. Interrupted writes
retain recovery state; a poisoned connection requires close/reopen.

## 5. Changes by Component

- stdlib/vir/sqlite/codec.vri: varints, big-endian fields, serial records and typed errors.
- btree.vri and writer.vri: read and bulk-build genuine SQLite table trees.
- io.vri and pager.vri: checked Darwin I/O, serialized locks, journaling and recovery.
- model.vri: explicit schema/affinity/constraint profile and rebuild model.
- expr.vri and execute.vri: typed scalar/NULL comparisons, prepared CRUD and owned results.
- sqlite.vri: public connection/statement/options facade, transactions and generic sql bridge.
- stdlib/stdlib.vri: registered sqlite and implementation dependencies.
- stdlib/registry/sqlite.md: every public operation, ownership, options, errors,
  supported/rejected behavior and migration boundary.
- tests/sqlite and tests/test_sqlite.sh: native fixture/oracle matrix with isolated paths.
- run_tests.sh group 12: five independent public/codec/edge fixtures.

## 6. Deviations from Plan

Persistence initially supports Darwin 64-bit local regular files, not every OS.
The journal uses a 4096-byte sector policy and a complete single-header snapshot.
Foreign subset/multi-header journals require upstream recovery. Files above
1 GiB, reserved-byte files, auto-vacuum, WAL and unimplemented schema features
fail closed. Incremental paging, indexes, broader SQL/coercions and concurrency
remain outside the implemented profile.

During this turn sql/sql.vri was repeatedly replaced by the historical native
adapter while verification was running. The user explicitly selected “Giữ API
SQL mới để hoàn thiện SQLite”. Canonical sql now maps to sql/processing.vri;
the contested sql/sql.vri is preserved outside the active registry. Logical
sql.* names remain unchanged. The native length-bearing sqlCopy/sqlAppend
contract was restored after an observed NUL-scanning edit truncated binary
records. A separate frozen sysroot verified the restored implementation before
rerunning the active workspace. Historical evidence hashes are not rewritten.

The generic sys_open translator was found to add append to portable create.
SQLite uses explicit Darwin flags locally; STLB-ISS-0052 records the independent
unrepaired defect. No compiler source/version change is part of this milestone.

## 7. Verification

Baseline HEAD: 1e3ffa9253050f5cee993573e78e7bd774c392d2, dirty working tree.
Compiler: bin/virc 2026.2.27, SHA-256
ac927d9f7d277cdfba8405070c977ad504e95b604f5608e69f0f728399f47aac.
Primary format/locking/commit references:
[SQLite file format](https://www.sqlite.org/fileformat.html),
[locking](https://www.sqlite.org/lockingv3.html) and
[atomic commit](https://www.sqlite.org/atomiccommit.html), inspected 2026-10-27.

### Tests

- CONFIRMED: frozen-sysroot matrix completed 48 native fixture executions at
  O0–O3 plus persistent CRUD, upstream recovery, independent-process lock,
  read-only, unsupported-index/no-mutation and file-integrity contracts.
- CONFIRMED: initial active-workspace matrix completed the same 48 executions;
  later review strengthened qualified-name, truncated-journal and 1 GiB guards.
- CONFIRMED: final active-workspace acceptance matrix passed 48 native executions
  at O0–O3 plus its oracle contracts after the schema/journal/1 GiB guards.
  Subsequent facade restoration, codec assertion/ownership cleanup and I/O
  registry ordering received 12 additional focused executions at O0–O3.
- CONFIRMED: ./tests/test_sql.sh with SQL_TEST_SQLITE=1 passed 36 executions
  at O0–O3, including the real C SQLite prepared-binding oracle and restored
  sql.identifier/sql.stringify namespace regression.
- CONFIRMED: ./run_tests.sh 12 passed 52/52, including the five added SQLite
  cases and the restored generic SQL namespace case.
- Module group 3: NOT_COMPLETED. Its initial module-registry and dependency/pass-
  hygiene contracts passed. The run was stopped after more than 20 minutes in
  the unrelated existing ARM64 backend execution/parity gate; this is not a
  full-group PASS or evidence of a SQLite failure.
- CONFIRMED: direct module-resolver-test passed 20/20, vir-pass-check passed,
  and native --check of both sqlite/sqlite.vri and sql/processing.vri reported
  success with zero diagnostics. No compiler backend source was changed here.
- CONFIRMED: ./paper validate passed 439 production papers and 3 examples;
  registry synchronization, diff whitespace and the 38-input fingerprint check
  passed. REPORT status is REVIEW; source ISSUE remains IMPLEMENTING.

Durable summaries and oracle/compiler identities are retained under
tests/sqlite/evidence/2026-10-27. tests/sqlite/verification_2026-10-27.sha256
records the reviewed inputs. The full temporary matrix artifacts/logs are
identified by the retained matrix log; the checked-in fixture/script is the
reproduction path. A native include-sqlite frontend check from /private/tmp
also passed using absolute source/compiler paths.

### Independent oracles and data

Homebrew SQLite 3.50.4 (2025-07-30,
4d8adfb30e03f9cf27f800a2c1ba3c48fb4ca1b08b0f5ed59a4d5ecbf45e20a3)
is the primary matrix oracle. Apple SQLite 3.54.0
(8fa8248e303219400c646a885e36dfc52eae33d83f4412e3f369b2be5373aapl)
also independently read/integrity-checked Vir files and recovered a Vir journal
during focused development. Apple's new files may reserve 12 bytes per page;
those are explicitly rejected by the current profile.

Vir-built file: 2,000 rows (-1000..999), multilevel table trees, a 100,000-byte
blob with embedded zero bytes; upstream integrity_check returned ok and its
counts/length/prefix matched. Upstream-built file: 5,001 rows with INT64_MIN,
Unicode, binary values and integer-optimized REAL. The generic sql builder's
compiled parameters executed through db.query.

The pager test proves the first database page actually changed before simulated
interruption, restores the exact original bytes through Vir, commits a changed
user_version, then leaves another genuine hot journal. Upstream recovery returns
integrity_check=ok and user_version=73 and removes that journal.

### Regression and linkage

The script saves otool -L and nm -u evidence. Tested engine executables have no
libsqlite3 dependency or undefined sqlite3_* symbols; only the OS boundary uses
libSystem. No test oracle call exists in library code. Running on a host where
the C library is absent is NOT_VERIFIED.

## 8. Acceptance Criteria

Mapping to STLB-ISS-0050, in its listed order:

1. PARTIAL: a precise implemented/rejected profile is documented; complete
   SQLite compatibility and a formal broad review remain outstanding.
2. PARTIAL: the selected rowid-table engine is implemented; full SQLite
   planning/SQL/index support is not implemented.
3. CONFIRMED for the experimental profile: memory/persistent databases,
   prepared typed binding, indexed row access, owner lifetimes and close barriers.
4. PARTIAL: supported file interoperability/overflow/binary cases pass; indexed
   schemas are explicitly rejected, not read/executed with index support.
5. PARTIAL: commit/rollback, busy behavior, serialized access and injected page-write
   recovery pass; general fault injection, broader foreign journals and actual
   hardware power-loss recovery are not certified.
6. PARTIAL: documented typed CRUD/NULL/comparison cases use independent oracles;
   wider affinity/coercion/constraint/error conformance remains unimplemented.
7. PARTIAL: link/symbol independence is proven; no-library-host execution is unverified.
8. CONFIRMED: no full-compatibility claim or silent native-adapter replacement.
9. CONFIRMED: sqlite namespace/API/ownership and migration boundary are documented.
10. PARTIAL: PLAN and REPORT are linked; source closure criteria are not met.

## 9. Known Limitations

The exact public limits live in stdlib/registry/sqlite.md. Main remaining areas:
WAL/indexes/triggers/views/virtual and WITHOUT ROWID tables; joins, ordering,
grouping, functions and arithmetic; full affinity and numeric text/real text
conversion; changing INTEGER PRIMARY KEY; broad OS/VFS and concurrency support;
foreign journal variants, larger lock-byte-page databases and full crash/power
testing. Snapshot rebuilds/materialized rows amplify memory and I/O. The file
budget is not a total-process memory cap. Owners are local-thread single owners.

## 10. Remaining Work

Continue STLB-ISS-0050 under STLB-PLN-0014 for the unimplemented acceptance
criteria; do not close or split them away merely to make the milestone green.
STLB-ISS-0052 independently owns the generic file-open defect. Existing native
db.sqlite/InterVir adapters remain separate and are not certified by this work.

## 11. Conclusion

PARTIALLY_RESOLVED

The experimental profile is implemented and verified to the extent recorded.
The parent engine issue remains IMPLEMENTING.

## 12. Related Papers

- STLB-ISS-0050, STLB-PLN-0014, STLB-ISS-0049, STLB-ISS-0052.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Recorded the pure-engine milestone, native/oracle evidence, deviations and unmet closure criteria |
| 2026-11-03 | Milestone 1 accepted as historical experimental baseline; marked ACCEPTED. |
