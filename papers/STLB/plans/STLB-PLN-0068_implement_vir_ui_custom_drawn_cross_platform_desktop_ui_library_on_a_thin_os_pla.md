---
id: "STLB-PLN-0068"
type: "PLAN"
domain: "STLB"
title: "Implement vir.ui custom-drawn cross-platform desktop UI library on a thin OS platform shell"
status: "COMPLETED"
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
  plans: []
  reports:
    - "STLB-RPT-0071"
supersedes: null
superseded_by: null
tags:
  - "ui"
  - "custom-drawn"
  - "desktop"
  - "layout"
  - "hidpi"
  - "cross-platform"
---

# STLB-PLN-0068 — Implement vir.ui custom-drawn cross-platform desktop UI library on a thin OS platform shell

## 1. Objective

Implement `vir.ui` (`stdlib/vir/ui/`), Vir's official custom-drawn cross-platform desktop UI library built on a thin OS platform shell and Vir's native 2D graphics stack (`vir.pictura`, `vir.glyphora`, `vir.scaena`), satisfying all acceptance criteria in `STLB-ISS-0079`.

## 2. Source Issues

- `STLB-ISS-0079`

## 3. Scope

### In Scope

- Register `ui`, `ui.geometry`, `ui.style`, `ui.layout`, `ui.event`, `ui.paint`, `ui.widget`, `ui.platform`, and `ui.app` in `stdlib/stdlib.vri` with 100% `VIR-SPC-0020` (`camelCase`/`PascalCase`) public API compliance.
- Implement arena-native geometry/HiDPI scaling (`ui.geometry`), flat theme/style types (`ui.style`), adaptive constraint layout engine (`ui.layout`: `row`, `column`, `stack`, `spacer`, `grow`, `min`/`max`, `wrap`, `padding`, `gap`, logical points, `availableWidth`), events/IME/focus/hit-testing (`ui.event`), `PaintCommand` + CPU renderer backed by `vir.pictura` + `vir.glyphora` + `vir.scaena` (`ui.paint`), and core desktop widgets (`ui.widget`: `panel`, `text`, `button`, `textInput`, `scrollView`, `image`, `divider`, `checkbox`, `toggle`, `slider`).
- Implement a thin macOS Cocoa/AppKit native shell (`tools/ui_apple/vir_ui_apple.m` + `tools/ui_apple/build.sh` -> `bin/libvir_ui_apple.dylib`) for windowing, event loop, keyboard/mouse/scroll, HiDPI scale factor, clipboard, IME cursor rect & text input, native file dialogs, and RGBA framebuffer presentation, strictly guarded by `sys_platform() == 0` in `ui.platform` so `linux-x86_64`, `linux-arm64`, and `windows-x86_64` cross-compile with zero macOS symbol leaks.
- Add a runnable desktop reference app (`examples/ui/vir_chat_shell.vri`) demonstrating a resizable multi-pane chat shell with `if panelWidth < 720 do ... else ... end` adaptive layout.
- Add headless layout, hit-test, event/focus, CPU render, and cross-target verification tests under `tests/ui/` registered in `./run_tests.sh` (Group 34).

### Out of Scope

- Web CSS selector/cascade engine, `@media` DSL, hardcoded breakpoints (`sm`/`md`/`lg`/`xl`), and full CSS Grid.
- Compiler grammar or parser changes (`VIR-ISS-0012` boundary preserved).
- Live Linux Wayland/X11 and Windows Win32 native shell implementations (guarded fail-closed stubs in v1; follow-up issues can implement native shells behind the exact same `ui.platform` contract).
- Mobile (iOS/Android) platform targets.

## 4. Current Architecture

- `stdlib/stdlib.vri` registers `pictura` (RGBA surfaces, SDF anti-aliased rounded rects/ellipses/lines, compositing), `glyphora` (TrueType/TTC loading, kerning, measurement, clipped rendering), and `scaena` (retained 2D scenes + opt-in Metal GPU).
- `stdlib/vir/gui/` is a `legacy_retired` pre-v2.0 draft with `snake_case` names and unimplemented `_gui_*` externs.
- `tools/media_apple/` establishes the verified pattern for macOS Apple-framework C/ObjC dylib bridges (`bin/libvir_media_apple.dylib`) guarded by `if sys_platform() == 0 do` in stdlib `.vri` modules for clean cross-target compilation.

