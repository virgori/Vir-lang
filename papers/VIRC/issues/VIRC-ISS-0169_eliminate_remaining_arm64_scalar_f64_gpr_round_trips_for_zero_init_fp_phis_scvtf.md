---
id: "VIRC-ISS-0169"
type: "ISSUE"
domain: "VIRC"
title: "Eliminate remaining ARM64 scalar f64 GPR round-trips for zero-init FP PHIs, scvtf, and indexed f64 loads"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/lir"
  - "regalloc"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0157"
    - "VIRC-ISS-0167"
    - "VIRC-ISS-0170"
    - "VIRC-ISS-0172"
    - "VIRC-ISS-0173"
  plans:
    - "VIRC-PLN-0148"
  reports:
    - "VIRC-RPT-0178"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "f64"
  - "fp"
  - "regalloc"
  - "codegen"
  - "performance"
---

# VIRC-ISS-0169 — Eliminate remaining ARM64 scalar f64 GPR round-trips for zero-init FP PHIs, scvtf, and indexed f64 loads

## 1. Summary

Despite `VIRC-ISS-0157` (scalar FP register class) and `VIRC-ISS-0167` (direct FP `ldr`/`str` coalescing), scalar `f64` reduction loops such as Spectral Norm (`N = 2000`) still run **`6.15×` slower than Clang `-O3` (`1227.04 ms` vs `199.61 ms`)** and **`7.85×` slower than Rust `-O3` (`156.22 ms`)** on Apple M2. Even when `evalA` is manually inlined, the exact same 10-instruction scalar inner loop still takes **`1151.07 ms` (`5.75×` slower than Clang's unvectorized scalar loop)** because three remaining lowering paths bounce `f64` values back into integer GPRs (`x*`):

1. A loop-carried `f64` accumulator initialized to `0.0` (`var sum: f64 = 0.0`) is lowered to `movz x20, #0` (GPR), forcing **two cross-domain `fmov` instructions (`fmov d0, x20; fadd d0, d0, d17; fmov x20, d0`) directly on the loop-carried recurrence path** every iteration.
2. Integer-to-`f64` conversion (`denom as f64` → `scvtf`) writes back to a GPR (`scvtf d0, x26; fmov x26, d0; fmov d1, x26`) instead of keeping the result in an FP `d` VReg.
3. Scaled-index `native_load of (f64)(v, j)` emits `ldr x8, [x23, x25, lsl #3]; fmov d1, x8` instead of `ldr d1, [x23, x25, lsl #3]` (and `str x20, [x22, x21, lsl #3]` instead of `str d`).

## 2. Context

`VIRC-ISS-0157` reduced Mandelbrot (`4000×4000`) by `4.42×` (`4580 ms → 1036 ms`), and `VIRC-ISS-0167` reduced N-Body (`5M` steps) by `1.76×` (`475 ms → 269 ms`). Spectral Norm (`N = 2000`, 160M inner loop iterations) exposes the exact remaining holes where `f64` VRegs lose FP register class assignment and regress into GPR-hosted `fmov` ping-ponging.

## 3. Expected Behavior

- Loop-carried `f64` accumulators initialized to `0.0` (or any float constant) preserve their `F64` register class across PHI nodes and allocate to architectural FP registers (`d*`), initialized via `movi d, #0` / `fmov d, xzr` instead of `movz x, #0`.
- `scvtf` (`int` → `f64` cast) targets an FP `d` VReg directly without emitting `fmov x, d; fmov d, x`.
- Scaled-index `native_load of (f64)` / `native_store of (f64)` lower directly to `ldr d, [base, idx, lsl #3]` / `str d, [base, idx, lsl #3]` with zero GPR round-trip.
- Inner `f64` reduction loops like `multAv` / `multAtv` in Spectral Norm execute with **0 `fmov d↔x` instructions** inside the loop body, approaching Clang `-O3`'s scalar loop (`~200 ms`).

## 4. Actual Behavior

In `spectral_inline.vri` (manually inlined `evalA`) compiled with `virc 2026.2.89 -O3 -S`, the inner loop `LBB_4_7` of `_multAv` emits **5 `fmov d↔x` instructions per iteration**:

```asm
LBB_4_7:
    ...
    scvtf d0, x26
    fmov  x26, d0              ; redundant FP -> GPR
    fmov  d1, x26              ; redundant GPR -> FP
    fdiv  d16, d18, d1
    ldr   x8, [x23, x25, lsl #3]
    fmov  d1, x8               ; GPR load + fmov instead of ldr d1, [x23, x25, lsl #3]
    fmul  d17, d16, d1
    fmov  d0, x20              ; loop-carried sum in GPR x20 -> FP!
    fadd  d0, d0, d17
    fmov  x20, d0              ; loop-carried sum FP -> GPR x20!
    add   x25, x25, #1
    b     LBB_4_6
```

By contrast, `clang -O3 -S` (`LBB0_7`, completely scalar — not vectorized) keeps `sum` in `d1`, converts directly into `d2`, loads `d3` via `ldr d3, [x19, x11, lsl #3]`, and accumulates with `fmadd d1, d2, d3, d1` (10 instructions, 0 `fmov`, `199.61 ms`).

## 5. Reproduction

Compile Spectral Norm (`N = 2000`) — or a minimal `f64` reduction loop `var sum: f64 = 0.0; when j < n loop sum = sum + (1.0 / ((j + 1) as f64)) * native_load of (f64)(v, j); j = j + 1 end` — with `virc 2026.2.89 -O3 -S`:

```sh
./bin/virc -O3 -S -q spectral_inline.vri -o /tmp/spectral_inline.s
awk '/^_multAv:/{f=1} f{print} /^_multAtv:/{if(f)exit}' /tmp/spectral_inline.s
```

Observe `movz x20, #0` in `LBB_4_4` and 5 `fmov` instructions in `LBB_4_7`.

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `spectral_inline.vri`, Apple M2): `LBB_4_4` initializes `sum` via `movz x20, #0`, and `LBB_4_7` emits 5 `fmov d↔x` instructions per iteration (`scvtf` + `fmov x26, d0` + `fmov d1, x26`, `ldr x8` + `fmov d1, x8`, `fmov d0, x20` + `fadd` + `fmov x20, d0`).
- `CONFIRMED` (`Apple clang 21.0.0 -O3 -S` on `spectral.c`, `LBB0_7`): 10 scalar instructions (`add`, `madd`, `add ... lsr #1`, `scvtf d2`, `fdiv d2`, `ldr d3, [x19, x11, lsl #3]`, `fmadd d1, d2, d3, d1`, `add`, `cmp`, `b.ne`) with 0 `fmov`.
- `OBSERVED` (Apple M2, Spectral Norm `N = 2000`, 1 warmup + 7 interleaved runs, verified output `1274224152`):
  - Rust (`rustc -C opt-level=3`): `156.22 ms` (`1.00×`)
  - C (`clang -O3`): `199.61 ms` (`1.28×`)
  - C++ (`clang++ -O3`): `200.67 ms` (`1.28×`)
  - Go (`go1.26.1`): `203.36 ms` (`1.30×`)
  - Vir (`virc 2026.2.89 -O3`, original): `1227.04 ms` (`7.85×`)
  - Vir (`virc 2026.2.89 -O3`, manually inlined `evalA`): `1151.07 ms` (`5.77×` vs Clang scalar)

