---
id: "VIR-PLN-0015"
type: "PLAN"
domain: "VIR"
title: "Correct default argument selector and lexical arena contracts"
status: "COMPLETED"
created: "2026-11-12"
updated: "2026-11-12"
owners:
  - "language"
  - "memory-management"
components:
  - "language-specification"
  - "call-resolution"
  - "lexical-lifetimes"
related:
  issues:
    - "VIR-ISS-0015"
    - "VIR-ISS-0016"
    - "VIR-ISS-0021"
    - "VIR-ISS-0022"
  plans:
    - "VIR-PLN-0010"
    - "VIR-PLN-0011"
    - "VIR-PLN-0012"
    - "VIR-PLN-0014"
  reports:
    - "VIR-RPT-0010"
    - "VIR-RPT-0011"
    - "VIR-RPT-0012"
    - "VIR-RPT-0014"
    - "VIR-RPT-0015"
supersedes: null
superseded_by: null
tags: []
---

# VIR-PLN-0015 — Correct default argument selector and lexical arena contracts

## 1. Objective

Correct the normative resolution of VIR-ISS-0015, VIR-ISS-0016, VIR-ISS-0021 and
VIR-ISS-0022 after the 2026-11-12 closure audit. Establish deterministic bilingual
contracts and truthful issue/report dispositions without claiming compiler
conformance merely because a specification or stdout test exists.

## 2. Source Issues

- VIR-ISS-0015 — declaration defaults and call normalization.
- VIR-ISS-0016 — contextual enum selectors and ambiguity.
- VIR-ISS-0021 — zero-RC architecture reconciliation.
- VIR-ISS-0022 — lexical loop lifetime and reclamation evidence.

## 3. Scope

### In Scope

- Revise VIR-SPC-0017/0018 §§4.6, 4.6.1, 4.8.5, 14.1.1 and 14.1.2 in parity.
- Reconcile VIR-SPC-0005 §3.5 and loop evidence with its §2.3 lifetime contract.
- Record normative revisions, compatibility decisions, remaining conformance
  work, corrected acceptance criteria and historical-report errata.
- Execute focused existing/reproduction controls and paper/registry checks.

### Out of Scope

- Implementing new compiler resolution, allocation or promotion algorithms.
- Claiming a new compiler release, fixed point, all-target or RSS validation.
- Adding general overloads, new selector types, implicit payload construction,
  default-bearing structural function types, ARC or mandatory arena wrappers.

## 4. Current Architecture

The audit observed caller-context default AST lowering in
`compiler/src/lower/ast_to_mir/calls.vri`, first-match case folding and incomplete
receiver lookup in `semantic/names/selectors.vri`, an array-literal-only scan in
`ast_to_mir/expr.vri`, and reset suppression for loop-carried escape in
`stmt_control/loops.vri`. Existing loop fixtures check stdout, not RSS. The
language and memory specifications disagree about retaining an entire child
arena. Historical reports overstate the verified surface.

## 5. Proposed Architecture

Keep source semantics independent of an optimizer heuristic. Defaults preserve
declaration-bound names and normal runtime effects; selectors use one resolved
enum domain with unique membership; lexical escapes preserve only required
owned graphs; allocator cost and observed implementation limits remain explicit.

## 6. Design Decisions

### Decision 1 — Declaration defaults without hidden function-value metadata

Bind names at the declaration, evaluate needed defaults once per call after
explicit arguments, and preserve ordinary typing/ownership/error behavior.
Formal value parameters and implicit `this` are excluded from default scope in
this revision; generic types use normal constraints/inference. Indirect calls
require full arity because structural types do not contain default recipes.

Alternative rejected: rebind default text at each caller, or silently carry
defaults through function-value assignments. Either makes names/arity depend
on incidental caller or provenance details. Exported named declarations need
resolved default metadata; omission without that metadata is unsupported.

### Decision 2 — Contextual spelling with explicit collision handling

Resolve the callee/signature first, preserve ordinary binding priority, and
consider only visible zero-payload variants of the one concrete expected enum.
Count exact-or-ASCII-fold matches together; multiple distinct matches are
ambiguous even if one is exact. Qualified member syntax remains case-sensitive.
Unresolved generics, payloads and contexts outside call arguments do not acquire
new inference or implicit constructors.

Alternative rejected: global keyword/enum scans, exact-first collision breaking,
and choosing the first unrelated method with a matching name. Retaining ASCII
folding preserves the motivating lowercase spelling; explicit qualification
provides deterministic disambiguation.

### Decision 3 — Lifetime guarantees, qualified cost model

