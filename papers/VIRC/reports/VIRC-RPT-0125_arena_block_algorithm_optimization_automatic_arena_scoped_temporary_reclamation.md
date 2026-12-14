---
id: "VIRC-RPT-0125"
type: "REPORT"
domain: "VIRC"
title: "Arena block algorithm optimization, automatic arena-scoped temporary reclamation, and O(1) compiler performance verification"
status: "ACCEPTED"
created: "2026-11-29"
updated: "2026-11-29"
owners:
  - "compiler"
components:
  - "runtime"
  - "lowering"
  - "optimizer"
  - "ir"
  - "backend"
  - "semantic"
  - "driver"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0123"
  plans:
    - "VIRC-PLN-0105"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory-leak"
  - "arena"
  - "algorithm"
  - "self-host"
  - "codegen"
---

# VIRC-RPT-0125 — Arena block algorithm optimization, automatic arena-scoped temporary reclamation, and O(1) compiler performance verification

## 1. Executive Summary

`VIRC-ISS-0123` is completely resolved and promoted to `./bin/virc 2026.2.43 (self-hosted)` with a **bit-exact `Stage-2 === Stage-3` full binary & Mach-O `__TEXT,__text` fixpoint** (`6,434,724` bytes code; raw SHA-256 `7ce2b1c65f6211d83382a4f666fc232badabb44c9188807f95d7654ca35f77c9`; `__TEXT` SHA-256 `e6bf5a27596b31894a4b9fbf1234be0a50c589fb02552249332e58df3f05e517`).

All performance, peak RAM footprint, arena-algorithm, and correctness targets in `VIRC-ISS-0123 §10` and `VIRC-PLN-0105 §13` are met with wide margins:

| Workload (`macos-arm64`) | `2026.2.42` Baseline | Promoted `2026.2.43` | Budget Target | Delta |
|---|---|---|---|---|
| `test_mc_roundtrip.vri -O0` `codegen` | `7.25 s` (`7,251 ms`) | **`0.18–0.23 s`** (`179–233 ms`) | `<= 1.0 s` | **31–40× faster** |
| `test_mc_roundtrip.vri -O0` total wall / peak RAM | `12.18–12.28 s` / `1.05 GiB` | **`4.81–4.88 s`** / **`561 MiB`** | `<= 5.0 s` | **2.5× faster**, **-48% RAM** |
| `virc.vri -O0` self-build wall | `120.38–126.60 s` | **`41.67 s`** (`39.31 s` chk) | `<= 60.0 s` | **~3.0× faster** |
| `virc.vri -O0` self-build peak footprint | `3.99 GiB` (`4,287,679,968 B`) | **`2.12 GiB`** (`2,273,298,424 B`) | `<= 2.50 GiB` | **-1.87 GiB (-47% RAM)** |
| `virc.vri -O1` self-build wall (Stage-2 / Stage-3) | `165.99–184.52 s` | **`86.59 s` / `89.30 s`** (`83.58 s` chk) | `<= 90.0 s` | **~2.0× faster** |
| `virc.vri -O1` self-build peak footprint | `4.51–4.59 GiB` (`4.84–4.93 GB`) | **`2.33 GiB`** (`2,501,544,120 B`) | `<= 2.75 GiB` | **-2.18 GiB (-48% RAM)** |

## 2. Source Issues

- `VIRC-ISS-0123`

## 3. Source Plans

- `VIRC-PLN-0105`

## 4. Implementation Summary

Executed all 5 phases of `VIRC-PLN-0105`:

1. **Phase 1 ($O(1)$ MC Symbol Verification & ARM64 Encoder Hash Tables):**
   - Replaced linear symbol pointer/string scans in `compiler/src/ir/mc/mc.vri` and `compiler/src/ir/mc/mc_verify.vri` with dynamically growable open-addressed hash tables (`mc_ptr_map_*`) using splitmix64 pointer hashing and `arena:` + `avec_new_zeroed_rt` for `x86_labels` deduplication.
   - Replaced all 4 $O(N^2)$ linear `rt_streq` scans in `compiler/src/backend/mc_encoder_arm64.vri` (ADRP fixups, BL direct calls, symbol propagation, deferred/intra-function branch labels) with FNV-1a open-addressed hash tables inside `arena:` scopes.
   - Fixed catastrophic hash collision in `mc_arm64_table_insert` / `mc_arm64_table_lookup` (`(scope_id * 2654435761) xor (label_id * 1099511628211)` instead of `label_id xor scope_id`), added `MCModule.is_relaxed` in `compiler/src/ir/mc/mc_module.vri` to eliminate duplicate `mc_arm64_relax_module` execution, made `new_insts` allocation lazy when relaxing, and freed `rt_offs`.