## 7. Scope

### Affected

- `compiler/src/ir/lir/` (preserve `F64` VReg class through zero-constant `0.0` initializers, `PHI` nodes, `scvtf` casts, and `native_load of (f64)` / `native_store of (f64)`)
- `compiler/src/lower/lir_to_mc/arm64/` (emit `movi d, #0` / `fmov d, xzr` for `0.0`, direct `scvtf d_dst, x_src`, `ARM64_LDR_D_REG_LSL3` / `ARM64_STR_D_REG_LSL3` for scaled-index `f64` memory ops, and direct FP `fadd`/`fmul`/`fdiv` without GPR round-trips)

### Not affected / Unknown

- Inlining of `evalA` itself (tracked separately in `VIRC-ISS-0170`).
- Auto-vectorization of `fdiv.2d` loops (separate from scalar FP register residency).

## 8. Impact

Any Vir numerical loop that accumulates a `var sum: f64 = 0.0`, casts integers to `f64` inside a loop, or reads `f64` arrays via `native_load of (f64)` suffers a `4×–6×` Apple Silicon pipeline stall from cross-domain `fmov` recurrences.

## 9. Preliminary Analysis

- `CONFIRMED`: Because `0.0` has bit pattern `0`, constant folding / MIR-to-LIR lowering treats `sum = 0.0` as integer `Imm(0)` (`movz x20, #0`), which causes the PHI VReg `sum` to fail FP-class classification in LIR/IRC and fall back to integer GPR `x20`.
- `CONFIRMED`: `scvtf` and scaled-index `native_load of (f64)` still materialize into GPR destinations before feeding FP consumers.
- `HYPOTHESIS`: Fixing FP-class propagation for `0.0` PHIs, `scvtf`, and `native_load/store of (f64)` (plus `ARM64_LDR_D_REG_LSL3` / `ARM64_STR_D_REG_LSL3`) will reduce manually-inlined Spectral Norm from `1151 ms` to `~200–250 ms` (`~4.5×–5.5×` speedup) and further improve N-Body (`269 ms`).

## 10. Acceptance Criteria

- [x] `var sum: f64 = 0.0` loop accumulators allocate to FP `d` registers (`movi d, #0` / `fmov d, xzr`) with zero `fmov d↔x` inside the reduction loop.
- [x] `scvtf` (`int as f64`) writes directly to an FP `d` destination VReg without `fmov x, d; fmov d, x` round-trips.
- [x] Scaled-index `native_load of (f64)` and `native_store of (f64)` lower directly to `ldr d, [base, idx, lsl #3]` / `str d, [base, idx, lsl #3]` on ARM64.
- [x] Registered regression tests verify zero `fmov` in the `multAv` inner loop (`-O3 -S`), bit-exact Spectral Norm output (`1274224152`), 3-stage self-host determinism, and `>= 3.5×` speedup on inlined Spectral Norm (`N = 2000`) on Apple M2.

## 11. Related Papers

### Issues

- `VIRC-ISS-0157` — Initial scalar FP register class in IRC.
- `VIRC-ISS-0167` — Native `fsqrt` lowering and direct FP `ldr`/`str` coalescing.
- `VIRC-ISS-0170` — Companion inliner issue for `evalA` in Spectral Norm.

### Plans

- `VIRC-PLN-0148`

### Reports

- `VIRC-RPT-0178`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Opened `VIRC-ISS-0169` from Spectral Norm (`N = 2000`) benchmark and `virc 2026.2.89 -O3 -S` disassembly confirming 5 `fmov d↔x` round-trips per iteration in `_multAv`; linked to `VIRC-ISS-0157`, `VIRC-ISS-0167`, and `VIRC-ISS-0170`. |
| 2026-12-17 | Linked VIRC-ISS-0172 |
| 2026-12-17 | Linked VIRC-ISS-0173 |
| 2026-12-17 | Linked VIRC-PLN-0148 |
| 2026-12-17 | Linked VIRC-RPT-0178 |
