---
id: "VIRC-ISS-0041"
type: "ISSUE"
domain: "VIRC"
title: "B06 scalar CPU throughput trails Go across arithmetic and memory code generation"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-06"
updated: "2026-12-11"
owners:
  - "compiler"
components:
  - "mir-optimizer"
  - "lir"
  - "register-allocation"
  - "instruction-selection"
  - "native-codegen"
  - "performance-tests"
related:
  issues:
    - "VIRC-ISS-0002"
    - "VIRC-ISS-0040"
    - "VIRC-ISS-0091"
    - "VIRC-ISS-0138"
  plans:
    - "VIRC-PLN-0052"
    - "VIRC-PLN-0118"
  reports:
    - "VIRC-RPT-0069"
    - "VIRC-RPT-0143"
    - "VIRC-RPT-0144"
supersedes: null
superseded_by: null
tags:
  - "b06"
  - "scalar-performance"
  - "codegen"
  - "machine-code"
  - "go-comparison"
---

# VIRC-ISS-0041 — B06 scalar CPU throughput trails Go across arithmetic and memory code generation

## 1. Summary

The reported B06 pure-CPU benchmark reaches only approximately 0.48-0.60 times
the Go implementation's throughput. Because the workload is described as
arithmetic and memory-loop dominated rather than HTTP/runtime dominated, the
result indicates an end-to-end machine-code quality gap that may span MIR
optimization, LIR formation, register allocation, instruction selection, and
native emission.

The B06 source, Go comparator, runner, regression, compiler implementation, and
raw samples are committed together. A clean checkout at revision
`10df1807cbc6f0dc5fdb6110d6dbda7eaa671650` passes the fail-closed benchmark
gate at 1.16x composite throughput and the complete 876-test minimum suite, so
the issue is closed with reproducible repository evidence.

## 2. Context

`VIRC-ISS-0002` tracks one specific potential contributor: the production
register allocator does not yet have verified George-Appel iterated register
coalescing and spill rewriting. B06 is broader. Integer arithmetic, modulo,
load/store addressing, bounds-check elimination, loop transforms, and target
instruction selection can each change the final hot-loop instruction stream
even when register allocation is held constant.

This issue therefore owns the B06 outcome and attribution work. It relates to
`VIRC-ISS-0002` but does not absorb it: the allocator issue retains its
algorithm-specific structural closure criteria, while this issue requires an
end-to-end performance and disassembly result.

## 3. Expected Behavior

- B06 has a checked-in Vir implementation and semantically equivalent Go
  comparator with deterministic correctness checks.
- Benchmark execution records compiler versions, target, optimization flags,
  warm-up, sample count, CPU/power conditions, and raw timings.
- MIR, LIR, register-allocation results, and disassembly make the hot-loop cost
  attributable rather than inferred from wall-clock time alone.
- Loop-invariant work, redundant bounds checks, avoidable loads/stores and
  moves, and constant division/modulo use target-appropriate transformations
  when legality is proven.
- Performance improvements preserve integer overflow/sign semantics, modulo
  semantics, bounds safety, and output equivalence.

## 4. Actual Behavior

The following records the behavior at issue opening.

- The supplied benchmark summary reported B06 at approximately 0.48-0.60x Go,
  but no executable benchmark artifact or raw measurements were available in
  the repository when this issue was opened.
- The active MIR pipeline disables LICM, loop unrolling, and symbolic loop
  collapse pending SSA/correctness work. These disabled transformations can
  matter to arithmetic loops, but their contribution to B06 is NOT_VERIFIED.
- General strength reduction currently rewrites only multiplication by a power
  of two. Division/modulo simplification covers a divisor of one, but no
  production constant-divisor magic-number or power-of-two modulo transform was
  found in the inspected scalar MIR passes.
- Bounds-check elimination recognizes a narrow local pattern: an immediately
  repeated comparison or a `MIR_INTR_SAFE_ACCESS` directly preceded by a
  suitable comparison. General range/induction proof across a loop was not
  found in this pass.
- ARM64 remainder lowers to `SDIV` plus `MSUB`; x86-64 division/remainder uses
  the fixed `RAX`/`RDX` `IDIV` sequence and may require operand/result moves.
- Register allocation and spills remain independently tracked by
  `VIRC-ISS-0002`; no current evidence assigns a percentage of the B06 gap to
  that subsystem.

## 5. Reproduction

The final result is reproducible from a clean checkout of revision
`10df1807cbc6f0dc5fdb6110d6dbda7eaa671650` with:

```sh
B06_REQUIRE_CLEAN=1 ./tests/perf_contract/test_b06_scalar_throughput.sh
./run_tests.sh min
./bin/pre-loop-test --virc ./bin/virc
./bin/perf-scaling-test --virc ./bin/virc
```

