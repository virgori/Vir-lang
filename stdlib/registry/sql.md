---
module: sql
title: Sql
summary: Parameterized SQL construction, structural parsing and PostgreSQL SQLite MySQL output profiles.
source:
  - name: sql
    path: vir/sql/processing.vri
  - name: sql.core
    path: vir/sql/core.vri
  - name: sql.syntax
    path: vir/sql/syntax.vri
  - name: sql.parser
    path: vir/sql/parser.vri
  - name: sql.builder
    path: vir/sql/builder.vri
status: draft
notes: >-
  Pure SQL processing, no database runtime dependency. SQL text and typed values
  remain separate; execution adapters must use prepared binding. Raw SQL is
  explicitly developer-trusted. Support is limited to the documented profile.
---

# Sql

`import sql` or `include sql` provides standalone SQL processing. Prefer structured
builders for application values. Compile once for a selected dialect and pass both
the SQL text and typed parameters to the driver's prepared-statement operation.

## Boundary

SQL injection prevention depends on preserving the SQL/data boundary through the
driver. This module never interpolates values into SQL, validates identifier paths,
and uses closed comparison/sort selectors. It does not authorize dynamic table/column
choices; applications still select allowed resources and enforce access control.
`sql.raw` and `sql.parse` are not sanitizers for arbitrary attacker-controlled SQL.

PostgreSQL uses $n slots; SQLite uses ?n; MySQL output uses positional ? and copies
parameters into occurrence order, including duplicates. The MySQL profile has no
live-server certification in this change. Blob, boolean and numeric values retain
types; adapters choose appropriate native bindings/OIDs, encodings and lengths.
PostgreSQL text NUL is rejected; use blob for binary. No driver execution, ORM,
storage, migrations or transaction manager is included.

Every builder/value/statement/AST is an owner: do not copy its fields or forge raw
storage. Text/blob inputs are copied. Passing SqlValue to set/where/bind transfers
ownership. Compilation and parameter(index) deep-copy; either source can be freed
first. Free owners explicitly; strings returned by getters are owned copies, released
through the standard string free operation, and asBytes returns an owned Buffer.
These mutable owners are local-thread values; no synchronization is supplied.

```vir
import sql

var query = sql.select("users")
query.column("id")
query.whereEqual("email", sql.text("O'Reilly"))
var statement = query.build(sql.postgres())
query.free()
# Bind statement.parameter(i) using the driver; never concatenate its value.
print(statement.sqlText())
statement.free()
```

The Result-returning compile operation is the recoverable form; build panics on
invalid construction. Pattern-matching consumers can import SqlStatement/SqlError
from the same sql entry point. Namespace selector methods avoid needing internal
module imports for dialects, comparison operators, directions and column types.

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| old sql db_open/db_exec/db_prepare/db_query | explicit legacy adapter or database driver | adapter-specific; not SQL processing | vir/sql/legacy.vri | move |
| db.query qb_* | sql structured builders | builder + separately bound typed values | vir/sql/processing.vri | split |
| native_sqlite3_* under old sql | driver-only | no native database symbols in canonical sql | vir/sql/legacy.vri | internal |
| new sql namespace | sql | parameterized processing facade | vir/sql/processing.vri | keep |

