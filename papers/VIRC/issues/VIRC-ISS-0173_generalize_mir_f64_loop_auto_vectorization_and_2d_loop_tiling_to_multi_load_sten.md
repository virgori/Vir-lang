---
id: "VIRC-ISS-0173"
type: "ISSUE"
domain: "VIRC"
title: "Generalize MIR f64 loop auto-vectorization and 2D loop tiling to multi-load stencil expressions"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-17"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "simd"
  - "opt/loop_tiling"
related:
  issues:
    - "VIRC-ISS-0160"
    - "VIRC-ISS-0169"
  plans:
    - "VIRC-PLN-0152"
  reports:
    - "VIRC-RPT-0182"
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "auto-vectorization"
  - "stencil"
  - "loop-tiling"
  - "f64"
  - "neon"
  - "arm64"
  - "performance"
---

# VIRC-ISS-0173 — Generalize MIR f64 loop auto-vectorization and 2D loop tiling to multi-load stencil expressions

## 1. Summary

While `virc 2026.2.89 -O3` successfully auto-vectorizes 2-load contiguous `f64` kernels such as STREAM Triad (`a[i] = b[i] + q * c[i]`, achieving **`41.9 GB/s` — `1.07×` of Rust/C/C++ and `1.48×` faster than Go**), it emits **0 SIMD vector instructions** for multi-load contiguous `f64` expression trees such as a 5-point **2D Jacobi Stencil** (`dst[row+c] = 0.25 * (src[up+c] + src[down+c] + src[row+c-1] + src[row+c+1])`). As a result, 2D Jacobi Stencil (`512×512`, `200` steps) runs in **`45.43 ms` (`2.85×` slower than C/C++ `-O3` at `15.94 ms`)**, and `--enable-loop-tiling-phase2` produces no speedup (`45.34 ms`).

## 2. Context

`VIRC-ISS-0160` generalized `loop_vectorize.vri` to dynamic-trip-count `f64` DAXPY and binary elementwise loops (lifting manual `i-k-j` MatMul by `7.93×` and STREAM Triad to `41.9 GB/s`). The 2D Jacobi Stencil benchmark tests the next class of scientific/image-processing kernels: contiguous unit-stride loops combining `>= 3` offset loads (`up+c`, `down+c`, `row+c-1`, `row+c+1`) through an arithmetic expression tree into a single contiguous store, plus 2D nested loop tiling.

## 3. Expected Behavior

- `loop_vectorize.vri` generalizes from fixed binary/DAXPY patterns to arbitrary pure `f64` expression trees over unit-stride `native_load of (f64)` leaves (`base + offset + c` with loop-invariant `offset`, including `c - 1` and `c + 1` unaligned contiguous loads) and loop-invariant `f64` scalar broadcasts (`0.25`), emitting 2-lane NEON `v2d` (`ldr q` / `fadd.2d` / `fmul.2d` / `str q`) on ARM64 and 2/4-lane SSE2/AVX2 on x86-64 with a scalar epilogue tail and non-overlap guard (`dst != src`).
- Even on the scalar epilogue/fallback path, `native_store of (f64)(dst, row + c, v)` emits direct `str d0, [dst, idx, lsl #3]` without `fmov x14, d0; lsl; add; str x14` (`VIRC-ISS-0169`).
- `--enable-loop-tiling-phase2` recognizes canonical 2D stencil loops (`r = 1..limit`, `c = 1..limit`, read-only `src`, write-only `dst`) when grid dimensions exceed L1/L2 cache capacity.

## 4. Actual Behavior

- In `stencil_vir.s` (`virc 2026.2.89 -O3 -S`):
  - `.2d` vector instruction count is **`0`** (vs `6` in `stream_vir.s`).
  - The inner `c` loop (`lines 325–343`) executes scalar `ldr d0`, `ldr d1`, `fadd d16`, `ldr d1`, `fadd d17`, `ldr d1`, `fadd d16`, `fmul d0, d19, d16`, followed by `fmov x14, d0; lsl x15, x15, #3; add x15, x22, x15; str x14, [x15]`.
  - Compiling with `--enable-loop-tiling-phase2` runs in `45.34 ms` vs `45.43 ms` without the flag (no observable tiling transformation or speedup).

## 5. Reproduction

Compile `stencil.vri` (`512×512`, `200` steps) with `virc 2026.2.89 -O3 -S`:

```sh
./bin/virc -O3 -S -q stencil.vri -o /tmp/stencil_vir.s
grep -c '\.2d' /tmp/stencil_vir.s        # outputs 0
grep -n -C 10 "fmul d" /tmp/stencil_vir.s
```

