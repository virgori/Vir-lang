---
id: "VIR-RPT-0015"
type: "REPORT"
domain: "VIR"
title: "Default argument selector and lexical arena contract correction verification"
status: "ACCEPTED"
created: "2026-11-12"
updated: "2026-11-12"
owners:
  - "language"
  - "memory-management"
components:
  - "language-specification"
  - "call-resolution"
  - "lexical-lifetimes"
related:
  issues:
    - "VIR-ISS-0015"
    - "VIR-ISS-0016"
    - "VIR-ISS-0021"
    - "VIR-ISS-0022"
  plans:
    - "VIR-PLN-0015"
  reports:
    - "VIR-RPT-0010"
    - "VIR-RPT-0011"
    - "VIR-RPT-0012"
    - "VIR-RPT-0014"
supersedes: null
superseded_by: null
tags: []
---

# VIR-RPT-0015 — Default argument selector and lexical arena contract correction verification

## 1. Executive Summary

Corrected the resolution of four VIR ISSUEs through canonical specification and
governance changes. VIR-SPC-0017/0018 are version 3.8.0; VIR-SPC-0005 is 1.1.0.
The user requested these language/ISSUE corrections after the closure audit.
No compiler source, generated bundle, shipped binary or compiler version changed.

VIR-ISS-0021 is CLOSED for completed specification-only architecture
reconciliation, supported by corrected VIR-RPT-0010. VIR-ISS-0015, VIR-ISS-0016
and VIR-ISS-0022 are reopened and TRIAGED because their required implementation
or memory-verification evidence remains incomplete. No failing conformance
oracle was relaxed to present the current compiler as complete.

## 2. Source Issues

- VIR-ISS-0015 — explicit defaults and full call normalization.
- VIR-ISS-0016 — contextual enum member lookup.
- VIR-ISS-0021 — zero-RC architecture consistency.
- VIR-ISS-0022 — implicit loop lifetime/reclamation.

## 3. Source Plans

- VIR-PLN-0015 — correction package.
- Historical VIR-PLN-0010/0011/0012/0014 retain their original design/history;
  reciprocal continuation links identify the current plan.

## 4. Implementation Summary

### Default arguments

Declared expressions retain declaration-scope symbol identity. Needed defaults
evaluate once per call, after explicit arguments and in parameter order; normal
Copy/move/borrow, effects, cleanup and error propagation apply. Formal value
parameters/implicit this are outside default scope in this revision. Ordinary
generic inference precedes omission; defaults cannot invent unresolved types.

Named ordinary/method/free-UFCS calls can use resolved declaration metadata.
Structural function values/fields require full arity, because their type does
not contain default recipes. This explicitly corrects the earlier broad AC
wording about callable fields; it is a representation/ABI decision, not a test
workaround. Imported omission needs resolved default metadata, not caller-name
rebinding. Declaration defaults use qualified enum values, not contextual bare
selectors outside call-argument positions.

### Contextual selectors

The resolved callee/signature gives one concrete expected nominal enum type.
Ordinary lexical/import bindings win terminally. Only visible zero-payload
members participate. Count distinct exact-or-ASCII-case-fold matches together;
multiple members are ambiguous even when one is exact. Qualified enum syntax
remains case-sensitive. No global enum/method scan, overload inference from a
spelling, implicit payload, extra selector representation or new outside-call
fallback is introduced. Generic/indirect/visibility/diagnostic boundaries are
now explicit.

### Memory architecture and loop lifetime

Compiler-managed owned storage obeys lexical/iteration lifetimes. Place or
preserve the complete escaping owned graph in a sufficient destination region;
reclaim/reuse unrelated temporaries on ordinary and early exits. Explicit raw
allocations/handles keep their allocator API ownership/release obligations.
An escaping graph is not permission to retain an entire child arena.

The current literal-only scanner and loop-carried reset suppression are labeled
implementation limitations. Normal code does not require arena wrappers.
Bounded temporary usage is conditional on bounded per-iteration work and live
data, not an unconditional RSS promise. Reset bookkeeping, promotion, cleanup
and OS retention have separate costs; the fixed 0 ns/one-cycle table is removed
from the affected lifetime/placement sections.

## 5. Changes by Component

- VIR-SPC-0017/0018: bilingual §§4.6/4.6.1/4.8.5/14.1.1/14.1.2, versions,
  dates, revision history and source ISSUE links.
- VIR-SPC-0005: §3.5 follows §2.3; current scanner/reset behavior is separated
  from normative lifetime; MEM-LOOP evidence is correctly labeled functional.
- Four source ISSUEs: current decision/disposition, historical-baseline notice,
  completed normative ACs and pending implementation/verification gates.
- VIR-RPT-0010/0011/0012/0014: explicit dated corrections replace unsupported
  complete-conformance/no-limitations assessments while retaining history.
- Evidence pack: pre-correction snapshot, native controls, diagnostics and
  compiler identities. One compiled example uses consistent native int arrays.

## 6. Deviations from Plan

No material scope expansion. Review clarified that the lifetime guarantee is
for compiler-managed owned storage, not an automatic raw-pointer free policy.
The example's array element types were made consistently int before retaining
the final control; the normative point concerns lifetime, not sized conversion.

Original ISSUE/REPORT records from before this correction remain in
`docs/evidence/acceptance-2026-11-12/vir-contract-correction/before.tar.gz`.
Original revision rows are preserved in place. Prior closure claims are
explicitly corrected rather than silently accepted or erased.

