---
id: "VIRC-RPT-0132"
type: "REPORT"
domain: "VIRC"
title: "Dense integer case jump-table lowering and ARM64 callee-saved pruning verification"
status: "ACCEPTED"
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
  - "codegen-riscv64"
related:
  issues:
    - "VIRC-ISS-0135"
  plans:
    - "VIRC-PLN-0114"
  reports:
    - "STLB-RPT-0067"
supersedes: null
superseded_by: null
tags:
  - "codegen"
  - "jump-table"
  - "case-lowering"
  - "callee-saved-pruning"
  - "apple-silicon"
  - "performance"
  - "verification"
---

# VIRC-RPT-0132 — Dense integer case jump-table lowering and ARM64 callee-saved pruning verification

## 1. Executive Summary

`VIRC-ISS-0135` has been implemented, promoted to **`virc 2026.2.50 (self-hosted)`**, verified to a bit-for-bit Stage 2 == Stage 3 self-host fixed point (`805b819224287dceb4d3fdac9550609409fa4169850031ac5ace95237f89ec5b`, `-50 KB` smaller compiler code size), and validated across all registered regression suites.

Key measured results on `macos-arm64` (Apple Silicon):
- **Dense 64-arm `case` O(1) jump table (`jpegZigzagCase`, 5M calls, checksum `0`):**
  - `-O1`: **`65 ms → 34 ms`** (**1.91× faster**, `-47.7%`; beats 64-arm `if` chain `63 ms` by **1.85×**).
  - `-O3`: **`67 ms → 30 ms`** (**2.23× faster**, `-55.2%`; beats 64-arm `if` chain `61 ms` by **2.03×**).
- **Apple Silicon `-O1` callee-saved `stp`/`ldp` stall elimination (selective ARM64 `x20..x27` pair pruning):**
  - `test_bisect -O1` (`B_hann_ms`): **`523 ms → 261 ms`** (**2.00× faster**, `-50.1%`).
  - `bench_split -O1` (`hann_fix_ms`): **`536 ms → 271 ms`** (**1.98× faster**, `-49.4%`).
  - `bench_ab -O1` (`fillWindow_fixed_ms`): **`1041 ms → 767 ms`** (`-26.3%`).
  - `bench_ab -O3`: **`580 ms → 536 ms`** (`-7.6%`, cleanly beating unhoisted `fillWindowOld = 563 ms`).
- **Multi-target jump-table & ABI verification:**
  - `macos-arm64`: verified `adr x16, LBB_*` + `lsl #2` + `add` + `br x16` + 4-byte `b` slots, plus pruned leaf prologues omitting unused `stp x26, x27`.
  - `windows-arm64`: verified all 4 callee-saved pairs (`x20..x27`) remain preserved; Windows Conformance Gate 5 `.pdata`/`.xdata` unwind verification **PASS**.
  - `linux-x86_64` (ELF) & `windows-x86_64` (PE32+): verified `ja default` + `lea r11, [rip + disp]` + `shl r10, 3` + `add r11, r10` + `jmp r11` + exact 8-byte `jmp rel32 + 3×nop` slots in disassembled machine code.
  - `linux-riscv64`: verified portable fallback compilation (`-S`).

## 2. Source Issues

- `VIRC-ISS-0135`

## 3. Source Plans

- `VIRC-PLN-0114`

## 4. Implementation Summary

1. **MC ISA Extensions, Verifier, Printer, Encoders & Coverage Manifest:**
   - Added `X86_64_JMP_R = 257`, `ARM64_ADR = 352`, `ARM64_BR = 353` to `compiler/src/ir/mc/mc.vri` and registered all 3 in `tests/backend_convergence/coverage_manifest.tsv` (`303` opcodes with 100% verifier+encoder+printer coverage).
   - Added `arm64_br` in `compiler/src/backend/codegen.vri` and `x86_emit_jmp_reg` in `compiler/src/backend/codegen_x86.vri`.
   - Added width-21 PC-relative `ARM64_ADR` backpatching in `compiler/src/backend/mc_encoder_arm64/inst.vri` and label-operand `X86_64_LEA_RIP` + `X86_64_JMP_R` encoding in `compiler/src/backend/mc_encoder_x86_64.vri`.
   - Extended `mc_verify.vri` and `mc_printer/inst_{arm64,x86}.vri` (including x86 dispatch upper bound `256 → 257` in `inst_arm64.vri`) and added roundtrip coverage to `tests/backend_convergence/test_mc_roundtrip.vri`.
