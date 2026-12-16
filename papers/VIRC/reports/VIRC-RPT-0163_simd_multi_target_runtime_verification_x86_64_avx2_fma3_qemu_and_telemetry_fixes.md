---
id: "VIRC-RPT-0163"
type: "REPORT"
domain: "VIRC"
title: "SIMD Multi-Target Runtime Verification x86-64 AVX2 FMA3 QEMU and Telemetry Fixes"
status: "ACCEPTED"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "compiler"
components:
  - "simd"
  - "x86-64"
  - "wasm"
  - "riscv64"
  - "diagnostics"
  - "opt_trace"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0036"
  plans:
    - "VIRC-PLN-0084"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "avx2"
  - "fma3"
  - "wasm-simd"
  - "rvv"
  - "verification"
---

# VIRC-RPT-0163 — SIMD Multi-Target Runtime Verification x86-64 AVX2 FMA3 QEMU and Telemetry Fixes

## 1. Executive Summary

Completed live `linux-x86_64` SSE2 + `--no-simd` + `--enable-avx2` + `--enable-avx2 --enable-fma` runtime execution (`14/14` PASS on `qemu-x86_64 7.0.0 -cpu max`), fixed two real compiler regressions caught during SIMD/FMA gate re-verification (`pass10SessionCopy` null-buffer segfault on `E-WASM-UNSUPPORTED` and `g_optTransformLog` dangling arena header on `--json` MIR telemetry), modernized `tests/backend_convergence/test_simd_matrix_contract.sh` for Vir v3.11 boolean `||` and bounded mutation timeout, verified 3-stage bit-exact self-host bootstrap on `virc 2026.2.77` (`SHA-256: a5e7e15b01ecaa01f315e7e0b9bdfb0879b90eda7cc7f13abee673faead441e6`), and proved on `qemu-riscv64 8.2.2` that RISC-V runtime execution is blocked by incomplete scalar standalone ELF emission (owned by open `VIRC-ISS-0116`), not by SIMD/RVV lowering. All SIMD-scoped acceptance criteria of `VIRC-ISS-0036` are now verified.

## 2. Source Issues

- `VIRC-ISS-0036`
- `VIRC-ISS-0116` (explicit handoff for Linux RISC-V 64 standalone ELF runtime execution)

## 3. Source Plans

- `VIRC-PLN-0084`

## 4. Implementation Summary

1. **`compiler/src/semantic/diagnostics/session.vri`:** Added lazy `g_diagSessionBody = vir_alloc(16777217)` guard in `pass10SessionCopy` so backend fail-closed diagnostics (`compilerFailure` / `E-WASM-UNSUPPORTED`) never dereference `NULL`.
2. **`compiler/src/backend/opt_trace.vri`:** Allocated `g_optTransformLog` in `optTraceReset` (outside per-function `arena:` blocks) and reset `.len = 0` on subsequent sessions, fixing `SIGSEGV` (`KERN_INVALID_ADDRESS at 0x41`) when `--json` MIR optimization telemetry ran across multiple functions (`slp_vectorize`).
3. **`tests/backend_convergence/test_simd_matrix_contract.sh`:** Migrated pre-v3.11 boolean `or` to `||` in inline `.vri` fixtures and added a 3-second `alarm` guard around the intentional `--mutate-mir=missing_slp_tail` miscompilation check.
4. **`compiler/src/main/driver/pipeline/step_stream.vri`:** Fixed dangling arena symbol registration in the `-O0` streaming path (`mc_verify_register_symbol_cstr(f_name)` using TLSF-backed `f_name` instead of arena-backed `raw_fname`, and calling `virc_preregister_ast_symbols(ast)` for all streaming targets rather than only `encode_arm64_inline == 1`), resolving `mc_verify` failure on multi-function `linux-x86_64 -O0` builds (`simd_hw_detect_fma_e2e.vri`, `52` functions).
5. **Versioning & Sync:** Bumped `compiler/src/main/driver/config.vri` to `2026.2.78`, synchronized `compiler/generated/virc.vri`, promoted `./bin/virc`, and rebuilt `./bin/vir-lsp` and `./bin/viron`.

## 5. Changes by Component

### `compiler/src/semantic/diagnostics/session.vri`
- change: Lazy-allocate `g_diagSessionBody` inside `pass10SessionCopy`.
- reason: `--target wasm32` `E-WASM-UNSUPPORTED` fail-closed diagnostics crashed with `SIGSEGV` at `0x0` in `pass10SessionCopy`.
- impact: `tests/test_fma_single_rounding_gate.sh` Wasm32 fail-closed check passes deterministically.

### `compiler/src/backend/opt_trace.vri`
- change: Allocate `g_optTransformLog` in `optTraceReset` instead of lazily inside per-function `arena:` blocks in `optTransformTraceRecord`.
- reason: Lazy allocation placed the `StringBuilder` entity header inside function 1's sub-arena, causing a dangling-pointer crash on function 2 under `--json`.
- impact: `--json` optimization telemetry (`slp_vectorize` transformed/skipped/mutation_bypassed) passes cleanly.

### `tests/backend_convergence/test_simd_matrix_contract.sh`
- change: Updated inline fixtures from `or` to `||` (v3.11) and bounded `mut_tail` execution with `alarm 3`.
- reason: Align test script with Vir v3.11 boolean operators and prevent hung miscompiled mutation binaries.
- impact: Full SIMD matrix & mutation gate passes cleanly end-to-end.

