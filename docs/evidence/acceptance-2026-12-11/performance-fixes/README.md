# VIRC-ISS-0138 and VIRC-ISS-0041 measurements

The source checkout is dirty. The pinned baseline is the original `bin/virc 2026.2.58`, SHA-256 `b07115da3f634d67dff475f3a187fccf89e505d760959c916d12d07004994b57`. The trial compilers were built from the canonical `compiler/src/entry.vri` with that baseline at O0. The trial binaries were written to temporary paths. The original `bin/virc` remains installed.

`measure.c` uses a monotonic wall clock and `wait4` to record user and system CPU, peak RSS in bytes and exit status. The OS-level RAM measurements are peak resident set size. They are a different metric from macOS memory footprint. Every measured compile and program execution ran serially with a process alarm.

## Compile-time regression

The inputs came from the generator in `tests/perf_contract/test_o0_regalloc_scalability.sh` for 300, 600, 1,200 and 2,400 groups. See the prior triage evidence for the extraction command. The primary comparison used three O1 samples at each of the first three sizes. The baseline samples omit CLI phase tracing and the trial samples enabled `--timings`. The `wait4` measurements include the whole process in both sets. Executable results match the baseline at every sampled size. The smaller independent O0–O3 output control and the seven IRC checks ran against the first trial compiler.

`compile-median.tsv` has wall, total CPU and peak RSS medians. At 1,200 groups the first trial changed wall time from 2.625 to 0.335 seconds, CPU from 2.619 to 0.332 seconds and peak RSS from 44.02 to 42.06 MiB. The 2,400-group trial took 0.775 seconds and 74.42 MiB peak RSS. The older 2,400-group baseline was stopped at an eight-second limit, so it supplies a censored comparison only.

`pass-probe-before.log` and `pass-probe-after.log` time the production scalar passes on matched constructed MIR at three sizes. At 1,200 groups the old CSE, constant propagation and copy propagation cost 186.826, 164.512 and 44.835 ms. After the changes those passes took 0.610, 1.374 and 0.829 ms in the same probe. Those timings isolate the passes on a matched synthetic block. They do not allocate an exact percentage of the original end-to-end run to each pass. The full compiler comparison independently uses the original reproducer.

The initial instrumented bundle failed to build. An alternate instrumented modular build reached the timeout. Those logs record the failed attempts. The small probe and successful trial builds supersede those attempts for the performance comparison.

## Generated-program performance

`b06-paired.summary.tsv` records the first trial against the baseline and Go 1.26.1. Compile time is excluded from per-kernel B06 times. The `*.measure` files also include whole-process startup and fixture initialization. The prior `all` argument collided with the compiler intrinsic via a harness-local function named `str_eq`. The old comparator binary therefore ran with its default scenario. The renamed C-string helper restores explicit `warmup` and `all` dispatch. Every run yielded all six workload rows and all checksums agreed.

The first trial improved composite throughput from 0.852 to 0.949 times Go throughput with 330.41 → 296.44 ms total kernel time. Four of six workloads cleared the 0.90 threshold. The two misses were `bounds_check` at 0.6205 and `branch_loop` at 0.7337. After that measurement the user selected shared MIR guard analysis for the remaining gap. Measurements from the later trial are reported separately from the first trial.

## Integrated selection trial

The candidate includes shared MIR signed nonnegative proofs, single-use branch comparisons and the ARM64 flags and immediate selections. The three-size rerun uses the same command shape for both compilers, with no CLI phase tracing. The 1,200-group median fell from 2.625 to 0.334 seconds wall, 2.619 to 0.331 seconds CPU and 44.02 to 42.09 MiB peak RSS. At 2,400 groups the trial completed in 0.786 seconds with 0.783 seconds CPU and 74.39 MiB peak RSS. The 2,400-group program matched the prior successful trial's output. See `compile-selection.summary.tsv`, `compile-selection-*.measure` and `scaling-ir-counts.tsv`.

The registered `perf-hotspots` gate passed the MIR oracle and the ARM64 checks at all four optimization levels. Its 1,200-group pass sample measured 0.604 ms for local CSE, 0.689 ms for constant propagation and 0.774 ms for copy propagation. The O2 strength fixture emitted assembly for Linux x86-64, ARM64 and RISC-V. These artifacts record compilation on the host. Runtime measurements cover macOS ARM64.

Three rotated pairs of B06 runs matched checksums for every workload and comparator. The sum of per-workload medians fell from 331.30 to 276.23 ms. Go took 282.36 ms. Measured process CPU fell from 0.338 to 0.283 seconds while peak RSS measured 16.77 MiB in both Vir variants. Five of six workloads met the 0.90 times Go threshold. The final miss was `branch_loop` at 71.69 ms versus 61.18 ms for Go, or 0.8534 times Go throughput. See `b06-selection.summary.tsv`, `b06-selection.process.tsv` and the raw selection samples.

`kernelBranchLoop-selection.s` shows a logical right shift, immediate loop guards and a flag-setting low-bit test. `kernelBoundsCheck-selection.s` shows a scaled indexed load. `go-branch-loop.s` shows Go's bit-test branch and shifted addition. Isolated assembly prototypes preserved the branch checksum. Swapping the multiply or using a fused bit-test branch alone left warm samples around 72 ms. Reordering the fallthrough reached about 68 ms. Speculatively evaluating the two pure arithmetic arms and selecting with ARM64 CSEL reached 51.6–53.0 ms warm. These are prototype times from a C harness around the extracted function. They remain separate from the integrated benchmark evidence.

## Verified shared Select trial

The approved implementation recognizes a short pure integer diamond in MIR, represents the selected value in MIR and LIR, and uses ARM64 CSEL after register allocation. The first integrated candidate exposed an O0 null condition read and rejected a function for duplicate definitions outside the eligible shape. The corrected build limits the third-operand read to Select and validates the affected definitions and CFG. The constructed SSA case passes the full verifier. `branch-verified.mir`, `branch-verified.lir` and `kernelBranchLoop-repaired.s` record the actual emitted path. `effectfulChoice-verified.s` retains the conditional call.

`compile-verified.summary.tsv` records the final serial replay. At 1,200 groups wall time changed from 2.625 to 0.341 seconds, total CPU from 2.619 to 0.338 seconds and peak RSS from 44.02 to 42.16 MiB. Machine code fell from 86,336 to 81,504 bytes. The frame-relative load and store counts held at 84 and 22 in the stress function. These are static access counts. At 2,400 groups the candidate completed in 0.771 seconds. The 60/120/240 controls for many small functions and overlapping values matched the arithmetic oracle.

`b06-verified.summary.tsv` and `b06-verified.process.tsv` report the final paired replay on Apple M2. The composite time fell from 336.64 to 269.36 ms, the program CPU median from 0.348 to 0.275 seconds and peak RSS measured 16.77 MiB in both Vir variants. The six checksums, including the Go checksums, agreed throughout. The paired throughput was 1.048 times Go and six of six workloads passed. A separate run of the maintained harness measured 1.09 times Go overall and six passes. The raw samples, environment and summary are in the `b06-standard-*` files.

The focused native gate and the George–Appel contract passed six and seven checks respectively. The small strength fixture also compiled to Linux x86-64, ARM64 and RISC-V assembly. The corrected trial used the latest working-tree sources at the current internal version. The report records clean-tree release and allocator-attribution evidence as outstanding.
