---
module: postgres
title: PostgreSQL
summary: PostgreSQL Wire Protocol v3 client encoder, decoder, message framing, and result extraction.
source:
  - name: net.postgres
    path: vir/net/postgres.vri
status: draft
notes: >-
  Provides pure-Vir protocol serialization and deserialization for the PostgreSQL Wire Protocol 3.0,
  covering startup negotiation, simple query execution, extended query protocol (Parse, Bind, Execute, Sync),
  row description parsing, and typed tabular result construction.
---

# PostgreSQL

Pure-Vir implementation of the PostgreSQL Wire Protocol version 3.0 frontend. It provides byte-level
message construction, frontend command encoding, backend response parsing, and structured tabular
result mapping without requiring external C libraries (`libpq`).

```vir
import PgConnParams, PgResult, PgRow, pg_startup_message, pg_simple_query from net.postgres

func main:
    let params = PgConnParams (
        host: "127.0.0.1",
        port_num: 5432,
        user: "postgres",
        password: "secret",
        database: "mydb"
    )
    let startup_pkt = pg_startup_message(params)
    let query_pkt = pg_simple_query("SELECT 42;")
    out 0
end.
```

## Boundary

| In `postgres` | Not in `postgres` |
|---|---|
| PostgreSQL Wire Protocol v3 message framing | Network socket transport / connection loop → [`socket`](socket.md) |
| Frontend protocol packets (Startup, Query, Parse, Bind, Execute) | TLS encryption layer → `tls` |
| Backend packet parser (RowDescription, DataRow, CommandComplete) | SQL query construction / sanitization → [`sql`](sql.md) |
| In-memory tabular result builder (`PgResult`, `PgRow`, `PgColumn`) | Connection pooling / ORM framework → `intervir.db` |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `PgConnParams` | `postgres.ConnectionConfig` | `entity ConnectionConfig: host: string, portNumber: int, user: string, password: string, database: string` | `vir/net/postgres.vri` | rename |
| `PgMessage` | `postgres.Message` | `entity Message: messageType: int, length: int, payload: string` | `vir/net/postgres.vri` | rename |
| `PgColumn` | `postgres.Column` | `entity Column: name: string, tableOid: int, columnAttributeNumber: int, typeOid: int, typeSize: int, typeModifier: int, formatCode: int` | `vir/net/postgres.vri` | rename |
| `PgRow` | `postgres.Row` | `entity Row: values: Vec of (Option of (string))` | `vir/net/postgres.vri` | rename |
| `PgResult` | `postgres.Result` | `entity Result: columns: Vec of (Column), rows: Vec of (Row), commandTag: string` | `vir/net/postgres.vri` | rename |
| `pg_startup_message` | `postgres.startupMessage` | `postgres.startupMessage(config: ConnectionConfig) -> string` | `vir/net/postgres.vri` | rename |
| `pg_simple_query` | `postgres.query` | `postgres.query(sql: string) -> string` | `vir/net/postgres.vri` | rename |
| `pg_parse` | `postgres.parse` | `postgres.parse(statement: string, query: string, parameterTypes: Vec of (int)) -> string` | `vir/net/postgres.vri` | rename |
| `pg_bind` | `postgres.bind` | `postgres.bind(portal: string, statement: string, values: Vec of (string)) -> string` | `vir/net/postgres.vri` | rename |
| `pg_execute` | `postgres.execute` | `postgres.execute(portal: string, maxRows: int) -> string` | `vir/net/postgres.vri` | rename |
| `pg_sync` | `postgres.sync` | `postgres.sync() -> string` | `vir/net/postgres.vri` | rename |
| `pg_terminate` | `postgres.terminate` | `postgres.terminate() -> string` | `vir/net/postgres.vri` | rename |
| `pg_password_message` | `postgres.passwordMessage` | `postgres.passwordMessage(password: string) -> string` | `vir/net/postgres.vri` | rename |
| `pg_parse_message` | `postgres.parseMessage` | `postgres.parseMessage(raw: string) -> Option of (Message)` | `vir/net/postgres.vri` | rename |
| `pg_parse_row_desc` | `postgres.parseRowDescription` | `postgres.parseRowDescription(payload: string) -> Vec of (Column)` | `vir/net/postgres.vri` | rename |
| `pg_parse_data_row` | `postgres.parseDataRow` | `postgres.parseDataRow(payload: string) -> Row` | `vir/net/postgres.vri` | rename |
| `pg_result_new` | `postgres.allocResult` | `postgres.allocResult() -> Result` | `vir/net/postgres.vri` | rename |
| `pg_result_column_index`| `postgres.columnIndex` | `postgres.columnIndex(ref res: Result, columnName: string) -> int` | `vir/net/postgres.vri` | rename |
| `pg_row_get` | `postgres.get` | `postgres.get(ref row: Row, index: int) -> Option of (string)` | `vir/net/postgres.vri` | rename |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `postgres.ConnectionConfig` | `postgres.ConnectionConfig` | `entity ConnectionConfig` | stable |
| `postgres.Message` | `postgres.Message` | `entity Message` | stable |
| `postgres.Column` | `postgres.Column` | `entity Column` | stable |
| `postgres.Row` | `postgres.Row` | `entity Row` | stable |
| `postgres.Result` | `postgres.Result` | `entity Result` | stable |
| `postgres.startupMessage` | `postgres.startupMessage` | `postgres.startupMessage(config: ConnectionConfig) -> string` | stable |
| `postgres.query` | `postgres.query` | `postgres.query(sql: string) -> string` | stable |
| `postgres.parse` | `postgres.parse` | `postgres.parse(statement: string, query: string, parameterTypes: Vec of (int)) -> string` | stable |
| `postgres.bind` | `postgres.bind` | `postgres.bind(portal: string, statement: string, values: Vec of (string)) -> string` | stable |
| `postgres.execute` | `postgres.execute` | `postgres.execute(portal: string, maxRows: int) -> string` | stable |
| `postgres.sync` | `postgres.sync` | `postgres.sync() -> string` | stable |
| `postgres.terminate` | `postgres.terminate` | `postgres.terminate() -> string` | stable |
| `postgres.passwordMessage`| `postgres.passwordMessage`| `postgres.passwordMessage(password: string) -> string` | stable |
| `postgres.parseMessage` | `postgres.parseMessage` | `postgres.parseMessage(raw: string) -> Option of (Message)` | stable |
| `postgres.parseRowDescription` | `postgres.parseRowDescription` | `postgres.parseRowDescription(payload: string) -> Vec of (Column)` | stable |
| `postgres.parseDataRow` | `postgres.parseDataRow` | `postgres.parseDataRow(payload: string) -> Row` | stable |
| `postgres.allocResult` | `postgres.allocResult` | `postgres.allocResult() -> Result` | stable |
| `postgres.columnIndex` | `postgres.columnIndex` | `postgres.columnIndex(ref res: Result, columnName: string) -> int` | stable |
| `postgres.get` | `postgres.get` | `postgres.get(ref row: Row, index: int) -> Option of (string)` | stable |

