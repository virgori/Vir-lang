---
id: "VIRC-ISS-0180"
type: "ISSUE"
domain: "VIRC"
title: "Fix x86-64 missing atomic stubs, ARM64 rt_promote_graph x12 clobber, x86-64 FMA cancellation, pe.vri LOC limit, and packed entity nested field inference"
status: "CLOSED"
severity: "S1"
priority: "P0"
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
  issues: []
  plans:
    - "VIRC-PLN-0159"
  reports:
    - "VIRC-RPT-0189"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "arm64"
  - "linux"
  - "atomics"
  - "arena"
  - "fma"
  - "packed"
  - "regression"
---

# VIRC-ISS-0180 — Fix x86-64 missing atomic stubs, ARM64 rt_promote_graph x12 clobber, x86-64 FMA cancellation, pe.vri LOC limit, and packed entity nested field inference

## 1. Summary

Full 33-group `./run_tests.sh full` sweeps across **macOS ARM64**, **Linux ARM64 (`quizzman`)**, and **Linux x86_64 (WSL2 Debian)** on `virc 2026.2.101` uncovered 7 concrete compiler/runtime bugs:
1. **x86-64 ELF missing all 12 `LIR_RT_ATOMIC_*` runtime stubs**: `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` fell through to `else: ret` for all 12 atomic operations. In `pass6RunParallelFuncs`, `atomic_add64(shm, 1)` returned `shm` (`0x7f... >= n_chunks`), causing all 4 forked workers on `linux-x86_64` to exit with zero work and trigger `[E6101]: unresolved TypeId` on **~99 tests** (`>= 128` functions) and `vir-test` compilation.
2. **ARM64 `rt_promote_graph` recursive `x12` clobber (`SIGSEGV`)**: `compiler/src/lower/lir_codegen/rt_stubs_base.vri:252-259` saved only `x13` (loop offset) and NOT `x12` (`payload_size`) across the recursive `bl rt_promote_graph` call. When a smaller parent promoted a larger child, `x12` was overwritten with the child's size, reading past the parent object off the top of Linux ARM64's 256MB `mmap` (`SIGSEGV` `rc=139` on `json_canonical_consumer_e2e` and `json_compat_consumer_e2e`).
3. **x86-64 `rt_matmul_f64` / `rt_fma_f64` double rounding**: `emit_x86_matmul_f64_sse2_kernel` always emitted unfused `mulpd+addpd` / `mulsd+addsd`, failing `tests/strict_v2/fma_f64_cancellation_e2e.vri` (`expected -1.0 * 2^-54, got scaled=0.0`) on FMA3-capable x86-64 CPUs.
4. **`pe.vri` 500-LOC architecture gate violation**: `VIRC-ISS-0178` increased `compiler/src/backend/pe.vri` to 513 lines, triggering `vir-pass-check` failure (`limit: <= 500`).
5. **`packed entity` nested field inference regression (`G7`)**: `VIRC-ISS-0176` returned `"int"` for all `AstType.PackedDef` fields in `type_str.vri` and skipped `PackedDef` in `type_infer.vri` even though `mold` bitfields use `AstType.RegisterDef`, breaking `outer.inner.low` in `tests/strict_v2/packed_nested_layout_e2e.vri` (`[E3008] Unknown entity field access 'low'`).
6. **ARM64 `-S` assembly printer emitting `fmov dN, sp` instead of `xzr` (`G3 backend_convergence` & `G3 TLS native backend`)**: `compiler/src/ir/mc/mc_printer/inst_arm64.vri` and `inst_arm64_hi.vri` used `reg_name(31)` (`"sp"`) instead of `reg_name_xzr(31)` (`"xzr"`) for `ARM64_FMOV_DX`, `ARM64_FMOV_XD`, `ARM64_SCVTF_DX`, `ARM64_FCVTZS_XD`, and `LDR_D_REG_LSL3`/`STR_D_REG_LSL3` index registers, causing `clang` assembler rejection on `-S` output.
7. **`string_rt.vri` hardcoded 10 MB fat-string cap blocking self-host preprocess**: `fat_str_len`, `fat_str_byte_at`, `fat_str_eq`, `fat_str_to_cstr`, and `fat_cstr_eq` rejected valid `String` headers with `slen > 10000000`, falling through to `rt_strlen(header_ptr)` (returning 1–5 bytes depending on ASLR) once preprocessed `compiler/src/entry.vri` crossed `10,006,131` bytes.

## 2. Context

Discovered during full 33-group regression verification across macOS ARM64 (`2,008/2,026`), Linux ARM64 (`quizzman`), and Linux x86_64 (`vir-windows` WSL2).

## 3. Expected Behavior

- All 12 x86-64 atomic stubs (`LOAD/STORE/ADD/SUB/CAS/EXCHANGE` 32/64) execute atomically with identical return semantics to ARM64, so `pass6RunParallelFuncs` works on `linux-x86_64` without `-j 1`.
- ARM64 `rt_promote_graph` preserves `x12` across recursive child promotion so `json_canonical_consumer_e2e` and `json_compat_consumer_e2e` pass with exit 0 on Linux ARM64 and macOS ARM64.
- x86-64 `rt_matmul_f64` / `rt_fma_f64` dynamically dispatches via `cpuid` to single-rounding FMA3 (`vfmadd231pd` / `vfmadd231sd`) when supported, passing `fma_f64_cancellation_e2e.vri`.
- `compiler/src/backend/pe.vri` is `<= 500` LOC (`vir-pass-check` passes with 0 errors).
- `packed_nested_layout_e2e.vri` compiles and passes (`G7`) while all 35/35 `mold`/`register` tests (`G16`) continue to pass.

