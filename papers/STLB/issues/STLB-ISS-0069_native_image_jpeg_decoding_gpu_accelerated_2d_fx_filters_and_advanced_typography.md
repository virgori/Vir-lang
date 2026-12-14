---
id: "STLB-ISS-0069"
type: "ISSUE"
domain: "STLB"
title: "Pictura and Glyphora need native JPEG decoding, GPU-accelerated 2D FX filters, and advanced typography for video frame rendering"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-03"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "pictura"
  - "glyphora"
  - "image"
  - "font"
  - "gpu-metal"
related:
  issues:
    - "STLB-ISS-0070"
  plans:
    - "STLB-PLN-0059"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0062"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "native-vir"
  - "vir-multimedia-suite"
  - "pictura"
  - "glyphora"
  - "video-rendering"
  - "image-fx"
  - "jpeg"
  - "typography"
  - "gpu"
---

# STLB-ISS-0069 — Pictura and Glyphora need native JPEG decoding, GPU-accelerated 2D FX filters, and advanced typography for video frame rendering

## 1. Summary

Vir's low-level imaging and font primitives (`vir.image` and `vir.font`) can currently decode/encode PNG images, perform basic 2D raster drawing/resizing, and rasterize standalone `.ttf` fonts, but Vir lacks the cohesive **Pictura** (`vir.pictura` — Image Processing & 2D Graphics) and **Glyphora** (`vir.glyphora` — Typography & Font Engine) libraries required to decode JPEG assets, run high-quality CPU/GPU 2D FX and compositing, and render production typography (`.ttc`, kerning, karaoke clipping, outline/shadow) for 1080p/4K video frames in 100% pure Vir without Pillow/OpenCV/Python dependencies.

## 2. Context

Following the established **Vir Multimedia Suite** architecture (`Muxera` · `Resona` · `Flexion`), the multimedia stack is organized into cohesive domain libraries rather than fragmented single-feature utilities:

- **Pictura** (`vir.pictura`): Image Processing & 2D Graphics — JPEG, PNG, resampling & convolution filters, 2D vector/AA drawing, masks, compositing, and opt-in GPU 2D FX (`pictura.gpu`).
- **Glyphora** (`vir.glyphora`): Typography & Font Engine — TrueType (`.ttf` / `.ttc`), kerning, glyph rasterization, layout, clipping sweeps, and text effects.
- **Cinera** (`vir.cinera`) + **Muxera** (`vir.muxera`): Video Codec Engine (H.264/HEVC, BT.709 color conversion) and Multimedia Containers & Audio Codecs (MP4/ISO-BMFF, AAC, FLAC, Ogg, WAV) — tracked in companion issue `STLB-ISS-0070`.
- **Scaena** (`vir.scaena`, deferred): Scene & Frame Composition (animation, layers, timeline, GPU scene graph) — reserved as a future higher-level layer only when an independent composition engine is needed.

Prior stdlib milestones established low-level foundations:
- `STLB-ISS-0057` (CLOSED) delivered `stdlib/vir/image/{image,draw,canvas,png}.vri`.
- `STLB-ISS-0058` (CLOSED) delivered `stdlib/vir/font/{font,layout,raster}.vri`.

A real-world 1920x1080 @ 30fps lyric video production workload (loading `.jpg` cover artwork and logos, applying Ken Burns scaling, `UnsharpMask`, `GaussianBlur`, anti-aliased rain/ripple ellipses, circular badges, glowing 56-bar audio visualizers, karaoke text clipping sweeps, and macOS `.ttc` font collections such as `Avenir Next.ttc`) exposes concrete functional and throughput gaps that **Pictura** and **Glyphora** must close while preserving backward compatibility with existing `vir.image` / `vir.font` modules.

## 3. Expected Behavior

A pure-Vir application importing `vir.pictura` and `vir.glyphora` to render 1080p/4K video frames should be able to:
1. **Pictura (`vir.pictura`) — Native Image Codecs**:
   - Decode standard baseline and progressive JPEG images (`decodeJpeg` / `loadJpeg`) for RGB and grayscale `.jpg`/`.jpeg` assets (4:4:4, 4:2:2, 4:2:0 subsampling) into RGBA framebuffers with deterministic error reporting on malformed streams, alongside existing PNG support.
