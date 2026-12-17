---
id: "VIRC-RPT-0174"
type: "REPORT"
domain: "VIRC"
title: "ARM64 caller-saved register allocation for non-call-crossing VRegs and scaled-index STR_REG_LSL3"
status: "ACCEPTED"
created: "2026-12-17"
updated: "2026-12-17"
owners:
  - "compiler"
components:
  - "ir/lir"
  - "target/lir_target_desc"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0165"
  plans:
    - "VIRC-PLN-0144"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "regalloc"
  - "caller-saved"
  - "peephole"
  - "performance"
---

# VIRC-RPT-0174 — ARM64 caller-saved register allocation for non-call-crossing VRegs and scaled-index STR_REG_LSL3

## 1. Executive Summary

Implemented and verified both ARM64 backend optimizations in `virc 2026.2.87` (3-stage bit-exact self-host bootstrap `db30e3440ff533c5...`):

1. **ARM64 caller-saved GPR allocation (`x8, x11..x15`)**: Expanded ARM64 IRC from 8 to 14 GPRs (`x20..x27` callee-saved + `x8, x11, x12, x13, x14, x15` caller-saved for VRegs whose live ranges never touch or cross a `Call`, `TailCall`, `SetArg`, non-marker `Intrinsic`, `Pow`, `MatMul`, `Fma`, or vector op). Zero-emission marker intrinsics (`MIR_INTR_NOP_MARKER`, etc.) no longer falsely mark VRegs as call-crossing.
2. **ARM64 scaled-index `LDR_REG_LSL3` / `STR_REG_LSL3` forwarding & dead `lsl`/`add` pruning**: Added per-block `lsl #3 + add` address tracking in `arm64/peephole.vri`, rewriting both `ARM64_LDR_UOFF` and `ARM64_STR_UOFF` (even on multi-use addresses shared by load + store) into `[base, idx, lsl #3]` and pruning dead `lsl`/`add` instructions.

On Apple M2 (`-O3`, Fannkuch-redux `n = 10`, 2 warmup + 10 interleaved runs):
- **Spills in main loop**: dropped from **`58`** to **`22`** (**`0` spills** in the inner swap loop `LBB_3_26`, down from `6` per iteration).
- **Runtime**: dropped from **`216.42 ms` median (`1.32×` of C++)** to **`178.72 ms` median / `176.78 ms` min (`1.09×` of `clang++ -O3` `163.73 ms`, faster than Rust `181.86 ms`)**, with standard deviation dropping from `±18.83 ms` to `±5.89 ms`.
- **Self-host `virc` binary size**: shrank by another **`-131,328` bytes** (`10,210,927 -> 10,079,599` bytes across 8,984 functions).

## 2. Source Issues

- `VIRC-ISS-0165`

## 3. Source Plans

- `VIRC-PLN-0144`

## 4. Implementation Summary

- Updated `target_desc_color_to_phys` (`compiler/src/target/lir_target_desc.vri`) and `resolve_mc_reg` (`compiler/src/lower/lir_to_mc/common.vri`) to map ARM64 colors `8..13 -> x8, x11, x12, x13, x14, x15`.
- Updated `lir_compute_liveness` (`compiler/src/ir/lir/lir_liveness.vri`) to exclude zero-emission markers, `MIR_INTR_ERX`, and `MIR_INTR_PARAM` from `calls`, include `SetArg`/`TailCall`/`Pow`/`MatMul`/`Fma`/`VLoad..Shuffle`, and mark `crosses_call = 1` inclusively on `[st, en]`.
- Updated `lir_irc_round` (`compiler/src/ir/lir/lir_regalloc_color.vri`) to propagate `root_crosses_call` across coalesced aliases and allocate caller-saved colors `8..13` first for non-call-crossing nodes on ARM64 (falling back to `0..7`).
- Added `arm64_peep_fold_scaled_lsl3` in `compiler/src/lower/lir_to_mc/arm64/peephole.vri` and generalized `arm64_peep_reg_dead_depth` to follow up to 2 local `B` hops and conditional branch splits across `LABEL_DEF`.
- Bumped compiler version to `2026.2.87` in `compiler/src/main/driver/config.vri`.

## 5. Changes by Component

