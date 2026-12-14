---
id: "VIRC-PLN-0059"
type: "PLAN"
domain: "VIRC"
title: "Implement payload enum free-function UFCS compatibility"
status: "COMPLETED"
created: "2026-10-16"
updated: "2026-10-16"
owners:
  - "compiler"
components:
  - "semantic-analysis"
  - "type-checker"
  - "ufcs"
  - "enum"
related:
  issues:
    - "VIRC-ISS-0077"
  plans: []
  reports:
    - "VIRC-RPT-0077"
supersedes: null
superseded_by: null
tags:
  - "ufcs"
  - "payload-enum"
  - "type-compatibility"
  - "regression"
---

# VIRC-PLN-0059 — Implement payload enum free-function UFCS compatibility

## 1. Objective

Make free-function UFCS use the same nominal compatibility rule for payload
enum receivers that direct calls already use, while preserving strict
rejection of incompatible enum types and all higher-priority callable tiers.

## 2. Source Issues

- `VIRC-ISS-0077` — free-function UFCS rejects payload enum receivers with a
  spurious `E3001`.

## 3. Scope

### In Scope

- the priority-3 free-function UFCS parameter-zero compatibility path;
- payload enum receiver identity, including erased implementation enums used
  through parameterized public types such as `Result of (T, E)`;
- structured expected/actual type evidence for genuine nominal mismatches;
- positive direct/UFCS parity, negative cross-enum rejection, and stdlib Result
  receiver regressions;
- generated compiler synchronization, calendar-version bump, fixed point, and
  native regression gates required for compiler completion.

### Out of Scope

- selective-import dependency closure in AST-to-MIR (`VIRC-ISS-0078`);
- the legacy `error` keyword/direct-call collision (`VIRC-ISS-0079`);
- general overload ranking for multiple same-named free functions;
- language-spec or stdlib API changes;
- Windows native execution and release verification retained by
  `VIRC-ISS-0075`.

## 4. Current Architecture

`pass6_check_method_call` resolves primitive parameter-zero types through
`pass6_resolve_ffi_type`. When that returns `Void`, its nominal fallback calls
`pass6_find_entity_ast` only. A declared enum parameter therefore falls through
to unconditional `E3001`, even though `pass6_find_enum_ast`, receiver type
strings, and `pass6_type_strings_compatible` are already available in the same
typecheck subsystem. Direct calls do not take this entity-only UFCS branch.

## 5. Proposed Architecture

Retain the existing priority order and primitive path. In the nominal fallback,
recognize either an entity or enum declaration, obtain the receiver's nominal
type string once, and compare through the existing type-string compatibility
service. On mismatch, populate the diagnostic context with the selected
function name plus expected and actual nominal types before emitting `E3001`.

## 6. Design Decisions

### Decision 1 — Extend the existing nominal fallback

**Decision:** Treat a resolved enum declaration as a nominal UFCS parameter-zero
type alongside a resolved entity declaration.

**Rationale:** `VIR-SPC-0023` requires ordinary call compatibility after receiver
injection. Reusing the existing enum registry and type-string comparator keeps
the change local and preserves generic argument handling.

**Alternatives considered:** Classifying all enums as primitive `TypeKind.Enum`
would erase nominal identity and could accept unrelated enums. Adding a Result
special case would violate the generic compiler contract.

**Trade-offs:** The patch deliberately does not redesign same-name free-function
candidate filtering; compatibility is evaluated after the existing candidate
has been selected.

### Decision 2 — Preserve fail-closed mismatch diagnostics

**Decision:** Continue emitting `E3001` at the receiver span and attach expected
and actual nominal type strings when both are known.

**Rationale:** This proves the new enum path does not weaken mismatch rejection
and makes the diagnostic actionable.

**Alternatives considered:** Accepting all enum-valued receivers by
`TypeKind.Enum` was rejected because it conflates distinct nominal enums.

**Trade-offs:** Primitive mismatch sites retain their current diagnostic
payload and are outside this focused change.

## 7. Implementation Plan

### Phase 1 — Semantic compatibility

