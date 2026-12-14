---
id: "VIRC-ISS-0112"
type: "ISSUE"
domain: "VIRC"
title: "Packed signed 64 bit field access fails typed memory validation"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-11-19"
updated: "2026-11-19"
owners:
  - "compiler"
components:
  - "packed-entity"
  - "typed-memory"
  - "mir"
  - "lir"
related:
  issues:
    - "VIRC-ISS-0114"
  plans:
    - "VIRC-PLN-0096"
  reports:
    - "VIRC-RPT-0115"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0112 — Packed signed 64 bit field access fails typed memory validation

## 1. Summary

CONFIRMED: reading an `i64` field of a valid packed entity aborts compilation
with `invalid typed memory aux in LIR Load/Store instruction`. A ref argument
test exposed the problem, but a reduced direct field-read case fails too.

## 2. Context

VIR-SPC-0018 §7.3 requires packed byte layout and normal field operations.
Signed 64-bit fields are valid types; an unaligned byte offset cannot turn the
program into invalid LIR. §14 permits addressable fields as ref arguments.

## 3. Expected Behavior

The three-field packet (u8, i64, u8) prints guards 165/90 and signed value -17.
Ref mutation preserves guard bytes. Native and assembly output either implement
the specified operation or diagnose a genuinely unsupported target explicitly.

## 4. Actual Behavior

Historical pre-fix observation on 2026.2.35; the current repair and acceptance
evidence are recorded in section 10 and VIRC-RPT-0115.

PACKEDGE-003 (ref i64) and PACKEDGE-004 (direct i64 field read) fail during the
backend typed-memory gate. PACKEDGE-001/002/005 and PARAMEDGE-006 are controls:
packed u64, narrower signed fields, packed ref u64, and ordinary ref i64.

## 5. Reproduction

Run the boundary manifest with `--filter PACKEDGE`, or compile
`tests/boundary_contract/packedSigned64.vri` with `./bin/virc` at O0 through O3.
The original ref reproducer is `tests/boundary_contract/packedRef.vri`.

## 6. Evidence

See `docs/evidence/acceptance-2026-11-19/boundary-suite-audit/` for compiler
identity and tier logs. On macOS ARM64 all tiers reject the packed i64 cases;
the controls remain independently checked by the same manifest.

## 7. Scope

### Affected

Packed signed 64-bit field reads, including code following ref mutation, and
the MIR/LIR typed-memory metadata boundary.

### Not affected / Unknown

No universal ref failure or arbitrary packed-layout corruption is claimed.
Other targets' runtime execution is NOT_VERIFIED in this audit.

## 8. Impact

Valid packed FFI/protocol structures containing i64 cannot compile. Manual
repacking or changing field types is a workaround, not conformance.

## 9. Preliminary Analysis

- CONFIRMED: `ast_to_mir/expr.vri` passes packed field size/signedness to
  `emit_load_typed`; LIR copies typed aux.
- OBSERVED: `lir_is_valid_typed_mem_aux` accepts 8 and negative 1/2/4, but not
  negative 8; the backend rejects the generated memory metadata.
- HYPOTHESIS: normalize signed full-width loads or make the metadata contract
  consistent throughout verification and lowering. No implementation is chosen.
- This is distinct from VIRC-ISS-0060's historical discarded-width emission:
  the observed current failure is a validation rejection, not oversized stores.

## 10. Acceptance Criteria

- [x] PACKEDGE-003/004 pass with exact stdout at O0 through O3.
- [x] Packed ref u64, ordinary ref i64, and narrow signed controls remain green.
- [x] Signed extrema and unaligned offsets have target-appropriate coverage.
- [x] Register the passing regressions in owner group 7 and verify that group.
- [x] No weakening of typed-memory validation or source expectations.

Current evidence: VIRC-RPT-0115 and
`docs/evidence/acceptance-2026-11-19/boundary-0112-0113-fix/`. Group 7 is
65/65 PASS; the host boundary suite is 40/40 at every tier. General Wasm
control-flow rejections remain explicit and are separately tracked by
VIRC-ISS-0114; direct packed i64 read now executes successfully through WASI.

## 11. Related Papers

### Issues

VIRC-ISS-0060 is relevant historical context; its different failure mode does
not constitute evidence that this signed-full-width case passes.

### Plans

- VIRC-PLN-0096 — normalize full-width metadata and verify boundary behavior.

### Reports

- VIRC-RPT-0115 — implementation and verification evidence in progress.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-19 | Opened after reducing a packed ref failure to a direct signed i64 field read; registered PACKEDGE-003/004 in group 7. |
| 2026-11-19 | OPEN → TRIAGED → PLANNED → IMPLEMENTING under the user's fix request; normalized signed width 8 at MIR emission without changing LIR validation. Added PACKEDGE-006 extrema/unaligned/ref/guard coverage. |
| 2026-11-19 | VERIFYING: owner group 7 65/65 PASS, all host O0–O3 boundary cases pass, cross-target compilation and WASI direct-load coverage recorded; independent existing Wasm branch limitation isolated as VIRC-ISS-0114. |
| 2026-11-19 | VERIFYING → RESOLVED after complete integration groups 3/4/14/15/16/31, version/generated/binary checks and accepted VIRC-RPT-0115 concluded READY_FOR_CLOSE for this issue. |
| 2026-11-19 | RESOLVED → CLOSED after registry parity and full VPS validation passed; all acceptance criteria have direct evidence and independent Wasm limitations remain tracked under VIRC-ISS-0114. |
| 2026-11-19 | Linked VIRC-PLN-0096 |
| 2026-11-19 | Linked VIRC-RPT-0115 |
| 2026-11-19 | Linked VIRC-ISS-0114 |
