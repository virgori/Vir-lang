---
id: "VIRC-PLN-0078"
type: "PLAN"
domain: "VIRC"
title: "Implement native floating-point print runtime stubs for RISC-V and Wasm"
status: "COMPLETED"
created: "2026-10-26"
updated: "2026-10-26"
owners:
  - "compiler"
components:
  - "backend"
  - "riscv64"
  - "wasm32"
  - "mc-printer"
  - "lir-codegen"
related:
  issues:
    - "VIRC-ISS-0031"
  plans: []
  reports:
    - "VIRC-RPT-0093"
supersedes: null
superseded_by: null
tags:
  - "float"
  - "print"
  - "runtime-stub"
  - "riscv"
  - "wasm"
---

# VIRC-PLN-0078 — Implement native floating-point print runtime stubs for RISC-V and Wasm

## 1. Objective

Implement complete runtime support for `MIR_INTR_PRINT_FLOAT` across non-ARM64 compiler targets, specifically providing native RISC-V 64 assembly runtime stubs (`rt_print_float`) and WebAssembly (Wasm32-WASI) floating-point to decimal string formatting (`w_dtoa_code`) and LIR lowering. This resolves `VIRC-ISS-0031` and guarantees bit-exact, decimal-formatted floating-point printing across all four primary Vir targets (macOS ARM64, Linux x86-64, Linux RISC-V 64, and Wasm32-WASI).

## 2. Source Issues

- `VIRC-ISS-0031`: x86-64, RISC-V, and Wasm backends lack native floating-point print runtime stubs (S2/P2).

## 3. Scope

### In Scope

- **Linux RISC-V 64 (`compiler/src/ir/mc/mc_printer/stubs_riscv.vri`)**:
  - Implement `.globl rt_print_float` runtime assembly stub adhering to RISC-V LP64D calling conventions.
  - Convert double bit-pattern in `a0` to `fs0` using `fmv.d.x`.
  - Extract sign, format negative indicator, format integer portion via `fcvt.l.d`/`divu`/`remu` loops, output decimal separator `.` (ASCII 46), and loop up to 9 fractional digits via `fmul.d`/`fcvt.l.d`.
  - Emit output via standard Linux RISC-V `ecall` (syscall 64 `sys_write` to stdout).
- **WebAssembly WASI Preview 1 (`compiler/src/lower/lir_codegen_wasm.vri`, `compiler/src/lower/lir_codegen_wasm/rt_stubs.vri`)**:
  - Authorize `MIR_INTR_PRINT_FLOAT` in `wasm_lir_validate_supported`.
  - Implement `w_dtoa_code()` in `rt_stubs.vri` (`(param i64) -> (result i64)`), converting raw IEEE-754 64-bit float bits into a decimal string written to the bump heap, appending a newline, and returning the pointer.
  - Register `w_dtoa_code` in the Wasm function table and route `MIR_INTR_PRINT_FLOAT` in `wasm_lir_write_module` to call `w_dtoa` followed by `w_print_code`.
- **Cross-Target Verification**:
  - Add cross-target regression test `tests/strict_v2/float_print_cross_target_e2e.vri` testing positive, negative, zero, and decimal floats.
  - Verify execution on macOS ARM64 and Wasm32 (via Node.js WASI).
  - Verify assembly and ELF emission on Linux x86-64 and Linux RISC-V 64.
- **Self-Hosting Verification**:
  - Rebuild `virc` through 2-stage self-hosting fixed-point bootstrap.
  - Run full minimum test suite `./run_tests.sh min`.

### Out of Scope

- Formatting specifiers (e.g. `printf` `%e`, `%a` or precision specifiers `%.2f`); Vir `print` adheres to standard canonical floating format.
- Kernel/bare-metal freestanding float printing without syscall/WASI interfaces.

## 4. Current Architecture

- **ARM64**: Emits `emit_lir_rt_print_float_stub` in `compiler/src/lower/lir_codegen/calls.vri`, lowering to Darwin/Linux syscall write.
- **x86-64**: Emits `emit_lir_rt_print_float_stub_x86` in `compiler/src/lower/lir_codegen_x86/calls.vri`, lowering to Linux SysV write.
- **RISC-V**: `compiler/src/lower/lir_to_mc/riscv64/intrinsics.vri` lowers `MIR_INTR_PRINT_FLOAT` to `JAL rt_print_float`, but `compiler/src/ir/mc/mc_printer/stubs_riscv.vri` does not define `rt_print_float`, causing linker/assembler errors.
- **Wasm**: `compiler/src/lower/lir_codegen_wasm.vri` explicitly rejects `MIR_INTR_PRINT_FLOAT` (`LirOp.Intrinsic`, detail 69) as unsupported in `wasm_lir_validate_supported`, aborting compilation.

## 5. Proposed Architecture

1. **RISC-V Runtime Stub**:
   In `stubs_riscv.vri`, define `rt_print_float` matching the exact formatting logic of ARM64 and x86-64:
   - Handle negative numbers by checking `bgez a0`, printing `-` (ASCII 45), and clearing the sign bit (`slli a0, a0, 1; srli a0, a0, 1`).
   - Move bits to FP register: `fmv.d.x fs0, a0`.
   - Compute integer part: `fcvt.l.d s2, fs0, rtz`; compute float back: `fcvt.d.l fs1, s2`; compute fraction: `fsub.d fs0, fs0, fs1`.
   - Write integer digits to scratch buffer backwards and copy to write buffer.
   - Write `.` (ASCII 46).
   - Multiply fraction by 10.0 in loop, extract digit with `fcvt.l.d`, subtract truncated digit, store digit character, repeat up to 9 digits or until fraction == 0.0.
   - Write `\n` (ASCII 10).
   - Invoke `sys_write` via `ecall` with `a7 = 64, a0 = 1, a1 = buffer, a2 = length`.
