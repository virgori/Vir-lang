---
id: "STLB-ISS-0079"
type: "ISSUE"
domain: "STLB"
title: "Design and implement a custom-drawn cross-platform desktop UI library on a thin OS platform shell"
status: "RESOLVED"
severity: "S2"
priority: "P2"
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
  issues: []
  plans:
    - "STLB-PLN-0068"
  reports:
    - "STLB-RPT-0071"
supersedes: null
superseded_by: null
tags:
  - "ui"
  - "gui"
  - "custom-drawn"
  - "desktop"
  - "layout"
  - "hidpi"
  - "cross-platform"
---

# STLB-ISS-0079 — Design and implement a custom-drawn cross-platform desktop UI library on a thin OS platform shell

## 1. Summary

Vir currently has no active, registered standard-library GUI framework. The legacy draft under `stdlib/vir/gui/` is unmapped and marked `legacy_retired`, leaving desktop Vir applications (such as interactive tools and `VirAI`-style multi-pane chat apps) without a native UI library. At the same time, Vir already has production-grade 2D graphics (`vir.pictura`), TrueType typography (`vir.glyphora`), and retained 2D scene composition (`vir.scaena` + opt-in `vir.scaena.gpu`), making a **custom-drawn UI library on a thin OS platform shell** the cleanest, most self-reliant architecture for desktop apps on macOS, Linux, and Windows.

## 2. Context

- Per `VIR-ISS-0012` (CLOSED), UI frameworks belong strictly in the **standard library / library layer**, not as hardcoded compiler syntax or parser keywords.
- Vir's Multimedia Suite (`vir.pictura`, `vir.glyphora`, `vir.scaena`, `vir.scaena.gpu`, built through `STLB-ISS-0069`–`STLB-ISS-0072`) already provides arena-native RGBA surfaces, anti-aliased 2D primitives, TrueType/TTC glyph rasterization & kerning, retained scene layers, and opt-in Metal GPU acceleration with portable CPU fallback.
- Wrapping native OS widget toolkits (AppKit `NSButton`, Win32 `HWND`, GTK4) leads to inconsistent cross-platform layout/styling, prevents CSS-free unified theming/animations, and fails to leverage Vir's existing rendering and arena-memory stack.
- Conversely, porting a full web CSS responsive engine (`@media`, selector cascade, floats, 12-column grids, full CSS Grid) into a native desktop UI library adds unnecessary complexity and layout bugs for v1.

## 3. Expected Behavior

1. **Library-Only, `VIR-SPC-0020`-Compliant Public API (`vir.ui`)**
   - Registered in `stdlib/stdlib.vri` under the canonical module namespace `vir.ui` (`stdlib/vir/ui/`), following `VIR-SPC-0020` `camelCase`/`PascalCase` naming rules.
   - Zero GUI-specific keywords or hardcoded widget/style syntax in `compiler/src/`.

2. **Clear Autonomy Boundary: Custom-Drawn UI Core on a Thin OS Platform Shell**
   - **Thin OS Platform Shell (native FFI, never leaked in public API):**
     - Window lifecycle (`NSWindow` on macOS, Win32 `HWND` on Windows, Wayland/X11 on Linux) and OS event loop.
     - Raw input events (keyboard, mouse, scroll, focus, resize).
     - Native OS integrations that MUST NOT be reimplemented from scratch: **OS IME** (Vietnamese/CJK composition), clipboard, HiDPI/Retina scale factor (`1x`, `1.5x`, `2x`) & display sync, system cursor, native file dialogs, and accessibility bridge.
     - Presentation surface / GPU swapchain handoff (with `sys_platform()` target guards so portable code cross-compiles cleanly).
   - **100% Vir-Native UI Core & Renderer:**
     - Arena-native widget/node tree (`VIR-SPC-0005`), state/update cycle, style/theme resolution, hit-testing, event dispatch, and text editing state.
     - Unified `PaintCommand` pipeline backed by `vir.scaena`, `vir.glyphora`, and `vir.pictura` (portable CPU renderer by default, opt-in GPU acceleration per `VIR-SPC-0007`).

