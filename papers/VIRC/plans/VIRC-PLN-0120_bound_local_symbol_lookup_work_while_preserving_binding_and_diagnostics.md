---
id: "VIRC-PLN-0120"
type: "PLAN"
domain: "VIRC"
title: "Bound local symbol lookup work while preserving binding and diagnostics"
status: "COMPLETED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0140"
  plans:
    - "VIRC-PLN-0121"
  reports:
    - "VIRC-RPT-0147"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0120 — Bound local symbol lookup work while preserving binding and diagnostics

## 1. Objective

Fix the wide-scope name and inference bottleneck in VIRC-ISS-0140.
Index Pass 3 local name lookups and make Pass 5 use canonical
`BindingId` for verified resolved references. Preserve declaration
identity, inferred types and diagnostics. Qualify this work before
starting the Pass 7 change in VIRC-PLN-0121.

## 2. Source Issues

- VIRC-ISS-0140

## 3. Scope

### In Scope

- Non-global name lookup in Pass 3 and the current Pass 5 inference
  walk, registration and type updates.
- A bounded differential oracle, a deterministic work-count gate
  and serial native measurements.

### Out of Scope

- Changes to grammar, visibility rules, declaration identity, diagnostic
  policy, Pass 6 type checking, Typed HIR contracts or backend behavior.
- Pass 7 error-flow collection, which belongs to VIRC-PLN-0121.

## 4. Current Architecture

`names/lookup.vri` searches local symbol vectors forward. The first
equal name in the innermost applicable scope wins. Exact-scope
duplicate checks use the same forward order. Registration appends
symbols, including implicit assignment targets that may be added to
both the active scope and its enclosing function. Global lookup
has separate module and import rules.

`binding_identity.vri` assigns a generation and dense ID to a
declaration. Pass 3 stamps supported references from resolved symbol
declarations. Some constructs lack a canonical declaration reference
in this path, including cases where a symbol carries no declaration
AST. Pass 5 rebuilds the active scope chain and infers into a different
set of local symbol entries. Its registration first consults the
existing lookup result and may reuse a previously visible entry.
It also walks expressions before publishing the declaration's
inferred type. Some helper paths, such as tuple return inference,
evaluate expressions from a callee AST in the caller's current
inference context.

The .60 measurements for 600, 1,200 and 2,400 groups were 6.644,
21.816 and 78.916 ms in Pass 3 and 5.825, 20.318 and 76.731 ms in
Pass 5. This is the [qualified baseline](../../../docs/evidence/acceptance-2026-12-11/semantic-scaling-60/README.md).

## 5. Proposed Architecture

For Pass 3, add a growable per-scope index that returns the first
equal-name symbol in the existing append order. Keep the ordered
scope vector authoritative for iteration. Use the existing scope
parent chain and global lookup at its root. Build indexes only for
active semantic lookups that benefit from them and reconcile appends
in order. Construction and subsequent lookups must see registrations
to the enclosing function as well as to the current scope. Hash equal
name bytes consistently across runtime string representations and
confirm equality with the existing comparator. Preserve the identity
comparison in callers that use it.

For Pass 5, use a generation-scoped table keyed by `BindingId` for
verified resolved references. Publish the association with the
current Pass 5 symbol or inferred-type slot at the existing
registration event. Read the current value from that slot and keep
updates in the original traversal order. Associate a canonical ID
with the same inferred value and update target as the legacy Pass 5
binding, including proven cases in which registration reuses a slot.
Use the indexed name path for registration and compatibility queries
where canonical identity coverage or equivalent inference context
is unavailable. Keep that path explicit and count its uses.

Validate the binding generation, ownership of the inference frame
and declaration/activation point for direct reads and writes.
Treat known legacy reconstruction cases, including unstamped binders,
unset type slots and evaluation under a different caller context,
as separate verification cases. If exact compatibility requires a
change to semantic ownership or the scope of the migration, return
that design decision to the user before proceeding.

The indexes and binding associations are scratch owned by the
semantic session or pass that creates them. Ensure that rebuilding a
scope, ending a pass or starting a subsequent IDE request cannot
leave a live reference into expired storage.

## 6. Design Decisions

### Decision 1 — Pass 5 lookup key

The user selected direct Pass 5 lookup by `BindingId` on 2026-12-11.
Pass 3 retains name resolution ownership. The Pass 5 compatibility
path serves queries with missing facts or a different evaluation
context until an exact mapping is proven.

An indexed name lookup for every Pass 5 reference was considered.
The selected design removes repeated name resolution for resolved
references. It requires explicit validation of the Pass 5 symbol or
type target because the pass rebuilds scopes and updates types
incrementally.

### Decision 2 — Scope-index equivalence

Keep declaration order, visibility filtering, registration semantics
and the semantic facts contract. Treat a failing differential check
as a gate failure. Changes to existing binding behavior require a
separate approved scope.

## 7. Implementation Plan

### Phase 1 — Capture lookup and type-update parity

