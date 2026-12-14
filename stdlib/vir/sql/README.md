# SQL processing

Use `import sql` or `include sql`. No database library or server is required to
construct, parse or compile a query.

```vir
import sql

func main:
    var query = sql.select("users")
    query.column("id")
    query.whereEqual("email", sql.text("O'Reilly"))
    query.orderBy("id", sql.descending())
    query.limit(20)

    var postgres = query.build(sql.postgres())
    var sqlite = query.build(sql.sqlite())
    query.free()

    # SELECT "id" FROM "users" WHERE "email" = $1 ORDER BY "id" DESC LIMIT 20
    print(postgres.sqlText())
    # SELECT "id" FROM "users" WHERE "email" = ?1 ORDER BY "id" DESC LIMIT 20
    print(sqlite.sqlText())

    # Use the driver's prepared binding API with statement.parameter(i).
    # Values are not part of sqlText(). Never concatenate them into SQL.
    postgres.free()
    sqlite.free()
end.
```

`build` returns a statement directly and panics on invalid construction.
`compile` returns `Result of (SqlStatement, SqlError)` for recoverable failures.
Both preserve the builder and create independent parameter copies. `sqlText()`
returns an owned string; release returned text through the standard string free
operation when retaining/repeating it in a long-running process.

INSERT and UPDATE use `query.set("column", sql.text(value))`; comparisons use
`query.where("age", sql.greaterEqual(), sql.integer(18))`. DELETE uses
`sql.deleteFrom("users")`. CREATE TABLE uses `sql.createTable`, `define` with
`sql.integerType()/textType()/realType()/blobType()/booleanType()` and optional
`temporary()`. NULL equality becomes `IS NULL`. Non-equality NULL comparisons
are rejected. `orWhere` follows SQL AND/OR precedence; it does not implicitly
group earlier predicates.

All structured table/column paths are checked and quoted. Sort/comparison/type
choices are closed selectors. Identifiers cannot be bound as values; applications
still need an authorization allow-list for permitted tables and columns. Returned
values retain Null/Integer/Real/Text/Blob/Boolean types. Binary values accept a
borrowed `Slice` through `sql.blob`; their bytes are copied immediately.

For a trusted developer-written statement, use `sql.raw("SELECT ?1")` and
`query.bind(sql.integer(7))`. Raw SQL and the parser are not sanitizers for user
SQL. Exact arity, positive indices and use of every bound slot are checked.
Repeated/out-of-order indices are supported: PostgreSQL/SQLite keep numbered
slots; MySQL receives duplicated/reordered values for each positional `?`.

`sql.parse` returns an indexed structural AST with byte spans; `sql.stringify`
renders validated tokens for a dialect. This is a documented subset, not a full
vendor parser or semantic validator. The default recursive-expression budget is
128 and can be changed using `parseWithDepth` or builder `maxDepth`. Internal
storage grows independently of that explicit policy.

See [the full API and grammar profile](../../registry/sql.md). Existing database
wrappers are separate: the old `sql` source is preserved under `sql.legacy`, and
`db.query` remains a deprecated compatibility path outside the new security
contract. Neither is certified by these SQL-processing tests.

Run `bash tests/test_sql.sh`. On macOS, `SQL_TEST_SQLITE=1` adds actual SQLite
prepared execution. `SQL_TEST_POSTGRES=1` and `SQL_TEST_PG_CONNINFO` add PostgreSQL
prepared execution using the test-only libpq fixture. These foreign libraries
are dependencies of oracle tests, not of `import sql`. MySQL is an output profile
with parameter-order tests; no MySQL live-server result is claimed.
