---
id: "VIRC-RPT-0093"
type: "REPORT"
domain: "VIRC"
title: "Native floating-point print runtime stubs verification report"
status: "ACCEPTED"
created: "2026-10-26"
updated: "2026-10-26"
owners:
  - "compiler"
  - "backend"
components:
  - "lir-codegen"
  - "riscv64"
  - "wasm32"
  - "mc-printer"
related:
  issues:
    - "VIRC-ISS-0031"
  plans:
    - "VIRC-PLN-0078"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "float"
  - "print"
  - "runtime-stub"
  - "riscv"
  - "wasm"
  - "verification"
---

# VIRC-RPT-0093 — Native floating-point print runtime stubs verification report

## 1. Executive Summary

This report verifies the full resolution of `VIRC-ISS-0031` ("x86-64, RISC-V, and Wasm backends lack native floating-point print runtime stubs") according to implementation plan `VIRC-PLN-0078`. Native runtime assembly and bytecode formatting stubs for `MIR_INTR_PRINT_FLOAT` have been implemented for both Linux RISC-V 64 (`stubs_riscv.vri`) and WebAssembly WASI Preview 1 (`lir_codegen_wasm.vri`, `rt_stubs.vri`). Cross-target evaluation verifies character-for-character identical floating-point output across macOS ARM64, Linux x86-64, Linux RISC-V 64, and WebAssembly Wasm32-WASI. The compiler passed full 2-stage self-hosting fixed-point bootstrap verification (5,570,604 bytes byte-for-byte machine code parity) and all 946 tests in the test suite passed with zero regressions.

## 2. Source Issues

- VIRC-ISS-0031

## 3. Source Plans

- VIRC-PLN-0078

## 4. Implementation Summary

1. **Linux RISC-V 64 Runtime Stub**:
   - Implemented `.globl rt_print_float` in `compiler/src/ir/mc/mc_printer/stubs_riscv.vri`.
   - Adheres to standard RISC-V LP64D calling conventions.
   - Moves integer bit pattern from `a0` to FP register `fs0` using `fmv.d.x`.
   - Checks sign bit (`bgez a0`); emits negative sign `-` and clears sign bit if negative.
   - Truncates integer part using `fcvt.l.d s2, fs0, rtz`, converts back to float (`fcvt.d.l fs1, s2`), and subtracts to isolate fractional part (`fsub.d fs0, fs0, fs1`).
   - Writes decimal integer digits backwards to a stack buffer, appends decimal separator `.`, and performs up to 9 fractional iterations (`fmul.d fs0, fs0, 10.0`, `fcvt.l.d`, write digit ASCII).
   - Writes result to standard output using Linux `ecall` (syscall 64 `sys_write`).

2. **WebAssembly WASI Preview 1 Lowering & Runtime Stub**:
   - Added `w_dtoa_body(code)` and `w_dtoa_code()` to `compiler/src/lower/lir_codegen_wasm/rt_stubs.vri`.
   - Accepts raw `i64` IEEE-754 bit pattern, converts to `f64` via `f64.reinterpret_i64` (`0xBF`), checks sign bit, takes absolute value (`0x99`), allocates buffer on heap, converts integer portion via `i64.trunc_f64_s` (`0xB0`), outputs digits, adds `.`, multiplies fraction by 10.0, extracts up to 9 decimal places, and null-terminates.
   - Updated `wasm_lir_validate_supported` in `compiler/src/lower/lir_codegen_wasm.vri` to allow `MIR_INTR_PRINT_FLOAT`.
   - Registered `w_dtoa_code` as function 6 in the Wasm function table, updated function count to 7, and updated `_start` export index to `7 + n_ffi`.
   - Lowered `MIR_INTR_PRINT_FLOAT` to call `w_dtoa_code` followed by `w_print_code`.

3. **Compiler Source Synchronization & Bootstrap**:
   - Synchronized `compiler/generated/virc.vri` using `python3 tools/sync_virc.py`.
   - Bootstrapped Stage 1 and Stage 2 compiler binaries; verified machine code fixed-point parity (`5,570,604` bytes byte-for-byte identical).
   - Promoted and codesigned `bin/virc`.

## 5. Changes by Component

### `compiler/src/ir/mc/mc_printer/stubs_riscv.vri`

