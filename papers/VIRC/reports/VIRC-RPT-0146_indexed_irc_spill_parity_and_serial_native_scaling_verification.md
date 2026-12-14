---
id: "VIRC-RPT-0146"
type: "REPORT"
domain: "VIRC"
title: "Indexed IRC spill parity and serial native scaling verification"
status: "ACCEPTED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0139"
  plans:
    - "VIRC-PLN-0119"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0146 — Indexed IRC spill parity and serial native scaling verification

## 1. Executive Summary

The VIRC-PLN-0119 indexed spill heap is implemented. On Apple M2 at O1,
the legacy oracle matched 2,594 selection attempts across 258 allocation
rounds, including all 2,336 choices of a spill candidate. All compared
Mach-O text sections and program outputs matched. At 2,400 groups,
median coloring fell from 201.526 to 55.585 ms, and median compiler CPU
fell from 774.058 to 635.752 ms.

Internal release 2026.2.60 was built from a clean checkout with the
production queue and passed the registered regression, IRC legality,
exact machine-code replay, clean B06 and version gates. The installed
binary matches the artifact tested on that checkout.

## 2. Source Issues

- VIRC-ISS-0139

## 3. Source Plans

- VIRC-PLN-0119

## 4. Implementation Summary

The queue keeps one heap position per live vreg and a deduplicated list
of mutations to reconcile at the next selection. Its key is the original
integer spill score followed by the earliest surviving worklist ordinal.
An epoch records the compaction boundary used by the old list. A node
that leaves and re-enters within one epoch keeps that ordinal. An
inactive node across a boundary receives a new ordinal on re-entry.
The first reconciliation builds the initial heap in linear time.

## 5. Changes by Component

- `compiler/src/ir/lir/regalloc/spill_queue.vri` owns arena-scoped queue
  storage, pending updates, score reconciliation and heap repair.
- `irc_helpers.vri` records coalescing and degree changes. The allocator
  seeds and selects from the queue in `lir_regalloc_color.vri`; the
  fallback still checks remaining vregs in the original order.
- The compiler module registry and generated bundle include the new
  implementation. `compiler/tests/ircSpillQueueProbe.vri` is run by
  `tests/perf_contract/test_hotspots.sh` under `./run_tests.sh perf-hotspots`.

## 6. Deviations from Plan

The oracle and phase instrumentation were applied only to a private
candidate build. Ordinary measurements use that candidate with both
diagnostic modes disabled. Compiler source and bundle in the workspace
contain the queue without those diagnostics. The evidence package
contains the exact private patch.

## 7. Verification

### Tests

- `VIRC="$candidate_wrapper" ./run_tests.sh perf-hotspots` passed.
  The 0139 case compared the heap against the stable legacy scan and
  checked 384 pending updates against 18,720 legacy visits on the same
  192-candidate sequence. The legacy visits exceed the 384-entry work
  limit imposed on this sequence. It also checked heap positions,
  integer ties, unchanged costs, rank re-entry, ineligible minimum
  and fresh retry state.
- `VIRC="$candidate_wrapper" bash tests/test_irc_contract.sh` passed
  7/7, including real spill rewrite, Briggs and George coalescing and
  the negative verifier mutation control.
- The serial B06 runner on the candidate at O2 passed all six
  workload checks and reached 1.06× Go composite throughput. This
  is a candidate run from the workspace sysroot.

### Regression

Three alternating serial samples at each pressure size produced
these medians with diagnostics disabled:

- 600 groups. Compiler wall time 175.666 → 165.698 ms, CPU
  173.455 → 164.167 ms and peak RSS 26.219 → 26.828 MiB.
- 1,200 groups. Compiler wall time 335.948 → 311.092 ms, CPU
  333.273 → 308.428 ms and peak RSS 42.156 → 43.359 MiB.
- 2,400 groups. Compiler wall time 778.439 → 638.331 ms, CPU
  774.058 → 635.752 ms and peak RSS 74.469 → 76.828 MiB.
- Sparse 240-function control. Compiler wall time 107.773 → 105.432 ms,
  CPU 106.037 → 103.948 ms and peak RSS 14.141 → 14.172 MiB.

