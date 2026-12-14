---
id: "VIRC-RPT-0117"
type: "REPORT"
domain: "VIRC"
title: "Cross-target runtime and ABI verification for VIRC-ISS-0115 on virc 2026.2.38"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0097"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "cross-target"
  - "linux"
  - "elf"
  - "ffi"
  - "regalloc"
  - "abi"
---

# VIRC-RPT-0117 — Cross-target runtime and ABI verification for VIRC-ISS-0115 on virc 2026.2.38

## 1. Executive Summary

All five cross-target compiler runtime and ABI blockers tracked in `VIRC-ISS-0115` have been fixed under `VIRC-PLN-0097`, synchronized into `compiler/generated/virc.vri`, version-bumped once to `2026.2.38` (`--official-baseline 2026.2`), rebuilt into `bin/virc` (`SHA-256: cae529776d041a6ee2d4bc4950f25ae9033b8a2e00631509859ae65661141a35`) and `bin/virc.exe` (`SHA-256: ad61a76c94816b6f894c1258950c5068bbda4bd0da8ab6b36e8190672beea109`), and independently verified across `macos-arm64`, `macos-arm64-libsystem`, `linux-x86_64` (WSL2, without `LD_PRELOAD`), `linux-arm64` (Debian 13 aarch64, without `LD_PRELOAD`), and `windows-x86_64` (Physical Windows 11 AMD64).

- `linux-x86_64` (NO `LD_PRELOAD`): **30/30 PASS at `-O0`**, **30/30 PASS at `-O3`**, plus **6/6 ELF dynamic/static/negative gates PASS**.
- `linux-arm64` (NO `LD_PRELOAD`): **30/30 PASS at `-O0`**, **30/30 PASS at `-O3`**, plus **6/6 ELF dynamic/static/negative gates PASS**.
- `macos-arm64-libsystem`: `test_macos_arm64_libsystem_contract.sh` **PASS** (`0` raw `svc #0x80` syscalls) + **30/30 PASS at `-O0`**, **30/30 PASS at `-O3`**.
- `macos-arm64`: `FFI` **26/26 PASS** (default and `-O1`..`-O3`; `FFI-024..026` PASS across `-O0`..`-O3`), `AI` **43/43 PASS** (`-O0`..`-O3`), `boundary_contract` **40/40 PASS** (`-O0`..`-O3`), `./run_tests.sh 3` **102/102**, `7` **65/65**, `12` **63/63**, `15` **38/38**, `31` **16/16**.
- `windows-x86_64` (Physical Windows 11 AMD64): **24/24 x64 conformance gate groups PASS** (including rebuilt `bin/virc.exe 2026.2.38` parity and self-hosted compile+run) and fail-closed `[E3104]` preserved on `FFI-012` and `FFI-024..026`.

## 2. Source Issues

- `VIRC-ISS-0115`

## 3. Source Plans

- `VIRC-PLN-0097`

## 4. Implementation Summary