2. **Pictura (`vir.pictura` & `vir.pictura.gpu`) — Production 2D FX, Resampling & Compositing**:
   - High-quality separable `gaussianBlur` (configurable radius/sigma) and `unsharpMask` (radius, percent, threshold).
   - High-quality `resizeBicubic` and `resizeLanczos` (for artifact-free cover artwork scaling and Ken Burns motion).
   - Anti-aliased 2D primitives and masking: `drawEllipse` / `fillEllipse`, `drawRoundedRect` / `fillRoundedRect`, circular/radial alpha masks, and gradient fills.
   - Extended blend modes beyond source-over: at minimum `Additive` (for glow/particles/equalizer bloom), `Screen`, and `Multiply` compositing with per-layer opacity.
   - Explicit opt-in GPU acceleration (`vir.pictura.gpu` via `vir.gpu.metal` on macOS Apple Silicon under `VIR-SPC-0007`) with numerical parity against the deterministic CPU reference.
3. **Glyphora (`vir.glyphora`) — Production Typography & Font Engine**:
   - Load standalone `.ttf` fonts and indexed faces from TrueType Collection (`.ttc`, `ttcf` header + face index) containers (`loadFontFace` / `parseFontCollection`).
   - Apply font kerning (`kern` / `GPOS` pair adjustments) during `measureText` and `drawText`.
   - Support rectangular clipping (`clipRect`) for progressive karaoke text sweeps, plus clean text styling helpers (stroke/outline and soft shadow/glow compositing).
4. **Architectural & Compatibility Contracts**:
   - All public APIs follow `VIR-SPC-0020` (`camelCase` functions/methods/fields, `PascalCase` types/variants).
   - Frame buffers and intermediate allocations rely on Vir's native arena/ownership model (`VIR-SPC-0005`) without manual `malloc`/`free` escape hatches in normal Vir code; GPU acceleration and multithreading remain strictly opt-in (`VIR-SPC-0007`, `VIR-SPC-0028`).
   - Existing `vir.image` and `vir.font` registrations in `stdlib/stdlib.vri` remain backward-compatible with zero breaking regressions.

## 4. Actual Behavior

Inspecting the active stdlib modules and `stdlib/stdlib.vri` confirms:
1. Neither `stdlib/vir/pictura/` nor `stdlib/vir/glyphora/` exists yet (`grep` confirms zero collisions across `stdlib/` and `papers/`).
2. **`stdlib/vir/image/`**:
   - Only PNG (`stdlib/vir/image/png.vri`) is supported; there is no JPEG decoder.
   - Only `resizeNearest` and `resizeBilinear` exist in `stdlib/vir/image/image.vri`; there is no `resizeBicubic`, `resizeLanczos`, `gaussianBlur`, or `unsharpMask`.
   - `stdlib/vir/image/draw.vri` supports lines (`drawLine`, `drawAALine`), rectangles, circles, and polygons, but lacks `drawEllipse`/`fillEllipse`, rounded rectangles, alpha/circular masking, and `Additive`/`Screen`/`Multiply` blend modes.
   - There is no opt-in GPU 2D FX/compositing module for per-frame 1080p/4K rendering.
3. **`stdlib/vir/font/`**:
   - `stdlib/vir/font/font.vri` parses single-face `.ttf` SFNT headers only; `.ttc` (`ttcf`) collection files cannot be loaded by face index.
   - `stdlib/vir/font/layout.vri` and `stdlib/vir/font/raster.vri` do not provide kerning pair adjustment or clipped partial-width `drawText` (`clipRect`) for karaoke sweep rendering.

## 5. Reproduction

Minimal reproduction of the missing stdlib surface in Vir:
1. Check `stdlib/stdlib.vri`: `pictura.*` and `glyphora.*` are absent; `image.*` exposes only `image`, `image.draw`, `image.png`, `image.canvas`; `font.*` exposes only `font`, `font.layout`, `font.raster`.
2. Attempting to replicate a 1920x1080 @ 30fps lyric video frame renderer (loading `.jpg` background + `.jpg` logo, applying `UnsharpMask` + `GaussianBlur`, loading `Avenir Next.ttc` face index 4, drawing AA ellipses for ripples and karaoke-clipped lyric text) cannot compile in pure Vir because every one of these primitives is absent from the stdlib.

## 6. Evidence

