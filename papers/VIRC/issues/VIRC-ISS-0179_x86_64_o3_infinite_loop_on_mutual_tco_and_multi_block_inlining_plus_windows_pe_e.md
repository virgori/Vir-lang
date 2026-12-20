---
id: "VIRC-ISS-0179"
type: "ISSUE"
domain: "VIRC"
title: "x86-64 O3 infinite loop on mutual TCO and multi-block inlining plus Windows PE E3104 on math.sqrt"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "lower/lir_to_mc/x86_64"
  - "backend/opt_backend"
  - "backend/pe"
related:
  issues:
    - "VIRC-ISS-0178"
  plans:
    - "VIRC-PLN-0158"
  reports:
    - "VIRC-RPT-0188"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "windows"
  - "linux-x86_64"
  - "tco"
  - "inlining"
  - "sqrt"
  - "regression"
---

# VIRC-ISS-0179 — x86-64 O3 infinite loop on mutual TCO and multi-block inlining plus Windows PE E3104 on math.sqrt

## 1. Summary

Live execution of 25 cross-compiled `-O3` tests/benchmarks (`virc 2026.2.95`) on `vir-windows` (Intel Core i5-1235U with AVX2/FMA, under both WSL2 Debian `linux-x86_64` and native `windows-x86_64`) revealed two concrete x86-64 / Windows backend defects:
1. **x86-64 `-O3` infinite loop (timeout >15s) on BOTH `linux-x86_64` and `windows-x86_64`**:
   - `tests/strict_v2/tail_call_mutual_and_tre_e2e.vri` hangs infinitely at `-O3` (passes in `<1 ms` on `macos-arm64`).
   - `tests/strict_v2/mir_inline_multiblock_and_f64_leaf_e2e.vri` hangs infinitely at `-O3` (passes in `<1 ms` on `macos-arm64`).
2. **Windows PE ABI rejects `import sqrt from math` with `E3104`**:
   - Cross-compiling `arm64_entity_sroa_bump_fold_imm_addr_e2e.vri`, `benchmarks/suite/raytrace/raytrace.vri`, and `benchmarks/suite/nbody/nbody.vri` for `windows-x86_64` fails with `virc: error [E3104]: @bind(c) is unsupported for the selected Windows ABI`, because `math.sqrt` lacks native x86-64 `sqrtsd` intrinsic lowering (unlike ARM64 `fsqrt` added in `VIRC-ISS-0167`).

## 2. Context

Discovered during live cross-platform verification on `vir-windows` (`virc 2026.2.95`). Notably, 21/25 tests on `linux-x86_64` and 19/22 tests on `windows-x86_64` — including the new `VIRC-ISS-0173` x86-64 SSE2 and AVX2 2D Jacobi Stencil vectorizers (`stencil_vec`, `bch_stencil_avx2` `22.0 ms`, `bch_stencil_sse2` `25.8 ms`, `641563690` bit-exact), `autovec`, `matmul_tiled`, `bch_vm`, `bch_raytrace` (Linux), `bch_sha256`, `bch_sieve`, `bch_fannkuch`, `bch_stream_avx2`, and all `v3.11.0` precedence tests — executed cleanly and bit-exact.

## 3. Expected Behavior

- `tail_call_mutual_and_tre_e2e.vri` and `mir_inline_multiblock_and_f64_leaf_e2e.vri` compile and terminate with matching output (`rc=0`) at `-O0..-O3` on both `linux-x86_64` and `windows-x86_64`.
- `sqrt(x)` from `math` lowers to native x86-64 `sqrtsd` (mirroring ARM64 `fsqrt` in `VIRC-ISS-0167`) so `raytrace.vri`, `nbody.vri`, and `entity_sroa` compile and run natively on `windows-x86_64` without `@bind(c)` `E3104`.

## 4. Actual Behavior

- Both `tco_mutual` and `inline_mb` time out after 15 seconds on WSL2 `linux-x86_64` and native `windows-x86_64`.
- `windows-x86_64` compilation of any file importing `sqrt from math` aborts with `[E3104]: @bind(c) is unsupported for the selected Windows ABI`.

## 5. Reproduction

```sh
./bin/virc --target linux-x86_64 -O3 tests/strict_v2/tail_call_mutual_and_tre_e2e.vri -o /tmp/tco_x86
./bin/virc --target linux-x86_64 -O3 tests/strict_v2/mir_inline_multiblock_and_f64_leaf_e2e.vri -o /tmp/mb_x86
# Run /tmp/tco_x86 and /tmp/mb_x86 on any x86-64 Linux host -> infinite loop (>15s timeout).

./bin/virc --target windows-x86_64 -O3 benchmarks/suite/raytrace/raytrace.vri -o /tmp/rt.exe
# Exits 1 with [E3104]: @bind(c) is unsupported for the selected Windows ABI.
```

