---
id: "VIRC-ISS-0172"
type: "ISSUE"
domain: "VIRC"
title: "Small entity SROA across inlined calls, constant-size bump-arena fastpath folding, and ARM64 base-immediate field addressing"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-17"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "opt/sroa"
  - "opt/inlining"
  - "lower/lir_to_mc"
related:
  issues:
    - "VIRC-ISS-0169"
    - "VIRC-ISS-0170"
  plans:
    - "VIRC-PLN-0151"
  reports:
    - "VIRC-RPT-0181"
supersedes: null
superseded_by: null
tags:
  - "sroa"
  - "entity"
  - "arena"
  - "arm64"
  - "codegen"
  - "performance"
---

# VIRC-ISS-0172 — Small entity SROA across inlined calls, constant-size bump-arena fastpath folding, and ARM64 base-immediate field addressing

## 1. Summary

Idiomatic Vir programs that model small value aggregates with `entity` (such as `entity Vec3 { x: f64; y: f64; z: f64 }` in a `1024×1024` 4-sphere Raytracer) run **`5.92×` slower than C++ `-O3`** (`76.87 ms` vs `12.98 ms`) and **`4.55×` slower than Go** (`16.88 ms`) on Apple M2 with `virc 2026.2.89 -O3`. Disassembly of `raytrace.vri` (and `vm.vri`, `1.79×`) reveals three concrete codegen bottlenecks:

1. **No post-inlining SROA / allocation elimination for small `entity` values**: Every `Vec3(...)` constructor allocates a 48-byte arena block (16-byte header + 32-byte payload) and returns a heap/arena pointer, even when the `Vec3` is purely temporary inside a pixel loop (`vecSub`, `vecAdd`, `vecScale`, `vecNorm`, `hitSphere`), because `inlining.vri` does not inline entity-constructing helpers and `sroa.vri` does not scalarize arena-allocated entities into registers after inlining.
2. **Unfolded constant-size bump-arena fastpath**: Every `Vec3(...)` construction emits **8 dead runtime validation/rounding instructions** on a compile-time constant size (`movz x0, #32; cmp x0, #0; b.eq; b.lt; add x10, x0, #31; lsr #4; lsl #4; cmp x10, #0; b.le`) instead of folding `align16(32 + 16) = 48` at compile time.
3. **Missing ARM64 `[base, #imm]` offset folding for field and struct-array loads/stores**: Entity field accesses in `_vecDot` emit separate `add x11, x13, #8; ldr d0, [x11]` and `add x11, x13, #16; ldr d0, [x11]` instead of single-instruction `ldr d0, [x13, #8]` / `ldr d0, [x13, #16]` (likewise in Bytecode VM `code[off+1..3]` loads).

## 2. Context

Earlier benchmarks (`Sieve`, `MatMul`, `N-Body`, `CRC32`, `Fannkuch`, `STREAM`) operated on flat raw buffers (`native_load`/`native_store`). Testing a realistic `entity Vec3` raytracer and a 16-opcode bytecode VM exposed how Vir compiles small user-defined `entity` abstractions and struct field offsets compared to C/C++/Rust/Go value structs.

## 3. Expected Behavior

- When `mir_opt_inline_bump_arena_fastpath` expands an allocation with a positive compile-time constant byte size `N`, the compiler constant-folds the aligned size `((N + 31) >> 4) << 4` and omits the zero/negative/overflow guards (`cmp #0`, `b.eq`, `b.lt`, `add #31`, `lsr #4`, `lsl #4`, `cmp #0`, `b.le`), emitting only the 6-instruction bump-pointer check + store.
- Small leaf `entity`-constructing helpers (`vecSub`, `vecAdd`, `vecScale`, `vecDot`, `vecNorm`) can be inlined (`VIRC-ISS-0170`), and MIR SROA scalarizes non-escaping `entity` allocations whose fields are only read/written at constant offsets directly into scalar `d*`/`x*` VRegs — eliminating both the arena allocation and memory traffic entirely.
- ARM64 lowering / peephole folds `add x_tmp, x_base, #imm; ldr/str r, [x_tmp]` (when `#imm` is a valid unsigned scaled offset and `x_tmp` is dead) into a single `ldr/str r, [x_base, #imm]` instruction (for both GPR `x*` and FP `d*`).

