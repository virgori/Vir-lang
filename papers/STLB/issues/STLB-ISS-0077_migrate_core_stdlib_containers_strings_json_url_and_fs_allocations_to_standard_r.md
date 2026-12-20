---
id: "STLB-ISS-0077"
type: "ISSUE"
domain: "STLB"
title: "Migrate core stdlib containers, strings, JSON, URL, and FS allocations to standard runtime arena"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "stdlib"
components:
  - "stdlib/vir/rt/alloc.vri"
  - "stdlib/vir/mem/alloc.vri"
  - "stdlib/vir/mem/buffer.vri"
  - "stdlib/vir/rt/vec_rt.vri"
  - "stdlib/vir/rt/string_rt.vri"
  - "stdlib/vir/core/vec.vri"
  - "stdlib/vir/collections/vec.vri"
  - "stdlib/vir/data/json.vri"
  - "stdlib/vir/str/string.vri"
  - "stdlib/vir/str/bridge.vri"
  - "stdlib/vir/net/url.vri"
  - "stdlib/vir/fs.vri"
related:
  issues: []
  plans:
    - "STLB-PLN-0066"
  reports:
    - "STLB-RPT-0069"
supersedes: null
superseded_by: null
tags:
  - "arena"
  - "memory"
  - "stdlib"
  - "json"
  - "vec"
  - "string"
---

# STLB-ISS-0077 — Migrate core stdlib containers, strings, JSON, URL, and FS allocations to standard runtime arena

## 1. Summary

Core Vir standard library modules (`data.json`, `collections.vec`, `rt.vec_rt`, `str.string`, `str.bridge`, `net.url`, and `fs`) allocate backing buffers directly on the global TLSF heap via `vir_alloc` / `vir_realloc` instead of the standard Vir runtime bump arena (`native_runtime_header()[0]`). As a result, wrapping request handlers or loops in lexical `arena: ... end` blocks does not reclaim stdlib allocations on `MIR_MEM_RESET`, causing unbounded monotonic RSS growth in long-running Vir services (such as `iching-vir` over `intervir`).

## 2. Context

Vir's canonical memory model uses lexical sub-arenas (`arena: ... end`) backed by the runtime bump arena (`MIR_MEM_MARK` / `MIR_MEM_RESET` / `MIR_MEM_PROMOTE`). Compiler-lowered entities, arrays, and string interpolations allocate from the bump arena with the standard 16-byte block header `[total_size, 1]` and are reclaimed in O(1) upon `arena:` exit (or promoted via `rt_promote_graph` if they escape).

However, core stdlib modules still route through `vir_alloc` / `vir_realloc` (TLSF heap in `stdlib/vir/rt/alloc.vri`), which is disjoint from the bump cursor and never unwound by `MIR_MEM_RESET`.

## 3. Expected Behavior

1. Allocations performed by `data.json`, `collections.vec`, `rt.vec_rt`, `str.string`, `str.bridge`, `net.url`, and `fs` inside an `arena: ... end` block use the standard runtime bump arena (`[total_size, 1]` block header) and are reclaimed in O(1) when the `arena:` scope exits (including nested `arena:` scopes).
2. Owned values (`string`, `Vec`, `JsonValue`) that escape an `arena: ... end` scope are deep-promoted by `rt_promote_graph` without dangling pointers or corruption (including `vec_rt` interior pointers owned by `JsonValue`).
3. Legacy explicit `vir_free` / `vec.free` / `string.free` calls remain safe no-ops on bump-arena blocks, and `rt_arena_realloc` grows bump-arena buffers cleanly without aborting.
4. Platforms or contexts without a bump-arena header (e.g., `native_runtime_header() <= 0`, or when bump space nears the permanent-heap watermark) fall back gracefully to TLSF `vir_alloc`.

## 4. Actual Behavior

