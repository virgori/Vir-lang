---
id: "VIRC-PLN-0103"
type: "PLAN"
domain: "VIRC"
title: "Scalable O0 linear-scan register allocation, O(1) IRC adjacency queries, and scoped arena/heap reclamation"
status: "COMPLETED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "compiler"
components:
  - "optimization-levels"
  - "pipeline"
  - "liveness"
  - "interference-graph"
  - "register-allocation"
  - "self-host"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0109"
  plans: []
  reports:
    - "VIRC-RPT-0123"
supersedes: null
superseded_by: null
tags:
  - "o0"
  - "compile-time"
  - "memory"
  - "regalloc"
  - "linear-scan"
  - "scalability"
---

# VIRC-PLN-0103 — Scalable O0 linear-scan register allocation, O(1) IRC adjacency queries, and scoped arena/heap reclamation

## 1. Objective

Eliminate the severe `-O0` compile-time stalls and multi-gigabyte memory blowups on large native functions and full compiler self-builds (`VIRC-ISS-0109`) while preserving strict `-O0` unoptimized semantics, full post-RA verifier invariants (`VIRC-SPC-0003`), George–Appel IRC contract compliance at `-O1`..`-O3` (`VIRC-ISS-0002`), and zero arbitrary hard-coded limits on program or graph size.

## 2. Source Issues

- `VIRC-ISS-0109` — O0 compiler self build reports register allocation stalls and excessive memory use.
- Related contract: `VIRC-ISS-0002` — Production George–Appel IRC contract (`tests/test_irc_contract.sh`).

## 3. Scope

### In Scope
- **Phase 1 — Measured root-cause profiling (Completed before implementation):**
  - Pinned same-input baseline on `HEAD 1e3ffa9253050f5cee993573e78e7bd774c392d2`, `./bin/virc 2026.2.40` (`SHA-256: d7aa239f...`), `compiler/generated/virc.vri` (`SHA-256: 686cb61c...`), `macos-arm64`:
    - Frontend + semantic (`--check`): `13.72 s`, `1.64 GB` max RSS.
    - `--dump-mir -O0`: `30.32 s`, `2.91 GB` max RSS (`4.12 GB` peak footprint); top functions `lir_func_to_mc_arm64` (`23,133` MIR instrs / `4,819` blocks) and `lir_func_to_mc_x86_64` (`20,356` MIR instrs / `4,147` blocks).
    - `--dump-mir -O1`: `89.21 s`, `2.88 GB` max RSS (`4.07 GB` peak footprint); `3,367` funcs, `186,375` blocks, `715,305` MIR instrs (`lir_func_to_mc_arm64`: `19,209` instrs).
    - Full `-O1` baseline control (`compiler/generated/virc.vri -O1`): **`464.52 s` wall (`326.82 s` user CPU), `2.23 GiB` max RSS, `5.45 GiB` peak memory footprint**, `6,760,244` bytes code.
    - Controlled `-O0` vs `-O1` on `tests/backend_convergence/test_mc_roundtrip.vri` (`print_mc_inst`: `11,001` instrs O0 vs `9,491` instrs O1): `-O1` finished in `20.03 s` (`1.29 GB` RSS); `-O0` stalled `>120 s` (`>1.42 GB` climbing) with macOS `sample` + `objdump -d` proving **99.9% CPU (`840/841` samples)** inside `lir_allocate_registers_color -> lir_irc_round -> irc_check_briggs/irc_check_george/irc_combine -> get_edge -> vec_contains_rt -> vec_get_rt`.
    - Root causes confirmed:
      1. `lir_interference.vri:173` disables `bit_matrix` when `total_words > 1,000,000` (`n_nodes > 8,000`), degrading `get_edge` to $O(\text{deg})$ linear scan `vec_contains_rt` inside $O(M \cdot D^2)$ Briggs/George/Combine loops (affecting both `-O0` and huge `-O1` functions).
      2. `-O0` builds $O(V^2)$ pairwise interference graphs and runs up to 3 rounds of `lir_spill_rewrite` + IRC graph coloring on unoptimized 20,000+ instruction functions, causing multi-gigabyte `adj_lists` growth and multi-round vreg multiplication.
      3. `mir_cfg.vri`, `mir_ssa.vri`, `lir_lower.vri`, `lir_liveness.vri`, `lir_interference.vri`, and `pipeline.vri` leak per-function temporary `Vec`s, `LiveInterval` structs, `InterferenceGraph` headers, and bump-arena return tuples across all 3,367 functions.