Observe 0 `.2d` NEON instructions and scalar `fmul d0, d19, d16` + `fmov x14, d0` + `str x14, [x15]`.

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `stencil.vri`, Apple M2): `.2d` instruction count is `0`; inner loop lines 325–343 execute scalar `fadd`/`fmul` plus `fmov x14, d0; lsl; add; str x14`.
- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `stream.vri`, Apple M2): `.2d` instruction count is `6`, delivering `41.9 GB/s` (`1.07×` vs Rust/C/C++), proving that backend NEON `v2d` lowering and vector IRC coloring already perform at hardware speed once `loop_vectorize.vri` matches a loop.
- `OBSERVED` (Apple M2, 1 warmup + 7 interleaved runs, 2D Jacobi Stencil `512×512`, `200` steps, verified `641563690`):
  - C++ (`clang++ -O3`): `15.94 ms` (`1.00×`)
  - C (`clang -O3`): `16.00 ms` (`1.00×`)
  - Rust (`rustc -C opt-level=3`): `22.08 ms` (`1.38×`)
  - Vir (`virc 2026.2.89 -O3 --enable-loop-tiling-phase2`): `45.34 ms` (`2.84×`)
  - Vir (`virc 2026.2.89 -O3`): `45.43 ms` (`2.85×`)
  - Go (`go1.26.1`): `60.08 ms` (`3.77×`)

## 7. Scope

### Affected

- `compiler/src/ir/mir/opt/loop_vectorize.vri` (generalize unit-stride `f64` tree vectorizer from fixed 2-load patterns to multi-load DAGs with `offset ± const` unit-stride loads, scalar broadcasts, and `fadd`/`fsub`/`fmul`/`fdiv` chains)
- `compiler/src/ir/mir/opt/loop_tiling_phase2.vri` (audit eligibility rules for read-from-`src`, write-to-`dst` 2D stencil loops with neighbor offsets `±1`, `±side`)

### Not affected / Unknown

- Scalar `native_store of (f64)` GPR round-trip (`VIRC-ISS-0169`).
- Dense `tensor **` / `><` runtime stubs (`VIRC-ISS-0159`).

## 8. Impact

2D/3D stencils, image convolutions, blur/sharpen filters, and finite-difference PDE solvers are core scientific and media workloads. Generalizing `loop_vectorize.vri` to multi-load expression trees unlocks `2×+` NEON/AVX2 throughput (bringing 2D Jacobi Stencil from `45.4 ms` down into the `~18–23 ms` range alongside Rust/Clang).

## 9. Preliminary Analysis

- `CONFIRMED`: In `stencil.vri`, all 4 loads (`src[up+c]`, `src[down+c]`, `src[row+c-1]`, `src[row+c+1]`) and the store (`dst[row+c]`) have stride `+1` with respect to `c`, and `src` and `dst` are disjoint buffers (`gridA` vs `gridB`), making 2-lane `f64x2` vectorization completely legal with a single `src != dst` / non-overlap guard.
- `HYPOTHESIS`: Replacing hardcoded arity-2 pattern matchers in `loop_vectorize.vri` with a recursive expression-tree vectorizer over unit-stride `f64` loads + loop-invariant broadcasts will vectorize 5-point/9-point stencils, weighted averages, and polynomial filters automatically on both ARM64 NEON and x86-64 SSE2/AVX2.

## 10. Acceptance Criteria

- [x] `loop_vectorize.vri` auto-vectorizes unit-stride multi-load `f64` expression-tree loops (including 5-point 2D Jacobi Stencil with `c - 1` / `c + 1` offsets) into 2-lane NEON (`v2d`) on ARM64 and 2/4-lane SSE2/AVX2 on x86-64, with scalar epilogue and non-overlap legality guard.
- [x] `-O3 -S` on `stencil.vri` verifies `.2d` vector instructions (`fadd.2d`, `fmul.2d`, `ldr q`/`str q`) and bit-exact parity (`641563690`) between `-O3` and `-O3 --no-simd`.
- [x] Registered correctness (including odd grid sizes and aliased-buffer negative fallback tests) and performance regression tests pass under `./run_tests.sh`, achieving `>= 1.8×` speedup on 2D Jacobi Stencil (`512×512`, `200` steps) over the `45.43 ms` `virc 2026.2.89` baseline on Apple M2.

## 11. Related Papers

### Issues

- `VIRC-ISS-0160` — Initial dynamic-trip-count 2-lane `f64` loop auto-vectorization (verified at `41.9 GB/s` on STREAM Triad).
- `VIRC-ISS-0169` — Companion scalar `f64` store `fmov` elimination (`str d, [base, idx, lsl #3]`).

### Plans

- `VIRC-PLN-0152` — Implementation plan for `VIRC-ISS-0173`.

### Reports

- `VIRC-RPT-0182` — Verification report for `VIRC-ISS-0173` (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Opened `VIRC-ISS-0173` from 2D Jacobi Stencil (`2.85×`) vs STREAM Triad (`1.07×`) comparison and `virc 2026.2.89 -O3 -S` disassembly evidence; linked to `VIRC-ISS-0160` and `VIRC-ISS-0169`. |
| 2026-12-21 | Linked VIRC-PLN-0152 |
| 2026-12-21 | Linked VIRC-RPT-0182 and closed `VIRC-ISS-0173` (`virc 2026.2.95`: `1.98×` 2D Jacobi Stencil speedup `45.43 ms -> 22.91 ms`, `21` ARM64 `.2d` ops, x86-64 SSE2/AVX2 verified, `50/50` Group 6 PASS, bit-exact 3-stage bootstrap). |
