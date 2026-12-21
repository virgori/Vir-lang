---
id: "VIRC-PLN-0164"
type: "PLAN"
domain: "VIRC"
title: "Duplicate x86-64 MC symbol C-strings out of per-function arena, clear pending_stack_args on backward/vec_expr intrinsics, and align ELF/PE string stubs with length-prefixed arena header ABI"
status: "COMPLETED"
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
  plans: []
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
---

# VIRC-PLN-0164 — Duplicate x86-64 MC symbol C-strings out of per-function arena, clear pending_stack_args on backward/vec_expr intrinsics, and align ELF/PE string stubs with length-prefixed arena header ABI

## 1. Objective

Resolve all five x86-64 backend/runtime defects tracked in `VIRC-ISS-0185` in `virc 2026.2.107` while maintaining bit-exact 3-stage self-hosting and zero regressions on `macos-arm64`.

## 2. Source Issues

- VIRC-ISS-0185

## 3. Scope

### In Scope

- TLSF duplication for MC symbol C-strings and verifier symbol-table copies in deferred streaming mode (`mc.vri`, `mc_verify.vri`, `step_stream.vri`).
- Clearing `pending_stack_args` on `MIR_INTR_BACKWARD` and `MIR_INTR_VEC_EXPR_F64` (`intrinsics_core.vri`).
- Length-prefixed + 16-byte arena-header string stubs on ELF x86-64 (`rt_stubs_math/stub_emit.vri`, `rt_stubs_base.vri`) and PE x86-64 (`layout.vri`, `stubs_x86_64/runtime.vri`, `stubs_x86_string.vri`).
- PE x86-64 `rt_promote_graph` dispatch to `vir.rt.alloc.rt_promote_graph` (`mc_encoder_x86_64.vri`) and moving `GetModuleFileNameA` cache slot off `ABI_ACTIVE_MARK_OFFSET` (`sys_misc.vri`).

### Out of Scope

- Windows `@bind(c)` / UCRT / Win32 thread support (tracked in subsequent issues).

## 4. Current Architecture

- Deferred x86-64 streaming wraps each function in `arena: ... end` while keeping `MCFunction`/`MCInst` and verifier symbol tables live until module finalization.
- ARM64 and ELF x86-64 already redirect `rt_promote_graph` to `vir.rt.alloc.rt_promote_graph`; PE x86-64 bypassed it.

## 5. Proposed Architecture

- All MC symbol strings and verifier-owned copies live in TLSF (`vir_alloc`) whenever `g_mc_bump_mode == 0` / inside `mc_verify_vsym_insert_owned`.
- `intrinsics_core.vri` mutates the local `pending_stack_args` variable so exit writeback `vec_set_rt(pending_slot, 0, pending_stack_args)` persists the cleared vector.
- All ELF and PE x86-64 string runtime stubs match ARM64's `[total_size, 1, str_len, payload..., 0]` 16-byte-aligned layout and `[ptr - 8]` length reads.
- PE x86-64 resolves `rt_promote_graph` to `vir.rt.alloc.rt_promote_graph` when linked, and `pe_append_stub_get_exe_path_x86` uses `[r15 + 32680]`.

## 6. Design Decisions

### Decision 1 — TLSF-owned symbol copies in `mc_verify_vsym_insert_owned` and deferred `mc_opnd_symbol_cstr_len`

**Decision:** Switch `mc_verify_vsym_insert_owned` from `alloc` to `vir_alloc`, duplicate `f_name` via `rt_strdup` when `encode_arm64_inline == 0`, and duplicate `cstr_data` via `mc_dup_cstr_tlsf` when `g_mc_bump_mode == 0`.

**Rationale:** Zero overhead on ARM64 inline streaming (`g_mc_bump_mode == 1`), completely eliminates use-after-arena-reset on deferred x86-64 streaming.

**Alternatives considered:** Removing per-function `arena:` on x86-64 (rejected due to peak RAM growth).

