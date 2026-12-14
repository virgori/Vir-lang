---
module: sort
title: Sort
summary: Generic comparison sorting, adaptive stable TimSort, integer/float distribution sorting, selection, top-k, and binary search over typed vectors.
source:
  - name: sort
    path: vir/sort/sort.vri
status: stable
notes: >-
  Canonical camelCase/PascalCase public API conforming to VIR-SPC-0020 and
  STLB-PLN-0057. All legacy snake_case and UPPER_SNAKE_CASE exports were
  removed in favor of canonical names without compatibility aliases.
---

# Sort

Generic sorting, selection, partial ordering, and binary search algorithms for typed vectors (`Vec of (T)`), together with specialized distribution sorts for `Vec of (int)` and `Vec of (float)`.

```vir
import Option, unwrap_or from option
import Vec, vec_alloc, vec_push, vec_free, vec_get from collections.vec
import SortAlgorithm, SortOrder, sort, sortWith, timSort, binarySearch from sort

func compareInt(a: int, b: int) -> int:
    if a < b do out -1 end
    if a > b do out 1 end
    out 0
end.

func main:
    var values = vec_alloc of (int)(4)
    vec_push of (int)(values, 30)
    vec_push of (int)(values, 10)
    vec_push of (int)(values, 20)
    sort of (int)(values, compareInt)
    let index: int = unwrap_or(binarySearch of (int)(values, 20, compareInt), -1)
    print(index)
    vec_free of (int)(values)
    out 0
end.
```

## Boundary

| In `sort` | Not in `sort` |
|---|---|
| Generic comparison sorts (`Introsort`, `Quicksort`, `Heapsort`, `Insertion`, `Merge`, `TimSort`) | Vector container allocation and resizing → [`vec`](vec.md) (`collections.vec`) |
| Key-extraction sorting (`sortByKey`, `sortedByKey`) and copy/subrange helpers | Unicode / locale-aware string collation → `str.collation` (`vir/str/collation.vri`) |
| Distribution sorting for `int` (`radixSort`, `countingSort`, `bucketSort`) and finite `float` (`bucketSortFloat`) | Standalone heap / priority-queue data structure (not yet shipped as a separate stdlib module; heap helpers in `sort` are private) |
| Selection, partial ordering, top-k (`nthElement`, `partialSort`, `topKSmallest`, `topKLargest`) and binary search bounds | SIMD/GPU, parallel, distributed, or external-memory sorting (out of baseline scope) |

## Migration map

