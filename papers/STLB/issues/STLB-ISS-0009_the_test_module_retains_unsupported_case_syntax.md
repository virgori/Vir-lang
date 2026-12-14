---
id: "STLB-ISS-0009"
type: "ISSUE"
domain: "STLB"
title: "The test module retains unsupported case syntax"
status: "CLOSED"
severity: "S2"
priority: "P0"
created: "2026-10-09"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "test"
  - "test-runner"
  - "syntax-migration"
  - "developer-tooling"
related:
  issues:
    - "STLB-ISS-0022"
  plans:
    - "STLB-PLN-0017"
  reports:
    - "STLB-RPT-0017"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "test"
  - "compile-failure"
  - "fanqie"
---

# STLB-ISS-0009 — The test module retains unsupported case syntax

## 1. Summary

The registered `test` standard-library module does not pass the active
compiler check. The first confirmed failure is `E1001` in
`stdlib/vir/test/test.vri:88`, so the module is not a usable release-qualified
dependency.

## 2. Context

`stdlib/stdlib.vri:50` publishes the module identity and maps it to the active source.
This issue records implementation buildability only; API design or missing
canonical documentation is tracked separately where applicable.

## 3. Expected Behavior

- `test` passes the active compiler's parser, name, type, and ownership
  checks through its registered identity.
- Exported behavior is callable from an external stdlib consumer.
- Focused positive and negative tests cover the repaired boundary.

## 4. Actual Behavior

The parser rejects repeated legacy `case` forms in result handling.

## 5. Reproduction

```sh
rg -n '^test\\s*=' stdlib/stdlib.vri
./bin/virc stdlib/vir/test/test.vri --check --json
```

Run from the repository root with the active `./bin/virc` on 2026-10-09.

## 6. Evidence

- CONFIRMED: `stdlib/stdlib.vri:50` registers the affected module.
- CONFIRMED: the command exits nonzero with `E1001` and points to
  `stdlib/vir/test/test.vri:88`.
- OBSERVED: the repository-wide module/resolver suite passes independently, so
  this reproduction is localized to the module or its direct dependencies.
- NOT_VERIFIED: downstream failures hidden by the first parser/name/type error
  and compatibility with unsupported targets.

## 7. Scope

### Affected

- `test` source, exports, dependencies, and focused consumers;
- regression coverage for the reported diagnostic;
- registry accuracy if the module cannot remain public.

### Not affected / Unknown

- unrelated stdlib modules;
- new Vir language semantics;
- performance work before correctness and buildability are restored.

## 8. Impact

Stdlib consumers cannot build a canonical Vir-native test harness, including Fanqie golden and regression tests.

## 9. Preliminary Analysis

- CONFIRMED: the registered source fails the current compiler.
- CONFIRMED: the failure is reproducible without changing compiler or stdlib
  source.
- HYPOTHESIS: the immediate failure is migration debt against current syntax or
  exported dependency names, not a resolver defect.
- NOT_VERIFIED: the complete set of semantic and runtime defects after the
  first failure is repaired.

## 10. Acceptance Criteria

- [x] The registered module passes `./bin/virc stdlib/vir/test/test.vri --check --json`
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

- `STLB-ISS-0022`: The test module lacks a canonical API specification

### Plans

- `STLB-PLN-0017`: Repair standard test module compilation and define canonical API contract

### Reports

- `STLB-RPT-0017`: Standard test module compilation and API contract verification report

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | RESOLVED: Repaired header imports, replaced legacy case syntax with if/eif/else, renamed skip to test_skip, verified with 0 diagnostics and 4/4 passing tiers in test_stdlib_test_contract.vri; accepted STLB-RPT-0017 concludes READY_FOR_CLOSE. |
| 2026-10-09 | Opened from the registered-stdlib compile audit with a direct compiler reproduction |
| 2026-10-09 | Linked STLB-ISS-0022 |
| 2026-11-03 | Independent acceptance: RESOLVED -> CLOSED. Test module semantic check and committed consumer pass O0-O3. Independent fail/skip/error aggregation and report_ok negative path pass O0-O3. Evidence: docs/evidence/acceptance-2026-11-03/README.md. |
