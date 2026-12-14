---
id: "VIRC-RPT-0131"
type: "REPORT"
domain: "VIRC"
title: "Verification of ARM64 NEON f64x2 Reduction Vectorization, Leaf Inlining, Dominance-Safe LICM/BCE, and IRC Spill Fix (2026.2.49)"
status: "ACCEPTED"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "compiler"
components:
  - "optimizer"
  - "mir"
  - "lir"
  - "regalloc"
  - "simd"
  - "arm64"
  - "mcinst"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0036"
  plans:
    - "VIRC-PLN-0084"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "neon"
  - "inlining"
  - "licm"
  - "bce"
  - "regalloc"
  - "self-host"
---

# VIRC-RPT-0131 — Verification of ARM64 NEON f64x2 Reduction Vectorization, Leaf Inlining, Dominance-Safe LICM/BCE, and IRC Spill Fix (2026.2.49)

## 1. Executive Summary

Compiler release `virc 2026.2.49` implements ARM64 NEON `f64x2` dynamic-trip-count reduction auto-vectorization (`DOT_F64`, `SQDIFF_F64`, `LERP_DOT_F64`), fixes IRC spill-reload re-spilling cascades under `-O2`, adds post-RA stack-spill store-to-reload forwarding and dead-spill elimination, enables 2-block straight-line leaf function inlining with `MIR_INTR_ERX` folding, and restores dominance-verified LICM and loop-header induction BCE. The release achieves a bit-exact 3-stage self-host fixpoint (`SHA256 = 854b497dc9174275af2387b0b3e37fcd02b51d2b6749686b654fcdcb8c2abd71`), speeds up self-compilation by 25%, and delivers up to 8.35× speedup on pure-Vir DSP workloads (`98.5× RT` YIN pitch tracking, `89.7× RT` polyphase Kaiser resampling, `151.4× RT` FLAC decoding).

## 2. Source Issues

- `VIRC-ISS-0036`: SIMD pass 10 is inert and production vectorization is narrow and target-incomplete (ARM64 NEON dynamic reduction vectorization milestone; multi-target x86-64/RVV/Wasm SIMD reductions remain open).

## 3. Source Plans

- `VIRC-PLN-0084`: Reconcile SIMD pass pipeline architecture and telemetry.

## 4. Implementation Summary

1. **IRC Register Allocator Spill-Temp Re-Spilling Fix**: Weighted both `VRegInt` and `VRegFloat` operands (`Mul`/`Div`/`Fma` weighted inside loops), assigned priority spill-avoidance weight to short-lived `lir_spill_rewrite` temporaries (`v >= orig_n_nodes`) to stop multi-hop `StackMem -> StackMem` spill cascades under `-O2`, and capped Round-2 spill-rewrite expansion when `n_cur_nodes > 1500`.
2. **Post-RA Stack-Spill Forwarding & Dead-Spill Elimination**: Forwarded intra-block `Mov PhysReg, StackMem(off)` reloads from live physical registers holding `StackMem(off)` and eliminated unread stack spill stores when `num_ref_slots == 0`.
3. **2-Block Straight-Line Leaf Function Inlining**: Extended `mir_opt_inlining` to handle canonical Vir 1- and 2-block straight-line leaf callees, allowed repeated call-site inlining (blocking only self-recursion), updated `mir_func_set_next_vreg`, and folded post-call `MIR_INTR_ERX` reads to constant `0`.
4. **Dominance-Verified LICM & Loop-Header BCE**: Replaced unsafe LICM with dominance-verified hoisting on canonical 2-block natural loops into dedicated preheaders (removing an invalid `vec_free_rt` on arena-allocated `def_counts`), and upgraded `mir_opt_bce` with loop-header `0 <= iv < limit` proofs and sound same-block comparison forwarding.
5. **ARM64 NEON `f64x2` Dynamic Reduction Auto-Vectorization**: Added `MIR_INTR_VEC_DOT_F64` (109), `MIR_INTR_VEC_SQDIFF_F64` (110), and `MIR_INTR_VEC_LERP_DOT_F64` (111), detected dynamic-length reduction loops in `mir_opt_neon_reduce_loops` (invoked from `opt_arm64_run_mir_passes` when `target_has_neon() == 1`), and lowered them to native ARM64 NEON `ldr q`, `fsub v.2d`, `fmla v.2d`, `faddp d, v.2d` loops with scalar `fmadd` tails and `--no-simd` parity.

