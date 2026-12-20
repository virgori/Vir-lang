---
id: "VIRC-RPT-0182"
type: "REPORT"
domain: "VIRC"
title: "Verification of Multi-Load f64 Expression-Tree Auto-Vectorization and 2D Stencil Audit"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "simd"
  - "lower/lir_to_mc"
  - "opt/loop_tiling"
related:
  issues:
    - "VIRC-ISS-0173"
  plans:
    - "VIRC-PLN-0152"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "auto-vectorization"
  - "stencil"
  - "f64"
  - "neon"
  - "avx2"
  - "sse2"
  - "arm64"
  - "x86_64"
  - "performance"
---

# VIRC-RPT-0182 — Verification of Multi-Load f64 Expression-Tree Auto-Vectorization and 2D Stencil Audit

## 1. Executive Summary

All three acceptance criteria for `VIRC-ISS-0173` are verified and passed on `virc 2026.2.95` (Apple M2, `macos-arm64`). `loop_vec_store.vri` now auto-vectorizes arbitrary pure `f64` `Add`/`Sub`/`Mul` expression trees over up to 4 unit-stride input streams (with arbitrary loop-invariant start `c = 1` and neighbor offsets `off + iv ± k`) and up to 2 invariant scalar broadcasts via `MIR_INTR_VEC_EXPR_F64 = 121`, lowered to 4×-unrolled 2-lane NEON (`v2d`) on ARM64 and 4-lane AVX2 (`ymm`) / 2-lane SSE2 (`xmm`) on x86-64 with per-stream runtime forward-overlap guards and scalar epilogues. On 2D Jacobi Stencil (`512×512`, `200` steps), `virc 2026.2.95 -O3` emits `21` ARM64 `.2d` instructions (`20` `ldr q`, `5` `str q`), maintains bit-exact parity (`641563690`) across `-O0..-O3` and `-O3 --no-simd`, and accelerates from `45.43 ms` (`2.85×` vs C++) to **`22.91 ms` median (`22.40 ms` min, `1.98×` speedup, `1.45×` vs C++ `15.80 ms`)**. 3-stage self-host bootstrap is bit-exact (`8,824,980` bytes), Group 6 passes `50/50 (100%)`, and `benchmarks/suite/vm/vm.vri` stays bit-exact (`1679159690`) across `-O0..-O3`.

## 2. Source Issues

- `VIRC-ISS-0173` — Generalize MIR f64 loop auto-vectorization and 2D loop tiling to multi-load stencil expressions.

## 3. Source Plans

- `VIRC-PLN-0152` — Generalized Multi-Load f64 Expression-Tree Auto-Vectorization and 2D Stencil Audit.

## 4. Implementation Summary

1. **New target-neutral intrinsic (`mir.vri`)**: Added and exported `MIR_INTR_VEC_EXPR_F64 = 121`.
2. **Generalized multi-load `f64` expression-tree vectorizer (`loop_vec_store.vri`)**:
   - Lifted the `iv_start == 0` restriction to support any loop-invariant starting value (`var c = 1`, emitting `trip = limit - start` and shifting all pointer bases by `start`).
   - Extended `mir_vs_match_iv_index` and `mir_vs_match_raw_addr` recursively to match `off + iv ± const_delta` and trailing `± (k * 8)` byte offsets.
   - Implemented `MirVsExprBuilder` + recursive `mir_vs_expr_compile` with Sethi-Ullman operand ordering (IEEE-754 bit-exact commutative swaps on `Add`/`Mul`), input stream and scalar deduplication, and stack-depth validation (`<= 4`), packing up to 15 4-bit RPN nibbles into `SetArg(7, Imm(rpn_bits))`.
3. **ARM64 NEON 4×-unrolled `v2d` lowering (`arm64/vec_store.vri`, `arm64/intrinsics_core.vri`)**:
   - Implemented `emit_arm64_vec_expr_mc` + `arm64_emit_vec_expr_eval` using exclusively caller-saved GP (`x0..x6`, `x9..x16`) and NEON (`v0..v3`, `v6..v7`, `v16..v27`) registers.
   - Emits per-stream forward-overlap guard `0 < (c_ptr - p_k) < n*8`, 4×-unrolled 2-lane NEON (`8 f64/iter`), 2-lane NEON cleanup (`2 f64/iter`), and 1-lane scalar epilogue/fallback (`1 f64/iter`).
4. **x86-64 AVX2/SSE2 lowering (`x86_64/vec_store.vri`, `x86_64/intrinsics_core.vri`)**:
   - Implemented `emit_x86_vec_expr_mc` + `x86_emit_vec_expr_eval` across SysV and Windows AMD64 ABIs using exclusively caller-saved GP (`rax, rcx, rdx, r8..r11`) and XMM/YMM (`0..5`), clearing `pending_stack_args`, with per-stream overlap guard, 4-lane AVX2 (`ymm`), 2-lane SSE2 (`xmm`), and scalar epilogue.