2. **Phase 2 (Optimized `arena:` Block Runtime, Promotion, Lowering & Escape Pass):**
   - Replaced $O(K)$ linear walk in `rt_is_arena_block` (`compiler/src/rt/alloc/mmap_core.vri`, `compiler/src/bootstrap/prelude/alloc_prelude.vri`) with **$O(1)$** alignment, bounds, header-flag, and next-block continuity checks, and added $O(1)$ `rt_ptr_in_bump_arena`.
   - Rewrote `rt_promote_graph` (`compiler/src/rt/alloc/promote.vri`, `alloc_prelude.vri`) as a zero-recursion **iterative reverse Cheney-BFS** scoped to the active sub-arena `[native_read_i64(rt_hdr, ABI_ACTIVE_MARK_OFFSET), arena_top)` (`ABI_ACTIVE_MARK_OFFSET = 32744`), and updated `emit_lir_rt_promote_stub` (`compiler/src/lower/lir_codegen/rt_stubs_base.vri`) to enforce the same sub-arena lower bound for standalone programs without `rt_alloc`.
   - Updated `MIR_MEM_MARK` / `MIR_MEM_RESET` lowering (`compiler/src/lower/lir_to_mc/{arm64,x86_64}.vri`, `compiler/src/lower/lir_codegen{,_x86}/intrinsics.vri`) to maintain `[base + ABI_ACTIVE_MARK_OFFSET]`.
   - Added scalar promotion elision (`is_arena_known_scalar_type`) in `compiler/src/lower/ast_to_mir/stmt_control/{arena_scan,async_arena,jumps,error}.vri` and fixed bare void `out` inside `arena:` (`jumps.vri:lower_stmt_return`) to emit deterministic inner-to-outer `MIR_MEM_RESET` unwinds.
   - Upgraded `compiler/src/ir/mir/opt/escape.vri` to use `arena:` + `avec_*`, a nested arena frame stack, $O(1)$ `promoted_flags` deduplication, empty `MARK`/`RESET` pair elision, and zero-copy fast path when unchanged.

3. **Phase 3 (Arena-Backed Scratch Containers & Zero-Manual-Free Compiler Pass Migration):**
   - Implemented `avec_new_rt`, `avec_new_cap_rt`, `avec_new_zeroed_rt`, `avec_new_filled_rt` in `compiler/src/rt/vec_rt.vri` with $O(1)$ `rt_ptr_in_bump_arena` detection in `vec_push_rt` and `vec_free_rt` (arena vectors grow in bump and require zero manual `vec_free_rt`).
   - Implemented `sb_new_arena` and arena-aware `sb_grow`/`sb_free` + zero-leak in-place `sb_append_int` in `compiler/src/rt/string_rt.vri` & `string_rt_prelude.vri`, fixing real `sb_free` UAF hazards in `import_expander.vri`, `cli_ui.vri`, and `type_syntax_contract.vri`.
   - Migrated compiler scratch containers into `arena: ... end` with `avec_*` / `sb_new_arena` (zero manual `free` inside migrated scopes) and in-place compaction (`vec_truncate_rt`) across:
     - MIR: `mir_cfg.vri`, `mir_ssa.vri`, `mir/opt/{dce,sccp,gvn,cfg,arc,escape,target,verifier,verifier_common}.vri` (plus plugged `inlining.vri` and `target.vri` TLSF leaks).
     - LIR: `lir_verifier.vri`, `lir_liveness.vri`, `lir_interference.vri`, `lir_regalloc_color.vri` (both linear scan and `lir_irc_round`, plus freeing intermediate spill-rewritten `LirFunc` vectors).
     - Semantic: `scope_tree.vri`, `symbol_table.vri`, `semantic.vri`, `sem_pass6_typecheck.vri`, `typecheck/{context,registry}.vri`, and Pass 8 Borrow (`borrow/{context,state,walk_func}.vri` — per-function `arena:` with `PASS8_INITIAL_BUCKETS = 32` and lazy map materialization, backed by TLSF `diagnostic_new_tlsf` in `diagnostic/context.vri`).
     - AST->MIR & Driver: fixed the ~758 MB `g_lower_binding_types` leak and per-function global-table copy in `lower/ast_to_mir/{context,func,builder}.vri`, freed `mir_func_def_uses` in `pipeline.vri`, and migrated `cli_ui.vri` & `main/driver/{banner,pipeline/step_{frontend,semantic,lower,backend}}.vri` to `arena: var sb = sb_new_arena() ... end`.

