---
id: "VIRC-PLN-0146"
type: "PLAN"
domain: "VIRC"
title: "ARM64 native fsqrt intrinsic lowering and direct FP ldr/str coalescing for scalar f64 loops"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0176"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "fsqrt"
  - "f64"
  - "peephole"
---

# VIRC-PLN-0146 — ARM64 native fsqrt intrinsic lowering and direct FP ldr/str coalescing for scalar f64 loops

## 1. Objective

Eliminate FFI `bl _sqrt` calls and GPR↔FP `fmov` bounces in ARM64 scalar `f64` loops via native `ARM64_FSQRT_DD` lowering and direct `ldr d` / `str d` MC peephole coalescing.

## 2. Source Issues

- `VIRC-ISS-0167`

## 3. Scope

- `compiler/src/ir/mc/mc.vri`, `mc_verify.vri`, `mc_printer/inst_arm64.vri`, `mc_printer/inst_arm64_hi.vri`
- `compiler/src/backend/codegen.vri`, `mc_encoder_arm64/inst.vri`, `opt_backend.vri`
- `compiler/src/ir/lir/lir_liveness.vri`, `regalloc/fp_alloc.vri`
- `compiler/src/lower/lir_to_mc/arm64/intrinsics_core.vri`, `peephole.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.89`)

## 4. Current Architecture

`extern func sqrt(x: float) -> float` emits an FFI `Call` to `_sqrt`, forcing non-leaf FP callee-saved spills. `native_load/store of (f64)` emits `ldr x + fmov d, x` and `fmov x, d + str x`.

## 5. Proposed Architecture

1. Add `MCOpcode.ARM64_FSQRT_DD` (`359`), encoder `arm64_fsqrt_dd` (`0x1E61C000`), printer, and `mc_verify.vri` range entry.
2. Add `opt_backend_lower_arm64_fsqrt` in `opt_backend.vri` rewriting direct FFI `Call("sqrt")` + `SetArg(0, x)` + pre-call `ERX(0)` into `LirOp.Intrinsic(F64, dst, x, aux=109)` before FP regalloc and liveness.
3. Mark `aux=109` as an FP ALU op in `fp_alloc.vri` and non-clobbering in `lir_liveness.vri`; lower `aux=109` to `ARM64_FSQRT_DD` in `intrinsics_core.vri`.
4. Add `arm64_peep_fold_fp_mem` in `peephole.vri` (5-instruction lookahead for `ldr x ... fmov d, x -> ldr d` and adjacent `fmov x, d; str x -> str d`) and make peephole liveness/compaction FP-register-aware so `d20..d27` are never confused with GPR `x20..x27`.

## 6. Design Decisions

- Verify `ffi_import_find("sqrt") >= 0` in `opt_backend_lower_arm64_fsqrt` so user-defined `sqrt` functions are never hijacked.
- Distinguish FP-register opcodes (`arm64_peep_is_fp_only_opc`, `arm64_peep_is_fp_op0_opc`) in `peephole.vri` so `x20..x27` compaction never touches `d20..d27`.

## 7. Implementation Plan

1. Add `ARM64_FSQRT_DD` opcode, encoder, printer, and verifier support.
2. Add `opt_backend_lower_arm64_fsqrt`, update `fp_alloc.vri`, `lir_liveness.vri`, and `intrinsics_core.vri`.
3. Add `arm64_peep_fold_fp_mem` and FP-aware register liveness/compaction in `peephole.vri`.
4. Bump `virc` to `2026.2.89`, run 3-stage bit-exact bootstrap, benchmark N-Body, and run Group 6.

## 8. Compatibility

- IEEE-754 `fsqrt` matches C `libm` `sqrt` bit-for-bit on ARM64; only triggers for `extern sqrt`.

## 9. Migration

- Automatic at `-O1`/`-O2`/`-O3`.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`cmp -s virc_s2 virc_s3`).
- N-Body (5,000,000 steps) exact output (`-169075163 -169083133`), disassembly counts, and 8-run interleaved benchmark vs `clang -O3`.
- `./run_tests.sh 6` (`44/44 PASS`).

## 11. Risks

- Confusing FP register numbers `d20..d27` with GPR `x20..x27` in `peephole.vri`; mitigated via explicit `arm64_peep_is_fp_only_opc` and `arm64_peep_is_fp_op0_opc` guards.

## 12. Rollback Strategy

- Revert the single commit for `VIRC-ISS-0167`.

## 13. Exit Criteria

- 3-stage bit-exact bootstrap passes, N-Body achieves exact output and major speedup, Group 6 passes 100%, VPS validates cleanly.

## 14. Related Papers

- `VIRC-ISS-0167`
- `VIRC-RPT-0176`

## 15. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Approved and completed implementation plan for `VIRC-ISS-0167` |
