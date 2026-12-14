---
id: "STLB-ISS-0004"
type: "ISSUE"
domain: "STLB"
title: "The public XML module fails ownership checking"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-09"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "xml"
  - "serialization"
  - "ownership"
  - "public-api"
  - "tests"
related:
  issues:
    - "STLB-ISS-0019"
  plans:
    - "STLB-PLN-0019"
  reports:
    - "STLB-RPT-0019"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "xml"
  - "compile-failure"
  - "ownership"
---

# STLB-ISS-0004 — The public XML module fails ownership checking

## 1. Summary

The registered `xml` standard-library module does not pass the active
compiler check. The first confirmed failure is `E5001` in
`stdlib/vir/data/xml.vri:787`, so the module is not a usable release-qualified
dependency.

## 2. Context

`stdlib/stdlib.vri:62 and :334` publishes the module identity and maps it to the active source.
This issue records implementation buildability only; API design or missing
canonical documentation is tracked separately where applicable.

## 3. Expected Behavior

- `xml` passes the active compiler's parser, name, type, and ownership
  checks through its registered identity.
- Exported behavior is callable from an external stdlib consumer.
- Focused positive and negative tests cover the repaired boundary.

## 4. Actual Behavior

The direct module check reports four ownership diagnostics; the first is a use of a moved value at line 787.

## 5. Reproduction

```sh
rg -n '^xml\\s*=' stdlib/stdlib.vri
./bin/virc stdlib/vir/xml.vri --check --json
```

Run from the repository root with the active `./bin/virc` on 2026-10-09.

## 6. Evidence

- CONFIRMED: `stdlib/stdlib.vri:62 and :334` registers the affected module.
- CONFIRMED: the command exits nonzero with `E5001` and points to
  `stdlib/vir/data/xml.vri:787`.
- OBSERVED: the repository-wide module/resolver suite passes independently, so
  this reproduction is localized to the module or its direct dependencies.
- NOT_VERIFIED: downstream failures hidden by the first parser/name/type error
  and compatibility with unsupported targets.

## 7. Scope

### Affected

- `xml` source, exports, dependencies, and focused consumers;
- regression coverage for the reported diagnostic;
- registry accuracy if the module cannot remain public.

### Not affected / Unknown

- unrelated stdlib modules;
- new Vir language semantics;
- performance work before correctness and buildability are restored.

## 8. Impact

XML parsing and serialization cannot be release-qualified or safely consumed through the registered public alias.

## 9. Preliminary Analysis

- CONFIRMED: the registered source fails the current compiler.
- CONFIRMED: the failure is reproducible without changing compiler or stdlib
  source.
- HYPOTHESIS: the immediate failure is migration debt against current syntax or
  exported dependency names, not a resolver defect.
- NOT_VERIFIED: the complete set of semantic and runtime defects after the
  first failure is repaired.

## 10. Acceptance Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/xml.vri --check --json`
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

- `STLB-ISS-0019`: The public XML module lacks a canonical API specification

### Plans

- `STLB-PLN-0019`: Repair XML module ownership checking and define canonical API contract

### Reports

- `STLB-RPT-0019`: XML module ownership and API contract verification report

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-09 | Opened from the registered-stdlib compile audit with a direct compiler reproduction |
| 2026-10-09 | Linked STLB-ISS-0019 |
| 2026-11-03 | Resolved via STLB-PLN-0019 and STLB-RPT-0019 with verified zero diagnostics, non-moving string serialization, and multi-tier optimization passes |
| 2026-11-03 | Independent acceptance: RESOLVED -> CLOSED. XML consumer passes O0-O3 including malformed/unclosed tag rejection. Accepted report and source trace cover the scoped ownership/build repair; no API-spec closure is inferred. Evidence: docs/evidence/acceptance-2026-11-03/README.md. |
