---
id: "VIRC-ISS-0158"
type: "ISSUE"
domain: "VIRC"
title: "Eliminate and hoist loop array bounds checks and optimize strided-loop addressing codegen"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "opt/bce"
  - "opt/ivsr"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0145"
  plans:
    - "VIRC-PLN-0139"
  reports:
    - "VIRC-RPT-0168"
supersedes: null
superseded_by: null
tags:
  - "bce"
  - "bounds-check"
  - "loops"
  - "ivsr"
  - "codegen"
  - "performance"
  - "arm64"
---

# VIRC-ISS-0158 — Eliminate and hoist loop array bounds checks and optimize strided-loop addressing codegen

## 1. Summary

Hot integer and array-indexing loops compiled with `virc -O3` still carry two avoidable per-iteration overheads: (1) safe array/slice/tensor bounds checks inside loops are not systematically eliminated or hoisted to loop preheaders when induction-variable ranges are statically bounded, and (2) strided memory loops (`write_byte`/`read_byte` and indexed stores) emit redundant ABI register copies, loop-invariant immediate reloads, and separate base+index `add` instructions instead of register-indexed or pointer-increment addressing.

## 2. Context

In `-O3` cross-language benchmarks on Apple M2 (`virc 2026.2.79`), Vir is already competitive on integer/memory loops — Sieve 50M (`214.1 ms` vs Clang `173.4 ms`, `1.23x`), Quicksort 5M (`409.6 ms` vs Clang `327.6 ms`, `1.25x`), and Hash Table 10M (`68.9 ms` vs Clang `45.9 ms`, `1.50x`). Inspecting the generated `-O3 -S` assembly of Sieve shows clear headroom (~10–20+ ms on Sieve and broader gains on safe indexed array loops) from eliminating loop-body bounds checks and tightening strided-loop instruction selection.

## 3. Expected Behavior

- MIR `guard_facts` / loop-range analysis proves `0 <= idx < len` (and monotonic strided bounds `start <= j <= limit < len`) for canonical `when` / `for` loops, eliminating redundant per-iteration bounds checks or hoisting a single range check to the loop preheader.
- Strided memory-write/read loops (`read_byte`, `write_byte`, `native_load`, `native_store`, and safe array indexing) avoid redundant `mov x0, ...` / `mov x1, ...` scratch-ABI shuffles, hoist loop-invariant store immediates (e.g., `movz w2, #1`), and use indexed addressing (`strb w2, [x25, x20]`) or pointer-increment IVSR (`add x_ptr, x_ptr, x_step`).

## 4. Actual Behavior

- In `sieve.vri` compiled with `virc -O3 -S`, the innermost strided marking loop (`when j <= limit loop write_byte(isComposite, j, 1); j = j + i end`) emits 9 instructions per iteration (`LBB_3_15`–`LBB_3_16`):
  - `cmp x20, x26` / `b.gt LBB_3_14`
  - `mov x0, x25` / `mov x1, x20` / `movz x2, #1` (3 redundant copies/immediate reloads per iteration)
  - `add x9, x0, x1` / `strb w2, [x9]` (separate address add instead of `strb w2, [x25, x20]`)
  - `add x20, x20, x22` / `b LBB_3_15`
- Safe array/slice indexing loops with proven induction bounds do not yet perform general loop bounds-check elimination (BCE) or preheader range-check hoisting in `compiler/src/ir/mir/opt/guard_facts.vri`.

## 5. Reproduction

Compile a Sieve of Eratosthenes benchmark (`N = 50,000,000`) with `virc -O3 -S` and inspect the inner marking loop:

```sh
./bin/virc -O3 -S -q sieve.vri -o /tmp/sieve_vir.s
grep -n -A 15 "strb" /tmp/sieve_vir.s
```

Observe the 3 redundant `mov`/`movz` instructions and separate `add x9, x0, x1` before `strb w2, [x9]` inside the tight inner loop.

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.79 -O3 -S` on `sieve.vri`, Apple M2): inner marking loop (`LBB_3_15`–`LBB_3_16`) emits `mov x0, x25`, `mov x1, x20`, `movz x2, #1`, `add x9, x0, x1`, `strb w2, [x9]`, `add x20, x20, x22`, `b LBB_3_15`.
- `OBSERVED` (Apple M2, 2 warmups + 10 interleaved runs, Sieve `50,000,000`):
  - C (`clang -O3`): `173.38 ms` (1.00x)
  - C++ (`clang++ -O3`): `173.72 ms` (1.00x)
  - Go (`go1.26.1`): `193.05 ms` (1.11x)
  - Vir (`virc 2026.2.79 -O3`): `214.10 ms` (1.23x)
  - Rust (`rustc 1.94.0 -C opt-level=3`, bounds-checked `is_composite[j]`): `215.67 ms` (1.24x)
