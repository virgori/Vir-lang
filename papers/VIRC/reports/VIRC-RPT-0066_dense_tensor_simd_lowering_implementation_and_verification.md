---
id: "VIRC-RPT-0066"
type: "REPORT"
domain: "VIRC"
title: "Dense tensor SIMD lowering implementation and verification"
status: "ACCEPTED"
created: "2026-10-12"
updated: "2026-10-12"
owners:
  - "compiler"
components:
  - "tensor"
  - "arm64"
  - "x86-64"
  - "wasm"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0017"
  plans:
    - "VIRC-PLN-0049"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "tensor"
  - "simd"
  - "neon"
  - "sse2"
  - "verification"
---

# VIRC-RPT-0066 — Dense tensor SIMD lowering implementation and verification

## 1. Executive Summary

Dense f64 matmul now uses target-native two-lane SIMD kernels on macOS ARM64
and Linux x86-64, with explicit vector and scalar tails and a scalar
`--no-simd` control. Exact output parity passed at O0-O3. Target artifacts
contain six `fmla.2d` or six `mulpd` instructions respectively; scalar controls
contain none. The 32x32x32 benchmark measured 1.40x ARM64 speedup and 1.31x
x86-64 speedup under amd64 emulation. Wasm remains explicitly unsupported and
produces no artifact.

## 2. Source Issues

- VIRC-ISS-0017

## 3. Source Plans

- VIRC-PLN-0049

## 4. Implementation Summary

- Added a four-column ARM64 NEON f64 microkernel using two `v2d`
  accumulators, plus pair and odd-column tails.
- Added the equivalent x86-64 SSE2 f64 microkernel.
- Corrected `movupd` load/store encoding so r8-r15 base registers receive the
  required REX prefix and rbp/rsp displacement addressing remains valid.
- Added an exact edge fixture and reproducible performance benchmark.
- Preserved scalar fallback behavior and made `--no-simd` structurally
  observable in tensor artifacts.

## 5. Changes by Component

### `compiler/src/lower/lir_codegen/rt_stubs_math/matmul.vri`

- emits NEON f64 vector accumulation only when NEON is enabled;
- handles four, two, and one output columns without reading beyond a row;
- leaves the scalar implementation available for fallback.

### `compiler/src/lower/lir_codegen_x86/rt_stubs_math/tensor.vri`

- emits SSE2 packed-double accumulation with four/two/one-column handling;
- uses the x86 baseline available on every supported x86-64 target.

### `compiler/src/backend/codegen_x86.vri`

- emits REX for `movupd` memory operations and delegates displacement encoding
  to the common address helper;
- prevents `%r10/%r11` addresses from being truncated to low registers.

### Contracts and benchmark

- `tensor_f64_simd_edge.vri` covers even N=2 and odd N=3 exact results;
- `tensor_f64_matmul_bench.vri` records 11 samples after one warmup for a fixed
  f64 32x32x32 workload with 250 matmuls per sample.

## 6. Deviations from Plan

The initial issue text named AVX/AVX-512 as the expected x86 mechanism. The
audited production dtype is f64, for which DPBF16 is inapplicable. The approved
matrix therefore uses SSE2 packed doubles as the portable x86-64 baseline.
AVX multiversioning remains a possible optimization, not a correctness or
closure requirement for this f64 issue.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| AI contracts O0-O3 | PASS | each run: 5 PASS, 0 FAIL, 1 unrelated blocked AI-002 |
| AI-008 exact edge output | PASS | ten expected f64 values for N=2 and N=3 |
| ARM64 SIMD/no-SIMD parity | PASS | byte-identical stdout |
| ARM64 disassembly | PASS | SIMD: 6 `fmla.2d`; no-SIMD: 0 |
| x86-64 SIMD/no-SIMD parity | PASS | both ELF files executed under amd64 Alpine and matched exactly |
| x86-64 disassembly | PASS | SIMD: 6 `mulpd`; no-SIMD: 0 |
| Wasm capability boundary | PASS | `E-WASM-UNSUPPORTED` for LIR op 25; no artifact |
| Generated bundle sync | PASS | `tools/sync_virc.py --check` |
| Compiler version policy | PASS | version-policy checks after VIRC-ISS-0017 bump |
| Self-host fixed point | PASS | successive compiler stages byte-identical |

### Regression

Q8_0 contracts passed independently and are not used as evidence for dense
tensor closure. The pre-existing AI-002 blocked contract concerns public
gradient observation and is outside VIRC-ISS-0017.

### Conformance

- The language specification's target-native SIMD requirement is satisfied for
  the implemented f64 native targets by NEON and SSE2 packed-double kernels.
- `--no-simd` selects the scalar implementation and preserves exact results.
- Unsupported Wasm behavior is explicit and occurs before artifact emission.

## 8. Acceptance Criteria

Mapping 1:1 với ISSUE:

- [x] capability matrix documents native vector kernels, tails, fallback, and
  Wasm diagnostic;
- [x] ARM64 emits and executes the NEON hot loop with exact edge parity;
- [x] x86-64 emits and executes the approved SSE2 f64 hot loop with exact edge
  parity;
- [x] Wasm reports the approved unsupported capability before artifact output;
- [x] `--no-simd` omits tensor vector instructions and preserves results;
- [x] disassembly and scalar controls prove tensor-kernel selection;
- [x] benchmarks record shape, dtype, warmup, repetitions, and throughput;
- [x] O0-O3, bundle sync, version policy, and fixed-point checks pass;
- [x] linked PLAN and REPORT are complete.

## 9. Known Limitations

- Only dense f64 is newly vectorized; f32, integers, bf16, and Q8_0 have
  separate paths/issues.
- x86-64 uses SSE2 rather than wider AVX variants.
- Wasm dense matmul remains unsupported.
- The x86 performance measurement used amd64 emulation on an ARM64 host; it is
  evidence of regression direction, not native-hardware capacity planning.

## 10. Remaining Work

Wider x86 ISA multiversioning and Wasm simd128 may be planned under the broader
backend/vectorization issues `VIRC-ISS-0036` and `VIRC-ISS-0057`. No additional
work is required for the scoped f64 native closure.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0017`
- `VIRC-PLN-0049`
- `VIRC-ISS-0036`
- `VIRC-ISS-0057`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-12 | Accepted implementation and verification report |
