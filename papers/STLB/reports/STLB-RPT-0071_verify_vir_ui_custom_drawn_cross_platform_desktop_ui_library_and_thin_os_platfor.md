---
id: "STLB-RPT-0071"
type: "REPORT"
domain: "STLB"
title: "Verify vir.ui custom-drawn cross-platform desktop UI library and thin OS platform shell"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "stdlib"
components:
  - "ui"
  - "scaena"
  - "glyphora"
  - "pictura"
  - "platform-shell"
related:
  issues:
    - "STLB-ISS-0079"
  plans:
    - "STLB-PLN-0068"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "ui"
  - "custom-drawn"
  - "desktop"
  - "motion"
  - "cross-platform"
---

# STLB-RPT-0071 — Verify vir.ui custom-drawn cross-platform desktop UI library and thin OS platform shell

## 1. Executive Summary

Implemented `vir.ui` (`stdlib/vir/ui/`) as Vir's custom-drawn cross-platform desktop UI library on a thin OS platform shell, registered all 10 `vir.ui` modules in `stdlib/stdlib.vri`, built the macOS Cocoa/AppKit thin shell (`bin/libvir_ui_apple.dylib`), created the adaptive desktop reference app (`examples/ui/vir_chat_shell.vri`), added pure-math physics motion (`ui.motion`: `spring`, `decay`, `ease`, `rubberBand`), and verified 8/8 tests in `./run_tests.sh 34` (including `linux-x86_64`, `linux-arm64`, and `windows-x86_64` cross-compilation with zero macOS symbol leaks). Additionally modularized `run_tests.sh` into `tests/runner/*.sh` while preserving 100% CLI compatibility.

## 2. Source Issues

- `STLB-ISS-0079`

## 3. Source Plans

- `STLB-PLN-0068`

## 4. Implementation Summary

- **Pure-Vir UI Core (`stdlib/vir/ui/`):**
  - `geometry.vri`: logical-point `Point`, `Size`, `Rect`, `Insets`, `CornerRadius`, `Constraints`, `toPhysicalPixels`, `toLogicalPoints`, `rectContains`, `rectIntersect`.
  - `motion.vri`: pure-math `Spring` (`springConfig(duration, bounce)`, `springWithPhysics`, `springSmooth`, `springSnappy`, `springBouncy`, `springSetTarget`, `springSetVelocity`, `springStep` with `dt <= 0.05` clamping, fixed sub-stepping, and rest-settling), `Decay` (`decayCreate`, `decayProjectedTarget`, `decayStep`), `cubicBezier` / `easeIn` / `easeOut` / `easeInOut`, and `rubberBand`.
  - `style.vri`: flat `Color`, `FontSpec`, `Border`, `Style`, `Theme` (`lightTheme`, `darkTheme`), `Align`, `Justify`, `Overflow`, `ImageFit`.
  - `event.vri`: `UiEvent`, `MouseButton`, `KeyCode`, `CursorKind`, `Modifiers`, `ImeComposition`, `FocusManager`.
  - `layout.vri`: growable arena-backed `UiTree` (zero fixed node ceiling), `row`, `column`, `stack`, `spacer`, `grow`, `min`/`max`, `wrap`, `padding`, `gap`, `availableWidth`, `computeLayout`, `hitTest`, `focusNext`, `focusPrevious`.
  - `widget.vri`: `panel`, `text`, `button`, `textInput`, `scrollView`, `image`, `divider`, `checkbox`, `toggle`, `slider`, `TextInputState` (UTF-8 backspace + IME composition), `ScrollState`.
  - `paint.vri`: growable `PaintList`, `buildPaintList`, `renderCpu`, `renderCpuWithFont` backed by `vir.pictura` and `vir.glyphora`.
  - `platform.vri` & `app.vri`: thin OS platform shell (`WindowConfig`, `App`, `Window`, `createApp`, `openWindow`, `pollEvent`, `presentFrame`, `setImeCursorRect`, `clipboardRead`/`clipboardWrite`, `openFileDialog`/`saveFileDialog`) with all macOS FFI calls guarded by `if sys_platform() == 0 do`.
  - `ui.vri`: unified `vir.ui` facade registered in `stdlib/stdlib.vri`.
- **Thin macOS Cocoa Shell (`tools/ui_apple/`):**
  - `vir_ui_apple.m` + `build.sh` -> `bin/libvir_ui_apple.dylib` (Cocoa `NSWindow`, `VirUiView` implementing `NSTextInputClient` for native OS IME, `CGImage`/layer RGBA presentation, HiDPI `backingScaleFactor`, clipboard, native `NSOpenPanel`/`NSSavePanel`).
- **Reference App & Modular Test Runner:**
  - `examples/ui/vir_chat_shell.vri`: `VirAI`-style resizable desktop chat shell switching via `if panelWidth < 720.0 do ... else ... end`.
  - `tests/ui/{testUiLayoutContract,testUiMotionContract,testUiRenderAndEventContract,testUiPortableCrossTarget}.vri` registered in `./run_tests.sh` Group 34 (`tests/runner/group_34_ui.sh`).
  - Split `run_tests.sh` (3,868 lines -> 174 lines) into modular `tests/runner/*.sh` scripts.

## 5. Changes by Component

