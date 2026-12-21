---
id: "VIRC-ISS-0185"
type: "ISSUE"
domain: "VIRC"
title: "Fix x86-64 streaming arena dangling MC symbol C-strings, Win64 backward pending_stack_args leak, and ELF/PE length-prefixed native string ABI"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/ir/mc"
  - "compiler/src/main/driver/pipeline"
  - "compiler/src/lower/lir_to_mc/x86_64"
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/backend/pe"
  - "compiler/src/backend"
related:
  issues: []
  plans:
    - "VIRC-PLN-0164"
  reports:
    - "VIRC-RPT-0194"
supersedes: null
superseded_by: null
tags:
  - "x86-64"
  - "pe"
  - "elf"
  - "arena"
  - "strings"
  - "autodiff"
---

# VIRC-ISS-0185 — Fix x86-64 streaming arena dangling MC symbol C-strings, Win64 backward pending_stack_args leak, and ELF/PE length-prefixed native string ABI

## 1. Summary

Cross-target verification on `windows-x86_64` and `linux-x86_64` exposed five related backend/runtime defects:
1. **x86-64 streaming arena dangling MC symbol C-strings:** In deferred streaming mode (`encode_arm64_inline == 0`, `g_mc_bump_mode == 0`), `virc_stream_one_func_to_mc` runs per-function lowering inside `arena: ... end`, but `mc_verify_vsym_insert_owned` (`compiler/src/ir/mc/mc_verify.vri:177`) allocated symbol table copies with bump-arena `alloc(slen + 1)`, while `mc_opnd_symbol_cstr_len` and `step_stream.vri` retained arena-backed `fat_str_to_cstr` pointers across arena exit. Later functions clobbered those strings before `mc_verify_module`, failing `-O0` compilation (`MEM-STLB-ARENA-001`, `AI-042`, `string_embedded_nul_e2e`) with `mc_verify: error: missing or invalid symbol operand in instruction`.
2. **Win64 `pending_stack_args` leak on `MIR_INTR_BACKWARD` and `MIR_INTR_VEC_EXPR_F64`:** `compiler/src/lower/lir_to_mc/x86_64/intrinsics_core.vri` did not clear `pending_stack_args` after `MIR_INTR_BACKWARD` (and line 339's `vec_set_rt(pending_slot, 0, vec_new_rt())` for `MIR_INTR_VEC_EXPR_F64` was immediately overwritten by line 402's `vec_set_rt(pending_slot, 0, pending_stack_args)`). In `tests/strict_v2/test_autodiff_aot_mlp.vri` (`AI-050`), 14 stale 5th-arg `SetArg(4)` entries leaked onto the next 6-arg call (`mlp_loss_sum`), shifting real stack args and crashing with `0xC0000005` at `-O2`/`-O3`.
3. **x86-64 ELF and PE length-prefixed native string ABI (`VIRC-ISS-0089`):** `rt_str_len` and `rt_str_eq` still scanned for NUL bytes on both ELF (`rt_stubs_math/stub_emit.vri`) and PE (`stubs_x86_64/runtime.vri`); ELF `rt_str_cat`, `rt_int_to_str`, `rt_bool_to_str` omitted both the 16-byte arena header `[total_size, 1]` and the 8-byte length prefix `[ptr - 8]`; PE `rt_str_cat`, `rt_int_to_str`, `rt_bool_to_str` omitted the 16-byte arena header and PE `rt_bool_to_str` bumped by 24 bytes (breaking 16-byte bump alignment).
4. **PE `rt_promote_graph` stdlib provider bypass:** Unlike ARM64 (`finalize.vri`) and ELF x86-64 (`mc_encoder_x86_64.vri:623-633`), Windows PE call resolution (`mc_encoder_x86_64.vri:849-864`) did not resolve `rt_promote_graph` calls to `vir.rt.alloc.rt_promote_graph`, so `vec_rt` interior pointers (`alloc(...) + 16`) in `arena_stdlib_reclaim_and_escape.vri` fell back to the bare PE stub and had `vec_rt.len` clobbered from `2` to `1`.
5. **PE `GetModuleFileNameA` cache slot collision:** `pe_append_stub_get_exe_path_x86` (`compiler/src/backend/pe/stubs_x86_64/sys_misc.vri`) cached `GetModuleFileNameA` at `[r15 + 32744]`, colliding with `ABI_ACTIVE_MARK_OFFSET` (`32744`).

## 2. Context

