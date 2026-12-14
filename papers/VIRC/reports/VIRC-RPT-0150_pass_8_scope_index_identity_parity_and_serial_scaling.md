---
id: "VIRC-RPT-0150"
type: "REPORT"
domain: "VIRC"
title: "Pass 8 scope index identity parity and serial scaling"
status: "ACCEPTED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0143"
  plans:
    - "VIRC-PLN-0123"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0150 — Pass 8 scope index identity parity and serial scaling

## 1. Executive Summary

Release 2026.2.64 indexes exact AST scope identities in a private
table per function. Against .63, the clean release replay reduced
the 2,400-group branch-heavy O1 Pass 8 median from 126.456 to
77.665 ms. Scope IDs, binding, ordered diagnostics and native
code matched the scoped references.

## 2. Source Issues

- VIRC-ISS-0143

## 3. Source Plans

- VIRC-PLN-0123

## 4. Implementation Summary

A growable open-addressed table stores the exact AST key and
positive scope ID. A zero ID marks an empty slot and leaves all
key values available. The existing walk assigns IDs on the
first entry and the active stack reuses them on re-entry. Table
growth preserves IDs.

The outer analysis and each function own a separate lazy table.
A function saves the parent's table, stack and next ID, allocates
its own table on demand and restores the enclosing state on exit.
The slot vector uses explicit heap ownership so that scope IDs
survive resets of inner and loop arenas. Superseded vectors are
freed during resize and the final table is freed at context exit.

## 5. Changes by Component

- `borrow/binding.vri` implements exact-key lookup, insertion,
  growth and release. `borrow/context.vri` holds the table handle
  and deterministic work counters.
- `borrow/walk_func.vri` and `sem_pass8_borrow.vri` establish,
  restore and release the owning contexts.
- `compiler/tests/borrowScopeIdentityProbe.vri` and
  `tests/perf_contract/borrow_scope_reentry.vri` are registered
  through `tests/perf_contract/test_hotspots.sh`. The compiler
  module registry and generated source are synchronized.

## 6. Deviations from Plan

The immediate performance and machine-code comparator is the
qualified 2026.2.63 release. The .62 compiler was also replayed
for independent binding and diagnostic parity. The old lookup
count uses a private reference trace, and integrated timing uses
the ordinary compiler binaries.

## 7. Verification

### Tests

- The native probe matched the legacy scan at every tested scope entry
  and verified zero and negative keys, collision handling, first and
  last re-entry, top-level initialization and nested restore. The .63
  trace confirmed actual baseline compare counts and failed the bound.
  The candidate passed through `./run_tests.sh perf-hotspots` on the
  isolated source and workspace. The new nested function and loop
  fixture returned 16.
- The selected native memory rows passed 6/6 at each of O0 and O1.
  The matrix covers shadowing, a branch join on a loop, borrow
  across await, and a scope escape.
- Seven structured diagnostic cases and four IDE fact cases matched
  both .62 and .63. Three negative fixtures rejected without artifacts.
  Six positive fixture pairs matched .63 stdout and machine text.

### Regression

At 600, 1,200 and 2,400 distinct aligned scopes, the .63 trace
measured 179,700/719,400/2,878,800 record comparisons. The
candidate measured 15,121/30,614/61,377 work units, counting
actual probes, table footprint charged for initializations and
resize scans, and moved records. Both doublings are within 2.5×.
Isolated distinct-scope timing was
1.318/4.858/15.945 → 0.304/0.584/1.025 ms. The 2,400 repeat-one
control rose from 0.541 to 0.683 ms with zero rehash moves.

Median Pass 8 on 600, 1,200 and 2,400 branch-heavy O1 groups was
22.927/52.013/135.034 → 20.665/39.606/78.992 ms. At 2,400, total
compile wall time was 1,583.428 → 1,529.579 ms, CPU was
1,566.439 → 1,474.961 ms and peak RSS was
231.859 → 231.797 MiB. The flat 2,400-group O1 control measured
59.646 → 60.602 ms in Pass 8 and 467.750 → 475.684 ms overall.
The timing record contains both optimization levels and all sizes.