The runner executes equivalent Vir and Go programs over the same inputs,
validates identical checksums, excludes compile time, retains every raw sample,
and fails closed if the worktree is dirty or MIR/LIR/disassembly evidence is
missing. The accepted evidence is under
`tests/perf_contract/artifacts/b06/latest/`.

## 6. Evidence

The following records the opening audit evidence.

- CONFIRMED: `compiler/src/ir/mir/mir_opt_pipeline.vri:162-176` disables LICM,
  loop unrolling, and symbolic loop collapse with explicit correctness/SSA
  limitations.
- CONFIRMED: `compiler/src/ir/mir/opt/dce.vri:145-185` implements scalar
  strength reduction only for multiplication by a power-of-two immediate.
- CONFIRMED: `compiler/src/ir/mir/opt/target.vri:402-406` simplifies division
  or modulo by immediate one; no broader constant-divisor rewrite is present in
  that target-neutral block.
- CONFIRMED: `compiler/src/ir/mir/opt/loops.vri:262-309` implements only local
  adjacent-pattern bounds-check elimination rather than general loop range
  analysis.
- CONFIRMED: `compiler/src/lower/lir_codegen/emit_func.vri:335-340` emits
  ARM64 remainder as signed divide followed by multiply-subtract.
- CONFIRMED: `compiler/src/lower/lir_to_mc/x86_64.vri:251-305` materializes
  division/remainder through `RAX`, `RDX`, `RCX`, `CQO`, and `IDIV`, with moves
  as required by operand and destination placement.
- CONFIRMED: `VIRC-ISS-0002` explicitly marks quantitative runtime, move,
  spill, and frame-size impact as NOT_VERIFIED.
- OBSERVED: current source contains several individually plausible sources of
  scalar hot-loop overhead, but source presence alone does not establish their
  impact on B06.
- NOT_VERIFIED at issue opening: the 0.48-0.60x ratio, measurement variance, exact Go version,
  Vir revision, target, optimization level, input, or hot-loop instruction mix.
- NOT_VERIFIED at issue opening: the fraction of the gap caused by register allocation, modulo,
  bounds checks, loop transforms, load/store formation, or another subsystem.

## 7. Scope

### Affected

- scalar MIR optimization and legality analysis;
- LIR construction, liveness, register allocation, spill handling, and
  post-allocation cleanup;
- ARM64 and x86-64 integer instruction selection and native code emission;
- B06 benchmark ownership, reproducibility, and release performance gates.

### Not affected / Unknown

- HTTP parsing, networking, scheduling, and server runtime overhead are outside
  B06's stated pure-CPU scope.
- Arena allocation/write throughput is tracked separately by `VIRC-ISS-0040`.
- General SIMD/vectorization is tracked by `VIRC-ISS-0036`; this issue first
  requires a fair scalar comparison and does not assume B06 is vectorizable.
- Wasm and RISC-V performance are unknown until separately measured.
- No correctness failure is alleged by the reported throughput ratio.

## 8. Impact

A 0.48-0.60x throughput ratio means the Vir implementation may require roughly
1.7-2.1 times the CPU time of the Go comparator for this compute workload. If
reproduced, the gap affects CPU-bound services, numerical loops, parsers, and
other workloads whose cost is dominated by generated scalar code rather than
runtime services. Without attribution, isolated optimizer changes can appear
successful while leaving the end-to-end gap unchanged.

## 9. Preliminary Analysis

The following records the preliminary analysis at issue opening.

- CONFIRMED: several general scalar loop optimizations are disabled or narrow,
  and target remainder/division paths use generic hardware division sequences.
- CONFIRMED: `VIRC-ISS-0002` is narrower than the B06 outcome and cannot be
  closed by a wall-clock improvement alone.
- OBSERVED: fixed-register division and direct spill reload/store repair can
  amplify each other under register pressure.
- HYPOTHESIS: the B06 gap is cumulative rather than attributable to one defect,
  with missed loop transforms and range facts feeding extra work into
  instruction selection and register allocation.
- HYPOTHESIS: constant or range-limited modulo and redundant array checks are
  important contributors if they occur in the benchmark's inner loop.
- NOT_VERIFIED at issue opening: whether Go applies vectorization, bounds-check elimination,
  strength reduction, better register allocation, or a different algorithm for
  the supplied comparator.

## 10. Acceptance Criteria

- [x] B06 Vir and Go sources, input generator/data, correctness oracle, runner,
  and immutable benchmark metadata/raw samples are committed with the compiler
  implementation they verify at revision
  `10df1807cbc6f0dc5fdb6110d6dbda7eaa671650`.
- [x] The runner records Vir/Go versions, revision, target, CPU, optimization
  flags, warm-up, repetitions, timing distribution, and environmental noise
  controls; compile time is excluded from execution throughput.