## 6. Evidence

- `OBSERVED` (`vir-windows`, Intel Core i5-1235U, `virc 2026.2.95 -O3`):
  - Linux x86_64 (WSL2): `tco_mutual` timed out (`>15s`), `inline_mb` timed out (`>15s`).
  - Windows x86_64 (PE32+): `tco_mutual.exe` timed out (`>15s`), `inline_mb.exe` timed out (`>15s`).
  - Windows x86_64 cross-compile: `entity_sroa`, `bch_raytrace`, `bch_nbody` failed with `[E3104]`.
  - Meanwhile `stencil_vec`, `bch_stencil_avx2`, `bch_stencil_sse2`, `autovec`, `matmul_tiled`, `bch_vm`, `bch_sha256`, `bch_sieve`, `bch_fannkuch`, `bch_stream_avx2`, `prec_bit`, `prec_cast`, `prec_shift` all passed bit-exact (`rc=0`).

## 7. Scope

### Affected
- `compiler/src/lower/lir_to_mc/x86_64.vri` (x86-64 `LirOp.TailCall` stack-frame teardown / argument-shuffle lowering, and multi-block inlined branch/label lowering).
- `compiler/src/backend/opt_backend.vri` + `compiler/src/lower/lir_to_mc/x86_64/` (native `sqrtsd` intrinsic lowering for `math.sqrt` bypassing `@bind(c)` on Windows PE).

### Not affected
- ARM64 (`macos-arm64`) where both tests pass in `<1 ms` and `math.sqrt` uses native `fsqrt`.

## 8. Impact

Causes silent infinite loops in x86-64 `-O3` binaries using mutual tail calls or multi-block inlined helpers, and blocks all floating-point `math.sqrt` programs (`raytrace`, `nbody`, scientific workloads) from compiling for `windows-x86_64`.

## 9. Preliminary Analysis

- `HYPOTHESIS`:
  1. `tail_call_mutual_and_tre_e2e` likely hits a bug in x86-64 `LirOp.TailCall` argument/stack handling or jump target encoding (`jmp` back to self or wrong label).
  2. `mir_inline_multiblock_and_f64_leaf_e2e` likely hits an x86-64 branch/label or `f64` compare/loop condition miscompilation after multi-block inlining.
  3. Lowering `sqrt` to x86-64 `sqrtsd` (already available in SSE2 baseline) mirrors `VIRC-ISS-0167` (`fsqrt`) and eliminates the Windows PE `@bind(c)` dependency while also accelerating x86-64 `nbody` (`999.7 ms` currently via libm/fallback) and `raytrace`.

## 10. Acceptance Criteria

- [x] `tail_call_mutual_and_tre_e2e.vri` and `mir_inline_multiblock_and_f64_leaf_e2e.vri` pass (`rc=0`, matching output) across `-O0..-O3` on live `linux-x86_64` and `windows-x86_64` (`vir-windows`).
- [x] `math.sqrt` lowers natively to `sqrtsd` on `x86_64` so `entity_sroa`, `raytrace.vri`, and `nbody.vri` compile and pass bit-exact on both `windows-x86_64` and `linux-x86_64`.
- [x] 3-stage self-host bootstrap stays bit-exact.

## 11. Related Papers

### Issues
- `VIRC-ISS-0178` — x86-64 self-host cross-compilation `-O2` `SIGSEGV` and `-O0` `O(N²)` MC encoder stall.

### Plans
- `VIRC-PLN-0158` — Fix MIR multi-block inlining PHI index lookup and add native x86-64 `sqrtsd` lowering for `math.sqrt`.

### Reports
- `VIRC-RPT-0188` — Accepted verification report (`virc 2026.2.101`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0179` from live `vir-windows` (WSL2 Linux x86_64 & native Windows PE32+) execution of 25 cross-compiled `-O3` tests/benchmarks on `virc 2026.2.95`. |
| 2026-12-21 | Linked `VIRC-PLN-0158` and moved to `IMPLEMENTING`. |
| 2026-12-21 | Closed following `VIRC-RPT-0188` (`virc 2026.2.101`). |
| 2026-12-21 | Linked VIRC-PLN-0158 |
| 2026-12-21 | Linked VIRC-RPT-0188 |
