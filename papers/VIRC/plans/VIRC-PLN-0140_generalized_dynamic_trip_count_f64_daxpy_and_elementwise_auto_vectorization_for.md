---
id: "VIRC-PLN-0140"
type: "PLAN"
domain: "VIRC"
title: "Generalized dynamic-trip-count f64 DAXPY and elementwise auto-vectorization for ARM64 NEON and x86-64 SSE2/AVX2"
status: "COMPLETED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "simd"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0160"
  plans: []
  reports:
    - "VIRC-RPT-0169"
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "auto-vectorization"
  - "f64"
  - "neon"
  - "avx2"
  - "sse2"
  - "arm64"
  - "x86-64"
---

# VIRC-PLN-0140 — Generalized dynamic-trip-count f64 DAXPY and elementwise auto-vectorization for ARM64 NEON and x86-64 SSE2/AVX2

## 1. Objective

Extend the MIR auto-vectorizer and ARM64/x86-64 MC lowering passes so that dynamic-trip-count contiguous `f64` store-back loops — DAXPY (`c[j] += s * b[j]`, `c[j] -= s * b[j]`), general 3-operand FMA (`c[j] = a[j] + s * b[j]`), scalar-broadcast arithmetic (`c[j] = s * b[j]`, `c[j] = a[j] + s`), and elementwise binary arithmetic (`c[j] = a[j] op b[j]`, `op ∈ {+, -, *, /}`) — auto-vectorize cleanly at `-O2`/`-O3` on both ARM64 NEON (`v2d`, 4×-unrolled `fmla.2d` / `fadd.2d` / `fsub.2d` / `fmul.2d`) and x86-64 SSE2/AVX2/FMA (`xmm` 2-lane `addpd`/`subpd`/`mulpd`, `ymm` 4-lane `vaddpd`/`vsubpd`/`vmulpd`/`vfmadd213pd` + `vzeroupper`), guarded by runtime pointer-overlap checks and a bit-exact scalar epilogue tail.

## 2. Source Issues

- `VIRC-ISS-0160`

## 3. Scope

### In Scope

- Add target-neutral MIR vector store-loop intrinsics in `compiler/src/ir/mir/mir.vri`:
  - `MIR_INTR_VEC_DAXPY_F64 = 112` (`c[j] = c[j] + s * b[j]`)
  - `MIR_INTR_VEC_DAXPY_SUB_F64 = 113` (`c[j] = c[j] - s * b[j]`)
  - `MIR_INTR_VEC_SCALE_F64 = 114` (`c[j] = s * b[j]`)
  - `MIR_INTR_VEC_ELEM_ADD_F64 = 115` (`c[j] = a[j] + b[j]`)
  - `MIR_INTR_VEC_ELEM_SUB_F64 = 116` (`c[j] = a[j] - b[j]`)
  - `MIR_INTR_VEC_ELEM_MUL_F64 = 117` (`c[j] = a[j] * b[j]`)
  - `MIR_INTR_VEC_ELEM_DIV_F64 = 118` (`c[j] = a[j] / b[j]`)
  - `MIR_INTR_VEC_FMA3_F64 = 119` (`c[j] = a[j] + s * b[j]`)
  - `MIR_INTR_VEC_SCALAR_ADD_F64 = 120` (`c[j] = a[j] + s`)
