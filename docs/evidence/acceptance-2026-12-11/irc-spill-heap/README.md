# VIRC-ISS-0139 native spill queue verification

The reference compiler is 2026.2.59 from clean snapshot
`a390f473a76225b69ecdd942ad66aed2ff8245c9`. Build the candidate privately
from that snapshot with the VIRC-PLN-0119 compiler files and
`verification-trace.patch`. Use the pinned .58 seed to compile
`compiler/src/entry.vri` at O0. `provenance.log` identifies both compilers,
the trace binaries and the inputs. The candidate still contains the
diagnostic guards when both diagnostic modes are disabled.

Recreate the pressure inputs using the generator in
`tests/perf_contract/test_o0_regalloc_scalability.sh` with 600,
1,200 and 2,400 groups. The reference checksums and sparse control
are described in [the original coloring evidence](../irc-coloring/README.md).
Run O1 on one input at a time with three pairs in alternating order
`scan, heap`, `heap, scan`, `scan, heap`. Use a five-second compiler
deadline. Capture monotonic time, user plus system CPU time and peak
RSS with `wait4`. Execute each emitted program and compare stdout and the
complete Mach-O `__TEXT,__text` section. Read the section using
`otool -X -s __TEXT __text` and discard the address columns.

For phase samples run each trace compiler with `--timings`. For separate
oracle runs set `VIR_IRC_VERIFY=1` on the heap compiler with `--timings`.
The oracle independently appends at the original seed and promotion
sites, scans and compacts at every selection, and exits with an error
if the chosen vreg, live positions, cached costs or heap order disagree.
Compare the emitted section with the ordinary O1 runs. Function names
from the private candidate trace are printed as raw string representation
bytes. Identify the pressure function by its unique two-round sequence.
Compare decision and successful-selection counts per round, in compiler
order, with the reference trace.

For warmed runtime measurements replace each pressure fixture's `main`
with the loop below. Warm each executable once and collect three
alternating serial pairs with a three-second execution deadline.

```vir
func main:
    var
        total = 0
        i = 0
    when i < 4096 loop
        total = total + stress_large_o0(4 + (i mod 11))
        i = i + 1
    end
    print total
end.
```

- `serial-samples.tsv` and `medians.tsv` record compiler measurements
  and single-run executable smoke tests. Use `runtime-medians.tsv`
  for the warmed runtime comparison.
- `phase-samples.tsv` records per-round timings and counters for the
  pressure function and all-round totals for the sparse control.
  Heap queue time covers initialization, reconciliation and minimum
  lookup. The larger worklist interval also contains every queue
  notification and the simplify, coalesce and freeze work, so it is
  an upper bound for all queue maintenance.
- `selection-oracle.tsv` records all checked decisions. The integrated
  samples made no successful fallback selections. The registered native
  probe separately tests empty and ineligible heaps and ordering across
  selection boundaries.
- `machine-code.tsv` and `runtime-medians.tsv` record the matching
  section hashes and checksums.
- `hotspots.log`, `irc-contract.log` and `b06-summary.json` record the
  focused native regressions and the six-workload runtime result.

## Clean internal release 2026.2.60

The release build uses the same baseline source as the diagnostic
build and the production heap without the diagnostic patch. Git
commit `97c0e1a1bd9570d95b3366b051b1125a5b34547e` identifies the
isolated source snapshot. The checked-out source was clean before and
after the build and serial tests. The release is the single patch
allocated to VIRC-ISS-0139 on the official `v2026.2.0` lineage.

Build from this revision at O0 using the qualified .59 binary as
seed and the canonical `compiler/src/entry.vri` entry. Place the rebuilt
binary at the snapshot's `bin/virc`. Run the same O1 serial comparison
described above against .59, with diagnostic modes disabled. The
repeat-runtime fixtures are recompiled and compared for exact machine
code and output.

```sh
./bin/virc --version
python3 tools/bump_virc_version.py --check
python3 tools/sync_virc.py --check
python3 tests/test_virc_version_policy.py
VIRC=./bin/virc ./run_tests.sh perf-hotspots
VIRC=./bin/virc bash tests/test_irc_contract.sh
B06_REQUIRE_CLEAN=1 sh tests/perf_contract/test_b06_scalar_throughput.sh ./bin/virc -O2 "$out"
```

The [release provenance](release/provenance.log) records the remote
tag, source revision, binary hash and clean-tree checks. The
[release medians](release/medians.tsv) and
[text-section hashes](release/machine-code.tsv) cover all tested
pressure sizes and the sparse control. The workspace's installed
binary has the qualified hash and independently passes the version
policy and `perf-hotspots` checks.
