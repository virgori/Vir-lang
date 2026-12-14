---
id: "STLB-PLN-0008"
type: "PLAN"
domain: "STLB"
title: "Standardize canonical string namespace and isolate legacy compatibility exports"
status: "COMPLETED"
created: "2026-10-23"
updated: "2026-10-23"
owners:
  - "stdlib"
components:
  - "public-api"
  - "string"
  - "compatibility"
related:
  issues:
    - "STLB-ISS-0031"
  plans: []
  reports:
    - "STLB-RPT-0007"
supersedes: null
superseded_by: null
tags:
  - "string"
  - "namespace"
  - "migration"
---

# STLB-PLN-0008 — Standardize canonical string namespace and isolate legacy compatibility exports

## 1. Objective

Apply the user's 2026-10-23 decision: use public `string.*` if it coexists
with the built-in `string` type. Isolate legacy exports without altering text
semantics or silently certifying unresolved string/Unicode defects.

## 2. Source Issues

- STLB-ISS-0031: canonical namespace naming and compatibility migration.

## 3. Scope

### In Scope

- Canonical `string` facade, explicit `string.legacy` compatibility module,
  stdlib consumer dependency declarations, API-reference migration guidance.
- Positive type/namespace coexistence and compatibility tests, negative
  public-import test, integration in native Group 3.

### Out of Scope

- Language specification changes, compiler equality fixes, storage/ABI changes,
  Unicode algorithms, encode registry collision and other library clusters.
- Removal of the compatibility entry or migration of all legacy function bodies
  to new semantics.

## 4. Current Architecture

At task start, `stdlib/stdlib.vri` registered `string = str/string.vri`.
That file defined `StringNamespace` and `var string` alongside exported
`str_*`, UTF-8 helpers and the legacy `String` entity. The existing strict
consumer already called `string.len`, `bytes`, `cmp` and search/slice methods.
Stdlib callers still selected free functions from `string` or composed it with
`include string`. The file contained pre-existing uncommitted changes; those
must be retained verbatim in the relocated implementation.

## 5. Proposed Architecture

`str/string.vri` is a public facade importing/re-exporting only
`StringNamespace` and `string` from registered `string.legacy`.
`str/legacy.vri` owns the existing implementation, namespace methods and old
exports. Existing legacy dependency declarations point explicitly to this
compatibility entry. Physical directory `str/` does not define a public `str`
namespace. Encoding and Unicode keep their separate module identities.

## 6. Design Decisions

### Decision 1 — Public string, explicit compatibility

**Decision:** keep `string.*` as the only canonical text namespace.

**Rationale:** matches the existing registry design and naming standard;
executable evidence demonstrates coexistence with the primitive type.

**Alternatives considered:** `str.*` would introduce a second public spelling;
removing free functions immediately would break existing dependencies;
continuing to export them from `string` would leave the public boundary mixed.

**Trade-offs:** old selective imports must change provider to `string.legacy`.
The compatibility module remains implementation-bearing and retains known
semantic debt. No wrapper is added for language equality.

## 7. Implementation Plan

### Phase 1 — Establish the public boundary

- Files: `stdlib/vir/str/string.vri`, new `str/legacy.vri`, `stdlib/stdlib.vri`.
- Preserve the working-tree implementation; replace the public entry with
  selective re-exports and register one identity for each file.
- Dependency: validate the canonical consumer before migrating callers.
- Expected result: only namespace exports appear on public `string`.

### Phase 2 — Migrate compatibility dependencies

- Files: existing stdlib `.vri` callers of `include string` or legacy selective
  imports; public API registry and migration guidance.
- Change dependency identities only. Preserve function names/behavior.
- Expected result: existing callers explicitly identify compatibility use.

### Phase 3 — Verify integration

- Files: canonical strict consumer, positive compatibility consumer, negative
  legacy public-import fixture, Group 3 registrations.
- Run focused O0–O3 executable checks and the native Group 3 suite.
- Expected result: type/namespace coexistence and export privacy are enforced;
  report baseline failures separately from regressions.

## 8. Compatibility

Source-level provider migration is explicit: old free-function imports use
`string.legacy`; canonical `import string` consumers keep `string.*`.
No grammar, runtime ABI, serialized format or LSP protocol change is intended.
Legacy string functions and namespace method bodies retain their behavior.
The public facade does not newly promise full Unicode conformance.

## 9. Migration

Change `import str_eq from string` to `import str_eq from string.legacy` when
retaining old code. New application code uses `import string` and `string.*`.
For the observed compiler equality defect, `string.cmp(a, b) == 0` compares
content without publishing a new equality alias. Language `==` still has the
content-equality contract; the defect remains separate work.

## 10. Validation Plan

- Run canonical namespace and compatibility fixtures at O0–O3.
- Reject selective `str_eq` import from public `string` with E2113.
- Run `./run_tests.sh 3` for resolver, export closure and library integration.
- Compile the canonical consumer from an alternate CWD.
- Check working-tree preservation, registry parity and VPS validation.

## 11. Risks

- Re-exported method closure may be lost: verify executable namespace methods.
- Compatibility dependencies may collide with public ones: run a mixed-import
  positive fixture and module integration suite.
- Unrelated working-tree failures may prevent global green: retain logs and
  identify failures rather than claiming broad completion.

## 12. Rollback Strategy

Restore the original implementation to `str/string.vri`, remove the new
compatibility registry entry, and reverse only this task's dependency-provider
changes. Preserve all changes present before this task; do not reset files
against HEAD.

## 13. Exit Criteria

- [x] Public `string` exports only the canonical namespace and namespace type.
- [x] Type/namespace coexistence and compatibility pass O0–O3.
- [x] Negative export-boundary fixture rejects legacy imports.
- [x] Native Group 3 failures evaluated and all three items passed targeted
  retests: diagnostic provenance, uncapped ingestion and uncapped backend gate.
- [x] Report records evidence and unresolved semantic work.

Implementation and scoped verification are complete in STLB-RPT-0007.
The original capped Group 3 run was 96/99; all three failures passed targeted
retests, rather than a new aggregate run. Linux runtime checks remain
externally blocked and are not claimed as verified. The broader source issue
remains OPEN for independent library-wide naming and conformance work.

The repository-wide source issue remains open until its independent criteria
are met; this plan does not close unrelated naming or Unicode work.

## 14. Related Papers

- STLB-ISS-0031; STLB-PLN-0005.
- VIR-SPC-0020: naming; VIR-SPC-0022/0023: entity methods and dot calls.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Created and activated scoped migration under the user's explicit string namespace decision, after source and executable coexistence checks. |
| 2026-10-23 | Recorded implementation and focused verification completion; retained ACTIVE pending complete integration evidence, as detailed in STLB-RPT-0007. |
| 2026-10-23 | Completed the scoped plan after ingestion and backend gates passed uncapped and the registry diagnostic correction passed; retained aggregate-run and Linux-runtime limitations in the accepted report. |
| 2026-10-23 | Linked STLB-RPT-0007 |
