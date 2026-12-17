---
id: "VIRC-PLN-0144"
type: "PLAN"
domain: "VIRC"
title: "ARM64 caller-saved register allocation for non-call-crossing VRegs and scaled-index STR_REG_LSL3"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0174"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "regalloc"
  - "caller-saved"
  - "peephole"
---

# VIRC-PLN-0144 — ARM64 caller-saved register allocation for non-call-crossing VRegs and scaled-index STR_REG_LSL3

## 1. Objective

Expand ARM64 GPR allocation from 8 to 14 registers (`x20..x27` + caller-saved `x8, x11..x15` for non-call-crossing VRegs) and add general scaled-index `ARM64_LDR_REG_LSL3` / `ARM64_STR_REG_LSL3` address folding in `peephole.vri`.

## 2. Source Issues

- `VIRC-ISS-0165`

## 3. Scope

- `compiler/src/target/lir_target_desc.vri`
- `compiler/src/ir/lir/lir_liveness.vri`
- `compiler/src/ir/lir/lir_regalloc_color.vri`
- `compiler/src/lower/lir_to_mc/common.vri`
- `compiler/src/lower/lir_to_mc/arm64/peephole.vri`
- `compiler/src/main/driver/config.vri` (`2026.2.87`)

## 4. Current Architecture

- `lir_liveness.vri` marks `calls` on every `Call` and every `Intrinsic` (including zero-emission markers like `MIR_INTR_NOP_MARKER`) and checks strictly `(st, en)`.
- `lir_regalloc_color.vri` allocates only `K = 8` colors (`x20..x27`) on ARM64.
- `peephole.vri` does not forward `lsl #3 + add` addresses into `ARM64_LDR_REG_LSL3` / `ARM64_STR_REG_LSL3`.

## 5. Proposed Architecture

1. **Precise clobber tracking (`lir_liveness.vri`)**:
   - Exclude zero-emission marker intrinsics (`24..29, 56, 59, 61, 62`) and `MIR_INTR_ERX` (`35`) / `MIR_INTR_PARAM` (`100`) from `calls`; include `Call` (8), `TailCall` (27), `SetArg` (16), all other `Intrinsic` (17), and `Pow`/`MatMul`/`Fma`/`VLoad..Shuffle` (24..35).
   - Mark `iv.crosses_call = 1` inclusively whenever a clobbering op exists at `st <= c_pos <= en`.
2. **ARM64 caller-saved color palette (`lir_target_desc.vri`, `lir_regalloc_color.vri`, `common.vri`)**:
   - Map ARM64 colors `8..13 -> x8, x11, x12, x13, x14, x15`.
   - Propagate `root_crosses_call` across IRC coalesced aliases.
   - In `lir_irc_round` Phase 6 (Assign Colors), allow `K_max = 14` on ARM64: for `root_crosses_call == 0`, try caller-saved colors `8..13` first, then `0..7`; for `root_crosses_call == 1`, use `0..7` only.
3. **ARM64 scaled-index load/store forwarding (`peephole.vri`)**:
   - Track per-block `lsl r, rIdx, #3` and `add r, rBase, rShift` mappings, rewrite `ldr/str rVal, [rAddr, #0]` to `ARM64_LDR_REG_LSL3` / `ARM64_STR_REG_LSL3`, and delete now-dead `lsl`/`add` instructions.

## 6. Design Decisions

- Exclude `x9, x10, x16, x17` (scratch), `x0..x7` (args), `x18` (platform), `x19` (`erx`), `x28..x31` (arena/frame/sp) from the caller-saved palette so zero lowering conflicts can occur.
- Use inclusive `[st, en]` clobber checking so no VReg in `x8, x11..x15` can ever be an operand of a clobbering intrinsic/vector op.

## 7. Implementation Plan

1. Add scaled-index `LDR_REG_LSL3` / `STR_REG_LSL3` forwarding & dead `lsl`/`add` pruning in `peephole.vri`.
2. Update `lir_target_desc.vri`, `lir_liveness.vri`, `lir_regalloc_color.vri`, and `common.vri` for ARM64 caller-saved allocation.
3. Bump `config.vri` to `2026.2.87`, run 3-stage bit-exact bootstrap, benchmark Fannkuch-redux, and run regression suites.

## 8. Compatibility

- 100% ABI-compliant on macOS/Linux/Windows ARM64; zero impact on x86-64/RISC-V/Wasm32.

## 9. Migration

- Automatic at `-O1`/`-O2`/`-O3`.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap (`cmp -s virc_s2 virc_s3`).
- `fannkuch.vri` correctness (`73196 38`), disassembly spill count, and 10-run benchmark vs `clang++ -O3`.
- `./run_tests.sh 6` and `./run_tests.sh 26` (array/vector/AI stress suite).

## 11. Risks

- Any lowering path that secretly writes `x8, x11..x15` inside a non-clobbering op would corrupt a live caller-saved VReg; audited all of `arm64.vri` and `alu_mem.vri` to confirm zero uses of `x8, x11..x15` outside `STP_D_PRE` (FP `d8..d15`).

## 12. Rollback Strategy

- Revert the single commit for `VIRC-ISS-0165`.

## 13. Exit Criteria

- 3-stage bit-exact bootstrap passes, regression suites pass, and Fannkuch-redux latency and spill count drop substantially.

## 14. Related Papers

- `VIRC-ISS-0165`

## 15. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Approved implementation plan for `VIRC-ISS-0165` |
| 2026-12-17 | Linked VIRC-RPT-0174 |
