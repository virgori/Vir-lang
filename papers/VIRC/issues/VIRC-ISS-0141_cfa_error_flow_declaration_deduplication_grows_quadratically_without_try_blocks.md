---
id: "VIRC-ISS-0141"
type: "ISSUE"
domain: "VIRC"
title: "CFA error-flow declaration deduplication grows quadratically without try blocks"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0139"
    - "VIRC-ISS-0140"
  plans:
    - "VIRC-PLN-0121"
  reports:
    - "VIRC-RPT-0148"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0141 — CFA error-flow declaration deduplication grows quadratically without try blocks

## 1. Summary

virc 2026.2.60 spends quadratic work collecting distinct local
declaration names during semantic Pass 7 (control-flow analysis).
The cost reproduces in a large function with zero `try` blocks.

## 2. Context

The error-flow validator uses function-level name lists in `isolate`
and retry checks. Before visiting a function's error-flow statements it
collects declaration names, including declarations in nested blocks.

## 3. Expected Behavior

The cost of Pass 7 should track the relevant declarations and
control-flow checks. Preserve all existing error-flow and CFA
diagnostics on functions with and without `try` blocks.

## 4. Actual Behavior

At 600, 1,200 and 2,400 groups the median Pass 7 times were
2.401, 8.310 and 31.384 ms. Doubling from 1,200 to 2,400
groups took 3.78× as long despite every fixture having zero
`try` blocks.

## 5. Reproduction

Use the O1 .60 fixtures and
[profile commands](../../../docs/evidence/acceptance-2026-12-11/semantic-scaling-60/README.md).
For each size compare the `scoped` and `reused` controls. Both have
the same block structure and number of declarations. The second reuses
at most 32 temporary spellings across separate blocks.

## 6. Evidence

The distinct-spelling scoped control kept the Pass 7 growth at
2.389, 8.446 and 31.497 ms. Reusing the spellings reduced it to
0.644, 1.232 and 2.441 ms. All variants and trials compiled and
returned the same output checksums.

## 7. Scope

### Affected

- The per-function declaration collection in
  `compiler/src/semantic/cfa/error_flow.vri` and its membership work.

### Not affected / Unknown

- Other CFA algorithms and existing IR or allocator decisions.
- Error-flow workloads containing `try` blocks still need dedicated
  semantic regression coverage for any future fix.

## 8. Impact

Pass 7 contributed roughly 31 ms of the 621 ms compile in the
2,400-group sample. Name collection runs even when the input does
not exercise the `isolate` and retry checks that consume the list.

## 9. Preliminary Analysis

- CONFIRMED. `pass7_validate_error_flow` calls
  `pass7_collect_decl_names` on function bodies before walking their
  statements. The collector uses `pass7_vec_contains`, which visits
  existing entries in order until a match.
- CONFIRMED. For distinct names, the source-derived
  temporary-to-temporary membership comparisons are 179,700,
  719,400 and 2,878,800 at the three sizes. The corresponding
  name-reuse model yields 9,772, 19,640 and 39,568 comparisons.
- NOT_VERIFIED. Scaling on functions rich in `try`, `isolate` and
  `resume retry` constructs.

## 10. Acceptance Criteria

- [x] Register a bounded work-count regression with no `try` blocks
  at increasing declaration counts. It must detect the current full
  name scans and enforce improved growth.
- [x] Preserve diagnostics for callable bodies with `try`, `isolate`,
  `revert`, atomic declarations, `resume retry` and duplicate
  spellings in sibling blocks.
- [x] Re-run the three fixtures and both controls serially to verify
  Pass 7 scaling, runtime stdout and repeatable machine code.

VIRC-RPT-0148 records the registered name-index growth regression,
zero declaration collection without consumers, one index build per
consuming function on the work-count corpus, and .61 parity for
ordered diagnostics, binding facts, stdout and machine code. The
verified internal release is `2026.2.62` for macOS ARM64.

## 11. Related Papers

### Issues

- VIRC-ISS-0139 supplied the .60 baseline.
- VIRC-ISS-0140 tracks the separate lexical lookup bottleneck.

### Plans

- VIRC-PLN-0121 records the approved on-demand Pass 7 collection
  design and the requirement to qualify VIRC-ISS-0140 first.

### Reports

- VIRC-RPT-0146 qualifies the .60 release.
- VIRC-RPT-0148 records the lazy collection implementation and
  native parity against .61.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Opened and triaged after declaration name reuse isolated the cost on .60. |
| 2026-12-11 | Linked VIRC-ISS-0139 |
| 2026-12-11 | Linked VIRC-ISS-0140 |
| 2026-12-11 | Planned after the user selected on-demand error-flow name collection. |
| 2026-12-11 | Began implementation and serial verification against the qualified .61 release. |
| 2026-12-11 | Linked VIRC-PLN-0121 |
| 2026-12-11 | Linked VIRC-RPT-0148 |
| 2026-12-11 | Advanced to VERIFYING after bounded CFA, Saga and three-size differential checks passed. |
| 2026-12-11 | Resolved after the clean 2026.2.62 release passed the registered and differential gates. |
| 2026-12-11 | Closed after report acceptance, verified internal release installation and VPS validation. |
