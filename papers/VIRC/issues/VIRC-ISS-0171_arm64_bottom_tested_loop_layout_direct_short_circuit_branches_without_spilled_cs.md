---
id: "VIRC-ISS-0171"
type: "ISSUE"
domain: "VIRC"
title: "ARM64 bottom-tested loop layout, direct short-circuit branches without spilled cset, and tst/csinc folding"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-17"
updated: "2026-12-18"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "lower/lir_to_mc"
  - "arm64/peephole"
related:
  issues:
    - "VIRC-ISS-0164"
    - "VIRC-ISS-0165"
    - "VIRC-ISS-0168"
  plans:
    - "VIRC-PLN-0150"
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
  - "performance"
---

# VIRC-ISS-0171 — ARM64 bottom-tested loop layout, direct short-circuit branches without spilled cset, and tst/csinc folding

## 1. Summary

Branch-heavy and irregular integer loops such as **Collatz (`1..5,000,000`)** (`1056.77 ms` vs Clang/Rust `761 ms`, `1.39×`) and **Dijkstra (`200k` nodes / `800k` edges, binary min-heap)** (`47.21 ms` vs C++ `25.16 ms`, `1.88×`) suffer avoidable branch and instruction overhead in `virc 2026.2.89 -O3`:

1. **Top-tested loop layout with mid-loop trampoline jumps**: In Collatz, the exit block `LBB_3_15` is placed between the loop body (`LBB_3_14`) and loop latch (`LBB_3_18`), causing **3 branches per iteration** (`b.eq` + `b LBB_3_18` + `b LBB_3_13`) instead of Clang's single bottom-tested `b.ne` branch (`LBB0_9`).
2. **Spilled `cset` + `cbnz` for short-circuit `A & B` conditions**: In Dijkstra's hot binary-heap sift-down loop (`LBB_3_26`–`LBB_3_27`), `if right < heapSize & heapDist[right] < heapDist[left]` lowers to `cmp x8, x11; cset x8, lt; stur x8, [fp, #-248]; ldur x8, [fp, #-248]; cbnz x8, LBB_3_28` — materializing, spilling, and immediately reloading a single-use boolean flag instead of branching directly with `b.lt LBB_3_28`.
3. **Missing `tst #imm` and `csinc` folding**: Collatz emits `movz x10, #1; and x8, x21, x10; cmp x8, #0` (3 instructions) instead of `tst x21, #1` (1 instruction), and `add x11, x11, #1; csel x11, x12, x11, eq; mov x21, x11` instead of `csinc x21, x12, x11, eq`.

## 2. Context

`VIRC-ISS-0164` introduced bottom-tested loop emission specifically for binary TRE (`fib`), cutting `fib(40)` down to `1.18×` of Clang. General `when` loops and short-circuit boolean conditions (`&` / `||`) still use top-tested layouts and materialized `cset` temps, showing up directly in Collatz (`1.39×`), Dijkstra (`1.88×`), and Word Count (`2.08×`).

## 3. Expected Behavior

- General single-header `when` loops with an easily testable latch rotate to a bottom-tested layout (placing the loop exit block after the latch so the hot back-edge is a single conditional `b.<cc>` with zero trampoline jumps).
- Short-circuit `A & B` / `A || B` conditions feeding `if` / `when` jump directly to the true/false target blocks via `cmp` + `b.<cc>` without materializing `cset` + stack spill/reload + `cbnz`.
- ARM64 peephole / instruction selection folds:
  - `movz x_tmp, #imm; and x_d, x_s, x_tmp; cmp x_d, #0` (when `imm` is a valid ARM64 logical bitmask and `x_d` is dead) → `tst x_s, #imm` (`ands xzr, x_s, #imm`).
  - `add x_odd, x_base, #1; csel x_dst, x_even, x_odd, eq` → `csinc x_dst, x_even, x_base, eq` (and coalesces `mov x_dst, x_tmp`).

## 4. Actual Behavior

- **Collatz (`collatz_vir.s` `LBB_3_13`–`LBB_3_18`, 13 instructions, 3 branches/iter)**:
  ```asm
  LBB_3_13:
      cmp  x21, #1
      b.eq LBB_3_15
  LBB_3_14:
      movz x10, #1
      and  x8, x21, x10
      lsr  x12, x21, #1
      add  x11, x21, x21, lsl #1
      add  x11, x11, #1
      cmp  x8, #0
      csel x11, x12, x11, eq
      b    LBB_3_18
  LBB_3_15: ... (loop exit block placed inside loop!)
  LBB_3_18:
      add  x20, x20, #1
      mov  x21, x11
      b    LBB_3_13
  ```
  Versus `clang -O3 -S` (`LBB0_9`, **7 instructions, 1 branch/iter**):
  ```asm
  LBB0_9:
      asr   x14, x13, #1
      add   x15, x13, x13, lsl #1
      tst   x13, #0x1
      csinc x13, x14, x15, eq
      add   x12, x12, #1
      cmp   x13, #1
      b.ne  LBB0_9
  ```
- **Dijkstra (`dijkstra_vir.s` `LBB_3_26`–`LBB_3_27`, inside binary-heap sift-down)**:
  ```asm
  LBB_3_26:
      ldur x8, [fp, #-232]
      ldr  x8, [x22, x8, lsl #3]
      ldr  x11, [x22, x11, lsl #3]
      cmp  x8, x11
      cset x8, lt
      stur x8, [fp, #-248]
  LBB_3_27:
      ldur x8, [fp, #-248]
      cbnz x8, LBB_3_28
  ```

## 5. Reproduction

Compile `collatz.vri` (`limit = 5,000,000`) and `dijkstra.vri` (`n = 200,000`) with `virc 2026.2.89 -O3 -S`:

