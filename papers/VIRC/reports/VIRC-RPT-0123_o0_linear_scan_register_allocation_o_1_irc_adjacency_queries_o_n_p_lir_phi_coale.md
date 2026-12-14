---
id: "VIRC-RPT-0123"
type: "REPORT"
domain: "VIRC"
title: "O0 linear-scan register allocation, O(1) IRC adjacency queries, O(N+P) LIR phi coalescing, and scoped arena/TLSF reclamation verification"
status: "ACCEPTED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "compiler"
components:
  - "optimization-levels"
  - "pipeline"
  - "ssa"
  - "lir-lowering"
  - "liveness"
  - "interference-graph"
  - "register-allocation"
  - "self-host"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0109"
  plans:
    - "VIRC-PLN-0103"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "o0"
  - "compile-time"
  - "memory"
  - "regalloc"
  - "linear-scan"
  - "irc"
  - "arena"
  - "scalability"
---

# VIRC-RPT-0123 — O0 linear-scan register allocation, O(1) IRC adjacency queries, O(N+P) LIR phi coalescing, and scoped arena/TLSF reclamation verification

## 1. Executive Summary

`VIRC-ISS-0109` is verified resolved and promoted to `./bin/virc 2026.2.41 (self-hosted)` with a bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` fixpoint (`6,323,972` bytes, SHA-256 `5474ad1dbea6158b06fd8c74b6e4d08fbd9e27c3ed349b4f416668fbd71e7f40`).

Live profiling (`sample` + `objdump -d`) on pinned `virc 2026.2.40` established that the reported `-O0` self-build stall was **not an infinite loop**, but a compound scalability cliff driven by four measured bottlenecks:
1. **Cubic IRC adjacency fallback (`99.9%` CPU on `n_nodes > 8,000`):** `lir_interference.vri` disabled `bit_matrix` above `1,000,000` words (`~8,000` vregs), degrading `get_edge` to $O(\text{deg})$ linear `vec_contains_rt` inside Briggs/George/Combine ($O(M \cdot D^2)$), while `-O0` ran full $O(V^2)$ pairwise interference graph construction and up to 3 spill-rewrite rounds on unoptimized 23,133-instruction functions.
2. **Quadratic/cubic LIR Phi coalescing (`~120+ s` at `-O0`):** `try_coalesce_chained_phi` and `try_coalesce_latch_phi` in `lir_lower.vri` rescanned all basic blocks (`4,819`) and all instructions (`23,133`) for every single Phi edge ($O(P \cdot (N + P))$).
3. **Unpruned dead SSA Phis bloating `-O0` code size 4.6× (`25.93 MB` -> `5.68 MB`):** Non-pruned minimal SSA emitted dozens of dead stack-to-stack Phi copies per join block at `-O0`.
4. **Per-function and inter-phase TLSF/bump-arena memory retention:** `mir_cfg`, `mir_ssa`, `mir/opt/verifier`, `mir/opt/escape`, `lir_lower`, `lir_liveness`, `lir_interference`, `pipeline`, `step_frontend`, and `step_backend` retained ephemeral vectors and structs across all 3,379 functions.

After remediation (`virc 2026.2.41`), every approved budget in `VIRC-PLN-0103 §10` passes on `macos-arm64`:
- **Full self-build `-O0` (`compiler/generated/virc.vri`):** **`110.82 s`** wall (`<= 180 s`), **`3.98 GiB`** peak footprint (`<= 4.50 GiB`), **`2.88 GiB`** max RSS (`<= 3.00 GiB`), **`5,679,684` bytes** code; emitted `-O0` binary passes `--version` and compiles/executes Vir tests.
- **Full self-build `-O1` control (Stage-2 / Stage-3):** **`154.35 s` / `154.25 s`** wall (**3.0× faster** than baseline `464.52 s`, `<= 240 s`), **`4.49 GiB`** peak footprint (`<= 4.50 GiB`, down from `5.45 GiB`), bit-exact `Stage-2 === Stage-3`.
- **`tests/backend_convergence/test_mc_roundtrip.vri -O0`:** **`10.73 s`** wall (down from stalled `>120 s` killed, `<= 20 s`), **`0.96 GiB`** peak footprint (`<= 1.50 GiB`), executed binary passes.
- **Registered large-function `-O0` regression (`26,604` MIR instrs):** **`1.27 s`** wall (`<= 15 s`), **`111 MiB`** max RSS (`<= 512 MiB`), exact `-O0..-O3` runtime parity (`483328`).

## 2. Source Issues

- `VIRC-ISS-0109`

## 3. Source Plans

- `VIRC-PLN-0103`

## 4. Implementation Summary

1. **Two-tier native register allocation (`pipeline.vri`, `lir_regalloc_color.vri`, `lir_verifier.vri`):**
   - `-O0` (when `get_lir_regalloc_mutate_mode() == 0` and `not skip_optional_opt`) dispatches to `lir_allocate_registers_linear_scan`: $O(N \log N)$ iterative Heapsort, $O(K)$ active register scan over callee-saved target palette (`K = 8` ARM64/RV64, `K = 5` Win64, `K = 3` SysV x86-64), min-heap strictly-disjoint (`end < start`) spill-slot recycling for current intervals + fresh spill slot for evicted intervals, single-pass instruction rewrite, and mandatory $O(N \log N)$ sweep-line post-RA verification (`lir_verify_func` proving zero `E-RA-01`..`E-RA-06` violations without building an $O(V^2)$ graph).
   - `-O1`..`-O3`, `--mutate-lir=*`, and `@bind(asm)` (`skip_optional_opt`) retain full George–Appel IRC (`lir_allocate_registers_color`), accelerated with $O(1)$ `adj_stamp` neighbor queries when `bit_matrix == 0` and in-place `spill_wl` compaction.
2. **Pruned SSA dead-Phi elimination & $O(N+P)$ LIR Phi coalescing (`mir_ssa.vri`, `lir_lower.vri`):**
   - `mir_prune_dead_phis` (in `arena: ... end`) removes zero-use synthetic SSA Phi nodes without altering any user instruction, reducing `-O0` self-build machine code from `25.93 MB` to `5.68 MB`.
   - `lir_lower_func` precomputes `vreg_instr_refs`, `phi_def_count`, `phi_use_count`, `phi_def_block`, `phi_def_idx`, and `pred_phi_blocks` in one $O(N+P)$ pass, eliminating the $O(P \cdot (N+P))$ whole-function scans in `try_coalesce_chained_phi` and `try_coalesce_latch_phi`.
3. **Scoped `arena: ... end` scratch blocks & TLSF reclamation (`vec_rt.vri`, `mir_cfg.vri`, `mir_ssa.vri`, `mir/opt/{verifier,verifier_common,escape}.vri`, `lir_liveness.vri`, `lir_interference.vri`, `lir_ra_arena.vri`, `pipeline.vri`, `step_frontend.vri`, `step_backend.vri`):**
   - Added `vec_new_filled_rt` / `vec_new_zeroed_rt` and `ra_arena_destroy`.
   - Wrapped strictly non-escaping scratch phases in Vir `arena: ... end` blocks (`mir_compute_dominators`, `mir_prune_dead_phis`, `mir_block_dominates`, `lir_lower_func` refcount pre-pass, `lirExtendCfgIntervals`, `lir_allocate_registers_linear_scan` sort/assign phase, `lir_verify_func` sweep verifier).
   - Moved `LiveInterval`, `InterferenceGraph`, and `RaArena` headers/slabs from bump-arena `alloc`/`free` to TLSF `vir_alloc`/`vir_free` so per-function frees actually return memory.
   - Reclaimed parser token vector after parsing, MIR block vectors after `lir_lower_program`, pre-RA LIR vectors after regalloc, post-MC LIR vectors after `lir_func_to_mc`, and temporary vectors in `mir/opt/{verifier,verifier_common,escape}.vri`.

## 5. Changes by Component

### `compiler/src/rt/vec_rt.vri`
- change: Added and exported `vec_new_filled_rt(len, init_val)` and `vec_new_zeroed_rt(len)`.
- reason: Eliminates repeated reallocation doubling when initializing fixed-size per-vreg/per-block tables.
- impact: Lower allocator churn and faster table initialization across MIR/LIR passes.

### `compiler/src/ir/mir/mir_cfg.vri` & `compiler/src/ir/mir/mir_ssa.vri`
- change: Wrapped `mir_compute_dominators` in `arena: ... end`, added `mir_prune_dead_phis` (in `arena: ... end`), and freed temporary TLSF vectors (`idoms`, `marks`, `seen`, `worklist`, `vreg_defs`, `has_phi`, `def_blocks`, `defined_vregs`, `pushed`, `stacks`).
- reason: Eliminate per-function leaks and stop dead synthetic SSA Phis from inflating `-O0` LIR by 4.6×.
- impact: Cuts `-O0` code emission from `25.93 MB` to `5.68 MB` without touching any user instruction.

### `compiler/src/ir/mir/opt/{verifier,verifier_common,escape}.vri`
- change: Freed temporary TLSF vectors in `mir_verify_memory_contract`, `mir_block_dominates`, `mir_compute_reachable_blocks`, `mir_opt_build_escaped_vregs`, and `mir_opt_escape_analysis_and_arena_promotion` (including replaced block instruction vectors).
- reason: Each function leaked 15–20+ vectors per pass (`~95k+` vectors across `virc.vri`), pushing `-O1` peak footprint past `4.50 GiB`.
- impact: Reduced `-O1` peak memory footprint to `4.49 GiB` and `-O0` max RSS to `2.88 GiB`.

### `compiler/src/lower/lir_lower.vri`
- change: Replaced $O(P \cdot (N+P))$ whole-function scans in `try_coalesce_chained_phi` and `try_coalesce_latch_phi` with $O(1)$ precomputed ref/phi count checks (`vreg_instr_refs`, `phi_def_count`, `phi_use_count`, `phi_def_block`, `phi_def_idx`, `pred_phi_blocks`); freed `copy_dsts`, `copy_vals`, `copy_done`, `preds_seen`.
- reason: Hardware `sample` proved `lir_lower_func` burned `~120+ s` scanning 4,819 blocks per Phi edge.
- impact: Cut `lir_lower_program` from `>100 s` to seconds at both `-O0` and `-O1`.

### `compiler/src/ir/lir/{lir_liveness,lir_interference,lir_ra_arena,lir_verifier,lir_regalloc_color}.vri`
- change: In-place `touch_interval`, `arena:`-scoped `lirExtendCfgIntervals`, $O(N \log C)$ binary-search call-crossing detection, TLSF `vir_alloc`/`vir_free` for `LiveInterval`/`InterferenceGraph`/`RaArena`, deterministic $O(N \log N)$ iterative Heapsort (`sort_intervals_by_start`), lazy `adj_lists`, $O(1)$ `adj_stamp` IRC neighbor checks + `spill_wl` compaction, `lir_allocate_registers_linear_scan`, and $O(N \log N)$ sweep-line collision verifier in `lir_verify_func`.
- reason: Remove the `n_nodes > 8,000` cubic IRC cliff and quadratic `-O0` graph blowup while keeping `VIRC-SPC-0003` verification mandatory.
- impact: Large-function `-O0` allocation runs in $O(N \log N)$ with verified non-overlapping registers and stack slots; `-O1`..`-O3` IRC scales cleanly beyond 8,000 vregs.

### `compiler/src/pipeline.vri` & `compiler/src/main/driver/pipeline/{step_frontend,step_backend}.vri`
- change: Dispatched `-O0` (non-mutated, non-`@bind(asm)`) to `lir_allocate_registers_linear_scan`; skipped redundant second identical `mir_verify_memory_contract` when `opt_level == 0`; freed parser tokens after parse, MIR vectors after `lir_lower_program`, pre-RA LIR vectors after RA, and post-MC LIR vectors after `lir_func_to_mc`; corrected `cliUiPhaseBegin(10)` timing placement.
- reason: Preserve `@bind(asm)` `-O0..O3` invariance (`FFI-003`) and prevent dead phase IR structures from coexisting in RAM with `MCModule` / Mach-O linking.
- impact: Reclaimed `>1.2 GiB` peak memory across both `-O0` and `-O1`.

### `tests/perf_contract/test_o0_regalloc_scalability.sh` & `run_tests.sh`
- change: Added native bash/awk deterministic large-function scalability gate (`26,604` MIR instrs, 12 loop-carried accumulators, call crossings, `-O0` time `<= 15 s`, RSS `<= 512 MiB`, exact `-O0..-O3` output parity) and registered it in `./run_tests.sh` Group 1.
- reason: Prevent regressions of the `n_nodes > 8,000` cliff in CI and local runs.
- impact: Enforced automatically in `./run_tests.sh 1`.

### `compiler/version.json`, `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`, `bin/virc`, `bin/vir-lsp`
- change: Bumped compiler version to `2026.2.41` (`--bump-internal VIRC-ISS-0109`), synced `virc.vri`, verified `Stage-2 === Stage-3` fixpoint, promoted and ad-hoc codesigned `./bin/virc` and `./bin/vir-lsp`.

## 6. Deviations from Plan

1. **Additional root causes fixed beyond initial `VIRC-PLN-0103` scope:**
   - **Planned:** Two-tier linear scan + `adj_stamp` IRC + `mir_cfg`/`mir_ssa`/`lir_liveness`/`lir_interference` leaks.
   - **Actual:** After the first Stage-1 measurement (`-O0`: `230.36 s`, `25.93 MB` code, `5.51 GiB` peak footprint), live `sample` profiling uncovered two additional high-impact bottlenecks: $O(P \cdot (N+P))$ Phi coalescing in `lir_lower.vri` and unpruned dead SSA Phis in `mir_ssa.vri`, plus TLSF vector leaks in `mir/opt/{verifier,verifier_common,escape}.vri` and inter-phase retention in `pipeline.vri`/`step_backend.vri`. Fixing all of them pulled `-O0` from `230.36 s` -> `110.82 s` and `-O1` from `220.63 s` -> `154.25 s`, meeting every §10 budget.
2. **`arena:` placement adjustment for escaping `alloc()` IR nodes:**
   - **Planned:** Wrap `mir_insert_phi_nodes`, `mir_rename_variables`, and per-function RA call in `arena: ... end`.
   - **Actual:** Because `alloc()` inside `virc` lowers to bump-arena `LIR_RT_ALLOC`, wrapping functions that return bump-allocated `MirBlock`/`MirInstr`/`LirFunc` inside TLSF `Vec`s caused a Stage-1 use-after-reset crash. `arena: ... end` was scoped strictly to non-escaping scratch regions (`mir_compute_dominators`, `mir_prune_dead_phis`, `mir_block_dominates`, `lir_lower_func` pre-pass, `lirExtendCfgIntervals`, `lir_allocate_registers_linear_scan` sort/assign phase, `lir_verify_func` sweep verifier), while `LiveInterval`, `InterferenceGraph`, and `RaArena` were moved to TLSF `vir_alloc`/`vir_free`.

## 7. Verification

### Environment & Pinned Hashes (`macos-arm64`, Apple Silicon, `Darwin 27.2.0`)
- **Baseline (`virc 2026.2.40`):** `./bin/virc` SHA-256 `d7aa239f5abdfdc9af86117bdf2a241535f8f34c44391705a182314d36a474d2`, `compiler/generated/virc.vri` SHA-256 `686cb61c2191ed4f432625ef38c7ae0e447464505c645d04ad771502c94cd84b` (`docs/evidence/acceptance-2026-11-28/o0-regalloc-scalability/baseline-env.txt`).
- **After (`virc 2026.2.41`):** promoted `./bin/virc` SHA-256 `d6392fc88103a301e79975f1d8a0e0b10fdc9698abdba6dfe40aa4c156c0423b`, `compiler/generated/virc.vri` SHA-256 `76847c8a086b07df508a3218a4e235a98fd219339a734780ca2e1129f030336c` (`docs/evidence/acceptance-2026-11-28/o0-regalloc-scalability/after-env.txt`).
- **Self-Host Fixpoint (`Stage-2 === Stage-3` Mach-O `__TEXT,__text`):**
  - Stage-2: `6,323,972` bytes, SHA-256 `5474ad1dbea6158b06fd8c74b6e4d08fbd9e27c3ed349b4f416668fbd71e7f40`
  - Stage-3: `6,323,972` bytes, SHA-256 `5474ad1dbea6158b06fd8c74b6e4d08fbd9e27c3ed349b4f416668fbd71e7f40` (**BIT-EXACT MATCH**)

### Before / After & `-O1` Control Benchmarks (`/usr/bin/time -l`)

| Benchmark | Baseline (`2026.2.40`) | After (`2026.2.41`) | Approved Budget (`VIRC-PLN-0103 §10`) | Status |
|---|---|---|---|---|
| Full self-build: `./bin/virc compiler/generated/virc.vri -O0` | Reported stalled `>18 min`, `9.3–9.5 GiB` RAM (confirmed via `sample` on `n_nodes > 8,000`) | **`110.82 s`** wall, **`3.98 GiB`** peak footprint (`4,272,721,352 B`), **`2.88 GiB`** max RSS (`3,096,559,616 B`), `5,679,684 B` code; `--version` & E2E compile/run (`=> 55`) PASS | `<= 180 s`, footprint `<= 4.50 GiB`, RSS `<= 3.00 GiB` | **PASS** |
| Full self-build control: `./bin/virc compiler/generated/virc.vri -O1` | `464.52 s` wall, `5.45 GiB` peak footprint (`5,848,633,904 B`), `2.23 GiB` max RSS (`2,392,735,744 B`), `6,760,244 B` code | Stage-2: **`154.35 s`** wall, **`4.49 GiB`** footprint (`4,817,080,136 B`), `2.48 GiB` RSS; Stage-3: **`154.25 s`** wall, **`4.49 GiB`** footprint (`4,816,686,920 B`), `3.10 GiB` RSS; **bit-exact `Stage-2 === Stage-3`** | `<= 240 s`, footprint `<= 4.50 GiB`, bit-exact fixpoint | **PASS** |
| `tests/backend_convergence/test_mc_roundtrip.vri -O0` | **STALLED `>120 s`** (killed while RSS `>1.42 GB`; `840/841` CPU samples in `get_edge -> vec_contains_rt`) | **`10.73 s`** wall, **`0.96 GiB`** footprint (`1,032,488,064 B`), `0.97 GiB` RSS; compiled binary **PASS** | `<= 20 s`, footprint `<= 1.50 GiB`, binary PASS | **PASS** |
| `tests/backend_convergence/test_mc_roundtrip.vri -O1` | `20.03 s` wall, `1.29 GB` RSS | **`14.95 s`** wall, **`1.04 GiB`** footprint (`1,117,111,496 B`); compiled binary **PASS** | Control (no regression) | **PASS** |
| Registered large-function `-O0` gate (`tests/perf_contract/test_o0_regalloc_scalability.sh`, `26,604` MIR instrs) | N/A (new gate; triggers `>8,000`-vreg cliff) | **`1.27 s`** wall, **`111 MiB`** max RSS; exact parity `-O0/-O1/-O2/-O3 == 483328` | `-O0 <= 15 s`, RSS `<= 512 MiB`, exact `-O0..-O3` parity | **PASS** |

Raw evidence files retained under `docs/evidence/acceptance-2026-11-28/o0-regalloc-scalability/` (`baseline-env.txt`, `baseline-o1-virc.{out,time}`, `after-env.txt`, `after-o0-virc.{out,time}`, `after-o1-virc.{out,time}`, `after-o1-stage3.{out,time}`, `after-o0-mc-roundtrip.{out,time}`, `after-o1-mc-roundtrip.{out,time}`).

### Tests & Conformance Suites (Promoted `./bin/virc 2026.2.41`)

| Test / Gate | Result | Evidence |
|---|---|---|
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules` |
| `python3 tools/bump_virc_version.py --check` & `python3 tests/test_virc_version_policy.py` | PASS | `PASS: Vir compiler version policy (2026.2.41, internal)` |
| `tests/test_irc_contract.sh` | PASS | `7/7 PASS` (Briggs/George positive+negative, constrained move, spill rewrite, `--mutate-lir=move_biased_only`) |
| `-O0`..`-O3` parity on all 6 `tests/opt_structural/irc_*.vri` | PASS | `24/24 PASS` (`937`, `95`, `250`, `420`, `216`, `55`) |
| `./run_tests.sh 1` (includes `test_irc_contract.sh` + `test_o0_regalloc_scalability.sh`) | PASS | `63/63 PASS (100%)` |
| `./run_tests.sh 3` (includes `-O0` `native compiler project ingestion` on `compiler/src/entry.vri`) | PASS | `117/117 PASS (100%)` |
| `./run_tests.sh 4` | PASS | `244/244 PASS (100%)` |
| `./run_tests.sh 9` | PASS | `91/91 PASS (100%)` |
| `./run_tests.sh 13` | PASS | `58/58 PASS (100%)` |
| `./run_tests.sh 15` (including `FFI-003` `@bind(asm)` `-O0..O3` structural oracle) | PASS | `39/39 PASS (100%)` |
| `./bin/vir-lsp-test` (rebuilt `./bin/vir-lsp` with `./bin/virc 2026.2.41`) | PASS | `121/121 PASS` |
| `./run_tests.sh 27` (memory contracts & `perf-scaling-test`) | PARTIAL (pre-existing unrelated) | `158/168 PASS`; `[PASS-CONTRACT] Performance scaling, arena throughput & native allocation structure` PASS; `148/150` `MEM-*` PASS; 10 failures are pre-existing non-RA issues (`[E3008]` semantic errors on `MEM-BATCH-001` & `MEM-PROMOTE-DEEP-001`, and `tests/language_closure/memory.tsv` unimplemented spec-gap fixtures `LIFETIME-REPLACEMENT-001` & `LIFETIME-SCALAR-001` across `-O0..-O3`). |
| Cross-target compile: `linux-x86_64` (`-O0` & `-O3` on large stress fn + 6 `irc_*`) | PASS (compile-only) | Non-empty ELF binaries produced; runtime execution **UNEXERCISED** on `macos-arm64` host. |
| Cross-target compile: `linux-arm64` (`-O0` & `-O3` on large stress fn + 6 `irc_*`) | PASS (compile-only) | Non-empty ELF binaries produced; runtime execution **UNEXERCISED** on `macos-arm64` host. |
| Cross-target compile: `linux-riscv64` (`-O0` & `-O3`) | PARTIAL (compile-only) | `irc_briggs_positive` & `irc_spill_rewrite_positive` PASS (`-O0` & `-O3`); large >256-spill stress fn hits pre-existing RISC-V MC lowering ceiling (`mc_verify: RISC-V memory offset out of 12-bit range [-2048, 2047]`) identically at `-O0` and `-O3`; runtime execution **UNEXERCISED** on `macos-arm64` host. |
| `windows-x86_64`, `windows-arm64`, `wasm32` | UNEXERCISED | Not executed in this `macos-arm64` host verification run (`wasm32` bypasses native LIR RA). |

