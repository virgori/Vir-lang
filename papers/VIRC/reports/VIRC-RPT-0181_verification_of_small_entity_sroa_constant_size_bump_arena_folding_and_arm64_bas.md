---
id: "VIRC-RPT-0181"
type: "REPORT"
domain: "VIRC"
title: "Verification of Small Entity SROA, Constant-Size Bump-Arena Folding, and ARM64 [base, #imm] Addressing"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "opt/sroa"
  - "opt/inlining"
  - "lower/lir_to_mc"
  - "main/driver/pipeline"
related:
  issues:
    - "VIRC-ISS-0172"
  plans:
    - "VIRC-PLN-0151"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "sroa"
  - "entity"
  - "arena"
  - "arm64"
  - "codegen"
  - "performance"
---

# VIRC-RPT-0181 — Verification of Small Entity SROA, Constant-Size Bump-Arena Folding, and ARM64 [base, #imm] Addressing

## 1. Executive Summary

All four acceptance criteria for `VIRC-ISS-0172` are verified and passed on `virc 2026.2.94` (Apple M2, `macos-arm64`). Constant-size bump-arena allocations fold `total_sz = ((N + 31) >> 4) << 4` at compile time with zero runtime size/alignment checks; ARM64 peephole folds `[base, #imm]` addressing for both GPR (`x*`) and FP (`d*`) loads/stores; small non-escaping `entity` temporaries across inlined helpers (including 2-level `Vec3` / `hitSphere` helpers in both `-S` and parallel `-o` pipelines) are scalarized by MIR SROA into registers; 3-stage self-host bootstrap is bit-exact (`8,769,436` bytes), `./run_tests.sh 6` passes `49/49 (100%)`, `benchmarks/suite/vm/vm.vri` is bit-exact (`1679159690`) across `-O0..-O3`, and the `1024×1024` `entity Vec3` Raytracer accelerates from `76.87 ms` (`5.92×` vs C++) to **`22.69 ms` median (`22.50 ms` min, `3.39×` speedup, `1.74×` vs C++)**.

## 2. Source Issues

- `VIRC-ISS-0172` — Small entity SROA across inlined calls, constant-size bump-arena fastpath folding, and ARM64 base-immediate field addressing.

## 3. Source Plans

- `VIRC-PLN-0151` — Implementation plan for `VIRC-ISS-0172`.

## 4. Implementation Summary

1. **Constant-size bump-arena fastpath folding (`intrinsics_builtin.vri`)**: Peeks immediately preceding unshifted `ARM64_MOVZ(x0/x1, const_sz)`, computes `total_sz = ((const_sz + 31) shr 4) shl 4` at compile time, drops the 8 runtime zero/negative/alignment instructions, emits `ARM64_ADD_IMM` for `total_sz <= 4095`, and hoists `movz x0, #const_sz` into the cold slow-path label.
2. **Shifted 1-instruction `ARM64_MOVZ` for sparse 64-bit constants (`helpers.vri`, `mc_encoder_arm64/inst.vri`, `mc_printer/inst_arm64.vri`)**: Skips zero 16-bit chunks in `emit_arm64_movz_imm64` (reducing 4-instruction `f64` constants such as `0.5`, `1.0`, `-1.0`, `-1.5`, `255.0` to 1 `movz x, #imm, lsl #48`).
3. **ARM64 `[base, #imm]` and adjacent `[base, idx, lsl #3]` folding (`peephole.vri`)**: Added Pattern 5h (`arm64_peep_fold_base_imm_addr`, before `arm64_peep_fold_fp_mem`) to fold `add x_tmp, x_base, #imm` and `movz #off; add x_tmp, x_base, x_off` into single-instruction `ldr/str [x_base, #imm]` for GPR and FP registers, plus adjacent in-place `add rd, rd, r_lsl; ldr/str` folding in Pattern 5c. Hardened `arm64_peep_reg_dead_depth` to preserve ABI argument/return registers (`x0..x8`/`x16`) across `BL`/`BLR`/`SVC`/`RET`.
4. **Multi-block / entity-helper inlining & parallel inline pool (`inlining.vri`, `step_parallel_worklist.vri`, `step_parallel.vri`)**: Allowed `MIR_INTR_BUILTIN` alloc/mem builtins (`region == 0`) and pure hardware math calls (`sqrt`, `fabs`) in inlineable helpers; fixed multi-block PHI retargeting via typed `mir_inline_phi_append` and forward-ordered cloned blocks (`non-Return -> Return -> cont_b`); added 2-level inline + CFG cleanup + SROA preparation in `vircParallelPrepareInlinePool` with `vircParallelFuncHasF64` gating for `PureReturn`-PHI helpers.
5. **Post-inlining Entity SROA & `f64` constant folding (`sroa.vri`, `constfold.vri`, `mir_opt_pipeline.vri`)**: Added `mir_opt_sroa_entities` inside an `arena:` block (in-place `MirInstr` mutation via `mir_sroa_set_nop`/`mir_sroa_set_move`) to scalarize non-escaping constant-size (`8..128` B, 8-byte aligned) entities with multi-hop `Move`/`Add` alias tracking; added IEEE-754 `f64` binary constant folding and a post-SROA 6-iteration convergence loop.
6. **Verifier & FP regalloc hardening (`verifier.vri`, `fp_alloc.vri`)**: Made `MIR_MEM_RESET -> MIR_MEM_MARK` matching block-index order independent; fixed `lirFpHoistLoopConstants` to reject diamond merge blocks with side entries and sorted FP vregs by descending use count so hot loop values win callee-saved `d8..d15`.

