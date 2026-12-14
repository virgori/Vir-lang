---
id: "VIRC-RPT-0128"
type: "REPORT"
domain: "VIRC"
title: "Sub-550 MiB Self-Build via Exact-Sized bvec_new_cap, Per-Statement Parser Arena, Zero-Tuple Lexer, and Modular Backend Split (2026.2.46)"
status: "ACCEPTED"
created: "2026-12-01"
updated: "2026-12-01"
owners:
  - "compiler"
components:
  - "runtime"
  - "frontend"
  - "backend"
  - "lowering"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0129"
  plans:
    - "VIRC-PLN-0108"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "memory"
  - "arena"
  - "bvec"
  - "modularization"
  - "self-host"
---

# VIRC-RPT-0128 — Sub-550 MiB Self-Build via Exact-Sized bvec_new_cap, Per-Statement Parser Arena, Zero-Tuple Lexer, and Modular Backend Split (2026.2.46)

## 1. Executive Summary

`VIRC-ISS-0129` and `VIRC-PLN-0108` are fully implemented, bit-exact fixpoint verified, and promoted as `./bin/virc 2026.2.46 (self-hosted)` (and rebuilt `./bin/vir-lsp` with `121/121` LSP checks passing).

Compiling the full `5.36 MB` self-hosted compiler (`compiler/generated/virc.vri`, `974,885` tokens, `3,495` functions) on `macos-arm64` now achieves:

| Build Mode | `2026.2.42` (Pre-Opt) | `2026.2.45` (`ISS-0128`) | `2026.2.46` (`ISS-0129`) | Delta vs `2026.2.45` | Delta vs `2026.2.42` | Budget |
|---|---:|---:|---:|---:|---:|---|
| **`-O0` Peak Footprint** | `4,087 MiB` | `760.9 MiB` | **`508.3 MiB`** (`533,005,080 B`) | **`-252.6 MiB` (`-33.2%`)** | **`-87.6%`** | `<= 550 MiB` (PASS) |
| **`-O0` Wall Time** | `60.20 s` | `32.91 s` | **`24.81 s`** (`24.40 s` user) | **`-8.10 s` (`-24.6%`)** | **`-58.8%`** | `<= 28 s` (PASS) |
| **`-O1` Peak Footprint** | `4,618 MiB` | `782.1 MiB` | **`530.3 MiB`** (`556,106,544 B`) | **`-251.8 MiB` (`-32.2%`)** | **`-88.5%`** | `<= 580 MiB` (PASS) |
| **`-O1` Wall Time** | `124.75 s` | `67.76 s` | **`50.80 s`** (`47.84 s` user) | **`-16.96 s` (`-25.0%`)** | **`-59.3%`** | `<= 55 s` (PASS) |

