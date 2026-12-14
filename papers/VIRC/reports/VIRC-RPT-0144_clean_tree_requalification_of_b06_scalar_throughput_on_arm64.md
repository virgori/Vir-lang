---
id: "VIRC-RPT-0144"
type: "REPORT"
domain: "VIRC"
title: "Clean tree requalification of B06 scalar throughput on ARM64"
status: "ACCEPTED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0041"
  plans:
    - "VIRC-PLN-0118"
  reports: []
supersedes: null
superseded_by: null
tags: []
---


# VIRC-RPT-0144 — Clean tree requalification of B06 scalar throughput on ARM64

## 1. Executive Summary

Three independent runs of the maintained B06 harness from a clean local Git
snapshot passed all six workloads and checksum checks at 1.11, 1.09 and 1.12
times Go composite throughput. A separate five-pair replay against the
previous compiler confirmed the runtime recovery within the existing 5%
per-workload regression limit. VIRC-ISS-0041 retains its original 2026.2.6
version allocation.

## 2. Source Issues

- VIRC-ISS-0041

## 3. Source Plans

- VIRC-PLN-0118

## 4. Implementation Summary

The current remediation uses shared MIR guard facts and integer Select,
with native ARM64 immediate comparisons, shift, scaled loads and CSEL.
Both workloads and expected checksum rules are unchanged. The B06 driver
now dispatches the all-workload and warm-up arguments explicitly.

## 5. Changes by Component

- In MIR, the nonnegative edge proof eliminates signed division on the
  qualified path. The integer Select transform speculates only the audited
  pure arithmetic arms. In the effectful case, the conditional call stays
  behind the branch.
- The LIR allocation and ARM64 emitter consume the operand through liveness
  and spill rewriting. Native assembly places the branch state in x20 with
  a saved value at `[fp, #-88]`. The hot kernel uses LSR and CSEL and no SDIV.
  The bounds kernel uses scaled indexed LDR.
- The B06 runner keeps the same Go comparator, scenario settings and
  numerical gates. `perf-hotspots` registers the signed arithmetic and
  conditional-effect regressions in `run_tests.sh`.

## 6. Deviations from Plan

Verification used the bounded serial scope of VIRC-PLN-0118. The original
full minimum-suite and self-host fixed-point runs remain historical evidence
in VIRC-RPT-0069. This requalification did not repeat those large runs.

## 7. Verification

### Tests

- `VIRC=./bin/virc ./run_tests.sh perf-hotspots` passed 6/6, including O0–O3
  execution and the structural check for CSEL on the pure arm only.
- `VIRC=./bin/virc bash tests/test_irc_contract.sh` passed 7/7.
- The original entity-constructor regression printed the verified value
  `52` at O0 and O2.
- The maintained B06 runner ran three times with `B06_REQUIRE_CLEAN=1`,
  Go 1.26.1 and a freshly built native `bin/virc 2026.2.59` at O2. Every
  run passed all six per-workload gates and the composite gate.

### Regression

The five-pair replay built the same Vir source with the original 2026.2.58 and
the clean candidate. The largest increase among the six paired medians was
1.15% in register pressure. The branch-loop medians were 114.53 and 57.14 ms,
with matching checksums. Static branch-kernel instruction counts were 69 and
61, materialized moves 16 and 11, divides one and zero, and CSEL zero and one.
The separate bounds-kernel count was 66 and 54 instructions, with four and two
frame accesses. The result is scoped to macOS ARM64 execution. The parent
report records Linux x86-64, ARM64 and RISC-V compile checks.

### Conformance

The tested local snapshot is `a390f473a76225b69ecdd942ad66aed2ff8245c9`.
It produced native compiler SHA-256
`51bd2c2628b9a8c26bf8d6d71c31fca5cbcd47ab497783bc515acd6308f62797`.
Generated-source sync, compiler-version policy and paper validation passed.
The release snapshot and the separate liveness instrumentation have distinct
identities. Raw benchmark results, commands, MIR, LIR, assembly and static
counts are in `docs/evidence/acceptance-2026-12-11/performance-fixes/release/`.

## 8. Acceptance Criteria

- [x] The clean snapshot captures the source pair, current compiler, tests
  and runner. Evidence records the snapshot identity and raw measurements.
- [x] Each B06 report records compiler versions, target, optimization level,
  warm-up, sampling order and workload time outside compilation.
- [x] Equivalent inputs, all six exact checksums and the original focused
  correctness oracle were verified.
- [x] All six scalar scenarios ran independently in each harness run.
- [x] Scoped MIR, LIR, and ARM64 output show Select replacing the pure
  branch. The report records register and frame behavior and static counts.
- [x] The contributor analysis covers signed division, branch materialization,
  scaled loads and conditional selection.
- [x] All three clean runs passed 0.90 times Go. The five-pair replay stayed
  within the 5% regression limit on the six-scenario scalar set.
- [x] IRC contract verification retains its separate seven checks.
- [x] The report names the native host and keeps cross-target compile evidence
  separate.
- [x] The raw artifacts and exact test commands are linked in the evidence
  directory.

## 9. Known Limitations

Native execution covers Apple M2. The timing results describe this host and
these inputs. The candidate remains in the isolated snapshot. The already
allocated VIRC-ISS-0041 patch number remains unchanged.

## 10. Remaining Work

None for this B06 requalification. VIRC-ISS-0138 tracks the separate allocator
profiling and new-version lineage qualification.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-RPT-0069 is the historical B06 acceptance and release allocation.
- VIRC-RPT-0143 is the joint implementation and measurement report.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Recorded and accepted three clean-tree runs and the paired scalar regression check. |
