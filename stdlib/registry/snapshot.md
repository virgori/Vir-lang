---
module: snapshot
title: Snapshot
summary: In-process test output capture, difference generation, and golden assertion management.
source:
  - name: test.snapshot
    path: vir/test/snapshot.vri
status: stable
notes: >-
  Provides snapshot comparison, line-by-line diff generation, and update-mode
  assertion management for Vir test suites.
---

# Snapshot

In-process test output capture, difference generation, and golden-file comparison store.

```vir
import Vec, vec_len from vec
import Snapshot, SnapshotStore, snapshot_store_new, snapshot_assert, snapshot_summary from test.snapshot

func main:
    var store = snapshot_store_new(false)
    # First assertion registers snapshot
    snapshot_assert(store, "render_output", "<div>Hello</div>")
    # Subsequent assertions verify exact match
    var ok = snapshot_assert(store, "render_output", "<div>Hello</div>")
    print(snapshot_summary(store))
    out 0
end.
```

## Boundary

| In `snapshot` | Not in `snapshot` |
|---|---|
| In-memory snapshot key-value store (`SnapshotStore`) | Test suite runner & lifecycle → [`test`](test.md) |
| Line-by-line diff generator (`snapshot_diff`) | Git / patch unified diff engine |
| Golden record updates (`update_mode`) | File system persistent disk storage |
| Summary aggregation (`snapshot_summary`) | CLI colored reporting formatting |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `Snapshot` | `snapshot.Snapshot` | `entity Snapshot` | `vir/test/snapshot.vri` | keep |
| `SnapshotStore` | `snapshot.Store` | `entity Store` | `vir/test/snapshot.vri` | rename |
| `snapshot_store_new` | `snapshot.alloc` | `snapshot.alloc(updateMode: bool) -> Store` | `vir/test/snapshot.vri` | rename |
| `snapshot_load` | `snapshot.load` | `snapshot.load(ref store: Store, name: string, content: string)` | `vir/test/snapshot.vri` | rename |
| `snapshot_assert` | `snapshot.assert` | `snapshot.assert(ref store: Store, name: string, actual: string) -> bool` | `vir/test/snapshot.vri` | rename |
| `snapshot_diff` | `snapshot.diff` | `snapshot.diff(expected: string, actual: string) -> string` | `vir/test/snapshot.vri` | rename |
| `snapshot_serialize` | `snapshot.serialize` | `snapshot.serialize(ref store: Store, ref names: Vec) -> string` | `vir/test/snapshot.vri` | rename |
| `snapshot_summary` | `snapshot.summary` | `snapshot.summary(ref store: Store) -> string` | `vir/test/snapshot.vri` | rename |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `snapshot.Store` | `snapshot.Store` | `entity Store` | stable |
| `snapshot.Snapshot` | `snapshot.Snapshot` | `entity Snapshot` | stable |
| `snapshot.alloc` | `snapshot.alloc` | `snapshot.alloc(updateMode: bool) -> Store` | stable |
| `snapshot.load` | `snapshot.load` | `snapshot.load(ref store: Store, name: string, content: string)` | stable |
| `snapshot.assert` | `snapshot.assert` | `snapshot.assert(ref store: Store, name: string, actual: string) -> bool` | stable |
| `snapshot.diff` | `snapshot.diff` | `snapshot.diff(expected: string, actual: string) -> string` | stable |
| `snapshot.serialize` | `snapshot.serialize` | `snapshot.serialize(ref store: Store, ref names: Vec) -> string` | stable |
| `snapshot.summary` | `snapshot.summary` | `snapshot.summary(ref store: Store) -> string` | stable |

---

<a id="snapshot.Store"></a>
## `snapshot.Store`

<!--
id: snapshot.Store
api: snapshot.Store
previous: SnapshotStore
-->

```vir
entity Store
```

In-memory collection of golden snapshots and test execution results.

---

<a id="snapshot.Snapshot"></a>
## `snapshot.Snapshot`

<!--
id: snapshot.Snapshot
api: snapshot.Snapshot
-->

```vir
entity Snapshot
```

Single named snapshot record.

---

<a id="snapshot.alloc"></a>
## `snapshot.alloc`

<!--
id: snapshot.alloc
api: snapshot.alloc
previous: snapshot_store_new
-->

```vir
snapshot.alloc(updateMode: bool) -> Store
```

Initializes an in-memory snapshot store.

### Parameters

#### `updateMode: bool`

When `true`, mismatches overwrite existing entries; when `false`, mismatches record failures.

### Returns

Initialized `Store`.

### Errors

None.

---

<a id="snapshot.load"></a>
## `snapshot.load`

<!--
id: snapshot.load
api: snapshot.load
previous: snapshot_load
-->

```vir
snapshot.load(ref store: Store, name: string, content: string)
```

Preloads an existing golden snapshot record into the store.

---

<a id="snapshot.assert"></a>
## `snapshot.assert`

<!--
id: snapshot.assert
api: snapshot.assert
previous: snapshot_assert
-->

```vir
snapshot.assert(ref store: Store, name: string, actual: string) -> bool
```

Asserts that `actual` matches the stored golden snapshot named `name`.

### Parameters

#### `store: Store`

Snapshot store.

#### `name: string`

Snapshot identifier.

#### `actual: string`

Observed test output.

### Returns

`true` if snapshot is new, matches, or was updated in `updateMode`; `false` on mismatch.

### Errors

None.

---

<a id="snapshot.diff"></a>
## `snapshot.diff`

<!--
id: snapshot.diff
api: snapshot.diff
previous: snapshot_diff
-->

```vir
snapshot.diff(expected: string, actual: string) -> string
```

Generates a line-by-line unified diff between `expected` and `actual` text.

---

<a id="snapshot.serialize"></a>
## `snapshot.serialize`

<!--
id: snapshot.serialize
api: snapshot.serialize
previous: snapshot_serialize
-->

```vir
snapshot.serialize(ref store: Store, ref names: Vec) -> string
```

Serializes store records into canonical delimiter-bounded snapshot text.

---

<a id="snapshot.summary"></a>
## `snapshot.summary`

<!--
id: snapshot.summary
api: snapshot.summary
previous: snapshot_summary
-->

```vir
snapshot.summary(ref store: Store) -> string
```

Formats an aggregate execution summary reporting pass, new, updated, and failed counts.

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_snapshot_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Independent tests: Mismatch reporting, failure accounting, and update-mode golden file registration.
- Semantic validation: `./bin/virc stdlib/vir/test/snapshot.vri --check --json` passes with zero diagnostics.

