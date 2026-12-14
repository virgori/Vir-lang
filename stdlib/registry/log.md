---
module: log
title: Logging
summary: Structured, leveled, thread-safe logging with spans, contextual fields, and JSON/text formatting.
source:
  - name: log.structured
    path: vir/log/structured.vri
status: stable
notes: >-
  Provides leveled logging (trace, debug, info, warn, error, fatal) with structured key-value
  attributes, text/JSON line formatters, mutex-protected thread-safe emission, and nested spans.
---

# Logging

The `log` module provides structured, leveled, thread-safe application logging with support
for structured key-value attributes, standard text and JSON formatters, and timing spans.

```vir
import Logger, LogRecord, logger_text, log_info, log_record_new, log_record_field, log_emit from log.structured

func main:
    var logger = logger_text()
    log_info(logger, "Service listening on port 8080")

    var rec = log_record_new(2, "Request processed")
    log_record_field(rec, "status", "200")
    log_emit(logger, rec)
    out 0
end.
```

## Boundary

| In `log` | Not in `log` |
|---|---|
| Leveled log records, formatting (text, JSON), thread-safe dispatch | Low-level OS stdout/stderr primitives → [`io`](io.md) |
| Scoped spans with elapsed duration tracking | Metrics collection and export → [`metrics`](metrics.md) |
| Custom key-value field attachment | Network log shipping / syslog forwarder → `net` |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `LOG_TRACE` | `log.levelTrace` | `const levelTrace: int = 0` | `vir/log/structured.vri` | rename |
| `LOG_DEBUG` | `log.levelDebug` | `const levelDebug: int = 1` | `vir/log/structured.vri` | rename |
| `LOG_INFO` | `log.levelInfo` | `const levelInfo: int = 2` | `vir/log/structured.vri` | rename |
| `LOG_WARN` | `log.levelWarn` | `const levelWarn: int = 3` | `vir/log/structured.vri` | rename |
| `LOG_ERROR` | `log.levelError` | `const levelError: int = 4` | `vir/log/structured.vri` | rename |
| `LOG_FATAL` | `log.levelFatal` | `const levelFatal: int = 5` | `vir/log/structured.vri` | rename |
| `FORMAT_TEXT` | `log.formatText` | `const formatText: int = 0` | `vir/log/structured.vri` | rename |
| `FORMAT_JSON` | `log.formatJson` | `const formatJson: int = 1` | `vir/log/structured.vri` | rename |
| `LogRecord` | `log.Record` | `entity Record: level: int, message: string, fields: Map, timestamp: int, spanId: int` | `vir/log/structured.vri` | rename |
| `Logger` | `log.Logger` | `entity Logger: minimumLevel: int, format: int, mutex: Mutex, startTime: int` | `vir/log/structured.vri` | keep |
| `Span` | `log.Span` | `entity Span: id: int, name: string, start: int, fields: Map, parent: int` | `vir/log/structured.vri` | keep |
| `log_record_new` | `log.record` | `log.record(level: int, message: string) -> Record` | `vir/log/structured.vri` | rename |
| `log_record_field` | `log.setField` | `log.setField(ref record: Record, key: string, value: string)` | `vir/log/structured.vri` | rename |
| `log_record_field_int` | `log.setFieldInteger` | `log.setFieldInteger(ref record: Record, key: string, value: int)` | `vir/log/structured.vri` | rename |
| `logger_new` | `log.alloc` | `log.alloc(minimumLevel: int, format: int) -> Logger` | `vir/log/structured.vri` | rename |
| `logger_text` | `log.text` | `log.text() -> Logger` | `vir/log/structured.vri` | rename |
| `logger_json` | `log.json` | `log.json() -> Logger` | `vir/log/structured.vri` | rename |
| `logger_set_level` | `log.setLevel` | `log.setLevel(ref logger: Logger, level: int)` | `vir/log/structured.vri` | rename |
| `log_format_record` | `log.formatRecord` | `log.formatRecord(ref logger: Logger, ref record: Record) -> string` | `vir/log/structured.vri` | rename |
| `log_emit` | `log.emit` | `log.emit(ref logger: Logger, ref record: Record)` | `vir/log/structured.vri` | rename |
| `log_trace` | `log.trace` | `log.trace(ref logger: Logger, message: string)` | `vir/log/structured.vri` | rename |
| `log_debug` | `log.debug` | `log.debug(ref logger: Logger, message: string)` | `vir/log/structured.vri` | rename |
| `log_info` | `log.info` | `log.info(ref logger: Logger, message: string)` | `vir/log/structured.vri` | rename |
| `log_warn` | `log.warn` | `log.warn(ref logger: Logger, message: string)` | `vir/log/structured.vri` | rename |
| `log_error` | `log.error` | `log.error(ref logger: Logger, message: string)` | `vir/log/structured.vri` | rename |
| `log_fatal` | `log.fatal` | `log.fatal(ref logger: Logger, message: string)` | `vir/log/structured.vri` | rename |
| `span_new` | `log.span` | `log.span(name: string) -> Span` | `vir/log/structured.vri` | rename |
| `span_field` | `log.setSpanField` | `log.setSpanField(ref span: Span, key: string, value: string)` | `vir/log/structured.vri` | rename |
| `span_elapsed` | `log.elapsed` | `log.elapsed(ref span: Span) -> int` | `vir/log/structured.vri` | rename |
| `span_close` | `log.closeSpan` | `log.closeSpan(ref logger: Logger, ref span: Span)` | `vir/log/structured.vri` | rename |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `log.levelTrace` | `log.levelTrace` | `const levelTrace: int = 0` | stable |
| `log.levelDebug` | `log.levelDebug` | `const levelDebug: int = 1` | stable |
| `log.levelInfo` | `log.levelInfo` | `const levelInfo: int = 2` | stable |
| `log.levelWarn` | `log.levelWarn` | `const levelWarn: int = 3` | stable |
| `log.levelError` | `log.levelError` | `const levelError: int = 4` | stable |
| `log.levelFatal` | `log.levelFatal` | `const levelFatal: int = 5` | stable |
| `log.formatText` | `log.formatText` | `const formatText: int = 0` | stable |
| `log.formatJson` | `log.formatJson` | `const formatJson: int = 1` | stable |
| `log.Record` | `log.Record` | `entity Record` | stable |
| `log.Logger` | `log.Logger` | `entity Logger` | stable |
| `log.Span` | `log.Span` | `entity Span` | stable |
| `log.record` | `log.record` | `log.record(level: int, message: string) -> Record` | stable |
| `log.setField` | `log.setField` | `log.setField(ref record: Record, key: string, value: string)` | stable |
| `log.setFieldInteger` | `log.setFieldInteger` | `log.setFieldInteger(ref record: Record, key: string, value: int)` | stable |
| `log.alloc` | `log.alloc` | `log.alloc(minimumLevel: int, format: int) -> Logger` | stable |
| `log.text` | `log.text` | `log.text() -> Logger` | stable |
| `log.json` | `log.json` | `log.json() -> Logger` | stable |
| `log.setLevel` | `log.setLevel` | `log.setLevel(ref logger: Logger, level: int)` | stable |
| `log.formatRecord` | `log.formatRecord` | `log.formatRecord(ref logger: Logger, ref record: Record) -> string` | stable |
| `log.emit` | `log.emit` | `log.emit(ref logger: Logger, ref record: Record)` | stable |
| `log.trace` | `log.trace` | `log.trace(ref logger: Logger, message: string)` | stable |
| `log.debug` | `log.debug` | `log.debug(ref logger: Logger, message: string)` | stable |
| `log.info` | `log.info` | `log.info(ref logger: Logger, message: string)` | stable |
| `log.warn` | `log.warn` | `log.warn(ref logger: Logger, message: string)` | stable |
| `log.error` | `log.error` | `log.error(ref logger: Logger, message: string)` | stable |
| `log.fatal` | `log.fatal` | `log.fatal(ref logger: Logger, message: string)` | stable |
| `log.span` | `log.span` | `log.span(name: string) -> Span` | stable |
| `log.setSpanField` | `log.setSpanField` | `log.setSpanField(ref span: Span, key: string, value: string)` | stable |
| `log.elapsed` | `log.elapsed` | `log.elapsed(ref span: Span) -> int` | stable |
| `log.closeSpan` | `log.closeSpan` | `log.closeSpan(ref logger: Logger, ref span: Span)` | stable |

