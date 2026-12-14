---
id: "VIRC-RPT-0112"
type: "REPORT"
domain: "VIRC"
title: "Linux x86-64 rt_quantize bounds hardening and convergence gate reporting verification"
status: "ACCEPTED"
created: "2026-11-17"
updated: "2026-11-17"
owners:
  - "compiler"
components:
  - "x86-64-codegen"
  - "mc-printer"
  - "runtime-allocator"
  - "backend-verification"
related:
  issues:
    - "VIRC-ISS-0107"
  plans:
    - "VIRC-PLN-0093"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "linux"
  - "x86-64"
  - "allocator"
  - "quantize"
  - "convergence"
---

# VIRC-RPT-0112 — Linux x86-64 rt_quantize bounds hardening and convergence gate reporting verification

## 1. Executive Summary

Implemented and verified **VIRC-PLN-0093**, resolving **VIRC-ISS-0107**:

- Hardened `rt_quantize` in both `compiler/src/ir/mc/mc_printer/stubs_x86.vri` and `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri` with element-count overflow bounds, pointer wraparound detection, and active heap-limit enforcement (`[r15 + 32752]` / `[r15 + 24]`) before scanning or modifying `[r15]`.
- Added 4 regression fixtures (`quantize_heap_valid_e2e.vri`, `quantize_overflow_trap_e2e.vri`, `quantize_heap_limit_trap_e2e.vri`, `quantize_int8_limit_trap_e2e.vri`) and verified them across `O0–O3` for both direct ELF (`-o`) and Clang-assembled ELF (`-S`) on `vir-windows` (WSL2 Debian 12 bookworm x86_64).
- Replaced hard-coded `16 parity pairs / 96 executions` counters in `tests/backend_convergence/test_x86_runtime_o0_o3.sh` with dynamic execution counters (`12 direct/assembled parity pairs, 4 Q80 direct-only cases, 84 executions` in group 1; `136/136` pairs / `272` executions in group 2).
- Updated `tests/backend_convergence/test_backend_convergence_gates.sh` to distinguish `PASS`, `PARTIAL`, and `BLOCKED`, handle sub-gate exit `77`, and exit `2` when `REQUIRE_ALL_RUNNERS=1` and any runner is missing/blocked.
- Synchronized `compiler/generated/virc.vri`, bumped compiler version to `2026.2.33`, and rebuilt/signed `bin/virc`.

## 2. Source Issues

- `VIRC-ISS-0107`

## 3. Source Plans

- `VIRC-PLN-0093`

## 4. Implementation Summary

1. `compiler/src/ir/mc/mc_printer/stubs_x86.vri`: Added null tensor guard (`test rdi, rdi; jz .L_q_alloc_fail`) and `.L_q_check_alloc` checking `numel <= 1152921504606846972`, `add rax, 47` carry, `[r15] != 0`, `rdx = rdi + rax` overflow/wraparound, and active ceiling (`[r15 + 32752]` if nonzero else `[r15 + 24]`) both before `.L_q_scale_loop` and before committing `mov [r15], rdx` and writing header/payload bytes. Failure jumps to `.L_q_alloc_fail` (`syscall 231, exit 133; ud2`) without touching `[r15]`.
2. `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri`: Applied the matching pre-scan and pre-commit `chk_alloc_pos` helper and `alloc_fail_pos` trap handler in `emit_lir_rt_quantize_stub_x86` (preserving the 16-byte syscall sequence for PE `pe_patch_quantize_traps_x86` within `PE_SLOT_SIZE_QUANTIZE`).
3. `tests/strict_v2/quantize_{heap_valid,overflow_trap,heap_limit_trap,int8_limit_trap}_e2e.vri`: Added valid continuity (`arr_new` + `quantize` across widths + `numel=0` preservation + near-top allocation) and trap (`exit 133`) regressions.
4. `tests/backend_convergence/test_x86_runtime_o0_o3.sh`: Dynamically counts `parity_pairs`, `direct_only`, `runtime_executions`, and `cast_executions`; integrates the 4 new quantize regressions across `O0–O3`.
5. `tests/backend_convergence/test_backend_convergence_gates.sh`: Captures `exit 77` from target sub-gates and prints distinct `PASS`, `PARTIAL`, and `BLOCKED` banners while returning `2` under `REQUIRE_ALL_RUNNERS=1` whenever either runner is blocked.

