---
id: "VIR-PLN-0005"
type: "PLAN"
domain: "VIR"
title: "Specify symbol-directed declaration-group resolution"
status: "COMPLETED"
created: "2026-10-14"
updated: "2026-10-14"
owners:
  - "VIR"
components:
  - "language-specification"
  - "declaration-groups"
  - "name-resolution"
  - "lexical-scope"
  - "derived-guidance"
related:
  issues:
    - "VIR-ISS-0020"
  plans: []
  reports:
    - "VIR-RPT-0005"
supersedes: null
superseded_by: null
tags:
  - "declarations"
  - "assignment"
  - "symbol-resolution"
  - "shadowing"
  - "indentation-independent"
---

# VIR-PLN-0005 — Specify symbol-directed declaration-group resolution

## 1. Objective

Define and activate one deterministic, source-order, symbol-directed contract
for classifying `name = expr` as declaration or assignment, preserve grouped
`var`/`let`/`const` declarations without semantic indentation, synchronize the
English/Vietnamese language specifications and derived Vir guidance, and close
`VIR-ISS-0020` with auditable verification evidence.

## 2. Source Issues

- VIR-ISS-0020

## 3. Scope

### In Scope

- `VIR-SPC-0017` and `VIR-SPC-0018` declaration-group and reassignment rules;
- active group start, candidate grammar, continuation, and termination;
- source-position lexical lookup and left-to-right visibility;
- inherited `var`/`let`/`const` kind for unresolved candidates;
- assignment to current/outer bindings, terminal mutability errors, and
  explicit shadowing;
- typed and destructuring declaration forms, compound/field/index assignment
  boundaries, and unknown simple assignment outside an active group;
- synchronized syntax and clean-code skill references;
- paper lifecycle, bilingual parity checks, and static conformance evidence.

### Out of Scope

- compiler/parser/semantic implementation tracked by `VIRC-ISS-0074`;
- `.vri` regression fixtures that the current compiler cannot yet accept with
  normative semantics;
- parameter-group `in`/`ref`/`out` resolution;
- member-call, UFCS, import, or namespace shadowing;
- ABI, IR, backend, runtime, standard-library API, or compiler-version changes.

## 4. Current Architecture

The active v3.6.0 English and Vietnamese language specifications define newline
and `;` as unified separators. Grouped declarations end at the next keyword or
context boundary, while the following reassignment section uses the same bare
`identifier = expression` token shape. Neither specification defines lookup,
inheritance, no-fallback, shadowing, or source-order classification.

The native parser currently uses raw token columns to split groups. Semantic
pass 3 already looks up ordinary assignments and registers unresolved names as
implicit mutable locals, while declaration-group children are processed
left-to-right. Module pass 2 pre-registers selected symbols, so implementation
must eventually distinguish symbol existence from visibility at the candidate's
source position. These implementation changes remain owned by
`VIRC-ISS-0074`.

## 5. Proposed Architecture

The specification defines a declaration mode opened by `var`, `let`, or
`const`. The parser-facing grammar recognizes a maximal sequence of binding
candidates separated by newline or `;`; semantic classification processes that
sequence left-to-right using the lexical environment at each candidate's source
position.

The keyword-bearing head is an explicit declaration. A later bare
`name = expr` assigns when `name` is already accessible and otherwise declares
a new binding with the active mode's kind. Assignment errors are terminal.
Indentation never participates. A new declaration keyword starts another mode;
a non-candidate statement or context boundary ends it.

The broad bilingual specs become v3.7.0. Derived agent guidance summarizes the
same contract. No compiler source or generated artifact changes in this PLAN.

## 6. Design Decisions

### Decision 1 — Symbol-directed bare candidates

**Decision:** Resolve every bare `name = expr` at its exact source position.
An accessible symbol selects assignment; absence selects declaration with the
active group kind, or implicit mutable `var` when no group is active.

**Rationale:** This preserves both grouped declarations and ordinary assignment
without commas, new delimiters, or indentation semantics, and matches the
existing implicit-local direction outside groups.

**Alternatives considered:** indentation, mandatory commas, mandatory repeated
keywords, and purely syntactic declaration classification.

**Trade-offs:** Classification depends on lexical visibility and therefore must
be source-order deterministic across compiler, LSP, and other tools.

### Decision 2 — Assignment failure is terminal

**Decision:** Once an accessible symbol selects assignment, mutability,
assignability, and type failures are reported as assignment errors. Resolution
never retries the candidate as a declaration.

**Rationale:** Fallback would make an error silently create a new binding and
would allow formatting or symbol-table differences to change meaning.

**Alternatives considered:** fallback declaration for immutable, non-value, or
type-incompatible targets.

**Trade-offs:** Intentional shadowing needs an explicit declaration form.

### Decision 3 — Bare outer names assign; explicit forms shadow

**Decision:** A bare candidate resolving to an outer-scope binding assigns that
binding. A keyword-bearing declaration always declares in the current scope;
unambiguous typed or destructuring declaration candidates follow their explicit
declaration rules.

**Rationale:** Both assignment and shadowing receive deterministic spellings.

**Alternatives considered:** implicit shadowing whenever the current scope lacks
the name.

**Trade-offs:** Existing code that intended bare implicit shadowing must add a
declaration keyword or another explicit declaration form.

### Decision 4 — Candidate shape, not indentation, owns the boundary

**Decision:** The active group continues across simple binding candidates,
including candidates classified as assignment. A new declaration keyword
starts a new group. A non-candidate statement, `end`/`end.`, or context end
terminates the group. Blank lines/comments do not affect classification.

Typed simple bindings and destructuring patterns are declaration-only forms.
Compound assignment and field/index assignment are assignment statements, not
binding candidates, and terminate the active group before ordinary statement
parsing.

