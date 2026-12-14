---
id: "VIRC-ISS-0077"
type: "ISSUE"
domain: "VIRC"
title: "Free function UFCS rejects payload enum receivers with spurious E3001"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-16"
updated: "2026-10-16"
owners:
  - "compiler"
components:
  - "semantic-analysis"
  - "type-checker"
  - "ufcs"
  - "enum"
  - "stdlib-result"
related:
  issues:
    - "VIRC-ISS-0078"
    - "VIRC-ISS-0079"
  plans:
    - "VIRC-PLN-0059"
  reports:
    - "VIRC-RPT-0077"
supersedes: null
superseded_by: null
tags:
  - "ufcs"
  - "payload-enum"
  - "false-positive"
  - "e3001"
  - "result"
---

# VIRC-ISS-0077 — Free function UFCS rejects payload enum receivers with spurious E3001

## 1. Summary

The self-hosted compiler rejects valid free-function UFCS calls whose receiver
is a payload enum. The same value and function type-check through direct-call
syntax, but the dotted form emits a spurious `E3001`. This prevents the
canonical receiver surface documented for `Result of (T, E)` from compiling.

## 2. Context

`VIR-SPC-0023` requires an eligible visible free function to be selected after
entity methods and callable fields. UFCS injects the receiver as argument zero,
and ordinary call compatibility determines whether the function is eligible.

The standard-library `result` module exports free functions such as
`isSuccess`, `isFailure`, `unwrapOr`, `toOption`, and `error`. Its registry
contract exposes these operations through receiver spelling, for example
`value.isSuccess()`. Direct calls remain a temporary workaround.

## 3. Expected Behavior

- `isSuccess(value)` and `value.isSuccess()` resolve the same free function
  when no higher-priority callable candidate exists.
- Payload enum receivers preserve their nominal enum identity during UFCS
  argument-zero compatibility checks.
- `Result of (T, E)` receiver calls compile without a false type mismatch.
- Genuine receiver mismatches continue to emit `E3001` with the receiver span.

## 4. Actual Behavior

- The direct-call control fixture succeeds with zero diagnostics.
- The otherwise identical dotted-call fixture fails with one `E3001` at the
  receiver identifier.
- A consumer importing the real `Result`, `Success`, and `isSuccess` exports
  fails with the same diagnostic on `success.isSuccess()`.
- The diagnostic does not report expected or actual nominal types, so it does
  not explain why direct-call compatibility and UFCS compatibility diverge.

## 5. Reproduction

From the repository root with `virc 2026.2.10 (self-hosted)`:

```sh
./bin/virc tests/strict_v2/payload_enum_free_direct_control_e2e.vri --check --json
./bin/virc tests/strict_v2/payload_enum_free_ufcs_repro.vri --check --json
./bin/virc tests/strict_v2/result_receiver_free_ufcs_repro.vri --check --json
```

The first command exits `0`. The second and third commands exit `1` with
`E3001` at the receiver in the dotted call.

## 6. Evidence

- **CONFIRMED:**
  `tests/strict_v2/payload_enum_free_direct_control_e2e.vri` succeeds with
  `error_count: 0` and `warning_count: 0`.
- **CONFIRMED:**
  `tests/strict_v2/payload_enum_free_ufcs_repro.vri` fails at line 16 with
  one semantic `E3001` on `success`.
- **CONFIRMED:**
  `tests/strict_v2/result_receiver_free_ufcs_repro.vri` fails at line 5 with
  the same semantic `E3001` on the real stdlib `Result` receiver.
- **CONFIRMED:** `VIR-SPC-0023` sections 2 and 3.4 define receiver injection
  and require ordinary call compatibility for eligible free-function UFCS.
- **CONFIRMED:** the priority-3 free-function path in
  `compiler/src/semantic/typecheck/walk_method.vri` resolves non-primitive
  parameter zero through `pass6_find_entity_ast`; it has no corresponding enum
  lookup before reporting a UFCS mismatch.
- **VERIFIED FIX (`virc 2026.2.12`):** direct and dotted minimal fixtures both
  compile/run with stdout `1`; the selective-import Result fixture passes
  semantic `--check` with zero diagnostics; the include-based Result receiver
  matrix compiles/runs with stdout `1, 1, 9, 42, 7, 9`.
- **VERIFIED NEGATIVE:** an `OtherResult` receiver passed to a free function
  expecting `ExpectedResult` emits `E3001` at line 20, columns 8–13 with
  `expectedType: ExpectedResult` and `actualType: OtherResult`.
