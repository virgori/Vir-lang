---
id: "VIRC-ISS-0201"
type: "ISSUE"
domain: "VIRC"
title: "x86_64 Windows backend clobbers live float locals in caller-saved XMM registers across function calls"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "backend-x86_64"
  - "regalloc"
  - "windows-abi"
  - "float"
related:
  issues: []
  plans:
    - "VIRC-PLN-0176"
  reports:
    - "VIRC-RPT-0208"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "windows"
  - "win64-abi"
  - "xmm"
  - "regalloc"
  - "float"
  - "silent-corruption"
---

# VIRC-ISS-0201 — x86_64 Windows backend clobbers live float locals in caller-saved XMM registers across function calls

## 1. Summary

When compiling Vir code containing multiple live `float` local variables across `float`-returning function calls for `--target windows-x86_64`, the x86_64 register allocator / Win64 call lowering fails to preserve live `float` values across calls. Subsequent `float` return values (returned in `XMM0`) silently overwrite earlier live `float` locals, causing severe silent data corruption on physical Windows x86_64 while the exact same code passes on `macos-arm64`.

## 2. Context

Discovered during live physical Windows 11 x86_64 verification of `vir.ui` (`STLB-ISS-0079` / `examples/ui/vir_calculator.vri`) on `vir-windows`. Under the Win64 ABI, `XMM0`–`XMM5` are caller-saved (volatile) and `XMM6`–`XMM15` are callee-saved (non-volatile, requiring prologue/epilogue save/restore). If a live `float` local resides in a caller-saved `XMM` register across a `call` instruction without spilling/reloading around the call, any callee returning a `float` in `XMM0` (or using `XMM0`–`XMM5` as scratch) corrupts the live local.

## 3. Expected Behavior

- Live `float` local variables across function calls on `--target windows-x86_64` (and `linux-x86_64`) preserve their exact values after the callee returns, matching `macos-arm64` semantics at all optimization levels (`-O0` through `-O3`).
- Any `float` value allocated to a caller-saved `XMM` register (`XMM0`–`XMM5` on Win64; `XMM0`–`XMM15` on System V x86_64) MUST be spilled before a call and reloaded after, or allocated to a properly saved/restored callee-saved register (`XMM6`–`XMM15` on Win64).

## 4. Actual Behavior

- In a loop computing `float` layout coordinates (`cursorX`, `cy`, `cw`, `ch`) across `float`-returning helper calls (`uiClampNodeWidth`, `uiClampNodeHeight`, `uiFromMilli`), `sideBounds.x` (expected `12.0`) and `sideBounds.y` (expected `12.0`) were both silently overwritten with `656.0` (the value of `ch` returned in `XMM0` by `uiClampNodeHeight`), and `mainBounds.x` (expected `268.0`) was likewise overwritten with `656.0`.
- Visually in `bin/vir_calculator.exe` on Windows 11, all 19 calculator buttons and labels collapsed/stacked into a single corner instead of laying out in a 4-column grid.
- Converting the exact same algorithm in `stdlib/vir/ui/layout.vri` and `stdlib/vir/ui/paint.vri` from `float` locals to `int` milli-point locals immediately fixed both `testUiLayoutContract.exe` (`LAYOUT_EXIT:0`) and `testUiRenderAndEventContract.exe` (`RENDER_EXIT:0`) on the exact same physical Windows 11 machine.

## 5. Reproduction

Minimal pattern (reproduced on `virc 2026.2.120` with `--target windows-x86_64` executed on physical Windows 11 x86_64):

1. Keep 2+ `float` local variables (e.g., `cursorX = 12.0`, `cy = 12.0`) live across calls to `float`-returning functions (`cw = clampWidth(...)`, `ch = clampHeight(...)` returning `656.0`).
2. Construct a struct or pass all 4 `float` values (`Rect(x: cursorX, y: cy, width: cw, height: ch)`).
3. Compile with `./bin/virc <repro.vri> --target windows-x86_64 -o repro.exe` and execute on Windows x86_64.
4. Observe `cursorX` and `cy` corrupted to `656.0` (`ch`) while `macos-arm64` produces `12.0, 12.0, 240.0, 656.0`.

## 6. Evidence

