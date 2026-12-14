---
id: "VIRC-ISS-0144"
type: "ISSUE"
domain: "VIRC"
title: "LIR CFG liveness scans dense vreg bitsets for sparse block uses"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-12-11"
updated: "2026-12-15"
owners:
  - "compiler"
components:
  - "lir"
  - "liveness"
related:
  issues:
    - "VIRC-ISS-0145"
  plans:
    - "VIRC-PLN-0134"
  reports:
    - "VIRC-RPT-0161"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0144 — LIR CFG liveness scans dense vreg bitsets for sparse block uses

## 1. Summary

LIR CFG liveness allocates and scans four dense bitsets per block.
Every bitset spans the function's entire virtual-register ID range,
even when each block has only one local value and one live-through
value. Serial branches reproduce quadratic growth in the dense
matrix dimensions.

## 2. Context

`lir_compute_liveness` calls `lirExtendCfgIntervals` in
`compiler/src/ir/lir/lir_liveness.vri` before register allocation.
The streaming path uses this liveness pass at O0 and O1. Exact
interval extension is needed for back edges and for blocks whose
layout order differs from control-flow order.

## 3. Expected Behavior

Compile work and scratch storage should track actual per-block use
and liveness on the sparse-use fixture. Preserve interval endpoints,
call crossings, allocator inputs, diagnostics and emitted code.

## 4. Actual Behavior

On the pinned .64 release the isolated CFG extension took 1.733,
5.629 and 20.457 ms at 600, 1,200 and 2,400 groups. The same CFGs
using one reused local register took 0.378, 0.582 and 1.175 ms.
Block and instruction counts are identical between the two
variants at each size.

## 5. Reproduction

Use the
[native liveness probe](../../../docs/evidence/acceptance-2026-12-11/lowering-scaling-64/README.md#isolated-native-probes)
with the clean .64 compiler and sysroot on macOS ARM64. Compile
and run the probe under the recorded timeouts. Repeat each run
serially three times.

## 6. Evidence

The fresh-register series uses 1,201/2,401/4,801 blocks and
19/38/76 words per bitset. These dimensions give
22,819/91,238/364,876 words per full block sweep and
730,208/2,919,616/11,676,032 bytes of bitset payload. The
same-size reuse control requires one word per block. Both variants
check the live-through range. [Measured times and dimensions](../../../docs/evidence/acceptance-2026-12-11/lowering-scaling-64/lir-probe-medians.tsv)

## 7. Scope

### Affected

- `lirExtendCfgIntervals` and the dataflow portion of
  `lir_compute_liveness` in `compiler/src/ir/lir/lir_liveness.vri`.
- Wide-vreg, many-block functions with low per-block liveness density.

### Not affected / Unknown

The isolated measurements do not assign an exact share of the
integrated LIR and register allocation interval to this pass.
Other allocation and lowering paths can contribute to that interval.

## 8. Impact

Branch-heavy .64 streaming lowering at O0 increased from 57 to 167
to 517 ms and at O1 from 122 to 369 to 1,171 ms. In staged mode the
O1 LIR lowering and register allocation interval reached 955.481 ms
at 2,400 groups. This issue establishes a shared O0/O1 contributor.

## 9. Preliminary Analysis

- CONFIRMED. Each block allocates use, def, live-in and live-out
  bitsets sized by `ceil((max_vreg + 1) / 64)`. Dataflow sweeps
  visit every word of those sets and final interval extension scans
  the same dense width.
- OBSERVED. The isolated fresh-register CFG timing grew 3.25× and
  3.63× per doubling. The dense footprint grew about 4× per doubling
  while local uses per block stayed bounded.
- NOT_VERIFIED. The exact share of streaming time and memory spent
  on this pass in the full compiler workload.

## 10. Acceptance Criteria

- [x] Register a deterministic work and scratch-storage gate at
  600, 1,200 and 2,400 groups for the sparse-use and reuse controls.
  The sparse-use case must avoid work proportional to the whole
  block-by-register matrix.
- [x] Preserve interval endpoints and call-crossing facts against
  .64 on sparse and dense live sets, joins, loops, back edges and
  non-layout CFG order.
- [x] Verify stdout and exact native machine code against .64 on the
  scoped O0/O1 cases. Record isolated and end-to-end time, CPU and
  peak RSS with serial three-size measurements.

## 11. Related Papers

### Issues

- VIRC-ISS-0138 supplies the original compiler-scaling corpus.
- VIRC-ISS-0145 records the independent MIR loop-pass cost.

### Plans

- `VIRC-PLN-0134`

### Reports

- `VIRC-RPT-0150` qualifies the .64 baseline.
- `VIRC-RPT-0161` verifies the `virc 2026.2.75` closure (`READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Opened after the clean .64 replay and native liveness probe isolated dense bitset scaling. |
| 2026-12-11 | Linked VIRC-ISS-0145 |
| 2026-12-15 | Linked VIRC-PLN-0134 |
| 2026-12-15 | Approved `VIRC-PLN-0134` and moved to `IMPLEMENTING`. |
| 2026-12-15 | Closed as `virc 2026.2.75` with accepted closure report `VIRC-RPT-0161`. |
| 2026-12-15 | Linked VIRC-RPT-0161 |
