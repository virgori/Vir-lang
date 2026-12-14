# VIRC-ISS-0141 native Pass 7 measurements

The reference is the qualified macOS ARM64 compiler 2026.2.61 from
`f855919481d0c10b023f115c2a231b00ac603e0e`. The candidate was built
from the same snapshot and the VIRC-PLN-0121 sources, with
`verification-trace.patch` applied only to a private copy. The
ordinary runs disable both probe modes. The compiler still contains
the inactive guards. Compiler identity and build measurements are
in `provenance.log`.

## Reproduction

Use the [flat, scoped and reused-name pressure fixtures](../semantic-scaling-60/README.md)
at 600, 1,200 and 2,400 groups. Use the same common sysroot and O1 for
both compilers. Run three alternating serial before/after pairs
for each fixture. Apply a five-second compile deadline and a
three-second execution deadline. Capture the existing semantic entry
markers with `timestamps.rb`. The interval from the Pass 7 marker
to the Pass 8 marker includes the original scope reset and both CFA
walks. The `wait4` wrapper captures wall time, CPU and peak RSS.
Compare exact stdout and the full Mach-O `__TEXT,__text` section.

The selective action corpus has one function with `n` uniquely
named local declarations and two consumers of the same name index.
Generate it as follows:

```sh
awk -v n="$groups" 'BEGIN {
    print "func main:"
    print "    var answer = 1"
    for (i=0; i<n; ++i) printf "    let unique%d = %d\n", i, i
    for (k=0; k<2; ++k) {
        print "    try(isolate: [answer]):"
        print "        answer = answer + 1"
        print "    revert"
        print "        print erx"
        print "    end"
    }
    print "    print answer"
    print "end."
}' > "$fixture"
```

On separate compiles, set `VIR_CFA_PROBE=stats` to count builds,
declaration visits, membership probes, insertions, duplicates and
entries rehashed. Set `VIR_CFA_PROBE=oracle` to check each observed
indexed membership or duplicate test against a forward scan of the
ordered names. The flat fixtures build zero indexes and visit zero
declarations for all sizes. The try-bearing fixtures build exactly
one index per compile and return the value 3. The second isolate
consumer reuses that index.

## Compatibility and runner gates

Compare the structured `--check` output and exit status for all
fixtures in `differential.log` and `extra-controls.log`. Remove only
the volatile `compile_time_ms` and `durationNs` properties. Check
the `--ide-semantic` records for the four listed inputs as well.
The ordering, spans, diagnostics and symbol facts remain in the
comparison. Execute successful cases to confirm stdout and compare
machine code where recorded.

```sh
VIRC="$candidate_wrapper" ./run_tests.sh perf-hotspots
VIRC="$candidate_wrapper" bash tests/test_saga_diagnostics.sh
./bin/vir-test --manifest tests/language_closure/saga.tsv \
    --fixtures tests/language_closure --virc "$candidate_wrapper" \
    --target macos-arm64 --opt-level -O1 --timeout 3 --compile-timeout 5
```

`samples.tsv` and `medians.tsv` hold the 54 paired pressure
measurements and their aggregates. `machine-code.tsv` contains
the matching code hashes. `cfa-counts.tsv` records the separate
statistics and oracle runs.

## Clean 2026.2.62 release

[Provenance](release/provenance.log) pins the official baseline tag,
the scoped clean snapshot and both compiler identities. The .61 compiler
builds the clean candidate with `virc --sysroot "$PWD" -O0 compiler/src/entry.vri -o "$candidate"`.
Run the compatibility and reproduction commands above using that
candidate, with probe modes unset and the same sysroot for both compilers.
The clean release excludes the private trace patch.

- [Verification log](release/verification.log) covers 15 diagnostic
  pairs, four IDE facts pairs, 27 pressure pairs and three try-bearing
  pairs. [Comparison hashes](release/comparisons.tsv) cover canonical JSON
  and machine text for successful diagnostic cases.
- [Samples](release/samples.tsv) and [medians](release/medians.tsv) cover
  Pass 7, semantic, wall and CPU time and peak RSS for 600, 1,200 and
  2,400 groups. The [pressure](release/machine-code.tsv) and
  [try-bearing](release/try-machine-code.tsv) text hashes match .61.
- The [registered hotspot gate](release/perf-hotspots.log),
  [Saga diagnostics](release/saga-diagnostics.log),
  [native Saga manifest](release/saga-native.log) and
  [version policy](release/version-policy.log) passed.
- The [working-tree hotspot gate](release/workspace-perf-hotspots.log)
  used the qualified .62 binary. [Installation checks](release/installation.log)
  verify the signature, version and SHA-256 of that binary at `bin/virc`.
