---
id: "VIRC-ISS-0140"
type: "ISSUE"
domain: "VIRC"
title: "Local symbol scans make name resolution and type inference superlinear on wide scopes"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0139"
    - "VIRC-ISS-0141"
  plans:
    - "VIRC-PLN-0120"
  reports:
    - "VIRC-RPT-0147"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0140 — Local symbol scans make name resolution and type inference superlinear on wide scopes

## 1. Summary

In virc 2026.2.60 on macOS ARM64, semantic Pass 3 (name resolution)
and Pass 5 (type inference) each grow superlinearly on the established
O1 pressure fixtures. The remaining expensive loops look up local
symbols by walking each scope's symbol vector.

## 2. Context

VIRC-ISS-0139 qualified the indexed spill heap in .60. A fresh profile
of the installed binary against the same fixtures shows the streaming
lowering bucket at 52, 103 and 205 ms. This issue covers the separate
semantic local-symbol path. VIRC-ISS-0130 addressed dotted global lookup.

## 3. Expected Behavior

Name resolution and inference should process many declarations and
identifier uses within one scope without scanning all earlier local
symbols per use. Preserve lexical shadowing, source order, global
fallback, inferred types and diagnostics.

## 4. Actual Behavior

At 600, 1,200 and 2,400 groups, median Pass 3 time was 6.644, 21.816
and 78.916 ms. Median Pass 5 time was 5.825, 20.318 and 76.731 ms.
At the larger doubling the two passes grew 3.62× and 3.78×.

## 5. Reproduction

Use the pinned .60 compiler and the three 0139 pressure fixtures from
the [profile evidence](../../../docs/evidence/acceptance-2026-12-11/semantic-scaling-60/README.md).
Compile each at O1 with `--timings`. Observe its existing semantic
entry markers with `timestamps.rb`. Use the provided `scoped-fixture.rb`
control to split the same arithmetic and distinct local names across
blocks of at most 32 declaration groups.

## 6. Evidence

In the control series at 2,400 groups, Pass 3 fell from 79.220 to
10.650 ms and Pass 5 fell from 77.020 to 7.211 ms. Scoped timings for
600, 1,200 and 2,400 groups were 2.686, 5.418, 10.650 ms for Pass 3
and 1.797, 3.561, 7.211 ms for Pass 5. All emitted stdout matched the
original checksums. The original pressure inputs also matched the
release-qualified machine-code sections.

## 7. Scope

### Affected

- Non-global local lookup and same-scope predicates used by name
  resolution and by declaration and expression inference.

### Not affected / Unknown

- Pass 7 error-flow name collection is tracked in VIRC-ISS-0141.
- Other backends and asymptotic bounds for mixed workloads remain unmeasured.

## 8. Impact

The combined 155.647 ms at 2,400 groups accounts for about half of
semantic time and one quarter of compile wall time on this fixture.
Large generated functions with many locals in one scope are affected.

## 9. Preliminary Analysis

- CONFIRMED. `compiler/src/semantic/names/lookup.vri` uses forward
  linear searches in `pass3_lookup_chain` and
  `pass3_lookup_in_scope_exact`. The identifier walker takes the
  chain lookup. `compiler/src/semantic/infer/context.vri` sends local
  lookup through `pass5_lookup_scope_linear` for identifier inference,
  and also queries local scope during registration.
- CONFIRMED. The source-derived candidate count for the single use
  of each new temporary rises from 180,300 to 720,600 to 2,881,200 on
  the flat fixture. Narrow scopes reduce those candidates to 9,804,
  19,672 and 39,600 while retaining the same number of uses. These
  figures cover the temporary candidates, with other names and call
  sites outside that count.
- NOT_VERIFIED. The complete distribution of time across every lookup
  caller or the scaling of arbitrary semantic graphs.

## 10. Acceptance Criteria

- [ ] Register a bounded regression at 600, 1,200 and 2,400 groups that
  measures actual lookup candidate work and detects the flat-scope
  superlinear path independently of host timing.
- [ ] Improve the observed Pass 3 and Pass 5 scaling at fixed scope
  depth while preserving exact bindings, diagnostics, emitted output
  and repeated machine code. Cover shadowing, duplicate declarations,
  grouped assignments, visibility and global fallback.
- [ ] Repeat paired serial timings and peak RSS measurements on O1.
  Include the narrow-scope control to detect unnecessary overhead.

## 11. Related Papers

### Issues

- VIRC-ISS-0139 supplied the qualified .60 baseline and pressure fixtures.
- VIRC-ISS-0130 addressed global-name lookup on a distinct path.

### Plans

- VIRC-PLN-0120 records the approved Pass 3 index, Pass 5 BindingId
  path and compatibility gates.

### Reports

- VIRC-RPT-0146 qualifies the .60 release.
- VIRC-RPT-0147 qualifies the binding and type parity, standalone
  identity gate and clean .61 release.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Opened and triaged after repeated .60 pass timings and a scope-width control reproduced the local lookup bottleneck. |
| 2026-12-11 | Linked VIRC-ISS-0139 |
| 2026-12-11 | Linked VIRC-ISS-0141 |
| 2026-12-11 | Planned after the user selected BindingId lookups for Pass 5. |
| 2026-12-11 | Started implementation and preparation of the baseline differential checks. |
| 2026-12-11 | Linked VIRC-PLN-0120 |
| 2026-12-11 | Linked VIRC-RPT-0147 |
| 2026-12-11 | Advanced to VERIFYING after the registered scope regression, diagnostics, IDE facts and serial replay passed. |
| 2026-12-11 | Resolved after the standalone identity gate and clean 2026.2.61 release passed, with VIRC-RPT-0147 accepted. |
| 2026-12-11 | Closed after the installed artifact, registered regression and VPS validation were confirmed. |
