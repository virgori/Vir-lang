---
id: "VIRC-PLN-0169"
type: "PLAN"
domain: "VIRC"
title: "Enable Win64 stack-overflow prologue guard, mangled PE env/exe stub dispatch, Win32 LSP transport, Win32 pass-check/QPC/RSS, and 100% Windows x86-64 full-suite parity"
status: "COMPLETED"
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
  issues:
    - "VIRC-ISS-0190"
  plans: []
  reports:
    - "VIRC-RPT-0199"
supersedes: null
superseded_by: null
tags:
  - "windows-x86_64"
  - "pe"
  - "lsp"
  - "stack-overflow"
  - "100pct"
---

# VIRC-PLN-0169 — Enable Win64 stack-overflow prologue guard, mangled PE env/exe stub dispatch, Win32 LSP transport, Win32 pass-check/QPC/RSS, and 100% Windows x86-64 full-suite parity

## 1. Objective

Close all 8 remaining Windows x86-64 failures to reach 100.0% PASS (`2,026 / 2,026 PASS, 0 FAIL`) across all 33 groups without regressing macOS ARM64, Linux x86-64, or Linux ARM64.

## 2. Source Issues

- `VIRC-ISS-0190`

## 3. Scope

Compiler Win64 prologue lowering, MIR inliner exclusion for PE stubbed runtime helpers, PE32+ symbol matching and UCRT aliases, `stdlib/vir/thread` worker arena initialization, `vir-lsp` / `vir-lsp-test` Win32 stdio transport, `vir-pass-check` Win32 directory traversal, `vir-test` `.sh` wrapper handling, and Windows contract test harnesses.

## 4. Current Architecture

- `x86_64.vri` emits the `[r15 + 32760]` stack-limit check only on non-Windows ABIs.
- `mc_encoder_x86_64.vri` matches `rt_get_env_strings`/`rt_get_exe_path` only on exact unmangled strings, and `inlining.vri` inlines their `out 0` stubs at `-O2`.
- `vir-lsp`, `vir-lsp-test`, `vir-pass-check`, and `scaling_test` rely on POSIX `ppoll`/`fork`/`pipe`/`opendir`.

## 5. Proposed Architecture

- Emit the stack-limit check uniformly on Win64 and zero `[r15 + 32760]` in worker thread arenas.
- Exclude PE-intercepted runtime stubs from MIR inlining and strip module prefixes in `mc_encoder_x86_64.vri`.
- Implement native Win32 `KERNEL32.dll` paths for LSP stdio pipes, in-process Windows LSP analysis, `FindFirstFileA` directory walks, `QueryPerformanceCounter`/`K32GetProcessMemoryInfo`, and `Get/SetEnvironmentVariableA`/`Get/SetCurrentDirectoryA`.

## 6. Design Decisions

- Use dynamic `dlopen("KERNEL32.dll")` + `dlsym` in tools/tests so POSIX binaries remain unaffected and zero extra static PE imports are required.
- Run `vir-lsp` analysis synchronously in-process on Windows when `sys_fork` is unavailable, draining `g_workerQueue` before blocking reads.
- Keep all POSIX strictness intact on Darwin and Linux while guarding external `objdump`/`clang` invocations on Windows hosts lacking a C toolchain.

## 7. Implementation Plan

1. Enable Win64 stack-overflow check in `compiler/src/lower/lir_to_mc/x86_64.vri` and zero `arena + 32760` in `stdlib/vir/thread/thread.vri`.
2. Prevent inlining of PE-intercepted stubs in `compiler/src/ir/mir/opt/inlining.vri`, match module-mangled names in `compiler/src/backend/mc_encoder_x86_64.vri`, and add UCRT aliases/dead-branch POSIX symbols in `compiler/src/backend/pe/rdata.vri`.
3. Add Win32 in-process queue draining to `tools/vir-lsp/src/main.vri` and Win32 `CreatePipe`/`CreateProcessA` transport to `tools/vir-lsp-test/src/transport/transport.vri`.
4. Add Win32 `FindFirstFileA` walk to `tools/vir-pass-check/src/main.vri`, `.sh` wrapper support to `tools/vir-test/src/process/process.vri`, and `timeout` support to `run_tests.sh`.
5. Update `cli_contract_test.vri`, `scaling_test.vri`, `arena_throughput_bench.vri`, `test_arena_and_codegen_perf.sh`, `test_lsp_saga_completion.sh`, `test_simd_matrix_contract.sh`, `test_x86_convergence_o0_o3.sh`, `test_security_tls_backend_contract.sh`, and `test_viron_web.sh`.
6. Bump `virc` to `2026.2.112`, sync `virc.vri`, verify 3-stage bit-exact self-hosting, and run full 33-group suites on Windows x86-64 and macOS ARM64.

## 8. Compatibility

Fully backward-compatible across macOS ARM64, Linux ARM64, Linux x86-64, and Windows x86-64.

## 9. Migration

No user migration required; rebuild `virc` and `vir-lsp` from synced sources.

## 10. Validation Plan

- `python3 tools/sync_virc.py --check`
- 3-stage bit-exact self-host bootstrap (`cmp -s virc_s2_raw virc_s3_raw`)
- `benchmarks/suite/vm/vm.vri` (`-O0..-O3` -> `1679159690`)
- Full 33-group verification on Windows x86-64 (`vir-windows`) and macOS ARM64 (local)

## 11. Risks

- Worker threads on Windows could trip the new Win64 stack-overflow check if `[r15 + 32760]` is uninitialized; mitigated by explicitly zeroing offset `32760` in `native_thread_spawn`.

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0190` commit cleanly via `git revert`.

## 13. Exit Criteria

- `2,026 / 2,026 PASS (0 FAIL)` across all 33 groups on Windows x86-64.
- `2,027 / 2,027 PASS (0 FAIL)` across all 33 groups on macOS ARM64.
- Zero VPS validation errors (`./paper validate`).

## 14. Related Papers

- `VIRC-ISS-0190`
- `VIRC-RPT-0199`

## 15. Revision History

- `2026-12-21`: Plan authored and completed in `virc 2026.2.112`.
