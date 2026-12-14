# VIRC-ISS-0142 candidate verification

The [provenance log](provenance.log) identifies the qualified 2026.2.62
baseline and isolated 0142 candidate snapshot and binary. The .62
compiler built the candidate from `compiler/src/entry.vri` at O0.
Both binary versions report .62 during this implementation verification.
The installed .62 binary was also used as a byte-identical reference.

## Ordered CFG and SSA checks

`compiler/tests/mirDominatorProbe.vri` checks immediate dominators and
child order against an independent reachable dominator-set solver on
small bitset graphs. It emits immediate dominators, child and frontier
lists, and the predecessor and vreg of each input to a join phi after
refresh and SSA. The output matched the .62 probe byte for byte. The
candidate and baseline check SSA through the production
`mirVerifyCfgSsa`. [Exact ordered output](cfg-ssa-parity.txt)

Build the registered probe through `VIRC="$candidate" ./run_tests.sh
perf-hotspots`. To verify the reference fails the work check, apply
[the reference counter patch](reference-counter.patch) to a private
.62 source copy, copy the same probe to its compiler test directory
and compile it at O0. The old solver counts actual ancestor mark
writes. The candidate counts initialized slots, block and predecessor
visits, DFS iterations, and intersection parent steps. The two counts
have different units. At each size the candidate's solver work is
deterministic, and the legacy marker count alone rejects the
2.5× per-doubling limit. [Probe work and isolated timing medians](probe-medians.tsv)

The isolated timing uses the original `idomProbe.vri` from the
[.62 profile](../compile-scaling-62/README.md) on the unmodified
reference solver and candidate modules. Both include the frontier step.
The probe validates every diamond's immediate dominators and arm
frontiers outside the timed interval. Each command was capped at
eight seconds for building the small probe and three seconds for
running it.

## Integrated checks

Run the flat, width-32 scoped and one-branch-per-group .62 fixtures
at 600, 1,200 and 2,400 groups with both binaries and the same .62
sysroot. Run O0 and O1 separately. Alternate compiler order and rotate
input size in three paired repetitions. Use a five-second compile limit
and a three-second program limit. Capture phase times using
`--timings`, CPU and peak RSS using the same process wrapper as the
.62 profile, then compare stdout and the full Mach-O `__TEXT,__text`
bytes with the same optimization level. The candidate machine text
also matched across repeats. [Paired samples](compile-samples.tsv),
[medians](compile-medians.tsv), [machine hashes](machine-code.tsv)

The [compatibility log](compatibility.log) records ordered
`--check` diagnostics, `--ide-semantic` binding and type facts,
`--dump-mir` on the staged path, and bounded O0 and O1 native executions.
Both binaries use identical source paths. JSON normalization removes
only elapsed-time keys. MIR dumps are compared after excluding elapsed
compile time. The [workspace](workspace-hotspots.log) and
[isolated](scoped-hotspots.log) perf-hotspots gates passed. The
[Saga manifest](saga-native.log) passed 6/6 with the candidate wrapper
supplying the isolated source sysroot.

## Clean 2026.2.63 release

[Provenance](release/provenance.log) pins the official tag, clean
snapshot, allocation and SHA-256 of both binaries. Build the clean
release with the .62 binary at O0 from `compiler/src/entry.vri`.
Repeat the focused checks above using the release compiler and its
clean sysroot. The two binaries use the same clean sysroot for the
integrated fixture comparisons. The staged MIR comparison checks each
version banner and excludes the banner version and elapsed time.

- [Ordered CFG and SSA](release/cfg-ssa-parity.txt) and
  [native graph replay](release/graph-replay.log) cover the parent,
  child, frontier and phi checks and deterministic growth.
- [Compatibility checks](release/compatibility.log) and their
  [hashes](release/comparison-hashes.tsv) cover diagnostics, IDE
  facts, staged MIR and successful native fixture pairs.
- [Isolated probe](release/probe-medians.tsv), [compile medians](release/compile-medians.tsv)
  and [machine code hashes](release/machine-code.tsv) record the
  three-size measurements and exact O0/O1 parity.
- [Clean hotspot gate](release/perf-hotspots.log),
  [workspace hotspot gate](release/workspace-perf-hotspots.log),
  [native Saga](release/saga-native.log) and
  [version policy](release/version-policy.log) passed.
  [Installation](release/installation.log) records the same
  qualified binary at `bin/virc`.
