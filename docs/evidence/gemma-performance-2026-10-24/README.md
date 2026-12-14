# Gemma-Vir performance investigation — 2026-10-24

Supporting evidence for VIRC-ISS-0090, VIRC-ISS-0091, VIRC-ISS-0092 and
VIRC-ISS-0093. This is an investigation snapshot, not an implementation REPORT
or closure claim. Times use user-facing date 2026-10-24, Asia/Ho_Chi_Minh.

## Identity

- Host target observed: macOS ARM64. Exact CPU model, power policy and isolated
  load/frequency controls were not recorded; avoid cross-host speed claims.
- Compiler: `/Users/gengyang/Vir-3.0/bin/virc`, self-hosted 2026.2.21.
- Compiler SHA-256: `332cb410755a3207343ccdb7912dd7c416c3104b238734640b08d25c1da7e7f2`.
- Compiler HEAD: `37ba196ea26e607b1b6042fd4943f5171d60fc9d`; dirty worktree.
  HEAD alone is not a reproducible source revision of the tested binary.
- Consumer: `/Users/gengyang/Desktop/Repo/Gemma-Vir`, no enclosing Git repository.
- Model: existing local `models/gemma_2b_q8.vwm`; not copied into this evidence.
- Active stdlib: `/Users/gengyang/Vir-3.0/stdlib` through consumer symlink.
- `source-sha256.txt` records tested source/registry/binary identities.

## Executed focused checks

From the consumer root, using the absolute compiler path:

```sh
/Users/gengyang/Vir-3.0/bin/virc tools/perf_audit.vri -O3 -q -o build/perf_audit
./build/perf_audit > build/perf_audit_o3.txt
/Users/gengyang/Vir-3.0/bin/virc tools/perf_audit.vri -O0 -q -o build/perf_audit_o0
./build/perf_audit_o0 quick > build/perf_audit_o0_quick.txt
/Users/gengyang/Vir-3.0/bin/virc tools/perf_audit.vri -O3 --no-simd -q -o build/perf_audit_nosimd
./build/perf_audit_nosimd quick > build/perf_audit_nosimd_quick.txt
/Users/gengyang/Vir-3.0/bin/virc src/test_step_gemma2b.vri -O3 -q -o build/perf_step_current
./build/perf_step_current
/Users/gengyang/Vir-3.0/bin/virc src/test_inspect_step_logits.vri -O3 -q -o build/perf_inspect_current
./build/perf_inspect_current > build/perf_inspect_current.txt
/Users/gengyang/Vir-3.0/bin/virc src/main.vri -O3 -q -S -o build/perf_main_current.s
/Users/gengyang/Vir-3.0/bin/virc tools/perf_audit.vri -O3 -q -S -o build/perf_audit.s
```

The three perf runs and logits inspection exited 0. Their zero status checks
kernel parity, not comparison correctness: the explicit `expected_1=0` probe
records a CONFIRMED open compiler failure. Snapshot `perf_audit.vri.txt` is the
exact diagnostic source, with the consumer project registry snapshot beside it.

Matrix timings use CLOCK_MONOTONIC, one excluded warmup and three timed runs
per matrix/path, initialized nonzero activations and real mapped weights.
Runs are sequential; compile time is excluded. This is exploratory evidence,
not the >=7-sample controlled performance acceptance gate in the new ISSUES.

Fresh `test_step_gemma2b` output observed:

```text
Step token 2 completed in 5638 ms! Result: 0
Step token 106 completed in 6808 ms! Predicted token: 109
```

The first call has computeLogits=false, the second true; both positions differ.
These are two source-current step measurements, not a measured steady-state
generation distribution. This existing fixture uses its wall clock helper.

## Interpretation and limits

- Float ordering defect: observed O0/O3/no-SIMD; scoped O3 assembly uses integer
  CMP on loaded f64 bit patterns. The precise originating compiler pass is open.
- Q and gate tiled4/scalar/SIMD outputs: zero errors above absolute 1e-6.
  An early negative-epsilon comparison produced false positives due to the
  compiler defect; those debug runs are excluded from this final evidence.
- No independent full-model oracle, long-context quality, all-logit finite scan,
  GPU hardware run, multithread run, other target run or compiler full suite
  was completed. Printed logits are finite samples, not proof for every logit.
- `gemv-tiled4-o3.s.txt` is a scoped assembly extract of the source-current main;
  `negative-float-compare-o3.s.txt` is the scoped probe extract. Static opcode
  counts must not be presented as dynamic retirement counts.
- Sampling with macOS `sample` was unavailable (could not examine the child
  process). No statistical hot-stack profile or percentage attribution claimed.
- `tests/main_tests.vri -O3` failed with E2113 because `tests/test_kernels.vri`
  imports `gemvFp32Row`, absent from the current `neon_gemv` exports. Full raw
  diagnostic is `perf_unit_compile.log`; this predates the diagnostic addition
  and is not folded into any of the four requested ISSUE scopes.
- `GEMMA_VIR_TOOLCHAIN_ROOT=/Users/gengyang/Vir-3.0 bash tools/check_flat_modules.sh`
  passed. Existing main/session production sources were not changed by this audit.
