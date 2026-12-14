---
module: arena
title: Arena Allocator
summary: Low-level bump allocation primitives and batch reservation layouts, deferred in favor of first-class language sub-arenas.
source:
  - name: mem.arena
    path: vir/mem/arena.vri
status: draft
---

# Arena Allocator

The `mem.arena` module provides low-level contiguous bump allocation primitives, checkpoints, and batch reservation layouts.

> **Architectural Guidance**: General application and runtime code should prefer Vir's first-class `arena: ... end.` lexical sub-arena blocks. The language construct provides compile-time borrow checking, lexically scoped automatic teardown, and prevents lifetime violations. `mem.arena` is deferred for direct public consumption because bare function identifiers (`arena_new`, `arena_alloc`, `arena_free`) collide with compiler builtin intrinsics.

## Boundary

- **Canonical Public Interface**: The language-level `arena: ... end.` block syntax (invoking `BuiltinId.ArenaNew`, `ArenaAlloc`, and `ArenaFree` via compiler lowering).
- **Internal / Deferred Surface**: The low-level manual bump allocation structures (`Arena`, `ArenaBatchLayout`, `arena_batch_reserve2`, `arena_save`, `arena_restore`) exported from `mem.arena`.

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `arena: ... end.` | `arena:` | language syntax | compiler lowering | keep (canonical) |
| `Arena` | — | `entity Arena` | `vir/mem/arena.vri` | internal |
| `ArenaBatchLayout` | — | `entity ArenaBatchLayout` | `vir/mem/arena.vri` | internal |
| `arena_new` | — | `arena_new(size: int) -> Arena` | `vir/mem/arena.vri` | deferred |
| `arena_alloc` | — | `arena_alloc(ref a: Arena, size: int) -> int` | `vir/mem/arena.vri` | deferred |
| `arena_alloc_aligned` | — | `arena_alloc_aligned(ref a: Arena, size: int, align: int) -> int` | `vir/mem/arena.vri` | deferred |
| `arena_alloc_zeroed` | — | `arena_alloc_zeroed(ref a: Arena, size: int) -> int` | `vir/mem/arena.vri` | deferred |
| `arena_reserve` | — | `arena_reserve(ref a: Arena, bytes: int, align: int) -> int` | `vir/mem/arena.vri` | deferred |
| `arena_bulk_zero` | — | `arena_bulk_zero(ref a: Arena, p: ptr, bytes: int)` | `vir/mem/arena.vri` | deferred |
| `arena_bulk_fill` | — | `arena_bulk_fill(ref a: Arena, p: ptr, byte_val: int, bytes: int)` | `vir/mem/arena.vri` | deferred |
| `arena_bulk_copy` | — | `arena_bulk_copy(dst: ptr, src: ptr, bytes: int)` | `vir/mem/arena.vri` | deferred |
| `arena_reset` | — | `arena_reset(ref a: Arena)` | `vir/mem/arena.vri` | deferred |
| `arena_free` | — | `arena_free(ref a: Arena)` | `vir/mem/arena.vri` | deferred |
| `arena_remaining` | — | `arena_remaining(ref a: Arena) -> int` | `vir/mem/arena.vri` | deferred |
| `arena_used` | — | `arena_used(ref a: Arena) -> int` | `vir/mem/arena.vri` | deferred |
| `arena_save` | — | `arena_save(ref a: Arena) -> int` | `vir/mem/arena.vri` | deferred |
| `arena_restore` | — | `arena_restore(ref a: Arena, checkpoint: int)` | `vir/mem/arena.vri` | deferred |
| `arena_batch_reserve2` | — | `arena_batch_reserve2(ref a: Arena, sz0: int, align0: int, sz1: int, align1: int) -> ArenaBatchLayout` | `vir/mem/arena.vri` | deferred |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `arena.Arena` | `arena.Arena` | `entity Arena` | internal |
| `arena.ArenaBatchLayout` | `arena.ArenaBatchLayout` | `entity ArenaBatchLayout` | internal |
| `arena.alloc` | `arena.alloc` | `alloc(size: int) -> Arena` | deferred |
| `arena.allocate` | `arena.allocate` | `allocate(ref a: Arena, size: int) -> int` | deferred |
| `arena.allocateAligned` | `arena.allocateAligned` | `allocateAligned(ref a: Arena, size: int, align: int) -> int` | deferred |
| `arena.allocateZeroed` | `arena.allocateZeroed` | `allocateZeroed(ref a: Arena, size: int) -> int` | deferred |
| `arena.reserve` | `arena.reserve` | `reserve(ref a: Arena, bytes: int, align: int) -> int` | deferred |
| `arena.bulkZero` | `arena.bulkZero` | `bulkZero(ref a: Arena, p: ptr, bytes: int)` | deferred |
| `arena.bulkFill` | `arena.bulkFill` | `bulkFill(ref a: Arena, p: ptr, byteValue: int, bytes: int)` | deferred |
| `arena.bulkCopy` | `arena.bulkCopy` | `bulkCopy(dst: ptr, src: ptr, bytes: int)` | deferred |
| `arena.reset` | `arena.reset` | `reset(ref a: Arena)` | deferred |
| `arena.free` | `arena.free` | `free(ref a: Arena)` | deferred |
| `arena.remaining` | `arena.remaining` | `remaining(ref a: Arena) -> int` | deferred |
| `arena.used` | `arena.used` | `used(ref a: Arena) -> int` | deferred |
| `arena.save` | `arena.save` | `save(ref a: Arena) -> int` | deferred |
| `arena.restore` | `arena.restore` | `restore(ref a: Arena, checkpoint: int)` | deferred |
| `arena.batchReserve2` | `arena.batchReserve2` | `batchReserve2(ref a: Arena, size0: int, align0: int, size1: int, align1: int) -> ArenaBatchLayout` | deferred |

