---
id: "VIRC-ISS-0154"
type: "ISSUE"
domain: "VIRC"
title: "Compact AST slab, fast Semantic Pass 6, parallel Pass 8 borrow checking, and content-addressed .vrm relocatable module cache"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "frontend/parser"
  - "semantic/typecheck"
  - "semantic/borrow"
  - "main/driver/pipeline"
related:
  issues: []
  plans:
    - "VIRC-PLN-0132"
  reports:
    - "VIRC-RPT-0159"
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "performance"
  - "parallel"
  - "cache"
  - "vrm"
---

# VIRC-ISS-0154 — Compact AST slab, fast Semantic Pass 6, parallel Pass 8 borrow checking, and content-addressed .vrm relocatable module cache

## 1. Summary

After `VIRC-ISS-0153` (`virc 2026.2.72`), self-hosting `compiler/src/entry.vri` (`-O2 -j 8`, 142.5k LOC / 9.18 MB preprocessed, 8,527 functions) takes `12.34 s` wall time and `524.5 MiB` peak memory footprint. Timestamped phase profiling reveals three dominant remaining bottlenecks:
1. **Frontend AST memory (`524.5 MiB` baseline):** Every non-leaf `AstNode` allocates a 16-slot (`160 B`) TLSF `vec_new_rt()` in `ast_add_child` even though >85% of nodes have 1–2 children, and each `AstNode` incurs individual `vir_alloc(96)` TLSF metadata overhead.
2. **Sequential Semantic Passes 6 & 8 (`4.69 s` = 38% of total `-j 8` wall time):** Pass 6 (`3.04 s`) walks 35+ sequential `if` branches + redundant `pass6_infer_type` / `pass6_get_expr_type_str` / `fat_str_new("")` TLSF leaks per node; Pass 8 (`1.65 s`) runs single-threaded despite being read-only per function.
3. **Zero incremental module/object caching (`4.53 s` cold backend every rebuild):** Editing a single compiler `.vri` file still re-lowers and re-encodes all 8,527 functions from scratch, whereas `mc_arm64_stream_serialize_chunk` already produces a self-contained relocatable ARM64 binary chunk format.

## 2. Context

Measured phase breakdown on `virc 2026.2.72` (`-O2 -j 8`, Apple Silicon 4P+4E, `compiler/src/entry.vri`):
- Preprocess `0.74 s`, Lex `0.45 s`, Parse `0.37 s` (Frontend total `1.56 s`).
- Semantic Pass 1..5 `0.70 s`, **Pass 6 `3.04 s`**, Pass 7 `0.03 s`, **Pass 8 `1.65 s`**, Pass 9 `0.38 s` (Semantic total `5.80 s`, 47% of wall time).
- Worklist `0.07 s`, **Parallel Backend `-j 8` `4.53 s`**, Link `0.31 s`.
- Peak footprint: `524.53 MiB` (`-j 4/-j 8`), `524.55 MiB` (`-j 1`).

## 3. Expected Behavior

- Peak self-host RAM drops substantially below `524.5 MiB` via compact AST slab allocation and tight initial child vectors (`vec_new_cap_rt(2)`).
- Cold `-O2 -j 8` self-host compile time drops significantly by accelerating Pass 6 and parallelizing Pass 8 across POSIX workers (`-j N`) with deterministic diagnostic ordering.
- Content-addressed `.vrm` (`Vir Relocatable Module`) object caching (`--cache-dir` / `VIRC_CACHE_DIR`) caches per-module/chunk compiled ARM64 artifacts soundly with 100% bit-exact output equivalence (`cold build == warm cached build == partial rebuild`).

## 4. Actual Behavior

- Every non-leaf AST node allocates 16 child slots (`160 B`), Pass 6 takes `3.04 s`, Pass 8 takes `1.65 s` single-threaded, and every rebuild recompiles all 8,527 functions from scratch.

## 5. Reproduction

Run `./bin/virc -O2 -j 8 --timings compiler/src/entry.vri -o /tmp/v_prof` and `/usr/bin/time -l ./bin/virc -O2 -j 8 compiler/src/entry.vri -o /tmp/v_prof`.

## 6. Evidence

- `CONFIRMED`: Timestamped phase log on `virc 2026.2.72` (`Pass 6 = 3.04 s`, `Pass 8 = 1.65 s`, `Backend -j 8 = 4.53 s`, `Total = 12.34 s`, `peak memory footprint = 524.53 MiB`).

## 7. Scope

### Affected
- `compiler/src/frontend/parser/ast.vri`
- `compiler/src/semantic/sem_pass6_typecheck.vri`, `compiler/src/semantic/typecheck/{eval.vri, record_facts.vri, type_str.vri, walk_decl.vri}`
- `compiler/src/semantic/sem_pass8_borrow.vri`, `compiler/src/semantic/borrow/parallel.vri` (new)
- `compiler/src/main/driver/args.vri`, `compiler/src/main/driver/pipeline/{step_parallel.vri, step_parallel_worklist.vri, step_vrm_cache.vri}` (new)
- `compiler/module.list`, `compiler/src/entry.vri`, `compiler/src/main/driver/pipeline.vri`, `compiler/generated/virc.vri`

### Not affected
- Language syntax, semantics, ABI, diagnostic schema, or binary format.

## 8. Impact

Cuts both clean cold self-host RAM & wall time and unlocks Go-class fast incremental rebuilds via bit-exact `.vrm` module object caching.

## 9. Preliminary Analysis

All four pillars are orthogonal, zero-escape-safe under `VIR-SPC-0005`, and preserve 100% bit-exact determinism across `-j 1`, `-j 4`, `-j 8`, cold, warm, and partial incremental builds.

## 10. Acceptance Criteria

- [x] Compact AST slab allocator (`mmap` 1 MiB slabs) + `vec_new_cap_rt(2)` initial child vectors in `ast.vri` measurably reduces self-host peak RAM below `524.5 MiB`.
- [x] Pass 6 fast-path dispatch, zero-alloc empty-string reuse, and redundant-lookup removal measurably reduces Pass 6 wall time.
- [x] Pass 8 (`borrow/parallel.vri`) runs in parallel across `-j N` workers with strict deterministic diagnostic replay identical to `-j 1`.
- [x] Content-addressed `.vrm` object cache (`step_vrm_cache.vri`, `--cache-dir` / `VIRC_CACHE_DIR`) caches per-module compiled ARM64 chunks with 100% bit-exact equivalence between cold, warm, and single-file incremental builds.
- [x] 3-stage bit-exact bootstrap (`-j 1 == -j 4 == -j 8 == cached`) and all compiler/memory/LSP/stdlib/Viron verification suites pass with 0 regressions.

## 11. Related Papers

- `VIRC-PLN-0132`
- `VIRC-RPT-0159`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Opened and set to IMPLEMENTING after timestamped phase profiling of `virc 2026.2.72`. |
| 2026-12-14 | Closed as `virc 2026.2.73` with accepted closure report `VIRC-RPT-0159` (`497.67 MiB` peak, `11.72 s` cold / `7.02 s` warm / `7.00 s` 1-file `.vrm`, 7-way bit-exact). |
