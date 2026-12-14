---
id: "VIRC-PLN-0121"
type: "PLAN"
domain: "VIRC"
title: "Bound CFA declaration collection while preserving error flow diagnostics"
status: "COMPLETED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0141"
  plans:
    - "VIRC-PLN-0120"
  reports:
    - "VIRC-RPT-0148"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0121 — Bound CFA declaration collection while preserving error flow diagnostics

## 1. Objective

Bound declaration-name collection and membership work in Pass 7.
Preserve binding and all control-flow and Saga diagnostics. Begin
implementation after the focused VIRC-ISS-0140 candidate has qualified.

## 2. Source Issues

- VIRC-ISS-0141

## 3. Scope

### In Scope

- Per-function local and atomic declaration membership used by the
  existing CFA error-flow validator.
- Deduplication and membership for the existing `isolate` and
  retry-safety paths, including warning order.
- Bounded differential tests and three-size native performance replay.

### Out of Scope

- Changes to Vir error-flow semantics, lexical visibility,
  snapshot/retry behavior, diagnostic policy, out-parameter
  dataflow, or the backend.
- Lookup and inference in Passes 3 and 5, handled by VIRC-PLN-0120.

## 4. Current Architecture

In `cfa/error_flow.vri`, `pass7_validate_error_flow` saves function
context, records parameter names and recursively collects declarations
from function blocks before it validates their error flow. The
declaration collector skips `TryStmt` subtrees in this scan. Locals and
atomics are deduplicated using `pass7_vec_contains` in
`cfa/context.vri`. The `isolate` checks use membership in those lists.
The retry checks walk distinct mutated names in first-seen order and
test membership in isolate, atomic and revert-reset names. Nested
functions save and restore the enclosing function state.

The .60 pressure fixtures have no `try` blocks. At 600, 1,200 and
2,400 groups Pass 7 took 2.401, 8.310 and 31.384 ms. Keeping the same
AST block structure and limiting distinct temporary spellings to 32
brought its 2,400-group time to 2.441 ms.

## 5. Proposed Architecture

Represent the current function's error-flow context with an owner
AST reference and a readiness state. Materialize a growable exact
name-membership index for that function only on the first existing
`isolate` or retry-safety check that reads those memberships.
Reuse it at later checks in the same function. Build it from the
same parameter and declaration traversal as today and keep distinct
local and atomic membership. Preserve the current exclusion of
`try` subtrees during declaration collection. Nested functions enter
their own context and restore the outer one on exit.

Use exact name bytes and the legacy equality predicate for deduplication;
resolve hash collisions with equality. Preserve the existing isolate
item traversal and an ordered list of first-seen mutations for W302
emission. Use indexes to answer membership in the temporary isolate
and revert-reset collections while retaining the existing traversal
and diagnostic order. Keep indexes in the lifetime of the owning
Pass 7 function or clause context, with no state escaping the pass.

## 6. Design Decisions

### Decision 1 — When to build declaration membership

The user selected on-demand construction on 2026-12-11. The first
check that needs membership builds the index once. A function with
zero such checks performs zero collection work.

Eager indexed collection would remove the repeated vector scans and
still walk declarations in every function. The selected design
removes that walk from the common case and adds a function-context
lifetime that the differential tests must exercise.

### Decision 2 — Keep the current diagnostic oracle

Preserve the old name-based membership semantics and diagnostic
order. A change from name membership to lexical `BindingId` in
error-flow checks would change their meaning and requires a separate
decision. The Pass 5 decision in VIRC-PLN-0120 applies to inference.

## 7. Implementation Plan

### Phase 1 — Pin the baseline and capture diagnostics

Use the qualified 0140-only compiler as the immediate before
comparison. Keep .60 provenance and Pass 7 data for the original
baseline. Record the ordered diagnostic output and membership decisions
of `sem_pass7_cfa.vri` and `cfa/{context,error_flow}.vri` on the focused
error-flow corpus.

### Phase 2 — Add indexed on-demand collection

Change only the error-flow function context and membership callers.
Keep the existing function, try and clause traversal and the other
CFA passes on their current paths. Cover nested functions, siblings,
repeated checks and restoration after a diagnostic. Compare ordered
decisions with the test-only legacy collector.