## 5. Changes by Component

### `compiler/src/lower/lir_to_mc/arm64/intrinsics_builtin.vri`

- change: Constant-size bump-arena fastpath folding (`bid == 3 || 49 || 50`).
- reason: Eliminate 8 dead runtime size/rounding checks on compile-time constant entity/alloc sizes.
- impact: `_vecSub` and all constant-size entity constructors emit `add x17, x20, #48` directly with zero `cmp #0`/`lsr`/`lsl`.

### `compiler/src/lower/lir_to_mc/arm64/peephole.vri`, `helpers.vri`, `mc_encoder_arm64/inst.vri`, `mc_printer/inst_arm64.vri`

- change: Added Pattern 5h `[base, #imm]` folding, Pattern 5c in-place scaled folding, shifted `ARM64_MOVZ`, and ABI-safe liveness checks.
- reason: Eliminate separate `add` address materialization before entity/struct field loads and stores and shrink 64-bit FP constant materialization.
- impact: `_vecDot` and `_vecSub` emit direct `[x0, #8]` / `[x0, #16]` FP memory ops; `f64` constants like `1.0` emit 1 `movz ..., lsl #48`.

### `compiler/src/ir/mir/opt/inlining.vri`, `sroa.vri`, `constfold.vri`, `verifier.vri`, `mir_opt_pipeline.vri`, `ir/lir/regalloc/fp_alloc.vri`

- change: Enabled entity-helper and pure-math (`sqrt`/`fabs`) inlining, added `mir_opt_sroa_entities`, IEEE-754 `f64` constant folding, block-order-independent arena mark/reset verification, and safe FP loop-constant hoisting.
- reason: Scalarize temporary `entity` values across inlined call boundaries into registers without breaking self-host memory/SSA contracts.
- impact: Eliminates all `bl _vec*` / `bl _hitSphere` calls and temporary `Vec3` heap/arena allocations in the Raytracer pixel loop.

### `compiler/src/main/driver/pipeline/step_parallel.vri`, `step_parallel_worklist.vri`, `config.vri`

- change: Added `vircParallelPrepareInlinePool` (SSA + 2-level inline/CFG cleanup/SROA + `f64` PureReturn-PHI gating) and bumped `virc` to `2026.2.94`.
- reason: Ensure the default ARM64 `-o` parallel pipeline matches whole-program `-S` inlining and SROA quality without regressing integer self-host compile speed.
- impact: Binary `-o` Raytracer reaches `22.69 ms` median (`3.39×` speedup) while self-host compile time remains fast (~3.25s frontend, ~14s per bootstrap stage).

### `tests/strict_v2/arm64_entity_sroa_bump_fold_imm_addr_e2e.vri`, `run_tests.sh`

- change: Added end-to-end regression test covering non-escaping entity SROA, escaping entity preservation, constant-size bump-arena folding, and `[base, #imm]` field addressing, registered in Group 6.
- reason: Permanently guard correctness and codegen invariants under `./run_tests.sh 6`.
- impact: Group 6 expands to `49/49 PASS`.

## 6. Deviations from Plan

