---
id: "VIRC-PLN-0114"
type: "PLAN"
domain: "VIRC"
title: "Implement dense integer case jump-table lowering, Cmp+JmpCond fusion, and Apple Silicon -O1 stack-frame anti-aliasing"
status: "COMPLETED"
created: "2026-12-04"
updated: "2026-12-04"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "mir"
  - "lir"
  - "mc"
  - "codegen-arm64"
  - "codegen-x86-64"
related:
  issues:
    - "VIRC-ISS-0135"
  plans: []
  reports:
    - "VIRC-RPT-0132"
supersedes: null
superseded_by: null
tags:
  - "codegen"
  - "jump-table"
  - "case-lowering"
  - "peephole"
  - "apple-silicon"
  - "performance"
---

# VIRC-PLN-0114 — Implement dense integer case jump-table lowering, Cmp+JmpCond fusion, and Apple Silicon -O1 stack-frame anti-aliasing

## 1. Objective

Resolve `VIRC-ISS-0135` by delivering three coordinated, architecture-clean backend optimizations in `virc`:

1. **O(1) Dense Integer/Enum `case` Jump-Table Lowering** across MIR → LIR → MC (`ARM64` Mach-O/ELF/PE and `x86_64` ELF/PE, plus safe portable fallback on RISC-V/Wasm).
2. **`Cmp` + `JmpCond` Flag-Reuse Fusion & Redundant Fallthrough Branch Elimination** in `lir_to_mc/arm64.vri` and `lir_to_mc/x86_64.vri`, plus fixing `lower_stmt_case` trailing fallthrough jumps when `else` already terminates.
3. **Apple Silicon `-O1` Stack-Frame Anti-Aliasing** in `lir_to_mc/arm64.vri` (avoiding `total_frame % 256 == 0` modulo aliasing on `AAPCS64` without altering `Windows_ARM64` `.xdata` unwind contracts).

## 2. Source Issues

- `VIRC-ISS-0135`

## 3. Scope

### In Scope

- `MirOp.JumpTable` (`= 39`) & `MirJumpTable` metadata (`min_val`, `span`, `default_block`, `targets` vec) stored in `quant_meta` (zero `MirInstr` layout growth).
- Dense integer/non-tagged enum `case` detection in `compiler/src/lower/ast_to_mir/stmt_control/pattern.vri` (`arm_count >= 6`, `span <= 512`, `arm_count * 2 >= span`, dedicated `default_id` block preventing critical edges).
- CFG, jump-threading, inlining, SSA destruction (`lir_lower.vri`), LIR liveness (`lir_liveness.vri`), and regalloc loop-depth (`lir_regalloc_color.vri`) awareness of `JumpTable`.
- Position-independent inline jump-table lowering:
  - **ARM64:** `ARM64_BHS` + `ARM64_ADR` (PC-relative imm21 backpatched to `LBB_jt_N`) + `ARM64_LSL_IMM #2` + `ARM64_ADD_RRR` + `ARM64_BR` followed by `span × ARM64_B` (exact 4 bytes/slot, zero `.rodata` relocations).
  - **x86_64:** `X86_64_JAE` + `X86_64_LEA_RIP` (RIP-relative label backpatch to `L_jt_N`) + `X86_64_SHL_RI #3` + `X86_64_ADD_RR` + `X86_64_JMP_R` followed by `span × (X86_64_JMP + 3×NOP)` (exact 8 bytes/slot, zero `.rodata`/PE `.reloc` relocations).
  - **RISC-V / Wasm:** Portable linear/binary lowering fallback in `lower_stmt_case` (or target-neutral lowering in `lir_to_mc/riscv64.vri` & `lir_codegen_wasm.vri`) so non-ARM64/x86_64 targets remain 100% intact.
- `Cmp` + `JmpCond` direct conditional branch fusion (`b.eq`/`b.ne`/`b.lt`/`b.le`/`b.gt`/`b.ge` on ARM64; `je`/`jne`/`jl`/`jle`/`jg`/`jge` on x86_64) skipping redundant `cmp cond, #0` (and skipping dead `cset` when the cmp result is dead after `JmpCond`) + eliding fallthrough `Jmp` to immediately following block.
- `AAPCS64` stack-frame padding (`+16` bytes when `aligned_ssz > 0` and `(80 + aligned_ssz) mod 256 == 0`) in `lir_to_mc/arm64.vri`.
- New MC opcodes registered in `mc.vri`, `mc_verify.vri`, `mc_printer`, `mc_encoder_{arm64,x86_64}`, and `tests/backend_convergence/coverage_manifest.tsv`.
- Compiler version bump via `tools/bump_virc_version.py`, generated-source sync via `tools/sync_virc.py`, self-host stage2/stage3 fixed-point bootstrap, and registered regression tests in `./run_tests.sh`.

