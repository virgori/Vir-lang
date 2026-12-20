---
id: "STLB-PLN-0066"
type: "PLAN"
domain: "STLB"
title: "Migrate core stdlib allocations to standard runtime bump arena with graph promotion parity"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "stdlib"
components:
  - "stdlib/vir/rt/alloc.vri"
  - "stdlib/vir/rt/vec_rt.vri"
  - "stdlib/vir/collections/vec.vri"
  - "stdlib/vir/data/json.vri"
  - "stdlib/vir/str/string.vri"
  - "stdlib/vir/str/bridge.vri"
  - "stdlib/vir/net/url.vri"
  - "stdlib/vir/fs.vri"
related:
  issues:
    - "STLB-ISS-0077"
  plans: []
  reports:
    - "STLB-RPT-0069"
supersedes: null
superseded_by: null
tags:
  - "arena"
  - "memory"
  - "stdlib"
---

# STLB-PLN-0066 — Migrate core stdlib allocations to standard runtime bump arena with graph promotion parity

## 1. Objective

Route allocations in core standard-library value/container/text/protocol modules (`rt.vec_rt`, `collections.vec`, `data.json`, `str.string`, `str.bridge`, `net.url`, `fs`) through the standard Vir runtime bump arena so lexical `arena: ... end` scopes reclaim them in O(1) while preserving full owned-value escape promotion and safe legacy `free` compatibility.

## 2. Source Issues

- `STLB-ISS-0077`

## 3. Scope

### In Scope

- Add `rt_bump_curr`, `rt_arena_alloc`, and `rt_arena_realloc` in `stdlib/vir/rt/alloc.vri`.
- Extend `_rt_promote_copy_one` in `stdlib/vir/rt/alloc.vri` to recognize `vec_rt` interior pointers (`hdr = p - 32`).
- Update `stdlib/vir/rt/vec_rt.vri`, `stdlib/vir/collections/vec.vri`, `stdlib/vir/data/json.vri`, `stdlib/vir/str/string.vri`, `stdlib/vir/str/bridge.vri`, `stdlib/vir/net/url.vri`, and `stdlib/vir/fs.vri` to allocate from `rt_arena_alloc` / `rt_arena_realloc`.
- Fix `str_free` / `f64_to_fixed` in `stdlib/vir/str/string.vri` to adjust length-bearing string base alignment (`(s as int) - 8`) before calling `free`.
- Add and register a regression test in `tests/memory_contract/` covering reclaim, nesting, and escape promotion across `-O0..-O3`.

### Out of Scope

- Changing compiler IR, codegen, or Vir language specification.
- Removing TLSF `vir_alloc` / `vir_free` (retained as fallback and for explicit long-lived/direct-mapped heap consumers).

## 4. Current Architecture

- Compiler-lowered allocations (`MIR_MEM_ALLOC`, entities, arrays, interpolated strings) bump `[native_runtime_header() + 0]` with `[total_size, 1]` 16-byte headers and are reclaimed by `MIR_MEM_RESET`.
- Core stdlib modules call `vir_alloc` / `vir_realloc`, allocating from the global TLSF heap (`g_heap`), which is never unwound by `MIR_MEM_RESET`.
- `heap_free` and `heap_realloc` already detect `rt_is_arena_block(block) == 1`.

## 5. Proposed Architecture

1. `stdlib/vir/rt/alloc.vri` exports `rt_bump_curr() -> int`, `rt_arena_alloc(size: int) -> int`, and `rt_arena_realloc(p: int, new_size: int) -> int`.
2. `rt_arena_alloc` allocates directly from the runtime bump cursor `[rt_hdr + 0]` with canonical `[total_size, 1]` header when `cur + total_size + 65536 <= limit` (where `limit = min(heap_end, perm_heap)`), falling back seamlessly to `vir_alloc(size)` otherwise (including Wasm32 where `rt_hdr <= 0`).
3. `rt_arena_realloc` handles both bump-arena blocks (allocating the grown buffer in the bump arena and copying `old_payload` bytes) and TLSF blocks (delegating to `vir_realloc`).
4. `_rt_promote_copy_one` checks `rt_is_arena_block(p - 16) == 1` first; if false and `rt_is_arena_block(p - 32) == 1`, promotes the `vec_rt` block from `hdr = p - 32` and returns `new_hdr + 32`.
5. All target stdlib modules switch their value/buffer allocations to `rt_arena_alloc` / `rt_arena_realloc`.

## 6. Design Decisions

### Decision 1 — Always bump-allocate with TLSF fallback (rather than gating on `ABI_ACTIVE_MARK_OFFSET`)

**Decision:** Allocate from the runtime bump cursor whenever bump headroom is available, matching compiler-lowered entities/arrays/interpolations.

