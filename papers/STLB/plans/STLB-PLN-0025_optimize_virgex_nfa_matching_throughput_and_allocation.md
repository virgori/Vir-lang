---
id: "STLB-PLN-0025"
type: "PLAN"
domain: "STLB"
title: "Optimize Virgex NFA matching throughput and eliminate redundant allocations"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "virgex"
  - "pattern-engine"
  - "thompson-nfa"
  - "performance"
related:
  issues:
    - "STLB-ISS-0037"
  plans: []
  reports:
    - "STLB-RPT-0025"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "virgex"
  - "nfa"
  - "performance"
  - "vps"
---

# STLB-PLN-0025 — Optimize Virgex NFA matching throughput and eliminate redundant allocations

## 1. Objective

Resolve `STLB-ISS-0037` by eliminating the two-orders-of-magnitude performance gap in the Virgex
Pattern Thompson-NFA engine. Specifically:
1. Eliminate per-byte and per-candidate heap allocation in the NFA simulation loop.
2. Deliver a specialized capture-free execution path for `isMatch`, `fullMatch`, and patterns without capture groups, avoiding all 32-slot tag vector allocation and copying.
3. Optimize unanchored searching from a quadratic restart loop ($O(N \cdot M)$ starts) to a single-pass streaming active state simulation.
4. Replace repeated heap vector allocations for active thread lists with preallocated, reusable state buffers swapped per byte transition.
5. Provide high-performance character class lookup (range checks and ASCII fast-paths).
6. Achieve at least a 4x throughput speedup across all Virgex microbenchmarks compared to baseline, bringing every workload well within 50x of Go `regexp`.
7. Add native deterministic scaling regression test coverage under `tests/spec_gap_contract/`.

## 2. Source Issues

- `STLB-ISS-0037` — Virgex NFA matching throughput trails comparable regex engines by two orders of magnitude (P1/S2).

## 3. Scope

### In Scope

- Profile and quantify allocation, tag copy, and state dispatch overhead in `stdlib/vir/pattern/engine.vri`.
- Introduce `nfa_fast_is_match(ref nfa: NfaProgram, text: &string)` and `nfa_fast_fullmatch(ref nfa: NfaProgram, text: &string)`.
- Refactor `nfa_search` to avoid allocating `visited`, `cur_threads`, `next_threads`, and `tags` on every step when `nfa.num_tags == 0`.
- Maintain exact match boundary, submatch extraction, and capture semantics when capture tags are requested.
- Maintain full VPS specification conformance and zero-ReDoS guarantees.
- Author native regression scaling suite `tests/spec_gap_contract/test_virgex_throughput_scaling.vri`.
- Verify cross-language benchmark with 5 runs on macOS ARM64.

### Out of Scope

- DFA pre-compilation (hybrid DFA/NFA) or JIT assembly generation for regexes.
- Non-ASCII Unicode case folding tables (covered by separate Unicode conformance issues).

## 4. Current Architecture

Currently, `stdlib/vir/pattern/engine.vri` executes simulation with significant allocation overhead:
1. Every candidate thread contains `tags: Vec of (int)` initialized with 32 integer elements (`make_empty_tags`).
2. On every `NfaOp.Split`, `_add_thread` allocates a fresh 32-element `Vec` and copies all 32 elements.
3. On every `NfaOp.Save`, another fresh 32-element `Vec` is allocated and copied.
4. On every byte step of `nfa_search`, a new `next_threads = vec_new of (Thread)()` is allocated on the heap, and for every matching thread another 32-element vector is allocated and copied.
5. In unanchored searches (`search_late_hit`, `search_miss`), `nfa_search` iterates `start_pos = 0..text_len`, repeatedly restarting the entire simulation from scratch and reallocating all data structures at each starting position.
6. `nfa_fullmatch` executes the full unanchored `nfa_search` instead of checking only anchor-start to anchor-end in a single direct pass.

## 5. Proposed Architecture

1. **Tag-Free State Simulation**:
   For `isMatch` and `fullMatch` (and patterns where `num_tags == 0`), an active thread is merely an integer state index `int`.
2. **Double-Buffered State Vectors**:
   Allocate two flat integer arrays (`curr_states: ptr`, `next_states: ptr`) of capacity $N$ (where $N$ is state count). Stepping from byte $i$ to $i+1$ simply swaps pointers and resets count to 0, completely eliminating per-byte heap allocations.