---

<a id="arena.Arena"></a>
### `Arena`
```vir
entity Arena:
    base: int,       # Root allocated memory address
    capacity: int,   # Total capacity in bytes
    offset: int      # Current bump allocation cursor
end.
```

<a id="arena.ArenaBatchLayout"></a>
### `ArenaBatchLayout`
```vir
entity ArenaBatchLayout:
    base: int,        # Base pointer for the reserved batch
    off0: int,        # Offset for first sub-allocation (always 0)
    off1: int,        # Aligned offset for second sub-allocation
    total_bytes: int, # Total bytes allocated across all sub-allocations
    valid: int        # 1 if allocation succeeded, 0 otherwise
end.
```

<a id="arena.arena_new"></a>
### `arena_new`
```vir
arena_new(size: int) -> Arena
```
Initializes a new `Arena` with at least `size` bytes of backing memory. If `size < 4096`, the capacity is rounded up to the default page size of 4096 bytes.

<a id="arena.arena_alloc"></a>
### `arena_alloc`
```vir
arena_alloc(ref a: Arena, size: int) -> int
```
Allocates `size` bytes from the arena with default 8-byte alignment. If the requested size exceeds the current remaining capacity, the arena automatically doubles its capacity, relocates existing data, and frees the previous buffer.

<a id="arena.arena_alloc_aligned"></a>
### `arena_alloc_aligned`
```vir
arena_alloc_aligned(ref a: Arena, size: int, align: int) -> int
```
Allocates `size` bytes guaranteed to be aligned to `align` boundary. `align` must be a positive power of two (e.g. 8, 16, 32, 64). Returns `null` if `align` is invalid or on overflow.

<a id="arena.arena_alloc_zeroed"></a>
### `arena_alloc_zeroed`
```vir
arena_alloc_zeroed(ref a: Arena, size: int) -> int
```
Allocates `size` bytes with 8-byte alignment and zeroes all bytes before returning the pointer.

<a id="arena.arena_reserve"></a>
### `arena_reserve`
```vir
arena_reserve(ref a: Arena, bytes: int, align: int) -> int
```
Core reservation function that verifies alignment power-of-two constraints, handles auto-growth, updates the arena bump pointer, and returns the aligned starting address. Returns `null` on invalid inputs.

<a id="arena.arena_bulk_zero"></a>
### `arena_bulk_zero`
```vir
arena_bulk_zero(ref a: Arena, p: ptr, bytes: int)
```
Zeroes `bytes` memory starting at address `p`.

<a id="arena.arena_bulk_fill"></a>
### `arena_bulk_fill`
```vir
arena_bulk_fill(ref a: Arena, p: ptr, byte_val: int, bytes: int)
```
Sets `bytes` of memory starting at address `p` to the value `byte_val`.

<a id="arena.arena_bulk_copy"></a>
### `arena_bulk_copy`
```vir
arena_bulk_copy(dst: ptr, src: ptr, bytes: int)
```
Copies `bytes` memory from `src` to `dst`, safely handling overlapping ranges via `mem_move`.

<a id="arena.arena_reset"></a>
### `arena_reset`
```vir
arena_reset(ref a: Arena)
```
Resets the bump allocation offset to 0 without releasing the backing buffer. Subsequent allocations reuse the pre-allocated memory without invoking kernel allocators.

<a id="arena.arena_free"></a>
### `arena_free`
```vir
arena_free(ref a: Arena)
```
Releases the underlying backing buffer to the system allocator and resets capacity and offset to 0.

<a id="arena.arena_remaining"></a>
### `arena_remaining`
```vir
arena_remaining(ref a: Arena) -> int
```
Returns the number of bytes remaining in the arena before triggering auto-growth (`capacity - offset`).

<a id="arena.arena_used"></a>
### `arena_used`
```vir
arena_used(ref a: Arena) -> int
```
Returns the total number of bytes currently allocated (`offset`).

<a id="arena.arena_save"></a>
### `arena_save`
```vir
arena_save(ref a: Arena) -> int
```
Captures a checkpoint representing the current allocation offset.

<a id="arena.arena_restore"></a>
### `arena_restore`
```vir
arena_restore(ref a: Arena, checkpoint: int)
```
Rewinds the allocation offset to `checkpoint`, reclaiming all allocations made after the checkpoint.

<a id="arena.arena_batch_reserve2"></a>
### `arena_batch_reserve2`
```vir
arena_batch_reserve2(ref a: Arena, sz0: int, align0: int, sz1: int, align1: int) -> ArenaBatchLayout
```
Reserves two contiguous, individually aligned sub-allocations within a single atomic bump step. Returns an `ArenaBatchLayout` where `layout.valid == 1` upon success and `0` upon failure.

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_arena_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Semantic validation: `./bin/virc stdlib/vir/mem/arena.vri --check --json` passes with zero diagnostics.
- Batch reservation & alignment: Tested for contiguous 16-byte and 64-byte aligned spans, checkpoint save/restore, and reset behavior.