- `CONFIRMED` — `stdlib/stdlib.vri` (`2026-12-03`): registers `resona.*`, `muxera.*`, `flexion.*`, `image.*`, and `font.*`; zero entries for `pictura` or `glyphora`.
- `CONFIRMED` — Repository-wide search (`2026-12-03`): zero name collisions for `pictura`, `glyphora`, `cinera`, or `scaena` in `stdlib/` and `papers/`.
- `CONFIRMED` — Directory listing of `stdlib/vir/image/` (`2026-12-03`): contains `canvas.vri`, `draw.vri`, `image.vri`, `png.vri` only.
- `CONFIRMED` — Directory listing of `stdlib/vir/font/` (`2026-12-03`): contains `font.vri`, `layout.vri`, `raster.vri` only.
- `CONFIRMED` — Directory listing of `stdlib/vir/gpu/` (`2026-12-03`): contains `gpu.vri`, `kernels.vri`, `metal.vri`, `vulkan.vri`, `vulkan_q8_spv.vri`, confirming existing opt-in GPU infrastructure usable by `vir.pictura.gpu`.
- `CONFIRMED` — Active reference workload audit (`/Users/gengyang/Desktop/Repo/audioMastering/chuyen_do_khong_em_project/kiep_ngheo_ho_31_render_lyric_video.py`, 1920x1080 @ 30fps): requires `.jpg` decode, `UnsharpMask`, `GaussianBlur`, `alpha_composite`, `Avenir Next.ttc (index=4)`, `Georgia Bold/Italic.ttf`, AA lines & ellipses, circular logo masking, audio-reactive equalizer glow, and karaoke sweep clipping.

## 7. Scope

### Affected

- `stdlib/vir/pictura/` (new **Pictura** library: image core/PNG bridge, JPEG decoder, 2D filters & resamplers, extended drawing/masks/blend modes, opt-in `pictura.gpu` Metal 2D FX).
- `stdlib/vir/glyphora/` (new **Glyphora** library: `.ttf`/`.ttc` loader, kerning, glyph rasterization, layout, `clipRect` karaoke sweep, stroke/shadow helpers).
- `stdlib/stdlib.vri` (register `pictura.*` and `glyphora.*` modules cleanly alongside existing `image.*` and `font.*`).
- `tests/` and `run_tests.sh` (deterministic contract, golden pixel/visual parity, and regression tests).

### Not affected / Unknown

- **Cinera** (video codec engine: H.264/HEVC, BT.709 color conversion) and **Muxera** (AAC encoding + MP4/ISO-BMFF container muxing) are tracked separately in `STLB-ISS-0070`.
- **Scaena** (`vir.scaena` — independent scene graph, timeline, animation, and multi-layer composition engine) is intentionally deferred until a dedicated scene-composition layer is warranted.
- WebP/AVIF/HEIF decoding, full HarfBuzz-class complex script shaping (Arabic/Indic/ligature substitution), and full 3D scene rendering are out of scope for this issue.
- Existing `vir.image` and `vir.font` tests and call sites must remain unbroken.

## 8. Impact

- **Suite Consistency & Ergonomics:** Gives Vir a cohesive, branded multimedia imaging & typography stack (`Pictura` + `Glyphora`) matching the idiomatic architecture of `Muxera`, `Resona`, and `Flexion`.
- **Users / Media Applications:** Unlocks pure-Vir loading of standard `.jpg` assets, motion-graphics/lyric video frame rendering, and macOS system `.ttc` font families without Pillow/OpenCV/Python.
- **Performance:** Per-frame 1080p/4K blur, bloom, and multi-layer alpha/additive compositing at 30–60 fps require SIMD-friendly CPU loops and an opt-in Metal GPU path (`pictura.gpu`) to meet or exceed real-time throughput on Apple Silicon.

## 9. Preliminary Analysis