Breaking change notice (`STLB-ISS-0067` / `STLB-PLN-0057`): legacy `snake_case` function names and the `UPPER_SNAKE_CASE` constant were removed from `vir/sort/sort.vri` without compatibility aliases to satisfy `VIR-SPC-0020`. Callers must migrate directly to the canonical camelCase names below.

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `sort` | `sort.sort` | `sort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)` | `vir/sort/sort.vri` | keep |
| `is_sorted` | `sort.isSorted` | `isSorted of (T)(ref values: Vec of (T), compare: func(T, T) -> int) -> bool` | `vir/sort/sort.vri` | rename |
| `binary_search` | `sort.binarySearch` | `binarySearch of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> Option of (int)` | `vir/sort/sort.vri` | rename |
| `bisect_left` | `sort.bisectLeft` | `bisectLeft of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> int` | `vir/sort/sort.vri` | rename |
| `bisect_right` | `sort.bisectRight` | `bisectRight of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> int` | `vir/sort/sort.vri` | rename |
| `stable_sort` | `sort.stableSort` | `stableSort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)` | `vir/sort/sort.vri` | rename |
| `INSERTION_THRESHOLD` | `sort.insertionThreshold` | `const insertionThreshold: int = 16` | `vir/sort/sort.vri` | rename |
| — | `sort.SortAlgorithm` | `enum SortAlgorithm` | `vir/sort/sort.vri` | keep |
| — | `sort.SortOrder` | `enum SortOrder` | `vir/sort/sort.vri` | keep |
| — | `sort.SortStatus` | `enum SortStatus` | `vir/sort/sort.vri` | keep |
| — | `sort.EqualRange` | `entity EqualRange { start: int, stop: int }` | `vir/sort/sort.vri` | keep |
| — | `sort.sortWith` | `sortWith of (T)(ref values: Vec of (T), compare: func(T, T) -> int, algorithm: SortAlgorithm)` | `vir/sort/sort.vri` | keep |
| — | `sort.sortOrder` | `sortOrder of (T)(ref values: Vec of (T), compare: func(T, T) -> int, order: SortOrder)` | `vir/sort/sort.vri` | keep |
| — | `sort.timSort` | `timSort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)` | `vir/sort/sort.vri` | keep |
| — | `sort.mergeSort` | `mergeSort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)` | `vir/sort/sort.vri` | keep |
| — | `sort.sortRange` | `sortRange of (T)(ref values: Vec of (T), start: int, stop: int, compare: func(T, T) -> int, algorithm: SortAlgorithm) -> SortStatus` | `vir/sort/sort.vri` | keep |
| — | `sort.sorted` | `sorted of (T)(ref values: Vec of (T), compare: func(T, T) -> int) -> Vec of (T)` | `vir/sort/sort.vri` | keep |
| — | `sort.sortedStable` | `sortedStable of (T)(ref values: Vec of (T), compare: func(T, T) -> int) -> Vec of (T)` | `vir/sort/sort.vri` | keep |
| — | `sort.sortedOrder` | `sortedOrder of (T)(ref values: Vec of (T), compare: func(T, T) -> int, order: SortOrder) -> Vec of (T)` | `vir/sort/sort.vri` | keep |
| — | `sort.sortByKey` | `sortByKey of (T)(ref values: Vec of (T), keySelector: func(T) -> int, order: SortOrder)` | `vir/sort/sort.vri` | keep |
| — | `sort.sortedByKey` | `sortedByKey of (T)(ref values: Vec of (T), keySelector: func(T) -> int, order: SortOrder) -> Vec of (T)` | `vir/sort/sort.vri` | keep |
| — | `sort.radixSort` | `radixSort(ref values: Vec of (int), order: SortOrder) -> SortStatus` | `vir/sort/sort.vri` | keep |
| — | `sort.countingSort` | `countingSort(ref values: Vec of (int), maxSpan: int, order: SortOrder) -> SortStatus` | `vir/sort/sort.vri` | keep |
| — | `sort.bucketSort` | `bucketSort(ref values: Vec of (int), bucketCount: int, order: SortOrder) -> SortStatus` | `vir/sort/sort.vri` | keep |
| — | `sort.bucketSortFloat` | `bucketSortFloat(ref values: Vec of (float), bucketCount: int, order: SortOrder) -> SortStatus` | `vir/sort/sort.vri` | keep |
| — | `sort.partialSort` | `partialSort of (T)(ref values: Vec of (T), count: int, compare: func(T, T) -> int) -> SortStatus` | `vir/sort/sort.vri` | keep |
| — | `sort.nthElement` | `nthElement of (T)(ref values: Vec of (T), index: int, compare: func(T, T) -> int) -> SortStatus` | `vir/sort/sort.vri` | keep |
| — | `sort.topKSmallest` | `topKSmallest of (T)(ref values: Vec of (T), count: int, compare: func(T, T) -> int) -> Vec of (T)` | `vir/sort/sort.vri` | keep |
| — | `sort.topKLargest` | `topKLargest of (T)(ref values: Vec of (T), count: int, compare: func(T, T) -> int) -> Vec of (T)` | `vir/sort/sort.vri` | keep |
| — | `sort.isSortedOrder` | `isSortedOrder of (T)(ref values: Vec of (T), compare: func(T, T) -> int, order: SortOrder) -> bool` | `vir/sort/sort.vri` | keep |
| — | `sort.equalRange` | `equalRange of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> EqualRange` | `vir/sort/sort.vri` | keep |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `sort.insertionThreshold` | `sort.insertionThreshold` | `const insertionThreshold: int = 16` | stable |
| `sort.SortAlgorithm` | `sort.SortAlgorithm` | `enum SortAlgorithm { Introsort, Quicksort, Heapsort, Insertion, Merge, TimSort }` | stable |
| `sort.SortOrder` | `sort.SortOrder` | `enum SortOrder { Ascending, Descending }` | stable |
| `sort.SortStatus` | `sort.SortStatus` | `enum SortStatus { Ok, InvalidRange, OutOfBounds, RangeTooWide, InvalidBucketCount, AllocationFailed, InvalidInput }` | stable |
| `sort.EqualRange` | `sort.EqualRange` | `entity EqualRange { start: int, stop: int }` | stable |
| `sort.sort` | `sort.sort` | `sort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)` | stable |
| `sort.sortWith` | `sort.sortWith` | `sortWith of (T)(ref values: Vec of (T), compare: func(T, T) -> int, algorithm: SortAlgorithm)` | stable |
| `sort.sortOrder` | `sort.sortOrder` | `sortOrder of (T)(ref values: Vec of (T), compare: func(T, T) -> int, order: SortOrder)` | stable |
| `sort.stableSort` | `sort.stableSort` | `stableSort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)` | stable |
| `sort.timSort` | `sort.timSort` | `timSort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)` | stable |
| `sort.mergeSort` | `sort.mergeSort` | `mergeSort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)` | stable |
| `sort.sortRange` | `sort.sortRange` | `sortRange of (T)(ref values: Vec of (T), start: int, stop: int, compare: func(T, T) -> int, algorithm: SortAlgorithm) -> SortStatus` | stable |
| `sort.sorted` | `sort.sorted` | `sorted of (T)(ref values: Vec of (T), compare: func(T, T) -> int) -> Vec of (T)` | stable |
| `sort.sortedStable` | `sort.sortedStable` | `sortedStable of (T)(ref values: Vec of (T), compare: func(T, T) -> int) -> Vec of (T)` | stable |
| `sort.sortedOrder` | `sort.sortedOrder` | `sortedOrder of (T)(ref values: Vec of (T), compare: func(T, T) -> int, order: SortOrder) -> Vec of (T)` | stable |
| `sort.sortByKey` | `sort.sortByKey` | `sortByKey of (T)(ref values: Vec of (T), keySelector: func(T) -> int, order: SortOrder)` | stable |
| `sort.sortedByKey` | `sort.sortedByKey` | `sortedByKey of (T)(ref values: Vec of (T), keySelector: func(T) -> int, order: SortOrder) -> Vec of (T)` | stable |
| `sort.radixSort` | `sort.radixSort` | `radixSort(ref values: Vec of (int), order: SortOrder) -> SortStatus` | stable |
| `sort.countingSort` | `sort.countingSort` | `countingSort(ref values: Vec of (int), maxSpan: int, order: SortOrder) -> SortStatus` | stable |
| `sort.bucketSort` | `sort.bucketSort` | `bucketSort(ref values: Vec of (int), bucketCount: int, order: SortOrder) -> SortStatus` | stable |
| `sort.bucketSortFloat` | `sort.bucketSortFloat` | `bucketSortFloat(ref values: Vec of (float), bucketCount: int, order: SortOrder) -> SortStatus` | stable |
| `sort.partialSort` | `sort.partialSort` | `partialSort of (T)(ref values: Vec of (T), count: int, compare: func(T, T) -> int) -> SortStatus` | stable |
| `sort.nthElement` | `sort.nthElement` | `nthElement of (T)(ref values: Vec of (T), index: int, compare: func(T, T) -> int) -> SortStatus` | stable |
| `sort.topKSmallest` | `sort.topKSmallest` | `topKSmallest of (T)(ref values: Vec of (T), count: int, compare: func(T, T) -> int) -> Vec of (T)` | stable |
| `sort.topKLargest` | `sort.topKLargest` | `topKLargest of (T)(ref values: Vec of (T), count: int, compare: func(T, T) -> int) -> Vec of (T)` | stable |
| `sort.isSorted` | `sort.isSorted` | `isSorted of (T)(ref values: Vec of (T), compare: func(T, T) -> int) -> bool` | stable |
| `sort.isSortedOrder` | `sort.isSortedOrder` | `isSortedOrder of (T)(ref values: Vec of (T), compare: func(T, T) -> int, order: SortOrder) -> bool` | stable |
| `sort.binarySearch` | `sort.binarySearch` | `binarySearch of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> Option of (int)` | stable |
| `sort.bisectLeft` | `sort.bisectLeft` | `bisectLeft of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> int` | stable |
| `sort.bisectRight` | `sort.bisectRight` | `bisectRight of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> int` | stable |
| `sort.equalRange` | `sort.equalRange` | `equalRange of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> EqualRange` | stable |

---

<a id="sort.insertionThreshold"></a>
## `sort.insertionThreshold`

<!--
id: sort.insertionThreshold
api: sort.insertionThreshold
previous: INSERTION_THRESHOLD
-->

```vir
const insertionThreshold: int = 16
```

Subrange size threshold (`16` elements) below which Introsort, Quicksort, Merge sort, Introselect (`nthElement`), and key-index merge sort switch directly to insertion sort.

### Parameters

None.

### Returns

`int` — constant cutoff equal to `16`.

### Errors

None.

### Example

```vir
import insertionThreshold from sort
let cutoff = insertionThreshold
```

---

<a id="sort.SortAlgorithm"></a>
## `sort.SortAlgorithm`

<!--
id: sort.SortAlgorithm
api: sort.SortAlgorithm
-->

```vir
enum SortAlgorithm:
    Introsort = 0
    Quicksort = 1
    Heapsort = 2
    Insertion = 3
    Merge = 4
    TimSort = 5
end.
```

Selects the comparison sorting strategy executed by `sortWith` and `sortRange`.

### Parameters

None.

### Returns

Enum discriminant (`Introsort`, `Quicksort`, `Heapsort`, `Insertion`, `Merge`, or `TimSort`).