- **Phase 2 — Core scalability & memory-reclamation changes:**
  - `compiler/src/rt/vec_rt.vri`: add `vec_new_zeroed_rt` and `vec_new_filled_rt` to eliminate repeated growth doubling for fixed-size scratch tables/bitsets.
  - `compiler/src/ir/lir/lir_ra_arena.vri`: add `ra_arena_destroy` to reclaim block-arena buffers cleanly.
  - `compiler/src/ir/mir/mir_cfg.vri`, `compiler/src/ir/mir/mir_ssa.vri`, `compiler/src/lower/lir_lower.vri`: wrap per-function scratch scopes in `arena: ... end` blocks and explicitly free temporary TLSF `Vec`s (`idoms`, `marks`, `seen`, `defined_vregs`, `def_blocks`, `has_phi`, `vreg_defs`, `worklist`, `pushed`, `stacks`, `preds_seen`, `copy_*`).
  - `compiler/src/ir/lir/lir_liveness.vri`: mutate `LiveInterval` in place in `touch_interval` (zero allocations per operand), replace $O(N \cdot C)$ call-crossing nested loop with $O(N \log C)$ binary search, use `vec_new_zeroed_rt` in `bitset_new`, wrap `lirExtendCfgIntervals` in `arena: ... end`, and add `lir_free_intervals`.
  - `compiler/src/ir/lir/lir_interference.vri`: replace Lomuto quicksort in `sort_intervals_by_start` with guaranteed worst-case $O(N \log N)$ / $O(1)$-stack Heapsort (exported for Linear Scan and Verifier), lazily allocate `adj_lists` only for active nodes, scan shorter adjacency list in `get_edge` fallback, and free `ig` header in `ig_free`.
  - `compiler/src/ir/lir/lir_regalloc_color.vri`:
    - Implement production $O(N \log N + I)$ / $O(N)$-memory `lir_allocate_registers_linear_scan` for `-O0` (using CFG-sound liveness, target descriptor palettes `target_desc_k` / `target_desc_color_to_phys`, $O(\log S)$ binary min-heap expired stack-slot reuse for strictly disjoint `end < start` intervals, single-pass `lir_rewrite_instr` with redundant `Mov` -> `Nop` cleanup, and mandatory post-RA verification).
    - Upgrade George–Appel IRC (`-O1`..`-O3`) with an $O(N)$ reusable `adj_stamp` array so `irc_check_briggs`, `irc_check_george`, and `irc_combine` execute in $O(\text{deg}(u) + \text{deg}(v))$ even when `bit_matrix == 0`; compact `spill_wl` in-place during `Select Spill` to avoid $O(N^2)$ full-table scans; wrap scratch work in `arena: ... end` and call `lir_free_intervals`.
  - `compiler/src/ir/lir/lir_verifier.vri`: retain all 5 verifier checks unconditionally (`VIRC-SPC-0003`) and add an exact $O(N \log N)$ sweep-line interval verification pass when `ig == 0` confirming zero physical-register collisions and zero stack-slot collisions among overlapping live intervals.
  - `compiler/src/pipeline.vri`: wrap per-function MIR CFG/SSA and LIR register-allocation loops in `arena: ... end` blocks, dispatch `-O0` (when `g_lir_regalloc_mutate_mode == 0`) to `lir_allocate_registers_linear_scan`, keep `-O1`..`-O3` on `lir_allocate_registers_color`, and call `lir_free_intervals`.
- **Phase 3 — Regression registration, self-host fixpoint, and versioning:**
  - Add a deterministic large-function `-O0` scalability regression (`>8,500` live virtual registers crossing the historical cliff, verifying `-O0`..`-O3` behavioral parity and time/RSS budget) registered in `./run_tests.sh`.
  - Verify `tests/test_irc_contract.sh` (`7/7 PASS`) plus `-O0`..`-O3` parity on all 6 IRC structural fixtures.
  - Bump compiler version (`2026.2.40` -> `2026.2.41` via `tools/bump_virc_version.py --official-baseline 2026.2`), achieve bit-exact `Stage-2 === Stage-3` fixpoint, verify both full `-O0` and `-O1` self-builds meet the approved budgets below, promote `./bin/virc`, and publish accepted `VIRC-RPT`.

### Out of Scope
- Changing `-O0` CLI flag semantics or enabling MIR/LIR optimizations at `-O0`.
- Removing or weakening George–Appel IRC at `-O1`..`-O3`.
- Rewriting unrelated frontend/semantic/MC passes.

## 4. Current Architecture