**Rationale:** `MIR_MEM_RESET` of an inner `arena:` clears `ABI_ACTIVE_MARK_OFFSET` to `0` even while an outer `arena:` is still active. Unconditional bump allocation ensures arbitrarily nested `arena: ... end` scopes reclaim 100% of stdlib allocations on exit while permanent startup allocations outside `arena:` remain live for the process lifetime.

**Alternatives considered:** Gating on `[rt_hdr + 32744] != 0` (broken by nested arenas); adding a compiler-side nesting counter (requires compiler ABI change, out of scope).

**Trade-offs:** Long-running non-arena loops that allocate > 2 GB without `arena:` will touch the bump reservation before seamlessly falling back to TLSF heap; idiomatic Vir services should scope request lifetimes in `arena: ... end`.

## 7. Implementation Plan

### Phase 1 — Runtime Arena Helpers & Promotion Parity

- files/modules: `stdlib/vir/rt/alloc.vri`
- changes: Add & export `rt_bump_curr`, `rt_arena_alloc`, `rt_arena_realloc`; add `vec_rt` interior-pointer handling in `_rt_promote_copy_one`; update `heap_realloc` arena branch to use `rt_arena_alloc`.
- expected result: Standard arena allocation/reallocation and deep promotion work uniformly for entities, strings, `Vec`, `vec_rt`, and `JsonValue`.

### Phase 2 — Stdlib Module Migration

- files/modules: `stdlib/vir/rt/vec_rt.vri`, `stdlib/vir/collections/vec.vri`, `stdlib/vir/data/json.vri`, `stdlib/vir/str/string.vri`, `stdlib/vir/str/bridge.vri`, `stdlib/vir/net/url.vri`, `stdlib/vir/fs.vri`
- changes: Replace `vir_alloc` / `alloc` / `vir_realloc` with `rt_arena_alloc` / `rt_arena_realloc`; fix `str_free` base pointer alignment in `str/string.vri`.
- expected result: All 7 modules reclaim memory on `arena: ... end` exit with zero API breakage.

### Phase 3 — Verification & Downstream Validation

- files/modules: `tests/memory_contract/arena_stdlib_reclaim_and_escape.vri`, `tests/memory_contract/manifest.json` (or owning runner manifest)
- changes: Add and register regression test; run `./run_tests.sh memory`, stdlib tests, and `iching-vir` live RSS stress test.
- expected result: All suites pass `-O0..-O3` and `iching-vir` RSS remains flat.

## 8. Compatibility

- Public stdlib APIs: 100% source-compatible (no signature changes).
- ABI: Reuses existing runtime header offsets (`0`, `24`, `32744`, `32752`) and `[total_size, 1]` bump header layout.
- Explicit `free()` / `vir_free()` callers: remain valid no-ops on bump blocks.

## 9. Migration

No user migration required; existing `arena: ... end` callers automatically gain O(1) stdlib reclamation.

## 10. Validation Plan

- Regression test `tests/memory_contract/arena_stdlib_reclaim_and_escape.vri` registered in the `memory_contract` suite, run at `-O0`, `-O1`, `-O2`, `-O3`.
- Full `./run_tests.sh` memory & stdlib matrix suites (`json_matrix_vtest`, `string_matrix_vtest`, `url_matrix_vtest`).
- Downstream `iching-vir` server benchmark (105 `/divinate` + 50 `/cast` + 200 `/health`).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `vec_rt` interior pointer mis-promoted on `JsonValue` escape | Medium | High | Explicitly test `JsonValue` (nested object + array + string) escaping `arena:` followed by arena overwrite clobber |
| Wasm32 target lacks `native_runtime_header()` bump cursor | Low | Medium | Guard `rt_hdr <= 0 || cur <= 0` to fall back to `vir_alloc` |
| `str_free` called on static string literal or bump string | Medium | High | Guard alignment and `rt_is_arena_block` / segment check before freeing |

## 12. Rollback Strategy

Revert the dedicated single commit for `STLB-ISS-0077` in `~/Vir-3.0`.

## 13. Exit Criteria

- [x] Implementation completed across all core stdlib files (using built-in language `alloc(size)` directly per documented deviation in `STLB-RPT-0069`);
- [x] Registered regression test and owning `./run_tests.sh` groups pass across `-O0..-O3` with zero regressions;
- [x] Acceptance criteria of `STLB-ISS-0077` verified with recorded output;
- [x] `STLB-RPT-0069` generated and linked;
- [x] `./paper registry --check` and `./paper validate` pass cleanly;
- [x] `STLB-ISS-0077` closed with one dedicated local git commit.

## 14. Related Papers

- `STLB-ISS-0077`
- `STLB-RPT-0069`
- `STLB-ISS-0021`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial plan approved for `STLB-ISS-0077` |
| 2026-12-21 | Marked `COMPLETED` upon acceptance of `STLB-RPT-0069` (deviation to built-in `alloc(size)` recorded in report) |
| 2026-12-21 | Linked STLB-RPT-0069 |
