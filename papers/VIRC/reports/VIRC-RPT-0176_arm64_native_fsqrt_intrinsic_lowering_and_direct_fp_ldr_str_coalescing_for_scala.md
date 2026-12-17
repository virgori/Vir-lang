---
id: "VIRC-RPT-0176"
type: "REPORT"
domain: "VIRC"
title: "ARM64 native fsqrt intrinsic lowering and direct FP ldr/str coalescing for scalar f64 loops"
status: "ACCEPTED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "backend/opt_backend"
  - "backend/codegen"
  - "ir/lir"
  - "ir/mc"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0167"
  plans:
    - "VIRC-PLN-0146"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "fsqrt"
  - "f64"
  - "peephole"
  - "performance"
---

# VIRC-RPT-0176 — ARM64 native fsqrt intrinsic lowering and direct FP ldr/str coalescing for scalar f64 loops

## 1. Executive Summary

Implemented and verified native ARM64 `fsqrt` lowering and direct FP `ldr d` / `str d` memory coalescing in `virc 2026.2.89` (3-stage bit-exact self-host bootstrap `e5da6aa1e1481b89...`):

1. **Native ARM64 `fsqrt d, d`** (`mc.vri`, `codegen.vri`, `mc_encoder_arm64/inst.vri`, `mc_verify.vri`, `inst_arm64.vri`, `inst_arm64_hi.vri`, `opt_backend.vri`, `fp_alloc.vri`, `lir_liveness.vri`, `intrinsics_core.vri`): rewrites direct FFI calls to `extern sqrt(x: f64) -> f64` into `LirOp.Intrinsic(aux=109)` → `ARM64_FSQRT_DD` (`0x1E61C000`), making `_advance` in N-Body a leaf function with `0` `bl _sqrt` calls and `0` `stp/ldp d8..d11` callee-saved FP spills.
2. **Direct FP `ldr d` / `str d` coalescing** (`arm64/peephole.vri`): added `arm64_peep_fold_fp_mem` (5-instruction lookahead for `ldr x ... fmov d, x -> ldr d` and adjacent `fmov x, d; str x -> str d`) plus FP-register-aware liveness/compaction guards (`arm64_peep_is_fp_only_opc`, `arm64_peep_is_fp_op0_opc`).

On Apple M2 (`-O3`, N-Body 5 bodies, 5,000,000 steps, 2 warmup + 8 interleaved runs):
- **Output**: exact match `-169075163 -169083133`.
- **Disassembly (`_advance`)**: `fsqrt = 1`, `bl _sqrt = 0`, `ldr/str d = 22`, `fmov` reduced from `20+` to `11`.
- **Runtime**: dropped from **`474.99 ms` median (`3.49×` of C)** to **`285.41 ms` median / `275.88 ms` min (`1.99×` of `clang -O3`, `1.66×` speedup / `-40%` latency)**.

## 2. Source Issues

- `VIRC-ISS-0167`

## 3. Source Plans

- `VIRC-PLN-0146`

## 4. Implementation Summary

- Added `MCOpcode.ARM64_FSQRT_DD = 359`, `arm64_fsqrt_dd`, encoder/printer dispatch, and `mc_verify.vri` range update.
- Added `opt_backend_lower_arm64_fsqrt` in `opt_backend.vri`, invoked in `optBackendRunLirPreLevel` on ARM64 when `ffi_import_find("sqrt") >= 0`.
- Updated `fp_alloc.vri` (recognize `aux=109` as non-clobbering FP op), `lir_liveness.vri` (exclude `aux=109` from GPR clobbers), and `intrinsics_core.vri` (emit `ARM64_FSQRT_DD`).
- Added `arm64_peep_fold_fp_mem` and FP-aware GPR liveness/compaction guards in `arm64/peephole.vri`.
- Bumped compiler version to `2026.2.89` in `compiler/src/main/driver/config.vri`.

## 5. Changes by Component

