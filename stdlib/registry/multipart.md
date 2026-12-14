---
module: multipart
title: Multipart
summary: Streaming multipart form-data parser, chunk-by-chunk decoding, disk spill sinks, cancellation, and cleanup.
source:
  - name: binding.multipart
    path: vir/net/multipart.vri
status: draft
---

# Multipart

The `multipart` module provides an incremental streaming MIME multipart form-data parser (RFC 7578 / RFC 2046) designed for web applications and file upload handling. It features bounded memory usage via sliding window delimiter matching, binary and NUL byte safety, configurable size and part limits, disk spill sinks for large uploads, and guaranteed cancellation cleanup.

## Boundary

- **In scope**: Incremental chunk-by-chunk streaming parsing, arbitrary delimiter and header boundary splits, exact binary payload decoding (including embedded NUL bytes), configurable limits (part count, part size, header size, total payload size), streaming disk file spill sinks, immediate cancellation and temporary file cleanup, and backward-compatible adapters for legacy whole-body callers.
- **Out of scope**: HTTP transport wire framing, TLS encryption, socket listening (see `net` and `net.http2`).

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `MultipartLimits` | `multipart.MultipartLimits` | `entity MultipartLimits` | `vir/net/multipart.vri` | keep |
| `MultipartPart` | `multipart.MultipartPart` | `entity MultipartPart` | `vir/net/multipart.vri` | keep |
| `MultipartParser` | `multipart.MultipartParser` | `entity MultipartParser` | `vir/net/multipart.vri` | keep |
| `multipartDefaultLimits` | `multipart.defaultLimits` | `multipart.defaultLimits() -> MultipartLimits` | `vir/net/multipart.vri` | keep |
| `multipartExtractBoundary` | `multipart.extractBoundary` | `multipart.extractBoundary(contentTypeHeader: string) -> string` | `vir/net/multipart.vri` | keep |
| `multipartAllocParser` | `multipart.allocParser` | `multipart.allocParser(boundary: string, ref limits: MultipartLimits, spillToDisk: bool, spillDirectory: string) -> MultipartParser` | `vir/net/multipart.vri` | keep |
| `multipartFeedChunk` | `multipart.feedChunk` | `multipart.feedChunk(ref parser: MultipartParser, chunk: ptr, chunkLen: int) -> bool` | `vir/net/multipart.vri` | keep |
| `multipartFinish` | `multipart.finish` | `multipart.finish(ref parser: MultipartParser) -> bool` | `vir/net/multipart.vri` | keep |
| `multipartCancel` | `multipart.cancel` | `multipart.cancel(ref parser: MultipartParser)` | `vir/net/multipart.vri` | keep |
| `multipartCleanup` | `multipart.cleanup` | `multipart.cleanup(ref parser: MultipartParser)` | `vir/net/multipart.vri` | keep |
| `multipartParse` | `multipart.parse` | `multipart.parse(body: ptr, bodyLen: int, boundary: string, ref limits: MultipartLimits) -> [MultipartPart]` | `vir/net/multipart.vri` | keep |
| `multipartPartCount` | `multipart.partCount` | `multipart.partCount(ref parser: MultipartParser) -> int` | `vir/net/multipart.vri` | keep |
| `multipartIsFinished` | `multipart.isFinished` | `multipart.isFinished(ref parser: MultipartParser) -> bool` | `vir/net/multipart.vri` | keep |
| `multipartIsCancelled` | `multipart.isCancelled` | `multipart.isCancelled(ref parser: MultipartParser) -> bool` | `vir/net/multipart.vri` | keep |
| `multipartHasError` | `multipart.hasError` | `multipart.hasError(ref parser: MultipartParser) -> bool` | `vir/net/multipart.vri` | keep |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `multipart.multipart-limits` | `multipart.MultipartLimits` | `entity MultipartLimits` | stable |
| `multipart.multipart-part` | `multipart.MultipartPart` | `entity MultipartPart` | stable |
| `multipart.multipart-parser` | `multipart.MultipartParser` | `entity MultipartParser` | stable |
| `multipart.default-limits` | `multipart.defaultLimits` | `multipart.defaultLimits() -> MultipartLimits` | stable |
| `multipart.extract-boundary` | `multipart.extractBoundary` | `multipart.extractBoundary(contentTypeHeader: string) -> string` | stable |
| `multipart.alloc-parser` | `multipart.allocParser` | `multipart.allocParser(boundary: string, ref limits: MultipartLimits, spillToDisk: bool, spillDirectory: string) -> MultipartParser` | stable |
| `multipart.feed-chunk` | `multipart.feedChunk` | `multipart.feedChunk(ref parser: MultipartParser, chunk: ptr, chunkLen: int) -> bool` | stable |
| `multipart.finish` | `multipart.finish` | `multipart.finish(ref parser: MultipartParser) -> bool` | stable |
| `multipart.cancel` | `multipart.cancel` | `multipart.cancel(ref parser: MultipartParser)` | stable |
| `multipart.cleanup` | `multipart.cleanup` | `multipart.cleanup(ref parser: MultipartParser)` | stable |
| `multipart.parse` | `multipart.parse` | `multipart.parse(body: ptr, bodyLen: int, boundary: string, ref limits: MultipartLimits) -> [MultipartPart]` | stable |
| `multipart.part-count` | `multipart.partCount` | `multipart.partCount(ref parser: MultipartParser) -> int` | stable |
| `multipart.is-finished` | `multipart.isFinished` | `multipart.isFinished(ref parser: MultipartParser) -> bool` | stable |
| `multipart.is-cancelled` | `multipart.isCancelled` | `multipart.isCancelled(ref parser: MultipartParser) -> bool` | stable |
| `multipart.has-error` | `multipart.hasError` | `multipart.hasError(ref parser: MultipartParser) -> bool` | stable |

