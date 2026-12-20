---
id: "VIRC-RPT-0189"
type: "REPORT"
domain: "VIRC"
title: "Verify x86-64 atomics, ARM64 rt_promote_graph x12, x86-64 FMA3, ARM64 xzr printer, 1GiB fat_str cap, pe.vri LOC, and PackedDef fixes in virc 2026.2.102"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "lower/lir_codegen"
  - "lower/lir_codegen_x86"
  - "backend/codegen_x86"
  - "backend/pe"
  - "ir/mc/mc_printer"
  - "rt/string_rt"
  - "semantic/typecheck"
  - "lower/ast_to_mir"
related:
  issues:
    - "VIRC-ISS-0180"
  plans:
    - "VIRC-PLN-0159"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "arm64"
  - "linux"
  - "macos"
  - "atomics"
  - "arena"
  - "fma"
  - "packed"
  - "mc_printer"
---

# VIRC-RPT-0189 — Verify x86-64 atomics, ARM64 rt_promote_graph x12, x86-64 FMA3, ARM64 xzr printer, 1GiB fat_str cap, pe.vri LOC, and PackedDef fixes in virc 2026.2.102

## 1. Executive Summary

All 7 compiler/runtime defects tracked in `VIRC-ISS-0180` are resolved and verified in `virc 2026.2.102`, passing 3-stage bit-exact self-host bootstrap on macOS ARM64 (`8,858,092` bytes identical between Stage 2 and Stage 3) and live execution verification across macOS ARM64, Linux ARM64 (`quizzman`), and Linux x86_64 (WSL2 Debian on Intel i5-1235U).

## 2. Source Issues

- `VIRC-ISS-0180`

## 3. Source Plans

- `VIRC-PLN-0159`

## 4. Implementation Summary

1. Implemented all 12 missing x86-64 System V atomic runtime stubs (`LIR_RT_ATOMIC_{LOAD,STORE,ADD,SUB,CAS,EXCHANGE}{32,64}`) in `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`.
2. Preserved `x12` (`payload_size`) at `[sp, #8]` across recursive `bl rt_promote_graph` in `compiler/src/lower/lir_codegen/rt_stubs_base.vri`.
3. Added `x86_emit_vfmadd231pd_xmm` / `x86_emit_vfmadd231sd_xmm` (`codegen_x86.vri`) and runtime `cpuid` leaf-1 FMA3 dispatch in `emit_lir_rt_matmul_f64_stub_x86` (`tensor.vri`).
4. Extracted `pe_append_and_resolve_data` from `pe.vri` (513 LOC -> 447 LOC) into `pe/reloc.vri` using an `arena:` block for temporary hash tables.
5. Restricted the bitfield `"int"` / `tdesc=0` shortcut in `type_str.vri` and `type_infer.vri` to `AstType.RegisterDef` only, preserving nested entity field types on `AstType.PackedDef`.
6. Switched `ARM64_FMOV_DX`, `ARM64_FMOV_XD`, `ARM64_SCVTF_DX`, `ARM64_FCVTZS_XD`, and `ARM64_{LDR,STR}_D_REG_LSL3` index operands in `inst_arm64.vri` / `inst_arm64_hi.vri` from `reg_name` to `reg_name_xzr` so register 31 prints as `xzr` instead of `sp`.
7. Raised the fat-string length cap in `compiler/src/rt/string_rt.vri` from `10,000,000` (10 MB) / `1,048,576` (1 MB) to `1,073,741,824` (1 GiB) after preprocessed `compiler/src/entry.vri` crossed `10,006,131` bytes.
8. Bumped compiler version to `2026.2.102` in `compiler/src/main/driver/config.vri`.

## 5. Changes by Component

### `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`
- change: Added all 12 x86-64 atomic runtime stubs matching ARM64 return semantics.
- reason: `pass6RunParallelFuncs` on `linux-x86_64` called `atomic_add64` which fell through to `ret` returning the shm pointer, skipping all Pass 6 chunks and triggering `[E6101]`.
- impact: Unblocks default `-j 4` compilation on `linux-x86_64` (~99 tests + `vir-test`).

### `compiler/src/lower/lir_codegen/rt_stubs_base.vri`
- change: Saved/restored `x12` at `[sp, #8]` around recursive `bl rt_promote_graph`.
- reason: Recursive child promotion clobbered the parent's `payload_size` in `x12`, causing OOB reads / `SIGSEGV` (`rc=139`) on Linux ARM64.
- impact: Fixes `json_canonical_consumer_e2e` and `json_compat_consumer_e2e` on Linux ARM64 and eliminates latent OOB reads on macOS ARM64.

### `compiler/src/backend/codegen_x86.vri` & `compiler/src/lower/lir_codegen_x86/rt_stubs_math/tensor.vri`
- change: Added `vfmadd231pd`/`vfmadd231sd` emitters and runtime `cpuid` leaf-1 FMA3 dispatch in `emit_lir_rt_matmul_f64_stub_x86`.
- reason: Unfused SSE2 `mul+add` double-rounded catastrophic cancellation in `fma_f64_cancellation_e2e.vri`.
- impact: Passes IEEE-754 single-rounding FMA cancellation on FMA3 CPUs with SSE2 fallback.

### `compiler/src/backend/pe.vri` & `compiler/src/backend/pe/reloc.vri`
- change: Extracted `pe_append_and_resolve_data` into `pe/reloc.vri` and switched `pe/reloc.vri` to `include rt_vec_rt` / `include rt_string_rt`.
- reason: `pe.vri` exceeded the 500-LOC pass-architecture gate (513 LOC).
- impact: `pe.vri` is now 447 LOC; `vir-pass-check` passes 5/5 gates with 0 errors.

