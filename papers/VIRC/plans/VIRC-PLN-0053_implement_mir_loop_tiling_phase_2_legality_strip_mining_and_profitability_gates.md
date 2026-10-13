---
id: "VIRC-PLN-0053"
type: "PLAN"
domain: "VIRC"
title: "Implement MIR loop tiling phase 2 legality strip mining and profitability gates"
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
  - "loop-analysis"
  - "performance-tests"
related:
  issues:
    - "VIRC-ISS-0027"
  plans: []
  reports:
    - "VIRC-RPT-0071"
supersedes: null
superseded_by: null
tags:
  - "loop-tiling"
  - "affine-analysis"
  - "cfg-rewrite"
  - "profitability"
---

# VIRC-PLN-0053 — Implement MIR loop tiling phase 2 legality strip mining and profitability gates

## 1. Objective

Resolve `VIRC-ISS-0027` with a real MIR CFG strip-mining transformation for a
conservative, independently iterable two-dimensional affine memory-loop domain.
The work must support non-zero lower bounds and non-empty tails, separate
legality from profitability, retain stable skip reasons, and default-enable
only a target/tile-size pair that passes reproducible correctness and
performance gates.

## 2. Source Issues

- `VIRC-ISS-0027` — phase-2 loop tiling lacks general affine coverage and
  profitability evidence.

## 3. Scope

### In Scope

- Fresh MIR block/VReg allocation and complete CFG/predecessor/dominator refresh
  after a block-creating transform.
- Perfect rectangular 2D loops using `<`, unit positive steps, invariant
  integer bounds, and constant affine indices.
- Straight-line integer bodies with canonical affine loads and one injective
  store to a distinct proven allocation.
- Real tile/point loop CFG with non-zero lower bounds and tail execution.
- Stable legality/profitability skip reasons, a same-compiler disable control,
  target/tile-size policy, structural mutation controls, and retained artifacts.

### Out of Scope

- Reductions, floating-point reassociation, calls, early exits, irregular or
  triangular domains, multiple/unproven stores, aliases without allocation
  provenance, atomic/volatile access, cleanup, exceptions, or arena lifetime
  operations.
- Polyhedral scheduling beyond the initial affine domain, general SIMD, and
  claims for targets without separate evidence.
- Weakening or replacing the verified legacy `sum = sum + i + j` matcher.

## 4. Current Architecture

`mir_opt_loop_tiling` in `compiler/src/ir/mir/opt/loops_advanced.vri` is an
algebraic aggregation, not a block tiler. It uses tile size 16, requires
zero-based divisible bounds, accepts exact four- or six-instruction encodings
of one carried recurrence, synthesizes the constants 16 and 120, and scales the
outer step. `loop_legality.vri` proves canonical IVs, rectangularity, purity,
and limited recurrence facts but has no affine memory/no-alias model.

The active native gate is `tests/opt/pre_loop_test.vri` through test group 1.
The transform harness verifies the existing graph but does not currently own
fresh block/VReg allocation or rebuild successor, predecessor, and dominator
metadata after adding blocks. No same-compiler tiling-disable control or
production benchmark exists.

## 5. Proposed Architecture

Introduce reusable MIR rewrite infrastructure that allocates fresh identities,
reconstructs CFG metadata from terminators, rebuilds predecessors/dominators,
and verifies successor/terminator plus Phi-edge consistency. Add a separate
affine analysis module and phase-2 tiler rather than widening the legacy exact
reduction matcher.

The phase-2 pass recognizes a perfect rectangular 2D nest and proves that each
iteration is independent: the only carried values are IVs, the store subscript
is injective, load/store bases have distinct allocation provenance where
required, and no result escapes except through the store. It rewrites the nest
into tile-i, tile-j, point-i, and point-j loops. Point-loop conditions compare
against both the original upper bound and the tile endpoint, preserving odd
trip counts without arithmetic reassociation.

Legality and profitability return separate decisions and stable reasons. The
pass is considered for `-O2`/`-O3`; each target remains disabled until its
paired benchmark evidence selects a tile size and passes the rollout gates.

## 6. Design Decisions

### Decision 1 — Independent memory loops before reductions

**Decision:** Initial phase 2 accepts only independently iterable affine memory
loops and preserves the original instruction order within each iteration.

**Rationale:** Reordering iterations is valid after no-dependence proof and does
not require integer or floating-point reassociation assumptions.

**Alternatives considered:** General reductions and syntax/opcode-shape
matching were rejected because they cannot prove order, alias, or tail safety.

**Trade-offs:** Coverage is intentionally narrow, but the transformed workload
measures actual cache locality rather than closed-form scalar aggregation.

### Decision 2 — Rebuild and verify CFG metadata

**Decision:** Block-creating transforms must use shared fresh-ID APIs and a full
CFG/predecessor/dominator refresh before fail-closed SSA verification.

**Rationale:** Verifying against stale successor metadata cannot establish the
correctness of a new tiled graph.

**Alternatives considered:** Manual patching of selected vectors was rejected
as fragile and unsuitable for reuse by later transforms.

**Trade-offs:** This adds shared infrastructure but makes the transform and its
mutation tests auditable.

### Decision 3 — Evidence-gated target policy

**Decision:** Use a same-compiler disable control and compare candidate tile
sizes 8, 16, 32, and 64. Default-enable only measured targets.

**Rationale:** Tile size and benefit depend on target cache/code-generation
behavior and cannot be inferred from source shape alone.

**Alternatives considered:** A universal hard-coded 16 was rejected.

**Trade-offs:** Unsupported targets initially retain canonical untiled code.

## 7. Implementation Plan

### Phase 1 — Shared CFG rewrite foundation

