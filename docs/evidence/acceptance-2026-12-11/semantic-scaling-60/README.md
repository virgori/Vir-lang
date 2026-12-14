# Semantic scaling on virc 2026.2.60

The installed macOS ARM64 release matches clean source revision
`97c0e1a1bd9570d95b3366b051b1125a5b34547e`. Both binary hashes and the
fixture hashes are in `provenance.log`. All compiles used that release's
sysroot and `-O1`. There was one active compile or program execution at a
time. Each compiler process had a five-second deadline.

## Measurement

Run the three pressure fixtures of 600, 1,200 and 2,400 groups from the
[original allocator probe](../irc-coloring/README.md). The process wrapper
`measure` records elapsed time, user and system CPU, and peak RSS via
`wait4`. `timestamps.rb` records monotonic receive timestamps from the
existing stdout markers emitted by `semantic_run`. `print_ln` emits
through `sys_write`. The interval between successive entry markers
estimates the preceding pass, including its scope reset and the pipe
wakeup cost. The final interval also includes diagnostics. The observed
semantic span agrees with the built-in millisecond counter within 4 ms
for every run. Short sub-millisecond intervals have lower precision.

Run each fixture three times. Rotate size order across trials
`600 1200 2400`, `2400 1200 600`, `1200 600 2400`. For example:

```sh
ruby "$evidence/timestamps.rb" "$out.log" "$out.measure" "$out.stamps.tsv" \
    "$measure" perl -e 'alarm 5; exec @ARGV' "$virc" --sysroot "$sysroot" \
    -O1 --timings "$fixture" -o "$out.exe"
perl -e 'alarm 3; exec @ARGV' "$out.exe" > "$out.out"
```

The original fixtures returned 469897, 833481 and 483328 every time.
The complete Mach-O `__TEXT,__text` sections matched the corresponding
release-qualification sections byte for byte.

## Controls

Use `scoped-fixture.rb original.vri 32 scoped` to group the original
declaration and use pairs into constant-true blocks of 32 groups.
Use `reused` to generate the same block structure with temporary names
reused across siblings. Each temporary is used only in its declaration
group. Arithmetic, order and number of temporary declarations are fixed.
The scoped control keeps distinct names across the whole function, and
the reused control limits the distinct temporary spellings to 32.
The extra blocks affect backend lowering time, so the control comparison
uses semantic pass intervals.

Repeat with `--borrow-stats` for all three variants, including the original
flat fixture. Rotate the variant order across the three trials
`flat scoped reused`, `reused scoped flat`, `scoped flat reused`.
Check exact stdout for every emitted program. All 27 control compiles and
executions matched the original checksums. The compiler printed a single
Pass 8 counter record per run.

## Results

At 600, 1,200 and 2,400 groups, semantic time was 42.915, 105.370 and
297.423 ms. The built-in streaming lowering bucket was 52, 103 and
205 ms. Passes 3, 5 and 7 add 136.587 ms of the 192.053 ms semantic increase
from 1,200 to 2,400 groups, about 71%. Passes 6 and 8 approximately
double. Pass 8 counters show a single loop round and zero overlap checks
or releases at every original size.

- The flat control's Passes 3 and 5 took 79.220 and 77.020 ms at 2,400.
  Keeping every distinct name and splitting the scope reduced them to
  10.650 and 7.211 ms. Both then approximately doubled with input size.
- Pass 7 still took 31.497 ms with distinct names in small blocks.
  Reusing the 32 names with the same block structure reduced it to
  2.441 ms. The three reused timings were 0.644, 1.232 and 2.441 ms.
- `modeled-name-checks.tsv` records source-derived candidate comparisons
  for the temporary names only. For the flat scope, a forward successful
  lookup for each next temporary checks prior temporaries and itself.
  Pass 7 adds each distinct temporary after an unsuccessful membership
  test of the prior temporary names. The counts exclude other locals
  and other call sites. The table uses the traversal order in the
  qualified source.

`phase-samples.tsv` records all 36 samples, their CPU and RAM, and the
phase intervals. `phase-medians.tsv` aggregates samples by variant and
size. `borrow-stats.tsv` preserves the built-in Pass 8 counters.
To regenerate the tables with `summarize.rb`, use file stems
`groups-<size>-<trial>` for the original series and
`control-<variant>-<size>-<trial>` for the control series.
Pass the raw sample directory and the output directory to the script.