## 5. Proposed Architecture

```text
User App (pure Vir, e.g. if panelWidth < 720 do ... else ... end)
   │
   ▼
vir.ui (facade)
 ├── ui.geometry  (Point, Size, Rect, Insets, CornerRadius, Constraints, HiDPI conversion)
 ├── ui.style     (Color, FontSpec, Border, Style, Theme, Align, Justify, Overflow)
 ├── ui.layout    (UiNode tree, row/column/stack/spacer, grow/min/max/wrap/padding/gap, computeLayout)
 ├── ui.event     (UiEvent, KeyCode, Modifiers, ImeComposition, FocusManager, hitTest)
 ├── ui.widget    (panel, text, button, textInput, scrollView, image, divider, checkbox, toggle, slider, TextInputState, ScrollState)
 ├── ui.paint     (PaintCommand, PaintList, buildPaintList, renderCpu via pictura+glyphora+scaena)
 ├── ui.platform  (thin OS shell abstraction; macOS Cocoa dylib guarded by sys_platform() == 0)
 └── ui.app       (App, Window, WindowConfig, createApp, openWindow, runApp, requestRedraw, quitApp)
```

## 6. Design Decisions

### Decision 1 — Custom-drawn UI on a thin OS platform shell
**Decision:** Render all widgets in pure Vir via `PaintCommand` -> `vir.pictura` + `vir.glyphora` + `vir.scaena`, using native OS APIs only for window lifecycle, event loop, input, IME, clipboard, HiDPI scale factor, cursor, native file dialogs, and framebuffer presentation.
**Rationale:** Guarantees identical cross-platform layout/styling, leverages existing Vir multimedia libraries, and enables 100% deterministic headless testing in CI.
**Alternatives considered:** Wrapping AppKit/Win32/GTK4 widgets; embedding a WebView.
**Trade-offs:** Requires careful OS IME, clipboard, and HiDPI bridging to maintain native feel.

### Decision 2 — Flat arena-backed node tree + index handles
**Decision:** Store `UiNode` entries in a growable arena-backed buffer (`UiTree`) indexed by integer node IDs (`int`), avoiding cyclic pointer graphs and fixed node ceilings (compiler hard-limit rule).
**Rationale:** Plays naturally with Vir's arena memory model (`VIR-SPC-0005`), keeps layout/hit-test/paint passes cache-friendly and zero-leak, and works cleanly across O0–O3 without recursive heap fragmentation.

### Decision 3 — Non-CSS constraint layout + plain Vir branching
**Decision:** Implement `row`, `column`, `stack`, `spacer` with `grow`, `min`/`max`, `wrap`, `padding`, `gap`, and logical points; use plain Vir `if availableWidth < threshold do ... else ... end` for adaptive layout shifts.
**Rationale:** Covers ~90% of desktop UI needs with transparent, debuggable code and zero CSS cascade complexity.

## 7. Implementation Plan

### Phase 1 — Core Pure-Vir UI Modules
- Files: `stdlib/vir/ui/{geometry,style,layout,event,widget,paint,ui}.vri`
- Changes: Implement all pure-Vir data structures, growable node tree, constraint layout solver, hit-testing, focus & text input/scroll state helpers, `PaintCommand` builder, and CPU renderer on `pictura` + `glyphora`.
- Dependencies: `types`, `pictura`, `glyphora`, `scaena`, `rt.alloc`, `rt.syscall`.
- Expected result: Full headless UI layout, event dispatch, and CPU surface rendering working on all targets.

### Phase 2 — Thin OS Platform Shell & App Lifecycle
- Files: `tools/ui_apple/{vir_ui_apple.m,build.sh}`, `stdlib/vir/ui/{platform,app}.vri`
- Changes: Build macOS Cocoa/AppKit thin shell (`bin/libvir_ui_apple.dylib`) supporting window creation/resize, HiDPI scale factor, mouse/keyboard/scroll/IME events, clipboard, cursor, file dialogs, and RGBA surface blit; wrap with `sys_platform() == 0` guards in `ui.platform` and expose `ui.app` lifecycle APIs.
- Dependencies: Phase 1, Apple Cocoa & QuartzCore frameworks (macOS only).
- Expected result: Real native macOS window opens, presents `vir.ui` CPU-rendered RGBA frames, handles resize/input/IME/clipboard, while Linux/Windows cross-targets compile with 0 macOS leaks.