- Add modular MIR pass `compiler/src/ir/mir/opt/loop_vec_store.vri` (`mir_opt_vec_store_loops`) recognizing canonical single-phi `j = 0 .. n-1` contiguous `f64` store-back loops over BOTH raw `native_load of (f64)` / `native_store of (f64)` (`MirOp.Load` / `MirOp.Store` with 8-byte stride `Mul(_, 8)` or `Shl(_, 3)`) AND Vir `f64` arrays (`MIR_INTR_INDEX` / `MIR_INTR_INDEX_STORE`), pre-computing exact starting byte pointers (`c_ptr`, `a_ptr`, `b_ptr`) in MIR so each intrinsic uses only 3–4 `SetArg` slots (fitting ARM64, SysV x86-64, and Win64 ABIs without stack arguments).
- Wire `mir_opt_vec_store_loops` into `opt_backend_run_mir_post` at `opt_level >= 2` when SIMD is enabled (`target_has_neon() == 1` on ARM64, or `target_has_sse2() == 1 || target_has_avx2() == 1` on x86-64).
- Add modular ARM64 NEON lowering `compiler/src/lower/lir_to_mc/arm64/vec_store.vri` called from `arm64/intrinsics_core.vri`:
  - Runtime non-overlap guard (if `c_ptr` overlaps `b_ptr` or `a_ptr` with a loop-carried forward dependency `c_ptr > src_ptr && c_ptr < src_ptr + n * 8`, jump to scalar loop).
  - 4×-unrolled 2-lane NEON `v2d` loop (8 `f64`s/iter using caller-saved `v0..v7, v16..v23`) + 2-lane `v2d` cleanup + 1-lane scalar epilogue.
  - Exact `--no-simd` (`target_has_neon() == 0`) scalar fallback.
- Add modular x86-64 SSE2/AVX2/FMA lowering `compiler/src/lower/lir_to_mc/x86_64/vec_store.vri` called from `x86_64/intrinsics_core.vri`:
  - Runtime non-overlap guard -> scalar loop.
  - 4-lane AVX2 `ymm` loop (`vbroadcastsd`, `vmovupd`, `vfmadd213pd` when `target_has_fma() == 1` else `vmulpd`+`vaddpd`, `vaddpd`/`vsubpd`/`vmulpd`, `vzeroupper`) when `target_has_avx2() == 1`.
  - 2-lane SSE2 `xmm` loop (`movq`+`punpcklqdq`, `movdqu`, `addpd`/`subpd`/`mulpd`, or `vfmadd213pd` xmm when `target_has_fma() == 1`) when `target_has_sse2() == 1`.
  - 1-lane scalar SSE2 tail & `--no-simd` fallback.
- Add registered E2E regression test `tests/strict_v2/dynamic_f64_autovec_e2e.vri` in `./run_tests.sh` covering DAXPY, elementwise (`+`, `-`, `*`, `/`), scalar broadcast, odd/tiny/large trip counts (`0, 1, 2, 3, 5, 7, 8, 9, 17, 65, 257`), overlapping-pointer alias negative tests (`c = b + 8` bytes), `-O3 -S` disassembly verification on `macos-arm64` and `linux-x86_64` (`--enable-avx2 --enable-fma`, baseline SSE2, `--no-simd`), and `1024×1024` manual `i-k-j` `f64` matmul benchmark (`>= 3x` speedup on Apple M2).

### Out of Scope

- RISC-V RVV scalable vectorization and Wasm SIMD128 for these intrinsics (tracked separately if needed).
- Non-unit-stride gather/scatter or conditional masked `if` bodies inside vectorized loops.

## 4. Current Architecture

