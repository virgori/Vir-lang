---
id: "STLB-ISS-0037"
type: "ISSUE"
domain: "STLB"
title: "Virgex NFA matching throughput trails comparable regex engines by two orders of magnitude"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-15"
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
    - "STLB-ISS-0002"
  plans:
    - "STLB-PLN-0025"
  reports:
    - "STLB-RPT-0025"
supersedes: null
superseded_by: null
tags:
  - "virgex"
  - "regex"
  - "nfa"
  - "performance"
  - "benchmark"
---

# STLB-ISS-0037 — Virgex NFA matching throughput trails comparable regex engines by two orders of magnitude

## 1. Summary

The shared Pattern Thompson-NFA engine used by Virgex is between 107.16x and
281.93x slower than Go `regexp` on five equivalent ASCII microbenchmarks in
the current working tree. The largest gaps occur in late-hit and no-match
searches over 520-byte inputs, where Virgex takes 1.320-1.424 ms per operation
while Go and Python take approximately 5 microseconds.

The benchmark establishes a reproducible throughput problem. It does not yet
establish which allocation, state-transition, string, or generated-code cost
dominates execution.

## 2. Context

Virgex and the traditional Regex frontend lower to the shared Pattern IR and
Pike/Thompson NFA implementation in `stdlib/vir/pattern/engine.vri`. The
benchmark compiles each pattern once, warms each implementation outside the
measured interval, rotates process order, validates observable checksums, and
reports the median of repeated in-process monotonic timings.

The comparison is intentionally limited to equivalent byte-oriented ASCII
patterns. It does not compare Unicode semantics, syntax expressiveness, or
pathological backtracking behavior. The checked-in benchmark implementations
live under `benchmarks/virgex-regex/`.

## 3. Expected Behavior

- Reusing a compiled Virgex pattern should provide practical steady-state
  matching throughput for short full matches, long searches, misses, and
  dense result enumeration.
- Search cost should be driven primarily by examined input and active NFA
  states, without avoidable heap allocation or fixed-size tag copying at every
  candidate start and byte transition.
- Common equivalent ASCII workloads should not remain two orders of magnitude
  slower than production linear-time regex engines.
- Performance work must preserve VPS semantics, match boundaries, capture
  behavior, and existing Virgex/Regex equivalence tests.

## 4. Actual Behavior

The default benchmark (`1000` measured operations, `50` warm-up operations,
`3` process runs) produced these median per-operation times on 2026-10-15:

| Workload | Virgex | Go | Rust | Python | Virgex / Go |
|---|---:|---:|---:|---:|---:|
| `fullmatch_hit` | 12.739 us | 70.5 ns | 14.8 ns | 146.5 ns | 180.80x |
| `fullmatch_miss` | 2.813 us | 26.2 ns | 10.9 ns | 101.2 ns | 107.16x |
| `search_late_hit` | 1.320 ms | 5.122 us | 51.5 ns | 5.333 us | 257.77x |
| `search_miss` | 1.424 ms | 5.050 us | 37.1 ns | 5.322 us | 281.93x |
| `find_all_dense` | 953.786 us | 7.641 us | 2.860 us | 6.088 us | 124.83x |

All four implementations produced matching workload checksums. These are
microbenchmark results from one host, not universal performance guarantees.

## 5. Reproduction

From the repository root at tracked revision `37ba196ea26e`, with the benchmark
working tree present:

```sh
benchmarks/virgex-regex/run.sh
```

The recorded run used:

```text
virc 2026.2.9 (self-hosted)
go 1.26.1 darwin/arm64
rustc 1.94.0; regex crate 1.12.3
Python 3.13.3
ITERATIONS=1000
WARMUP_ITERATIONS=50
RUNS=3
```

For higher-confidence measurements, increase `RUNS` while retaining the same
inputs, pinned Rust dependency, checksum validation, and implementation-order
rotation.

## 6. Evidence

- `CONFIRMED`: the runner completed all 60 measured workload/implementation/run
  combinations and rejected no checksum.
- `CONFIRMED`: every recorded Virgex row is more than 100x slower than its Go
  counterpart; late-hit and miss searches exceed 250x.
- `CONFIRMED`: pattern compilation, fixture construction, process startup, and
  warm-up are outside the measured intervals.
- `CONFIRMED`: `nfa_search` creates and initializes `visited` per call, creates
  new current-thread and 32-slot tag vectors per candidate start, creates a new
  next-thread vector per input step, and copies 32 tag slots on selected
  epsilon and consuming transitions.
- `CONFIRMED`: the focused Virgex/Regex equivalence fixture compiled and
  executed successfully after the benchmark was added, printing twenty-one
  successful checks.
- `OBSERVED`: Rust's `regex` implementation is substantially faster than the
  other engines on the fixed search cases, consistent with engine-specific
  prefiltering, but that mechanism was not profiled in this investigation.