- `OBSERVED` (`compiler/src/ir/mir/opt/`): `guard_facts.vri`, `loops.vri`, and `loops_advanced.vri` exist for MIR guard/loop passes, but no dedicated loop BCE pass eliminates or hoists induction-bounded array checks across general strided loops.

## 7. Scope

### Affected

- `compiler/src/ir/mir/opt/guard_facts.vri`, `compiler/src/ir/mir/opt/loops.vri`, `compiler/src/ir/mir/opt/loops_advanced.vri` (loop bounds-check elimination, preheader check hoisting, induction-variable range proofs)
- `compiler/src/lower/lir_to_mc/arm64/` (and equivalent `x86_64` / `riscv64` lowering of `read_byte` / `write_byte` / indexed memory ops to eliminate fixed-ABI scratch `mov`s and use base+index addressing)

### Not affected / Unknown

- Out-of-bounds panic semantics (MUST remain intact whenever bounds cannot be statically proven safe).
- Floating-point scalar register allocation (`VIRC-ISS-0157`) and SIMD auto-vectorization (`VIRC-ISS-0160`).

## 8. Impact

Tightening strided-loop addressing and adding loop BCE closes a significant portion of the remaining `1.23x–1.50x` gap against Clang `-O3` on integer/array workloads (Sieve, Quicksort, Hash Table, parsers) while letting idiomatic bounds-checked Vir arrays match raw-pointer speed.

## 9. Preliminary Analysis

- `CONFIRMED`: `read_byte`/`write_byte` intrinsic lowering currently routes operands through fixed `x0`/`x1`/`x2` registers inside loops, preventing register-indexed addressing and forcing repeated `mov`/`movz` instructions every iteration.
- `HYPOTHESIS`: Hoisting loop-invariant store values (`movz w2, #1`), folding `add x9, x0, x1; strb w2, [x9]` into `strb w2, [x25, x20]` (or IVSR pointer stepping), and removing/hoisting provably-safe loop bounds checks will reduce Sieve 50M runtime by ~15–30 ms and measurably improve safe-indexed array loops.
- `NOT_VERIFIED`: Exact bounds-check IR shape emitted for every slice/array/tensor indexing form across `ast_to_mir`; to be audited during PLAN design.

## 10. Acceptance Criteria

- [x] MIR loop range analysis eliminates or hoists provably-safe array/slice bounds checks in canonical unit-stride and positive-stride loops while preserving exact trap/error behavior for out-of-bounds accesses.
- [x] `-O3 -S` disassembly of strided `write_byte`/`read_byte` loops (such as Sieve) eliminates redundant per-iteration `mov x0`/`mov x1`/`movz x2` reloads and folds base+index addressing into indexed memory instructions or IVSR pointer increments on ARM64.
- [x] Automated regression tests (including negative out-of-bounds trap preservation and positive BCE/addressing codegen checks) are registered and passing under `./run_tests.sh`.
- [x] Measurable runtime reduction on Sieve 50M and/or a registered bounds-checked array loop benchmark at `-O3` with zero regression in self-host compile time or determinism.

## 11. Related Papers

### Issues

- `VIRC-ISS-0145` — MIR LICM and IVSR successor-lookup optimization.

### Plans

- None yet.

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Opened `VIRC-ISS-0158` for loop bounds-check elimination/hoisting and strided-loop addressing codegen optimization based on Sieve `-O3 -S` assembly evidence; linked to `VIRC-ISS-0145`. |
| 2026-12-16 | Resolved and closed via `VIRC-PLN-0139` and `VIRC-RPT-0168` (`virc 2026.2.82`): MIR loop BCE + ARM64 `ldrb`/`strb [xBase, xIdx]` indexed addressing verified across `O0-O3` and 3-stage bit-exact bootstrap. |
| 2026-12-16 | Linked VIRC-PLN-0139 |
| 2026-12-16 | Linked VIRC-RPT-0168 |