## 6. Deviations from Plan

None. Live `linux-riscv64` execution was tested on `qemu-riscv64 8.2.2` and confirmed to segfault even on minimal `-O0` scalar `func main() -> int: out 0 end.`, establishing that the runtime blocker belongs to open `VIRC-ISS-0116` (standalone RISC-V ELF emission) rather than SIMD/RVV codegen.

## 7. Verification

| Test | Result | Evidence |
|---|---|---|
| 3-stage bit-exact self-host bootstrap (`virc 2026.2.78`, `-O2 -j 8`) | PASS | `Stage 2 == Stage 3` SHA-256 `b83189753d0cd0a1f39d7d06a3319adbfda76e11ca72e9eaba438b42a1b0a10b` |
| Live `linux-x86_64` runtime (`qemu-x86_64 7.0.0 -cpu max`) | PASS | `14/14` PASS (`simd_vector_spill_call_preserve_e2e.vri` & `simd_loop_post_iv_e2e.vri` across `-O0..-O3`, `--no-simd`, `--enable-avx2`, `--enable-avx2 --enable-fma`) + `6/6` PASS (`simd_hw_detect_fma_e2e.vri` with `vir_hw_simd_detect()` & single-rounding `math.fma()` `-2^-54` via `-L /usr/x86_64-linux-gnu` across `-O0..-O3`, `--enable-avx2`, `--enable-avx2 --enable-fma`) |
| `bash tests/test_fma_single_rounding_gate.sh` | PASS | ARM64 NEON FMLA + tensor `><` `-2^-54` + scalar `math.fma()` + RVV `VFMACC` + Wasm32 `E-WASM-UNSUPPORTED` fail-closed |
| `bash tests/backend_convergence/test_simd_matrix_contract.sh` | PASS | ARM64 O0..O3/`--no-simd`, x86-64 AVX2/SSE2 isolation, RVV structural/ELF, Wasm32 SIMD128 Node WASI runtime, telemetry & `--mutate-mir` |
| `tests/backend_convergence/test_mc_roundtrip.vri` | PASS | ALL MCModule Roundtrip & Mutation Tests PASSED (ARM64, x86-64 SSE2/AVX2/FMA3, RISCV64 RVV) |
| `./run_tests.sh 24` (`SIMD-012`..`SIMD-015` + native SIMD/atomic/GPU) | PASS | `9/9` PASS (`SIMD-012..015` `4/4` PASS) |
| `./run_tests.sh perf-hotspots` & `./bin/module-resolver-test` | PASS | All hotspot gates + `20/20` module resolver tests PASS |
| `perl tools/check_noncanonical_vir_syntax.pl`, `sync_virc.py --check`, `./bin/vir-pass-check` | PASS | `2919` canonical files, `virc.vri` synced, `0` architecture errors |
| Live `linux-riscv64` probe (`qemu-riscv64 8.2.2`) | BLOCKED (`VIRC-ISS-0116`) | Even minimal `-O0` scalar `out 0` segfaults (`rc=139`); RVV MC/asm/roundtrip pass 100%, standalone ELF runtime tracked by `VIRC-ISS-0116` |

## 8. Acceptance Criteria

- [x] AC #10: ARM64 NEON, x86-64 SSE2/AVX2/FMA3 (live on `qemu-x86_64 -cpu max`), and Wasm32 SIMD128 (live on Node WASI) verified at runtime with positive/negative feature gates; RISC-V RVV 1.0 verified via MC roundtrip, feature-gate negative checks, and `-S`/ELF emission (standalone ELF runtime tracked under `VIRC-ISS-0116`).
- [x] AC #14: O0–O3 runtime equivalence, `--no-simd`, scalar-tail, alias, alignment, mixed dtype, reduction, FMA, dynamic trip-count, and multi-target regression suites pass with 3-stage bit-exact self-host bootstrap (`virc 2026.2.77`); RISC-V ELF runtime explicitly handed off to `VIRC-ISS-0116`.

## 9. Known Limitations

- Live execution of `linux-riscv64` standalone ELF binaries awaits completion of `VIRC-ISS-0116`.

## 10. Remaining Work

- None for `VIRC-ISS-0036`. RISC-V 64 standalone ELF runtime execution is tracked in `VIRC-ISS-0116`.

## 11. Conclusion

`READY_FOR_CLOSE` — all SIMD-scoped acceptance criteria of `VIRC-ISS-0036` are verified with live multi-target execution (ARM64 NEON, x86-64 SSE2/AVX2/FMA3, Wasm32 SIMD128) and complete MC/structural verification for RISC-V RVV 1.0.

## 12. Related Papers

- `VIRC-ISS-0036`
- `VIRC-ISS-0116`
- `VIRC-PLN-0084`
- `VIRC-RPT-0137`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-16 | compiler | Accepted closure report for `VIRC-ISS-0036` on `virc 2026.2.77` with live x86-64 AVX2/FMA3 QEMU verification, Wasm32/telemetry bug fixes, and explicit `VIRC-ISS-0116` handoff for RISC-V standalone ELF runtime. |
| 2026-12-16 | compiler | Follow-up fix in `step_stream.vri` (`virc 2026.2.78`) resolving `-O0` `linux-x86_64` streaming symbol verification + live `6/6` execution of `simd_hw_detect_fma_e2e.vri` (`vir_hw_simd_detect()` + `math.fma()` `-2^-54`) via `qemu-x86_64 -cpu max -L /usr/x86_64-linux-gnu`. |