- files/modules: `mir.vri`, `mir_cfg.vri`, optimizer context/snapshot modules;
- changes: fresh block/VReg allocation, successor rebuild, full graph refresh,
  stronger terminator/Phi verification, corruption mutation controls;
- dependencies: existing MIR verifier and optimizer transform harness;
- expected result: block-creating passes fail closed on stale or malformed CFG.

### Phase 2 — Affine legality and dependence proof

- files/modules: new `opt/loop_affine.vri`, `compiler/module.list`, `mir_opt.vri`;
- changes: rectangular-domain facts, affine index extraction, allocation
  provenance, injective-store/no-alias checks, stable skip reasons;
- dependencies: Phase 1 and existing loop legality helpers;
- expected result: a read-only classifier proves or rejects every fixture.

### Phase 3 — Real phase-2 tiling

- files/modules: new `opt/loop_tiling.vri`, `mir_opt_pipeline.vri`, retained
  legacy code in `loops_advanced.vri`;
- changes: construct tile/point CFG, Phi edges, tails, and post-transform
  refresh/verification; enable only at `-O2`/`-O3` under target policy;
- dependencies: Phases 1–2;
- expected result: supported non-zero/tail fixtures are structurally tiled and
  execute identically to `-O0`.

### Phase 4 — Profitability, control, and native gates

- files/modules: compiler driver/target policy, native pre-loop runner,
  dedicated fixtures and performance contract/artifacts;
- changes: disable control, target tile-size query, deterministic structural,
  differential, negative, mutation, compile-time/code-size, and paired-runtime
  gates;
- dependencies: Phase 3;
- expected result: default enablement is backed by retained target evidence.

### Phase 5 — Integration and closure

- synchronize generated compiler source, run native/full/fixed-point/version
  gates, publish an accepted REPORT, and close the ISSUE only if every criterion
  has direct evidence.

## 8. Compatibility

- Source syntax, ABI, serialized formats, LSP protocol, public APIs, and stdlib
  behavior do not change.
- Untiled output remains the mandatory fallback for unsupported, disabled, or
  unprofitable cases.
- The legacy exact reduction transform and its negative contracts remain
  independently guarded.

## 9. Migration

No source migration is required. Compiler-internal module registration and the
generated self-hosting bundle are synchronized after canonical source changes.

## 10. Validation Plan

- Native group 1 fixtures: multi-operation positive, non-zero lower bound,
  non-empty tail, odd-size combined case, and all legality negatives.
- O0/O2/O3 differential execution over deterministic bound/tail matrices.
- Before/after MIR graph assertions and identity/corrupt-Phi/successor mutation
  controls.
- Paired same-compiler benchmark with warm-up, alternating order, 11 samples,
  median/p95/variance, revision/CPU/power metadata, compile time, and code size.
- Rollout target: at least 5% median benefit, at least 9/11 paired wins, no
  accepted workload regression over 5%, compile-time increase at most 5%, and
  code-size increase at most 10%.
- `./run_tests.sh 1`, affected memory contracts, performance gate,
  `./bin/vir-pass-check`, `./run_tests.sh min`, `./run_tests.sh full`, generated
  sync, and self-host fixed point.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Stale CFG or Phi metadata silently miscompiles | Medium | High | Full graph refresh plus mutation-tested fail-closed verifier |
| Alias/dependence proof is too permissive | Medium | High | Require allocation provenance and reject unknown bases |
| Tiling regresses small loops or code size | Medium | Medium | Separate profitability, explicit thresholds, same-compiler disable control |
| Target evidence is generalized incorrectly | Low | High | Default-disable every unmeasured target and report it separately |
| Concurrent recursion work conflicts in shared MIR files | Medium | Medium | Land shared infrastructure first; rebase the recursion pass; regenerate once |

## 12. Rollback Strategy

Disable phase-2 tiling through its dedicated control/target policy while
retaining the legality and verifier infrastructure. Revert the phase-2 module
without modifying the legacy exact matcher. Never retain a transform after a
correctness, performance, or fixed-point gate failure.

## 13. Exit Criteria

- [x] Initial legality domain and stable negative reasons are implemented.
- [x] Real tile/point CFG supports multiple operations, non-zero bounds, and a
  non-empty tail without constants 16/120 being semantic prerequisites.
- [x] Structural, differential, negative, and mutation gates pass.
- [x] Retained benchmark evidence selects the target tile policy and satisfies
  the documented rollout/regression thresholds.
- [x] CFG/SSA, memory, PRE/loop, CLI, pass architecture, min/full, generated
  sync, and fixed-point gates pass.
- [x] Compiler version is bumped exactly once from verified official baseline
  lineage for `VIRC-ISS-0027`.
- [x] An ACCEPTED REPORT maps all `VIRC-ISS-0027` criteria and concludes
  `READY_FOR_CLOSE` before the ISSUE is closed.

## 14. Related Papers

- `VIRC-ISS-0027`
- `VIRC-ISS-0001`
- `VIRC-RPT-0027`
- `VIRC-SPC-0008`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Created from a fresh source/test audit, advanced through REVIEW and APPROVED, and activated for implementation |
| 2026-10-13 | Implemented the affine legality model and verified tile/point CFG with tail support; structural, negative, mutation, integration, generated-sync, and fixed-point gates pass |
| 2026-10-13 | Replaced the pilot benchmark with the retained 2048x2048 locality workload; tile 32 passed all rollout thresholds with 42.041% median benefit and 11/11 paired wins |
| 2026-10-13 | Linked VIRC-RPT-0071 |
| 2026-10-13 | Completed after compiler 2026.2.8, accepted report, fixed point, and 879/879 min plus 1339/1339 full verification |
