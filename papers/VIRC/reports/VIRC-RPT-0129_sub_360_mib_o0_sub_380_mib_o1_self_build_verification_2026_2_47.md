---
id: "VIRC-RPT-0129"
type: "REPORT"
domain: "VIRC"
title: "Sub-360 MiB -O0 & Sub-380 MiB -O1 Self-Build Verification (2026.2.47)"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0109"
  reports: []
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

# VIRC-RPT-0129 — Sub-360 MiB -O0 & Sub-380 MiB -O1 Self-Build Verification (2026.2.47)

## 1. Executive Summary

Compiler version **`2026.2.47 (self-hosted)`** resolves all acceptance criteria of `VIRC-ISS-0130` and `VIRC-PLN-0109`, passes a clean 3-stage bit-exact `Stage-2 === Stage-3` fixpoint, rebuilds `./bin/vir-lsp` (`121/121 PASS`), and passes all regression suites with zero regressions:

| Metric (`compiler/generated/virc.vri`, `macos-arm64`) | `2026.2.46` Baseline | `2026.2.47` Verified | Budget (`VIRC-ISS-0130 §10`) | Delta |
|---|---|---|---|---|
| Semantic Passes 1–9 (`Compile time`) | `12.38 s` | **`5.07–5.21 s`** | — | **`2.44×` faster** |
| Self-build `-O0` peak memory footprint | `508.3 MiB` (`533,005,080 B`) | **`357.50 MiB`** (`374,866,592 B`) | `<= 360 MiB` | **`-150.8 MiB` (-29.7%)** |
| Self-build `-O0` wall time | `24.81 s` | **`16.91 s`** (`16.20 s` user) | `<= 18 s` | **`1.47×` faster** |
| Self-build `-O1` peak memory footprint | `530.3 MiB` (`556,106,544 B`) | **`377.50 MiB`** (`395,838,160 B`) | `<= 390 MiB` | **`-152.8 MiB` (-28.8%)** |
| Self-build `-O1` wall time | `50.80 s` | **`35.27 s`** (`34.11 s` user) | `<= 38 s` | **`1.44×` faster** |
| `entry.vri --check` (380 source files) | `13.41 s` (`0 errors`) | **`6.54 s`** (`0 errors`) | `0 errors` | **`2.05×` faster** |

## 2. Source Issues

- `VIRC-ISS-0130`

## 3. Source Plans

- `VIRC-PLN-0109`

## 4. Implementation Summary

1. **Streaming Arena Hygiene & Zero-Escape Discipline:** Switched per-function scratch vectors across `ast_to_mir/builder.vri`, `ast_to_mir/calls.vri`, `ast_to_mir/stmt_control/*`, `lir_lower.vri`, `regalloc/rewrite.vri`, `lir_to_mc/arm64.vri`, `lir_to_mc/common.vri`, and `mir/opt/{sccp,escape,context,verifier_common}.vri` to `avec_new_*_rt()` / `arena:` while keeping vectors that survive inner `arena:` blocks (`MirFunc.{blocks,def_uses,strings,string_buckets}`, `MirBlock.*`, `LirFunc.blocks`, `LirBlock.instrs`) in TLSF with deterministic per-function release (`virc_release_mir_func_vecs`, `mir_func_release_string_buckets`, `virc_release_lir_func_vecs`).
2. **Semantic Pass 3/4/6/8 Memory & Speed Acceleration:**
   - Wrapped `pass8_analyze_borrow` in its own `arena:`, switched Pass 8 `binding_key` and `pass8_str_slice` to bump-arena helpers, cached `"scope"`/`"this"`/`""`, and upgraded `pass8_hash_name_for_buckets` to power-of-two bitmasking with direct `fat_str_data`/`native_read_u8` reads.
   - Added O(1) dotted-global suffix index (`g_pass3_suffix_heads`/`g_pass3_suffix_next`) in Pass 3 and O(1) `pass3_lookup_global` updates in Pass 4.
   - Expanded Pass 6 bucket sizes (`256 -> 1024`, lazy `16384` scope buckets with bitmask hashing), added zero-escape `arena:` wrappers around scalar-returning compatibility helpers (`typecheck_is_array_type_str`, `typecheck_type_strings_compatible`, `typecheck_resolve_type_name`), and added fast header paths to `fat_str_len`/`fat_str_eq` plus empty-string caching in `fat_str_new`.
