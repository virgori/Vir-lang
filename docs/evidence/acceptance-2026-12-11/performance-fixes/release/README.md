# VIRC-ISS-0138 and VIRC-ISS-0041 release verification

## Clean snapshot

The primary workspace had other work in progress. A separate local Git clone
captured tracked sources and new compiler, stdlib, test, tool and paper files.
`source-revisions.log` records the snapshot commit and the successive candidate
commit. The local commits were used for verification without altering the
primary checkout. `source-after-build.status` and `source-after-gates.status`
contain the porcelain output from the candidate checkout after those steps.

The candidate build used the pinned original compiler from the previous
evidence directory. Build commands ran one at a time. The candidate used the
existing official release baseline from `../official-tags.log`,
`../official-baseline-local.log` and `../official-baseline-version.json`.
The historic VIRC-ISS-0041 version was already allocated at 2026.2.6.
The local candidate version 2026.2.59 was reserved for VIRC-ISS-0138 with
`python3 tools/bump_virc_version.py --bump-internal VIRC-ISS-0138 --official-baseline 2026.2`.

From the candidate checkout:

```sh
"$baseline" --sysroot "$PWD" -O0 compiler/src/entry.vri -o "$output"
./bin/virc --version
python3 tools/bump_virc_version.py --check
python3 tools/sync_virc.py --check
python3 tests/test_virc_version_policy.py
./paper registry --check
./paper validate
VIRC=./bin/virc ./run_tests.sh perf-hotspots
VIRC=./bin/virc bash tests/test_irc_contract.sh
B06_REQUIRE_CLEAN=1 sh tests/perf_contract/test_b06_scalar_throughput.sh ./bin/virc -O2 "$artifacts"
```

The candidate binary was placed at the clean clone's ignored `bin/virc` path.
The maintained B06 runner was invoked three times, each with three measured
samples. The ratio was 1.11, 1.09 and 1.12 times Go. All six individual workloads
and checksums passed each invocation. Raw results, generated benchmark metadata,
summary and the compiler identity are recorded beside this file.

## Integrated liveness and coloring instrumentation

The trace build uses `private-profiling.patch` on a separate clone of the same
candidate commit. The patch adds measurements to the real streaming `-O1`
path and the real IRC round. It leaves the release candidate unchanged. The
instrumented binary reports the semantic phase, MIR optimization duration and
instruction slots, initial LIR liveness and virtual register counts, separate
interference-graph construction and coloring durations, edge counts before
coalescing, and spill rewrite liveness. A graph edge is counted once per
undirected pair in each round. The clock is Darwin's monotonic clock.

Compile the same generated large-function fixture as the previous evidence,
with `--timings -O1`. The bounded shell wrapper recorded wall time, user and
system CPU, and peak RSS for the process. The compiler's internal timestamps
refer to the measured operation, while the process totals include tracing,
IR lowering, output, and linking. The trace build and the clean release build
have different purposes and hashes.

`integrated-trace.tsv` contains four input sizes with three measurements per
size. At 1,200 groups the trace measured 3.81 ms initial liveness, 4.33 ms
spill-retry liveness, 21.35 ms interference-graph construction and 60.00 ms
coloring. The two rounds recorded 124,682 and 63,342 edges before coalescing.
At 2,400 groups the corresponding values were 7.95, 8.74, 42.73 and 196.97 ms.
The same one spill rewrite was observed at every size. The 1,200-group trace
also measured 109.45 ms semantic analysis and 7.41 ms MIR optimization.
Graph and coloring timings exclude the diagnostic reporting done after each
round. The enclosing allocator duration includes verification, rewrites and
instrumentation overhead. The old pinned binary lacks this detailed trace.

The O1 runtime replay calls the 1,200-group function 2,048 times and checks
the output `1706969088`. Across three serial pairs process wall medians
were 11.04 ms before and 10.85 ms after. CPU medians were 9.39 and 9.68 ms
and both peak RSS medians were 1.56 MiB. The workload produced identical
output for every trial. The static frame-access counts for the original
O1 stress function are in `../large1200-assembly-counts.tsv`.

For B06 the five paired comparisons use the same source under both
compilers. The median paired time changes are in `b06-paired-release.tsv`.
The largest increase was 1.15%, within the 5% gate. The original entity
constructor regression produced 52 at O0 and O2. The `branch-release` IR
and the `b06-*-before.s` and `b06-*-after.s` files document the exact
generated paths on the verified sources.

VIRC-RPT-0144 records the accepted B06 requalification. VIRC-RPT-0145 records
the later lineage reconciliation and installed `2026.2.59`. The clean
candidate and installed executable have the same SHA-256. The final gate and
metadata logs use the `final-installed-` prefix.