- `compiler/src/ir/mir/opt/loop_vectorize.vri` only vectorizes constant-trip-count elementwise loops and 3 hardcoded `f64` reduction patterns (`MIR_INTR_VEC_DOT_F64`, `MIR_INTR_VEC_SQDIFF_F64`, `MIR_INTR_VEC_LERP_DOT_F64`) invoked only on ARM64 in `opt_backend_arm64.vri`.
- `compiler/src/backend/opt_backend_x86.vri` has no MIR vectorization hook.
- All required ARM64 NEON (`ARM64_LDR_Q_UOFF`, `ARM64_STR_Q_UOFF`, `ARM64_DUP_2D`, `ARM64_FADD_V2D`, `ARM64_FSUB_V2D`, `ARM64_FMUL_V2D`, `ARM64_FMLA_V2D`, `ARM64_LDR_D_UOFF`, `ARM64_STR_D_UOFF`, `ARM64_FMADD_DDDD`, `ARM64_FADD_DDD`, `ARM64_FSUB_DDD`, `ARM64_FMUL_DDD`, `ARM64_FDIV_DDD`) and x86-64 SSE2/AVX2/FMA (`X86_64_MOVDQU_LOAD/STORE`, `X86_64_ADDPD_XX`, `X86_64_SUBPD_XX`, `X86_64_MULPD_XX`, `X86_64_PUNPCKLQDQ`, `X86_64_VMOVUPD_LOAD/STORE`, `X86_64_VADDPD_YMM`, `X86_64_VSUBPD_YMM`, `X86_64_VMULPD_YMM`, `X86_64_VBROADCASTSD_YMM`, `X86_64_VFMADD213PD_XMM/YMM`, `X86_64_VZEROUPPER`, `X86_64_ADDSD_XX`, `X86_64_SUBSD_XX`, `X86_64_MULSD_XX`, `X86_64_DIVSD_XX`) MC opcodes are already implemented, verified, printed, and encoded.

## 5. Proposed Architecture

1. **MIR Recognizer (`compiler/src/ir/mir/opt/loop_vec_store.vri`):**
   - Scans canonical 2-block loops (`cond_b` -> `body_b` -> `cond_b`, exit `end_b`) with a single `i64` induction phi `iv = phi(0, iv + 1)` and `iv < n`.
   - Verifies body has zero calls, zero inner branches, and exactly one `f64` store (`MirOp.Store` of 8-byte `F64` or `MIR_INTR_INDEX_STORE` of `F64`) to a unit-stride address `base_c + (off_c + iv) * 8` (or `arr_c + 16 + (off_c + iv) * 8`).
   - Matches the stored `F64` expression tree against DAXPY (`c[j] + s*b[j]`, `s*b[j] + c[j]`, `c[j] - s*b[j]`), FMA3 (`a[j] + s*b[j]`), Scale (`s * b[j]`), ScalarAdd (`a[j] + s`), and Elementwise (`a[j] +|-|*|/ b[j]`), ensuring all bases, offsets, scalars, and `n` are loop-invariant (not defined in `cond_b` or `body_b`).
   - Replaces the loop with pointer setup instructions (`c_ptr`, `a_ptr`/`b_ptr`), `SetArg 0..2` (or `0..3` for FMA3), `MirOp.Intrinsic(..., MIR_INTR_VEC_*)`, and `Jump(end_id)`.
2. **ARM64 NEON Emitter (`compiler/src/lower/lir_to_mc/arm64/vec_store.vri`):**
   - Uses only caller-saved GP (`x9..x15`) and FP/NEON (`v0..v7, v16..v23`) registers (preserving `d8..d15` and `x19..x28`).
   - Runtime overlap guard: for every distinct source pointer `src`, checks if `c_ptr > src && c_ptr < src + n * 8`; if so, branches directly to the scalar loop. (Note: exact aliasing `c_ptr == src` is safe for elementwise/DAXPY because each lane `j` reads `src[j]` before writing `c[j]`; backward overlap `c_ptr < src` is also safe for ascending order; only forward partial overlap `src < c_ptr < src + n*8` has a loop-carried RAW hazard!)
   - Main vector loop: 4×-unrolled 2-lane NEON (`8 f64/iter`) with `ldr q`/`fmla.2d`/`str q` and `add #64`, followed by 2-lane cleanup (`16 B/iter`) and 1-lane scalar tail (`8 B/iter`). (For `ELEM_DIV`, uses scalar `fdiv d` loop since `ARM64_FDIV_V2D` is not needed for hot DAXPY/mul/add/sub kernels, or emits 2-lane scalar pairs cleanly.)