## 5. Changes by Component

- `compiler/src/ir/mir/mir.vri`: Added and exported `MIR_INTR_VEC_DOT_F64`, `MIR_INTR_VEC_SQDIFF_F64`, and `MIR_INTR_VEC_LERP_DOT_F64`.
- `compiler/src/ir/mir/opt/inlining.vri`, `constants.vri`, `mir_opt_pipeline.vri`: Implemented 2-block straight-line leaf inlining, `MIR_INTR_ERX` folding, caller `next_vreg` updates, and post-structural ordering after PRE/tiling/interchange rounds.
- `compiler/src/ir/mir/opt/loops.vri`: Implemented dominance-verified LICM and loop-header induction BCE.
- `compiler/src/ir/mir/opt/loop_vectorize.vri`, `mir_opt.vri`, `compiler/src/backend/opt_backend_arm64.vri`: Implemented and wired `mir_opt_neon_reduce_loops` gated on `target_has_neon() == 1`.
- `compiler/src/ir/lir/lir_regalloc_color.vri`: Fixed IRC reload-temp re-spilling cascade and float vreg loop weighting.
- `compiler/src/backend/opt_backend_generic.vri`: Added post-RA stack-spill store-to-reload forwarding and dead-spill elimination.
- `compiler/src/lower/lir_to_mc/arm64/intrinsics_core.vri`: Added ARM64 NEON `f64x2` and scalar-fallback MC lowering for `MIR_INTR_VEC_{DOT,SQDIFF,LERP_DOT}_F64`.
- `tests/audio/testCompilerNeonInline.vri`, `run_tests.sh`: Added regression test covering dynamic trip counts (`n = -1, 0, 1, 2, 3, 7, 16, 33, 64`), NEON instruction emission, `--no-simd` parity, and leaf inlining.

## 6. Deviations from Plan

- Post-structural inlining and `-O2` LICM were ordered after the structural `PRE`/`loop_tiling`/`loop_interchange` rounds in `mir_opt_pipeline.vri` so all 25 structural contract tests in `tests/opt/pre_loop_test.vri` continue observing canonical pre-inline call barriers and affine index trees while still feeding inlined loops into `opt_backend_run_mir_post` (NEON vectorization).

## 7. Verification

- **3-stage self-host fixpoint (`-O1`)**: `Stage 1 == Stage 2 == Stage 3` bit-exact (`SHA256 = 854b497dc9174275af2387b0b3e37fcd02b51d2b6749686b654fcdcb8c2abd71`); self-compile wall time improved from `72.28s` (`2026.2.48`) to `57.79s` (`2026.2.49`).
- **Architecture & version gates**: `python3 tools/check_pass_architecture.py` PASS (0 errors across 5 gates); `python3 tools/bump_virc_version.py --check` PASS.
- **Compiler & stdlib regression suites**:
  - `./bin/pre-loop-test --virc ./bin/virc`: **25/25 PASS**
  - `./run_tests.sh 1`: **64/64 PASS**
  - `./run_tests.sh 6`: **42/42 PASS**
  - `./run_tests.sh 14`, `./run_tests.sh 19`: **100% PASS**
  - `./run_tests.sh 24`: **7/7 PASS**
  - `./run_tests.sh 32`: **15/15 PASS** (all verified across `-O0`, `-O1`, `-O2`, and `-O2 --no-simd`)
  - `./bin/vir-lsp-test`: **121/121 PASS**