The old sql source was copied verbatim to sql.legacy before changing the canonical
entry. That legacy adapter and db.sqlite retain their previous support limitations;
this change does not certify them. Existing db.query remains a deprecated source
compatibility path, outside this module's injection-prevention guarantees. Replace
raw identifier/operator fragments with checked builders and keep values typed.

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `sql.postgres` | `sql.postgres` | `sql.postgres() -> SqlDialect` | draft |
| `sql.sqlite` | `sql.sqlite` | `sql.sqlite() -> SqlDialect` | draft |
| `sql.mysql` | `sql.mysql` | `sql.mysql() -> SqlDialect` | draft |
| `sql.ascending` | `sql.ascending` | `sql.ascending() -> SqlOrder` | draft |
| `sql.descending` | `sql.descending` | `sql.descending() -> SqlOrder` | draft |
| `sql.equal` | `sql.equal` | `sql.equal() -> SqlOperator` | draft |
| `sql.notEqual` | `sql.notEqual` | `sql.notEqual() -> SqlOperator` | draft |
| `sql.less` | `sql.less` | `sql.less() -> SqlOperator` | draft |
| `sql.lessEqual` | `sql.lessEqual` | `sql.lessEqual() -> SqlOperator` | draft |
| `sql.greater` | `sql.greater` | `sql.greater() -> SqlOperator` | draft |
| `sql.greaterEqual` | `sql.greaterEqual` | `sql.greaterEqual() -> SqlOperator` | draft |
| `sql.like` | `sql.like` | `sql.like() -> SqlOperator` | draft |
| `sql.notLike` | `sql.notLike` | `sql.notLike() -> SqlOperator` | draft |
| `sql.integerType` | `sql.integerType` | `sql.integerType() -> SqlType` | draft |
| `sql.realType` | `sql.realType` | `sql.realType() -> SqlType` | draft |
| `sql.textType` | `sql.textType` | `sql.textType() -> SqlType` | draft |
| `sql.blobType` | `sql.blobType` | `sql.blobType() -> SqlType` | draft |
| `sql.booleanType` | `sql.booleanType` | `sql.booleanType() -> SqlType` | draft |
| `sql.select` | `sql.select` | `sql.select(table: string) -> SqlBuilder` | draft |
| `sql.insertInto` | `sql.insertInto` | `sql.insertInto(table: string) -> SqlBuilder` | draft |
| `sql.update` | `sql.update` | `sql.update(table: string) -> SqlBuilder` | draft |
| `sql.deleteFrom` | `sql.deleteFrom` | `sql.deleteFrom(table: string) -> SqlBuilder` | draft |
| `sql.createTable` | `sql.createTable` | `sql.createTable(table: string) -> SqlBuilder` | draft |
| `sql.raw` | `sql.raw` | `sql.raw(trustedSql: string) -> SqlBuilder` | draft |
| `sql.text` | `sql.text` | `sql.text(value: string) -> SqlValue` | draft |
| `sql.integer` | `sql.integer` | `sql.integer(value: int) -> SqlValue` | draft |
| `sql.real` | `sql.real` | `sql.real(value: float) -> SqlValue` | draft |
| `sql.boolean` | `sql.boolean` | `sql.boolean(value: bool) -> SqlValue` | draft |
| `sql.null` | `sql.null` | `sql.null() -> SqlValue` | draft |
| `sql.blob` | `sql.blob` | `sql.blob(bytes: Slice) -> SqlValue` | draft |
| `sql.identifier` | `sql.identifier` | `sql.identifier(name: string) -> Result of (string, SqlError)` | draft |
| `sql.parse` | `sql.parse` | `sql.parse(text: string) -> Result of (SqlAst, SqlError)` | draft |
| `sql.parseWithDepth` | `sql.parseWithDepth` | `sql.parseWithDepth(text: string; maximumDepth: int) -> Result of (SqlAst, SqlError)` | draft |
| `sql.stringify` | `sql.stringify` | `sql.stringify(ref tree: SqlAst; dialect: SqlDialect) -> Result of (string, SqlError)` | draft |
| `sql.builder.column` | `query.column` | `query.column(name: string) -> void` | draft |
| `sql.builder.set` | `query.set` | `query.set(name: string; value: SqlValue) -> void` | draft |
| `sql.builder.where` | `query.where` | `query.where(column: string; operation: SqlOperator; value: SqlValue) -> void` | draft |
| `sql.builder.orWhere` | `query.orWhere` | `query.orWhere(column: string; operation: SqlOperator; value: SqlValue) -> void` | draft |
| `sql.builder.whereEqual` | `query.whereEqual` | `query.whereEqual(column: string; value: SqlValue) -> void` | draft |
| `sql.builder.orderBy` | `query.orderBy` | `query.orderBy(column: string; direction: SqlOrder) -> void` | draft |
| `sql.builder.limit` | `query.limit` | `query.limit(count: int) -> void` | draft |
| `sql.builder.offset` | `query.offset` | `query.offset(count: int) -> void` | draft |
| `sql.builder.returning` | `query.returning` | `query.returning(column: string) -> void` | draft |
| `sql.builder.join` | `query.join` | `query.join(table: string; left: string; right: string) -> void` | draft |
| `sql.builder.leftJoin` | `query.leftJoin` | `query.leftJoin(table: string; left: string; right: string) -> void` | draft |
| `sql.builder.define` | `query.define` | `query.define(column: string; kind: SqlType; nullable: bool) -> void` | draft |
| `sql.builder.temporary` | `query.temporary` | `query.temporary() -> void` | draft |
| `sql.builder.bind` | `query.bind` | `query.bind(value: SqlValue) -> void` | draft |
| `sql.builder.compile` | `query.compile` | `query.compile(dialect: SqlDialect) -> Result of (SqlStatement, SqlError)` | draft |
| `sql.builder.build` | `query.build` | `query.build(dialect: SqlDialect) -> SqlStatement` | draft |
| `sql.builder.maxDepth` | `query.maxDepth` | `query.maxDepth(limit: int) -> void` | draft |
| `sql.builder.free` | `query.free` | `query.free() -> void` | draft |
| `sql.statement.sqlText` | `statement.sqlText` | `statement.sqlText() -> string` | draft |
| `sql.statement.parameterCount` | `statement.parameterCount` | `statement.parameterCount() -> int` | draft |
| `sql.statement.parameter` | `statement.parameter` | `statement.parameter(index: int) -> SqlValue` | draft |
| `sql.statement.free` | `statement.free` | `statement.free() -> void` | draft |
| `sql.value.kind` | `value.kind` | `value.kind() -> SqlType` | draft |
| `sql.value.asInt` | `value.asInt` | `value.asInt() -> int` | draft |
| `sql.value.asReal` | `value.asReal` | `value.asReal() -> float` | draft |
| `sql.value.asText` | `value.asText` | `value.asText() -> string` | draft |
| `sql.value.asBytes` | `value.asBytes` | `value.asBytes() -> Buffer` | draft |
| `sql.value.asBool` | `value.asBool` | `value.asBool() -> bool` | draft |
| `sql.value.byteLength` | `value.byteLength` | `value.byteLength() -> int` | draft |
| `sql.value.clone` | `value.clone` | `value.clone() -> SqlValue` | draft |
| `sql.value.free` | `value.free` | `value.free() -> void` | draft |
| `sql.ast.tokenCount` | `tree.tokenCount` | `tree.tokenCount() -> int` | draft |
| `sql.ast.nodeCount` | `tree.nodeCount` | `tree.nodeCount() -> int` | draft |
| `sql.ast.root` | `tree.root` | `tree.root() -> int` | draft |
| `sql.ast.parameterCount` | `tree.parameterCount` | `tree.parameterCount() -> int` | draft |
| `sql.ast.free` | `tree.free` | `tree.free() -> void` | draft |
| `sql.ast.tokenKind` | `tree.tokenKind` | `tree.tokenKind(index: int) -> SqlTokenKind` | draft |
| `sql.ast.tokenStart` | `tree.tokenStart` | `tree.tokenStart(index: int) -> int` | draft |
| `sql.ast.tokenEnd` | `tree.tokenEnd` | `tree.tokenEnd(index: int) -> int` | draft |
| `sql.ast.tokenText` | `tree.tokenText` | `tree.tokenText(index: int) -> string` | draft |
| `sql.ast.nodeKind` | `tree.nodeKind` | `tree.nodeKind(index: int) -> SqlNodeKind` | draft |
| `sql.ast.nodeToken` | `tree.nodeToken` | `tree.nodeToken(index: int) -> int` | draft |
| `sql.ast.nodeLeft` | `tree.nodeLeft` | `tree.nodeLeft(index: int) -> int` | draft |
| `sql.ast.nodeRight` | `tree.nodeRight` | `tree.nodeRight(index: int) -> int` | draft |
| `sql.ast.nodeNext` | `tree.nodeNext` | `tree.nodeNext(index: int) -> int` | draft |
| `sql.ast.nodeStart` | `tree.nodeStart` | `tree.nodeStart(index: int) -> int` | draft |
| `sql.ast.nodeEnd` | `tree.nodeEnd` | `tree.nodeEnd(index: int) -> int` | draft |

---

<a id="sql.postgres"></a>
## `sql.postgres`

<!--
id: sql.postgres
api: sql.postgres
-->

```vir
sql.postgres() -> SqlDialect
```

PostgreSQL: numbered $n parameters and ANSI identifier quoting.

### Parameters

None.

### Returns

`SqlDialect`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.postgres()
```

---

<a id="sql.sqlite"></a>
## `sql.sqlite`

<!--
id: sql.sqlite
api: sql.sqlite
-->

```vir
sql.sqlite() -> SqlDialect
```

SQLite: numbered ?n parameters and ANSI identifier quoting.

### Parameters

None.

### Returns

`SqlDialect`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.sqlite()
```

---

<a id="sql.mysql"></a>
## `sql.mysql`

