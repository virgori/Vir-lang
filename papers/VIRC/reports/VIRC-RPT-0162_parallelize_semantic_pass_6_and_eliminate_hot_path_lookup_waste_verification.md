---
id: "VIRC-RPT-0162"
type: "REPORT"
domain: "VIRC"
title: "Parallelize Semantic Pass 6 and Eliminate Hot-Path Lookup Waste Verification"
status: "ACCEPTED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "semantic/typecheck"
  - "semantic/sem_facts"
  - "main/driver/pipeline"
related:
  issues:
    - "VIRC-ISS-0155"
  plans:
    - "VIRC-PLN-0135"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "semantic"
  - "typecheck"
  - "parallel"
---

# VIRC-RPT-0162 — Parallelize Semantic Pass 6 and Eliminate Hot-Path Lookup Waste Verification

## 1. Executive Summary

`VIRC-ISS-0155` / `VIRC-PLN-0135` (`virc 2026.2.76`) cut Semantic Pass 6 3-run median wall time on `compiler/src/entry.vri` (`-O2 -j 8`) from **`3,032 ms`** to **`1,157.59 ms`** (**`-61.8%`**, **`2.62x` faster**, beating the `<= 1,800 ms` target by `642 ms`), reduced total semantic wall time from `4,530 ms` to **`2,642.31 ms`**, lowered full `-O2 -j 8` self-host build wall time from `10.10 s` to **`8.53 s`** (`-j 4`: `10.14 s`, `-j 1`: `23.23 s`), and reduced self-host peak memory footprint from `492.9 MiB` to **`365.5 MiB`** (`-127.4 MiB`, well below the `498.3 MiB` ceiling). Four-way bootstrap parity (`Stage 2 == Stage 3 -j 8 == Stage 3 -j 4 == Stage 3 -j 1`) is bit-exact (`SHA-256: 6f92b9077068191a969dfc6f056a1151565182500bf3bb0e6dbf6206bf3aacbf`), and all registered contract, LSP, stdlib, Viron, and hotspot regression suites pass.

## 2. Source Issues

- `VIRC-ISS-0155`

## 3. Source Plans

- `VIRC-PLN-0135`

## 4. Implementation Summary

1. **Phase 1 — Hot-Path Algorithmic Cleanups:**
   - `compiler/src/semantic/typecheck/record_facts.vri`: O(1) early-skip for 16 non-expression statement/declaration `AstType`s in `pass6_record_node_fact`; skipped `pass6_get_var_type` fallback in `pass6_lookup_var_tid` when `sym.kind == SymbolKind.Func`.
   - `compiler/src/semantic/typecheck/walk_expr.vri`: Guarded flux arithmetic lookup behind `may_be_flux`, eliminating ~83k `fat_str_new("")` allocations and ~83k `pass6_lookup_chain` walks on scalar `BinOp`s.
   - `compiler/src/semantic/typecheck/walk_stmt.vri`: Added `pass6IsScalarPrimitiveType`, reused `pass6_get_sym_type(found)` in `pass6WalkAssign`, guarded tensor checks by `rhs_type == TypeKind.Tensor`, added first-byte `'f'`/`'q'` guard for 7 `flux`/`q80*` checks in `pass6WalkCall`, skipped `pass6_find_extern` when `is_resolved_funcdef == 1`, skipped empty parameter vec allocations when `child_count == 0`, skipped contextual/entity/array checks for scalar primitives, and restricted `pass6_find_enum_ast` to `expected_ty == TypeKind.Enum`.
   - `compiler/src/semantic/typecheck/inference.vri`: First-byte dispatch in `typecheck_call_returns_first_arg` and `typecheck_infer_builtin_call_return`.
   - `compiler/src/semantic/typecheck/compat_state.vri`: Replaced `fat_str_new("")` with `pass6_empty_str()` in `pass6_get_scoped_name_type` and `pass6_get_var_type`.
   - `compiler/src/semantic/sem_pass6_typecheck.vri`: Reordered hot AST kinds to the top of `pass6_walk_body`.
