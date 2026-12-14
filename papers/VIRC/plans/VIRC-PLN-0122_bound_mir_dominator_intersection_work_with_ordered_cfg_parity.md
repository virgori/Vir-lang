---
id: "VIRC-PLN-0122"
type: "PLAN"
domain: "VIRC"
title: "Bound MIR dominator intersection work with ordered CFG parity"
status: "COMPLETED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0142"
  plans:
    - "VIRC-PLN-0123"
  reports:
    - "VIRC-RPT-0149"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0122 — Bound MIR dominator intersection work with ordered CFG parity

## 1. Objective

Remove the repeated walk to function entry from MIR dominator
intersection on serial joins. Preserve the immediate-dominator tree,
ordered dominance frontiers and downstream SSA. Qualify this change
before implementing VIRC-ISS-0143.

## 2. Source Issues

- VIRC-ISS-0142

## 3. Scope

### In Scope

- Immediate-dominator calculation in `compiler/src/ir/mir/mir_cfg.vri`.
- Per-invocation traversal state and the initial build and refresh paths
  that consume the result.
- Ordered CFG and SSA parity and bounded native benchmarks.

### Out of Scope

- Block IDs, predecessor and successor order, frontier construction,
  phi policy, AST → HIR → MIR → LIR, backend scheduling and register
  allocation.
- Pass 8 scope lookup, tracked by VIRC-PLN-0123.

## 4. Current Architecture

The streaming and staged paths build predecessor vectors with
`mir_build_cfg` before calling `mir_compute_dominators`. The pass
currently sweeps blocks in vector order and marks one candidate
predecessor's full ancestor chain during each intersection. It uses
the original block vector to publish dominator children and derive
frontiers. `mir_refresh_cfg` rebuilds edges after CFG changes and calls
the same routine. The isolated predecessor-only probe calls the routine
directly.

On qualified 2026.2.62, 600, 1,200 and 2,400 serial joins took 1.827,
7.095 and 27.644 ms in the isolated pass. The shallow control has
equal block, edge and join counts. Its times were 0.192, 0.379 and
0.932 ms.

## 5. Proposed Architecture

The approved path computes reverse postorder (RPO) from the current
entry for each call using an iterative walk. Build the traversal
adjacency from the current predecessor vectors so the pass continues
to support callers that supply predecessor data directly. The traversal,
ranks and tentative parents are scratch data owned by the call.

Iterate reachable blocks in RPO. Intersect two known predecessor
chains by advancing the node later in RPO toward entry until the two
nodes coincide. Treat an unknown predecessor as unavailable until
its own parent is established. Traverse through parent links of
strictly earlier rank, with entry as the explicit fixed root. Rebuild
scratch on refresh and publish the final parents in the existing block
order. Preserve the current frontier construction and the order of
its outputs. This removes the common-prefix scan on the measured
serial joins. The plan makes no general linear-time claim for
iterative convergence on arbitrary graphs.

## 6. Design Decisions

### Decision 1 — Dominator algorithm

Status: Approved on 2026-12-11.

RPO with rank-based intersection is approved. It keeps the
existing fixed-point model and targets the observed repeated
ancestor work with a limited change to CFG analysis. A
Lengauer–Tarjan replacement offers stronger general complexity
bounds at the cost of additional algorithm state and a larger
parity surface. The user selected RPO on 2026-12-11.

### Decision 2 — Canonical output order

The traversal's work order is internal. Block indices, parent IDs,
child order, frontier order and SSA construction must match
the qualified reference. Reachable dominators also get an independent
small-graph oracle. Any conflict between legacy results and correct
dominance on valid input requires separate review before changing
observable behavior.

## 7. Implementation Plan

### Phase 1 — Freeze the reference

Pin the qualified .62 binary and sysroot. Extend the native
`idomProbe.vri` from the evidence with a test-only .62 reference and
a slow reachable-graph dominator-set oracle on small inputs. Capture
ordered frontiers and dominator children, normalized MIR/phi inputs
and results, binding facts, diagnostics and expected native output.

### Phase 2 — Change intersection and solve order

Implement the approved algorithm in the canonical MIR CFG module.
Keep internal traversal separate from metadata publication. Verify
entry and unreachable cases and the two call paths using the old
and new routines on separate fresh graphs. Collect actual work from
initialization, traversal, fixed-point sweeps and intersections.

