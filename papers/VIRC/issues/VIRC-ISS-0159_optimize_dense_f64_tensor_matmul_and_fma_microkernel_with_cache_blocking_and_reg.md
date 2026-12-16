---
id: "VIRC-ISS-0159"
type: "ISSUE"
domain: "VIRC"
title: "Optimize dense f64 tensor matmul and FMA microkernel with cache blocking and register tiling"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "lower/lir_codegen/rt_stubs_math"
  - "tensor"
  - "simd"
related:
  issues:
    - "VIRC-ISS-0017"
  plans:
    - "VIRC-PLN-0137"
  reports:
    - "VIRC-RPT-0166"
supersedes: null
superseded_by: null
tags:
  - "matmul"
  - "tensor"
  - "fma"
  - "simd"
  - "cache-blocking"
  - "performance"
  - "arm64"
---

# VIRC-ISS-0159 — Optimize dense f64 tensor matmul and FMA microkernel with cache blocking and register tiling

## 1. Summary

The ARM64 NEON dense `f64` runtime matmul/FMA kernel (`emit_arm64_matmul_f64_neon_kernel`, used by both `tensor **` and `tensor ><`) achieves `~6.0 GFLOP/s` (`356–360 ms`) on a `1024×1024` `f64` matrix multiplication on Apple M2 — trailing Clang/Rust `-O3` (`~12.6 GFLOP/s`, `170 ms`) by `~2.1x`. Inspection of `compiler/src/lower/lir_codegen/rt_stubs_math/matmul.vri` confirms that the kernel uses an unblocked `i-j-k` traversal with 8 KB column strides on `B`, recomputes `i*K+k` and `k*N+j` with two integer `mul` instructions inside the innermost `k` loop, and only uses a 1×4 (`2× v2d`) accumulator footprint.

## 2. Context

`VIRC-ISS-0017` introduced native ARM64 NEON SIMD lowering for dense `f64` tensor `**` / `><`, verified on small `32×32` matrices (`tests/perf_contract/tensor_f64_matmul_bench.vri`) that fit entirely inside L1 cache. When scaled to realistic matrix sizes such as `1024×1024` (`3 × 8 MB = 24 MB`), the `i-j-k` unblocked kernel suffers severe cache-line thrashing and underutilizes Apple Silicon's 32 NEON vector registers and dual/quad FMA pipelines.

## 3. Expected Behavior

- Dense `f64` matmul (`**`) and FMA (`><`) stubs use cache-friendly blocking (`MC`/`KC`/`NC` tiling or `i-k-j` blocked traversal) so working strips of `A`, `B`, and `C` stay resident in L1/L2 cache for large matrices (`N >= 256`).
- The inner `k` loop uses pointer-increment addressing (zero `mul` instructions inside `loop_k`) and a multi-row, multi-column register-blocked NEON microkernel (e.g., `4×4` or `4×8` `f64` tile using `8–16` `v2d` accumulators with `fmla.2d` and `k`-unrolling) to hide FMA latency and amortize loads of `A` and `B`.
- Exact single-rounding FMA semantics for `><` and rectangular/odd-dimension tails remain bit-exact and verified across all existing tensor tests.

## 4. Actual Behavior

- `emit_arm64_matmul_f64_neon_kernel` in `compiler/src/lower/lir_codegen/rt_stubs_math/matmul.vri` (lines 168–218):
  - Iterates `i = 0..M`, then `j = 0..N` (step 4), then `k = 0..K` (`i-j-k` order), reading `B[k, j..j+3]` with stride `N * 8` bytes (`8192` bytes per `k` step at `N = 1024`), causing continuous L1/L2 cache misses.
  - Emits `arm64_mul_rrr(cb, 10, 6, 3)` (line 190) and `arm64_mul_rrr(cb, 16, 8, 4)` (line 195) inside the innermost `k` loop on every iteration.
  - Uses only 2 NEON accumulator registers (`v9`, `v12` for 1 row × 4 columns), exposing `fmla.2d` loop-carried dependency latency and requiring 3 loads per 2 FMAs.
- `emit_lir_rt_fma_f64_stub` (line 607) delegates directly to `emit_lir_rt_matmul_f64_stub`, so both `**` and `><` share the same `~6.0 GFLOP/s` ceiling on `1024×1024`.

## 5. Reproduction

Compile and run a `1024×1024` `tensor[f64; 1024, 1024]` `matA ** matB` (or `matA >< matB`) program with `virc -O3` on macOS ARM64:

```sh
./bin/virc -O3 matmul_tensor.vri -o /tmp/matmul_vir_tensor
/usr/bin/time -p /tmp/matmul_vir_tensor
```

Compare against `clang -O3` on an equivalent `1024×1024` `i-k-j` `double` matmul.

## 6. Evidence