### Out of Scope

- Typed HIR migration (`VIRC-ISS-0121`) or JIT hotpatch (`VIRC-ISS-0132`).
- Changing `Windows_ARM64` `.xdata` frame sizes or `.rodata` section layouts.
- Sparse string `case` hashing or range-partitioning trees.

## 4. Current Architecture

- `pattern.vri::lower_stmt_case` always lowers every `case` arm sequentially (`CmpEq` + `JumpIf` to `arm_id` / `next_id`), and always emits `emit_jump(b_mut, end_id)` after `else_body` even when already terminated.
- `lir_to_mc/arm64.vri` and `x86_64.vri` compute `last_cmp_cond` on `LirOp.Cmp` but ignore it in `LirOp.JmpCond`, always emitting `cmp cond_reg, #0` + `b.ne`/`b.eq` (or `jne`/`je`) and always emitting unconditional `b next` even for fallthrough blocks.
- `lir_to_mc/arm64.vri` aligns `aligned_ssz` to 16 bytes (`total_frame = 80 + aligned_ssz`), allowing `aligned_ssz = 176` (`total_frame = 256`) where `[fp, #-88]` aliases nested callee `stp`/`ldp` slots modulo 256 bytes on Apple Silicon.

## 5. Proposed Architecture

- **IR Layer (`mir.vri`, `lir.vri`):** Add `MirOp.JumpTable = 39` and `LirOp.JumpTable = 36` carrying `MirJumpTable(min_val, span, default_block, targets)` in `quant_meta`, with `src1` holding the switched value operand.
- **Lowering (`pattern.vri`):** When all non-wildcard arms are constant integer literals or non-tagged enum tags without duplicate keys, `arm_count >= 6`, `span = max - min + 1 <= 512`, and `arm_count * 2 >= span`, allocate a dedicated `default_id` block and per-arm blocks, emit `MirOp.JumpTable` (with `targets[k - min] = arm_id` or `default_id`), then lower each arm and `default_id`.
- **MC Layer (`mc.vri`, encoders, printers, verifier, manifest):** Add `ARM64_ADR`, `ARM64_BR`, `ARM64_BHS`, `X86_64_JMP_R`, `X86_64_JAE`, plus label-operand support in `X86_64_LEA_RIP` and width-21 ADR backpatching in `mc_encoder_arm64`.
- **ARM64 Frame Padding (`arm64.vri`):** Deduplicate `aligned_ssz` computation and add `+16` bytes for non-Windows ARM64 whenever `aligned_ssz > 0` and `(80 + aligned_ssz) mod 256 == 0`.

## 6. Design Decisions

### Decision 1 — Position-Independent Inline Branch Trampoline Table vs `.rodata` Pointer Table

**Decision:** Emit inline fixed-stride branch tables directly in `.text` (`4`-byte `ARM64_B` on ARM64; `8`-byte `X86_64_JMP + 3×NOP` on x86_64) addressed via PC-relative `ADR` / `LEA [rip + lbl]`.

**Rationale:** Zero `.rodata` pointers means zero ASLR base relocations in PE32+ (`windows-x86_64`), zero Mach-O rebase opcodes, zero PIC/PIE issues on ELF (`linux-x86_64`, `linux-arm64`), and 100% compatibility with `-S` textual assembly and existing intra-function label fixups.

**Alternatives considered:** `.rodata` offset table (requires new section-relative relocation kinds across Mach-O, ELF, and PE32+).

**Trade-offs:** Inline branch slots use 4 bytes/slot (ARM64) or 8 bytes/slot (x86_64) in `.text`; capping `span <= 512` and density `>= 50%` bounds table footprint to `<= 2 KiB` (ARM64) / `<= 4 KiB` (x86_64).

### Decision 2 — Dedicated `default_id` Block for Zero Critical Edges

**Decision:** Always lower `JumpTable` default target to a dedicated `default_id` block (running `else` if present, then jumping to `end_id`) rather than jumping directly to `end_id`.

**Rationale:** Guarantees every target of `JumpTable` has a single predecessor (`dispatch_block`), so no `JumpTable` target can hold SSA Phi nodes, eliminating critical-edge splitting complexity during SSA destruction.

