---
id: "VIRC-RPT-0148"
type: "REPORT"
domain: "VIRC"
title: "On-demand CFA declaration collection parity and serial native measurements"
status: "ACCEPTED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0141"
  plans:
    - "VIRC-PLN-0121"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0148 — On-demand CFA declaration collection parity and serial native measurements

## 1. Executive Summary

Pass 7 now collects function declaration names only when error-flow
validation consumes them. The clean 2026.2.62 release preserved .61
binding facts, ordered diagnostics and emitted machine code on the
focused native matrix. At 2,400 flat groups, median Pass 7 fell from
32.227 to 0.995 ms.

## 2. Source Issues

- VIRC-ISS-0141

## 3. Source Plans

- VIRC-PLN-0121

## 4. Implementation Summary

The first isolate membership or retry atomic-membership query
builds the function's name set once. Following queries reuse it.
Functions without consumers perform zero declaration collection.
The collector preserves the original parameter and declaration
walk, including the exclusion of try subtrees. Entering a nested
function saves the current context, and leaving it restores the
parent's populated or unpopulated state.

The set has growable hash slots and dense names in first-seen
order. It checks byte-identical names with the existing equality
predicate. Retry mutations keep their original iteration order
and warnings. Isolate, atomic and revert-reset checks use indexed
membership.

## 5. Changes by Component

- `compiler/src/semantic/cfa/name_set.vri` implements the ordered
  exact-name set using the existing name hash.
- `cfa/error_flow.vri`, `cfa/context.vri` and
  `sem_pass7_cfa.vri` wire lazy context, isolate checks and retry
  diagnostics. Pass 7 out-parameter analysis keeps its current path.
- `compiler/tests/semanticCfaNameProbe.vri` and the two error-flow
  fixtures are registered under `./run_tests.sh perf-hotspots`.
  The compiler module registry and generated source are synchronized.

## 6. Deviations from Plan

Work counts and scan-oracle checks used a private instrumented compiler.
The final paired measurements used the uninstrumented .62 release built
from the same Pass 7 source.

## 7. Verification

### Tests

- `VIRC="$candidate_wrapper" ./run_tests.sh perf-hotspots` passed from
  the scoped .61 source tree and again from the working tree. The
  registered 0141 gate checked
  ordered duplicate handling and growth, three retry warnings,
  duplicate and foreign isolate diagnostics, and exact runtime output.
- `tests/test_saga_diagnostics.sh` passed. Native `vir-test` passed
  all six Saga rows on macOS ARM64 at O1.
- The 12 main diagnostic cases and three additional controls matched
  .61, including warning order and spans. The additional cases cover
  nested tries, a late name and a nested function between two uses of
  its parent's index. The nested-function case recorded two builds
  and produced the same machine code and stdout.
- Four `--ide-semantic` cases matched the reference's structured
  binding and type facts. Successful diagnostic fixtures matched
  native stdout and machine text.

### Regression

Three alternating serial pairs at each of 600, 1,200 and 2,400 groups
gave these Pass 7 medians:

- Flat source. 2.395/8.306/31.072 → 0.255/0.492/0.961 ms.
- Narrow scopes with distinct names. 2.395/8.292/31.264 →
  0.256/0.496/0.974 ms.
- Narrow scopes with repeated spellings. 0.627/1.228/2.445 →
  0.256/0.493/0.970 ms.

At 2,400 flat groups, compile wall time fell from 474.159 to
434.336 ms and CPU from 470.727 to 432.099 ms. Peak RSS stayed
at 76.703 MiB. The flat pressure cases registered zero index
builds and zero declaration visits at every size.

Each try-bearing workload had two isolate reads and exactly one
function index build. Counts of declaration visits, hash-slot
probes, insertion attempts and rehashed names totaled
4,984/10,100/20,369. Growth stays within 2.5× per doubling.
The legacy-scan oracle matched all 607/1,207/2,407 indexed
membership and duplicate decisions in that series.

