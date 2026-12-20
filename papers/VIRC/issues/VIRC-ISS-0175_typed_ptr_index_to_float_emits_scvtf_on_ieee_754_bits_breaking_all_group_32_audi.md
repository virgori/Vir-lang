---
id: "VIRC-ISS-0175"
type: "ISSUE"
domain: "VIRC"
title: "Typed ptr index to float emits scvtf on IEEE-754 bits breaking all Group 32 audio tests across all targets"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "semantic/typecheck"
  - "lower/ast_to_mir"
  - "stdlib/audio"
related:
  issues: []
  plans:
    - "VIRC-PLN-0154"
  reports:
    - "VIRC-RPT-0184"
supersedes: null
superseded_by: null
tags:
  - "float"
  - "f64"
  - "scvtf"
  - "audio"
  - "tensor"
  - "regression"
---

# VIRC-ISS-0175 — Typed ptr index to float emits scvtf on IEEE-754 bits breaking all Group 32 audio tests across all targets

## 1. Summary

All **20/20** tests in Group 32 (`tests/audio/*`) fail at runtime at both `-O0` and `-O3` across **all 4 targets** (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-x86_64`) with IEEE-754 bit-pattern corruption such as `4604930618986332160.0` (`0x3FE8000000000000` = raw `f64` bits of `0.75`) converted via integer-to-float `scvtf`/`cvtsi2sd` instead of loaded as `f64`. A symmetric type-propagation defect breaks `tests/test_print_c.vri` in Group 26 (`v = a[0, 0]` prints `4631107791820423168`, the raw `f64` bits of `42.0`, as `int`), and Group 16/20 (`mold_packed_e2e.vri`, `test_map_statement_in_body_e2e.vri`) print raw pointers as `int`.

## 2. Context

Discovered during the 4-target full regression sweep on `virc 2026.2.95`. Fails identically at `-O0` and `-O3` on macOS ARM64, Linux ARM64, Linux x86_64, and Windows x86_64 — confirming a frontend/MIR-lowering float-vs-int type/conversion bug (NOT caused by operator precedence `v3.11.0`, NOT ARM64-only).

## 3. Expected Behavior

- Reading a float sample stored in `base[index]` (in `stdlib/vir/audio/math.vri:19`, `func readSample(base: ptr, index: int) -> float: let val: float = base[index]`) must either load `f64` directly (or `native_load of (f64)`) without running integer-to-float `scvtf`/`cvtsi2sd` on raw IEEE-754 bit patterns.
- Untyped binding `v = a[0, 0]` on `var a: tensor[f32; 2, 2]` (`tests/test_print_c.vri`) must preserve float type so `print v` prints `42.0` instead of `4631107791820423168`.

## 4. Actual Behavior

- `tests/audio/testAudioFoundation.vri` at `-O0` and `-O3` across macOS ARM64, Linux x86_64, and Windows x86_64 outputs:
  ```text
  FAIL:
  view sample
  4604930618986332160.0
  0.75
  numeric assertion failed
  ```
- All 20/20 Group 32 audio/DSP tests fail on macOS ARM64 (and Group 33 GPU parity tests `testPicturaContract.vri` / `testScaenaContract.vri` also fail).
- `tests/test_print_c.vri` at `-O0` and `-O3` prints `42.0` then `4631107791820423168`.

## 5. Reproduction

```sh
./bin/virc -O0 tests/audio/testAudioFoundation.vri -o /tmp/t_aud0 && /tmp/t_aud0
./bin/virc -O0 tests/test_print_c.vri -o /tmp/tp0 && /tmp/tp0
```

## 6. Evidence

- `CONFIRMED` (`stdlib/vir/audio/math.vri:19-26`):
  ```vir
  func readSample(base: ptr, index: int) -> float:
      let val: float = base[index]
      out val
  end.
  ```
  `0.75` as IEEE-754 binary64 is `0x3FE8000000000000 = 4604930618986332160`; executing `scvtf`/`cvtsi2sd` on that integer yields `4604930618986332160.0`.
- `CONFIRMED` (`tests/test_print_c.vri:6-10`): `42.0` as IEEE-754 binary64 is `0x4045000000000000 = 4631107791820423168`; `v = a[0, 0]; print v` dispatches to integer print.
- `OBSERVED` (`virc 2026.2.95`): Identical failure output on `macos-arm64`, `linux-x86_64` (WSL2), and `windows-x86_64` (PE32+).

## 7. Scope

### Affected
- `compiler/src/lower/ast_to_mir/` (float `VarDecl` coercion from `ptr[idx]` / `IndexExpr`, and type inference/lowering for `tensor[f32]` indexing).
- `stdlib/vir/audio/math.vri` (`readSample`/`writeSample` if canonical `native_load of (f64)` is required by strict typed-ptr semantics).
- Related float/print regression check: Group 4 `Floating-point printing and cast verification`.

### Not affected
- Explicit `native_load of (f64)` / `native_store of (f64)` loops (Stencil, N-Body, Spectral Norm, STREAM all pass bit-exact).

## 8. Impact

Completely breaks the Audio/Resona/Muxera/Flexion stdlib suite (`0/20 PASS`) and untyped `tensor[f32]` element bindings across every target architecture.

## 9. Preliminary Analysis

- `HYPOTHESIS`: When `VIRC-ISS-0169` / explicit `scvtf` lowering tightened `int -> f64` conversion on `let val: float = expr`, `base[index]` on raw `ptr` was typed as `int` rather than bit-reinterpreted, emitting `scvtf` on already-encoded IEEE-754 `f64` words stored by `writeSample(base, i, v)`. Must check whether `ast_to_mir` should avoid `scvtf` on `ptr[index]` or `stdlib/vir/audio/math.vri` should use `native_load of (f64)` (and fix `tensor[f32]` inferred type for `v = a[0, 0]`).

## 10. Acceptance Criteria

- [x] `tests/audio/testAudioFoundation.vri` and all Group 32 audio tests pass (`20/20 PASS`) on `macos-arm64` (and `testAudioFoundation.vri` passes on `linux-x86_64` and `windows-x86_64`).
- [x] `tests/test_print_c.vri` prints `42.0` / `42.0` across `-O0..-O3`.
- [x] Group 4 `Floating-point printing and cast verification` passes on `macos-arm64`.
- [x] 3-stage self-host bootstrap stays bit-exact.

## 11. Related Papers

### Issues
- None linked yet.

### Plans
- `VIRC-PLN-0154` — Implementation plan (`COMPLETED`).

### Reports
- `VIRC-RPT-0184` — Verification report (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0175` from 4-target full test sweep on `virc 2026.2.95` (all 20/20 Group 32 audio tests and `test_print_c.vri` failing with raw IEEE-754 `f64` bits treated as `int`). |
| 2026-12-21 | Linked VIRC-PLN-0154 |
| 2026-12-21 | Linked VIRC-RPT-0184 |
