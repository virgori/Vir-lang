---
id: "VIRC-PLN-0097"
type: "PLAN"
domain: "VIRC"
title: "Remediate cross-target Linux ELF runtime, x86_64 leaf regalloc, narrow FFI return extension, and whole-module FFI namespace shadowing"
status: "COMPLETED"
created: "2026-11-20"
updated: "2026-11-20"
owners:
  - "compiler"
components:
  - "elf-backend"
  - "x86-64-backend"
  - "arm64-backend"
  - "register-allocator"
  - "ffi-lowering"
  - "module-resolution"
related:
  issues:
    - "VIRC-ISS-0115"
  plans: []
  reports:
    - "VIRC-RPT-0117"
supersedes: null
superseded_by: null
tags:
  - "cross-target"
  - "linux"
  - "elf"
  - "ffi"
  - "regalloc"
---

# VIRC-PLN-0097 — Remediate cross-target Linux ELF runtime, x86_64 leaf regalloc, narrow FFI return extension, and whole-module FFI namespace shadowing

## 1. Objective

Resolve all five confirmed cross-target runtime and ABI blockers tracked in `VIRC-ISS-0115` so that tensor math (`STLB-ISS-0060`), FFI (`FFI-008`, `FFI-013..023`, `FFIEDGE-001..005`), boolean printing, and whole-module FFI namespace shadowing execute accurately across `macos-arm64`, `macos-arm64-libsystem`, `linux-x86_64`, and `linux-arm64` at `-O0`..`-O3` without `LD_PRELOAD` workarounds.

## 2. Source Issues

- `VIRC-ISS-0115`

## 3. Scope

### In Scope

1. Emit `DT_NEEDED: libm.so.6` alongside `libc.so.6` for default-OS FFI imports (`ffi_source_is_os == 1`) in Linux ELF binaries (`compiler/src/backend/elf.vri`).
2. Implement `LIR_RT_PRINT_BOOL` in `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` and matching `rt_print_bool` assembly stub in `compiler/src/ir/mc/mc_printer/stubs_x86.vri`.
3. Emit narrow signed/unsigned return extensions (`i32`, `i16`, `i8`, `u32`, `u16`, `u8`, `bool`) after FFI calls in `compiler/src/lower/lir_to_mc/arm64.vri` and `compiler/src/lower/lir_to_mc/x86_64.vri`.
4. Restrict SysV x86-64 allocatable colors in `compiler/src/target/lir_target_desc.vri` to non-argument callee-saved registers (`RBX`, `R13`, `R14`; `K=3`) so leaf functions cannot clobber live incoming argument registers (`RDI`, `RSI`, `RDX`).
5. Scope user-module `ExternFunc` registration to canonical module-qualified names (`<cur_mod>.<name>`) in Pass 2 (`compiler/src/semantic/symbols/walk.vri`), Pass 6 (`compiler/src/semantic/typecheck/registry.vri`), and AST-to-MIR (`compiler/src/lower/ast_to_mir.vri`, `layout/field_layout.vri`, `calls.vri`, `layout/type_infer.vri`) with `ffi_link_alias_register(canonical_name, link_target)` so consumer local Vir functions never collide with namespace-imported `@bind(c)` / `extern func` declarations.
6. Add permanent regression fixtures registered in `tests/spec_gap_contract/manifest.tsv` / `run_tests.sh`, bump compiler version once to `2026.2.38`, synchronize `compiler/generated/virc.vri`, rebuild `bin/virc`, and verify across all accessible targets.

### Out of Scope

- `linux-riscv64` standalone ELF binary encoder completion (tracked separately in `VIRC-ISS-0116`).
- `wasm32-wasi-p1` structured control-flow lowering (tracked in `VIRC-ISS-0114`).
- Enabling `@bind(c)` on Windows (preserves fail-closed `[E3104]` contract per `FFI-012` and `test_windows_conformance_gates.sh`).
- Language specification edits.

## 4. Current Architecture