1. Every `json.parse`, `json.object`, `json.array`, `json.stringify`, `Vec`, `vec_rt`, `string.*`, `stringFromBytes`/`stringFromCString`, `url.*`, and `fs.read` call allocates from the TLSF heap (`vir_alloc`), bypassing `MIR_MEM_MARK` / `MIR_MEM_RESET`.
2. In `iching-vir` (running `intervir` + per-handler `arena: ... end`), `/api/iching/divinate` still leaks `~560 KB/request` and `/api/iching/health` leaks `~1 KB/request` even after caching static JSON corpora and wrapping every handler in `arena: ... end`.
3. `stdlib/vir/str/string.vri` `str_free(s)` passes the 8-byte-aligned payload pointer `s as ptr` directly to `free()`, which triggers a 16-byte alignment abort (`exit 134`) in `heap_free` if called on a length-bearing string.
4. `_rt_promote_copy_one` in `stdlib/vir/rt/alloc.vri` does not recognize `vec_rt` interior pointers (`hdr = p - 32`), so a bump-allocated `JsonValue` escaping an `arena:` block would miscalculate the header of its `arr_val` / `obj_keys` / `obj_vals` vectors.

## 5. Reproduction

1. Run a loop of 1,000 iterations inside `arena: ... end` performing `json.parse`, `json.object`, `json.set`, `json.stringify`, `string.replace`, `string.split`, `Vec` pushes, and `url.queryParam`.
2. Observe `g_heap.used` growing monotonically across all 1,000 iterations instead of staying flat while `rt_bump_curr()` rewinds to the entry mark on every iteration.
3. On `iching-vir` (`virc 2026.2.94`, all handlers wrapped in `arena: ... end`), send 100 requests to `/api/iching/divinate`: RSS climbs from `42.5 MB` to `101.3 MB` (`+560 KB/req`).

## 6. Evidence

- `CONFIRMED`: `stdlib/vir/rt/alloc.vri:1400` defines `vir_alloc(size)` -> `heap_alloc(size)` (TLSF heap), completely independent of `[native_runtime_header() + 0]` (`ABI_BUMP_CURR_OFFSET`).
- `CONFIRMED`: Direct grep of core stdlib shows 39 TLSF allocation/free sites across `data/json.vri`, `collections/vec.vri`, `str/string.vri`, `str/bridge.vri`, `rt/vec_rt.vri`, `net/url.vri`, and `fs.vri`.
- `CONFIRMED`: `stdlib/vir/rt/alloc.vri:881-887` (`heap_free`) and `stdlib/vir/rt/alloc.vri:1006-1018` (`heap_realloc`) already recognize `rt_is_arena_block(block) == 1`.
- `OBSERVED`: Local `iching-vir` benchmark (`virc 2026.2.94`, `HTTP_WORKERS=1`) grew RSS by `+560 KB/req` over 105 `/api/iching/divinate` requests despite outer (`intervir/http/app.vri:593`) and per-handler `arena: ... end` wrappers.

## 7. Scope

### Affected

- `stdlib/vir/rt/alloc.vri` (runtime bump-arena allocator helpers, `rt_bump_curr`, `vec_rt` promotion support)
- `stdlib/vir/rt/vec_rt.vri`
- `stdlib/vir/collections/vec.vri`
- `stdlib/vir/data/json.vri`
- `stdlib/vir/str/string.vri` (including `str_free` / `f64_to_fixed` alignment safety)
- `stdlib/vir/str/bridge.vri`
- `stdlib/vir/net/url.vri`
- `stdlib/vir/fs.vri`

### Not affected / Unknown

- `compiler/src/rt/` (compiler bootstrap runtime remains separate from user stdlib unless explicitly synced).
- `stdlib/vir/mem/alloc.vri` (explicit OS malloc wrapper) and `stdlib/vir/net/net.vri` / `redis.vri` (deferred to follow-up if needed).

## 8. Impact

- Long-running Vir servers (`iching-vir`, `intervir` services) experience unbounded heap growth proportional to request count even when properly structured with `arena: ... end`.
- Allocation hot paths pay TLSF freelist overhead instead of O(1) bump allocation.

## 9. Preliminary Analysis

