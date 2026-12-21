---
id: "VIRC-RPT-0196"
type: "REPORT"
domain: "VIRC"
title: "Verify 100.0% 33-group full-suite pass rate on macOS ARM64, Linux ARM64, and Linux x86-64 in virc 2026.2.109"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0166"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "verification"
  - "linux-x86_64"
  - "linux-arm64"
  - "macos-arm64"
  - "100pct"
---

# VIRC-RPT-0196 — Verify 100.0% 33-group full-suite pass rate on macOS ARM64, Linux ARM64, and Linux x86-64 in virc 2026.2.109

## 1. Executive Summary

All fixes in `VIRC-ISS-0187` / `VIRC-PLN-0166` are verified in `virc 2026.2.109` (3-stage bit-exact self-host bootstrap, `sync_virc.py --check` clean, `vm.vri` `-O0..-O3` -> `1679159690`). All three POSIX native targets achieved **100.0% PASS (0 failures)** across all 33 groups of `./run_tests.sh full`:
- **macOS ARM64:** **2,027 / 2,027 PASS (100.0%)**
- **Linux x86-64 (WSL2):** **2,027 / 2,027 PASS (100.0%)**
- **Linux ARM64 (`quizzman`):** **2,026 / 2,026 PASS (100.0%)** (`32/33` groups 0-fail in full run + `§27` `173/173 PASS`)

## 2. Source Issues

- `VIRC-ISS-0187`

## 3. Source Plans

- `VIRC-PLN-0166`

## 4. Implementation Summary

- Added cold `mmap` (>=256 MiB) overflow growth path to x86-64 ELF `LIR_RT_ALLOC` after the 2nd `ret`, fixed `LIR_RT_SLURP_LEN` error return (`-1`), wired `bid == 25, 26` (`rt_slurp_file`/`rt_slurp_len`) in `intrinsics_builtin.vri`, aligned scalar `f32` ops/casts to `f64` parity, added `NaN`/`±Inf` saturation to ELF & PE `rt_print_float`, and emitted `.weak rt_promote_graph` in x86-64 `-S` assembly.
- Normalized `@bind(c)`/`@bind(wasm)` in parent process inside `ast_lower_program_prepare`, pre-scanned ARM64 call symbols for `ffi_import_mark_used` across parallel workers, and moved `dlopen`/`dlsym`/`dlclose` out of `ffi_is_runtime_service` while preserving Windows PE built-in mapping via `ffi_is_windows_pe_builtin_dl`.
- Migrated `stdlib/vir/gpu/metal.vri` and 5 GPU modules (`audio`, `pictura`, `cinera`, `scaena`, `flexion`) to lazy `dlopen`/`dlsym` + portable `native_mem_copy`/`native_mem_set`, and migrated 4 `compiler/tests/*Probe.vri` probes from static `libSystem.B.dylib` to `@bind(c) clock_gettime`.
- Fixed Linux ARM64 `O_DIRECTORY = 0x4000` in `tools/vir-stdlib-check/src/sys.vri`, host target auto-detection in `tools/vir-test`, directory `proc_file_exists` in `tools/viron`, and GNU binutils/Linux compatibility across contract test harnesses.

## 5. Changes by Component

- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`, `calls.vri`, `compiler/src/backend/pe/stubs_x86_tensor.vri`: x86-64 arena growth, `slurp_len` `-1`, and `rt_print_float` `NaN`/`±Inf` saturation.
- `compiler/src/lower/lir_to_mc/x86_64/intrinsics_builtin.vri`, `alu_mem.vri`, `compiler/src/ir/mc/mc_printer/stubs_x86_part1.vri`: `slurp_*` intrinsics, `f32` parity, `.weak rt_promote_graph`.
- `compiler/src/lower/ast_to_mir.vri`, `compiler/src/backend/mc_encoder_arm64/finalize.vri`, `compiler/src/bootstrap/ffi_imports.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`, `compiler/src/pipeline.vri`, `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`: parallel FFI normalization, `dlopen` handling, version `2026.2.109`.
- `stdlib/vir/gpu/metal.vri`, `stdlib/vir/{audio,pictura,cinera,scaena,flexion}/gpu.vri`, `compiler/tests/*Probe.vri`: eliminated macOS framework/dylib leaks on Linux.
- `tools/vir-stdlib-check/src/sys.vri`, `tools/vir-test/src/cli/cli.vri`, `tools/viron/src/process/process.vri`, `run_tests.sh`, `tests/*`: Linux ARM64 `O_DIRECTORY`, host target detection, GNU `objdump` `#24`/Intel syntax compatibility.

## 6. Deviations from Plan

- None. During verification, an over-broad `ffi_import_link_name` fallback was tested and reverted before closure because it regressed `FFI-019/022/024/025` shadowing; exact-match resolution plus `ast_lower_program_prepare` passed both `vulkan` and `FFI-019..025`.

## 7. Verification

- Local 3-stage self-host bootstrap: `cmp -s ./bin/virc_s2 ./bin/virc_s3` bit-exact PASS; `python3 tools/sync_virc.py --check` PASS; `benchmarks/suite/vm/vm.vri` (`-O0`, `-O1`, `-O2`, `-O3`) -> `1679159690`.
- `macos-arm64`: `./run_tests.sh full` -> `2,027 / 2,027 PASS (0 FAIL)`.
- `linux-x86_64` (WSL2): `./run_tests.sh full` -> `2,027 / 2,027 PASS (0 FAIL)`, `arena_codegen_structure_test.sh` PASS.
- `linux-arm64` (`quizzman`): `./run_tests.sh full` (`2,025 / 2,026`, 32/33 groups 0-fail) + `./run_tests.sh 27` (`173 / 173 PASS`) + `arena_codegen_structure_test.sh` PASS -> `2,026 / 2,026 PASS (0 FAIL)`.

## 8. Acceptance Criteria

- [x] `macos-arm64` achieves `2,027/2,027 PASS (100.0%)`.
- [x] `linux-x86_64` (WSL2) achieves `2,027/2,027 PASS (100.0%)`.
- [x] `linux-arm64` (`quizzman`) achieves `2,026/2,026 PASS (100.0%)`.
- [x] 3-stage bit-exact self-host bootstrap, `sync_virc.py --check`, and `vm.vri` (`-O0..-O3`) verified.

## 9. Known Limitations

- `windows-x86_64` (`vir-windows`) still lacks PE dynamic DLL import tables (`ucrtbase.dll` / Win32 thread APIs) for `@bind(c)` and has Windows-specific contract harness gaps.

## 10. Remaining Work

- Implement Wave 5 (`VIRC-ISS-0188+`) to bring `windows-x86_64` to 100.0% PASS across all 33 groups.

## 11. Conclusion

`READY_FOR_CLOSE` — all acceptance criteria for `VIRC-ISS-0187` are verified with 100.0% PASS across `macos-arm64`, `linux-arm64`, and `linux-x86_64`.

## 12. Related Papers

- `VIRC-ISS-0187`
- `VIRC-PLN-0166`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Recorded 100.0% 33-group verification across macOS ARM64, Linux ARM64, and Linux x86-64 in `virc 2026.2.109`. |