4. **Phase 4 (Profile-Driven Final RAM Cut — Immutable IR Operand Interning):**
   - Live footprint profiling showed a `+406 MB` backend spike driven by millions of redundant allocations of immutable `MCOperand` (96 B), `LirOperand` (64 B), and `MirOperand` (48 B) instances for `none`, registers, small immediates, low vregs, and labels/blocks.
   - Added TLSF singleton/intern caches in `compiler/src/ir/mc/mc.vri`, `compiler/src/ir/lir/lir.vri`, and `compiler/src/ir/mir/mir.vri`, cutting an additional **~580 MiB** off peak footprint across both `-O0` (`2.66 -> 2.12 GiB`) and `-O1` (`2.87 -> 2.33 GiB`).

5. **Phase 5 (Native Regression Gate, Version Bump `2026.2.43`, Fixpoint & Promotion):**
   - Added pure bash/awk regression gate `tests/perf_contract/test_arena_and_codegen_perf.sh` (zero Python) and registered it in `./run_tests.sh` Group 1.
   - Bumped compiler version to `2026.2.43` (`--bump-internal VIRC-ISS-0123 --official-baseline 2026.2`), verified bit-exact `Stage-2 === Stage-3` fixpoint starting from `./bin/virc 2026.2.42`, promoted & ad-hoc codesigned `./bin/virc` and rebuilt `./bin/vir-lsp`.

## 5. Changes by Component

### Runtime & Allocator (`compiler/src/rt/`, `compiler/src/bootstrap/prelude/`)
- `alloc/mmap_core.vri`, `alloc.vri`, `bootstrap/prelude/alloc_prelude.vri`: $O(1)$ `rt_is_arena_block` and `rt_ptr_in_bump_arena`.
- `alloc/promote.vri`, `bootstrap/prelude/alloc_prelude.vri`: iterative Cheney-BFS `rt_promote_graph` scoped to `[active_mark, arena_top)`.
- `vec_rt.vri`: `avec_new_rt`, `avec_new_cap_rt`, `avec_new_zeroed_rt`, `avec_new_filled_rt`, $O(1)$ arena-aware `vec_push_rt` & `vec_free_rt`.
- `string_rt.vri`, `bootstrap/prelude/string_rt_prelude.vri`: `sb_new_arena`, real TLSF/arena-aware `sb_grow` & `sb_free`, in-place `sb_append_int`.

### Arena Lowering, Codegen & Escape Analysis
- `lower/lir_to_mc/{arm64,x86_64}.vri`, `lower/lir_codegen{,_x86}/intrinsics.vri`, `lower/lir_codegen/rt_stubs_base.vri`: `[base + ABI_ACTIVE_MARK_OFFSET]` maintenance and sub-arena scoped inline ARM64 promote stub.
- `lower/ast_to_mir/stmt_control/{arena_scan,async_arena,jumps,error}.vri`: scalar promotion elision and bare void `out` arena reset.
- `ir/mir/opt/escape.vri`: nested arena frame stack, `arena:` + `avec_*`, $O(1)$ `promoted_flags`, empty `MARK`/`RESET` elision.

