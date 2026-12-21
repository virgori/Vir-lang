---
id: "VIRC-RPT-0194"
type: "REPORT"
domain: "VIRC"
title: "Verify x86-64 streaming arena TLSF MC symbols, Win64 backward pending_stack_args fix, ELF/PE length-prefixed string ABI, and PE rt_promote_graph provider dispatch in virc 2026.2.107"
status: "ACCEPTED"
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
  issues:
    - "VIRC-ISS-0185"
  plans:
    - "VIRC-PLN-0164"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "verification"
  - "x86-64"
  - "pe"
  - "elf"
  - "arena"
  - "strings"
---

# VIRC-RPT-0194 — Verify x86-64 streaming arena TLSF MC symbols, Win64 backward pending_stack_args fix, ELF/PE length-prefixed string ABI, and PE rt_promote_graph provider dispatch in virc 2026.2.107

## 1. Executive Summary

All fixes in `VIRC-ISS-0185` / `VIRC-PLN-0164` are verified in `virc 2026.2.107` (3-stage bit-exact self-host bootstrap: `6,189,007` bytes identical). All 24 targeted Windows x86_64 and WSL2 Linux x86_64 verification runs passed (`12/12` Windows + `12/12` WSL2) with zero regressions.

## 2. Source Issues

- `VIRC-ISS-0185`

## 3. Source Plans

- `VIRC-PLN-0164`

## 4. Implementation Summary

- Persisted MC symbol C-strings and verifier symbol-table copies in TLSF (`vir_alloc`) across per-function `arena:` exits in deferred x86-64 streaming mode.
- Cleared `pending_stack_args` on `MIR_INTR_BACKWARD` and fixed `MIR_INTR_VEC_EXPR_F64` writeback in `x86_64/intrinsics_core.vri`.
- Aligned ELF and PE x86-64 string runtime stubs (`rt_str_len`, `rt_str_eq`, `rt_str_cat`, `rt_int_to_str`, `rt_bool_to_str`) with the canonical 16-byte arena header + 8-byte length prefix `[ptr - 8]` ABI.
- Dispatched PE x86-64 `rt_promote_graph` calls to `vir.rt.alloc.rt_promote_graph` when linked, and moved PE `GetModuleFileNameA` cache slot from `[r15 + 32744]` to `[r15 + 32680]`.

## 5. Changes by Component

- `compiler/src/ir/mc/mc.vri`: added `mc_dup_cstr_tlsf` and duplicated symbol C-strings in `mc_opnd_symbol_cstr_len` when `g_mc_bump_mode == 0`.
- `compiler/src/ir/mc/mc_verify.vri`: switched `mc_verify_vsym_insert_owned` from bump `alloc` to persistent `vir_alloc`.
- `compiler/src/main/driver/pipeline/step_stream.vri`: duplicated `f_name` via `rt_strdup` when `encode_arm64_inline == 0`.
- `compiler/src/lower/lir_to_mc/x86_64/intrinsics_core.vri`: set `pending_stack_args = vec_new_rt()` on `MIR_INTR_BACKWARD` and `MIR_INTR_VEC_EXPR_F64`.
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` & `rt_stubs_base.vri`: updated ELF x86-64 `rt_str_len`, `rt_str_eq`, `rt_str_cat`, `rt_int_to_str`, `rt_bool_to_str` to canonical `[total_size, 1, len, payload..., 0]` layout.
- `compiler/src/backend/pe/layout.vri`, `stubs_x86_64/runtime.vri`, `stubs_x86_string.vri`: updated PE x86-64 string stubs to canonical length-prefixed 16-byte-aligned layout within `2816..3264`.
- `compiler/src/backend/mc_encoder_x86_64.vri`: resolved PE `rt_promote_graph` calls to `vir.rt.alloc.rt_promote_graph` when defined.
- `compiler/src/backend/pe/stubs_x86_64/sys_misc.vri`: relocated `GetModuleFileNameA` cache from `32744` (`ABI_ACTIVE_MARK_OFFSET`) to `32680`.
- `compiler/src/main/driver/config.vri` & `compiler/generated/virc.vri`: bumped to `2026.2.107` and synchronized.

## 6. Deviations from Plan

- Also relocated `pe_append_stub_get_exe_path_x86` cache slot from `32744` to `32680` after discovering the collision with `ABI_ACTIVE_MARK_OFFSET` during PE `rt_promote_graph` inspection.

## 7. Verification

| Check | Target | Result | Evidence |
|---|---|---|---|
| `python3 tools/sync_virc.py --check` | macOS ARM64 | PASS | `virc.vri is already identical to source modules` |
| 3-stage self-host bootstrap (`cmp -s virc_s2 virc_s3`) | macOS ARM64 | PASS | `BIT_EXACT_OK 6189007` |
| `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | macOS ARM64 | PASS | `1679159690` across all 4 levels |
| `AI-050` (`test_autodiff_aot_mlp.vri`, `-O0..-O3`) | Windows x86_64 & WSL2 | PASS | `8/8` PASS (`rc=0`) |
| `MEM-STLB-ARENA-001` (`-O0`, `-O2`) | Windows x86_64 & WSL2 | PASS | `4/4` PASS (`500 vir-arena 30 60`) |
| `string_embedded_nul_e2e.vri` (`-O0`, `-O2`) | Windows x86_64 & WSL2 | PASS | `4/4` PASS (`PASS string embedded NUL e2e`) |
| `canonical_string_namespace_e2e`, `slice_string_readonly_borrow_e2e`, `fs_string_bridge_e2e`, `html_growth_e2e` | Windows x86_64 & WSL2 | PASS | `8/8` PASS (`rc=0`) |
| Full `virc.exe` PE32+ cross-compile | Windows x86_64 | PASS | `0` PE slot overflows, `0` unresolved warnings |

## 8. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap of `virc 2026.2.107` passes and `vm.vri -O0..-O3` outputs `1679159690`.
- [x] `MEM-STLB-ARENA-001` (`-O0` and `-O2`) passes (`500 vir-arena 30 60`) on Windows x86_64 and WSL2 Linux x86_64.
- [x] `AI-050` (`-O0..-O3`) passes on Windows x86_64 and WSL2 Linux x86_64.
- [x] Embedded-NUL and stdlib string E2E suite passes on Windows x86_64 and WSL2 Linux x86_64.

## 9. Known Limitations

- Windows `@bind(c)` / UCRT / Win32 thread support and cross-platform contract harness adjustments remain tracked for subsequent issues.

## 10. Remaining Work

- Proceed to Wave 3 (`VIRC-ISS-0186+`) to resolve remaining cross-target failures toward 100% pass across all 4 targets.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0185
- VIRC-PLN-0164
- VIRC-ISS-0184

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report; READY_FOR_CLOSE |