All four native targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`) are required to reach 100% pass parity on `./run_tests.sh full`.

## 3. Expected Behavior

- Deferred x86-64 streaming keeps every MC symbol C-string and verifier symbol-table entry in persistent TLSF memory across per-function `arena:` exits.
- `MIR_INTR_BACKWARD` and `MIR_INTR_VEC_EXPR_F64` clear `pending_stack_args` cleanly before returning to `x86_64.vri`.
- ELF and PE x86-64 string stubs (`rt_str_len`, `rt_str_eq`, `rt_str_cat`, `rt_int_to_str`, `rt_bool_to_str`) conform to the canonical 16-byte arena header `[total_size, 1]` + 8-byte length prefix `[ptr - 8]` + payload at `base + 24` ABI.
- PE x86-64 binds `rt_promote_graph` calls to `vir.rt.alloc.rt_promote_graph` when present, matching ARM64 and ELF x86-64, and caches `GetModuleFileNameA` at `[r15 + 32680]`.

## 4. Actual Behavior

- `-O0` compilation of `tests/memory_contract/arena_stdlib_reclaim_and_escape.vri` fails on `linux-x86_64` and `windows-x86_64` with `mc_verify: error: missing or invalid symbol operand in instruction`.
- `AI-050` (`tests/strict_v2/test_autodiff_aot_mlp.vri`) crashes with `0xC0000005` on Windows at `-O2`/`-O3`.
- `string_embedded_nul_e2e.vri` fails on Windows and Linux x86-64, and `canonical_string_namespace_e2e`, `slice_string_readonly_borrow_e2e`, `fs_string_bridge_e2e`, `html_growth_e2e` fail on Linux x86-64.
- `arena_stdlib_reclaim_and_escape.vri` prints `500 vir-arena -1 60` on Windows instead of `500 vir-arena 30 60`.

## 5. Reproduction

- `./bin/virc -O0 --target linux-x86_64 tests/memory_contract/arena_stdlib_reclaim_and_escape.vri -o /tmp/repro`
- Windows `virc.exe -O2 tests/strict_v2/test_autodiff_aot_mlp.vri`
- Windows/WSL2 `virc -O2 tests/strict_v2/string_embedded_nul_e2e.vri`
- Windows `virc.exe -O2 tests/memory_contract/arena_stdlib_reclaim_and_escape.vri`

## 6. Evidence

- Confirmed via direct code inspection and targeted reproducers on `vir-windows` (Windows x86_64 and WSL2 Debian x86_64) and local `macos-arm64` cross-compilation.

## 7. Scope

### Affected

- `compiler/src/ir/mc/mc.vri`
- `compiler/src/ir/mc/mc_verify.vri`
- `compiler/src/main/driver/pipeline/step_stream.vri`
- `compiler/src/lower/lir_to_mc/x86_64/intrinsics_core.vri`
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`
- `compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`
- `compiler/src/backend/mc_encoder_x86_64.vri`
- `compiler/src/backend/pe/layout.vri`
- `compiler/src/backend/pe/stubs_x86_64/runtime.vri`
- `compiler/src/backend/pe/stubs_x86_string.vri`
- `compiler/src/backend/pe/stubs_x86_64/sys_misc.vri`

### Not affected / Unknown

- ARM64 Mach-O/ELF codegen (`macos-arm64` already 100%).

## 8. Impact

Blocks `-O0` x86-64 compilation of arena/stdlib programs, Win64 autodiff MLP execution (`AI-050`), embedded-NUL and stdlib string E2E parity on x86-64, and Win64 `vec_rt`/JSON arena escape promotion.

## 9. Preliminary Analysis

- CONFIRMED: `mc_verify_vsym_insert_owned` used bump `alloc(slen + 1)` instead of `vir_alloc(slen + 1)`, causing `g_mc_vsym_ptrs` entries created inside per-function `arena:` blocks to be clobbered before `mc_verify_module`.
- CONFIRMED: `intrinsics_core.vri` leaked `pending_stack_args` across `MIR_INTR_BACKWARD` and overwrote `pending_slot[0]` at function exit after `MIR_INTR_VEC_EXPR_F64`.
- CONFIRMED: ELF and PE x86-64 string stubs lacked `[ptr - 8]` length-prefix and 16-byte arena headers.
- CONFIRMED: PE x86-64 did not dispatch `rt_promote_graph` to `vir.rt.alloc.rt_promote_graph`, breaking `vec_rt` interior-pointer promotion on Windows.
- CONFIRMED: `pe_append_stub_get_exe_path_x86` collided with `ABI_ACTIVE_MARK_OFFSET` (`32744`).

## 10. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap of `virc 2026.2.107` passes (`cmp -s virc_s2 virc_s3`) and `benchmarks/suite/vm/vm.vri` prints `1679159690` across `-O0..-O3`.
- [x] `tests/memory_contract/arena_stdlib_reclaim_and_escape.vri` compiles and passes (`500 vir-arena 30 60`) at `-O0` and `-O2` on both Windows x86_64 and WSL2 Linux x86_64.
- [x] `tests/strict_v2/test_autodiff_aot_mlp.vri` (`AI-050`) passes at `-O0..-O3` on both Windows x86_64 and WSL2 Linux x86_64.
- [x] `string_embedded_nul_e2e`, `canonical_string_namespace_e2e`, `slice_string_readonly_borrow_e2e`, `fs_string_bridge_e2e`, and `html_growth_e2e` pass on both Windows x86_64 and WSL2 Linux x86_64.

## 11. Related Papers

### Issues

- VIRC-ISS-0089
- VIRC-ISS-0184

### Plans

- VIRC-PLN-0164

### Reports

- VIRC-RPT-0194

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial issue and root-cause confirmation |
| 2026-12-21 | Verified across macOS ARM64, Windows x86_64, and WSL2 Linux x86_64 (`VIRC-RPT-0194`); closed |
| 2026-12-21 | Linked VIRC-RPT-0194 |
