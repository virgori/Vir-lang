---
id: "STLB-RPT-0069"
type: "REPORT"
domain: "STLB"
title: "Verification report for standard built-in arena migration in core stdlib"
status: "ACCEPTED"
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
  issues:
    - "STLB-ISS-0077"
  plans:
    - "STLB-PLN-0066"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "arena"
  - "memory"
  - "stdlib"
  - "json"
  - "vec"
  - "string"
  - "verification"
---

# STLB-RPT-0069 — Verification report for standard built-in arena migration in core stdlib

## 1. Executive Summary

Core Vir standard library modules (`rt.vec_rt`, `rt.string_rt`, `core.vec`, `collections.vec`, `mem.buffer`, `data.json`, `str.string`, `str.bridge`, `net.url`, and `fs`) have been migrated off manual TLSF `alloc` (`vir_alloc` / `vir_realloc`) onto Vir's built-in language bump arena (`alloc(size)` -> `MIR_MEM_ALLOC`). Low-level allocator modules `stdlib/vir/rt/alloc.vri` and `stdlib/vir/mem/alloc.vri` are retained strictly for custom non-arena memory patterns (cross-request buffers, direct-mapped `> 8 MB` allocations, runtime promotion) with prominent policy warning banners at the top of each file to prevent future misuse.

Registered regression test `MEM-STLB-ARENA-001` (`tests/memory_contract/arena_stdlib_reclaim_and_escape.vri`, manifest line 152) passes across `-O0`, `-O1`, `-O2`, and `-O3` with `0` TLSF heap growth, exact `rt_bump_curr()` rewind over 500 `arena:` iterations, nested arena reclaim, and intact escape promotion of `string`, `Vec`, and `JsonValue` after a 64 KB overwrite clobber. Downstream `iching-vir` (`virc 2026.2.95`) achieves `+0 KB/req` on `/api/iching/health` and an ~350× per-request RSS growth reduction on `/api/iching/divinate` (`+27,560 KB/req` -> `+79 KB/req`).

## 2. Source Issues

- `STLB-ISS-0077` — Migrate core stdlib containers, strings, JSON, URL, and FS allocations to standard runtime arena

## 3. Source Plans

- `STLB-PLN-0066` — Migrate core stdlib allocations to standard runtime bump arena with graph promotion parity

## 4. Implementation Summary

1. **Explicit architectural policy headers & runtime promotion parity (`rt/alloc.vri`, `mem/alloc.vri`)**:
   - Added prominent `ARCHITECTURAL POLICY` headers to `stdlib/vir/rt/alloc.vri` and `stdlib/vir/mem/alloc.vri` prohibiting ordinary stdlib/application imports and documenting the narrow custom non-arena use cases.
   - Upgraded `rt_is_arena_block` in `stdlib/vir/rt/alloc.vri` to O(1) header + alignment + range + next-block continuity validation (matching `compiler/src/rt/alloc/mmap_core.vri`).
   - Added and exported `rt_bump_curr() -> int` for deterministic bump-cursor instrumentation.
   - Updated `heap_free` to treat bump-arena length-bearing string pointers (`(p & 15) == 8` with valid arena header at `p - 24`) as safe no-ops instead of trapping with `SIGABRT (134)`.
   - Extended `_rt_promote_copy_one` to detect `vec_rt` interior pointers (`hdr_off = 32` when `rt_is_arena_block(p - 16) == 0 & rt_is_arena_block(p - 32) == 1`) and copy from `src = hdr + 16` so escaping `JsonValue` graphs promote cleanly.
2. **Built-in language `alloc(size)` migration across 10 core stdlib modules**:
   - Removed all `alloc` / `rt.alloc` library imports from `rt/vec_rt.vri`, `rt/string_rt.vri`, `core/vec.vri`, `collections/vec.vri`, `mem/buffer.vri`, `data/json.vri`, `str/string.vri`, `str/bridge.vri`, `net/url.vri`, and `fs.vri`.
   - Replaced `vir_alloc` / `vir_realloc` calls with Vir's language built-in `alloc(size)` (`MIR_MEM_ALLOC`) plus explicit copy-on-grow loops where needed, and converted container/string `free` helpers into arena-safe no-ops.
   - Fixed `data/json.vri` (`json_parse_string`, `json_parse_number`, `JsonBuf`, `json_stringify`, `json_stringify_pretty`) and `net/url.vri` (`url_encode`, `UrlBuf`, `url_stringify`) to allocate and return canonical length-bearing strings (`[len: u64][UTF-8 bytes][0]`, returning `base + 8`) per `VIR-SPC-0017 §4.2`.
