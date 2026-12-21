---
id: "VIRC-RPT-0195"
type: "REPORT"
domain: "VIRC"
title: "Verify x86-64 ELF and PE port/file-IO stubs, Linux ARM64 syscall test runner fixes, and cross-platform FFI-008/UFCS checks in virc 2026.2.108"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/backend/pe"
  - "compiler/src/backend"
  - "tests"
  - "tools/vir-lsp-test"
related:
  issues:
    - "VIRC-ISS-0186"
  plans:
    - "VIRC-PLN-0165"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "verification"
  - "x86-64"
  - "arm64"
  - "pe"
  - "elf"
  - "ports"
---

# VIRC-RPT-0195 — Verify x86-64 ELF and PE port/file-IO stubs, Linux ARM64 syscall test runner fixes, and cross-platform FFI-008/UFCS checks in virc 2026.2.108

## 1. Executive Summary

All fixes in `VIRC-ISS-0186` / `VIRC-PLN-0165` are verified in `virc 2026.2.108` (3-stage bit-exact self-host bootstrap: `6,205,423` bytes identical). Implementing `rt_port_create/send/recv` on both ELF and PE x86-64 passed `PORTCOMPAT-001..004` (`8/8` across Windows x86-64 and WSL2 Linux x86-64); implementing `rt_write_bytes/slurp_len/slurp_file` on ELF x86-64 passed `test_vir_pkg_native.vri`; fixing Linux ARM64 syscall numbers (`64/57/63`) passed `pre_loop_test` (`25/25`), `narrow_cast_test`, `f32_f64_test` (`8/8`), `test_saga_diagnostics.sh`, and `test_lsp_saga_completion.sh` (`7/7` LSP checks) on `quizzman`, while advancing `tail_call_test` to `15/16` and `cli_contract_test` to `33/40`.

## 2. Source Issues

- `VIRC-ISS-0186`

## 3. Source Plans

- `VIRC-PLN-0165`

## 4. Implementation Summary

- Implemented `LIR_RT_PORT_CREATE`, `LIR_RT_PORT_SEND`, `LIR_RT_PORT_RECV`, `LIR_RT_WRITE_BYTES`, `LIR_RT_SLURP_LEN`, and `LIR_RT_SLURP_FILE` in ELF x86-64 runtime stubs and mapped them in `mc_x86_runtime_stub`.
- Implemented `PE_STUB_PORT_CREATE`, `PE_STUB_PORT_SEND`, and `PE_STUB_PORT_RECV` (`21888..22176`) in PE x86-64 layout and math/port stubs.
- Fixed Linux ARM64/RISC-V64 (`plat == 2 || plat == 4`) syscall numbers (`write=64`, `close=57`, `read=63`) across 6 native test runners and `tools/vir-lsp-test/src/transport/transport.vri`.
- Replaced `jq` with `python3` in `tests/test_saga_diagnostics.sh`, made `test_adv_031_raw_write.vri`, `test_syscall.vri`, and `bind_c_external_runtime.vri` (`FFI-008`) platform-aware via `vir_get_platform()`, and updated `run_tests.sh` (`UFCS linux-x86_64 fn ptr spill`) to support GNU binutils and cross-architecture hosts.

## 5. Changes by Component