### Phase 3 — Bound clause membership and qualify

Use the exact name-index operations for isolate, mutated and reset
membership. Confirm W302 warns in the original first-seen order
and retains its original suppression decisions. Register the
bounded regression under `./run_tests.sh perf-hotspots`, sync the
generated compiler bundle and rerun the serial pressure and diagnostic
corpora.

## 8. Compatibility

Preserve source binding, CFA outcomes, emitted code, runtime results
and exact diagnostic order, code, severity, message and primary and
related spans. The internal context carries scratch data only.

## 9. Migration

Source, artifact and protocol formats require no migration.

## 10. Validation Plan

- Compare real declaration visits, populated function indexes,
  membership probes, duplicate insertion and resize work against the
  legacy scan. Exercise the flat fixture with zero consumers and a
  bounded function with multiple consumers and growing declaration
  count. Require an empty collection counter on the former, one
  build per relevant function on the latter and identical decisions.
- Run `tests/test_saga_diagnostics.sh` and selected
  `tests/language_closure/saga.tsv` cases using the native runner.
  Compare positive retry, rethrow and legacy warnings and the small
  strict fixtures for undeclared and atomic isolate names, missing
  revert and an out-of-context resume. Add targeted cases for
  duplicate isolate names, repeated checks, nested/sibling functions,
  late declarations, mutations inside try, explicit revert reset and
  multiple W302 warnings. Compare structured diagnostics at identical
  source paths and run the successful cases.
- Benchmark 600, 1,200 and 2,400 groups at O1 with the flat,
  narrow-scope and reused-name variants. Run three alternating
  serial before/after pairs per size, one process at a time, with a
  five-second compiler deadline and three-second execution deadline.
  Report Pass 7 and total semantic and compile time, CPU and peak RSS.
  Compare stdout and Mach-O `__TEXT,__text` within each identical
  fixture and across candidate repeats.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Lazy context reused by a nested or sibling function | Medium | High | Verify save/restore and compare membership and diagnostics across multiple functions and consumers. |
| Index changes warning order or duplicate handling | Medium | High | Keep first-seen mutation order and assert exact warnings, isolate acceptance and reset membership. |
| First-use building adds work to narrow functions with try blocks | Low | Medium | Measure a bounded try-bearing corpus and verify build count and rehash work. |

## 12. Rollback Strategy

Restore the original Pass 7 collection and membership helpers and
regenerate the bundle if compatibility fails. Keep the separately
qualified 0140 change and the before binary for replay.

## 13. Exit Criteria

- [x] The registered gate detects the baseline scan growth. No-consumer
  fixtures build zero declaration indexes. Measured collection and
  membership work on the try-bearing corpus grows by at most 2.5×
  per doubling and no function materializes the index twice.
- [x] Pass 7 median at 2,400 improves against the 0140-only baseline.
  Record Pass 7, CPU, RAM and exact parity at all three sizes and on
  the control variants.
- [x] Preserve membership decisions and exact diagnostics on the
  focused corpus, including warning order. Runtime output and
  machine-code sections match the corresponding before builds.
- [x] Record focused clean release, generated sync and the
  issue-owned version in the implementation report.

VIRC-RPT-0148 records the work-count and legacy-oracle evidence, the
registered runner gates and the clean 2026.2.62 replay against .61.

## 14. Related Papers

- VIRC-PLN-0120 qualifies the immediate before baseline.
- VIR-SPC-0012 and VIR-SPC-0018 §13.7 govern the error-flow contract.
- VIRC-RPT-0146 qualifies .60, and the
  [semantic profile](../../../docs/evidence/acceptance-2026-12-11/semantic-scaling-60/README.md)
  records the original timing and distinct-name controls.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Created the plan from the .60 profile and recorded the user's selection of on-demand collection. |
| 2026-12-11 | Activated the plan for implementation and differential verification against .61. |
| 2026-12-11 | Linked VIRC-PLN-0120 |
| 2026-12-11 | Linked VIRC-RPT-0148 |
| 2026-12-11 | Completed after the clean release and the diagnostic, binding and code parity gates passed. |
