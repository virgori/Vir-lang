---
id: "VIRC-RPT-0133"
type: "REPORT"
domain: "VIRC"
title: "Independent retrospective verification of recent issue closures"
status: "ACCEPTED"
created: "2026-12-07"
updated: "2026-12-07"
owners: []
components: []
related:
  issues:
    - "IVIR-ISS-0003"
    - "STLB-ISS-0061"
    - "STLB-ISS-0062"
    - "STLB-ISS-0063"
    - "STLB-ISS-0067"
    - "STLB-ISS-0068"
    - "STLB-ISS-0069"
    - "STLB-ISS-0070"
    - "STLB-ISS-0071"
    - "STLB-ISS-0072"
    - "STLB-ISS-0073"
    - "STLB-ISS-0074"
    - "STLB-ISS-0075"
    - "VIR-ISS-0001"
    - "VIR-ISS-0002"
    - "VIR-ISS-0003"
    - "VIR-ISS-0012"
    - "VIR-ISS-0015"
    - "VIR-ISS-0016"
    - "VIR-ISS-0022"
    - "VIRC-ISS-0103"
    - "VIRC-ISS-0104"
    - "VIRC-ISS-0109"
    - "VIRC-ISS-0119"
    - "VIRC-ISS-0120"
    - "VIRC-ISS-0122"
    - "VIRC-ISS-0123"
    - "VIRC-ISS-0124"
    - "VIRC-ISS-0125"
    - "VIRC-ISS-0126"
    - "VIRC-ISS-0127"
    - "VIRC-ISS-0128"
    - "VIRC-ISS-0129"
    - "VIRC-ISS-0130"
    - "VIRC-ISS-0135"
    - "VIRC-ISS-0136"
    - "VIRON-ISS-0005"
    - "VIRON-ISS-0006"
    - "VLSP-ISS-0003"
  plans:
    - "VIRC-PLN-0115"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0133 — Independent retrospective verification of recent issue closures

## 1. Executive Summary

Audited all 37 ISSUEs selected by the user for closures in
2026-11-22..2026-12-07. Result: **22 implementation regressions confirmed
CLOSED, 7 language-contract closures confirmed at contract scope, 2 reopened
and triaged, 6 NOT_VERIFIED for full external/performance requalification.**

Reopened IVIR-ISS-0003 because its accepted integration fixture fails
compilation at O0–O3; reopened VIRC-ISS-0130 because three current O0
self-builds exceed its 360 MiB peak-footprint limit. No production compiler,
stdlib or InterVir fix was made. Historical accepted reports are preserved.

The complete `./run_tests.sh min` is **1455/1501 PASS, 46 FAIL, exit 1**;
this audit does not certify a green repository. Separate integration inventory
failure is tracked by STLB-ISS-0075; six missing full qualifications by
VIRC-ISS-0136.

## 2. Source Issues

Frozen selection: `docs/evidence/acceptance-2026-12-07/closure-audit/scope.tsv`
(37 rows). Complete per-issue result, registration, test-logic improvement,
evidence and limitation:
`docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv`.

All 37 source issues are linked reciprocally in metadata, along with the two
new follow-ups. Five source papers lack an explicit close-history row but
were created inside the selected window and already CLOSED: STLB-0068 and
VIRC-0125/0126/0127/0129. Their close dates remain bounded ranges; `updated`
dates after audit linking are not treated as historical closure dates.

## 3. Source Plans

- VIRC-PLN-0115 — audit and evidence collection, not production implementation.

## 4. Implementation Summary

Added registered `./run_tests.sh closure-audit` modes (`native`, `oracles`,
`sort`, `audio`, `media`, `intervir`, `perf`, `regalloc`, `arena`) and strengthened existing tests.
Native fixtures exercise short-circuit effects, namespace/global-reference
identity, repeated borrowed reads and parser/control-flow rejection at O0–O3.
Independent and mutation oracles address false PASS paths in previous tests.

