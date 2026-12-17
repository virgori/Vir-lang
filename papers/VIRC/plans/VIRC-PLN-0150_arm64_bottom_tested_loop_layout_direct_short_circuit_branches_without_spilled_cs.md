---
id: "VIRC-PLN-0150"
type: "PLAN"
domain: "VIRC"
title: "ARM64 bottom-tested loop layout, direct short-circuit branches without spilled cset, and tst/csinc folding"
status: "COMPLETED"
created: "2026-12-17"
updated: "2026-12-18"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "ir/mc"
  - "backend/codegen"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0171"
  plans: []
  reports:
    - "VIRC-RPT-0180"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "loops"
  - "branches"
  - "peephole"
  - "codegen"
---

# VIRC-PLN-0150 — ARM64 bottom-tested loop layout, direct short-circuit branches without spilled cset, and tst/csinc folding

## 1. Objective

Eliminate unnecessary branches, spilled short-circuit `cset` flags, and redundant `movz`+`and`+`cmp` / `add #1`+`csel` sequences on ARM64 by implementing: (1) MIR short-circuit branch jump-threading (`mir_opt_thread_short_circuit_branches`), (2) `MCOpcode.ARM64_CSINC` plus ARM64 `tst #1` (`ARM64_TST_BIT0`), `csinc`, and `mov` coalescing peepholes, and (3) ARM64 MC single-predecessor tail-merging + bottom-tested loop back-edge rotation.

## 2. Source Issues

- `VIRC-ISS-0171`

## 3. Scope

### In scope
- `compiler/src/ir/mc/mc.vri`, `mc_verify.vri`, `mc_printer/inst_arm64.vri`, `mc_printer/inst_arm64_hi.vri`
- `compiler/src/backend/codegen.vri`, `mc_encoder_arm64/inst.vri`
- `compiler/src/ir/mir/opt/cfg.vri`, `compiler/src/ir/mir/mir_opt_pipeline.vri`
- `compiler/src/lower/lir_to_mc/arm64/peephole.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.93`)
- `tests/strict_v2/arm64_bottom_loop_shortcircuit_tst_csinc_e2e.vri` and `run_tests.sh` Group 6

### Out of scope
- `x86_64` and `riscv64` backend loop rotation and `csinc` lowering.

## 4. Current Architecture

Short-circuit `&` / `||` conditions merge into a boolean PHI block (`cset` + spill + `cbnz`). `tryArm64CompareBitZero` only matches adjacent instructions so non-adjacent `movz #1; and; ...; cmp #0` fails to fold to `tst #1`. `csel` after `add #1` does not fold to `csinc`. General `when` loops stay top-tested with mid-loop trampoline jumps over exit blocks (3 branches/iter in Collatz).

## 5. Proposed Architecture

1. **MIR Short-Circuit Branch Threading (`cfg.vri`)**: `mir_opt_thread_short_circuit_branches` detects single-PHI branch-only merge blocks (`p = Phi(...)` used solely by `JumpIf`/`JumpIfNot`), threads constant incoming edges (`Imm(0)`/`Imm(1)`) directly to `true_tgt`/`false_tgt`, clones the conditional branch into unconditional `B_rhs` predecessors so `mirOptSplitGuardComparisons` marks the RHS `Cmp` as `MIR_CMP_BRANCH_ONLY`, and updates any PHIs on `true_tgt`/`false_tgt`.
2. **ARM64 `ARM64_CSINC` + `tst #1` / `csinc` Peephole (`peephole.vri`)**: Add `MCOpcode.ARM64_CSINC = 362` (`arm64_csinc_rrr`), fold non-adjacent `movz #1; and; cmp #0` before `eq`/`ne` users into `ARM64_TST_BIT0`, fold `add r, base, #1; csel rd, t, r, cc` into `csinc rd, t, base, cc`, and coalesce trailing `mov rd, tmp` after `csel`/`csinc`.
3. **ARM64 MC Tail-Merge + Bottom-Tested Loop Rotation (`peephole.vri`)**: Splice single-predecessor unreachable-fallthrough latch blocks directly into `b L_latch`, then rotate integer-guarded top-tested back-edges `b L_hdr` into cloned guard + inverted `b.<inv_cc> L_body` (+ `b L_exit` only when `L_exit` does not immediately follow).

## 6. Design Decisions

- Exclude `FCMP_DD` loop guards from branch-inversion rotation to preserve IEEE-754 `NaN` semantics strictly.
- Perform tail-merge and loop rotation in `arm64_mc_peephole` in-place on `McInstBuf.insts` so SSA/dominators stay untouched and zero new labels are needed.

## 7. Implementation Plan

1. Add `ARM64_CSINC` across MC/codegen/encoder/printer/verifier.
2. Add `mir_opt_thread_short_circuit_branches` in `cfg.vri` and wire into `mir_opt_pipeline.vri`.
3. Add `arm64_peep_tail_merge_and_rotate_loops` and `arm64_peep_fold_tst_and_csinc` in `peephole.vri`, bump `config.vri` to `2026.2.93`.
4. Build Stage 1, inspect Collatz (`<= 8` insns, `1` branch/iter, `tst`, `csinc`) and Dijkstra (0 spilled `cset` in heap sift-down).
5. Add registered Group 6 E2E test, run 3-stage bit-exact bootstrap, `./run_tests.sh 6`, and Collatz (`5M`) + Dijkstra (`200k`) benchmarks.

## 8. Compatibility

Preserves exact Vir integer, short-circuit evaluation order, and IEEE-754 floating-point comparison semantics.

## 9. Migration

None required; existing Vir programs benefit automatically at `-O2`/`-O3`.

## 10. Validation Plan

- Registered E2E test covering bottom-tested loops, short-circuit `&`/`||` with side-effect guard, `tst #1`, `csinc`, and NaN loop termination guard across `-O0/-O2/-O3`.
- Assembly inspection on Collatz and Dijkstra.
- 3-stage bit-exact self-host bootstrap + `./run_tests.sh 6` + Collatz (`5M`) and Dijkstra (`200k`) benchmarks.

## 11. Risks

- **NaN comparison inversion**: Mitigated by restricting loop rotation strictly to integer `CMP`/`TST`/`CBZ`/`CBNZ` guards.
- **PHI duplication during short-circuit threading**: Mitigated by checking that no threaded predecessor already exists in `true_tgt`/`false_tgt` PHIs before threading.

## 12. Rollback Strategy

Revert the modified compiler files and test registration.

## 13. Exit Criteria

- Collatz inner loop `<= 8` instructions, `1` branch/iter, using `tst` and `csinc`.
- Dijkstra `LBB_3_26`–`LBB_3_27` has zero `cset` + `stur` + `ldur` + `cbnz`.
- Collatz (`5M`) improves to `<= 1.10×` of Clang `-O3` (`~760 ms`), Dijkstra improves cleanly, 3-stage bootstrap bit-exact, `./run_tests.sh 6` 100% PASS.

## 14. Related Papers

- `VIRC-ISS-0171`, `VIRC-ISS-0164`, `VIRC-ISS-0165`, `VIRC-ISS-0168`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Created and approved `VIRC-PLN-0150` for `VIRC-ISS-0171`. |
| 2026-12-18 | Linked VIRC-RPT-0180 |
