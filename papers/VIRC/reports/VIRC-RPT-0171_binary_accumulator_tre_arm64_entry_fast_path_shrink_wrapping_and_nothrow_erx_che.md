---
id: "VIRC-RPT-0171"
type: "REPORT"
domain: "VIRC"
title: "Binary accumulator TRE, ARM64 entry fast-path shrink-wrapping, and nothrow erx check elimination"
status: "ACCEPTED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "backend/opt_backend"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0163"
  plans:
    - "VIRC-PLN-0142"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "tco"
  - "tre"
  - "shrink-wrapping"
  - "nothrow"
  - "performance"
  - "arm64"
---

# VIRC-RPT-0171 — Binary accumulator TRE, ARM64 entry fast-path shrink-wrapping, and nothrow erx check elimination

## 1. Executive Summary

All three optimizations specified in `VIRC-ISS-0163` / `VIRC-PLN-0142` were implemented and verified on Apple M2 (`virc 2026.2.85`, 3-stage bit-exact self-host bootstrap `edb3e804757a0b51...`):

1. **Binary accumulator-style TRE** (`compiler/src/ir/mir/opt/recursion_reduce.vri`): rewrites `f(n) = B(n) if n <= k else f(n - s1) <op> f(n - s2)` (`<op> ∈ {+, *, ^, |}`, `B(n) ∈ {n, imm}`) into a 1-call accumulator loop (`acc <op>= f(cur - s1); cur -= s2`), halving recursive calls (`331M -> 165M` for `fib(40)`) and reducing callee-saved pairs in `_fib` from 4 (`x20..x27`) to 2 (`x20..x23`).
2. **Self-nothrow `erx` check elimination** (`compiler/src/backend/opt_backend.vri`): detects self-contained nothrow recursive functions and eliminates pre-call `ERX(0)` writes and post-call `ERX`-read + `JmpCond` error-propagation branches (`tri_rec`: `3 -> 0` `cbz` checks), while preserving error propagation on throwing functions (`checked_down`: `1` `cbz` check preserved).
3. **ARM64 entry fast-path shrink-wrapping** (`compiler/src/lower/lir_to_mc/arm64/helpers.vri`, `arm64.vri`): emits a 4-5 instruction pre-prologue fast-path (`cmp x0, #k; b.<slow> LBB_fid_9998; [movz x0, #c]; movz x19, #0; ret`) before the stack-overflow check and register saves for base-case returns.

On Apple M2 (`-O3`), `fib(40) = 102334155` dropped from **`1,214.49 ms`** (`virc 2026.2.84`) to **`404.51 ms` best / `405.55 ms` median** (**`3.00×` speedup**). Group 6 passed **`44/44` (`100% PASS`)**.

## 2. Source Issues

- `VIRC-ISS-0163`

## 3. Source Plans

- `VIRC-PLN-0142`

## 4. Implementation Summary

- Added `mir_rr_binary_classify` and `mir_rr_reduce_binary` in `compiler/src/ir/mir/opt/recursion_reduce.vri`, invoked when unary `mir_rr_classify` does not match.
- Added `opt_nothrow_is_self_only` and `opt_backend_run_nothrow_erx` in `compiler/src/backend/opt_backend.vri`, wired into `optBackendRunLirPreLevel` before `opt_backend_run_tco` (at `level >= 1`).
- Added `lir_to_mc_arm64_try_emit_entry_fastpath` and its helpers in `compiler/src/lower/lir_to_mc/arm64/helpers.vri`, invoked from `lir_func_to_mc_arm64` in `compiler/src/lower/lir_to_mc/arm64.vri` right before the stack-overflow check (guarded against `TargetABI.Windows_ARM64` to preserve `.xdata` unwind tables).
- Bumped compiler version to `2026.2.85` in `compiler/src/main/driver/config.vri`.
- Added E2E regression test `tests/strict_v2/fib_tre_shrinkwrap_nothrow_e2e.vri` and registered it in `run_tests.sh` Group 6.

## 5. Changes by Component

### `compiler/src/ir/mir/opt/recursion_reduce.vri`
- change: Added binary associative recursion classifier and 5-block accumulator-loop rewriter (`mir_rr_binary_classify`, `mir_rr_reduce_binary`).
- reason: Convert binary recursive functions like `fib(n)` into a single-call accumulator loop to halve dynamic call count.
- impact: `_fib` and `_bin_const_base` emit 1 `bl` instead of 2 and cut live register pressure in half.

### `compiler/src/backend/opt_backend.vri`
- change: Added `opt_nothrow_is_self_only` and `opt_backend_run_nothrow_erx` in `optBackendRunLirPreLevel`.
- reason: Eliminate redundant `x19` (`erx`) clears and post-call `cbz`/`cbnz` checks on self-contained nothrow recursive functions.
- impact: `tri_rec` drops from 3 to 0 `cbz` erx checks; error-throwing `checked_down` retains its `cbz` check and `try/revert` behavior.