Pinned compiler/source hashes in `compiler-baseline.sha256`; compiler
2026.2.50, macOS ARM64, dirty shared checkout at Git HEAD `1e3ffa92`.
No version bump or promoted compiler binary is part of this verification work.

## 5. Changes by Component

- `tests/closure_audit_20261207/`: five registered cases plus `module.list`;
  exact side-effect/value and diagnostic/no-artifact checks.
- `tests/backend_convergence/test_case_jump_table.vri`: check each of 64
  zigzag outputs and each enum result. Swapping arms 0/1 preserves sum 2016
  but now exits 61; old checksum logic could miss this defect.
- `tests/spec_gap_contract/test_stdlib_sort_advanced_contract.vri`: exact ID
  bijection and original-key mapping replace sum-only identity proof; retain
  sortedness, stable order and independent integer insertion oracle.
- `tests/audio/`: reject nonfinite scalar tolerance inputs, invalid tolerance,
  nonfinite GPU reductions/similarities; NaN injection must fail. Hardware
  execution marker prevents a no-Metal skip from qualifying as GPU PASS.
- `tests/multimedia/`: Scaena checks UV as well as Y; tensor test checks every
  pixel, clipping/saturation, alpha, shape and source immutability; Pictura
  exports decoded JPEG pixels for independent libjpeg-turbo comparison.
  Shell/Node oracle independently decodes MP4, checks codecs/dimensions/rates,
  exact frame counts, A/V duration and parsed `moov`/`mdat` faststart order.
- `tests/test_no_raw_struct_offsets.sh`, `tests/test_raw_offset_oracle.sh`:
  scanner injection controls accept comment/string decoys, reject actual
  read/write calls and reject empty source selection; normal scan covers 380 files.
- `tests/backend_convergence/test_elf_dynamic_ffi_needed_oracle.sh`: exact
  field/name tests add tabs, duplicate tags, regex-like literal names and
  malformed/trailing-token rejection, retaining GNU/LLVM padding controls.
- `tests/viron_web/packageArchiveContract.cjs`: add empty, all-byte and UTF-8
  archive members to independent extraction/digest checks; existing real-fork,
  status/signal and large-environment tests were already adequate.
- `tests/perf_contract/`: deep promotion checks every node in sequence and
  cannot silently accept null allocation; regalloc fixture checks an independent
  scalar oracle, rather than accepting any number or using O0 as ground truth.
- `tools/vir-lsp-test/src/suite/suite.vri`: add negative completion assertions
  for `saga`/`resume` keyword suggestions alongside positive retry/rethrow checks.
- Papers: record two reopenings, scoped confirmations, six pending results,
  two follow-up issues and reciprocal traceability. No canonical SPEC changed.

## 6. Deviations from Plan

The requested date window was clarified explicitly by the user. The frozen
scope includes seven contract-only VIR closures; those are audited against
current normative text/handoff, not declared implementation-complete.

Not every proposed enhancement was implemented: negative `case` bases were
withdrawn after an ambiguous parser interpretation, CRLF DT_NEEDED controls
and the complete six external/performance qualifications remain unexecuted.
The remaining work has a durable owner in VIRC-ISS-0136. No test threshold was
relaxed to make a product failure green.

## 7. Verification

### Tests

Evidence root for all filenames below:
`docs/evidence/acceptance-2026-12-07/closure-audit/`.
Use `VIR_CLOSURE_AUDIT_EVIDENCE="$PWD/docs/evidence/acceptance-2026-12-07/closure-audit"`
when replaying a focused mode. `results.tsv` is append-only execution history;
summary logs and `dispositions.tsv` identify the final qualifying runs.

- `./run_tests.sh closure-audit native`: **20/20 PASS**, five cases each at
  O0/O1/O2/O3, exit 0 (`native-enhanced.summary.log`, `native-O*.log`).