3. **Registered regression test**:
   - Added `tests/memory_contract/arena_stdlib_reclaim_and_escape.vri` (`MEM-STLB-ARENA-001`) and registered it in `tests/memory_contract/manifest.tsv` (invoked by `./run_tests.sh 27`).

## 5. Changes by Component

### `stdlib/vir/rt/alloc.vri`
- change: Added `ARCHITECTURAL POLICY` banner; upgraded `rt_is_arena_block` to O(1); added & exported `rt_bump_curr`; guarded bump-arena length-bearing strings (`p - 24`) in `heap_free`; added `vec_rt` interior-pointer (`hdr_off = 32`) promotion in `_rt_promote_copy_one`.
- reason: Provide safe promotion parity and prevent AI/developer misuse of low-level TLSF `alloc`.
- impact: Escaping `JsonValue` / `string` / `Vec` graphs promote cleanly; legacy `free` on bump strings is safe; O(1) arena validation.

### `stdlib/vir/mem/alloc.vri`
- change: Added `ARCHITECTURAL POLICY` banner restricting `mem.alloc` to custom FFI/manual OS lifetimes.
- reason: Prevent ordinary code from bypassing Vir's lexical arena model.
- impact: Documentation/policy enforcement only; zero runtime change.

### `stdlib/vir/rt/vec_rt.vri`, `stdlib/vir/core/vec.vri`, `stdlib/vir/collections/vec.vri`
- change: Removed `alloc` imports; replaced `vir_alloc` / `vir_realloc` with language built-in `alloc(size)` (`MIR_MEM_ALLOC`); made `vec_free_rt`, `bvec_free`, `vec_free`, and `VecNamespace.free` arena-safe no-ops.
- reason: Dynamic arrays (`Vec`, `vec_rt`, `bvec`) were allocating on TLSF and leaking across `arena: ... end` boundaries; `core/vec.vri` was also lazily triggering `heap_init()` inside `string.split`.
- impact: All `Vec` / `vec_rt` / `bvec` allocations reclaim in O(1) on `arena:` exit with `0` TLSF heap growth.

### `stdlib/vir/rt/string_rt.vri`, `stdlib/vir/str/string.vri`, `stdlib/vir/str/bridge.vri`, `stdlib/vir/mem/buffer.vri`
- change: Removed `alloc` imports; switched allocations to built-in `alloc(size)`; made `str_free` and `buffer_free` arena-safe no-ops; updated `f64_to_fixed` to call `str_free`.
- reason: String manipulation, byte-to-string bridges, and buffers bypassed `MIR_MEM_RESET`.
- impact: All string and buffer operations reclaim in O(1) on `arena:` exit without `heap_free` alignment traps.

### `stdlib/vir/data/json.vri`, `stdlib/vir/net/url.vri`
- change: Removed `alloc` imports; switched all allocations to built-in `alloc(size)` with explicit grow-copy helpers (`_json_grow_buf`, `UrlBuf` growth); updated string outputs to write the canonical 8-byte length prefix `[len:8][bytes][0]` and return `(raw + 8) as string`.
- reason: JSON/URL parsing and serialization bypassed `arena:` and previously returned non-length-bearing buffers that broke `str_eq` and `_rt_promote_copy_one` once moved onto the bump arena.
- impact: Full bump-arena reclamation, canonical `VIR-SPC-0017 §4.2` string layout, and intact `JsonValue` escape promotion.

### `stdlib/vir/fs.vri`
- change: Removed `include alloc`; switched `fs_read_impl`, `fs_write_atomic_impl`, and `fs_copy_impl` scratch buffers to built-in `alloc(size)`.
- reason: File I/O buffers bypassed `arena:` reclamation.
- impact: Temporary I/O buffers reclaim automatically on `arena:` exit.

### `tests/memory_contract/arena_stdlib_reclaim_and_escape.vri` & `tests/memory_contract/manifest.tsv`
- change: Added and registered contract test `MEM-STLB-ARENA-001`.
- reason: Permanently guard stdlib bump-arena reclaim, zero TLSF growth, nested arenas, and post-clobber escape promotion across optimization levels.
- impact: Covered automatically by `./run_tests.sh 27`.