<!--
id: sql.mysql
api: sql.mysql
-->

```vir
sql.mysql() -> SqlDialect
```

MySQL output profile: positional ? parameters, reordered copies and backtick identifiers.

### Parameters

None.

### Returns

`SqlDialect`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.mysql()
```

---

<a id="sql.ascending"></a>
## `sql.ascending`

<!--
id: sql.ascending
api: sql.ascending
-->

```vir
sql.ascending() -> SqlOrder
```

Closed ascending ordering selector.

### Parameters

None.

### Returns

`SqlOrder`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.ascending()
```

---

<a id="sql.descending"></a>
## `sql.descending`

<!--
id: sql.descending
api: sql.descending
-->

```vir
sql.descending() -> SqlOrder
```

Closed descending ordering selector.

### Parameters

None.

### Returns

`SqlOrder`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.descending()
```

---

<a id="sql.equal"></a>
## `sql.equal`

<!--
id: sql.equal
api: sql.equal
-->

```vir
sql.equal() -> SqlOperator
```

Closed equality selector.

### Parameters

None.

### Returns

`SqlOperator`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.equal()
```

---

<a id="sql.notEqual"></a>
## `sql.notEqual`

<!--
id: sql.notEqual
api: sql.notEqual
-->

```vir
sql.notEqual() -> SqlOperator
```

Closed inequality selector.

### Parameters

None.

### Returns

`SqlOperator`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.notEqual()
```

---

<a id="sql.less"></a>
## `sql.less`

<!--
id: sql.less
api: sql.less
-->

```vir
sql.less() -> SqlOperator
```

Closed less-than selector.

### Parameters

None.

### Returns

`SqlOperator`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.less()
```

---

<a id="sql.lessEqual"></a>
## `sql.lessEqual`

<!--
id: sql.lessEqual
api: sql.lessEqual
-->

```vir
sql.lessEqual() -> SqlOperator
```

Closed less-than-or-equal selector.

### Parameters

None.

### Returns

`SqlOperator`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.lessEqual()
```

---

<a id="sql.greater"></a>
## `sql.greater`

<!--
id: sql.greater
api: sql.greater
-->

```vir
sql.greater() -> SqlOperator
```

Closed greater-than selector.

### Parameters

None.

### Returns

`SqlOperator`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.greater()
```

---

<a id="sql.greaterEqual"></a>
## `sql.greaterEqual`

<!--
id: sql.greaterEqual
api: sql.greaterEqual
-->

```vir
sql.greaterEqual() -> SqlOperator
```

Closed greater-than-or-equal selector.

### Parameters

None.

### Returns

`SqlOperator`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.greaterEqual()
```

---

<a id="sql.like"></a>
## `sql.like`

<!--
id: sql.like
api: sql.like
-->

```vir
sql.like() -> SqlOperator
```

Closed LIKE selector; pattern metacharacters retain LIKE semantics.

### Parameters

None.

### Returns

`SqlOperator`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.like()
```

---

<a id="sql.notLike"></a>
## `sql.notLike`

<!--
id: sql.notLike
api: sql.notLike
-->

```vir
sql.notLike() -> SqlOperator
```

Closed NOT LIKE selector.

### Parameters

None.

### Returns

`SqlOperator`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.notLike()
```

---

<a id="sql.integerType"></a>
## `sql.integerType`

<!--
id: sql.integerType
api: sql.integerType
-->

```vir
sql.integerType() -> SqlType
```

Column type selector: integer.

### Parameters

None.

### Returns

`SqlType`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.integerType()
```

---

<a id="sql.realType"></a>
## `sql.realType`

<!--
id: sql.realType
api: sql.realType
-->

```vir
sql.realType() -> SqlType
```

Column type selector: real.

### Parameters

None.

### Returns

`SqlType`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.realType()
```

---

<a id="sql.textType"></a>
## `sql.textType`

<!--
id: sql.textType
api: sql.textType
-->

```vir
sql.textType() -> SqlType
```

Column type selector: UTF-8 text.

### Parameters

None.

### Returns

`SqlType`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.textType()
```

---

<a id="sql.blobType"></a>
## `sql.blobType`

<!--
id: sql.blobType
api: sql.blobType
-->

```vir
sql.blobType() -> SqlType
```

Column type selector: binary bytes.

### Parameters

None.

### Returns