- `./run_tests.sh closure-audit oracles`: **6/6 PASS**, exit 0
  (`oracles-final.summary.log`). NaN negative control exits 1 with its expected
  label; swapped-arm control exits 61 with the exact assertion. These nonzero
  child statuses are required successes of the negative controls.
- `./run_tests.sh closure-audit sort`: **8/8 contract executions PASS** across
  O0–O3, exit 0 (`sort.summary.log`, `sort-O*.log`).
  `./bin/virc tests/bench/bench_sort.vri -O3 -o /private/tmp/vir-audit-bench-sort`
  and that executable exit 0 with `BENCH_SORT_OK` (`sort-benchmark.log`).
- `./run_tests.sh closure-audit audio`: **80/80 PASS**, exit 0, all 20 Group 32
  fixtures at O0–O3; Metal execution required and present (`audio.summary.log`
  and `audio-O*-*.log`). This is functional qualification, not fresh replay
  of all pinned external-library quantitative claims.
- `./run_tests.sh closure-audit media`: **6/6 PASS**, exit 0
  (`media-enhanced.summary.log`). Five native fixtures plus independent
  decoder; explicit GPU/IOSurface markers observed. Independent JPEG comparison
  achieves **53.66 dB** for both baseline/progressive current 4:2:0 fixtures,
  all pixels/alpha checked against libjpeg-turbo `djpeg`. FFmpeg 8.0.1 decodes
  H.264+AAC, HEVC, and 1080p H.264+AAC with zero errors and verified metadata,
  sync and faststart (`media-independent-decode.log`).
- `./run_tests.sh closure-audit intervir`: **4/4 FAIL**, exit 1. The unchanged
  accepted unit/integration entry fails with 21 semantic errors at every level
  (`intervir.summary.log`, `intervir-O*.log`). Native compiler positive controls
  pass elsewhere; this failure is not a gzip decoder execution or a diagnosed
  compression algorithm defect.
- `./run_tests.sh closure-audit perf`: **3/4 families PASS**, exit 1
  (`perf.summary.log`). O0 full self-build **12.37 s, 364.38 MiB** fails the
  VIRC-0130 360 MiB limit; O1 **22.87 s, 387.27 MiB** passes 38 s/390 MiB.
  Two isolated O0 repeats confirm **364.39 and 364.36 MiB**. Raw byte values:
  **382075504, 382091912, 382059096**. Use peak footprint, not RSS.
  Resource metrics require `time -l` access outside the sandbox.
- `./run_tests.sh closure-audit regalloc`, strengthened
  `tests/perf_contract/test_o0_regalloc_scalability.sh`: PASS,
  **26604 MIR instructions, O0 0.53 s / 49 MiB RSS**, output **483328** matches
  independent scalar oracle; O1–O3 agree (`regalloc-scalability.log`).
- `./run_tests.sh closure-audit arena`, strengthened
  `tests/perf_contract/test_arena_and_codegen_perf.sh`: PASS,
  O0/O1 exact graph sequence/alias behavior, 10000×64 KiB early-out allocation
  stress, codegen **9 ms**, total **2348 ms** (`arena-codegen-perf.log`).
- Fresh temporary **three-stage O0 self-build**: all compiler invocations exit
  0, Stage 2/3 raw bytes identical SHA-256
  `a2f675a27202e244f84fcdc2daef9a2602b4b6ee6dd6c8586ffc1c6e1b443f0d`
  (`fixpoint-stage{1,2,3}.log`, `fixpoint-raw.log`). No artifact promoted.
- `./run_tests.sh lsp-completion`: PASS, native handshake and completion suite,
  including the new absence checks (`lsp-completion.log`). Owning script builds
  temporary native client/server as necessary; its maintained server build
  workflow has no native packaging replacement.
- `./run_tests.sh language-boundary`: PASS (`language-boundary.log`).
- `./run_tests.sh min`: **1455 PASS / 46 FAIL / 1501**, exit 1
  (`min-current.log`). Group 9 59/59, Group 32 20/20, Group 33 10/10;
  Group 3 112/115 and Group 27 159/166. Viron archive and real process/environment
  contracts run and pass at O0/O3 within Group 3. Full-suite failures are retained.

