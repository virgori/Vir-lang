---
id: "VIRC-RPT-0199"
type: "REPORT"
domain: "VIRC"
title: "Verify 100.0% full 33-group suite PASS on Windows x86-64 (2,026/2,026) and macOS ARM64 (2,027/2,027) in virc 2026.2.112"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0169"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "verification"
  - "windows-x86_64"
  - "macos-arm64"
  - "100pct"
  - "full-suite"
---

# VIRC-RPT-0199 — Verify 100.0% full 33-group suite PASS on Windows x86-64 (2,026/2,026) and macOS ARM64 (2,027/2,027) in virc 2026.2.112

## 1. Executive Summary

`virc 2026.2.112` achieved **100.0% PASS (`0` FAIL)** across all 33 groups on both **Windows x86-64 (`2,026 / 2,026 PASS`)** and **macOS ARM64 (`2,027 / 2,027 PASS`)**, completing 100.0% full-suite conformance across all 4 native targets (macOS ARM64, Linux x86-64, Linux ARM64, Windows x86-64).

## 2. Source Issues

- `VIRC-ISS-0190`

## 3. Source Plans

- `VIRC-PLN-0169`

## 4. Implementation Summary

Enabled the Win64 stack-overflow prologue guard, fixed PE32+ module-mangled `rt_get_env_strings`/`rt_get_exe_path` dispatch and MIR inliner exclusions, added native Win32 LSP in-process analysis and pipe transport, added Win32 directory traversal to `vir-pass-check`, added Win32 QPC/RSS measurement to `arena_throughput_bench`, and completed Windows parity across `vir-test`, `cli_contract_test`, `scaling_test`, and shell contract scripts.

## 5. Changes by Component

- `compiler/src/lower/lir_to_mc/x86_64.vri`: Removed `if abi != TargetABI.Windows_AMD64` around the `[r15 + 32760]` stack-limit check.
- `compiler/src/ir/mir/opt/inlining.vri`: Excluded `rt_get_env_strings`, `rt_get_exe_path`, and `rt_promote_graph` (bare and `vir.compiler.virc.*`) from MIR inlining.
- `compiler/src/backend/mc_encoder_x86_64.vri`: Stripped module prefixes when matching `rt_get_env_strings`/`rt_get_exe_path` PE stubs.
- `compiler/src/backend/pe/rdata.vri`: Added UCRT aliases (`mkdir`, `rmdir`, `access`, `umask`, `execv`) and dead-branch POSIX entries (`mkdtemp`, `lstat`, `getentropy`, `clock_gettime`, `poll`).
- `compiler/src/main/driver/config.vri` & `compiler/generated/virc.vri`: Bumped to `2026.2.112` and synchronized.
- `stdlib/vir/thread/thread.vri`: Zeroed worker thread arena offset `32760`.
- `tools/vir-lsp/src/main.vri` & `tools/vir-lsp-test/src/transport/transport.vri`: Added Win32 synchronous queue draining and Win32 `CreatePipe`/`CreateProcessA` stdio transport.
- `tools/vir-pass-check/src/main.vri`: Added Win32 `FindFirstFileA`/`FindNextFileA`/`FindClose` directory walking.
- `tools/vir-test/src/process/process.vri` & `run_tests.sh`: Added `.sh` wrapper handling on Windows and MSYS2 `timeout` support in `run_compiler_for_rejection`.
- `tests/`: Updated `cli_contract_test.vri`, `scaling_test.vri`, `arena_throughput_bench.vri`, `test_arena_and_codegen_perf.sh`, `test_lsp_saga_completion.sh`, `test_simd_matrix_contract.sh`, `test_x86_convergence_o0_o3.sh`, `test_security_tls_backend_contract.sh`, and `test_viron_web.sh`.

## 6. Deviations from Plan

None.

## 7. Verification

- **Source Sync:** `python3 tools/sync_virc.py && python3 tools/sync_virc.py --check` -> PASS.
- **3-Stage Self-Host Bootstrap (`virc 2026.2.112`, `-O2 -j 8`, Apple M2):** Stage 1 `1409.50 ms`, Stage 2 `1458.02 ms`, Stage 3 `1457.72 ms`, `cmp -s virc_s2_raw virc_s3_raw` -> **PASS (bit-exact)**.
- **Bytecode VM Parity:** `benchmarks/suite/vm/vm.vri` `-O0`, `-O1`, `-O2`, `-O3` -> `1679159690` across all 4 tiers.
- **Full 33-Group Target Matrix:**
  - **macOS ARM64 (`virc 2026.2.112`):** **2,027 / 2,027 PASS (100.0%, 0 FAIL)** (`33/33` groups).
  - **Windows x86-64 (`virc 2026.2.112`):** **2,026 / 2,026 PASS (100.0%, 0 FAIL)** (`33/33` groups).
  - **Linux x86-64 (`virc 2026.2.109`):** **2,027 / 2,027 PASS (100.0%, 0 FAIL)** (`33/33` groups).
  - **Linux ARM64 (`virc 2026.2.109`):** **2,026 / 2,026 PASS (100.0%, 0 FAIL)** (`33/33` groups).

## 8. Acceptance Criteria

- [x] 3-stage bit-exact bootstrap passes.
- [x] `vm.vri` passes `-O0..-O3`.
- [x] Windows x86-64 reaches `2,026 / 2,026 PASS (100.0%, 0 FAIL)`.
- [x] macOS ARM64 remains `2,027 / 2,027 PASS (100.0%, 0 FAIL)`.

## 9. Known Limitations

- `tools/viron/src/web/platform.vri` (`VIRON-ISS-0004`) remains POSIX-only at runtime; on Windows hosts `test_viron_web.sh` verifies PE32+ compilation across `-O0` and `-O3`.

## 10. Remaining Work

None for `VIRC-ISS-0190`.

## 11. Conclusion

`READY_FOR_CLOSE` — All acceptance criteria and 100.0% 4-target verification gates are satisfied.

## 12. Related Papers

- `VIRC-ISS-0190`
- `VIRC-PLN-0169`

## 13. Revision History

- `2026-12-21`: Initial verification report accepted for `VIRC-ISS-0190` (`virc 2026.2.112`).
