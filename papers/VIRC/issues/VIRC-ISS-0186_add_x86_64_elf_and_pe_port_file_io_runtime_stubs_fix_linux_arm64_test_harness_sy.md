---
id: "VIRC-ISS-0186"
type: "ISSUE"
domain: "VIRC"
title: "Add x86-64 ELF and PE port/file-IO runtime stubs, fix Linux ARM64 test harness syscall numbers, and make FFI-008 and UFCS objdump cross-platform"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/backend/pe"
  - "compiler/src/backend"
  - "tests"
related:
  issues: []
  plans:
    - "VIRC-PLN-0165"
  reports:
    - "VIRC-RPT-0195"
supersedes: null
superseded_by: null
tags:
  - "x86-64"
  - "arm64"
  - "pe"
  - "elf"
  - "ports"
  - "syscalls"
---

# VIRC-ISS-0186 — Add x86-64 ELF and PE port/file-IO runtime stubs, fix Linux ARM64 test harness syscall numbers, and make FFI-008 and UFCS objdump cross-platform

## 1. Summary

Cross-target full-suite testing across `linux-arm64`, `linux-x86_64`, and `windows-x86_64` exposed four cross-platform runtime and test-harness defects:
1. **Missing x86-64 ELF and PE port runtime stubs (`PORTCOMPAT-001..004`, `PORTGAP-001`):** `LIR_RT_PORT_CREATE`, `LIR_RT_PORT_SEND`, and `LIR_RT_PORT_RECV` were missing from both `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` (falling through to empty `ret`) and Windows PE (`compiler/src/backend/pe/layout.vri`, `stubs_x86_math.vri`, `stubs_x86_64/runtime.vri`), causing `integerFifo.vri` to output garbage (`40 3 2`) on Linux x86-64 and unresolved symbol failures on Windows x86-64.
2. **Missing x86-64 ELF file-IO runtime stubs (`test_vir_pkg_native.vri`):** `LIR_RT_WRITE_BYTES`, `LIR_RT_SLURP_LEN`, and `LIR_RT_SLURP_FILE` were unmapped in `mc_x86_runtime_stub` (`mc_encoder_x86_64.vri`) and unimplemented in `lir_codegen_x86/rt_stubs_math/stub_emit.vri`, causing `write_bytes("/dev/stdout", ...)` to silently no-op on Linux x86-64.
3. **Wrong Linux ARM64 syscall numbers in 6 native Vir test runners:** `tests/types/narrow_cast_test.vri`, `tests/codegen/f32_f64_test.vri`, `tests/cli_contract/cli_contract_test.vri`, `tests/opt/tail_call_test.vri`, `tests/opt/pre_loop_test.vri`, and `tests/debug/source_map_test.vri` grouped `plat == 2 || plat == 3 || plat == 4` together with x86-64 Linux syscall numbers (`write=1`, `close=3`, `read=0`), whereas Linux ARM64 (`plat == 2`) and RISC-V64 (`plat == 4`) use generic ABI numbers (`write=64`, `close=57`, `read=63`).
4. **Hardcoded Darwin syscall numbers and LLVM-only objdump regex:** `tests/vri/test_adv_031_raw_write.vri`, `tests/test_syscall.vri`, `tests/vri/test_syscall.vri` hardcoded Darwin `0x2000004`; `tests/spec_gap_contract/bind_c_external_runtime.vri` (`FFI-008`) hardcoded Darwin `getpid=20` (which is `writev` on Linux x86-64); and `run_tests.sh` (`UFCS linux-x86_64 fn ptr spill`) required LLVM `leaq`/`movq` suffixes that GNU binutils `objdump` omits (`lea`/`mov`).

## 2. Context