### `compiler/src/ir/mc/` & `compiler/src/backend/codegen.vri` & `mc_encoder_arm64/inst.vri`
- change: Added `MCOpcode.ARM64_FSQRT_DD` (`0x1E61C000`), assembly printer, and verifier legality.
- reason: Support hardware scalar double-precision square root emission on ARM64.
- impact: Verified against `clang`/`objdump` encoding (`1e61c020` / `1e61c170`).

### `compiler/src/backend/opt_backend.vri`, `fp_alloc.vri`, `lir_liveness.vri`, `intrinsics_core.vri`
- change: Lower direct `extern sqrt` calls to `LirOp.Intrinsic(F64, aux=109)` before FP regalloc and liveness.
- reason: Eliminate 50M FFI `bl _sqrt` calls in N-Body and unblock leaf FP/GPR register allocation.
- impact: `_advance` has `1` `fsqrt`, `0` `bl _sqrt`, `0` `stp/ldp d8..d11`.

### `compiler/src/lower/lir_to_mc/arm64/peephole.vri`
- change: Added `arm64_peep_fold_fp_mem` and FP-register-aware liveness/compaction.
- reason: Coalesce `ldr x + fmov d, x` into `ldr d` and `fmov x, d + str x` into `str d` safely.
- impact: `22` direct `ldr d`/`str d` instructions in `_advance`; N-Body drops to `285.41 ms` median / `275.88 ms` min.

## 6. Deviations from Plan

- Expanded `arm64_peep_fold_fp_mem` lookahead from 3 to 5 instructions to capture `ldr x21, [x23]` across 2 intervening `fmul` instructions before `fmov d0, x21`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.89`, `-O2 -j 4`) | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` (`sha256: e5da6aa1e1481b89...`) |
| N-Body (5M steps, Apple M2, 2 warmup + 8 interleaved runs vs `clang -O3`) | PASS | `-169075163 -169083133`, `285.41 ms` median / `275.88 ms` min (`1.99×` of C, down from `474.99 ms` / `3.49×`) |
| `_advance` ARM64 disassembly (`-O3 -S`) | PASS | `fsqrt = 1`, `bl _sqrt = 0`, `ldr/str d = 22`, `fmov = 11` |
| `./run_tests.sh 6` (Functions, Recursion, TCO) | PASS | `44/44 PASS` (`100% PASS`) |
| `./paper registry --check && ./paper validate` | PASS | Zero VPS errors/warnings |

## 8. Acceptance Criteria

| Criterion | Status | Evidence |
|---|---|---|
| `_advance` emits `fsqrt d, d`, `0` `bl _sqrt`, direct `ldr d`/`str d` | PASS | Verified via `virc -O3 -S` |
| N-Body exact output and major speedup (`<= 300 ms`) | PASS | `285.41 ms` median / `275.88 ms` min (`-169075163 -169083133`) |
| 3-stage bit-exact bootstrap & Group 6 100% PASS | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` and `44/44 PASS` |

## 9. Known Limitations

- `sqrt` hardware lowering is currently ARM64-only (`sqrtsd` on x86-64 can be added under `VIRC-ISS-0161`).
- Remaining `11` `fmov`s in `_advance` are loop-invariant `mi`/`mj` loads reused 3× each; hoisting them directly into `d` registers in `fp_alloc.vri` is a straightforward follow-up.

## 10. Remaining Work

- None for `VIRC-ISS-0167`.

## 11. Conclusion

`READY_FOR_CLOSE`

`VIRC-ISS-0167` passes all verification gates (`1.66×` speedup on N-Body, bit-exact 3-stage self-host bootstrap, and `44/44 PASS` in Group 6).

## 12. Related Papers

- `VIRC-ISS-0165`
- `VIRC-ISS-0167`
- `VIRC-PLN-0146`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Accepted verification report for `VIRC-ISS-0167` (`virc 2026.2.89`) |
