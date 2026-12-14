---
module: sqlite
title: SQLite
summary: SQLite database engine implementations for Vir, providing pure Vir rowid-table execution with rollback journals and native libsqlite3 FFI bindings.
source:
  - name: sqlite
    path: vir/sqlite/sqlite.vri
  - name: db.sqlite
    path: vir/db/sqlite.vri
status: draft
notes: >-
  Provides both pure Vir experimental SQL execution (independent B-tree/pager) and native C FFI bindings
  to system libsqlite3 via `db.sqlite`.
---

# SQLite

SQLite database engine implementations for Vir. Supports two deployment profiles: an experimental pure Vir
in-memory/file storage engine (`sqlite`), and a high-performance native POSIX FFI binding (`db.sqlite`)
wrapping system `libsqlite3`.

## Boundary

### Implementation Profiles

| Profile | Module Identity | Source Path | Backing Engine | Status |
|---|---|---|---|---|
| **Pure Vir** | `sqlite` | `vir/sqlite/sqlite.vri` | Pure Vir B-tree, Pager, and SQL Evaluator | Experimental (`draft`) |
| **Native FFI** | `db.sqlite` | `vir/db/sqlite.vri` | System `libsqlite3` dynamic library | Supported (`draft`) |

This is a restricted, explicit execution and storage profile, not full SQLite
compatibility or a production certification. STLB-ISS-0050 remains implementing.

Supported SQL: one CREATE TABLE, INSERT VALUES (including several rows and
explicit column lists), UPDATE non-primary-key columns and DELETE. SELECT
supports explicit/implicit aliases, qualified columns and wildcards, inner,
left, right, full and cross joins with ON predicates, WHERE, DISTINCT, GROUP BY,
HAVING, ORDER BY (direction, NULLS FIRST/LAST, aliases and positive positions),
LIMIT/OFFSET and LIMIT offset,count. Results are fully materialized; joins use
nested loops and DISTINCT/group matching use linear scans.

Expressions include typed parameters, NULL/booleans, decimal integer/real and
quoted text/BLOB literals, unary signs/NOT/bitwise complement, arithmetic,
concatenation, bit operations, BINARY comparisons, IS [NOT] TRUE/FALSE, IN lists,
BETWEEN, LIKE with ESCAPE, GLOB, CASE and CAST. Decimal-to-binary64 conversion
uses exact rational rounding; real-to-text conversion follows SQLite's 15-digit
SQL formatting. Integer overflow in arithmetic promotes to real, division by
zero returns NULL, and integer sum overflow produces a SQL error.

Scalar functions: typeof, length, octet_length, lower, upper, abs, sign, unicode,
char, hex, unhex, substr/substring, instr, replace, trim/ltrim/rtrim, nullif,
coalesce, ifnull, iif/if, scalar min/max, like, glob, quote, concat, concat_ws and
zeroblob. Conditional functions and CASE evaluate only selected branches.
Aggregates: count, sum, avg, total, min/max and group_concat/string_agg, including
single-argument DISTINCT. Sums use compensated floating-point accumulation.
Typed bindings carry signed 64-bit integers, reals, UTF-8 text and arbitrary
binary blobs; embedded NUL bytes remain length-bearing data.

Schema: ordinary UTF-8 rowid tables, INTEGER/INT/BIGINT, REAL, TEXT and BLOB,
NOT NULL, and one exactly INTEGER PRIMARY KEY alias. Unsupported constraints,
indexes (including implicit UNIQUE indexes), triggers, views, generated columns,
WITHOUT ROWID, virtual tables, TEMP/IF NOT EXISTS and ALTER/DROP are rejected.
Subqueries/CTEs/compound SELECT, windows, NATURAL/USING joins, explicit collations,
unlisted scalar functions, hexadecimal integer/numeric-underscore literals,
RETURNING, default values, updating the rowid alias and random rowid allocation
after INT64_MAX remain outside this profile. INTEGER/REAL/TEXT affinity includes
numeric-text and real-text conversion. REAL columns expose integer-optimized
records as real values. This list is an implementation boundary; it does not
establish exhaustive SQLite conformance for every expression combination.