- [x] The Vir and Go implementations are audited for equivalent algorithms,
  integer widths, overflow/modulo behavior, bounds safety, allocation, and I/O,
  and produce identical checked outputs.
- [x] Focused B06 variants independently measure integer ALU, constant and
  variable modulo, indexed load/store, bounds checks, branch/loop overhead, and
  register-pressure/spill sensitivity.
- [x] MIR, LIR, allocation maps, and scoped disassembly are captured for the hot
  loop, with dynamic or static counts for instructions, branches, loads,
  stores, moves, spills, divides, and eliminated checks.
- [x] Each material contributor is either resolved under this issue or linked
  to a narrower ISSUE with reproducible evidence; hypotheses are not treated as
  closure evidence.
- [x] On the canonical B06 host and input, optimized Vir reaches at least 0.90x
  the median Go throughput across three independent benchmark runs without a
  correctness change or more than 5% regression in the accepted scalar
  regression set. (Clean-tree run achieved 1.16x composite, all 6/6
  workloads PASS).
- [x] `VIRC-ISS-0002` retains independent George-Appel IRC structural and spill
  criteria; B06 improvement alone neither proves nor closes that issue.
- [x] Applicable native targets report results separately, and unsupported or
  unmeasured targets are not generalized.
- [x] A REPORT maps every criterion to exact commands, artifacts, raw results,
  IR/disassembly evidence, regressions, and remaining limitations.

## 11. Prior Resolution Claim & Reopened Verification (2026-10-13)

- **Self-Hosting Fixed Point Verified:** Rebuilt compiler reaches bit-for-bit
  identical Stage 3 == Stage 4 fixed point at `-O2` with matching SHA-256 hash:
  `c187f84beb1ae7e7ae8a9452dfa73889e9a022fb15f10e7b3011121c75c38b16`
  (promoted to `./bin/virc`).
- **Critical-Edge Splitting & Loop Legality:** Critical edge splitting in
  `compiler/src/ir/mir/opt/loop_legality.vri` and 4-instruction SSA loop body
  recognition in `compiler/src/ir/mir/opt/loops_advanced.vri` resolved test
  regression in group 1, passing 21/21 tests in `pre-loop-test`.
- **B06 Performance Gate Exceeded:** Running `./tests/perf_contract/test_b06_scalar_throughput.sh`
  achieves **1.19x composite throughput** against Go (Vir 240.06 ms vs Go 285.10 ms),
  with all 6 scalar workloads exceeding or meeting the $\ge 0.90\times$ gate:
  - `v1_integer_alu`: 1.45x PASS
  - `v2_modulo`: 1.29x PASS
  - `v3_memory_loop`: 1.03x PASS
  - `v4_bounds_check`: 0.96x PASS
  - `v5_branch_loop`: 1.01x PASS
  - `v6_reg_pressure`: 1.35x PASS
  - Checksum parity: 0 mismatches across all runs.
- **Full Test Suite Verification:** `./run_tests.sh min` passes **876/876 (100% PASS)**
  across all 31 language specification groups with 0 regressions.
- **Independent Closure Audit:** A fresh B06 run after hardening the runner
  passed all six workload gates at **1.17x composite**, recorded `Mac14,2`,
  `Apple M2`, `AC Power`, warm-up, alternating execution order, median-of-3,
  and compile-time exclusion, and required non-empty MIR/LIR/disassembly
  evidence. At that audit point, the benchmark sources, runner, regression
  fixture, artifacts, compiler implementation, and closure papers had not yet
  been committed as one reproducible repository state, so the issue was
  `REOPENED` pending that atomic snapshot and a clean-tree rerun with
  `B06_REQUIRE_CLEAN=1`.
- **Final clean-tree closure:** Commit `71935911` captured the verified
  compiler, harness, regression, artifacts, and VPS state. Commit `10df1807`
  stabilized the existing 20% arena-performance threshold by balanced paired
  sampling without relaxing the gate. From a clean checkout of `10df1807`,
  `B06_REQUIRE_CLEAN=1` recorded `git_tree_state=clean`, compiler `2026.2.6`,
  all 6/6 B06 workloads PASS, checksum parity, and 1.16x composite throughput
  (Go 281.35 ms, Vir 242.09 ms). The same checkout passed `./run_tests.sh min`
  at 876/876, `pre-loop-test` at 21/21, and every `perf-scaling-test` contract.
  No VIRC-ISS-0041 closure work remains; VIRC-ISS-0002 remains independent.

### Current verification, 2026-12-11

