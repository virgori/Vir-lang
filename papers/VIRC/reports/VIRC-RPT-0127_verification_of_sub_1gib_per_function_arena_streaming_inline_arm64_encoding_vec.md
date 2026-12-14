---
id: "VIRC-RPT-0127"
type: "REPORT"
domain: "VIRC"
title: "Verification of sub-1GiB per-function arena streaming, inline ARM64 encoding, VEC_INIT_CAP=4, pruned spans, and 4 god-file modular splits (virc 2026.2.45)"
status: "ACCEPTED"
created: "2026-11-29"
updated: "2026-11-29"
owners:
  - "compiler"
components:
  - "runtime"
  - "frontend"
  - "ir"
  - "lowering"
  - "backend"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0128"
  plans:
    - "VIRC-PLN-0107"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory"
  - "arena"
  - "streaming"
  - "modularization"
  - "self-host"
---

# VIRC-RPT-0127 — Verification of sub-1GiB per-function arena streaming, inline ARM64 encoding, VEC_INIT_CAP=4, pruned spans, and 4 god-file modular splits (virc 2026.2.45)

## 1. Executive Summary

`VIRC-ISS-0128` / `VIRC-PLN-0107` are fully implemented, modularized with zero god files across all touched subsystems, promoted as `./bin/virc 2026.2.45 (self-hosted)` + rebuilt `./bin/vir-lsp`, and verified across all performance, fixpoint, LSP, module-resolver, and regression gates.

Full self-build of `compiler/generated/virc.vri` (`5.38 MB`, `972,916` tokens, `3,480+` functions) on `macos-arm64` now runs **sub-800 MiB** at BOTH `-O0` and `-O1`, and is **nearly 2× faster** than pre-0123:
- **`-O0`**: **`32.91 s`** (`<= 40 s`) and **`760.9 MiB` (`0.743 GiB`, `797,852,656 B`)** (`<= 0.95 GiB`; `-44.1%` vs `2026.2.44`, **`-81.4%` vs pre-0123 `3.99 GiB`**).
- **`-O1`**: **`67.76 s`** (`<= 85 s`) and **`782.1 MiB` (`0.764 GiB`, `820,102,104 B`)** (`<= 1.05 GiB`; `-50.3%` vs `2026.2.44`, **`-83.1%` vs pre-0123 `4.51 GiB`**).
- **God-file modularization bonus**: splitting `mc_encoder_arm64.vri` (`2,250 → 6 files`), `lir_to_mc/arm64.vri` (`2,280 → 6 files`), `lir_regalloc_color.vri` (`1,471 → 4 files`), and `step_backend.vri` (`1,111 → 2 files`) eliminated every god file (`<= 705` lines/file) and additionally shaved **`4.5 s`** off `-O0` and **`13.0 s`** off `-O1` by breaking up the monolithic 1,800-line `lir_func_to_mc_arm64` function.

## 2. Source Issues

- `VIRC-ISS-0128`

## 3. Source Plans

- `VIRC-PLN-0107`

## 4. Implementation Summary

1. **Compact Initial Vector Capacity (`compiler/src/rt/vec_rt.vri`):**
   - Lowered `VEC_INIT_CAP` from `16` (`144 B` payload) to `4` (`48 B` payload), cutting small AST/CFG/MIR/LIR/semantic vectors by `3×`.
   - Pre-sized `mc_inst_buf_new()` (`compiler/src/lower/lir_to_mc/common.vri`) to `vec_new_cap_rt(64)` to avoid unnecessary doublings on per-function instruction streams.
2. **Single-Pass Pruned Token Spans (`compiler/src/frontend/lexer/tokens.vri`):**
   - Removed duplicate eager `sm_add_span` from `token_new`; `token_update_span` now allocates `SourceSpan` once in `tokenize_finalize` and skips non-origin syntax delimiters (`Newline`, `Eof`, `,`, `)`, `]`, `}`, `;`, `.`, `=`, `end`, `loop`), cutting lex time by ~30% while preserving 100% diagnostic and `vir-lsp` fidelity.
