---
id: "VIRC-PLN-0109"
type: "PLAN"
domain: "VIRC"
title: "Sub-350 MiB and Sub-30s (-O1) Self-Build via Streaming Arena Hygiene, Pass 3/4/6/8 Acceleration, and Modular God-File Decomposition (2026.2.47)"
status: "COMPLETED"
created: "2026-12-01"
updated: "2026-12-01"
owners:
  - "compiler"
components:
  - "runtime"
  - "semantic"
  - "lowering"
  - "ir"
  - "backend"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0130"
  plans: []
  reports:
    - "VIRC-RPT-0129"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory"
  - "arena"
  - "semantic"
  - "modularization"
  - "self-host"
---

# VIRC-PLN-0109 — Sub-350 MiB and Sub-30s (-O1) Self-Build via Streaming Arena Hygiene, Pass 3/4/6/8 Acceleration, and Modular God-File Decomposition (2026.2.47)

## 1. Objective

Resolve `VIRC-ISS-0130` by cutting `compiler/generated/virc.vri` self-build peak RAM from `508 MiB` (`-O0`) / `530 MiB` (`-O1`) down to **`<= 360 MiB` (`-O0`) / `<= 390 MiB` (`-O1`)**, cutting wall time from `24.8 s` / `50.8 s` down to **`<= 18 s` / `<= 38 s`**, and decomposing remaining `>1,000`-line god files and `>800`-line functions into cohesive `<= 750`-line modules.

## 2. Source Issues

- `VIRC-ISS-0130`

## 3. Scope

### In Scope
- **Phase 1 (Streaming & Semantic Arena Hygiene):** Make `vec_free_rt` arena-safe in `vec_rt.vri`; switch per-function scratch vectors in `ast_to_mir/builder.vri`, `mir_ssa.vri`, `mir/opt/*`, `lir_liveness.vri`, `lir_interference.vri`, `lir_regalloc_color.vri`, `lir/regalloc/linear_scan.vri`, and `lir_to_mc/arm64.vri` to `avec_new_*_rt`; nest `arena: ... end` around Pass 6 and Pass 8 in `semantic.vri` and per-function borrow analysis in `borrow/walk_func.vri`.
- **Phase 2 (Semantic Pass 3/4/6/8 & `-O1` Acceleration):** Replace `O(N)` global scans in `pass4_update_symbol_type`, `pass4_update_func_return`, `pass4_update_func_ast` with O(1) `pass3_lookup_global`; index dotted global symbols in `pass3_build_global_index` so hash misses never scan all ~5,000 globals; accelerate hot lookups in Pass 6, Pass 8, and `-O1` `mir_opt`/`lir_regalloc_color`.
- **Phase 3 (Modular God-File Decomposition):** Split remaining `>1,000`-line god files / `>800`-line functions (`mc_printer.vri`, `mc_printer/stubs_x86.vri`, `lir_codegen_wasm.vri`, `lir_codegen/intrinsics.vri`, `lir_codegen_x86/emit_func.vri`, `ast_to_mir/expr.vri`) into cohesive `<= 750`-line leaf modules registered in `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.
- **Phase 4 (Bootstrap, Verification & Closure):** Bump to `2026.2.47`, clean 3-stage bit-exact fixpoint from `2026.2.46`, promote `./bin/virc` + `./bin/vir-lsp` (`121/121`), run test groups `1, 3, 4, 9, 13, 15, 27` + all perf/offset/version gates, publish accepted `VIRC-RPT-0129`, and close `VIRC-ISS-0130`.

### Out of Scope
- Changing Vir surface syntax or external binary/LSP ABI.

## 4. Current Architecture

- Streaming per-function `arena:` misses ~130 MiB of TLSF scratch vectors allocated via `vec_new_*_rt()`.
- Pass 6 and Pass 8 stack ~87 MiB of bump allocations in one outer `semantic_run` arena.
- Pass 3 and Pass 4 perform `O(N)` scans over ~5,000 global symbols, contributing `4.36 s` of the `10.51 s` semantic phase.
- Several `1,000–2,369`-line files still dominate backend compilation time.

## 5. Proposed Architecture

- All per-function lowering/IR/regalloc scratch vectors allocate inside the active `arena:` via `avec_new_*_rt()`, automatically reclaimed on every function boundary; vectors that outlive inner `arena:` blocks (`MirFunc.{blocks,def_uses,strings,string_buckets}`, `MirBlock.*`, `LirFunc.blocks`, `LirBlock.instrs`) remain TLSF-backed with deterministic per-function release.
- Pass 8 and zero-escape Pass 6 scalar compatibility helpers reclaim temporary state via nested `arena: ... end`.
- Pass 3 and Pass 4 resolve globals in O(1) via hash/dotted-suffix indexes.
- Every split compiler module stays `<= 750` lines and every hot backend/lowering function stays compact.

## 6. Design Decisions

- Keep persistent AST/symbol/IR vectors TLSF-backed with explicit per-function cleanup (`mir_func_release_string_buckets`, `virc_release_mir_func_vecs`, `virc_release_lir_func_vecs`) while isolating pure scratch allocations in `arena:`.
- Keep all raw pointer/header fast paths confined to `compiler/src/rt/string_rt.vri` so `test_no_raw_struct_offsets.sh` remains `0` violations.

## 6. Implementation Plan

1. **WBS-1:** Forensic pinpoint & `vec_rt.vri` arena-safe `vec_free_rt` + streaming/semantic arena hygiene.
2. **WBS-2:** Pass 3 dotted index, Pass 4 O(1) global updates, Pass 6/8 & `string_rt.vri` hotspot acceleration.
3. **WBS-3:** Decompose remaining god files (`mc_printer`, `stubs_x86`, `lir_codegen_wasm`, `lir_codegen/intrinsics`, `lir_codegen_x86/emit_func`, `ast_to_mir/expr`) into leaf modules registered in `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.
4. **WBS-4:** Version bump `2026.2.47`, 3-stage bit-exact fixpoint, promotion, LSP & suites, `VIRC-RPT-0129`, closure.