1. **Linux ELF `DT_NEEDED: libm.so.6`:** Updated `elf_dynamic_prepare` in `compiler/src/backend/elf.vri` to append deduplicated `"libm.so.6"` alongside `"libc.so.6"` whenever a Linux ELF imports default-OS foreign symbols (`ffi_source_is_os(src) == 1` and `g_elf_osabi != ELFOSABI_FREEBSD`). Pure Vir executables (`nimp == 0`) remain static with no dynamic section.
2. **SysV x86-64 `LIR_RT_PRINT_BOOL` runtime stub:** Added `LIR_RT_PRINT_BOOL` emission (`"true\n"` / `"false\n"` via `g_x86_sys_write`) in `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` and matching `.globl rt_print_bool` assembly stub in `compiler/src/ir/mc/mc_printer/stubs_x86.vri`.
3. **Narrow FFI integer return extension:** Emitted explicit sign-extension (`i32`, `i16`, `i8`) and zero-extension (`u32`, `u16`, `u8`, `bool`) on return register `x0` / `rax` after foreign calls (`call_ffi_id >= 0`) in `compiler/src/lower/lir_to_mc/arm64.vri` and `compiler/src/lower/lir_to_mc/x86_64.vri`.
4. **SysV x86-64 leaf register allocation safety:** Removed the `is_leaf != 0 -> K=6` branch in `compiler/src/target/lir_target_desc.vri` so SysV x86-64 always allocates from non-argument callee-saved registers (`RBX`, `R13`, `R14`; `K=3`), eliminating prologue parameter clobbering (`mov rsi, rdi; mov rdi, rsi`) and `-O0` tensor `SIGSEGV`.
5. **User-module `ExternFunc` canonical scoping:** Scoped user-module `ExternFunc` registrations to `<cur_mod>.<name>` across Pass 2 (`compiler/src/semantic/symbols/walk.vri`), Pass 6 (`compiler/src/semantic/sem_pass6_typecheck.vri`, `compiler/src/semantic/typecheck/lookup.vri`, `compiler/src/semantic/typecheck/registry.vri`), and AST-to-MIR (`compiler/src/lower/ast_to_mir.vri`, `compiler/src/lower/ast_to_mir/context.vri`, `compiler/src/lower/ast_to_mir/layout/field_layout.vri`, `compiler/src/lower/ast_to_mir/layout/type_infer.vri`) using `ffi_link_alias_register` so whole-module namespace FFI imports (`@bind(c)` and `extern func`) never collide with consumer local Vir functions while intra-module helpers resolve to their own module first.
6. **Unmasked stdlib length-bearing bug in `str_repeat`:** Fixing user-module call precedence in `field_layout.vri` caused `module string`'s `StringNamespace.repeat` to call its own `string.str_repeat` instead of accidentally falling through to `string.legacy`'s bare `str_repeat`, exposing `stdlib/vir/str/string.vri:494` using `_strCstrLen(data)` instead of `str_byte_len(s)`. Fixed `stdlib/vir/str/string.vri:494` to use `str_byte_len(s)`, restoring `string_embedded_nul_e2e.vri` and Group 12 (`63/63 PASS`).
7. **Permanent regressions & version completion:** Added `FFI-024`, `FFI-025`, and `FFI-026` under `tests/spec_gap_contract/ffi_collision/`, registered them in `tests/spec_gap_contract/ffi_collision/module.list` and `tests/spec_gap_contract/manifest.tsv` (run automatically by `./run_tests.sh 15`), bumped `compiler/version.json` once to `2026.2.38`, synced `compiler/generated/virc.vri`, and rebuilt `bin/virc` and `bin/virc.exe`.

## 5. Changes by Component

### `compiler/src/backend/elf.vri`
- change: Emit deduplicated `DT_NEEDED: libm.so.6` alongside `libc.so.6` in `elf_dynamic_prepare` when `ffi_source_is_os(src) == 1` and `g_elf_osabi != ELFOSABI_FREEBSD`.
- reason: Default-OS C math symbols (`sqrt`, `exp`, `log`, `pow`, `fabs`, `tanh`, `erf`, etc.) reside in `libm.so.6` on glibc Linux.
- impact: Linux x86_64 and ARM64 binaries resolve math FFI symbols directly without `LD_PRELOAD`; pure Vir ELFs remain static.

### `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` and `compiler/src/ir/mc/mc_printer/stubs_x86.vri`
- change: Implemented `LIR_RT_PRINT_BOOL` machine-code stub and matching `rt_print_bool` assembly stub.
- reason: `emit_lir_rt_stubs_x86` omitted `LIR_RT_PRINT_BOOL` and emitted a bare `ret`.
- impact: `print(true)` and `print(false)` emit exact `true\n` and `false\n` on `linux-x86_64` at `-O0`..`-O3`.