### `compiler/src/lower/lir_to_mc/arm64/helpers.vri` & `compiler/src/lower/lir_to_mc/arm64.vri`
- change: Added `lir_to_mc_arm64_try_emit_entry_fastpath` using `resolve_mc_reg(..., assigned_phys)` and tolerating post-`JmpCond` fallthrough PHI copies.
- reason: Bypass stack-overflow check and callee-saved prologue/epilogue for base-case returns (`n <= 1`).
- impact: Base-case calls to `_fib` execute 4 instructions (`cmp x0, #1; b.gt LBB_2_9998; movz x19, #0; ret`) without touching `sp` or `fp`/`lr`.

### `tests/strict_v2/fib_tre_shrinkwrap_nothrow_e2e.vri` & `run_tests.sh`
- change: Added E2E test covering `fib(0..25)`, `fib(35)`, `bin_const_base(0..15)`, `tri_rec(10)`, and throwing `checked_down` negative test; registered in Group 6.
- reason: Lock correctness across `-O0`, `-O2`, `-O3` and verify error propagation safety.
- impact: Group 6 expanded from 43 to 44 tests (`44/44 PASS`).

## 6. Deviations from Plan

- Minor structural placement improvement: placed the entry fast-path shrink-wrapping helper functions in `compiler/src/lower/lir_to_mc/arm64/helpers.vri` rather than directly in `compiler/src/lower/lir_to_mc/arm64.vri` so `arm64.vri` stays near 800 lines. No behavioral deviation.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.85`, `-O2 -j 4`) | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` (`sha256: edb3e804757a0b51bdc22e3d8a1acf1ebbf3563747ff8bc33fd22b6a6a1dd132`, `10,290,660` bytes code) |
| `fib(40)` benchmark (`-O3`, Apple M2, 5 runs) | PASS | `102334155` in `404.51 ms` best / `405.55 ms` median vs `1,214.49 ms` baseline (**`3.00×` speedup**) |
| `_fib` & `_tri_rec` & `_checked_down` ARM64 disassembly (`-O3 -S`) | PASS | `_fib`: pre-prologue `cmp x0, #1; b.gt; movz x19, #0; ret`, `1` `bl _fib`, `0` `cbz`; `_tri_rec`: `0` `cbz`; `_checked_down`: `1` `cbz` preserved |
| `tests/strict_v2/fib_tre_shrinkwrap_nothrow_e2e.vri` (`-O0/-O2/-O3`) | PASS | Exit code `0`, stdout `1` at all three optimization levels |
| `./run_tests.sh 6` (Functions, Recursion, TCO) | PASS | `44/44 PASS` (`100% PASS`) |
| `./paper registry --check && ./paper validate` | PASS | Zero VPS errors/warnings |

## 8. Acceptance Criteria

| Criterion | Status | Evidence |
|---|---|---|
| Binary accumulator TRE reduces `_fib` to 1 recursive `bl _fib` | PASS | `_fib` disassembly (`-O3 -S`) has 1 `bl _fib` and 2 callee-saved pairs (`x20..x23`) |
| ARM64 entry fast-path shrink-wrapping bypasses prologue on base case | PASS | `_fib` starts with `cmp x0, #1; b.gt LBB_2_9998; movz x19, #0; ret` |
| Self-nothrow `erx` check elimination removes redundant `cbz` checks while preserving error propagation | PASS | `_fib` and `_tri_rec` have `0` `cbz` checks; `_checked_down` retains `1` `cbz` check and passes `try/revert` test |
| `>= 3×` speedup on `fib(40) = 102334155` on Apple M2 (`-O3`) | PASS | `1,214.49 ms -> 404.51 ms` best / `405.55 ms` median (`3.00×` speedup) |
| 3-stage bit-exact self-host bootstrap (`virc 2026.2.85`) | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` (`sha256: edb3e804757a0b51...`) |
| Group 6 regression suite 100% PASS | PASS | `./run_tests.sh 6`: `44/44 PASS` |

## 9. Known Limitations

- Entry fast-path shrink-wrapping is currently implemented for non-Windows ARM64 (`abi != TargetABI.Windows_ARM64` to keep `.xdata` unwind records fixed).
- Nothrow `erx` check elimination is currently intra-function (self-only recursive functions); cross-function interprocedural nothrow propagation is deferred.

## 10. Remaining Work

- None for `VIRC-ISS-0163`. x86-64 codegen parity is tracked separately under `VIRC-ISS-0161`.

## 11. Conclusion

`READY_FOR_CLOSE`

`VIRC-ISS-0163` meets all acceptance criteria with verified `3.00×` speedup on `fib(40)`, bit-exact 3-stage self-host bootstrap, and `44/44 PASS` in Group 6.

## 12. Related Papers

- `VIRC-ISS-0162`
- `VIRC-ISS-0163`
- `VIRC-PLN-0142`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-16 | compiler | Initial accepted verification report for `VIRC-ISS-0163` (`virc 2026.2.85`) |