Pin the qualified .60 binary and source. Capture legacy lookup outcomes
at identical traversal points and chosen declaration identities in
`names/lookup.vri`, `names/walk_decl.vri`, `names/walk_expr.vri` and
`infer/{context,expr,walk,calls}.vri`. Capture inferred types and
type-update destinations before migrating any lookup. Inventory
stamped references, missing IDs, synthetic binders and context-switched
helper calls. Compare declaration source identity across builds
and exact legacy symbol selection within the same replay.

### Phase 2 — Index Pass 3 and bound Pass 5 compatibility work

Place the index alongside the scope and symbol lookup code. Wire
Pass 3 chain and exact-scope lookup to it. Preserve vector iteration
and activate scratch only for its session. Connect residual Pass 5
registration and fallback resolution to the equivalent indexed
lookup path. Verify resize, misses, collisions, first declaration,
scope reset and the IDE caller of `pass3_lookup_chain`.

### Phase 3 — Migrate Pass 5 resolved references

Add per-pass ID associations in `sem_pass5_infer.vri` and
`infer/context.vri`. Wire proven reads and update targets in
`infer/expr.vri`, `infer/walk.vri` and eligible calls in
`infer/calls.vri`. Handle ready and unset associations without
publishing an inference type ahead of the baseline. Register any
new module and test fixture in `compiler/module.list`, then sync the
generated bundle using the canonical tool.

### Phase 4 — Qualify before Pass 7 work

Pass the focused gates and publish the 0140 measurements with Pass 7
untouched by this change. Save the qualified 0140-only candidate as
the immediate baseline for 0141.

## 8. Compatibility

Preserve canonical bindings, symbol visibility, inference updates,
typed output and exact diagnostic order, code, severity, message and
span. Keep the AST through LIR stage contract, module rules, ABI,
public interfaces and serialized formats.

## 9. Migration

The lookup state is compiler scratch. Source and artifact formats
require no migration.

## 10. Validation Plan

- Register a native bounded case in `./run_tests.sh perf-hotspots`.
  Record actual name candidates, index probes and indexed appends,
  rehash work, direct ID reads, misses and compatibility-query
  counts. Include hit, miss, collision, resize and different string
  representations. Exercise narrow scopes, many sibling scopes and
  additions to the enclosing function.
- Run `./run_tests.sh semantic-identity` and focused declaration-group,
  shadowing and contextual-selector fixtures. Include the structural
  declaration oracle, late global name, duplicate name, use before
  declaration, sibling isolation, tuple/loop/map binders, scoped
  imports and method/callable fallback. Compare exact diagnostics
  from baseline and candidate in machine mode at the same paths,
  including related information when emitted. Confirm the matched
  behavior on clean repeated runs.
- Replay the original O1 600, 1,200 and 2,400 groups and the
  distinct-name narrow-scope control. Measure three serial alternating
  before/after pairs per size on native macOS ARM64. Use a five-second
  compile and three-second execution deadline as in the baseline.
  Compare Pass 3/5 timing, semantic and end-to-end wall time, CPU,
  peak RSS, stdout and exact Mach-O `__TEXT,__text` bytes.
  Collect diagnostic counters separately from performance samples.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Scope append missed or duplicate order changes | Medium | High | Compare exact hit/miss and first-symbol choices under append, scope reset and shadowing. |
| Pass 5 ID points to the wrong inference slot or publishes too early | Medium | High | Compare resolved IDs, selected legacy slots, update order, inferred facts and diagnostics. |
| Name hashing adds work or retains storage across small scopes | Medium | Medium | Use stage-owned scratch and measure the narrow-scope control and growth work. |

## 12. Rollback Strategy

Keep the .60 binary and source snapshot. Restore the old name
lookup and Pass 5 inference path together if parity fails.
Regenerate the bundle and repeat the focused controls.

## 13. Exit Criteria

- [ ] Every shadow-verified binding and type update matches the
  legacy oracle. The native checks preserve diagnostics, stdout and
  machine code across repeats.
- [ ] The registered deterministic work regression detects the
  legacy flat-scope scans. Candidate lookup and maintenance work
  grows by at most 2.5× on each doubling of the flat fixture.
  Resolved ordinary identifier expressions on that fixture use the
  ID lookup path. Record and explain the residual name queries.
- [ ] Both Pass 3 and Pass 5 median times improve at 2,400 groups.
  Report the three sizes and the narrow-scope CPU and RSS medians.
- [ ] Record the scoped clean release, generated-source sync and
  issue-owned version evidence in the implementation report.

## 14. Related Papers

- VIRC-ISS-0130 records the distinct global lookup optimization.
- VIRC-ISS-0121 records the Typed HIR and semantic facts boundary.
- VIRC-RPT-0146 qualifies the .60 release.
- VIRC-PLN-0121 tracks the subsequent Pass 7 optimization.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Created the plan from the .60 profile and recorded the user's selection of BindingId for Pass 5. |
| 2026-12-11 | Started implementation of the scope index and verified BindingId lookup path. |
| 2026-12-11 | Completed the plan after the standalone semantic identity gate and clean 2026.2.61 release passed. |
| 2026-12-11 | Linked VIRC-PLN-0121 |
| 2026-12-11 | Linked VIRC-RPT-0147 |