### Errors

None.

### Example

```vir
import SortAlgorithm, sortWith from sort
sortWith of (int)(values, compareInt, SortAlgorithm.Heapsort)
```

---

<a id="sort.SortOrder"></a>
## `sort.SortOrder`

<!--
id: sort.SortOrder
api: sort.SortOrder
-->

```vir
enum SortOrder:
    Ascending = 0
    Descending = 1
end.
```

Selects ascending (`a <= b`) or descending (`a >= b`) output order for ordered comparison, key-extraction, and distribution sorts.

### Parameters

None.

### Returns

Enum discriminant (`Ascending` or `Descending`).

### Errors

None.

### Example

```vir
import SortOrder, sortOrder from sort
sortOrder of (int)(values, compareInt, SortOrder.Descending)
```

---

<a id="sort.SortStatus"></a>
## `sort.SortStatus`

<!--
id: sort.SortStatus
api: sort.SortStatus
-->

```vir
enum SortStatus:
    Ok = 0
    InvalidRange = 1
    OutOfBounds = 2
    RangeTooWide = 3
    InvalidBucketCount = 4
    AllocationFailed = 5
    InvalidInput = 6
end.
```

Explicit status code returned by fallible sorting and selection entry points. On any non-`Ok` status, the input vector is left unmutated.

### Parameters

None.

### Returns

Status discriminant indicating success (`Ok`) or the exact contract violation.

### Errors

None.

### Example

```vir
import SortAlgorithm, SortStatus, sortRange from sort
let status = sortRange of (int)(values, 0, 5, compareInt, SortAlgorithm.TimSort)
if status != SortStatus.Ok do print("invalid range") end
```

---

<a id="sort.EqualRange"></a>
## `sort.EqualRange`

<!--
id: sort.EqualRange
api: sort.EqualRange
-->

```vir
entity EqualRange:
    start: int
    stop: int
end.
```

Half-open 0-based index range `[start, stop)` returned by `equalRange`. Every element at index `i` with `start <= i < stop` compares equal to `target`. When `target` is absent, `start == stop` equals the canonical insertion point.

### Parameters

None.

### Returns

Entity value holding 0-based `start` (inclusive) and `stop` (exclusive) bounds.

### Errors

None.

### Example

```vir
import EqualRange, equalRange from sort
let bounds = equalRange of (int)(values, 20, compareInt)
let occurrences = bounds.stop - bounds.start
```

---

<a id="sort.sort"></a>
## `sort.sort`

<!--
id: sort.sort
api: sort.sort
-->

```vir
func sort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)
```

Sorts `values` in-place in ascending order using Introsort: median-of-three Hoare Quicksort with recursion depth budget `2 * floor(log2(n))`, deterministic Heapsort fallback when the budget reaches zero, and insertion sort for subranges smaller than `insertionThreshold` (`16`). Not stable.

### Parameters

#### `values: Vec of (T)`
Mutable vector reference sorted in-place across `[0, vec_len(values))`. Empty and single-element vectors return immediately without calling `compare`.

#### `compare: func(T, T) -> int`
Strict weak ordering comparator returning negative when `a < b`, `0` when `a == b`, and positive when `a > b`.

### Returns

Void (`values` is mutated in-place).

### Errors

None.

### Example

```vir
import sort from sort
sort of (int)(values, compareInt)
```

---

<a id="sort.sortWith"></a>
## `sort.sortWith`

<!--
id: sort.sortWith
api: sort.sortWith
-->

```vir
func sortWith of (T)(ref values: Vec of (T), compare: func(T, T) -> int, algorithm: SortAlgorithm)
```

Sorts `values` in-place in ascending order using the explicitly chosen comparison algorithm (`Introsort`, `Quicksort`, `Heapsort`, `Insertion`, `Merge`, or `TimSort`).

### Parameters

#### `values: Vec of (T)`
Mutable vector reference sorted in-place. Empty and 1-element vectors are no-ops.

#### `compare: func(T, T) -> int`
Comparator defining total order (`< 0`, `0`, `> 0`).

#### `algorithm: SortAlgorithm`
Explicit sorting strategy to execute.

### Returns

Void (`values` is mutated in-place).

### Errors

None.

### Example

```vir
import SortAlgorithm, sortWith from sort
sortWith of (int)(values, compareInt, SortAlgorithm.Quicksort)
```

---

<a id="sort.sortOrder"></a>
## `sort.sortOrder`

<!--
id: sort.sortOrder
api: sort.sortOrder
-->

```vir
func sortOrder of (T)(ref values: Vec of (T), compare: func(T, T) -> int, order: SortOrder)
```

Sorts `values` in-place with Introsort in either ascending or descending direction.

### Parameters

#### `values: Vec of (T)`
Mutable vector reference sorted in-place.

#### `compare: func(T, T) -> int`
Ascending comparator; automatically negated when `order == SortOrder.Descending`.

#### `order: SortOrder`
Target sort direction (`Ascending` or `Descending`).

### Returns

Void (`values` is mutated in-place).

### Errors

None.

### Example

```vir
import SortOrder, sortOrder from sort
sortOrder of (int)(values, compareInt, SortOrder.Descending)
```

---

<a id="sort.stableSort"></a>
## `sort.stableSort`

<!--
id: sort.stableSort
api: sort.stableSort
previous: stable_sort
-->

```vir
func stableSort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)
```

Canonical default stable in-place sort, delegating directly to adaptive TimSort. Elements comparing equal (`compare(a, b) == 0`) strictly preserve their original relative order.

### Parameters

#### `values: Vec of (T)`
Mutable vector reference sorted stably in-place.

#### `compare: func(T, T) -> int`
Comparator defining key ordering.

### Returns

Void (`values` is mutated in-place).

### Errors

None.

### Example

```vir
import stableSort from sort
stableSort of (KeyedItem)(items, compareKeyed)
```

---

<a id="sort.timSort"></a>
## `sort.timSort`

<!--
id: sort.timSort
api: sort.timSort
-->

```vir
func timSort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)
```

Adaptive stable TimSort over `values`. Discovers natural weakly-ascending and strictly-descending runs (reversing strictly descending runs in-place so equal keys are never swapped), extends short runs up to `minRun` (`32..64`) with stable upper-bound binary insertion sort, enforces TimSort's 4-run stack invariants, and merges runs by copying only the shorter adjacent run into a temporary buffer.

### Parameters

#### `values: Vec of (T)`
Mutable vector reference sorted stably in-place.

#### `compare: func(T, T) -> int`
Comparator defining key ordering.

### Returns

Void (`values` is mutated in-place).

### Errors

None.

### Example

```vir
import timSort from sort
timSort of (int)(values, compareInt)
```

---

<a id="sort.mergeSort"></a>
## `sort.mergeSort`

<!--
id: sort.mergeSort
api: sort.mergeSort
-->

```vir
func mergeSort of (T)(ref values: Vec of (T), compare: func(T, T) -> int)
```