## 7. Compatibility

- Full source, CLI, binary ABI, and LSP protocol compatibility preserved; no surface language or public stdlib breaking changes.

## 8. Migration

- No user migration required; compiler internal module splits are transparently synchronized into `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.

## 9. Validation Plan

- Clean 3-stage bit-exact `Stage-2 === Stage-3` raw + `__TEXT,__text` fixpoint starting from `./bin/virc 2026.2.46`.
- `/usr/bin/time -l` on `compiler/generated/virc.vri -O0` and `-O1`.
- `./bin/virc --sysroot . compiler/src/entry.vri --check`, `test_no_raw_struct_offsets.sh`, `test_arena_and_codegen_perf.sh`, `test_virc_version_policy.py`, `sync_virc.py --check`.
- Rebuild & codesign `./bin/vir-lsp` -> `./bin/vir-lsp-test` (`121/121 PASS`).
- `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27` (zero regressions).

## 10. Risks

| Risk | Mitigation |
|---|---|
| Moving a vector that outlives an `arena:` to `avec_new_rt` | Audit every global/returned vector; keep vectors surviving inner `arena:` blocks in TLSF with deterministic cleanup; verify with non-streaming `-O2`/`-O3`/`--target wasm` tests and 3-stage fixpoint. |
| Calling `vec_free_rt` on an `avec` | Guard `vec_free_rt` with `rt_ptr_in_bump_arena(base) == 0` in `vec_rt.vri`. |
| Splitting large `if/eif` chains | Verify every split with `./bin/virc --sysroot . compiler/src/entry.vri --check` and inspect outer variable scoping / `skip`/`break`/`out` escapes. |

## 11. Rollback Strategy

- Never overwrite `./bin/virc` until bit-exact 3-stage `Stage-2 === Stage-3` fixpoint passes; keep `./bin/virc 2026.2.46` intact as seed throughout development.

## 12. Exit Criteria

Matches `VIRC-ISS-0130 §11`: `-O0 <= 360 MiB & <= 18 s`, `-O1 <= 390 MiB & <= 38 s`, decomposed god files `<= 750` lines each, bit-exact `2026.2.47` fixpoint, `121/121` LSP, zero test regressions, accepted `VIRC-RPT-0129`, and `./paper validate` clean (`0 errors`).

## 12. Related Papers

- `VIRC-ISS-0130`
- `VIRC-RPT-0129`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-01 | Approved initial plan for `VIRC-ISS-0130`. |
| 2026-12-01 | Completed and verified in `VIRC-RPT-0129` (`2026.2.47`). |