- `elf.vri:335-406` maps all `ffi_source_is_os == 1` imports to `"libc.so.6"` only.
- `lir_codegen_x86/rt_stubs_math/stub_emit.vri:188-588` handles `MIR_INTR_PRINT`, `LIR_RT_PRINT_STR`, `LIR_RT_PRINT_FLOAT`, and `LIR_RT_BOOL_TO_STR`, but falls through to bare `ret` for `LIR_RT_PRINT_BOOL`.
- `lir_to_mc/arm64.vri:1205-1210` and `lir_to_mc/x86_64.vri:1513-1518` post-process only `float`/`f64` foreign call returns.
- `target/lir_target_desc.vri:36-69` returns `K=6` for SysV x86-64 leaf functions (`RBX, R13, R14, RDI, RSI, RDX`), while `lir_liveness.vri` and `lir_interference.vri` track only virtual registers.
- `semantic/symbols/walk.vri:241-264` and `lower/ast_to_mir.vri:73-88` register `ExternFunc` under bare `node.name` even inside user modules, whereas `FuncDef` uses `<cur_mod>.<name>`.

## 5. Proposed Architecture

1. **ELF `DT_NEEDED`:** Keep `elf_dynamic_library` returning `"libc.so.6"` for `ffi_source_is_os`, and in `elf_dynamic_prepare` on Linux (`g_elf_osabi != ELFOSABI_FREEBSD`) also append `"libm.so.6"` (deduplicated) whenever an import uses `ffi_source_is_os == 1`. Static pure-Vir ELFs (`nimp == 0`) remain untouched.
2. **x86-64 `rt_print_bool`:** Emit `"true\n"` (5 bytes) when `RDI != 0` and `"false\n"` (6 bytes) when `RDI == 0` via `g_x86_sys_write`, matching `LIR_RT_PRINT_STR` and ARM64 `emit_lir_rt_print_bool_stub`. Add matching `rt_print_bool` stub to `mc_printer/stubs_x86.vri`.
3. **FFI narrow integer return extension:** Immediately after foreign calls (`call_ffi_id >= 0`) on ARM64 and x86-64:
   - `i32`: `ARM64_SXTW x0, x0` / `X86_64_MOVSXD_R32 rax, rax`
   - `i16`: `ARM64_LSL_IMM x0, x0, 48` + `ARM64_ASR_IMM x0, x0, 48` / `X86_64_MOVSX_R16 rax, rax`
   - `i8`: `ARM64_LSL_IMM x0, x0, 56` + `ARM64_ASR_IMM x0, x0, 56` / `X86_64_MOVSX_R8 rax, rax`
   - `u32`: `ARM64_LSL_IMM x0, x0, 32` + `ARM64_LSR_IMM x0, x0, 32` / `X86_64_SHL_IMM rax, 32` + `X86_64_SHR_IMM rax, 32`
   - `u16`: `ARM64_LSL_IMM x0, x0, 48` + `ARM64_LSR_IMM x0, x0, 48` / `X86_64_MOVZX_R16 rax, rax`
   - `u8`, `bool`: `ARM64_LSL_IMM x0, x0, 56` + `ARM64_LSR_IMM x0, x0, 56` / `X86_64_MOVZX_R8 rax, rax`
4. **SysV x86-64 leaf palette:** Return `K=3` (`RBX, R13, R14`) for SysV x86-64 regardless of `is_leaf`, keeping Win64 (`K=5`, non-argument callee-saved `RBX, R13, R14, RDI, RSI`) and ARM64 unchanged.
5. **User-module `ExternFunc` canonical scoping:**
   - Pass 2 (`symbols/walk.vri`): when `is_user_module(g_pass2_cur_module) == 1`, register `ExternFunc` as `g_pass2_cur_module + "." + node.name` (matching `FuncDef`).
   - Pass 6 (`typecheck/registry.vri`): when `is_user_module(cur_mod) == 1`, index `ExternFunc` only in `g_pass6_extern_canon_*`, not in global bare `g_pass6_extern_buckets`.
   - AST-to-MIR (`ast_to_mir.vri`): when `is_user_module(g_ast_to_mir_cur_module) == 1`, compute `canonical_name = g_ast_to_mir_cur_module + "." + raw_name`, register `ffi_link_alias_register(canonical_name, ffi_link_alias_resolve(raw_name))`, and call `ffi_import_register(canonical_name, ...)`.
   - Update `resolve_callee_alias` (`field_layout.vri`), `calls.vri`, and `type_infer.vri` so both intra-module calls (`exp(...)` inside the provider) and cross-module qualified calls (`m.exp(...)`) resolve cleanly to `canonical_name`, while bare consumer `exp(...)` resolves solely to the consumer's local `func exp`.

