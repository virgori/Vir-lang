---
id: "VIRC-ISS-0168"
type: "ISSUE"
domain: "VIRC"
title: "ARM64 32-bit rotate and uxtw mask lowering, post-inlining CFG block merging, and loop-depth-weighted IRC spill costs"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "ir/lir"
  - "regalloc"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0165"
    - "VIRC-ISS-0170"
    - "VIRC-ISS-0171"
  plans:
    - "VIRC-PLN-0147"
  reports:
    - "VIRC-RPT-0177"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "bitwise"
  - "rotate"
  - "inlining"
  - "cfg"
  - "regalloc"
  - "performance"
---

# VIRC-ISS-0168 — ARM64 32-bit rotate and uxtw mask lowering, post-inlining CFG block merging, and loop-depth-weighted IRC spill costs

## 1. Summary

Pure 32-bit bitwise/ALU-heavy workloads such as SHA-256 (`1,000,000` blocks = 64 MB) run `2.60×` slower in `virc 2026.2.89 -O3` (`651.32 ms`, `98.3 MB/s`) than `clang++ -O3` (`250.76 ms`, `255.2 MB/s`) and `Go` (`259.12 ms`, `247.0 MB/s`) on Apple M2. Disassembly of `sha256.vri` exposes three distinct, compounding codegen bottlenecks:

1. **Missing 32-bit `uxtw` and `ror w` lowering**: `x bit_and 0xFFFFFFFF` emits 3 instructions (`movz #65535; movk #65535, lsl #16; and`) instead of a single `ARM64_UXTW` (`uxtw rd, rs`, already present in `mc.vri`), and 32-bit rotate idioms `(x bit_shr n) bit_or ((x bit_shl (32 - n)) bit_and 0xFFFFFFFF)` emit 6 instructions instead of a single `ror w_d, w_s, #n` (`extr w_d, w_s, w_s, #n`).
2. **Post-inlining CFG fragmentation**: Each inlined `rotr32` call leaves an unconditional jump (`b LBB_4_XX`) plus a dead empty block (`LBB_4_20`, `LBB_4_22`, `LBB_4_24`, `LBB_4_31`, `LBB_4_33`, `LBB_4_35`, `LBB_4_37`, `LBB_4_39`), splitting the straight-line 64-round loop body into 14 blocks and preventing intra-block peephole/coalescing.
3. **Hot inner-loop state spilling under high register pressure**: Inside the 64-round compression loop (nesting depth 2), 7 of the 8 hot state variables (`a..g`) are spilled to deep stack slots (`[fp, #-264]`..`[fp, #-328]`, requiring 2-instruction `sub x16, fp, #296; ldr/str` sequences on every access) rather than prioritizing inner-loop live ranges over outer-loop variables (`h0..h7`, `blocks`).

## 2. Context

Following `VIRC-ISS-0157` through `VIRC-ISS-0167`, `virc 2026.2.89` closed nearly all performance gaps on integer, memory, floating-point, tensor, and recursive benchmarks on Apple M2 (Fannkuch `1.11×`, Fib `1.18×`, Sieve `1.22×`, Quicksort `1.24×`, Mandelbrot `1.39×`, N-Body `2.01×`, CRC32 `1.00×`, Binary Trees `1.00×`, Tensor MatMul `1.00×`). SHA-256 was added as a new 32-bit bitwise/rotate/register-pressure stress test and uncovered the largest remaining integer ALU codegen gap (`2.60×`).

## 3. Expected Behavior

- `x bit_and 0xFFFFFFFF` (4294967295) lowers to a single 32-bit zero-extension instruction (`ARM64_UXTW` / `mov w_d, w_s`) with no `movz`/`movk` scratch immediate sequence.
- Constant-shift 32-bit (and 64-bit) rotate idioms — `(x bit_shr n) bit_or ((x bit_shl (32 - n)) bit_and 0xFFFFFFFF)` and `(x bit_shr n) bit_or (x bit_shl (64 - n))` — lower to a single hardware rotate instruction (`ror w_d, w_s, #n` / `ror x_d, x_s, #n`, encoded via ARM64 `EXTR`), and similarly to `ror` on x86-64 when applicable.
- Post-inlining CFG cleanup merges trivial single-predecessor / single-successor unconditional-branch blocks and removes empty unreachable blocks before LIR lowering and peephole optimization.
- IRC spill-cost heuristics weight def/use frequency by loop nesting depth (e.g. `10^depth`), keeping innermost-loop hot variables (`a..h`) in registers ahead of outer-loop-only values (`h0..h7`, `blocks`) and avoiding unnecessary `> 255`-byte frame spills in inner loops.

