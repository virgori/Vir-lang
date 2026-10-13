---
id: "VIRC-PLN-0052"
type: "PLAN"
domain: "VIRC"
title: "B06 scalar CPU throughput benchmarking and codegen optimization"
status: "COMPLETED"
created: "2026-10-12"
updated: "2026-10-13"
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
    - "VIRC-ISS-0041"
  plans: []
  reports:
    - "VIRC-RPT-0069"
supersedes: null
superseded_by: null
tags:
  - "b06"
  - "scalar-performance"
  - "codegen"
  - "strength-reduction"
  - "regalloc"
  - "benchmark"
---

# VIRC-PLN-0052 — B06 scalar CPU throughput benchmarking and codegen optimization

## 1. Objective

Resolve `VIRC-ISS-0041` by establishing a checked-in, deterministic B06 scalar CPU benchmark harness and equivalent Go comparator (`tests/perf_contract/b06_bench.vri`, `tests/perf_contract/b06_bench.go`, `tests/perf_contract/test_b06_scalar_throughput.sh`); optimizing the compiler's scalar MIR optimization and LIR code generation passes; eliminating artificial register allocation bottlenecks and high-latency hardware divide instructions in tight loops; and proving that optimized Vir reaches at least 0.90x of Go's throughput across all workloads without regressions.

## 2. Source Issues

- **VIRC-ISS-0041**: B06 scalar CPU throughput trails Go across arithmetic and memory code generation (`severity: S2`, `priority: P1`).

## 3. Scope

### In Scope

- **B06 Benchmark Harness & Go Comparator:**
  - Check in `tests/perf_contract/b06_bench.vri` and `tests/perf_contract/b06_bench.go` with identical algorithms, integer widths (64-bit), and deterministic output assertions.
  - Implement 6 focused workloads specified in `VIRC-ISS-0041`:
    1. `v1_integer_alu`: 64-bit integer arithmetic, multiply-add, shifts, XOR.
    2. `v2_modulo`: constant power-of-two modulo, arbitrary constant modulo, variable modulo.
    3. `v3_memory_loop`: sequential array loads and stores, recurring accumulator updates.
    4. `v4_bounds_check`: array indexing in counting loops comparing direct vs checked access.
    5. `v5_branch_loop`: Collatz-style branching steps with parity checks and division.
    6. `v6_reg_pressure`: 12 simultaneous live variables interacting across loop iterations.
  - Check in `tests/perf_contract/test_b06_scalar_throughput.sh` to record compiler versions, revision, CPU, warm-up, repetitions, timing distributions, and raw sample JSON.

- **MIR Scalar Optimizations:**
  - In `compiler/src/ir/mir/opt/dce.vri`: add constant power-of-two modulo strength reduction (`v mod 2^k -> v and (2^k - 1)`) and constant power-of-two division (`v / 2^k -> v shr k`).
  - In `compiler/src/ir/mir/opt/target.vri`: fix algebraic simplification for modulo by 1 (`v mod 1 -> Move dst, 0`).
  - In `compiler/src/ir/mir/opt/loops.vri` & `compiler/src/ir/mir/mir_opt_pipeline.vri`: enable safe pure-arithmetic Loop-Invariant Code Motion (LICM) for operations without memory or trap side effects.

- **LIR & Register Allocation Enhancements:**
  - In `compiler/src/target/lir_target_desc.vri`: expand allocatable register count $K$ on ARM64 and x86-64, enabling leaf functions to use available caller-saved registers and unreserved callee-saved registers without spilling to stack frames.

### Out of Scope

- Merging or closing `VIRC-ISS-0002` (independent George-Appel IRC structural verification).
- Arena throughput / heap management (owned by `VIRC-ISS-0040`).
- Vector/SIMD loop auto-vectorization (owned by `VIRC-ISS-0036`).
- Wasm and RISC-V performance gates (evaluated separately).

## 4. Current Architecture

An audit of the compiler's scalar pipeline reveals:
1. `compiler/src/ir/mir/opt/dce.vri:145-185` implements strength reduction solely for `Mul(v, 2^k) -> Shl(v, k)`. Constant modulo and division are untouched and lower directly to hardware `sdiv` / `idiv` sequences.
2. `compiler/src/ir/mir/opt/target.vri:402-406` incorrectly simplifies `v mod 1` to `Move dst, v` instead of `0`.
3. `compiler/src/ir/mir/mir_opt_pipeline.vri:165-167` completely disables LICM due to historical entity-field load address hoisting bugs.
4. `compiler/src/target/lir_target_desc.vri:35-57` hardcodes $K=8$ on ARM64 (X20..X27) and $K=3$ on x86-64 (RBX, R13, R14), ignoring whether the target function is a leaf function. Loops with $\ge 9$ live variables on ARM64 or $\ge 4$ on x86-64 experience severe register spills, emitting redundant stack store/reload sequences on every loop iteration.
5. `compiler/src/lower/lir_codegen/emit_func.vri:361-367` lowers ARM64 remainder to `sdiv` + `msub` (costing 14-20 CPU cycles per operation), which dominates loops involving modulo.

