---
id: "VIRC-ISS-0184"
type: "ISSUE"
domain: "VIRC"
title: "Fix x86-64 rt_promote_graph sub-arena active_mark scoping, add PE atomic stubs, preserve Cmp metadata, and support non-macOS FFI oracle"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/backend/pe"
  - "compiler/src/lower/lir_codegen_x86"
  - "compiler/src/ir/mir/opt"
  - "tests"
related:
  issues: []
  plans:
    - "VIRC-PLN-0163"
  reports:
    - "VIRC-RPT-0193"
supersedes: null
superseded_by: null
tags:
  - "x86-64"
  - "pe"
  - "windows"
  - "arena"
  - "atomics"
  - "ffi"
---

# VIRC-ISS-0184 — Fix x86-64 rt_promote_graph sub-arena active_mark scoping, add PE atomic stubs, preserve Cmp metadata, and support non-macOS FFI oracle

## 1. Summary

Full 33-group cross-target test sweeps on `windows-x86_64` and `linux-x86_64` exposed four backend/runtime/harness defects:
1. Both x86-64 `rt_promote_graph` stubs (`compiler/src/backend/pe/stubs_x86_64/sys_misc.vri` and `compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`) clobbered `r15` (the global runtime header register) as a scratch `is_string_offset` register and omitted the sub-arena `ABI_ACTIVE_MARK_OFFSET` (`[r15 + 32744]`) lower-bound tightening already implemented on ARM64. On Windows x86_64 this caused `LIFETIME-SCALAR-001` (`0xC0000005` crash), `GENERIC-INTERNAL-001` failure, and silent MIR operand corruption inside `virc.exe` itself when compiling `-O2`/`-O3` float comparisons (`AI-002`, `AI-004`, `AI-010`, `AI-011`, `AI-039`, `AI-040`).
2. Windows PE x86-64 lacked the 12 `rt_atomic_{load,store,add,sub,cas,exchange}{32,64}` runtime stubs in `pe/layout.vri` and `pe/stubs_x86_math.vri`, emitting `mc_encoder_x86_64: warning: unresolved symbol for PE target: rt_atomic_add64` even when cross-compiling `virc.exe`.
3. `mir_opt_zero_cost_abi_and_semantics_tuning` (`compiler/src/ir/mir/opt/target.vri`) replaced `MirOp.Cmp*` instructions with fresh `mir_instr_new(...)` without copying instruction metadata (`mir_copy_instr_metadata`), dropping `MirType.F64` on rewritten comparisons.
4. `run_tests.sh` evaluated `tests/strict_v2/ffi_wrong_target_branch_repro.vri` and `tests/strict_v2/ffi_wrong_target_local_or_e2e.vri` against macOS-only `EXPECT_START: true`, even though both tests intentionally print `LINUX_OK` on non-macOS hosts.

## 2. Context