## 4. Actual Behavior

- `virc 2026.2.89 -O3 -S` on `sha256.vri` emits:
  - **60** `movz x10, #65535; movk x10, #65535, lsl #16` pairs for `bit_and 4294967295` / `bit_xor 4294967295`.
  - **0** `ror` instructions across the entire binary; every inlined `rotr32` expands to 6 instructions (`lsr` + `lsl` + `movz` + `movk` + `and` + `orr`) plus a stack store/reload across a redundant `b LBB_4_XX` block boundary.
  - **10+** empty/trivially-chained basic blocks (`LBB_4_19`..`LBB_4_40`) left behind by inlining `rotr32` inside both the message-schedule loop and the 64-round compression loop.
  - **77** `ldur`/`stur` stack spills plus dozens of 2-instruction `sub x16, fp, #272..#328; ldr/str [x16]` reloads/stores inside `_main`, spilling `a..g` inside the inner 64-round loop.

## 5. Reproduction

Compile a standard 64-round SHA-256 block-compression benchmark (`1,000,000` blocks = 64 MB, `rotr32(x, n) = (x bit_shr n) bit_or ((x bit_shl (32 - n)) bit_and 4294967295)`) with `virc 2026.2.89 -O3 -S`:

```sh
./bin/virc -O3 -S -q sha256.vri -o /tmp/sha256_vir.s
echo "ror count: $(grep -ci '\bror\b' /tmp/sha256_vir.s)"
echo "mask32 movz/movk count: $(grep -c '#65535' /tmp/sha256_vir.s)"
echo "stack spills (ldur/stur) in _main: $(awk '/^_main:/{f=1} f{print}' /tmp/sha256_vir.s | grep -cE 'ldur|stur')"
```

Observe `ror count: 0`, `mask32 movz/movk count: 60`, `stack spills in _main: 77`, and fragmented `b LBB_4_XX` blocks in the compression loop.

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `sha256.vri`, Apple M2):
  - `ror count: 0`, `mask32 movz/movk count: 60`, `stack spills (ldur/stur) in _main: 77` (plus `sub x16, fp, #264..#328; ldr/str [x16]` accesses for deep spill slots).
  - Message-schedule and compression loops (`LBB_4_17`–`LBB_4_40`) show repeated 6-instruction rotate expansions, 3-instruction `0xFFFFFFFF` masks, empty blocks (`LBB_4_20`, `LBB_4_22`, `LBB_4_24`, `LBB_4_26`, `LBB_4_31`, `LBB_4_33`, `LBB_4_35`, `LBB_4_37`, `LBB_4_39`), and spilled `a..g` variables (`[fp, #-160]`, `#-168`, `#-288`, `#-296`, `#-304`, `#-312`, `#-328`).
- `CONFIRMED` (`compiler/src/ir/mc/mc.vri` line 160): `MCOpcode.ARM64_UXTW = 25` is already defined and supported in the ARM64 MC printer/encoder, while no `ARM64_ROR` / `ARM64_EXTR` opcode exists yet in `compiler/src/ir/mc/` or `compiler/src/lower/lir_to_mc/arm64/`.
- `OBSERVED` (Apple M2, SHA-256 `1,000,000` blocks = 64 MB, 1 warmup + 6 interleaved runs, bit-exact output `394436047 | 1652673552 | 573606844`):
  - C++ (`clang++ -O3`): `250.76 ms` (`255.2 MB/s`, `1.00×`)
  - C (`clang -O3`): `253.90 ms` (`252.1 MB/s`, `1.01×`)
  - Go (`go1.26.1`): `259.12 ms` (`247.0 MB/s`, `1.03×`)
  - Rust (`rustc 1.94.0 -C opt-level=3`): `269.15 ms` (`237.8 MB/s`, `1.07×`)
  - Vir (`virc 2026.2.89 -O3`): `651.32 ms` (`98.3 MB/s`, `2.60×`)

## 7. Scope

### Affected