### `compiler/src/target/lir_target_desc.vri` & `compiler/src/lower/lir_to_mc/common.vri`
- change: Map ARM64 colors `8..13` to `x8, x11, x12, x13, x14, x15`.
- reason: Provide 6 additional caller-saved GPRs strictly disjoint from argument (`x0..x7`), scratch (`x9, x10, x16, x17`), platform (`x18`), `erx` (`x19`), and frame/arena (`x28..x31`) registers.
- impact: ARM64 GPR palette expands from 8 to 14 registers.

### `compiler/src/ir/lir/lir_liveness.vri` & `compiler/src/ir/lir/lir_regalloc_color.vri`
- change: Precise inclusive `[st, en]` clobber tracking and caller-saved-first coloring in `lir_irc_round`.
- reason: Eliminate stack spills in call-free hot loops and reduce callee-saved pressure across all ARM64 functions.
- impact: Fannkuch main loop spills drop `58 -> 22` (`0` in swap loop); self-host `virc` shrinks by `-131,328` bytes.

### `compiler/src/lower/lir_to_mc/arm64/peephole.vri`
- change: Added `arm64_peep_fold_scaled_lsl3` (`ARM64_LDR_REG_LSL3` / `ARM64_STR_REG_LSL3` forwarding + dead `lsl`/`add` pruning) and multi-hop `arm64_peep_reg_dead_depth`.
- reason: Fold `lsl #3 + add` into scaled-index loads and stores even on multi-use addresses.
- impact: All 3 hot loops of Fannkuch (`copy`, `swap`, `rotate`) emit direct `[base, idx, lsl #3]` loads and stores.

## 6. Deviations from Plan

- No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| 3-stage self-host bootstrap (`virc 2026.2.87`, `-O2 -j 4`) | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` (`sha256: db30e3440ff533c5...`, `-131,328` bytes smaller binary) |
| Fannkuch-redux (`n = 10`, Apple M2, 2 warmup + 10 interleaved runs vs `clang++ -O3`) | PASS | `73196 38`, `178.72 ms` median / `176.78 ms` min (`1.09×` of C++ `163.73 ms`, down from `216.42 ms` / `1.32×`) |
| Fannkuch-redux ARM64 disassembly (`-O3 -S`) | PASS | Main loop spills `58 -> 22`; swap loop `LBB_3_26` `0` spills and 4/4 `ldr`/`str [base, idx, lsl #3]` |
| `./run_tests.sh 6` (Functions, Recursion, TCO) | PASS | `44/44 PASS` (`100% PASS`) |
| `./paper registry --check && ./paper validate` | PASS | Zero VPS errors/warnings |

## 8. Acceptance Criteria

| Criterion | Status | Evidence |
|---|---|---|
| ARM64 IRC allocates `x8, x11..x15` to non-call-crossing VRegs and passes `lir_verifier` | PASS | 8,984 self-host functions + Group 6 (`44/44 PASS`) pass `lir_verifier` with zero `[E-RA-03]`/`[E-RA-04]` errors |
| Scaled-index `LDR_REG_LSL3` / `STR_REG_LSL3` forwarding & dead `lsl`/`add` pruning | PASS | Verified on all 3 hot loops of `fannkuch.vri` |
| Major Fannkuch-redux speedup and spill reduction | PASS | `216.42 ms -> 178.72 ms` (`1.32× -> 1.09×` of C++), spills `58 -> 22` (`0` in swap loop) |
| 3-stage bit-exact bootstrap & Group 6 100% PASS | PASS | `STAGE2_STAGE3_BIT_EXACT_MATCH` and `44/44 PASS` |

## 9. Known Limitations

- Equivalent caller-saved register allocation and SIB store folding on x86-64 are tracked under `VIRC-ISS-0161`.

## 10. Remaining Work

- None for `VIRC-ISS-0165`.

## 11. Conclusion

`READY_FOR_CLOSE`

`VIRC-ISS-0165` passes all verification gates with a `1.21×` speedup on Fannkuch-redux (`1.32× -> 1.09×` vs `clang++ -O3`), `-131,328` bytes self-host binary reduction, 3-stage bit-exact bootstrap, and `44/44 PASS` in Group 6.

## 12. Related Papers

- `VIRC-ISS-0164`
- `VIRC-ISS-0165`
- `VIRC-PLN-0144`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Accepted verification report for `VIRC-ISS-0165` (`virc 2026.2.87`) |
