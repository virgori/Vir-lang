---
id: "VIRC-RPT-0173"
type: "REPORT"
domain: "VIRC"
title: "ARM64 bottom-tested binary TRE, caller-saved scratch allocation, x0 coalescing, and lean epilogue"
status: "ACCEPTED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0164"
  plans:
    - "VIRC-PLN-0143"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "tre"
  - "arm64"
  - "peephole"
  - "performance"
---

# VIRC-RPT-0173 — ARM64 bottom-tested binary TRE, caller-saved scratch allocation, x0 coalescing, and lean epilogue

## 1. Executive Summary

Implemented and verified four general-purpose optimizations in `virc 2026.2.86` (3-stage bit-exact self-host bootstrap `e4b27bbb8835eb52...`):

1. **Bottom-tested binary TRE** (`compiler/src/ir/mir/opt/recursion_reduce.vri`): rewrote `mir_rr_reduce_binary` to a 4-block do-while CFG (`preheader -> fast_exit | loop -> loop | exit`), cutting loop control flow to 1 conditional branch per iteration.
2. **ARM64 MC Peephole & Callee-Saved Compaction** (`compiler/src/lower/lir_to_mc/arm64/peephole.vri`, registered in `compiler/module.list`): pre-epilogue and pre-`bl` ALU-into-`x0` coalescing, entry `mov r1, x0; mov r2, r1` copy forwarding, post-`bl` `x0` forwarding, fallthrough `b LBB_X` elimination, self-loop critical-edge trampoline coalescing, and callee-saved register compaction (`x20..x27`) with dead `stp`/`ldp` pair pruning + in-place vector compaction (zero allocation, streaming-arena safe).
3. **Post-fastpath entry guard elision & lean ARM64 epilogue** (`compiler/src/lower/lir_to_mc/arm64/helpers.vri`, `arm64.vri`): skips redundant `Cmp` + `JmpCond` in `block 0` and dead base block when entry fast-path shrink-wrapping fired without self-`TailCall`/reentry; omits `add sp, fp, #0` when `aligned_stack_size == 0 && fp_save_mask == 0` on non-Windows ARM64; suppresses dead fall-through epilogue after `LirOp.Jmp`/`TailCall`.

On Apple M2 (`-O3`), `fib(40) = 102334155` dropped further from **`405.55 ms`** (`virc 2026.2.85`) to **`313.21 ms` best / `313.72 ms` median** (**`3.88×`** faster than the original `1,214.49 ms` baseline, within `~33 ms` of `clang -O3`'s `280.90 ms` while retaining Vir's controlled stack-overflow check). The self-host `virc` binary itself shrank by **`-114,912` bytes** (`10,325,839 -> 10,210,927` bytes). Group 6 passed **`44/44` (`100% PASS`)**.

## 2. Source Issues

- `VIRC-ISS-0164`

## 3. Source Plans

- `VIRC-PLN-0143`

## 4. Implementation Summary

- Converted `mir_rr_reduce_binary` to a 4-block bottom-tested loop using inverted continuation comparison (`CmpGt`/`CmpGe`/`CmpNe`).
- Added `compiler/src/lower/lir_to_mc/arm64/peephole.vri` (`arm64_mc_peephole`) with 6 sound MC peephole patterns + self-loop trampoline coalescing + callee-saved register compaction, using in-place `vec_set_rt` + `vec_truncate_rt` compaction so persistent `McInstBuf.insts` vectors stay valid across `-O0`/`-O1` streaming arena resets.
- Updated `lir_to_mc_arm64_try_emit_entry_fastpath` and `arm64.vri` to elide redundant post-fastpath `block 0` checks and dead base blocks, omit `add sp, fp, #0` on stackless non-Windows ARM64 frames, and skip dead fall-through epilogues after `Jmp`/`TailCall`.
- Bumped compiler version to `2026.2.86` in `compiler/src/main/driver/config.vri`.

## 5. Changes by Component

### `compiler/src/ir/mir/opt/recursion_reduce.vri`
- change: Emits 4-block bottom-tested do-while loop in `mir_rr_reduce_binary`.
- reason: Eliminate redundant loop header branch and initial pre-check.
- impact: Inner loop has 1 branch (`b.gt LBB_2_12`).