3. **Per-Function `arena: ... end` Streaming + Inline ARM64 Relax/Verify/Encode (`mc.vri`, `mir.vri`, `lir.vri`, `ast_to_mir.vri`, `mc_encoder_arm64/*`, `step_stream.vri`, `driver/pipeline.vri`):**
   - Expanded MIR & LIR operand caches (`vreg: 512 → 8192`, `imm: -64..1023`, `block/label: 256 → 2048`) and freed `MirPhi` after each function.
   - Added TLSF/bump toggle (`mc_set_bump_mode`) on `MCInst` and cache-miss `MCOperand`, plus per-function streaming API (`mc_arm64_stream_begin`, `mc_arm64_stream_encode_func`, `mc_arm64_stream_finish`) sharing `mc_arm64_finalize_encoded_module` with `mc_encode_module_arm64`.
   - Streamed every function `fid = 0..N-1` at `-O0` and `-O1` inside its own `arena: ... end` (`AST -> MIR -> CFG/Dom/SSA -> (-O1 Opt) -> LIR -> RegAlloc -> MC -> Relax -> Verify -> ARM64 Binary Encode`), reclaiming 100% of per-function MIR/SSA/Opt/LIR/MCInst/MCOperand bump memory before starting function `fid + 1`.
4. **God-File Modularization (4 monoliths → 18 focused modules, all `<= 705` lines):**
   - `compiler/src/backend/mc_encoder_arm64.vri` (`2,250 → 202` lines) + `mc_encoder_arm64/{inst,relax,runtime_map,finalize,stream}.vri` (`546 / 482 / 155 / 705 / 233` lines).
   - `compiler/src/lower/lir_to_mc/arm64.vri` (`2,280 → 592` lines) + `arm64/{helpers,vector,alu_mem,intrinsics_builtin,intrinsics_core}.vri` (`148 / 342 / 423 / 260 / 595` lines).
   - `compiler/src/ir/lir/lir_regalloc_color.vri` (`1,471 → 650` lines) + `regalloc/{rewrite,irc_helpers,linear_scan}.vri` (`315 / 305 / 245` lines).
   - `compiler/src/main/driver/pipeline/step_backend.vri` (`1,111 → 540` lines) + `step_stream.vri` (`575` lines).
   - Registered all 14 new leaf modules in `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.

## 5. Changes by Component

### `compiler/src/rt/vec_rt.vri`, `compiler/src/frontend/lexer/tokens.vri`
- change: `VEC_INIT_CAP = 4`, single-pass pruned `SourceSpan`.
- reason: Eliminate 3× small-vector over-allocation and ~435k redundant delimiter spans.
- impact: Post-parse RSS dropped `493.6 → 440.7 MB`; lex latency dropped `666 → 460 ms`.

### `compiler/src/ir/{mir/mir,lir/lir,mc/mc}.vri`
- change: Expanded MIR/LIR operand caches to `8192` vregs / `2048` blocks / `-64..1023` imms; added `mc_set_bump_mode`.
- reason: Eliminate TLSF operand cache-miss leaks across 3,480 functions and allow bump-reclaimed `MCInst`/`MCOperand` during inline ARM64 encode streaming.
- impact: Eliminated ~350+ MiB of cross-function TLSF operand & `MCInst` retention.

### `compiler/src/backend/mc_encoder_arm64*`, `compiler/src/main/driver/pipeline/{step_stream,step_backend}.vri`, `compiler/src/main/driver/pipeline.vri`, `compiler/src/lower/ast_to_mir.vri`
- change: Per-function `arena: ... end` streaming (`-O0` & `-O1`) with inline ARM64 relax+verify+encode; split `mc_encoder_arm64.vri` and `step_backend.vri`.
- reason: Reclaim all per-function MIR/SSA/Opt/LIR/MC bump allocations automatically after each function and eliminate god files.
- impact: Self-build peak RAM dropped to `760.9 MiB` (`-O0`) and `782.1 MiB` (`-O1`).

### `compiler/src/lower/lir_to_mc/arm64*`, `compiler/src/ir/lir/{lir_regalloc_color,regalloc/*}.vri`
- change: Decomposed `arm64.vri` (`2,280 → 6 files`) and `lir_regalloc_color.vri` (`1,471 → 4 files`).
- reason: Eliminate god files and break up the 1,800-line `lir_func_to_mc_arm64` function.
- impact: Self-build compile time dropped `-4.5 s` (`-O0`: `37.37 → 32.91 s`) and `-13.0 s` (`-O1`: `80.76 → 67.76 s`).

## 6. Deviations from Plan

- Extended scope beyond `VIRC-PLN-0107`'s original RAM target to also stream inline ARM64 relax+verify+encode per function (cutting another ~300 MiB below the `0.95 / 1.05 GiB` budgets) and decompose 4 god files (`mc_encoder_arm64.vri`, `lir_to_mc/arm64.vri`, `lir_regalloc_color.vri`, `step_backend.vri`) into 18 cohesive modules (`<= 705` lines each).

## 7. Verification

### Benchmark & Peak RAM Progression (`macos-arm64`, `compiler/generated/virc.vri`)

| Metric | Pre-0123 (`2026.2.42`) | `ISS-0123` (`2026.2.43`) | `ISS-0124` (`2026.2.44`) | `ISS-0128` (`2026.2.45`) | Budget (`ISS-0128`) | Cumulative vs `2026.2.42` |
|---|---:|---:|---:|---:|---:|---:|
| `-O0` Wall Time | `60.20 s` | `41.67 s` | `38.21 s` | **`32.91 s`** | `<= 40 s` | **`-45.3%`** |
| `-O0` Peak Memory Footprint | `3.99 GiB` | `2.12 GiB` | `1.33 GiB` | **`760.9 MiB`** (`0.743 GiB`) | `<= 0.95 GiB` | **`-81.4%`** |
| `-O1` Wall Time | `124.75 s` | `86.59 s` | `81.19 s` | **`67.76 s`** | `<= 85 s` | **`-45.7%`** |
| `-O1` Peak Memory Footprint | `4.51 GiB` | `2.33 GiB` | `1.54 GiB` | **`782.1 MiB`** (`0.764 GiB`) | `<= 1.05 GiB` | **`-83.1%`** |
| `test_mc_roundtrip` `-O0` codegen / total | — | `204 ms` / `5.12 s` | `180 ms` / `4.54 s` | **`13 ms` / `4.45 s`** (`214 MiB`) | `<= 1500 ms` / `<= 6 s` | — |

### Tests & Gates

| Test | Result | Evidence |
|---|---|---|
| Clean 3-Stage Fixpoint (`Stage-2 === Stage-3`) | **PASS** | Raw SHA-256 `915d0c01dd027a82459bb573e84fc9ff4d43b8b638dedb38c76df7b612f81213` (exact match); `__TEXT,__text` SHA-256 `cfc1523d93ec5c253dcf627032bcce4a389a76b857dfab945d453423ca6025ca` (exact match). |
| `./bin/virc --version` & Policy Gates | **PASS** | `virc 2026.2.45 (self-hosted)`; `sync_virc.py --check`, `bump_virc_version.py --check`, `test_virc_version_policy.py` all PASS. |
| Modular Entry Check (`compiler/src/entry.vri --check`) | **PASS** | `0` errors across all `346` modular compiler source files via native `module.list` resolver. |
| `tests/test_no_raw_struct_offsets.sh` | **PASS** | `0` unallowlisted `native_read_i64`/`native_write_i64` calls across `346` compiler source files. |
| `tests/perf_contract/test_arena_and_codegen_perf.sh` | **PASS** | `-O0`/`-O1` arena parity `5000 12502500 1`; `test_mc_roundtrip` `codegen=13ms (<=1500ms)`, `total=4450ms (<=6000ms)`. |
| `./bin/vir-lsp` rebuild + `./bin/vir-lsp-test` | **PASS** | Rebuilt (`sha256: 2b443daf43b491318edcce6a102113c8fbe41e310c4f94085ced7e2b5f58bee1`), ad-hoc codesigned, **`121/121 PASS`**. |
| `./run_tests.sh 1` | **PASS** | **`64/64 PASS`** (100%) |
| `./run_tests.sh 3` | **PASS** | **`118/118 PASS`** (100%, including native `module_resolver`, backend convergence & ARM64 branch execution) |
| `./run_tests.sh 4` | **PASS** | **`244/244 PASS`** (100%) |
| `./run_tests.sh 9` | **PASS** | **`91/91 PASS`** (100%) |
| `./run_tests.sh 13` | **PASS** | **`58/58 PASS`** (100%) |
| `./run_tests.sh 15` | **PASS** | **`39/39 PASS`** (100%) |
| `./run_tests.sh 27` | **PASS** | **`162/168 PASS`** (0 regressions vs baseline `162/168`; `[PASS-CONTRACT]` PASS) |

### Regression

Zero regressions across all 7 compiler test groups, LSP suite (`121/121`), modular `entry.vri --check`, raw-offset guard (`0/346`), and arena perf contract.

### Conformance

All touched subsystems follow modular leaf-file boundaries (`<= 705` lines/file), canonical `compiler/module.list` mappings, and automatic `arena: ... end` memory reclamation.

## 8. Acceptance Criteria

- [x] `VEC_INIT_CAP` is reduced to `4` in `compiler/src/rt/vec_rt.vri` with zero regressions.
- [x] `token_new` no longer eagerly allocates `SourceSpan`s; `tokenize_finalize` skips pure-delimiter/whitespace tokens while preserving 100% diagnostic and `vir-lsp` span fidelity (`121/121 PASS`).
- [x] `mc_inst_new` and `mc_opnd_new` support TLSF/bump modes cleanly for per-function `arena:` streaming and inline ARM64 encoding.
- [x] Per-function `arena: ... end` streaming (`AST -> MIR -> CFG/Dom/SSA -> (-O1 Opt) -> LIR -> RegAlloc -> MC -> Relax -> Verify -> ARM64 Encode`) is active for `-O0` and `-O1` (whole-program path preserved for `-O2`/`-O3`, Wasm32, dumps, HIR, and mutation modes).
- [x] Full self-build of `compiler/generated/virc.vri` on `macos-arm64` beats sub-gigabyte budgets: **`-O0: 32.91 s (<= 40 s)` and `760.9 MiB / 0.743 GiB (<= 0.95 GiB)`**; **`-O1: 67.76 s (<= 85 s)` and `782.1 MiB / 0.764 GiB (<= 1.05 GiB)`**.
- [x] Promoted `./bin/virc` (`2026.2.45`) achieves bit-exact `Stage-2 === Stage-3` raw & Mach-O `__TEXT,__text` fixpoint, passes `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27` (zero new regressions), `test_no_raw_struct_offsets.sh`, `test_arena_and_codegen_perf.sh`, and rebuilt `./bin/vir-lsp` passes `./bin/vir-lsp-test` (`121/121 PASS`).

## 9. Known Limitations

- Remaining resident footprint (`761–782 MiB`) is dominated by persistent AST nodes (`~441 MB`) + semantic pass TLSF strings (`~88 MB`) + encoded binary/symbol/data tables (`~200 MB`). Further reduction below ~500 MiB would require reclaiming or compacting the AST after lowering.
- Unrelated legacy god files outside `VIRC-ISS-0128` scope (such as `backend/pe/stubs_x86_64.vri`, `lower/lir_to_mc/x86_64.vri`, `ir/mc/mc_printer.vri`) can be split in a dedicated follow-up issue if desired.

## 10. Remaining Work

None within `VIRC-ISS-0128` scope; all acceptance criteria and god-file splits are verified and complete.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0128`
- `VIRC-PLN-0107`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-29 | Published accepted verification report `VIRC-RPT-0127` (`READY_FOR_CLOSE`) for `VIRC-ISS-0128` / `VIRC-PLN-0107` (`virc 2026.2.45`). |