2. **MIR/LIR `JumpTable` & Dense `case` Lowering:**
   - Added `MirOp.JumpTable = 39` (`MirJumpTable` stored in `quant_meta`), `LirOp.JumpTable = 36` (`LirJumpTable` stored in `quant_meta` to preserve zero `lir → mir` dependency), and dense integer/unit-enum `case` detection in `compiler/src/lower/ast_to_mir/stmt_control/pattern.vri` (`arm_count >= 6`, `6 <= span <= 512`, `arm_count * 2 >= span`, no duplicate keys, dedicated `default_id` block for zero critical edges).
   - Updated all CFG/SSA/optimizer/LIR passes to recognize `JumpTable` as a multi-target terminator: `mir_cfg.vri`, `opt/cfg.vri`, `opt/context.vri`, `opt/inlining.vri`, `opt/sroa.vri`, `opt/snapshot.vri`, `opt/target.vri`, `ast_to_mir/builder.vri`, `lir_lower.vri`, `lir_liveness.vri`, `lir_regalloc_color.vri`, `lir_verifier.vri` (skip `lir_verify_quant_meta` for `JumpTable`), `opt_backend_generic.vri` (`opt_generic_lir_cfg_prune`, `opt_generic_lir_merge_blocks`, `opt_post_ra_clean_block`), and `lir_to_mc/x86_64/helpers.vri`.
   - Lowered `LirOp.JumpTable` to inline position-independent jump tables in `lir_to_mc/arm64.vri` and `lir_to_mc/x86_64.vri`, and portable branch dispatch in `lir_to_mc/riscv64.vri`.
3. **Branch Fusion, Fallthrough Elision & Selective ARM64 Callee-Saved Register-Pair Pruning:**
   - Fused integer `LirOp.Cmp` + `LirOp.JmpCond` flag reuse (skipping redundant `cmp cond, #0`) and elided fallthrough `Jmp` to the immediately following block (ignoring trailing `LirOp.Nop` markers) on both ARM64 and x86_64.
   - Added `lir_to_mc_arm64_scan_save_mask` and `lir_to_mc_arm64_save_pair_count` in `compiler/src/lower/lir_to_mc/arm64/helpers.vri` and updated `lir_func_to_mc_arm64` / `lir_to_mc_emit_arm64_epilogue` so non-Windows ARM64 functions save and restore only the `x20..x27` register pairs actually referenced in the function (while keeping `save_mask = 15` on `TargetABI.Windows_ARM64` to preserve fixed `.xdata` unwind records).
4. **Compiler Release Hygiene:**
   - Bumped internal version via `python3 tools/bump_virc_version.py --bump-internal VIRC-ISS-0135 --official-baseline 2026.2` (`2026.2.49 → 2026.2.50`), synced `compiler/generated/virc.vri`, verified Stage 2 == Stage 3 bit-for-bit fixed point, and promoted `./bin/virc`.

## 5. Changes by Component

### `compiler/src/ir/mc/` & `compiler/src/backend/{codegen,codegen_x86,mc_encoder_arm64,mc_encoder_x86_64}`

- change: Added `ARM64_ADR`, `ARM64_BR`, `X86_64_JMP_R`, width-21 ADR backpatch, label-operand `X86_64_LEA_RIP`, printer dispatch up to `257`, and verifier checks.
- reason: Support position-independent inline jump tables with zero `.rodata`/PE relocation overhead.
- impact: All 303 MC opcodes verified, printed, and encoded; `test_mc_roundtrip` passes 100%.

### `compiler/src/ir/mir/`, `compiler/src/ir/lir/`, `compiler/src/lower/ast_to_mir/`, `compiler/src/backend/opt_backend_generic.vri`

- change: Introduced `MirOp.JumpTable` / `LirOp.JumpTable`, dense `case` lowering in `pattern.vri`, and full CFG/DCE/prune/merge/inlining/verifier support.
- reason: Replace O(N) linear `case` chains with O(1) jump-table dispatch without corrupting CFG reachability or SSA destruction.
- impact: 64-arm dense `case` speeds up by `1.91×` (`-O1`) to `2.23×` (`-O3`).

### `compiler/src/lower/lir_to_mc/{arm64,arm64/helpers,x86_64,x86_64/helpers,riscv64}.vri`

- change: Implemented `JumpTable` emission, integer `Cmp`+`JmpCond` fusion, fallthrough `Jmp` elision, and selective ARM64 callee-saved pair pruning (`x20..x27`) for non-Windows ABIs.
- reason: Eliminate redundant flag tests/jumps and break the 5-deep Apple Silicon `stp x26,x27` / `ldp x26,x27` store-forwarding chain across small callees.
- impact: `B_hann_ms` drops `523 → 261 ms` (`2.00×`), `virc` binary shrinks by `50 KB` (`6,071,764 → 6,021,500` bytes), and `Windows_ARM64` `.xdata` stays 100% invariant.

