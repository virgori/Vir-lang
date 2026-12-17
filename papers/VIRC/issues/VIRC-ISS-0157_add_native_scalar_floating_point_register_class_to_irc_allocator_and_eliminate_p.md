---
id: "VIRC-ISS-0157"
type: "ISSUE"
domain: "VIRC"
title: "Add native scalar floating-point register class to IRC allocator and eliminate per-op GPR-FP round-trips"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-16"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/lir"
  - "regalloc"
  - "lower/lir_to_mc"
  - "opt/licm"
related:
  issues:
    - "VIRC-ISS-0156"
    - "VIRC-ISS-0160"
    - "VIRC-ISS-0169"
  plans:
    - "VIRC-PLN-0138"
  reports:
    - "VIRC-RPT-0167"
supersedes: null
superseded_by: null
tags:
  - "fp"
  - "f64"
  - "regalloc"
  - "codegen"
  - "performance"
  - "arm64"
---

# VIRC-ISS-0157 — Add native scalar floating-point register class to IRC allocator and eliminate per-op GPR-FP round-trips

## 1. Summary

Scalar floating-point values (`f64`/`f32`) are currently allocated in general-purpose integer registers (`x*`) or stack slots rather than a dedicated scalar FP register class (`d0..d31` on ARM64). On every scalar FP operation (`+`, `-`, `*`, `/`, `<`/`>`), `lir_to_mc` moves operands from integer GPRs into fixed scratch registers (`d0`, `d1`) via `fmov`, executes the FP instruction, and immediately moves the result back to an integer GPR via `fmov` (or spills to stack). Combined with inline re-materialization of float immediates inside hot loops and unfused `fcmp`/`cset`/`cbnz`/`b` branches, scalar `f64` loops run ~6.1x slower than Clang `-O3` on Apple M2 (`4580.6 ms` vs `746.5 ms` on a 4000×4000 Mandelbrot kernel).

## 2. Context

`VIRC-ISS-0156` (closed in `virc 2026.2.79`) added a dedicated SIMD vector register class to the Iterated Register Coalescing (IRC) graph-coloring allocator, explicitly leaving scalar integer/float IRC allocation unchanged (§7 of `VIRC-ISS-0156`). While integer-heavy workloads compiled with `virc -O3` are already within `1.23x–1.50x` of Clang `-O3` (Sieve 50M: `1.23x`, Quicksort 5M: `1.25x`, Hash Table 10M: `1.50x`) and `arena:` Binary Trees outperforms C/C++/Rust/Go by `2.47x–3.14x`, scalar `f64` loops exhibit a `6.1x–8.2x` gap due to GPR-hosted FP lowering.

## 3. Expected Behavior

- Scalar `f32`/`f64` virtual registers are assigned to a dedicated scalar FP register class in LIR and colored directly into architectural FP registers (`d0..d31` on ARM64, with callee-saved `d8..d15` ABI preservation across calls and 8-byte aligned FP spill slots when spilling is required).
- Chained scalar FP operations inside a loop stay resident in FP registers without per-operation `fmov d, x` / `fmov x, d` cross-domain round-trips or redundant stack reloads/stores.
- Loop-invariant floating-point constants (such as `2.0` and `4.0`) are hoisted out of hot loops rather than re-materialized with 4-instruction `movz`/`movk` + `fmov` sequences on every iteration.
- Floating-point comparisons feeding a conditional branch lower directly to `fcmp` + `b.<cc>` instead of `fcmp` + `cset` + `cbnz` + `b`.

## 4. Actual Behavior

- `compiler/src/lower/lir_to_mc/arm64/alu_mem.vri` lowers every scalar `LirOp.Add`/`Sub`/`Mul`/`Div` on float operands by emitting `ARM64_FMOV_DX` into scratch `d0`/`d1`, executing `ARM64_FADD_DDD`/`ARM64_FSUB_DDD`/`ARM64_FMUL_DDD`, and immediately emitting `ARM64_FMOV_XD` back to an integer GPR (or `ARM64_STR_D_UOFF` to stack).
- Float immediates inside loops emit `emit_arm64_movz_imm64` (4 instructions: `movz` + 3× `movk`) followed by `ARM64_FMOV_DX` on every iteration.
- Float comparisons feeding a branch emit `fcmp` + `cset` + `cbnz` + `b`.
- On a 4000×4000 Mandelbrot inner loop (`maxIter = 50`), `virc -O3 -S` emits ~60 instructions per iteration (including 20 cross-domain `fmov x↔d` instructions, 8 stack `ldur`/`stur` operations, and 2 inline 4-instruction float constant materializations), whereas `clang -O3 -S` emits 12 instructions with 0 `fmov`, 0 stack accesses, and 0 loop-body constant materializations.

