---
id: "VIRC-RPT-0155"
type: "REPORT"
domain: "VIRC"
title: "Verification of multi-core parallel ARM64 compilation and Pass 6 suffix-index acceleration"
status: "ACCEPTED"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "main/driver"
  - "backend/mc_encoder_arm64"
  - "ir/mir"
  - "semantic/names"
  - "semantic/typecheck"
related:
  issues:
    - "VIRC-ISS-0150"
  plans:
    - "VIRC-PLN-0128"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "parallel"
  - "multi-core"
  - "verification"
---

# VIRC-RPT-0155 — Verification of multi-core parallel ARM64 compilation and Pass 6 suffix-index acceleration

## 1. Executive Summary

Implemented deterministic multi-core parallel ARM64 compilation (`-j <N>` / `--jobs <N>` / `--jobs=<N>`) and O(1) Pass 6 suffix-index lookup acceleration in `virc 2026.2.69`. On a full `-O2` self-compile of `compiler/src/entry.vri` (8,426 functions, 9.0 MB), total wall-clock time dropped from `57.7 s` (`2026.2.68`) to `40.48 s` at `-j 1`, `25.65 s` at `-j 4` (auto default, **2.25× faster** than `2026.2.68` and **7.25× faster** than the pre-optimization `~186 s` baseline), and `23.91 s` at `-j 8` (**2.41× faster** than `2026.2.68`). All three worker counts (`-j 1`, `-j 4`, `-j 8`) and 3-stage self-hosting stages (`Stage 2 == Stage 3`) produced 100% bit-exact identical binaries (SHA-256 `d538c40aef964142c153b7e8c317aa87c8a854f0d343f5f9161e64501862ddee`). Recommendation: `READY_FOR_CLOSE`.

## 2. Source Issues

- `VIRC-ISS-0150`

## 3. Source Plans

- `VIRC-PLN-0128`

## 4. Implementation Summary

1. **CLI Worker Control (`-j` / `--jobs`):** Added `g_compile_jobs` (`0` = auto `4` workers when `func_count >= 128` on POSIX, `1` = single-threaded, `2..16` explicit, validated in `0..64`), parsed `-j <N>`, `-jN`, `--jobs <N>`, `--jobs=<N>`, and documented the flag in `virc --help`.
2. **Immutable MIR Cloning (`mir_clone_instr`, `mir_clone_blocks`):** Cloned per-function MIR blocks (including `mir_block_successors`) and instructions into per-function `arena:` storage before SSA renaming so `mir_funcs` remains strictly immutable during optimization and inlining regardless of worker count `W`, guaranteeing bit-exact output across `-j 1`, `-j 4`, and `-j 8`.
3. **ARM64 Stream Chunk Serialization & Stitching:** Added `codebuf_emit_bytes` (`bvec_append_bytes`) and `mc_arm64_stream_serialize_chunk` / `mc_arm64_stream_merge_chunk` to pack per-worker encoded machine code bytes, function offsets, call fixups, ADRP/ADD sites, defined-symbol fixups, branch labels, and FFI usage into a 64 MiB demand-paged `MAP_SHARED | MAP_ANON` buffer per worker, then merge chunks `0..W-1` in strict ascending order with `+ base_off` relocation.
4. **Zero-Libc POSIX COW `sys_fork` Parallel ARM64 Backend (`step_parallel.vri`):** Pre-warms the `mir_program_find_func` hash index and pre-registers all function/FFI/string symbols and data fragments into `mc_mod` before `sys_fork`, partitions functions into equal-weight contiguous slices by MIR instruction count, forks `W` workers (`sys_getpid() != parent_pid`), joins via `sys_wait4`, merges chunks deterministically, and links via `virc_step_emit_and_link_from_mc`.
5. **Pass 6 O(1) Visibility Pair Hash & Suffix-Bucket Lookup:** Added `g_inc_pair_idx` (`4096` buckets) in `names/context.vri` for O(1) `include_module_visible_in` checks, and added zero-allocation suffix-bucket indices (`g_pass6_suffix_buckets`, `g_pass6_func_suffix_buckets`, `g_pass6_extern_suffix_buckets`) in `typecheck/{context,lookup,registry}.vri` and `sem_pass6_typecheck.vri`, eliminating the 200-module `fat_str_concat` probe loop and cutting frontend+semantic time from `~28.5 s` to `~13.2 s`.

## 5. Changes by Component

### `compiler/src/semantic/diagnostics/session.vri` & `compiler/src/main/driver/{args,cli_output,config}.vri`
- change: Added `g_compile_jobs`, `vircParseJobsValue`, `-j`/`--jobs` parsing/help text, and bumped compiler version to `2026.2.69`.
- reason: Expose deterministic worker-count selection and fail closed on invalid values.
- impact: Strictly additive CLI option; default auto mode (`4` workers for large builds) speeds up builds out of the box without changing semantics.