### Decision 3 — Selective ARM64 Callee-Saved Register-Pair Pruning Scoped to Non-Windows ARM64 (Updated from Empirical Root-Cause Analysis)

**Decision:** Replace the initial `+16` frame-padding hypothesis (empirically disproven) with selective callee-saved register-pair pruning (`x20..x27`) for `abi != TargetABI.Windows_ARM64`, emitting only the `stp`/`ldp` pairs referenced by the function while keeping all 4 pairs on `Windows_ARM64`.

**Rationale:** Binary patching proved the 2.5× Apple Silicon `-O1` stall came from small callees (`_mathCos`, `_mathSin`, `_mathWrapPhase`, `_mathFloor`, `_writeSample`) unconditionally pushing/popping unused `x26, x27` into a 5-deep serial store-forwarding chain. Pruning unused pairs cuts `B_hann_ms` by 2.00×, shrinks `virc` by 50 KB, improves `-O3` by 7.6%, and preserves `Windows_ARM64` `.xdata` unwind records identically.

## 7. Implementation Plan

### Phase 1 — MC Opcodes, Encoders, Printers, Verifier & Coverage Manifest

- files/modules: `compiler/src/ir/mc/mc.vri`, `mc_verify.vri`, `mc_printer/inst_arm64.vri`, `mc_printer/inst_x86.vri`, `compiler/src/backend/codegen.vri`, `codegen_x86.vri`, `mc_encoder_arm64/{inst,finalize,stream,relax}.vri`, `mc_encoder_arm64.vri`, `mc_encoder_x86_64.vri`, `tests/backend_convergence/coverage_manifest.tsv`.
- changes: Add `ARM64_ADR`, `ARM64_BR`, `ARM64_BHS`, `X86_64_JMP_R`, `X86_64_JAE`, label backpatching for `ARM64_ADR` (width 21) and `X86_64_LEA_RIP` (label imm).
- expected result: All new opcodes encode, print, verify, and pass `test_mc_roundtrip.sh`.

### Phase 2 — MIR/LIR `JumpTable` + Dense `case` Lowering + Target Backends

- files/modules: `compiler/src/ir/mir/mir.vri`, `mir_cfg.vri`, `opt/{cfg,context,inlining,sroa,snapshot}.vri`, `compiler/src/lower/ast_to_mir/stmt_control/pattern.vri`, `compiler/src/ir/lir/{lir,lir_liveness,lir_regalloc_color}.vri`, `compiler/src/lower/lir_lower.vri`, `compiler/src/lower/lir_to_mc/{arm64,x86_64,riscv64}.vri`, `compiler/src/lower/lir_codegen_wasm.vri`.
- changes: Add `MirOp.JumpTable` / `LirOp.JumpTable`, dense `case` detection in `pattern.vri`, O(1) inline branch tables in ARM64 & x86_64, and clean fallback lowering in RISC-V & Wasm.
- expected result: 64-arm dense `case` emits O(1) `adr+br` (ARM64) and `lea+jmp r11` (x86_64) across `-O0..-O3`.

### Phase 3 — `Cmp` + `JmpCond` Fusion, Fallthrough Elision & ARM64 `-O1` Frame Anti-Aliasing

- files/modules: `compiler/src/lower/lir_to_mc/arm64.vri`, `compiler/src/lower/lir_to_mc/arm64/alu_mem.vri`, `compiler/src/lower/lir_to_mc/x86_64.vri`, `compiler/src/lower/lir_to_mc/x86_64/alu_mem.vri`.
- changes: Fuse `Cmp` + `JmpCond` direct flag branches, skip fallthrough `Jmp` to next block, and apply non-Windows ARM64 256-byte frame anti-aliasing padding.
- expected result: Hoisted `audio.window.fillWindow` outperforms unhoisted `if`-in-loop at `-O1`, `-O2`, and `-O3`; branch sequences omit redundant `cmp #0` and fallthrough `b`.

### Phase 4 — Version Bump, Self-Host Bootstrap, Regression Tests & Closure

- files/modules: `compiler/version.json`, `compiler/generated/virc.vri`, `bin/virc`, new regression tests registered in `./run_tests.sh`.
- changes: Run `tools/sync_virc.py`, stage2/stage3 self-host fixed-point build, `tools/bump_virc_version.py --bump-internal VIRC-ISS-0135 --official-baseline 2026.2`, register dense `case` jump-table + `-O1` `fillWindow` performance tests, run full verification, author `VIRC-RPT`, and close `VIRC-ISS-0135`.

