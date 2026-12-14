---
id: "VIRC-RPT-0143"
type: "REPORT"
domain: "VIRC"
title: "Serial MIR compile scaling and ARM64 B06 runtime verification"
status: "REVIEW"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0138"
    - "VIRC-ISS-0041"
  plans:
    - "VIRC-PLN-0118"
  reports: []
supersedes: null
superseded_by: null
tags: []
---
# VIRC-RPT-0143 — Serial MIR compile scaling and ARM64 B06 runtime verification

## 1. Executive Summary

On macOS ARM64 the O1 compile CPU median at 1,200 groups fell from 2.619 to 0.338 seconds. The pass probe attributes the measured growth to local CSE, constant propagation and copy propagation. The maintained B06 runner clears all six workload thresholds with a composite of 1.09 times Go. The independent before/after replay also clears six thresholds and records a 49% reduction in branch-loop time.

## 2. Source Issues

- VIRC-ISS-0138
- VIRC-ISS-0041

## 3. Source Plans

- VIRC-PLN-0118

## 4. Implementation Summary

Index constant and copy replacements by virtual register. Cache local common expressions and validate their defining positions before reuse. Run a shared MIR proof before target lowering to simplify signed division and conditional guards. Use target ARM64 addressing modes, branch flags and immediate arithmetic for the proven shapes.

## 5. Changes by Component

### MIR optimization

`compiler/src/ir/mir/opt/propagate.vri` replaces repeated whole-function scans with a rewrite of instruction and phi operands. The conservative copy path retains kill checks for multiple definitions. `gvn.vri` uses a block-local hash table with equality checks and definition positions. Its local expression lookup has expected constant cost. The observed performance claim covers the measured workload.

`compiler/src/ir/mir/opt/guard_facts.vri` derives nonnegative facts from incoming conditional edges and drops them at joins. It replaces signed power-of-two division with a logical right shift when the condition proves nonnegativity. It splits pure integer comparisons with single-use boolean results.

The shared Select pass admits a conditional block with two uniquely reached arms, a common join and one phi. Each speculated arm has at most two total integer operations. The transform rejects calls, memory operations, divisions and other unqualified opcodes. It substitutes Select for the phi, retains original block indices and refreshes the CFG. The LIR condition participates in liveness, spill rewriting and validation. Other targets retain their branch CFG until they qualify a Select lowering.

### ARM64 code generation

The lowering path makes the raw word-load address visible to register allocation. The emitter folds an address into an indexed load when the intermediate register is dead. The signed division sequence preserves truncation toward zero, including for negative odd integers and minimum signed input. Adjacent branch comparisons can consume flags directly. ARM64 lowers Select to CSEL and uses comparison flags when available. It can also compare the materialized predicate against zero.

### Regression harness

`tests/perf_contract/test_hotspots.sh` registers the bounded MIR and O0–O3 ARM64 checks under `perf-hotspots`. The B06 driver compares raw C-string arguments with a dedicated helper so that `all` actually runs the six measured workloads.

## 6. Deviations from Plan

The first attempt to instrument the complete compiler bundle failed. A source-tree modular profiling build reached its limit. The pass probe uses the production passes on constructed MIR matching the large-block workload shape. Independent end-to-end runs verify the large-function reproducer. These measurements have distinct scopes.

The first integrated Select candidate failed an O0 liveness probe and attempted whole-function SSA validation against existing duplicate definitions. The corrected candidate reads the condition only for Select, checks unique definitions in the eligible shape and refreshes the CFG. A separate constructed SSA test verifies the CFG and uses before and after conversion.

## 7. Verification

### Tests

- `VIRC=<trial> ./run_tests.sh perf-hotspots` passed six checks. The pass probe covers redefinitions, phi edges and range facts. The ARM64 fixture checks O0–O3 results, signed extremes, word loads, preservation of a conditional call and CSEL limited to the pure case. See `registered-verified-hotspots.log`.
- `tests/test_irc_contract.sh` passed seven checks against the verified candidate. The earlier independent O0–O3 compile and execution comparison matched outputs at 300 groups. See `irc-verified.log` and `parity-O*.out`.
- The candidate compiled the strength fixture at O2 to Linux x86-64, ARM64 and RISC-V assembly. The executed target was macOS ARM64.

### Regression

