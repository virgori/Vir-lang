# Compiler scaling and generated-program throughput

VIRC-ISS-0138 and VIRC-ISS-0041. The run used the dirty repository checkout and the existing `bin/virc` on Darwin ARM64. `compiler.sha256` pins the tested binary. No bootstrap or full test group ran. All compiler and workload processes ran one at a time. The only overlapping process was a one-second sampling attempt that the environment denied.

## Compile scaling

The generator came from `tests/perf_contract/test_o0_regalloc_scalability.sh`. The following extracts the generator without running its built-in performance gate. `n` controls repeated pairs of generated statements plus one helper call per 400 units.

```bash
D=$(mktemp -d /private/tmp/vir-perf-triage.XXXXXX)
sed -n '/^awk -v n_stmts=/,/^}'"'"' > /p' \
  tests/perf_contract/test_o0_regalloc_scalability.sh > "$D/generate.sh"
for n in 300 600 1200 2400; do
  STMT_COUNT=$n SRC="$D/large$n.vri" bash "$D/generate.sh"
done
```

The per-sample command below used each size at O0 and O1. O0 completed three samples per size. O1 at 2,400 units reached the eight-second alarm before linking. The remaining O1 sizes ran three times each, with six-second limits on repeat samples.

```bash
perl -e 'alarm 8; exec @ARGV' ./bin/virc --sysroot "$PWD" \
  "-O$opt" --timings "$D/large$n.vri" -o "$D/large.out"
```

`compile.samples` indexes the raw logs. The O0 and O1 compile-time medians in milliseconds are 73.84/287.98 at 300, 113.16/925.07 at 600, 216.99/2650.03 at 1,200, and 506.26/timeout at 2,400. The O1 lower phase medians are 228, 835 and 2,502 ms. One lower-phase measurement exceeds its run's total compiler timing, so no exact runtime shares are claimed from the CLI clocks. A separate OS-level measurement of the 1,200-unit O1 case gave 2.75 elapsed, 2.65 user and 0.05 system seconds. macOS blocked `/usr/bin/time -l` from emitting peak resource data and `/usr/bin/sample` from inspecting the process. Neither peak RSS nor a profile by function was obtained.

## Generated-program throughput

The maintained B06 source pair supplies the same six workloads for the Vir and Go runs. Commands from the repository root are:

```bash
./bin/virc tests/perf_contract/b06_bench.vri -O2 --timings -o "$D/b06-vir"
GOCACHE="$D/go-cache" GOTOOLCHAIN=local GOPROXY=off GOMAXPROCS=1 \
  go build -p=1 -o "$D/b06-go" tests/perf_contract/b06_bench.go
```

The Go warm-up argument worked. The Vir `warmup` and `all` arguments emitted no rows. One no-argument Vir run produced all six rows before sampling. Each measured binary then ran without arguments with a four-second limit. The order was Go/Vir, Vir/Go, Go/Vir. Each invocation produced six rows and all checksums matched across languages and trials. `b06-paired.summary` contains the per-workload median ratios. Compile time is excluded from the recorded kernel times. These are working-tree diagnostic measurements for one host, with the compiler version and hash above. The historical clean-tree acceptance run remains independent.

To sample branch-loop growth, the following variants changed the default scenario and iteration count, leaving the kernel intact. Each resulting binary ran three times without arguments with a three-second limit. Raw times and checksums are in `b06-branch-*-?.log`.

```bash
for n in 125000 250000 500000; do
  sed -e 's/var scenario = "all" as int/var scenario = "branch_loop" as int/' \
      -e "s/runBranchLoop(500000)/runBranchLoop($n)/" \
      tests/perf_contract/b06_bench.vri > "$D/b06-branch-$n.vri"
  ./bin/virc --sysroot "$PWD" "$D/b06-branch-$n.vri" -O2 -o "$D/b06-branch-$n"
done
./bin/virc tests/perf_contract/b06_bench.vri -O2 -S -o "$D/b06-vir.s"
```

`b06-branch-arm64.s` is the `_kernelBranchLoop` slice of the emitted assembly. It shows instructions to investigate. This run did not change the generated code or measure an instruction-by-instruction speedup.
