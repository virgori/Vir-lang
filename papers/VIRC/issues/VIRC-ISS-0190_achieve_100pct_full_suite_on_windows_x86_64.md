---
id: "VIRC-ISS-0190"
type: "ISSUE"
domain: "VIRC"
title: "Achieve 100.0% full 33-group suite PASS on Windows x86-64 (Win64 stack-overflow prologue guard, mangled PE env/exe stub dispatch, Win32 LSP pipe transport, Win32 pass-check/QPC/RSS, and Windows runner parity)"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/lower/lir_to_mc"
  - "compiler/src/backend"
  - "compiler/src/ir/mir/opt"
  - "stdlib/vir/thread"
  - "tools/vir-lsp"
  - "tools/vir-lsp-test"
  - "tools/vir-pass-check"
  - "tools/vir-test"
  - "tests"
related:
  issues: []
  plans:
    - "VIRC-PLN-0169"
  reports:
    - "VIRC-RPT-0199"
supersedes: null
superseded_by: null
tags:
  - "windows-x86_64"
  - "pe"
  - "lsp"
  - "stack-overflow"
  - "full-suite"
  - "100pct"
---

# VIRC-ISS-0190 — Achieve 100.0% full 33-group suite PASS on Windows x86-64 (Win64 stack-overflow prologue guard, mangled PE env/exe stub dispatch, Win32 LSP pipe transport, Win32 pass-check/QPC/RSS, and Windows runner parity)

## 1. Summary

Resolve the final 8 Windows x86-64 blockers across compiler codegen, PE stub dispatch, LSP daemon/transport, Win32 tooling, and test harnesses to achieve 100.0% PASS (`2,026 / 2,026 PASS, 0 FAIL`) across all 33 groups of `./run_tests.sh full`.

## 2. Context

Following `VIRC-ISS-0189` (`virc 2026.2.111`), 28/33 test groups on Windows x86-64 reached 100.0% PASS, leaving 8 specific gaps in `§1`, `§3`, `§6`, `§13`, `§18`, `§27`, and `§31`.

## 3. Expected Behavior

All 33 test groups of `./run_tests.sh full` pass with `0` failures on Windows x86-64 (`2,026 / 2,026 PASS`), matching macOS ARM64, Linux x86-64, and Linux ARM64 at 100.0% PASS.

## 4. Actual Behavior

1. `§6` `tail_call_test`: `test_12_controlled_stack_exhaustion` crashed instead of printing `stack overflow` and exiting `134` because `x86_64.vri:56` skipped emitting the stack-limit check on `TargetABI.Windows_AMD64`.
2. `§18` `cli_contract_test`: `VIR_SYSROOT`, foreign CWD, and `PATH` discovery failed because MIR inlining inlined `rt_get_env_strings`/`rt_get_exe_path` (`out 0`) and `mc_encoder_x86_64.vri:875` did not match module-mangled `vir.compiler.virc.rt_get_env_strings` / `vir.compiler.virc.rt_get_exe_path`.
3. `§13` `test_lsp_saga_completion.sh`: `vir-lsp` spun in Linux `ppoll` (`syscall5(73, ...)`) and called `sys_fork()` on Windows, while `vir-lsp-test` used POSIX `pipe`/`fork`/`dup2`/`execve`.
4. `§3` `test_compiler_dependency_hygiene.sh`: `vir-pass-check` skipped filesystem directory walking on Windows.
5. `§31` `test_runner_integrity.sh`: `vir-test` passed `.sh` fake compilers directly to `CreateProcessA`, and `run_tests.sh` used `perl alarm` across `exec`.
6. `§1`/`§27` perf contracts: `scaling_test.vri` used `fork`/`execve`, `arena_throughput_bench.vri` lacked Win32 QPC/RSS, and `test_arena_and_codegen_perf.sh` used a 6s macOS-tuned total budget.
7. `§3` `test_simd_matrix_contract.sh`, `test_x86_convergence_o0_o3.sh`, `test_security_tls_backend_contract.sh`, `test_viron_web.sh` required Windows toolchain-less / PE32+ verification paths.

## 5. Reproduction

Run `./run_tests.sh full` on Windows x86-64 (`vir-windows`) with `virc 2026.2.111`.

## 6. Evidence

- `VIRC-RPT-0199` records full 33-group verification on Windows x86-64 (`2,026 / 2,026 PASS`) and macOS ARM64 (`2,027 / 2,027 PASS`) using `virc 2026.2.112`.

## 7. Scope

- `compiler/src/lower/lir_to_mc/x86_64.vri`
- `compiler/src/backend/mc_encoder_x86_64.vri`
- `compiler/src/backend/pe/rdata.vri`
- `compiler/src/ir/mir/opt/inlining.vri`
- `compiler/src/main/driver/config.vri`
- `compiler/generated/virc.vri`
- `stdlib/vir/thread/thread.vri`
- `tools/vir-lsp/src/main.vri`
- `tools/vir-lsp-test/src/transport/transport.vri`
- `tools/vir-pass-check/src/main.vri`
- `tools/vir-test/src/process/process.vri`
- `tests/` and `run_tests.sh`

## 8. Impact

Brings Windows x86-64 to full 100.0% conformance parity alongside macOS ARM64, Linux x86-64, and Linux ARM64, and restores real `VIR_SYSROOT`, `GetModuleFileNameA`, Win64 stack-overflow protection, and native Win32 LSP support in `virc.exe` and `vir-lsp.exe`.

## 9. Preliminary Analysis

All 8 failures trace to missing Win64/Win32 branches, module-prefix mangling mismatch on PE stub interception, or POSIX-only shell/runner assumptions.

## 10. Acceptance Criteria

- [x] `virc 2026.2.112` passes 3-stage bit-exact self-hosting (`cmp -s virc_s2_raw virc_s3_raw`).
- [x] `benchmarks/suite/vm/vm.vri` outputs `1679159690` across `-O0..-O3`.
- [x] Windows x86-64 passes all 33 groups (`2,026 / 2,026 PASS, 0 FAIL`).
- [x] macOS ARM64 passes all 33 groups (`2,027 / 2,027 PASS, 0 FAIL`).

## 11. Related Papers

- `VIRC-PLN-0169`
- `VIRC-RPT-0199`

## 12. Revision History

- `2026-12-21`: Opened and resolved in `virc 2026.2.112` with 100.0% PASS across all 33 groups on Windows x86-64 and macOS ARM64.
