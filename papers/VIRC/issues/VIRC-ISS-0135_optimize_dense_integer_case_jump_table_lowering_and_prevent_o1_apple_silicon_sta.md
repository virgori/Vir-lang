---
id: "VIRC-ISS-0135"
type: "ISSUE"
domain: "VIRC"
title: "Optimize dense integer case jump-table lowering and prevent -O1 Apple Silicon stack-slot aliasing spills"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-04"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "mir"
  - "lir"
  - "regalloc"
  - "codegen-arm64"
related:
  issues:
    - "STLB-ISS-0074"
    - "VIRC-ISS-0136"
  plans:
    - "VIRC-PLN-0114"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0067"
    - "VIRC-RPT-0132"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "codegen"
  - "case-lowering"
  - "jump-table"
  - "regalloc"
  - "apple-silicon"
  - "performance"
---

# VIRC-ISS-0135 — Optimize dense integer case jump-table lowering and prevent -O1 Apple Silicon stack-slot aliasing spills

## 1. Summary

A/B micro-benchmarking and ARM64 disassembly (`virc -S`) during the Audio & Multimedia native syntax audit (`STLB-ISS-0074` / `STLB-RPT-0067`) uncovered two concrete backend codegen inefficiencies in `virc 2026.2.49`:

1. **Linear `case` lowering (no jump table):** Dense integer/enum `case` statements lower to sequential `cmp` / `cset` / `b.ne` / `b` chains plus an extra merge block (`b merge` → `mov` → `b epilogue`), making dense `case` dispatch slightly slower (`~3%`) than an equivalent `if ... do out ... end` chain and O(N) instead of O(1).
2. **`-O1` register-allocator spill & stack-frame aliasing cliff on Apple Silicon:** At default `-O1` (and `-O0`), functions with a `sub sp, sp, #176` (`256`-byte total) stack frame that spill a loop-carried value to `[fp, #-88]` suffer a deterministic **2.2×–2.5× slowdown** when calling nested callees (`_mathCos` → `_mathSin` → `_mathWrapPhase` → `_mathFloor`), disappearing completely at `-O2`/`-O3`.

## 2. Context

While aligning `stdlib/vir/audio/window.vri` (`fillWindow`) and `stdlib/vir/pictura/jpeg.vri` (`jpegZigzag`) to native Vir `case` syntax under `STLB-ISS-0074`, default `-O1` micro-benchmarks showed unexpected slowdowns (`fillWindow`: `650 ms → 700 ms`; `jpegZigzag` 5M calls: `62 ms → 64 ms`). Investigating the generated ARM64 assembly (`virc -S`) and profiling with macOS `sample` isolated both root causes in the compiler backend.

(`stdlib/vir/pictura/jpeg.vri` has already mitigated the JPEG hot path by replacing the 64-arm `case` with a native `tensor[i64; 64]` O(1) lookup table on `JpegDecoder`, cutting 2,000 JPEG decodes from `227 ms → 181 ms` at `-O1` and `233 ms → 166 ms` at `-O3`.)

## 3. Expected Behavior

1. Dense integer/enum `case` statements (e.g. `>= 6` arms with high density over `[min..max]`) should lower to an O(1) bounds-checked jump table (or constant data table for pure value-returning `case` arms) rather than an O(N) linear comparison chain, and constant-assignment arms feeding directly into `out` should avoid redundant double-branch merge blocks.
2. Default `-O1` compilation of multi-arm `case` functions containing inner loops (`audio.window.fillWindow`) should not incur a 2×+ microarchitectural cliff from stack-frame / spill-slot layout on `macos-arm64`; hoisted zero-branch `case` loops should outperform unhoisted `if`-in-loop code at `-O1` as well as `-O2`/`-O3`.

## 4. Actual Behavior

1. **Dense `case` lowering:** A 64-arm dense `case index` (`0..62`, `else`) lowers to 63 consecutive `movz x10, #k` / `cmp x22, x10` / `cset x23, eq` / `cmp x23, #0` / `b.ne arm` / `b next` blocks. Each matching arm executes `movz x20, #val` → `b merge` → `mov x21, x20` → `b epilogue`.
2. **`-O1` spill & stack-frame cliff:**
   - In `stdlib/vir/audio/window.vri::fillWindow`, compiling at `-O1` allocates `sub sp, sp, #176` (`80 + 176 = 256` bytes) and spills a loop-read operand (`step2` in Blackman, or `target` in Hann when `invI0`/`halfM` are moved into the `Kaiser` arm) to `[fp, #-88]`.
   - Whenever both `sub sp, sp, #176` and an inner-loop `ldur ..., [fp, #-88]` co-occur across nested `bl _mathCos` calls on Apple Silicon, runtime jumps deterministically by **+24% to +145%** (`209 ms → 515 ms` for 1,000×4,096 Hann; `405 ms → 504 ms` for 1,000×4,096 Blackman).
   - At `-O2` and `-O3`, `writeSample` is inlined and the inner loop loads from `[fp, #-96]` instead of `[fp, #-88]`, eliminating the slowdown completely (`600 ms → 549 ms`, **-8.5% faster** than the old unhoisted loop).