Follow-up to `VIRC-ISS-0180`..`VIRC-ISS-0183` toward 100% full-suite pass rate across all four native targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`).

## 3. Expected Behavior

- x86-64 `rt_promote_graph` (both PE and ELF) preserves `r15`, tightens `arena_base` to `[r15 + 32744]` when in `(arena_base, arena_top]`, validates `payload_size <= 1 GiB`, and allocates promoted copies from `[r15 + 32752]`.
- PE x86-64 resolves all 12 `rt_atomic_*` runtime symbols with zero unresolved warnings.
- `target.vri` preserves `MirInstr` metadata on rewritten `Cmp*` instructions.
- `run_tests.sh` validates `EXPECT_NON_MACOS: LINUX_OK` on non-macOS targets while preserving `true` on `macos-arm64`.

## 4. Actual Behavior

- `virc.exe -O2/-O3` corrupted `MirOperand` type headers during `mir_opt_cse`/`mir_opt_zero_cost_abi_and_semantics_tuning` sub-arena promotion, dropping float immediates in `!=`, `<`, `<=` (`movq xmm1, rax` instead of `mov r11, <f64>; movq xmm1, r11`).
- `promotionScalarIdentity.vri` crashed with `0xC0000005` on Windows x86_64.
- Cross-compiling `virc.exe` emitted 5 `unresolved symbol for PE target: rt_atomic_add64` warnings.
- Both `ffi_wrong_target_*` tests failed output check on Linux ARM64, Linux x86_64, and Windows x86_64.

## 5. Reproduction

- Windows x86_64: `./bin/virc.exe -O2 tests/strict_v2/test_autodiff_e2e.vri -o ad.exe && ./ad.exe` (exited 10 before fix; exits 0 after fix).
- Windows x86_64: `./bin/virc.exe -O0 tests/language_closure/promotionScalarIdentity.vri -o p.exe && ./p.exe` (exited `3221225477` before fix; prints `true\n7\n8` after fix).
- Cross-compile: `./bin/virc --target windows-x86_64 -O2 compiler/src/entry.vri -o virc.exe` (5 `rt_atomic_add64` warnings before fix; 0 warnings after fix).

## 6. Evidence

See `VIRC-RPT-0193` for verified 3-stage bit-exact self-host (`virc 2026.2.106`), `vm.vri` `-O0..-O3`, Windows x86_64 `AI-002/004/010/011/039/040`, `LIFETIME-SCALAR-001`, `GENERIC-INTERNAL-001`, `ffi_wrong_target_*`, Linux x86_64 WSL2 verification, and macOS Group 3 regression check.

## 7. Scope

### Affected

- `compiler/src/backend/pe/stubs_x86_64/sys_misc.vri`
- `compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri`
- `compiler/src/backend/pe/layout.vri`
- `compiler/src/backend/pe/stubs_x86_math.vri`
- `compiler/src/backend/pe/stubs_x86_64/runtime.vri`
- `compiler/src/ir/mir/opt/target.vri`
- `compiler/src/main/driver/config.vri`
- `compiler/generated/virc.vri`
- `run_tests.sh`, `tests/strict_v2/ffi_wrong_target_branch_repro.vri`, `tests/strict_v2/ffi_wrong_target_local_or_e2e.vri`

### Not affected / Unknown

- Remaining x86-64 streaming arena lifetime bug (`mc_verify` failure on `-O0` `AI-042` / `MEM-STLB-ARENA-001` / `string_embedded_nul_e2e`) and length-prefixed x86-64 `rt_str_len`/`rt_str_eq` ABI are tracked in the next wave (`VIRC-ISS-0185`).

## 8. Impact

Eliminates silent `-O2`/`-O3` self-host miscompilation inside `virc.exe` on Windows x86_64, fixes sub-arena scalar promotion identity across both x86-64 OS targets, enables PE native atomics, and restores cross-target FFI oracle parity.

## 9. Preliminary Analysis

- CONFIRMED: `DBG` trace on `virc.exe` showed `s2t` mutating from `2` (`MirOperandType.Imm`) to `48` across sub-arena `rt_promote_graph` because `r15` was overwritten and `ABI_ACTIVE_MARK_OFFSET` was not enforced.
- CONFIRMED: All 6 formerly failing Windows `-O2`/`-O3` AI tests (`AI-002`, `AI-004`, `AI-010`, `AI-011`, `AI-039`, `AI-040`), `LIFETIME-SCALAR-001`, and `GENERIC-INTERNAL-001` pass immediately after the fix.

## 10. Acceptance Criteria

- [x] PE and ELF x86-64 `rt_promote_graph` preserve `r15` (using `rbp` for `is_string_offset`), tighten `arena_base` via `[r15 + 32744]`, validate `payload_size <= 1 GiB`, and allocate from `[r15 + 32752]`.
- [x] All 12 `rt_atomic_*` PE x86-64 stubs emitted and mapped in `pe/layout.vri`; 0 unresolved PE warnings on `virc.exe`.
- [x] `target.vri` preserves `MirInstr` metadata on `Cmp*` rewrites.
- [x] `run_tests.sh` supports `EXPECT_NON_MACOS` for `ffi_wrong_target_*`.
- [x] 3-stage bit-exact self-host bootstrap (`virc 2026.2.106`) passes and macOS Group 3 + Windows/WSL2 targeted suites pass.

## 11. Related Papers

### Issues

- VIRC-ISS-0180
- VIRC-ISS-0181

### Plans

- VIRC-PLN-0163

### Reports

- VIRC-RPT-0193

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial issue created and closed with verified Wave 1 fixes in `virc 2026.2.106` (`VIRC-RPT-0193`). |
