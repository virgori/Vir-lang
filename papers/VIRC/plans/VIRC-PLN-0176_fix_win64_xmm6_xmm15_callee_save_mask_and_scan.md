---
id: "VIRC-PLN-0176"
type: "PLAN"
domain: "VIRC"
title: "Fix Win64 XMM6-XMM15 Callee-Save Mask Propagation and Direct Operand Scan"
status: "COMPLETED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "compiler/src/ir/lir"
  - "compiler/src/lower/lir_to_mc/x86_64"
related:
  issues:
    - "VIRC-ISS-0201"
  plans: []
  reports:
    - "VIRC-RPT-0208"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "win64-abi"
  - "xmm"
  - "regalloc"
---

# VIRC-PLN-0176 — Fix Win64 XMM6-XMM15 Callee-Save Mask Propagation and Direct Operand Scan

## 1. Objective

Eliminate silent corruption of live `float` locals across calls on `windows-x86_64` by ensuring Win64 callee-saved `XMM6`–`XMM15` registers are always saved in prologue and restored in every epilogue whenever used.

## 2. Source Issues

- `VIRC-ISS-0201`

## 3. Scope

- `compiler/src/ir/lir/lir.vri` (`lir_func_set_fp_save_mask`)
- `compiler/src/lower/lir_to_mc/x86_64.vri` (`lir_to_mc_x86_scan_win64_fp_save_mask`)
- `compiler/src/main/driver/config.vri`, `compiler/version.json` (`2026.2.121`)
- `tests/windows_conformance/test_win64_xmm_callee_save.vri`

## 4. Current Architecture

`fp_alloc.vri` allocates Win64 `float` vregs into `XMM6`–`XMM15` and computes `save_mask = lirFpRecordSaveMask(fp_color, n_vregs)`, then calls `lir_func_set_fp_save_mask(func_obj, save_mask)`. However, `lir.vri:451` wrote `(f as LirFunc).fp_save_mask = mask` (field assignment directly on a cast expression), which silently failed to write `fp_save_mask`, leaving `lir_func_fp_save_mask(func_obj) == 0` in `x86_64.vri:533`. As a result, every Win64 callee using `XMM6`–`XMM15` omitted `movdqu` prologue saves and epilogue restores, clobbering caller live `float` locals.

## 5. Proposed Architecture

1. Bind `let lf = f as LirFunc` before `lf.fp_save_mask = mask` in `lir_func_set_fp_save_mask` (matching `lir_func_set_vec_alloc`).
2. Add `lir_to_mc_x86_scan_win64_fp_save_mask(blocks, n_blocks)` in `x86_64.vri` (mirroring ARM64's `lir_to_mc_arm64_scan_fp_save_mask`) and OR it with `lir_func_fp_save_mask(func_obj)` on `TargetABI.Windows_AMD64` so no `PhysRegFloat(6..15)` operand can ever bypass Win64 callee-save.

## 6. Design Decisions

Defense-in-depth (fixing `lir_func_set_fp_save_mask` AND scanning LIR operands directly in `x86_64.vri`) guarantees Win64 ABI compliance even if a future pass rewrites `LirFunc` or introduces `XMM6`–`XMM15` operands after `fp_alloc`.

## 7. Implementation Plan

1. Fix `lir_func_set_fp_save_mask` in `compiler/src/ir/lir/lir.vri`.
2. Add `lir_to_mc_x86_scan_win64_fp_save_mask` in `compiler/src/lower/lir_to_mc/x86_64.vri`.
3. Bump `virc` to `2026.2.121`, sync `virc.vri`, and perform a 3-stage bit-exact bootstrap.
4. Add `tests/windows_conformance/test_win64_xmm_callee_save.vri` and verify on physical Windows 11 x86-64 (`-O0`..`-O3`), WSL2 Linux x86-64 (`-O0`..`-O3`), and macOS ARM64 (`vir-test`).

## 8. Compatibility

Strictly improves Win64 ABI compliance; no breaking changes.

## 9. Migration

None required.

## 10. Validation Plan

- Inspect `objdump -d` of Windows PE binary to confirm `movdqu %xmm6..%xmm13, -0x..(%rbp)` in prologue and matching restores in epilogue.
- Execute `test_win64_xmm_callee_save` at `-O0`, `-O1`, `-O2`, `-O3` on physical Windows 11 x86-64 (`vir-windows`) and WSL2 Linux x86-64.
- Run full `./bin/vir-test` on macOS ARM64 (`120/120 PASS`).

## 11. Risks

Low; `x86_64.vri` prologue/epilogue `movdqu` slots and 16-byte stack alignment were already implemented and verified.

## 12. Rollback Strategy

Revert the `VIRC-ISS-0201` commit.

## 13. Exit Criteria

- `test_win64_xmm_callee_save` passes at `-O0`..`-O3` on physical Windows 11 x86-64 and Linux x86-64.
- 3-stage bit-exact bootstrap (`virc 2026.2.121`) and `vir-test` pass with 0 regressions.

## 14. Related Papers

- Issue: `VIRC-ISS-0201`
- Report: `VIRC-RPT-0208`

## 15. Revision History

- 2026-12-22: Created and completed.
