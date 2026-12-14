# Count to one billion: Vir vs Go vs Rust vs Python

This microbenchmark measures a deliberately small kernel: increment one local
integer from zero until it reaches the requested limit. Each implementation
uses an explicit loop and prints the final value so the result is observable.
The optimized Rust build uses an empty register-only compiler barrier in the
loop because LLVM otherwise replaces the entire induction loop with its final
value. The barrier emits no runtime instruction; inspect the generated assembly
when changing the Rust source.

It measures loop/interpreter overhead for this exact kernel. It does **not**
measure application performance, startup separately, memory-heavy workloads,
concurrency, I/O throughput, or developer productivity.

## Run

From the repository root:

```sh
benchmarks/count-billion/run.sh
```

The default is three measured runs at 1,000,000,000 increments. Compilation is
excluded, a short warm-up is performed, execution order rotates between runs,
and the report uses the median wall-clock time.

For a quick smoke test or a longer sample:

```sh
COUNT=10000000 RUNS=1 benchmarks/count-billion/run.sh
COUNT=1000000000 RUNS=5 benchmarks/count-billion/run.sh
```

Optional environment variables:

- `VIRC`: Vir compiler path (default: `bin/virc`)
- `PYTHON`: Python command (default: `python3`)
- `WARMUP_COUNT`: warm-up iterations per implementation (default: `1000000`)

The runner also requires `go` and `rustc` on `PATH`.

For a fair comparison, keep the machine on AC power, close CPU-heavy programs,
and report the CPU, OS, and compiler/interpreter versions alongside the result.
