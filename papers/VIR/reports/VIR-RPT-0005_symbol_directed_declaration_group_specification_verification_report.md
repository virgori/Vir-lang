---
id: "VIR-RPT-0005"
type: "REPORT"
domain: "VIR"
title: "Symbol-directed declaration-group specification verification report"
status: "ACCEPTED"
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
  plans:
    - "VIR-PLN-0005"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "declarations"
  - "assignment"
  - "symbol-resolution"
  - "shadowing"
  - "indentation-independent"
---

# VIR-RPT-0005 — Symbol-directed declaration-group specification verification report

## 1. Executive Summary

`VIR-ISS-0020` is normatively resolved. `VIR-SPC-0017` and `VIR-SPC-0018`
are ACTIVE at v3.7.0 with equivalent English/Vietnamese rules for active
declaration mode, binding candidates, source-position lookup, inherited
`var`/`let`/`const`, terminal assignment errors, explicit shadowing,
left-to-right visibility, indentation-independent boundaries, typed and
destructuring declarations, compound/structured assignment boundaries, and
implicit mutable `var` outside a declaration group.

Derived syntax and clean-code guidance is synchronized. Static parity, example
coverage, diff hygiene, registry synchronization, and VPS validation pass.
Compiler conformance remains intentionally open under `VIRC-ISS-0074`; no
compiler source, generated artifact, runtime, ABI, or `.vri` fixture was changed
by this language-specification work.

## 2. Source Issues

- VIR-ISS-0020

## 3. Source Plans

- VIR-PLN-0005

## 4. Implementation Summary

- Bumped `VIR-SPC-0017` and `VIR-SPC-0018` from v3.6.0 to v3.7.0 with
  2026-10-14 metadata and revision-history entries.
- Replaced the generic separator boundary claim with a construct-owned grammar
  boundary and added §5.1.1 in both languages.
- Defined eight equivalent classification/visibility rules and three
  equivalent group-boundary rules.
- Added normative examples for indentation equivalence, assignment between new
  members, `let` inheritance, `const` same-line separation, immutable failure,
  outer assignment, explicit shadowing, typed declaration, and destructuring.
- Defined unresolved bare assignment outside an active group as implicit
  mutable `var`, preserving existing compiler/source practice.
- Synchronized Vir syntax and clean-code guidance.
- Added and linked `VIR-PLN-0005` and this report while leaving
  `VIRC-ISS-0074` open.

## 5. Changes by Component

### `papers/VIR/specs/`

- change: bilingual language specs advanced to v3.7.0 with the complete
  declaration-group resolution contract;
- reason: remove the §5.3/§5.4 ambiguity without semantic indentation or a new
  separator;
- impact: language/tool authors now have a deterministic source-order contract.

### `.agents/skills/vir-syntax/` and `.agents/skills/vir-clean-code/`

- change: derived references now state lookup, inheritance, no-fallback,
  explicit shadowing, implicit outside-group `var`, and non-semantic
  indentation;
- reason: prevent agent-generated/reviewed code from reintroducing the old
  indentation convention;
- impact: canonical formatting may indent for readability but cannot change
  semantics.

### `papers/VIR/issues`, `plans`, `reports`, and registry

- change: completed the trace chain for `VIR-ISS-0020` and retained the
  reciprocal dependency on `VIRC-ISS-0074`;
- reason: satisfy VPS lifecycle and keep language design separate from compiler
  implementation;
- impact: language closure does not falsely claim compiler conformance.

## 6. Deviations from Plan

No material deviations from the approved plan.

