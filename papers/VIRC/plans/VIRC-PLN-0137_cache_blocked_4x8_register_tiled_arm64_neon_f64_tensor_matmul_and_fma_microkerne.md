---
id: "VIRC-PLN-0137"
type: "PLAN"
domain: "VIRC"
title: "Cache-blocked 4x8 register-tiled ARM64 NEON f64 tensor matmul and FMA microkernel"
status: "COMPLETED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "lower/lir_codegen/rt_stubs_math"
  - "tensor"
  - "simd"
related:
  issues:
    - "VIRC-ISS-0159"
  plans: []
  reports:
    - "VIRC-RPT-0166"
supersedes: null
superseded_by: null
tags:
  - "matmul"
  - "tensor"
  - "fma"
  - "simd"
  - "cache-blocking"
  - "arm64"
---

# VIRC-PLN-0137 — Cache-blocked 4x8 register-tiled ARM64 NEON f64 tensor matmul and FMA microkernel

## 1. Objective

Replace the unblocked `1×4` `i-j-k` ARM64 NEON `f64` matmul/FMA kernel in `compiler/src/lower/lir_codegen/rt_stubs_math/matmul.vri` with a modular, cache-blocked `4×8` register-tiled microkernel (`KC = 64`, `NC = 64`) using pure pointer-increment addressing (zero `mul` in inner `k` loops) and 16 caller-saved NEON `v2d` accumulators (`v16..v31`), preserving exact sequential `k = 0..K-1` FMA rounding and full rectangular/odd-dimension correctness.

## 2. Source Issues

- `VIRC-ISS-0159`

## 3. Scope

### In Scope
- Extract the ARM64 NEON `f64` microkernel into a dedicated modular file `compiler/src/lower/lir_codegen/rt_stubs_math/matmul_f64_neon.vri` registered in `compiler/module.list`.
- Implement `KC = 64`, `NC = 64` cache blocking so the active `B` strip (`64 × 64 × 8 B = 32 KiB`) stays resident in L1 cache across all `M` rows.
- Implement a `4×8` NEON microkernel (`v16..v31` accumulators, `v0..v3` 64-byte `B` cache-line loads, `v4..v7` `A` broadcasts, zero `v8..v15` clobbers, zero `mul` in inner `k` loops) plus pointer-increment `1×4`, `1×2`, `1×1` tails and `K == 0` zeroing guard.
- Add registered correctness + performance regression coverage in `./run_tests.sh` covering square, rectangular, small (`1..15`), odd dimensions, `K == 0`, FMA cancellation, and `1024×1024` throughput.

### Non-Goals
- Changing `x86_64`, `riscv64`, `f32`/`f16`, or quantized Q8_0 matmul stubs.
- Changing Vir tensor syntax, semantics, or ABI.

## 4. Current Architecture

`emit_arm64_matmul_f64_neon_kernel` in `matmul.vri` (lines 168–302) runs an unblocked `i-j-k` traversal with `2` `v2d` accumulators (`v9`, `v12`), `8 KB` column strides on `B` at `N = 1024`, and `2` integer `arm64_mul_rrr` instructions inside the innermost `k` loop, achieving `~6.0 GFLOP/s` (`356 ms`) on `1024×1024` on Apple M2.

## 5. Proposed Architecture

- Outer blocking loops: `k0 = 0..K step 64`, `j0 = 0..N step 64`.
- Within each `(k0, j0)` tile:
  - `i` steps by `4` (`i + 3 < M`): `j` steps by `8` (`j + 7 < j_end`) through the `4×8` microkernel, followed by a clean 1-row-at-a-time tail (`4`-col, `2`-col, `1`-col) for remaining `0..7` columns.
  - Remaining `0..3` rows (`i < M`): 1-row pointer-increment loop over `j = j0..j_end` (`4`-col, `2`-col, `1`-col).
- For `k0 == 0`, accumulators start at `0.0` (`eor`); for `k0 > 0`, accumulators load partial sums from `C` (`ldr q` / `ldr d`) and accumulate `k = k0..k1-1` in strict ascending order, keeping rounding 100% bit-exact with unblocked `k = 0..K-1`.

## 6. Design Decisions

- **Caller-saved NEON bank (`v0..v7`, `v16..v31`)**: Gives exact 24 registers (`16` accumulators + `4` `B` + `4` `A`) without saving/restoring `d8..d15`.
- **Save/restore `X19..X27` + `X14` in stub prologue/epilogue**: Preserves full AAPCS64 callee-saved GPRs and returns `C` tensor pointer in `X0`.
- **Separate module `matmul_f64_neon.vri`**: Keeps `matmul.vri` smaller and honors Vir clean-code modularity.

## 7. Implementation Plan

- **Phase 1:** Create `compiler/src/lower/lir_codegen/rt_stubs_math/matmul_f64_neon.vri` with modular emitters (`patch_cond_branch`, `emit_f64_4x8_microkernel`, `emit_f64_row_tails`, `emit_arm64_matmul_f64_neon_kernel`), register in `compiler/module.list`, and wire into `matmul.vri`.
- **Phase 2:** 3-stage bit-exact self-host bootstrap (`S1 -> S2 -> S3`, `-j 8` and `-j 1`).
- **Phase 3:** Run existing tensor/FMA tests (`fma_f64_cancellation_e2e.vri`, `tensor_f64_matmul_bench.vri`), add registered odd/rectangular/large regression test, and benchmark `1024×1024` `tensor **` and `tensor ><` on Apple M2.

## 8. Compatibility

100% ABI- and bit-exact FMA compatible with existing `tensor **` and `tensor ><` callers.

## 9. Migration

None required.

## 10. Validation Plan

- 3-stage bit-exact bootstrap (`S2 == S3`).
- `tests/strict_v2/fma_f64_cancellation_e2e.vri` and all tensor tests via `./run_tests.sh`.
- New registered regression test covering `1×1`, `3×5×7`, `4×8`, `5×9×13`, `17×19×23`, `65×67×69`, and `129×131×127` matrices.
- Apple M2 `1024×1024` `f64` `tensor **` and `tensor ><` benchmark confirming `<= 140 ms` (`>= 15 GFLOP/s`, `>= 2.5×` over `356 ms` baseline).

## 11. Risks

- Manual ARM64 branch-offset patching across larger emitters: mitigated by small helper functions (`patch_bge`, `patch_bne`, `patch_cbz`) and immediate disassembly + exhaustive odd/rectangular dimension tests across `K = 0..131`.

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0159` commit via `git revert`.

## 13. Exit Criteria

- All acceptance criteria in `VIRC-ISS-0159` met with direct evidence.
- `./paper registry --check` and `./paper validate` clean.

## 14. Related Papers

- `VIRC-ISS-0159`
- `VIRC-ISS-0017`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Initial plan created and approved for `VIRC-ISS-0159`. |
| 2026-12-16 | Completed and verified in `virc 2026.2.80` (`VIRC-RPT-0166`). |
| 2026-12-16 | Linked VIRC-RPT-0166 |