### `stdlib/vir/ui/` & `stdlib/stdlib.vri`
- change: Added 10 `vir.ui` modules and registered them in `stdlib/stdlib.vri`.
- reason: Deliver a self-reliant custom-drawn desktop UI library conforming to `VIR-SPC-0020` and `VIR-ISS-0012`.
- impact: Additive stdlib namespace; zero compiler changes; zero `snake_case` public exports.

### `tools/ui_apple/`
- change: Added thin Objective-C Cocoa bridge (`vir_ui_apple.m`, `build.sh`) building `bin/libvir_ui_apple.dylib`.
- reason: Provide OS-owned windowing, input, IME, clipboard, file dialogs, and RGBA presentation on macOS.
- impact: Built cleanly with `clang -O2 -Wall -Wextra -Werror`; strictly guarded by `sys_platform() == 0` in `ui.platform`.

### `tests/ui/`, `examples/ui/`, `run_tests.sh`, `tests/runner/`
- change: Added 4 headless/cross-target UI contract tests, reference desktop app, Group 34 runner, and modularized `run_tests.sh` into `tests/runner/*.sh`.
- reason: Satisfy regression registration gate and improve test runner maintainability.
- impact: Group 34 passes 8/8; Group 2 passes 5/5; `bash -n` passes across all runner scripts.

## 6. Deviations from Plan

- Added `stdlib/vir/ui/motion.vri` (`ui.motion`) and `tests/ui/testUiMotionContract.vri` during implementation per user design direction to provide pure-math `spring`, `decay`, `ease`, and `rubberBand` primitives in v1.
- Modularized `run_tests.sh` into `tests/runner/*.sh` per user request; CLI contract `./run_tests.sh [min|full|all|<1..34>]` is unchanged.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `bash tools/ui_apple/build.sh` | PASS | Built `bin/libvir_ui_apple.dylib` with `-Wall -Wextra -Werror` (0 warnings, 0 errors) |
| `./run_tests.sh 34` | PASS (8/8) | `testUiLayoutContract`, `testUiMotionContract`, `testUiRenderAndEventContract`, `testUiPortableCrossTarget`, `examples/ui/vir_chat_shell.vri` build, and 3 cross-target builds (`linux-x86_64`, `linux-arm64`, `windows-x86_64`) with 0 macOS symbol leaks |
| `./run_tests.sh 2` | PASS (5/5) | Verified modularized `run_tests.sh` + `tests/runner/*.sh` preserves existing groups |
| `bash -n run_tests.sh tests/runner/*.sh` | PASS | Zero shell syntax errors across all 11 runner scripts |
| `VIR-SPC-0020` export audit | PASS | `grep -n "^export " stdlib/vir/ui/*.vri \| grep "_"` returned 0 `snake_case` exports |
| `./paper registry --check && ./paper validate` | PASS | Clean registry sync and full VPS validation |

### Regression

- Registered in `./run_tests.sh` Group 34 (`tests/runner/group_34_ui.sh`), executed and passed 8/8 on current tree.
- No Python test files introduced under `tests/ui/`.

### Conformance

- Public API follows `VIR-SPC-0020` (`camelCase`/`PascalCase`).
- Zero compiler grammar/parser modifications (`VIR-ISS-0012`).

## 8. Acceptance Criteria

- [x] Canonical `vir.ui` (`stdlib/vir/ui/`) module layout and public API contract documented in `STLB-PLN-0068` with 100% `VIR-SPC-0020` compliance and zero compiler-hardcoded UI syntax.
- [x] Core constraint layout engine (`row`, `column`, `stack`, `spacer`, `grow`, `min`/`max`, `wrap`, `padding`, `gap`) and logical-point HiDPI coordinate scaling verified by `tests/ui/testUiLayoutContract.vri`.
- [x] Custom-drawn `PaintCommand` pipeline renders core widgets via `vir.pictura` + `vir.glyphora`, verified by `tests/ui/testUiRenderAndEventContract.vri`.
- [x] Thin OS platform shell isolates OS windowing, input, HiDPI, clipboard, file dialogs, and IME hooks; cross-compiles cleanly for `linux-x86_64`, `linux-arm64`, and `windows-x86_64` with 0 macOS symbol leaks.
- [x] Runnable desktop reference app (`examples/ui/vir_chat_shell.vri`) compiles and links cleanly on macOS ARM64.
- [x] Regression tests registered in `./run_tests.sh` Group 34 (`tests/runner/group_34_ui.sh`) pass 8/8; `./paper registry --check` and `./paper validate` pass cleanly.

## 9. Known Limitations

- Live OS platform shells for Linux (Wayland/X11) and Windows (Win32) are guarded fail-closed stubs in v1; macOS Cocoa/AppKit is the first live desktop backend.
- GPU-accelerated visual FX (`blur`, drop shadows, Metal-composited `transform`/`opacity` layers via `vir.scaena.gpu`) are deferred to a dedicated follow-up milestone so v1 stays focused on core layout, motion, widgets, and CPU presentation.
- Interactive live window GUI testing on macOS was verified by full compilation/linking and headless pixel verification; manual visual smoke test of `examples/ui/vir_chat_shell.vri` on a live display is optional follow-up.

## 10. Remaining Work

- Follow-up milestone: GPU visual FX (`blur`, shadow, `scaena.gpu` layer transforms) and native Linux/Windows platform shells behind the existing `ui.platform` contract.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0079`
- `STLB-PLN-0068`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial verification report recorded with 8/8 Group 34 PASS and READY_FOR_CLOSE conclusion |