3. **x86-64 SSE2/AVX2/FMA Emitter (`compiler/src/lower/lir_to_mc/x86_64/vec_store.vri`):**
   - Uses caller-saved GP (`rax, rcx, rdx, rsi, rdi, r8..r11`) and XMM/YMM (`xmm0..xmm5` / `ymm0..ymm5`).
   - Runtime overlap guard (`c_ptr > src && c_ptr < src + n*8`) -> scalar loop.
   - AVX2 path (`target_has_avx2() == 1`): 4-lane `ymm` loop (`vmovupd`, `vbroadcastsd`, `vfmadd213pd` if `target_has_fma() == 1` else `vmulpd`+`vaddpd`, `vaddpd`/`vsubpd`/`vmulpd`, `vzeroupper`).
   - SSE2 path (`target_has_sse2() == 1`): 2-lane `xmm` loop (`movdqu`, `movq`+`punpcklqdq`, `addpd`/`subpd`/`mulpd`, or `vfmadd213pd` xmm if FMA).
   - Scalar tail (`mov`+`movq`+`addsd`/`subsd`/`mulsd`/`divsd`+`movq`+`mov`).

## 6. Design Decisions

### Decision 1 — Pre-compute byte pointers in MIR + distinct intrinsic opcodes

**Decision:** Compute starting byte pointers (`c_ptr`, `b_ptr`, `a_ptr`) in MIR before the intrinsic and use distinct `MIR_INTR_VEC_*` IDs (112..120) so each intrinsic needs at most 3–4 `SetArg`s.

**Rationale:** Fits within all ABI register-argument limits (ARM64 `x0..x7`, SysV x86-64 `rdi..rcx`, Windows x86-64 `rcx..r9`) with zero stack-passed arguments and zero runtime op-dispatch branches inside inner loops.

**Alternatives considered:** Passing raw array + offset pairs (6–8 args, overflows Win64 4-reg ABI) or synthesizing MIR `VLoad`/`VStore` CFG diamonds (would require complex multi-block phi reconstruction and runtime alias diamond CFG cloning).

**Trade-offs:** Slightly larger target-lowering leaf modules (`arm64/vec_store.vri`, `x86_64/vec_store.vri`), offset by rock-solid register allocation, zero stack spills, and 4×-unrolled NEON / AVX2 throughput.

### Decision 2 — Exact forward-overlap runtime alias check

**Decision:** Guard vector execution at runtime with `c_ptr > src && c_ptr < src + n * 8` (unsigned comparison) for each source pointer `src`, falling back to sequential scalar execution when a forward RAW overlap exists.

**Rationale:** Preserves 100% sequential Vir semantics for aliased pointers (e.g. `c = b + 1` element overlap) without requiring whole-program points-to analysis, while keeping `c == b` (in-place `c[j] += s * c[j]`) and non-overlapping `alloc(...)` buffers on the full-speed SIMD path at a cost of ~4 instructions per loop invocation.

## 7. Implementation Plan

### Phase 1 — MIR Intrinsic Constants & Recognizer
- `compiler/src/ir/mir/mir.vri`: add & export `MIR_INTR_VEC_DAXPY_F64`..`MIR_INTR_VEC_SCALAR_ADD_F64` (112..120) and `mir_intr_tag` entries.
- `compiler/src/ir/mir/opt/loop_vec_store.vri`: implement `mir_opt_vec_store_loops`, register `mir_opt_loop_vec_store` in `compiler/module.list`, export from `mir_opt.vri`, and invoke in `opt_backend.vri` at `opt_level >= 2` when SIMD is enabled.

### Phase 2 — ARM64 NEON & x86-64 SSE2/AVX2/FMA Emitters
- `compiler/src/lower/lir_to_mc/arm64/vec_store.vri`: implement `emit_arm64_vec_store_mc`, register in `compiler/module.list`, dispatch from `arm64/intrinsics_core.vri`.
- `compiler/src/lower/lir_to_mc/x86_64/vec_store.vri`: implement `emit_x86_vec_store_mc`, register in `compiler/module.list`, dispatch from `x86_64/intrinsics_core.vri`.