With diagnostics enabled, 600/1,200/2,400 group coloring medians were
21.727/61.086/201.526 ms for the scan and 15.491/28.698/55.585 ms for the
heap. At 2,400 groups, 13,625,384 original score evaluations fell to
146,576, with 165,241 distinct pending updates, 174,500 sift calls and
570,796 heap comparisons. The scan alone took 160.218 ms. Heap initialization,
reconciliation and lookup took 17.481 ms. The entire eligible worklist
interval, including every notification and unrelated simplify, coalesce
and freeze work, took 37.229 ms. That interval is a conservative bound
on maintenance including notifications.

### Conformance

Each baseline and candidate combination had three independent O1
compiles. Their full Mach-O `__TEXT,__text` bytes matched, including
the additional binary emitted with the oracle enabled. The three
pressure checksums were 469897, 833481 and 483328. In a second run
with a warmed 4,096-call loop, text and checksums again matched. Wall
times were 11.527 → 10.190, 14.444 → 14.287 and 23.514 → 23.377 ms.
The identical instructions and short-run variation do not establish
an execution-speed change.

The [reproduction notes and raw evidence](../../../docs/evidence/acceptance-2026-12-11/irc-spill-heap/README.md)
record samples, section hashes, oracle counts, compiler provenance,
the private instrumentation patch and the test outputs.

### Clean release qualification

The authoritative GitHub tag `v2026.2.0` resolves to
`5d26482681f774ed21022db1b8cd2c9297bdb1d2`. The internal .60
allocation extends the existing ledger by one row, owned exclusively
by VIRC-ISS-0139. A clean source snapshot at
`97c0e1a1bd9570d95b3366b051b1125a5b34547e` extends the qualified
.59 source with the approved heap change, the regression and version
metadata. The .59 seed compiled the canonical modular entry at O0
without the private diagnostic patch. The checkout was clean before
and after the build and all tests.

- `VIRC=./bin/virc ./run_tests.sh perf-hotspots` and
  `VIRC=./bin/virc bash tests/test_irc_contract.sh` passed on that
  clean checkout. The registered test again observed 384 pending
  updates and 18,720 reference visits. The IRC suite passed 7/7.
- `B06_REQUIRE_CLEAN=1 sh tests/perf_contract/test_b06_scalar_throughput.sh ./bin/virc -O2 "$out"`
  passed all six workloads with 1.08× Go composite throughput.
- The two compilers emitted identical `__TEXT,__text` sections and
  exact stdout in three alternating serial pairs at 600, 1,200 and
  2,400 groups and in the sparse control. The release also reproduced
  the section and output for all three 4,096-call runtime fixtures.
- At 2,400 groups, O1 median compile wall time fell from 770.186 to
  615.513 ms and CPU from 767.671 to 612.769 ms. Peak RSS increased
  from 74.469 to 76.703 MiB. The sparse control used 98.915 → 98.955 ms
  CPU and 14.156 → 14.078 MiB peak RSS. All three sizes and raw
  process metrics are preserved with the release evidence.
- `./bin/virc --version`, the version policy, generated-source check
  and ledger verification passed. The installed binary matches the
  qualified SHA-256
  `28a3ac6e24529dc9e0f2f2be02856367f8b7b9960db8a1c09cbb9f402a7661f4`
  and passed the registered workspace gate again.

See the [clean release evidence](../../../docs/evidence/acceptance-2026-12-11/irc-spill-heap/release/provenance.log).

## 8. Acceptance Criteria

- [x] Record the distinct spill-worklist costs at three sizes and on the
  sparse control. The pressure inputs retain two coloring rounds.
- [x] Register and pass the bounded native work-count regression.
- [x] Verify per-choice parity, repeated machine code, program output,
  peak RSS and existing allocator legality on macOS ARM64.
- [x] Implement the previously approved indexed heap and exact legacy
  tie ordering.

## 9. Known Limitations

The integrated matrix reached the fallback branch only to terminate
rounds. The unit fixture exercises empty and ineligible minimum behavior
and the fallback code retains its original ascending scan. The release
qualification is scoped to native macOS ARM64. The sparse case used
no spills and its heap bookkeeping is visible in the phase trace.

## 10. Remaining Work

None for the VIRC-ISS-0139 native release gate.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0002 governs allocator legality.
- VIRC-RPT-0145 is the baseline 2026.2.59 release qualification.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Recorded the implementation and serial native qualification results. |
| 2026-12-11 | Accepted the clean 2026.2.60 release qualification and verified the installed artifact. |
