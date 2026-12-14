---
id: "VIRC-ISS-0115"
type: "ISSUE"
domain: "VIRC"
title: "Cross-target Linux ELF runtime, x86_64 leaf allocation, narrow FFI return extension, and whole-module FFI namespace shadowing blockers"
status: "CLOSED"
severity: "S1"
priority: "P1"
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
    - "VIRC-ISS-0116"
  plans:
    - "VIRC-PLN-0097"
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
  - "abi"
---

# VIRC-ISS-0115 — Cross-target Linux ELF runtime, x86_64 leaf allocation, narrow FFI return extension, and whole-module FFI namespace shadowing blockers

## 1. Summary

Cross-target runtime verification of `virc 2026.2.37` (SHA-256 `9f743fee9fe30bd4120d384d741007e613058a3951ff9c2865877ddfdf943852`) across `macos-arm64`, `linux-x86_64` (WSL2), `linux-arm64` (Debian aarch64), and `windows-x86_64` exposed five concrete compiler runtime/ABI blockers that prevent verified execution of tensor math, FFI, and whole-module FFI namespace shadowing programs:

1. **Linux ELF `DT_NEEDED` omits `libm.so.6` for default-OS FFI imports** (`linux-x86_64` & `linux-arm64`).
2. **`linux-x86_64` SysV runtime provider omits `LIR_RT_PRINT_BOOL`**, silently producing zero output for `print(bool)`.
3. **ARM64 and x86-64 FFI call lowering omit sign/zero-extension for narrow integer returns (`i32`, `i16`, `i8`, `u32`, `u16`, `u8`, `bool`)**, misinterpreting negative `i32` returns such as glibc `memcmp` as positive 64-bit integers.
4. **SysV x86-64 leaf register allocation assigns incoming argument registers (`RDI`, `RSI`, `RDX`) to virtual registers without `PhysReg` interference tracking**, causing sequential prologue copy clobbering (`mov rsi, rdi; mov rdi, rsi`) and `SIGSEGV` (`rc=139`) across all 6 tensor math tests at `-O0`.
5. **Whole-module namespace imports (`import mod as m`) of `@bind(c)` and `extern func` declarations collide with consumer local Vir functions of the same name**, producing silent miscompilation for `@bind(c)` (`0\n1107296256` on `macos-arm64`; `1\n4613303445314885481` on Linux) and spurious `[E2004]` duplicate-symbol errors for `extern func`.

## 2. Context

Host `macos-arm64` suites passed (`AI` 43/43, `FFI` 23/23 at `-O1`..`-O3`, `boundary` 40/40) because macOS bundles `libm` inside `libSystem.B.dylib`, macOS `memcmp` returns sign-extended 64-bit registers, ARM64 leaf allocation avoids argument registers (`X0..X7`), and ARM64 implements `LIR_RT_PRINT_BOOL`. Executing the same compiled fixtures on physical/remote Linux x86_64 (WSL2) and Linux ARM64 (Debian) plus adversarial whole-module FFI shadowing probes exposed all five defects immediately.

## 3. Expected Behavior

1. Linux ELF executables with default-OS C FFI imports (`ffi_source_is_os == 1`, including `stdlib/vir/math/basic.vri`, `tensor.vri`, and `@bind(c)` / `extern func` math calls) resolve standard C math symbols (`exp`, `log`, `sqrt`, `pow`, `fabs`, `tanh`, `erf`, etc.) without requiring `LD_PRELOAD=libm.so.6`, while pure Vir binaries remain static.
2. `print(true)` and `print(false)` on `linux-x86_64` print `true\n` and `false\n` at `-O0`..`-O3`, matching `macos-arm64`, `linux-arm64`, and `windows-x86_64`.
3. Foreign C calls returning narrow signed integers (`i32`, `i16`, `i8`) sign-extend into 64-bit registers (`sxtw`/`movsxd`, etc.), and narrow unsigned integers (`u32`, `u16`, `u8`, `bool`) zero-extend, so `memcmp(...) < 0` (`FFIEDGE-005`) evaluates to `true` on glibc Linux ARM64 and x86-64.
4. SysV x86-64 leaf functions never clobber live incoming argument registers (`RDI`, `RSI`, `RDX`, `RCX`, `R8`, `R9`), so all tensor tests (`AI-042`, `AI-043`, `TENSOR-STRIDE`, `API-EXP/LOG/TANH`) pass at `-O0` as well as `-O3`.
5. Whole-module namespace import (`import prov as m`) of exported `@bind(c)` or `extern func` symbols remains isolated inside `m`, allowing the consumer to define and call its own local `func exp(x: int) -> int` without `[E2004]` or ABI/symbol corruption on `macos-arm64`, `linux-x86_64`, and `linux-arm64`.

