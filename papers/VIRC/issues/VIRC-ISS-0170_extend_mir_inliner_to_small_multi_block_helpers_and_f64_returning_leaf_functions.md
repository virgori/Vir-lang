---
id: "VIRC-ISS-0170"
type: "ISSUE"
domain: "VIRC"
title: "Extend MIR inliner to small multi-block helpers and f64-returning leaf functions"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "opt/inlining"
related:
  issues:
    - "VIRC-ISS-0168"
    - "VIRC-ISS-0169"
    - "VIRC-ISS-0172"
  plans:
    - "VIRC-PLN-0149"
  reports:
    - "VIRC-RPT-0179"
supersedes: null
superseded_by: null
tags:
  - "inlining"
  - "mir"
  - "ipo"
  - "performance"
  - "arm64"
---

# VIRC-ISS-0170 — Extend MIR inliner to small multi-block helpers and f64-returning leaf functions

## 1. Summary

`compiler/src/ir/mir/opt/inlining.vri` currently only inlines single-block or 2-block straight-line callees with zero conditional branches (`JumpIf` / `JumpIfNot`) and fails to inline small `f64`-returning leaf helpers such as `evalA(i, j)` in Spectral Norm (`160M` calls) and small conditional/loop leaf helpers such as `eqSlice(buf, offA, offB, len)` in Word Count (`6.1M` calls). Keeping these tiny helpers out-of-line imposes full call/prologue/stack-guard/epilogue/`erx`-check overhead in inner loops and blocks downstream LICM, CSE, and scalar FP register allocation (`VIRC-ISS-0169`).

## 2. Context

During `-O3` benchmarking of `virc 2026.2.89` on Apple M2:
- **Spectral Norm (`N = 2000`)**: `evalA(i, j)` is a 15-instruction leaf function (`s = i + j; denom = (s * (s + 1)) / 2 + i + 1; out 1.0 / (denom as f64)`), yet all call sites remain `bl _evalA`, blocking FP register residency across the loop (`sum` cannot stay live across calls) and emitting `movz x19, #0; bl _evalA; mov x11, x19; cbz x11` 160 million times.
- **Word Count (`32 MB` ASCII text, `6.1M` words)**: Vir runs at `235.67 ms` vs Clang `-O3` `113.23 ms` (`2.08×`). The 6-line slice comparison helper `eqSlice` contains a small `when`/`if` loop, so `inlining.vri` refuses to inline it, leaving `bl _eqSlice` in the hash-table probe loop.

## 3. Expected Behavior

- Small straight-line leaf functions returning `f64` (including `as f64` casts and float divisions such as `evalA`) are reliably inlined at `-O2`/`-O3` without losing `F64` operand/result types.
- Small multi-block leaf functions (containing `if` branches or tiny loops within a conservative block/instruction budget, e.g. `<= 6` blocks and `<= 32` instructions, no recursion, no calls) — such as `eqSlice`, `min`/`max`/`clamp`, and predicate helpers — are inlined via CFG block cloning with proper block-ID/PHI remapping.
- Post-inlining CFG cleanup (`VIRC-ISS-0168`) and IPO cascade run after multi-block inlining so inlined control flow simplifies cleanly.

## 4. Actual Behavior

- `compiler/src/ir/mir/opt/inlining.vri` line 299 unconditionally rejects any callee containing `MirOp.JumpIf`, `MirOp.JumpIfNot`, or `MirOp.JumpTable`:
  ```vir
  eif op == MirOp.Call || op == MirOp.JumpIf || op == MirOp.JumpIfNot || op == MirOp.JumpTable do
      out (0, 0 - 1)
  ```
- In `spectral.vri` (`virc 2026.2.89 -O3 -S`, both default parallel and `-j 1`), `_multAv` and `_multAtv` retain `bl _evalA` (`3` call sites), never inlining `evalA`.
- In `wordcount.vri` (`virc 2026.2.89 -O3 -S`), `_main` retains `bl _eqSlice` inside the inner hash-table probe loop (`6.1M` words), paying stack-overflow check + callee-save prologue/epilogue + `erx` check on every lookup.

## 5. Reproduction

Compile `spectral.vri` and `wordcount.vri` with `virc 2026.2.89 -O3 -S`:

```sh
./bin/virc -O3 -S -q spectral.vri -o /tmp/spectral_vir.s
grep -c 'bl _evalA' /tmp/spectral_vir.s        # outputs 3 (should be 0)

./bin/virc -O3 -S -q wordcount.vri -o /tmp/wordcount_vir.s
grep -c 'bl _eqSlice' /tmp/wordcount_vir.s     # outputs 2 (should be 0)
```

## 6. Evidence