### Conformance

All 36 pressure pairs matched exact stdout and complete Mach-O
`__TEXT,__text`, including repeat runs at O0 and O1. Existing
Pass 8 counters also matched pairwise. The isolated source
`8ade51ccadae7655f923708ed591bf9ae498dd4f` contains just the 0143
changes above .63. The [verification evidence](../../../docs/evidence/acceptance-2026-12-11/borrow-scope-0143/README.md)
records ordered compatibility checks, work counters, timing samples and
provenance.

### Clean release qualification

The authoritative tag `v2026.2.0` resolves to
`5d26482681f774ed21022db1b8cd2c9297bdb1d2`. The ledger
allocates `2026.2.64` once to VIRC-ISS-0143. Qualified commit
`4da9aac441e47b8a7795bc7f8dcd36647c4fdadc` adds release metadata
to the isolated implementation. The .63 compiler built the modular
entry at O0 in 156.016 s. The checkout was clean before the build,
after the build and after the focused gates.

- The .64 scope probe matched the .63 scan for exact scope IDs
  and active stack state, including re-entry and restoring the
  parent function's table. The release reproduced the same
  deterministic 15,121/30,614/61,377 work counts. The .63
  scan failed the 2.5× per-doubling growth gate as expected.
- Seven ordered diagnostic cases and four structured IDE cases
  matched both .63 and .62. Three negative fixtures rejected
  without artifacts. All 36 pressure pairs and six positive
  fixture pairs matched .63 stdout and complete Mach-O
  `__TEXT,__text` bytes at O0 and O1.
- `VIRC=./bin/virc ./run_tests.sh perf-hotspots` ran
  `compiler/tests/borrowScopeIdentityProbe.vri` and
  `tests/perf_contract/borrow_scope_reentry.vri` through
  `tests/perf_contract/test_hotspots.sh` on the clean checkout.
  The same gate passed on the workspace with the qualified
  binary. The selected memory manifest passed 6/6 at each
  of O0 and O1. Version policy, generated-source sync and
  code signature verification passed.
- Median Pass 8 at 600, 1,200 and 2,400 branch-heavy O1 groups
  was 22.604/50.671/126.456 → 19.178/39.248/77.665 ms. At
  2,400, compile wall time was 1,505.116 → 1,455.883 ms,
  CPU was 1,499.716 → 1,449.139 ms and peak RSS was
  231.859 → 231.797 MiB. The 2,400-group flat O1 control's
  end-to-end median was 439.688 → 451.574 ms, with Pass 8
  at 57.563 → 57.186 ms. The isolated 2,400 repeat-one
  control rose from 0.554 to 0.759 ms.

Workspace `bin/virc` matches the qualified SHA-256
`55705a405c10bb029748438d254dbc51519f22e94bdd156d6f4079f01072816c`.
The [release record](../../../docs/evidence/acceptance-2026-12-11/borrow-scope-0143/README.md#clean-2026264-release)
contains the provenance, work counters, ordered compatibility
checks, native output hashes and timing samples.

## 8. Acceptance Criteria

- [x] Register a scope work-count gate and verify stable IDs across
  context switching, collisions, table growth and re-entry.
- [x] Preserve binding, ordered diagnostics and native memory fixture
  outcomes.
- [x] Measure the three sizes serially at O0 and O1 and verify exact
  .63 stdout and machine-text parity.
- [x] Verify the allocated issue version on a clean release snapshot.

## 9. Known Limitations

Measurements cover macOS ARM64. The repeat-one probe pays hash lookup
overhead and the flat O1 control has a higher end-to-end median in
the release replay. The branch-heavy workload is the measured
target of the scope identity change.

## 10. Remaining Work

All scoped internal release gates are complete.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-RPT-0149 qualifies the .63 baseline.
- VIRC-RPT-0148 qualifies .62 for independent source-level parity.
- VIR-SPC-0005 §2.3 governs lexical-scope ownership.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Recorded per-function indexing, exact identity and code parity, and serial candidate qualification. |
| 2026-12-11 | Accepted the clean 2026.2.64 release and verified the installed binary. |