## 5. Reproduction

Create a minimal Mandelbrot loop fixture (e.g. `mandelbrot.vri` with `size = 4000`, `maxIter = 50`, iterating `zr2 = zr * zr`, `zi2 = zi * zi`, `if zr2 + zi2 > 4.0 do break end`, `zi = 2.0 * zr * zi + ci`, `zr = zr2 - zi2 + cr`) and run on macOS ARM64 (`virc 2026.2.79`):

```sh
./bin/virc -O3 -S mandelbrot.vri -o /tmp/mandelbrot_vir.s
./bin/virc -O3 mandelbrot.vri -o /tmp/mandelbrot_vir
grep -n -C 5 "fmul\|fadd\|fsub\|fcmp" /tmp/mandelbrot_vir.s | head -n 60
```

Observe repeated `fmov d0, x26` / `fmov x27, d0` pairs around every `fmul`/`fadd`/`fsub`, stack `stur`/`ldur` spills of `zr2`/`zi2`/`cr`/`ci`, and `movz`/`movk`×3 + `fmov` reconstructions of `4.0` and `2.0` inside the inner loop body.

## 6. Evidence

- `CONFIRMED` (`compiler/src/lower/lir_to_mc/arm64/alu_mem.vri` lines 205–224 and 305): scalar `f64` `Add`/`Sub`/`Mul` lowering unconditionally loads operands via `ARM64_FMOV_DX` (or `ARM64_LDR_D_UOFF` / `emit_arm64_movz_imm64` + `ARM64_FMOV_DX`) into fixed scratch registers `d0`/`d1`, executes the FP op, and writes back via `ARM64_FMOV_XD` (or `ARM64_STR_D_UOFF`).
- `CONFIRMED` (`virc 2026.2.79 -O3 -S` on `mandelbrot.vri`, Apple M2): inner loop (`LBB_3_16`–`LBB_3_20`) emits ~60 instructions/iter with 20 `fmov d↔x`, 8 `ldur`/`stur`, 2× 5-instruction float immediate materializations (`4.0`, `2.0`), and `fcmp`+`cset`+`cbnz`+`b`.
- `CONFIRMED` (`Apple clang 21.0.0 -O3 -S` on equivalent `mandelbrot.c`): inner loop (`LBB0_9`) emits 12 instructions/iter (`fmul`, `fmul`, `fadd`, `fcmp`, `b.gt`, `fsub`, `fadd`, `fadd`, `fmadd`, `mov`, `subs`, `b.ne`) with 0 `fmov`, 0 stack accesses, and hoisted `fmov d3, #4.0`.
- `OBSERVED` (Apple M2, 2 warmups + 8 interleaved runs, 4000×4000 Mandelbrot):
  - C++ (`clang++ -O3`): `746.48 ms` (1.00x)
  - C (`clang -O3`): `748.94 ms` (1.00x)
  - Go (`go1.26.1`): `764.64 ms` (1.02x)
  - Rust (`rustc 1.94.0 -C opt-level=3`): `829.80 ms` (1.11x)
  - Vir (`virc 2026.2.79 -O3`): `4580.60 ms` (6.14x)
- `OBSERVED` (Apple M2, 1024×1024 manual `f64` `i-k-j` matmul loop without `**`): Vir `-O3` ran in `1398.16 ms` (`1.54 GFLOP/s`, `8.24x` slower than Rust/C `-O3` at `170 ms` and `3.85x` slower than Go scalar at `363 ms`).

## 7. Scope

### Affected

- `compiler/src/ir/lir/` (scalar FP virtual register class, liveness, and interference)
- `compiler/src/ir/lir/lir_regalloc_color.vri` and `compiler/src/ir/lir/regalloc/` (IRC scalar FP register bank, coalescing, callee-saved FP register preservation, FP spill slots)
- `compiler/src/lower/lir_to_mc/arm64/alu_mem.vri` (direct FP-register `fadd`/`fsub`/`fmul`/`fdiv`/`fcmp` emission, `fcmp`+`b.<cc>` fusion, float constant hoisting)
- Equivalent scalar FP lowering paths in `x86_64` and `riscv64` backends (`NOT_VERIFIED` in detail yet; audit during PLAN phase)