### `compiler/src/lower/lir_to_mc/arm64.vri` and `compiler/src/lower/lir_to_mc/x86_64.vri`
- change: Emitted narrow integer return extension (`SXTW`/`SXTH`/`SXTB`/`UXTW`/`UXTH`/`UXTB` on ARM64; `MOVSXD_R32`/`MOVSX_R16`/`MOVSX_R8`/`MOV_R32`/`MOVZX_R16`/`MOVZX_R8` on x86-64) immediately after foreign calls (`call_ffi_id >= 0`).
- reason: C ABI permits undefined/zero upper bits in 64-bit return registers for `i32`/`i16`/`i8`/`u32`/`u16`/`u8`/`bool` returns.
- impact: Negative `i32` foreign returns such as glibc ARM64 `memcmp` compare `< 0` accurately.

### `compiler/src/target/lir_target_desc.vri`
- change: Removed the `is_leaf != 0 -> K=6` branch for SysV x86-64 so `target_desc_k` returns `3` (`RBX`, `R13`, `R14`).
- reason: IRC allocator lacks `PhysReg` interference against live incoming argument registers (`RDI`, `RSI`, `RDX`), causing prologue copy clobbering and `SIGSEGV` at `-O0`.
- impact: All SysV x86-64 leaf functions preserve incoming argument registers across `-O0`..`-O3`.

### `compiler/src/semantic/symbols/walk.vri`, `compiler/src/semantic/sem_pass6_typecheck.vri`, `compiler/src/semantic/typecheck/lookup.vri`, `compiler/src/semantic/typecheck/registry.vri`, `compiler/src/lower/ast_to_mir.vri`, `compiler/src/lower/ast_to_mir/context.vri`, `compiler/src/lower/ast_to_mir/layout/field_layout.vri`, `compiler/src/lower/ast_to_mir/layout/type_infer.vri`
- change: Qualified user-module `ExternFunc` symbols under `<cur_mod>.<name>`, pre-scanned top-level `ExternFunc` before lowering any function, preserved external linker names via `ffi_link_alias_register`, and prioritized current user-module functions/externs ahead of bare root names in Pass 6 and AST-to-MIR.
- reason: Whole-module imports of `@bind(c)` and `extern func` collided with same-named consumer local Vir functions, causing `[E2004]` or silent foreign-ABI miscompilation.
- impact: Whole-module FFI namespaces isolate foreign declarations cleanly across both `@bind(c)` and `extern func` while preserving intra-module helper calls and selective/aliased imports.

### `stdlib/vir/str/string.vri`
- change: Replaced `byte_len = _strCstrLen(data)` with `byte_len = str_byte_len(s)` in `str_repeat` (line 494).
- reason: Unmasked by fixing module-local call precedence in `field_layout.vri`; previously `StringNamespace.repeat` accidentally called `string.legacy`'s bare `str_repeat` when `string.legacy` was also imported.
- impact: `string.repeat` preserves embedded NUL bytes both standalone and alongside `string.legacy`.

### `tests/spec_gap_contract/ffi_collision/*`, `tests/spec_gap_contract/manifest.tsv`, `compiler/version.json`, `compiler/generated/virc.vri`, `bin/virc`, `bin/virc.exe`
- change: Added `boundMathHelper.vri`, `foreignMathHelper.vri`, `ffi_bind_namespace_shadow_e2e.vri` (`FFI-024`), `ffi_extern_namespace_shadow_e2e.vri` (`FFI-025`), `ffi_narrow_return_bool_leaf_e2e.vri` (`FFI-026`); bumped compiler version to `2026.2.38`; synchronized `compiler/generated/virc.vri`; rebuilt `bin/virc` and `bin/virc.exe`.
- reason: Permanent regression protection and single-bump version compliance (`compiler/VERSIONING.md`).
- impact: All five blockers are guarded permanently in `./run_tests.sh 15` and `tests/spec_gap_contract/manifest.tsv`.

## 6. Deviations from Plan

