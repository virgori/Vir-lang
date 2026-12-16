---
id: "VIRC-RPT-0165"
type: "REPORT"
domain: "VIRC"
title: "Native SIMD Vector Register Class in IRC Register Allocator Verification"
status: "ACCEPTED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "ir/lir"
  - "regalloc"
  - "lower/lir_to_mc"
  - "simd"
related:
  issues:
    - "VIRC-ISS-0156"
  plans:
    - "VIRC-PLN-0136"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "regalloc"
  - "arm64"
  - "x86-64"
  - "performance"
---

# VIRC-RPT-0165 — Native SIMD Vector Register Class in IRC Register Allocator Verification

## 1. Executive Summary

Implemented a native SIMD vector register class and Chaitin–Briggs/IRC graph-coloring allocator (`compiler/src/ir/lir/regalloc/vec_alloc.vri`) targeting ARM64 NEON (`v16..v31`, `K_vec = 16`) and x86-64 SysV AVX2 (`ymm6..ymm15`, `K_vec = 10`) on `virc 2026.2.79`. On `SIMD-015` (`tests/strict_v2/simd_vector_spill_call_preserve_e2e.vri`), ARM64 NEON vector memory traffic dropped **`-47.1%`** (`ldr q`: `68 -> 44`, `str q`: `34 -> 10`, `v16..v31`: `0 -> 34` ops) and x86-64 AVX2 traffic dropped **`-47.1%`** (`vmovupd`: `51 -> 27`, `vzeroupper`: `17 -> 5`, `ymm6..ymm15`: `0 -> 44` refs). Three-stage self-host bootstrap is bit-exact (`SHA-256: c8deaab0b1d76eea977e032f6b0d6a9e827eb49ad82671359dde1666df1dc1f9`) with zero compile-time or peak RAM regression (`8.52 s`, `366.8 MiB`), and both ARM64 and live `linux-x86_64` (`qemu-x86_64 -cpu max`) pass 16-live and 36-live-vector spill + call-preservation suites.

## 2. Source Issues

- `VIRC-ISS-0156`

## 3. Source Plans

- `VIRC-PLN-0136`

## 4. Implementation Summary

1. **LIR & Target Vector Register Bank:**
   - `compiler/src/ir/lir/lir.vri`: Added `LirOperandType.VRegVec = 7`, optional `LirFunc` vector allocation metadata (`vec_phys_lo`, `vec_phys_hi`, `vec_escape`), and packed `LirInstr.vec_regs` (`64`-bit bitfield carrying allocated `d_lo/d_hi`, `a_lo/a_hi`, `b_lo/b_hi`, `dst_escapes`, and exact per-vreg residency flags `need_load_a`/`need_load_b`).
   - `compiler/src/target/lir_target_desc.vri`: Added `target_desc_vec_k()` and `target_desc_vec_color_to_phys(color)` for ARM64 (`v16..v31`), x86-64 SysV (`xmm6..xmm15`/`ymm6..ymm15`), and RISC-V RVV (`v8..v23`).
2. **Vector IRC Graph-Coloring Allocator (`compiler/src/ir/lir/regalloc/vec_alloc.vri`):**
   - Fast O(blocks) pre-scan with zero allocations on scalar functions.
   - Escape & barrier analysis treating inline bump-alloc (`bid=3/49/50`) and flux header init (`bid=8/32`) as SIMD-register-preserving while preserving write-through for any escaping, cross-segment, `Load`, or scalar-spill-reloaded (`Mov StackMem`) vector vreg.
   - Chaitin–Briggs graph coloring over `K_vec` physical vector registers (`1` reg for 2-lane or 4-lane AVX2 `ymm`; `2` regs `lo/hi` for 4-lane 128-bit NEON) with graceful fallback to backing handles on spill.
   - Per-vreg ownership tracking (`cur_owner[0..31]`) stamping exact `need_load_a` / `need_load_b` bits onto each vector `LirInstr` so reused physical registers never alias stale vregs.
   - Wired into `compiler/src/ir/lir/lir_regalloc_color.vri`, `compiler/module.list`, `compiler/src/entry.vri`, and `compiler/generated/virc.vri`.
3. **Register-Resident Lowering:**
   - `compiler/src/lower/lir_to_mc/arm64/vector.vri` & `arm64.vri`: Emit 3-address NEON ops directly on IRC-assigned `v16..v31`, skipping redundant `ldr q` when `need_load == 0` and skipping `str q` when `dst_esc == 0`.
   - `compiler/src/lower/lir_to_mc/x86_64/helpers.vri` & `x86_64.vri`: Emit 3-address AVX2 ops directly on IRC-assigned `ymm6..ymm15`, skipping redundant `vmovupd` loads/stores, and flushing `vzeroupper` lazily via `x86_vec_res_flush` at barrier/block boundaries.
4. **Regression Gate:**
   - Added Section 5 to `tests/backend_convergence/test_simd_matrix_contract.sh` asserting ARM64 `v16..v31 >= 20`, `ldr q <= 48`, `str q <= 12`, x86-64 `ymm6..15 >= 20`, `vmovupd <= 28`, `vzeroupper <= 8`, plus a 36-live-vector high-pressure spill + call-preservation test across `-O0..-O3` and `--no-simd`.