## 7. Verification

### Native call controls and failed conformance probes

Command (macOS ARM64, O0, repository-root working directory):

```sh
/tmp/vir-contract-correction-runner \
  --manifest docs/evidence/acceptance-2026-11-12/vir-contract-correction/controls.tsv \
  --fixtures /Users/gengyang/Vir-3.0 \
  --virc /Users/gengyang/Vir-3.0/bin/virc \
  --target macos-arm64 --opt-level -O0 --require-metadata
```

The native runner was rebuilt from `tools/vir-test/src/main.vri` through its
module registry and signed to a temporary output. Result: **6 PASS / 3 FAIL /
0 BLOCKED / 9 total**, exit **1**. `controls.log` records the exact outcomes.

- PASS: existing default basic and UFCS outputs, selector call/shadowing outputs,
  the §4.8.5 pipeline value control (stdout 6), and qualified receiver control.
- FAIL COR-DEF-003: declaration default should bind the declaration's 7;
  current compiler prints caller-local 99.
- FAIL COR-SEL-004: case-fold collision must reject; current compiler emits an
  artifact and selects the first enum member.
- FAIL COR-SEL-005: resolved factory receiver should accept the selector;
  current compiler rejects with E2001 while the qualified control succeeds.

These are retained implementation failures, not regressions caused by changing
compiler code in this patch. Individual compile/run logs and the earlier audit
show the same behavior. No all-target conformance is inferred from these runs.

### Loop functional controls

The rebuilt runner executed `tests/memory_contract/manifest.tsv` with fixtures
`tests/memory_contract`, target `macos-arm64`, opt-level `-O0` and exact Vir
pattern filter `| MEM $- LOOP $- @0!3 |`. Result: **2 PASS / 0 FAIL / 0 BLOCKED**,
exit **0** (`loop-functional.log`). This establishes stdout/value preservation,
not bounded RSS, selective graph reclamation or structural mark/reset coverage.

### Document and governance verification

Both language editions were reviewed against the same declaration-default,
selector and lifetime decisions. Their examples use the same code/identifiers
apart from comments. Memory §2.3, revised §3.5 and language §§4.6/4.8.5 agree;
the blanket retention rule appears only as a labeled implementation limitation.
Versions, dates and correction history are current. Registry/paper validation,
focused diff/whitespace and local evidence checks are recorded in the pack.

## 8. Acceptance Criteria

Per-ISSUE mapping is retained in each ISSUE's live checklist and the corrected
original report's §8; the following is the current disposition:

- VIR-ISS-0015: normative grammar/scope/order/effects/ownership/generic/function-
  value/ABI decisions complete. Full implementation, imports/ownership/effects,
  indirect calls and target matrix remain unchecked. TRIAGED.
- VIR-ISS-0016: lookup/membership/shadowing/visibility/qualification/ambiguity,
  generic/context/representation and diagnostic requirements complete. Executed
  collision/receiver failures and remaining imported/payload/indirect/target
  coverage block closure. TRIAGED.
- VIR-ISS-0021: English/Vietnamese zero-RC replacement and cross-reference/cost
  reconciliation complete; paper validation supports narrow specification
  closure in VIR-RPT-0010. CLOSED. Runtime conformance is explicitly owned by
  VIR-ISS-0022, not silently certified.
- VIR-ISS-0022: normative loop lifetime, optional arena guidance and heuristic
  boundaries complete. Measurement/structural, helper/nested graph/replacement,
  borrow/alias/early-exit and O0–O3/backend gates remain unchecked. TRIAGED.

## 9. Known Limitations

No compiler behavior was fixed by this documentation/governance correction.
The current compiler still fails three independent call-contract probes. No
fresh RSS, all-backend memory, Windows/FreeBSD, fixed-point or full O0–O3 matrix
was executed here. Native controls do not establish every normative clause;
unexecuted effect/import/generic/indirect/payload/cleanup gates remain pending.

The source language specification can lead implementation. Its explicit
unsupported-case/diagnostic requirements are requirements, not claims that the
current compiler already meets them. No compiler patch version is consumed by
this specification/test/governance-only change.

## 10. Remaining Work

VIR-ISS-0015, VIR-ISS-0016 and VIR-ISS-0022 remain open owners for the unchecked
acceptance gates. VIRC-ISS-0062/0063 name historical compiler work, but their
closed status is not used as proof of the corrected contracts. Future compiler
implementation requires an appropriate implementation plan, native evidence,
canonical/generated sync and the compiler version-completion gate.

## 11. Conclusion

PARTIALLY_RESOLVED

The requested specification correction package is complete. This conclusion
does not re-close the three issues with remaining implementation/verification
work; only the scope-limited VIR-ISS-0021 reconciliation is closed.

## 12. Related Papers

- VIR-ISS-0015, VIR-ISS-0016, VIR-ISS-0021, VIR-ISS-0022.
- VIR-PLN-0015 and historical VIR-PLN-0010/0011/0012/0014.
- Corrected VIR-RPT-0010/0011/0012/0014.
- VIR-SPC-0005, VIR-SPC-0017, VIR-SPC-0018, VIR-SPC-0022, VIR-SPC-0023.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-12 | Corrected four VIR resolutions at the user's request; published versioned bilingual/memory contracts, scoped closure and retained native failing evidence; linked original reports and current plan |