- `CONFIRMED`: `vir.image` (`STLB-ISS-0057`) and `vir.font` (`STLB-ISS-0058`) already provide verified low-level RGBA/PNG and `.ttf` SFNT foundations that `Pictura` and `Glyphora` can build upon or wrap cleanly without duplicating broken code or breaking existing callers.
- `CONFIRMED`: `.ttc` containers wrap multiple standard SFNT offset tables behind a compact `ttcf` header, making indexed face loading in `Glyphora` a focused extension over `.ttf` table parsing.
- `CONFIRMED`: `vir.gpu.metal` and recent `audio.gpu`/`resona.gpu` patterns show Vir can compile and dispatch custom MSL compute shaders cleanly behind opt-in modules while keeping deterministic CPU fallback parity.
- `HYPOTHESIS`: A tiled/separable Metal compute pipeline in `pictura.gpu` for 1080p RGBA Gaussian blur, resize, and multi-layer compositing can run sub-millisecond per frame on Apple Silicon unified memory, avoiding CPU frame-buffer bottlenecks during 1080p/4K video rendering.
- `NOT_VERIFIED`: Exact per-frame throughput (ms/frame on 1920x1080 RGBA) and progressive-JPEG edge-case coverage across diverse real-world `.jpg` encoders; these must be measured during implementation and verification.

## 10. Acceptance Criteria

- [x] `vir.pictura` is registered in `stdlib/stdlib.vri` and natively decodes standard baseline and progressive JPEG images (RGB and grayscale, including 4:4:4, 4:2:2, and 4:2:0 subsampling) into RGBA framebuffers with deterministic error handling on invalid/truncated inputs, verified against independent reference decodes (`PSNR >= 45 dB` or exact pixel tolerance), while seamlessly interoperating with PNG.
- [x] `vir.pictura` provides verified CPU implementations of `gaussianBlur`, `unsharpMask`, `resizeBicubic`, `resizeLanczos`, `drawEllipse`/`fillEllipse`, `drawRoundedRect`/`fillRoundedRect`, circular/alpha masking, and `Additive`/`Screen`/`Multiply` blend modes.
- [x] `vir.pictura.gpu` provides an opt-in Metal GPU 2D FX path on macOS accelerating at minimum Gaussian blur, resampling, and compositing with numerical parity against the CPU reference (`max channel diff <= 1/255`) and clean fail-closed fallback when GPU is unavailable.
- [x] `vir.glyphora` is registered in `stdlib/stdlib.vri`, supports loading `.ttf` and `.ttc` TrueType Collection faces by index (`loadFontFace` / `parseFontCollection`), applies `kern` pair kerning, and supports `clipRect`-bounded `drawText` plus stroke/shadow rendering helpers.
- [x] All new public symbols conform to `VIR-SPC-0020` (`python3 tools/check_registry_naming.py` passes) and `VIR-SPC-0005` native arena ownership without manual heap boilerplate in Vir user code, with zero regressions in existing `vir.image` / `vir.font` tests.
- [x] Contract and regression tests are registered in `run_tests.sh` and pass 100%, including an end-to-end 1920x1080 composite frame fixture exercising `Pictura` JPEG load, blur/unsharp, AA ellipses, additive glow, and `Glyphora` `.ttc` text + karaoke clip.

## 11. Related Papers

### Issues

- `STLB-ISS-0070` — Companion issue for **Cinera** (H.264/HEVC video encoding & color conversion) and **Muxera** (AAC audio encoding & MP4/ISO-BMFF container muxing).
- Historical baselines (CLOSED): `STLB-ISS-0057` (`vir.image` foundation), `STLB-ISS-0058` (`vir.font` foundation).

### Plans

- `STLB-PLN-0059` — Phased architecture and implementation plan for **Pictura** (`vir.pictura`, `vir.pictura.gpu`) and **Glyphora** (`vir.glyphora`).

### Reports

- `STLB-RPT-0062` — Verification report (`ACCEPTED`, `PASS`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0069). |
| 2026-12-03 | Initial issue opened for Mức 2 pure-Vir 2D image/FX/JPEG/typography video frame rendering gaps. |
| 2026-12-03 | Aligned module architecture and naming to the **Vir Multimedia Suite**: **Pictura** (`vir.pictura`) and **Glyphora** (`vir.glyphora`), deferring **Scaena** (`vir.scaena`) until an independent scene-composition layer is needed. |
| 2026-12-03 | Linked `STLB-PLN-0059` and transitioned issue status to `PLANNED`. |
| 2026-12-03 | Linked STLB-PLN-0059 |
| 2026-12-03 | Linked STLB-RPT-0062 |
| 2026-12-03 | Closed (`CLOSED`) after completing `STLB-PLN-0059` and accepting verification report `STLB-RPT-0062`. |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
