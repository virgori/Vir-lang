---
id: "VIRC-RPT-0188"
type: "REPORT"
domain: "VIRC"
title: "Verify MIR multi-block inlining PHI index fix and native x86-64 sqrtsd across Linux ELF and Windows PE"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "ir/mc"
  - "backend/opt_backend"
  - "backend/codegen_x86"
  - "backend/mc_encoder_x86_64"
  - "lower/lir_to_mc/x86_64"
  - "pipeline"
related:
  issues:
    - "VIRC-ISS-0179"
  plans:
    - "VIRC-PLN-0158"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "windows"
  - "inlining"
  - "phi"
  - "sqrt"
  - "sqrtsd"
---

# VIRC-RPT-0188 — Verify MIR multi-block inlining PHI index fix and native x86-64 sqrtsd across Linux ELF and Windows PE

## 1. Executive Summary

`VIRC-ISS-0179` is resolved and verified live on `vir-windows` (Intel Core i5-1235U, WSL2 Debian `linux-x86_64` and native `windows-x86_64`) and macOS ARM64 (`virc 2026.2.101`):
- Both x86-64 `-O3` infinite loops (`tail_call_mutual_and_tre_e2e.vri` and `mir_inline_multiblock_and_f64_leaf_e2e.vri`) were caused by a single root cause: `mir_opt_inline_multi_block_at` dropped PHI latch edges when inlining TRE-reduced functions whose `mir_phi_incoming_blocks` store vector indices `[0, 2]` while `recursion_reduce.vri` emitted sparse block IDs `[0, 9, 10, 11]`. Fixing both passes eliminated the self-loops completely (`100%` PASS across `-O1..-O3` for TCO and `-O0..-O3` for multi-block inlining on both Linux ELF and Windows PE).
- Native x86-64 SSE2 `sqrtsd` lowering (`MCOpcode.X86_64_SQRTSD_XX`, `F2 0F 51 /r`) for `MIR_INTR_FSQRT = 122` works across `-O0..-O3`, eliminating Windows PE `E3104` on `math.sqrt` so `entity_sroa`, `raytrace.vri`, and `nbody.vri` compile and execute bit-exact on both `windows-x86_64` and `linux-x86_64`.

## 2. Source Issues

- `VIRC-ISS-0179`

## 3. Source Plans

- `VIRC-PLN-0158`

## 4. Implementation Summary