### Phase 3 — Registry, Reference App & Native Verification Suite
- Files: `stdlib/stdlib.vri`, `examples/ui/vir_chat_shell.vri`, `tests/ui/testUiLayoutContract.vri`, `tests/ui/testUiRenderAndEventContract.vri`, `tests/ui/testUiPortableCrossTarget.vri`, `run_tests.sh` (Group 34)
- Changes: Register `vir.ui` modules, add resizable multi-pane chat shell reference app, add headless & cross-target contract tests to `./run_tests.sh` Group 34, and verify naming compliance and paper validation.
- Expected result: `./run_tests.sh 34` passes 100%, cross-compiles cleanly to `linux-x86_64`, `linux-arm64`, and `windows-x86_64`, and `examples/ui/vir_chat_shell.vri` compiles cleanly.

## 8. Compatibility

- Source compatibility: Purely additive new `vir.ui` stdlib namespace; zero breaking changes to existing stdlib modules or compiler syntax.
- ABI: Thin C ABI in `bin/libvir_ui_apple.dylib` is internal to `ui.platform` and guarded by `sys_platform() == 0`.
- Public API: Strictly adheres to `VIR-SPC-0020` (`camelCase`/`PascalCase`, zero `snake_case`).

## 9. Migration

No migration required. Legacy `stdlib/vir/gui/` remains `legacy_retired` in `stdlib/conformance/unmapped.tsv`.

## 10. Validation Plan

- Headless layout contract test (`tests/ui/testUiLayoutContract.vri`): verifies `row`/`column`/`stack`/`spacer`, `grow`, `min`/`max`, `wrap`, `padding`, `gap`, logical-point HiDPI conversion, and `if panelWidth < 720` adaptive reflow.
- Headless event/widget/render contract test (`tests/ui/testUiRenderAndEventContract.vri`): verifies `hitTest`, `FocusManager`, `TextInputState` (including IME composition commit), `ScrollState`, `PaintList`, and `renderCpu` pixel output on `pictura.Surface` (plus optional `glyphora` text rendering).
- Cross-target portability test (`tests/ui/testUiPortableCrossTarget.vri`): compiles and runs on host, and cross-compiles with `./bin/virc --target linux-x86_64`, `--target linux-arm64`, and `--target windows-x86_64` with zero `libvir_ui_apple` / Cocoa symbol leaks.
- Reference desktop app build check (`examples/ui/vir_chat_shell.vri`) on macOS ARM64.
- Registered in `./run_tests.sh 34` and verified via `./run_tests.sh 34`, `./paper registry --check`, and `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Non-macOS cross-compile leaks `libvir_ui_apple.dylib` externs | Medium | High | Guard every macOS extern call with `if sys_platform() == 0 do` and verify binary strings across all 3 cross-targets in Group 34 |
| Fixed-capacity node/command buffers impose hard limits | Medium | High | Use growable dynamically resized buffers (`alloc` + `memcpy` doubling) for `UiTree` and `PaintList` |
| Naming standard (`VIR-SPC-0020`) regressions | Low | Medium | Audit all exported symbols, fields, params, and constants for zero `snake_case` before verification |

## 12. Rollback Strategy

Remove `stdlib/vir/ui/`, `tools/ui_apple/`, `examples/ui/`, `tests/ui/`, revert `stdlib/stdlib.vri` UI entries and `run_tests.sh` Group 34, and update paper status accordingly. Zero impact on other stdlib modules or the compiler.

## 13. Exit Criteria

- [x] Phase 1–3 implementation completed.
- [x] `./run_tests.sh 34` passes 100% (including Linux/Windows cross-target checks).
- [x] All `STLB-ISS-0079` acceptance criteria satisfied with direct evidence.
- [x] `STLB-RPT` generated and linked reciprocally.
- [x] `./paper registry --check` and `./paper validate` pass cleanly.

## 14. Related Papers

- `STLB-ISS-0079`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial plan created and approved for `vir.ui` v1 implementation |
| 2026-12-22 | Completed Phase 1–3 (+ `ui.motion`) and verified via STLB-RPT-0071 |
| 2026-12-22 | Linked STLB-RPT-0071 |