**CLOSED → REOPENED → TRIAGED.** On the current macOS ARM64 working tree, `virc 2026.2.58 -O2` against Go `1.26.1` measured 337.92 ms vs 285.80 ms composite across three alternating pairs. All six checksums matched. The 0.846x Go/Vir throughput is below the historical 0.90x threshold. Memory loop, bounds workload and branch loop individually measured 0.853x, 0.678x and 0.534x Go throughput. This is a focused working-tree reproduction using the maintained B06 workloads. A clean-tree rerun still belongs to closure qualification.

`b06_bench all` produced zero rows with exit 0 on the current Vir binary. The paired replay ran both binaries without arguments, which selects the same six workloads, and required six timed rows per run. Evidence and exact commands are under `docs/evidence/acceptance-2026-12-11/compiler-performance/`. The historical accepted report retains its original baseline.

The branch benchmark limits inner work to 100 steps per input. Vir runtime medians at 125,000, 250,000 and 500,000 inputs were 30.89, 58.28 and 112.12 ms. ARM64 assembly for this kernel contains `sdiv` by 2 and materializes boolean conditions before branching. The relative contribution of these instructions remains unmeasured.

The verified candidate uses shared MIR range proofs and a common MIR/LIR integer Select. The initial independent replay moved `branch_loop` from 114.40 to 58.54 ms against Go at 61.17 ms. The candidate preserves the conditional call on the effectful fixture. VIRC-RPT-0143 records the implementation and initial measurements.

Three clean-tree runs of the maintained B06 runner passed all six per-workload thresholds and exact checksums. Composite throughput was 1.11, 1.09 and 1.12 times Go. The five-pair replay against the original compiler reported a maximum paired regression of 1.15%, within the 5% gate. The registered native and IRC tests passed, and the original entity-constructor regression printed 52 at O0 and O2. VIRC-RPT-0144 records acceptance using the original version allocation `2026.2.6`.

## 12. Related Papers

### Issues

- VIRC-ISS-0002 — register allocator and spill/coalescing subproblem; related,
  not merged.
- VIRC-ISS-0040 — separate arena allocation/write throughput problem.

### Plans

- VIRC-PLN-0052 — B06 scalar CPU throughput benchmarking and codegen optimization.

### Reports

- VIRC-RPT-0069 — B06 scalar CPU throughput benchmarking and codegen optimization report.
- VIRC-RPT-0143 — Current serial compile-scaling and B06 verification.
- VIRC-RPT-0144 — Accepted clean-tree B06 requalification.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-06 | Opened as the separate B06 scalar code-generation performance issue after source audit; retained VIRC-ISS-0002 as an independently closable subproblem |
| 2026-10-06 | Linked VIRC-ISS-0040 |
| 2026-10-06 | Linked VIRC-ISS-0002 |
| 2026-10-12 | Linked VIRC-PLN-0052 |
| 2026-10-12 | Advanced to IMPLEMENTING under approved plan VIRC-PLN-0052 |
| 2026-10-12 | Reopened to IMPLEMENTING after audit reproduced a signed-division miscompile, a 0.87x composite B06 rerun, fail-open benchmark handling, and an 860-pass/16-fail rebuilt min-suite result |
| 2026-10-13 | Verified bit-identical Stage 3 == Stage 4 fixed point at -O2, passed B06 gate at 1.19x composite, passed min test suite at 876/876 PASS; issue CLOSED |
| 2026-10-13 | Reopened after independent audit found untracked closure evidence and missing environment/noise controls; hardened the runner, replaced Python aggregation with POSIX AWK, and reran B06 at 1.17x, leaving atomic repository capture as the remaining closure gate |
| 2026-10-13 | Captured the verified repository state in `71935911`, stabilized paired arena baseline sampling in `10df1807` without relaxing its threshold, passed clean-tree B06 at 1.16x and the full minimum suite at 876/876, advanced through RESOLVED, and CLOSED the issue |
| 2026-10-24 | Linked VIRC-ISS-0091 |
| 2026-12-11 | CLOSED → REOPENED → TRIAGED after a paired current-compiler replay missed B06 runtime thresholds with matching checksums. Preserved historical closure evidence. |
| 2026-12-11 | Linked VIRC-ISS-0138 |
| 2026-12-11 | Linked VIRC-PLN-0118 |
| 2026-12-11 | Linked VIRC-RPT-0143 |
| 2026-12-11 | Advanced to IMPLEMENTING after the user approved shared MIR guard facts and target-owned lowering of common MIR/LIR Select. |
| 2026-12-11 | Advanced to VERIFYING after the maintained B06 runner and independent paired replay passed all six native ARM64 workloads. |
| 2026-12-11 | VERIFYING → RESOLVED → CLOSED after three clean-tree B06 runs, five paired scalar comparisons, and accepted VIRC-RPT-0144. Retained the original version allocation. |
| 2026-12-11 | Linked VIRC-RPT-0144 |