3. **God-File & Large-Function Decomposition (all new leaves `<= 535` lines):**
   - `compiler/src/ir/mc/mc_printer.vri` (`2,369 -> 278` lines) -> `mc_printer/{regs,inst_x86,inst_riscv,inst_arm64_hi,inst_arm64}.vri` (`309–535` lines).
   - `compiler/src/ir/mc/mc_printer/stubs_x86.vri` (`1,185 -> 17` lines) -> `stubs_x86_part{1,2,3}.vri` (`382–417` lines).
   - `compiler/src/lower/lir_codegen/intrinsics.vri` (`1,060 -> 99` lines) -> `intrinsics/{core,builtins,mem_io}.vri` (`293–391` lines).
   - `compiler/src/lower/lir_codegen_x86/emit_func.vri` (`935 -> 290` lines) -> `emit_func/{alu,vector}.vri` (`319–368` lines).
   - `compiler/src/lower/lir_codegen_wasm.vri` (`1,158 -> 288` lines) -> `lir_codegen_wasm/{validate,emit_vec,emit_intr}.vri` (`111–425` lines), also fixing an uninitialized outer `cname` declaration in the `LirOp.Call` arm.
   - `compiler/src/lower/ast_to_mir/expr.vri` (`1,797 -> 421` lines) -> `expr/{access,dict_core,dict_store,map_block}.vri` (`237–460` lines).

## 5. Changes by Component

### `compiler/src/rt/string_rt.vri`

- change: Added `fat_str_from_parts_arena`, `fat_str_slice_arena`, `sb_to_fat_str_arena`, cached empty-string handle in `fat_str_new`, and fast header paths in `fat_str_len` and `fat_str_eq`.
- reason: Eliminate per-slice TLSF churn and per-byte `fat_str_byte_at` overhead in hot semantic passes without raw struct offsets outside `rt/`.
- impact: Cuts semantic frontend time by `2.44×` and eliminates Pass 6/8 temporary string TLSF leaks.

### `compiler/src/semantic/{semantic,names/*,types/walk,typecheck/*,borrow/*}.vri`

- change: Pass 3 suffix index, Pass 4 O(1) global lookup, Pass 6 larger pow2 hash tables + zero-escape `arena:` compatibility helpers, Pass 8 `arena:` isolation + pow2 bitmask hash + arena `binding_key`.
- reason: Remove `10.5 s` O(N) semantic bottlenecks and `+87 MiB` Pass 6/8 retention while ensuring strings persisted to AST/symbol tables never dangle after `semantic_run`'s `arena:` exits.
- impact: Semantic Passes 1–9 drop from `12.38 s` to `5.07–5.21 s`; Pass 8 leaks eliminated cleanly.

### `compiler/src/ir/mir/*`, `compiler/src/lower/*`, `compiler/src/main/driver/pipeline/step_stream.vri`, `compiler/src/pipeline.vri`

