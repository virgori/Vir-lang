---
id: "VIRC-PLN-0182"
type: "PLAN"
domain: "VIRC"
title: "x86-64 32-bit ror/SIB/caller-saved GPR/branch-fusion/shrink-wrapping optimization pass"
status: "COMPLETED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler-team"
components:
  - "compiler/src/target"
  - "compiler/src/ir/lir"
  - "compiler/src/ir/mir"
  - "compiler/src/lower/ast_to_mir"
  - "compiler/src/lower/lir_to_mc"
  - "compiler/src/backend"
related:
  issues:
    - "VIRC-ISS-0192"
    - "VIRC-ISS-0193"
    - "VIRC-ISS-0161"
  plans: []
  reports:
    - "VIRC-RPT-0215"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "performance"
  - "regalloc"
  - "bitwise"
  - "sib"
  - "shrink-wrapping"
---

# VIRC-PLN-0182 — x86-64 32-bit ror/SIB/caller-saved GPR/branch-fusion/shrink-wrapping optimization pass

## 1. Objective

Close the x86-64 integer, bitwise, branch, and recursive codegen performance gaps tracked in `VIRC-ISS-0192`, `VIRC-ISS-0193`, and `VIRC-ISS-0161` across both SysV Linux ELF and Win64 PE32+ without regressing ABI contracts, `.pdata`/`.xdata` unwind metadata, TCO (`tail_call_test`), or memory contracts (`-O0..-O3`).

## 2. Source Issues

- `VIRC-ISS-0192` — x86-64 32-bit `rorl`, spill weighting / caller-saved GPRs, SIB addressing, and integer loop parity.
- `VIRC-ISS-0193` — x86-64 shrink-wrapping, callee-saved pruning, nothrow elision, and constant-size bump-arena fastpath.
- `VIRC-ISS-0161` — x86-64 SIB addressing and live x86-64 SSE2/AVX2+FMA runtime verification.

## 3. Scope

- `compiler/src/lower/ast_to_mir/calls.vri`
- `compiler/src/lower/lir_lower.vri`
- `compiler/src/target/lir_target_desc.vri`
- `compiler/src/ir/lir/lir_regalloc_color.vri`, `compiler/src/ir/lir/lir_liveness.vri`
- `compiler/src/lower/lir_to_mc/x86_64.vri`, `compiler/src/lower/lir_to_mc/x86_64/alu_mem.vri`, `compiler/src/lower/lir_to_mc/x86_64/intrinsics_builtin.vri`
- `compiler/src/backend/mc_encoder_x86_64.vri`
- `compiler/src/ir/mir/opt/inlining.vri`, `compiler/src/ir/mir/mir_opt_pipeline.vri`

## 4. Current Architecture

Prior to `2026.2.126`, x86-64 allocated only callee-saved GPRs (`K = 3` SysV / `K = 5` Win64), used a linear `[st, en]` `crosses_call` scan, lowered `read_word`/`write_word`/`read_byte`/`write_byte` via builtin stubs, missed `rorl` and SIB8 patterns, emitted dead `SETcc` on compare-and-branch, and saved all callee-saved registers unconditionally.

## 5. Proposed Architecture

1. Direct MIR `Add + Load/Store` lowering for word/byte builtins on `TargetArch.X86_64`.
2. `K_max = 10` caller-saved GPR allocation for non-call-crossing VRegs (SysV `+r8,r9,rcx,rdx,rsi,rdi,rax`; Win64 `+r8,r9,rcx,rdx,rax`) backed by exact CFG-aware `crosses_call` and explicit x86-64 clobber markers (`Div`/`Rem`, variable shifts, `MIR_INTR_PARAM`).
3. `LIR_CMP_BRANCH_ONLY`, commutative operand swap, `And(_, 0xFFFFFFFF) -> MOV_R32`, compact `MOV_RI` encoding, 16-byte function alignment, full 10/10 SHA-256 `rorl` peepholes, SIB8 `[base+idx*8]` + `[base+imm]` + `MOV_R32`/`MOV_STORE` + fallthrough `JMP` + `Jcc/JMP` branch-inversion peepholes.
4. SysV callee-saved GPR pruning (keeping Win64 fixed 5-reg prologue for PE `.pdata`/`.xdata`), `fib`/`checkTree` shrink-wrapping, streamlined constant-size `[r15]` bump-arena fastpath, and bounded `-O3` self-recursive inlining (`mir_opt_self_inline`) with an acyclic 1-call TCO exclusion guard.