## 4. Actual Behavior

1. On both `linux-x86_64` and `linux-arm64`, 19/29 compiled binaries (`AI-042`, `AI-043`, `TENSOR-STRIDE`, `API-*`, `FFI-008`, `FFI-013..023`, `FFIEDGE-001`) fail at process start with `rc=127` (`undefined symbol: sqrt`/`exp`/`pow`/`fabs`) because `readelf -d` contains only `NEEDED [libc.so.6]`.
2. On `linux-x86_64` (`-O0` and `-O3`), `print(true)` / `print(false)` emit zero bytes (`FFI-008` drops `true`; `FFIEDGE-005` prints empty stdout; minimal probe prints `1|2|` instead of `1|true|false|2|`).
3. On `linux-arm64` (`-O0` and `-O3`), `FFIEDGE-005` prints `true\nfalse` instead of `true\ntrue` (`rc=0`).
4. On `linux-x86_64 -O0` (even with `LD_PRELOAD=/lib/x86_64-linux-gnu/libm.so.6`), all 6 tensor tests (`AI-042`, `AI-043`, `TENSOR-STRIDE`, `API-EXP/LOG/TANH`) crash with `SIGSEGV` (`rc=139`); at `-O3` the same 6 pass.
5. With `import audit.bindProv as m` + local `func exp(x: int) -> int: out x + 900 end.`, `m.exp(1.0) as int` and `exp(5)` print `0\n1107296256` on `macos-arm64` and `1\n4613303445314885481` on `linux-x86_64`/`linux-arm64` (`-O0`..`-O3`) instead of `2\n905`. With `extern func exp`, compilation fails with `[E2004]` and `[E3007]`.

## 5. Reproduction

On `virc 2026.2.37` (SHA-256 `9f743fee9fe30bd4120d384d741007e613058a3951ff9c2865877ddfdf943852`):

1. **Linux `libm.so.6`:** Compile `tests/spec_gap_contract/test_tensor_math_accuracy_contract.vri` with `--target linux-x86_64 -O3` or `--target linux-arm64 -O3` and run on Linux without `LD_PRELOAD` -> `rc=127`, `undefined symbol: sqrt`.
2. **`linux-x86_64` `rt_print_bool`:** Compile `print(1); print(true); print(false); print(2)` with `--target linux-x86_64 -O0` and run via `./tools/vir_linux_x86_runner.sh` -> prints `1\n2`.
3. **Narrow FFI return sign-extension:** Compile `tests/boundary_contract/ffiPacked.vri` with `--target linux-arm64 -O0` and run via `./tools/vir_linux_arm64_runner.sh` -> prints `true\nfalse`.
4. **`linux-x86_64 -O0` Tensor SIGSEGV:** Compile `docs/evidence/acceptance-2026-11-12/tensor-0060-audit/apiExpProbe.vri` with `--target linux-x86_64 -O0` and run on Linux with `LD_PRELOAD=/lib/x86_64-linux-gnu/libm.so.6` -> `SIGSEGV` at `mov qword ptr [r14], r13` after prologue `mov rsi, rdi; mov rdi, rsi`.
5. **Whole-module FFI namespace shadowing:** Import a module exporting `@bind(c) func exp(x: float) -> float end.` (or `extern func exp(x: float) -> float`) via `import audit.prov as m`, define local `func exp(x: int) -> int: out x + 900 end.`, and print `m.exp(1.0) as int` and `exp(5)`.

## 6. Evidence

