---
id: "VIRC-RPT-0208"
type: "REPORT"
domain: "VIRC"
title: "Verification of VIRC-ISS-0201 (Win64 XMM6-XMM15 Callee-Save Preservation Across Calls)"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0176"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "win64-abi"
  - "xmm"
  - "verification"
---

# VIRC-RPT-0208 — Verification of VIRC-ISS-0201 (Win64 XMM6-XMM15 Callee-Save Preservation Across Calls)

## 1. Executive Summary

Resolved `VIRC-ISS-0201` (`virc 2026.2.121`, 3-stage bit-exact bootstrap). Fixed `lir_func_set_fp_save_mask` in `compiler/src/ir/lir/lir.vri` and added direct `XMM6`–`XMM15` operand scanning (`lir_to_mc_x86_scan_win64_fp_save_mask`) in `compiler/src/lower/lir_to_mc/x86_64.vri`. Verified live on physical Windows 11 x86-64 (`vir-windows`) and WSL2 Linux x86-64 across `-O0`, `-O1`, `-O2`, `-O3`.

## 2. Source Issues

- `VIRC-ISS-0201`

## 3. Source Plans

- `VIRC-PLN-0176`

## 4. Implementation Summary

- `compiler/src/ir/lir/lir.vri:450-453`: changed `(f as LirFunc).fp_save_mask = mask` to `let lf = f as LirFunc; lf.fp_save_mask = mask`.
- `compiler/src/lower/lir_to_mc/x86_64.vri`: added `lir_to_mc_x86_scan_win64_fp_save_mask(blocks, n_blocks)` and ORed it into `fp_save_mask` for `TargetABI.Windows_AMD64`.
- Added regression test `tests/windows_conformance/test_win64_xmm_callee_save.vri` exercising 6+ live `float` locals across nested `float`-returning calls, loops, and multi-float `Rect` struct construction.

## 5. Changes by Component

- `compiler/src/ir/lir/lir.vri`
- `compiler/src/lower/lir_to_mc/x86_64.vri`
- `compiler/src/main/driver/config.vri`, `compiler/version.json`, `compiler/generated/virc.vri`
- `tests/windows_conformance/test_win64_xmm_callee_save.vri`

## 6. Deviations from Plan

None.

## 7. Verification

- **PE32+ Disassembly (`objdump -d`):** Confirmed `movdqu %xmm6, -0x38(%rbp)` .. `movdqu %xmm13, -0x128(%rbp)` prologue saves and matching epilogue restores in every function touching `XMM6`–`XMM15`.
- **Physical Windows 11 x86-64 (`vir-windows`, `--target windows-x86_64`):**
  - `-O0`, `-O1`, `-O2`, `-O3` all printed `336 / 66 / 726 / 1977 / XMM_CALLEE_SAVE_OK` (`4/4 PASS`).
- **WSL2 Linux x86-64 (`vir-windows`, `--target linux-x86_64`):**
  - `-O0`, `-O1`, `-O2`, `-O3` all printed `336 / 66 / 726 / 1977 / XMM_CALLEE_SAVE_OK` (`4/4 PASS`).
- **3-stage bit-exact self-host bootstrap (`virc 2026.2.121`):** `BIT-EXACT 2026.2.121` (7,106,212 bytes code).
- **`./bin/vir-test` (macOS ARM64):** `120 PASS / 0 FAIL / 2 BLOCKED / 122 TOTAL`.

## 8. Acceptance Criteria

- [x] Root cause identified and documented in `VIRC-PLN-0176`.
- [x] Live `float` locals across nested `float`-returning calls and multi-float struct construction produce exact values on `windows-x86_64` and `linux-x86_64` across `-O0`..`-O3`.
- [x] Dedicated regression test `tests/windows_conformance/test_win64_xmm_callee_save.vri` added and executed on physical Windows 11 x86-64.
- [x] Compiler version bumped to `2026.2.121` and `./paper validate` passes with 0 errors.

## 9. Known Limitations

None.

## 10. Remaining Work

None.

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- Issue: `VIRC-ISS-0201`
- Plan: `VIRC-PLN-0176`

## 13. Revision History

- 2026-12-22: Created and accepted.