---

<a id="log.levelTrace"></a>
## `log.levelTrace`

<!--
id: log.levelTrace
api: log.levelTrace
previous: LOG_TRACE
-->

```vir
const levelTrace: int = 0
```

Integer discriminator for fine-grained tracing events.

---

<a id="log.levelDebug"></a>
## `log.levelDebug`

<!--
id: log.levelDebug
api: log.levelDebug
previous: LOG_DEBUG
-->

```vir
const levelDebug: int = 1
```

Integer discriminator for debug diagnostics.

---

<a id="log.levelInfo"></a>
## `log.levelInfo`

<!--
id: log.levelInfo
api: log.levelInfo
previous: LOG_INFO
-->

```vir
const levelInfo: int = 2
```

Integer discriminator for informational system messages.

---

<a id="log.levelWarn"></a>
## `log.levelWarn`

<!--
id: log.levelWarn
api: log.levelWarn
previous: LOG_WARN
-->

```vir
const levelWarn: int = 3
```

Integer discriminator for warning conditions.

---

<a id="log.levelError"></a>
## `log.levelError`

<!--
id: log.levelError
api: log.levelError
previous: LOG_ERROR
-->

```vir
const levelError: int = 4
```

Integer discriminator for error events that did not halt the application.

---

<a id="log.levelFatal"></a>
## `log.levelFatal`