- **VERIFIED REGRESSION:** Group 11 passes `78/78`, Group 3 passes `74/74`, and
  the full suite passes `1350/1350`; stage2/stage3 are bit-identical at SHA-256
  `951d4cc7bf501df612d4194baca1adce6cbe9022412eedc4b7a62f8603a84028`.

## 7. Scope

### Affected

- free-function UFCS compatibility for payload enum receivers;
- standard-library `Result of (T, E)` canonical receiver operations;
- semantic diagnostics and IDE resolution facts for the rejected call;
- future public enum APIs that rely on free-function receiver syntax.

### Not affected / Unknown

- Direct free-function calls are accepted and remain the current workaround.
- Entity receiver UFCS is covered by existing positive fixtures and is not
  claimed broken by this reproduction.
- Qualified enum construction is independent; its former regression was
  closed under `VIRC-ISS-0037`.
- Lowering and backend behavior are not exercised because semantic checking
  rejects the program first.

## 8. Impact

The defect blocks the canonical receiver spelling of a foundational error type
used by at least 105 repository files. Library code must retain and teach
direct-call compatibility even after public names have been normalized. The
workaround is available, so the issue is scoped as `S2/P1` rather than a broad
compiler outage.

## 9. Preliminary Analysis

- **CONFIRMED:** the defect is in semantic UFCS compatibility, not parsing;
  both call forms parse, and only the dotted form reports `E3001`.
- **CONFIRMED:** free-function UFCS parameter-zero checking has an entity-only
  nominal fallback after primitive type resolution returns `Void`.
- **OBSERVED:** receiver type inference reaches a usable value because the
  compiler selects the named free function and reports a mismatch rather than
  `E3021`.
- **HYPOTHESIS:** payload enum receiver identity is available as a type string
  but is discarded or not consulted when the entity-only nominal fallback is
  taken.
- **NOT_VERIFIED:** whether one shared nominal lookup should replace the
  entity-only branch or enum compatibility should be handled by a narrower
  path; implementation must preserve entity, primitive, generic, module, and
  callable-shadowing behavior.

## 10. Acceptance Criteria

- [x] The direct-call and dotted-call minimal fixtures both compile and run
  with identical output.
- [x] The real stdlib `Result of (int, int)` receiver fixture passes semantic
  compilation and the include-based runtime control confirms
  `success.isSuccess()` evaluates correctly; full selective-import lowering
  remains independently tracked by `VIRC-ISS-0078`.
- [x] Receiver calls for `isFailure`, `unwrapOr`, `toOption`, and `error` have
  focused positive coverage, including both `Success` and `Failure` values.
- [x] Free-function UFCS preserves nominal enum identity and generic arguments
  without weakening incompatible-receiver rejection.
- [x] Existing method/callable-field priority, terminal no-fallback, ambiguity,
  entity receiver, primitive receiver, and qualified enum constructor tests
  continue to pass.
- [x] `E3001` for genuine UFCS type mismatches reports stable expected and
  actual type evidence at the correct source span.
- [x] Canonical modular compiler sources and the generated compiler bundle are
  synchronized, the compiler version is bumped once for this issue, and the
  self-host fixed-point and relevant multi-target gates pass before closure.
- [x] An approved PLAN and accepted REPORT provide closure evidence.

## 11. Related Papers

### Issues

- `VIRC-ISS-0078` — independent selective-import lowering blocker.
- `VIRC-ISS-0079` — independent direct `error(...)` collision.

### Plans

- `VIRC-PLN-0059` — implementation and verification plan.

### Reports

- `VIRC-RPT-0077` — verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-16 | Opened from differential direct-call/UFCS fixtures and the public Result consumer reproduction |
| 2026-10-16 | Linked VIRC-PLN-0059 and entered IMPLEMENTING after the enum-only nominal fallback was confirmed in canonical typecheck source |
| 2026-10-16 | Linked VIRC-PLN-0059 |
| 2026-10-16 | Linked VIRC-ISS-0078 |
| 2026-10-16 | Linked VIRC-ISS-0079 |
| 2026-10-16 | Linked VIRC-RPT-0077 |
| 2026-10-16 | Entered VERIFYING after semantic fix, fixed point, Group 3, Group 11, and full 1350-test suite passed |
| 2026-10-16 | Advanced VERIFYING → RESOLVED → CLOSED after VIRC-RPT-0077 reached ACCEPTED with READY_FOR_CLOSE and every acceptance criterion was satisfied |