## 4. Actual Behavior

- `linux-x86_64`: `tests/vri/test_48.vri` and ~98 other files fail with `[E6101]` under default `-j 4`, while `-j 1` passes; `fma_f64_cancellation_e2e.vri` exits `2` with `scaled=0.0`.
- `linux-arm64`: `json_canonical_consumer_e2e.vri` and `json_compat_consumer_e2e.vri` crash with `SIGSEGV` (`rc=139`) at `ldr x0, [x22, x13]` (`0xfffff7e00000`).
- `macos-arm64`: `vir-pass-check` fails on `pe.vri` (513 LOC); `packed_nested_layout_e2e.vri` fails with `[E3008]`.

## 5. Reproduction

```sh
# 1. Linux x86_64 parallel pass 6 atomic stub bug:
./bin/virc tests/vri/test_48.vri -o /tmp/t48   # E6101 under -j 4, PASS under -j 1
# 2. Linux ARM64 rt_promote_graph SIGSEGV:
./bin/virc -O2 tests/strict_v2/json_canonical_consumer_e2e.vri -o /tmp/jcan && /tmp/jcan # SIGSEGV 139
# 3. Linux x86_64 FMA cancellation:
./bin/virc -O2 tests/strict_v2/fma_f64_cancellation_e2e.vri -o /tmp/fma && /tmp/fma # rc=2, scaled=0.0
# 4. macOS/Linux pe.vri LOC & PackedDef:
python3 tools/check_pass_architecture.py
./bin/virc -O0 tests/strict_v2/packed_nested_layout_e2e.vri -o /tmp/pk
```

## 6. Evidence

- `CONFIRMED`: On `vir-windows` WSL2, `./bin/virc -j 1 tests/vri/test_48.vri` exits 0 (`WSL_J1_OUT=0`), while default `-j 4` fails `[E6101]` because `LIR_RT_ATOMIC_*` has no branch in `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`.
- `CONFIRMED`: `gdb` + `objdump -D` on `quizzman` captured `SIGSEGV` at `0x41fd70: ldr x0, [x22, x13]` (`x22=0xfffff7dffff0`, `x13=0x10`, `x12=0x30`, `x28=0xffffe7e00000`) immediately after `bl 0x41fbb8` with only `str x13, [sp]` saving `x13` and omitting `x12`.
- `CONFIRMED`: `parse_mold_def` produces `AstType.RegisterDef`, not `AstType.PackedDef`.

## 7. Scope

### Affected
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri`
- `compiler/src/lower/lir_codegen_x86/rt_stubs_math/tensor.vri`
- `compiler/src/backend/codegen_x86.vri`
- `compiler/src/lower/lir_codegen/rt_stubs_base.vri`
- `compiler/src/backend/pe.vri` & `compiler/src/backend/pe/reloc.vri`
- `compiler/src/ir/mc/mc_printer/inst_arm64.vri` & `compiler/src/ir/mc/mc_printer/inst_arm64_hi.vri`
- `compiler/src/rt/string_rt.vri`
- `compiler/src/semantic/typecheck/type_str.vri` & `compiler/src/lower/ast_to_mir/layout/type_infer.vri`

### Not affected
- Operator precedence (`G30`), JumpTable (`vm.vri`), ARM64 NEON/FMA.

## 8. Impact

Blocks ~99+ tests and `vir-test` compilation on native `linux-x86_64`, crashes JSON stdlib consumers on `linux-arm64`, breaks IEEE-754 FMA cancellation on `x86_64`, and causes 3 regressions on `macos-arm64` (`G3` `vir-pass-check`, `G7` `packed_nested_layout_e2e`).

## 9. Preliminary Analysis

All 5 root causes are verified directly in compiler source and machine code disassembly.

## 10. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap succeeds on macOS ARM64 (`virc 2026.2.102`).
- [x] `vir-pass-check` passes with `0 errors`; `packed_nested_layout_e2e.vri` (`G7`) and all `35/35` `G16` tests pass.
- [x] `json_canonical_consumer_e2e.vri` and `json_compat_consumer_e2e.vri` pass (`rc=0`) on `linux-arm64` (`quizzman`).
- [x] Native `virc` (`2026.2.102`) on WSL2 `linux-x86_64` compiles and runs `test_48.vri`, `collections_vec_consumer_e2e.vri`, `vir-test`, and `fma_f64_cancellation_e2e.vri` with default `-j 4` (`rc=0`).

## 11. Related Papers

### Issues
- `VIRC-ISS-0178`, `VIRC-ISS-0179`

### Plans
- `VIRC-PLN-0159`

### Reports
- `VIRC-RPT-0189`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0180` from full 33-group test sweeps across macOS ARM64, Linux ARM64, and Linux x86_64 (`virc 2026.2.101`). |
| 2026-12-21 | Linked VIRC-RPT-0189 |
