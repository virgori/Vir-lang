---
id: "STLB-ISS-0071"
type: "ISSUE"
domain: "STLB"
title: "Optimize Pictura 2D CPU drawing, Glyphora text layer caching, and Cinera/Pictura Metal buffer pooling for 100+ fps 1080p video rendering"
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
  - "cinera"
  - "gpu-metal"
related:
  issues:
    - "VIRC-ISS-0136"
  plans:
    - "STLB-PLN-0061"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0064"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "vir-multimedia-suite"
  - "pictura"
  - "glyphora"
  - "cinera"
  - "gpu-metal"
  - "video-rendering"
---

# STLB-ISS-0071 — Optimize Pictura 2D CPU drawing, Glyphora text layer caching, and Cinera/Pictura Metal buffer pooling for 100+ fps 1080p video rendering

## 1. Summary

While `STLB-ISS-0069` and `STLB-ISS-0070` delivered 100% pure-Vir, zero-FFmpeg 1920x1080@30fps H.264+AAC MP4 rendering, real-world profiling of the 6-second (180-frame) 1080p showcase (`examples/multimedia/vir_lyric_showcase.vri`) measured **12.66s (14.2 fps)** vs **2.59s (74.0 fps)** for an equivalent Python + Pillow + NumPy + FFmpeg (`h264_videotoolbox`) script (~4.9× slower). Profiling isolated **92.3%** of per-frame time to unoptimized 2D CPU reference loops and per-frame GPU/surface allocations rather than Vir's GPU/encoding stack.

## 2. Context

Measured 30-frame 1920x1080 baseline profile (`2026-12-03`, macOS arm64):
- `cineraGpuRgbaToNv12` (Metal GPU): **87 ms** (`2.9 ms/frame`)
- `videoEncoderPushNv12` (Apple VideoToolbox H.264 10 Mbps): **24 ms** (`0.8 ms/frame`)
- `surfaceClone` (1080p 8.3 MB double-write: zero + copy): **45 ms** (`1.5 ms/frame`)
- `fillRoundedRect` (112 EQ bars/frame, per-pixel float SDF + `sqrt`): **1,091 ms** (`36.4 ms/frame`, **53.9%**)
- `drawLineAa` + `drawEllipse` (28 rain streaks + 4 ripples scanning full bounding boxes): **467 ms** (`15.6 ms/frame`, **23.1%**)
- `drawTextClipped` × 3/frame (re-rasterizing 4×4 TrueType Bézier outlines every frame without text-surface caching): **309 ms** (`10.3 ms/frame`, **15.3%**)

## 3. Expected Behavior

- `vir.pictura` provides fast integer interior span fills and narrow-band scanline rasterization for `fillRoundedRect`, `drawEllipse`, `fillEllipse`, `drawLineAa`, `drawRoundedRect`, gradients, `compositeSurface`, `compositeSurfaceClipped`, and zero-reallocation `surfaceCopyInto` without regressing visual quality or AA edges.
- `vir.glyphora` provides pre-rendered `Surface` text layer APIs (`renderTextSurface`, `drawTextLayerClipped`) so repeated/karaoke-swept lyrics blit pre-rasterized glyphs in `< 0.6 ms/frame`.
- `vir.cinera.gpu` pools reusable unified-memory Metal `MTLBuffer`s across frames inside `CineraGpuContext` and exposes zero-copy staging (`cineraGpuStageSurface`, `cineraGpuRgbaToNv12View`).
- Full 1920x1080@30fps 180-frame showcase renders, encodes (H.264 10 Mbps + AAC 320 kbps), and muxes to faststart MP4 faster than Python + Pillow + FFmpeg (`< 2.59s`, `>= 100 fps` render+encode) with 0 decode errors.

## 4. Actual Behavior

- `fillRoundedRect` evaluated `roundedRectSdf` + `mathSqrt` + float `blendPixelMode` for every interior pixel.
- `drawEllipse` scanned the entire `(2*rx)*(2*ry)` bounding box (`~52,800` pixels per ripple) instead of the narrow perimeter arc band.
- `drawLineAa` scanned the full axis-aligned bounding box of diagonal lines.
- `surfaceClone` called `surfaceCreate` (zeroing 8.3 MB) and then overwrote all 8.3 MB.
- `Glyphora` lacked cached text-layer surface helpers for static/karaoke-clipped text blits.
- `CineraGpuContext` allocated and released 3 Metal buffers per frame (`8.3 MB` + `3.1 MB` + `32 B`).

## 5. Reproduction

Run `./bin/virc examples/multimedia/vir_lyric_showcase.vri -o /tmp/vir_lyric_showcase && time /tmp/vir_lyric_showcase` and compare against Python Pillow + NumPy + `ffmpeg -c:v h264_videotoolbox` on the identical 1920x1080@30fps 180-frame workload (`12.66s` vs `2.59s`).

