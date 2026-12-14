---
id: "STLB-ISS-0012"
type: "ISSUE"
domain: "STLB"
title: "The SQLite module uses unsupported enum payload syntax"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-10-09"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "database"
  - "sqlite"
  - "enum"
  - "syntax-migration"
related:
  issues:
    - "STLB-ISS-0025"
    - "STLB-ISS-0050"
  plans:
    - "STLB-PLN-0028"
  reports:
    - "STLB-RPT-0028"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "sqlite"
  - "compile-failure"
  - "adapter"
---

# STLB-ISS-0012 — The SQLite module uses unsupported enum payload syntax

## 1. Summary

The registered `db.sqlite` standard-library module does not pass the active
compiler check. The first confirmed failure is `E1001` in
`stdlib/vir/db/sqlite.vri:67`, so the module is not a usable release-qualified
dependency.

## 2. Context

`stdlib/stdlib.vri:340` publishes the module identity and maps it to the active source.
This issue records implementation buildability only; API design or missing
canonical documentation is tracked separately where applicable.

## 3. Expected Behavior

- `db.sqlite` passes the active compiler's parser, name, type, and ownership
  checks through its registered identity.
- Exported behavior is callable from an external stdlib consumer.
- Focused positive and negative tests cover the repaired boundary.

## 4. Actual Behavior

The parser rejects legacy enum payload declarations such as the current value variants.

## 5. Reproduction

```sh
rg -n '^db\.sqlite\\s*=' stdlib/stdlib.vri
./bin/virc stdlib/vir/db/sqlite.vri --check --json
```

Run from the repository root with the active `./bin/virc` on 2026-10-09.

## 6. Evidence

- CONFIRMED: `stdlib/stdlib.vri:340` registers the affected module.
- CONFIRMED: the command exits nonzero with `E1001` and points to
  `stdlib/vir/db/sqlite.vri:67`.
- OBSERVED: the repository-wide module/resolver suite passes independently, so
  this reproduction is localized to the module or its direct dependencies.
- NOT_VERIFIED: downstream failures hidden by the first parser/name/type error
  and compatibility with unsupported targets.

## 7. Scope

### Affected

- `db.sqlite` source, exports, dependencies, and focused consumers;
- regression coverage for the reported diagnostic;
- registry accuracy if the module cannot remain public.

### Not affected / Unknown

- unrelated stdlib modules;
- new Vir language semantics;
- performance work before correctness and buildability are restored.

## 8. Impact

The registered SQLite adapter cannot be compiled or evaluated as an embedded database backend.

## 9. Preliminary Analysis

- CONFIRMED: the registered source fails the current compiler.
- CONFIRMED: the failure is reproducible without changing compiler or stdlib
  source.
- HYPOTHESIS: the immediate failure is migration debt against current syntax or
  exported dependency names, not a resolver defect.
- NOT_VERIFIED: the complete set of semantic and runtime defects after the
  first failure is repaired.

## 10. Acceptance Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/db/sqlite.vri --check --json`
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

- `STLB-ISS-0025`: SQLite module API specification.
- `STLB-ISS-0050`: Pure Vir SQLite engine.

### Plans

- `STLB-PLN-0028`: Remediate SQLite module syntax and enum payload definitions.

### Reports

- `STLB-RPT-0028`: Verified remediation of SQLite module syntax and enum payload definitions.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-09 | Opened from the registered-stdlib compile audit with a direct compiler reproduction |
| 2026-10-09 | Linked STLB-ISS-0025 |
| 2026-10-27 | Linked STLB-ISS-0050 |
| 2026-11-03 | Resolved via STLB-PLN-0028; verified by STLB-RPT-0028 across -O0..-O3 with live in-memory execution |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