Two minor implementation refinements compared with `VIRC-PLN-0097`:
- **Planned:** Phase 1 mentioned shift-pairs (`LSL`+`ASR`/`LSR`) for narrow ARM64 returns in prose; **Actual:** Used the existing dedicated ARM64 MCOpcodes (`ARM64_SXTW`, `ARM64_SXTH`, `ARM64_SXTB`, `ARM64_UXTW`, `ARM64_UXTH`, `ARM64_UXTB`) and x86-64 MCOpcodes (`X86_64_MOVSXD_R32`, `X86_64_MOVSX_R16`, `X86_64_MOVSX_R8`, `X86_64_MOV_R32`, `X86_64_MOVZX_R16`, `X86_64_MOVZX_R8`) already supported by both encoders and printers. **Consequence:** Tighter 1-instruction codegen with zero new MCOpcodes required.
- **Planned:** `stdlib/vir/str/string.vri` was not initially listed in scope; **Actual:** Fixing module-local call precedence in `field_layout.vri` unmasked `string.vri:494` (`_strCstrLen` instead of `str_byte_len`), which was fixed in 1 line so Group 12 (`string_embedded_nul_e2e.vri`) and standalone `string.repeat` with embedded NUL pass 100%.

## 7. Verification

### Tests

| Test / Gate | Target / Opt | Result | Observed Evidence |
|---|---|---|---|
| `bin/virc --version` & `shasum -a 256 bin/virc` | `macos-arm64` | PASS | `virc 2026.2.38 (self-hosted)`, SHA-256 `cae529776d041a6ee2d4bc4950f25ae9033b8a2e00631509859ae65661141a35` |
| `sync_virc.py --check`, `bump_virc_version.py --check`, `test_virc_version_policy.py` | host | PASS | `virc.vri` identical; version policy PASS (`2026.2.38`, internal) |
| `./bin/vir-pass-check compiler/generated/virc.vri` | host | PASS | `0 errors across 5 gates` |
| `check_noncanonical_vir_syntax.pl` + `test_registry_naming_gate.sh` | host | PASS | 19 compiler/test files + `stdlib/vir/str/string.vri` PASS; 62 registry files PASS |
| `./bin/vir-test --manifest tests/spec_gap_contract/manifest.tsv --filter "FFI"` | `macos-arm64` default, `-O1`..`-O3` | PASS | `26/26 PASS` (default, `-O1`, `-O2`, `-O3`); at `-O0`: `25/26 PASS` (`FFI-024..026` PASS at `-O0`..`-O3`; pre-existing `FFI-008` `-O0` assembly oracle unchanged) |
| `./bin/vir-test --manifest tests/spec_gap_contract/manifest.tsv --filter "AI"` | `macos-arm64` `-O0`..`-O3` | PASS | `43/43 PASS` across `-O0`, `-O1`, `-O2`, `-O3` |
| `./bin/vir-test --manifest tests/boundary_contract/manifest.tsv` | `macos-arm64` `-O0`..`-O3` | PASS | `40/40 PASS` across `-O0`, `-O1`, `-O2`, `-O3` |
| Evidence manifests (`probe`, `review`, `imported-ffi`, `alias-review`) | `macos-arm64` `-O0`..`-O3` | PASS | `1/1`, `4/4`, `5/5`, `6/6` PASS across `-O0`..`-O3` |
| `tests/boundary_contract/test_runner_integrity.sh` + `tests/test_tensor_negative.sh` | `macos-arm64` | PASS | `10/10` runner integrity controls PASS; `6/6` negative tensor index tests PASS |
| `./run_tests.sh 3`, `7`, `12`, `15`, `31` | `macos-arm64` | PASS | Group 3: `102/102`; Group 7: `65/65`; Group 12: `63/63`; Group 15: `38/38`; Group 31: `16/16` |
| `tests/test_macos_arm64_libsystem_contract.sh` + 30-case matrix | `macos-arm64-libsystem` `-O0`, `-O3` | PASS | LibSystem contract PASS (`0` raw `svc #0x80`); `30/30 PASS` (`-O0`), `30/30 PASS` (`-O3`) |
| 30-case cross-target matrix + 6 ELF gates (WSL2 `vir-windows`, **NO `LD_PRELOAD`**) | `linux-x86_64` `-O0`, `-O3` | PASS | `30/30 PASS` (`-O0`), `30/30 PASS` (`-O3`); `explicit_libm`, `multi_provider`, `pure Vir static ELF`, `unreachable import pruned`, `missing_symbol`, `missing_provider`, `empty_provider`, `riscv64_unsupported` all PASS; `readelf -d` confirmed `libc.so.6` + `libm.so.6` on FFI ELF and no dynamic section on static ELF |
| `test_elf_dynamic_ffi.sh` `bind_c` / `explicit_libm` / `multi_provider` | `linux-x86_64` `-O0`..`-O3` | PASS (core 12/12; custom `.so` stack-arg step `BLOCKED` without `VIR_ELF_FFI_PROVIDER_SO`) | `12/12` O0–O3 dynamic ELF import & runtime checks PASS |
| 30-case cross-target matrix + 6 ELF gates (Debian 13 aarch64 `quizzman`, **NO `LD_PRELOAD`**) | `linux-arm64` `-O0`, `-O3` | PASS | `30/30 PASS` (`-O0`), `30/30 PASS` (`-O3`); all 6 ELF dynamic/static/negative gates PASS |
| `tests/windows_conformance/test_windows_conformance_gates.sh` + `FFI-024..026` `[E3104]` | `windows-x86_64` (Physical Windows 11 AMD64) | PASS (x64); `BLOCKED` (`windows-arm64` runtime per `VIRC-ISS-0071`) | `24/24` Physical Windows 11 x64 execution gate groups PASS; `bin/virc.exe 2026.2.38` SHA-256 `ad61a76c94816b6f894c1258950c5068bbda4bd0da8ab6b36e8190672beea109` verified; `FFI-024..026` rejected with `[E3104]` and no artifact |