## 4. Actual Behavior

- In `raytrace_vir.s` (`virc 2026.2.89 -O3 -S`):
  - `_vecSub` (lines 120–145) emits `movz x0, #32`, `cmp x0, #0`, `b.eq`, `b.lt`, `add x10, x0, #31`, `lsr x10, x10, #4`, `lsl x10, x10, #4`, `cmp x10, #0`, `b.le` on every single call before bumping `[x28]`.
  - `_vecDot` emits `add x11, x13, #8; ldr d0, [x11]` and `add x11, x13, #16; ldr d0, [x11]` instead of `ldr d0, [x13, #8]` / `ldr d0, [x13, #16]`.
  - `_main` retains `13` uninlined `bl _vec*` / `bl _hitSphere` calls, `11` `bl _rt_alloc` slow-path sites, and `72` `fmov` instructions.
- In `vm_vir.s` (`virc 2026.2.89 -O3 -S`, `197.41 ms` vs C++ `110.21 ms`, `1.79×`):
  - Dense `case op` (0..15) already lowers to an `O(1)` jump table (`adr x16, LBB_4_68; lsl x9, x9, #2; add x16, x16, x9; br x16`), **but** consecutive struct-element loads `code[off+1]`, `code[off+2]` emit `add + lsl #3 + add + ldr` instead of base+immediate `[base, #8]` / `[base, #16]`, and the jump table uses a double-branch trampoline (`br x16` → `b LBB_4_41..56`).

## 5. Reproduction

Compile `raytrace.vri` (`1024×1024`, 4 spheres, `entity Vec3`) and `vm.vri` (`10M` loop iters) with `virc 2026.2.89 -O3 -S`:

```sh
./bin/virc -O3 -S -q raytrace.vri -o /tmp/raytrace_vir.s
awk '/^_vecSub:/{f=1} f{print} /^_vecAdd:/{if(f)exit}' /tmp/raytrace_vir.s
awk '/^_vecDot:/{f=1} f{print} /^_vecNorm:/{if(f)exit}' /tmp/raytrace_vir.s
```

Observe the 8 dead size-check/rounding instructions on `#32` in `_vecSub`, the un-folded `add x11, x13, #8; ldr d0, [x11]` pairs in `_vecDot`, and the 13 `bl _vec*`/`_hitSphere` calls in `_main`.

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `raytrace.vri`, Apple M2): `_vecSub` emits 8 unfolded instructions on constant `#32` before bump-pointer check; `_vecDot` emits separate `add` + `[reg]` loads for offsets `#8` and `#16`; `_main` retains `13` `bl _vec*`/`_hitSphere` calls and `72` `fmov` instructions.
- `CONFIRMED` (`virc 2026.2.89 -O3 -S` on `vm.vri`, Apple M2): `br x16` jump table exists (1 indirect jump), but `code[off+1..2]` loads emit 4 instructions each instead of `[base, #8]` / `[base, #16]`.
- `OBSERVED` (Apple M2, 1 warmup + 7 interleaved runs):
  - Raytracer `entity Vec3` (`1024×1024`, verified `652620 | 99516626`): C++ `12.98 ms` (`1.00×`), C `13.68 ms` (`1.05×`), Rust `14.67 ms` (`1.13×`), Go `16.88 ms` (`1.30×`), Vir `76.87 ms` (`5.92×`).
  - Bytecode VM (`16` opcodes, `120M` ops, verified `1679159690`): C++ `110.21 ms` (`1.00×`), C `110.88 ms` (`1.01×`), Rust `113.84 ms` (`1.03×`), Go `151.08 ms` (`1.37×`), Vir `197.41 ms` (`1.79×`).

## 7. Scope

### Affected