- `CONFIRMED` (`compiler/src/backend/elf.vri:335-338, 391-406`): `elf_dynamic_library` maps `ffi_source_is_os(source) == 1` only to `"libc.so.6"`; `readelf -d` confirmed only `NEEDED [libc.so.6]`; adding `LD_PRELOAD=.../libm.so.6` immediately made `arm64_ai042` and `arm64_ffi018` pass.
- `CONFIRMED` (`compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri:188-588`): `emit_lir_rt_stubs_x86` omits `LIR_RT_PRINT_BOOL`, falling through to `else: cb = x86_emit_ret(cb)`. `compiler/src/ir/mc/mc_printer/stubs_x86.vri` also omits `rt_print_bool`.
- `CONFIRMED` (`compiler/src/lower/lir_to_mc/arm64.vri:1205-1210`, `compiler/src/lower/lir_to_mc/x86_64.vri:1513-1518`): FFI return handling converts only `float`/`f64`; disassembly of `ffiPacked.vri` shows `bl memcmp; mov x22, x0; movz x20, #0; cmp x22, x20; cset x20, lt` without `sxtw` (and `call memcmp; mov r13, rax; cmp r13, rbx; setl al` without `movsxd`).
- `CONFIRMED` (`compiler/src/target/lir_target_desc.vri:43, 62-68`): SysV x86-64 sets `K=6` for `is_leaf != 0` and maps colors 3..5 to `RDI(7)`, `RSI(6)`, `RDX(2)` despite `lir_liveness`/`lir_interference` not modeling `PhysReg` interference. `ptrace` on WSL2 caught `SIGSEGV` (`si_code=128`, `RIP=0x420959`, `R14=0x457591aa48480`) in `apiExp_O0.s:28661-28672` directly after `mov rsi, rdi; mov rdi, rsi; imul r14, r11`.
- `CONFIRMED` (`compiler/src/semantic/symbols/walk.vri:241-264`, `compiler/src/lower/ast_to_mir.vri:73-88`): Pass 2 registers `ExternFunc` under bare `node.name` even when `is_user_module(g_pass2_cur_module) == 1`, and `ast_to_mir.vri` registers user-module `ExternFunc` under bare `ast_node_name(child)` in `ffi_import_register`. Disassembly of `use_bind.vri` on `macos-arm64` shows local `_exp` emitted alongside `bl _exp; fmov x0, d0` at both call sites.

## 7. Scope

### Affected