### Not affected / Unknown

- Native `tensor` `**` and `><` paths (already lower to dedicated SIMD/FMA kernels).
- Vector register class introduced by `VIRC-ISS-0156`.
- Wasm32 backend (typed virtual stack/local model).
- Integer-only codegen and `arena:` allocation paths.

## 8. Impact

Any scalar floating-point numeric workload in Vir (fractals, physics/N-body, scientific simulation, audio/DSP, custom scalar linear algebra loops) suffers a `6x–8x` runtime penalty compared to C/C++/Rust/Go at `-O3`, masking the strong integer and memory-allocation performance `virc` otherwise achieves.

## 9. Preliminary Analysis

- `CONFIRMED`: Scalar `f64` values do not have a dedicated register class in IRC; `alu_mem.vri` bridges every scalar FP op through integer GPRs and scratch `d0`/`d1` via `ARM64_FMOV_DX` / `ARM64_FMOV_XD`.
- `CONFIRMED`: Float immediate constants (`4.0`, `2.0`) are re-materialized inline inside the inner loop body rather than hoisted to the loop preheader.
- `OBSERVED`: Because `VIRC-ISS-0156` already established multi-class register allocation infrastructure in IRC for SIMD vectors, adding a scalar FP register class (`d0..d31` / `xmm0..xmm15` / `f0..f31`) can follow the same architectural pattern.
- `HYPOTHESIS`: Eliminating `fmov d↔x` round-trips, eliminating unnecessary scalar FP stack spills, hoisting loop-invariant float immediates, and fusing `fcmp`+`b.<cc>` should bring Vir's scalar `f64` Mandelbrot runtime from `~6.1x` down into the `~1.1x–1.5x` range relative to Clang `-O3` (matching Go/Rust scalar throughput).
- `NOT_VERIFIED`: Whether `x86_64` and `riscv64` scalar FP lowering exhibit identical GPR-FP round-trip patterns; this should be audited when authoring the PLAN.

## 10. Acceptance Criteria

- [x] LIR and IRC allocate scalar `f32`/`f64` virtual registers into a dedicated architectural FP register class (`d0..d31` on ARM64, respecting AAPCS64 callee-saved `d8..d15` across calls and 8-byte aligned FP spill slots) without regressing integer/vector allocation or self-host determinism.
- [x] Disassembly (`-O3 -S`) of a chained scalar `f64` loop (such as Mandelbrot) contains zero per-op `fmov d, x` / `fmov x, d` round-trips for loop-resident `f64` variables and zero redundant stack reloads/stores when live FP values fit within available FP registers.
- [x] Loop-invariant float immediates used inside hot loops are hoisted to the loop preheader (or encoded via immediate `fmov d, #imm` where representable) rather than re-materialized via `movz`/`movk` on every iteration.
- [x] Float comparison followed by conditional branch lowers to `fcmp` + `b.<cc>` without an intermediate `cset` + `cbnz` + `b` sequence.
- [x] Registered automated regression tests covering scalar FP register pressure, call-preservation of `d8..d15`, and Mandelbrot/scalar-FP correctness + performance contract pass under `./run_tests.sh`, with Mandelbrot 4000×4000 runtime reduced by at least `3x` compared to the `virc 2026.2.79` baseline (`4580.6 ms`).

## 11. Related Papers

### Issues

- `VIRC-ISS-0156` — Added native SIMD vector register class to IRC register allocator (sibling register-class upgrade for vectors; explicitly left scalar FP allocation out of scope).

### Plans

- None yet.

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Opened `VIRC-ISS-0157` with confirmed ARM64 assembly, source-line, and benchmark evidence from Mandelbrot (`4000×4000`) and scalar `f64` MatMul; linked to `VIRC-ISS-0156`. |
| 2026-12-16 | Linked VIRC-ISS-0160 |
| 2026-12-16 | Resolved and closed via `VIRC-PLN-0138` and `VIRC-RPT-0167` (`virc 2026.2.81`): Mandelbrot 4000×4000 `4,684 ms -> 1,095 ms` (`4.28×` faster), 0 `fmov x↔d`, 0 stack spills, hoisted float imms, NaN-exact `fcmp`+`b.<cc>`, `d8..d15` call preservation verified. |
| 2026-12-16 | Linked VIRC-PLN-0138 |
| 2026-12-16 | Linked VIRC-RPT-0167 |
| 2026-12-17 | Linked VIRC-ISS-0169 |