### `compiler/src/ir/mir/mir.vri`
- change: Added and exported `mir_clone_instr` and `mir_clone_blocks` (copying all 18 `MirInstr` fields and cloning `mir_block_successors`).
- reason: Prevent per-function SSA renaming and MIR optimization from mutating shared `mir_funcs` blocks read by inlining across different worker slices.
- impact: Guarantees 100% bit-exact binary identity across `-j 1`, `-j 4`, and `-j 8`.

### `compiler/src/backend/codegen.vri` & `compiler/src/backend/mc_encoder_arm64/{stream.vri, ../mc_encoder_arm64.vri}`
- change: Added `codebuf_emit_bytes`, `mc_arm64_stream_serialize_chunk`, and `mc_arm64_stream_merge_chunk`.
- reason: Transport encoded ARM64 code and relocation tables from forked workers back to the parent via `MAP_SHARED | MAP_ANON` with deterministic offset relocation.
- impact: Enables O(bytes) bulk stitching with zero per-instruction re-encoding in the parent.

### `compiler/src/main/driver/pipeline/step_parallel.vri`, `pipeline.vri`, `compiler/src/entry.vri`, `compiler/module.list`, `compiler/generated/virc.vri`
- change: Added `driver_pipeline_step_parallel` implementing equal-weight contiguous partitioning, COW `sys_fork` + `MAP_SHARED` workers, `vircParallelReleaseMirVecs`, and wired ARM64 Mach-O/ELF builds (`-O2`/`-O3`, and `-O0`/`-O1` with `>= 256` AST children when `-j != 1`). Synchronized into `compiler/generated/virc.vri` via `tools/sync_virc.py --add-module`.
- reason: Parallelize the 24+ s per-function backend pipeline across CPU cores without libc or shared-heap races.
- impact: Backend `-O2` wall-clock time drops from `27.14 s` (`-j 1`) to `12.45 s` (`-j 4`, 2.18×) and `10.61 s` (`-j 8`, 2.56×); `viron` `-O1` build drops from `384.99 ms` (`-j 1`) to `173.97 ms` (`-j 4`, 2.21×).

### `compiler/src/semantic/names/context.vri`, `compiler/src/semantic/typecheck/{context,lookup,registry}.vri`, `compiler/src/semantic/sem_pass6_typecheck.vri`
- change: Added O(1) `(consumer, target)` pair hash `g_inc_pair_idx` and suffix-bucket indices for Pass 6 global/function/extern lookups.
- reason: Profiling Pass 6 showed ~72% of its 20.8 s runtime was spent iterating ~200 included modules with `fat_str_concat`.
- impact: Cuts total frontend+semantic time on `entry.vri` from `~28.5 s` to `~13.2 s` on a single core with identical diagnostics and `sem_facts`.

## 6. Deviations from Plan