- `CONFIRMED` (`compiler/src/ir/mir/opt/inlining.vri` lines 283–366): `mir_callee_block_instructions_safe` rejects every callee with `MirOp.JumpIf` / `MirOp.JumpIfNot`, restricting inlining strictly to branchless 1–2 block callees.
- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `spectral.vri`): `bl _evalA` remains uninlined (`3` occurrences, identical under `-j 1`), emitting stack-overflow checks (`ldr x9, [x28, #32760]`), `stp`/`ldp`, `fmov x8, d16; mov x0, x8`, and caller `cbz x11` on every call.
- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `wordcount.vri`): `bl _eqSlice` remains uninlined in `_main`.
- `OBSERVED` (Apple M2, 1 warmup + 7 interleaved runs):
  - Spectral Norm (`N = 2000`, verified `1274224152`): Vir `1227.04 ms` vs Clang `-O3` `199.61 ms` (`6.15×`), Rust `-O3` `156.22 ms` (`7.85×`).
  - Word Count (`32 MB` ASCII, verified `6101505 | 42705 | 4032`): Vir `235.67 ms` vs Clang `-O3` `113.23 ms` (`2.08×`), Go `152.93 ms` (`1.54×`).

## 7. Scope

### Affected

- `compiler/src/ir/mir/opt/inlining.vri` (diagnose and fix why `evalA` is skipped; extend inliner to clone small multi-block leaf CFGs with remapped block IDs, branch targets, PHIs, and multiple `Return` blocks merging into a continuation block)
- `compiler/src/ir/mir/mir_opt_pipeline.vri` (ensure post-inlining CFG simplification, constant/copy propagation, and DCE clean up cloned multi-block graphs)

### Not affected / Unknown

- Recursive functions (must remain excluded from unbounded inlining).
- Scalar FP register residency inside already-inlined loops (`VIRC-ISS-0169`).

## 8. Impact

Inlining small leaf helpers with `if`/short loops (`eqSlice`, `min`/`max`, `clamp`, `evalA`) is foundational to idiomatic Vir code: programmers should not have to manually copy-paste helper functions into loops to avoid `2×–6×` call/register-clobber penalties.

## 9. Preliminary Analysis

- `CONFIRMED`: `mir_callee_block_instructions_safe` explicitly blocks all `JumpIf`/`JumpIfNot`, directly explaining why `eqSlice` is never inlined.
- `HYPOTHESIS`: `evalA` is rejected either because of its MIR block structure (4 blocks `LBB_3_0..LBB_3_3` before CFG simplification, or a `Div`/error-check block prior to inlining) or an unwhitelisted intrinsic/operand shape; inspecting `evalA`'s MIR right before `mir_opt_inlining` will pinpoint the exact guard in minutes.
- `OBSERVED`: When combined with `VIRC-ISS-0169` (FP register residency) and `VIRC-ISS-0168` (`uxtw` + loop-weighted spilling), inlining `evalA` and `eqSlice` unlocks full inner-loop optimization on both Spectral Norm and Word Count.

## 10. Acceptance Criteria

- [x] `evalA` in Spectral Norm (`N = 2000`) is automatically inlined into `multAv` and `multAtv` at `-O2`/`-O3` (`0` occurrences of `bl _evalA` in `-O3 -S`), preserving exact `F64` types.
- [x] Small multi-block leaf helpers with branches or short loops (including `eqSlice` in Word Count, `min`/`max`, and early-return helpers within budget) are safely inlined at `-O2`/`-O3` with sound block-ID/PHI remapping (`0` occurrences of `bl _eqSlice` in `-O3 -S`).
- [x] Multi-block inlining passes `mir_verifier`, `lir_verifier`, 3-stage bit-exact self-host bootstrap, and registered positive/negative regression tests (including multi-return, PHI-merge, and recursion-guard cases) under `./run_tests.sh`.
- [x] Word Count (`32 MB`) and Spectral Norm (`N = 2000`, together with `VIRC-ISS-0169`) show verified speedup with no self-host compile-time regression.

## 11. Related Papers

### Issues

- `VIRC-ISS-0168` — Post-inlining CFG block merging and loop-weighted IRC spill costs.
- `VIRC-ISS-0169` — Scalar `f64` GPR round-trip elimination inside inlined loops such as `multAv`.

### Plans

- `VIRC-PLN-0149`

### Reports

- `VIRC-RPT-0179`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Opened `VIRC-ISS-0170` from Spectral Norm (`evalA`) and Word Count (`eqSlice`) inlining audit on `virc 2026.2.89`; linked to `VIRC-ISS-0168` and `VIRC-ISS-0169`. |
| 2026-12-17 | Linked VIRC-ISS-0172 |
| 2026-12-17 | Linked VIRC-PLN-0149 |
| 2026-12-17 | Linked VIRC-RPT-0179 |