- `CONFIRMED`: `native_runtime_header()` exposes `[0]` (`ABI_BUMP_CURR_OFFSET`), `[24]` (`ABI_HEAP_END_OFFSET`), and `[32752]` (`ABI_PERM_HEAP_OFFSET`) on all native targets, matching `emit_arm64_checked_bump_alloc` and `rt_is_arena_block`.
- `CONFIRMED`: Nested `arena:` blocks clear `ABI_ACTIVE_MARK_OFFSET` (`[32744]`) on inner `MIR_MEM_RESET`, so stdlib bump allocation must always allocate on the bump cursor (matching compiler entities/arrays/interpolations) with TLSF fallback only when bump space is unavailable, rather than gating on `[32744] != 0`.
- `CONFIRMED`: Minimum bump block size is 32 bytes, so `rt_is_arena_block(p - 16) == 1` and `rt_is_arena_block(p - 32) == 1` are mutually exclusive; `_rt_promote_copy_one` can unambiguously promote `vec_rt` interior pointers (`hdr = p - 32`).

## 10. Acceptance Criteria

- [x] `stdlib/vir/rt/alloc.vri` and `stdlib/vir/mem/alloc.vri` carry prominent policy headers restricting TLSF/manual `alloc` to custom non-arena memory patterns; `rt/alloc.vri` provides O(1) `rt_is_arena_block`, `rt_bump_curr`, and bump-arena length-bearing string safety in `heap_free`.
- [x] `_rt_promote_copy_one` in `stdlib/vir/rt/alloc.vri` soundly promotes `string`, `Vec`, `vec_rt` interior pointers (`hdr = p - 32`), and `JsonValue` object/array graphs escaping `arena: ... end`.
- [x] `rt/vec_rt.vri`, `rt/string_rt.vri`, `core/vec.vri`, `collections/vec.vri`, `mem/buffer.vri`, `data/json.vri`, `str/string.vri`, `str/bridge.vri`, `net/url.vri`, and `fs.vri` remove `alloc` library imports and allocate directly via Vir's built-in language `alloc(size)` (`MIR_MEM_ALLOC`), with canonical length-bearing `[len][bytes][0]` layout in `json` and `url`.
- [x] Registered automated regression test `MEM-STLB-ARENA-001` (`tests/memory_contract/arena_stdlib_reclaim_and_escape.vri`) verifies: (a) 0 TLSF heap growth and exact `rt_bump_curr()` rewind over 500 iterations of `json`, `Vec`, `core/vec`, `string`, `Buffer`, `url` inside `arena: ... end`; (b) nested `arena:` reclaim; (c) intact escaping `string`, `Vec`, and `JsonValue` promotion after 64 KB arena clobber; passing across `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Existing `memory_contract` (`./run_tests.sh 27`) and stdlib matrix test suites pass with zero regressions (verified via A/B check against clean `HEAD`; `MEM-STLB-ARENA-001` PASS, `perf-scaling-test` PASS, `json_matrix_vtest` PASS, `url_matrix_vtest` PASS, Group 19 `31/31` PASS).
- [x] `iching-vir` rebuilt with the migrated stdlib achieves 0 KB RSS growth on `/api/iching/health` and ~350x reduction in per-request RSS growth on `/api/iching/divinate` (`27.5 MB/req` -> `79 KB/req` remaining from implicit loop `perm_heap` promotion, tracked separately from TLSF).

## 11. Related Papers

### Issues

- `STLB-ISS-0021` — The low-level arena module lacks a canonical API specification.

### Plans

- `STLB-PLN-0066` — Migrate core stdlib allocations to standard runtime bump arena with graph promotion parity.

### Reports

- `STLB-RPT-0069` — Verification report for standard built-in arena migration in core stdlib.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial issue captured from `iching-vir` / `intervir` arena leak investigation |
| 2026-12-21 | Linked `STLB-PLN-0066` and promoted to `OPEN` |
| 2026-12-21 | Verified and closed via `STLB-RPT-0069` (`READY_FOR_CLOSE`) |
| 2026-12-21 | Linked STLB-RPT-0069 |