3. **Generation-Marked Visited Table**:
   Use a single flat `visited: ptr` array indexed by state ID with a monotonic `step_id` integer stamp. Testing and marking visited takes $O(1)$ without zeroing out arrays between steps.
4. **Single-Pass Unanchored Scanning**:
   In `isMatch`, if `nfa.anchor_start` is false, the engine injects `nfa.start` into the active set at each byte position rather than restarting an outer loop. If `Match` is encountered, matching terminates immediately with `true`.
5. **Optimized Capture-Bearing Search**:
   When submatches are extracted (`num_tags > 0`), allocate only `(num_tags * 2 + 2)` slots rather than 32, and avoid vector instantiation inside hot inner loops.

## 6. Design Decisions

- **Preserve VPS & Pike VM Invariants**:
  Priority-ordered epsilon transitions (`out1` before `out2` on Split) are strictly preserved so leftmost-greedy match semantics remain identical.
- **Zero Allocations in Hot Loop**:
  All scratch buffers (current states, next states, visited stamps) are allocated once at function entry and freed at exit (or allocated on a scratch arena).
- **Graceful Fallback**:
  Full capture extraction continues to produce exact `Match` objects with correct group slices.

## 7. Implementation Plan

1. Benchmark baseline with 5 runs to record official pre-optimization metrics.
2. Implement capture-free fast path in `stdlib/vir/pattern/engine.vri`:
   - `_add_state_fast` for recursive epsilon closure into flat buffers.
   - `nfa_fast_fullmatch` for zero-allocation anchored string matching.
   - `nfa_fast_is_match` for single-pass unanchored existence checking.
3. Optimize `nfa_search` when `num_tags == 0` or when called by `find`/`findAll`.
4. Connect `Pattern.fullMatch`, `Pattern.isMatch`, `virgex.fullMatch`, `virgex.isMatch` to fast-path routines.
5. Run existing test suites (`test_virgex_lexer_parser`, `test_pattern_virgex_regex_equiv`, etc.) to guarantee 100% semantic compatibility.
6. Run 5-run benchmark `benchmarks/virgex-regex/run.sh` to measure speedups against Go/Rust/Python.
7. Author `tests/spec_gap_contract/test_virgex_throughput_scaling.vri`.
8. Document results in `STLB-RPT-0025` and update `STLB-ISS-0037`.

## 8. Compatibility

Public APIs (`virgex.compile`, `pat.fullMatch`, `pat.isMatch`, `pat.search`, `pat.findAll`, etc.) and match semantics remain 100% unchanged.

## 9. Migration

Transparent to all callers. No code migration required.

## 10. Validation Plan

- Verify benchmark medians with `RUNS=5`:
  - `fullmatch_hit`: $\ge 4\times$ speedup, $< 50\times$ Go.
  - `fullmatch_miss`: $\ge 4\times$ speedup, $< 50\times$ Go.
  - `search_late_hit`: $\ge 4\times$ speedup, $< 50\times$ Go.
  - `search_miss`: $\ge 4\times$ speedup, $< 50\times$ Go.
  - `find_all_dense`: $\ge 4\times$ speedup, $< 50\times$ Go.
- Run `tests/spec_gap_contract/test_virgex_throughput_scaling.vri` across `-O0..-O3`.
- Validate all existing pattern/virgex regression suites pass.

## 11. Risks

- *Risk*: Epsilon loops on repetition patterns causing infinite recursion in fast path.
  - *Mitigation*: Mark `visited[st_idx] = step_id` on all epsilon transitions including Splits, preserving Pike VM invariants.

## 12. Rollback Strategy

Revert modifications to `stdlib/vir/pattern/engine.vri`.

## 13. Exit Criteria

- All 5 workloads achieve $\ge 4\times$ improvement from baseline and $< 50\times$ Go ratio.
- 100% checksum match across implementations.
- All existing tests pass.
- Verification report `STLB-RPT-0025` accepted with `READY_FOR_CLOSE`.

## 14. Related Papers

- `STLB-ISS-0037` — Virgex NFA matching throughput trails comparable regex engines by two orders of magnitude.
- `STLB-RPT-0025` — Verified optimization of Virgex NFA matching throughput and allocation.

## 15. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Initial authored plan for Virgex NFA throughput optimization. |