**Trade-offs:** Small TLSF allocation per unique symbol string on x86-64.

### Decision 2 — Rebalance PE string stub slots within `2816..3264`

**Decision:** Adjust `PE_STUB_STR_CAT=2832`, `PE_STUB_INT_TO_STR=3008`, `PE_STUB_BOOL_TO_STR=3184` while keeping `PE_STUB_STR_LEN=2816` and `PE_STUB_GETTIMEOFDAY=3264` unchanged, and use `0F 87 rel32` for OOM branches.

**Rationale:** `rt_str_len` shrinks to 12 bytes, freeing 16 bytes for `rt_bool_to_str` (74 bytes) and `rt_int_to_str` without shifting any later stub offsets.

**Alternatives considered:** Moving `PE_STUB_GETTIMEOFDAY` and `PE_STUB_SPAWN` (unnecessary churn).

**Trade-offs:** None; all boundaries are checked at compile time by `pe_verify_and_pad_slot`.

## 7. Implementation Plan

### Phase 1 — MC symbol lifetimes and `pending_stack_args`

- files/modules: `mc.vri`, `mc_verify.vri`, `step_stream.vri`, `intrinsics_core.vri`
- changes: TLSF symbol duplication and `pending_stack_args = vec_new_rt()` on `MIR_INTR_BACKWARD` and `MIR_INTR_VEC_EXPR_F64`.
- dependencies: none
- expected result: `-O0` x86-64 verification and Win64 `AI-050` `-O0..-O3` pass.

### Phase 2 — ELF/PE string ABI & PE `rt_promote_graph` dispatch

- files/modules: `rt_stubs_math/stub_emit.vri`, `rt_stubs_base.vri`, `pe/layout.vri`, `pe/stubs_x86_64/runtime.vri`, `pe/stubs_x86_string.vri`, `pe/stubs_x86_64/sys_misc.vri`, `mc_encoder_x86_64.vri`
- changes: Length-prefixed 16-byte-aligned string stubs, PE `vir.rt.alloc.rt_promote_graph` binding, `GetModuleFileNameA` cache slot `32680`.
- dependencies: Phase 1
- expected result: Embedded-NUL and stdlib string tests and `MEM-STLB-ARENA-001` pass on both Windows x86_64 and WSL2 Linux x86_64.

## 8. Compatibility

- Aligns x86-64 ELF and PE runtime string ABI with canonical ARM64 `VIRC-ISS-0089` ABI.
- Preserves NUL terminator for C interop and `rt_print_str`.

## 9. Migration

No migration required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`cmp -s virc_s2 virc_s3`).
- `benchmarks/suite/vm/vm.vri` `-O0..-O3` oracle `1679159690`.
- Remote Windows x86_64 and WSL2 Linux x86_64 verification on `AI-050`, `MEM-STLB-ARENA-001` (`-O0/-O2`), `string_embedded_nul_e2e`, `canonical_string_namespace_e2e`, `slice_string_readonly_borrow_e2e`, `fs_string_bridge_e2e`, and `html_growth_e2e`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| PE stub slot overflow | Low | Medium | Compile-time `pe_verify_and_pad_slot` assertions on full `virc.exe` cross-compile |
| Raw NUL-terminated buffer passed to `rt_str_len` | Low | Medium | Matches ARM64 ABI already verified 100% across 2,027 tests |

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0185` commit and re-run `tools/sync_virc.py` + 3-stage bootstrap.

## 13. Exit Criteria

- [x] implementation completed;
- [x] test suite passes;
- [x] acceptance criteria satisfied;
- [x] report generated;
- [x] linked issues moved to VERIFYING/RESOLVED.

## 14. Related Papers

- VIRC-ISS-0185
- VIRC-ISS-0184
- VIRC-RPT-0194

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial plan |
| 2026-12-21 | Completed and verified in VIRC-RPT-0194 |
| 2026-12-21 | Linked VIRC-RPT-0194 |