## 5. Changes by Component

### `compiler/src/ir/mc/mc_printer/stubs_x86.vri`

- change: Added `.L_q_check_alloc` and `.L_q_alloc_fail` to `rt_quantize`
- reason: Prevent integer overflow, heap limit overrun, and premature `[r15]` mutation
- impact: Assembly-linked Linux x86-64 binaries conform to allocator bounds contract

### `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri`

- change: Added `chk_alloc_pos` and `alloc_fail_pos` to `emit_lir_rt_quantize_stub_x86`
- reason: Maintain convergence between `-o` (direct ELF) and `-S` (assembly)
- impact: Direct ELF and assembly consumers pass identical overflow/OOM regressions

### `tests/backend_convergence/test_x86_runtime_o0_o3.sh` & `tests/backend_convergence/test_backend_convergence_gates.sh`

- change: Dynamic execution counting, new regressions, `PASS`/`PARTIAL`/`BLOCKED` differentiation
- reason: Accurate reporting and fail-closed strict gate checks under `REQUIRE_ALL_RUNNERS=1`
- impact: Group 1 accurately reports `84 executions`; master gate accurately distinguishes `PARTIAL` vs `BLOCKED`

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `VIR_LINUX_X86_RUNNER="$PWD/tools/vir_linux_x86_runner.sh" LLD="/opt/homebrew/opt/lld@20/bin/ld.lld" bash tests/backend_convergence/test_x86_runtime_o0_o3.sh` | PASS (exit 0) | Group 1: `16/16` (`12` parity pairs + `4` Q80 direct-only, `84 executions`); Group 2: `136/136` pairs (`272 executions`, incl. 4 new quantize fixtures); `unsigned-64`: PASS (`scratch/audit-x86-runtime-after.log`) |
| `bin/virc tests/strict_v2/quantize_heap_valid_e2e.vri -o scratch/q_arm64 && scratch/q_arm64` | PASS (exit 0) | `PASS: quantize heap valid allocation and boundary continuity` on Darwin ARM64 |
| `bin/virc tests/strict_v2/quantize_heap_valid_e2e.vri --target windows-x86_64 -o scratch/test_pe_q.exe` | PASS (exit 0) | PE slot bounds (`pe_verify_and_pad_slot`) cleanly passed (`2166 bytes code`) |
| `REQUIRE_ALL_RUNNERS=0` (no runners) `bash tests/backend_convergence/test_backend_convergence_gates.sh` | PASS (exit 0) | `=== BACKEND CONFORMANCE GATES: BLOCKED (host structural: PASS, linux-x86_64: BLOCKED, linux-arm64: BLOCKED) ===` (`scratch/audit-gate-blocked.log`) |
| `REQUIRE_ALL_RUNNERS=1` (no runners) `bash tests/backend_convergence/test_backend_convergence_gates.sh` | PASS (exit 2 expected) | Banner `BLOCKED`, exit `2` (`scratch/audit-gate-blocked-req.log`) |
| `VIR_LINUX_X86_RUNNER=/nonexistent/vir-runner REQUIRE_ALL_RUNNERS=1 bash tests/backend_convergence/test_backend_convergence_gates.sh` | PASS (exit 2 expected) | Sub-gate `exit 77` captured cleanly; banner `BLOCKED`, exit `2` (`scratch/audit-gate-77.log`) |
| `VIR_LINUX_X86_RUNNER=... REQUIRE_ALL_RUNNERS=1 bash tests/backend_convergence/test_backend_convergence_gates.sh` | PARTIAL (exit 2 expected) | `linux-x86_64: PASS` (runtime `16/16` + `136/136` + ELF dynamic FFI `24/24` & negative checks), `linux-arm64: BLOCKED`; banner `PARTIAL`, exit `2` (`scratch/audit-gate-partial-req.log`) |
| `VIR_LINUX_ARM64_RUNNER="$PWD/tools/vir_linux_arm64_runner.sh" VIR_ELF_FFI_TARGET=linux-arm64 VIR_ELF_FFI_PROVIDER_SO="$PWD/scratch/libvirffi0084_arm64.so" bash tests/backend_convergence/test_elf_dynamic_ffi.sh` | PASS (exit 0) | 24/24 runtime checks + mutant/static/unreachable-prune/loader/empty-provider/riscv64-negative verified on `quizzman` Debian 13 aarch64 (`scratch/audit-quizzman-arm64-ffi.log`) |
| `VIR_LINUX_X86_RUNNER=... VIR_LINUX_ARM64_RUNNER=... VIR_ELF_FFI_PROVIDER_SO_X86_64=... VIR_ELF_FFI_PROVIDER_SO_ARM64=... REQUIRE_ALL_RUNNERS=1 bash tests/backend_convergence/test_backend_convergence_gates.sh` | PASS (exit 0) | Full matrix verified: `host structural: PASS, linux-x86_64: PASS, linux-arm64: PASS`; banner `=== BACKEND CONFORMANCE GATES: PASS (...) ===`, exit `0` (`scratch/audit-gate-full-all-runners.log`) |
| `./bin/vir-pass-check`, `bump_virc_version.py --check`, `sync_virc.py --check`, `test_virc_version_policy.py` | PASS (exit 0) | Architecture 0 errors across 5 gates; `virc 2026.2.33 (self-hosted)` synchronized |