---

<a id="postgres.ConnectionConfig"></a>
## `postgres.ConnectionConfig`

<!--
id: postgres.ConnectionConfig
api: postgres.ConnectionConfig
previous: PgConnParams
-->

```vir
entity ConnectionConfig:
    host: string
    portNumber: int
    user: string
    password: string
    database: string
```

Connection configuration parameters entity containing host, port, user, password, and database.

---

<a id="postgres.Message"></a>
## `postgres.Message`

<!--
id: postgres.Message
api: postgres.Message
previous: PgMessage
-->

```vir
entity Message:
    messageType: int
    length: int
    payload: string
```

Parsed backend protocol message containing single-byte type tag, packet length, and raw string payload.

---

<a id="postgres.Column"></a>
## `postgres.Column`

<!--
id: postgres.Column
api: postgres.Column
previous: PgColumn
-->

```vir
entity Column:
    name: string
    tableOid: int
    columnAttributeNumber: int
    typeOid: int
    typeSize: int
    typeModifier: int
    formatCode: int
```

Row description column descriptor metadata.

---

<a id="postgres.Row"></a>
## `postgres.Row`

<!--
id: postgres.Row
api: postgres.Row
previous: PgRow
-->

```vir
entity Row:
    values: Vec of (Option of (string))
```

Single tabular data row containing optional string cell values.

---

<a id="postgres.Result"></a>
## `postgres.Result`

<!--
id: postgres.Result
api: postgres.Result
previous: PgResult
-->

```vir
entity Result:
    columns: Vec of (Column)
    rows: Vec of (Row)
    commandTag: string
```

Tabular query execution result set containing column schemas, rows, and completed command tag.

---

<a id="postgres.startupMessage"></a>
## `postgres.startupMessage`

<!--
id: postgres.startupMessage
api: postgres.startupMessage
previous: pg_startup_message
-->

```vir
postgres.startupMessage(config: ConnectionConfig) -> string
```

Encodes the initial PostgreSQL v3.0 startup packet containing protocol version (`3.0`), `user`, `database`, and parameters terminated by null bytes.

### Parameters

#### `config: ConnectionConfig`

Connection settings including user and database.

### Returns

Serialized packet string.

### Errors

None.

### Example

```vir
let pkt = postgres.startupMessage(cfg)
```

---

<a id="postgres.query"></a>
## `postgres.query`

<!--
id: postgres.query
api: postgres.query
previous: pg_simple_query
-->

```vir
postgres.query(sql: string) -> string
```