### Regression and false-failure controls

The first sandboxed Group 33 run was 8/10 because VideoToolbox encoder opening
was blocked. Unchanged tests outside sandbox passed 10/10
(`group33.baseline.log`, `group33.unsandboxed.log`); the final enhanced hardware
mode also passes. No media issue was reopened on that environmental failure.
An initial sandboxed `time -l` run compiled successfully but could not read
resource statistics; `selfbuild-O0.sandbox.log` is not a product/performance verdict.

Initial new fixtures had missing imports, a mutable operation on `let`, grouped
binding/shadowing mistakes and ref arguments supplied as literals. These fixture
defects were corrected before final disposition; preliminary failure logs are
retained and are not product regressions. A regex-shaped native filter selected
zero rows and correctly failed closed; final sort runs use an explicit two-row
manifest selection instead.

The first JPEG comparison used FFmpeg's different default chroma reconstruction
and measured 39.92 dB. The accepted criterion used libjpeg-turbo fancy chroma.
Final test uses that same independent decoder/policy with the unchanged 45 dB
threshold, producing 53.66 dB. The policy-mismatch log is retained as
`jpeg-ffmpeg-default-policy.log`; it is not used to assert a decoder regression.

### Conformance

Seven VIR source records explicitly close normative language contracts only.
Current bilingual language SPECs are ACTIVE **3.10.0**. Reviewed generic `of`
§4.2.1, loop lifetime §4.6.1, retry/rethrow §13.7, trailing defaults §14.1.1,
contextual selectors §14.1.2, ownership matrix and focused memory/deprecation/
concurrency papers against source-issue handoff. VIRC-ISS-0121/0133 and related
implementation owners remain open; e.g. failing lifetime implementation cases
in `min-current.log` do not invalidate the already-defined normative contract.

Native stdlib inventory reports **293 active IDs, 226 inventory rows, 67 errors**
(`stdlib-inventory.log`), tracked by STLB-ISS-0075. Naming and targeted sort
regressions pass; inventory failure must not be hidden by those narrower results.

## 8. Acceptance Criteria

All 37 rows have explicit logic audit, proposed/actual strengthening, executed
evidence and disposition in `dispositions.tsv`; the frozen source selection
is unchanged. Confirmation means the recorded original regression/contract
scope on this target, not universal correctness of the entire subsystem.

- 22 implementation source ISSUEs retain CLOSED with current regression
  confirmation; 7 VIR source ISSUEs retain contract-only CLOSED confirmation.
- IVIR-ISS-0003 and VIRC-ISS-0130 moved CLOSED → REOPENED → TRIAGED; later
  review did not diagnose an unproven root cause or rewrite older reports.
- STLB-0061/0062/0063/0071/0074 and VIRC-0135 retain historical CLOSED status
  but are **NOT_VERIFIED by this audit** at their full quantitative scope.
  VIRC-ISS-0136 owns the missing qualification; no independent closure claim.
- Registered strengthened tests were executed; negative controls discriminate
  invalid outputs, skips/environment and test mistakes before reopening.
- Final `./paper registry --check`, `./paper validate`, compiler/source hashes
  and whitespace checks are recorded in the evidence directory. Whole-tree
  `git diff --check` reports an existing extra EOF blank line in unrelated
  `stdlib/vir/net/postgres.vri:393`; the audit-owned paths pass separately.

## 9. Known Limitations

This is macOS ARM64 execution. Linux x86/ARM and Windows codegen checks are
structural unless explicitly executed elsewhere; no new runtime-target claim.
No full new Linux/Windows hardware, sustained production load, exhaustive JPEG
corpus or fresh full external DSP/performance matrix is certified.