## 5. Reproduction

### Case A — Dense integer `case` linear lowering

Compile a 64-arm dense integer `case index` function with `./bin/virc -O1 <file> -S` and inspect the emitted ARM64 assembly: every arm emits `cmp` / `cset` / `cmp #0` / `b.ne` / `b` sequentially with no jump table or lookup table.

### Case B — `-O1` Apple Silicon stack-slot cliff in `audio.window.fillWindow`

1. Run 1,000 iterations of `fillWindow(buf, 4096, WindowKind.Hann, true, 5.0)` and `fillWindow(buf, 4096, WindowKind.Blackman, true, 5.0)` comparing the unhoisted `if`-in-loop version against the hoisted `case` version at `-O1` vs `-O3`.
2. Move `let invI0 = 1.0 / mathBesselI0(beta)` and `let halfM = 0.5 * ((size - 1) as float)` from before `case kind` into the unexecuted `WindowKind.Kaiser:` arm and re-benchmark Hann (`1,000 × 4,096`) at `-O0`, `-O1`, `-O2`, `-O3`.

## 6. Evidence

Measured on `macos-arm64` (Apple Silicon) with `./bin/virc 2026.2.49`:

### A/B `fillWindow` (1,000 × 4,096 Hann + 1,000 × 4,096 Blackman)

| Opt | Variant | Hann (ms) | Blackman (ms) | Total (ms) | Delta vs Old |
| --- | --- | ---: | ---: | ---: | ---: |
| `-O1` | Old (`if` in loop) | `234` | `405` | `650` | baseline |
| `-O1` | Current (`case` hoisted) | `209` | `504` | `700` | `+7.7%` (Blackman `+24.4%`) |
| `-O3` | Old (`if` in loop) | `216` | `385` | `600` | baseline |
| `-O3` | Current (`case` hoisted) | `186` | `366` | `549` | **`-8.5%` faster** |

### Isolation of `sub sp, sp, #176` + `[fp, #-88]` cliff (1,000 × 4,096 Hann only)

| Opt | Function | Prologue Frame | Inner-Loop Load | Hann (ms) |
| --- | --- | --- | --- | ---: |
| `-O0` | `f_A` (`halfM` before `case`) | `sub sp, sp, #176` | `ldur x0, [fp, #-88]` | **`525` (2.44× slow)** |
| `-O0` | `f_B` (`halfM` in `Kaiser`) | `sub sp, sp, #160` | `ldur x0, [fp, #-88]` | `215` |
| `-O1` | `f_A` (`halfM` before `case`) | `sub sp, sp, #192` | `ldur x20, [fp, #-96]` | `227` |
| `-O1` | `f_B` (`halfM` in `Kaiser`) | `sub sp, sp, #176` | `ldur x20, [fp, #-88]` | **`500` (2.20× slow)** |
| `-O2` | `f_A` (`halfM` before `case`) | `sub sp, sp, #176` | `ldur x23, [fp, #-96]` | `209` |
| `-O2` | `f_B` (`halfM` in `Kaiser`) | `sub sp, sp, #176` | `ldur x24, [fp, #-96]` | `185` |

macOS `sample` profiling during `f_B` at `-O1` (`754` samples inside `f_B`, `707` inside `_mathCos` → `_mathSin`) showed heavy stalls concentrated on the callee epilogue `ldp x20..x30, [sp], #0x10` sequence (`126+` samples), consistent with 256-byte modulo stack-slot aliasing between caller `[fp, #-88]` (`fp - 0x58`) and `_mathSin` saved registers at `fp - 0x158` (`fp - 344`).

### Dense 64-arm `case` vs `if` vs `tensor[i64; 64]`

- Direct 5M calls (`-O1`): `jpegZigzagOld` (`if` chain) = `62 ms`; `jpegZigzagCase` (64-arm `case`) = `64 ms` (`+3.2%`).
- End-to-end 2,000 JPEG decodes (`baseline_420.jpg` + `progressive_420.jpg`):
  - 64-arm `case`: `227 ms` (`-O1`), `233 ms` (`-O3`).
  - O(1) `tensor[i64; 64]` table: **`181 ms`** (`-O1`, **-20.3%**), **`166 ms`** (`-O3`, **-28.8%**).

## 7. Scope

### Affected

- MIR/LIR lowering of `case` statements (`switch` / dense integer / enum dispatch) across native targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`).
- LIR register allocation, frame layout, and `-O1` spill placement / small-helper inlining on `macos-arm64`.

### Not affected / Unknown

- Semantic correctness is unaffected (all 30/30 Audio + Multimedia tests produce bit-exact results).
- Impact of the `sub sp, sp, #176` + `[fp, #-88]` pattern on `x86_64` or non-Apple ARM64 microarchitectures is `NOT_VERIFIED`.