Encodes a simple text query message tagged with `'Q'` (`81`) followed by 4-byte big-endian packet length and null-terminated SQL query text.

### Parameters

#### `sql: string`

SQL statement string.

### Returns

Serialized packet string.

### Errors

None.

### Example

```vir
let q = postgres.query("SELECT 1;")
```

---

<a id="postgres.parse"></a>
## `postgres.parse`

<!--
id: postgres.parse
api: postgres.parse
previous: pg_parse
-->

```vir
postgres.parse(statement: string, query: string, parameterTypes: Vec of (int)) -> string
```

Encodes an extended query protocol `Parse` message (`'P'`), specifying destination prepared statement name, query text, and typed parameter OIDs.

---

<a id="postgres.bind"></a>
## `postgres.bind`

<!--
id: postgres.bind
api: postgres.bind
previous: pg_bind
-->

```vir
postgres.bind(portal: string, statement: string, values: Vec of (string)) -> string
```

Encodes an extended query protocol `Bind` message (`'B'`), binding concrete parameter values to a prepared statement into a named portal.

---

<a id="postgres.execute"></a>
## `postgres.execute`

<!--
id: postgres.execute
api: postgres.execute
previous: pg_execute
-->

```vir
postgres.execute(portal: string, maxRows: int) -> string
```

Encodes an extended query protocol `Execute` message (`'E'`), commanding execution of a portal up to `maxRows` rows.

---

<a id="postgres.sync"></a>
## `postgres.sync`

<!--
id: postgres.sync
api: postgres.sync
previous: pg_sync
-->

```vir
postgres.sync() -> string
```

Encodes a `Sync` message (`'S'`), signalling closure of extended query pipeline and requesting backend state synchronization.

---

<a id="postgres.terminate"></a>
## `postgres.terminate`

<!--
id: postgres.terminate
api: postgres.terminate
previous: pg_terminate
-->

```vir
postgres.terminate() -> string
```

Encodes a `Terminate` message (`'X'`), cleanly notifying server of client disconnect.

---

<a id="postgres.passwordMessage"></a>
## `postgres.passwordMessage`

<!--
id: postgres.passwordMessage
api: postgres.passwordMessage
previous: pg_password_message
-->

```vir
postgres.passwordMessage(password: string) -> string
```

Encodes a cleartext password response packet (`'p'`).

---

<a id="postgres.parseMessage"></a>
## `postgres.parseMessage`

<!--
id: postgres.parseMessage
api: postgres.parseMessage
previous: pg_parse_message
-->

```vir
postgres.parseMessage(raw: string) -> Option of (Message)
```

Parses framing header (1-byte type + 4-byte length) from stream buffer.

---

<a id="postgres.parseRowDescription"></a>
## `postgres.parseRowDescription`

<!--
id: postgres.parseRowDescription
api: postgres.parseRowDescription
previous: pg_parse_row_desc
-->

```vir
postgres.parseRowDescription(payload: string) -> Vec of (Column)
```

Decodes RowDescription packet payload into a vector of Column descriptors.

---

<a id="postgres.parseDataRow"></a>
## `postgres.parseDataRow`

<!--
id: postgres.parseDataRow
api: postgres.parseDataRow
previous: pg_parse_data_row
-->

```vir
postgres.parseDataRow(payload: string) -> Row
```

Decodes DataRow packet payload into column string cells.

---

<a id="postgres.allocResult"></a>
## `postgres.allocResult`

<!--
id: postgres.allocResult
api: postgres.allocResult
previous: pg_result_new
-->

```vir
postgres.allocResult() -> Result
```

Initializes an empty tabular Result container.

---

<a id="postgres.columnIndex"></a>
## `postgres.columnIndex`

<!--
id: postgres.columnIndex
api: postgres.columnIndex
previous: pg_result_column_index
-->

```vir
postgres.columnIndex(ref res: Result, columnName: string) -> int
```

Finds zero-based column index matching given name in `Result.columns`. Returns `-1` if not found.

---

<a id="postgres.get"></a>
## `postgres.get`

<!--
id: postgres.get
api: postgres.get
previous: pg_row_get
-->

```vir
postgres.get(ref row: Row, index: int) -> Option of (string)
```

Retrieves `Option of (string)` value at specified column index from `Row`. Returns `None` if index is out of bounds or value is SQL NULL.

## Notes

- Wire protocol integer serialization uses network byte order (big-endian 32-bit and 16-bit).
- Safe for non-blocking I/O event loops: parser takes raw byte chunks and extracts self-contained `Message` frames.

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_postgres_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Protocol framing tests: Startup packet layout, MD5/cleartext password payload, simple query message, and row description parsing.
- Semantic validation: `./bin/virc stdlib/vir/net/postgres.vri --check --json` passes with zero diagnostics.

