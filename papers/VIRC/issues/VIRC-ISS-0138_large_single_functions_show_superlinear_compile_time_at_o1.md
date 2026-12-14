---
id: "VIRC-ISS-0138"
type: "ISSUE"
domain: "VIRC"
title: "Large single functions show superlinear compile time at O1"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components:
  - "compiler-performance"
  - "mir-optimizer"
  - "register-allocation"
related:
  issues:
    - "VIRC-ISS-0041"
    - "VIRC-ISS-0131"
    - "VIRC-ISS-0139"
  plans:
    - "VIRC-PLN-0118"
  reports:
    - "VIRC-RPT-0143"
    - "VIRC-RPT-0145"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0138 — Large single functions show superlinear compile time at O1

## 1. Summary

On macOS ARM64, `virc 2026.2.58` shows superlinear compile time as the existing large-function stress workload grows. The largest increase is in the reported `lower` phase at `-O1`.

## 2. Context

The workload comes from `tests/perf_contract/test_o0_regalloc_scalability.sh`. Each unit adds two straight-line statements, with a periodic helper call. Modules and function count stay fixed. The current gate qualifies a large input at `-O0` and does not check the curve at `-O1`.

## 3. Expected Behavior

Lowering CPU time, peak memory, and generated code quality should be measured over multiple input sizes. Ordinary increases in function size should avoid repeated work over all instructions or live intervals when smaller work sets suffice.

## 4. Actual Behavior

Median compile time at 300, 600, and 1,200 units is 0.288, 0.925, and 2.650 seconds at `-O1`. The 2,400-unit run reached its eight-second probe limit after semantic analysis. At `-O0` the four medians are 0.074, 0.113, 0.217, and 0.506 seconds. The `-O1` lower phase medians are 228, 835, and 2,502 ms. The `-O0` semantic phase rises from 104 to 301 ms from 1,200 to 2,400 units.

## 5. Reproduction

Generate the same four stress inputs with the generator in `test_o0_regalloc_scalability.sh` and `STMT_COUNT` values 300, 600, 1200 and 2400. Run `./bin/virc --sysroot "$PWD" -O1 --timings <fixture> -o <temporary-output>` one process at a time. Repeat at `-O0` for the control. The evidence directory records the exact generator command, sample counts and per-process limits.

## 6. Evidence

`docs/evidence/acceptance-2026-12-11/compiler-performance/` contains the compiler SHA-256, timings, timeout log, CPU time, environment and reproduction commands. A separate 1,200-unit `-O1` run recorded 2.75 seconds elapsed and 2.65 seconds user CPU. The sampling and peak-memory probes were restricted by the environment.

## 7. Scope

### Affected

- The AST → HIR → MIR → LIR compiler pipeline and its profiling on native ARM64. Include a separate size series for many small functions when validating broader effects.

### Not affected / Unknown

- Other backends, precise asymptotic exponent, and root cause of the previously reported full Group 3 duration are unverified. Generated-program throughput is tracked in VIRC-ISS-0041.

## 8. Impact

Large individual functions can dominate serial builds and remain a critical path when functions compile in parallel. The observed workload uses sustained CPU even with one compiler process.

## 9. Preliminary Analysis

- CONFIRMED: `step_stream.vri` executes MIR optimization and graph-coloring register allocation at O1, while the tested O0 path uses linear scan. `build_interference_graph` records each overlapping pair of nonempty live intervals, with quadratic edge count and storage in the dense case. When the bit matrix is disabled, the direct `get_edge` check can scan the shorter adjacency list. The Briggs and George neighbor loops use stamps on that path, so nesting alone does not establish cubic work.
- OBSERVED: The compiler phase that contains both paths dominates the O1 growth. One phase clock reading exceeded the total compiler time, so treat phase medians as attribution signals and qualify future instrumentation with a single monotonic clock.
- HYPOTHESIS: Interval graph construction or repeated work in MIR passes contributes substantially to the stress case. Profile the exact case and count work before choosing a fix.
- NOT_VERIFIED: Cubic growth, pass-level attribution, peak memory, and whether changing allocator strategy alone improves both compile cost and generated-program performance.

### Measured remediation, 2026-12-11

The native pass probe reproduces the growth in local CSE, constant propagation and copy propagation. The three passes took 186.826, 164.512 and 44.835 ms at 1,200 groups before remediation. The integrated selection trial measures 0.604, 0.689 and 0.774 ms in the matching probe. The separate original-workload run went from 2.625 to 0.334 seconds wall, 2.619 to 0.331 seconds CPU and 44.02 to 42.09 MiB peak RSS. VIRC-RPT-0143 records the measurement scopes and remaining allocator attribution.

The follow-up instrumented the real streaming O1 path over four input sizes. At 1,200 groups semantic analysis took 109.45 ms. MIR optimization took 7.41 ms, initial liveness 3.81 ms, spill-retry liveness 4.33 ms, graph construction 21.35 ms and coloring 60.00 ms. The first graph had 124,682 edges and the allocator ran two rounds with one spill rewrite. See VIRC-RPT-0143 and its release evidence.

VIRC-RPT-0145 reconciled the historical allocations from the official 2026.2 tag and the original reports. The installed `virc 2026.2.59` matches the clean candidate and passes the registered scalar-pass regression, exact O1 checksums and seven IRC tests.

## 10. Acceptance Criteria

- [x] Record monotonic wall time, CPU time, peak RSS, MIR instructions, LIR virtual registers, overlap edges and spill rounds at three or more sizes. Isolate semantic, MIR optimization, liveness and coloring time.
- [x] Add separate controls for large single functions, many small functions and heavily overlapping live ranges. Record outputs or checksums for every generated executable.
- [x] Apply a measured, reproducible scaling gate to the verified hotspot with a baseline, tolerance and bounded serial execution. The pre-fix scalar pass sum exceeds the 150 ms budget. The corrected registered gate passes.
- [x] Compare generated-program runtime, spill traffic and code size at the same optimization level before and after any allocator or optimizer change. Agree on architecture changes before implementing them.

## 11. Related Papers

### Issues

- VIRC-ISS-0109 covers the historical O0 register allocation stall. VIRC-ISS-0130 covers self-build footprint and time budgets. VIRC-ISS-0131 covers parallel compilation. VIRC-ISS-0041 covers generated scalar runtime.

### Plans

- VIRC-PLN-0118 covers bounded MIR scalar pass work and related ARM64 code generation.

### Reports

- VIRC-RPT-0143 records the native pass probe, end-to-end scaling, controls and outstanding verification.
- VIRC-RPT-0145 records the accepted release and patch-ledger reconciliation.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | DRAFT → OPEN → TRIAGED after the four-size serial reproduction and source review. |
| 2026-12-11 | Linked VIRC-ISS-0131 |
| 2026-12-11 | Linked VIRC-ISS-0041 |
| 2026-12-11 | Linked VIRC-PLN-0118 |
| 2026-12-11 | Advanced through implementation to VERIFYING after the isolated pass probe and end-to-end scaling measurements. |
| 2026-12-11 | Recorded serial integrated liveness, graph and coloring measurements at four sizes. Retained VERIFYING pending issue-owned internal version lineage qualification. |
| 2026-12-11 | VERIFYING → RESOLVED → CLOSED after reconciling the version ledger, installing 2026.2.59 and accepting VIRC-RPT-0145. |
| 2026-12-11 | Linked VIRC-RPT-0143 |
| 2026-12-11 | Linked VIRC-RPT-0145 |
| 2026-12-11 | Linked VIRC-ISS-0139 |
