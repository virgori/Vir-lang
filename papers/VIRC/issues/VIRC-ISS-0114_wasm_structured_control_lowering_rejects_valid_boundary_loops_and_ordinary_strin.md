---
id: "VIRC-ISS-0114"
type: "ISSUE"
domain: "VIRC"
title: "Wasm structured control lowering rejects valid boundary loops and ordinary string helper calls"
status: "OPEN"
severity: "S2"
priority: "P2"
created: "2026-11-19"
updated: "2026-11-19"
owners:
  - "compiler"
components:
  - "wasm"
  - "lir"
  - "control-flow"
related:
  issues:
    - "VIRC-ISS-0112"
    - "VIRC-ISS-0113"
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0114 — Wasm structured control lowering rejects valid boundary loops and ordinary string helper calls

## 1. Summary

CONFIRMED: the Wasm backend explicitly rejects valid loops and ordinary string
helper-call programs with E-WASM-UNSUPPORTED for LIR Jmp/JmpCond (op 9/10).
The raw-inner-quote identity helper reproduces the op-10 rejection on both the
pre-fix 2026.2.35 and integrated 2026.2.37 compilers; this is independent of
the packed signed metadata and escaped-delimiter fixes.

## 2. Context

Expanded target probes for VIRC-ISS-0112/0113 use the same boundary source and
stdout oracles as the host suite. The production manifest advertises host
coverage only; the evidence probe manifest explicitly selects wasm32-wasi-p1
and uses wasm_run for actual WASI/Node execution. No expected output was changed.

## 3. Expected Behavior

Lower valid loop/branch/helper-call control flow to structured Wasm and preserve
exact results. A helper such as identity(string) must not require removing the
call or rewriting the source to avoid ordinary generated branches.

## 4. Actual Behavior

At each O0/O1/O2/O3, the 16-case Wasm execution probe has 8 PASS and 8 FAIL,
0 BLOCKED. The eight failures are compilation rejections: PACKEDGE-001/003/
005/006 and INTERPEDGE-003/004/008/009. Direct packed i64 read (PACKEDGE-004)
and narrow signed, dollar, field and numeric-parenthesis controls execute and
pass, as do the three expected diagnostic cases. These results do not certify
Wasm support for the failed cases.

## 5. Reproduction

From repository root:

```sh
./bin/virc tests/boundary_contract/interpQuotedControl.vri \
    --target wasm32-wasi-p1 -O0 -o /tmp/wasm-helper.wasm
./bin/vir-test \
    --manifest docs/evidence/acceptance-2026-11-19/boundary-0112-0113-fix/wasm-execution.tsv \
    --fixtures tests/boundary_contract --virc ./bin/virc \
    --target wasm32-wasi-p1 --opt-level -O0 --machine
```

The compiler command exits 1 with op 10. Repeat the runner at O1/O2/O3;
its nonzero status and the exact failed case IDs must remain visible.

## 6. Evidence

Evidence directory:
`docs/evidence/acceptance-2026-11-19/boundary-0112-0113-fix/`.
`wasm-helper-before.log` and `wasm-helper-after.log` both contain the same
op-10 rejection. `wasm-execution-O*.log` and `wasm-execution.tsv` retain the
actual WASI execution probe and all failures. The source whitelist is in
`compiler/src/lower/lir_codegen_wasm.vri:wasm_lir_validate_supported`.

## 7. Scope

### Affected

- Wasm structured control lowering for generated unconditional/conditional
  branches in loops and helper-call programs, including ordinary string returns.

### Not affected / Unknown

- Host runtime and cross-target native assembly compile tests pass these
  fixtures after 0112/0113. Native Windows/Linux/RVV execution is NOT_VERIFIED.
- No claim that every Wasm function call or every branch fails; supported
  fallthrough and specialized paths must remain independently tested.

## 8. Impact

Valid source accepted on host backends cannot execute through WASI when these
ordinary control-flow shapes are emitted. Successful narrow/fallthrough Wasm
fixtures do not establish complete backend support.

## 9. Preliminary Analysis

- CONFIRMED: the production Wasm validator permits only a next-block
  unconditional jump among general branch shapes and rejects observed op 9/10.
- CONFIRMED: the raw helper control fails before and after the 0112/0113 fixes.
- OBSERVED: the same eight compile failures occur at all four optimization tiers.
- HYPOTHESIS: the structured-control/stackification path needs broader branch
  lowering rather than adding opcodes to the validator alone.
- NOT_VERIFIED: the exact generated-block provenance for every failed program.

## 10. Acceptance Criteria

- [ ] All eight positive Wasm probe cases compile and execute with unchanged
  exact stdout at O0–O3; existing eight passing controls stay green.
- [ ] Loop backedges and conditional forward branches have independent tests.
- [ ] Ordinary string helper return/call and ref field mutation are covered.
- [ ] Invalid/unresolved calls and unsupported operations still fail closed.
- [ ] Register a genuine passing regression in the owner suite, run that gate,
  and record version/generated-source/binary verification before closure.

## 11. Related Papers

### Issues

- VIRC-ISS-0112/0113 discovered this independent downstream target limitation.
- VIRC-ISS-0030 is CLOSED for its narrower TCO fallback contract; this intake
  concerns general loop/helper control flow and does not rewrite that history.

### Plans

None allocated; verified intake only.

### Reports

VIRC-RPT-0115 records the host fixes and this separate foreign-target limitation.
No closure report for VIRC-ISS-0114 exists.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-19 | Opened after expanded target verification; preserved eight strict Wasm failures at every tier and proved the raw helper rejection predates 0112/0113. |
| 2026-11-19 | Linked VIRC-ISS-0112 |
| 2026-11-19 | Linked VIRC-ISS-0113 |