### `compiler/src/semantic/typecheck/type_str.vri` & `compiler/src/lower/ast_to_mir/layout/type_infer.vri`
- change: Narrowed bitfield shortcut from `PackedDef || RegisterDef` to `RegisterDef` only.
- reason: `packed entity` allows nested entity fields (whereas `mold`/`register` uses `RegisterDef`).
- impact: `Group 7` reaches `65/65 PASS` while `Group 16` remains `35/35 PASS`.

### `compiler/src/ir/mc/mc_printer/inst_arm64.vri` & `inst_arm64_hi.vri`
- change: Replaced `reg_name(...)` with `reg_name_xzr(...)` on `ARM64_FMOV_DX`, `ARM64_FMOV_XD`, `ARM64_SCVTF_DX`, `ARM64_FCVTZS_XD`, and `ARM64_{LDR,STR}_D_REG_LSL3` index operands.
- reason: Register 31 printed as `sp` (`fmov d0, sp`), causing `clang` assembler failures on `-S` output.
- impact: Restores `test_backend_convergence_gates.sh` (`62/62 PASS`) and `test_security_tls_backend_contract.sh` (`-O0..-O3` PASS).

### `compiler/src/rt/string_rt.vri`
- change: Raised fat-string length cap from `10000000` / `1048576` to `1073741824` (1 GiB).
- reason: Preprocessed `compiler/src/entry.vri` reached `10,006,131` bytes, causing `fat_str_len` to fall through to `rt_strlen(header_ptr)`.
- impact: Restores reliable self-host preprocessing beyond 10 MB.

## 6. Deviations from Plan

During bootstrap and macOS verification, two additional defects (#6 ARM64 `fmov dN, xzr` printer and #7 `string_rt.vri` 10 MB fat-string cap) were diagnosed and incorporated directly into `VIRC-ISS-0180` / `VIRC-PLN-0159` before bootstrap so `virc 2026.2.102` ships cleanly.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 3-stage bit-exact self-host bootstrap (`virc 2026.2.102`) | PASS | `STAGE2_STAGE3_BIT_EXACT=PASS` (`8,858,092` bytes identical, `10,006,131` bytes preprocessed) |
| macOS ARM64 `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | PASS | Output `1679159690` across all 4 opt levels |
| `python3 tools/check_pass_architecture.py` | PASS | `PASS: Architecture verified — 0 errors across 5 gates` |
| `tests/backend_convergence/test_backend_convergence_gates.sh` | PASS | `ALL 62 / 62 CHECKS PASSED` (exit 0) |
| `tests/stdlib_contract/test_security_tls_backend_contract.sh` | PASS | `SEC-TLS-BACKEND (-O0..-O3)` + `SEC-TLS-MISSING-BACKEND` PASS |
| macOS ARM64 `./run_tests.sh 7` | PASS | `65/65 PASS` (100%) |
| macOS ARM64 `./run_tests.sh 16` | PASS | `35/35 PASS` (100%) |
| Linux ARM64 (`quizzman`) `json_canonical_consumer_e2e` & `json_compat_consumer_e2e` (`-O0`, `-O2`) | PASS | Exit 0 across both fixtures and opt levels (was `SIGSEGV 139`) |
| Linux ARM64 (`quizzman`) `packed_nested_layout_e2e` & `vm.vri` | PASS | Exit 0; `vm.vri => 1679159690` |
| Linux x86_64 (WSL2) `test_48.vri`, `collections_vec_consumer_e2e.vri`, `packed_nested_layout_e2e.vri` (default `-j 4`) | PASS | All compiled & ran exit 0 under default `-j 4` |
| Linux x86_64 (WSL2) `fma_f64_cancellation_e2e.vri` (`-O0`, `-O2`) | PASS | Exit 0 at both `-O0` and `-O2` on Intel i5-1235U |
| Linux x86_64 (WSL2) `./bin/virc -O2 tools/vir-test/src/main.vri -o ./bin/vir-test` (default `-j 4`) | PASS | Compiled cleanly exit 0 |

### Regression

Zero regressions observed; JumpTable (`vm.vri`) and register/mold (`G16: 35/35`) gates remain 100% green.

### Conformance

All 7 defects satisfy their specification and runtime invariants across ARM64 and x86-64.

## 8. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap succeeds on macOS ARM64 (`virc 2026.2.102`).
- [x] `vir-pass-check` passes with `0 errors`; `packed_nested_layout_e2e.vri` (`G7`: `65/65`) and all `35/35` `G16` tests pass; `backend_convergence` (`62/62`) and `TLS` (`-O0..-O3`) pass.
- [x] `json_canonical_consumer_e2e.vri` and `json_compat_consumer_e2e.vri` pass (`rc=0`) on `linux-arm64` (`quizzman`).
- [x] Native `virc` (`2026.2.102`) on WSL2 `linux-x86_64` compiles and runs `test_48.vri`, `collections_vec_consumer_e2e.vri`, `vir-test`, and `fma_f64_cancellation_e2e.vri` with default `-j 4` (`rc=0`).

## 9. Known Limitations

- Remaining macOS/Linux test harness and semantic/borrow failures (`run_tests.sh` hardcoded `macos-arm64`, `compiler/generated/virc.vri` sync, `G3` raw `native_read_i64` allowlist, `G5`/`G11`/`G12`/`G18`/`G27`, Windows `string_embedded_nul_e2e`) are outside `VIRC-ISS-0180` and tracked in subsequent issues.

## 10. Remaining Work

Track `run_tests.sh` host-target auto-detection, `virc.vri` bundle sync, and remaining macOS/Linux/Windows test failures in `VIRC-ISS-0181` and `VIRC-ISS-0182`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0180`
- `VIRC-PLN-0159`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial verification report accepted for `virc 2026.2.102`. |
