# Lowering scaling on virc 2026.2.64

All measurements used the qualified macOS ARM64 compiler and clean
sysroot from `4da9aac441e47b8a7795bc7f8dcd36647c4fdadc`.
[Provenance](provenance.log) pins the exact compiler and input hashes.

## Streaming and staged measurements

Use the flat and one-branch-per-group fixtures from the
[.62 profile](../compile-scaling-62/README.md) at 600, 1,200 and 2,400
groups. Run three serial repeats per size at O0 and O1, rotating the
size order. Run each compile with a five-second deadline and each
executable with a three-second deadline.

```sh
VIRC_UI=classic ruby "$earlier/timestamps.rb" "$out.log" "$out.measure" \
  "$out.stamps.tsv" "$measure" perl -e 'alarm 5; exec @ARGV' \
  "$virc" --sysroot "$sysroot" -O1 --timings --borrow-stats "$fixture" -o "$out.exe"
perl -e 'alarm 3; exec @ARGV' "$out.exe"
```

All 36 compiles and executions reproduced the corresponding .64
release Mach-O `__TEXT,__text` section and expected checksum.
[Streaming samples](streaming-samples.tsv), [medians](streaming-medians.tsv)
and [machine-code hashes](machine-code.tsv)

To separate the large lowering buckets, run `--dump-lir` on the
branch-heavy fixtures. This selects the staged pipeline. The
[staged sampler](staged.rb) reads stdout markers for AST/HIR/MIR,
SSA and MIR optimizations, fused LIR lowering and register allocation,
and the start of the dump. It counts blocks and instructions for
`stress_large_o0` after the LIR stage.

```sh
VIRC_UI=classic ruby "$evidence/staged.rb" "$out.tsv" \
  perl -e 'alarm 5; exec @ARGV' "$virc" --sysroot "$sysroot" -O1 --dump-lir "$fixture"
```

The staged O1 LIR and register allocation interval was 92.914, 281.924
and 955.481 ms. AST/HIR/MIR grew from 8.152 to 16.650 to 34.171 ms.
The O1 SSA and MIR optimization interval was 17.417, 48.771 and
153.223 ms. These intervals use staged mode and have a different
phase boundary from the streaming `lower` total.
[Staged samples](staged.tsv) and [medians](staged-medians.tsv)

## Isolated native probes

Copy both probe sources into ignored `compiler/scratch/` under the
qualified sysroot for compiler module resolution. Build and run them
one at a time. They link production modules from the recorded release
and time the pass calls with the same native clock.

```sh
perl -e 'alarm 8; exec @ARGV' "$virc" --sysroot "$sysroot" -O0 \
  "$sysroot/compiler/scratch/lirCfgLivenessProbe.vri" -o "$out/lir-probe"
perl -e 'alarm 3; exec @ARGV' "$out/lir-probe"
perl -e 'alarm 8; exec @ARGV' "$virc" --sysroot "$sysroot" -O0 \
  "$sysroot/compiler/scratch/mirLoopLookupProbe.vri" -o "$out/mir-probe"
perl -e 'alarm 3; exec @ARGV' "$out/mir-probe"
```

The LIR probe keeps CFG edges, instruction count and live-through
behavior fixed between variants at each size. One variant uses fresh
local virtual registers and the other reuses one. Both check the
interval of the same live-through value. The isolated CFG extension
is timed after a complete liveness solve on the same input. It
allocates its scratch vectors and solves the graph again. With
`B` blocks and `W = ceil(vreg_domain / 64)`, the four bitsets
reserve exactly `32 * B * W` payload bytes before overhead. A full
dataflow sweep visits `B * W` words even with sparse sets.
[LIR samples](lir-probe-samples.tsv) and [medians](lir-probe-medians.tsv)

The MIR probe compares acyclic diamond and straight-chain graphs with
the same block and instruction counts. It verifies that every edge is
forward and that both loop passes report zero transformations. The
modeled comparisons count exactly `target_index + 1` entries for
each successful forward scan, since block IDs equal vector positions.
LICM only enters its successor loop on blocks with two predecessors.
IVSR performs the lookup for every successor, including the chain.
The whole-program `--json` trace at O1 confirms both passes are
invoked on the pressure compilations. [MIR samples](mir-loop-probe-samples.tsv)
and [medians](mir-loop-probe-medians.tsv)
[Optimization invocations](loop-invocations.jsonl)

The native timing probes establish independent superlinear passes.
Their times do not assign an exact fraction of the streaming
lowering bucket to either mechanism.
