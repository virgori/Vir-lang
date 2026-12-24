---
id: "STY-VIRC-0005"
domain: "VIRC"
tier: "T0"
category: "architecture-performance-memory"
status: "CONCLUDED"
date: "2026-12-23"
title: "From a native vir.ui calculator to an Arena overhaul (-44.4% peak RAM), E5014 borrow-checker enforcement, and x86-64 performance parity (virc 2026.2.126)"
parent: null
children: []
vps_refs:
  - "VIR-SPC-0005"
  - "VIR-SPC-0029"
  - "VIRC-ISS-0192"
  - "VIRC-ISS-0193"
  - "VIRC-ISS-0161"
  - "VIRC-ISS-0199"
  - "VIRC-ISS-0200"
  - "VIRC-ISS-0201"
  - "VIRC-ISS-0202"
  - "VIRC-ISS-0203"
  - "VIRC-PLN-0182"
  - "VIRC-RPT-0209"
  - "VIRC-RPT-0210"
  - "VIRC-RPT-0211"
  - "VIRC-RPT-0212"
  - "VIRC-RPT-0213"
  - "VIRC-RPT-0215"
tags:
  - "vir-ui"
  - "arena"
  - "func-arena"
  - "borrow-checker"
  - "x86-64"
  - "performance"
  - "bootstrap"
---

# STY-VIRC-0005 — From a native `vir.ui` calculator to an Arena overhaul (−44.4% peak RAM), `E5014` borrow-checker enforcement, and x86-64 performance parity (`virc 2026.2.126`)

## 1. One-Line Summary
Building a native UI library (`vir.ui`) and a real desktop calculator app became the sharpest stress test for Vir's entire stack: spotting linear RAM growth on mouse hover led directly to uncovering the missing `func arena` implementation, restoring loop auto sub-arena reclamation (**−44.4% peak memory footprint**), enforcing compile-time raw-pointer escape checks (`E5014` / `VIR-SPC-0029`), and driving an x86-64 backend optimization campaign on real Intel Core i5-1235U hardware that brought `sha256` from `4.00×` down to **`1.58×`** vs `gcc -O3`.

## 2. Starting `vir.ui` and Locking Down Zero-Raw-Memory Discipline
When I set out to design a GUI layer for Vir, I wanted a clean, self-contained name—`vir.ui`—and a fully self-drawn rendering stack built on top of `pictura`, `glyphora`, and `scaena` rather than wrapping OS widget toolkits. I deliberately kept only the practical parts of modern responsive layout (`row`, `column`, `stack`, `spacer`, HiDPI logical points, and plain Vir `if` branches for layout switching) alongside pure math-driven native motion (`spring`, `decay`, `ease`), leaving web CSS complexity behind. Before scaling up the codebase, I also had the overgrown `run_tests.sh` split into modular per-group runner scripts under `tests/runner/`.

To ground the design in reality, I moved straight to building a working desktop app—`Vir Calculator`—then iterated on its interactive polish (cursor feedback, raised buttons, dark window chrome) and cross-compiled it to run natively on Windows (`vir-windows`). Testing a real app immediately clarified a non-negotiable library boundary: application code should never call `alloc`, `free`, `native_read_*`, or `native_write_*`; the library and native arena model must own the full memory lifecycle, and `vir_alloc` needed a clearer name so it would never be mistaken for Vir's default arena allocation. Practical bugs caught during interactive use—a clipped `89` digit, an un-cleared display after selecting an operator, and a Windows-only integer overflow where `5555 * 555555` drifted into floating-point behavior—were all fixed at the root.

## 3. Linear RAM Growth, the Missing `func arena`, and a 44.4% Peak Memory Drop
The real turning point came when `Vir Calculator` was already running smoothly, yet I noticed its memory usage climbing linearly whenever I hovered the cursor. Instead of papering over the symptom with manual `arena:` blocks in app code, I pushed the investigation down to the language contract itself: why an event loop (`when`) that was supposed to reclaim memory automatically via sub-arenas was leaking, and how the language's per-function arena contract (`func arena`) was actually behaving under the hood.

That audit exposed two fundamental gaps:
* **Loop auto sub-arena (`VIRC-ISS-0202`):** `arena_scan.vri` was overly conservative—any call to a helper taking a `ref` parameter (such as `requestRedraw(window)`) disabled the entire loop's automatic sub-arena. Following a strict baseline-first benchmark to prove the architecture before shipping (`virc 2026.2.122`, [VIRC-RPT-0209](../../papers/VIRC/reports/VIRC-RPT-0209_verify_virc_iss_0202_scalar_safe_ref_loop_auto_sub_arena_per_function_arena_rese.md)), refining the scan to recognize scalar-safe `ref` helpers produced dramatic gains on `loop_ref_scalar_auto_arena.vri` (20,000 iterations at `-O0`):
  * Bump-arena growth (`loopDelta`): `960,000 bytes` → **`0 bytes` (−100%)**.
  * Peak memory footprint: `2,179,480 bytes` (2.08 MB) → **`1,212,800 bytes` (1.16 MB, −44.4%)**.
  * Max RSS: `2,457,600 bytes` (2.34 MB) → **`1,507,328 bytes` (1.44 MB, −38.7%)**, with instructions retired also dropping **2.4%**.
* **Per-function arena reset (`func arena`):** Auditing the compiler against the language contract revealed that per-function arena reset in `func.vri` had not actually been implemented yet. Trying to enable it directly during Stage-2 self-hosting exposed why: several compiler and stdlib helpers still return arena pointers cast to integers (`alloc(...) as i64`, `vec_new_rt() -> i64`), proving that full `ptr as int` taint tracking must land first before per-function reset can be turned on safely everywhere.

