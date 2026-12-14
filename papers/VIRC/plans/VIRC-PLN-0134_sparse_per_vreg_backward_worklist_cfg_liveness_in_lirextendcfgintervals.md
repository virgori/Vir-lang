---
id: "VIRC-PLN-0134"
type: "PLAN"
domain: "VIRC"
title: "Sparse per-vreg backward worklist CFG liveness in lirExtendCfgIntervals"
status: "COMPLETED"
created: "2026-12-15"
updated: "2026-12-15"
owners:
  - "compiler"
components:
  - "lir"
  - "liveness"
related:
  issues:
    - "VIRC-ISS-0144"
  plans: []
  reports:
    - "VIRC-RPT-0161"
supersedes: null
superseded_by: null
tags:
  - "lir"
  - "liveness"
  - "performance"
  - "memory"
---

# VIRC-PLN-0134 — Sparse per-vreg backward worklist CFG liveness in lirExtendCfgIntervals

## 1. Objective

Replace the `O(B * ceil(V / 64))` dense per-block bitset allocation and dataflow sweeps in `lirExtendCfgIntervals` (`compiler/src/ir/lir/lir_liveness.vri`) with an exact sparse per-vreg backward epoch-marked worklist solver whose work and scratch memory scale with actual block uses, definitions, CFG edges, and true live ranges — while preserving 100% identical interval endpoints, call-crossing flags, diagnostics, and emitted native machine code.

## 2. Source Issues

- `VIRC-ISS-0144`

## 3. Scope

### In Scope
- Replace dense `useSet`/`defSet`/`liveIn`/`liveOut` bitsets in `lirExtendCfgIntervals` (`compiler/src/ir/lir/lir_liveness.vri`) with:
  1. Single O(B + I + E) pass recording deduplicated per-vreg upward-exposed use blocks (`useHead`/`useBlocks`/`useNext`), per-vreg def blocks (`defHead`/`defBlocks`/`defNext`), deduplicated CFG predecessor lists (`predHead`/`predFrom`/`predNext`), and precomputed `blockEnds`.
  2. Exact per-vreg backward worklist propagation over `preds` using O(B) epoch-stamped arrays (`inMark`, `outMark`, `defMark`) and a reused O(B) `workStack` (zero per-block bitset matrices, zero clearing between vregs).
- Remove unused private `bitset_*` helpers in `lir_liveness.vri`.
- Expose deterministic work and scratch-byte counters (`lirLivenessLastWork`, `lirLivenessLastScratchBytes`) for regression gates.
- Add native regression probe `compiler/tests/lirCfgLivenessProbe.vri` and register it in `tests/perf_contract/test_hotspots.sh` (`./run_tests.sh perf-hotspots`).

### Out of Scope
- Changing register allocation heuristics, call-crossing rules, or non-liveness LIR lowering passes.

## 4. Current Architecture

`lirExtendCfgIntervals` allocates four dense bitsets per block (`use`, `def`, `liveIn`, `liveOut`) of width `ceil(V / 64)` words (`32 * B * W` bytes) and sweeps all `B * W` words on every fixed-point iteration plus a final `B * W` interval-extension scan. On a 2,400-group sparse-use serial-diamond CFG (`B = 4,801`, `V = 4,801`), this allocates `11.68 MB` of bitsets and takes `20.46 ms` (growing ~4× per doubling).

## 5. Proposed Architecture

1. **Exact Per-VReg Backward Liveness Invariant:**
   - `v ∈ liveIn[b]` iff there exists a CFG path `b = b_0 → ... → b_k` (`k >= 0`) with `v ∈ use[b_k]` and `v ∉ def[b_j]` for all `0 <= j < k`.
   - `v ∈ liveOut[b]` iff some successor `s` of `b` has `v ∈ liveIn[s]`.
2. **O(V + B + I + E) Sparse Structures inside `arena:`:**
   - Per-vreg singly-linked block pools (`useHead[V]`, `defHead[V]` + `useBlocks`/`useNext`/`defBlocks`/`defNext`) deduplicated per block via `useSeen[V]` / `defSeen[V]` stamped with `bi + 1`.
   - CFG predecessor pool (`predHead[B]` + `predFrom`/`predNext`) deduplicated per block via `inMark[target] == bi + 1`.
   - Reused O(B) epoch-marked arrays (`inMark`, `outMark`, `defMark` with `epoch = blockCount + 1 + v`) and `workStack[B]`.
   - Vregs with no upward-exposed uses (`useHead[v] == 0`) are skipped in O(1), touching zero CFG edges.
   - All scratch vectors live inside `lirExtendCfgIntervals`'s `arena:` and reclaim in O(1) on exit.

