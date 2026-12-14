---
id: "VIRC-ISS-0139"
type: "ISSUE"
domain: "VIRC"
title: "IRC worklist time grows superlinearly on large O1 functions"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0002"
    - "VIRC-ISS-0138"
    - "VIRC-ISS-0140"
    - "VIRC-ISS-0141"
  plans:
    - "VIRC-PLN-0119"
  reports:
    - "VIRC-RPT-0146"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0139 — IRC worklist time grows superlinearly on large O1 functions

## 1. Summary

The native George–Appel allocator spends superlinear time coloring the
large single-function O1 reproducer from VIRC-ISS-0138. Doubling the fixture
from 1,200 to 2,400 statement groups raised the replay median from 58.466
to 193.507 ms. The first allocation round accounts for most of the increase.
Detailed instrumentation attributes the increase to repeated full scans
of the spill worklist during optimistic selection.

## 2. Context

The original VIRC-ISS-0138 fixed repeated MIR scalar-pass scans and
qualified the corrected compiler at 2026.2.59. Its final integrated trace
lowered the same fixture with liveness, interference construction,
coloring, spill rewrite and machine emission. The new issue isolates the
remaining IRC work after MIR optimization and interference construction
have completed. VIRC-ISS-0002 retains the allocator's correctness contract.

## 3. Expected Behavior

With a growing live-range set and similar per-value interference, the
cost of IRC worklist maintenance should track the useful allocation work.
Repeated scans of unchanged spill candidates should not dominate large
functions. The allocation must retain deterministic, ABI-correct output,
including Briggs and George safety checks and legal spill rewrites.

## 4. Actual Behavior

The 1,200 and 2,400 group replay measured 58.466 and 193.507 ms in coloring.
At round zero, coloring took 49.753 and 172.864 ms, while the initial
graph had 124,682 and 230,354 edges. The two inputs each needed two
allocation rounds and one spill rewrite. All six emitted programs
produced the pinned checksums.

Across both rounds, the detailed run measured 3,456,322 to 13,644,049
spill candidate visits and 40.843 to 163.781 ms spent in the scan itself.
In round zero the maximum list length rose from 7,296 to 14,535 and
optimistic selections rose from 568 to 1,114. Compaction retained nearly
all visited candidates for rescoring. The scan accounts for approximately
86% of the measured increase in coloring time in the detailed trace.

## 5. Reproduction

Generate both inputs from the AWK fixture in
`tests/perf_contract/test_o0_regalloc_scalability.sh` with `STMT_COUNT`
1,200 and 2,400, as recorded in the VIRC-ISS-0138 evidence. Build a diagnostic
compiler from the clean release snapshot using the saved trace patch.
Run both inputs with `-O1 --timings`, five-second compiler limits and
alternating serial order. Compile three samples per size. Execute each
output and require `833481` for the smaller and `483328` for the larger
input. See the evidence README for patch and command details.

## 6. Evidence

`docs/evidence/acceptance-2026-12-11/irc-coloring/` contains the candidate
identity, exact input hashes, outputs, paired replay logs, round timing
summaries, and the private detailed-worklist instrumentation.

## 7. Scope

### Affected

- The native IRC coloring path exercised at O1 on macOS ARM64.
- High-pressure large single functions where the spill worklist frequently
  remains populated.

### Not affected / Unknown

- Other target runtime behavior, other optimization levels, and workloads
  with different lifetime shapes are unmeasured.
- The O0 linear-scan path and VIRC-ISS-0138's resolved MIR scalar-pass
  regression have separate acceptance evidence.

## 8. Impact

Large functions can dominate the compile critical path. When a function
doubles in size in this bounded test, the cost of coloring grows by 3.31
times despite the same allocation round count. Module-level parallelism
does not remove work on that function's critical path.

## 9. Preliminary Analysis

- CONFIRMED. The original phase attribution measures from immediately after
  graph construction through reverse color assignment. The new reproduction
  agrees with the original 59.995 and 196.971 ms measurements.
- CONFIRMED. The first round accounts for about 91% of the increase.
  There is no increase in spill rewrite count.
- CONFIRMED in source. `lir_irc_round` compacts `spill_wl` in place.
  Each spill selection still visits its entire current length and recomputes
  `(weight * 1000) / (degree + 1)` for each live candidate.
- CONFIRMED by counters and subphase timing. The spill scan's candidate
  visits increased by 3.95 times and its time by 4.01 times. The two measured
  sizes had the same graph representation. Final color assignment increased
  from 8.373 to 16.293 ms and coalescing took less than one millisecond
  at either size. The small-functions control selected no optimistic spills.
- NOT_VERIFIED. A universal complexity exponent for IRC or the full compiler.

## 10. Acceptance Criteria

- [x] Record deterministic spill worklist counters and subphase timings at
  three or more input sizes. Include a high-pressure fixture and a sparse
  control. Attribute the dominant excess work independently of graph
  construction, MIR time and the number of spill rounds.
- [x] Register a bounded serial scalability gate. Demonstrate that its
  work-count or timing limit detects the reproduced growth and passes
  after remediation. Keep the acceptance limit independent of host load
  where a deterministic work counter is sufficient.
- [x] Preserve exact native program output, allocator legality, target
  ABI, existing IRC contract tests and deterministic output for repeated
  runs. Record peak RSS and generated-code quality.
- [x] Record the chosen design and tradeoffs before changing allocator
  architecture or the spill heuristic.

## 11. Related Papers

### Issues

- VIRC-ISS-0138 records the resolved O1 MIR hotspot and the original
  integrated allocation trace.
- VIRC-ISS-0002 records the existing George–Appel IRC requirements and
  its independent correctness tests.

### Plans

- VIRC-PLN-0119 records the approved indexed min-heap design, exact
  selection-order requirements and bounded serial validation.

### Reports

- VIRC-RPT-0143 records the previous O1 pass and allocation measurements.
  VIRC-RPT-0145 records the qualified 2026.2.59 compiler snapshot.
- VIRC-RPT-0146 records heap implementation, exact spill parity and
  clean native macOS ARM64 qualification for 2026.2.60.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Opened and triaged after six bounded serial compiles reproduced the coloring growth with matching native checksums. |
| 2026-12-11 | Linked VIRC-ISS-0138 and VIRC-ISS-0002. |
| 2026-12-11 | Isolated repeated spill-worklist scans with three instrumented sizes and an independent small-functions control. |
| 2026-12-11 | Advanced to PLANNED after the user approved the indexed min-heap design in VIRC-PLN-0119. |
| 2026-12-11 | Linked VIRC-PLN-0119 |
| 2026-12-11 | Started implementing the approved indexed spill queue and its bounded differential regression. |
| 2026-12-11 | Linked VIRC-RPT-0146 |
| 2026-12-11 | Advanced to VERIFYING after the serial native matrix and registered regression passed. |
| 2026-12-11 | Resolved with the accepted VIRC-RPT-0146 and the qualified internal release 2026.2.60. |
| 2026-12-11 | Closed after all native release gates, the installed version check and VPS validation passed. |
| 2026-12-11 | Linked VIRC-ISS-0140 |
| 2026-12-11 | Linked VIRC-ISS-0141 |
