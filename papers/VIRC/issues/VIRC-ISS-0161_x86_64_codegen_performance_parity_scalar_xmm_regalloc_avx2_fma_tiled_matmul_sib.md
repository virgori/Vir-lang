---
id: "VIRC-ISS-0161"
type: "ISSUE"
domain: "VIRC"
title: "x86-64 codegen performance parity: scalar XMM regalloc, AVX2/FMA tiled matmul, SIB addressing, and x86-64 runtime SIMD verification"
status: "OPEN"
severity: "S3"
priority: "P2"
created: "2026-12-16"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "ir/lir/regalloc"
  - "lower/lir_to_mc"
  - "lower/lir_codegen"
  - "simd"
related:
  issues:
    - "VIRC-ISS-0160"
  plans:
    - "VIRC-PLN-0182"
  reports:
    - "VIRC-RPT-0169"
    - "VIRC-RPT-0215"
supersedes: null
superseded_by: null
tags:
  - "x86-64"
  - "performance"
  - "simd"
  - "avx2"
  - "sse2"
  - "regalloc"
  - "matmul"
---

# VIRC-ISS-0161 — x86-64 codegen performance parity: scalar XMM regalloc, AVX2/FMA tiled matmul, SIB addressing, and x86-64 runtime SIMD verification

## 1. Summary

The `VIRC-ISS-0157`..`0160` ARM64 performance campaign closed 4–8× throughput gaps on Apple Silicon ARM64, while `VIRC-ISS-0160` also implemented x86-64 SSE2/AVX2/FMA lowering (`compiler/src/lower/lir_to_mc/x86_64/vec_store.vri`) and verified its `-O3 -S` disassembly. Three x86-64 backend optimizations and live x86-64 runtime execution verification remain to bring x86-64 codegen to full parity with ARM64:

1. **Scalar `f64` XMM register allocation (`VIRC-ISS-0157` parity):** `compiler/src/ir/lir/regalloc/fp_alloc.vri` currently targets ARM64 only (`d8..d31`); x86-64 scalar FP code still shuttles values through GPRs via `movq`.
2. **Cache-blocked AVX2/FMA `f64` tensor matmul microkernel (`VIRC-ISS-0159` parity):** `tensor **` / `><` on x86-64 lacks a cache-blocked `ymm` microkernel comparable to `matmul_f64_neon.vri`.
3. **x86-64 SIB indexed addressing (`VIRC-ISS-0158` parity):** MIR loop BCE (`loop_bce.vri`) already benefits x86-64, but x86-64 lowering does not yet fold `base + idx * scale` loads/stores into native SIB addressing `[base + idx*scale]`.
4. **Live x86-64 runtime execution verification (`VIRC-ISS-0160` follow-up):** `tests/strict_v2/dynamic_f64_autovec_e2e.vri` and the `i-k-j` matmul benchmark have been cross-compiled and disassembly-verified on `linux-x86_64` (SSE2, AVX2+FMA, `--no-simd`), but still need live execution and benchmarking on an x86-64 Linux/Windows host or container.

## 2. Context

Developed on an Apple Silicon (`macos-arm64`) host without an x86-64 Docker/QEMU runner; ARM64 runtime verification and x86-64 cross-compile/disassembly checks completed under `VIRC-ISS-0157`..`0160`. This issue tracks the x86-64 backend parity work and live x86-64 execution validation cleanly without reopening closed ARM64 issues.

## 3. Expected Behavior

- `fp_alloc.vri` (or an x86-64 counterpart) allocates scalar `f64` values in `xmm` registers on x86-64 (respecting SysV AMD64 vs Windows AMD64 `xmm6..xmm15` callee-saved ABI).
- x86-64 `tensor **` / `><` dispatches to a cache-blocked SSE2/AVX2/FMA `f64` microkernel.
- x86-64 strided byte/word/qword loads and stores fold into SIB addressing `[base + idx*scale]`.
- `tests/strict_v2/dynamic_f64_autovec_e2e.vri` and x86-64 benchmarks execute and pass on real `linux-x86_64` hardware/container across baseline SSE2, `--enable-avx2 --enable-fma`, and `--no-simd`.