2. **Wasm Runtime Function & Lowering**:
   - In `compiler/src/lower/lir_codegen_wasm/rt_stubs.vri`:
     Implement `w_dtoa_code()`:
     - Input: local 0 (`i64` containing IEEE-754 bit pattern).
     - Local variables: `val: f64`, `dst: i32`, `pos: i32`, `int_part: i64`, `digit: i32`, `sign: i32`, `frac: f64`, `count: i32`.
     - Allocate 64 bytes on bump allocator (`global.get 0`).
     - Check sign bit `(raw >> 63) & 1`; if negative, write `'-'`, `pos = 1`, and negate/abs `val`.
     - Extract `int_part = i64.trunc_f64_s(val)` and `frac = val - f64.convert_i64_s(int_part)`.
     - Format `int_part` digits into buffer.
     - Append `'.'`.
     - Loop multiplying `frac * 10.0`, extracting digit with `i64.trunc_f64_s`, writing digit, subtracting digit, up to 9 times.
     - Append `\0` (null-terminated string).
     - Return `dst` extended to `i64`.
   - In `compiler/src/lower/lir_codegen_wasm.vri`:
     - Allow `kind == MIR_INTR_PRINT_FLOAT` in `wasm_lir_validate_supported`.
     - Register `w_dtoa_code` in function table (type 3: `(i64) -> i64`).
     - In lowering loop: when `kind == MIR_INTR_PRINT_FLOAT`:
       `code = w_opnd(code, print_op)`
       `code = w_call(code, dtoa_fn_idx)`
       `code = w_call(code, 1 + n_ffi)` (call print)

## 6. Design Decisions

- **Consistency with ARM64/x86 Algorithm**: The 9-digit fractional truncation loop produces identical decimal output (e.g. `3.14159` -> `3.141589999`) across all architectures without discrepancies.
- **Standalone Runtime Compatibility**: Neither RISC-V nor Wasm requires external libc `printf` linkage for pure Vir floating-point printing; both use native self-contained instructions (`RV64D` standard instructions and WebAssembly core opcodes).

## 7. Implementation Plan

- **Phase 1: RISC-V Assembly Runtime Stub**:
  - Add `rt_print_float` to `compiler/src/ir/mc/mc_printer/stubs_riscv.vri`.
  - Validate with `test_add.vri` and float test compilation for `--target linux-riscv64 -S`.
- **Phase 2: WebAssembly WASI Support**:
  - Implement `w_dtoa_code` in `compiler/src/lower/lir_codegen_wasm/rt_stubs.vri`.
  - Wire `MIR_INTR_PRINT_FLOAT` in `compiler/src/lower/lir_codegen_wasm.vri`.
  - Validate with `--target wasm32` and execute via Node.js WASI Preview 1 runner.
- **Phase 3: Cross-Target Verification & Bootstrap**:
  - Add cross-target test fixture.
  - Sync generated compiler source with `python3 tools/sync_virc.py`.
  - Build stage1/stage2 bootstrap and verify machine code fixed point.
  - Run `./run_tests.sh min` to guarantee 100% green test suites.

## 8. Compatibility

- Zero breaking changes. Existing integer, boolean, and string printing remains unchanged.
- Pure Vir programs printing floating-point values will now compile and run cleanly across Linux RISC-V and WebAssembly without `E-WASM-UNSUPPORTED` or linker symbol errors.

## 9. Migration

- No code migration is required for user programs.
- Programs previously relying on manual string conversions or integer bitcasts for floats can directly use standard `print <float>` statements.

## 10. Validation Plan

1. Compile and execute `tests/strict_v2/float_print_cross_target_e2e.vri` under macOS ARM64 -> stdout matches expected float lines.
2. Compile and execute `tests/strict_v2/float_print_cross_target_e2e.vri` under Wasm32 via Node.js WASI -> stdout matches expected float lines.
3. Compile `tests/strict_v2/float_print_cross_target_e2e.vri` under `linux-x86_64` and `linux-riscv64` -> valid ELF executables and assembly containing `rt_print_float` symbol and stubs.
4. Run full test suite `./run_tests.sh min` -> 946/946 PASS.

## 11. Risks

- **Stack alignment in RISC-V**: The stack frame for `rt_print_float` must remain 16-byte aligned (`addi sp, sp, -128` is 16-byte aligned).
- **Wasm Function Index Shift**: Adding `w_dtoa_code` to the Wasm function section must correctly update the absolute index of `_start` and any subsequent functions.

## 12. Rollback Strategy

- If unexpected regressions occur during bootstrap or test suites, git restore the touched files (`stubs_riscv.vri`, `lir_codegen_wasm.vri`, `rt_stubs.vri`) and rebuild using the backup binary `bin/virc`.

## 13. Exit Criteria

- [x] `rt_print_float` is implemented and emitted in `stubs_riscv.vri`.
- [x] `MIR_INTR_PRINT_FLOAT` and `w_dtoa_code` are implemented in `lir_codegen_wasm.vri`.
- [x] Cross-target test fixture verifies floating-point printing across targets.
- [x] Self-hosting fixed point verified.
- [x] All test suites green at 100%.

## 14. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0031_x86_64_risc_v_and_wasm_backends_lack_native_floating_point_print_runtime_stubs.md`
- `papers/VIRC/reports/VIRC-RPT-0031_explicit_f32_and_f64_print_dispatch_implementation_and_verification_report.md`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-26 | Created implementation plan for VIRC-ISS-0031 |
| 2026-10-26 | Linked VIRC-RPT-0093 |
| 2026-10-26 | Completed implementation and verification; status updated to COMPLETED |