3. **Adaptive Constraint Layout (v1 Desktop-First, Non-CSS)**
   - **Included in v1:**
     - Constraint-based containers: `row`, `column`, `stack`, `spacer` with `grow` (remaining-space distribution), `min`/`max` bounds, `wrap`, `padding`, and `gap`.
     - **Logical points** for all layout coordinates and sizes, automatically scaled by OS HiDPI/Retina factor and user font scale.
     - Conditional layout expressed directly in ordinary Vir control flow using container/window dimensions (container-query spirit), e.g. `if panelWidth < 720 do ... else ... end`, with no `@media` DSL.
   - **Explicitly Deferred / Non-Goals for v1:**
     - Web CSS selector/cascade engine and hardcoded responsive breakpoint tokens (`sm`, `md`, `lg`, `xl`).
     - Full CSS Grid layout specification (unless later demanded by complex dashboard/table use cases).
     - Forcing a single desktop+mobile view layer in v1; desktop ergonomics (mouse, keyboard shortcuts, split panes, window resizing/snapping) come first while keeping the underlying constraint engine portable for future mobile views.

## 4. Actual Behavior

- `stdlib/stdlib.vri` has no registered `gui` or `ui` module.
- `stdlib/vir/gui/gui.vri` and `stdlib/vir/gui/layout.vri` are pre-v2.0 draft files with `snake_case` APIs, unimplemented native C/ObjC bridge symbols (`_gui_*`), fixed `x, y, w, h` positioning, and zero repository callers; both are listed as `legacy_retired` in `stdlib/conformance/unmapped.tsv`.
- Terminal UI support in `stdlib/stdlib.vri` is limited to `term.color` and `term.prompt` (`term/tui.vri` is also `legacy_retired`).

## 5. Reproduction

1. Inspect `stdlib/stdlib.vri` for any `gui` or `ui` module entry (none exists).
2. Inspect `stdlib/conformance/unmapped.tsv` for `gui/gui.vri` and `gui/layout.vri` (both marked `legacy_retired`).
3. Attempt to build a native resizable desktop application with split panes and HiDPI text using only registered `stdlib/stdlib.vri` modules — windowing, input loop, layout engine, and interactive widgets are unavailable.

## 6. Evidence

- `CONFIRMED`: `stdlib/stdlib.vri` (348 lines, inspected 2026-12-22) registers `pictura`, `glyphora`, `scaena`, `scaena.gpu`, `term.color`, and `term.prompt`, and registers no `gui` or `ui` module.
- `CONFIRMED`: `stdlib/conformance/unmapped.tsv` records `gui/gui.vri` and `gui/layout.vri` as `legacy_retired` ("Retired pre-v2.0 unmigrated non-facade draft module with zero repo callers (STLB-PLN-0056)").
- `CONFIRMED`: `stdlib/vir/gui/ARCHITECTURE.md` (dated 2026-09-17) documents the gap analysis (missing UI tree, layout engine, renderer abstraction, platform abstraction, event propagation, state machine) and establishes the principle of not hardcoding GUI into the compiler or wrapping OS/WebView frameworks.
- `CONFIRMED`: `papers/VIR/issues/VIR-ISS-0012_async_port_ui_and_graphics_constructs_need_a_language_versus_library_boundary_de.md` (CLOSED) confirms UI belongs to the library boundary rather than compiler syntax.
- `CONFIRMED`: `stdlib/vir/pictura/pictura.vri`, `stdlib/vir/glyphora/glyphora.vri`, and `stdlib/vir/scaena/scaena.vri` provide arena-native 2D drawing, TrueType text layout/rendering, and retained scene composition in the active stdlib.

## 7. Scope

### Affected

- `stdlib/stdlib.vri` (registration of `vir.ui` and its submodules)
- New stdlib UI modules under `stdlib/vir/ui/`
- Thin native OS platform bridge layer (macOS Cocoa/AppKit first; Linux Wayland/X11 and Windows Win32 interfaces defined and cross-target guarded)
- Integration with `vir.scaena`, `vir.glyphora`, and `vir.pictura`
- Automated headless/layout/render contract tests and `./run_tests.sh` registration

### Not affected / Unknown

- `compiler/src/` grammar, parser, and semantic passes (MUST remain UI-agnostic).
- Legacy `stdlib/vir/gui/` retirement history (handled cleanly via migration/supersession in PLAN, not silently mixed with v2.0 APIs).
- Mobile platforms (iOS/Android) — out of scope for v1; constraint engine design should avoid desktop-only assumptions where low-cost, without compromising desktop ergonomics.

## 8. Impact