At 300, 600 and 1,200 groups, compile wall medians improved from 0.324, 0.936 and 2.625 seconds to 0.121, 0.173 and 0.341 seconds. The 1,200-group peak RSS went from 44.02 to 42.16 MiB. All nine trial outputs match the baseline. The 2,400-group candidate ran in 0.771 seconds wall, 0.767 seconds CPU and 74.45 MiB peak RSS. The earlier baseline was stopped at eight seconds. At 1,200 groups machine code fell from 86,336 to 81,504 bytes. The stress function's static frame load and store counts held at 84 and 22.

The B06 program CPU median went from 0.348 to 0.275 seconds and peak RSS held at 16.77 MiB. The sum of six workload medians went from 336.64 to 269.36 ms against 282.23 ms for Go. Throughput measured 1.048 times Go. All measured checksums match. `bounds_check` went from 11.64 to 7.63 ms and `branch_loop` from 114.40 to 58.54 ms. A distinct run of the maintained B06 harness passed all six scenarios at 1.09 times Go overall. The first paired modulo measurement increased from 23.83 to 25.10 ms. A focused repeat measured 24.10 to 23.49 ms, and the maintained harness measured 23.21 ms for the candidate.

### Conformance

The work retains the AST → HIR → MIR → LIR sequence and existing allocator. Runtime ABI and language rules are unchanged. The installed compiler is the pinned baseline. The raw measurements, hashes, commands and assembly excerpts are in `docs/evidence/acceptance-2026-12-11/performance-fixes/`.

## 8. Acceptance Criteria

### VIRC-ISS-0138

- [x] Wall, CPU, peak RSS, MIR and virtual-register counts, actual overlap edges and spill rounds were recorded. The integrated streaming trace separately measures semantic, MIR, initial and retry liveness, graph construction and coloring at four input sizes.
- [x] The large-function series and 60/120/240-size small-function and overlapping-value controls executed with matching results. The separate controls match the closed-form sum of the individually generated terms.
- [x] The focused scalar work gate tests the large-block hotspot and value semantics.
- [x] O1 generated outputs match. The paired 2,048-call fixture measured process wall time of 11.04 to 10.85 ms. The O1 code size, static frame accesses and the integrated spill-round measurements are retained. Dynamic frame-access counters were outside the bounded run.

### VIRC-ISS-0041

- [x] The bounded serial comparison records equivalent inputs, optimization level, native output and six scenario checksums against Go.
- [x] The composite and all six workloads meet 0.90 times Go in the paired replay and the maintained runner.
- [x] The current clean-tree paired scenario and regression qualification is recorded in VIRC-RPT-0144. Both the per-workload and composite performance gates pass.

## 9. Known Limitations

The native results cover this macOS ARM64 host and benchmark set. The pass probe, streaming trace and clean release build have separate scopes. The trace candidate directly observes phase durations and counts in the production O1 path. A separate clean candidate passed the version consistency checks and focused tests. No full bootstrap or promotion to the primary checkout took place.

## 10. Remaining Work

The 1,200-group trace measured 109.45 ms semantic, 7.41 ms MIR optimization, 3.81 ms initial liveness, 4.33 ms retry liveness, 21.35 ms graph construction and 60.00 ms coloring. It recorded 7,302 active virtual registers, 124,682 first-round edges and one spill rewrite. The 2,400-group trace measured 196.97 ms coloring and 230,354 first-round edges, also with one spill rewrite. The values describe the corrected compiler, since the pinned original binary has no comparable per-pass trace.

At the initial verification checkpoint, VIRC-ISS-0041 closed with its original patch allocation and the accepted VIRC-RPT-0144. VIRC-ISS-0138 remained VERIFYING while the release ledger was under review. The later accepted VIRC-RPT-0145 records the reconciled ledger, installed `2026.2.59` and closure. See `release/version-lineage.md` and `release/integrated-trace.tsv` in the evidence directory.

## 11. Conclusion

PARTIALLY_RESOLVED

## 12. Related Papers

- VIRC-RPT-0069 records the historical B06 acceptance.
- VIRC-ISS-0131 tracks multithreaded compilation separately.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Recorded serial MIR and ARM64 measurements and remaining verification gates. |
| 2026-12-11 | Added the four-size integrated trace, paired O1 runtime evidence, and clean-snapshot results. Kept new-version lineage verification open for VIRC-ISS-0138. |
