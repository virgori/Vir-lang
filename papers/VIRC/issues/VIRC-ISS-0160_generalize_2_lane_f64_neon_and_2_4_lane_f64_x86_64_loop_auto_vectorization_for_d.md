---
id: "VIRC-ISS-0160"
type: "ISSUE"
domain: "VIRC"
title: "Generalize 2-lane f64 NEON and 2/4-lane f64 x86-64 loop auto-vectorization for dynamic-trip-count kernels"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-16"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "simd"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0036"
    - "VIRC-ISS-0156"
    - "VIRC-ISS-0157"
    - "VIRC-ISS-0161"
    - "VIRC-ISS-0173"
  plans:
    - "VIRC-PLN-0140"
  reports:
    - "VIRC-RPT-0169"
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "auto-vectorization"
  - "f64"
  - "neon"
  - "avx2"
  - "sse2"
  - "performance"
  - "arm64"
  - "x86-64"
---

# VIRC-ISS-0160 — Generalize 2-lane f64 NEON and 2/4-lane f64 x86-64 loop auto-vectorization for dynamic-trip-count kernels

## 1. Summary

MIR loop auto-vectorization (`compiler/src/ir/mir/opt/loop_vectorize.vri`) currently vectorizes only constant-trip-count elementwise loops and three narrow hardcoded `f64x2` reduction idioms (`DOT_F64`, `SQDIFF_F64`, `LERP_DOT_F64`). General dynamic-trip-count contiguous `f64` loops — such as DAXPY (`c[j] = c[j] + a * b[j]`, e.g. the inner loop of `i-k-j` matrix multiplication), elementwise `c[j] = a[j] op b[j]`, and scalar-broadcast arithmetic loops — are not auto-vectorized into 2-lane `f64` on ARM64 NEON (`v2d`, `fmla.2d`/`fadd.2d`/`fmul.2d`) or 2-lane SSE2 / 4-lane AVX2 (`v4d`) on x86-64.

## 2. Context

`VIRC-ISS-0036` established target SIMD lowering, MC opcodes, and `--no-simd` / `--enable-avx2` / `--enable-fma` feature gates, and `VIRC-ISS-0156` upgraded IRC to allocate native SIMD vector registers (`v0..v31` / `xmm0..xmm15` / `ymm0..ymm15`). With the vector register allocator now in place, the remaining gap preventing ordinary Vir numeric loops from reaching Clang/Rust `-O3` SIMD throughput is the narrow pattern coverage of `loop_vectorize.vri`.

## 3. Expected Behavior

- At `-O2`/`-O3` (unless `--no-simd` is specified), `loop_vectorize.vri` generalizes beyond the 3 hardcoded reduction patterns to auto-vectorize dynamic-trip-count contiguous `f64` loops with a scalar epilogue tail, including:
  - Elementwise binary ops: `c[i] = a[i] op b[i]` (`+`, `-`, `*`, `/`)
  - Loop-invariant scalar broadcast & DAXPY / FMA accumulation: `c[i] = c[i] + s * b[i]` and `c[i] = s * a[i] + b[i]`
  - Contiguous `native_load of (f64)` / `native_store of (f64)` and bounds-checked slice/array loops (once alias safety is proven or guarded via runtime overlap check).
- Target lowering emits 2-lane `f64` (`v2d`, `fmla.2d` when FMA-eligible) on ARM64 NEON, 2-lane `f64` (`xmm` SSE2) on baseline x86-64, and 4-lane `f64` (`ymm` AVX2 + `vfmadd*pd` with `--enable-avx2 --enable-fma`) on x86-64.
- Scalar epilogue handles any remaining `0..(lanes - 1)` iterations bit-identically with `--no-simd`.

## 4. Actual Behavior

- `compiler/src/ir/mir/opt/loop_vectorize.vri` only matches constant-trip-count `c[i] = a[i] op b[i]` (lines 233–254) and 3 dynamic-trip-count reduction idioms (`MIR_INTR_VEC_DOT_F64`, `MIR_INTR_VEC_SQDIFF_F64`, `MIR_INTR_VEC_LERP_DOT_F64`, lines 318–760).
- A standard dynamic-trip-count `i-k-j` `f64` matmul inner loop (`cij + aik * bkj` with `native_load of (f64)` / `native_store of (f64)`) is not vectorized at all at `-O3`, running at `1.54 GFLOP/s` (`1398.16 ms` for `1024×1024`) vs Clang/Rust `-O3` at `12.6 GFLOP/s` (`170 ms`, which auto-vectorizes the inner `j` loop to NEON `fmla.2d`).

## 5. Reproduction

Compile a dynamic-trip-count `f64` DAXPY or `i-k-j` matmul loop (`matmul.vri` taking `side = 1024` via CLI) with `virc -O3 -S` on ARM64 or `linux-x86_64`:

```sh
./bin/virc -O3 -S -q matmul.vri -o /tmp/matmul_vir.s
grep -E "fmla|fadd.*2d|fmul.*2d" /tmp/matmul_vir.s
```

Observe zero NEON `v2d` instructions emitted in the inner `j` loop (and zero `xmm`/`ymm` packed `pd` instructions on `--target linux-x86_64 --enable-avx2`).

## 6. Evidence