2. **Phase 2 — POSIX COW Parallel Pass 6 with Deterministic Parent Replay:**
   - `compiler/src/semantic/sem_facts.vri`: Added optional worker delta-log hooks (`sem_facts_delta_begin` / `sem_facts_delta_end`, `g_sem_delta_*`).
   - `compiler/src/semantic/typecheck/parallel.vri`: Implemented `pass6RunParallelFuncs` using POSIX COW `sys_fork` (`sys_getpid() != parent_pid`) + demand-paged `MAP_SHARED` (`PASS6_PAR_CHUNK_CAP = 2 MiB`, up to `32` dynamic chunks stolen via `atomic_add64`). Workers snapshot the 6 mutable `AstNode` fields (`node_type`, `op`, `int_val`, `builtin_id`, `name`, `name2`) and serialize newly interned types, `sem_facts` node/binding deltas, diffed AST fields, and all 16 `Diagnostic` fields. Parent replays chunks strictly in order `0..n_chunks-1`, remapping worker type IDs and reconstructing parent-owned `tdesc_from_annotation` pointers, with automatic serial per-chunk fallback on overflow or worker failure (zero hard limits).
   - Wired `typecheck_parallel` in `compiler/module.list`, `compiler/src/entry.vri`, `compiler/src/semantic/sem_pass6_typecheck.vri`, and `pass6_set_jobs(g_compile_jobs)` in `compiler/src/semantic/semantic.vri`.
   - Bumped `compiler/src/main/driver/config.vri` to `2026.2.76` and synced `compiler/generated/virc.vri`.
3. **Regression Gate:**
   - Added a 160-function positive & negative parallel Pass 6 parity probe to `tests/perf_contract/test_hotspots.sh` (`./run_tests.sh perf-hotspots`), asserting bit-exact `-j 1` vs `-j 4` emitted binaries, runtime output (`PASS6_PARALLEL_PARITY_OK`), and byte-identical normalized `--check` diagnostic JSON (`3` `E3007` errors across chunks).

## 5. Changes by Component

### `compiler/src/semantic/typecheck/` & `compiler/src/semantic/sem_facts.vri`
- change: Phase 1 hot-path lookup/allocation eliminations + Phase 2 POSIX COW parallel Pass 6 (`parallel.vri`) with deterministic delta replay.
- reason: `PROF6` proved 97.4% of Pass 6 (`3,438 ms / 3,530 ms`) is evenly spread across `8,576` independent top-level `FuncDef`s (max single function `45 ms`).
- impact: Pass 6 3-run median dropped `3,032 ms -> 1,157.59 ms` (`2.62x` faster), self-host `-O2 -j 8` wall dropped `10.10 s -> 8.53 s`, and peak memory footprint dropped `492.9 MiB -> 365.5 MiB` (`-127.4 MiB`).

### `tests/perf_contract/test_hotspots.sh`
- change: Added deterministic `-j 1` vs `-j 4` binary and diagnostic parity regression probe (`>= 160` top-level functions) for `VIRC-ISS-0155`.
- reason: Guard parallel Pass 6 AST diffing, `sem_facts` replay, and deterministic diagnostic ordering against regressions.
- impact: Verified on every `./run_tests.sh perf-hotspots` run.

## 6. Deviations from Plan

- Planned Phase 1 algorithmic elimination first, with fork-parallelization triggered only if Pass 6 remained above `<= 1,800 ms`.
- Actual: Phase 1 alone achieved `-10.1%` on Pass 6 because `97.4%` of the remaining cost was balanced across `8,576` functions; Phase 2 parallel Pass 6 was therefore implemented under the plan's explicit trigger and documented in `VIRC-PLN-0135`.
- Consequence: Exceeded the `<= 1,800 ms` target (`1,157.59 ms`) while also cutting peak memory footprint by `127.4 MiB`.

## 7. Verification

### Self-Host Timing & Memory (`compiler/src/entry.vri`, `virc 2026.2.76`, macOS ARM64)