Driving all four native targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`) to 100% pass rate on `./run_tests.sh full`.

## 3. Expected Behavior

- `port(cap)`, `send`, and `recv` work identically across macOS ARM64, Linux ARM64, Linux x86-64, and Windows x86-64.
- `write_bytes`, `slurp_len`, and `slurp_file` work on Linux x86-64 ELF (including `/dev/stdout` direct write fastpath).
- All 6 native contract test runners use Linux ARM64/RISC-V64 syscall numbers (`64/57/63`) for `plat == 2 || plat == 4`.
- `test_adv_031_raw_write.vri`, `test_syscall.vri`, `FFI-008`, and `UFCS linux-x86_64 fn ptr spill` pass across macOS ARM64, Linux ARM64, Linux x86-64, and Windows x86-64.

## 4. Actual Behavior

- `PORTCOMPAT-001..004` fail on Linux x86-64 (`40 3 2`) and Windows x86-64.
- `test_vir_pkg_native.vri` fails on Linux x86-64 with empty output.
- 6 native test runners fail on Linux ARM64 (`quizzman`).
- `test_adv_031_raw_write.vri`, `test_syscall.vri`, `FFI-008`, and `UFCS linux-x86_64 fn ptr spill` fail on Linux targets.

## 5. Reproduction

- Linux x86-64: `./bin/virc -O2 tests/async_contract/integerFifo.vri -o /tmp/pc1 && /tmp/pc1`
- Linux x86-64: `./bin/virc -O2 tests/test_vir_pkg_native.vri -o /tmp/pkg && /tmp/pkg`
- Linux x86-64: `./bin/virc -O2 tests/spec_gap_contract/bind_c_external_runtime.vri -o /tmp/ffi8 && /tmp/ffi8`
- Linux ARM64: `./bin/virc -O2 tests/opt/pre_loop_test.vri -o /tmp/pre && /tmp/pre`

## 6. Evidence

- Confirmed via direct execution on `vir-windows` (WSL2 Debian x86-64, Windows x86-64) and `quizzman` (Linux ARM64).

## 7. Scope

### Affected

- `compiler/src/backend/mc_encoder_x86_64.vri`
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`
- `compiler/src/backend/pe/layout.vri`, `stubs_x86_math.vri`, `stubs_x86_64/runtime.vri`
- `tests/vri/test_adv_031_raw_write.vri`, `tests/test_syscall.vri`, `tests/vri/test_syscall.vri`
- `tests/spec_gap_contract/bind_c_external_runtime.vri`
- `tests/types/narrow_cast_test.vri`, `tests/codegen/f32_f64_test.vri`, `tests/cli_contract/cli_contract_test.vri`, `tests/opt/tail_call_test.vri`, `tests/opt/pre_loop_test.vri`, `tests/debug/source_map_test.vri`
- `run_tests.sh`

### Not affected / Unknown

- ARM64 runtime stubs (`port_array.vri`, `rt_stubs_base.vri`).

## 8. Impact

Unblocks `PORTCOMPAT-001..004`, `test_vir_pkg_native.vri`, `FFI-008`, raw syscall tests, `UFCS linux-x86_64 fn ptr spill`, and 6 major contract suites on Linux ARM64.

## 9. Preliminary Analysis

- CONFIRMED: `LIR_RT_PORT_*` and `LIR_RT_WRITE_BYTES/SLURP_*` were omitted from x86-64 ELF `stub_emit.vri`; `PE_STUB_PORT_*` were omitted from PE x86-64.
- CONFIRMED: 6 native test runners passed Linux x86-64 syscall numbers (`1/3/0`) on Linux ARM64 (`plat == 2`).
- CONFIRMED: GNU binutils `objdump` omits AT&T `q` suffix (`lea`/`mov` vs `leaq`/`movq`).

## 10. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap of `virc 2026.2.108` passes and `vm.vri -O0..-O3` outputs `1679159690`.
- [x] `PORTCOMPAT-001..004` pass on both Windows x86-64 and WSL2 Linux x86-64.
- [x] `test_vir_pkg_native.vri`, `FFI-008`, `test_adv_031_raw_write.vri`, and `test_syscall.vri` pass on WSL2 Linux x86-64.
- [x] Fixed native test runners (`pre_loop_test` 25/25, `narrow_cast_test`, `f32_f64_test` 8/8, `test_saga_diagnostics.sh`, `test_lsp_saga_completion.sh` 7/7) pass on Linux ARM64 (`quizzman`), with `tail_call_test` advancing to 15/16 and `cli_contract_test` advancing to 33/40.

## 11. Related Papers

### Issues

- VIRC-ISS-0185

### Plans

- VIRC-PLN-0165

### Reports

- VIRC-RPT-0195

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial issue |
| 2026-12-21 | Verified across macOS ARM64, Linux ARM64, Linux x86-64, and Windows x86-64 (`VIRC-RPT-0195`); closed |
| 2026-12-21 | Linked VIRC-RPT-0195 |