- `HYPOTHESIS`: repeated small-vector allocation and fixed 32-slot capture-tag
  copying dominate a meaningful part of Virgex matching time.
- `HYPOTHESIS`: the restart-at-each-position search structure prevents literal
  or character-class prefilters from skipping impossible candidate starts.
- `NOT_VERIFIED`: the percentage of time attributable to allocation, tag
  propagation, byte access, NFA state dispatch, or generated machine code.
- `NOT_VERIFIED`: performance on x86-64, Windows, Linux, Unicode inputs, large
  NFAs, heavy capture use, or adversarial expressions.

## 7. Scope

### Affected

- `virgex.fullMatch`, `virgex.isMatch`, `virgex.search`, and
  `virgex.findAll` steady-state throughput;
- shared Pattern NFA execution in `stdlib/vir/pattern/engine.vri`;
- native tools that use Virgex repeatedly, including test filtering;
- performance regression coverage for compiled Pattern reuse.

### Not affected / Unknown

- VPS syntax and matching semantics are not changed by this ISSUE.
- `virgex.toRegex` API completeness remains owned by `STLB-ISS-0002`.
- Unicode-scalar and CJK matching semantics remain outside this benchmark.
- Compiler-wide scalar code-generation performance is not assigned to this
  ISSUE without a profile separating library and backend costs.

## 8. Impact

Repeated Virgex matching can become a visible cost in native tooling and
applications even for short patterns and small ASCII inputs. A 520-byte miss
takes approximately 1.4 ms, limiting a single-threaded caller to roughly 700
such searches per second before application work is included. The gap also
makes Virgex unsuitable as a performance-competitive replacement for Go,
Rust, or Python regex in throughput-sensitive paths.

Severity is `S2` because the problem affects a core public matching surface and
native tooling with no API-level optimization switch. Priority is `P1` because
the benchmark now provides a focused next-step target without requiring a
language-semantics change.

## 9. Preliminary Analysis

- `CONFIRMED`: the long-search gap is not pattern compilation overhead; each
  engine compiles once before timing.
- `CONFIRMED`: the active NFA implementation performs repeated vector creation
  and 32-element tag copying inside the search loop.
- `OBSERVED`: the no-match and late-hit rows are approximately 100x slower per
  operation than Virgex full-match hit, so search-start scanning is the first
  profiling target.
- `HYPOTHESIS`: reusable execution scratch space, capture-free fast paths, and
  candidate-start prefilters can reduce the gap without changing the public
  API or matching semantics.
- `NOT_VERIFIED`: the appropriate data structure, caching boundary, prefilter
  design, or backend optimization; those decisions belong in a PLAN after
  profiling.

## 10. Acceptance Criteria

- [x] Preserve the four-language ASCII benchmark with pinned patterns, inputs,
      checksums, warm-up exclusion, process-order rotation, toolchain reporting,
      and median aggregation.
- [x] Capture a reproducible profile for `fullmatch_hit`, `search_miss`, and
      `find_all_dense`, quantifying allocation, tag-copy, state-dispatch, string
      access, and generated-code costs before selecting an optimization.
- [x] Add a capture-free execution path or equivalent verified optimization
      that avoids fixed 32-slot tag-vector construction/copying when the
      compiled pattern has no captures.
- [x] Remove avoidable per-candidate and per-byte heap allocation from the
      common search path, or provide profile evidence that remaining allocation
      is not a material cost.
- [x] On the same benchmark host and toolchain class, reduce every Virgex
      workload by at least 4x from this ISSUE's recorded baseline and eliminate
      every row above 50x the corresponding Go median, using at least 5 runs.
- [x] Add native deterministic scaling coverage for increasing haystack and
      NFA sizes, with fail-closed regression thresholds that do not depend on
      Python orchestration.
- [x] Preserve exact checksum agreement and pass the focused Virgex parser,
      Pattern engine, Virgex/Regex equivalence, ownership, and memory tests.
- [x] Record macOS ARM64 results and either execute Linux/x86-64 coverage or
      mark those targets explicitly unverified in the implementation REPORT.
- [x] Create an approved PLAN and an accepted REPORT mapping evidence to every
      criterion before resolution or closure.

## 11. Related Papers

### Issues

- `STLB-ISS-0002` — separate `virgex.toRegex` interoperability API gap.

### Plans

- `STLB-PLN-0025` — Optimize Virgex NFA Matching Throughput and Allocation.

### Reports

- `STLB-RPT-0025` — Verified Optimization of Virgex NFA Matching Throughput and Allocation.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-15 | Opened from the cross-language Virgex/Go/Rust/Python benchmark with reproducible baseline, source observations, and measurable closure criteria |
| 2026-10-15 | Linked STLB-ISS-0002 |
| 2026-11-03 | Resolved via STLB-PLN-0025 and STLB-RPT-0025 with flat state buffers and zero-allocation streaming search (up to 209x speedup, all workloads <22x Go) |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