At `-O0`, `pipeline.vri` skips optional MIR and pre/post-RA LIR optimizations (`opt_level >= 1`), but passes unoptimized LIR directly into `lir_allocate_registers_color`, which builds a full pairwise interference graph (`build_interference_graph`) and executes up to 3 full rounds of George–Appel IRC + `lir_spill_rewrite`. Once a function exceeds ~8,000 vregs, `bit_matrix` is omitted and `get_edge` degrades to linear scan `vec_contains_rt`, causing cubic blowup in Briggs/George/Combine alongside gigabytes of quadratic `adj_lists` storage and leaked MIR/LIR/bump-arena temporaries.

## 5. Proposed Architecture

1. **Two-tier target-aware register allocation:**
   - **`-O0` (`opt_level == 0`, default non-mutation mode):** `lir_allocate_registers_linear_scan` — strictly $O(N \log N + I)$ time and $O(N)$ memory, zero pairwise interference graph, exact CFG-sound intervals, binary min-heap stack-slot reuse (`end_u < start_v`), and mandatory $O(N \log N)$ sweep-line post-RA verification in `lir_verify_func`.
   - **`-O1`..`-O3` (and `--mutate-lir=*`):** `lir_allocate_registers_color` (George–Appel IRC) — preserved in full with $O(1)$ `adj_stamp` neighbor membership queries when `bit_matrix == 0` and in-place `spill_wl` compaction so large functions scale cleanly at all optimization levels.
2. **Scoped `arena: ... end` + explicit TLSF reclamation:**
   - Per-function MIR CFG/SSA and LIR RA passes wrap ephemeral bump-arena allocations (return tuples, scratch strings) in `arena: ... end` blocks for $O(1)$ watermark reset, while explicitly freeing all temporary TLSF `Vec` and struct allocations.

## 6. Design Decisions