<!--
id: log.levelFatal
api: log.levelFatal
previous: LOG_FATAL
-->

```vir
const levelFatal: int = 5
```

Integer discriminator for unrecoverable fatal application crashes.

---

<a id="log.formatText"></a>
## `log.formatText`

<!--
id: log.formatText
api: log.formatText
previous: FORMAT_TEXT
-->

```vir
const formatText: int = 0
```

Format discriminator selecting human-readable text console logging.

---

<a id="log.formatJson"></a>
## `log.formatJson`

<!--
id: log.formatJson
api: log.formatJson
previous: FORMAT_JSON
-->

```vir
const formatJson: int = 1
```

Format discriminator selecting newline-delimited JSON logging.

---

<a id="log.Record"></a>
## `log.Record`

<!--
id: log.Record
api: log.Record
previous: LogRecord
-->

```vir
entity Record:
    level: int
    message: string
    fields: Map
    timestamp: int
    spanId: int
```

Structured logging event record holding timestamp, message, level, and key-value fields.

---

<a id="log.Logger"></a>
## `log.Logger`

<!--
id: log.Logger
api: log.Logger
-->

```vir
entity Logger:
    minimumLevel: int
    format: int
    mutex: Mutex
    startTime: int
```

Thread-safe logger coordinator with minimum level filter and output formatter.

---

<a id="log.Span"></a>
## `log.Span`

<!--
id: log.Span
api: log.Span
-->

```vir
entity Span:
    id: int
    name: string
    start: int
    fields: Map
    parent: int
```

Logical operation span for grouping events and recording elapsed duration.

---

<a id="log.record"></a>
## `log.record`

<!--
id: log.record
api: log.record
previous: log_record_new
-->

```vir
log.record(level: int, message: string) -> Record
```

Creates a new structured log record with current monotonic timestamp.

### Parameters

#### `level: int`

Log severity level integer.

#### `message: string`

Descriptive message string.

### Returns

Initialized `Record`.

### Errors

None.

---

<a id="log.setField"></a>
## `log.setField`

<!--
id: log.setField
api: log.setField
previous: log_record_field
-->

```vir
log.setField(ref record: Record, key: string, value: string)
```

Attaches a string key-value attribute to the log record.

### Parameters

#### `record: Record`

Target log record.

#### `key: string`

Attribute name.

#### `value: string`

Attribute value string.

### Returns

None.

### Errors

None.

---

<a id="log.setFieldInteger"></a>
## `log.setFieldInteger`

<!--
id: log.setFieldInteger
api: log.setFieldInteger
previous: log_record_field_int
-->

```vir
log.setFieldInteger(ref record: Record, key: string, value: int)
```

Attaches an integer key-value attribute to the log record.

---

<a id="log.alloc"></a>
## `log.alloc`

<!--
id: log.alloc
api: log.alloc
previous: logger_new
-->

```vir
log.alloc(minimumLevel: int, format: int) -> Logger
```

Allocates a new thread-safe logger with specified minimum level threshold and formatting mode.