Spotting manual `free` calls and dangling-pointer risks in child `arena:` blocks also made it clear that the compiler had to reject these statically without contradicting auto-promotion. That drove **`VIR-SPC-0029`** and Pass 8 diagnostic **`E5014`** (**`VIRC-ISS-0203`**, [VIRC-RPT-0210](../../papers/VIRC/reports/VIRC-RPT-0210_verification_of_sub_arena_raw_ptr_escape_and_ref_mutation_checker_e5014_virc_iss.md)), which preserves auto-promotion for owned typed values while rejecting raw `ptr` / `&local` escapes from child arenas at compile time. In the same sweep, the remaining open compiler bugs were cleared: separating process-shared globals from the per-thread bump arena (`VIRC-ISS-0199`), enforcing the `fat_str` vs raw C-string boundary (`VIRC-ISS-0200`), and preserving `MIR_INTR_THROW` terminators across CFG merging passes (`VIRC-ISS-0201`).

## 4. Pushing x86-64 Performance on Real Hardware (`virc 2026.2.126`)
Once the bug backlog was clean, I shifted focus to closing Vir's x86-64 performance gap against ARM64 and `gcc -O3` (where `sha256` stood at `3.31×–4.00×`, `fib` at `2.58×`, and `bintrees` at `3.87×`). Rather than guessing, every optimization round was compiled, uploaded to a real **Intel Core i5-1235U** machine (both WSL2 Linux pinned via `taskset -c 0` and native Windows 11 PE32+), and inspected directly in `objdump` disassembly:
* Expanded x86-64 caller-saved GPR allocation to `K_max = 10` for non-call-crossing virtual registers, replaced linear `[st, en]` `crosses_call` checks with exact CFG-aware liveness, and exempted single-argument `SetArg(0)` immediately before `Call` so call arguments stop stealing callee-saved registers.
* Enabled direct MIR word/byte `Load`/`Store` lowering on x86-64, flag-only `LIR_CMP_BRANCH_ONLY` compares, commutative operand swapping, all **10/10 hardware `rorl`** matches in SHA-256, SIB8 `[base + idx*8]` addressing, `Jcc/JMP` branch inversion, 16-byte function alignment, SysV callee-saved pruning (while keeping Win64's fixed 5-register prologue intact for PE `.pdata`/`.xdata`), `fib`/`checkTree` shrink-wrapping, and bounded `-O3` self-recursive inlining.
* Re-running `tail_call_test.vri` before finalizing caught a subtle TCO regression: Vir's unified `Return` block sits at block index `1`, which fooled the backedge check into self-inlining tail-recursive functions. Excluding jumps to return blocks restored **16/16 PASS** (including `test_12_controlled_stack_exhaustion`).

Measured live on `virc 2026.2.126` (3-stage bit-exact self-hosted bootstrap, [VIRC-RPT-0215](../../papers/VIRC/reports/VIRC-RPT-0215_live_x86_64_verification_of_virc_iss_0192_and_0193_0161_progress.md)):

| Benchmark (WSL2 x86-64, `taskset -c 0`) | Baseline `2026.2.112` | Baseline `2026.2.125` | `virc 2026.2.126` | Status |
| :--- | ---: | ---: | ---: | :--- |
| `BCH-011 sha256` | `4.00×` | `3.31×` | **`1.58×`** (`288.2 ms` vs `182.8 ms`) | `VIRC-ISS-0192` **RESOLVED** |
| `BCH-005 qsort` | `1.60×` | `1.49×` | **`1.22×`** (`494.1 ms` vs `405.7 ms`) | `VIRC-ISS-0192` **RESOLVED** |
| `BCH-008 fannkuch` | `1.61×` | `1.52×` | **`1.11×`** (`192.0 ms` vs `172.6 ms`) | `VIRC-ISS-0192` **RESOLVED** |
| `BCH-013 collatz` | `1.56×` | `1.49×` | **`1.23×`** (`1167.9 ms` vs `949.8 ms`) | `VIRC-ISS-0192` **RESOLVED** |
| `BCH-016 vm` | `1.95×` | `1.61×` | **`1.19×`** (`176.4 ms` vs `148.6 ms`) | −40% runtime |
| `BCH-003 fib` | `2.74×` | `2.58×` | **`1.79×`** (`219.6 ms` vs `123.0 ms`) | `VIRC-ISS-0193` stays `OPEN` |
| `BCH-004 bintrees` (vs `bintrees_c_arena.c`) | `4.31×` | `3.87×` | **`2.79×`** (`303.0 ms` vs `108.6 ms`) | `VIRC-ISS-0193` stays `OPEN` |
| `mandelbrot` / `matmul` (AVX2+FMA) | — | `1.45×` / — | **`1.02×`** / **`1.23×`** | 3/4 of `VIRC-ISS-0161` complete |

All 14 Win64 PE32+ binaries on `vir-windows`, all 3 `dynamic_f64_autovec_e2e` modes (`SSE2`, `AVX2+FMA`, `--no-simd`), controlled stack-exhaustion traps on Linux x86-64, Group 27 Memory Contract (**184/184 PASS**), and all 974 VPS papers passed validation with zero regressions.

## 5. Takeaway
The biggest lesson from this stretch was the value of **dogfooding the language with a real interactive application**. Without building `Vir Calculator` and watching its memory curve climb on hover, I would not have uncovered the unimplemented `func arena`, the over-conservative `arena_scan.vri` ref check, or the raw-pointer escape hole in child arenas nearly as early. Every time I refused a surface workaround and traced the issue back to its proper architectural layer—library boundary, borrow checker, or x86-64 register allocator—Vir came out cleaner, faster, and truer to its core design.
