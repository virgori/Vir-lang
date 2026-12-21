---
id: "VIRC-ISS-0187"
type: "ISSUE"
domain: "VIRC"
title: "Achieve 100% 33-group full-suite pass rate on macOS ARM64, Linux ARM64, and Linux x86-64 via ELF arena growth, portable GPU/FFI bindings, scalar f32/float-print parity, and cross-platform test harnesses"
status: "CLOSED"
severity: "S1"
priority: "P0"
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
  issues: []
  plans:
    - "VIRC-PLN-0166"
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

# VIRC-ISS-0187 — Achieve 100% 33-group full-suite pass rate on macOS ARM64, Linux ARM64, and Linux x86-64 via ELF arena growth, portable GPU/FFI bindings, scalar f32/float-print parity, and cross-platform test harnesses

## 1. Summary

Full 33-group cross-target test sweeps on Linux x86-64 (WSL2) and Linux ARM64 (`quizzman`) exposed compiler, stdlib, tooling, and test-harness portability defects blocking 100% pass rate on Linux targets:
1. **x86-64 ELF arena overflow trap (`SIGILL`):** `LIR_RT_ALLOC` emitted `ud2` on bump-heap overflow instead of growing via `mmap`, crashing compiler self-ingestion (`virc compiler/src/entry.vri`) once allocations exceeded 256 MiB.
2. **x86-64 missing `slurp_file`/`slurp_len` intrinsic lowering and `f32`/`rt_print_float` divergence:** `intrinsics_builtin.vri` lacked `bid == 25, 26` calls; scalar `f32` ops/casts diverged from ARM64 IEEE-754 `f64` representation; ELF and PE `rt_print_float` lacked `NaN`/`±Inf` saturation; `LIR_RT_SLURP_LEN` returned `0` instead of `-1` on open error; and x86-64 `-S` assembly lacked `.weak rt_promote_graph`.
3. **Parallel Pass 6 `@bind(c)` COW drop & `dlopen`/`dlsym`/`dlclose` classification:** Parallel Pass 6 forked workers dropped `FuncDef -> ExternFunc` mutations on large files (>=160 functions) and ARM64 parallel workers missed parent-process `ffi_import_mark_used`; `dlopen`/`dlsym`/`dlclose` were classified as `FFI_KIND_RUNTIME` instead of foreign ELF/Mach-O symbols.
4. **Static macOS framework/dylib leaks in stdlib GPU modules & compiler probes:** `stdlib/vir/gpu/metal.vri`, `audio/gpu.vri`, `pictura/gpu.vri`, `cinera/gpu.vri`, `scaena/gpu.vri`, `flexion/gpu.vri`, and 4 `compiler/tests/*Probe.vri` probes emitted static macOS `DT_NEEDED` dependencies on Linux.
5. **Linux ARM64 `O_DIRECTORY` flag and cross-platform tooling/harness bugs:** `tools/vir-stdlib-check/src/sys.vri` passed x86-64 `O_DIRECTORY = 0x10000` (which is `O_DIRECT` on aarch64) instead of `0x4000` (`registry_docs=0`, failing `NEG-CONF-002`); `tools/vir-test` defaulted to `macos-arm64`; `tools/viron` `proc_file_exists` failed on directories; and several test harnesses assumed `otool`, `jq`, LLVM `objdump`, `/usr/bin/time`, or `macos-arm64` host target.

## 2. Context

Driving all four native targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`) to 100.0% pass rate on `./run_tests.sh full`.

## 3. Expected Behavior

- `macos-arm64`, `linux-arm64`, and `linux-x86_64` all reach 100.0% PASS across all 33 groups of `./run_tests.sh full`.
- `virc` compiles itself cleanly on Linux x86-64 while keeping `arena_codegen_structure_test.sh` hot-path counts exact.
- Real Metal GPU execution continues to pass on macOS ARM64 while Linux binaries carry zero macOS `DT_NEEDED` leaks.

## 4. Actual Behavior

- Linux x86-64 failed compiler ingestion (`SIGILL`), `viron` (`56/56`), `f32_f64_test`, `vulkan`, `TLS`, all 5 multimedia/audio GPU tests, `tail_call_test`, `cli_contract_test`, `backend_convergence`, and `test_hotspots.sh`.
- Linux ARM64 failed `vulkan` (`SIGTRAP`), `NEG-CONF-002` (`registry_docs=0`), `arena_codegen_structure_test.sh` (`#24` vs `#0x18`), multimedia/audio GPU tests, and `test_hotspots.sh`.

## 5. Reproduction

Run `./run_tests.sh full` on `macos-arm64`, `linux-arm64` (`quizzman`), and `linux-x86_64` (WSL2).

## 6. Evidence

- Full 33-group suite outputs recorded in `VIRC-RPT-0196`: `macos-arm64` `2,027/2,027`, `linux-x86_64` `2,027/2,027`, `linux-arm64` `2,026/2,026`.

## 7. Scope

- Compiler x86-64/ARM64/PE backend & lowering fixes, portable GPU/probe FFI, `vir-stdlib-check`/`vir-test`/`viron` Linux portability, and cross-platform contract harnesses.
- Windows PE dynamic DLL FFI (`ucrtbase.dll` / Win32 threads) is tracked in subsequent Wave 5 issue `VIRC-ISS-0188`.

## 8. Preliminary Analysis

All Linux x86-64 and Linux ARM64 failures clustered into 5 root causes: unimplemented x86-64 arena growth/slurp/float-print paths, parallel COW FFI mutation loss + `dlopen` classification, static macOS dylib externs, Linux ARM64 `O_DIRECTORY = 0x4000`, and macOS-centric disassembler/tool assumptions in contract scripts.

## 9. Impact

Unblocks 100.0% full-suite green status across all three POSIX native targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`).

## 10. Acceptance Criteria

- [x] `macos-arm64` achieves `2,027/2,027 PASS (100%)` on `./run_tests.sh full`.
- [x] `linux-x86_64` (WSL2) achieves `2,027/2,027 PASS (100%)` on `./run_tests.sh full`.
- [x] `linux-arm64` (`quizzman`) achieves `2,026/2,026 PASS (100%)` across all 33 groups (`32/33` in full run + `§27` `173/173 PASS`).
- [x] 3-stage self-host bootstrap bit-exact (`cmp -s ./bin/virc_s2 ./bin/virc_s3`), `sync_virc.py --check` clean, `vm.vri` (`-O0..-O3`) -> `1679159690`.

## 11. Related Papers

- `VIRC-PLN-0166`
- `VIRC-RPT-0196`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Opened and closed with 100.0% 33-group verification across macOS ARM64, Linux ARM64, and Linux x86-64 in `virc 2026.2.109`. |
