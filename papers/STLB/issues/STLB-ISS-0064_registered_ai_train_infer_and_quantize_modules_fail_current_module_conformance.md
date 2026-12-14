---
id: "STLB-ISS-0064"
type: "ISSUE"
domain: "STLB"
title: "Registered AI train infer and quantize modules fail current module conformance"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-17"
updated: "2026-11-20"
owners:
  - "stdlib"
components:
  - "ai.train"
  - "ai.infer"
  - "ai.quantize"
  - "module-dependencies"
  - "public-api"
  - "tests"
related:
  issues:
    - "STLB-ISS-0065"
    - "VIRC-ISS-0117"
  plans:
    - "STLB-PLN-0055"
  reports:
    - "STLB-RPT-0054"
supersedes: null
superseded_by: null
tags:
  - "ai"
  - "module-conformance"
  - "api-naming"
  - "e2115"
---

# STLB-ISS-0064 — Registered AI train infer and quantize modules fail current module conformance

## 1. Summary

The registered `ai.train`, `ai.infer` and `ai.quantize` library modules fail
semantic-check entry at module resolution. All three combine include and
selective import for the allocator module and receive E2115. Public naming
and obsolete inference documentation also require conformance review.

## 2. Context

`stdlib/stdlib.vri` registers all three modules. The active module contract
requires one dependency form per canonical module identity; VIR-SPC-0020
governs the public API naming and migration policy. Native compiler `train`,
`infer` and `quantize` constructs are distinct from these library modules.

## 3. Expected Behavior

All three registered modules resolve and pass semantic/ownership checking,
and real consumers import and call their intended exports. Public names and
examples conform to VIR-SPC-0020 with an explicit compatibility decision.
Documentation accurately distinguishes native constructs from library helpers.

## 4. Actual Behavior

- `ai/train.vri:24-25`, `ai/infer.vri:24-25` and
  `ai/quantize.vri:22-23` repeat allocator include/import dependencies.
- Each direct `--check` exits 1 with E2115 before downstream API behavior can
  be verified; later semantic or ownership failures may still be masked.
- Exports include legacy spellings such as `train_config`, `infer_begin` and
  `quantize_tensor`. Their existence does not establish a compatibility waiver.
- The `ai.infer` header says native block parsing is future work, although the
  native infer/train fixtures now execute successfully.

## 5. Reproduction

```sh
./bin/virc stdlib/vir/ai/train.vri --check -q
./bin/virc stdlib/vir/ai/infer.vri --check -q
./bin/virc stdlib/vir/ai/quantize.vri --check -q
```

Each command exits 1 and reports `conflicting module dependency: cannot combine
include and import for 'stdlib::/alloc'` with code E2115 on compiler 2026.2.33.

## 6. Evidence

- `docs/evidence/acceptance-2026-11-17/ai-ml-issue-intake/` stores
  `train-check.log`, `infer-check.log` and `quantize-check.log`, plus snapshot
  hashes and exact commands in `README.md`.
- Active registry mappings: `stdlib/stdlib.vri`, `ai.train`, `ai.infer` and
  `ai.quantize`.
- Dependency declarations, exports and module headers in the three sources.
- The stored native AI O0/O3 suite logs pass 43/43 and do not establish
  compilation or usability of these separate library modules.

## 7. Scope

### Affected

- Dependency closure and semantic/ownership validity of these three modules.
- Their actual exports, API naming migration, examples and native/library
  capability documentation.

### Not affected / Unknown

- The complete remaining `ai.*` subtree has not been audited here.
- End-to-end training behavior is tracked separately by STLB-ISS-0065.
- Native quantize codecs and compiler module enforcement are not to be weakened
  to accept invalid library dependency declarations.
- Linux/Windows/GPU library execution is not verified by this intake.

## 8. Impact

Users cannot currently consume these registered AI modules successfully through
the checked compilation path. Passing native AI fixtures can obscure this
library failure. S1/P1 records the unusable public module surface independently
of the larger training feature work.

## 9. Preliminary Analysis

- CONFIRMED: all three commands reproduce E2115 and exit 1; duplicate
  dependencies and legacy exports are present in active sources.
- OBSERVED: native AI constructs pass the separate O0/O3 contract suite.
- HYPOTHESIS: resolving the first dependency conflict will expose further
  stale imports, export names or ownership violations; audit rather than assume.
- NOT_VERIFIED: any downstream public function behavior after dependency repair.

## 10. Acceptance Criteria

- [x] Each registered module and real public-import consumer compiles and
  passes semantic/ownership checks without redundant include/import pairs.
- [x] Audit transitive imports and every intended export against the active
  registry and definitions; fix subsequent errors exposed by the first repair.
- [x] Public API names, parameters, constants and examples follow VIR-SPC-0020,
  with a documented migration decision and no invented compatibility aliases.
- [x] Replace stale parser/runtime-mode claims with verified native/library
  boundaries, including quantization codec and storage distinctions.
- [x] Register compile and runtime consumer regressions for all three modules
  in a suite invoked by `./run_tests.sh`; execute O0–O3 on the claimed host.
- [x] Record supported target coverage and limitations in an accepted REPORT
  before closure; retain the existing native AI contract baseline.

## 11. Related Papers

### Issues

- STLB-ISS-0065 — behavior beyond restoring module conformance.
- VIRC-ISS-0117 — x86_64 `LIR_RT_FREE` compiler bug discovered during `linux-x86_64` verification.

### Plans

- STLB-PLN-0055

### Reports

- STLB-RPT-0054

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Opened from three reproduced E2115 failures, verified registry/source references and public API/documentation audit |
| 2026-11-17 | Linked STLB-ISS-0065 |
| 2026-11-20 | Linked STLB-PLN-0055 |
| 2026-11-20 | Closed as verified under STLB-PLN-0055 and accepted report STLB-RPT-0054 (`AI-044`..`AI-049` passing O0–O3 in `./run_tests.sh 26`). |
| 2026-11-20 | Linked STLB-RPT-0054 |
| 2026-11-20 | Linked VIRC-ISS-0117 |