### Conformance

The 54 pressure compiles and executions matched .61 stdout and the
complete Mach-O `__TEXT,__text` section. Try-bearing checks also
matched the baseline text and returned 3 at all three sizes.
The [native evidence](../../../docs/evidence/acceptance-2026-12-11/semantic-cfa-0141/README.md)
contains the runner logs, counters, source and compiler provenance,
measured samples, text hashes and private trace patch.

### Clean release qualification

The authoritative tag `v2026.2.0` resolves to
`5d26482681f774ed21022db1b8cd2c9297bdb1d2`. The ledger assigns
`2026.2.62` to VIRC-ISS-0141 exactly once. Qualified source commit
`9d444bee687b4cf46df151069d619e4f7c460ac8` applies the 0141 changes
and release metadata to the qualified .61 snapshot. The .61 compiler
built `compiler/src/entry.vri` at O0 in 157.175 s. The checkout was
clean before and after the build and after testing.

- `VIRC=./bin/virc ./run_tests.sh perf-hotspots` ran and passed
  `compiler/tests/semanticCfaNameProbe.vri` and
  `tests/perf_contract/cfa_error_flow_{reuse,isolate_rejected}.vri`
  through `tests/perf_contract/test_hotspots.sh`. The working tree
  passed the same mode with the qualified binary. The ordered
  name-set probe rehashed 4,088 entries across 2,400 distinct names.
  The positive fixture emitted three W0302 warnings and the expected
  stdout. The negative fixture emitted two E3071 errors.
- The Saga diagnostics gate passed, and the native Saga manifest
  passed 6/6. The .61 and .62 compilers matched across 15 structured
  diagnostic comparisons and four `--ide-semantic` comparisons.
  Successful diagnostic fixtures produced identical stdout and machine
  text in seven pairs.
- At 600, 1,200 and 2,400 flat groups the Pass 7 medians were
  2.403/9.197/32.227 → 0.257/0.505/0.995 ms. The 2,400-group
  compile took 493.168 → 454.775 ms wall time and 486.766 →
  451.396 ms CPU. Peak RSS was 76.703 → 76.672 MiB. Pass 7
  improved on both controls at every size. The 2,400-group reused-name
  control's end-to-end median rose from 514.583 to 516.466 ms, with
  Pass 7 at 2.433 → 0.988 ms.
- All 27 serial pressure pairs and three try-bearing pairs matched
  stdout and the complete Mach-O `__TEXT,__text` section. The previous
  work-count and legacy-oracle comparisons used the same Pass 7
  source with the trace patch applied to a private copy.
- Version policy, generated-source sync, signature and installed
  binary identity passed. Workspace `bin/virc` has the qualified
  SHA-256 `3a5c09e261ff831c1323f046dae7c98389a527b6a02975d4e9b51f072b67f78f`.

The [release evidence](../../../docs/evidence/acceptance-2026-12-11/semantic-cfa-0141/README.md#clean-2026262-release)
records the clean source, compiler identities, ledger, samples and gate results.

## 8. Acceptance Criteria

- [x] Register and pass the bounded CFA work regression.
- [x] Verify zero collection without consumers and one materialization
  per consuming function in the measured corpus.
- [x] Preserve diagnostic ordering, binding facts, runtime output and
  machine-code parity against .61.
- [x] Measure all three sizes and both scoped controls serially.
- [x] Complete clean internal release verification and version allocation.

## 9. Known Limitations

The qualification covers native macOS ARM64. Linear-scan membership
checking and work counters run in separate instrumented samples. The
clean release timing and compatibility results use the production binary.

## 10. Remaining Work

None for the scoped native release gate.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-RPT-0147 qualifies the .61 baseline.
- VIR-SPC-0012 and VIR-SPC-0018 §13.7 govern error flow.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Recorded on-demand CFA implementation and completed serial native verification against .61. |
| 2026-12-11 | Accepted the clean 2026.2.62 internal release and verified the installed binary. |