- `compiler/src/ir/mir/mir_opt_pipeline.vri` / bump-arena fastpath expander (constant-fold aligned size and drop dead zero/negative checks when allocation size is a positive compile-time constant)
- `compiler/src/ir/mir/opt/inlining.vri` and `compiler/src/ir/mir/opt/sroa.vri` (allow inlining small entity-creating leaf functions and scalarize non-escaping single-owner entities into field VRegs)
- `compiler/src/lower/lir_to_mc/arm64/peephole.vri` (fold `add x_tmp, x_base, #imm` + `ldr/str [x_tmp]` into `ldr/str [x_base, #imm]` for both `x` and `d` registers)

### Not affected / Unknown

- Escaping entities whose address is stored into a container or returned from a non-inlined function (must remain arena/heap allocated).
- `x86_64` / `riscv64` field offset folding (`NOT_VERIFIED`).

## 8. Impact

Eliminating dead constant-size arena guards, folding `[base, #imm]` field loads/stores, and enabling post-inline SROA makes idiomatic `entity`-based Vir abstractions (`Vec3`, `Complex`, `Rect`, `Color`, `Iterator`) genuinely zero-cost — cutting the `5.92×` Raytracer gap dramatically and speeding up every struct/entity-heavy Vir application.

## 9. Preliminary Analysis

- `CONFIRMED`: Folding constant-size bump-arena expansion and `[base, #imm]` field loads/stores are self-contained wins independent of inlining.
- `HYPOTHESIS`: Adding `MIR_MEM_ALLOC` / `MIR_INTR_ENTITY` support to `inlining.vri` (within size budget) followed by `sroa.vri` eliminating non-escaping entity allocations will turn `vecSub`/`vecAdd`/`vecScale`/`vecDot` into pure register `f64` math, bringing the `1024×1024` Raytracer from `76.87 ms` (`5.92×`) down toward `~15–22 ms` (`~1.2×–1.7×` vs C++).

## 10. Acceptance Criteria

- [x] Compile-time constant-size `alloc(N)` / `entity` allocations emit a constant-folded bump-arena fastpath with zero runtime `cmp #0` / `lsr #4` / `lsl #4` guards.
- [x] ARM64 peephole folds `add x_tmp, x_base, #imm` + `ldr/str [x_tmp]` into `ldr/str [x_base, #imm]` for both `x*` and `d*` registers (verified on `_vecDot` offsets `#8`, `#16`).
- [x] Small non-escaping `entity` temporaries created by inlined leaf helpers (such as `Vec3` in Raytracer) are scalarized by SROA without arena allocation or field memory round-trips.
- [x] Registered correctness and performance regression tests pass under `./run_tests.sh`, 3-stage self-host bootstrap stays bit-exact, and Raytracer (`1024×1024`) improves by `>= 3×` over the `76.87 ms` `virc 2026.2.89` baseline on Apple M2.

## 11. Related Papers

### Issues

- `VIRC-ISS-0169` — Remaining scalar `f64` GPR round-trip elimination.
- `VIRC-ISS-0170` — Multi-block and `f64`-returning leaf function inlining.

### Plans

- `VIRC-PLN-0151` — Implementation plan for `VIRC-ISS-0172`.

### Reports

- `VIRC-RPT-0181` — Verification report for `VIRC-ISS-0172` (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-17 | Opened `VIRC-ISS-0172` from `entity Vec3` Raytracer (`5.92×`) and Bytecode VM (`1.79×`) benchmarks and `virc 2026.2.89 -O3 -S` disassembly evidence; linked to `VIRC-ISS-0169` and `VIRC-ISS-0170`. |
| 2026-12-18 | Linked VIRC-PLN-0151 |
| 2026-12-21 | Linked VIRC-RPT-0181 and closed `VIRC-ISS-0172` (`virc 2026.2.94`: `3.39×` Raytracer speedup `76.87 ms -> 22.69 ms`, `49/49` Group 6 PASS, bit-exact 3-stage bootstrap). |