Stable top-down recursive merge sort with insertion cutoff (`<= insertionThreshold`) and boundary-order fast-path skip when `values[mid - 1] <= values[mid]`. Preserves equal-key relative order by taking the left element whenever `compare(left, right) <= 0`.

### Parameters

#### `values: Vec of (T)`
Mutable vector reference sorted stably in-place.

#### `compare: func(T, T) -> int`
Comparator defining key ordering.

### Returns

Void (`values` is mutated in-place).

### Errors

None.

### Example

```vir
import mergeSort from sort
mergeSort of (KeyedItem)(items, compareKeyed)
```

---

<a id="sort.sortRange"></a>
## `sort.sortRange`

<!--
id: sort.sortRange
api: sort.sortRange
-->

```vir
func sortRange of (T)(ref values: Vec of (T), start: int, stop: int, compare: func(T, T) -> int, algorithm: SortAlgorithm) -> SortStatus
```

Sorts only the half-open 0-based slice `[start, stop)` of `values` using `algorithm`. Elements at indices `< start` and `>= stop` are never read or mutated. An empty slice (`start == stop`) succeeds as a no-op.

### Parameters

#### `values: Vec of (T)`
Mutable vector reference containing the target slice.

#### `start: int`
Inclusive 0-based start index; must satisfy `0 <= start <= stop`.

#### `stop: int`
Exclusive 0-based stop index; must satisfy `start <= stop <= vec_len(values)`.

#### `compare: func(T, T) -> int`
Comparator defining element ordering.

#### `algorithm: SortAlgorithm`
Comparison sorting strategy to apply within `[start, stop)`.

### Returns

`SortStatus.Ok` on success, or `SortStatus.InvalidRange` if `start < 0`, `stop < start`, or `stop > vec_len(values)`.

### Errors

Returns `SortStatus.InvalidRange` without modifying `values` when bounds violate `0 <= start <= stop <= vec_len(values)`.

### Example

```vir
import SortAlgorithm, SortStatus, sortRange from sort
let status = sortRange of (int)(values, 10, 50, compareInt, SortAlgorithm.TimSort)
```

---

<a id="sort.sorted"></a>
## `sort.sorted`

<!--
id: sort.sorted
api: sort.sorted
-->

```vir
func sorted of (T)(ref values: Vec of (T), compare: func(T, T) -> int) -> Vec of (T)
```

Returns a newly allocated sorted copy of `values` using Introsort, leaving `values` completely unmodified. The caller owns the returned vector and frees it via `vec_free`.

### Parameters

#### `values: Vec of (T)`
Input vector reference (read-only; never mutated).

#### `compare: func(T, T) -> int`
Comparator defining ascending order.

### Returns

`Vec of (T)` — newly allocated vector sorted in ascending order.

### Errors

None.

### Example

```vir
import sorted from sort
var copy = sorted of (int)(values, compareInt)
vec_free of (int)(copy)
```

---

<a id="sort.sortedStable"></a>
## `sort.sortedStable`

<!--
id: sort.sortedStable
api: sort.sortedStable
-->

```vir
func sortedStable of (T)(ref values: Vec of (T), compare: func(T, T) -> int) -> Vec of (T)
```

Returns a newly allocated stably sorted copy of `values` using `stableSort` (TimSort), leaving `values` unmodified. The caller owns the returned vector and frees it via `vec_free`.

### Parameters

#### `values: Vec of (T)`
Input vector reference (read-only; never mutated).

#### `compare: func(T, T) -> int`
Comparator defining ascending order.

### Returns

`Vec of (T)` — newly allocated stably sorted vector.

### Errors

None.

### Example

```vir
import sortedStable from sort
var copy = sortedStable of (KeyedItem)(items, compareKeyed)
vec_free of (KeyedItem)(copy)
```

---

<a id="sort.sortedOrder"></a>
## `sort.sortedOrder`

<!--
id: sort.sortedOrder
api: sort.sortedOrder
-->

```vir
func sortedOrder of (T)(ref values: Vec of (T), compare: func(T, T) -> int, order: SortOrder) -> Vec of (T)
```

Returns a newly allocated copy of `values` sorted in the requested direction (`Ascending` or `Descending`), leaving `values` unmodified. The caller owns the returned vector and frees it via `vec_free`.

### Parameters

#### `values: Vec of (T)`
Input vector reference (read-only; never mutated).

#### `compare: func(T, T) -> int`
Ascending comparator.

#### `order: SortOrder`
Target sort direction.

### Returns

`Vec of (T)` — newly allocated sorted copy.

### Errors

None.

### Example

```vir
import SortOrder, sortedOrder from sort
var copy = sortedOrder of (int)(values, compareInt, SortOrder.Descending)
vec_free of (int)(copy)
```

---

<a id="sort.sortByKey"></a>
## `sort.sortByKey`

<!--
id: sort.sortByKey
api: sort.sortByKey
-->

```vir
func sortByKey of (T)(ref values: Vec of (T), keySelector: func(T) -> int, order: SortOrder)
```

Stably sorts `values` in-place by integer keys extracted exactly once per element (`O(n)` calls to `keySelector`), in `Ascending` or `Descending` order. Equal keys strictly preserve original relative order.

### Parameters

#### `values: Vec of (T)`
Mutable vector reference sorted stably in-place.

#### `keySelector: func(T) -> int`
Deterministic key extractor invoked once per element (`n` invocations total).

#### `order: SortOrder`
Target key ordering (`Ascending` or `Descending`).

### Returns

Void (`values` is mutated in-place).

### Errors

None.

### Example

```vir
import SortOrder, sortByKey from sort
sortByKey of (KeyedItem)(items, extractItemKey, SortOrder.Descending)
```

---

<a id="sort.sortedByKey"></a>
## `sort.sortedByKey`

<!--
id: sort.sortedByKey
api: sort.sortedByKey
-->

```vir
func sortedByKey of (T)(ref values: Vec of (T), keySelector: func(T) -> int, order: SortOrder) -> Vec of (T)
```

Returns a newly allocated stably sorted copy of `values` ordered by `keySelector` (`O(n)` key calls) in `Ascending` or `Descending` order, leaving `values` unmodified. Internally precomputes an `int` key buffer and merges index arrays before materializing the result vector, then frees all temporary buffers before returning.

### Parameters

#### `values: Vec of (T)`
Input vector reference (read-only; never mutated).

#### `keySelector: func(T) -> int`
Key extractor invoked once per element.

#### `order: SortOrder`
Target key ordering (`Ascending` or `Descending`).

### Returns

`Vec of (T)` — newly allocated stably sorted copy (caller frees with `vec_free`).

### Errors

None.

### Example

```vir
import SortOrder, sortedByKey from sort
var ordered = sortedByKey of (KeyedItem)(items, extractItemKey, SortOrder.Ascending)
vec_free of (KeyedItem)(ordered)
```

---

<a id="sort.radixSort"></a>
## `sort.radixSort`

<!--
id: sort.radixSort
api: sort.radixSort
-->