## 8. Acceptance Criteria

Mapping 1:1 with `VIRC-ISS-0109 §10`:

- [x] Reproduced and conclusively explained the report with pinned same-input hashes, target, full `-O0`/`-O1` logs, elapsed time, and peak RSS/footprint (`docs/evidence/acceptance-2026-11-28/o0-regalloc-scalability/`).
- [x] Identified dominant phases with live `sample` + `objdump -d` profiling (`99.9%` CPU in `get_edge -> vec_contains_rt` above `8,000` vregs, plus `lir_lower_func` $O(P \cdot (N+P))$ Phi coalescing); proved slow super-linear progress rather than nontermination and retained raw evidence.
- [x] Full self-build (`-O0`: `110.82 s`, `3.98 GiB` footprint, `2.88 GiB` RSS) and deterministic large-function `-O0` regression (`1.27 s`, `111 MiB` RSS) complete well within `VIRC-PLN-0103 §10` budgets; published before/after and `-O1` control measurements (`154.25 s`, `4.49 GiB` footprint).
- [x] Preserved `-O0` semantics and CLI selection; no silent `-O1` upgrade and no arbitrary program/graph size ceilings.
- [x] Registered `tests/perf_contract/test_o0_regalloc_scalability.sh` in `./run_tests.sh` Group 1 (`63/63 PASS`) and verified IRC/coalescing/spill/liveness tests (`tests/test_irc_contract.sh` `7/7`, `irc_*.vri` `24/24` `-O0..-O3` parity, `FFI-003` `39/39`, Group 3 `117/117`).
- [x] Recorded unexercised remote targets and pre-existing limitations explicitly, linked accepted `VIRC-RPT-0123`, and passed all compiler versioning completion gates (`2026.2.41`, `sync_virc.py --check`, `bump_virc_version.py --check`, `test_virc_version_policy.py`, `Stage-2 === Stage-3` bit-exact fixpoint).

## 9. Known Limitations

- Remote runtime execution on `linux-x86_64`, `linux-arm64`, `linux-riscv64`, `windows-x86_64`, and `windows-arm64` was not performed on this `macos-arm64` host (Linux targets were compile-verified only).
- `linux-riscv64` MC lowering has a pre-existing 12-bit signed stack-offset ceiling (`[-2048, 2047]`) affecting functions with `>256` spill slots identically across `-O0` and `-O3` (independent of register allocation).
- Group 27 has 10 pre-existing failures outside `VIRC-ISS-0109` scope (`[E3008]` semantic failures on `MEM-BATCH-001` & `MEM-PROMOTE-DEEP-001`, and `tests/language_closure/memory.tsv` spec-gap fixtures `LIFETIME-REPLACEMENT-001` & `LIFETIME-SCALAR-001`).

## 10. Remaining Work

None within `VIRC-ISS-0109` scope.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0109`
- `VIRC-PLN-0103`
- `VIRC-SPC-0003`
- `VIRC-ISS-0002`
- `VIRC-ISS-0081`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Published accepted verification report for `VIRC-ISS-0109` / `VIRC-PLN-0103` on promoted `./bin/virc 2026.2.41 (self-hosted)` (`READY_FOR_CLOSE`). |