---

### `multipart.MultipartLimits`

Resource budget limits governing multipart parsing.

```vir
entity MultipartLimits:
    maxParts: int
    maxPartSize: int
    maxHeaderSize: int
    maxTotalSize: int
end.
```

---

### `multipart.MultipartPart`

Parsed representation of an individual multipart body part.

```vir
entity MultipartPart:
    name: string
    filename: string
    contentType: string
    dataPtr: int
    dataLength: int
    isFile: bool
    tempFilePath: string
end.
```

---

### `multipart.MultipartParser`

Incremental streaming state machine context.

```vir
entity MultipartParser:
    boundary: string
    limits: MultipartLimits
    parts: [MultipartPart]
    state: int
    totalBytesRead: int
    currentPartBytes: int
    isCancelled: bool
    isFinished: bool
    hasError: bool
    errorCode: int
    errorMessage: string
    spillToDisk: bool
    spillDirectory: string
end.
```

---

### `multipart.defaultLimits`

Returns standard default limits (100 parts, 10MB per part, 8KB headers, 50MB total body).

```vir
func multipart.defaultLimits() -> MultipartLimits
```

---

### `multipart.extractBoundary`

Parses the boundary parameter from a `Content-Type` header string.

```vir
func multipart.extractBoundary(contentTypeHeader: string) -> string
```

---

### `multipart.allocParser`

Initializes an incremental multipart parser with sliding window delimiter buffers and optional disk spill directory.

```vir
func multipart.allocParser(boundary: string, ref limits: MultipartLimits, spillToDisk: bool, spillDirectory: string) -> MultipartParser
```

---

### `multipart.feedChunk`

Feeds an arbitrary chunk of bytes into the streaming parser. Returns `false` if a limit is exceeded or input is malformed.

```vir
func multipart.feedChunk(ref parser: MultipartParser, chunk: ptr, chunkLen: int) -> bool
```

---

### `multipart.finish`

Signals EOF and verifies that the stream ended at a valid terminal boundary.

```vir
func multipart.finish(ref parser: MultipartParser) -> bool
```

---

### `multipart.cancel`

Aborts parsing immediately and unlinks all temporary files created for this upload session.

```vir
func multipart.cancel(ref parser: MultipartParser)
```

---

### `multipart.cleanup`

Frees internal parser buffers and unlinks partial files if an error or cancellation occurred.

```vir
func multipart.cleanup(ref parser: MultipartParser)
```

---

### `multipart.parse`

Convenience helper that parses an entire body buffer in a single invocation.

```vir
func multipart.parse(body: ptr, bodyLen: int, boundary: string, ref limits: MultipartLimits) -> [MultipartPart]
```

---

### `multipart.partCount`

Returns the number of completed parts currently parsed.

```vir
func multipart.partCount(ref parser: MultipartParser) -> int
```

---

### `multipart.isFinished`

Returns `true` if the closing boundary (`--boundary--`) has been received.

```vir
func multipart.isFinished(ref parser: MultipartParser) -> bool
```

---

### `multipart.isCancelled`

Returns `true` if the upload was cancelled.

```vir
func multipart.isCancelled(ref parser: MultipartParser) -> bool
```

---

### `multipart.hasError`

Returns `true` if a parsing or budget error was encountered.

```vir
func multipart.hasError(ref parser: MultipartParser) -> bool
```