- change: Switched pure scratch vectors to `avec_new_*_rt()`, added `mir_func_release_string_buckets`, and decomposed `mc_printer.vri`, `stubs_x86.vri`, `intrinsics.vri`, `emit_func.vri`, `lir_codegen_wasm.vri`, and `expr.vri` into 20 leaf modules registered across `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.
- reason: Eliminate streaming TLSF leaks while preserving non-streaming `-O2`/`-O3`/`--target wasm` arena safety, and eliminate super-linear backend/regalloc hotspots on `>800`-line functions.
- impact: `-O0` drops `-150.8 MiB` / `1.47×` faster; `-O1` drops `-152.8 MiB` / `1.44×` faster; all split files `<= 535` lines.

## 6. Deviations from Plan

No material deviations from the approved plan. During regression testing, two non-streaming (`-O3` / `--target wasm`) edge cases were detected and resolved before promotion:
1. `typecheck_unwrap_type_name` / `typecheck_extract_base_name` / `typecheck_extract_generic_or_array_elem` could persist returned strings beyond `semantic_run`'s `arena:`; resolved by keeping their public versions TLSF-backed and introducing zero-escape `arena:` helpers scoped strictly to scalar-returning predicates (`typecheck_is_array_type_str`, `typecheck_type_strings_compatible`, `typecheck_resolve_type_name`).
2. `MirFunc.strings` / `def_uses` / `string_buckets` survive inner `pipeline.vri` `arena:` blocks in non-streaming mode; resolved by keeping them TLSF-backed with deterministic per-function cleanup (`mir_func_release_string_buckets`), and declaring `var cname = 0` before the `if/else` in `lir_codegen_wasm.vri`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage bit-exact fixpoint (`2026.2.47`) | PASS | `Stage-2 === Stage-3` `RAW SHA-256 = 94d440e1f6c7f67543a5154a05dc346a536288e19a3c1a4bff5fc457bcd3b748`, `__TEXT,__text SHA-256 = c54ab20cac1a3daab07f8fa73cb691219b62c69ef283ff54403e53faba5e3aa7` (`6,483,948` bytes code) |
| Self-build `-O0` (`virc.vri`, `/usr/bin/time -l`) | PASS | `16.91 s` real (`16.20 s` user), `357.50 MiB` (`374,866,592 B`) peak footprint (`<= 18 s`, `<= 360 MiB`) |
| Self-build `-O1` (`virc.vri`, `/usr/bin/time -l`) | PASS | `35.27 s` real (`34.11 s` user), `377.50 MiB` (`395,838,160 B`) peak footprint (`<= 38 s`, `<= 390 MiB`) |
| `sync_virc.py --check` & `bump_virc_version.py --check` | PASS | Bundle & version metadata (`2026.2.47`, internal) synchronized |
| `tests/test_virc_version_policy.py` | PASS | `PASS: Vir compiler version policy (2026.2.47, internal)` |
| `tests/test_no_raw_struct_offsets.sh` | PASS | `0` unallowlisted `native_read_i64`/`native_write_i64` calls across `380` compiler source files |
| `tests/perf_contract/test_arena_and_codegen_perf.sh` | PASS | `-O0`/`-O1` arena parity PASS; `test_mc_roundtrip.vri -O0`: `codegen=11ms`, `total=3277ms` |
| `./bin/virc --sysroot . compiler/src/entry.vri --check` | PASS | `success=True`, `0 errors`, `6 warnings`, `6,540 ms` |
| `./bin/vir-lsp` rebuild + `./bin/vir-lsp-test` | PASS | `sha256: 125b7f26713894721f154cfb9553f4a093b3949b21dd89f6b481a9a917dfd9dc`, **`121/121 PASS`** |
| 5× `-O3` stress (`test_arm64_branch_relaxation.vri`) | PASS | `5/5` runs exited `0` |

### Regression

| Suite (`./run_tests.sh <group>`) | Result | Baseline (`2026.2.46`) |
|---|---|---|
| Group 1 | **`64/64 PASS`** | `64/64` |
| Group 3 | **`118/118 PASS`** | `118/118` |
| Group 4 | **`244/244 PASS`** | `244/244` |
| Group 9 | **`91/91 PASS`** | `91/91` |
| Group 13 | **`58/58 PASS`** | `58/58` |
| Group 15 | **`39/39 PASS`** | `39/39` |
| Group 27 | **`162/168 PASS`** | `162/168` (zero regressions) |

### Conformance

All 380 compiler source modules pass `entry.vri --check` (`0 errors`), `test_no_raw_struct_offsets.sh`, `test_backend_convergence_gates.sh`, `test_arena_and_codegen_perf.sh`, and `vir-lsp-test` (`121/121`).

## 8. Acceptance Criteria

- [x] Streaming TLSF leaks eliminated via `avec_new_*_rt` (preserving nested `arena:` invariants) and Pass 8 / Pass 6 scratch isolated cleanly in `arena:`.
- [x] Semantic Passes 3/4/6/8 and `fat_str_eq`/`fat_str_len` accelerated (`12.38 s -> 5.07–5.21 s`).
- [x] All 6 target god files (`mc_printer.vri`, `stubs_x86.vri`, `intrinsics.vri`, `emit_func.vri`, `lir_codegen_wasm.vri`, `expr.vri`) decomposed into cohesive `<= 535`-line leaf modules registered in `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.
- [x] Full `virc.vri` self-build meets tightened budgets: `-O0` `357.50 MiB` (`<= 360 MiB`) & `16.91 s` (`<= 18 s`); `-O1` `377.50 MiB` (`<= 390 MiB`) & `35.27 s` (`<= 38 s`).
- [x] Compiler bumped to `2026.2.47`, bit-exact 3-stage `Stage-2 === Stage-3` fixpoint verified, `./bin/virc` and `./bin/vir-lsp` promoted & ad-hoc codesigned, all suites/gates passed with zero regressions.

## 9. Known Limitations

- Remaining compiler files `> 1,000` lines outside `VIRC-ISS-0130`'s target set (e.g., `import_expander.vri`, `include_expander.vri`, `alloc_prelude.vri`) and deeper `-O1` algorithmic speedups (`< 25 s`) are out of scope for this wave and can be tracked in a future issue if further cuts are desired.
- Group 27 retains the same 6 pre-existing unrelated failures (`162/168`) as `2026.2.46`.

## 10. Remaining Work

None within `VIRC-ISS-0130`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0130`
- `VIRC-PLN-0109`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-01 | Final verification report for `2026.2.47` (`VIRC-ISS-0130` / `VIRC-PLN-0109`); accepted and ready for closure. |