## 5. Changes by Component

### `compiler/src/ir/lir/lir.vri`, `compiler/src/target/lir_target_desc.vri`, `compiler/src/ir/lir/regalloc/vec_alloc.vri`, `compiler/src/ir/lir/lir_regalloc_color.vri`
- change: Added `LirOperandType.VRegVec`, `LirInstr.vec_regs`, target vector register bank descriptors, and vector IRC graph-coloring pass with per-vreg residency tracking and scalar-spill-reload escape safety.
- reason: Keep chained SIMD vector operations resident in architectural vector registers without per-op memory reloads/stores.
- impact: `-47.1%` vector memory ops on ARM64 NEON and x86-64 AVX2 with `0` overhead on scalar self-host builds.

### `compiler/src/lower/lir_to_mc/arm64/vector.vri`, `arm64.vri`, `compiler/src/lower/lir_to_mc/x86_64/helpers.vri`, `x86_64.vri`
- change: Consumed IRC-assigned vector registers and residency flags, plus lazy `vzeroupper` flushing on x86-64 AVX2.
- reason: Emit register-resident NEON and AVX2 instructions directly from IRC output.
- impact: Verified bit-exact and runtime-exact across ARM64 and live `linux-x86_64` QEMU.

## 6. Deviations from Plan

None.

## 7. Verification

| Metric / Test | Result | Evidence |
|---|---|---|
| ARM64 NEON `SIMD-015` vector memory traffic | PASS | `ldr q`: `68 -> 44` (`-35.3%`), `str q`: `34 -> 10` (`-70.6%`), total `102 -> 54` (`-47.1%`), `v16..v31`: `0 -> 34` |
| x86-64 AVX2 `SIMD-015` vector memory traffic | PASS | `vmovupd`: `51 -> 27` (`-47.1%`), `vzeroupper`: `17 -> 5` (`-70.6%`), `ymm6..ymm15`: `0 -> 44` |
| 3-stage bit-exact self-host bootstrap (`virc 2026.2.79`, `-O2 -j 8`) | PASS | `Stage 2 == Stage 3` SHA-256 `c8deaab0b1d76eea977e032f6b0d6a9e827eb49ad82671359dde1666df1dc1f9`; `8.52 s` wall, `366.8 MiB` peak footprint |
| `bash tests/backend_convergence/test_simd_matrix_contract.sh` | PASS | All 5 sections incl. `VIRC-ISS-0156` disassembly bounds + 36-live-vector spill (`-O0..-O3` & `--no-simd`) |
| Live `linux-x86_64` AVX2 & SSE2 (`qemu-x86_64 7.0.0 -cpu max`) | PASS | `s15_avx2`, `vra36_avx2`, `vra36_sse2` all PASS (`3/3`) |
| `bash tests/test_fma_single_rounding_gate.sh` & `test_mc_roundtrip.vri` | PASS | All FMA single-rounding & MCModule roundtrip/mutation gates PASS |
| `./run_tests.sh 24`, `perf-hotspots`, `module-resolver-test`, `memory_contract -O2` | PASS | `9/9`, all hotspot gates, `20/20` (`410` modules), `150/150` PASS |
| `check_noncanonical_vir_syntax.pl`, `sync_virc.py --check`, `vir-pass-check` | PASS | `2920` canonical files, `virc.vri` synced, `0` architecture errors |

## 8. Acceptance Criteria

- [x] Dedicated vector register class represented in LIR (`LirOperandType.VRegVec`, `LirInstr.vec_regs`) and allocated by IRC (`vec_alloc.vri`) with 3-stage bit-exact self-host determinism.
- [x] Chained vector operations stay register-resident in `v16..v31` (ARM64) and `ymm6..ymm15` (x86-64 AVX2), cutting vector memory ops by `-47.1%`.
- [x] Call-clobber handling and high-pressure spill tests (16-live `SIMD-015` and 36-live `vra_36`) pass across `-O0..-O3` & `--no-simd` on ARM64 and live `linux-x86_64` QEMU.
- [x] Measurable vector memory traffic reduction verified with zero regression in self-host compile time (`8.52 s`) or peak RAM (`366.8 MiB`).

## 9. Known Limitations

- RISC-V RVV 1.0 runtime verification awaits standalone RISC-V ELF completion under `VIRC-ISS-0116`.
- Windows AMD64 conservatively keeps `target_desc_vec_k() == 0` until Win64 callee-saved `xmm6..xmm15` prologue/epilogue support is added under `VIRC-ISS-0071`.

## 10. Remaining Work

None for `VIRC-ISS-0156`.

## 11. Conclusion

`READY_FOR_CLOSE` — all acceptance criteria of `VIRC-ISS-0156` and exit criteria of `VIRC-PLN-0136` are satisfied with verified evidence.

## 12. Related Papers

- `VIRC-ISS-0156`
- `VIRC-PLN-0136`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-16 | compiler | Accepted closure report for `VIRC-ISS-0156` / `VIRC-PLN-0136` (`virc 2026.2.79`). |
