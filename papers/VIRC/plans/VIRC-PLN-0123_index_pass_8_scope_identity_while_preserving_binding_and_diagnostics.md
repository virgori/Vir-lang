---
id: "VIRC-PLN-0123"
type: "PLAN"
domain: "VIRC"
title: "Index Pass 8 scope identity while preserving binding and diagnostics"
status: "COMPLETED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0143"
  plans:
    - "VIRC-PLN-0122"
  reports:
    - "VIRC-RPT-0150"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0123 — Index Pass 8 scope identity while preserving binding and diagnostics

## 1. Objective

Remove repeated scans of prior lexical scope records in Pass 8.
Preserve scope IDs, binding choices and ownership diagnostics. Begin
implementation after the focused 0142-only candidate qualifies.

## 2. Source Issues

- VIRC-ISS-0143

## 3. Scope

### In Scope

- Lookup and insertion for Pass 8 scope identity and its analysis and
  function lifetime.
- Save and restore on nested-function entry and exit.
- Focused ordered parity and three-size native measurements.

### Out of Scope

- Pass 5 BindingId lookup, Pass 7 declaration collection, loan and
  projection indexing, NLL, branch join and loop convergence rules.
- Language scope, ownership and lifetime contracts, serialized AST,
  binding identity and backend behavior.

## 4. Current Architecture

`pass8_enter_binding_scope` in `semantic/borrow/binding.vri` searches
`g_pass8_scope_ids` from its first record for the exact AST node
identity received from the caller. It allocates the next scope ID on
a miss and pushes that ID on the active stack. Exiting a scope pops
the stack and retains the identity record for re-entry. The Pass 8
entry point initializes the outer context. `walk_func.vri` saves its
current scope collection and next ID, runs with a fresh context, then
restores the enclosing one.

On qualified .62, the isolated distinct-scope sequence took 1.199,
4.323 and 15.061 ms at 600, 1,200 and 2,400 entries. Repeating one
scope took 0.135, 0.252 and 0.509 ms. Integrated branch-heavy Pass 8
times were 22.889, 54.025 and 128.064 ms.

## 5. Proposed Architecture

The approved path uses a growable exact-key table from the current
AST node identity to its Pass 8 scope ID. Give each existing analysis
or function context its own table. Save and restore the table, stack
and next ID across nested functions. Match the lifetime of the existing
scope records so that loop re-entry observes prior IDs and the parent
cannot refer to a table after the child context ends.

Assign a new ID only for the first successful insertion during the
existing walk. Hash slot order has no effect on allocation, traversal
or output. Compare the full existing identity when keys collide.
Track occupancy independently of the key or verify that any sentinel
lies outside every supported input. Keep storage proportional to
the scope records of the owning context.

## 6. Design Decisions

### Decision 1 — Scope identity lookup

Status: Approved on 2026-12-11.

A private exact-key hash table is approved because the current
node identity already exists at every call and first-entry order can
stay intact. An alternative numbers scope nodes before the Pass 8
walk and uses a dense index. It adds a traversal and must handle
synthetic or re-entered scopes within the same context. First-entry
scope IDs would still be assigned during the existing walk. The user selected a separate hash table per function on 2026-12-11.

### Decision 2 — Compatibility boundary

Keep the exact node equivalence, the lifetime of records, the
namespace of scope IDs and all existing binding resolution and
diagnostic policy. The scope identity index is independent from
the declaration BindingId and is never used to choose the order of
diagnostics or IDE facts.

## 7. Implementation Plan

### Phase 1 — Capture the 0142-only reference

Once 0142 is qualified, pin that compiler for direct before/after
comparison. Retain qualified .62 for semantic parity. Extend the
evidence probe with a test-only scan oracle and trace exact
scope ID decisions, nested-context restoration and operation counts.
Pin focused structured diagnostic and IDE outputs.

### Phase 2 — Replace scope membership lookup

Implement the approved structure in the Pass 8 context and binding
modules. Wire initialization in `sem_pass8_borrow.vri` and
save/restore in `borrow/walk_func.vri`. Keep the walk, stack operations
and next ID rules. Compare every changed lookup against the test-only
oracle. Validate empty, growing, colliding and re-entered scopes.

### Phase 3 — Verify and qualify

