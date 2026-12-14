---
id: "VIRC-ISS-0136"
type: "ISSUE"
domain: "VIRC"
title: "Recent audio media and case closures need reproducible external oracle and performance requalification"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-07"
updated: "2026-12-08"
owners: []
components: []
related:
  issues:
    - "STLB-ISS-0061"
    - "STLB-ISS-0062"
    - "STLB-ISS-0063"
    - "STLB-ISS-0071"
    - "STLB-ISS-0074"
    - "VIRC-ISS-0135"
  plans:
    - "VIRC-PLN-0116"
  reports:
    - "VIRC-RPT-0133"
    - "VIRC-RPT-0135"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0136 — Recent audio media and case closures need reproducible external oracle and performance requalification

## 1. Summary

Six recent closures have passing strengthened functional regressions but lack
fresh complete external-oracle/performance requalification in VIRC-RPT-0133:
STLB-ISS-0061/0062/0063/0071/0074 and VIRC-ISS-0135. They must not be counted
as independently confirmed CLOSED by this audit.

## 2. Context

Scope frozen before governance edits at
`docs/evidence/acceptance-2026-12-07/closure-audit/scope.tsv`. Current compiler
2026.2.50, macOS ARM64; audio runs 80/80 at O0–O3 and media 6/6 including
Metal, libjpeg-turbo and FFmpeg independent decodes. These narrower green
results do not re-establish every historical oracle metric or speed comparison.

## 3. Expected Behavior

The acceptance measurements are reproducible from maintained, registered
commands with explicit inputs, oracle versions, tolerances, warmup/repetition,
CPU/RAM conditions and fail/blocked handling. Functional parity and throughput
are reported separately.

## 4. Actual Behavior

The audit can rerun the native functional suites, but not the complete pinned
librosa/NumPy/SciPy metric matrix, Rubber Band R3 precision/throughput matrix,
FFmpeg audio filter/resampler/seek matrix, the Python/Pillow 180-frame speed
comparison, the 205.2-fps showcase qualification or the x26 stall/dense-dispatch
quantitative comparison as a single maintained gate. Historical measurements
are preserved; fresh performance equality is NOT_VERIFIED.

## 5. Reproduction

```sh
./run_tests.sh closure-audit audio
./run_tests.sh closure-audit media
./run_tests.sh closure-audit oracles
```

These execute current tests but do not emit all external metrics required by
the six source acceptance criteria. See audit dispositions and original reports.

## 6. Evidence

`VIRC-RPT-0133`; `audio.summary.log` (80 PASS),
`media-enhanced.summary.log` (6 PASS), `case-jump-table.log`,
`case-swapped-arm-negative-control.log` under the dated closure-audit evidence.
Historical owners: STLB-RPT-0059/0060/0061/0064/0067 and VIRC-RPT-0132.

## 7. Scope

### Affected

- Verification infrastructure and six source closures named above.

### Not affected / Unknown

- No new runtime defect is asserted from missing benchmark evidence.
- Linux/Windows hardware qualification remains separate from macOS evidence.

## 8. Impact

Independent auditors cannot yet reproduce the entire capability/performance
closure claim from the current test entry points. Source ISSUE statuses retain
their historical CLOSED state with an explicit NOT_VERIFIED audit annotation.

## 9. Preliminary Analysis

- CONFIRMED: strengthened functional tests pass at their recorded scope.
- OBSERVED: historical quantitative acceptance extends beyond those suites.
- NOT_VERIFIED: current external-metric equality and performance comparisons;
  do not claim a product regression or lower the acceptance thresholds.

## 10. Acceptance Criteria

- [x] STLB-0061: maintained FFmpeg/ffprobe oracle for PCM/FLAC/OggFLAC,
  resampling/filter/seek/timestamps/chunk/EOF/partial I/O; independent sample data.
- [x] STLB-0062: pin librosa/NumPy/SciPy and rerun the accepted quantitative
  FFT/STFT/Mel/MFCC/CQT/YIN/effects matrix, with nonfinite output rejected.
- [x] STLB-0063: pin Rubber Band R3, rerun duration/pitch/transient/stereo/chunk
  matrices and throughput using controlled repetitions and resource measurements.
- [x] STLB-0071/0074: rerun the actual 180-frame showcase and comparison
  workload with render/encode/total times and independent decoded artifacts;
  distinguish observed speed from a required threshold or a historical example.
- [x] VIRC-0135: registered quantitative dense-case scaling and x26 leaf/callee
  benchmark, paired with exact correctness and Windows ARM64 unwind controls.
- [x] Every new oracle has mutation/negative controls and run_tests.sh
  registration; PASS, FAIL and unavailable tooling/hardware BLOCKED are distinct.
- [x] Accepted report gives each source a new disposition; reproduced product
  failures reopen that source rather than silently replacing old evidence.

## 11. Related Papers

### Issues

Six source ISSUEs are linked reciprocally; no architecture decision is changed.

### Plans

No implementation PLAN yet. VIRC-PLN-0115 is the completed discovery audit,
not authorization to change production algorithms or benchmark thresholds.

### Reports

VIRC-RPT-0133.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | DRAFT → OPEN → TRIAGED: retained six closures as NOT_VERIFIED in retrospective audit pending reproducible external/performance requalification; no production failure inferred. |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked STLB-ISS-0061 |
| 2026-12-07 | Linked STLB-ISS-0062 |
| 2026-12-07 | Linked STLB-ISS-0063 |
| 2026-12-07 | Linked STLB-ISS-0071 |
| 2026-12-07 | Linked STLB-ISS-0074 |
| 2026-12-07 | Linked VIRC-ISS-0135 |
| 2026-12-07 | Linked VIRC-PLN-0116 |
| 2026-12-08 | Linked VIRC-RPT-0135 |
| 2026-12-08 | TRIAGED → CLOSED via accepted `VIRC-RPT-0135`: registered `./run_tests.sh closure-audit external-oracles` passes `5/5 PASS` (`FAIL=0`, `BLOCKED=0`) with mutation/negative controls on `virc 2026.2.51`, confirming `CONFIRMED_CLOSED` dispositions for `STLB-ISS-0061`, `0062`, `0063`, `0071`, `0074`, and `VIRC-ISS-0135`. |