- files/modules: `compiler/src/semantic/typecheck/walk_method.vri`.
- changes: add enum lookup to the nominal fallback and preserve type evidence.
- dependencies: existing `typecheck_enums`, `typecheck_type_str`, and diagnostic
  context services.
- expected result: valid payload enum receivers resolve; incompatible enums
  remain rejected with `E3001`.

### Phase 2 — Regression coverage

- files/modules: focused fixtures under `tests/strict_v2/` and Group 11 entries
  in `run_tests.sh`.
- changes: direct/UFCS parity, cross-enum negative coverage, stdlib Result
  receiver operations, and selective-import semantic check.
- dependencies: `VIR-SPC-0023`, active `result` registry and implementation.
- expected result: focused fixtures and the complete UFCS group pass.

### Phase 3 — Completion gates

- files/modules: generated bundle, compiler version record, ISSUE and REPORT.
- changes: synchronize from canonical modules, bump exactly once, rebuild,
  verify fixed point and regression suites, and record reproducible evidence.
- dependencies: verified official `2026.2` baseline and version ledger.
- expected result: generated/source parity and an accepted completion report.

## 8. Compatibility

- Source compatibility improves: valid enum receiver calls formerly rejected
  now compile.
- No parser, ABI, serialized-format, LSP protocol, or public API change.
- Existing method and callable-field shadowing remains terminal and unchanged.
- Incompatible nominal enum receivers remain source errors.

## 9. Migration

No migration is required. Direct calls remain valid; callers may adopt the
canonical receiver spelling after upgrading the compiler.

## 10. Validation Plan

- compile and run the direct and dotted minimal payload-enum fixtures;
- compile the real selective-import Result receiver fixture with `--check`;
- compile and run the include-based Result receiver operation matrix;
- require structured `E3001` with correct source line and expected/actual enum
  types for the cross-enum negative fixture;
- run `./run_tests.sh 11`, module/pass checks, generated-source and version
  policy checks, fixed point, and repository regression suites;
- preserve `VIRC-ISS-0078` as the expected blocker for full lowering of the
  selective-import Result fixture.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Enum acceptance becomes structural rather than nominal | Low | High | Require base-name and full type-string compatibility plus a cross-enum negative fixture |
| Higher-priority callable behavior changes | Low | High | Run the complete Group 11 shadowing and ambiguity matrix |
| Generated bundle absorbs unrelated dirty-tree work | Medium | Medium | Generate only through the canonical sync tool, inspect the resulting diff, and preserve all pre-existing changes |
| Selective-import fixture fails after semantic success | High | Low | Use `--check` for 0077 and retain full lowering under `VIRC-ISS-0078` |

## 12. Rollback Strategy

Revert only the enum lookup/diagnostic-context lines and the four Group 11
registrations, then regenerate the compiler bundle through the canonical sync
tool. Direct calls remain the documented fallback. Do not revert unrelated
dirty-tree changes.

## 13. Exit Criteria

- [x] Canonical implementation and focused fixtures are complete.
- [x] Group 11, module/pass, fixed-point, and required regression gates pass.
- [x] Generated bundle and compiler version metadata are synchronized.
- [x] Every `VIRC-ISS-0077` acceptance criterion is evaluated, with independent
  blockers left open under their existing ISSUE IDs.
- [x] A REPORT is accepted and `VIRC-ISS-0077` reaches CLOSED only after all
  VPS closure gates pass.

## 14. Related Papers

- `VIRC-ISS-0077` — source issue.
- `VIR-SPC-0023` — normative UFCS resolution and compatibility contract.
- `VIRC-ISS-0078` — independent selective-import lowering blocker.
- `VIRC-ISS-0079` — independent direct `error(...)` parser collision.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-16 | Created, approved, and activated the focused enum-UFCS semantic compatibility plan under maintainer direction |
| 2026-10-16 | Linked VIRC-RPT-0077 |
| 2026-10-16 | Implementation and verification gates completed; awaiting REPORT acceptance and ISSUE closure |
| 2026-10-16 | Marked COMPLETED after VIRC-RPT-0077 was accepted with READY_FOR_CLOSE conclusion |