Preserve the complete reachable owned escape graph in a sufficient destination
region, reclaim/reuse unrelated temporaries on all exits, and distinguish bounded
temporary usage from unbounded retained live data or OS RSS. Reset bookkeeping
is O(1), not zero time. Describe current reset suppression as a limitation.

Alternative rejected: canonize the scanner's current reach or require users to
wrap ordinary loops in explicit arenas. Explicit arenas remain optional scratch
and capacity tools, not a workaround promoted to language semantics.

## 7. Implementation Plan

1. Preserve the pre-correction papers and inspect governing source/tests.
2. Revise the English/Vietnamese contract and memory architecture, keeping
   identities and versioned revision history.
3. Correct source ISSUE acceptance/disposition and add dated errata to reports;
   preserve original evidence and distinguish specification from implementation.
4. Run focused controls, review bilingual decisions and cross-references, and
   regenerate/validate the registry before recording the REPORT.

## 8. Compatibility

Literal defaults and unambiguous selector spellings remain source-compatible.
Caller-dependent defaults, case-fold collisions and omitted indirect arguments
are rejected or change behavior under the clarified contract. Full ABI arity
and ordinary enum representation remain unchanged. This is a specification
revision, not a claim that the current compiler already enforces it.

## 9. Migration

Use declaration-scope names and qualified enum variants to avoid collisions;
supply all indirect-call arguments. APIs requiring receiver/earlier-argument-
dependent policy can perform that work explicitly inside the body or at the
caller. Do not introduce an automatic wrapper or mandatory arena boilerplate.
Recompile callers when published declaration defaults change.

## 10. Validation Plan

- Require documented evaluation/lookup/ownership/ABI and context boundaries in
  both language editions, with no contradictory whole-arena retention rule.
- Run the existing default/selector reproduction and qualified-call controls;
  failures against the revised contract remain failures, not rewritten oracles.
- Run native MEM-LOOP functional controls without labeling stdout as RSS proof.
- Check paper schemas, reciprocal links, registry parity and whitespace.
- Map all acceptance criteria to specification evidence or explicit pending
  compiler/runtime/target verification; no broad closure from narrow controls.

## 11. Risks

The specification can lead implementation. Mitigate with explicit conformance
notes, open ISSUEs and retained failing probes. Imported default metadata and
ownership rules need implementation review before support is advertised.
RSS depends on allocator/OS policy; do not use an instruction-count slogan as
a memory or latency acceptance oracle.

## 12. Rollback Strategy

The pre-correction snapshot is
`docs/evidence/acceptance-2026-11-12/vir-contract-correction/before.tar.gz`.
If a normative decision is revised, publish a further dated SPEC revision and
update the affected dispositions; preserve the audit and avoid replacing the
whole dirty working tree or erasing failed evidence.

## 13. Exit Criteria

- Bilingual and memory contracts agree on all scoped normative decisions.
- SPEC versions/dates/history and paper links are current.
- Required controls and observed failures are reported honestly.
- Historical overclaims have explicit dated corrections.
- A REPORT records remaining implementation work and per-ISSUE disposition.
- `./paper registry --check`, `./paper validate` and focused diff checks pass.

Plan completion means this correction package is complete; it does not imply
that every source ISSUE is ready for compiler-conformance closure.

## 14. Related Papers

- VIR-SPC-0005, VIR-SPC-0017, VIR-SPC-0018, VIR-SPC-0022, VIR-SPC-0023.
- Historical VIR-PLN-0010/0011/0012/0014 and VIR-RPT-0010/0011/0012/0014.
- VIRC-ISS-0062 and VIRC-ISS-0063 identify prior compiler work; their closed
  status is not accepted here as proof of the corrected contract.
- VIR-RPT-0015 records this plan's results.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-12 | Created from the user's request to correct four audited VIR ISSUE resolutions; linked VIR-RPT-0015; scoped normative correction and honest conformance reporting |
| 2026-11-12 | Linked VIR-PLN-0010 |
| 2026-11-12 | Linked VIR-PLN-0011 |
| 2026-11-12 | Linked VIR-PLN-0012 |
| 2026-11-12 | Linked VIR-PLN-0014 |
| 2026-11-12 | Linked VIR-RPT-0010 |
| 2026-11-12 | Linked VIR-RPT-0011 |
| 2026-11-12 | Linked VIR-RPT-0012 |
| 2026-11-12 | Linked VIR-RPT-0014 |
| 2026-11-12 | Completed scoped specification/governance correction with VIR-RPT-0015; retained three failed conformance gates and reopened source issues rather than claiming compiler completion |