- `CONFIRMED`: On 2026-12-22, `tests/ui/testUiLayoutContract.vri` (using `float` locals in `uiLayoutNode`) passed on `macos-arm64` (`exit 0`) but failed on physical Windows 11 x86_64 (`vir-windows`) with `LAYOUT_EXIT:10` (`sideBounds.x != 12.0`).
- `CONFIRMED`: A diagnostic probe compiled with `./bin/virc --target windows-x86_64` and run on `vir-windows` printed:
  - `root w=1024 h=680`
  - `side x=656 y=656 w=240 h=656` (expected `x=12 y=12 w=240 h=656`)
  - `main x=656 w=744` (expected `x=268 w=744`)
- `CONFIRMED`: Replacing `float` locals with `int` milli-point locals in `stdlib/vir/ui/layout.vri` and `stdlib/vir/ui/paint.vri` caused both `testUiLayoutContract.exe` (`LAYOUT_EXIT:0`) and `testUiRenderAndEventContract.exe` (`RENDER_EXIT:0`) to pass 100% on physical `vir-windows`.

## 7. Scope

### Affected

- `compiler/src/ir/lir/` (x86_64 float register allocation / live-across-call spilling)
- `compiler/src/lower/lir_codegen_x86/` (Win64 / SysV `XMM` caller-save/callee-save ABI handling and float struct-literal initialization)
- `tests/windows_conformance/` (needs a dedicated multi-float live-across-call regression test executed on `vir-windows`)

### Not affected / Unknown

- `macos-arm64` backend (`D0`–`D7` / `D8`–`D15` handling passed all `vir.ui` float layout tests before the integer rewrite).
- `NOT_VERIFIED`: Whether `linux-x86_64` exhibits the same `XMM` clobber across calls (likely shared x86_64 RA/codegen path; must be verified during investigation).

## 8. Impact

- **Severity S1 (Silent Data Corruption):** Any Vir program on `windows-x86_64` (graphics, audio DSP, physics motion, scientific/ML code, UI) with multiple `float` locals live across function calls can silently produce wrong numerical results without any compiler error or crash.

## 9. Preliminary Analysis

- `CONFIRMED`: Both `side.x` and `side.y` took the exact value `656` returned by the immediately preceding `float` call (`ch = uiClampNodeHeight(...)`), strongly pointing to caller-saved `XMM0` clobber or missing spill/reload of `float` virtual registers live across `LIR_CALL` in the x86_64 register allocator / emitter.
- `HYPOTHESIS`: Either (a) x86_64 register allocation does not mark `XMM0`–`XMM5` (or `XMM0`–`XMM15`) as clobbered at `LIR_CALL` sites, or (b) float struct-field initialization evaluates all field expressions into `XMM0` without saving intermediate results before storing them into the struct slots.
- `NOT_VERIFIED`: Exact offending pass/line in `compiler/src/lower/lir_codegen_x86/` vs `compiler/src/ir/lir/` has not yet been inspected.

## 10. Acceptance Criteria

- [x] Root cause in x86_64 register allocation / call-clobber / float struct lowering is identified and documented in the linked PLAN (`VIRC-PLN-0176`).
- [x] Live `float` locals across `float`-returning function calls and multi-float struct literal construction produce exact, uncorrupted values on `--target windows-x86_64` (and `--target linux-x86_64`) across `-O0` through `-O3` (verified on physical Windows 11 x86-64 and WSL2 Linux x86-64).
- [x] A dedicated regression test exercising 6+ live `float` locals across nested `float`-returning calls is added in `tests/windows_conformance/test_win64_xmm_callee_save.vri`.
- [x] Compiler version is bumped to `2026.2.121` and `./paper registry --check` + `./paper validate` pass cleanly.

## 11. Related Papers

### Issues

- Context (workaround in stdlib): `STLB-ISS-0079` (`vir.ui` switched layout/paint internals to `int` milli-points).

### Plans

- `VIRC-PLN-0176`

### Reports

- `VIRC-RPT-0208`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial issue opened with physical Windows 11 x86_64 evidence from `vir-windows` |
| 2026-12-22 | Closed after fixing `lir_func_set_fp_save_mask` and adding Win64 `XMM6`–`XMM15` operand scan (`virc 2026.2.121`, verified `-O0`..`-O3` on physical Windows 11 x86-64 and WSL2 Linux x86-64) |