## 6. Implementation Plan

- Phase 1: Word/byte lowering, `LIR_CMP_BRANCH_ONLY`, caller-saved GPR colors + CFG-exact liveness, commutative swap, `MOV_R32`, compact `MOV_RI`, 16-byte alignment, `rorl` & SIB8 peepholes.
- Phase 2: SysV callee-saved pruning, shrink-wrapping, bump-arena fastpath cleanup, bounded `-O3` self-inlining with TCO guard, 3-stage bit-exact bootstrap, and live i5-1235U WSL2 + Win64 PE32+ verification.

## 7. Design Decisions

- Win64 keeps `save_mask = 31` (`rbx, r13, r14, rdi, rsi`) so `compiler/src/backend/pe/unwind.vri`'s 11-byte prologue detector remains 100% compatible.
- Single-arg `SetArg(0)` immediately before `Call` is excluded from clobbers so call arguments do not steal callee-saved registers; multi-arg `SetArg` sequences remain clobbers to prevent cross-argument register overwriting.
- `mir_opt_self_inline` excludes acyclic 1-call functions (ignoring jumps to return blocks) so tail-recursive functions stay intact for TCO Pass 11.

## 7. Compatibility

Fully backward-compatible across all 4 native targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`). No ABI or IR format breaking changes.

## 8. Migration

None required; changes are internal to `virc` optimization and x86-64 lowering passes and take effect automatically after 3-stage self-hosted bootstrap.

## 9. Validation Plan

- 3-stage bit-exact self-hosted bootstrap (`virc 2026.2.126`).
- Live Intel Core i5-1235U WSL2 (`taskset -c 0`) benchmarks vs `gcc -O3` (`sha256 <= 1.60x`, `qsort/fannkuch/collatz <= 1.25x`).
- Native Windows 11 x86-64 PE32+ execution of all 11 benchmarks + 3 `dynamic_f64_autovec_e2e` modes.
- `tail_call_test.vri` (16/16), Group 27 Memory Contract (184/184), and Linux x86-64 `stack_overflow_nontail.vri` controlled trap verification.

## 10. Risks

- Over-aggressive caller-saved liveness can clobber multi-arg `SetArg` operands (mitigated by keeping multi-arg `SetArg` in `calls` and verifying `dynamic_f64_autovec_e2e` with 6-arg `daxpy_raw`).
- Self-inlining tail-recursive functions can break TCO (mitigated by excluding acyclic 1-call functions and verifying `tail_call_test.vri` 16/16).

## 11. Rollback Strategy

Revert the `compiler/src/` changes in `inlining.vri`, `lir_liveness.vri`, `lir_regalloc_color.vri`, `lir_target_desc.vri`, `x86_64*.vri`, and `mc_encoder_x86_64.vri`, run `python3 tools/sync_virc.py`, and re-bootstrap `bin/virc`.

## 12. Exit Criteria

- `VIRC-ISS-0192` acceptance criteria 100% met on live x86-64 hardware.
- 3-stage bit-exact bootstrap PASS and zero test regressions across macOS ARM64, Linux x86-64, and Windows x86-64.

## 13. Related Papers

- `VIRC-ISS-0192`
- `VIRC-ISS-0193`
- `VIRC-ISS-0161`
- `VIRC-RPT-0215`

## 14. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-22 | compiler-team | Created and executed plan for `virc 2026.2.126` x86-64 optimization pass. |