The PLAN deliberately excluded `.vri` conformance fixtures because the current
parser behavior is the subject of open `VIRC-ISS-0074`. Verification therefore
uses normative parity and repository paper gates rather than claiming execution
of semantics the compiler has not implemented yet.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| English SPEC metadata/version/history | PASS | ACTIVE `VIR-SPC-0017` v3.7.0, updated 2026-10-14, revision row present |
| Vietnamese SPEC metadata/version/history | PASS | ACTIVE `VIR-SPC-0018` v3.7.0, updated 2026-10-14, revision row present |
| Numbered semantic-rule parity | PASS | `english_rules=8`, `vietnamese_rules=8` |
| Group-boundary parity | PASS | `english_boundaries=3`, `vietnamese_boundaries=3` |
| Normative example coverage | PASS | both specs contain indentation-pair, mixed assignment/declaration, immutable failure, outer/shadowing, typed/destructuring, and same-line `const` examples |
| Derived guidance synchronization | PASS | syntax and clean-code references contain source-order lookup, terminal errors, explicit shadowing, and indentation independence |
| Scoped whitespace/diff check | PASS | `git diff --check` returned no findings for all task-owned paths |
| Registry synchronization | PASS | `./paper registry --check` reports synchronized |
| VPS validation | PASS | final gate: `326 production paper(s), 3 example paper(s)` |

### Regression

The new rules preserve unified newline/`;` separators and current implicit bare
mutable locals while removing source-column meaning. Same-line forms remain
guarded by `;`; compound, field, index, and swizzle assignments remain ordinary
assignment statements and never become declarations. No compiler/runtime path
was modified, so this report makes no execution-conformance claim.

### Conformance

English and Vietnamese §5.1.1 carry the same candidate grammar, eight ordered
classification rules, three boundaries, and outcome examples. Both §5.3 and
§5.4 point back to the new contract. Version/title/date/revision metadata agree
with the registry.

## 8. Acceptance Criteria

- [x] `VIR-PLN-0005` defines normative change, compatibility, bilingual sync,
  examples, derived guidance, and verification.
- [x] ACTIVE English and Vietnamese v3.7.0 specs define one unambiguous
  declaration-group grammar and semantic classification rule.
- [x] §5.1.1 defines group start, continuation, termination, and new declaration
  keywords.
- [x] Bare candidates use source-order lookup, assignment for accessible
  symbols, and inherited declaration kind when unresolved.
- [x] Invalid assignment to immutable/non-assignable symbols is terminal with
  no declaration fallback.
- [x] Bare outer-scope assignment and explicit declaration shadowing are
  distinguished normatively and by example.
- [x] Keyword-bearing declarations are forced declarations independent of an
  outer same-named binding.
- [x] Indentation is explicitly formatting-only and both layouts have identical
  semantics.
- [x] Later/pre-registered declarations cannot alter earlier source-position
  classification.
- [x] Typed/destructuring candidates, compound/field/index/swizzle assignment,
  and unknown bare assignment outside an active group are defined.
- [x] Normative examples cover all requested `var`/`let`/`const`, assignment,
  failure, outer/shadowing, `;`, and indentation-equivalence cases.
- [x] Both SPEC versions/revision histories are updated and this accepted report
  maps evidence to every criterion.

## 9. Known Limitations

- The current compiler still uses indentation for declaration-group boundaries;
  implementation, executable regression coverage, generated-source sync, and
  compiler versioning remain under `VIRC-ISS-0074`.
- LSP, formatter, and syntax-highlighting conformance were not verified because
  no corresponding implementation change is part of this language issue.
- The worktree already contained unrelated compiler/backend changes before
  this PLAN. Task-owned edits were restricted to VIR papers, the registry, and
  derived skill guidance; this report does not treat the dirty worktree as
  evidence for or against those unrelated changes.

## 10. Remaining Work

Implement and verify the v3.7.0 contract under existing `VIRC-ISS-0074`. No
remaining normative work is known for `VIR-ISS-0020`.

## 11. Conclusion

ACCEPTED — READY_FOR_CLOSE

## 12. Related Papers

- `VIR-ISS-0020` — source language issue.
- `VIR-PLN-0005` — specification plan.
- `VIR-SPC-0017` / `VIR-SPC-0018` — ACTIVE bilingual v3.7.0 contracts.
- `VIRC-ISS-0074` — open compiler conformance implementation.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-14 | Accepted after bilingual v3.7.0 parity, normative example coverage, derived-guidance synchronization, diff hygiene, registry synchronization, and VPS validation passed. |