The source tree was already heavily modified; Git HEAD alone is insufficient
snapshot identity. Pinned hashes, exact fixture paths, current compiler version
and retained logs qualify the measurements. Historical before/after speed
ratios are not recomputed from different inputs or treated as fresh benchmarks.

## 10. Remaining Work

- IVIR-ISS-0003: isolate compiler/framework dependency incompatibility, then
  replay headers, independent gzip decoder, chunk/backpressure/cancellation.
- VIRC-ISS-0130: investigate current 360 MiB budget overrun without assuming
  a specific leak or silently increasing the budget.
- STLB-ISS-0075: complete accurate module inventory/security/test integration.
- VIRC-ISS-0136: six full external-oracle/performance qualifications.
- Other `min` failures remain visible in the raw log and under their existing
  semantic/runtime/tooling owners; this report does not claim to fix them.

## 11. Conclusion

FAILED_VERIFICATION

The retrospective audit completed, and two prior closures fail current
verification. Individual green and pending dispositions remain distinct.

## 12. Related Papers

VIRC-PLN-0115; frozen 37 source ISSUEs in metadata; VIR-RPT-0017 for historical
contract-only scope; STLB-ISS-0075 and VIRC-ISS-0136 for independent follow-up.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | DRAFT → REVIEW → ACCEPTED as a failed-verification audit record: 37 dispositions, strengthened registered tests, 29 scoped confirmations, two reopenings/triage, six NOT_VERIFIED and two durable follow-up issues; preserve historical evidence and full-suite failures. |
| 2026-12-07 | Linked IVIR-ISS-0003 |
| 2026-12-07 | Linked STLB-ISS-0075 |
| 2026-12-07 | Linked STLB-ISS-0061 |
| 2026-12-07 | Linked STLB-ISS-0062 |
| 2026-12-07 | Linked STLB-ISS-0063 |
| 2026-12-07 | Linked STLB-ISS-0067 |
| 2026-12-07 | Linked STLB-ISS-0068 |
| 2026-12-07 | Linked STLB-ISS-0069 |
| 2026-12-07 | Linked STLB-ISS-0070 |
| 2026-12-07 | Linked STLB-ISS-0071 |
| 2026-12-07 | Linked STLB-ISS-0072 |
| 2026-12-07 | Linked STLB-ISS-0073 |
| 2026-12-07 | Linked STLB-ISS-0074 |
| 2026-12-07 | Linked VIR-ISS-0001 |
| 2026-12-07 | Linked VIR-ISS-0002 |
| 2026-12-07 | Linked VIR-ISS-0003 |
| 2026-12-07 | Linked VIR-ISS-0012 |
| 2026-12-07 | Linked VIR-ISS-0015 |
| 2026-12-07 | Linked VIR-ISS-0016 |
| 2026-12-07 | Linked VIR-ISS-0022 |
| 2026-12-07 | Linked VIRC-ISS-0104 |
| 2026-12-07 | Linked VIRC-ISS-0109 |
| 2026-12-07 | Linked VIRC-ISS-0119 |
| 2026-12-07 | Linked VIRC-ISS-0120 |
| 2026-12-07 | Linked VIRC-ISS-0122 |
| 2026-12-07 | Linked VIRC-ISS-0123 |
| 2026-12-07 | Linked VIRC-ISS-0124 |
| 2026-12-07 | Linked VIRC-ISS-0125 |
| 2026-12-07 | Linked VIRC-ISS-0126 |
| 2026-12-07 | Linked VIRC-ISS-0127 |
| 2026-12-07 | Linked VIRC-ISS-0128 |
| 2026-12-07 | Linked VIRC-ISS-0129 |
| 2026-12-07 | Linked VIRC-ISS-0130 |
| 2026-12-07 | Linked VIRC-ISS-0135 |
| 2026-12-07 | Linked VIRON-ISS-0005 |
| 2026-12-07 | Linked VIRON-ISS-0006 |
| 2026-12-07 | Linked VLSP-ISS-0003 |
| 2026-12-07 | Linked VIRC-ISS-0136 |