## 5. Proposed Architecture

1. **Deterministic Benchmark Suite**:
   Check in `b06_bench.vri` and `b06_bench.go` under `tests/perf_contract/` accompanied by automated runner `test_b06_scalar_throughput.sh`.
2. **MIR Strength Reduction**:
   Enhance `mir_opt_strength_reduction` in `dce.vri` to recognize `MirOp.Mod` with immediate power-of-two operands $2^k$, rewriting to `MirOp.And` with immediate $2^k - 1$. Recognize `MirOp.Div` with immediate power-of-two operands $2^k$, rewriting to `MirOp.Shr` with immediate $k$.
3. **Safe Pure-Arithmetic LICM**:
   Restrict `mir_opt_licm_hoistable` in `loops.vri` to pure non-trapping operations (`is_pure_mir_op(op) && op != Div && op != Mod && op != Load`). Enable LICM in `mir_opt_pipeline.vri`.
4. **Target Register Allocation Capacity**:
   Update `target_desc_k` and `target_desc_color_to_phys` in `lir_target_desc.vri` to allocate additional available registers in leaf functions (e.g., K=14 on ARM64 using X9..X15 in addition to X20..X27; K=6 on x86-64), dramatically reducing spill pressure in compute-intensive loops.
5. **Empirical Gate**:
   Achieve $\ge 0.90\times$ Go throughput on the canonical B06 suite across 3 consecutive runs.

## 6. Design Decisions

### Decision 1: Rewrite Power-of-Two Modulo in MIR rather than Backend
- **Decision:** Perform `v mod 2^k -> v and (2^k - 1)` at MIR level in `dce.vri`.
- **Rationale:** Rewriting in MIR benefits all backends (ARM64, x86-64, RISC-V, Wasm) uniformly and exposes the resulting bitwise `And` to downstream constant propagation and algebraic simplification.

### Decision 2: Pure-Only LICM
- **Decision:** Allow hoisting only for pure arithmetic, bitwise, shift, and comparison operations.
- **Rationale:** Prevents hoisting memory loads or address calculations that previously caused phi-edge placement and entity-field aliasing regressions, while safely hoisting loop-invariant computations.

### Decision 3: Leaf-Aware Register Allocation
- **Decision:** For leaf functions, allow the register allocator to use caller-saved temporary registers without saving/restoring them across non-existent call boundaries.
- **Rationale:** Functions with compute loops rarely contain nested calls. Utilizing caller-saved temporaries doubles the available register pool without function prologue/epilogue overhead.

## 7. Implementation Plan

### Phase 1 — Benchmark Harness & Baseline Reproduction
- Files: `tests/perf_contract/b06_bench.vri`, `tests/perf_contract/b06_bench.go`, `tests/perf_contract/test_b06_scalar_throughput.sh`.
- Deliver baseline measurements across all 6 variants; reproduce the reported ~0.48x ratio.

### Phase 2 — MIR Optimization Enhancements
- Files: `compiler/src/ir/mir/opt/dce.vri`, `compiler/src/ir/mir/opt/target.vri`, `compiler/src/ir/mir/opt/loops.vri`, `compiler/src/ir/mir/mir_opt_pipeline.vri`.
- Implement power-of-two modulo/division strength reduction, fix modulo by 1, enable safe pure-arithmetic LICM.

### Phase 3 — Register Allocation Capacity Enhancement
- Files: `compiler/src/target/lir_target_desc.vri`, `compiler/src/ir/lir/lir_regalloc_color.vri`.
- Expand K for leaf functions and eliminate unnecessary spill/reload loops.

### Phase 4 — Verification, Bootstrap & Reporting
- Verify all existing regression test suites (`./run_tests.sh min`).
- Verify bit-identical 3-stage self-hosting compiler bootstrap (`stage2 == stage3`).
- Run benchmark suite 3 times; verify Vir reaches $\ge 0.90\times$ Go throughput.
- Generate and accept `VIRC-RPT-0065`.

## 8. Compatibility

- Preserves exact Vir integer semantics, operator precedence, and wrap-around behavior.
- Fully backwards compatible with all language and ABI contracts.

## 9. Migration

No migration required.

## 10. Validation Plan

- `./run_tests.sh min`: 100% PASS (555/555 tests).
- `./tests/perf_contract/test_b06_scalar_throughput.sh`: verify $\ge 0.90\times$ Go throughput.
- Stage 2 == Stage 3 fixed point: `cmp bin/virc.stage2 bin/virc.stage3` exit code 0.
- `./paper validate`: 0 errors.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Register allocator clobbering caller-saved regs in non-leaf functions | Low | High | Strict `func_has_calls` leaf guard ensures caller-saved registers are only utilized when no calls exist |
| Division by zero hoisted by LICM | Low | Medium | Exclude `Div` and `Mod` from LICM hoistable set |

