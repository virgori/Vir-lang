---
id: "VIRC-ISS-0118"
type: "ISSUE"
domain: "VIRC"
title: "FFI ABI assembly oracle rejects register forwarded immediate arguments"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-21"
updated: "2026-11-21"
owners: []
components: []
related:
  issues:
    - "VIR-ISS-0002"
  plans:
    - "VIR-PLN-0016"
  reports:
    - "VIR-RPT-0016"
    - "VIRC-RPT-0118"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0118 — FFI ABI assembly oracle rejects register forwarded immediate arguments

## 1. Summary

The native FFI-008 assembly oracle requires the integer constant 3 to be
materialized directly in the ABI argument register. Correct register-forwarded
arguments fail this textual check with the baseline 2026.2.38 compiler too.

## 2. Context

The seven-language-issue review re-executed the FFI preservation suite after
selective-import changes. Runtime output matched, but the independent ARM64/
x86 assembly gate rejected the mixed floating-point/integer ldexp call.

## 3. Expected Behavior

Follow the actual straight-line definition reaching the integer argument at
the call. Accept immediate/register copies that deliver 3; reject wrong values,
wrong argument registers, intervening clobbers, calls and unproven control flow.
Retain the floating-point transport and actual runtime result requirements.

## 4. Actual Behavior

`oracle_check_ffi008_arm/x86` search for literal `mov x0, #3` or `mov rdi, 3`
between floating argument setup and ldexp. The emitted code initializes another
register and moves that register into x0/rdi instead.

## 5. Reproduction

Compile `tests/spec_gap_contract/bind_c_external_runtime.vri` with `-S -O0`
for linux-arm64 and linux-x86_64. Run the registered FFI manifest through
`bin/vir-test`. FFI-008 reports `Native FFI ABI assembly oracle failed`.

## 6. Evidence

- CONFIRMED: native suite with `/private/tmp/vir-seven-bindings` reports FFI-008
  as an assembly failure after runtime output passes.
- CONFIRMED: baseline and intermediate x86 assembly both contain
  `mov rbx, 3; movq xmm0, r13; mov rdi, rbx; call ldexp`.
- CONFIRMED: intermediate ARM64 emits `movz x20, #3; fmov d0, x21;
  mov x0, x20; bl ldexp`.
- Evidence: `/private/tmp/vir-bindings-ffi-o0.log`,
  `/private/tmp/vir-baseline-ffi008-x86.s` and corresponding intermediate
  ARM64/x86 assembly, to be retained with the verification report.

## 7. Scope

### Affected

- Native FFI ABI assembly oracle and its independent mutation tests.

### Not affected / Unknown

- No compiler ABI implementation change is implied by this oracle defect.
- The separate selective-import alias collision is not attributed to this issue.

## 8. Impact

Correct programs fail the FFI gate; a literal search also does not establish
that the checked value survives an intervening register clobber.

## 9. Preliminary Analysis

- CONFIRMED: assembly matching is narrower than register allocation permits.
- HYPOTHESIS: backward straight-line register tracing can preserve a fail-closed
  oracle without depending on a specific allocation.
- NOT_VERIFIED: native mutation controls and complete owner suite after the fix.

## 10. Acceptance Criteria

- [x] Production oracle accepts direct and register-forwarded constants on ARM64/x86.
- [x] Mutation tests reject wrong values/registers, clobbers and unproven control flow.
- [x] Registered focused mode and FFI-008 pass on the current native runner.
- [x] Evidence is recorded in accepted VIRC-RPT-0118; VPS validation passes (641 production papers, 3 examples).

## 11. Related Papers

### Issues

- VIR-ISS-0002: independent test-oracle review during canonical identity work.

### Plans

- VIR-PLN-0016.

### Reports

- VIR-RPT-0016 (interim evidence; not closure authorization).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-21 | Reproduced baseline/intermediate false rejection and recorded a fail-closed register-tracing correction with mutation obligations. |
| 2026-11-21 | Implemented register-flow oracle; 29 native controls, FFI-008 O0-O3 and owner group 15 39/39 pass. RESOLVED pending final VPS lifecycle validation. |
| 2026-11-21 | CLOSED after accepted READY_FOR_CLOSE report and clean VPS validation; compiler version unchanged for this test-only fix. |
| 2026-11-21 | Linked VIR-PLN-0016 |
| 2026-11-21 | Linked VIR-RPT-0016 |
| 2026-11-21 | Linked VIR-ISS-0002 |
| 2026-11-21 | Linked VIRC-RPT-0118 |