`SqlType`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.blobType()
```

---

<a id="sql.booleanType"></a>
## `sql.booleanType`

<!--
id: sql.booleanType
api: sql.booleanType
-->

```vir
sql.booleanType() -> SqlType
```

Column type selector: boolean.

### Parameters

None.

### Returns

`SqlType`: The value described above.

### Errors

None.

### Example

```vir
let selected = sql.booleanType()
```

---

<a id="sql.select"></a>
## `sql.select`

<!--
id: sql.select
api: sql.select
-->

```vir
sql.select(table: string) -> SqlBuilder
```

Create an owned SELECT builder. Copy the table path; checked errors are returned by compile or panic through build.

### Parameters

#### `table: string`

Nonempty dot-separated identifier path. Components start with ASCII letter, underscore or UTF-8 non-ASCII bytes; subsequent ASCII digits are allowed. Raw SQL fragments are rejected.

### Returns

`SqlBuilder`: Owned result; release after use.

### Errors

Allocation failure can panic; invalid names become a recoverable compile error.

### Example

```vir
var query = sql.select("users")
```

---

<a id="sql.insertInto"></a>
## `sql.insertInto`

<!--
id: sql.insertInto
api: sql.insertInto
-->

```vir
sql.insertInto(table: string) -> SqlBuilder
```

Create an owned INSERT builder. Copy the table path; checked errors are returned by compile or panic through build.

### Parameters

#### `table: string`

Nonempty dot-separated identifier path. Components start with ASCII letter, underscore or UTF-8 non-ASCII bytes; subsequent ASCII digits are allowed. Raw SQL fragments are rejected.

### Returns

`SqlBuilder`: Owned result; release after use.

### Errors

Allocation failure can panic; invalid names become a recoverable compile error.

### Example

```vir
var query = sql.insertInto("users")
```

---

<a id="sql.update"></a>
## `sql.update`

<!--
id: sql.update
api: sql.update
-->

```vir
sql.update(table: string) -> SqlBuilder
```

Create an owned UPDATE builder. Copy the table path; checked errors are returned by compile or panic through build.

### Parameters

#### `table: string`

Nonempty dot-separated identifier path. Components start with ASCII letter, underscore or UTF-8 non-ASCII bytes; subsequent ASCII digits are allowed. Raw SQL fragments are rejected.

### Returns

`SqlBuilder`: Owned result; release after use.

### Errors

Allocation failure can panic; invalid names become a recoverable compile error.

### Example

```vir
var query = sql.update("users")
```

---

<a id="sql.deleteFrom"></a>
## `sql.deleteFrom`

<!--
id: sql.deleteFrom
api: sql.deleteFrom
-->

```vir
sql.deleteFrom(table: string) -> SqlBuilder
```

Create an owned DELETE builder. Copy the table path; checked errors are returned by compile or panic through build.

### Parameters

#### `table: string`

Nonempty dot-separated identifier path. Components start with ASCII letter, underscore or UTF-8 non-ASCII bytes; subsequent ASCII digits are allowed. Raw SQL fragments are rejected.

### Returns

`SqlBuilder`: Owned result; release after use.

### Errors

Allocation failure can panic; invalid names become a recoverable compile error.

### Example

```vir
var query = sql.deleteFrom("users")
```

---

<a id="sql.createTable"></a>
## `sql.createTable`

<!--
id: sql.createTable
api: sql.createTable
-->

```vir
sql.createTable(table: string) -> SqlBuilder
```

Create an owned CREATE TABLE builder. Copy the table path; checked errors are returned by compile or panic through build.

### Parameters

#### `table: string`

Nonempty dot-separated identifier path. Components start with ASCII letter, underscore or UTF-8 non-ASCII bytes; subsequent ASCII digits are allowed. Raw SQL fragments are rejected.

### Returns

`SqlBuilder`: Owned result; release after use.

### Errors

Allocation failure can panic; invalid names become a recoverable compile error.

### Example

```vir
var query = sql.createTable("users")
```

---

<a id="sql.raw"></a>
## `sql.raw`

<!--
id: sql.raw
api: sql.raw
-->

```vir
sql.raw(trustedSql: string) -> SqlBuilder
```

Explicit escape hatch for developer-controlled SQL in the documented grammar profile. This is not an SQL sanitizer; never concatenate user data into this input.

### Parameters

#### `trustedSql: string`

Owned input copy; bind external values separately. Supports ? / ?n / $n placeholders in expression positions.

### Returns

`SqlBuilder`: Owned result; release after use.

### Errors

Parsing, multiple statements and parameter errors are returned by compile.

### Example

```vir
var query = sql.raw("SELECT ?1")
query.bind(sql.integer(7))
```

---

<a id="sql.text"></a>
## `sql.text`

<!--
id: sql.text
api: sql.text
-->

```vir
sql.text(value: string) -> SqlValue
```

Create an owned typed parameter. UTF-8 text; copied immediately, never escaped into SQL.

### Parameters

#### `value: string`

Value copied into independent owned storage. Text UTF-8 validity is checked during compile; PostgreSQL text containing NUL is rejected.

### Returns

`SqlValue`: Owned result; release after use.

### Errors

Allocation failure can panic.

### Example

```vir
var value = sql.text("O'Reilly")
value.free()
```

---

<a id="sql.integer"></a>
## `sql.integer`

<!--
id: sql.integer
api: sql.integer
-->

```vir
sql.integer(value: int) -> SqlValue
```

Create an owned typed parameter. Signed integer without a text conversion.

### Parameters

#### `value: int`

Value copied into independent owned storage. Text UTF-8 validity is checked during compile; PostgreSQL text containing NUL is rejected.

### Returns

`SqlValue`: Owned result; release after use.

### Errors

Allocation failure can panic.

### Example

```vir
var value = sql.integer(7)
value.free()
```

---

<a id="sql.real"></a>
## `sql.real`

<!--
id: sql.real
api: sql.real
-->

```vir
sql.real(value: float) -> SqlValue
```

Create an owned typed parameter. Binary floating-point value without decimal formatting.

### Parameters

#### `value: float`

Value copied into independent owned storage. Text UTF-8 validity is checked during compile; PostgreSQL text containing NUL is rejected.

### Returns

`SqlValue`: Owned result; release after use.

### Errors

Allocation failure can panic.

### Example

```vir
var value = sql.real(-1.125)
value.free()
```

---

<a id="sql.boolean"></a>
## `sql.boolean`

<!--
id: sql.boolean
api: sql.boolean
-->

```vir
sql.boolean(value: bool) -> SqlValue
```

Create an owned typed parameter. Boolean, distinct from integer at the API boundary.

### Parameters

#### `value: bool`

Value copied into independent owned storage. Text UTF-8 validity is checked during compile; PostgreSQL text containing NUL is rejected.

### Returns

`SqlValue`: Owned result; release after use.

### Errors

Allocation failure can panic.

### Example

```vir
var value = sql.boolean(true)
value.free()
```

---

<a id="sql.null"></a>
## `sql.null`

<!--
id: sql.null
api: sql.null
-->

```vir
sql.null() -> SqlValue
```

Create an owned SQL NULL value. In equality predicates the builder emits IS NULL / IS NOT NULL without a bound slot.

### Parameters

None.

### Returns

`SqlValue`: Owned result; release after use.

### Errors

Allocation failure can panic.

### Example

```vir
var value = sql.null()
value.free()
```

---

<a id="sql.blob"></a>
## `sql.blob`

<!--
id: sql.blob
api: sql.blob
-->

```vir
sql.blob(bytes: Slice) -> SqlValue
```

Copy arbitrary binary data, including NUL and invalid UTF-8, into an owned parameter.

### Parameters

#### `bytes: Slice`

Borrowed byte view; length must be nonnegative and a nonempty view requires a valid data pointer. The view may be released after the call.

### Returns

`SqlValue`: Owned result; release after use.

### Errors

Invalid slice or allocation failure panics.

### Example

```vir
let bytes = Slice(data: buffer.data, len: buffer.len)
var value = sql.blob(bytes)
```

---

<a id="sql.identifier"></a>
## `sql.identifier`

<!--
id: sql.identifier
api: sql.identifier
-->

```vir
sql.identifier(name: string) -> Result of (string, SqlError)
```

Validate an identifier path and produce an owned ANSI double-quoted representation. Values and SQL expressions do not belong here.

### Parameters

#### `name: string`

Identifier path under the same rules as table names. Empty components, punctuation and NUL are rejected.

### Returns

`Result of (string, SqlError)`: Success with an owned result, or Failure carrying SqlError.

### Errors

Identifier error with byte offset 0 on an invalid name.

### Example

```vir
let checked = sql.identifier("public.users")
```

---

<a id="sql.parse"></a>
## `sql.parse`

<!--
id: sql.parse
api: sql.parse
-->

```vir
sql.parse(text: string) -> Result of (SqlAst, SqlError)
```

Parse one statement, copying its source and creating indexed tokens plus expression/clause AST. This is structural syntax processing, not vendor semantic validation.

### Parameters

#### `text: string`

UTF-8 SQL source; NUL is forbidden even in quotes/comments. At most one trailing semicolon is accepted.

### Returns

`Result of (SqlAst, SqlError)`: Success with an owned result, or Failure carrying SqlError.

### Errors

Encoding, syntax, unsupported construct, multiple-statement, parameter-index or configured-budget failure includes a byte offset.

### Example

```vir
let parsed = sql.parse("SELECT 1 + 2 * 3")
```

---

<a id="sql.parseWithDepth"></a>
## `sql.parseWithDepth`

<!--
id: sql.parseWithDepth
api: sql.parseWithDepth
-->

```vir
sql.parseWithDepth(text: string; maximumDepth: int) -> Result of (SqlAst, SqlError)
```

Parse one statement, copying its source and creating indexed tokens plus expression/clause AST. This is structural syntax processing, not vendor semantic validation.

### Parameters

#### `text: string`

UTF-8 SQL source; NUL is forbidden even in quotes/comments. At most one trailing semicolon is accepted.

#### `maximumDepth: int`

Positive explicit recursive-expression budget. parse uses 128; raise through this operation when appropriate.

### Returns

`Result of (SqlAst, SqlError)`: Success with an owned result, or Failure carrying SqlError.

### Errors

Encoding, syntax, unsupported construct, multiple-statement, parameter-index or configured-budget failure includes a byte offset.

### Example

```vir
let parsed = sql.parseWithDepth("SELECT (1)", 512)
```

---

<a id="sql.stringify"></a>
## `sql.stringify`

<!--
id: sql.stringify
api: sql.stringify
-->

```vir
sql.stringify(ref tree: SqlAst; dialect: SqlDialect) -> Result of (string, SqlError)
```

Render a live parsed AST's validated token stream, preserving quoted contents, dropping comments and normalizing token spacing. Rewrites placeholders/quoted identifiers for the selected profile. Bound parameter data is not present in an AST.

### Parameters

#### `tree: SqlAst`

Live parser-owned AST, borrowed for rendering.

#### `dialect: SqlDialect`

One of the namespace dialect selectors.

### Returns

`Result of (string, SqlError)`: Success with an owned result, or Failure carrying SqlError.

### Errors

Unsupported dialect/features produce SqlError; MySQL rejects RETURNING and portable || concatenation; dollar strings require PostgreSQL.

### Example

```vir
let rendered = sql.stringify(tree, sql.postgres())
```

---

<a id="sql.builder.column"></a>
## `query.column`

<!--
id: sql.builder.column
api: query.column
-->

```vir
query.column(name: string) -> void
```

Add a checked SELECT projection. '*' is allowed as the whole projection; raw expressions are rejected.

### Parameters

#### `name: string`

Identifier path or exactly '*'.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.column("id")
```