### Phase 3 — Bootstrap, Tests, Benchmark & Closure
- Bump `virc` version to `2026.2.83` in `compiler/src/main/driver/config.vri`.
- Run 3-stage bit-exact self-host bootstrap (`S1 -> S2 -> S3`, `cmp S2 S3`).
- Add and register `tests/strict_v2/dynamic_f64_autovec_e2e.vri` in `./run_tests.sh`.
- Verify `-O3 -S` disassembly on `macos-arm64` and `linux-x86_64` (SSE2, AVX2+FMA, `--no-simd`) and benchmark manual `i-k-j` `1024×1024` `f64` matmul (`>= 3x` speedup).
- Generate report `VIRC-RPT-0169`, close `VIRC-ISS-0160`, validate registry, commit.

## 8. Compatibility

- Full source, ABI, parser, LSP, and stdlib compatibility.
- `--no-simd` disables the MIR pass and falls back to scalar emission; aliased pointers fall back to scalar order at runtime.

## 9. Migration

No migration required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`S2 == S3`).
- `tests/strict_v2/dynamic_f64_autovec_e2e.vri` at `-O0`, `-O1`, `-O2`, `-O3`, and `-O3 --no-simd` covering trip counts `0, 1, 2, 3, 5, 7, 8, 9, 17, 65, 257`, all ops (`DAXPY`, `DAXPY_SUB`, `FMA3`, `SCALE`, `SCALAR_ADD`, `ELEM_ADD/SUB/MUL/DIV`), and aliased forward-overlap negative tests (`c = b + 8` bytes).
- Disassembly verification on `macos-arm64` (`fmla v*.2d`, `fadd v*.2d`, `fmul v*.2d`) and `linux-x86_64` (`addpd`/`mulpd`, `--enable-avx2 --enable-fma` `vfmadd213pd`/`vaddpd`/`vmulpd`/`vzeroupper`, `--no-simd` 0 packed ops).
- Manual `i-k-j` `1024×1024` `f64` matmul A/B benchmark (`-O3` vs `-O3 --no-simd`) confirming `>= 3x` speedup on Apple M2.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Forward-overlapping pointers produce wrong results in SIMD loop | Medium | High | Emit runtime unsigned range check `c_ptr > src && c_ptr < src + n*8` jumping to scalar loop; cover with explicit negative E2E test (`c = b + 8`). |
| Clobbering callee-saved FP regs `d8..d15` on ARM64 | Low | High | Restrict ARM64 emitter to caller-saved `v0..v7, v16..v23` only; `fp_alloc.vri` already marks `LirOp.Intrinsic` as clobbering caller-saved FP regs. |
| Register clobber between `s1` and `SetArg 0..3` on x86-64 / ARM64 | Medium | High | Resolve `s1` (`c_ptr`) into a dedicated scratch reg (`x15` / `r10`) before overwriting arg regs, and save all inputs into dedicated scratch regs before the loop. |

## 12. Rollback Strategy

Revert the single commit for `VIRC-ISS-0160` or guard `mir_opt_vec_store_loops` in `opt_backend.vri`.

## 13. Exit Criteria

- [x] implementation completed;
- [x] 3-stage bit-exact self-host bootstrap passes;
- [x] test suite and regression tests pass;
- [x] acceptance criteria satisfied (`>= 3x` speedup + ARM64 & x86-64 disassembly verified);
- [x] report generated (`VIRC-RPT-0169`);
- [x] linked issue `VIRC-ISS-0160` closed and committed.

## 14. Related Papers

- `VIRC-ISS-0160`
- `VIRC-ISS-0036`
- `VIRC-ISS-0156`
- `VIRC-ISS-0157`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Authored and approved `VIRC-PLN-0140` for `VIRC-ISS-0160`. |
| 2026-12-16 | Linked VIRC-RPT-0169 |
