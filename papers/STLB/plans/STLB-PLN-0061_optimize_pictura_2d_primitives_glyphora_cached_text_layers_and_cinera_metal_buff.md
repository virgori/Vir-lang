---
id: "STLB-PLN-0061"
type: "PLAN"
domain: "STLB"
title: "Optimize Pictura 2D primitives, Glyphora cached text layers, and Cinera Metal buffer pooling"
status: "COMPLETED"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "stdlib"
components:
  - "pictura"
  - "glyphora"
  - "cinera"
  - "gpu-metal"
related:
  issues:
    - "STLB-ISS-0071"
  plans: []
  reports:
    - "STLB-RPT-0064"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "vir-multimedia-suite"
  - "pictura"
  - "glyphora"
  - "cinera"
  - "gpu-metal"
---

# STLB-PLN-0061 — Optimize Pictura 2D primitives, Glyphora cached text layers, and Cinera Metal buffer pooling

## 1. Objective

Eliminate the 3 measured CPU 2D drawing bottlenecks and per-frame GPU/surface buffer churn documented in `STLB-ISS-0071` so pure-Vir 1920x1080@30fps video rendering outperforms Python + Pillow + NumPy + FFmpeg (`2.59s` / `74.0 fps`) with zero visual or contract regressions.

## 2. Source Issues

- `STLB-ISS-0071`

## 3. Scope

### In Scope
- `stdlib/vir/pictura/model.vri`: `surfaceCopyInto`, fast unrolled non-zeroing `surfaceClone`.
- `stdlib/vir/pictura/draw.vri`: fixed-point integer pixel & horizontal-span blenders (`SourceOver`, `Additive`, `Screen`, `Multiply`), analytic scanline `fillRoundedRect`, `drawEllipse`, `fillEllipse`, `drawLineAa`, `drawRoundedRect`, gradients, and `compositeSurfaceClipped`.
- `stdlib/vir/pictura/pictura.vri`: export `surfaceCopyInto` and `compositeSurfaceClipped`.
- `stdlib/vir/glyphora/render.vri` & `glyphora.vri`: `renderTextSurface` and `drawTextLayerClipped`.
- `stdlib/vir/cinera/gpu.vri`: reusable unified-memory `MTLBuffer` pool inside `CineraGpuContext` plus zero-copy `cineraGpuStageSurface` and `cineraGpuRgbaToNv12View`.
- `examples/multimedia/vir_lyric_showcase.vri`: adopt optimized APIs and verify speed vs Python.

### Out of Scope
- Changing JPEG/PNG codecs, H.264/HEVC VideoToolbox settings, or MP4 box format.

## 4. Current Architecture

- `pictura.draw` uses per-pixel float `blendPixelMode` and full bounding-box SDF/distance loops across `fillRoundedRect`, `drawEllipse`, and `drawLineAa`.
- `pictura.model.surfaceClone` allocates and zeroes 8.3 MB via `surfaceCreate`, then immediately overwrites all 8.3 MB.
- `glyphora.render.drawTextClipped` re-rasterizes 4×4 TrueType Bézier contours on every frame.
- `cinera.gpu.cineraGpuRgbaToNv12` allocates and releases 3 Metal `MTLBuffer`s and copies 11.4 MB every frame.

## 5. Proposed Architecture

- Keep `pictura`, `glyphora`, and `cinera` public APIs 100% backward-compatible while adding additive fast primitives (`surfaceCopyInto`, `compositeSurfaceClipped`, `renderTextSurface`, `drawTextLayerClipped`, `cineraGpuStageSurface`, `cineraGpuRgbaToNv12View`).
- Replace per-pixel float blending with bit-exact fixed-point integer arithmetic (`((x + 128) * 257) shr 16`) and analytic scanline spans.
- Pool unified-memory `MTLBuffer`s inside `CineraGpuContext.poolState` so drawing and NV12 conversion happen in-place with zero per-frame GPU buffer allocations or copies.

## 6. Design Decisions

