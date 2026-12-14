---
id: "STLB-ISS-0075"
type: "ISSUE"
domain: "STLB"
title: "New audio and multimedia modules are missing from the conformance inventory"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-07"
updated: "2026-12-08"
owners: []
components: []
related:
  issues:
    - "STLB-ISS-0035"
  plans:
    - "VIRC-PLN-0116"
  reports:
    - "VIRC-RPT-0133"
    - "VIRC-RPT-0134"
supersedes: null
superseded_by: null
tags: []
---

# STLB-ISS-0075 — New audio and multimedia modules are missing from the conformance inventory

## 1. Summary

67 active audio/multimedia Module IDs in `stdlib/stdlib.vri` are absent from
`stdlib/conformance/modules.tsv`. The native inventory validator rejects the
current tree, preventing standalone module smoke checks from starting.

## 2. Context

Found during the 2026-12-07 retrospective audit of closures dated
2026-11-22..2026-12-07. Current compiler is 2026.2.50; the complete `min` run
reports 1455/1501 PASS, with two Group 3 gates failing on this inventory.

## 3. Expected Behavior

Every active registered Module ID has a truthful inventory classification,
security tier, maturity, dependency boundary and executable test mapping.
Inventory validation succeeds before the per-module compiler smoke suite.

## 4. Actual Behavior

Native validation reports `stdlib.vri=293 modules.tsv=226 registry_docs=62
errors=67`, including `audio`, `resona`, `muxera`, `flexion`, `pictura`,
`glyphora`, `scaena`, `cinera` and their submodules. The inventory and
conformance-negative suites stop before their intended downstream checks.

## 5. Reproduction

```sh
./bin/vir-stdlib-check --validate-inventory
./run_tests.sh 3
```

First command exits 1. The audit's registered `closure-audit` tests do not
waive the ordinary conformance inventory gate.

## 6. Evidence

`docs/evidence/acceptance-2026-12-07/closure-audit/stdlib-inventory.log` and
`min-current.log`; native checker source
`tools/vir-stdlib-check/src/inventory.vri`; owning gate
`tests/test_stdlib_modules.sh` and Group 3 in `run_tests.sh`.

## 7. Scope

### Affected

- The 67 IDs enumerated by the native validator; inventory/test traceability.

### Not affected / Unknown

- Runtime correctness of those modules is a separate result: enhanced audio
  80/80 and GPU/media 6/6 pass in this audit. No runtime defect follows merely
  from a missing inventory row. Historical external-oracle claims remain separate.

## 8. Impact

Registry-derived smoke/security gates are red; module maturity and required
tests cannot be checked as a complete inventory. This is S2/P2 governance and
verification integration work, not evidence that all 67 runtimes are broken.

## 9. Preliminary Analysis

- CONFIRMED: set mismatch and validator exit 1 reproduced on the current tree.
- OBSERVED: the missing names belong to recently added audio/media families.
- NOT_VERIFIED: appropriate maturity/security tiers for every individual API;
  do not fill rows mechanically as stable to make the check green.

## 10. Acceptance Criteria

- [x] Classify all 67 IDs against actual exports, dependencies and security
  policy; add accurate inventory rows, contract references and test mappings.
- [x] Native `--validate-inventory` passes with zero unclassified IDs; retain
  negative controls for unclassified modules and invalid security promotion.
- [x] `tests/test_stdlib_modules.sh` reaches and runs the complete module smoke
  set, distinguishing compiler baseline failures and per-module failures.
- [x] Owning Group 3 tests and accepted verification REPORT record results,
  target/optimization coverage and remaining failures without hiding them.

## 11. Related Papers

### Issues

Discovered during VIRC-PLN-0115; this independent issue does not bulk-reopen
unrelated historical module closures outside the selected date window.

### Plans

No implementation PLAN yet.

### Reports

VIRC-RPT-0133 records discovery and current failing gate.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | DRAFT → OPEN → TRIAGED after native reproduction: 67 active audio/multimedia IDs missing from conformance inventory; no production fix made. |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked STLB-ISS-0035 |
| 2026-12-07 | Linked VIRC-PLN-0116 |
| 2026-12-08 | Linked VIRC-RPT-0134 |
| 2026-12-08 | TRIAGED → CLOSED via accepted `VIRC-RPT-0134`: `./bin/vir-stdlib-check --validate-inventory` passes (`293/293, errors=0`), `stdlib/vir/audio/parallel.vri` `task` collision fixed, and Group 3/32 conformance gates pass on `virc 2026.2.51`. |
