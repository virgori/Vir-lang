---
id: "VIRC-ISS-0165"
type: "ISSUE"
domain: "VIRC"
title: "ARM64 caller-saved register allocation for non-call-crossing VRegs and scaled-index STR_REG_LSL3"
status: "CLOSED"
severity: "S3"
priority: "P2"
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
    - "VIRC-ISS-0164"
    - "VIRC-ISS-0167"
    - "VIRC-ISS-0168"
    - "VIRC-ISS-0171"
  plans:
    - "VIRC-PLN-0144"
  reports:
    - "VIRC-RPT-0174"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "regalloc"
  - "caller-saved"
  - "peephole"
  - "performance"
---

# VIRC-ISS-0165 — ARM64 caller-saved register allocation for non-call-crossing VRegs and scaled-index STR_REG_LSL3

## 1. Summary

ARM64 integer/array loops (e.g. Fannkuch-redux, Sieve, Quicksort) suffer heavy stack spilling and redundant address arithmetic because (1) IRC only allocates 8 callee-saved registers (`x20..x27`) even for VRegs that never cross a call or clobbering intrinsic, and (2) `LirOp.Store` / multi-use `lsl #3 + add` addresses are not folded into ARM64 `[base, idx, lsl #3]` (`ARM64_LDR_REG_LSL3` / `ARM64_STR_REG_LSL3`).

## 2. Context

In Benchmarks Game Fannkuch-redux (`n = 10`, Apple M2), `virc 2026.2.86 -O3` runs in `216.42 ms` median vs `163.68 ms` for `clang++ -O3` (`1.32×` slower). Disassembly of `fannkuch.vri` shows **58 `ldur`/`stur` stack spills** inside the call-free main loop and **21 instructions (6 stack spills)** per iteration of the inner swap loop `perm[lo..hi]`.

## 3. Expected Behavior

- ARM64 IRC allocates 6 additional caller-saved, non-argument, non-scratch registers (`x8, x11..x15`, total 14 GPRs) to VRegs whose live ranges never touch or cross a `Call`, `TailCall`, non-marker `Intrinsic`, `Pow`, `MatMul`, `Fma`, or vector op.
- ARM64 MC peephole forwards `lsl #3 + add` addresses into both `ARM64_LDR_REG_LSL3` and `ARM64_STR_REG_LSL3` (even when the address is shared by load + store) and removes now-dead `lsl`/`add` instructions.

## 4. Actual Behavior

- `lir_liveness.vri` treats no-op `MIR_INTR_NOP_MARKER` intrinsics as call clobbers, and `lir_regalloc_color.vri` caps ARM64 coloring to `K = 8` (`x20..x27`).
- `LirOp.Store` never emits `ARM64_STR_REG_LSL3`, and multi-use `lsl #3 + add` addresses are not folded into `ARM64_LDR_REG_LSL3` / `ARM64_STR_REG_LSL3`.

## 5. Reproduction

Compile `fannkuch.vri` with `./bin/virc -O3 -S` and count `ldur`/`stur` spills and inner swap loop instructions in `_main`.

## 6. Evidence

- `virc 2026.2.86 -O3` on Fannkuch-redux (`n = 10`, Apple M2): `216.42 ms` median (`1.32×` slower than `clang++ -O3` `163.68 ms`), 58 `ldur`/`stur` instructions in the `done == 0` loop, 21 instructions in `LBB_3_26`.

## 7. Impact

Every integer/array-heavy Vir program on ARM64 suffers unnecessary stack spills and extra address-calculation instructions when live variables exceed 8.

## 8. Scope

- `compiler/src/target/lir_target_desc.vri`
- `compiler/src/ir/lir/lir_liveness.vri`
- `compiler/src/ir/lir/lir_regalloc_color.vri`
- `compiler/src/lower/lir_to_mc/common.vri`
- `compiler/src/lower/lir_to_mc/arm64/peephole.vri`

## 9. Preliminary Analysis

`x8, x11, x12, x13, x14, x15` are disjoint from ARM64 argument registers (`x0..x7`), ALU/memory scratch registers (`x9, x10, x16, x17`), platform register (`x18`), `erx` (`x19`), callee-saved (`x20..x27`), and frame/arena registers (`x28..x31`). Recording all clobbering ops inclusively on `[st, en]` in `lir_liveness.vri` makes caller-saved allocation provably sound.

## 10. Acceptance Criteria

- ARM64 IRC allocates colors `8..13 -> x8, x11..x15` to non-call-crossing VRegs (preferring caller-saved first) and passes `lir_verifier` (`[E-RA-03]`/`[E-RA-04]`).
- ARM64 MC peephole folds `lsl #3 + add + ldr/str` into `ARM64_LDR_REG_LSL3` / `ARM64_STR_REG_LSL3` and removes dead `lsl`/`add`.
- Fannkuch-redux (`n = 10`) on Apple M2 achieves dramatic spill reduction and speedup toward/past `clang++ -O3` (`163.68 ms`).
- 3-stage bit-exact self-host bootstrap (`virc 2026.2.87`) and regression suites pass 100%.

## 11. Related Papers

- `VIRC-ISS-0164`
- `VIRC-PLN-0144`

## 12. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-17 | compiler | Opened `VIRC-ISS-0165` from Fannkuch-redux ARM64 disassembly analysis |
| 2026-12-17 | Linked VIRC-RPT-0174 |
| 2026-12-17 | Linked VIRC-ISS-0168 |
| 2026-12-17 | Linked VIRC-ISS-0171 |