Register the scope regression in `./run_tests.sh perf-hotspots` and
sync the canonical sources and generated compiler. Run the selected
memory fixtures and the serial paired benchmark. Record the
immediate baseline, diagnostics parity and clean release validation
in the REPORT.

## 8. Compatibility

Preserve first-entry scope IDs, nested function isolation,
shadowing, ordinary and repeated scope entry, binding and inferred
type facts, and the full ordered diagnostics including primary and
related spans. Preserve ordering of IDE symbol, occurrence and
borrow facts. Positive cases must retain runtime and emitted code.

## 9. Migration

Compiler scratch state is rebuilt on each analysis. Source files,
artifacts and protocol formats require no migration. The completed
compiler change follows the separate internal version policy.

## 10. Validation Plan

- Extend `borrowScopeProbe.vri` for exact lookup and push/pop parity
  at 600, 1,200 and 2,400 distinct siblings, a repeat-one control,
  re-entry of the first and last scopes, initialization of the
  outer analysis and nested function save/restore. Compare every ID
  result against the .62 scan. Count actual lookup and insert work,
  slot probes and entries copied at growth for the selected table,
  or numbering and lookup work for a dense table.
- Register and run the bounded native probe. Select the relevant
  `vir-test` rows from `tests/memory_contract/manifest.tsv` for
  shadowing, a loop branch join and a scope escape, including
  MEM-BOR-020, MEM-BOR-021, MEM-BOR-028, MEM-BOR-LOOP-005,
  MEM-BOR-LOOP-POS-008 and MEM-BOR-SCOPE-005. Add targeted nested
  function and loop scope re-entry controls. Compare `--check` and
  applicable `--ide-semantic` outputs at identical paths. Normalize
  only fields for elapsed time and compare order, spans, related
  notes, symbols and occurrences. Confirm reject exit codes and
  absence of artifacts for negative cases.
- Replay flat and one-branch-per-group inputs at 600, 1,200 and
  2,400 groups on macOS ARM64 at O0 and O1. Run three alternating
  pairs per size against the 0142-only binary with a common sysroot.
  Run one compile or program at a time with the existing five- and
  three-second per-case limits. Record Pass 8 and total semantic
  time, wall time, CPU and peak RSS. Compare stdout and exact Mach-O
  text against the immediate baseline and verify scope and diagnostic
  parity against .62.

## 11. Risks

- Reusing child scratch after context exit could corrupt the parent's
  scope identity. Exercise nested and sibling functions and restore
  the parent before ending the child context.
- Counting only lookups can hide resize or numbering cost. Include
  setup and copied entries in the work count.
- Hash iteration could perturb output. Keep numbering and diagnostics
  tied to the walk and validate ordered results twice on the candidate.

## 12. Rollback Strategy

Restore the .62 scope record collection and scan in Pass 8. Keep the
independently validated 0142 change and regenerate the compiler bundle.

## 13. Exit Criteria

- [x] The registered probe detects .62 scan growth, counts candidate
  setup and indexing work and limits distinct-sibling growth to
  2.5× per doubling. ID decisions match the reference.
- [x] Nested, shadowed and re-entered scopes preserve binding and
  ownership facts and exact diagnostic order. All focused native
  oracles run successfully.
- [x] Three-size serial replay reports Pass 8 time, compile CPU
  and peak RSS and matches native stdout and machine text. At
  2,400 groups Pass 8 improves on the branch-heavy matrix against
  the qualified 0142-only baseline.
- [x] The REPORT records generated-source sync and scoped
  clean release verification prior to issue closure.

## 14. Related Papers

- VIRC-PLN-0122 supplies the qualified 0142-only baseline.
- VIRC-RPT-0148 qualifies .62 for independent semantic parity.
- VIR-SPC-0005 §2.3 governs lexical-scope ownership.
- [Clean .62 profiling evidence](../../../docs/evidence/acceptance-2026-12-11/compile-scaling-62/README.md)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Prepared the proposed architecture and serial validation plan for user review after 0142. |
| 2026-12-11 | Linked VIRC-PLN-0122 |
| 2026-12-11 | Recorded the user's architecture decision. |
| 2026-12-11 | Started implementation with the qualified 2026.2.63 compiler as the immediate reference. |
| 2026-12-11 | Linked VIRC-RPT-0150 |
| 2026-12-11 | Recorded the completed implementation verification gates in VIRC-RPT-0150. |
| 2026-12-11 | Completed after clean 2026.2.64 verification and installation. |