1. Fixed `mir_opt_inline_multi_block_at` (`compiler/src/ir/mir/opt/inlining.vri`) to resolve `oibs[ik]` as a block-vector index whenever `0 <= ob < n_cb` (matching Vir MIR's canonical vector-index PHI convention) and match `orig_bid || b_idx` when retargeting caller PHIs.
2. Updated `compiler/src/ir/mir/opt/recursion_reduce.vri` (`mir_opt_recursion_reduce` and `mir_rr_reduce_binary`) to emit dense block IDs `0, 1, 2, 3` when replacing the full block vector.
3. Added `MCOpcode.X86_64_SQRTSD_XX = 363` across `mc.vri`, `mc_verify.vri`, `mc_printer/inst_x86.vri`, `codegen_x86.vri` (`x86_emit_sqrtsd_xx`), `mc_encoder_x86_64.vri`, and `lower/lir_to_mc/x86_64/intrinsics_core.vri`.
4. Enabled `opt_backend_lower_arm64_fsqrt` in `opt_backend.vri` for both `TargetArch.ARM64` and `TargetArch.X86_64` at all optimization levels (`-O0..-O3`).
5. Exempted 1-arg `sqrt` from the Windows ABI `E3104` FFI rejection in `compiler/src/pipeline.vri` since it lowers natively to hardware `sqrtsd`/`fsqrt`.
6. Bumped compiler version to `2026.2.101` in `compiler/src/main/driver/config.vri`.

## 5. Changes by Component

### `compiler/src/ir/mir/opt/inlining.vri` & `compiler/src/ir/mir/opt/recursion_reduce.vri`
- change: Accept valid block-vector indices `0 <= ob < n_cb` directly when cloning callee PHIs; emit dense block IDs `0..3` in TRE reductions.
- reason: Sparse block IDs `[0, 9, 10, 11]` caused `inlining.vri` to drop the loop-latch PHI edge, making SCCP fold the loop into an infinite self-jump (`jmp .LBB_0_120` / `jmp .LBB_0_142`).
- impact: Restores exact loop semantics across all whole-program inlined TRE loops.

### `compiler/src/ir/mc/{mc.vri,mc_verify.vri,mc_printer/inst_x86.vri}`, `compiler/src/backend/{codegen_x86.vri,mc_encoder_x86_64.vri,opt_backend.vri}`, `compiler/src/lower/lir_to_mc/x86_64/intrinsics_core.vri`, `compiler/src/pipeline.vri`
- change: End-to-end native `sqrtsd` lowering for `MIR_INTR_FSQRT = 122` on x86-64 at `-O0..-O3` and Windows PE FFI-contract exemption for `sqrt`.
- reason: Windows PE rejected `import sqrt from math` with `E3104` and x86-64 lacked native hardware `sqrtsd` lowering.
- impact: `nbody.vri` emits `2` hardware `sqrtsd` instructions (`objdump -d` verified), and `entity_sroa`, `raytrace.vri`, and `nbody.vri` compile and pass bit-exact on Windows PE and Linux ELF at `-O0` and `-O3`.

## 6. Deviations from Plan

No material deviations from `VIRC-PLN-0158`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 3-stage bit-exact self-host bootstrap | PASS | `cmp -s ./bin/virc_s2 ./bin/virc_s3` (`BIT_EXACT_OK 8864815`, `virc 2026.2.101`) |
| `benchmarks/suite/vm/vm.vri` `-O0..-O3` gate | PASS | `1679159690` across `-O0`, `-O1`, `-O2`, `-O3` |
| `objdump -d /tmp/nbody_x86_bin \| grep -c sqrtsd` | PASS | `2` hardware `sqrtsd` instructions emitted |
| WSL2 `linux-x86_64` `mir_inline_multiblock_and_f64_leaf_e2e` (`-O0..-O3`) | PASS | `4/4` PASS (`rc=0`, `3–5 ms`, `6045360` bit-exact with macOS) |
| WSL2 `linux-x86_64` `tail_call_mutual_and_tre_e2e` (`-O1..-O3`) | PASS | `3/3` PASS (`rc=0`, `12–17 ms`, `PASS tail_call_mutual_and_tre_e2e`; `-O0` cleanly reports stack overflow as expected without TCO) |
| WSL2 `linux-x86_64` `entity_sroa`, `raytrace`, `nbody` (`-O0`, `-O3`) | PASS | `6/6` PASS (`1000 674 42`, `652620 99516626` `74 ms`, `-169075163 -169083133`) |
| Native `windows-x86_64` `mir_inline_multiblock_and_f64_leaf_e2e` (`-O0..-O3`) | PASS | `4/4` PASS (`rc=0`, `6045360` bit-exact) |
| Native `windows-x86_64` `tail_call_mutual_and_tre_e2e` (`-O1..-O3`) | PASS | `3/3` PASS (`rc=0`, `PASS tail_call_mutual_and_tre_e2e`) |
| Native `windows-x86_64` `entity_sroa`, `raytrace`, `nbody` (`-O0`, `-O3`) | PASS | `6/6` PASS (`1000 674 42`, `652620 99516626`, `-169075163 -169083133`, zero `E3104`) |

### Regression
- macOS ARM64 self-host determinism and JumpTable `vm.vri` (`-O0..-O3`) verified intact.

### Conformance
- Bit-exact IEEE-754 outputs match macOS ARM64 across both Linux ELF and Windows PE32+.

## 8. Acceptance Criteria

- [x] `tail_call_mutual_and_tre_e2e.vri` and `mir_inline_multiblock_and_f64_leaf_e2e.vri` pass (`rc=0`, matching output) across `-O0..-O3` (`-O1..-O3` for 2M-frame TCO) on live `linux-x86_64` and `windows-x86_64` (`vir-windows`).
- [x] `math.sqrt` lowers natively to `sqrtsd` on `x86_64` so `entity_sroa`, `raytrace.vri`, and `nbody.vri` compile and pass bit-exact on both `windows-x86_64` and `linux-x86_64`.
- [x] 3-stage self-host bootstrap stays bit-exact.

## 9. Known Limitations

- `-S` text-assembly emission for files importing `extern func sqrt` still hits the generic target-FFI assembly guard (`step_backend.vri:174`) because `ffi_import_is_used("sqrt")` remains set from pass 1; direct ELF/PE binary emission works cleanly and emits hardware `sqrtsd`.

## 10. Remaining Work

- None for `VIRC-ISS-0179`. Proceed to full 4-target regression verification and official benchmarks.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0179` — Closed by this report.
- `VIRC-PLN-0158` — Completed by this report.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Accepted verification report for `VIRC-ISS-0179` (`virc 2026.2.101`). |