### IR, Optimizer, Backend, Semantic & Driver Passes
- `ir/mc/{mc,mc_module,mc_verify}.vri`, `backend/mc_encoder_arm64.vri`: $O(1)$ symbol/label hash tables, `MCModule.is_relaxed`, lazy relaxation copy, `rt_offs` cleanup, immutable `MCOperand` intern cache.
- `ir/mir/{mir,mir_cfg,mir_ssa}.vri`, `ir/mir/opt/{dce,sccp,gvn,cfg,arc,target,inlining,verifier,verifier_common}.vri`: `arena:` + `avec_*`, in-place compaction, immutable `MirOperand` intern cache.
- `ir/lir/{lir,lir_verifier,lir_liveness,lir_interference,lir_regalloc_color}.vri`: `arena:` + `avec_*` in verifier/liveness/interference/linear-scan/IRC, intermediate spill-rewrite vector cleanup, immutable `LirOperand` intern cache.
- `lower/ast_to_mir/{context,func,builder}.vri`, `pipeline.vri`: reusable binding/var tables eliminating ~758 MB leak, `mir_func_def_uses` reclamation.
- `semantic/{scope_tree,symbol_table,semantic,sem_pass6_typecheck}.vri`, `semantic/typecheck/{context,registry}.vri`, `semantic/borrow/{context,state,walk_func}.vri`, `diagnostic/context.vri`: bump-backed semantic tables, per-function Pass 8 `arena:` with 32-bucket lazy maps, TLSF `diagnostic_new_tlsf`.
- `cli/cli_ui.vri`, `main/import_expander.vri`, `main/driver/{banner,pipeline/step_{frontend,semantic,lower,backend}}.vri`, `tests/type_syntax_contract.vri`: `arena:` + `sb_new_arena` formatting and UAF cleanup.

### Regression Gate & Release Artifacts
- `tests/perf_contract/test_arena_and_codegen_perf.sh` & `run_tests.sh`: native bash/awk regression gate registered in Group 1.
- `compiler/version.json`, `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`, `bin/virc`, `bin/vir-lsp`: promoted `2026.2.43 (self-hosted)` and rebuilt `vir-lsp`.

## 6. Deviations from Plan

1. **Inner-to-outer `MIR_MEM_RESET` retained for MIR Memory Contract Verifier soundness:**
   - **Planned:** Coalesce multi-level nested `arena:` exits into a single `MIR_MEM_RESET`.
   - **Actual:** `compiler/src/ir/mir/opt/verifier.vri` validates every active `MIR_MEM_MARK(V_m)` independently along every path to `Return`; skipping inner `MIR_MEM_RESET` fails strict `E6001` contract verification. Retained deterministic inner-to-outer `MIR_MEM_RESET` unwinding (zero runtime cost since each reset is a single store) while fully fixing bare void `out` leaks and scalar promotion elision.
2. **Additional Phase 4 immutable IR operand interning (`mc.vri`, `lir.vri`, `mir.vri`):**
   - Added profile-driven TLSF intern caches for immutable `MCOperand`, `LirOperand`, and `MirOperand` singletons/small values, delivering an extra `~580 MiB` peak footprint reduction on top of `arena:` scratch migrations.

## 7. Verification

### 3-Stage Self-Host Bootstrap & Bit-Exact Fixpoint (`macos-arm64`)
- **Stage-1 (`-O1`, built by `./bin/virc 2026.2.42`):** `167.81 s` real, `4,929,654,696 B` (`4.59 GiB`) peak footprint, `6,428,692 B` code.
- **Stage-2 (`-O0`, built by Stage-1 `2026.2.43`):** **`41.67 s`** real, **`2,273,298,424 B` (`2.12 GiB`)** peak footprint, `5,744,884 B` code.
- **Stage-2 (`-O1`, built by Stage-1 `2026.2.43`):** **`86.59 s`** real, **`2,501,544,120 B` (`2.33 GiB`)** peak footprint, `6,434,724 B` code.
- **Stage-3 (`-O1`, built by Stage-2 `2026.2.43`):** **`89.30 s`** real, **`2,501,527,712 B` (`2.33 GiB`)** peak footprint, `6,434,724 B` code.
- **Bit-exact fixpoint:**
  - `Stage-2 raw SHA-256 === Stage-3 raw SHA-256` = `7ce2b1c65f6211d83382a4f666fc232badabb44c9188807f95d7654ca35f77c9`
  - `Stage-2 __TEXT SHA-256 === Stage-3 __TEXT SHA-256` = `e6bf5a27596b31894a4b9fbf1234be0a50c589fb02552249332e58df3f05e517`

### Tests & Conformance Suites (Promoted `./bin/virc 2026.2.43`)

