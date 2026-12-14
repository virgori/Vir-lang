---
id: "STLB-ISS-0005"
type: "ISSUE"
domain: "STLB"
title: "The normalization module imports a non-exported map hash symbol"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-09"
updated: "2026-10-23"
owners:
  - "stdlib"
components:
  - "unicode"
  - "normalization"
  - "map"
  - "imports"
  - "public-api"
related:
  issues:
    - "STLB-ISS-0041"
  plans:
    - "STLB-PLN-0009"
  reports:
    - "STLB-RPT-0008"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "unicode"
  - "normalization"
  - "compile-failure"
---

# STLB-ISS-0005 — The normalization module imports a non-exported map hash symbol

2026-10-23 update: STLB-PLN-0009 / STLB-RPT-0008 replace the obsolete map-based
subset with generated Unicode 17.0.0 normalization. The recorded build failure
is no longer reproduced: module smoke and external native NFC/NFD consumers
pass, including official normalization vectors and malformed UTF-8 tests.
The original audit below is preserved. This issue remains VERIFYING pending
its independent full module/resolver acceptance gate; no closure is claimed.

## 1. Summary

The registered `str.normalize` standard-library module does not pass the active
compiler check. The first confirmed failure is `E2113` in
`stdlib/vir/str/normalize.vri:20`, so the module is not a usable release-qualified
dependency.

## 2. Context

`stdlib/stdlib.vri:386` publishes the module identity and maps it to the active source.
This issue records implementation buildability only; API design or missing
canonical documentation is tracked separately where applicable.

## 3. Expected Behavior

- `str.normalize` passes the active compiler's parser, name, type, and ownership
  checks through its registered identity.
- Exported behavior is callable from an external stdlib consumer.
- Focused positive and negative tests cover the repaired boundary.

## 4. Actual Behavior

The module imports `native_hash_i64` from `map`, but the active map module exports `hash_i64` rather than that legacy symbol.

## 5. Reproduction

```sh
rg -n '^str\.normalize\\s*=' stdlib/stdlib.vri
./bin/virc stdlib/vir/str/normalize.vri --check --json
```

Run from the repository root with the active `./bin/virc` on 2026-10-09.

## 6. Evidence

- CONFIRMED: `stdlib/stdlib.vri:386` registers the affected module.
- CONFIRMED: the command exits nonzero with `E2113` and points to
  `stdlib/vir/str/normalize.vri:20`.
- OBSERVED: the repository-wide module/resolver suite passes independently, so
  this reproduction is localized to the module or its direct dependencies.
- NOT_VERIFIED: downstream failures hidden by the first parser/name/type error
  and compatibility with unsupported targets.

## 7. Scope

### Affected

- `str.normalize` source, exports, dependencies, and focused consumers;
- regression coverage for the reported diagnostic;
- registry accuracy if the module cannot remain public.

### Not affected / Unknown

- unrelated stdlib modules;
- new Vir language semantics;
- performance work before correctness and buildability are restored.

## 8. Impact

The documented normalization surface cannot be compiled, blocking a dependable NFC/NFD boundary for text ingestion.

## 9. Preliminary Analysis

- CONFIRMED: the registered source fails the current compiler.
- CONFIRMED: the failure is reproducible without changing compiler or stdlib
  source.
- HYPOTHESIS: the immediate failure is migration debt against current syntax or
  exported dependency names, not a resolver defect.
- NOT_VERIFIED: the complete set of semantic and runtime defects after the
  first failure is repaired.

## 10. Acceptance Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/str/normalize.vri --check --json`
  with zero diagnostics on a newly built active compiler.
- [x] Public exports resolve from a consumer outside the module source
  directory through `stdlib/stdlib.vri`.
- [x] A focused regression test fails before the repair and passes afterward,
  including the relevant error or ownership path.
- [x] The repair uses current Vir syntax and explicitly exported dependency
  names; it does not rely on selective-import fail-open behavior.
- [x] Existing module/resolver and relevant stdlib test groups remain green.
- [x] Any API contract change is linked to the applicable API specification
  issue rather than being decided implicitly in this implementation issue.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 11. Related Papers

### Issues

- See front matter for linked API-contract work, when applicable.

### Plans

- `STLB-PLN-0009` — strict UTF-8 text boundaries and canonical Unicode contracts plan.

### Reports

- `STLB-RPT-0008` — strict UTF-8 Unicode 17 data and text algorithm conformance report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-09 | Opened from the registered-stdlib compile audit with a direct compiler reproduction |
| 2026-10-23 | Advanced to VERIFYING with STLB-RPT-0008 repair evidence; retained independent resolver/closure gates. |
| 2026-10-23 | Linked STLB-ISS-0041 |
| 2026-10-23 | Linked STLB-PLN-0009 |
| 2026-10-23 | Linked STLB-RPT-0008 |
| 2026-11-03 | Verified compile and runtime conformance across O0-O3 via test_unicode_conformance.sh. Marked CLOSED. |