```vir
func radixSort(ref values: Vec of (int), order: SortOrder) -> SortStatus
```

Sorts signed 64-bit integers (`Vec of (int)`) across the full `[INT64_MIN, INT64_MAX]` range using a stable 8-pass LSD base-256 radix sort. Flips the sign bit (`digit xor 128`) on the MSB pass (`pass == 7`) so negative two's-complement values map monotonically before non-negative values; inverts byte buckets (`255 - digit`) for `Descending`; and skips scatter passes whenever all elements share an identical byte value.

### Parameters

#### `values: Vec of (int)`
Mutable integer vector sorted in-place. Empty and 1-element vectors immediately return `SortStatus.Ok`.

#### `order: SortOrder`
Target sort direction (`Ascending` or `Descending`).

### Returns

`SortStatus.Ok` on success, or `SortStatus.AllocationFailed` if scratch allocation fails (no mutation on error).

### Errors

Returns `SortStatus.AllocationFailed` if any temporary buffer allocation fails; all previously allocated buffers are released before returning.

### Example

```vir
import SortOrder, SortStatus, radixSort from sort
let status = radixSort(values, SortOrder.Ascending)
```

---

<a id="sort.countingSort"></a>
## `sort.countingSort`

<!--
id: sort.countingSort
api: sort.countingSort
-->

```vir
func countingSort(ref values: Vec of (int), maxSpan: int, order: SortOrder) -> SortStatus
```

Stable integer counting sort supporting negative and positive values, guarded by an explicit caller-supplied span cap `maxSpan`. Computes `minVal` and `maxVal` in one scan and checks `(maxVal - minVal + 1) <= maxSpan` without signed 64-bit subtraction overflow before allocating the histogram.

### Parameters

#### `values: Vec of (int)`
Mutable integer vector sorted in-place.

#### `maxSpan: int`
Maximum permitted inclusive integer span `(maxVal - minVal + 1)`. Must be strictly positive (`> 0`).

#### `order: SortOrder`
Target sort direction (`Ascending` or `Descending`).

### Returns

`SortStatus.Ok`, `SortStatus.RangeTooWide` (if `maxSpan <= 0` or the observed span exceeds `maxSpan`), or `SortStatus.AllocationFailed`.

### Errors

Returns `SortStatus.RangeTooWide` without modifying `values` when `maxSpan <= 0` or `(maxVal - minVal + 1) > maxSpan`, and `SortStatus.AllocationFailed` if temporary storage cannot be allocated.

### Example

```vir
import SortOrder, SortStatus, countingSort from sort
let status = countingSort(values, 1024, SortOrder.Ascending)
```

---

<a id="sort.bucketSort"></a>
## `sort.bucketSort`

<!--
id: sort.bucketSort
api: sort.bucketSort
-->

```vir
func bucketSort(ref values: Vec of (int), bucketCount: int, order: SortOrder) -> SortStatus
```

Distribution bucket sort for `Vec of (int)` over arbitrary signed integer keys. Computes `[minVal, maxVal]`, maps each key via overflow-safe floating scaling `((x as float) - minF) / spanF * bucketF` clamped to `[0, bucketCount - 1]` (reversed for `Descending`), scatters elements into one contiguous scratch vector in `O(n)` using bucket prefix offsets, and stably sorts each populated bucket with `_timSortRange` so heavily skewed distributions degrade cleanly to `O(n log n)` worst-case time rather than `O(n^2)`.

### Parameters

#### `values: Vec of (int)`
Mutable integer vector sorted in-place.

#### `bucketCount: int`
Number of distribution buckets; must be strictly positive (`>= 1`).

#### `order: SortOrder`
Target sort direction (`Ascending` or `Descending`).

### Returns

`SortStatus.Ok`, `SortStatus.InvalidBucketCount`, or `SortStatus.AllocationFailed`.

### Errors

Returns `SortStatus.InvalidBucketCount` without modifying `values` when `bucketCount <= 0`, or `SortStatus.AllocationFailed` on memory allocation failure.

### Example

```vir
import SortOrder, SortStatus, bucketSort from sort
let status = bucketSort(values, 32, SortOrder.Ascending)
```

---

<a id="sort.bucketSortFloat"></a>
## `sort.bucketSortFloat`

<!--
id: sort.bucketSortFloat
api: sort.bucketSortFloat
-->

```vir
func bucketSortFloat(ref values: Vec of (float), bucketCount: int, order: SortOrder) -> SortStatus
```

Distribution bucket sort for finite IEEE-754 `Vec of (float)` values. Scans all elements upfront and rejects `NaN` and `±Infinity` with `SortStatus.InvalidInput` before performing any mutation. Uses half-scaled span arithmetic (`(x * 0.5) - (minVal * 0.5)`) to avoid floating-point overflow across wide finite ranges, treats signed zeros `-0.0` and `+0.0` as equal finite values (`0.0`), scatters into a contiguous scratch buffer, and sorts each bucket with `_timSortRange`.

### Parameters

#### `values: Vec of (float)`
Mutable float vector sorted in-place when all elements are finite.

#### `bucketCount: int`
Number of distribution buckets; must be strictly positive (`>= 1`).

#### `order: SortOrder`
Target sort direction (`Ascending` or `Descending`).

### Returns

`SortStatus.Ok`, `SortStatus.InvalidBucketCount`, `SortStatus.InvalidInput` (when any element is `NaN` or `±Infinity`), or `SortStatus.AllocationFailed`.

### Errors

Returns `SortStatus.InvalidBucketCount` for `bucketCount <= 0`, `SortStatus.InvalidInput` if any element is `NaN` or `±Infinity` (leaving `values` untouched), or `SortStatus.AllocationFailed` on allocation failure.

### Example

```vir
import SortOrder, SortStatus, bucketSortFloat from sort
let status = bucketSortFloat(floats, 16, SortOrder.Ascending)
```

---

<a id="sort.partialSort"></a>
## `sort.partialSort`

<!--
id: sort.partialSort
api: sort.partialSort
-->

```vir
func partialSort of (T)(ref values: Vec of (T), count: int, compare: func(T, T) -> int) -> SortStatus
```

Rearranges `values` in-place so the smallest `count` elements occupy `[0, count)` in ascending sorted order, while `[count, n)` holds the remaining elements in unspecified order. When `count < n / 2`, builds a max-heap of size `count` in `[0, count)`, streams the remaining `n - count` elements against the root (`O(n log k)`), and extracts the heap into ascending order; when `count >= n / 2`, delegates directly to full Introsort (`sort`).

### Parameters

#### `values: Vec of (T)`
Mutable vector reference rearranged in-place.

#### `count: int`
Number of smallest leading elements to place in sorted order; must satisfy `0 <= count <= vec_len(values)`.

#### `compare: func(T, T) -> int`
Comparator defining ascending order.

### Returns

`SortStatus.Ok`, or `SortStatus.OutOfBounds` when `count < 0` or `count > vec_len(values)`.

### Errors

