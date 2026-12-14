---
id: "VIRC-ISS-0143"
type: "ISSUE"
domain: "VIRC"
title: "Pass 8 scope identity lookup rescans prior lexical scopes"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components:
  - "semantic"
  - "borrow-analysis"
related:
  issues:
    - "VIRC-ISS-0142"
  plans:
    - "VIRC-PLN-0123"
  reports:
    - "VIRC-RPT-0150"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0143 — Pass 8 scope identity lookup rescans prior lexical scopes

## 1. Summary

Borrow analysis searches all accumulated scope identity records when
it first enters each lexical scope. A long sequence of sibling scopes
therefore incurs quadratic work at constant nesting depth.

## 2. Context

`pass8_enter_binding_scope` associates AST nodes with scope IDs used
by Pass 8 to identify bindings. Function entry installs a fresh identity
collection. Leaving a block removes it from the active stack and keeps
the identity record available for later re-entry.

## 3. Expected Behavior

Pass 8 must preserve stable scope IDs on re-entry and preserve active
scope and shadowing behavior. A sequence of first entries at fixed
depth should scale with the number of scopes without repeatedly examining
earlier siblings.

## 4. Actual Behavior

For 600, 1,200 and 2,400 distinct scopes, the isolated operation took
median 1.199, 4.323 and 15.061 ms. A control entering the same scope ID
the same number of times took 0.135, 0.252 and 0.509 ms.

## 5. Reproduction

Build and run the
[native scope identity probe](../../../docs/evidence/acceptance-2026-12-11/compile-scaling-62/README.md#native-pass-isolation)
with qualified virc 2026.2.62 on macOS ARM64. Use the 600, 1,200 and
2,400 group branch-heavy source fixtures for the integrated comparison.

## 6. Evidence

The probe checks ID assignment, reuse on a later re-entry and restoration
of the outer scope on pop. The distinct-node sequence performs 179,700,
719,400 and 2,878,800 source-derived record comparisons. The single-node
control performs 599, 1,199 and 2,399 comparisons. The integrated replay
measured Pass 8 at 22.889, 54.025 and 128.064 ms with zero overlap checks
and named-borrow release work. AST visits roughly double per step.
[Measurements](../../../docs/evidence/acceptance-2026-12-11/compile-scaling-62/README.md)

## 7. Scope

### Affected

- `pass8_enter_binding_scope` in `compiler/src/semantic/borrow/binding.vri`.
- Pass 8 lexical scope entry and reuse during branch, block and function
  analysis.

### Not affected / Unknown

This scope-record scan is separate from loan overlap and release work.
The isolated probe establishes its cost and does not quantify every
contributor to integrated Pass 8 duration.

## 8. Impact

The branch-heavy source moved the Pass 8 doubling ratio from roughly
2.0× on the flat replay to 2.36× and 2.37×. The delay reproduces in scalar
code without active named loans.

## 9. Preliminary Analysis

- CONFIRMED. The first entry for each distinct AST node traverses
  `g_pass8_scope_ids` from the first record to the end. Prior siblings
  remain in this collection after they pop off the active scope stack.
  The observed case requires `N * (N - 1) / 2` record comparisons.
- OBSERVED. The isolated distinct-node operation grows 3.61× and 3.48×
  per doubling. The repeat-one control approximately doubles.
- NOT_VERIFIED. The exact proportion of integrated Pass 8 duration
  attributable to this scan.

## 10. Acceptance Criteria

- [x] Register a deterministic scope-identity work-count gate covering
  three distinct-sibling sizes and re-entry with stable IDs. Limit the
  distinct-sibling work to 2.5× per doubling on the same sequence.
- [x] Preserve first-entry ID allocation order, stack restoration,
  nested-function isolation, shadowing and loop re-entry. Compare binding
  facts and ordered ownership diagnostics with .62.
- [x] Re-run the three-size branch-heavy and flat corpus serially.
  Measure Pass 8, compile CPU and peak RSS and compare native stdout
  and code with the baseline.

## 11. Related Papers

### Issues

- VIRC-ISS-0026 and VIRC-ISS-0028 cover prior borrow checker work on NLL,
  state indexing, projection overlap and loop dataflow.
- VIRC-ISS-0142 records the independent MIR cost on the same replay.

### Plans

VIRC-PLN-0123 covers the Pass 8 scope identity choice and the binding
and diagnostics parity gates against the 0142-only candidate and .62.

### Reports

VIRC-RPT-0149 qualifies .63. VIRC-RPT-0150 records the implementation,
three-size parity and the clean 2026.2.64 internal release on macOS ARM64.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Opened after the clean .62 replay and the isolated scope identity probe reproduced superlinear work. |
| 2026-12-11 | Linked VIRC-ISS-0142 |
| 2026-12-11 | Linked VIRC-PLN-0123 |
| 2026-12-11 | Approved the per-function hash table design. Implementation follows 0142 qualification. |
| 2026-12-11 | Began the approved per-function scope identity table. |
| 2026-12-11 | Linked VIRC-RPT-0150 |
| 2026-12-11 | Entered VERIFYING after the scope ID, binding, diagnostics and machine-code gates passed. |
| 2026-12-11 | Resolved after the clean .64 release passed the registered and differential gates. |
| 2026-12-11 | Closed after release installation, report acceptance and VPS validation. |