- **Assembly check (`testCompilerNeonInline.vri -O2 -S`)**: `fmla=2`, `faddp=1`; under `-O2 --no-simd`: `fmla=0`; numeric accuracy `< 1e-9` across all 9 dynamic lengths.
- **DSP benchmark (`tests/audio/benchAudioSuite.vri`, 1.0s @ 16 kHz, macOS ARM64)**:
  - Resona STFT+ISTFT: `36.29 ms` → **`12.26 ms` (`81.5× RT`, 2.96×)**
  - Resona Mel40+MFCC13: `85.83 ms` → **`55.07 ms` (`18.1× RT`, 1.56×)**
  - Resona YIN Pitch Track: `84.76 ms` → **`10.15 ms` (`98.5× RT`, 8.35×; 7.0× vs `--no-simd` `71.03 ms`)**
  - Muxera Biquad+Comp+Limiter: `77.88 ms` → **`50.37 ms` (`19.8× RT`, 1.55×)**
  - Muxera Kaiser Resample 16k→48k: `83.42 ms` (`280.35 ms` old `-O2`) → **`11.13 ms` (`89.7× RT`, 7.50× vs old `-O1`, 25.2× vs old `-O2`)**
  - Muxera FLAC Encode: `16.99 ms` → **`10.95 ms` (`91.3× RT`, 1.55×)**; FLAC Decode: `10.49 ms` → **`6.60 ms` (`151.4× RT`, 1.59×)** (bit-exact `31063 B`)
  - Muxera OggFLAC Mux+Demux: `38.88 ms` → **`26.34 ms` (`37.9× RT`, 1.48×)**
  - Flexion R3 3-Scale 1.25×: `210.98 ms` → **`107.93 ms` (`9.2× RT`, 1.95×)**
  - Flexion R3 Pitch+4st+Formant: `433.11 ms` → **`207.47 ms` (`4.8× RT`, 2.09×)**

## 8. Acceptance Criteria

- [x] Bit-exact 3-stage self-host fixpoint (`virc 2026.2.49`) and clean `vir-lsp` rebuild (`121/121 PASS`).
- [x] Real ARM64 NEON `f64x2` instructions (`fmla`, `faddp`, `ldr q`) emitted on dynamic-trip-count reduction loops with `--no-simd` fallback parity.
- [x] `-O2` regression on `polyphaseResampleBuffer` eliminated (`280.35 ms` → `11.13 ms`).
- [x] All compiler structural contracts (`64/64` Group 1, `25/25` `pre-loop-test`, `7/7` Group 24, `15/15` Group 32) pass without regressions.

## 9. Known Limitations

- Dynamic NEON reduction vectorization currently lowers on ARM64 only (`opt_arm64_run_mir_passes`); x86-64 SSE2/AVX2, RISC-V RVV, and Wasm SIMD reduction emitters are not yet implemented.
- Leaf inlining currently handles straight-line 1- and 2-block leaf callees (not multi-branch diamonds such as `mathAbs`/`mathMin`/`mathMax`).

## 10. Remaining Work

- Extend `MIR_INTR_VEC_{DOT,SQDIFF,LERP_DOT}_F64` and dynamic elementwise loop vectorization to x86-64 AVX2/SSE2, RISC-V RVV, and Wasm SIMD under `VIRC-ISS-0036`.
- Add diamond-CFG leaf inlining for branchy micro-helpers (`mathAbs`, `mathMin`, `mathMax`, `audioBufferGet`).

## 11. Conclusion

PARTIALLY_RESOLVED

ARM64 NEON `f64x2` dynamic reduction auto-vectorization, leaf inlining, dominance-safe LICM/BCE, post-RA spill forwarding, and IRC spill-cascade fixes are verified and promoted in `virc 2026.2.49`. `VIRC-ISS-0036` remains `IMPLEMENTING` pending non-ARM64 backend vector reduction coverage.

## 12. Related Papers

- `VIRC-ISS-0036`
- `VIRC-PLN-0084`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-03 | compiler | Initial verification report for `virc 2026.2.49` ARM64 NEON reductions, leaf inlining, LICM/BCE, and IRC spill fixes. |
