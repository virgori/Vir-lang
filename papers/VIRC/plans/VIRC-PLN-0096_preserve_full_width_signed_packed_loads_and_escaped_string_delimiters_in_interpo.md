---
id: "VIRC-PLN-0096"
type: "PLAN"
domain: "VIRC"
title: "Preserve full-width signed packed loads and escaped string delimiters in interpolation expressions"
status: "COMPLETED"
created: "2026-11-19"
updated: "2026-11-19"
owners:
  - "compiler"
components:
  - "typed-memory"
  - "lexer"
  - "string-interpolation"
related:
  issues:
    - "VIRC-ISS-0112"
    - "VIRC-ISS-0113"
  plans: []
  reports:
    - "VIRC-RPT-0115"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0096 — Preserve full-width signed packed loads and escaped string delimiters in interpolation expressions

## 1. Objective

Restore the specified packed signed-i64 field operations and escaped inner
string literals in interpolation, without weakening validation or oracles.

## 2. Source Issues

- VIRC-ISS-0112
- VIRC-ISS-0113

## 3. Scope

### In Scope

- Canonical signed full-width MIR load metadata, escaped interpolation string
  scanning with source spans, focused boundary fixtures and owner registration.
- O0–O3 host execution, cross-target compile/structural checks, compiler version
  increments and generated bundle/binary verification for both source issues.

### Out of Scope

- Specification changes, unrelated compiler defects or GPU/UI implementation.
- Claiming foreign target runtime correctness from host or assembly checks.

## 4. Current Architecture

CONFIRMED: `ast_to_mir/builder.vri:emit_load_typed` negates width for every
signed load, producing -8 for packed i64. `lir_is_valid_typed_mem_aux` permits
8 for full-width loads and signed -1/-2/-4 only; all lowerers enforce it.
CONFIRMED: `lexer/strings.vri` scans raw quoted literals inside $(...) but
passes the backslash of an escaped opening delimiter to operator scanning.
The original packed and interpolation reproductions both exit 1 on 2026.2.35.

## 5. Proposed Architecture

Canonicalize signed width 8 to positive 8 at MIR emission; narrower signed
loads retain sign extension and the validator remains strict. Add a focused
scanner for escaped inner delimiters. Decode the outer escape layer and inner
literal layer while advancing the original source cursor; do not rewrite source
bytes or let literal parentheses alter interpolation expression depth. Preserve
raw-inner-quote behavior, $$ handling, token spans and failure diagnostics.

## 6. Design Decisions

### Decision 1 — Canonicalize full-width load metadata

**Decision:** Signed full-width loads use aux 8 at their source.

**Rationale:** A 64-bit register already contains every bit; no sign extension
is required. Existing lowerers agree on this representation.

**Alternatives considered:** Admitting -8 throughout all LIR validators and
lowerers, or changing only the packed fixture's field type.

**Trade-offs:** No new IR representation or backend special case is needed.

### Decision 2 — Decode inner literals without rewriting the source

**Decision:** Recognize escaped delimiters only within interpolation expressions,
using a two-layer scanner that retains physical start/length and error offsets.

**Rationale:** Global unescaping could corrupt expression boundaries and source
locations; accepting the raw-quote workaround alone would violate §12.6.

**Alternatives considered:** Re-lexing a rewritten expression buffer or requiring
unescaped inner quotes. Both lose an existing contract or source provenance.

**Trade-offs:** A focused decoding path must be covered for escaped quotes,
backslashes, dollars, empty strings, UTF-8, parentheses and malformed closure.

## 7. Implementation Plan

### Phase 1 — Packed signed metadata

- files/modules: `compiler/src/lower/ast_to_mir/builder.vri`, boundary packed
  fixtures, their manifest and nearest `module.list`.
- changes: normalize full-width signed loads; test extrema, offsets 1/3/7,
  ref writes and adjacent byte guards.
- dependencies: current LIR metadata contract and existing lowerers.
- expected result: PACKEDGE-003/004 and new extrema case pass without relaxing
  typed-memory validation.

### Phase 2 — Escaped interpolation literal scanning

- files/modules: `compiler/src/frontend/lexer/strings.vri`, boundary interpolation
  fixtures, manifest and module registry.
- changes: recognize escaped delimiters, decode inner literal escapes, retain
  source spans and reject unterminated escaped literals.
- dependencies: original cursor/token/StringBuilder functions.
- expected result: INTERPEDGE-004 and escape edge cases pass; existing negative
  diagnostics and raw/dollar/field/index/order controls remain enforced.

### Phase 3 — Integration and closure

- files/modules: generated compiler bundle via sync tool, version metadata via
  bump tool, owner groups 7/12/31 and focused verification evidence.
- changes: verify official baseline, bump once per compiler-changing issue,
  rebuild and run owner groups and the full boundary O0–O3 matrix.
- dependencies: phases 1/2 and authoritative release tag.
- expected result: accepted report maps each issue to a registered passing
  regression and explicit target limitations.

## 8. Compatibility

No public API, ABI, serialized format, stdlib or LSP protocol changes. Valid
sources previously rejected can compile. Raw inner literals and existing
interpolation syntax remain compatible. Neither normative specifications nor
existing stdout expectations are changed.

## 9. Migration

No migration required.

## 10. Validation Plan

- Reproduce both original failures and preserve the pre-fix compiler identity.
- Run all boundary cases at O0/O1/O2/O3 with exact stdout/diagnostic oracles.
- Run owner groups 7 and 12; rerun group 31 integrity/interpolation coverage.
- Check relevant parameter, FFI and register/mold controls.
- Compile packed/escaped-literal fixtures for ARM64, x86-64, RISC-V and Wasm;
  distinguish structural checks from foreign runtime execution.
- Validate canonical syntax, generated synchronization, version policy, paper
  registry and all VPS documents. Record source and binary hashes.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Incorrect escape-depth interpretation | Medium | Literal text or expression boundary changes | Independent quote/backslash/parenthesis/dollar and malformed controls |
| Source positions change after decoding | Medium | Misplaced diagnostics | Advance the original cursor and retain physical spans |
| Cross-target unaligned behavior | Medium | Runtime fault on a foreign ISA | Record exact structural/runtime scope and do not infer foreign execution |

## 12. Rollback Strategy

Revert only the scoped canonical fixes if verification establishes a regression,
then resynchronize and rebuild. Keep regressions and historical logs; do not
reclassify valid positive fixtures as expected failures.

## 13. Exit Criteria

- [x] Both canonical fixes and focused regressions completed.
- [x] Boundary O0–O3 and owner groups 7/12 pass; runner integrity remains green.
- [x] All acceptance criteria mapped to evidence and target limitations stated.
- [x] Exactly one verified compiler patch increment per source issue.
- [x] Accepted report links both issues, plan and reproducible evidence.

## 14. Related Papers

- VIRC-ISS-0112 and VIRC-ISS-0113 — source issues.
- VIR-SPC-0018 §§7.3, 12.3, 12.6 and VIR-SPC-0022 — governing language contracts.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-19 | DRAFT → REVIEW → APPROVED → ACTIVE under the user's request to finish both remaining issues; recorded verified causes and intended implementation/verification. |
| 2026-11-19 | ACTIVE → COMPLETED with ACCEPTED VIRC-RPT-0115: all host boundary tiers and owner/integration groups pass on .37, and the independent pre-existing Wasm control-flow limitation is explicitly tracked by VIRC-ISS-0114. |
| 2026-11-19 | Linked VIRC-ISS-0113 |
| 2026-11-19 | Linked VIRC-RPT-0115 |