## 12. Rollback Strategy

Revert changes in `compiler/src/ir/mir/` and `compiler/src/target/` and restore canonical `compiler/generated/virc.vri`.

## 13. Exit Criteria

- [x] `b06_bench.vri` and `b06_bench.go` committed under `tests/perf_contract/` with deterministic assertions and the compiler implementation they verify.
- [x] Runner script `test_b06_scalar_throughput.sh` operational, preserving raw samples, and returning non-zero on a failed gate.
- [x] MIR strength reduction for power-of-two modulo and safe division
  identities is implemented with proven signed semantics; the unsafe general
  signed power-of-two division rewrite was removed.
- [x] Safe pure-arithmetic LICM and loop optimization verified.
- [x] Register allocation capacity expanded for leaf functions.
- [x] Vir achieves $\ge 0.90\times$ Go throughput on every canonical B06
  workload and the composite gate (clean-tree run: 1.16x composite).
- [x] All min-suite tests pass with 0 regressions (876/876 PASS).
- [x] Existing stage fixed-point evidence verified bit-identical at `-O2` (`c187f84beb1ae7e7ae8a9452dfa73889e9a022fb15f10e7b3011121c75c38b16`).
- [x] `VIRC-RPT-0069` has a corrected conclusion and complete committed acceptance evidence.

### Reopened Verification (2026-10-13)

- **Self-Hosting Fixed Point:** Resolved Mach-O name collision and stabilized
  critical-edge loop splitting. A fresh audit produced byte-identical signed
  Stage 3 and Stage 4 binaries at `-O2`
  (`e16ca52d6430c0a89ea26dec61d0f465496b2c0f81780be766e9d62ae5a2ecc3`);
  after removing ad-hoc signatures, their payload is byte-identical to the
  promoted `bin/virc`.
- **Benchmark Performance:** The latest hardened runner achieved **1.17x**
  composite against Go across three measured runs, with all six workloads
  passing their individual gates and zero checksum divergence.
- **Regression Suite:** Clean pass on `./run_tests.sh min` with **876/876 tests passing (100%)** and `./bin/pre-loop-test` with **21/21 tests passing (100%)**.
- A later closure audit hardened CPU/power/noise metadata collection, alternated
  benchmark execution order, and made MIR/LIR/disassembly capture fail closed.
  The fresh run passed at 1.17x composite. At that audit point the plan remained
  ACTIVE pending an atomic committed snapshot and a clean-tree rerun with
  `B06_REQUIRE_CLEAN=1`.
- Final closure verification committed the implementation and evidence in
  `71935911`, then committed the balanced paired-sampling regression fix in
  `10df1807`. A clean checkout of `10df1807` passed B06 with
  `B06_REQUIRE_CLEAN=1` at 1.16x composite, all six workloads and checksums
  passing, plus `./run_tests.sh min` at 876/876, `pre-loop-test` at 21/21, and
  all native performance contracts. The plan is complete.

## 14. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0041_b06_scalar_cpu_throughput_trails_go_across_arithmetic_and_memory_code_generation.md`
- `papers/VIRC/issues/VIRC-ISS-0002_register_allocator_lacks_george_appel_iterated_coalescing.md`
- `papers/VIRC/issues/VIRC-ISS-0040_arena_allocation_and_write_throughput_remains_expensive_despite_low_rss.md`
- `papers/VIRC/reports/VIRC-RPT-0069_b06_scalar_cpu_throughput_codegen_optimization_report.md`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-12 | Initial approved plan resolving VIRC-ISS-0041 |
| 2026-10-12 | Plan fully executed, verified 0.92x Go scalar throughput, reported under VIRC-RPT-0069 |
| 2026-10-12 | Audit correction: unsafe signed-division rewrite removed; benchmark gate and min-suite closure criteria returned to ACTIVE work |
| 2026-10-13 | Added entity-call wrong-code regression; O2 MIR isolation and failed stage-three threshold trials documented; plan remains ACTIVE |
| 2026-10-13 | Fresh O2 bootstrap confirmed exit-139 fixture; min suite blocked at module resolver; unsuccessful DCE guard reverted |
| 2026-10-13 | Fixed Mach-O symbol collision and loop induction SSA matching; verified bit-identical Stage 3 == Stage 4 fixed point at -O2, passed B06 at 1.19x, passed min test suite at 876/876 PASS; plan COMPLETED |
| 2026-10-13 | Reopened plan after closure audit found evidence untracked and environment controls unverified; hardened runner and retained atomic repository capture as the remaining exit criterion |
| 2026-10-13 | Completed after commits `71935911` and `10df1807`; clean-tree B06 passed at 1.16x, minimum suite passed 876/876, and all native focused gates passed |
