# Repeat review of VIRC-ISS-0099 closure claim

Date: 2026-11-05. Submitted attachment:
`761df718-5941-40e1-8c24-c9faf4c2ceae`.

The installed compiler and the six implementation files hashed in the previous
review are byte-identical to that review. Linking STLB-ISS-0056 and
VIRC-ISS-0099 has not resolved the verified runtime counterexamples.

Recompiled and executed all four existing probes under the parent evidence
directory at O0, O1, O2 and O3 using the installed bin/virc. All 16 compilations
exit 0; all 16 oracle executions exit 1:

- promotionHeaderAudit: original extent 48, forwarding flag -1, saved extent
  483183820768 instead of 48 in the observed runs.
- arenaStringWithAllocAudit: string prints correctly but length header is 1,
  expected 10.
- explicitStringPromotionAudit: promoted length header is 1, expected 10.
- gpuCopyOverflowAudit: valid-copy control passes; INT_MAX offset and two bytes
  incorrectly return 1, expected rejection 0.

The compiler still reports 2026.2.30, and version.json still records completed
issue VIRC-ISS-0036 rather than the compiler-changing VIRC-ISS-0099. Existing
paper validation passes (552 production / 3 examples), but does not verify
runtime correctness or the per-issue version completion requirement.

The previous recommendation to reopen VIRC-ISS-0099 and VIRC-ISS-0092 remains.
No implementation or lifecycle state was changed by this repeat review.
The larger suites were not repeated because the compiler and reviewed sources
are unchanged; this run targets the counterexamples omitted by those suites.
See ../README.md for causes, source locations and required corrections.

Commands: for each probe and level, run
`./bin/virc docs/evidence/acceptance-2026-11-04/<probe>.vri -O<level> -o <temporary-output>`,
then execute that output. The probe names are those listed above. summary.log
preserves all build/run exit statuses; individual stdout and source hashes
are stored beside this file. Binaries and compilation logs remain at
`/private/tmp/vir-0099-repeat-review/`.