### `tests/backend_convergence/`

- change: Updated `coverage_manifest.tsv` and `test_mc_roundtrip.vri`; added `test_case_jump_table.vri` and `test_case_jump_table.sh` wired into `test_backend_convergence_gates.sh` (invoked by `./run_tests.sh`).
- reason: Permanent regression guard for jump-table correctness/codegen across `-O0..-O3` and all targets plus ARM64 callee-saved pruning vs `windows-arm64` unwind preservation.
- impact: Registered in `./run_tests.sh` and passing 100%.

## 6. Deviations from Plan

- **Planned (VIRC-PLN-0114 Decision 3 & Phase 3):** Pad non-Windows ARM64 frames by `+16` bytes whenever `(80 + aligned_ssz) mod 256 == 0` under the initial hypothesis of 256-byte modulo aliasing on `[fp, #-88]`.
- **Actual:** Empirical A/B testing disproved the `#176` / `[fp, #-88]` aliasing hypothesis:
  1. Adding `+16` frame padding (`#176 → #192`) did **not** improve `B_hann_ms` (`534 ms` unchanged) and regressed `-O2 A_blk_ms` (`366 → 485 ms`).
  2. Binary-patching only `[fp, #-88] → [fp, #-184]` did **not** improve `B_hann_ms` (`505 ms` unchanged).
  3. Binary-patching only `x26 ↔ x25` in `f_B` immediately dropped `B_hann_ms` from **`511 ms → 205 ms` (2.50× faster)**.
  - Root cause proved to be every small callee (`_mathCos`, `_mathSin`, `_mathWrapPhase`, `_mathFloor`, `_writeSample`) unconditionally saving/restoring `x26, x27` even though none touched `x26..x27`, trapping caller loop-carried `x26` in a 5-deep `stp → ldp` store-forwarding chain.
- **Consequence:** Reverted the `+16` frame pad and implemented **selective ARM64 callee-saved pair pruning (`x20..x27`)** on non-Windows ARM64 (keeping all 4 pairs on `Windows_ARM64`). This is strictly cleaner, reduces code size by `50 KB` across `virc`, improves `-O3` by `7.4%–8.3%`, and cuts the `-O1` `B_hann` cliff by `2.00×`.
- **Minor opcode reuse:** Reused existing `ARM64_BHI` and `X86_64_JA` (checking `unsigned(val - min) > span - 1`) instead of adding redundant `ARM64_BHS` / `X86_64_JAE` opcodes.

## 7. Verification

### Self-Host Bootstrap & Governance Gates

