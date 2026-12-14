# Compile scaling on virc 2026.2.62

All measurements used the qualified macOS ARM64 compiler and its clean
sysroot from commit `9d444bee687b4cf46df151069d619e4f7c460ac8`. The
[provenance](provenance.log) pins the binary and fixture hashes. Each
fixture had three serial samples with rotated size order. Compiles had
five-second deadlines and programs had three-second deadlines.

## Compile matrix

Use the 600, 1,200 and 2,400 group inputs from the
[.60 semantic profile](../semantic-scaling-60/README.md). The original
flat input and the width-32 distinct-name and reused-name controls form
the baseline matrix. Regenerate the branch-heavy `diamonds-o1` variant
by applying the same scope generator at width one to the flat input.
It preserves the arithmetic and places each declaration/use pair in its
own `if true` block.

```sh
ruby "$evidence60/scoped-fixture.rb" "$flat" 1 scoped > "$branchHeavy"
ruby "$evidence60/timestamps.rb" "$out.log" "$out.measure" "$out.stamps.tsv" \
  "$measure" perl -e 'alarm 5; exec @ARGV' "$virc" --sysroot "$sysroot" \
  -O1 --timings --borrow-stats "$fixture" -o "$out.exe"
perl -e 'alarm 3; exec @ARGV' "$out.exe"
```

The timestamp script subtracts successive unbuffered stdout markers.
Each interval includes the pass and associated scope handling. The
semantic span agrees with the built-in millisecond counter within 4 ms
on all 36 O1 samples. For O0, use the same process wrapper, select
`-O0 --timings` and read the built-in timing summary. The
[O1 samples](phase-samples.tsv), [O1 medians](phase-medians.tsv),
[O0 controls](o0-samples.tsv) and [Pass 8 counters](borrow-stats.tsv)
contain the measurements.

The flat O1 lowering medians were 52, 104 and 208 ms. Each semantic
pass of the original matrix approximately doubled on each size step.
Width-32 scoped lowering grew from 58 to 122 to 269 ms. With one block
per group, O1 lowering was 128, 389 and 1,209 ms. The O0 branch-heavy
medians were 60, 174 and 559 ms. The O1 branch-heavy Pass 8 interval
was 22.889, 54.025 and 128.064 ms while measured AST visits roughly
doubled. The lower timing bucket covers multiple compiler stages.
Isolated measurements below establish individual costs.

Every O0 and O1 program returned the expected checksum. The complete
Mach-O `__TEXT,__text` section matched across the O1 repeats. The flat
and width-32 results also matched the corresponding qualified .62
machine text from VIRC-RPT-0148. [Native output hashes](native-output.tsv)

## Native pass isolation

Place `idomProbe.vri` and `borrowScopeProbe.vri` in ignored
`compiler/scratch/` under the qualified sysroot so the compiler project
registry can resolve their includes. Build and run each separately.

```sh
perl -e 'alarm 8; exec @ARGV' "$virc" --sysroot "$sysroot" -O0 \
  "$sysroot/compiler/scratch/idomProbe.vri" -o "$out/idomProbe"
perl -e 'alarm 3; exec @ARGV' "$out/idomProbe"
perl -e 'alarm 8; exec @ARGV' "$virc" --sysroot "$sysroot" -O0 \
  "$sysroot/compiler/scratch/borrowScopeProbe.vri" -o "$out/borrowScopeProbe"
perl -e 'alarm 3; exec @ARGV' "$out/borrowScopeProbe"
```

The MIR probe compares serial joins and a shallow join graph with the
same numbers of blocks, edges and joins. It builds both graphs before
timing `mir_compute_dominators` and verifies all expected immediate
dominators and frontiers outside the interval. Both fixtures have
`3N + 1` blocks. In a serial graph the first predecessor of join
`i` has `i + 2` ancestors including itself and entry, with `i`
starting at zero. The fixed point takes one changing sweep and one
verification sweep in topological block order. The current ancestor
mark loop therefore writes `N * (N + 3)` marks. The corresponding
shallow graph writes `4N`.

The Pass 8 probe enters and leaves sibling scopes at a fixed stack
depth using the original state initialization order. New node IDs
force an unsuccessful search through all prior scope records, giving
`N * (N - 1) / 2` comparisons. Repeated use of one node ID takes
`N - 1` comparisons. The probes verify stable scope IDs and restoration
of the outer scope. The counts describe source-derived work for these
graphs and sequences. The times are measured on the native production
functions. [Probe samples](probe-samples.tsv) and [probe medians](probe-medians.tsv)

The two cases are tracked in VIRC-ISS-0142 and VIRC-ISS-0143.