---

<a id="sql.builder.set"></a>
## `query.set`

<!--
id: sql.builder.set
api: query.set
-->

```vir
query.set(name: string; value: SqlValue) -> void
```

Add an INSERT column/value or UPDATE assignment. Consume the owned value, keeping its data out of SQL text.

### Parameters

#### `name: string`

Checked unqualified column name.

#### `value: SqlValue`

Ownership transfers to the builder; do not reuse it.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.set("email", sql.text("O'Reilly"))
```

---

<a id="sql.builder.where"></a>
## `query.where`

<!--
id: sql.builder.where
api: query.where
-->

```vir
query.where(column: string; operation: SqlOperator; value: SqlValue) -> void
```

Append a conjunctive AND predicate to SELECT/UPDATE/DELETE. SQL's normal AND/OR precedence applies; values are consumed. NULL permits only equality/inequality.

### Parameters

#### `column: string`

Checked identifier path.

#### `operation: SqlOperator`

Closed selector such as sql.equal(), sql.greater() or sql.like().

#### `value: SqlValue`

Owned parameter transferred to the builder.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.where("age", sql.greaterEqual(), sql.integer(18))
```

---

<a id="sql.builder.orWhere"></a>
## `query.orWhere`

<!--
id: sql.builder.orWhere
api: query.orWhere
-->

```vir
query.orWhere(column: string; operation: SqlOperator; value: SqlValue) -> void
```

Append a disjunctive OR predicate to SELECT/UPDATE/DELETE. SQL's normal AND/OR precedence applies; values are consumed. NULL permits only equality/inequality.

### Parameters

#### `column: string`

Checked identifier path.

#### `operation: SqlOperator`

Closed selector such as sql.equal(), sql.greater() or sql.like().

#### `value: SqlValue`

Owned parameter transferred to the builder.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.orWhere("age", sql.greaterEqual(), sql.integer(18))
```

---

<a id="sql.builder.whereEqual"></a>
## `query.whereEqual`

<!--
id: sql.builder.whereEqual
api: query.whereEqual
-->

```vir
query.whereEqual(column: string; value: SqlValue) -> void
```

Append a parameterized equality predicate; NULL becomes IS NULL.

### Parameters

#### `column: string`

Checked identifier path.

#### `value: SqlValue`

Owned value transferred to the builder.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.whereEqual("email", sql.text("O'Reilly"))
```

---

<a id="sql.builder.orderBy"></a>
## `query.orderBy`

<!--
id: sql.builder.orderBy
api: query.orderBy
-->

```vir
query.orderBy(column: string; direction: SqlOrder) -> void
```

Append a SELECT ordering using a closed direction selector.

### Parameters

#### `column: string`

Checked identifier path; raw ORDER BY fragments are not accepted.

#### `direction: SqlOrder`

sql.ascending() or sql.descending().

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.orderBy("id", sql.descending())
```

---

<a id="sql.builder.limit"></a>
## `query.limit`

<!--
id: sql.builder.limit
api: query.limit
-->

```vir
query.limit(count: int) -> void
```

Set the SELECT row limit; a checked integer is serialized as syntax.

### Parameters

#### `count: int`

Nonnegative row count, including zero.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.limit(10)
```

---

<a id="sql.builder.offset"></a>
## `query.offset`

<!--
id: sql.builder.offset
api: query.offset
-->

```vir
query.offset(count: int) -> void
```

Set SELECT offset; the portable profile requires an explicit limit.

### Parameters

#### `count: int`

