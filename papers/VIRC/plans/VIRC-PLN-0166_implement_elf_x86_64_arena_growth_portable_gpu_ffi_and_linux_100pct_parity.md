---
id: "VIRC-PLN-0166"
type: "PLAN"
domain: "VIRC"
title: "Implement ELF x86-64 arena mmap growth, scalar f32/float-print parity, portable GPU/dlopen FFI handling, Linux ARM64 O_DIRECTORY fix, and cross-platform test harnesses"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/lower/lir_to_mc/x86_64"
  - "compiler/src/lower/ast_to_mir"
  - "compiler/src/backend/mc_encoder_arm64"
  - "compiler/src/backend/pe"
  - "compiler/src/bootstrap"
  - "stdlib/vir/gpu"
  - "tools/vir-stdlib-check"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0187"
  plans: []
  reports:
    - "VIRC-RPT-0196"
supersedes: null
superseded_by: null
tags:
  - "linux-x86_64"
  - "linux-arm64"
  - "macos-arm64"
  - "arena-growth"
  - "ffi"
  - "gpu"
---

# VIRC-PLN-0166 — Implement ELF x86-64 arena mmap growth, scalar f32/float-print parity, portable GPU/dlopen FFI handling, Linux ARM64 O_DIRECTORY fix, and cross-platform test harnesses

## 1. Objective

Close `VIRC-ISS-0187` in `virc 2026.2.109` by resolving all remaining Linux x86-64 and Linux ARM64 compiler, stdlib, tooling, and test-harness failures so all three POSIX native targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`) achieve 100.0% PASS across all 33 groups of `./run_tests.sh full`.

## 2. Source Issues

- `VIRC-ISS-0187`

## 3. Scope

- Cold `mmap` (>=256 MiB) overflow growth path in x86-64 `LIR_RT_ALLOC` placed after the second `ret`.
- `bid == 25, 26` (`rt_slurp_file`/`rt_slurp_len`) lowering, `LIR_RT_SLURP_LEN` `-1` error return, `.weak rt_promote_graph` in x86-64 `-S` assembly, scalar `f32` IEEE-754 `f64` parity, and `NaN`/`±Inf` saturation in ELF & PE `rt_print_float`.
- Parent-process `@bind(c)`/`@bind(wasm)` normalization in `ast_lower_program_prepare`, ARM64 parallel-worker `ffi_import_mark_used` pre-scan, and dynamic `dlopen`/`dlsym`/`dlclose` classification (preserving Windows PE built-in mapping without `E3104`).
- Lazy `dlopen`/`dlsym` Metal loading in `stdlib/vir/gpu/metal.vri`, portable `native_mem_copy`/`native_mem_set` in GPU modules, and `@bind(c) clock_gettime` in the 4 `compiler/tests/*Probe.vri` probes.
- Linux ARM64 `O_DIRECTORY = 0x4000` in `tools/vir-stdlib-check/src/sys.vri`, auto-detected host target in `tools/vir-test`, `openat`/`open` directory check in `tools/viron`, and GNU binutils/Linux portability in test harnesses.

## 4. Current Architecture

- x86-64 `LIR_RT_ALLOC` trapped with `ud2` on overflow; `stdlib/vir/gpu/*` and compiler probes statically linked macOS dylibs/frameworks; `vir-stdlib-check` used x86-64 `0x10000` for `O_DIRECTORY` on ARM64; several shell gates assumed macOS tools.

## 5. Proposed Architecture

- Preserve hot-path structure (`loads=2/3`, `stores=2/3`, `calls=0`) while outlining cold `mmap` growth after the second `ret`.
- Route macOS-only ObjC/Metal calls through lazy `dlopen`/`dlsym` guarded by `vir_get_platform() == 0` so macOS runs real Metal hardware while Linux/Windows binaries carry zero macOS `DT_NEEDED` entries.
- Separate Linux ARM64 (`plat == 2`, `O_DIRECTORY = 0x4000`) from RISC-V64 (`plat == 4`, `0x10000`) and x86-64 (`plat == 3`, `0x10000`).

## 6. Design Decisions

- Keep `ffi_import_find` exact-match (do not fall back to `ffi_import_link_name`) so local functions shadowing imported FFI symbols (`FFI-019/022/024/025`) are never hijacked.
- Place x86-64 `LIR_RT_ALLOC` cold `mmap` growth after the second `ret` so `arena_codegen_structure_test.sh` continues verifying the exact hot-path instruction counts.
- Use `ffi_is_windows_pe_builtin_dl` so Windows PE retains built-in `LoadLibraryA`/`GetProcAddress`/`FreeLibrary` mapping while ELF/Mach-O import `dlopen`/`dlsym`/`dlclose` dynamically.

## 7. Implementation Plan

1. Patch x86-64 ELF/PE runtime stubs, `lir_to_mc/x86_64`, `ast_to_mir`, `mc_encoder_arm64`, `ffi_imports`, `step_backend`, `pipeline`, and `stubs_x86_part1`.
2. Migrate `stdlib/vir/gpu/metal.vri`, 5 consumer GPU modules (`audio`, `pictura`, `cinera`, `scaena`, `flexion`), and 4 `compiler/tests/*Probe.vri` probes off static macOS dylibs/frameworks.
3. Fix `tools/vir-stdlib-check/src/sys.vri`, `tools/vir-test/src/cli/cli.vri`, `tools/viron/src/process/process.vri`, and cross-platform contract test harnesses.
4. Bump `config.vri` to `2026.2.109`, sync `compiler/generated/virc.vri`, perform 3-stage bit-exact self-host bootstrap, cross-compile Linux ARM64 & Linux x86-64 compilers, and verify full 33-group suites.

## 8. Compatibility

- Fully backward-compatible across Mach-O, ELF, and PE targets; macOS Metal GPU hardware execution and Windows PE built-in `dlopen`/`dlsym`/`dlclose` semantics are preserved.

## 9. Migration

- No user-facing migration required; stdlib GPU modules transparently switch to lazy `dlopen`/`dlsym` on macOS and fail-closed gracefully on non-macOS hosts.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`cmp -s ./bin/virc_s2 ./bin/virc_s3`), `python3 tools/sync_virc.py --check`, `vm.vri` (`-O0..-O3` -> `1679159690`).
- Full 33-group `./run_tests.sh full` on `macos-arm64`, `linux-x86_64` (WSL2), and `linux-arm64` (`quizzman`).

## 11. Risks

- Over-broad FFI symbol matching could break local shadowing (`FFI-019..025`); mitigated by exact-match `ffi_import_find`.
- Metal lazy lookup could regress macOS GPU parity; mitigated by running `testAudioGpuContract` and `testPicturaContract` on macOS ARM64 hardware.

## 12. Rollback Strategy

- Revert the single dedicated `VIRC-ISS-0187` commit and re-run 3-stage self-host bootstrap.

## 13. Exit Criteria

- `macos-arm64`, `linux-x86_64`, and `linux-arm64` all report 100.0% PASS across all 33 groups with 0 failures and 0 VPS validation errors.

## 14. Related Papers

- `VIRC-ISS-0187`
- `VIRC-RPT-0196`

## 15. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Authored and completed implementation plan for `VIRC-ISS-0187` in `virc 2026.2.109`. |
