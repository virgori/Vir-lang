---
module: lru
title: LRU Cache
summary: Fixed-capacity Least Recently Used (LRU) cache container with O(1) key lookups, updates, and recency-based eviction.
source:
  - name: collections.lru
    path: vir/collections/lru.vri
status: draft
notes: >-
  Provides a generic fixed-capacity Least Recently Used (LRU) associative cache.
  Keys and values are stored with constant-time lookup and doubly-linked node recency updates.
  The current implementation is available through collections.lru (LruCache, lru_new, etc.)
  while canonical receiver-style methods remain in proposed/draft status.
---

# LRU Cache

The `collections.lru` module provides a fixed-capacity Least Recently Used (LRU) cache data structure.
When the cache reaches maximum capacity, adding a new key automatically evicts the least recently accessed item.

```vir
import LruCache, lru_new, lru_put, lru_get, lru_len from collections.lru
import Option, is_some, unwrap_or from option

func main:
    var cache = lru_new(2)
    lru_put(cache, "a", 100)
    lru_put(cache, "b", 200)

    # Access "a", making "b" the least recently used
    let val_a = lru_get(cache, "a")

    # Insert "c", evicting "b"
    lru_put(cache, "c", 300)

    out 0
end.
```

## Boundary

| In `lru` | Not in `lru` |
|---|---|
| In-memory fixed-capacity LRU key-value cache | Multi-threaded concurrent cache locks → `sync` |
| Fast hash-indexed doubly-linked list ordering | Expiring TTL / time-based cache eviction → `cache.ttl` |
| O(1) recency updating on get and put | Disk-persisted storage / serialization → `db` |
| Inspection operations (len, cap, peek, peek_lru) | Arbitrary unbounded hash map → [`map`](map.md) |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `LruCache` | `lru.Cache` | `entity Cache of (K, V)` | `vir/collections/lru.vri` | rename |
| `lru_new` | `lru.alloc` | `lru.alloc of (K, V)(capacity: int) -> Cache of (K, V)` | `vir/collections/lru.vri` | rename |
| `lru_get` | `lru.get` | `lru.get of (K, V)(ref cache: Cache of (K, V), key: K) -> Option of (V)` | `vir/collections/lru.vri` | rename |
| `lru_put` | `lru.put` | `lru.put of (K, V)(ref cache: Cache of (K, V), key: K, value: V)` | `vir/collections/lru.vri` | rename |
| `lru_remove` | `lru.remove` | `lru.remove of (K, V)(ref cache: Cache of (K, V), key: K) -> Option of (V)` | `vir/collections/lru.vri` | rename |
| `lru_contains` | `lru.contains` | `lru.contains of (K, V)(ref cache: Cache of (K, V), key: K) -> bool` | `vir/collections/lru.vri` | rename |
| `lru_len` | `lru.length` | `lru.length of (K, V)(ref cache: Cache of (K, V)) -> int` | `vir/collections/lru.vri` | rename |
| `lru_capacity` | `lru.capacity` | `lru.capacity of (K, V)(ref cache: Cache of (K, V)) -> int` | `vir/collections/lru.vri` | rename |
| `lru_is_empty` | `lru.isEmpty` | `lru.isEmpty of (K, V)(ref cache: Cache of (K, V)) -> bool` | `vir/collections/lru.vri` | rename |
| `lru_clear` | `lru.clear` | `lru.clear of (K, V)(ref cache: Cache of (K, V))` | `vir/collections/lru.vri` | rename |
| `lru_peek` | `lru.peek` | `lru.peek of (K, V)(ref cache: Cache of (K, V), key: K) -> Option of (V)` | `vir/collections/lru.vri` | rename |
| `lru_peek_lru` | `lru.peekLru` | `lru.peekLru of (K, V)(ref cache: Cache of (K, V)) -> Option of (K)` | `vir/collections/lru.vri` | rename |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `lru.Cache` | `lru.Cache` | `entity Cache of (K, V)` | draft |
| `lru.alloc` | `lru.alloc` | `lru.alloc of (K, V)(capacity: int) -> Cache of (K, V)` | draft |
| `lru.get` | `lru.get` | `lru.get of (K, V)(ref cache: Cache of (K, V), key: K) -> Option of (V)` | draft |
| `lru.put` | `lru.put` | `lru.put of (K, V)(ref cache: Cache of (K, V), key: K, value: V)` | draft |
| `lru.remove` | `lru.remove` | `lru.remove of (K, V)(ref cache: Cache of (K, V), key: K) -> Option of (V)` | draft |
| `lru.contains` | `lru.contains` | `lru.contains of (K, V)(ref cache: Cache of (K, V), key: K) -> bool` | draft |
| `lru.length` | `lru.length` | `lru.length of (K, V)(ref cache: Cache of (K, V)) -> int` | draft |
| `lru.capacity` | `lru.capacity` | `lru.capacity of (K, V)(ref cache: Cache of (K, V)) -> int` | draft |
| `lru.isEmpty` | `lru.isEmpty` | `lru.isEmpty of (K, V)(ref cache: Cache of (K, V)) -> bool` | draft |
| `lru.clear` | `lru.clear` | `lru.clear of (K, V)(ref cache: Cache of (K, V))` | draft |
| `lru.peek` | `lru.peek` | `lru.peek of (K, V)(ref cache: Cache of (K, V), key: K) -> Option of (V)` | draft |
| `lru.peekLru` | `lru.peekLru` | `lru.peekLru of (K, V)(ref cache: Cache of (K, V)) -> Option of (K)` | draft |