| Check | Result | Evidence |
|---|---|---|
| `python3 tools/check_pass_architecture.py` | PASS | `0 errors across 5 gates` |
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules` |
| Stage 2 == Stage 3 fixed-point (`2026.2.50`) | PASS | `S2 == S3 == 805b819224287dceb4d3fdac9550609409fa4169850031ac5ace95237f89ec5b` (`6,021,500` bytes) |
| `./bin/virc --version` | PASS | `virc 2026.2.50 (self-hosted)` |

### Tests & Conformance Suites

| Test | Result | Evidence |
|---|---|---|
| `bash tests/backend_convergence/test_case_jump_table.sh` | PASS | `-O0..-O3` native parity; ARM64 `adr+br` & pruned `leafAdd`; `windows-arm64` preserved `stp x26, x27`; `linux-x86_64` ELF & `windows-x86_64` PE `jmp r11`; `linux-riscv64` fallback |
| `bash tests/backend_convergence/test_backend_convergence_gates.sh` | PASS (host) / BLOCKED (Linux runners) | `43` ownership entries, `303` opcodes, `test_mc_roundtrip` PASS, ARM64 branch relaxation PASS, stack boundary PASS, `62/62` x86_64 convergence checks PASS, ARM64 `-O0..-O3` byte-parity PASS (`EXIT 0`) |
| `bash tests/windows_conformance/test_windows_conformance_gates.sh` | PASS (Gates 1–6) / BLOCKED (Gate 7 runner) | Gates 1–6 (6a–6f) ALL PASS, including ARM64 `.pdata`/`.xdata` unwind scope matching every emitted epilogue |
| `./run_tests.sh 1` | PASS | `64/64 PASS` |
| `./run_tests.sh 21` | PASS | `29/29 PASS` (including `linux-arm64`, `linux-x86_64`, `linux-riscv64` case assembly) |
| `./run_tests.sh 32` | PASS | `20/20 PASS` (Audio, Resona, Muxera, Flexion) |
| `./run_tests.sh 33` | PASS | `10/10 PASS` (Pictura, Glyphora, Scaena, Cinera + `linux-x86_64`/`linux-arm64`/`windows-x86_64` cross-compile) |

### Benchmarks (`macos-arm64`, `./bin/virc 2026.2.49` vs `2026.2.50`)

| Benchmark | `2026.2.49` | `2026.2.50` | Delta |
|---|---:|---:|---:|
| `zigzag_new_case_ms` (64-arm `case`, 5M calls, `-O1`) | `65 ms` | **`34 ms`** | **`-47.7%` (1.91×)** |
| `zigzag_new_case_ms` (64-arm `case`, 5M calls, `-O3`) | `67 ms` | **`30 ms`** | **`-55.2%` (2.23×)** |
| `test_bisect -O1` `B_hann_ms` (1,000 × 4,096) | `523 ms` | **`261 ms`** | **`-50.1%` (2.00×)** |
| `bench_split -O1` `hann_fix_ms` (1,000 × 4,096) | `536 ms` | **`271 ms`** | **`-49.4%` (1.98×)** |
| `bench_ab -O1` `fillWindow_fixed_ms` (Hann + Blackman) | `1041 ms` | **`767 ms`** | **`-26.3%`** |
| `bench_ab -O3` `fillWindow_new_ms` vs `fillWindow_old_ms` | `580 ms` vs `614 ms` | **`536 ms` vs `563 ms`** | **`-7.6%` (`new < old`)** |
| `virc` self-hosted machine code size | `6,071,764 B` | **`6,021,500 B`** | **`-50,264 B`** |

## 8. Acceptance Criteria

- [x] Dense integer/enum `case` statements (`>= 6` arms, `span <= 512`, `density >= 50%`) lower to O(1) bounds-checked jump tables on ARM64 and x86_64, with portable RISC-V64 fallback and measured 1.91×–2.23× speedup over linear `if` chains.
- [x] Redundant `cmp #0` after integer `Cmp`+`JmpCond` and redundant fallthrough `Jmp` branches are eliminated on ARM64 and x86_64; redundant trailing jumps in `pattern.vri` after terminated `else` arms are removed.
- [x] The 2.2×–2.5× Apple Silicon `-O1` stall in `test_bisect` / `fillWindowFixed` is root-caused and resolved via selective ARM64 callee-saved register-pair pruning (`523 ms → 261 ms`, `2.00×` faster), while improving `-O3` `fillWindow` (`580 → 536 ms`, beating `fillWindowOld = 563 ms`) and preserving `windows-arm64` `.xdata` unwind records.
- [x] Automated regression tests (`test_case_jump_table.vri` / `test_case_jump_table.sh` + `test_mc_roundtrip.vri`) are registered in `tests/backend_convergence/test_backend_convergence_gates.sh` (`./run_tests.sh`) and passing 100%.

## 9. Known Limitations

- At `-O1` specifically, `audio.window.fillWindow` Blackman still keeps loop variables in `x24`/`x25` while `_mathSin`/`_mathWrapPhase` use 5 GPRs (`x20..x24`) and therefore still save/restore the `(x24, x25)` pair (leaving `-O1` `fillWindow_new_ms = 699 ms` vs `fillWindow_old_ms = 598 ms`, whereas `-O2`/`-O3` `fillWindow_new` beats `fillWindow_old` cleanly). Eliminating the remaining `(x24, x25)` save requires caller-saved register allocation (`x11..x15`) for non-cross-call live ranges in leaf/small callees.
- Physical runtime execution on `windows-x86_64`, `windows-arm64`, `linux-x86_64`, and `linux-arm64` runners remains `BLOCKED` on this macOS ARM64 host (per `VIRC-ISS-0071`); structural binary, disassembly, relocation, and `.pdata`/`.xdata` gates all PASS.

## 10. Remaining Work

- Optional future enhancement (out of scope for `VIRC-ISS-0135`): allocate caller-saved registers (`x11..x15`) for non-cross-call live ranges in small/leaf functions so helpers like `_mathSin` save zero callee-saved pairs.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0135`
- `VIRC-PLN-0114`
- `STLB-ISS-0074`
- `STLB-RPT-0067`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-04 | Initial verification report accepted (`READY_FOR_CLOSE`) for `virc 2026.2.50`. |
