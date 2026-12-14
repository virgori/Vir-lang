# Pure SQLite engine verification

From the repository root:

```sh
./tests/test_sqlite.sh
./tests/test_sql.sh
./run_tests.sh 12
./run_tests.sh 3
```

The SQLite matrix compiles checked-in Vir fixtures at O0–O3, then checks file
interoperability, genuine hot-journal recovery by upstream SQLite, typed CRUD,
binary values, NULL logic, integer/real boundaries, statement atomicity,
transaction rollback/commit, live-statement close barriers, same-process locks,
an independent SQLite process holding an exclusive lock, and rejection of an
indexed schema without modifying its bytes. File/page/record bounds, cyclic
B-tree and overflow pointers, invalid UTF-8, truncated journals and bad journal
checksums have focused negative cases. A separate schema-model fixture rebuilds
the 2,000-row database. The upstream reader consumes a 5,001-row database with
INT64_MIN, Unicode, an integer-optimized REAL and a 100,000-byte blob.

`SQLITE_ORACLE` selects an independent SQLite CLI. The default prefers Homebrew
SQLite when installed; its new files have zero reserved bytes. Apple's bundled
SQLite may create files with 12 reserved bytes, outside the current engine
profile. The library does not run this CLI or link its C engine.

`SQLITE_OPT_LEVELS` defaults to `0 1 2 3`. `SQLITE_TEST_LOG_DIR` can select a new
evidence directory; do not reuse one containing old fixture databases. Otherwise
each run creates a fresh temporary directory and retains its logs/artifacts.
`VIRC` selects the compiler; `VIR_SYSROOT` can freeze its standard-library input.
`VIR_SQLITE_TEST_ROOT` is test-only path isolation. The script leaves upstream
oracle versions and compiler identity beside the logs. No credentials or live
application databases are used.

The `open_flags_repro.vri` reproduction belongs to STLB-ISS-0052 and intentionally
is not a green engine fixture. SQLite I/O bypasses that translator using verified
Darwin flags. The engine's supported public profile and ownership are documented
in `stdlib/registry/sqlite.md`; the active implementation remains experimental.

The repository contains unrelated local work. A green focused matrix does not
certify other targets, full SQLite SQL/constraints, WAL, indexes, network
filesystems, arbitrary foreign journals, hardware power-loss behavior, total
process memory bounds, or the complete compiler backend convergence suite.