- `compiler/src/backend/elf.vri`
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`
- `compiler/src/ir/mc/mc_printer/stubs_x86.vri`
- `compiler/src/lower/lir_to_mc/arm64.vri`
- `compiler/src/lower/lir_to_mc/x86_64.vri`
- `compiler/src/target/lir_target_desc.vri`
- `compiler/src/semantic/symbols/walk.vri`
- `compiler/src/semantic/typecheck/registry.vri`
- `compiler/src/lower/ast_to_mir.vri`
- `compiler/src/lower/ast_to_mir/layout/field_layout.vri`
- `compiler/src/lower/ast_to_mir/calls.vri`
- `compiler/src/lower/ast_to_mir/layout/type_infer.vri`

### Not affected / Unknown

- `linux-riscv64` standalone binary ELF emission is tracked separately in `VIRC-ISS-0116`.
- `wasm32-wasi-p1` structured control-flow lowering remains tracked in `VIRC-ISS-0114`.
- Windows `@bind(c)` fail-closed `[E3104]` contract (`FFI-012`, `test_windows_conformance_gates.sh` Gate 6a) and `windows-arm64` runtime execution (`VIRC-ISS-0071`) are out of scope and must remain preserved.

## 8. Impact

Blocks cross-target execution of `vir.math.tensor` (`STLB-ISS-0060`), `FFI-008`, `FFI-013..023`, `FFIEDGE-001/005`, and boolean printing on Linux x86_64 and Linux ARM64, and causes silent ABI/symbol corruption on macOS and Linux whenever a consumer defines a local function sharing a name with a namespace-imported `@bind(c)` symbol.

## 9. Preliminary Analysis

- `CONFIRMED`: All five root causes are localized in the compiler modules listed in Section 7 and are verified directly by disassembly, `readelf`, `ptrace`, and runtime probes on `macos-arm64`, `linux-x86_64`, and `linux-arm64`.
- `OBSERVED`: `tests/backend_convergence/test_elf_dynamic_ffi.sh` requires `NEEDED libc.so.6` for `bind_c` and requires pure Vir ELFs to stay static; emitting `libm.so.6` alongside `libc.so.6` only when `ffi_source_is_os(source) == 1` on Linux preserves both invariants.
- `NOT_VERIFIED`: FreeBSD runtime execution and Linux RISC-V64 execution (tracked in `VIRC-ISS-0116`).

## 10. Acceptance Criteria

- [x] **AC1 — Linux ELF `libm.so.6` resolution:** Default-OS FFI programs (`AI-042`, `AI-043`, `TENSOR-STRIDE`, `API-*`, `FFI-013..026`, `FFI-ELF-BINDC`, `FFIEDGE-001..005`) execute directly on `linux-x86_64` and `linux-arm64` at `-O0` and `-O3` without `LD_PRELOAD` (`30/30 PASS` on each), while pure Vir binaries remain static and `test_elf_dynamic_ffi.sh` invariants hold.
- [x] **AC2 — `linux-x86_64` `rt_print_bool`:** `print(true)` and `print(false)` emit exact `true\n` and `false\n` on `linux-x86_64` at `-O0` and `-O3` (`FLOAT-001`, `FFIEDGE-005`, `FFI-026`, `FFI-ELF-BINDC`).
- [x] **AC3 — Narrow FFI integer return extension:** ARM64 and x86-64 FFI call lowering sign-extend `i32`/`i16`/`i8` and zero-extend `u32`/`u16`/`u8`/`bool` returns; `FFIEDGE-005` (`memcmp`) passes `true\ntrue` and `FFI-026` passes `true\ntrue\ntrue\nfalse\n2\n99` on `macos-arm64`, `macos-arm64-libsystem`, `linux-arm64`, and `linux-x86_64` at `-O0` and `-O3`.
- [x] **AC4 — SysV x86-64 leaf register allocation safety:** All 6 tensor tests (`AI-042`, `AI-043`, `TENSOR-STRIDE`, `API-EXP/LOG/TANH`) plus `FFI-026` (`leafStorePair`) execute cleanly at `linux-x86_64 -O0` and `-O3` without `SIGSEGV` or argument-register clobbering.
- [x] **AC5 — Whole-module FFI namespace shadowing:** `FFI-024` (`@bind(c)`) and `FFI-025` (`extern func`) compile cleanly and print `2\n905\n2\n2` across `-O0`..`-O3` on `macos-arm64` and `-O0`/`-O3` on `macos-arm64-libsystem`, `linux-x86_64`, and `linux-arm64`, while preserving `FFI-013`..`FFI-023`, Group 3 (`102/102`), Group 12 (`63/63`), and Group 15 (`38/38`).
- [x] **AC6 — Registered regressions and compiler completion:** Permanent regression fixtures (`FFI-024`, `FFI-025`, `FFI-026`) registered in `tests/spec_gap_contract/manifest.tsv` / `./run_tests.sh 15`, compiler version bumped once to `2026.2.38` per `compiler/VERSIONING.md`, `compiler/generated/virc.vri` synchronized, `bin/virc` and `bin/virc.exe` rebuilt, and all host + cross-target + VPS gates verified in `VIRC-RPT-0117`.

## 11. Related Papers

### Issues

- `VIRC-ISS-0110`
- `VIRC-ISS-0116`
- `STLB-ISS-0060`

### Plans

- `VIRC-PLN-0097`

### Reports

- `VIRC-RPT-0117`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-20 | Initial issue created from cross-target runtime audit on `virc 2026.2.37` (`macos-arm64`, `linux-x86_64`, `linux-arm64`, `windows-x86_64`); linked `VIRC-PLN-0097` and `VIRC-ISS-0116`. |
| 2026-11-20 | Closed after fixing all five blockers (plus unmasked `stdlib/vir/str/string.vri:494` `str_repeat` length bug), adding regressions `FFI-024..026`, rebuilding `bin/virc` & `bin/virc.exe` (`2026.2.38`), and recording accepted cross-target verification in `VIRC-RPT-0117`. |
| 2026-11-20 | Linked VIRC-RPT-0117 |