## 6. Design Decisions

- **Per-vreg backward worklist vs sparse sorted-set per-block bitsets:** Per-vreg backward DFS uses strictly `O(B)` fixed propagation state regardless of `V`, needs zero set unions/differences, skips dead/block-local vregs in O(1), and handles both sparse and dense live sets cleanly without per-block dynamic set reallocations.
- **Reusing `inMark` for edge deduplication:** Stamping `bi + 1` (`1..B`) during CFG build and `blockCount + 1 + v` (`B+1..B+V`) during per-vreg propagation avoids allocating an extra array and guarantees zero duplicate predecessor edges (even for large `JumpTable`s).

## 7. Implementation Plan

1. Implement the sparse per-vreg backward worklist solver and deterministic work/scratch-byte counters in `compiler/src/ir/lir/lir_liveness.vri`.
2. Bump internal compiler version in `compiler/src/main/driver/config.vri` (`2026.2.75`) and synchronize `compiler/generated/virc.vri`.
3. Add `compiler/tests/lirCfgLivenessProbe.vri` covering:
   - Independent reference bitset fixed-point oracle comparing exact `(start_pos, end_pos, crosses_call)` across sparse live sets, dense live sets, joins, loops, self-loops, back edges, non-layout CFG order, `Select`, `JumpTable`, and `TailCall`.
   - Three-size (600/1,200/2,400) sparse-use (`distinct`) and `reuse` linear work and scratch-byte gates (`2 * mid <= 5 * small` & `2 * large <= 5 * mid`).
   Register it in `tests/perf_contract/test_hotspots.sh` (`./run_tests.sh perf-hotspots`).
4. Verify 3-stage bit-exact self-host bootstrap (`Stage 2 == Stage 3`, `-j 8` and `-j 1`), serial 3-size O0/O1 branch-heavy parity (`stdout` and exact Mach-O `__TEXT,__text` SHA-256 vs `2026.2.74`), rebuild `vir-lsp` & `viron`, and run full verification suites (`perf-hotspots`, `memory_contract -O2`, `module-resolver-test`, Groups 30/10/9/22, `lsp-completion`, `vir-stdlib-check`, `viron-web`, syntax/sync/pass-check).
5. Close `VIRC-ISS-0144` with `VIRC-RPT-0161` and 1 dedicated local git commit.

## 8. Compatibility

100% backward compatible. Interval endpoints, call-crossing flags, allocator inputs, diagnostics, and emitted machine code are bit-exact identical.

## 9. Migration

None required.

## 10. Validation Plan

- Registered regression probe `compiler/tests/lirCfgLivenessProbe.vri` via `./run_tests.sh perf-hotspots` (independent oracle parity + 3-size linear work & scratch-byte gates).
- Serial 3-size O0 and O1 branch-heavy verification (600/1,200/2,400) comparing exact stdout, exact Mach-O `__TEXT,__text` SHA-256, compile time, CPU, and peak RSS against `virc 2026.2.74`.
- 3-stage bit-exact self-host bootstrap + full compiler/memory/LSP/stdlib/Viron suites.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Subtle discrepancy on self-loops, non-layout joins, or def-after-use in same instruction | Low | High | Verify every case directly against an independent dense bitset fixed-point oracle inside `lirCfgLivenessProbe.vri` plus exact `__TEXT,__text` parity on O0/O1 fixtures and 3-stage self-host bootstrap. |

## 12. Rollback Strategy

Revert `compiler/src/ir/lir/lir_liveness.vri` and `compiler/tests/lirCfgLivenessProbe.vri` in isolation.

## 13. Exit Criteria

- [x] Registered deterministic work & scratch-storage gate at 600, 1,200, and 2,400 groups passing for both `distinct` and `reuse` controls in `./run_tests.sh perf-hotspots`.
- [x] Exact interval endpoint and call-crossing parity verified against independent dense fixed-point oracle across sparse, dense, join, loop, back-edge, and non-layout CFG cases.
- [x] Exact stdout and Mach-O `__TEXT,__text` parity verified at O0 and O1 across 600/1,200/2,400 groups with recorded isolated and end-to-end time, CPU, and peak RSS.
- [x] 3-stage bit-exact bootstrap, full verification suites, `./paper validate`, and closure report accepted; 1 dedicated git commit created.

## 14. Related Papers

- `VIRC-ISS-0144`
- `VIRC-RPT-0161`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-15 | Created and approved plan for `VIRC-ISS-0144`. |
| 2026-12-15 | Marked `COMPLETED` with accepted closure report `VIRC-RPT-0161` (`virc 2026.2.75`). |
| 2026-12-15 | Linked VIRC-RPT-0161 |
