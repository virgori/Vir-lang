---
id: "VIRC-ISS-0107"
type: "ISSUE"
domain: "VIRC"
title: "Linux x86-64 rt_quantize lacks allocation bounds checks and convergence gate statistics misreport"
status: "CLOSED"
severity: "S1"
priority: "P1"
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
    - "VIRC-ISS-0073"
  plans:
    - "VIRC-PLN-0093"
  reports:
    - "VIRC-RPT-0112"
supersedes: null
superseded_by: null
tags:
  - "linux"
  - "x86-64"
  - "allocator"
  - "quantize"
  - "convergence"
---

# VIRC-ISS-0107 — Linux x86-64 rt_quantize lacks allocation bounds checks and convergence gate statistics misreport

## 1. Summary

Three defects remain in the Linux x86-64 backend and convergence gate suite:

1. `rt_quantize` in `compiler/src/ir/mc/mc_printer/stubs_x86.vri` (and direct-ELF `emit_lir_rt_quantize_stub_x86` in `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri`) advances the bump-allocation pointer `[r15]` and writes tensor header/data without checking element-count/size arithmetic overflow or the active arena limit (`[r15 + 32752]` / `[r15 + 24]`).
2. `tests/backend_convergence/test_x86_runtime_o0_o3.sh` hard-codes `16/16 ... parity pairs ... (96 executions)` when the first loop executes 84 runs (12 direct/assembled parity pairs × 6 executions + 4 `q80_gemv_gemm_e2e` direct-only cases × 3 executions).
3. `tests/backend_convergence/test_backend_convergence_gates.sh` prints a combined `PARTIAL / BLOCKED` banner without distinguishing partial verification from full runtime blockage, and aborts under `set -e` if a sub-gate returns `77` (`BLOCKED`).

## 2. Context

`rt_arr_new` and `rt_arr_push` in `compiler/src/ir/mc/mc_printer/stubs_x86.vri` and `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` enforce checked bump allocation using `[r15]` (bump pointer), `[r15 + 32752]` (downward permanent heap watermark when nonzero), and `[r15 + 24]` (arena end), trapping with exit status `133` before any heap pointer mutation or write. `rt_quantize` allocates quantized tensor buffers `[numel, bits, scale, 0, payload...]` from the same arena `[r15]`.

## 3. Expected Behavior

1. `rt_quantize` checks element-count / payload-size / address overflow and `[r15]` vs `[r15 + 32752]` / `[r15 + 24]` bounds before advancing `[r15]`, running out-of-bounds scale loops, or writing any memory; on failure, it keeps `[r15]` unmodified and traps with exit `133`.
2. `tests/backend_convergence/test_x86_runtime_o0_o3.sh` counts executed direct/assembled pairs, direct-only cases, and actual executions dynamically instead of hard-coding `16` parity pairs and `96` executions.
3. `tests/backend_convergence/test_backend_convergence_gates.sh` clearly distinguishes `PASS` (all runners verified), `PARTIAL` (some runtime runners verified, some blocked), and `BLOCKED` (all target runtime runners blocked), handles sub-gate `exit 77`, and exits non-zero (`2`) when `REQUIRE_ALL_RUNNERS=1` and any runner is blocked.

## 4. Actual Behavior

1. `stubs_x86.vri` lines 606-634 compute `(payload + 47) & -16`, add to `[r15]`, store `[r15] = rdx`, and write `[rdi]` without overflow or heap-limit checks. Large `numel` values (e.g., `0x4000000000000000` with `bits: 32` wrapping `shl rax, 2` to 0, or requests exceeding remaining arena capacity) corrupt `[r15]` and write out of bounds instead of trapping with `133`. `backward_quantize.vri` has the identical gap for direct-ELF emission.
2. `test_x86_runtime_o0_o3.sh` line 157 prints `PASS: 16/16 Linux x86-64 runtime/oracle parity pairs, 3 repetitions (96 executions)`, over-counting by 12 executions and mislabeling Q80 direct-only cases as parity pairs.
3. `test_backend_convergence_gates.sh` line 110 prints `PARTIAL / BLOCKED` identically whether x86 passed (`PARTIAL`) or both runners are absent (`BLOCKED`), and does not trap sub-script exit code `77`.

## 5. Reproduction

