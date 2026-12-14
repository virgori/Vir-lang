# VIRC-ISS-0143 candidate verification

[Provenance](provenance.log) identifies the qualified 2026.2.63 compiler
and the isolated 0143 source snapshot. The baseline built the candidate
from the canonical modular entry at O0. The candidate retains .63
metadata for implementation verification.

## Identity and work oracle

Run the registered `compiler/tests/borrowScopeIdentityProbe.vri` via
`VIRC="$candidate" ./run_tests.sh perf-hotspots`. It compares every
scope ID with a forward-scan oracle. It enters 600, 1,200 and 2,400
distinct aligned keys and repeats one key as a separate control.
It checks zero and negative keys, growth, re-entry of first and last
keys, active-stack restoration and independent child and parent
tables. The gate also builds and runs the nested function and loop
fixture `tests/perf_contract/borrow_scope_reentry.vri`.

On a private .63 source copy, apply the [baseline counter patch](reference-counter.patch).
Copy the registered probe to the .63 copy and apply the
[baseline harness adaptation](reference-harness.patch) to use the
prior boxed storage. Compile it at O0 and run it with the same
three-second runtime limit. The actual number of record comparisons
equals the scan oracle at every size. The baseline fails the
2.5× growth limit. The candidate passes it for both the distinct and
repeat-one sequences. The candidate counts the table footprint
charged for allocation and resize scans, actual slot probes and
rehash moves. [Baseline counters](base-work.log)
[Candidate counters](candidate-work.log)

The isolated timing reuses `borrowScopeProbe.vri` from the
[original profile](../compile-scaling-62/README.md). Adapt the
candidate's initialization to `g_pass8_scope_slots = 0`, use
`g_pass8_next_scope_id - 1` to count recorded IDs and release
the table at the end. Run both binaries three times with
alternating order. The reference uses its original uninstrumented
lookup. [Isolated samples](probe-timing-samples.tsv)
[Isolated medians](probe-timing-medians.tsv)

## Integrated parity

Use the flat and one-branch-per-group inputs from the .62 profile at
600, 1,200 and 2,400 groups. Run each at O0 and O1 with the .63 baseline
and candidate using the same sysroot. Compare the complete Mach-O
`__TEXT,__text` section and exact stdout. Rotate size order for three
alternating serial pairs. Use five-second compile and three-second
execution deadlines. The existing timestamp script measures the
interval from Pass 8 entry to Pass 9 entry and checks the semantic
total against the compiler timing. The process wrapper records wall
time, CPU and peak RSS. Existing `--borrow-stats` counters matched on
all paired calls. [Samples](compile-samples.tsv)
[Medians](compile-medians.tsv) [Machine hashes](machine-code.tsv)

The [compatibility log](compatibility.log) records seven ordered
diagnostic inputs and four IDE fact inputs against both .62 and .63.
Normalization removes elapsed-time fields. Positive binaries are
compared with .63, and negative compiles must preserve the reject exit
status and emit no artifact.

Run native `vir-test` at O0 and O1 with the memory manifest header and
the six rows MEM-BOR-020, MEM-BOR-021, MEM-BOR-028, MEM-BOR-LOOP-005,
MEM-BOR-LOOP-POS-008 and MEM-BOR-SCOPE-005. Both invocations use
`--timeout 3 --compile-timeout 5` and the candidate's explicit sysroot.
[Native O0](memory-native-O0.log) [Native O1](memory-native-O1.log)
[Scoped hotspots](scoped-hotspots.log) [Workspace hotspots](workspace-hotspots.log)

## Clean 2026.2.64 release

[Provenance](release/provenance.log) records the official tag, clean
release snapshot, allocation and binary identities. The qualified .63
binary builds the candidate at O0 from the modular compiler entry.
The application fixture comparisons use the same clean .64 sysroot
and source paths for both compilers.

- [Scope replay](release/probe-replay.log) confirms exact scope IDs
  across context switching and re-entry. The reference and candidate
  work counts reproduce the original ratios.
- [Compatibility checks](release/compatibility.log) and
  [comparison hashes](release/comparison-hashes.tsv) cover diagnostics,
  IDE facts, negative compiles and successful native fixtures.
- [Isolated scope timings](release/probe-timing-medians.tsv),
  [compile timings](release/compile-medians.tsv) and
  [machine code hashes](release/machine-code.tsv) cover all
  three sizes and exact O0/O1 parity.
- [Clean hotspots](release/perf-hotspots.log),
  [workspace hotspots](release/workspace-perf-hotspots.log),
  [native memory O0](release/memory-native-O0.log),
  [native memory O1](release/memory-native-O1.log) and
  [version policy](release/version-policy.log) passed.
  [Installation](release/installation.log) verifies the qualified
  binary at `bin/virc`.