Nonnegative row count, including zero.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.offset(10)
```

---

<a id="sql.builder.returning"></a>
## `query.returning`

<!--
id: sql.builder.returning
api: query.returning
-->

```vir
query.returning(column: string) -> void
```

Append a checked INSERT/UPDATE/DELETE RETURNING projection for PostgreSQL/SQLite. MySQL rejects this feature.

### Parameters

#### `column: string`

Identifier path or exactly '*'.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.returning("id")
```

---

<a id="sql.builder.join"></a>
## `query.join`

<!--
id: sql.builder.join
api: query.join
-->

```vir
query.join(table: string; left: string; right: string) -> void
```

Append an INNER JOIN with an identifier-to-identifier equality condition.

### Parameters

#### `table: string`

Checked joined table path.

#### `left: string`

Checked left-hand column path.

#### `right: string`

Checked right-hand column path.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.join("profiles", "users.id", "profiles.user_id")
```

---

<a id="sql.builder.leftJoin"></a>
## `query.leftJoin`

<!--
id: sql.builder.leftJoin
api: query.leftJoin
-->

```vir
query.leftJoin(table: string; left: string; right: string) -> void
```

Append an LEFT JOIN with an identifier-to-identifier equality condition.

### Parameters

#### `table: string`

Checked joined table path.

#### `left: string`

Checked left-hand column path.

#### `right: string`

Checked right-hand column path.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.leftJoin("profiles", "users.id", "profiles.user_id")
```

---

<a id="sql.builder.define"></a>
## `query.define`

<!--
id: sql.builder.define
api: query.define
-->

```vir
query.define(column: string; kind: SqlType; nullable: bool) -> void
```

Add a CREATE TABLE column using closed type selectors. Blob maps to BYTEA on PostgreSQL and BLOB elsewhere; real maps to DOUBLE PRECISION.

### Parameters

#### `column: string`

Checked unqualified column name.

#### `kind: SqlType`

integerType, realType, textType, blobType or booleanType selector.

#### `nullable: bool`

False emits NOT NULL; true permits NULL.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.define("name", sql.textType(), false)
```

---

<a id="sql.builder.temporary"></a>
## `query.temporary`

<!--
id: sql.builder.temporary
api: query.temporary
-->

```vir
query.temporary() -> void
```

Make this CREATE TABLE session-local using CREATE TEMPORARY TABLE.

### Parameters

None.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.temporary()
```

---

<a id="sql.builder.bind"></a>
## `query.bind`

<!--
id: sql.builder.bind
api: query.bind
-->

```vir
query.bind(value: SqlValue) -> void
```

Append an owned value to explicitly raw SQL. Raw queries can repeat/reorder numbered placeholders; compilation validates all slots.

### Parameters

#### `value: SqlValue`

Ownership transfers to the raw builder. Binding on a structured builder is an error.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.bind(sql.integer(7))
```

---

<a id="sql.builder.compile"></a>
## `query.compile`

<!--
id: sql.builder.compile
api: query.compile
-->

```vir
query.compile(dialect: SqlDialect) -> Result of (SqlStatement, SqlError)
```

Compile into independently owned SQL text and parameter copies. The builder remains live and can be compiled for another dialect. Enforce exact arity, valid indices and no unused/gap slots.

### Parameters

#### `dialect: SqlDialect`

sql.postgres(), sql.sqlite() or sql.mysql().

### Returns

`Result of (SqlStatement, SqlError)`: Success with an owned result, or Failure carrying SqlError.

### Errors

SqlError on invalid construction, grammar, bindings, encoding, dialect or nesting policy. Compilation never opens a database.

### Example

```vir
let compiled = query.compile(sql.postgres())
```

---

<a id="sql.builder.build"></a>
## `query.build`

<!--
id: sql.builder.build
api: query.build
-->

```vir
query.build(dialect: SqlDialect) -> SqlStatement
```

Convenience form of compile for developer-constructed queries. Return the owned statement directly.

### Parameters

#### `dialect: SqlDialect`

Supported output dialect selector.

### Returns

`SqlStatement`: Owned result; release after use.

### Errors

Panics on a compile error. Use compile for recoverable errors.

### Example

```vir
var statement = query.build(sql.sqlite())
```

---

<a id="sql.builder.maxDepth"></a>
## `query.maxDepth`

<!--
id: sql.builder.maxDepth
api: query.maxDepth
-->

```vir
query.maxDepth(limit: int) -> void
```

Configure this builder's parser recursion budget, including explicitly raw nested queries.

### Parameters

#### `limit: int`

Positive recursion budget; default 128. This is policy, not buffer capacity.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Mutators retain the first error for compile; build panics on that error. Invalid calls that consume a value release that value.

### Example

```vir
query.maxDepth(512)
```

---

<a id="sql.builder.free"></a>
## `query.free`

<!--
id: sql.builder.free
api: query.free
-->

```vir
query.free() -> void
```

Release all copied names, syntax storage and owned parameters. Already compiled statements remain valid. Repeated free is harmless; other operations after free are invalid.

### Parameters

None.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

None for a valid live or already-freed owner.

### Example

```vir
query.free()
```

---

<a id="sql.statement.sqlText"></a>
## `statement.sqlText`

<!--
id: sql.statement.sqlText
api: statement.sqlText
-->

```vir
statement.sqlText() -> string
```

Return an owned copy of the compiled SQL, containing placeholders only.

### Parameters

None.

### Returns

`string`: Owned result; release after use.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let text = statement.sqlText()
```

---

<a id="sql.statement.parameterCount"></a>
## `statement.parameterCount`

<!--
id: sql.statement.parameterCount
api: statement.parameterCount
-->

```vir
statement.parameterCount() -> int
```

Return the number of driver binding slots, zero-based for parameter access. MySQL counts occurrences; PostgreSQL/SQLite preserve numbered slots.

### Parameters

None.

### Returns

`int`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let count = statement.parameterCount()
```

---

<a id="sql.statement.parameter"></a>
## `statement.parameter`

<!--
id: sql.statement.parameter
api: statement.parameter
-->

```vir
statement.parameter(index: int) -> SqlValue
```

Return an independent owned typed parameter copy; it survives statement release.

### Parameters

#### `index: int`

Zero-based index in [0, parameterCount).

### Returns

`SqlValue`: Owned result; release after use.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
var value = statement.parameter(0)
```

---

<a id="sql.statement.free"></a>
## `statement.free`

<!--
id: sql.statement.free
api: statement.free
-->

```vir
statement.free() -> void
```

Release SQL and all statement-owned values; returned parameter copies remain live.

### Parameters