```sh
./bin/virc -O3 -S -q collatz.vri -o /tmp/collatz_vir.s
./bin/virc -O3 -S -q dijkstra.vri -o /tmp/dijkstra_vir.s
grep -n -A 12 "csel" /tmp/collatz_vir.s
grep -n -C 5 "cset" /tmp/dijkstra_vir.s
```

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `collatz.vri`, Apple M2): inner loop (`LBB_3_13`, `LBB_3_14`, `LBB_3_18`) executes 13 instructions and 3 branches per iteration vs Clang `-O3`'s 7 instructions and 1 branch (`tst`, `csinc`, bottom-tested `b.ne`).
- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `dijkstra.vri`, Apple M2): hot heap sift-down (`LBB_3_26`–`LBB_3_27`) emits `cmp; cset x8, lt; stur x8, [fp, #-248]; ldur x8, [fp, #-248]; cbnz x8` across a fallthrough block boundary (plus 73 total `ldur`/`stur` spills in `_main`).
- `OBSERVED` (Apple M2, 1 warmup + 7 interleaved runs):
  - Collatz (`1..5,000,000`, verified `740438133 | 596 | 3732423`): Rust `761.28 ms` (`1.00×`), C++ `761.74 ms` (`1.00×`), C `763.07 ms` (`1.00×`), Go `852.52 ms` (`1.12×`), Vir `1056.77 ms` (`1.39×`).
  - Dijkstra (`200k` nodes / `800k` edges, verified `24473830 | 175`): C++ `25.16 ms` (`1.00×`), C `25.56 ms` (`1.02×`), Rust `26.46 ms` (`1.05×`), Go `36.87 ms` (`1.47×`), Vir `47.21 ms` (`1.88×`).

## 7. Scope

### Affected

- `compiler/src/lower/ast_to_mir/` or `compiler/src/ir/mir/opt/cfg.vri` (direct branch lowering / jump-threading for short-circuit `&` and `||` in conditional expressions so `cset` + merge-block `cbnz` is bypassed)
- `compiler/src/ir/mir/opt/loops.vri` / `compiler/src/lower/lir_to_mc/` (loop rotation / block layout placing exit blocks outside hot loops for bottom-tested single-branch back-edges)
- `compiler/src/lower/lir_to_mc/arm64/peephole.vri` and `compiler/src/ir/mc/` (`ARM64_TST_IMM` / `ARM64_CSINC` folding)

### Not affected / Unknown

- Loop-depth-weighted IRC spill costs for Dijkstra's 73 spills (already covered by `VIRC-ISS-0168`).
- `x86_64` / `riscv64` backend equivalents (`NOT_VERIFIED`).

## 8. Impact

Eliminating mid-loop trampoline jumps, spilled short-circuit `cset` flags, and `movz`+`and`+`cmp` triples reduces instruction count and branch-predictor pressure across every control-flow-heavy Vir program (Collatz, Dijkstra, parsers, state machines, tree/heap traversals).

## 9. Preliminary Analysis

- `CONFIRMED`: Vir already performs if-conversion into `csel` on Collatz (`LBB_3_14`), which is why Collatz is already `1.39×` instead of `3×+`. The remaining `39%` gap comes almost entirely from the 6 extra instructions and 2 extra branches in `LBB_3_13`/`LBB_3_14`/`LBB_3_18`.
- `CONFIRMED`: Short-circuit `&` emits a boolean value into a merge block (`LBB_3_27`), causing `cset` + `stur` + `ldur` + `cbnz` in Dijkstra; jump-threading or direct conditional-branch lowering eliminates the boolean temp completely.
- `HYPOTHESIS`: Implementing bottom-tested loop rotation, short-circuit direct branching, and `tst`/`csinc` folding will bring Collatz from `1.39×` down to `~1.00×–1.05×` (matching Clang/Rust `~760 ms`) and (together with `VIRC-ISS-0168` loop-weighted spilling) bring Dijkstra from `1.88×` down toward `~1.1×–1.3×`.

## 10. Acceptance Criteria

- [x] General single-latch `when` loops emit a bottom-tested hot back-edge with loop exit blocks placed out-of-line (Collatz inner loop reduced to `<= 8` instructions and `1` branch per iteration).
- [x] Short-circuit `A & B` / `A || B` inside `if`/`when` conditions lowers directly to `cmp` + `b.<cc>` without emitting `cset` + stack spill + `cbnz` (verified on Dijkstra `LBB_3_26`–`LBB_3_27` in `-O3 -S`).
- [x] ARM64 peephole folds `(x bit_and #mask) == 0` into `tst x, #mask` and `add #1` + `csel` into `csinc` where valid.
- [x] Registered correctness and codegen/performance regression tests pass under `./run_tests.sh`, 3-stage self-host bootstrap remains bit-exact, and Collatz (`5M`) improves to `<= 1.10×` of Clang `-O3` on Apple M2.

## 11. Related Papers

### Issues

- `VIRC-ISS-0164` — Bottom-tested loop emission for binary TRE (`fib`).
- `VIRC-ISS-0165` — ARM64 caller-saved GPR allocation (`x8, x11..x15`).
- `VIRC-ISS-0168` — Loop-depth-weighted IRC spill costs and post-inline CFG block merging.

### Plans

- `VIRC-PLN-0150`

### Reports

- `VIRC-RPT-0180`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Opened `VIRC-ISS-0171` from Collatz (`5M`) and Dijkstra (`200k` nodes) benchmark and `virc 2026.2.89 -O3 -S` assembly evidence; linked to `VIRC-ISS-0164`, `VIRC-ISS-0165`, and `VIRC-ISS-0168`. |
| 2026-12-17 | Linked VIRC-PLN-0150 |
| 2026-12-18 | Linked VIRC-RPT-0180 |