## 6. Impact

Without these optimizations, pure-Vir 1080p/4K video rendering trailed Python+Pillow+FFmpeg by ~4.9× on 2D-heavy workloads despite Vir's GPU NV12 + VideoToolbox backend running at ~192 fps.

## 7. Scope

### In Scope
- `stdlib/vir/pictura/{model,draw,pictura}.vri`
- `stdlib/vir/glyphora/{render,glyphora}.vri`
- `stdlib/vir/cinera/gpu.vri`
- `examples/multimedia/vir_lyric_showcase.vri`

### Out of Scope
- Full GPU 2D vector path tessellation engine (deferred to future `vir.scaena`).
- Changes to JPEG/PNG codec algorithms or MP4 container format.

## 8. Constraints

- Preserve 100% visual accuracy, AA smoothness, and `<= 1/255` GPU/CPU parity across all `run_tests.sh` Group 33 & Group 32 tests.
- Maintain `VIR-SPC-0005` (arena-native memory), `VIR-SPC-0007` (opt-in GPU), and `VIR-SPC-0020` (`camelCase`/`PascalCase` public APIs).
- Zero `ffmpeg` runtime dependency.

## 9. Evidence

- `CONFIRMED`: Measured apples-to-apples 1920x1080@30fps 180-frame showcase: Python+Pillow+FFmpeg (`h264_videotoolbox`) = `2.59s` (`74.0 fps`), `libx264` = `3.14s` (`60.8 fps`), Vir v1 = `12.66s` (`14.2 fps`).
- `CONFIRMED`: Per-stage Vir 30-frame profile isolated 92.3% of time to `fillRoundedRect` (`53.9%`), `drawLineAa+drawEllipse` (`23.1%`), and uncached `drawTextClipped x3` (`15.3%`), while `cineraGpuRgbaToNv12` + `videoEncoderPushNv12` + `surfaceClone` took only `5.2 ms/frame` (~192 fps).

## 10. Preliminary Analysis

Root causes were algorithmic (full bounding-box pixel scans and per-pixel float `mathSqrt`/`blendPixelMode` inside `pictura.draw`), lack of pre-rendered text layer caching in `glyphora.render`, redundant 8.3 MB zero-fill in `surfaceClone`, and per-frame `MTLBuffer` allocation/copy churn in `cinera.gpu`.

## 11. Acceptance Criteria

- [x] `vir.pictura.model` adds `surfaceCopyInto(dst, src)` (zero reallocation / zero double-zeroing) and `surfaceClone` uses unrolled copy without redundant zeroing.
- [x] `vir.pictura.draw` optimizes `fillRoundedRect` (integer span interior + analytic corner AA), `drawEllipse` (analytic scanline outer/inner span), `drawLineAa` (major-axis narrow-band walk), and adds fast integer `compositeSurfaceClipped` preserving AA parity.
- [x] `vir.glyphora.render` adds `renderTextSurface` and `drawTextLayerClipped` (and exports via `vir.glyphora`) for zero-re-rasterization cached text/karaoke blits.
- [x] `vir.cinera.gpu` caches and reuses Metal `MTLBuffer`s inside `CineraGpuContext` across frames and frees them cleanly in `cineraGpuShutdown`, keeping `<= 1` LSB CPU parity.
- [x] Updated `examples/multimedia/vir_lyric_showcase.vri` renders the full 1920x1080@30fps 180-frame H.264 10 Mbps + 320 kbps AAC faststart MP4 **faster than Python + Pillow + FFmpeg (`2.03s` total / `139.1 fps` render+encode vs `2.59s` / `74.0 fps`)** with 0 `ffmpeg -v error` decode errors and visually verified output.
- [x] `run_tests.sh 33`, `run_tests.sh 32`, and `python3 tools/check_registry_naming.py` pass 100%.

## 11. Related Papers

### Issues

- Historical baselines (CLOSED): `STLB-ISS-0069` (Pictura & Glyphora), `STLB-ISS-0070` (Cinera & Muxera zero-FFmpeg MP4/AAC).

### Plans

- `STLB-PLN-0061` — Phased optimization plan (`COMPLETED`).

### Reports

- `STLB-RPT-0064` — Performance verification report (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: NOT_VERIFIED at full external/performance scope; strengthened functional regressions pass, historical CLOSED retained without independent confirmation; VIRC-ISS-0136 owns remaining qualification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0071). |
| 2026-12-03 | Initial performance issue opened with apples-to-apples Python benchmark and per-stage Vir 1080p profile; linked `STLB-PLN-0061`. |
| 2026-12-03 | Linked `STLB-RPT-0064` and closed (`CLOSED`) after achieving 139.1 fps (2.03s total) with 100% test pass. |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked VIRC-ISS-0136 |