None.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
statement.free()
```

---

<a id="sql.value.kind"></a>
## `value.kind`

<!--
id: sql.value.kind
api: value.kind
-->

```vir
value.kind() -> SqlType
```

Return the typed tag: Null=0, Integer=1, Real=2, Text=3, Blob=4, Boolean=5.

### Parameters

None.

### Returns

`SqlType`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let tag = value.kind() as int
```

---

<a id="sql.value.asInt"></a>
## `value.asInt`

<!--
id: sql.value.asInt
api: value.asInt
-->

```vir
value.asInt() -> int
```

Read integer or boolean as an integer without text conversion.

### Parameters

None.

### Returns

`int`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let number = value.asInt()
```

---

<a id="sql.value.asReal"></a>
## `value.asReal`

<!--
id: sql.value.asReal
api: value.asReal
-->

```vir
value.asReal() -> float
```

Read a real parameter, preserving its floating-point value.

### Parameters

None.

### Returns

`float`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let number = value.asReal()
```

---

<a id="sql.value.asText"></a>
## `value.asText`

<!--
id: sql.value.asText
api: value.asText
-->

```vir
value.asText() -> string
```

Return an owned copy of a text parameter. Blob data is obtained through asBytes.

### Parameters

None.

### Returns

`string`: Owned result; release after use.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let text = value.asText()
```

---

<a id="sql.value.asBytes"></a>
## `value.asBytes`

<!--
id: sql.value.asBytes
api: value.asBytes
-->

```vir
value.asBytes() -> Buffer
```

Return an owned byte-buffer copy of text/blob data, preserving NUL and invalid UTF-8 in blobs.

### Parameters

None.

### Returns

`Buffer`: Owned result; release after use.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
var bytes = value.asBytes()
```

---

<a id="sql.value.asBool"></a>
## `value.asBool`

<!--
id: sql.value.asBool
api: value.asBool
-->

```vir
value.asBool() -> bool
```

Read a boolean parameter.

### Parameters

None.

### Returns

`bool`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let enabled = value.asBool()
```

---

<a id="sql.value.byteLength"></a>
## `value.byteLength`

<!--
id: sql.value.byteLength
api: value.byteLength
-->

```vir
value.byteLength() -> int
```

Return the byte count of text/blob content; scalar/NULL values have empty content.

### Parameters

None.

### Returns

`int`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let size = value.byteLength()
```

---

<a id="sql.value.clone"></a>
## `value.clone`

<!--
id: sql.value.clone
api: value.clone
-->

```vir
value.clone() -> SqlValue
```

Deep-copy a live value into an independent owner.

### Parameters

None.

### Returns

`SqlValue`: Owned result; release after use.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
var copied = value.clone()
```

---

<a id="sql.value.free"></a>
## `value.free`

<!--
id: sql.value.free
api: value.free
-->

```vir
value.free() -> void
```

Release an unused/returned owned value; a value transferred to a builder must not be reused.

### Parameters

None.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
value.free()
```

---

<a id="sql.ast.tokenCount"></a>
## `tree.tokenCount`

<!--
id: sql.ast.tokenCount
api: tree.tokenCount
-->

```vir
tree.tokenCount() -> int
```

Count lexical tokens, excluding comments and the end sentinel.

### Parameters

None.

### Returns

`int`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let count = tree.tokenCount()
```

---

<a id="sql.ast.nodeCount"></a>
## `tree.nodeCount`

<!--
id: sql.ast.nodeCount
api: tree.nodeCount
-->

```vir
tree.nodeCount() -> int
```

Count indexed expression/clause/statement nodes.

### Parameters

None.

### Returns

`int`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let count = tree.nodeCount()
```

---

<a id="sql.ast.root"></a>
## `tree.root`

<!--
id: sql.ast.root
api: tree.root
-->

```vir
tree.root() -> int
```

Return the root statement node index.

### Parameters

None.

### Returns

`int`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let root = tree.root()
```

---

<a id="sql.ast.parameterCount"></a>
## `tree.parameterCount`

<!--
id: sql.ast.parameterCount
api: tree.parameterCount
-->

```vir
tree.parameterCount() -> int
```

Return the highest required numbered parameter slot, or zero.

### Parameters

None.

### Returns

`int`: The value described above.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
let count = tree.parameterCount()
```

---

<a id="sql.ast.free"></a>
## `tree.free`

<!--
id: sql.ast.free
api: tree.free
-->

```vir
tree.free() -> void
```

Release copied source, tokens and nodes.

### Parameters

None.

### Returns

`void`: Mutates/releases the receiver; no result value.

### Errors

Invalid type/index or use after ownership transfer can panic; free on the same released owner is harmless.

### Example

```vir
tree.free()
```

---

<a id="sql.ast.tokenKind"></a>
## `tree.tokenKind`

<!--
id: sql.ast.tokenKind
api: tree.tokenKind
-->

```vir
tree.tokenKind(index: int) -> SqlTokenKind
```

Lexical token category.

### Parameters

#### `index: int`

Zero-based token index within the corresponding live count.

### Returns

`SqlTokenKind`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.tokenKind(0)
```

---

<a id="sql.ast.tokenStart"></a>
## `tree.tokenStart`

<!--
id: sql.ast.tokenStart
api: tree.tokenStart
-->

```vir
tree.tokenStart(index: int) -> int
```

Token start byte offset.

### Parameters

#### `index: int`

Zero-based token index within the corresponding live count.

### Returns

`int`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.tokenStart(0)
```

---

<a id="sql.ast.tokenEnd"></a>
## `tree.tokenEnd`

<!--
id: sql.ast.tokenEnd
api: tree.tokenEnd
-->

```vir
tree.tokenEnd(index: int) -> int
```

Token end byte offset, exclusive.

### Parameters

#### `index: int`

Zero-based token index within the corresponding live count.

### Returns

`int`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.tokenEnd(0)
```

---

<a id="sql.ast.tokenText"></a>
## `tree.tokenText`

<!--
id: sql.ast.tokenText
api: tree.tokenText
-->

```vir
tree.tokenText(index: int) -> string
```

Owned copy of the original token spelling.

### Parameters

#### `index: int`

Zero-based token index within the corresponding live count.

### Returns

`string`: Owned result; release after use.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.tokenText(0)
```

---

<a id="sql.ast.nodeKind"></a>
## `tree.nodeKind`

<!--
id: sql.ast.nodeKind
api: tree.nodeKind
-->

```vir
tree.nodeKind(index: int) -> SqlNodeKind
```

Structural node category.

### Parameters

#### `index: int`

Zero-based node index within the corresponding live count.

### Returns