## 6. Design Decisions

### Decision 1 — Emit `libm.so.6` alongside `libc.so.6` for default-OS Linux FFI

**Decision:** Add `"libm.so.6"` automatically when `ffi_source_is_os(source) == 1` on Linux ELF.
**Rationale:** Matches macOS `libSystem.B.dylib` semantics where standard C math functions need no manual library flag, avoids brittle function-name whitelists, and preserves static ELF output when no FFI is used.
**Alternatives considered:** Hardcoding a whitelist of math symbol names in `elf.vri`. Rejected because standard `libm` contains dozens of C99/POSIX symbols (`erf`, `fma`, `hypot`, `expm1`, `lgamma`, etc.).
**Trade-offs:** Default-OS Linux FFI binaries carry one extra standard glibc `DT_NEEDED` entry (`libm.so.6`), which is present on every glibc Linux system and does not break `test_elf_dynamic_ffi.sh`.

### Decision 2 — Restrict SysV x86-64 `target_desc_k` to 3 non-argument callee-saved registers

**Decision:** Remove the `is_leaf != 0 -> K=6` branch for SysV x86-64.
**Rationale:** The current IRC allocator does not model `PhysReg` interference against incoming argument registers or implicit `div`/`shift` operands. Removing `RDI`/`RSI`/`RDX` from the allocatable palette eliminates both prologue parameter clobbering and implicit-register corruption across all optimization levels with zero architectural churn.
**Alternatives considered:** Full `PhysReg` precoloring in `lir_liveness`/`lir_interference`. Deferred as a larger allocator redesign outside an urgent correctness fix.
**Trade-offs:** Slightly higher spill rate in complex SysV x86-64 leaf functions in exchange for 100% correctness.

### Decision 3 — Canonicalize user-module `ExternFunc` via existing `ffi_link_alias` mechanism

**Decision:** Reuse `ffi_link_alias_register` (`VIRC-ISS-0110`) to register user-module `ExternFunc` under `<module>.<name>` while linking external symbol `<raw_or_aliased_link_name>`.
**Rationale:** Completely isolates provider FFI symbols from consumer local functions in Pass 2, Pass 6, AST-to-MIR, MIR/LIR/MC, Mach-O, and ELF without reintroducing dot-suffix heuristics.
**Alternatives considered:** Post-hoc shadowing heuristics in `mc_encoder`. Rejected because Pass 2 would still emit `[E2004]` and backend FFI lookup could not distinguish local `_exp` from foreign `_exp`.
**Trade-offs:** Requires checking `g_ast_to_mir_cur_module + "." + callee` in `resolve_callee_alias` so helper functions inside the same provider module continue calling their own externs unqualified.

## 7. Implementation Plan

### Phase 1 — Backend & ELF Fixes (`elf.vri`, `stub_emit.vri`, `stubs_x86.vri`, `lir_target_desc.vri`, `lir_to_mc/{arm64,x86_64}.vri`)

- files/modules: `compiler/src/backend/elf.vri`, `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`, `compiler/src/ir/mc/mc_printer/stubs_x86.vri`, `compiler/src/target/lir_target_desc.vri`, `compiler/src/lower/lir_to_mc/arm64.vri`, `compiler/src/lower/lir_to_mc/x86_64.vri`.
- changes: Implement `libm.so.6` `DT_NEEDED`, x86-64 `rt_print_bool`, narrow FFI return sign/zero-extension, and SysV x86-64 `K=3`.
- expected result: Linux x86_64 and ARM64 ELF binaries resolve `libm`, print booleans, extend narrow FFI returns, and run leaf functions safely at `-O0`..`-O3`.

### Phase 2 — User-Module FFI Namespace Scoping (`symbols/walk.vri`, `typecheck/registry.vri`, `ast_to_mir.vri`, `field_layout.vri`, `calls.vri`, `type_infer.vri`)

- files/modules: semantic symbol/typecheck registration and AST-to-MIR FFI registration/resolution.
- changes: Scope user-module `ExternFunc` to `<cur_mod>.<name>` with `ffi_link_alias_register`.
- expected result: Whole-module namespace imports of `@bind(c)` and `extern func` coexist cleanly with same-named consumer local Vir functions without `[E2004]` or ABI corruption.