Storage: SQLite 3 pages of 512–65536 bytes, schema format 4, no reserved bytes,
no auto-vacuum, table interior/leaf pages, overflow chains and signed rowids.
Files exceeding 1 GiB (which require SQLite's special lock-byte page) are outside
the initial rebuild/journal profile and fail before persistence.
The separate sqlite.index component reads/writes index leaf/interior pages and
overflow records, with cross-tool integrity tests. SQL schema integration and
index maintenance are pending; SqliteDatabase continues rejecting indexed
database files so a rebuild cannot discard an index.
The initial persistent OS provider is Darwin 64-bit, local regular files with
one hard link. A connection holds a lifetime byte-range lock over SQLite's
512-byte lock region: writable access is exclusive; read-only access uses a
read lock. A local-thread inode registry prevents same-process descriptor
closure from dropping another connection's locks. Owners are not synchronized
for concurrent threads or workers.

Transactions retain a whole-file private snapshot and rebuild B-trees. This
trades write amplification and memory for a small explicit profile; it is not
an incremental pager. DELETE journals retain every original page, use a
4096-byte journal header/sector policy, nonce/checksums, fsync plus Darwin
F_FULLFSYNC on data/journal files, directory sync, and recovery before header
parsing. The tested host uses local APFS; actual power-cut/storage-controller
behavior and sector sizes above 4096 are not certified. Recovery accepts the
engine's single-header complete before-images. Foreign partial/multi-header
journals fail closed for recovery by upstream SQLite. WAL files/sidecars and
unknown recovery states are rejected before mutation. Read-only connections
cannot recover journals.

SQL BEGIN [DEFERRED/IMMEDIATE/EXCLUSIVE] [TRANSACTION], COMMIT/END, ROLLBACK,
SAVEPOINT, ROLLBACK TO and RELEASE are supported. Nested/duplicate savepoint names
resolve from the innermost frame; releasing an outermost savepoint transaction
commits it. These commands use the same connection lock/snapshot policy as the
method APIs; savepoints copy the private image.

Options are explicit policy, not language/file-format limits:
maximumFileBytes defaults to 64 MiB (file-image budget, not a total-process RAM
cap); maximumParameters=4096; maximumSqlDepth=128; pageSize=4096;
maximumValueBytes=67108864 (per text/blob result or binding, configurable through
SQLite's signed 32-bit length ceiling). Oversized values report code 18.
Allocation failure may panic. Results are fully materialized owned snapshots.

Ownership: database, statement, rows and SqlValue wrappers are single owners;
do not copy them and release aliases. Finalize every statement before close.
Bindings consume values; results/cell accessors copy them. Query/SQL source
arguments are borrowed and copied as necessary.

SqliteError exposes code, an offset in the offending input span/page (or zero
when there is no source position), and a borrowed static message. Codes:
1 SQL, 5 busy, 8 read-only, 10 I/O, 11 corrupt, 14 cannot-open, 18 budget/range,
19 constraint, 20 type mismatch, 21 misuse, 25 binding range, 26 not-a-database,
1000 unsupported profile. SqliteRunResult exposes changes and lastInsertRowid.

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| generic sql processing | sql | builders, AST and typed values | vir/sql/processing.vri | keep |
| existing native adapter | db.sqlite / sql.legacy | adapter-specific | vir/db/sqlite.vri | keep |
| new pure engine | sqlite | explicit experimental profile | vir/sqlite/sqlite.vri | keep |

No automatic adapter or InterVir migration is performed.

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `sqlite.options` | `sqlite.options` | `sqlite.options() -> SqliteOptions` | experimental |
| `sqlite.memory` | `sqlite.memory` | `sqlite.memory() -> Result of (SqliteDatabase, SqliteError)` | experimental |
| `sqlite.memoryWith` | `sqlite.memoryWith` | `sqlite.memoryWith(options: SqliteOptions) -> Result of (SqliteDatabase, SqliteError)` | experimental |
| `sqlite.open` | `sqlite.open` | `sqlite.open(path: string) -> Result of (SqliteDatabase, SqliteError)` | experimental |
| `sqlite.openWith` | `sqlite.openWith` | `sqlite.openWith(path: string, options: SqliteOptions) -> Result of (SqliteDatabase, SqliteError)` | experimental |
| `sqlite.database.prepare` | `SqliteDatabase.prepare` | `db.prepare(text: string) -> Result of (SqliteStatement, SqliteError)` | experimental |
| `sqlite.database.exec` | `SqliteDatabase.exec` | `db.exec(text: string) -> Result of (SqliteRunResult, SqliteError)` | experimental |
| `sqlite.database.query` | `SqliteDatabase.query` | `db.query(ref query: SqlStatement) -> Result of (SqliteRows, SqliteError)` | experimental |
| `sqlite.database.begin` | `SqliteDatabase.begin` | `db.begin() -> Result of (bool, SqliteError)` | experimental |
| `sqlite.database.commit` | `SqliteDatabase.commit` | `db.commit() -> Result of (bool, SqliteError)` | experimental |
| `sqlite.database.rollback` | `SqliteDatabase.rollback` | `db.rollback() -> Result of (bool, SqliteError)` | experimental |
| `sqlite.database.close` | `SqliteDatabase.close` | `db.close() -> Result of (bool, SqliteError)` | experimental |
| `sqlite.statement.parameterCount` | `SqliteStatement.parameterCount` | `statement.parameterCount() -> int` | experimental |
| `sqlite.statement.bind` | `SqliteStatement.bind` | `statement.bind(index: int, value: SqlValue) -> Result of (bool, SqliteError)` | experimental |
| `sqlite.statement.clearBindings` | `SqliteStatement.clearBindings` | `statement.clearBindings()` | experimental |
| `sqlite.statement.all` | `SqliteStatement.all` | `statement.all() -> Result of (SqliteRows, SqliteError)` | experimental |
| `sqlite.statement.run` | `SqliteStatement.run` | `statement.run() -> Result of (SqliteRunResult, SqliteError)` | experimental |
| `sqlite.statement.free` | `SqliteStatement.free` | `statement.free()` | experimental |
| `sqlite.rows.length` | `SqliteRows.length` | `rows.length() -> int` | experimental |
| `sqlite.rows.columnCount` | `SqliteRows.columnCount` | `rows.columnCount() -> int` | experimental |
| `sqlite.rows.columnName` | `SqliteRows.columnName` | `rows.columnName(index: int) -> string` | experimental |
| `sqlite.rows.value` | `SqliteRows.value` | `rows.value(row: int, column: int) -> SqlValue` | experimental |
| `sqlite.rows.free` | `SqliteRows.free` | `rows.free()` | experimental |

---

<a id="sqlite.options"></a>
## `sqlite.options`

<!--
id: sqlite.options
api: sqlite.options
-->

```vir
sqlite.options() -> SqliteOptions
```

Returns defaults: readOnly=false, maximumFileBytes=67108864, pageSize=4096, maximumParameters=4096, maximumSqlDepth=128, maximumValueBytes=67108864.

### Parameters

None.

### Returns

SqliteOptions; an editable value copied into a new connection.

### Errors

None.

### Example

```vir
var options = sqlite.options()
```

---

<a id="sqlite.memory"></a>
## `sqlite.memory`

<!--
id: sqlite.memory
api: sqlite.memory
-->

```vir
sqlite.memory() -> Result of (SqliteDatabase, SqliteError)
```

Creates an independent in-memory database with the default budgets.

### Parameters

None.

### Returns

An owned database, or a typed error.

### Errors

Allocation/initialization failure.

### Example

```vir
var opened = sqlite.memory()
```

---

<a id="sqlite.memoryWith"></a>
## `sqlite.memoryWith`

<!--
id: sqlite.memoryWith
api: sqlite.memoryWith
-->

```vir
sqlite.memoryWith(options: SqliteOptions) -> Result of (SqliteDatabase, SqliteError)
```

Creates an in-memory database with explicit budgets and page size.

### Parameters

#### `options: SqliteOptions`
Positive byte/depth budgets, nonnegative parameter budget, and a power-of-two page size from 512 through 65536.

### Returns

An owned database, or a typed error.

### Errors

21 for invalid options; allocation failure may panic.

### Example

```vir
var opened = sqlite.memoryWith(sqlite.options())
```

---

<a id="sqlite.open"></a>
## `sqlite.open`

<!--
id: sqlite.open
api: sqlite.open
-->

```vir
sqlite.open(path: string) -> Result of (SqliteDatabase, SqliteError)
```

Opens or creates a persistent database and performs supported journal recovery before interpreting its pages. Uses default options.

### Parameters

#### `path: string`
Nonempty UTF-8 filesystem path, without NUL. Borrowed during the call.

### Returns

An owned database holding a lifetime file lock.

### Errors

Busy, I/O, corrupt/unsupported file or journal, invalid path, and budget errors.

### Example

```vir
var opened = sqlite.open("app.db")
```

---

<a id="sqlite.openWith"></a>
## `sqlite.openWith`

<!--
id: sqlite.openWith
api: sqlite.openWith
-->

```vir
sqlite.openWith(path: string, options: SqliteOptions) -> Result of (SqliteDatabase, SqliteError)
```

Opens persistent storage with explicit options. readOnly prevents creation, recovery and mutation. Existing file page size governs existing databases.

### Parameters

#### `path: string`
Borrowed nonempty UTF-8 filesystem path without NUL.

#### `options: SqliteOptions`
Copied connection options. pageSize selects the first newly created image.

### Returns

An owned database, or a typed error.

### Errors

Invalid options/path, busy, read-only recovery, I/O, unsupported format, corruption and budget errors.

### Example

```vir
var options = sqlite.options()
options.readOnly = true
var opened = sqlite.openWith("app.db", options)
```

---

<a id="sqlite.database.prepare"></a>
## `SqliteDatabase.prepare`

<!--
id: sqlite.database.prepare
api: SqliteDatabase.prepare
-->

```vir
db.prepare(text: string) -> Result of (SqliteStatement, SqliteError)
```

Parses exactly one statement and allocates NULL bindings. Semantic/profile checks run at execution. Each live statement keeps the database busy for close.

### Parameters

#### `text: string`
Borrowed trusted SQL source; copied by the statement. Bind untrusted values separately.

### Returns

An owned reusable statement, or a typed error.

### Errors

Closed/poisoned connection, parse and configured parameter/nesting errors.

### Example

```vir
var prepared = db.prepare("SELECT * FROM users WHERE id = ?1")
```

---

<a id="sqlite.database.exec"></a>
## `SqliteDatabase.exec`

<!--
id: sqlite.database.exec
api: SqliteDatabase.exec
-->

```vir
db.exec(text: string) -> Result of (SqliteRunResult, SqliteError)
```

Prepares, runs and finalizes one trusted statement. Use prepared binding for user data. Transaction control is exposed through database methods.

### Parameters

#### `text: string`
Borrowed developer-controlled SQL; multiple statements are rejected.

### Returns

SqliteRunResult with changes and lastInsertRowid, or a typed error.

### Errors

Parse, unsupported profile, constraints, budget and persistent I/O errors.

### Example

```vir
var result = db.exec("CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT)")
```

---

<a id="sqlite.database.query"></a>
## `SqliteDatabase.query`

<!--
id: sqlite.database.query
api: SqliteDatabase.query
-->

```vir
db.query(ref query: SqlStatement) -> Result of (SqliteRows, SqliteError)
```

Executes a compiled generic sql statement with deep-copied typed parameters. The source statement remains owned by its caller.

### Parameters

#### `query: SqlStatement`
Borrowed compiled statement, normally built with sql.sqlite(); exact parameter count must match.

### Returns

An independent owned result snapshot. Mutation statements return zero result rows.

### Errors

Parameter count, execution/profile, constraints and I/O errors.

### Example

```vir
var result = db.query(compiled)
```

---

<a id="sqlite.database.begin"></a>
## `SqliteDatabase.begin`

<!--
id: sqlite.database.begin
api: SqliteDatabase.begin
-->

```vir
db.begin() -> Result of (bool, SqliteError)
```

Starts one snapshot transaction. Subsequent writes remain in the private image until commit. Nested transactions are rejected.

### Parameters

None.

### Returns

true acknowledges an active new transaction; otherwise a typed error.

### Errors

1 if already active; closed/poisoned connection errors.

### Example

```vir
var started = db.begin()
```

---

<a id="sqlite.database.commit"></a>
## `SqliteDatabase.commit`

<!--
id: sqlite.database.commit
api: SqliteDatabase.commit
-->

```vir
db.commit() -> Result of (bool, SqliteError)
```

Commits the active transaction. Persistent dirty images use a durable full before-image rollback journal. A write/sync failure poisons the connection and preserves recovery state.

### Parameters

None.

### Returns

true acknowledges successful completion; otherwise a typed error.

### Errors

1 if inactive; I/O/recovery errors. A post-publication error can have an uncertain commit outcome; close and reopen.

### Example

```vir
var committed = db.commit()
```

---

<a id="sqlite.database.rollback"></a>
## `SqliteDatabase.rollback`

<!--
id: sqlite.database.rollback
api: SqliteDatabase.rollback
-->

```vir
db.rollback() -> Result of (bool, SqliteError)
```

Discards the active private image and restores its snapshot. A poisoned connection requires close/reopen rather than an in-memory rollback.

### Parameters

None.

### Returns

true acknowledges rollback; otherwise a typed error.

### Errors

1 if inactive; closed/poisoned connection errors.

### Example

```vir
var rolledBack = db.rollback()
```

---

<a id="sqlite.database.close"></a>
## `SqliteDatabase.close`

<!--
id: sqlite.database.close
api: SqliteDatabase.close
-->

```vir
db.close() -> Result of (bool, SqliteError)
```

Releases the connection and file lock. Discards an uncommitted private transaction. Fails while statements are live. Calling again on the same cleared owner is harmless.

### Parameters

None.

### Returns

true acknowledges closure (including an already cleared owner); otherwise a typed error.

### Errors

5 while statements remain live.

### Example

```vir
var closed = db.close()
```

---

<a id="sqlite.statement.parameterCount"></a>
## `SqliteStatement.parameterCount`

<!--
id: sqlite.statement.parameterCount
api: SqliteStatement.parameterCount
-->

```vir
statement.parameterCount() -> int
```

Reports the maximum one-based parameter index, including holes. All slots initially contain SQL NULL.

### Parameters

None.

### Returns

Number of binding slots; nonnegative.

### Errors

None for a live statement.

### Example

```vir
let count = statement.parameterCount()
```

---

<a id="sqlite.statement.bind"></a>
## `SqliteStatement.bind`

<!--
id: sqlite.statement.bind
api: SqliteStatement.bind
-->

```vir
statement.bind(index: int, value: SqlValue) -> Result of (bool, SqliteError)
```

Replaces one binding and consumes value on both success and failure. Bindings persist across runs; use clone() to retain a SqlValue owner. Values never enter SQL source text.

### Parameters

#### `index: int`
One-based slot, from 1 through parameterCount().

#### `value: SqlValue`
Owned typed value produced by sql.integer/text/real/blob/boolean/null; ownership transfers.

### Returns

true acknowledges replacement; otherwise a typed error.

### Errors

25 for out-of-range or finalized statement. The supplied value is still consumed.

### Example

```vir
var bound = statement.bind(1, sql.text("O'Reilly"))
```

---

<a id="sqlite.statement.clearBindings"></a>
## `SqliteStatement.clearBindings`

<!--
id: sqlite.statement.clearBindings
api: SqliteStatement.clearBindings
-->

```vir
statement.clearBindings()
```

Releases every bound value and restores NULL slots. A finalized statement is ignored.

### Parameters

None.

### Returns

No value.

### Errors

None.

### Example

```vir
statement.clearBindings()
```

---

<a id="sqlite.statement.all"></a>
## `SqliteStatement.all`

<!--
id: sqlite.statement.all
api: SqliteStatement.all
-->

```vir
statement.all() -> Result of (SqliteRows, SqliteError)
```

Executes from the beginning using current bindings and returns an independent result snapshot. Reusable without reset. Failed mutations leave the logical database image unchanged.

### Parameters

None.

### Returns

Owned SqliteRows, including column names for an empty SELECT result.

### Errors

Execution/profile, constraints, budget and I/O errors.

### Example

```vir
var result = statement.all()
```

---

<a id="sqlite.statement.run"></a>
## `SqliteStatement.run`

<!--
id: sqlite.statement.run
api: SqliteStatement.run
-->

```vir
statement.run() -> Result of (SqliteRunResult, SqliteError)
```

Executes and discards result rows. The result reports this execution's changes and the connection's last successful insert rowid.

### Parameters

None.

### Returns

SqliteRunResult; changes is the number of inserted/updated/deleted rows; lastInsertRowid starts at zero.

### Errors

Same execution errors as all().

### Example

```vir
var result = statement.run()
```

---

<a id="sqlite.statement.free"></a>
## `SqliteStatement.free`

<!--
id: sqlite.statement.free
api: SqliteStatement.free
-->

```vir
statement.free()
```

Finalizes the statement, releases AST/bindings and removes its close barrier. Repeated release of the same cleared owner is harmless.

### Parameters

None.

### Returns

No value.

### Errors

None. Do not copy owners and free aliases.

### Example

```vir
statement.free()
```

---

<a id="sqlite.rows.length"></a>
## `SqliteRows.length`

<!--
id: sqlite.rows.length
api: SqliteRows.length
-->

```vir
rows.length() -> int
```

Counts materialized result rows.

### Parameters

None.

### Returns

Nonnegative row count.

### Errors

None.

### Example

```vir
let count = rows.length()
```

---

<a id="sqlite.rows.columnCount"></a>
## `SqliteRows.columnCount`

<!--
id: sqlite.rows.columnCount
api: SqliteRows.columnCount
-->

```vir
rows.columnCount() -> int
```

Counts result columns, including when no row matched.

### Parameters

None.

### Returns

Nonnegative column count.

### Errors

None.

### Example

```vir
let count = rows.columnCount()
```

---

<a id="sqlite.rows.columnName"></a>
## `SqliteRows.columnName`

<!--
id: sqlite.rows.columnName
api: SqliteRows.columnName
-->

```vir
rows.columnName(index: int) -> string
```

Copies the output name: explicit alias, column name, or expression source span.

### Parameters

#### `index: int`
Zero-based column index less than columnCount().

### Returns

An owned native string; release it with string.free or str_free.

### Errors

Panics for an invalid index.

### Example

```vir
let name = rows.columnName(0)
```

---

<a id="sqlite.rows.value"></a>
## `SqliteRows.value`

<!--
id: sqlite.rows.value
api: SqliteRows.value
-->

```vir
rows.value(row: int, column: int) -> SqlValue
```

Deep-copies a cell. The result survives rows.free(), statement.free() and database.close().

### Parameters

#### `row: int`
Zero-based row index less than length().

#### `column: int`
Zero-based column index less than columnCount().

### Returns

Owned SqlValue; caller releases it with free(). SQLite booleans are integers and bound NaN becomes NULL.

### Errors

Panics for invalid indices.

### Example

```vir
var value = rows.value(0, 0)
value.free()
```

---

<a id="sqlite.rows.free"></a>
## `SqliteRows.free`

<!--
id: sqlite.rows.free
api: SqliteRows.free
-->

```vir
rows.free()
```

---

# Native FFI Module (`db.sqlite`)

The `db.sqlite` module provides direct C FFI access to the host system's `libsqlite3` dynamic library (`/usr/lib/libsqlite3.dylib` on macOS, `libsqlite3.so` on Linux). It offers prepared statements, step-by-step cursor execution, transactional primitives, and typed column access with minimal overhead.

## Migration Map (`db.sqlite`)

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `SqliteDb` | `sqlite.Database` | `entity Database: handle: ptr, path: string, isOpen: bool` | `vir/db/sqlite.vri` | rename |
| `SqliteStmt` | `sqlite.Statement` | `entity Statement: handle: ptr, database: ptr, sql: string` | `vir/db/sqlite.vri` | rename |
| `SqliteRow` | `sqlite.Row` | `entity Row: values: Vec of (Value)` | `vir/db/sqlite.vri` | rename |
| `SqliteValue` | `sqlite.Value` | `enum Value: Integer(val: int), Real(val: float), Text(val: string), Blob(val: string), Null` | `vir/db/sqlite.vri` | rename |
| `sqlite_open` | `sqlite.open` | `sqlite.open(path: string) -> Result` | `vir/db/sqlite.vri` | rename |
| `sqlite_open_memory` | `sqlite.openMemory` | `sqlite.openMemory() -> Result` | `vir/db/sqlite.vri` | rename |
| `sqlite_close` | `sqlite.close` | `sqlite.close(ref db: Database) -> Result` | `vir/db/sqlite.vri` | rename |
| `sqlite_exec` | `sqlite.execute` | `sqlite.execute(ref db: Database, sql: string) -> Result` | `vir/db/sqlite.vri` | rename |
| `sqlite_prepare` | `sqlite.prepare` | `sqlite.prepare(ref db: Database, sql: string) -> Result` | `vir/db/sqlite.vri` | rename |
| `sqlite_bind_int` | `sqlite.bindInteger` | `sqlite.bindInteger(ref stmt: Statement, index: int, value: int) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_bind_float` | `sqlite.bindReal` | `sqlite.bindReal(ref stmt: Statement, index: int, value: float) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_bind_text` | `sqlite.bindText` | `sqlite.bindText(ref stmt: Statement, index: int, value: string) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_bind_null` | `sqlite.bindNull` | `sqlite.bindNull(ref stmt: Statement, index: int) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_step` | `sqlite.step` | `sqlite.step(ref stmt: Statement) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_column_count`| `sqlite.columnCount` | `sqlite.columnCount(ref stmt: Statement) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_column_type` | `sqlite.columnType` | `sqlite.columnType(ref stmt: Statement, column: int) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_column_int` | `sqlite.columnInteger` | `sqlite.columnInteger(ref stmt: Statement, column: int) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_column_float`| `sqlite.columnReal` | `sqlite.columnReal(ref stmt: Statement, column: int) -> float` | `vir/db/sqlite.vri` | rename |
| `sqlite_column_text` | `sqlite.columnText` | `sqlite.columnText(ref stmt: Statement, column: int) -> string` | `vir/db/sqlite.vri` | rename |
| `sqlite_reset` | `sqlite.reset` | `sqlite.reset(ref stmt: Statement) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_finalize` | `sqlite.finalize` | `sqlite.finalize(ref stmt: Statement) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_query` | `sqlite.query` | `sqlite.query(ref db: Database, sql: string) -> Result` | `vir/db/sqlite.vri` | rename |
| `sqlite_begin` | `sqlite.begin` | `sqlite.begin(ref db: Database) -> Result` | `vir/db/sqlite.vri` | rename |
| `sqlite_commit` | `sqlite.commit` | `sqlite.commit(ref db: Database) -> Result` | `vir/db/sqlite.vri` | rename |
| `sqlite_rollback` | `sqlite.rollback` | `sqlite.rollback(ref db: Database) -> Result` | `vir/db/sqlite.vri` | rename |
| `sqlite_last_insert_id`| `sqlite.lastInsertRowId`| `sqlite.lastInsertRowId(ref db: Database) -> int` | `vir/db/sqlite.vri` | rename |
| `sqlite_changes` | `sqlite.changes` | `sqlite.changes(ref db: Database) -> int` | `vir/db/sqlite.vri` | rename |

## API Summary (`db.sqlite`)

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `sqlite.Database` | `sqlite.Database` | `entity Database` | stable |
| `sqlite.Statement` | `sqlite.Statement` | `entity Statement` | stable |
| `sqlite.Row` | `sqlite.Row` | `entity Row` | stable |
| `sqlite.Value` | `sqlite.Value` | `enum Value` | stable |
| `sqlite.open` | `sqlite.open` | `sqlite.open(path: string) -> Result` | stable |
| `sqlite.openMemory` | `sqlite.openMemory` | `sqlite.openMemory() -> Result` | stable |
| `sqlite.close` | `sqlite.close` | `sqlite.close(ref db: Database) -> Result` | stable |
| `sqlite.execute` | `sqlite.execute` | `sqlite.execute(ref db: Database, sql: string) -> Result` | stable |
| `sqlite.prepare` | `sqlite.prepare` | `sqlite.prepare(ref db: Database, sql: string) -> Result` | stable |
| `sqlite.bindInteger`| `sqlite.bindInteger` | `sqlite.bindInteger(ref stmt: Statement, index: int, value: int) -> int` | stable |
| `sqlite.bindReal` | `sqlite.bindReal` | `sqlite.bindReal(ref stmt: Statement, index: int, value: float) -> int` | stable |
| `sqlite.bindText` | `sqlite.bindText` | `sqlite.bindText(ref stmt: Statement, index: int, value: string) -> int` | stable |
| `sqlite.bindNull` | `sqlite.bindNull` | `sqlite.bindNull(ref stmt: Statement, index: int) -> int` | stable |
| `sqlite.step` | `sqlite.step` | `sqlite.step(ref stmt: Statement) -> int` | stable |
| `sqlite.columnCount`| `sqlite.columnCount`| `sqlite.columnCount(ref stmt: Statement) -> int` | stable |
| `sqlite.columnType` | `sqlite.columnType` | `sqlite.columnType(ref stmt: Statement, column: int) -> int` | stable |
| `sqlite.columnInteger`| `sqlite.columnInteger` | `sqlite.columnInteger(ref stmt: Statement, column: int) -> int` | stable |
| `sqlite.columnReal` | `sqlite.columnReal` | `sqlite.columnReal(ref stmt: Statement, column: int) -> float` | stable |
| `sqlite.columnText` | `sqlite.columnText` | `sqlite.columnText(ref stmt: Statement, column: int) -> string` | stable |
| `sqlite.reset` | `sqlite.reset` | `sqlite.reset(ref stmt: Statement) -> int` | stable |
| `sqlite.finalize` | `sqlite.finalize` | `sqlite.finalize(ref stmt: Statement) -> int` | stable |
| `sqlite.query` | `sqlite.query` | `sqlite.query(ref db: Database, sql: string) -> Result` | stable |
| `sqlite.begin` | `sqlite.begin` | `sqlite.begin(ref db: Database) -> Result` | stable |
| `sqlite.commit` | `sqlite.commit` | `sqlite.commit(ref db: Database) -> Result` | stable |
| `sqlite.rollback` | `sqlite.rollback` | `sqlite.rollback(ref db: Database) -> Result` | stable |
| `sqlite.lastInsertRowId`| `sqlite.lastInsertRowId`| `sqlite.lastInsertRowId(ref db: Database) -> int` | stable |
| `sqlite.changes` | `sqlite.changes` | `sqlite.changes(ref db: Database) -> int` | stable |

### Usage Example

```vir
import SqliteDb, SqliteValue, sqlite_open_memory, sqlite_exec, sqlite_query, sqlite_close from db.sqlite
import Vec, vec_len, vec_get from vec
import isSuccess, unwrap from result

func main:
    let db_res = sqlite_open_memory()
    if !isSuccess(db_res) do out 1 end
    var db: SqliteDb = unwrap(db_res)

    sqlite_exec(db, "CREATE TABLE users (id INTEGER PRIMARY KEY, name TEXT);")
    sqlite_exec(db, "INSERT INTO users (name) VALUES ('Alice');")

    let q_res = sqlite_query(db, "SELECT id, name FROM users;")
    # process results...

    sqlite_close(db)
    out 0
end.
```

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_sqlite_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Payload enum conformance: Verified payload enum constructor and query execution without keyword/syntax collisions.
- Semantic validation: `./bin/virc stdlib/vir/db/sqlite.vri --check --json` passes with zero diagnostics.



