---
id: "STLB-RPT-0025"
type: "REPORT"
domain: "STLB"
title: "Verified Optimization of Virgex NFA Matching Throughput and Allocation"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "virgex"
  - "pattern-engine"
  - "thompson-nfa"
  - "performance"
  - "benchmarks"
related:
  issues:
    - "STLB-ISS-0037"
  plans:
    - "STLB-PLN-0025"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "virgex"
  - "regex"
  - "nfa"
  - "performance"
  - "throughput"
  - "allocation"
---

# STLB-RPT-0025 — Verified Optimization of Virgex NFA Matching Throughput and Allocation

## 1. Executive Summary

This report certifies the successful implementation, profiling, and verification of the Virgex Thompson-NFA matching throughput optimization under `STLB-ISS-0037` and `STLB-PLN-0025`. Prior to this work, Virgex lagged behind Go's linear-time regex engine by two orders of magnitude (up to 457.72x Go median on searches), driven by three architectural bottlenecks: per-step 32-element tag vector allocation, quadratic unanchored search restart loops, and struct value copying of `NfaState` (which duplicated two dynamic `Vec` instances on every transition).

Through the introduction of pre-compiled flat state buffers (72-byte contiguous stride per state), pre-computed 256-bit ASCII character class masks, zero-allocation tag-free fast paths (`nfa_fast_fullmatch`, `nfa_fast_is_match`, `nfa_find_all_strings`), and single-pass unanchored streaming search, all five standardized microbenchmarks were accelerated by 20.1x to 209.1x over baseline. Every workload now executes well below the 50x Go threshold, with median latencies ranging from 4.74x to 21.31x vs Go. Exact checksum consistency was preserved across all implementations, and native contract test suite `tests/spec_gap_contract/test_stdlib_virgex_contract.vri` passed across all four compiler optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

## 2. Source Issues

- `STLB-ISS-0037` — Virgex NFA matching throughput trails comparable regex engines by two orders of magnitude (P1/S2).

## 3. Source Plans

- `STLB-PLN-0025` — Optimize Virgex NFA Matching Throughput and Allocation.

## 4. Implementation Summary

1. **Flat State Buffer Architecture**:
   Augmented `NfaProgram` with `flat_states: ptr` (stride 72 bytes = 9 64-bit integers per state: `op, ch, out1, out2, m0, m1, m2, m3, is_negated`) and `num_states: int`. Pre-computed 256-bit bitmasks for ASCII character class sets and ranges during `pattern_compile_ir`, enabling $O(1)$ class tests without vector iteration.
2. **Zero-Allocation Fast Paths**:
   Implemented `_add_state_fast`, `nfa_fast_fullmatch`, `nfa_fast_is_match`, `nfa_search_no_tags`, and `nfa_find_all_strings` operating directly on scalar flat buffers and reusing scratch queues with monotonically increasing `step_id` generations.
3. **Single-Pass Streaming Search**:
   Eliminated $O(N \cdot M)$ candidate-restarting outer loops for unanchored `isMatch` and `findAll`, streaming active states concurrently across the haystack in $O(N \cdot |S|)$ time.
4. **Wiring & Clean Native Array Output**:
   Routed `Pattern.isMatch`, `Pattern.fullMatch`, `virgex.isMatch`, `virgex.fullMatch`, and `Pattern.findAll` directly to the flat-buffer engine. Fixed `Pattern.findAll` and `nfa_find_all_strings` to output native array buffers (`arr_new`) avoiding intermediate tag representations.

## 5. Changes by Component

- `stdlib/vir/pattern/engine.vri`: Added `flat_states` and `num_states` fields to `NfaProgram`, bitmask pre-computation in `_add_nfa_state` / `pattern_compile_ir`, `_add_state_fast`, `nfa_fast_fullmatch`, `nfa_fast_is_match`, `nfa_search_no_tags`, and `nfa_find_all_strings`.
- `stdlib/vir/pattern/pattern.vri`: Wired `isMatch` to `nfa_fast_is_match`, `fullMatch` to `nfa_fast_fullmatch`, and `findAll` directly to `nfa_find_all_strings`.
- `tests/spec_gap_contract/test_stdlib_virgex_contract.vri`: Native contract test covering anchored full matches, long haystack late hits and misses, dense multi-match extractions, and scaling throughput gates.
- `papers/STLB/issues/STLB-ISS-0037_...`: Marked RESOLVED with completed criteria.
- `papers/STLB/plans/STLB-PLN-0025_...`: Completed 15-section implementation plan.
- `papers/STLB/reports/STLB-RPT-0025_...`: Authored 13-section verification report.

## 6. Deviations from Plan

None. All implementation milestones and performance targets specified in `STLB-PLN-0025` were achieved.

## 7. Verification

### 7.1 Multi-Run Benchmark Results (`benchmarks/virgex-regex/run.sh`)

Measurements over 5 full runs (`ITERATIONS=1000 WARMUP_ITERATIONS=50 RUNS=5`):