- `CONFIRMED` (`compiler/src/ir/mir/opt/loop_vectorize.vri` lines 233–254 and 318–760): dynamic-trip-count `f64` vectorization only matches `DOT_F64`, `SQDIFF_F64`, and `LERP_DOT_F64`; general store-back elementwise and DAXPY (`c[j] += aik * b[j]`) loops are not matched.
- `OBSERVED` (Apple M2, `1024×1024` `f64` `i-k-j` manual loop, 2 warmups + 7 interleaved runs):
  - Rust (`rustc -C opt-level=3`, auto-vectorized NEON): `169.75 ms` (`12.65 GFLOP/s`)
  - C (`clang -O3`, auto-vectorized NEON): `170.51 ms` (`12.59 GFLOP/s`)
  - C++ (`clang++ -O3`, auto-vectorized NEON): `171.45 ms` (`12.53 GFLOP/s`)
  - Vir (`virc 2026.2.79 -O3`, unvectorized scalar): `1398.16 ms` (`1.54 GFLOP/s`, `8.24x` slower)
- `CONFIRMED` (`VIRC-ISS-0156`, closed): IRC now supports native SIMD vector register allocation on ARM64 and x86-64, removing the prior scratch-register bottleneck for vectorized loops.

## 7. Scope

### Affected

- `compiler/src/ir/mir/opt/loop_vectorize.vri` and `compiler/src/ir/mir/opt/loop_legality.vri` (generalized dynamic-trip-count `f64` vectorization, alias legality/runtime overlap guards, scalar epilogue generation, vector width selection per target)
- `compiler/src/ir/mir/opt/target.vri` and `compiler/src/ir/mir/opt/target_arm64.vri` (2-lane `f64` NEON vs 2-lane SSE2 / 4-lane AVX2 cost & width descriptors)
- `compiler/src/lower/lir_to_mc/arm64/vector.vri` and `compiler/src/lower/lir_to_mc/x86_64/` (packed `f64` broadcast, load/store, arithmetic, and FMA emission)

### Not affected / Unknown

- Scalar `f64` register allocation when loops cannot be vectorized (`VIRC-ISS-0157`).
- Native `tensor **` / `><` runtime stubs (`VIRC-ISS-0159`).
- RISC-V RVV scalable vectorization (may be tracked separately if not covered in initial rollout).

## 8. Impact

Generalizing 2-lane `f64` NEON and 2/4-lane `f64` x86-64 loop auto-vectorization brings ordinary hand-written Vir numeric loops (DAXPY, elementwise transforms, manual matmul, DSP filters) close to C/C++/Rust `-O3` SIMD throughput without requiring users to rewrite every loop as a hardcoded reduction idiom.

## 9. Preliminary Analysis

- `CONFIRMED`: `loop_vectorize.vri` already has `mir_lv_match_f64_index_load` and contiguous 8-byte stride recognition, plus `VIRC-ISS-0156` now provides native vector register coloring.
- `HYPOTHESIS`: Extending `loop_vectorize.vri` with a general vectorizable-store-loop recognizer (unit-stride `f64` loads + loop-invariant scalar broadcasts + binary/FMA ops + unit-stride `f64` store + runtime non-overlap guard + scalar epilogue) will auto-vectorize `i-k-j` matmul and DAXPY loops on both ARM64 NEON (`v2d`) and x86-64 SSE2/AVX2 (`v2d`/`v4d`).
- `NOT_VERIFIED`: Whether existing alias-check helpers in `loop_legality.vri` handle distinct `alloc(...)` pointers (`matA`, `matB`, `matC`) statically or require a lightweight runtime non-overlap versioned loop check.

## 10. Acceptance Criteria

- [x] `loop_vectorize.vri` auto-vectorizes dynamic-trip-count contiguous `f64` elementwise (`c[j] = a[j] op b[j]`) and DAXPY (`c[j] += s * b[j]`) loops with a scalar epilogue tail, guarded by static or runtime alias legality checks.
- [x] `-O3 -S` disassembly verifies 2-lane `f64` NEON (`v2d` `fadd`/`fmul`/`fmla`) on `macos-arm64`/`linux-arm64` and 2-lane SSE2 / 4-lane AVX2 (`addpd`/`mulpd`/`vaddpd`/`vmulpd`/`vfmadd*pd`) on `linux-x86_64` (respecting `--no-simd`, `--enable-avx2`, `--enable-fma`).
- [x] Runtime parity between `-O3` and `-O3 --no-simd` is verified across odd, zero, tiny (`1..7`), and large trip counts, including aliased-pointer negative tests that must fall back to scalar execution safely.
- [x] Registered regression tests and a DAXPY / `i-k-j` matmul performance contract pass under `./run_tests.sh`, demonstrating `>= 3x` speedup on ARM64 over unvectorized scalar execution.

## 11. Related Papers

### Issues

- `VIRC-ISS-0036` — Established multi-target SIMD infrastructure and initial `f64x2` reduction auto-vectorization.
- `VIRC-ISS-0156` — Added native SIMD vector register class to IRC register allocator.
- `VIRC-ISS-0157` — Companion issue for scalar `f64` register allocation when loops remain scalar.

### Plans

- None yet.

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Opened `VIRC-ISS-0160` for generalized 2-lane `f64` NEON and 2/4-lane `f64` x86-64 dynamic-trip-count loop auto-vectorization; linked to `VIRC-ISS-0036`, `VIRC-ISS-0156`, and `VIRC-ISS-0157`. |
| 2026-12-16 | Linked VIRC-PLN-0140 |
| 2026-12-16 | Closed `VIRC-ISS-0160` (`virc 2026.2.83`, `VIRC-RPT-0169`, `5.43×` ARM64 matmul speedup, x86-64 SSE2/AVX2/FMA disassembly verified); tracked live x86-64 runtime execution and parity in `VIRC-ISS-0161`. |
| 2026-12-16 | Linked VIRC-RPT-0169 |
| 2026-12-17 | Linked VIRC-ISS-0173 |
