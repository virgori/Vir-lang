---
id: "VIRC-PLN-0118"
type: "PLAN"
domain: "VIRC"
title: "Bound MIR scalar pass work and restore ARM64 scalar throughput"
status: "COMPLETED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0138"
    - "VIRC-ISS-0041"
  plans: []
  reports:
    - "VIRC-RPT-0143"
    - "VIRC-RPT-0144"
    - "VIRC-RPT-0145"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0118 — Bound MIR scalar pass work and restore ARM64 scalar throughput

## 1. Objective

Reduce the measured O1 scalar MIR work on large single functions and recover native ARM64 B06 scalar throughput with equivalent program output.

## 2. Source Issues

- VIRC-ISS-0138
- VIRC-ISS-0041


## 3. Scope

### In Scope

- Current constant propagation, copy propagation and local CSE, plus ARM64 scalar instruction selection and B06 argument dispatch.

### Out of Scope

- Compiler scheduling, allocator replacement, new IR layers and language contracts. The user authorized implementation on 2026-12-11 and selected shared MIR guard analysis for the remaining runtime gap.

## 4. Current Architecture

The compiler runs scalar MIR passes before constructing LIR and allocating registers. Constant propagation rewrites the program once per definition. Copy propagation and CSE scan instruction suffixes. The ARM64 MC path materializes immediate shift operands and emits hardware signed division. Raw word reads pass through argument staging before expanding to a memory load.

## 5. Proposed Architecture

Keep the same pipeline and allocator. Use indexed data within the existing scalar passes and select shorter ARM64 instruction sequences for the existing operations.

## 6. Design Decisions

Use one lookup table for single-definition constants and local copies, and a block-local expression table for CSE. Preserve copy kills and guard CSE source and destination redefinitions. Scratch tables stay scoped to the pass. The tables trade temporary storage proportional to the input for fewer repeated scans.

Use ARM64 compare-and-branch, immediate shift and signed division sequences already representable in MC. Expose the builtin word-read address as typed MIR so register allocation sees the operands. Test byte offsets, negative odd values and signed extremes.

Keep nonnegative proofs in shared MIR. A comparison on an incoming edge can prove a property on a uniquely reached path. A join or unsupported edge shape clears the proof. Use it to select logical shift for signed division only when the numerator is proven nonnegative. Split eligible single-use boolean comparisons before target selection. The ARM64 backend can then branch on flags and fold a dead intermediate address into its existing scaled word-load instruction.

Represent a conditional value as `Select` in shared MIR and LIR. Select evaluates a nonzero condition and produces one already computed integer operand. Convert short two-arm CFGs only when both arms are safe to evaluate speculatively and a single phi joins the results. Keep effectful or potentially trapping operations behind their original branches. Run this late enough to preserve established MIR optimizations. Record the condition as an explicit allocation use and verify it through spill rewriting and native lowering. Enable the transformation on targets with a qualified cost and lowering. ARM64 uses the existing CSEL encoder. Other initial targets retain the original CFG.

## 7. Implementation Plan

1. Pin and measure the existing compiler on the same 300/600/1,200 input sizes and compare B06 binaries on the same host. Measure CPU, peak RSS and runtime with bounded serial execution.
2. Attribute scalar MIR time through a native probe of the production passes. Apply local changes in `ir/mir/opt` and ARM64 lowering, then verify MIR and native output.
3. Run a small focused regression gate and repeat the baseline samples on the trial compiler. Record per-workload B06 results and preserve the historical threshold.

## 8. Compatibility

Source behavior, ABI and the AST → HIR → MIR → LIR contract remain the compatibility criteria. Moved values and register spills must preserve exact results. The ARM64 instructions use existing encoder, printer, relocation and relaxation support.

## 9. Migration

No migration required.

## 10. Validation Plan

Run `./run_tests.sh perf-hotspots` with the trial compiler. Check the standalone CSE redefinition and phi controls, matching output from the large-function workload, ARM64 O0–O3 signed division and word load, and six checksum-matched B06 workloads across three pairs. Keep all runs serial and time bounded. Treat unavailable clean-tree or bootstrap qualification as outstanding closure evidence.

Check both outcomes of an integer select and the preserved call count on the effectful branch. Inspect ARM64 output for CSEL in the measured branch kernel and verify fallback code generation for other targets.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Reuse a stale MIR operand | Medium | Wrong result | Version-check operands and the previous result, then cover redefinition and phi edges. |
| Alter signed division or branch meaning | Medium | Wrong result | Run negative and extreme inputs at each level, and inspect emitted ARM64 instructions. |

## 12. Rollback Strategy

Keep the current `bin/virc` during trials. Each optimizer and backend patch can be reverted independently with a refreshed generated bundle.

## 13. Exit Criteria

- [x] Demonstrate smaller pass cost and record end-to-end compile CPU and RSS before and after.
- [x] Pass focused correctness gates and measure each B06 workload against the unchanged threshold.
- [x] Record the remaining release and closure verification if the restricted test scope prevents it.

## 14. Related Papers

- VIRC-ISS-0131 covers parallel compilation. VIRC-PLN-0052 records the historical B06 qualification.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Scoped and activated under the user's authorization for bounded serial investigation and implementation. |
| 2026-12-11 | User selected common MIR range and branch analysis for remaining scalar throughput gaps. |
| 2026-12-11 | User approved a common MIR and LIR Select with target-owned lowering and profitability. |
| 2026-12-11 | Linked VIRC-RPT-0143 |
| 2026-12-11 | Linked VIRC-RPT-0144 |
| 2026-12-11 | Completed after the accepted clean-tree B06 and 2026.2.59 internal release verification. |
| 2026-12-11 | Linked VIRC-RPT-0145 |
