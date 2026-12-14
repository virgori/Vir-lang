# Virgex versus Go, Rust, and Python regex

This benchmark compares the current Virgex engine with Go `regexp`, Rust's
`regex` crate, and Python `re` on equivalent ASCII patterns. It measures
steady-state matching throughput, not syntax readability or feature breadth.

## Design

All implementations use the same inputs and five workloads:

- `fullmatch_hit`: `| @AZ!2 $- @0!5 |` versus `^[A-Z]{2}-[0-9]{5}$`.
- `fullmatch_miss`: the same pattern with a lowercase rejection.
- `search_late_hit`: `@0!8` versus `[0-9]{8}` after 512 ASCII letters.
- `search_miss`: the same search over 520 ASCII letters with no match.
- `find_all_dense`: materialize every `@0!3` / `[0-9]{3}` match in a dense
  400-byte haystack.

Patterns are compiled once before warm-up. Fixture construction, process
startup, compiler time, and warm-up are outside the measured intervals. Every
program prints an observable checksum; the runner rejects a run unless all
four implementations agree for each workload. Execution order rotates between
runs, and the report uses median in-process monotonic time.

The suite intentionally stays ASCII-only. VPS 2.1 is byte-oriented, while the
other engines have different Unicode semantics. It also avoids pathological
backtracking patterns because Go and Rust deliberately provide linear-time
engines and such a case would compare different language capabilities rather
than equivalent work.

`find_all_dense` includes result-container materialization. Allocation and
substring ownership differ between runtimes, so treat that row as an API-level
benchmark rather than a pure NFA transition benchmark.

## Run

From the repository root:

```sh
benchmarks/virgex-regex/run.sh
```

For a quick smoke test or a longer run:

```sh
ITERATIONS=100 RUNS=1 WARMUP_ITERATIONS=10 benchmarks/virgex-regex/run.sh
ITERATIONS=50000 RUNS=7 benchmarks/virgex-regex/run.sh
```

Optional environment variables:

- `VIRC`: Vir compiler path; default `bin/virc`.
- `PYTHON`: Python executable; default `python3`.
- `ITERATIONS`: measured operations per workload; default `1000`.
- `WARMUP_ITERATIONS`: unmeasured operations per workload; default `50`.
- `RUNS`: measured process runs; default `3`.

Rust uses the pinned `regex` crate from `Cargo.lock`, and the runner builds in
Cargo offline mode. Install or prefetch that dependency before running on a
fresh machine.

For stable numbers, use AC power, close CPU-heavy applications, disable thermal
throttling where practical, and report the CPU, OS, compiler/interpreter
versions, iteration count, and run count with the results.