**Rationale:** This preserves the user's multiline form and supplies a grammar
boundary that all tools can implement without reading columns.

**Alternatives considered:** let declaration mode persist through arbitrary
statements until the next keyword or context end.

**Trade-offs:** A compound or structured assignment ends inherited
`let`/`const` mode; a later bare unknown name follows ordinary implicit-`var`
semantics unless a new declaration keyword is written.

### Decision 5 — Left-to-right visibility

**Decision:** Classify and resolve each candidate before making a newly declared
name visible to later candidates. Resolve a new declaration's initializer
before registering the new binding. Later value declarations do not influence
earlier candidates merely because an implementation pre-registers symbols.

**Rationale:** This matches ordered group evaluation, avoids self-reference,
and prevents compiler pass architecture from becoming language semantics.

**Alternatives considered:** whole-group or whole-module hoisting for value
bindings.

**Trade-offs:** Implementations with eager symbol registration need an explicit
source-position visibility filter.

## 7. Implementation Plan

### Phase 1 — Normative bilingual specification

- files/modules: `VIR-SPC-0017`, `VIR-SPC-0018`;
- changes: add candidate grammar, classification algorithm, boundary,
  visibility, shadowing, no-fallback, and examples; bump both to v3.7.0;
- dependencies: `VIR-ISS-0020` decisions and v3.6.0 §1.0/§5;
- expected result: one equivalent ACTIVE contract in English and Vietnamese.

### Phase 2 — Derived guidance synchronization

- files/modules: Vir syntax core reference and clean-code declaration reference;
- changes: replace indentation-shaped declaration advice with semantic rules
  and canonical examples;
- dependencies: Phase 1 normative wording;
- expected result: agent-facing guidance cannot reintroduce indentation as
  semantics or misclassify assignment.

### Phase 3 — Static conformance and lifecycle closure

- files/modules: ISSUE, PLAN, REPORT, registry;
- changes: verify metadata/version/history, required normative phrases,
  bilingual decision parity, no compiler diff owned by this issue, and VPS
  validation; create and accept report;
- dependencies: Phases 1–2;
- expected result: `VIR-ISS-0020` closes with `READY_FOR_CLOSE`, while
  `VIRC-ISS-0074` remains open for implementation.

## 8. Compatibility

- The contract intentionally changes the normative interpretation of bare
  candidates that currently depend on indentation.
- Bare assignment to an accessible outer binding is preserved as assignment;
  intentional shadowing must use an explicit declaration form.
- Bare unresolved assignment outside a declaration group remains an implicit
  mutable `var`, preserving current compiler/source practice.
- ABI, serialized formats, LSP protocol, runtime, and stdlib APIs are unchanged
  by this specification-only PLAN.
- Compiler and LSP behavioral compatibility will be evaluated during the linked
  implementation work, not claimed here.

## 9. Migration

Programs that rely on indentation to distinguish declaration from assignment
must remove that assumption. Use an explicit `var`/`let`/`const` declaration to
force a new binding or shadow an outer binding. Use bare `name = expr` when the
intent is assignment if a visible binding exists.

## 10. Validation Plan

- verify `VIR-SPC-0017` and `VIR-SPC-0018` both report v3.7.0, updated date,
  reciprocal paper links, and revision-history entries;
- search both specs for every decision keyword and example outcome;
- compare English/Vietnamese numbered rules manually for semantic parity;
- verify syntax and clean-code references state indentation independence,
  source-order lookup, terminal assignment failure, and explicit shadowing;
- verify no compiler, generated-source, test, ABI, or runtime change is
  attributed to this language issue;
- run `git diff --check`, `./paper registry --check`, and `./paper validate`;
- create an accepted REPORT mapping evidence to every issue criterion.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| English and Vietnamese rules drift | Medium | High | Use identical numbered decisions and parity probes |
| Module pre-registration is mistaken for source visibility | Medium | High | Normatively require source-position lookup and keep compiler work in VIRC-ISS-0074 |
| Derived guidance preserves indentation as semantic | Medium | Medium | Update both syntax and declaration references in the same change |
| Spec closes before compiler conforms | Medium | High | Keep VIRC-ISS-0074 OPEN and state implementation is a separate closure gate |

## 12. Rollback Strategy

Before acceptance, revert the v3.7.0 normative additions, derived guidance, and
paper state together. If contradictory evidence appears after acceptance,
reopen `VIR-ISS-0020`, add a new recorded SPEC revision, and never silently
rewrite the accepted report or revision history.

## 13. Exit Criteria

- [x] English and Vietnamese v3.7.0 contracts are ACTIVE and semantically
  equivalent.
- [x] Candidate, lookup, inheritance, no-fallback, shadowing, boundary, typed,
  destructuring, compound/structured assignment, and outside-group behavior are
  all explicit.
- [x] Derived Vir guidance is synchronized.
- [x] Every `VIR-ISS-0020` acceptance criterion has direct evidence.
- [x] Registry/VPS/diff validation passes.
- [x] REPORT is ACCEPTED with `READY_FOR_CLOSE`; `VIR-ISS-0020` is CLOSED and
  `VIRC-ISS-0074` remains OPEN.

## 14. Related Papers

- `VIR-ISS-0020` — source language issue.
- `VIRC-ISS-0074` — separate compiler conformance implementation.
- `VIR-SPC-0017` / `VIR-SPC-0018` — bilingual normative specifications.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-14 | Created, reviewed, approved, and activated to specify source-order symbol-directed declaration-group resolution under VIR-ISS-0020. |
| 2026-10-14 | Linked VIR-RPT-0005 |
| 2026-10-14 | COMPLETED after bilingual v3.7.0 activation, derived-guidance synchronization, accepted report, and issue closure. |