### Phase 3 — Regressions, Version Bump, Self-Host Rebuild, and Cross-Target Verification

- files/modules: `tests/spec_gap_contract/ffi_collision/*`, `tests/spec_gap_contract/manifest.tsv`, `compiler/version.json`, `compiler/generated/virc.vri`, `bin/virc`.
- changes: Add permanent regression cases (`FFI-024`, `FFI-025`, `FFI-026` covering whole-module `@bind(c)` shadow, whole-module `extern` shadow, and narrow `i32` negative FFI return + `print(bool)`), bump version to `2026.2.38`, sync and rebuild `bin/virc`, and run host + Linux x86_64 + Linux ARM64 + Windows x86_64 + macOS LibSystem verification.

## 8. Compatibility

- Source compatibility: Preserved; previously failing valid whole-module FFI shadow programs now compile and run as specified.
- ABI: Fixes SysV/AAPCS64 narrow integer return handling and Linux `libm` dynamic linking; preserves Mach-O, Win64, and fail-closed Windows `[E3104]` / RISC-V `[E3104]` contracts.
- Public stdlib API & parser: Unchanged.

## 9. Migration

No migration required.

## 10. Validation Plan

- Host macOS ARM64 (`-O0`..`-O3`): `spec_gap_contract` (`AI` 43/43, `FFI` 26/26 at `-O1`..`-O3`), `boundary_contract` (40/40), `alias-review` (6/6), `imported-ffi` (5/5), `review-manifest` (4/4), `probe-manifest` (1/1), `./run_tests.sh 3`, `7`, `12`, `15`, `31`.
- Cross-target runtime (`-O0` and `-O3`):
  - `linux-x86_64` (WSL2 `vir-windows`): full 30-case matrix WITHOUT `LD_PRELOAD` + `test_elf_dynamic_ffi.sh` invariants.
  - `linux-arm64` (`quizzman`): full 30-case matrix WITHOUT `LD_PRELOAD` + `test_elf_dynamic_ffi.sh` invariants.
  - `macos-arm64-libsystem`: full matrix + `test_macos_arm64_libsystem_contract.sh`.
  - `windows-x86_64` (`vir-windows`): 23-case runtime matrix + Windows `[E3104]` negative preservation.
- Governance & version policy: `sync_virc.py --check`, `bump_virc_version.py --check`, `test_virc_version_policy.py`, `vir-pass-check`, `test_registry_naming_gate.sh`, `./paper registry --check`, `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Intra-module helper inside a provider calling its own `extern func` unqualified could miss canonicalized FFI name | Medium | Medium | Update `resolve_callee_alias` & `find_func_ast` to check `<cur_mod>.<name>` in `ffi_import_find`, and cover with a provider-helper regression test |
| Extra `DT_NEEDED: libm.so.6` could affect strict ELF dynamic tests | Low | Medium | Run `tests/backend_convergence/test_elf_dynamic_ffi.sh` on both `linux-x86_64` and `linux-arm64` |
| SysV x86-64 `K=3` increases stack spills in large leaf functions | Low | Low | Verify `AI-042`, `AI-043`, `boundary`, and `WORKER` suites on `linux-x86_64` at `-O0` and `-O3` |

## 12. Rollback Strategy

Revert the touched compiler source modules, restore `compiler/version.json` to `2026.2.37`, re-run `tools/sync_virc.py`, and rebuild `bin/virc`.

## 13. Exit Criteria

- [x] Implementation completed across all five blockers;
- [x] Host and cross-target Linux x86_64 / Linux ARM64 / Windows x86_64 / macOS LibSystem suites pass;
- [x] All acceptance criteria of `VIRC-ISS-0115` satisfied with direct evidence;
- [x] `VIRC-RPT-0117` generated and accepted;
- [x] `VIRC-ISS-0115` moved to `CLOSED`, while `VIRC-ISS-0116` remains transparently `OPEN`.

## 14. Related Papers

- `VIRC-ISS-0115`
- `VIRC-RPT-0117`
- `VIRC-ISS-0116`
- `VIRC-ISS-0110`
- `STLB-ISS-0060`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-20 | Initial approved plan for `VIRC-ISS-0115`. |
| 2026-11-20 | Completed all phases, verified in `VIRC-RPT-0117`, and transitioned to `COMPLETED`. |
| 2026-11-20 | Linked VIRC-RPT-0117 |
