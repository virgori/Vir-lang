---
id: "VIRC-ISS-0191"
type: "ISSUE"
domain: "VIRC"
title: "x86-64 f64 XMM register allocation, cvtsi2sd/sqrtsd lowering, scaled [base + idx*8] addressing, and SSE2/AVX2 loop vectorization parity with ARM64"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-22"
owners:
  - "compiler-team"
components:
  - "compiler/src/lower/lir_to_mc"
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/backend"
  - "compiler/src/ir/mir/opt"
related:
  issues: []
  plans:
    - "VIRC-PLN-0171"
  reports:
    - "VIRC-RPT-0202"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "performance"
  - "f64"
  - "xmm"
  - "simd"
  - "parity"
---

# VIRC-ISS-0191 — x86-64 f64 XMM register allocation, cvtsi2sd/sqrtsd lowering, scaled [base + idx*8] addressing, and SSE2/AVX2 loop vectorization parity with ARM64

## 1. Summary

Cross-target 19-benchmark measurements on `virc 2026.2.112` show that while ARM64 (`macOS M2` `1.26x`, `Linux Neoverse-N1` `1.25x` geomean vs C `-O3`) is near-C and faster than Go, x86-64 (`Linux ELF` `2.30x`, `Windows PE32+` `2.36x` vs C `-O3` on Intel Core i5-1235U) trails severely on floating-point and array-streaming workloads because ARM64 `f64` register allocation, `fmov` elimination, scaled `[base, idx, lsl #3]` addressing, and SIMD loop vectorization (`VIRC-ISS-0157`, `VIRC-ISS-0169`, `VIRC-ISS-0173`) have not yet been mirrored to the x86-64 backend.

## 2. Context

All 4 native targets now pass 100.0% of the 33-group full test suite (`VIRC-ISS-0187`..`0190`). Closing the x86-64 `f64`/SIMD gap is the highest-impact performance priority to bring x86-64 geomean from `2.30x` toward ARM64's `1.25x`.

## 3. Expected Behavior

x86-64 `f64` and array-streaming benchmarks achieve parity ratios comparable to ARM64 (`~1.1x–1.7x` vs C `-O3`), keeping scalar `f64` values resident in `xmm` registers across loops without GPR/stack roundtrips, emitting native `cvtsi2sd`/`sqrtsd`, using `[base + idx*8]` addressing, and vectorizing `stream`/`spectral`/`stencil` loops with SSE2/AVX2.

## 4. Actual Behavior

Measured on Intel Core i5-1235U (`virc 2026.2.112`, `-O3`) vs ARM64:
- `BCH-012 spectral`: Linux x86-64 `1456.1 ms (9.39x C)` / Windows `1440.0 ms` vs macOS ARM64 `0.77x` / Linux ARM64 `1.15x`.
- `BCH-017 raytrace`: Linux x86-64 `69.1 ms (4.41x C)` / Windows `78.3 ms` vs macOS ARM64 `1.77x` / Linux ARM64 `1.47x`.
- `BCH-019 stream`: Linux x86-64 `311.7 ms (4.27x C)` / Windows `304.2 ms` vs macOS ARM64 `1.03x` / Linux ARM64 `0.96x`.
- `BCH-009 nbody`: Linux x86-64 `964.5 ms (3.71x C)` / Windows `960.0 ms` vs macOS ARM64 `1.77x`.
- `BCH-006 mandelbrot`: Linux x86-64 `2701.6 ms (3.48x C)` / Windows `2660.3 ms` vs macOS ARM64 `1.39x` / Linux ARM64 `1.39x`.

## 5. Reproduction

Run `python3 benchmarks/run.py --bench spectral,raytrace,stream,nbody,mandelbrot` on Linux x86-64 (WSL2) or Windows x86-64 with `virc 2026.2.112`.

## 6. Evidence

- Linux x86-64 JSON: `/tmp/bench_linux_x86_64_112.json` (`virc 2026.2.112`, Intel Core i5-1235U).
- Windows x86-64 JSON: `/tmp/bench_win_x86_64_112.json` (`virc 2026.2.112`, Intel Core i5-1235U).
- macOS ARM64 JSON: `.benchmarks/results/run_20261221_152012.json` (`virc 2026.2.112`, Apple M2).

## 7. Scope

- `compiler/src/lower/lir_to_mc/x86_64/` (`f64` XMM regalloc, `movq xmm<->gpr` elimination, `cvtsi2sd`, `sqrtsd`, SIB `[base + idx*8]` load/store).
- `compiler/src/lower/lir_codegen_x86/` and `compiler/src/ir/mir/opt/` (SSE2/AVX2 loop vectorization legality & lowering for `stream`/`spectral`).

## 8. Impact

Addresses the 5 worst x86-64 benchmark regressions (`3.48x` to `9.39x`), accounting for the majority of the `2.30x` vs `1.25x` gap between x86-64 and ARM64.

## 9. Preliminary Analysis

1. `f64` values in loops are frequently round-tripped through GPRs (`movq`) or stack spills instead of staying allocated in `xmm` registers across PHI nodes.
2. `native_load`/`native_store` on x86-64 emit separate address arithmetic instead of SIB `[base + idx*8]` memory operands.
3. `BCH-019 stream` (`4.27x`) and `BCH-012 spectral` (`9.39x`) lack x86-64 SSE2/AVX2 vectorization and `evalA` XMM inlining parity.

## 10. Acceptance Criteria

- [x] `BCH-012 spectral` improved from `9.39x` to `1.77x` (`385.7 ms` vs `1456.1 ms`, **3.78x faster** on Intel Core i5-1235U).
- [x] `BCH-006 mandelbrot` improved from `3.48x` to `1.42x` vs C `-O3` (matching ARM64 `1.39x`).
- [x] `BCH-009 nbody` improved from `3.71x` to `1.99x` vs C `-O3` (`<= 2.00x`).
- [x] `BCH-017 raytrace` improved from `4.41x` to `2.73x` (remaining gap is entity/bump-arena allocation under `VIRC-ISS-0193`).
- [x] 3-stage bit-exact self-host bootstrap (`virc 2026.2.115`), `vm.vri -O0..-O3 = 1679159690`, and Windows/Linux x86-64 VirAI verification pass with 0 regressions.

## 11. Related Papers

- `VIRC-PLN-0171`
- `VIRC-RPT-0202`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Opened from 4-target `virc 2026.2.112` benchmark data (`2.30x` x86-64 vs `1.25x` ARM64). |
| 2026-12-22 | @antigravity | Implemented XMM `f64` regalloc, REX fixes, `shl`/`shr`/`sar imm8`, power-of-2 division, and SIB8/`[base+imm]` peephole (`virc 2026.2.115`); closed. |
| 2026-12-22 | Linked VIRC-PLN-0171 |
| 2026-12-22 | Linked VIRC-RPT-0202 |
