---
id: "VIRC-ISS-0151"
type: "ISSUE"
domain: "VIRC"
title: "Eliminate remaining serial Amdahl bottlenecks across preprocess, Pass 3/5/6/8, AST-to-MIR, and parallel backend load balancing"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "main/module_resolver"
  - "semantic/names"
  - "semantic/infer"
  - "semantic/typecheck"
  - "semantic/borrow"
  - "lower/ast_to_mir"
  - "main/driver"
related:
  issues: []
  plans:
    - "VIRC-PLN-0129"
  reports:
    - "VIRC-RPT-0156"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "amdahl"
  - "optimization"
---

# VIRC-ISS-0151 — Eliminate remaining serial Amdahl bottlenecks across preprocess, Pass 3/5/6/8, AST-to-MIR, and parallel backend load balancing

## 1. Summary

After implementing parallel ARM64 backend compilation (`VIRC-ISS-0150`, `virc 2026.2.69`), profiling a `-O2` self-compile of `compiler/src/entry.vri` (`25.80 s` at `-j 4`, `23.91 s` at `-j 8`) shows that **70% of wall-clock time (`18.18 s`)** is still spent in serial phases containing avoidable O(N·M) algorithmic overhead, and the parallel backend (`7.20 s` at `-j 4`, `5.75 s` at `-j 8`) saturates early on heterogeneous 4P+4E Apple Silicon cores due to static contiguous slicing.

## 2. Context

Measured phase profile on `virc 2026.2.69 -O2 -j 4` (`compiler/src/entry.vri`, 8,469 functions, 9.0 MB):
- Preprocess (`expanding includes`): `1.87 s` (re-reads duplicate `.vri` files from disk, re-validates UTF-8, re-extracts module names, linear registry/dedup scans)
- Semantic Pass 3 (`name resolution`): `1.71 s` (`pass3_lookup_global` loops ~200 included modules calling `fat_str_concat` despite `g_pass3_suffix_heads` already being built!)
- Semantic Pass 5 (`type inference`): `1.50 s` (calls `pass3_lookup_global` + `PASS5_BUCKETS = 256`)
- Semantic Pass 6 (`type checking`): `4.94 s` (`PASS6_BUCKETS = 1024`, heap allocations on isolated-module qualified/prefix checks, `pass6_collect_externs_scoped` walking all 657k AST nodes)
- Semantic Pass 8 (`borrow analysis`): `2.11 s` (eager NLL liveness walks `2,417,153` nodes with `release_steps = 0`, `377,544` rehash nodes on 32-bucket `g_pass8_func_map`)
- Backend AST → MIR: `4.54 s` serial (**five** 200-module `fat_str_concat` loops + O(N) linear scan `find_func_ast_mod_by_node`)
- Parallel ARM64 Backend: `7.20 s` (`-j 4`) / `5.75 s` (`-j 8`) due to static linear-weighted `W` slices on 4 P-cores + 4 E-cores

## 3. Expected Behavior

Eliminate all O(N·M) lookup/re-read/eager-NLL bottlenecks across the serial pipeline and upgrade the parallel ARM64 backend to superlinear-weighted dynamic work-stealing chunks with strict deterministic `0..C-1` stitching — keeping code modular (small files, small functions, `arena:` blocks) and output **100% bit-exact** across `-j 1`, `-j 4`, and `-j 8`.

## 4. Actual Behavior

Self-compile wall-clock time is bounded by `18.18 s` of serial work + static worker tail latency (`25.65 s` at `-j 4`, `23.91 s` at `-j 8`).

## 5. Reproduction

`./bin/virc compiler/src/entry.vri -o /tmp/v_prof -O2 -j 4 --ui=classic --timings`

## 6. Evidence

- `CONFIRMED`: Phase timestamp profile and `--borrow-stats` (`ast_nodes=657099`, `nll_nodes=2417153`, `hash_bytes=63944623`, `rehash_nodes=377544`, `release_steps=0`) on `virc 2026.2.69`.
- `CONFIRMED`: `sysctl hw.perflevel0.physicalcpu=4 hw.perflevel1.physicalcpu=4`.

## 7. Scope

### Affected
- `compiler/src/main/{module_resolver.vri, module_resolver_cache.vri, path_util.vri, include_expander/expand.vri}`
- `compiler/src/semantic/names/{context.vri, lookup.vri}`
- `compiler/src/semantic/infer/name_hash.vri`
- `compiler/src/semantic/typecheck/{context.vri, lookup.vri, registry.vri}`
- `compiler/src/semantic/borrow/{context.vri, walk_stmts.vri}` and `compiler/src/semantic/sem_pass8_borrow.vri`
- `compiler/src/lower/ast_to_mir/{context.vri, lookup_index.vri, layout/field_layout.vri}`
- `compiler/src/main/driver/pipeline/step_parallel.vri`
- `compiler/module.list`, `compiler/src/entry.vri`, `compiler/generated/virc.vri`

### Not affected
- Language semantics, diagnostics contract, ABI, and bit-exact binary determinism.

## 8. Impact

Breaks through the 13.6 s Frontend+Semantic Amdahl ceiling, accelerates AST→MIR lowering, and eliminates P/E-core straggler imbalance in the parallel backend.

## 9. Preliminary Analysis

Every targeted optimization is purely algorithmic (O(1) hash/suffix/cache indexing, lazy evaluation of zero-effect NLL tables, dynamic pipe work-stealing with deterministic merge order) and strictly preserves existing compiler semantics.

## 10. Acceptance Criteria

- [x] Preprocess file-content/UTF-8/module-name cache and O(1) registry/`g_inc_has` indexing reduce preprocess time substantially with identical expanded source.
- [x] Pass 3 & Pass 5 use `g_pass3_suffix_heads` + O(1) zero-alloc prefix visibility (`PASS5_BUCKETS = 4096`).
- [x] Pass 6 uses `4096` buckets, zero-alloc qualified/prefix checks, and skips function/entity bodies in `pass6_collect_externs_scoped`.
- [x] Pass 8 computes block NLL liveness lazily (only when `bound_borrows` is non-empty, inside `arena:`) and pre-sizes `g_pass8_func_map` to `16384` buckets.
- [x] AST→MIR replaces all five 200-module `fat_str_concat` loops and O(N) `find_func_ast_mod_by_node` with O(1) suffix/pointer hash indices.
- [x] Parallel ARM64 backend uses superlinear-weighted lock-free `atomic_add64` work-stealing chunks with deterministic `0..C-1` stitching and `arena:` scratch management.
- [x] 3-stage bit-exact fixed point (`-j 1 == -j 4 == -j 8`), measurable wall-clock speedup, and all regression suites pass.

## 11. Related Papers

- `VIRC-PLN-0129`
- `VIRC-RPT-0156`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Opened and set to IMPLEMENTING based on `virc 2026.2.69` phase profile and `--borrow-stats`. |
| 2026-12-14 | Closed as verified in VIRC-RPT-0156 (virc 2026.2.70). |
| 2026-12-14 | Linked VIRC-RPT-0156 |