---

<a id="lru.Cache"></a>
## `lru.Cache`

<!--
id: lru.Cache
api: lru.Cache
previous: LruCache
-->

```vir
entity Cache of (K, V)
```

Generic container storing key-value pairs with recency tracking and maximum capacity constraint.

---

<a id="lru.alloc"></a>
## `lru.alloc`

<!--
id: lru.alloc
api: lru.alloc
previous: lru_new
-->

```vir
lru.alloc of (K, V)(capacity: int) -> Cache of (K, V)
```

Allocates and initializes a new empty `Cache` with specified non-negative integer capacity.

### Parameters

#### `capacity: int`

Maximum number of entries before eviction occurs. Must be non-negative.

### Returns

`Cache of (K, V)` initialized with zero entries.

### Errors

None.

### Example

```vir
var cache = lru.alloc of (string, int)(128)
```

---

<a id="lru.get"></a>
## `lru.get`

<!--
id: lru.get
api: lru.get
previous: lru_get
-->

```vir
lru.get of (K, V)(ref cache: Cache of (K, V), key: K) -> Option of (V)
```

Retrieves value associated with key. If present, marks key as most recently used (MRU) and returns `Option.Some(value)`. Otherwise returns `Option.None`.

### Parameters

#### `cache: Cache of (K, V)`

Target LRU cache.

#### `key: K`

Lookup key.

### Returns

`Option of (V)` containing value if found, or `Option.None`.

### Errors

None.

---

<a id="lru.put"></a>
## `lru.put`

<!--
id: lru.put
api: lru.put
previous: lru_put
-->

```vir
lru.put of (K, V)(ref cache: Cache of (K, V), key: K, value: V)
```

Inserts or updates key-value pair. If key exists, updates its value and moves it to MRU position. If key is new and cache is at full capacity, evicts the least recently used (LRU) entry before inserting.

---

<a id="lru.remove"></a>
## `lru.remove`

<!--
id: lru.remove
api: lru.remove
previous: lru_remove
-->

```vir
lru.remove of (K, V)(ref cache: Cache of (K, V), key: K) -> Option of (V)
```

Removes key from cache and returns previous value wrapped in `Option.Some(value)`, or `Option.None` if key was absent.

---

<a id="lru.contains"></a>
## `lru.contains`

<!--
id: lru.contains
api: lru.contains
previous: lru_contains
-->

```vir
lru.contains of (K, V)(ref cache: Cache of (K, V), key: K) -> bool
```

Returns `true` if key exists in cache without modifying its recency order.

---

<a id="lru.length"></a>
## `lru.length`

<!--
id: lru.length
api: lru.length
previous: lru_len
-->

```vir
lru.length of (K, V)(ref cache: Cache of (K, V)) -> int
```

Returns current number of stored key-value pairs.

---

<a id="lru.capacity"></a>
## `lru.capacity`

<!--
id: lru.capacity
api: lru.capacity
previous: lru_capacity
-->

```vir
lru.capacity of (K, V)(ref cache: Cache of (K, V)) -> int
```

Returns maximum allocated entry capacity.

---

<a id="lru.isEmpty"></a>
## `lru.isEmpty`

<!--
id: lru.isEmpty
api: lru.isEmpty
previous: lru_is_empty
-->

```vir
lru.isEmpty of (K, V)(ref cache: Cache of (K, V)) -> bool
```

Returns `true` if cache currently stores zero entries.

---

<a id="lru.clear"></a>
## `lru.clear`

<!--
id: lru.clear
api: lru.clear
previous: lru_clear
-->

```vir
lru.clear of (K, V)(ref cache: Cache of (K, V))
```

Evicts all entries and resets cache size to zero without changing capacity.

---

<a id="lru.peek"></a>
## `lru.peek`

<!--
id: lru.peek
api: lru.peek
previous: lru_peek
-->

```vir
lru.peek of (K, V)(ref cache: Cache of (K, V), key: K) -> Option of (V)
```

Inspects value for given key without altering its position in the LRU eviction queue.

---

<a id="lru.peekLru"></a>
## `lru.peekLru`

<!--
id: lru.peekLru
api: lru.peekLru
previous: lru_peek_lru
-->

```vir
lru.peekLru of (K, V)(ref cache: Cache of (K, V)) -> Option of (K)
```

Returns the key currently positioned at the tail of the eviction queue (the candidate for next eviction) wrapped in `Option of (K)`.

## Notes

- Eviction order is strictly maintained: MRU at head, LRU at tail.
- Memory safe: keys and values adhere to Vir borrow checker rules and do not invalidate external references.

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_lru_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Cache lifecycle tests: Lookups, overwrites, capacity eviction ordering, and node unlinking.
- Semantic validation: `./bin/virc stdlib/vir/collections/lru.vri --check --json` passes with zero diagnostics.