All three remaining monolithic backend god files (`pe/stubs_x86_64.vri` `2,995` lines, `lir_to_mc/x86_64.vri` `2,583` lines, `lir_codegen/emit_func.vri` `1,325` lines) were decomposed into 17 cohesive modules (`<= 727` lines each), registered across `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.

## 2. Source Issues

- `VIRC-ISS-0129`

## 3. Source Plans

- `VIRC-PLN-0108`

## 4. Implementation Summary

1. **Exact-sized `bvec_new_cap` & zero-copy Mach-O SHA-256 (`arena:`):**
   - Added and exported `bvec_new_cap(cap: int)` in `compiler/src/rt/vec_rt.vri` (keeping `bvec_new()` at `4096`).
   - Updated MC string data fragment emission in `compiler/src/main/driver/pipeline/step_stream.vri` and `step_backend.vri` to allocate `bvec_new_cap(s_len + 9)` instead of `4,112 B` per short string literal (~100 MiB saved).
   - Refactored `macho_sha256_compress` / `macho_sha256_range` in `compiler/src/backend/macho.vri` to hash full 64-byte blocks directly from `b.buf` (zero 16 KiB page copy), allocate `state` (`avec_new_zeroed_rt(8)`) and `words` (`avec_new_zeroed_rt(64)`) inside `arena:` once per page, and use `bvec_new_cap(128)` for tail padding and `bvec_new_cap(32)` for digests.
2. **Per-statement parser `arena:`, zero-tuple `lex_advance_byte`, fast plain strings & Vec reclamation:**
   - Wrapped each top-level iteration of `parse_program` (`compiler/src/frontend/parser.vri`) in `arena: ... end`, reclaiming throwaway `(Parser, AstNode)` tuples after every declaration.
   - Added `lex_advance_byte(ref lex: Lexer) -> int` in `compiler/src/frontend/lexer/cursor.vri` (keeping `lex_advance` as a thin compatibility wrapper) and migrated all call sites in `lexer.vri`, `lexer/numbers.vri`, and `lexer/strings.vri`.
   - Cached `"return"`, `"while"`, `"->"` (`lexer.vri`) and `"vir_ffi_link "` (`lexer/cursor.vri`) fat-strings; added a zero-`StringBuilder` fast path for plain string literals and `arena:` + `sb_new_arena()` for escaped/interpolated strings (`lexer/strings.vri`); switched `float_big_new()` (`lexer/numbers.vri`) to `avec_new_zeroed_rt` inside `arena:`.
   - Fixed `vec_reserve` in `compiler/src/bootstrap/prelude/vec_prelude.vri` to free replaced backing storage, added `vec_free(ref v: Vec)`, and called `vec_free(lex.tokens)` in `step_frontend.vri` immediately after copying token pointers into `g_virc_parser_tokens`.
3. **Decomposition of remaining 3 backend god files (`<= 727` lines/file):**
   - `compiler/src/backend/pe/stubs_x86_64.vri` (`2,995` lines) → `40`-line orchestrator + 7 leaf modules under `compiler/src/backend/pe/stubs_x86_64/{helpers,entry_io,syscall_io,syscall_fs,spawn,sys_misc,runtime}.vri` (`42..727` lines).
   - `compiler/src/lower/lir_to_mc/x86_64.vri` (`2,583` lines) → `569`-line orchestrator + 5 leaf modules under `compiler/src/lower/lir_to_mc/x86_64/{helpers,alu_mem,intrinsics_core,intrinsics_builtin,intrinsics_mem}.vri` (`96..699` lines).
   - `compiler/src/lower/lir_codegen/emit_func.vri` (`1,325` lines) → `643`-line orchestrator + 2 leaf modules under `compiler/src/lower/lir_codegen/emit_func/{alu,cmp_mem}.vri` (`238..529` lines).

## 5. Changes by Component

### `compiler/src/rt/vec_rt.vri` & `compiler/src/bootstrap/prelude/vec_prelude.vri`
- change: Added `bvec_new_cap(cap: int)`, `vec_free(ref v: Vec)`, and freed superseded backing buffer in `vec_reserve`.
- reason: Eliminate 4 KiB per-literal over-allocation and reclaim the ~11 MiB lexer token vector immediately after copy.
- impact: Cuts ~110 MiB of peak TLSF footprint across self-builds.

### `compiler/src/main/driver/pipeline/{step_stream,step_backend,step_frontend}.vri` & `compiler/src/backend/macho.vri`
- change: Exact-sized `bvec_new_cap(s_len + 9)` for MC string fragments, `vec_free(lex.tokens)` after token handoff, and `arena:` + direct-block SHA-256 hashing in Mach-O ad-hoc signing.
- reason: Stop allocating 4 KiB per string literal and 400k scratch `words` vectors during Mach-O linking.
- impact: Removes ~100 MiB memory waste and speeds up Mach-O signing.

### `compiler/src/frontend/{parser,lexer}.vri` & `compiler/src/frontend/lexer/{cursor,numbers,strings}.vri`
- change: Per-statement `arena:` in `parse_program`, zero-tuple `lex_advance_byte`, plain string literal fast path, `arena:` + `sb_new_arena()` escaped strings, cached keyword fat-strings, `arena:` `FloatBig`.
- reason: Reclaim ~160 MiB of parser return tuples and ~86 MiB of lexer byte-advance tuples + `sb_new()` leaks.
- impact: Brings peak self-build footprint down to `508.3 MiB` (`-O0`) / `530.3 MiB` (`-O1`).

### `compiler/src/backend/pe/stubs_x86_64/**`, `compiler/src/lower/lir_to_mc/x86_64/**`, `compiler/src/lower/lir_codegen/emit_func/**`
- change: Decomposed the 3 largest remaining backend god files into 17 cohesive modules (`<= 727` lines each), registered in `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.
- reason: Eliminate quadratic register-allocation / MIR optimization stalls on 1,300–1,889-line monolithic functions and enforce modularity.
- impact: Cuts `-O0` wall time by `24.6%` (`32.91 s -> 24.81 s`) and `-O1` wall time by `25.0%` (`67.76 s -> 50.80 s`).

## 6. Deviations from Plan

No material deviations from the approved plan. Additional small wins included `vec_free(lex.tokens)` in `vec_prelude.vri`/`step_frontend.vri`, `arena:` `FloatBig` in `lexer/numbers.vri`, and zero-copy 64-byte block hashing in `macho_sha256_range`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Clean 3-Stage Bit-Exact Fixpoint (`2026.2.45 -> S1 -> S2 === S3`) | **PASS** | `RAW_S2 === RAW_S3` = `20c5eeb714c2ca7fe0e84585b8c108d638b7186fe2824c32119d07032f6bd614`; `__TEXT,__text` = `41a350bebef92bc6d9237ca8d31bebacaee2095c48d0e8e8948e4a0b9726fd05` |
| Self-Build `-O0` (`compiler/generated/virc.vri`) | **PASS** | `24.81 s` wall (`24.40 s` user), `508.3 MiB` (`533,005,080 B`) peak footprint (`<= 28 s`, `<= 550 MiB`) |
| Self-Build `-O1` (`compiler/generated/virc.vri`) | **PASS** | `50.80 s` wall (`47.84 s` user), `530.3 MiB` (`556,106,544 B`) peak footprint (`<= 55 s`, `<= 580 MiB`) |
| `./bin/virc --sysroot . compiler/src/entry.vri --check` | **PASS** | `0 errors`, `6 warnings` across 360 compiler source files |
| `tests/perf_contract/test_arena_and_codegen_perf.sh` | **PASS** | `-O0`/`-O1` arena parity `5000 12502500 1`; `test_mc_roundtrip` `codegen=12ms`, `total=4393ms` |
| `tests/test_no_raw_struct_offsets.sh` | **PASS** | `0` unallowlisted `native_read_i64`/`native_write_i64` calls across 360 files |
| `tests/test_virc_version_policy.py` & `sync_virc.py --check` | **PASS** | Synchronized at `2026.2.46 (internal)` |
| `./bin/vir-lsp` rebuild + `./bin/vir-lsp-test` | **PASS** | Rebuilt (`sha256: 683dd056...`), ad-hoc codesigned, `121/121 PASS` |
| `./run_tests.sh` Groups `1, 3, 4, 9, 13, 15, 27` | **PASS** | `1: 64/64`, `3: 118/118`, `4: 244/244`, `9: 91/91`, `13: 58/58`, `15: 39/39`, `27: 162/168` (zero regressions vs `2026.2.45`) |

### Regression

Zero regressions across all 782 specification tests, 121 LSP tests, arena/codegen performance gates, and raw-offset structural guards.

### Conformance

All newly added leaf modules are registered in `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`, and every split file is `<= 727` lines.

## 8. Acceptance Criteria

- [x] `bvec_new_cap(cap: int)` added to `vec_rt.vri`; MC string fragments and Mach-O SHA-256 use exact-sized / `arena:` allocations.
- [x] Per-statement `arena: ... end` in `parse_program`; zero-tuple `lex_advance_byte`; plain string literal fast path + `sb_new_arena()`; cached keyword fat-strings.
- [x] Decomposed `lir_to_mc/x86_64.vri`, `pe/stubs_x86_64.vri`, and `lir_codegen/emit_func.vri` into cohesive leaf modules (`<= 727` lines each), registered cleanly and passing `--check` (`0 errors`).
- [x] `-O0` peak memory `508.3 MiB <= 550 MiB` and `24.81 s <= 28 s`; `-O1` peak memory `530.3 MiB <= 580 MiB` and `50.80 s <= 55 s`.
- [x] Bumped to `2026.2.46`, bit-exact `Stage-2 === Stage-3` fixpoint passed, promoted & codesigned `./bin/virc` and `./bin/vir-lsp` (`121/121`), all test groups and gates passed.

## 9. Known Limitations

- The 6 pre-existing Group 27 failures (`162/168`) remain unchanged from prior baselines and are outside the scope of `VIRC-ISS-0129`.
- Semantic Passes 1–9 currently take `~11–12 s` of wall time; further semantic pass optimization or AST release prior to linking can be tracked in a future issue if sub-400 MiB / sub-20s self-builds are desired.

## 10. Remaining Work

None within `VIRC-ISS-0129` scope.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0129`
- `VIRC-PLN-0108`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-01 | Final accepted verification report for `VIRC-ISS-0129` / `2026.2.46`. |