### Regression

All 4 new quantize regressions (`quantize_heap_valid_e2e`, `quantize_overflow_trap_e2e`, `quantize_heap_limit_trap_e2e`, `quantize_int8_limit_trap_e2e`) passed across `O0–O3` in both direct ELF and Clang-assembled ELF consumers on real `vir-windows` WSL2 Debian x86_64 execution.

### Conformance

`host structural: PASS`, `linux-x86_64: PASS` (`vir-windows` WSL2 Debian 12 x86_64), `linux-arm64: PASS` (`quizzman` Debian 13 aarch64); `REQUIRE_ALL_RUNNERS=1` exits `0` with banner `=== BACKEND CONFORMANCE GATES: PASS ===`.

## 8. Acceptance Criteria

- [x] `rt_quantize` validates tensor pointer, element count overflow, aligned size overflow, wraparound, and `[r15 + 32752]` / `[r15 + 24]` bounds before mutating `[r15]` or writing memory, trapping with exit `133` on violation.
- [x] Valid `rt_quantize` allocations pass existing and new valid-heap regressions across `O0–O3` (`elf` and `asm.elf`).
- [x] New regression fixtures prove overflow and arena heap-limit traps (`exit 133`) across `O0–O3` on `vir-windows` Debian x86_64.
- [x] `tests/backend_convergence/test_x86_runtime_o0_o3.sh` dynamically computes and reports `12` parity pairs, `4` direct-only cases, and `84` executions in group 1 (and `272` executions in group 2).
- [x] `tests/backend_convergence/test_backend_convergence_gates.sh` distinguishes `PASS`, `PARTIAL`, and `BLOCKED`, exits `2` under `REQUIRE_ALL_RUNNERS=1` when any runner is blocked, and exits `0` with `PASS` when both `linux-x86_64` and `linux-arm64` runners pass.
- [x] Bundle synchronized, internal version bumped (`2026.2.33`), and rebuilt `bin/virc` verified.

## 9. Known Limitations

- `linux-x86_64` and `linux-arm64` runtime gates run via SSH runners (`vir-windows` WSL2 Debian 12 x86_64 and `quizzman` Debian 13 aarch64); `linux-riscv64` dynamic ELF FFI remains explicitly unsupported (`[E-FFI-ELF-UNSUPPORTED]`, verified fail-closed without artifact).

## 10. Remaining Work

None within `VIRC-ISS-0107` scope.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0107`
- `VIRC-PLN-0093`
- `VIRC-ISS-0073`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Completed implementation, real vir-windows verification, and version bump 2026.2.33 |
| 2026-11-17 | Added Linux ARM64 runner (`tools/vir_linux_arm64_runner.sh` via `ssh quizzman`), target-specific FFI `.so` selection, and verified full `PASS` (`REQUIRE_ALL_RUNNERS=1`, exit 0) |
