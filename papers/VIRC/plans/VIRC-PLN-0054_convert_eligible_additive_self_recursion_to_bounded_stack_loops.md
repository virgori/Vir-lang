---
id: "VIRC-PLN-0054"
type: "PLAN"
domain: "VIRC"
title: "Convert eligible additive self recursion to bounded stack loops"
status: "COMPLETED"
created: "2026-10-13"
updated: "2026-10-13"
owners:
  - "compiler"
components:
  - "mir"
  - "optimizer"
  - "cfg"
  - "ssa"
  - "control-flow-analysis"
  - "conformance-tests"
related:
  issues:
    - "VIRC-ISS-0052"
  plans: []
  reports:
    - "VIRC-RPT-0070"
supersedes: null
superseded_by: null
tags:
  - "recursion"
  - "loop-conversion"
  - "accumulator-synthesis"
  - "bounded-stack"
---

# VIRC-PLN-0054 — Convert eligible additive self recursion to bounded stack loops

## 1. Objective

Resolve `VIRC-ISS-0052` for one conservative class of pure integer
self-recursive reductions by converting it after SSA construction to an
equivalent accumulator loop at `-O2`/`-O3`. Every unproven shape preserves
ordinary call semantics and the controlled exhaustion behavior already closed
under `VIRC-ISS-0053`.

## 2. Source Issues

- `VIRC-ISS-0052` — eligible non-tail self-recursive reductions are not
  converted to bounded-stack loops.

## 3. Scope

### In Scope

- Direct named self-recursion with exactly one by-value `int`/`i64` control
  parameter and integer result.
- Exact recurrence: base `n <= 0` returns integer immediate `B`; recursive path
  returns `n + f(n - 1)` or `f(n - 1) + n`.
- Structural progress proof, purity/effect/lifetime proof, target-neutral MIR
  loop synthesis, stable skip reasons, and O(1)-stack execution at depth at
  least 1,000,000.
- Native structural, differential, boundary, negative, and target evidence.

### Out of Scope

- Constant reductions such as `f(n - 1) + 1`, subtraction, division, modulo,
  power, floats, multiple/mutual/indirect recursion, multiple base cases,
  alternative progress forms, aggregate/ref/out state, aliases, borrows,
  pointers, stores, observable calls, errors, cleanup, or arena operations.
- Changing the existing LIR pass-11 definition of tail position.

## 4. Current Architecture

AST lowering produces `SetArg` plus `Call`; the non-tail addition appears after
that call in MIR. SSA/CFG construction and the shared MIR optimization pipeline
run before LIR lowering. The existing `opt_backend_run_tco` is a pre-register-
allocation LIR pass that rewrites only direct self calls already followed by a
pure return path. It correctly preserves non-tail additions and rejects cleanup
or allocation effects. The active native gate is `tests/opt/tail_call_test.vri`
in test group 6; its Test 4 deliberately keeps `countdown(n - 1) + 1` linked.

No target-neutral pass recognizes a larger reducible recurrence. Ineligible
recursion is protected by the controlled stack-exhaustion runtime implemented
for `VIRC-ISS-0053`.

## 5. Proposed Architecture

Add a dedicated target-neutral post-SSA MIR pass with no new opcode. A
classifier first proves the exact recurrence, single base and recursive edges,
current-parameter term, immediate base, structural decrement, integer wrapping
domain, and absence of observable effects or lifetime-sensitive operations.

For an eligible function, synthesize a loop header carrying Phi values for `n`
and `acc`, initialized from the original argument and `B`. The body computes
`acc' = acc + n` and `n' = n - 1`, then branches back. The base edge returns
`acc`. Integer addition retains Vir's two's-complement wrapping semantics; no
observable operation is reordered because the accepted body is pure.

Run only at `-O2`/`-O3` before inlining, use shared fresh-ID/CFG refresh
infrastructure, and require CFG/SSA plus memory verification after mutation.
Keep the LIR TCO pass unchanged so pass 11 continues to reject non-tail calls.

## 6. Design Decisions

### Decision 1 — Exact additive-current-parameter recurrence

**Decision:** Accept only `n + f(n - 1)` and its commuted form with base
`n <= 0 -> B`.

**Rationale:** Progress is structural, the term is pure, and wrapping integer
addition permits accumulator reassociation. Excluding `+1` preserves the
existing pass-11 negative fixture and makes the first class explicit.

**Alternatives considered:** General reductions, floating point, and syntax-only
recognition were rejected because order, effects, and progress are not proven.

**Trade-offs:** Many recurrences remain unoptimized but retain correct calls.

### Decision 2 — MIR loop conversion, not LIR TCO widening

**Decision:** Implement a separate MIR transform and trace record.

**Rationale:** This changes the algorithm and needs Phi/CFG synthesis; it is not
tail-position recognition and must remain target-neutral.

**Alternatives considered:** Widening the LIR TCO pass was rejected because it
would conflate pass-11 safety with accumulator synthesis.

**Trade-offs:** The pass depends on shared graph-rewrite infrastructure.

### Decision 3 — O2 rollout and fail-closed eligibility

**Decision:** Enable at `-O2`/`-O3`; every missing proof returns a stable skip
reason and leaves the linked call untouched.