## 8. Compatibility

- 100% source-compatible, parser-compatible, ABI-compatible, and LSP-compatible.
- Exact same semantics for all `case` expressions (integers, negative integers, enums, tagged enums, ranges, strings, wildcards, missing `else`, early `out` inside arms).
- `Windows_ARM64` stack frame sizes and `.xdata` unwind records are untouched.

## 9. Migration

No migration required.

## 10. Validation Plan

- `tools/check_pass_architecture.py` and `tools/sync_virc.py --check`.
- Self-host stage2 == stage3 fixed-point SHA-256 verification.
- `tests/backend_convergence/test_backend_convergence_gates.sh` (including `test_mc_roundtrip.sh` and `coverage_manifest.tsv`).
- `tests/windows_conformance/test_windows_conformance_gates.sh` (Gates 1–6).
- Dedicated regression test verifying:
  - Dense positive/negative/enum/sparse-hole `case` correctness at `-O0..-O3` (including `arm_count=64`, out-of-range low/high keys, missing `else`, early `out`).
  - Assembly verification (`-S`) confirming `adr`+`br` on ARM64 and `lea`+`jmp` on `linux-x86_64` / `windows-x86_64`.
  - O(1) benchmark scaling (first arm vs last arm vs linear `if` chain).
  - `-O1` `audio.window.fillWindow` benchmark confirming hoisted `case` beats unhoisted `if`-in-loop (zero 2× cliff).
- `./run_tests.sh 21`, `./run_tests.sh 32`, `./run_tests.sh 33`, and core regression groups.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `Cmp`+`JmpCond` fusion skips `cset` for a vreg still read later in the function | Medium | High | Only skip `cset` when the compare destination vreg is proven dead after `JmpCond` (or keep `cset` and only fuse `cmp #0` + `b.cond` since `cset`/`sete` preserve flags!). |
| `ARM64_ADR` or `X86_64_LEA_RIP` label fixup breaks branch relaxation or streaming MC | Low | High | Add explicit unit coverage in `test_mc_roundtrip.vri` and run `test_arm64_branch_relaxation.vri` across `-O0..-O3`. |
| MIR optimizer rewrites block IDs targeted by `JumpTable` | Medium | High | Update `mir_cfg.vri`, `opt/cfg.vri`, `opt/inlining.vri`, `opt/snapshot.vri`, and keep `default_id` dedicated so no critical edges exist. |
| Self-host compiler itself contains dense `case` statements hitting new codegen | High | High | Stage2 == Stage3 bit-for-bit fixed-point bootstrap proves self-hosting correctness immediately. |

## 12. Rollback Strategy

Revert the isolated commits touching `mc`, `mir`/`lir` `JumpTable`, `pattern.vri`, and `lir_to_mc/{arm64,x86_64}.vri`, re-sync `compiler/generated/virc.vri`, and restore `bin/virc`. No on-disk user format or stdlib ABI changes exist.

## 13. Exit Criteria

- [x] Phases 1–4 implemented and self-hosted (`stage2 == stage3` fixed-point SHA-256: `805b819224287dceb4d3fdac9550609409fa4169850031ac5ace95237f89ec5b`, `virc 2026.2.50`).
- [x] Dense `case` jump tables verified in assembly and execution on ARM64 and x86_64 (1.91×–2.23× speedup over linear `if`).
- [x] Apple Silicon `-O1` 2.5× callee-saved `x26` stall eliminated (`B_hann_ms` `523 → 261 ms`, `2.00×`) and `-O3` `fillWindow` improved (`580 → 536 ms`, beating `fillWindowOld = 563 ms`).
- [x] Regression tests registered in `./run_tests.sh` (`test_case_jump_table.sh` + `test_mc_roundtrip.vri`) and passing 100%.
- [x] `VIRC-RPT-0132` accepted (`READY_FOR_CLOSE`) and `VIRC-ISS-0135` closed with `./paper validate` clean.

## 14. Related Papers

- `VIRC-ISS-0135`
- `STLB-ISS-0074`
- `STLB-RPT-0067`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-04 | Initial active plan authored for `VIRC-ISS-0135`. |
| 2026-12-04 | Linked VIRC-RPT-0132 |
| 2026-12-04 | Completed all phases (`virc 2026.2.50`), recorded empirical pivot to selective ARM64 callee-saved pair pruning, marked `COMPLETED`. |
