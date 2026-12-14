# Experimental SQLite verification — 2026-10-27

Compiler: virc 2026.2.27; exact identity is in compiler-version.txt and the
SHA-256 manifest at tests/sqlite/verification_2026-10-27.sha256.

- tests/test_sqlite.sh: 48 native executions, O0–O3, plus genuine file integrity,
  upstream file reading, persistent CRUD, hot-journal recovery by upstream SQLite,
  independent-process locks, read-only and unsupported-index/no-mutation contracts.
- 12 later focused executions at O0–O3: restored-facade CRUD/transaction fixture,
  final codec content/ownership assertion and final checked I/O/inode-lock fixture.
- SQL_TEST_SQLITE=1 tests/test_sql.sh: 36 executions, O0–O3.
- run_tests.sh 12: 52/52 PASS.
- module-resolver-test: 20/20 PASS; vir-pass-check: PASS.
- Native --check of sql/processing.vri and sqlite/sqlite.vri: zero diagnostics;
  include-sqlite check from /private/tmp with absolute paths: PASS.
- paper registry --check and paper validate: synchronized; 439 production papers,
  3 examples. git diff --check and 38-input fingerprint verification: PASS.
- run_tests.sh 3: NOT_COMPLETED, explicitly stopped after more than 20 minutes
  inside the pre-existing ARM64 backend parity/execution suite. Its initial
  registry and dependency/pass-hygiene contracts passed. Full group success is
  not claimed; group3-progress.log retains the observed output.

The main matrix source and fixtures are checked in. sqlite-matrix.log identifies
the temporary evidence directory containing complete build/run/link/oracle logs.
Oracle identity is in oracle-version.txt. No native SQLite symbols/provider exist
in the shipped engine; only test oracles use SQLite. A separate development run
also verified Apple SQLite reading/integrity-checking Vir files and recovering
a genuine Vir hot journal.

STLB-RPT-0014 concludes PARTIALLY_RESOLVED; STLB-ISS-0050 remains IMPLEMENTING.
The precise restricted profile is documented in stdlib/registry/sqlite.md.