- **Exact fixed-point `/ 255` integer blending:** `((x + 128) * 257) shr 16` matches float `/ 255.0 + 0.5` exactly across `[0, 255]` with zero float conversion or integer division overhead.
- **Analytic scanline `fillRoundedRect`:** Computes 1 `mathSqrt` per corner row (0 in middle interior rows) and fills the interior with `fillSpanFast`, reducing `mathSqrt` calls by >100× on tall rounded bars.
- **Opaque `poolState: ptr` inside `CineraGpuContext`:** Preserves `&CineraGpuContext` immutability on existing `cineraGpuRgbaToNv12` callers while enabling automatic Metal buffer reuse across frames and deterministic release in `cineraGpuShutdown`.

## 7. Implementation Plan

### Phase 1 — `Pictura` Fast Copy & 2D Primitive Fast Paths
- Add `copyBytesFast` (64-byte unrolled), `surfaceCopyInto`, and non-zeroing `surfaceClone` in `pictura/model.vri`.
- Add `blendPixelIntFast`, `fillSpanFast`, `compositeSurfaceClipped`, and analytic scanline `fillRoundedRect`, `drawEllipse`, `fillEllipse`, `drawLineAa`, `drawRoundedRect`, `fillLinearGradient`, `fillRadialGradient` in `pictura/draw.vri`.

### Phase 2 — `Glyphora` Cached Text Layer API
- Add and export `renderTextSurface` and `drawTextLayerClipped` in `glyphora/render.vri` and `glyphora/glyphora.vri`.

### Phase 3 — `Cinera` Metal GPU Reusable Buffer Pool
- Add `poolState` and `cineraPoolEnsureNv12`/`cineraPoolEnsureYuv420p`/`cineraPoolFreeBuffers` in `cinera/gpu.vri` plus `cineraGpuStageSurface` and `cineraGpuRgbaToNv12View`.

### Phase 4 — Verification & Benchmark
- Update `examples/multimedia/vir_lyric_showcase.vri` and benchmark apples-to-apples against Python+Pillow+FFmpeg (`2.59s` / `74.0 fps`), inspect output visually, and run Group 33, Group 32, and naming checks.

## 8. Compatibility

100% additive and backward-compatible with all existing `vir.pictura`, `vir.glyphora`, and `vir.cinera` callers.

## 9. Migration

No migration required for existing callers; performance-critical loops can opt into `surfaceCopyInto`, `renderTextSurface`/`drawTextLayerClipped`, and `cineraGpuStageSurface`/`cineraGpuRgbaToNv12View` incrementally.

## 10. Validation Plan

- Benchmark `examples/multimedia/vir_lyric_showcase.vri` (1920x1080@30fps, 180 frames) against Python+Pillow+NumPy+FFmpeg (`h264_videotoolbox` & `libx264`).
- Verify `ffmpeg -v error -i examples/multimedia/vir_multimedia_showcase_1080p.mp4 -f null -` produces 0 errors and visually inspect frame 45 PNG.
- Run `./run_tests.sh 33`, `./run_tests.sh 32`, `python3 tools/check_registry_naming.py`, and `./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Integer fixed-point rounding differs from Metal GPU `pictura.gpu` compositor | Low | Medium | Use exact `((x + 128) * 257) shr 16` rounding and verify `<= 1/255` GPU/CPU parity in `testPicturaContract.vri`. |
| Reused `cineraGpuRgbaToNv12View` buffer overwritten if caller stores multiple views | Low | Low | Document view lifetime clearly and keep owning `cineraGpuRgbaToNv12` as default copying API. |

## 12. Rollback Strategy

All changes are confined to `pictura/{model,draw,pictura}.vri`, `glyphora/{render,glyphora}.vri`, `cinera/gpu.vri`, and `examples/multimedia/vir_lyric_showcase.vri`; reverting restores the prior reference implementation cleanly.

## 13. Exit Criteria

- [x] All acceptance criteria in `STLB-ISS-0071` verified.
- [x] Vir 180-frame 1080p showcase beats Python + Pillow + FFmpeg (`2.03s` total / `139.1 fps` render+encode vs `2.59s` / `74.0 fps`).
- [x] Group 33, Group 32, naming check, and VPS validation pass 100%.

## 14. Related Papers

- `STLB-ISS-0071` (source issue)
- `STLB-RPT-0064` (verification report, `ACCEPTED`, `READY_FOR_CLOSE`)
- Historical baselines: `STLB-ISS-0069`, `STLB-ISS-0070`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Initial optimization plan (`ACTIVE`). |
| 2026-12-03 | Linked `STLB-RPT-0064` and marked `COMPLETED`. |