**Rationale:** This non-local transform should not expand the O1 contract.

**Alternatives considered:** O1 enablement and best-effort rewriting were
rejected.

**Trade-offs:** O1 retains linear stack use with controlled exhaustion.

## 7. Implementation Plan

### Phase 1 — Eligibility classifier

- files/modules: new `opt/recursion_reduce.vri`, module registry, MIR optimizer
  exports and pipeline;
- changes: prove the base, recursive call, parameter term, decrement,
  single-call shape, integer type, and absence of rejected effects;
- dependencies: shared CFG query helpers;
- expected result: stable positive/negative decisions without mutation.

### Phase 2 — Accumulator-loop CFG rewrite

- files/modules: recursion pass plus shared fresh-ID/CFG refresh APIs;
- changes: create loop Phis, accumulator/decrement backedge and base exit,
  remove recursive continuation, refresh graph facts, fail closed on verifier;
- dependencies: Phase 1 and the shared infrastructure from PLN-0053;
- expected result: eligible O2/O3 code has no recursive call and bounded stack.

### Phase 3 — Native structural and semantic coverage

- files/modules: native recursion-reduction runner and fixtures under
  `tests/opt/`, registered in group 6;
- changes: million-depth positive, MIR/assembly structure, boundary/wrapping
  differential matrix, all negative proof boundaries, ARM64 runtime and
  supported cross-target compile/assembly evidence;
- dependencies: Phase 2;
- expected result: new conversion, unchanged TCO, and exhaustion contracts pass.

### Phase 4 — Integration and closure

- synchronize generated source, run pass/min/full/fixed-point/version gates,
  publish an accepted REPORT, and close only with complete evidence.

## 8. Compatibility

- No source syntax, ABI, public API, stdlib, serialized format, or LSP change.
- O0/O1 and every rejected O2/O3 shape preserve linked-call semantics.
- Existing direct TCO and controlled exhaustion remain unchanged and tested.

## 9. Migration

No source migration is required. The generated compiler bundle is updated only
from canonical modular sources after integration.

## 10. Validation Plan

- Positive depth at least 1,000,000 with correct wrapping result and no
  recursive linked call in MIR/assembly.
- Differential O0 versus O2/O3 for negative, zero, one, representative, and
  wrapping-boundary inputs.
- Negative fixtures for unsupported operators/types, side effects, recursive
  forms, errors, cleanup, arenas, and ownership/alias paths.
- Existing `tail-call-test`, including the non-tail `+1` negative and controlled
  exhaustion cases.
- `./run_tests.sh 6`, PRE/loop suite after shared infrastructure changes,
  `./bin/vir-pass-check`, affected memory contracts, `./run_tests.sh min`,
  `./run_tests.sh full`, generated sync, and self-host fixed point.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Reassociation changes observable semantics | Medium | High | Integer-only exact recurrence and effect-free proof |
| Progress proof accepts underflow/nontermination | Low | High | Require `n <= 0` and exact `n - 1` on the positive edge |
| CFG/Phi rewrite corrupts SSA | Medium | High | Shared fresh IDs, full graph refresh, fail-closed mutation tests |
| Existing TCO negative is weakened | Low | High | Keep LIR pass unchanged and run Test 4 at O1–O3 |
| Concurrent tiling work conflicts in shared files | Medium | Medium | Rebase on shared infrastructure and compose pipeline changes manually |

## 12. Rollback Strategy

Disable or remove the dedicated recursion-reduction pass while retaining
ordinary calls, LIR TCO, and controlled exhaustion. Any classifier or verifier
uncertainty must skip rather than emit a partial rewrite.

## 13. Exit Criteria

- [x] Classifier proves the documented recurrence and rejects every unsupported
  semantic/effect/lifetime category with a stable reason.
- [x] Eligible O2/O3 code is converted to a verified accumulator loop and runs
  at depth at least 1,000,000 with bounded stack and correct result.
- [x] MIR/LIR/assembly contains no recursive linked call for the positive
  fixture; all rejected fixtures retain correct calls.
- [x] Existing direct TCO and controlled-exhaustion contracts remain green.
- [x] Supported target parity and explicit limitations are recorded.
- [x] Pass, memory, group 6, min/full, generated-sync, and fixed-point gates pass.
- [x] Compiler version is bumped exactly once from verified official baseline
  lineage for `VIRC-ISS-0052`.
- [x] An ACCEPTED REPORT maps all criteria and concludes `READY_FOR_CLOSE`
  before the ISSUE is closed.

## 14. Related Papers

- `VIRC-ISS-0052`
- `VIRC-ISS-0024`
- `VIRC-ISS-0030`
- `VIRC-ISS-0053`
- `VIRC-SPC-0001`
- `VIRC-RPT-0070`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Created from a fresh source/spec/test audit, advanced through REVIEW and APPROVED, and activated for implementation |
| 2026-10-13 | Completed the conservative additive-recursion implementation, validation, generated synchronization, fixed point, and 2026.2.7 version gate; linked accepted VIRC-RPT-0070 |
| 2026-10-13 | Linked VIRC-RPT-0070 |
