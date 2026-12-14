# VIRC-ISS-0140 lookup parity on macOS ARM64

The baseline is the installed virc 2026.2.60 from source revision
`97c0e1a1bd9570d95b3366b051b1125a5b34547e`. The candidate was built at
O0 from that snapshot, the 0140 sources and `verification-trace.patch`.
Only the private build contains the diagnostic patch. Diagnostic modes
were disabled for performance samples. The candidate still contains
the disabled diagnostic guards.

## Exact lookup, type and diagnostic checks

Compile the same inputs under the same sysroot. Set
`VIR_SCOPE_PROBE=oracle` on the private candidate. The probe compares
indexed exact-scope results with the original forward scan at lookup
time. When Pass 5 reads a local by BindingId, it also compares the
selected symbol slot with the original name lookup in the same
inference context. An equal slot verifies that both paths read the
same current type value. Compatibility queries use the existing
global policy and the validated scope index.

Run the 12 fixtures in `diagnostics.log` under `--check` and compare
the complete structured results. Remove only the volatile
`compile_time_ms` and `durationNs` fields. Array order, locations,
messages, severity, exit status and other fields remain in the
comparison. Execute the successful cases and compare stdout.
The five `--ide-semantic` checks in `ide-facts.log` additionally
compare IDE occurrences, symbol records and types from the two
binaries at the same source paths.

## Serial performance and counters

Reuse the wide and distinct-name narrow fixtures described by the
[.60 profiling notes](../semantic-scaling-60/README.md), including
their timestamp script. Run three alternating before/after pairs
at each of 600, 1,200 and 2,400 groups, with one active compile or
execution at a time. Keep the five-second compile deadline and
three-second runtime deadline. Capture CPU time and peak RSS using
the same `wait4` wrapper. Compare complete Mach-O `__TEXT,__text`
sections and stdout within each fixture and across repeats. The
wide samples also match the original .60 qualification sections.

Use separate diagnostic runs with `VIR_SCOPE_PROBE=stats` to collect
the actual indexed entries, hash-slot probes, small-scope scanned
candidates, direct binding reads and compatibility queries. The
`lookup-counts.tsv` file contains both stats and oracle runs.

The narrow 600-group follow-up ran another three serial pairs after
the first set showed higher whole-compile variability. The rerun
preserves the original records and has its own raw measurements.

The registered `perf-hotspots` native regression passed. In the
instrumented verification turn, the standalone `semantic-identity`
executable build reached the outer O1 deadline during lowering.
The shorter direct O0 replay also reached its compiler deadline.

## Clean release 2026.2.61

The standalone gate keeps its O1 fixture and all five native
checks. The runner now applies the 45-second deadline to the
compiler process and the five-second deadline to the test
executable. A signaled compiler control returned status 142
and produced the build-stage failure message.

Both compilers passed the same gate on the clean .61 source
snapshot. The full gate took 33.633 s with the .60 compiler
and 32.913 s with .61. The .60 compiler built the smaller
original .60 snapshot of the fixture in 20.587 s and its
test executable used 11 ms CPU. Its compiler expanded 1.77 MB
of source and lowered 1,464 functions. Gate time is dominated by
building the verification executable.

Build the qualified source range at O0 using the .60 seed and
`compiler/src/entry.vri`. The
[release provenance](release/provenance.log) records the clean
source commit, the verified official tag, the single version
allocation and both compiler hashes. Use the candidate from the
checkout's `bin/virc` to run:

```sh
VIRC=./bin/virc ./run_tests.sh semantic-identity
VIRC=./bin/virc ./run_tests.sh perf-hotspots
./bin/virc --version
python3 tools/bump_virc_version.py --check
python3 tools/sync_virc.py --check
python3 tests/test_virc_version_policy.py
```

The clean release passed those gates and repeated the 12 diagnostic
pairs, five exact IDE comparisons and 36 O1 compiles and executions.
The [release medians](release/medians.tsv) and
[text-section hashes](release/machine-code.tsv) cover three sizes
and the narrow-scope controls. The installed compiler matches
the qualified binary byte for byte.