- **Added shifted `ARM64_MOVZ` encoding & FP loop-constant hoisting fix**: While verifying `hitSphere` inlining, `lirFpHoistLoopConstants` misclassified a diamond merge block as a loop and unshifted 4-instruction `f64` constant materialization inflated the hot pixel loop. Both were fixed cleanly within `VIRC-ISS-0172`.
- **Parallel pipeline (`-o`) 2-level inline pool**: Added `vircParallelPrepareInlinePool` so `-o` binaries receive the same 2-level `Vec3` / `hitSphere` inlining + SROA as `-S` assembly without expanding integer compiler loops.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage bit-exact self-host bootstrap (`-O2 -j 4`) | PASS | `./bin/virc_s2 == ./bin/virc_s3` (`8,769,436` bytes, `BIT_EXACT_BOOTSTRAP_OK`), `virc 2026.2.94` |
| `./run_tests.sh 6` (incl. `arm64_entity_sroa_bump_fold_imm_addr_e2e.vri`) | PASS | `49/49 PASS (100%)` |
| `raytrace.vri` correctness (`-O0, -O1, -O2, -O3`) | PASS | Bit-exact `652620 \| 99516626` at all 4 opt levels |
| `benchmarks/suite/vm/vm.vri` correctness (`-O0, -O1, -O2, -O3`) | PASS | Bit-exact `1679159690` at all 4 opt levels |
| Raytracer `1024×1024` benchmark (Apple M2, 1 warmup + 7 interleaved runs) | PASS | Vir `-O3` **`22.69 ms` median (`22.50 ms` min)** vs `76.87 ms` baseline (**`3.39×` speedup**, target `>= 3×`); vs C++ `13.04 ms` (`1.74×`, down from `5.92×`) |
| Bytecode VM benchmark (`benchmarks/suite/vm/vm.vri`, 1 warmup + 7 interleaved runs) | PASS | Vir `-O3` **`195.66 ms` median (`194.39 ms` min)** vs `197.41 ms` baseline (`1.76×` vs C++ `111.22 ms`) |
| Assembly inspection (`-O3 -S` & `objdump -d`) | PASS | `_main`: `0` `bl _hitSphere`, `0` `bl _vec*`; `_vecSub`: `0` `cmp #0`/`lsr`, folded `add #48`; `_vecNorm`/`_hitSphere` direct `ldr/str d*, [x*, #8/#16]` |

### Regression

- Full Group 6 suite (`49/49 PASS`), bit-exact 3-stage self-host bootstrap (`8,769,436` bytes), and JumpTable VM regression check (`1679159690` across `-O0..-O3`) all passed with zero regressions.

### Conformance

- Memory safety preserved: escaping entities (returned from non-inlined functions or stored into outer structures) remain arena/heap allocated; `MIR_MEM_MARK`/`MIR_MEM_RESET` verifier stays strict on dominance and active-state dataflow.

## 8. Acceptance Criteria

- [x] Compile-time constant-size `alloc(N)` / `entity` allocations emit a constant-folded bump-arena fastpath with zero runtime `cmp #0` / `lsr #4` / `lsl #4` guards.
- [x] ARM64 peephole folds `add x_tmp, x_base, #imm` + `ldr/str [x_tmp]` into `ldr/str [x_base, #imm]` for both `x*` and `d*` registers (verified on `_vecDot` / `_vecSub` / `_vecNorm` offsets `#8`, `#16`).
- [x] Small non-escaping `entity` temporaries created by inlined leaf helpers (such as `Vec3` in Raytracer) are scalarized by SROA without arena allocation or field memory round-trips.
- [x] Registered correctness and performance regression tests pass under `./run_tests.sh`, 3-stage self-host bootstrap stays bit-exact, and Raytracer (`1024×1024`) improves by `>= 3×` over the `76.87 ms` `virc 2026.2.89` baseline on Apple M2 (`3.39×`: `76.87 ms -> 22.69 ms`).

## 9. Known Limitations

- `x86_64` and `riscv64` backends do not yet share ARM64 Pattern 5h `[base, #imm]` folding (`NOT_VERIFIED` on non-ARM64 targets).
- `mc_printer` still prints register `31` in `fmov d, xzr` as `sp` in `-S` text output (binary encoding in `mc_encoder_arm64` is unaffected and executes `xzr` correctly).
- Conditional `if hitIdx == 1..3` entity merges with PHI-carried pointers still keep their arena allocation (only straight-line single-owner non-escaping entities are scalarized by `mir_opt_sroa_entities`).

## 10. Remaining Work

- None for `VIRC-ISS-0172`. Next open item in the performance batch is `VIRC-ISS-0173` (multi-load `f64` stencil auto-vectorization & 2D tiling).

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0172` — Small entity SROA across inlined calls, constant-size bump-arena fastpath folding, and ARM64 base-immediate field addressing.
- `VIRC-PLN-0151` — Implementation plan for `VIRC-ISS-0172`.
- `VIRC-ISS-0169` — Remaining scalar `f64` GPR round-trip elimination.
- `VIRC-ISS-0170` — Multi-block and `f64`-returning leaf function inlining.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report accepted (`READY_FOR_CLOSE`) on `virc 2026.2.94` (`3.39×` Raytracer speedup, `49/49` Group 6 PASS, bit-exact 3-stage bootstrap). |