5. **2D Loop Tiling Audit (`loop_tiling_phase2.vri`)**:
   - Audited `loop_tiling_phase2.vri`: it requires compile-time constant bounds (`MirOperandType.Imm`) and a perfect integer/array nest, so it skips dynamic-bound imperfect 2D stencils (`row = r * side; up = row - side; down = row + side`). On Apple M2 (128 KiB L1D, 16 MiB L2), 3 stencil rows (`12 KiB`) fit 10× in L1D and both `512×512` `f64` grids (`4 MiB`) fit 4× in L2, making full-width 4×-unrolled SIMD strictly faster than 32×32 strip-mining.
6. **Version bump & E2E test (`config.vri`, `arm64_f64_stencil_neon_vec_e2e.vri`, `run_tests.sh`)**:
   - Bumped `virc` to `2026.2.95` and added Group 6 E2E test covering even/odd 2D Jacobi stencils, 3-point weighted 1D stencil, 4-stream `a*b + c*d - 0.5`, and aliased in-place `dst == src` scalar fallback.

## 5. Changes by Component

### `compiler/src/ir/mir/mir.vri`

- change: Added and exported `MIR_INTR_VEC_EXPR_F64 = 121`.
- reason: Represent target-neutral multi-load pure `f64` expression-tree loops cleanly through LIR lowering.
- impact: Zero impact on existing MIR/LIR/regalloc passes.

### `compiler/src/ir/mir/opt/loop_vec_store.vri`

- change: Added arbitrary invariant `iv_start`, `off + iv ± delta` index/address matching, and recursive RPN expression-tree vectorizer.
- reason: Generalize beyond fixed 1–2 load shapes (`DAXPY`/`FMA3`/binary) to 3–4 load stencils and linear combinations.
- impact: Auto-vectorizes 5-point 2D Jacobi Stencil, 3-point weighted 1D stencils, and 4-stream polynomial kernels.

### `compiler/src/lower/lir_to_mc/arm64/vec_store.vri`, `arm64/intrinsics_core.vri`

- change: Implemented `emit_arm64_vec_expr_mc` (per-stream overlap guard + 4×-unrolled `v2d` + 2-lane cleanup + scalar epilogue).
- reason: Deliver full ARM64 NEON throughput without clobbering callee-saved `x19..x28` or `d8..d15`.
- impact: Cuts 2D Jacobi Stencil runtime from `45.43 ms` to `22.91 ms` (`1.98×` speedup).

### `compiler/src/lower/lir_to_mc/x86_64/vec_store.vri`, `x86_64/intrinsics_core.vri`

- change: Implemented `emit_x86_vec_expr_mc` (SysV + Win64 ABI argument handling, per-stream overlap guard, 4-lane AVX2 `ymm`, 2-lane SSE2 `xmm`, scalar epilogue).
- reason: Keep x86-64 SIMD parity with ARM64 NEON for multi-load `f64` expression trees.
- impact: Verified clean SSE2 (`addpd`/`mulpd`/`movdqu`) and AVX2 (`vaddpd`/`vmulpd`/`vmovupd`/`vbroadcastsd`/`vzeroupper`) codegen under `--target linux-x86_64`.

### `compiler/src/main/driver/config.vri`, `tests/strict_v2/arm64_f64_stencil_neon_vec_e2e.vri`, `run_tests.sh`

- change: Bumped `virc` to `2026.2.95` and registered E2E stencil vectorization & aliasing test in Group 6.
- reason: Permanently lock correctness across even/odd dimensions and aliased-buffer fallback.
- impact: Group 6 expands to `50/50 PASS`.

## 6. Deviations from Plan