---

<a id="log.text"></a>
## `log.text`

<!--
id: log.text
api: log.text
previous: logger_text
-->

```vir
log.text() -> Logger
```

Creates a standard text logger configured with `levelInfo` threshold.

---

<a id="log.json"></a>
## `log.json`

<!--
id: log.json
api: log.json
previous: logger_json
-->

```vir
log.json() -> Logger
```

Creates a JSON logger configured with `levelInfo` threshold.

---

<a id="log.setLevel"></a>
## `log.setLevel`

<!--
id: log.setLevel
api: log.setLevel
previous: logger_set_level
-->

```vir
log.setLevel(ref logger: Logger, level: int)
```

Updates the minimum logging severity threshold.

---

<a id="log.formatRecord"></a>
## `log.formatRecord`

<!--
id: log.formatRecord
api: log.formatRecord
previous: log_format_record
-->

```vir
log.formatRecord(ref logger: Logger, ref record: Record) -> string
```

Formats the given record into its serialized string representation without emitting to console.

---

<a id="log.emit"></a>
## `log.emit`

<!--
id: log.emit
api: log.emit
previous: log_emit
-->

```vir
log.emit(ref logger: Logger, ref record: Record)
```

Outputs the record to standard output if its level meets or exceeds the logger threshold, protected by mutex.

---

<a id="log.trace"></a>
## `log.trace`

<!--
id: log.trace
api: log.trace
previous: log_trace
-->

```vir
log.trace(ref logger: Logger, message: string)
```

Convenience function to log a message at `levelTrace`.

---

<a id="log.debug"></a>
## `log.debug`

<!--
id: log.debug
api: log.debug
previous: log_debug
-->

```vir
log.debug(ref logger: Logger, message: string)
```

Convenience function to log a message at `levelDebug`.

---

<a id="log.info"></a>
## `log.info`

<!--
id: log.info
api: log.info
previous: log_info
-->

```vir
log.info(ref logger: Logger, message: string)
```

Convenience function to log a message at `levelInfo`.

---

<a id="log.warn"></a>
## `log.warn`

<!--
id: log.warn
api: log.warn
previous: log_warn
-->

```vir
log.warn(ref logger: Logger, message: string)
```

Convenience function to log a message at `levelWarn`.

---

<a id="log.error"></a>
## `log.error`

<!--
id: log.error
api: log.error
previous: log_error
-->

```vir
log.error(ref logger: Logger, message: string)
```

Convenience function to log a message at `levelError`.

---

<a id="log.fatal"></a>
## `log.fatal`

<!--
id: log.fatal
api: log.fatal
previous: log_fatal
-->

```vir
log.fatal(ref logger: Logger, message: string)
```

Convenience function to log a message at `levelFatal`.

---

<a id="log.span"></a>
## `log.span`

<!--
id: log.span
api: log.span
previous: span_new
-->

```vir
log.span(name: string) -> Span
```

Starts a new timing span with the given name and records the current monotonic start time.

---

<a id="log.setSpanField"></a>
## `log.setSpanField`

<!--
id: log.setSpanField
api: log.setSpanField
previous: span_field
-->

```vir
log.setSpanField(ref span: Span, key: string, value: string)
```

Attaches an attribute to an active span.

---

<a id="log.elapsed"></a>
## `log.elapsed`

<!--
id: log.elapsed
api: log.elapsed
previous: span_elapsed
-->

```vir
log.elapsed(ref span: Span) -> int
```

Calculates the elapsed duration in seconds since span inception.

---

<a id="log.closeSpan"></a>
## `log.closeSpan`

<!--
id: log.closeSpan
api: log.closeSpan
previous: span_close
-->

```vir
log.closeSpan(ref logger: Logger, ref span: Span)
```

Concludes a span and logs a `span.close` record at `levelDebug` containing total duration.

## Notes

- Monotonic clock: timestamp and span durations use nanosecond-resolution monotonic time.
- Thread-safety: `log.emit` synchronizes console writes across concurrent threads using an internal mutex.

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_structured_log_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Structured logging tests: Leveled messages (trace..fatal), JSON format serialization, custom key-value field attachment, and span duration tracking.
- Semantic validation: `./bin/virc stdlib/vir/log/structured.vri --check --json` passes with zero diagnostics.