- `CONFIRMED` (`compiler/src/lower/lir_codegen/rt_stubs_math/matmul.vri` lines 168–205): `emit_arm64_matmul_f64_neon_kernel` uses unblocked `i-j-k` loops, 2 `arm64_mul_rrr` calls inside `loop_quad_k`, and only 2 `v2d` accumulators (`v9`, `v12`).
- `OBSERVED` (Apple M2, 2 warmups + 10 interleaved runs, `1024×1024` `f64`, bit-exact output `16106091552 | 15333 | 15369`):
  - C (`clang -O3`, `i-k-j`): `169.97 ms` (`12.63 GFLOP/s`, 1.00x)
  - C++ (`clang++ -O3`, `i-k-j`): `170.45 ms` (`12.60 GFLOP/s`, 1.00x)
  - Rust (`rustc -C opt-level=3`, `i-k-j`): `171.95 ms` (`12.49 GFLOP/s`, 1.01x)
  - Go (`go1.26.1`, `i-k-j` scalar): `354.87 ms` (`6.05 GFLOP/s`, 2.09x)
  - Vir (`virc 2026.2.79 -O3`, `tensor **`): `356.12 ms` (`6.03 GFLOP/s`, 2.10x)
  - Vir (`virc 2026.2.79 -O3`, `tensor ><`): `360.45 ms` (`5.96 GFLOP/s`, 2.10x)

## 7. Scope

### Affected

- `compiler/src/lower/lir_codegen/rt_stubs_math/matmul.vri` (ARM64 NEON `f64` microkernel; optionally evaluate `f32` and `x86_64` AVX2/FMA stubs for parity during PLAN)
- Tensor matmul/FMA performance contracts under `tests/perf_contract/`

### Not affected / Unknown

- Scalar non-tensor loops (`VIRC-ISS-0157`, `VIRC-ISS-0160`).
- Quantized Q8_0 / GPU Metal matmul kernels.
- `x86_64` and `riscv64` `f64` matmul throughput (`NOT_VERIFIED` on hardware in this benchmark).

## 8. Impact

`tensor **` and `tensor ><` are flagship first-class native primitives in Vir (`VIR-SPC-0025`). Eliminating `i-j-k` cache thrashing and widening the register-blocked microkernel can lift `1024×1024` `f64` throughput from `~6 GFLOP/s` to well above naive C `-O3` (`12.6 GFLOP/s`), making Vir's native tensor operators genuinely competitive with BLAS-style kernels.

## 9. Preliminary Analysis

- `CONFIRMED`: Recomputing `i*K+k` and `k*N+j` with `mul` inside `loop_quad_k` plus 8 KB stride reads of `B` are directly visible in `matmul.vri` lines 190–205.
- `HYPOTHESIS`: Upgrading `emit_arm64_matmul_f64_neon_kernel` to a cache-blocked `4×4` or `4×8` register-tiled microkernel with pointer-increment addressing (0 `mul` in inner `k` loop) and `K`-blocking will achieve `>= 15–25 GFLOP/s` on Apple M2 (`< 140 ms` for `1024×1024`, beating naive `clang -O3` `i-k-j`).
- `NOT_VERIFIED`: Optimal tile sizes (`MC`/`KC`/`NC`) across M-series vs generic ARM64 cache hierarchies and whether `B`-panel packing is needed beyond simple cache blocking.

## 10. Acceptance Criteria

- [x] `emit_arm64_matmul_f64_neon_kernel` eliminates integer `mul` instructions from the innermost `k` loop, replaces unblocked `i-j-k` traversal with cache-blocked register tiling (`>= 4×4` or `4×8` `f64` microkernel), and preserves full correctness on square, rectangular, small (`1..15`), and odd-dimension matrices.
- [x] Single-rounding FMA contract (`tests/strict_v2/fma_f64_cancellation_e2e.vri` and all existing `tensor` `**` / `><` tests) continues to pass with zero regressions.
- [x] `1024×1024` `f64` `tensor **` and `tensor ><` runtime on Apple M2 improves by at least `2.5x` over the `356 ms` (`6.0 GFLOP/s`) baseline (targeting `<= 140 ms` / `>= 15 GFLOP/s`), matching or exceeding naive `clang -O3` `i-k-j`.
- [x] Registered correctness and performance regression tests pass under `./run_tests.sh`.

## 11. Related Papers

### Issues

- `VIRC-ISS-0017` — Initial native SIMD lowering for dense tensor matmul.

### Plans

- None yet.

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Opened `VIRC-ISS-0159` for cache-blocked, register-tiled dense `f64` tensor `**` / `><` microkernel optimization based on `matmul.vri` inspection and Apple M2 `1024×1024` benchmark evidence; linked to `VIRC-ISS-0017`. |
| 2026-12-16 | Resolved and closed via `VIRC-PLN-0137` and `VIRC-RPT-0166` (`virc 2026.2.80`): `1024×1024` `f64` `tensor **` `75 ms` (`28.6–29.4 GFLOP/s`, `4.53×`) and `tensor ><` `73 ms` (`29.4–29.8 GFLOP/s`, `4.68×`). |
| 2026-12-16 | Linked VIRC-PLN-0137 |
| 2026-12-16 | Linked VIRC-RPT-0166 |