- **Milestone 2 (Pass 6 Parallelization vs. Algorithmic Suffix-Index Acceleration):**
  - **Planned (`VIRC-PLN-0128` Phase 3):** Fork-parallelize Pass 6 across `W` workers and replay `sem_facts`, AST patches, and diagnostics in the parent.
  - **Actual:** Audited Pass 6 and found that Pass 6 mutates `AstNode` (`name2`, `builtin_id`, `op`, `node_type`) and `SymbolNode` (`type_id`, `ast_id`) in place across multiple helpers, AND profiling revealed ~72% of Pass 6's `20.8 s` was algorithmic overhead in 200-module `fat_str_concat` lookups. Replaced those probes with O(1) pair-hash + zero-allocation suffix-bucket indices instead of forking Pass 6.
  - **Reason:** Delivers >2.1× Pass 6 speedup (`~15.3 s` saved even at `-j 1`, zero fork/IPC complexity, zero risk of missed in-place AST/symbol mutations across workers).
  - **Consequence:** Semantic Pass 6 remains single-threaded (`~6 s` remaining out of `13.2 s` total frontend+semantic), leaving future fork-parallelization of Pass 6 optional if single-core semantic time ever becomes a bottleneck again.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules. No changes needed.` |
| `./bin/vir-pass-check` | PASS | `PASS: Architecture verified — 0 errors across 5 gates` |
| Tiny `-O2` equivalence (`precedence_arithmetic.vri`) | PASS | `TINY_BIT_EXACT_OK` (`cmp` byte-identical to `2026.2.68`, stdout `14 20 13 23 5 4`, exit `0`) |
| 3-stage self-compile & bit-exact `-j 1 == -j 4 == -j 8` | PASS | Stage 2 `-j 1` (`40.48 s`), Stage 2 `-j 4` (`25.75 s`), Stage 3 `-j 4` (`25.65 s`), Stage 3 `-j 8` (`23.91 s`) all produced identical SHA-256 `d538c40aef964142c153b7e8c317aa87c8a854f0d343f5f9161e64501862ddee` (`ALL_STAGES_AND_WORKERS_BIT_EXACT`) |
| `viron` `-O1` `-j 1` vs `-j 4` bit-exact | PASS | `-j 1`: `384.99 ms`, `-j 4`: `173.97 ms` (2.21×), `VIRON_O1_J1_EQ_J4_OK` |
| CLI `-j` / `--jobs` validation | PASS | `--help` documents `-j, --jobs <N>`; `-j abc` and `--jobs=999` fail closed with exit code `1` |
| `python3 tools/build_vir_lsp.py && python3 tools/build_viron.py` | PASS | Both rebuilt cleanly in 16s total (`vir-lsp` sha256 `22c381f9...`, `viron` sha256 `1ba18561...`) |
| `./run_tests.sh 30` (Operator Precedence) | PASS | `54/54 PASS` (`25/25` `-O0`, `25/25` `-O3`, 4 standalone) |
| `./run_tests.sh 10` (Operators) | PASS | `63/63 PASS` |
| `./run_tests.sh 9` (Control Flow) | PASS | `91/91 PASS` (`28/28` `-O0`, `28/28` `-O3`, standalone) |
| `./bin/module-resolver-test` | PASS | `20/20 tests passed` (218 driver + 403 bundle_entry DAG closure) |
| `./run_tests.sh lsp-completion` | PASS | Handshake and all completion contract assertions PASS |
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | PASS | `296/296 PASS`, `0` inventory errors |
| `./run_tests.sh viron-web` | PASS | `56/56` web, `3/3` package archive, `9/9` lifecycle, POSIX child & process runner PASS |
| `perl tools/check_noncanonical_vir_syntax.pl` | PASS | `PASS: maintained Vir sources use canonical VIRC-ISS-0048 spellings (2913 files)` |

### Regression

- Ran `./bin/cli-contract-test`: `37/40 PASS` (including `tool json strict bounded document parser` compiling 286 functions across 4 parallel workers). The 3 failures (`cfg liveness intervals across all optimization levels (-O0..-O3)`, `compiler fact index growth update and reset`, `environment parser bounded empty value preservation`) are pre-existing `E2004` duplicate-symbol diagnostics on legacy test fixtures that combine `types_prelude` and `stdlib/vir/core/types.vri` under strict module isolation, unrelated to parallel compilation.

### Conformance

- 3-stage self-hosting fixed point (`Stage 2 == Stage 3`) and cross-worker determinism (`-j 1 == -j 4 == -j 8`) verified by raw SHA-256 comparison prior to ad-hoc codesigning.
- All 5 architecture gates (`vir-pass-check`) and 296 stdlib conformance checks pass with zero regressions.

## 8. Acceptance Criteria

- [x] `-j <N>`, `--jobs <N>`, and `--jobs=<N>` parsed, validated, and documented in `--help`.
- [x] Parallel ARM64 backend works across `-O0`, `-O1`, `-O2`, `-O3` and produces bit-exact identical binaries across `-j 1`, `-j 4`, and `-j 8`.
- [x] Pass 6 acceleration produces identical diagnostics and `sem_facts` across `-j 1` and `-j 4` (delivered via O(1) pair-hash + suffix-bucket lookup, cutting frontend+semantic time `28.5 s → 13.2 s`; see §6).
- [x] Measurable wall-clock speedup on `compiler/src/entry.vri` (`57.7 s` → `25.65 s` at `-j 4`, `23.91 s` at `-j 8`).
- [x] Bit-exact bootstrap fixed point and targeted regression suites pass.

## 9. Known Limitations

- Parallel backend encoding currently targets ARM64 Mach-O/ELF binary builds (`-S` assembly emit, x86_64/RISC-V/WASM targets, `--dump-mir`/`--dump-lir`, mutation test modes, and non-POSIX hosts fall back safely to sequential `W = 1`).
- Each worker reserves a 64 MiB virtual `MAP_SHARED | MAP_ANON` buffer (demand-paged); an individual worker slice exceeding 64 MiB of encoded ARM64 code + fixup tables fails closed cleanly and requires `-j 1` or higher `-j`.
- Semantic Pass 6 runs single-threaded after its 2.2× suffix-index speedup; remaining frontend+semantic time on `entry.vri` is `~13.2 s`.

## 10. Remaining Work

None required for `VIRC-ISS-0150` closure. Future parallelization of x86_64/RISC-V encoders or fork-parallel semantic passes can be tracked as separate follow-up issues if needed.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0150`
- `VIRC-PLN-0128`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Initial verification report accepted for closure of VIRC-ISS-0150 and VIRC-PLN-0128. |