- `compiler/src/backend/mc_encoder_x86_64.vri`: mapped `rt_write_bytes`, `rt_slurp_len`, `rt_slurp_file` in `mc_x86_runtime_stub`.
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`: emitted x86-64 ELF stubs for `LIR_RT_PORT_{CREATE,SEND,RECV}` and `LIR_RT_{WRITE_BYTES,SLURP_LEN,SLURP_FILE}`.
- `compiler/src/backend/pe/layout.vri`, `stubs_x86_math.vri`, `stubs_x86_64/runtime.vri`: added `PE_STUB_PORT_{CREATE,SEND,RECV}` and `pe_emit_stubs_port_x86_64`.
- `tools/vir-lsp-test/src/transport/transport.vri` & 6 test runners (`narrow_cast_test`, `f32_f64_test`, `cli_contract_test`, `tail_call_test`, `pre_loop_test`, `source_map_test`): separated Linux ARM64/RISC-V64 (`64/57/63`) from Linux x86-64 (`1/3/0`).
- `tests/vri/test_adv_031_raw_write.vri`, `tests/test_syscall.vri`, `tests/vri/test_syscall.vri`, `tests/spec_gap_contract/bind_c_external_runtime.vri`, `tests/test_saga_diagnostics.sh`, `run_tests.sh`: cross-platform syscalls, python3 JSON validation, and GNU/LLVM objdump parity.
- `compiler/src/main/driver/config.vri` & `compiler/generated/virc.vri`: bumped to `2026.2.108` and synchronized.

## 6. Deviations from Plan

- Also fixed `tools/vir-lsp-test/src/transport/transport.vri` (same Linux ARM64 `close/read/write` syscall bug) and replaced `jq` with `python3` in `tests/test_saga_diagnostics.sh`, unblocking `VLSP-ISS-0003` (`7/7` PASS) and `VIR-ISS-0003` on Linux ARM64.

## 7. Verification

| Check | Target | Result | Evidence |
|---|---|---|---|
| `python3 tools/sync_virc.py --check` | macOS ARM64 | PASS | `virc.vri is already identical to source modules` |
| 3-stage self-host bootstrap (`cmp -s virc_s2 virc_s3`) | macOS ARM64 | PASS | `BIT_EXACT_OK 6205423` |
| `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | macOS ARM64 | PASS | `1679159690` across all 4 levels |
| `PORTCOMPAT-001..004` (`integerFifo`, `queueWraparound`, `capacityOne`, `independentQueues`) | Windows x86-64 & WSL2 | PASS | `8/8` PASS (`rc=0`, exact stdout match) |
| `test_vir_pkg_native.vri` | WSL2 Linux x86-64 | PASS | `ALL 10 VIR PACKAGE MANAGER TESTS PASSED` |
| `FFI-008` (`bind_c_external_runtime.vri`), `test_adv_031_raw_write.vri`, `test_syscall.vri` | macOS ARM64, Linux ARM64, WSL2 (and raw/syscall on Win64) | PASS | `100%` PASS (`rc=0`) |
| `pre_loop_test` (`25/25`), `narrow_cast_test`, `f32_f64_test` (`8/8`), `test_saga_diagnostics.sh`, `test_lsp_saga_completion.sh` (`7/7`) | Linux ARM64 (`quizzman`) | PASS | `rc=0` across all 5 suites |

## 8. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap of `virc 2026.2.108` passes and `vm.vri -O0..-O3` outputs `1679159690`.
- [x] `PORTCOMPAT-001..004` pass on both Windows x86-64 and WSL2 Linux x86-64.
- [x] `test_vir_pkg_native.vri`, `FFI-008`, `test_adv_031_raw_write.vri`, and `test_syscall.vri` pass on WSL2 Linux x86-64.
- [x] Fixed native test runners (`pre_loop_test`, `narrow_cast_test`, `f32_f64_test`, `test_saga_diagnostics.sh`, `test_lsp_saga_completion.sh`) pass on Linux ARM64 (`quizzman`).

## 9. Known Limitations

- Remaining 1 check in `tail_call_test` (`test_13_additive_recursion_1m_bounded_loop`) and 7 checks in `cli_contract_test` on Linux ARM64 will be investigated and resolved in the next issue.

## 10. Remaining Work

- Continue Wave 4 (`VIRC-ISS-0187+`): resolve remaining Linux ARM64/x86-64 failures and Windows `@bind(c)` / Win32 runtime parity toward 100% across all 4 targets.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0186
- VIRC-PLN-0165
- VIRC-ISS-0185

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report; READY_FOR_CLOSE |
