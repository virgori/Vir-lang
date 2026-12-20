---
id: "VIRC-PLN-0152"
type: "PLAN"
domain: "VIRC"
title: "Generalized Multi-Load f64 Expression-Tree Auto-Vectorization and 2D Stencil Audit"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0182"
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

# VIRC-PLN-0152 — Generalized Multi-Load f64 Expression-Tree Auto-Vectorization and 2D Stencil Audit

## 1. Objective

Generalize the dynamic-trip-count `f64` store-loop auto-vectorizer (`loop_vec_store.vri`) and both native SIMD backends (`arm64/vec_store.vri` and `x86_64/vec_store.vri`) from fixed 1–2 load patterns (`DAXPY`, `FMA3`, binary elementwise) to arbitrary pure `f64` arithmetic expression trees with:
1. Arbitrary loop-invariant induction-variable starting offsets (`var c = 1` / `var c = start`, not only `0`),
2. Constant neighbor offsets `off + iv ± k` (`row + c - 1`, `row + c + 1`, `up + c`, `down + c`), and
3. Up to 4 distinct unit-stride `f64` input streams and up to 2 loop-invariant `f64` scalar broadcasts combined via `Add`/`Sub`/`Mul` trees, lowered to 4×-unrolled 2-lane NEON (`v2d`) on ARM64 and 4-lane AVX2 (`ymm`) / 2-lane SSE2 (`xmm`) on x86-64 with scalar epilogue and per-stream runtime forward-overlap aliasing guards.

Additionally, audit `loop_tiling_phase2.vri` on 2D Jacobi Stencil (`512×512`) and document why full-width SIMD streaming is strictly faster on L2-resident grids than 32×32 strip-mining.

## 2. Source Issues

- `VIRC-ISS-0173` — Generalize MIR f64 loop auto-vectorization and 2D loop tiling to multi-load stencil expressions.

## 3. Scope

### In Scope
- `compiler/src/ir/mir/mir.vri`: add and export `MIR_INTR_VEC_EXPR_F64 = 121`.
- `compiler/src/ir/mir/opt/loop_vec_store.vri`:
  - Support arbitrary loop-invariant `iv_start` (`trip = limit - iv_start`, pointer base offset shifted by `iv_start`).
  - Generalize `mir_vs_match_iv_index` to match `off + iv ± const_delta` (arbitrary parenthesization up to depth 4).
  - Implement recursive pure `f64` expression-tree matcher with Sethi-Ullman operand ordering and stream/scalar deduplication, compiling trees (up to 4 streams, 2 invariant scalars, 15 RPN ops, stack depth `<= 4`) into a self-describing 64-bit RPN bytecode passed via `SetArg(7, Imm(rpn_prog))`.
- `compiler/src/lower/lir_to_mc/arm64/vec_store.vri` & `arm64/intrinsics_core.vri`:
  - Lower `MIR_INTR_VEC_EXPR_F64` to per-stream forward-overlap guard (`0 < (c_ptr - p_k) < n*8`), 4×-unrolled 2-lane NEON (`v2d`, 8 `f64`/iter across 4 disjoint caller-saved vector banks `v0..v3`, `v16..v19`, `v20..v23`, `v24..v27`), 2-lane NEON cleanup, and 1-lane scalar epilogue/fallback.
- `compiler/src/lower/lir_to_mc/x86_64/vec_store.vri` & `x86_64/intrinsics_core.vri`:
  - Lower `MIR_INTR_VEC_EXPR_F64` to per-stream forward-overlap guard, 4-lane AVX2 (`ymm0..ymm3` + broadcasts `ymm4..ymm5`), 2-lane SSE2 (`xmm0..xmm3` + broadcasts `xmm4..xmm5`), and 1-lane scalar epilogue/fallback across SysV and Windows AMD64 ABIs, clearing `pending_stack_args` cleanly.
- `compiler/src/main/driver/config.vri`: bump compiler version to `2026.2.95`.
- `tests/strict_v2/arm64_f64_stencil_neon_vec_e2e.vri` + `run_tests.sh` Group 6 & Group 26 registration.