### Decision 1 — Linear scan at `-O0` + $O(1)$ stamp-accelerated IRC at `-O1`..`-O3`
**Decision:** Use $O(N \log N)$ Linear Scan at `-O0` and retain full George–Appel IRC (upgraded with `adj_stamp` + `spill_wl` compaction) at `-O1`..`-O3`.
**Rationale:** Matches industry-standard compiler design (LLVM Fast/LinearScan at `-O0`, Greedy/IRC at `-O1+`); preserves `-O0` fast compile times and unoptimized semantics without running any MIR/LIR optimizer passes, while eliminating the `n_nodes > 8,000` cubic cliff for both `-O0` and `-O1`..`-O3`.
**Alternatives considered:** Only fixing `get_edge` in IRC while keeping 3-round $O(V^2)$ interference graphs at `-O0` (still allocates hundreds of MB to multi-GB of quadratic `adj_lists` on 23,000-instruction unoptimized functions); silently enabling MIR DCE at `-O0` (violates `VIRC-ISS-0109` AC #4).
**Trade-offs:** `-O0` code emits more spills than `-O1` IRC (expected for unoptimized `-O0` debug builds), mitigated by expired stack-slot reuse keeping stack frames compact.

### Decision 2 — Keep mandatory post-RA verification at `-O0` via $O(N \log N)$ sweep-line verifier
**Decision:** Extend `lir_verify_func` with an $O(N \log N)$ active-interval sweep check when `ig == 0`.
**Rationale:** Honors `VIRC-SPC-0003` ("No optimization may relax a verifier invariant") by mathematically proving zero physical-register collisions and zero stack-slot collisions without building an $O(V^2)$ interference graph.

## 7. Implementation Plan

- **Phase 1 (Runtime & MIR/LIR memory hygiene):** `vec_rt.vri`, `lir_ra_arena.vri`, `mir_cfg.vri`, `mir_ssa.vri`, `lir_lower.vri`, `lir_liveness.vri`.
- **Phase 2 (Interference, Linear Scan, IRC `adj_stamp`, Verifier, Pipeline):** `lir_interference.vri`, `lir_verifier.vri`, `lir_regalloc_color.vri`, `pipeline.vri`.
- **Phase 3 (Sync, Bootstrap, Benchmarks, Regression Registration):** `tools/sync_virc.py`, `tools/bump_virc_version.py`, Stage-1/2/3 self-host fixpoint, `-O0` & `-O1` self-build benchmarks, large-function regression in `tests/perf_contract/` registered in `./run_tests.sh`.

## 8. Compatibility

- Preserves `-O0`..`-O3` CLI semantics, ABI calling conventions, callee-saved register palettes (`target_desc_*`), and 16-byte stack alignment across ARM64, x86_64, and RISC-V 64.
- Preserves all George–Appel IRC coalescing and mutation-control contracts (`tests/test_irc_contract.sh`) at `-O1`..`-O3`.

## 9. Migration

No user migration required.

## 10. Validation Plan

### Approved Performance Budgets

All benchmark budgets are measured on `macos-arm64` (`Apple Silicon`) with `/usr/bin/time -l` on pinned identical inputs:

| Benchmark | Approved Wall-Time Budget | Approved Memory Budget | Correctness Gate |
|---|---|---|---|
| Full self-build: `./bin/virc compiler/generated/virc.vri -O0` | `<= 180 s` (vs stalled `>18 min` baseline) | Peak footprint `<= 4.5 GiB` / max RSS `<= 3.0 GiB` (vs `9.3–9.5 GiB` baseline) | Emitted `-O0` binary runs `--version` & compiles/executes Vir test |
| Full self-build control: `./bin/virc compiler/generated/virc.vri -O1` | `<= 240 s` (vs `464.52 s` baseline) | Peak footprint `<= 4.5 GiB` (vs `5.45 GiB` baseline) | Bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT` SHA-256 |
| `tests/backend_convergence/test_mc_roundtrip.vri -O0` | `<= 20 s` (vs stalled `>120 s` baseline) | Peak footprint `<= 1.5 GiB` | Compiled binary executes and passes all assertions |
| Deterministic large-function regression (`>8,500` live vregs, `-O0`..`-O3`) | `-O0 <= 15 s` | `-O0` max RSS `<= 512 MiB` | Exact identical stdout/checksum across `-O0`, `-O1`, `-O2`, `-O3`; registered in `./run_tests.sh` |

Additional mandatory suites:
- `./run_tests.sh 1` (including `tests/test_irc_contract.sh` `7/7 PASS` and new scalability regression)
- `-O0`..`-O3` behavioral parity on all 6 `tests/opt_structural/irc_*.vri` fixtures
- `./run_tests.sh 27` (memory contracts & `perf-scaling-test`)
- `./run_tests.sh 3`, `4`, `9`, `13`, `15` (including `-O0` `native compiler project ingestion` on `compiler/src/entry.vri`!)
- `python3 tools/sync_virc.py --check`, `python3 tools/bump_virc_version.py --check`, `python3 tests/test_virc_version_policy.py`
- Cross-target compile verification (`linux-x86_64`, `linux-arm64`, `linux-riscv64`) at `-O0` and `-O3` (recording unexecuted remote targets honestly).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Expired stack-slot reuse aliasing src & dst in same LIR instruction | Low | High | Strictly recycle slot only when `end_u < start_v` (strict `<`), verified by `lir_verify_func` |
| `arena:` block resetting an escaping bump-arena value | Low | High | Only wrap audited blocks whose outputs live strictly on TLSF (`MirFunc`/`LirFunc`/`Vec`), verified by full Stage-2/3 fixpoint and memory contracts |
| Regressing IRC coalescing at `-O1`..`-O3` | Low | High | Keep IRC algorithm intact; verify `tests/test_irc_contract.sh` (`7/7`) and `O0..O3` parity |

## 12. Rollback Strategy

Revert the touched files in `compiler/src/{rt/vec_rt,ir/mir/mir_cfg,ir/mir/mir_ssa,lower/lir_lower,ir/lir/*,pipeline}.vri`, resync `compiler/generated/virc.vri`, and keep `bin/virc 2026.2.40`.

## 13. Exit Criteria

- All 4 benchmark budgets in §10 pass with retained before/after & `-O1` control evidence.
- Deterministic large-function `-O0` scalability regression is registered in `./run_tests.sh` and passes.
- `tests/test_irc_contract.sh` (`7/7`) and `-O0`..`-O3` parity pass across IRC/spill/liveness suites.
- Self-host `Stage-2 === Stage-3` bit-exact fixpoint succeeds on `virc 2026.2.41`, version policy checks pass, accepted `VIRC-RPT` is published, and `./paper validate` exits `0`.

## 14. Related Papers

- `VIRC-ISS-0109`
- `VIRC-ISS-0002`
- `VIRC-SPC-0003`
- `VIRC-RPT-0123`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Created and approved plan from measured `-O0`/`-O1` baselines and live hardware `sample` proof (`99.9%` CPU in `get_edge -> vec_contains_rt`); established concrete time/memory budgets and two-tier RA + `arena:`/TLSF reclamation architecture. |
| 2026-11-28 | Completed implementation (including dead-Phi pruning, $O(N+P)$ LIR Phi coalescing, and MIR verifier/escape TLSF leak fixes), verified all §10 budgets and `Stage-2 === Stage-3` bit-exact fixpoint on `./bin/virc 2026.2.41`, published accepted `VIRC-RPT-0123`, and marked plan `COMPLETED`. |
| 2026-11-28 | Linked VIRC-RPT-0123 |