Returns `SortStatus.OutOfBounds` without mutating `values` when `count < 0` or `count > vec_len(values)`.

### Example

```vir
import SortStatus, partialSort from sort
let status = partialSort of (int)(values, 10, compareInt)
```

---

<a id="sort.nthElement"></a>
## `sort.nthElement`

<!--
id: sort.nthElement
api: sort.nthElement
-->

```vir
func nthElement of (T)(ref values: Vec of (T), index: int, compare: func(T, T) -> int) -> SortStatus
```

In-place Introselect partitioning around 0-based rank `index`. On return, `values[index]` holds the exact element that would occupy `index` in a fully sorted vector, every element in `[0, index)` satisfies `compare(elem, values[index]) <= 0`, and every element in `(index, n)` satisfies `compare(elem, values[index]) >= 0`. Uses median-of-three Hoare partitioning with a `2 * floor(log2(n))` depth budget, falling back to Heapsort on the active subrange to guarantee `O(n log n)` worst-case time alongside `O(n)` expected time.

### Parameters

#### `values: Vec of (T)`
Mutable vector reference partitioned in-place.

#### `index: int`
0-based target order-statistic index; must satisfy `0 <= index < vec_len(values)`.

#### `compare: func(T, T) -> int`
Comparator defining element ordering.

### Returns

`SortStatus.Ok`, or `SortStatus.OutOfBounds` if `index < 0` or `index >= vec_len(values)` (including empty vectors).

### Errors

Returns `SortStatus.OutOfBounds` without mutating `values` when `index < 0` or `index >= vec_len(values)`.

### Example

```vir
import SortStatus, nthElement from sort
let status = nthElement of (int)(values, 50, compareInt)
```

---

<a id="sort.topKSmallest"></a>
## `sort.topKSmallest`

<!--
id: sort.topKSmallest
api: sort.topKSmallest
-->

```vir
func topKSmallest of (T)(ref values: Vec of (T), count: int, compare: func(T, T) -> int) -> Vec of (T)
```

Returns a newly allocated vector containing the `min(count, vec_len(values))` smallest elements of `values` in ascending sorted order, without mutating `values`. Returns an empty vector when `count <= 0` or `values` is empty. The caller frees the returned vector with `vec_free`.

### Parameters

#### `values: Vec of (T)`
Input vector reference (read-only; never mutated).

#### `count: int`
Requested number of smallest elements; clamped to `[0, vec_len(values)]`.

#### `compare: func(T, T) -> int`
Comparator defining ascending order.

### Returns

`Vec of (T)` — newly allocated vector of length `min(max(count, 0), vec_len(values))` in ascending order.

### Errors

None.

### Example

```vir
import topKSmallest from sort
var smallest = topKSmallest of (int)(values, 5, compareInt)
vec_free of (int)(smallest)
```

---

<a id="sort.topKLargest"></a>
## `sort.topKLargest`

<!--
id: sort.topKLargest
api: sort.topKLargest
-->

```vir
func topKLargest of (T)(ref values: Vec of (T), count: int, compare: func(T, T) -> int) -> Vec of (T)
```

Returns a newly allocated vector containing the `min(count, vec_len(values))` largest elements of `values` in descending sorted order (largest element at index `0`), without mutating `values`. Maintains a min-heap (descending comparator) of size `k` over a scratch clone for `k < n / 2` (`O(n log k)`), or sorts descending when `k >= n / 2`. Returns an empty vector when `count <= 0` or `values` is empty.

### Parameters

#### `values: Vec of (T)`
Input vector reference (read-only; never mutated).

#### `count: int`
Requested number of largest elements; clamped to `[0, vec_len(values)]`.

#### `compare: func(T, T) -> int`
Ascending comparator (internally inverted to select and sort largest elements descending).

### Returns

`Vec of (T)` — newly allocated vector of length `min(max(count, 0), vec_len(values))` in descending order.

### Errors

None.

### Example

```vir
import topKLargest from sort
var largest = topKLargest of (int)(values, 5, compareInt)
vec_free of (int)(largest)
```

---

<a id="sort.isSorted"></a>
## `sort.isSorted`

<!--
id: sort.isSorted
api: sort.isSorted
previous: is_sorted
-->

```vir
func isSorted of (T)(ref values: Vec of (T), compare: func(T, T) -> int) -> bool
```

Verifies whether `values` is monotonically non-decreasing (`compare(values[i], values[i + 1]) <= 0`) for all adjacent pairs.

### Parameters

#### `values: Vec of (T)`
Input vector reference (read-only).

#### `compare: func(T, T) -> int`
Comparator defining ascending order.

### Returns

`bool` — `true` if `vec_len(values) <= 1` or every adjacent pair satisfies `compare(values[i], values[i + 1]) <= 0`; otherwise `false`.

### Errors

None.

### Example

```vir
import isSorted from sort
if isSorted of (int)(values, compareInt) do print("sorted") end
```

---

<a id="sort.isSortedOrder"></a>
## `sort.isSortedOrder`

<!--
id: sort.isSortedOrder
api: sort.isSortedOrder
-->

```vir
func isSortedOrder of (T)(ref values: Vec of (T), compare: func(T, T) -> int, order: SortOrder) -> bool
```

Verifies whether `values` is monotonically ordered according to `order` (`Ascending` or `Descending`).

### Parameters

#### `values: Vec of (T)`
Input vector reference (read-only).

#### `compare: func(T, T) -> int`
Ascending comparator.

#### `order: SortOrder`
Order direction to verify.

### Returns

`bool` — `true` if `values` is ordered according to `order`; otherwise `false`.

### Errors

None.

### Example

```vir
import SortOrder, isSortedOrder from sort
let ok = isSortedOrder of (int)(values, compareInt, SortOrder.Descending)
```

---

<a id="sort.binarySearch"></a>
## `sort.binarySearch`

<!--
id: sort.binarySearch
api: sort.binarySearch
previous: binary_search
-->

```vir
func binarySearch of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> Option of (int)
```

Locates an element comparing equal to `target` in an ascending sorted vector using overflow-safe midpoint calculation `lo + (hi - lo) / 2`. When duplicate matching keys exist, returns `Some(index)` for any matching index in `[bisectLeft, bisectRight)`.

### Parameters

#### `values: Vec of (T)`
Reference to a vector sorted ascending according to `compare`.

#### `target: T`
Target value to search for.

#### `compare: func(T, T) -> int`
Comparator consistent with the ascending sort order of `values`.

### Returns

`Option of (int)` — `Some(index)` (0-based) if found, or `None` if absent or `values` is empty.

### Errors

None.

### Example

```vir
import Option, unwrap_or from option
import binarySearch from sort
let found: int = unwrap_or(binarySearch of (int)(values, 30, compareInt), -1)
```

---

<a id="sort.bisectLeft"></a>
## `sort.bisectLeft`

<!--
id: sort.bisectLeft
api: sort.bisectLeft
previous: bisect_left
-->

```vir
func bisectLeft of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> int
```