- **Users & Applications:** Enables building native, resizable, HiDPI-clean cross-platform desktop applications in pure Vir (e.g., `VirAI` chat desktop client, dev tools, multimedia editors) without Electron/WebView or third-party widget wrappers.
- **Standard Library:** Completes the top layer of Vir's graphics stack (`pictura` + `glyphora` + `scaena` → desktop UI) while proving arena-native interactive UI ergonomics in Vir.
- **Compiler & LSP:** Zero compiler grammar bloat; exercises real-world Vir ergonomics (UFCS, entities, methods, arenas, cross-target FFI guards).

## 9. Preliminary Analysis

- `CONFIRMED`: Vir already owns the hardest pure-compute graphics primitives (`pictura`, `glyphora`, `scaena`) needed for a custom-drawn renderer, so building the UI renderer on top of them avoids duplicating rasterization and font shaping.
- `CONFIRMED`: Separating a thin OS platform shell (window + input + IME + clipboard + HiDPI + surface) from a 100% Vir-native layout/widget/render core allows deterministic headless unit & snapshot testing of layout, hit-testing, and CPU rendering in CI without requiring a live display server.
- `OBSERVED`: Desktop usability with custom-drawn UI depends heavily on proper OS IME composition (especially for Vietnamese/CJK) and logical-point HiDPI scaling; deferring IME or hardcoding physical pixels causes immediate real-world regressions.
- `HYPOTHESIS`: A minimal constraint layout core (`row`, `column`, `stack`, `spacer`, `grow`, `min`/`max`, `wrap`, `padding`, `gap`) plus ordinary Vir `if` branching on available panel width will cover ~90% of desktop app layouts (including multi-pane chat/editor UIs) at a fraction of the complexity of CSS Flexbox/Grid.
- `NOT_VERIFIED`: Exact FFI ergonomics and event-loop callback integration with Vir's native macOS ARM64 / Linux x86_64 / Windows x86_64 ABIs for a live Cocoa/Win32/Wayland window loop have not yet been benchmarked or prototyped on the current compiler.

## 10. Acceptance Criteria

- [x] Canonical `vir.ui` (`stdlib/vir/ui/`) module layout and public API contract are documented in the linked PLAN with 100% `VIR-SPC-0020` (`camelCase`/`PascalCase`) compliance and zero compiler-hardcoded UI syntax.
- [x] Core constraint layout engine (`row`, `column`, `stack`, `spacer`, `grow`, `min`/`max`, `wrap`, `padding`, `gap`) and logical-point HiDPI coordinate scaling are implemented in pure Vir and verified with deterministic headless layout tests (including window resize, split-pane reflow, and container-width `if` branching).
- [x] Custom-drawn `PaintCommand` pipeline renders core interactive widgets (container/panel, text/label, button, text input, scrollable list/pane, image) using `vir.scaena`, `vir.glyphora`, and `vir.pictura` with portable CPU rendering and opt-in GPU presentation.
- [x] Thin OS platform shell abstraction cleanly isolates OS windowing, event loop, keyboard/mouse/scroll input, HiDPI scale factor, clipboard, and IME hook points without leaking OS backend types into the public API; portable UI modules cross-compile cleanly across macOS, Linux, and Windows targets.
- [x] A runnable desktop reference app (e.g., resizable multi-pane layout with fixed/collapsible sidebar + flexible content pane + input bar) compiles and runs on the primary desktop host (macOS ARM64) with smooth resize and HiDPI text rendering.
- [x] Headless layout, hit-testing, state, and CPU render regression tests are registered in `./run_tests.sh`, execute and pass, and `./paper registry --check` + `./paper validate` pass cleanly.

## 11. Related Papers

### Issues

- Referenced context (no reciprocal link mutation on closed issues): `VIR-ISS-0012` (language vs. library boundary for UI/graphics), `STLB-ISS-0072` (`vir.scaena` scene composition & Metal GPU pipeline).

### Plans

- None yet (pending PLAN creation after module-name & platform-shell triage).

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial issue opened to track custom-drawn cross-platform desktop UI library on a thin OS platform shell |
| 2026-12-22 | Finalized canonical module namespace as `vir.ui` (`stdlib/vir/ui/`) |
| 2026-12-22 | Linked STLB-PLN-0068 and transitioned to IMPLEMENTING |
| 2026-12-22 | Resolved via STLB-PLN-0068 and STLB-RPT-0071 (8/8 Group 34 PASS, READY_FOR_CLOSE) |
| 2026-12-22 | Linked STLB-PLN-0068 |
| 2026-12-22 | Linked STLB-RPT-0071 |