### Regression

Permanent regression coverage added and wired into `tests/spec_gap_contract/manifest.tsv` (executed by `./run_tests.sh 15` and `min`/`full`):
- `FFI-024` (`tests/spec_gap_contract/ffi_collision/ffi_bind_namespace_shadow_e2e.vri`, `boundMathHelper.vri`): whole-module `@bind(c)` namespace import + same-named consumer local `func exp(x: int) -> int` + intra-module provider helpers before/after declaration (`2\n905\n2\n2`).
- `FFI-025` (`tests/spec_gap_contract/ffi_collision/ffi_extern_namespace_shadow_e2e.vri`, `foreignMathHelper.vri`): whole-module `extern func` namespace import + same-named consumer local `func exp(x: int) -> int` + intra-module provider helpers before/after declaration (`2\n905\n2\n2`).
- `FFI-026` (`tests/spec_gap_contract/ffi_collision/ffi_narrow_return_bool_leaf_e2e.vri`): narrow `i32` negative `memcmp` return sign-extension + `print(true)`/`print(false)` + default-OS `exp(1.0)` + 5-parameter leaf function (`true\ntrue\ntrue\nfalse\n2\n99`).

### Conformance

- Pure Vir Linux ELFs remain static (no `PT_INTERP`, `PT_DYNAMIC`, or `DT_NEEDED`).
- Windows `@bind(c)` `[E3104]` fail-closed contract and RISC-V ELF FFI `[E-FFI-ELF-UNSUPPORTED]` / float `[E3104]` fail-closed contracts remain intact.
- Module encapsulation (`./run_tests.sh 3`: `102/102 PASS`) and VPS paper validation (`./paper registry --check && ./paper validate`) pass cleanly.

## 8. Acceptance Criteria