Finds the 0-based lower bound (leftmost insertion index in `[0, vec_len(values)]`) such that every element strictly before the returned index satisfies `compare(elem, target) < 0`.

### Parameters

#### `values: Vec of (T)`
Reference to an ascending sorted vector.

#### `target: T`
Value to partition against.

#### `compare: func(T, T) -> int`
Comparator consistent with `values`.

### Returns

`int` — 0-based index in `[0, vec_len(values)]`.

### Errors

None.

### Example

```vir
import bisectLeft from sort
let lower = bisectLeft of (int)(values, 20, compareInt)
```

---

<a id="sort.bisectRight"></a>
## `sort.bisectRight`

<!--
id: sort.bisectRight
api: sort.bisectRight
previous: bisect_right
-->

```vir
func bisectRight of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> int
```

Finds the 0-based upper bound (rightmost insertion index in `[0, vec_len(values)]`) such that every element strictly before the returned index satisfies `compare(elem, target) <= 0`.

### Parameters

#### `values: Vec of (T)`
Reference to an ascending sorted vector.

#### `target: T`
Value to partition against.

#### `compare: func(T, T) -> int`
Comparator consistent with `values`.

### Returns

`int` — 0-based index in `[0, vec_len(values)]`.

### Errors

None.

### Example

```vir
import bisectRight from sort
let upper = bisectRight of (int)(values, 20, compareInt)
```

---

<a id="sort.equalRange"></a>
## `sort.equalRange`

<!--
id: sort.equalRange
api: sort.equalRange
-->

```vir
func equalRange of (T)(ref values: Vec of (T), target: T, compare: func(T, T) -> int) -> EqualRange
```

Computes the half-open 0-based interval `EqualRange(start: bisectLeft, stop: bisectRight)` covering all elements in an ascending sorted vector that compare equal to `target`.

### Parameters

#### `values: Vec of (T)`
Reference to an ascending sorted vector.

#### `target: T`
Value whose equal-key span is queried.

#### `compare: func(T, T) -> int`
Comparator consistent with `values`.

### Returns

`EqualRange` — `[start, stop)` where `stop - start` is the multiplicity of `target`.

### Errors

None.

### Example

```vir
import EqualRange, equalRange from sort
let span = equalRange of (int)(values, 20, compareInt)
```

---

## Implementation Notes

Every mechanism described below matches the actual implementation in `stdlib/vir/sort/sort.vri`.

### Algorithm Details & Invariants

1. **Introsort (`_introSortRange`, default for `sort`, `sortOrder`, `sorted`, `sortedOrder`)**:
   - Initializes depth budget `maxDepth = 2 * _floorLog2(count)` where `_floorLog2` shifts right until `v <= 1`.
   - While `hi - lo >= insertionThreshold` (`16`): if `depth <= 0`, delegates the remaining `[lo, hi]` partition to `_heapSortRange` (guaranteed `O(n log n)` worst case); otherwise decrements `depth`, runs `_partitionDirected`, recurses on the smaller sub-partition, and loops in-place on the larger sub-partition so call-stack depth stays `O(log n)`.
   - Finishes small subranges (`hi - lo < 16`) with `_insertionSortRange`.
   - **Pivot & Partition (`_partitionDirected`)**: computes `mid = lo + (hi - lo) / 2`, orders `(lo, mid, hi)` with `_sortThreeDirected`, parks the median pivot at `hi - 1`, and scans inward with two-sided Hoare loops stopping on equal keys so all-equal inputs partition symmetrically.
2. **Quicksort (`_quickSortRange`, `SortAlgorithm.Quicksort`)**:
   - Same median-of-three Hoare partition, smaller-side recursion + tail-loop on larger partition (`O(log n)` stack), and `< 16` insertion cutoff, without the Heapsort fallback.
3. **Heapsort (`_heapSortRange`, `SortAlgorithm.Heapsort`)**:
   - In-place Floyd bottom-up max-heap construction starting at `count / 2 - 1` using `_siftDownRange`, followed by repeated root-to-end swap and sift-down. Zero heap allocations.
4. **Insertion Sort (`_insertionSortRange`, `SortAlgorithm.Insertion`)**:
   - Classic stable shift-right insertion sort (`prev <= key` breaks immediately, preserving equal-key order).
5. **Merge Sort (`_mergeSortRange` / `_mergeRanges`, `mergeSort`, `SortAlgorithm.Merge`)**:
   - Switches to `_insertionSortRange` when `count <= insertionThreshold`.
   - Fast-path boundary check skips merging whenever `values[mid - 1] <= values[mid]`.
   - Allocates a temporary `Vec of (T)` of size `mid - lo` for the left half only, merges stably (`left <= right` selects left), and frees `tmp` via `vec_free` before returning.
6. **TimSort (`_timSortRange` / `_timMergeRuns`, `timSort`, `stableSort`, `sortedStable`, `SortAlgorithm.TimSort`)**:
   - For `total < 32`, runs `_binaryInsertionSortRange` directly with zero allocations.
   - Computes `minRun` via `_timComputeMinRun(total)` in `[32, 64]`.
   - Scans natural runs: strictly descending runs (`a[i] < a[i - 1]`) are reversed in-place via `_vecReverseRange` (strict inequality guarantees distinct keys, preserving stability); weakly ascending runs (`a[i] >= a[i - 1]`) are kept as-is.
   - Short runs (`< minRun`) are extended with upper-bound binary insertion sort (`_binaryInsertionSortRange`).
   - Maintains pending runs on a dynamically growable `(runStarts, runLens)` stack (initial capacity `128`, doubled on overflow, freed on exit) enforcing the TimSort merge invariants (`len[m - 1] > len[m] + len[m + 1]`, `len[m - 2] > len[m - 1] + len[m]`, and `len[m] > len[m + 1]`).
   - `_timMergeRuns` trims the already-ordered prefix of run 1 and suffix of run 2, then copies only the shorter run (`min(l1, l2)`) into a temporary `Vec of (T)`, merging forward when `l1 <= l2` or backward when `l2 < l1`, and frees `tmp` immediately. Note: galloping mode is intentionally omitted in this baseline; merges are linear after prefix/suffix trimming.
7. **Key-Extraction Sort (`sortedByKey`, `sortByKey`)**:
   - Evaluates `keySelector` once per element into an `alloc(count * 8)` array, stably merge-sorts an `indices` array (`0..count-1`) with a `scratch` buffer using `<=` (ascending) or `>=` (descending), materializes the ordered vector, and frees `keys`, `indices`, and `scratch`.
8. **Radix Sort (`radixSort`)**:
   - 8-pass LSD base-256 sort over two `alloc(count * 8)` ping-pong buffers and one `alloc(256 * 8)` count table.
   - On MSB pass `pass == 7`, transforms `digit = digit xor 128` to map two's-complement signed `int` monotonically to `[0, 255]`. For `Descending`, reflects `digit = 255 - digit`.
   - Tracks `allSame` during the histogram pass and skips the prefix-sum and scatter pass whenever every element has the same byte at `shift`. Frees all 3 buffers on every exit path.