## 8. Impact

- Users writing idiomatic dense `case` dispatch pay O(N) branch cost instead of O(1) jump-table / constant-table lookup.
- Default `-O1` builds (the CLI default when `-O2`/`-O3` is omitted) can silently hit a >2× Apple Silicon performance cliff on tight DSP loops after unrelated dead-branch edits change frame size to `#176`.

## 9. Preliminary Analysis

- **CONFIRMED:** `virc 2026.2.49` lowers dense integer `case` into linear `cmp`/`cset`/`cmp #0`/`b.ne`/`b` chains plus a merge-block `mov` before `ret` (verified directly in `-S` output).
- **CONFIRMED:** The 2.2×–2.5× slowdown in `fillWindow` / `f_A` / `f_B` is 100% deterministic across runs, flips between `f_A` and `f_B` from `-O0` to `-O1` strictly following the `(sub sp, sp, #176)` + `(ldur [fp, #-88])` pair, and disappears completely at `-O2`/`-O3`.
- **CONFIRMED:** Switching `jpegZigzag` to an O(1) `tensor[i64; 64]` lookup table eliminates the 64-arm dispatch cost and speeds up JPEG decoding by `20.3%` (`-O1`) to `28.8%` (`-O3`).
- **HYPOTHESIS:** The `sub sp, sp, #176` + `[fp, #-88]` penalty on Apple Silicon is caused by hardware store-to-load / memory-order disambiguation false aliasing modulo 256 bytes between `[fp, #-88]` and callee `stp`/`ldp` frame accesses inside `_mathSin`, compounded by `-O1` not keeping loop-invariant values in registers or inlining trivial leaf helpers like `writeSample`.
- **CONFIRMED (Resolution — `virc 2026.2.50`):** Direct frame-padding and binary-patching experiments **disproved** the `sub sp, sp, #176` + `[fp, #-88]` aliasing hypothesis and proved the exact root cause: unconditional `stp`/`ldp x20..x27` saving in every small ARM64 callee (`_mathCos`, `_mathSin`, `_mathWrapPhase`, `_mathFloor`, `_writeSample`) created a 5-deep serial store-forwarding dependency chain on caller loop-carried `x26`. Selective ARM64 callee-saved pair pruning (`x20..x27`) on non-Windows ARM64 plus O(1) dense `case` jump-table lowering resolved `VIRC-ISS-0135` (verified in `VIRC-RPT-0132`).

## 10. Acceptance Criteria

- [x] Dense integer/enum `case` statements meeting a density/size threshold lower to O(1) bounds-checked jump tables on ARM64 and x86_64, with a regression benchmark confirming O(1) scaling vs linear `if` chains (`1.91×` at `-O1`, `2.23×` at `-O3`).
- [x] Redundant `cmp #0` after integer `Cmp`+`JmpCond` and redundant fallthrough `Jmp` / trailing `case` merge branches are simplified on ARM64 and x86_64.
- [x] Selective ARM64 callee-saved pair pruning eliminates the 2.2×–2.5× Apple Silicon `-O1` `x26` store-forwarding stall (`523 ms → 261 ms`, `2.00×`) while preserving `windows-arm64` `.xdata` unwind records and improving `-O3` `fillWindow` (`580 → 536 ms`, beating `fillWindowOld = 563 ms`).
- [x] Automated regression tests registered in `./run_tests.sh` (`test_case_jump_table.sh` + `test_mc_roundtrip.vri` via `test_backend_convergence_gates.sh`) verify dense `case` jump-table correctness/codegen and ARM64 callee-saved pruning.

## 11. Related Papers

### Issues

- `STLB-ISS-0074` (discovered during Audio & Multimedia native syntax refactor benchmarks)

### Plans

- `VIRC-PLN-0114` (COMPLETED)

### Reports

- `STLB-RPT-0067` (verification report where the `-O1` micro-benchmark anomalies were first observed)
- `VIRC-RPT-0132` (ACCEPTED, `READY_FOR_CLOSE` — verification report for `virc 2026.2.50`)

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: NOT_VERIFIED at full external/performance scope; strengthened functional regressions pass, historical CLOSED retained without independent confirmation; VIRC-ISS-0136 owns remaining qualification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0135). |
| 2026-12-04 | Initial issue opened (`OPEN`) with confirmed `-S` ARM64 disassembly, macOS `sample` profiling, and A/B `-O0..-O3` benchmark evidence. |
| 2026-12-04 | Linked STLB-ISS-0074 |
| 2026-12-04 | Linked STLB-RPT-0067 |
| 2026-12-04 | Linked VIRC-PLN-0114 |
| 2026-12-04 | Linked VIRC-RPT-0132 |
| 2026-12-04 | Closed (`CLOSED`) after promoting `virc 2026.2.50` fixed-point and accepting `VIRC-RPT-0132`. |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked VIRC-ISS-0136 |