### Phase 3 — Qualify and hand off to 0143

Register the probe in `./run_tests.sh perf-hotspots` and the compiler
module registry if needed. Run the focused parity and before/after
matrix. Sync the generated compiler from canonical sources. Pin the
independently qualified 0142-only candidate as the immediate baseline
for VIRC-PLN-0123.

## 8. Compatibility

Preserve parent indices, children and frontier ordering, root and
unreachable markers, and the relationship between phi inputs and
predecessors. Compare ordered normalized MIR and SSA verification,
binding facts and ordered diagnostics on the shared focused source
fixtures. Compare exit status, stdout and exact native text for
successful artifacts at each tested optimization level.

## 9. Migration

The change has no source or artifact format migration. The completed
compiler change follows the repository's separate internal version
allocation and clean release verification.

## 10. Validation Plan

- Compare exact parent, dominator-child and frontier lists against .62.
  Exercise empty and singleton graphs, a nonzero entry, dead blocks
  with and without edges into live joins, high fan-in, block
  permutations, a self-loop, nested loops and an irreducible SCC.
  Use the small dominator-set oracle on reachable nodes. Exercise
  `mir_refresh_cfg` after changing edges and compare normalized SSA
  and `mirVerifyCfgSsa` results.
- Run the serial and shallow native probes at 600, 1,200 and 2,400
  joins. Count actual traversal and predecessor visits, sweeps and
  intersection steps. The work oracle must fail the old quadratic
  path and count setup and graph exploration in the candidate.
- Replay flat and one-branch-per-group inputs at all three sizes on
  macOS ARM64 at O0 and O1. Use three alternating baseline/candidate
  pairs per size with rotated input order, one compile or execution
  at a time. Apply the existing five-second compile and three-second
  execution budgets to this corpus. Record isolated dominator
  timings, lowering and end-to-end wall time, CPU and peak RSS.
  Compare exact stdout and Mach-O `__TEXT,__text` with the same
  input, sysroot and optimization level. Check a width-32 scoped
  control on the same matrix to detect a regression on ordinary CFGs.
- Re-run `./run_tests.sh perf-hotspots` and the scoped native oracle
  on the qualified candidate. Record the precise commands, source
  and binary hashes, raw samples and test counts in the REPORT.

## 11. Risks

- RPO memoization could reuse ranks after a CFG rewrite. Compute ranks
  for each invocation and include refreshed edges in the parity suite.
- RPO order could leak into ordered children, frontiers or phi operands.
  Use existing vector order at publication and compare ordered results.
- Frontier cost or other lowering stages may still dominate end-to-end.
  Attribute the result through isolated pass timings and actual work.

## 12. Rollback Strategy

Restore the .62 dominator solver and its scratch state while retaining
previously verified changes. Regenerate the compiler bundle and rerun
the focused graph and native checks.

## 13. Exit Criteria

- [x] The registered probe catches the .62 growth and measured
  dominator work grows at most 2.5× per doubling on serial joins.
- [x] Dominators, ordered children and frontiers match the .62
  oracle and reachable dominance passes the independent small-graph
  check. CFG refresh and SSA tests pass.
- [x] Three-size serial replay records isolated and end-to-end
  measurements, CPU and RAM. At 2,400 serial joins the isolated
  pass improves over .62. Binding, diagnostics, stdout and machine
  text match on the scoped tests.
- [x] The 0142-only baseline is qualified and the REPORT records
  clean release evidence before issue closure.

## 14. Related Papers

- VIRC-RPT-0148 qualifies the .62 compiler.
- VIRC-PLN-0123 uses the isolated 0142 candidate as its baseline.
- [Clean .62 profiling evidence](../../../docs/evidence/acceptance-2026-12-11/compile-scaling-62/README.md)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Prepared the proposed architecture and serial validation plan for user review. |
| 2026-12-11 | Linked VIRC-PLN-0123 |
| 2026-12-11 | Recorded the user's architecture decision and started implementation. |
| 2026-12-11 | Linked VIRC-RPT-0149 |
| 2026-12-11 | Recorded completed candidate gates in VIRC-RPT-0149. |
| 2026-12-11 | Completed after the clean 2026.2.63 release and ordered parity gates passed. |
