---
id: "VIRC-ISS-0167"
type: "ISSUE"
domain: "VIRC"
title: "ARM64 native fsqrt intrinsic lowering and direct FP ldr/str coalescing for scalar f64 loops"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "backend/opt_backend"
  - "backend/codegen"
  - "ir/lir"
  - "ir/mc"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0165"
    - "VIRC-ISS-0169"
  plans:
    - "VIRC-PLN-0146"
  reports:
    - "VIRC-RPT-0176"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "fsqrt"
  - "f64"
  - "peephole"
  - "performance"
---

# VIRC-ISS-0167 — ARM64 native fsqrt intrinsic lowering and direct FP ldr/str coalescing for scalar f64 loops

## 1. Summary

Scalar `f64` loops such as N-Body suffer heavy overhead on ARM64 because (1) `sqrt(x: f64)` from `math` lowers to an FFI `bl _sqrt` call (forcing non-leaf callee-saved spills and FP save pairs `stp/ldp d8..d11`) instead of a single hardware `fsqrt d, d` instruction, and (2) `native_load/store of (f64)` bounce through integer GPRs (`ldr x + fmov d, x` / `fmov x, d + str x`) instead of direct `ldr d` / `str d`.

## 2. Context

In Benchmarks Game N-Body (5 bodies, 5,000,000 steps, Apple M2), `virc 2026.2.86 -O3` ran in `474.99 ms` median vs `136.20 ms` for `clang -O3` (`3.49×` slower). Disassembly of `_advance` showed 50M `bl _sqrt` FFI calls and ~20 `fmov` GPR↔FP transfers per pair.

## 3. Expected Behavior

- Direct calls to `extern sqrt(x: f64) -> f64` lower on ARM64 to `LirOp.Intrinsic(aux=109)` → `MCOpcode.ARM64_FSQRT_DD` (`fsqrt d, d`), keeping functions like `_advance` leaf-eligible with zero `bl _sqrt` and zero `stp/ldp d8..d11` saves.
- ARM64 MC peephole coalesces `ldr rTmp + fmov dDst, rTmp` into `ldr dDst` (both `UOFF` and `REG_LSL3`) and `fmov rTmp, dSrc + str rTmp` into `str dSrc`.

## 4. Actual Behavior

`sqrt` emitted `movz x19, #0; fmov d0, d11; bl _sqrt; fmov x0, d0; mov x27, x0; fmov d1, x27` and scalar `f64` memory ops emitted `ldr x` + `fmov d, x` / `fmov x, d` + `str x`.

## 5. Reproduction

Compile `nbody.vri` with `./bin/virc -O3 -S` and inspect `_advance` for `bl _sqrt`, `fsqrt`, `fmov`, and `ldr d`/`str d`.

## 6. Evidence

- `virc 2026.2.86 -O3` baseline on N-Body (Apple M2): `474.99 ms` median (`3.49×` of `clang -O3`).

## 7. Impact

Every scalar `f64` physics/math workload using `sqrt` and `native_load/store of (f64)` pays FFI call overhead and unnecessary GPR↔FP domain crossings.

## 8. Scope

- `compiler/src/ir/mc/mc.vri`, `mc_verify.vri`, `mc_printer/inst_arm64.vri`, `mc_printer/inst_arm64_hi.vri`
- `compiler/src/backend/codegen.vri`, `mc_encoder_arm64/inst.vri`, `opt_backend.vri`
- `compiler/src/ir/lir/lir_liveness.vri`, `regalloc/fp_alloc.vri`
- `compiler/src/lower/lir_to_mc/arm64/intrinsics_core.vri`, `peephole.vri`

## 9. Preliminary Analysis

Encoding `ARM64_FSQRT_DD` (`0x1E61C000 | (dn << 5) | dd`) and rewriting `Call("sqrt")` to `Intrinsic(aux=109)` before FP regalloc and liveness allows `fp_alloc.vri` to keep the entire `d2 -> fsqrt -> fmul -> fdiv` chain in caller-saved `d16..d31` while letting integer IRC use `x8, x11..x15`.

## 10. Acceptance Criteria

- `_advance` emits `fsqrt d, d` with `0` `bl _sqrt` calls and direct `ldr d` / `str d` memory accesses.
- N-Body (5,000,000 steps) produces exact output `-169075163 -169083133` with major speedup (`474.99 ms -> <= 300 ms`).
- 3-stage bit-exact self-host bootstrap (`virc 2026.2.89`) and `./run_tests.sh 6` `100% PASS`.

## 11. Related Papers

- `VIRC-ISS-0165`
- `VIRC-PLN-0146`
- `VIRC-RPT-0176`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Opened, implemented, verified, and closed `VIRC-ISS-0167` (`virc 2026.2.89`) |
| 2026-12-17 | Linked VIRC-ISS-0169 |