## 6. Deviations from Plan

- **Planned (`STLB-PLN-0066`)**: Introduce wrapper functions `rt_arena_alloc` and `rt_arena_realloc` in `stdlib/vir/rt/alloc.vri` and import them into the 7 core stdlib modules.
- **Actual**: Used Vir's built-in language `alloc(size)` (`MIR_MEM_ALLOC`) directly inside 10 core stdlib modules (`rt/vec_rt`, `rt/string_rt`, `core/vec`, `collections/vec`, `mem/buffer`, `data/json`, `str/string`, `str/bridge`, `net/url`, `fs`), removing `alloc` library imports entirely from those modules and adding explicit `ARCHITECTURAL POLICY` headers to `stdlib/vir/rt/alloc.vri` and `stdlib/vir/mem/alloc.vri`.
- **Reason**: Per maintainer architectural directive during implementation, stdlib modules should rely directly on the language's built-in arena allocation (`alloc(size)` -> `MIR_MEM_ALLOC`) rather than wrapping it behind a custom `alloc` library import; `rt/alloc.vri` and `mem/alloc.vri` are kept strictly for custom non-arena memory patterns.
- **Consequence**: Cleaner, zero-indirection lowering straight to `emit_arm64_checked_bump_alloc`; eliminates accidental TLSF lazy initialization inside `core/vec.vri` / `string.split`; expands scope slightly to also clean up `rt/string_rt.vri`, `core/vec.vri`, `mem/buffer.vri`, and `mem/alloc.vri`. Also surfaced and fixed missing 8-byte length prefixes in `data/json.vri` and `net/url.vri` strings.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `MEM-STLB-ARENA-001` (`-O0`, `-O1`, `-O2`, `-O3`) | PASS | `./bin/virc -O{0,1,2,3} tests/memory_contract/arena_stdlib_reclaim_and_escape.vri` -> `rc=0`, `out=[500, vir-arena, 30, 60]` on all 4 levels (`0` TLSF growth, exact `rt_bump_curr()` rewind, post-clobber escape intact) |
| `stdlib/vir/test/json_matrix_vtest.vri` | PASS | `./bin/virc stdlib/vir/test/json_matrix_vtest.vri -o /tmp/vt_json && /tmp/vt_json` -> `rc=0` |
| `stdlib/vir/test/url_matrix_vtest.vri` | PASS | `./bin/virc stdlib/vir/test/url_matrix_vtest.vri -o /tmp/vt_url && /tmp/vt_url` -> `rc=0` |
| `./run_tests.sh 19` (Arrays/Slices) | PASS | `31/31 PASS (100%)` |
| `tests/memory_contract/manifest.tsv` (via `./run_tests.sh 27`) | PASS (0 regressions) | `150/151 PASS` (`MEM-STLB-ARENA-001` PASS; sole failure `MEM-BOR-021` `shadowing_inner_move_preserves_outer.vri` has zero stdlib imports and is a pre-existing `virc 2026.2.95` compiler issue) |
| `./bin/perf-scaling-test` (Group 27) | PASS | `ALL PERFORMANCE CONTRACTS PASSED.` (`-O0`, `-O2`, `-O3` arena throughput & scaling gates) |
| Downstream `iching-vir` RSS stress test (`virc 2026.2.95`, `macos-arm64`) | PASS | Start `41,376 KB`; after 50 `/divinate`: `47,760 KB`; after 150 `/divinate`: `55,664 KB` (`+79 KB/req`, down ~350× from original `+27,560 KB/req`); after +50 `/cast`: `59,168 KB`; after +200 `/health`: `59,168 KB` (`+0 KB/req`, flat) |
| Downstream `iching-vir` cross-compile (`linux-arm64`) | PASS | Built `/tmp/ich/iching_server_linux_arm64` cleanly in `~680 ms` |

### Regression

- Group 27 reported `170/173 PASS`; all 3 failures were explicitly verified as pre-existing on unmodified `HEAD` (`virc 2026.2.95`):
  1. `MEM-BOR-021` (`tests/memory_contract/shadowing_inner_move_preserves_outer.vri`): zero stdlib imports; pre-existing compiler bug.
  2. `tests/strict_v2/allocator_realloc_growth_e2e.vri`: reproduced identical `virc: linker error: unresolved direct function call` after `git checkout HEAD -- stdlib/vir/rt/alloc.vri`.
  3. `tests/perf_contract/arena_codegen_structure_test.sh`: `FAIL: missing ARM64 folded alignment add` (compiler ARM64 codegen check, no stdlib involvement).