| Metric | Baseline (`2026.2.75`) | New (`2026.2.76`) | Delta |
|---|---:|---:|---|
| Pass 6 (`-O2 -j 8`, 3-run median via `timestamps.rb`) | `3,032 ms` | **`1,157.59 ms`** (`1123.62`, `1169.07`, `1157.59`) | **`-61.8%` (`2.62x`)** |
| Total Semantic (`-O2 -j 8`, 3-run median) | `4,530 ms` | **`2,642.31 ms`** (`2605.00`, `2666.28`, `2642.31`) | **`-41.7%` (`-1.89 s`)** |
| Self-host `-O2 -j 8` wall time | `10.10 s` | **`8.53 s`** (Stage 2: `8.46 s`) | **`-1.57 s`** |
| Self-host `-O2 -j 4` wall time | `11.41 s` | **`10.14 s`** | **`-1.27 s`** |
| Self-host `-O2 -j 1` wall time | `23.64 s` | **`23.23 s`** | **`-0.41 s`** |
| Self-host `-O2 -j 8` peak memory footprint | `492.9 MiB` | **`365.5 MiB`** (`383,222,528 B`) | **`-127.4 MiB`** (budget `<= 498.3 MiB`) |
| 4-way bootstrap SHA-256 (`S2 == S3 -j 8 == -j 4 == -j 1`) | N/A | `6f92b9077068191a969dfc6f056a1151565182500bf3bb0e6dbf6206bf3aacbf` | **4-way bit-exact** |

### Test Suites

| Test | Result | Evidence |
|---|---|---|
| `perl tools/check_noncanonical_vir_syntax.pl` | PASS | `2919` maintained Vir files canonical |
| `python3 tools/sync_virc.py --check` | PASS | `compiler/generated/virc.vri` identical to source modules |
| `./bin/vir-pass-check` | PASS | `0` errors across 5 architecture gates |
| `./run_tests.sh perf-hotspots` | PASS | All 10 hotspot gates incl. `VIRC-ISS-0155` `-j 1` vs `-j 4` parity |
| `./bin/module-resolver-test` | PASS | `20/20` passed |
| `./bin/vir-test --manifest tests/memory_contract/manifest.tsv ... -O2` | PASS | `150/150` passed |
| `./run_tests.sh 30` / `10` / `9` / `22` | PASS | `54/54`, `63/63`, `91/91`, `27/27` passed |
| `python3 tools/build_vir_lsp.py && ./run_tests.sh lsp-completion` | PASS | `vir-lsp 1.3.2` rebuilt; ALL LSP SUITES PASSED |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | PASS | `296/296` passed (`0` errors) |
| `python3 tools/build_viron.py && ./run_tests.sh viron-web` | PASS | `56/56` web, `3/3` archive, `9/9` lifecycle, POSIX child, process runner |

## 8. Acceptance Criteria

- [x] Repeatable function/counter-level profile of Pass 6 recorded (`PROF6` on `compiler/src/entry.vri`: `8,576` `FuncDef`s = `97.4%` of Pass 6, max single function `45 ms`).
- [x] Linked PLAN target (`<= 1,800 ms` at `-j 8`, 3-run median) exceeded: **`1,157.59 ms`** (`-61.8%`, `2.62x`).
- [x] Diagnostics, `sem_facts`, AST annotations, and emitted code identical: 4-way bootstrap bit-exact (`S2 == S3 -j 8 == -j 4 == -j 1`, SHA-256 `6f92b9077068191a969dfc6f056a1151565182500bf3bb0e6dbf6206bf3aacbf`) and all contract suites passing.
- [x] Regression gate registered in `./run_tests.sh perf-hotspots` (`tests/perf_contract/test_hotspots.sh`) verifying `-j 1` vs `-j 4` bit-exact binary and diagnostic JSON parity.
- [x] Self-host peak memory footprint `365.5 MiB` <= `498.3 MiB` ceiling.

## 9. Known Limitations

- Parallel Pass 6 activates on POSIX platforms (`macOS ARM64`, `Linux ARM64/x86_64/RISCV64`) when `fn_count >= 128`, `-j != 1`, and IDE facts capture (`g_ideFactsEnabled`) is disabled. Small files and LSP IDE sessions continue using the Phase 1 optimized serial path.
- Any single chunk exceeding `PASS6_PAR_CHUNK_CAP` (`2 MiB`) or encountering a worker failure falls back deterministically to serial execution in the parent process (zero hard limits).

## 10. Remaining Work

None for `VIRC-ISS-0155`. Future in-process multithreading across all compiler phases remains tracked separately under `VIRC-ISS-0131`.

## 11. Conclusion

`READY_FOR_CLOSE` — all acceptance criteria of `VIRC-ISS-0155` and exit criteria of `VIRC-PLN-0135` are satisfied with verified evidence.

## 12. Related Papers

- `VIRC-ISS-0155`
- `VIRC-PLN-0135`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-16 | compiler | Initial accepted verification and closure report for `VIRC-ISS-0155` / `VIRC-PLN-0135` (`virc 2026.2.76`). |