9. **Counting Sort (`countingSort`)**:
   - Computes `[minVal, maxVal]` and performs overflow-safe span comparison against `maxSpan` without ever subtracting `maxVal - minVal` when signs differ and could overflow `int`.
   - Allocates `hist` (`span * 8`) and `output` (`count * 8`), builds ascending or descending cumulative offsets, scatters stably, writes back, and frees both buffers.
10. **Bucket Sort (`bucketSort`, `bucketSortFloat`)**:
    - Allocates `bCounts`, `bStarts`, `bCursor` (`bucketCount * 8` each) and one contiguous `scattered` vector (`count` elements) rather than per-bucket heap allocations.
    - Maps elements into `[0, bucketCount - 1]` with clamping; `bucketSortFloat` upfront-rejects `NaN` and `±Infinity` (`x != x or (x - x) != 0.0`) and half-scales `minVal`/`maxVal` by `0.5` to prevent span overflow.
    - Sorts every bucket with `bLen > 1` via `_timSortRange`, writes back, and frees `scattered` and all three metadata arrays.
11. **Selection & Top-K (`nthElement`, `partialSort`, `topKSmallest`, `topKLargest`)**:
    - `nthElement` runs iterative Introselect with `2 * floor(log2(n))` depth budget and `_heapSortRange` fallback.
    - `partialSort` / `topKSmallest` / `topKLargest` use an `O(n log k)` in-place heap of size `k` when `k < n / 2` and fall back to full `sort` / `sortOrder` when `k >= n / 2`.

### Complexity, Stability, and Memory Summary

| Algorithm / Entry Point | Best Time | Average Time | Worst Time | Stability | Auxiliary Heap / Stack | Allocation & Cleanup |
|---|---|---|---|---|---|---|
| `sort` / `Introsort` | $O(n \log n)$ | $O(n \log n)$ | $O(n \log n)$ | Unstable | $O(1)$ heap, $O(\log n)$ stack | Zero heap allocations |
| `Quicksort` | $O(n \log n)$ | $O(n \log n)$ | $O(n^2)$ | Unstable | $O(1)$ heap, $O(\log n)$ stack | Zero heap allocations |
| `Heapsort` | $O(n \log n)$ | $O(n \log n)$ | $O(n \log n)$ | Unstable | $O(1)$ heap, $O(1)$ stack | Zero heap allocations |
| `Insertion` | $O(n)$ | $O(n^2)$ | $O(n^2)$ | Stable | $O(1)$ heap, $O(1)$ stack | Zero heap allocations |
| `mergeSort` / `Merge` | $O(n \log n)$ | $O(n \log n)$ | $O(n \log n)$ | Stable | $O(n)$ temp buffer, $O(\log n)$ stack | Per-merge left buffer freed immediately |
| `timSort` / `stableSort` | $O(n)$ | $O(n \log n)$ | $O(n \log n)$ | Stable | $O(n/2)$ merge buffer + $O(\log n)$ run stack | All temp vectors/stacks freed before return |
| `sortByKey` / `sortedByKey` | $O(n \log n)$ | $O(n \log n)$ | $O(n \log n)$ | Stable | $O(n)$ keys + index + scratch | Temp arrays freed before return; `sortedByKey` returns caller-owned `Vec` |
| `radixSort` | $O(n)$ | $O(n)$ (8 passes) | $O(n)$ (8 passes) | Stable | $2n \cdot 8 + 2048$ bytes | All 3 buffers freed on all paths |
| `countingSort` | $O(n + k)$ | $O(n + k)$ | $O(n + k)$ ($k \le \text{maxSpan}$) | Stable | $(n + k) \cdot 8$ bytes | `hist` & `output` freed on all paths |
| `bucketSort` / `bucketSortFloat` | $O(n + b)$ | $O(n + b)$ (uniform) | $O(n \log n)$ (skewed) | Stable | $O(n + b)$ contiguous scratch | Scratch & bucket arrays freed before return |
| `nthElement` | $O(n)$ | $O(n)$ | $O(n \log n)$ | Unstable | $O(1)$ heap, $O(1)$ stack | Zero heap allocations |
| `partialSort` | $O(n \log k)$ | $O(n \log k)$ | $O(n \log n)$ | Unstable | $O(1)$ heap, $O(1)$ stack | Zero heap allocations |
| `topKSmallest` / `topKLargest` | $O(n \log k)$ | $O(n \log k)$ | $O(n \log n)$ | Unstable | $O(n)$ working clone + $O(k)$ output | Clone freed internally; caller frees returned `Vec` |
| `binarySearch` / `bisect*` / `equalRange` | $O(1)$ | $O(\log n)$ | $O(\log n)$ | N/A | 1-element target box ($O(1)$) | Freed internally before return |

### Algorithm Selection Guide

- **General-purpose fastest in-place sort (stability not required):** use `sort` (`Introsort`). It avoids heap allocations and protects against median-of-three killer inputs via Heapsort fallback.
- **Stable sort or partially ordered / real-world data with natural runs:** use `stableSort` (`timSort`). It reaches $O(n)$ on already-sorted or reversed runs while preserving equal-key order.
- **Strict zero-allocation worst-case $O(n \log n)$:** use `sortWith(..., SortAlgorithm.Heapsort)`.
- **Expensive key computation on structs/entities:** use `sortByKey` or `sortedByKey` so `keySelector` runs once per element rather than $O(n \log n)$ times.
- **Large vectors of 64-bit integers (`n >= 1000`):** use `radixSort` for unconstrained signed keys, `countingSort` when the integer span is small (`<= maxSpan`), or `bucketSort` / `bucketSortFloat` when keys are roughly uniformly distributed.
- **Only need the $k$ smallest/largest items or the median/quantile:** use `partialSort`, `topKSmallest`, `topKLargest`, or `nthElement` instead of sorting the entire vector.

## Verification and Tests

- **Implementation source:** `stdlib/vir/sort/sort.vri`
- **Core API & search contract test:** `tests/spec_gap_contract/test_stdlib_sort_contract.vri` (`STD-SORT-001` in `tests/stdlib_contract/manifest.tsv`, executed by `./run_tests.sh 3`)
- **Advanced algorithms, stability, oracle, distribution & selection contract test:** `tests/spec_gap_contract/test_stdlib_sort_advanced_contract.vri` (`STD-SORT-002` in `tests/stdlib_contract/manifest.tsv` and `SORT-ADV-001` in `tests/spec_gap_contract/manifest.tsv`, executed by `./run_tests.sh 3`)
- **Reproducible benchmark:** `tests/bench/bench_sort.vri` (verified at `-O3` on `macos-arm64`; measurements recorded in `STLB-RPT-0057`)
- **Semantic check:** `./bin/virc stdlib/vir/sort/sort.vri --check --json` passes with zero errors and zero warnings.
- **Registry naming gate:** `bash tests/test_registry_naming_gate.sh` (`tools/check_registry_naming.py`) passes cleanly.