- Code inspection of `compiler/src/ir/mc/mc_printer/stubs_x86.vri:606-634` and `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri:1024-1064`.
- Calling `quantize` with a tensor header whose `numel` overflows `shl 2` (`0x4000000000000000`) or exceeds remaining arena capacity below `[r15 + 24]`.
- Inspecting `tests/backend_convergence/test_x86_runtime_o0_o3.sh:131-157` (`12 * 6 + 4 * 3 = 84`, printed as `96`).
- Inspecting `tests/backend_convergence/test_backend_convergence_gates.sh:90-116`.

## 6. Evidence

- `compiler/src/ir/mc/mc_printer/stubs_x86.vri:251-285` (`rt_arr_new` reference contract) vs `:606-634` (`rt_quantize`).
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/backward_quantize.vri:1024-1064` (`emit_lir_rt_quantize_stub_x86`).
- `tests/backend_convergence/test_x86_runtime_o0_o3.sh:99-157`.
- `tests/backend_convergence/test_backend_convergence_gates.sh:90-116`.

## 7. Scope

### Affected

- Linux x86-64 `rt_quantize` assembly stub (`stubs_x86.vri`) and direct-ELF machine-code stub (`backward_quantize.vri`).
- `tests/backend_convergence/test_x86_runtime_o0_o3.sh` execution counters and quantize heap regressions.
- `tests/backend_convergence/test_backend_convergence_gates.sh` status reporting (`PASS` / `PARTIAL` / `BLOCKED`) and `REQUIRE_ALL_RUNNERS=1` enforcement.

### Not affected / Unknown

- Language specification (unchanged).
- `linux-arm64` runtime runner remains unavailable (`BLOCKED`) in the current environment.

## 8. Impact

Out-of-bounds or overflowing quantization inputs corrupt the arena bump pointer and cause SIGSEGV or memory corruption instead of deterministic exit-133 traps. Gate telemetry over-reports execution counts and blurs partial vs fully blocked conformance status.

## 9. Preliminary Analysis

- `CONFIRMED`: `rt_quantize` in `stubs_x86.vri` and `backward_quantize.vri` omits overflow and `[r15 + 32752]` / `[r15 + 24]` bounds checks before modifying `[r15]` and writing output memory.
- `CONFIRMED`: `test_x86_runtime_o0_o3.sh` hardcodes `96 executions` and `16/16 parity pairs` instead of counting `12` parity pairs + `4` direct-only cases (`84` executions).
- `CONFIRMED`: `test_backend_convergence_gates.sh` prints `PARTIAL / BLOCKED` for both partial and completely blocked runner configurations.
- `NOT_VERIFIED`: `linux-arm64` dynamic FFI runtime behavior (blocked on Linux ARM64 runner).

## 10. Acceptance Criteria

- [x] `rt_quantize` validates tensor pointer, element count overflow, aligned size addition overflow, bump pointer wraparound, and `[r15 + 32752]` / `[r15 + 24]` bounds before modifying `[r15]` or writing memory, trapping with exit `133` on violation.
- [x] Valid `rt_quantize` allocations continue to pass existing and new valid-heap regressions across `O0–O3` (`elf` and `asm.elf`).
- [x] New regression fixtures verify trapping (`exit 133`) on `rt_quantize` overflow and arena heap-limit exhaustion across `O0–O3` on real `vir-windows` WSL2 Debian x86_64 execution.
- [x] `tests/backend_convergence/test_x86_runtime_o0_o3.sh` dynamically computes and accurately reports parity pairs, direct-only cases, and total executions (`84` in the first group; actual counts in the second group).
- [x] `tests/backend_convergence/test_backend_convergence_gates.sh` distinctly reports `PASS`, `PARTIAL`, and `BLOCKED` and exits non-zero (`2`) under `REQUIRE_ALL_RUNNERS=1` when any runner is missing/blocked.
- [x] Compiler bundle synced, compiler internal version bumped once per `compiler/VERSIONING.md`, and rebuilt `bin/virc` verified.

## 11. Related Papers

### Issues

- `VIRC-ISS-0073`

### Plans

- `VIRC-PLN-0093`

### Reports

- `VIRC-RPT-0112`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Initial issue opened from Linux x86-64 audit |
| 2026-11-17 | Resolved and closed with VIRC-RPT-0112 and compiler 2026.2.33 |
| 2026-11-17 | Linked VIRC-PLN-0093 |
| 2026-11-17 | Linked VIRC-RPT-0112 |