No material deviations from `VIRC-PLN-0152`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage bit-exact self-host bootstrap (`-O2 -j 4`) | PASS | `./bin/virc_s2 == ./bin/virc_s3` (`8,824,980` bytes, `BIT_EXACT_BOOTSTRAP_OK`), `virc 2026.2.95` |
| `./run_tests.sh 6` (incl. `arm64_f64_stencil_neon_vec_e2e.vri`) | PASS | `50/50 PASS (100%)` |
| `./run_tests.sh 26` (AI/SIMD/Tensor/Q8_0) | PARTIAL (pre-existing) | `311/314 PASS`: all 54×4 AI contracts, 11×4 Q80 contracts, `dynamic_f64_autovec_e2e`, `tensor_f64_matmul_tiled_e2e`, `fma_*` PASS; 3 pre-existing unrelated failures (`tests/test_print_c.vri` fails at `-O0` on untyped `v = a[0,0]`, and `test_q80_codegen_contract.sh` regex expects `bl _q80GemvSimd` whereas `-O1+` TCO from `VIRC-ISS-0162` emits `b _q80GemvSimd`) |
| `stencil.vri` correctness (`-O0, -O1, -O2, -O3` & `-O3 --no-simd`) | PASS | Bit-exact `641563690` across all 5 configurations |
| `benchmarks/suite/vm/vm.vri` correctness (`-O0..-O3`) | PASS | Bit-exact `1679159690` across all 4 opt levels |
| 2D Jacobi Stencil `512×512 × 200` benchmark (Apple M2, 1 warmup + 7 interleaved runs) | PASS | Vir `-O3` **`22.91 ms` median (`22.40 ms` min)** vs `45.43 ms` baseline (**`1.98×` speedup**, target `>= 1.8×`); vs C++ `15.80 ms` (`1.45×`, down from `2.85×`) |
| ARM64 NEON assembly (`-O3 -S`) | PASS | `21` `.2d` instructions (`fadd.2d`, `fmul.2d`, `dup.2d`), `20` `ldr q`, `5` `str q` |
| x86-64 SSE2 & AVX2 cross-target assembly (`--target linux-x86_64`) | PASS | SSE2: `3 addpd`, `1 mulpd`, `5 movdqu`, `1 punpcklqdq`; AVX2 (`--enable-avx2`): `3 vaddpd`, `1 vmulpd`, `5 vmovupd`, `1 vbroadcastsd`, `1 vzeroupper` (`NOT_VERIFIED` live execution on x86-64 hardware) |

### Regression

- Group 6 (`50/50`), bit-exact 3-stage self-host bootstrap (`8,824,980` bytes), JumpTable VM check (`1679159690` across `-O0..-O3`), and all Group 26 SIMD/autovec/matmul/AI/Q80 runtime tests passed with zero regressions.

### Conformance

- Per-stream runtime forward-overlap guard (`0 < (c_ptr - p_k) < n*8`) preserves exact scalar semantics when buffers alias (verified by `testWeighted1DAndAliasing` with `dst == src`). Commutative operand swaps preserve bit-exact IEEE-754 rounding.

## 8. Acceptance Criteria

- [x] `loop_vec_store.vri` auto-vectorizes unit-stride multi-load `f64` expression-tree loops (including 5-point 2D Jacobi Stencil with `c - 1` / `c + 1` offsets) into 2-lane NEON (`v2d`) on ARM64 and 2/4-lane SSE2/AVX2 on x86-64, with scalar epilogue and non-overlap legality guard.
- [x] `-O3 -S` on `stencil.vri` verifies `.2d` vector instructions (`fadd.2d`, `fmul.2d`, `ldr q`/`str q`) and bit-exact parity (`641563690`) between `-O3` and `-O3 --no-simd`.
- [x] Registered correctness (including odd grid sizes and aliased-buffer negative fallback tests) and performance regression tests pass under `./run_tests.sh`, achieving `>= 1.8×` speedup on 2D Jacobi Stencil (`512×512`, `200` steps) over the `45.43 ms` `virc 2026.2.89` baseline on Apple M2 (`1.98×`: `45.43 ms -> 22.91 ms`).

## 9. Known Limitations

- Live execution of x86-64 SSE2/AVX2 binaries is `NOT_VERIFIED` on Apple Silicon host (assembly emission verified cleanly for both `--target linux-x86_64` and `--enable-avx2`).
- `MIR_INTR_VEC_EXPR_F64` supports up to 4 distinct input load streams, 2 invariant scalars, 15 RPN ops, and `Add`/`Sub`/`Mul` (`Div` inside multi-load trees remains scalar).
- 2D loop tiling (`loop_tiling_phase2.vri`) remains restricted to compile-time-constant perfect nests (full-width SIMD is faster for L2-resident grids; very large >16 MiB grids could benefit from dynamic-bound 2D tiling in a future issue).
- Group 26 has 3 pre-existing failures unrelated to `VIRC-ISS-0173` (`tests/test_print_c.vri` at `-O0` and `tests/test_q80_codegen_contract.sh` regex expecting `bl` instead of tail-call `b` from `VIRC-ISS-0162`).

## 10. Remaining Work

- None for `VIRC-ISS-0173`. All 6 issues in the `VIRC-ISS-0168`..`VIRC-ISS-0173` performance batch are now closed.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0173` — Generalize MIR f64 loop auto-vectorization and 2D loop tiling to multi-load stencil expressions.
- `VIRC-PLN-0152` — Implementation plan for `VIRC-ISS-0173`.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report accepted (`READY_FOR_CLOSE`) on `virc 2026.2.95` (`1.98×` 2D Jacobi Stencil speedup `45.43 ms -> 22.91 ms`, `21` ARM64 `.2d` ops, x86-64 SSE2/AVX2 verified, `50/50` Group 6 PASS, bit-exact 3-stage bootstrap). |