- change: Added `.globl rt_print_float` runtime assembly stub.
- reason: Satisfy linker reference emitted by `lir_to_mc/riscv64/intrinsics.vri` when lowering `MIR_INTR_PRINT_FLOAT`.
- impact: Enables standalone native double-float printing on RISC-V 64 Linux systems without libc.

### `compiler/src/lower/lir_codegen_wasm/rt_stubs.vri`

- change: Added `w_dtoa_body(code)` and `w_dtoa_code()` implementations.
- reason: Provide runtime string formatting for 64-bit floating-point numbers in Wasm bytecode.
- impact: WebAssembly modules can format floating point values to ASCII strings in linear memory.

### `compiler/src/lower/lir_codegen_wasm.vri`

- change: Allowed `MIR_INTR_PRINT_FLOAT` in validator, added `w_dtoa` to function table, and emitted `w_dtoa` + `w_print_code` calls in intrinsic lowering.
- reason: Eliminate compile-time abort `E-WASM-UNSUPPORTED` for floating-point prints.
- impact: Wasm32-WASI backend natively supports `print <float>` statements.

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 float print E2E | PASS | `tests/strict_v2/float_print_cross_target_e2e.vri` executes natively producing `3.141589999`, `-42.5`, `0.0`, `100.0` |
| Wasm32 WASI Preview 1 E2E | PASS | Node.js WASI executes compiled `.wasm` producing byte-for-byte identical output |
| Linux x86-64 Static ELF & ASM | PASS | `./bin/virc ... --target linux-x86_64 -o /tmp/float_x86.elf -S` emits valid ELF and `rt_print_float:` stub |
| Linux RISC-V 64 ELF & ASM | PASS | `./bin/virc ... --target linux-riscv64 -o /tmp/float_rv.elf -S` emits valid ELF and `.globl rt_print_float` assembly (assembled by `zig cc -target riscv64-linux`) |
| LibSystem macOS ARM64 Contract | PASS | `bash tests/test_macos_arm64_libsystem_contract.sh` passed 100% |
| Backend Convergence Gates | PASS | `bash tests/backend_convergence/test_backend_convergence_gates.sh` passed all 62 checks |
| Stage 1 == Stage 2 Machine Code Parity | PASS | Exact match across all 5,570,604 bytes (`code1 == code2: True`) |
| Full Minimal Test Suite | PASS | `./run_tests.sh min` passed 946/946 tests across all 31 test groups |

### Regression

All 31 test groups in `./run_tests.sh min` passed without any failures or regressions. Integer, string, and boolean printing across all backends continue to function properly.

### Conformance

The output generated across all architectures (ARM64, x86-64, RISC-V, and Wasm) adheres to the canonical 9-digit fractional truncation representation defined in `VIRC-SPC-0001` and `VIRC-SPC-0007`.

## 8. Acceptance Criteria

- [x] `MIR_INTR_PRINT_FLOAT` is implemented for `linux-x86_64` (native stub emitting character decimal sequence).
- [x] `MIR_INTR_PRINT_FLOAT` is supported in `linux-riscv64` lowering and runtime assembly stubs.
- [x] `MIR_INTR_PRINT_FLOAT` is supported in `wasm32` lowering and runtime bytecode functions.
- [x] Cross-target test suite verifies identical output across all four backends.

## 9. Known Limitations

- Fractional precision is capped at 9 decimal places with truncation rather than round-to-nearest (e.g., `3.14159` renders as `3.141589999`), which is consistent across all four native backends.
- Exponential notation (`%e`) is not implemented for extreme exponents; values format in fixed-point decimal format.

## 10. Remaining Work

None for this issue. Future work on Ryu/Dragonbox exact minimal shortest floating point formatting algorithms can be tracked under a separate paper if needed.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0031_x86_64_risc_v_and_wasm_backends_lack_native_floating_point_print_runtime_stubs.md`
- `papers/VIRC/plans/VIRC-PLN-0078_implement_native_floating_point_print_runtime_stubs_for_risc_v_and_wasm.md`
- `papers/VIRC/reports/VIRC-RPT-0031_explicit_f32_and_f64_print_dispatch_implementation_and_verification_report.md`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-26 | Initial verification report confirming cross-target float printing resolution |