| Test / Gate | Result | Evidence |
|---|---|---|
| `bash tests/perf_contract/test_arena_and_codegen_perf.sh` (registered in `./run_tests.sh 1`) | PASS | `-O0`/`-O1` arena algorithms (`5000 12502500 1`), `test_mc_roundtrip -O0`: `codegen=233ms`, `total=4877ms` |
| `bash tests/test_no_raw_struct_offsets.sh` (registered in `./run_tests.sh 3`) | PASS | `0 unallowlisted native_read_i64/native_write_i64 calls across 332 compiler source files` |
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules` |
| `python3 tools/bump_virc_version.py --check` & `tests/test_virc_version_policy.py` | PASS | `PASS: Vir compiler version policy (2026.2.43, internal)` |
| `./run_tests.sh 1` | PASS | `64/64 PASS (100%)` |
| `./run_tests.sh 3` | PASS | `118/118 PASS (100%)` |
| `./run_tests.sh 4` | PASS | `244/244 PASS (100%)` |
| `./run_tests.sh 9` | PASS | `91/91 PASS (100%)` |
| `./run_tests.sh 13` | PASS | `58/58 PASS (100%)` |
| `./run_tests.sh 15` | PASS | `39/39 PASS (100%)` (`FFI-008` PASS across ARM64 & x86-64) |
| `./run_tests.sh 27` | PASS (+4 over baseline) | `162/168 PASS` (`148/150 MEM-*` + `[PASS-CONTRACT] Performance scaling, arena throughput & native allocation structure`; improved from `158/168`) |
| `./bin/vir-lsp-test` (rebuilt `./bin/vir-lsp`, sha256 `d94cdc9ec5c37f8ef3867a2c3c4b04c57e285456b808568b6f1ef404bc5a1246`) | PASS | `ALL LSP SUITES PASSED (121 checks)` |

## 8. Acceptance Criteria

Mapping 1:1 with `VIRC-ISS-0123 §10`:

- [x] `arena:` block runtime & lowering algorithms optimized and verified: $O(1)$ `rt_is_arena_block`, sub-arena `[active_mark, bump_curr)` scoped `MIR_MEM_PROMOTE` (with scalar elision), iterative Cheney-BFS graph promotion, deterministic `MIR_MEM_RESET` on bare void `out`, and stack-based `escape.vri` with $O(1)$ deduplication and empty `MARK`/`RESET` elision.
- [x] Arena-scoped scratch containers (`avec_*` / `sb_new_arena` with $O(1)$ bump-arena detection in `vec_push_rt`/`vec_free_rt`) implemented and adopted inside `arena: ... end` across hot compiler scratch passes (`mir/opt/*`, `mir_cfg`, `mir_ssa`, `lir_*`, `mc_verify`, `mc_encoder_arm64`, `semantic/*`, `borrow/*`, `cli_ui`, driver), eliminating manual `vec_free_rt`/`sb_free` in migrated scopes and plugging TLSF leaks.
- [x] `mc_verify`, `mc_trusted_symbol_ptrs`, and `mc_encoder_arm64` use $O(1)$ hash tables, reducing `test_mc_roundtrip.vri -O0` `codegen` from `7.25 s` to `0.18–0.23 s` (`<= 1.0 s`) and total compile time to `4.81–4.88 s` (`<= 5.0 s`).
- [x] Full self-build of `compiler/generated/virc.vri` meets tightened `macos-arm64` budgets: `-O0` `41.67 s` (`<= 60 s`) / `2.12 GiB` (`<= 2.50 GiB`); `-O1` `86.59 s` / `89.30 s` (`<= 90 s`) / `2.33 GiB` (`<= 2.75 GiB`).
- [x] Native bash/awk regression gate `tests/perf_contract/test_arena_and_codegen_perf.sh` registered in `./run_tests.sh` Group 1 and passing.
- [x] Promoted `./bin/virc` (`2026.2.43`) verified bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` fixpoint, passed Groups `1, 3, 4, 9, 13, 15, 27` (`+4` improvement in Group 27, zero regressions), and rebuilt `./bin/vir-lsp` passed `./bin/vir-lsp-test` (`121/121 PASS`).

## 9. Known Limitations

- Non-macOS runtime execution (`linux-*`, `windows-*`) is unexercised directly on this `macos-arm64` host (structural parity verified via Group 3 & Group 15 gates).
- Group 27 retains 6 pre-existing unrelated failures (down from 10 in `VIRC-RPT-0124`).

## 10. Remaining Work

None within `VIRC-ISS-0123` scope.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0123`
- `VIRC-PLN-0105`
- `VIRC-RPT-0124`
- `VIRC-ISS-0109`
- `VIR-SPC-0005`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-29 | Published accepted verification report `VIRC-RPT-0125` for `VIRC-ISS-0123` on promoted `./bin/virc 2026.2.43 (self-hosted)`. |
