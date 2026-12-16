---
id: "VIRC-PLN-0143"
type: "PLAN"
domain: "VIRC"
title: "ARM64 bottom-tested binary TRE, caller-saved scratch allocation, x0 coalescing, and lean epilogue"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0173"
supersedes: null
superseded_by: null
tags:
  - "tre"
  - "arm64"
  - "peephole"
---

# VIRC-PLN-0143 — ARM64 bottom-tested binary TRE, caller-saved scratch allocation, x0 coalescing, and lean epilogue

## 1. Objective

Close the performance gap to `clang -O3` on recursive and loop-heavy ARM64 functions via four general-purpose compiler optimizations while keeping Vir's controlled stack-overflow guard and Windows ARM64 `.xdata` unwind records intact.

## 2. Source Issues

- `VIRC-ISS-0164`

## 3. Scope

- `compiler/src/ir/mir/opt/recursion_reduce.vri`
- `compiler/src/lower/lir_to_mc/arm64/peephole.vri` (new module, registered in `compiler/module.list`)
- `compiler/src/lower/lir_to_mc/arm64/helpers.vri` and `compiler/src/lower/lir_to_mc/arm64.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.86`)

## 4. Current Architecture

`mir_rr_reduce_binary` emits a 5-block top-tested loop. `lir_func_to_mc_arm64` lowers LIR directly to `MCInst` without a post-lowering ARM64 MC peephole pass, always emits `add sp, fp, #0` in epilogues, and re-emits `block 0`'s `Cmp` + `JmpCond` after entry fast-path shrink-wrapping.

## 5. Proposed Architecture

1. Rewrite `mir_rr_reduce_binary` to a 4-block bottom-tested loop (`preheader -> fast_exit | loop -> loop | exit`).
2. Add `arm64_mc_peephole` in `peephole.vri` with sound local/function-level liveness checks for `x0` coalescing, copy forwarding, self-loop trampoline coalescing, fallthrough branch removal, and callee-saved register compaction (`x20..x27`) with in-place vector compaction.
3. Elide post-fastpath `block 0` guards (when no self-`TailCall`/reentry exists), omit `add sp, fp, #0` on stackless non-Windows ARM64 frames, and skip dead fall-through epilogues after `Jmp`/`TailCall`.

## 6. Design Decisions

- Compact `McInstBuf.insts` in-place (`vec_set_rt` + `vec_truncate_rt`) rather than allocating a replacement arena vector so `-O0`/`-O1` streaming arena resets cannot invalidate `insts` before `-S` assembly printing.
- Gate ARM64 peephole and lean epilogue on `abi != TargetABI.Windows_ARM64` to preserve Windows `.xdata` unwind tables.

## 7. Implementation Plan

1. Update `mir_rr_reduce_binary` in `recursion_reduce.vri`.
2. Add `arm64/peephole.vri` and register `lir_to_mc_arm64_peephole` in `compiler/module.list`.
3. Update `arm64/helpers.vri` and `arm64.vri` for lean epilogue, post-fastpath elision, and peephole invocation.
4. Bump `config.vri` to `2026.2.86`, run 3-stage bit-exact bootstrap, benchmark, and run `./run_tests.sh 6`.

## 8. Compatibility

- Full ABI and error-channel (`x19`) compatibility preserved on macOS/Linux/Windows ARM64.

## 9. Migration

- No user code changes required; automatic on `-O1`/`-O2`/`-O3`.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`cmp -s virc_s2 virc_s3`).
- `fib(40)` benchmark and ARM64 disassembly inspection.
- `./run_tests.sh 6` (`44/44 PASS`, including TCO contract across `-O1/-O2/-O3`).

## 11. Risks

- Over-eager register compaction could misalign stack-slot offsets if `aligned_ssz > 0` or `fp_save_mask != 0`; mitigated by restricting pair compaction to `aligned_ssz == 0 && fp_save_mask == 0` and verifying `(new_pair_mask and old_pair_mask) == new_pair_mask`.

## 12. Rollback Strategy

- Revert the single commit for `VIRC-ISS-0164` and restore `virc 2026.2.85`.

## 13. Exit Criteria

- 3-stage bit-exact bootstrap passes, `./run_tests.sh 6` passes 100%, VPS validation passes, and `fib(40)` latency drops significantly below `405.55 ms`.

## 14. Related Papers

- `VIRC-ISS-0164`
- `VIRC-RPT-0173`

## 15. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-16 | compiler | Approved and completed implementation plan for `VIRC-ISS-0164` |