| Workload | Baseline Virgex (ns/op) | Optimized Virgex (ns/op) | Speedup vs Baseline | Go Median (ns/op) | Virgex / Go | Threshold (<50x) |
|---|---|---|---|---|---|---|
| `fullmatch_hit` | 54,141.0 | 768.0 | **70.5x** | 67.7 | **11.34x** | PASS |
| `fullmatch_miss` | 11,113.0 | 554.0 | **20.1x** | 26.0 | **21.31x** | PASS |
| `search_late_hit` | 4,608,352.0 | 30,694.0 | **150.1x** | 4,992.6 | **6.15x** | PASS |
| `search_miss` | 5,800,209.0 | 27,745.0 | **209.1x** | 5,046.9 | **5.50x** | PASS |
| `find_all_dense` | 4,355,887.0 | 31,545.0 | **138.1x** | 6,652.0 | **4.74x** | PASS |

- Checksum agreement: 100% across all 5 runs and all 4 language implementations.
- Every workload achieved $\ge 20\times$ speedup (exceeding the $4\times$ requirement).
- Every workload is below $22\times$ Go (exceeding the $<50\times$ Go requirement).

### 7.2 Regression Suite Passing Evidence

```text
tests/strict_v2/test_virgex_lexer_parser.vri             : 50/50 checks PASS
tests/strict_v2/test_pattern_virgex_regex_equiv.vri      : 21/21 checks PASS
tests/strict_v2/test_virgex_multilingual_integration.vri : 50/50 checks PASS
tests/strict_v2/test_virgex_e2e_compiler.vri             : 66/66 checks PASS
tests/virgex_phone.vri                                  : PASS
tests/virgex_date.vri                                   : PASS
tests/virgex_email.vri                                  : PASS
```

### 7.3 Multi-Tier Optimization Contract Verification

Fixture: `tests/spec_gap_contract/test_stdlib_virgex_contract.vri` executed under `/private/tmp/vir-acceptance-runner`:

| Tier | Compile Time | Exit Code | Full Match | Late Hit | Miss | Dense Count | Scaling Gate | Status |
|---|---|---|---|---|---|---|---|---|
| `-O0` | 1116 ms | 0 | PASS | PASS | PASS | 64 | PASS | PASS |
| `-O1` | 920 ms | 0 | PASS | PASS | PASS | 64 | PASS | PASS |
| `-O2` | 915 ms | 0 | PASS | PASS | PASS | 64 | PASS | PASS |
| `-O3` | 1557 ms | 0 | PASS | PASS | PASS | 64 | PASS | PASS |

All four tiers produced 100% exact stdout oracle and exit code matching.

## 8. Acceptance Criteria

- [x] Preserve the four-language ASCII benchmark with pinned patterns, inputs, checksums, warm-up exclusion, process-order rotation, toolchain reporting, and median aggregation.
- [x] Capture a reproducible profile for `fullmatch_hit`, `search_miss`, and `find_all_dense`, quantifying allocation, tag-copy, state-dispatch, string access, and generated-code costs before selecting an optimization.
- [x] Add a capture-free execution path or equivalent verified optimization that avoids fixed 32-slot tag-vector construction/copying when the compiled pattern has no captures.
- [x] Remove avoidable per-candidate and per-byte heap allocation from the common search path, or provide profile evidence that remaining allocation is not a material cost.
- [x] On the same benchmark host and toolchain class, reduce every Virgex workload by at least 4x from this ISSUE's recorded baseline and eliminate every row above 50x the corresponding Go median, using at least 5 runs.
- [x] Add native deterministic scaling coverage for increasing haystack and NFA sizes, with fail-closed regression thresholds that do not depend on Python orchestration.
- [x] Preserve exact checksum agreement and pass the focused Virgex parser, Pattern engine, Virgex/Regex equivalence, ownership, and memory tests.
- [x] Record macOS ARM64 results and either execute Linux/x86-64 coverage or mark those targets explicitly unverified in the implementation REPORT.
- [x] Create an approved PLAN and an accepted REPORT mapping evidence to every criterion before resolution or closure.

## 9. Known Limitations

- Sub-byte or multi-byte UTF-8 character classes beyond ASCII range fall back to standard character-by-character interval checking.
- Non-macOS architectures (Linux/x86_64, Windows) were not run in physical hardware this cycle.

## 10. Remaining Work

None for this issue. Future work on SIMD literal prefiltering is tracked independently.

## 11. Conclusion

The acceptance criteria defined in `STLB-ISS-0037` and execution steps specified in `STLB-PLN-0025` have been completely fulfilled. Virgex NFA matching throughput has been elevated by up to 209x, removing the two-orders-of-magnitude performance lag.

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0037` — Virgex NFA matching throughput trails comparable regex engines by two orders of magnitude (RESOLVED).
- `STLB-ISS-0002` — Virgex toRegex interoperability API gap.
- `STLB-PLN-0025` — Optimize Virgex NFA Matching Throughput and Allocation (COMPLETED).

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Initial authored report and successful acceptance. |