### Out of Scope
- Extending `loop_tiling_phase2.vri` to dynamic-bound imperfect nests (audited: `512×512×8 B = 2 MiB` fits 4× in Apple M2's 16 MiB L2 and 3 stencil rows = `12 KiB` fit 10× in L1D; tiling to 32×32 would cut vector length from `510` to `32` and add loop overhead).
- Vectorizing `Div` inside general expression trees (`MIR_INTR_VEC_ELEM_DIV_F64` remains separate).
- Executing live x86-64 binaries on Apple Silicon host (x86-64 codegen is verified structurally and via `-S` cross-target assembly inspection; live execution on x86-64 hardware remains `NOT_VERIFIED`).

## 4. Current Architecture

1. `mir_opt_vec_store_loops` in `loop_vec_store.vri` requires `iv_start == 0`, only recognizes `iv` or `off + iv` (no `± const_delta` such as `row + c - 1` or `row + c + 1`), and only matches hardcoded 1–2 load shapes (`DAXPY`, `FMA3`, `ELEM_*`, `SCALE`, `SCALAR_ADD`).
2. `loop_tiling_phase2.vri` requires compile-time constant loop bounds (`MirOperandType.Imm`) and a perfect 2D nest with integer/array accesses, so it skips dynamic-size 2D stencils (`row = r * side; up = row - side; down = row + side` in the outer body).
3. As a result, 2D Jacobi Stencil (`stencil.vri`) emits `0` `.2d` NEON instructions and executes scalar loads/adds/muls (`45.43 ms` on `virc 2026.2.89`, `56.30 ms` on `virc 2026.2.94` vs Clang C++ `15.44 ms`).

## 5. Proposed Architecture

1. **General Unit-Stride `f64` Expression-Tree Representation (`MIR_INTR_VEC_EXPR_F64 = 121`)**:
   - Compact 4-bit nibble RPN bytecode packed into a single 64-bit `i64` (up to 15 nibbles, nibble 15 = `0` END):
     - `0x0`: `END`
     - `0x1..0x4`: `PUSH_LOAD0..3`
     - `0x5..0x6`: `PUSH_SCALAR0..1`
     - `0x8`: `OP_ADD`, `0x9`: `OP_SUB`, `0xA`: `OP_MUL`
   - Self-describing: backend scans nibbles up to `0` to determine `n_loads (1..4)` and `n_scalars (0..2)`.
   - Arguments: `s1 = c_ptr`; `SetArg(0..n_loads-1) = p0..p_{k-1}`; `SetArg(n_loads) = trip_count`; `SetArg(n_loads+1..n_loads+n_scalars) = s0..s_{ns-1}`; `SetArg(7) = Imm(rpn_prog)`.
2. **ARM64 NEON Lowering (`arm64/vec_store.vri`)**:
   - Uses exclusively caller-saved GP (`x0..x6`, `x9..x15`) and NEON (`v0..v7`, `v16..v27`) registers (`d8..d15` and `x19..x28` untouched).
   - Broadcasts `s0 -> v6.2d`, `s1 -> v7.2d`; keeps `c_ptr=x10, p0=x11, p1=x12, n=x13, p2=x14, p3=x15`.
   - Emits per-stream forward-overlap guard `0 < (c_ptr - p_k) < n*8` (unsigned) jumping to scalar fallback on any overlap.
   - Emits 4×-unrolled 2-lane NEON (`8 f64/iter` across 4 disjoint register banks), 2-lane NEON cleanup (`2 f64/iter`), and 1-lane scalar epilogue/fallback (`1 f64/iter`).
   - Virtual scalar stack tracking avoids copying `v6`/`v7` before arithmetic instructions.
3. **x86-64 AVX2/SSE2 Lowering (`x86_64/vec_store.vri`)**:
   - Uses exclusively caller-saved GP (`r10=c_ptr, r8=p0, r9=p1, rax=p2, rdx=p3, rcx=n, r11=scratch`) and XMM/YMM (`0..3` eval stack, `4..5` broadcasts) across both SysV and Windows AMD64 ABIs, resolving all inputs safely via `recent_setargs` / `assigned_phys` and clearing `pending_stack_args`.
   - Emits per-stream forward-overlap guard, 4-lane AVX2 (`ymm`), 2-lane SSE2 (`xmm`), and 1-lane scalar epilogue.

## 6. Design Decisions

- **RPN bytecode in `SetArg(7, Imm)` instead of adding new LIR/MC opcodes**: Keeps MIR/LIR/regalloc/encoder changes minimal and 100% target-neutral while supporting arbitrary multi-load `f64` expression trees (3-point 1D stencils, 5-point 2D Jacobi, weighted averages, linear combinations, products of sums).
- **Sethi-Ullman ordering on commutative `Add`/`Mul`**: Emits deeper subtrees first and pushes invariant scalars onto the right operand, keeping max register stack depth `<= 2` for 5-point Jacobi (`0.25 * (((L0 + L1) + L2) + L3)`) so 4× unrolling uses only 8 vector regs across 4 independent banks.
- **Exact forward-overlap guard `0 < (c_ptr - p_k) < n*8` per stream**: Provably sufficient for equivalence to scalar execution across 4×-unrolled 2-lane/4-lane chunks while allowing in-place `a[i] = a[i] + ...` and catching all in-place stencil aliasing (`dst == src` with `c - 1`).
- **Keep full-width SIMD over 32×32 tiling for L2-resident stencils**: On Apple M2 (128 KiB L1D, 16 MiB L2), 512×512 `f64` grids fit comfortably in L2 and 3 rows fit in L1D; full-width 4×-unrolled NEON maximizes vector efficiency without inner-tile startup overhead.

## 7. Implementation Plan

1. Add `MIR_INTR_VEC_EXPR_F64 = 121` in `compiler/src/ir/mir/mir.vri`.
2. Upgrade `compiler/src/ir/mir/opt/loop_vec_store.vri` with general `iv_start`, `off + iv ± delta`, and recursive RPN expression-tree matching/emission.
3. Implement `MIR_INTR_VEC_EXPR_F64` lowering in `compiler/src/lower/lir_to_mc/arm64/vec_store.vri` & `intrinsics_core.vri`, and in `compiler/src/lower/lir_to_mc/x86_64/vec_store.vri` & `intrinsics_core.vri`.
4. Bump `compiler/src/main/driver/config.vri` to `2026.2.95`.
5. Add `tests/strict_v2/arm64_f64_stencil_neon_vec_e2e.vri` (testing 5-point 2D stencil on even & odd grid sizes, 3-point weighted 1D stencil, bit-exact `-O3` vs `-O3 --no-simd` parity, and aliased `dst == src` negative fallback) and register in `run_tests.sh`.
6. Run 3-stage bit-exact self-host bootstrap, `./run_tests.sh 6`, `./run_tests.sh 26`, `vm.vri` `-O0..-O3` check, x86-64 `-S` codegen check, and Apple M2 interleaved benchmarks on `stencil.vri`.

## 8. Compatibility

100% backward-compatible with existing Vir syntax, ABI, `--no-simd` scalar mode, and all existing `MIR_INTR_VEC_*` kernels (STREAM Triad, MatMul, etc.).

## 9. Migration

No user-facing migration required; multi-load `f64` loops auto-vectorize automatically at `-O2` / `-O3` when SIMD is enabled.

## 10. Validation Plan

1. 3-stage bit-exact self-host bootstrap (`cmp -s ./bin/virc_s2 ./bin/virc_s3`).
2. `./run_tests.sh 6` and `./run_tests.sh 26` pass 100% (including `arm64_f64_stencil_neon_vec_e2e.vri`).
3. `benchmarks/suite/vm/vm.vri` outputs `1679159690` across `-O0, -O1, -O2, -O3`.
4. `-O3 -S` on `stencil.vri` verifies ARM64 NEON `.2d` instructions (`fadd.2d`, `fmul.2d`, `ldr q`, `str q`) and `--target x86_64-linux-elf -O3 -S` verifies x86-64 SIMD instructions (`addpd`/`mulpd` or `vaddpd`/`vmulpd`).
5. Bit-exact parity (`641563690`) between `-O3` and `-O3 --no-simd` on `stencil.vri`, and `>= 1.8×` speedup over the `45.43 ms` `virc 2026.2.89` baseline on Apple M2 (1 warmup + 7 interleaved runs).

## 11. Risks

- **Register clobbering on ARM64 or x86-64 with 7 `SetArg`s**: Mitigated by copying all `x0..x6` / `recent_setargs[0..6]` into dedicated caller-saved scratch registers cleanly (resolving overlaps before overwriting) and never touching callee-saved registers (`x19..x28`, `d8..d15` on ARM64; `rbx`, `rbp`, `r12..r15`, `xmm6..xmm15` on x86-64).
- **Aliasing bugs on in-place stencils**: Mitigated by checking `0 < (c_ptr - p_k) < n*8` for EVERY input stream `p_k` and verifying with an explicit aliased `dst == src` E2E test.
- **FP rounding order differences**: Mitigated by preserving left-to-right addition order on `Add` trees unless only scalar-broadcast `Mul` is swapped (IEEE-754 `a * b == b * a` is bit-exact!).

## 12. Rollback Strategy

Revert the single local commit for `VIRC-ISS-0173` and re-bootstrap `virc 2026.2.94`.

## 13. Exit Criteria

- All 3 acceptance criteria in `VIRC-ISS-0173` are verified and checked.
- 3-stage bit-exact self-host bootstrap passes on `virc 2026.2.95`.
- `./run_tests.sh 6`, `./run_tests.sh 26`, and `vm.vri` `-O0..-O3` pass 100%.
- 2D Jacobi Stencil (`512×512`, `200` steps) produces `641563690` bit-exact with `-O3 --no-simd` and achieves `>= 1.8×` speedup over `45.43 ms` (`<= 25.24 ms`).
- `VIRC-RPT-0182` accepted, `VIRC-ISS-0173` closed, VPS validated, and 1 dedicated local commit created.

## 14. Related Papers

- `VIRC-ISS-0173` — Generalize MIR f64 loop auto-vectorization and 2D loop tiling to multi-load stencil expressions.
- `VIRC-RPT-0182` — Verification report for `VIRC-ISS-0173` (`ACCEPTED`, `READY_FOR_CLOSE`).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial plan approved for `VIRC-ISS-0173`. |
| 2026-12-21 | Linked VIRC-RPT-0182 and marked `COMPLETED` on `virc 2026.2.95`. |