- Group 12 (`string_free_use_after_move_rejected.vri`, `fs_string_bridge_e2e.vri`, `string_utf8_contract_e2e.vri`, `sql_value_e2e.vri`) and `csv_matrix_vtest.vri` were A/B tested against clean `HEAD` `stdlib/` via `git stash` and produced identical exit codes/diagnostics on both `HEAD` and the migrated stdlib (`0` regressions).

### Conformance

- `data/json.vri` and `net/url.vri` now emit canonical `VIR-SPC-0017 §4.2` length-bearing strings (`[len: u64][UTF-8 bytes][0]` at `base + 8`).
- `./paper registry --check` and `./paper validate` verified clean before closure.

## 8. Acceptance Criteria

- [x] `stdlib/vir/rt/alloc.vri` and `stdlib/vir/mem/alloc.vri` carry prominent policy headers restricting TLSF/manual `alloc` to custom non-arena memory patterns; `rt/alloc.vri` provides O(1) `rt_is_arena_block`, `rt_bump_curr`, and bump-arena length-bearing string safety in `heap_free`.
- [x] `_rt_promote_copy_one` in `stdlib/vir/rt/alloc.vri` soundly promotes `string`, `Vec`, `vec_rt` interior pointers (`hdr = p - 32`), and `JsonValue` object/array graphs escaping `arena: ... end`.
- [x] `rt/vec_rt.vri`, `rt/string_rt.vri`, `core/vec.vri`, `collections/vec.vri`, `mem/buffer.vri`, `data/json.vri`, `str/string.vri`, `str/bridge.vri`, `net/url.vri`, and `fs.vri` remove `alloc` library imports and allocate directly via Vir's built-in language `alloc(size)` (`MIR_MEM_ALLOC`), with canonical length-bearing `[len][bytes][0]` layout in `json` and `url`.
- [x] Registered automated regression test `MEM-STLB-ARENA-001` (`tests/memory_contract/arena_stdlib_reclaim_and_escape.vri`) verifies: (a) 0 TLSF heap growth and exact `rt_bump_curr()` rewind over 500 iterations of `json`, `Vec`, `core/vec`, `string`, `Buffer`, `url` inside `arena: ... end`; (b) nested `arena:` reclaim; (c) intact escaping `string`, `Vec`, and `JsonValue` promotion after 64 KB arena clobber; passing across `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Existing `memory_contract` (`./run_tests.sh 27`) and stdlib matrix test suites pass with zero regressions (verified by A/B comparison against clean `HEAD`).
- [x] `iching-vir` rebuilt with the migrated stdlib achieves 0 KB RSS growth on `/api/iching/health` and ~350× reduction in per-request RSS growth on `/api/iching/divinate` (`27.5 MB/req` -> `79 KB/req` remaining from implicit loop `perm_heap` promotion, tracked separately from TLSF).

## 9. Known Limitations

- The remaining `+79 KB/req` RSS growth on `iching-vir` `/api/iching/divinate` comes from compiler-emitted `MIR_MEM_PROMOTE` into `perm_heap` (`[rt_hdr + 32752]`) on implicit loop / nested-arena escapes (probed as `bump_delta=0, tlsf_delta=0, perm_delta=2784` per `engine_json_str` call), not from stdlib TLSF allocations.
- Secondary stdlib modules outside the core scope (`stdlib/vir/data/csv.vri`, `stdlib/vir/net/net.vri`, `stdlib/vir/net/redis.vri`) still retain legacy `vir_alloc` calls and are deferred to separate follow-up work if needed.

## 10. Remaining Work

None within `STLB-ISS-0077`. Optional future follow-ups (separate issues):
- Compiler-side investigation of implicit loop / nested-arena `perm_heap` promotion (`VIRC`).
- Migration of remaining non-core stdlib modules (`data/csv.vri`, `net/net.vri`, `net/redis.vri`) where appropriate.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0077`
- `STLB-PLN-0066`
- `STLB-ISS-0021`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report accepted with `READY_FOR_CLOSE` conclusion. |