- `compiler/src/ir/mc/mc.vri`, `compiler/src/ir/mc/mc_printer/`, and ARM64 MC encoder (add 32-bit/64-bit `ROR`/`EXTR` encoding; reuse `ARM64_UXTW`)
- `compiler/src/ir/mir/opt/inlining.vri` and `compiler/src/ir/mir/opt/cfg.vri` (post-inlining block merging and dead empty block cleanup)
- `compiler/src/ir/lir/lir_regalloc_color.vri` (loop-depth-weighted spill-cost heuristic for IRC spill victim selection)
- `compiler/src/lower/lir_to_mc/arm64/` (lower `bit_and 0xFFFFFFFF` to `ARM64_UXTW`, fold constant-shift 32/64-bit rotate idioms into `ror w`/`ror x`, and optionally fold `((x bit_xor 0xFFFFFFFF) bit_and y)` to `bic w`)

### Not affected / Unknown

- Floating-point scalar/vector register allocation (`VIRC-ISS-0156`, `VIRC-ISS-0157`, `VIRC-ISS-0167`).
- Compile-time `f64` constant folding (already resolved in `VIRC-ISS-0166`).
- `x86_64` and `riscv64` 32-bit rotate/mask lowering (`NOT_VERIFIED`; may be included or tracked separately during PLAN).

## 8. Impact

Cryptographic hashes (SHA-256, SHA-512, BLAKE3, ChaCha20), compression, and bit-twiddling codecs in Vir currently pay `~2.6×` overhead due to missing `ror`/`uxtw` selection, unmerged post-inline blocks, and unweighted IRC spilling inside nested loops. Fixing these brings bit-heavy integer loops into the same `~1.0×–1.2×` tier as Fannkuch, CRC32, and Sieve.

## 9. Preliminary Analysis

- `CONFIRMED`: `ARM64_UXTW` already exists in MC, so lowering `x bit_and 0xFFFFFFFF` to `uxtw` is a localized lowering/peephole win removing 60 `movz`/`movk` pairs immediately.
- `CONFIRMED`: Inlining `rotr32` produces straight-line chains of unconditional jumps (`LBB_4_17 → LBB_4_19 → LBB_4_21 → ...`) that block single-BB pattern matching unless CFG block merging runs after inlining.
- `HYPOTHESIS`: Combining post-inline CFG block merging + `uxtw` lowering + 32-bit `ror w` pattern folding + loop-depth-weighted IRC spill costs (keeping `a..h` in the 14 available ARM64 GPRs from `VIRC-ISS-0165`) should reduce SHA-256 `1M`-block runtime on Apple M2 from `651 ms` (`2.60×`) to `<= 330 ms` (`<= 1.3×` vs Clang `-O3`).

## 10. Acceptance Criteria

- [x] `x bit_and 0xFFFFFFFF` lowers to a single `uxtw` (or 32-bit zero-extending instruction) on ARM64 without `movz`/`movk` immediate materialization.
- [x] Constant-shift 32-bit and 64-bit rotate idioms (`(x bit_shr n) bit_or ((x bit_shl (32 - n)) bit_and 0xFFFFFFFF)` and 64-bit equivalent) lower to single hardware `ror w` / `ror x` instructions on ARM64 with verified bit-exact semantics (including upper-32-bit zeroing for 32-bit rotates).
- [x] Post-inlining CFG simplification merges trivial single-predecessor unconditional-branch chains and eliminates empty post-inline blocks before LIR/MC lowering.
- [x] IRC spill-cost selection incorporates loop nesting depth so hot inner-loop variables (such as SHA-256 `a..h`) stay register-resident ahead of outer-loop variables, substantially reducing inner-loop `ldur`/`stur` and `sub x16, fp` spills.
- [x] Registered correctness and codegen/performance regression tests pass under `./run_tests.sh`, 3-stage self-host bootstrap stays bit-exact, and SHA-256 (`1,000,000` blocks) on Apple M2 achieves `>= 1.8×` speedup over the `651.32 ms` `virc 2026.2.89` baseline.

## 11. Related Papers

### Issues

- `VIRC-ISS-0165` — Expanded ARM64 IRC to 14 GPRs (`x20..x27` + `x8, x11..x15`), creating the register headroom that loop-weighted spill costs can exploit for inner loops.

### Plans

- `VIRC-PLN-0147`

### Reports

- `VIRC-RPT-0177`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Opened `VIRC-ISS-0168` from SHA-256 (`1M` blocks) benchmark and `virc 2026.2.89 -O3 -S` ARM64 disassembly evidence; linked to `VIRC-ISS-0165`. |
| 2026-12-17 | Linked VIRC-ISS-0170 |
| 2026-12-17 | Linked VIRC-ISS-0171 |
| 2026-12-17 | Linked VIRC-PLN-0147 |
| 2026-12-17 | Linked VIRC-RPT-0177 |