`SqlNodeKind`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.nodeKind(0)
```

---

<a id="sql.ast.nodeToken"></a>
## `tree.nodeToken`

<!--
id: sql.ast.nodeToken
api: tree.nodeToken
-->

```vir
tree.nodeToken(index: int) -> int
```

Token index identifying the node/operator.

### Parameters

#### `index: int`

Zero-based node index within the corresponding live count.

### Returns

`int`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.nodeToken(0)
```

---

<a id="sql.ast.nodeLeft"></a>
## `tree.nodeLeft`

<!--
id: sql.ast.nodeLeft
api: tree.nodeLeft
-->

```vir
tree.nodeLeft(index: int) -> int
```

First child/left operand index, or -1.

### Parameters

#### `index: int`

Zero-based node index within the corresponding live count.

### Returns

`int`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.nodeLeft(0)
```

---

<a id="sql.ast.nodeRight"></a>
## `tree.nodeRight`

<!--
id: sql.ast.nodeRight
api: tree.nodeRight
-->

```vir
tree.nodeRight(index: int) -> int
```

Right operand, argument list or last clause index, depending on node kind; -1 if absent.

### Parameters

#### `index: int`

Zero-based node index within the corresponding live count.

### Returns

`int`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.nodeRight(0)
```

---

<a id="sql.ast.nodeNext"></a>
## `tree.nodeNext`

<!--
id: sql.ast.nodeNext
api: tree.nodeNext
-->

```vir
tree.nodeNext(index: int) -> int
```

Next expression/list/clause sibling, or -1.

### Parameters

#### `index: int`

Zero-based node index within the corresponding live count.

### Returns

`int`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.nodeNext(0)
```

---

<a id="sql.ast.nodeStart"></a>
## `tree.nodeStart`

<!--
id: sql.ast.nodeStart
api: tree.nodeStart
-->

```vir
tree.nodeStart(index: int) -> int
```

Node source start byte offset.

### Parameters

#### `index: int`

Zero-based node index within the corresponding live count.

### Returns

`int`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.nodeStart(0)
```

---

<a id="sql.ast.nodeEnd"></a>
## `tree.nodeEnd`

<!--
id: sql.ast.nodeEnd
api: tree.nodeEnd
-->

```vir
tree.nodeEnd(index: int) -> int
```

Node source end byte offset, exclusive; may include intervening whitespace.

### Parameters

#### `index: int`

Zero-based node index within the corresponding live count.

### Returns

`int`: The value described above.

### Errors

Out-of-range or released AST access panics.

### Example

```vir
let item = tree.nodeEnd(0)
```

## Notes

### Grammar and AST profile

Supported: SELECT with DISTINCT/ALL, expressions, explicit/implicit aliases, FROM,
INNER/LEFT/RIGHT/FULL/CROSS and comma joins, optional ON, WHERE, GROUP BY, HAVING,
ORDER BY with ASC/DESC/NULLS FIRST/LAST, LIMIT/OFFSET or LIMIT offset,count;
BEGIN/COMMIT/END/ROLLBACK/SAVEPOINT/RELEASE; INSERT explicit VALUES rows
or DEFAULT VALUES; UPDATE assignments; DELETE; optional RETURNING; CREATE [TEMPORARY]
TABLE [IF NOT EXISTS] with listed primitive types and column NULL/NOT NULL/PRIMARY
KEY/UNIQUE/DEFAULT constraints. Type/name resolution, row widths, function availability
and vendor legality are database responsibilities, not semantic checks performed here.

Expressions include literals, identifiers/qualified names, parameters, calls, groups,
SELECT subqueries in groups/IN, unary NOT/+/-/~, arithmetic, concatenation,
bit operations, comparisons, IS [NOT], [NOT] IN/LIKE/GLOB/BETWEEN, LIKE ESCAPE,
CASE and CAST. The indexed AST follows SQLite precedence for these operators;
the validated token stream preserves original operator ordering.
Do not use it to infer every vendor's expression semantics. Stringify does not edit
or optimize the AST. A statement root's left/right fields are first/last clause;
a clause's left is its expression; next links clauses or expression-list siblings.
Call nodes use left for the name and right for arguments; alias nodes use left for
the expression and right for the alias. All source positions are UTF-8 byte offsets.
Ordering nodes (kind 17) use left for the expression and right for flags:
DESC=1, NULLS FIRST=2, NULLS LAST=4. Cast nodes (21) hold value/type; Case nodes
(22) hold optional base and linked When nodes (23), whose children are condition
and result. Blob nodes (24) reference the X token. Transaction roots use kinds
30–34 and an optional name in left. These structural forms do not imply that
every database driver supports executing them.

Quoted text uses doubled single quotes; identifiers use doubled double quotes.
Line and nested block comments, hexadecimal BLOB literals, numeric exponents and PostgreSQL dollar strings are
lexed without mistaking embedded ? or ; for syntax. String backslash escapes,
backtick/bracket source identifiers, named :parameters, CTE/UNION, vendor-specific :: casts,
UPSERT and other unlisted syntax are rejected. Dollar strings are PostgreSQL-only;
MySQL rejects RETURNING and portable || rather than silently changing semantics.
This is not a general SQL dialect translator.

Parsing accepts one optional trailing semicolon and rejects additional statements.
Nesting defaults to an explicit 128-expression policy; parseWithDepth/maxDepth change
it. Source, tokens, nodes, parameters and byte buffers grow dynamically. No 64 KiB,
16-item or 128-parameter storage ceiling is imposed. Real database/driver limits
still apply at execution.

### Errors and tests

SqlError contains code, offset (zero-based source byte position) and message.
Codes: Encoding=1, Syntax=2, Unsupported=3, MultipleStatements=4, Parameter=5,
Identifier=6, State=7, Dialect=8. Construction/arity errors without a source token
use offset 0. Namespace documentation is draft, not a production-security audit.

Run `bash tests/test_sql.sh` for the native O0–O3 matrix. Optional
SQL_TEST_SQLITE=1 and SQL_TEST_POSTGRES=1 enable the macOS database fixtures.
PostgreSQL additionally requires SQL_TEST_PG_CONNINFO; its fixture creates a
session-local temporary table. The native SQLite oracle binds all six value types;
the PostgreSQL oracle binds all six value types and exercises injection/Unicode.
Its text-format float conversion is limited to the exact fixture value -1.125;
the oracle adapter is not a shipped general-purpose PostgreSQL driver.
MySQL output is checked structurally and by binding-order assertions, not live.

The security model follows [OWASP parameterization guidance](https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html).
Slot syntax is grounded in [PostgreSQL PREPARE](https://www.postgresql.org/docs/current/sql-prepare.html)
and [SQLite parameters](https://www.sqlite.org/lang_expr.html#parameters).