### `compiler/src/lower/lir_to_mc/arm64/peephole.vri` & `compiler/module.list`
- change: New ARM64 MC peephole pass (`x0` coalescing, copy forwarding, trampoline coalescing, fallthrough branch removal, callee-saved compaction & dead pair pruning).
- reason: Eliminate redundant `mov` copies, critical-edge trampolines, and excess `stp`/`ldp` pairs across all non-Windows ARM64 functions.
- impact: `_fib` inner loop is 6 instructions (`sub`, `bl`, `add`, `sub`, `cmp`, `b.gt`) with a 1-pair 32-byte frame (`stp x20, x21`); `virc` binary shrank by `-114,912` bytes.

### `compiler/src/lower/lir_to_mc/arm64/helpers.vri` & `compiler/src/lower/lir_to_mc/arm64.vri`
- change: Post-fastpath `block 0` guard elision, lean epilogue omitting `add sp, fp, #0` when `aligned_stack_size == 0 && fp_save_mask == 0` (non-Windows), and suppression of dead fall-through epilogue after `Jmp`/`TailCall`.
- reason: Remove unreachable checks and redundant frame-pointer restores.
- impact: Faster non-base entry/exit on every eligible ARM64 function.

## 6. Deviations from Plan

- Kept Vir's controlled stack-overflow guard (`VIRC-ISS-0053`, ~33 ms on 63M non-base calls of `fib(40)`) intact rather than weakening stack safety to match C/Clang's unguarded `280.90 ms`.
- Replaced initial `avec_new_cap_rt` compaction in `peephole.vri` with in-place `vec_set_rt` + `vec_truncate_rt` after `./run_tests.sh 6` caught a `-O1 -S` streaming-arena lifetime SIGSEGV.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.86`, `-O2 -j 4`) | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` (`sha256: e4b27bbb8835eb52...`, `-114,912` bytes smaller binary) |
| `fib(40)` benchmark (`-O3`, Apple M2, 6 runs) | PASS | `102334155` in `313.21 ms` best / `313.72 ms` median (`3.88×` vs `1,214.49 ms` baseline; `1.29×` vs `405.55 ms` `2026.2.85`) |
| `_fib` ARM64 disassembly (`-O3 -S`) | PASS | 4-inst pre-prologue fast-path, 32-byte 1-pair frame (`stp x20, x21`), 6-inst bottom-tested inner loop, 0 `mov` copies, 0 `add sp, fp, #0` |
| `./run_tests.sh 6` (Functions, Recursion, TCO) | PASS | `44/44 PASS` (`100% PASS`, including `LIR Tail-Call Optimization contract and stack boundaries` across `-O1/-O2/-O3`) |
| `./paper registry --check && ./paper validate` | PASS | Zero VPS errors/warnings |

## 8. Acceptance Criteria

| Criterion | Status | Evidence |
|---|---|---|
| Bottom-tested binary TRE (1 branch/iteration) | PASS | `_fib` loop `LBB_2_12` has single `cmp x21, #1; b.gt LBB_2_12` |
| ARM64 lean epilogue, post-fastpath elision, `x0` coalescing, 1-pair 32-byte frame | PASS | `_fib` uses `stp x20, x21` (32 bytes), 0 `mov` copies in loop, 0 `add sp, fp, #0` |
| Significant `fib(40)` speedup beyond `405.55 ms` | PASS | `313.21 ms` best / `313.72 ms` median (`3.88×` cumulative speedup over `1,214.49 ms`) |
| 3-stage bit-exact bootstrap & Group 6 100% PASS | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` and `44/44 PASS` |

## 9. Known Limitations

- `arm64_mc_peephole` and lean epilogue are gated to `abi != TargetABI.Windows_ARM64` to keep Windows ARM64 `.xdata` unwind codes unchanged.
- Equivalent x86-64 peephole optimizations are deferred to `VIRC-ISS-0161`.

## 10. Remaining Work

- None for `VIRC-ISS-0164`.

## 11. Conclusion

`READY_FOR_CLOSE`

`VIRC-ISS-0164` passes all verification gates (`3.88×` cumulative speedup on `fib(40)`, `-114,912` bytes self-host binary reduction, 3-stage bit-exact bootstrap, and `44/44 PASS` in Group 6).

## 12. Related Papers

- `VIRC-ISS-0163`
- `VIRC-ISS-0164`
- `VIRC-PLN-0143`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-16 | compiler | Accepted verification report for `VIRC-ISS-0164` (`virc 2026.2.86`) |