- [x] **AC1 — Linux ELF `libm.so.6` resolution:** `AI-042`, `AI-043`, `TENSOR-STRIDE`, `API-EXP/LOG/TANH`, `FFI-013..026`, `FFI-ELF-BINDC`, `FFIEDGE-001..005` execute directly on `linux-x86_64` and `linux-arm64` at `-O0` and `-O3` without `LD_PRELOAD` (`30/30 PASS` on each target/opt level), while pure Vir binaries remain static.
- [x] **AC2 — `linux-x86_64` `rt_print_bool`:** `FLOAT-001` (30 bool outputs), `FFIEDGE-005`, `FFI-026`, and `FFI-ELF-BINDC` emit exact `true\n` and `false\n` on `linux-x86_64` at `-O0` and `-O3`.
- [x] **AC3 — Narrow FFI integer return extension:** ARM64 and x86-64 emit explicit sign/zero-extension for `i32`/`i16`/`i8`/`u32`/`u16`/`u8`/`bool` foreign returns; `FFIEDGE-005` (`true\ntrue`) and `FFI-026` (`true\ntrue\ntrue\nfalse\n2\n99`) pass on `macos-arm64`, `macos-arm64-libsystem`, `linux-arm64`, and `linux-x86_64` at `-O0` and `-O3`.
- [x] **AC4 — SysV x86-64 leaf register allocation safety:** `AI-042`, `AI-043`, `TENSOR-STRIDE`, `API-EXP/LOG/TANH`, and `FFI-026` (`leafStorePair`) pass at `linux-x86_64 -O0` and `-O3` with zero `SIGSEGV` or argument clobbering.
- [x] **AC5 — Whole-module FFI namespace shadowing:** `FFI-024` (`@bind(c)`) and `FFI-025` (`extern func`) pass `2\n905\n2\n2` across `-O0`..`-O3` on `macos-arm64` and `-O0`/`-O3` on `macos-arm64-libsystem`, `linux-x86_64`, and `linux-arm64`, while `FFI-013..023`, Group 3 (`102/102`), and Group 15 (`38/38`) remain 100% PASS.
- [x] **AC6 — Registered regressions and compiler completion:** `FFI-024..026` registered in `tests/spec_gap_contract/manifest.tsv` (`./run_tests.sh 15`), compiler bumped once to `2026.2.38`, `compiler/generated/virc.vri` synchronized, `bin/virc` and `bin/virc.exe` rebuilt and verified, VPS validation clean.

## 9. Known Limitations

- `NOT_VERIFIED`: `linux-riscv64` standalone ELF binary emission remains incomplete and is tracked transparently in open `VIRC-ISS-0116`.
- `NOT_VERIFIED`: `windows-arm64` runtime execution remains `BLOCKED` (no physical runner; structural PE/IAT/.pdata/.xdata verified) per open `VIRC-ISS-0071`.
- `NOT_VERIFIED`: `freebsd-*` runtime execution and custom-provider `VIR_ELF_FFI_PROVIDER_SO` 9-argument stack-ABI `.so` execution were not run in this environment; full `./run_tests.sh full` was not run (targeted groups `3`, `7`, `12`, `15`, `31` + all cross-target matrices were executed).
- Pre-existing unrelated issues remain unchanged and out of scope: `FFI-008` `-O0` assembly oracle on `macos-arm64` (passes default and `-O1`..`-O3`; note `FFI-008` itself calls Darwin `syscall(20)` so Linux uses portable `ffi_elf_dynamic_bind_c_e2e.vri`), `VIRC-ISS-0114` (`wasm32-wasi-p1` structured control flow), and `VIRC-ISS-0105` (async/port contracts).

## 10. Remaining Work

Out-of-scope follow-ups remain tracked in their dedicated open issues:
- `VIRC-ISS-0116` (`OPEN`): `linux-riscv64` standalone ELF binary encoder completion.
- `VIRC-ISS-0114` (`OPEN`): `wasm32-wasi-p1` structured control-flow lowering.
- `VIRC-ISS-0071` (`OPEN`): `windows-arm64` physical execution runner.

## 11. Conclusion

READY_FOR_CLOSE

All six acceptance criteria of `VIRC-ISS-0115` are verified with direct host and cross-target execution evidence on `bin/virc 2026.2.38` and `bin/virc.exe 2026.2.38`.

## 12. Related Papers

- `VIRC-ISS-0115`
- `VIRC-PLN-0097`
- `VIRC-ISS-0116`
- `VIRC-ISS-0110`
- `STLB-ISS-0060`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-20 | Initial accepted verification report closing `VIRC-ISS-0115` on `virc 2026.2.38`. |