## 4. Actual Behavior

- `fp_alloc.vri` returns early when `get_codegen_target() != TargetArch.ARM64`.
- `matmul_f64_neon.vri` is ARM64-only.
- `x86_64/vec_store.vri` is implemented and disassembly-verified (`11` SSE2 `pd`, `24` AVX2+FMA, `0` under `--no-simd`), but has not been executed on an x86-64 CPU yet.

## 5. Reproduction

On an x86-64 Linux host (or x86-64 container):

```sh
./bin/virc --target linux-x86_64 -O3 tests/strict_v2/dynamic_f64_autovec_e2e.vri -o /tmp/autovec_sse2 && /tmp/autovec_sse2
./bin/virc --target linux-x86_64 --enable-avx2 --enable-fma -O3 tests/strict_v2/dynamic_f64_autovec_e2e.vri -o /tmp/autovec_avx2 && /tmp/autovec_avx2
```

## 6. Evidence

- `CONFIRMED` (`compiler/src/ir/lir/regalloc/fp_alloc.vri:294`): `if get_codegen_target() != TargetArch.ARM64 do out 0 end`.
- `CONFIRMED` (`VIRC-RPT-0169`): `x86_64/vec_store.vri` disassembly verified (`11` SSE2 `addpd`/`subpd`/`mulpd`, `24` AVX2+FMA `vfmadd213pd`/`vaddpd`/`vsubpd`/`vmulpd`/`vbroadcastsd`/`vzeroupper`, `0` under `--no-simd`); live x86-64 execution deferred to this issue.

## 7. Scope

### Affected

- `compiler/src/ir/lir/regalloc/fp_alloc.vri`
- `compiler/src/lower/lir_to_mc/x86_64/`
- `compiler/src/lower/lir_codegen/rt_stubs_math/`

### Not affected / Unknown

- ARM64 NEON codegen (already verified under `VIRC-ISS-0157`..`0160`).

## 8. Impact

Brings x86-64 numeric, AI, and loop-heavy Vir workloads to the same C/Rust `-O3` performance tier achieved on ARM64 and validates `x86_64/vec_store.vri` end-to-end on real x86-64 hardware.

## 9. Preliminary Analysis

- `CONFIRMED`: All x86-64 SSE2/AVX2/FMA MC opcodes are already implemented, verified, printed, and encoded.
- `HYPOTHESIS`: Extending `fp_alloc.vri` for SysV/Win64 `xmm` ABI and adding a tiled AVX2/FMA matmul kernel will yield `>= 3x` speedups on x86-64 matching ARM64 gains.

## 10. Acceptance Criteria

- [x] Scalar `f64` XMM register allocation implemented on x86-64 (SysV & Win64 ABI compliant; `mandelbrot` `1.02x` vs `gcc -O3` on i5-1235U, `VIRC-RPT-0215`).
- [ ] Cache-blocked AVX2/FMA `f64` tensor matmul microkernel implemented and verified bit-exact on x86-64.
- [x] x86-64 SIB indexed addressing `[base + idx*scale]` folded for strided loads/stores (`VIRC-PLN-0182`, `VIRC-RPT-0215`).
- [x] `tests/strict_v2/dynamic_f64_autovec_e2e.vri` and manual `i-k-j` matmul benchmark executed and verified on real `linux-x86_64` (SSE2, AVX2+FMA, `--no-simd`) and `windows-x86_64` (`VIRC-RPT-0215`).

## 11. Related Papers

### Issues

- `VIRC-ISS-0157` — ARM64 scalar FP register allocation.
- `VIRC-ISS-0158` — MIR loop BCE & ARM64 indexed addressing.
- `VIRC-ISS-0159` — ARM64 NEON cache-blocked `f64` tensor matmul microkernel.
- `VIRC-ISS-0160` — Generalized dynamic-trip-count `f64` auto-vectorization (ARM64 verified runtime, x86-64 verified disassembly).

### Plans

- None yet.

### Reports

- `VIRC-RPT-0169`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Opened `VIRC-ISS-0161` to track x86-64 performance parity and live x86-64 runtime verification of `VIRC-ISS-0160`. |
