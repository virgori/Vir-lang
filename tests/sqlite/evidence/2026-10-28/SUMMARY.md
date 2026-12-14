# SQLite verification — 2026-10-28

Native target: Darwin arm64. Repository HEAD:
`1e3ffa9253050f5cee993573e78e7bd774c392d2`, with existing unrelated local changes.
Compiler: virc 2026.2.27, SHA256
`e8f2104a0c28e39c7c362b76f53b32f85cc2eb9357299ceed7bfd0ad677b5596`.
Oracle: Homebrew SQLite 3.50.4; complete version strings are retained here.

## Results

- `sqlite-matrix.log`: PASS, 80 native fixture executions at O0–O3 plus
  cross-tool database, rollback recovery, lock contention, read-only and index
  rejection contracts. Per-level text outputs, expected outputs and link-symbol
  inspections are retained in O0/ through O3/.
- `sql-matrix.log`: PASS, 32 generic SQL executions at O0–O3. The expanded
  parser roundtrip fixture was subsequently rerun at all four levels; outputs
  are in parser/.
- `index-matrix.log`: PASS, 8 native index executions and 4 upstream integrity/
  indexed-query checks. Per-level logs cover both directions, 2,000 index keys,
  interior records, overflow values, upstream deletion, invalid page types and
  cyclic child pointers.
- `final-core/`: PASS, 24 final executions (numeric, errors, scalars, queries,
  aggregates and the shared-SQL oracle runner at each O0–O3). Every retained
  `.run.log` was diffed against its `.expected` file. These runs used an
  immutable copy of the final SQL/SQLite source and the same pinned compiler.
  The original source files and module registries were compared byte-for-byte
  with that copy before recording the final source manifest.
- Native module resolver PASS 20/20; native pass architecture checker PASS
  (3 orchestrators, 331 dependencies). Absolute entry check from /private/tmp
  with an explicit sysroot PASS. VPS validation PASS (441 production papers,
  3 examples).

The main rolling matrix ran while edge-case corrections were being made. The
final immutable 24-run matrix supplies current-source evidence for the changed
evaluation paths. Failed/aborted earlier runs and a stopped duplicate sequential
verification loop are excluded from the totals above.

## Reproduction

From the repository root, using the compiler hash recorded above:

```sh
bash tests/test_sql.sh
bash tests/test_sqlite.sh
bash tests/test_sqlite_indexes.sh
./bin/module-resolver-test
./bin/vir-pass-check
./paper registry --check
./paper validate
shasum -a 256 -c tests/sqlite/verification_2026-10-28.sha256
```

The actual runs pinned a temporary compiler copy with
`--sysroot /Users/gengyang/Vir-3.0`; final focused runs used a temporary source
copy with the same layout. Temporary binaries and large compiler logs are not
checked in. `verification_2026-10-28.sha256` records source inputs, not binaries.

## Limits

This evidence does not certify full SQLite. SQL schema/index integration,
constraints, subqueries/CTEs/set operations, windows, collations, the remaining
scalar surface, RETURNING, views/triggers, WAL/SHM and broader journal/platform
profiles remain incomplete under STLB-ISS-0050 / STLB-PLN-0015. Full repository
groups, other targets, power-cut certification and a host without libsqlite3
were not exercised. The prior 2026-10-27 evidence remains historical and intact.
