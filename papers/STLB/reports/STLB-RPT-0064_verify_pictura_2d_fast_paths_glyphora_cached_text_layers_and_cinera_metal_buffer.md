---
id: "STLB-RPT-0064"
type: "REPORT"
domain: "STLB"
title: "Verify Pictura 2D fast paths, Glyphora cached text layers, and Cinera Metal buffer pooling performance"
status: "ACCEPTED"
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
  plans:
    - "STLB-PLN-0061"
  reports: []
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

# STLB-RPT-0064 — Verify Pictura 2D fast paths, Glyphora cached text layers, and Cinera Metal buffer pooling performance

## 1. Executive Summary

Resolved `STLB-ISS-0071` decisively. Optimizing `Pictura` 2D CPU drawing/copy paths, adding `Glyphora` pre-rendered cached text layer APIs, and pooling unified-memory Metal `MTLBuffer`s in `Cinera` increased 1920x1080@30fps zero-FFmpeg render+encode throughput from **14.2 fps (`12.66s`)** to **139.1 fps (`1.294s` render+encode; `2.03s` total wall-clock end-to-end)** — a **9.8× render speedup (6.2× total speedup)** that beats the equivalent Python + Pillow + NumPy + FFmpeg (`h264_videotoolbox`) benchmark (**74.0 fps / `2.43s` render+encode; `2.59s` total**) by **1.88× on render+encode** and **1.27× end-to-end**, with 0 decode errors and 100% pass across Group 33 (`4/4`) and Group 32 (`20/20`).

## 2. Source Issues

- `STLB-ISS-0071`

## 3. Source Plans

- `STLB-PLN-0061`

## 4. Implementation Summary

- **`stdlib/vir/pictura/model.vri`:** Added 64-byte unrolled `copyBytesFast`, zero-reallocation `surfaceCopyInto(target, source)`, and non-zeroing `surfaceClone` (eliminating redundant 8.3 MB zero-fill before copy).
- **`stdlib/vir/pictura/draw.vri` & `pictura.vri`:**
  - Replaced per-pixel float division in `blendPixelMode` with bit-exact fixed-point integer blenders (`blendPixelIntFast`, `fillSpanFast`) using `((x + 128) * 257) shr 16`.
  - Rewrote `fillRoundedRect` to analytic per-row horizontal inset (1 `sqrt` per corner row, 0 in middle band, pure integer `fillSpanFast` interior).
  - Rewrote `drawEllipse` and `fillEllipse` to analytic scanline outer/inner spans with squared-distance early-out before `mathSqrt`.
  - Rewrote `drawLineAa` to major-axis narrow-band walk with squared-distance early-out.
  - Added fast clipped integer `compositeSurfaceClipped` and optimized `fillLinearGradient` (incremental `t`) and `fillRadialGradient` (analytic row span + `d2 < rad2` early-out).
- **`stdlib/vir/glyphora/render.vri` & `glyphora.vri`:** Added `renderTextSurface` and `drawTextLayerClipped` so static/karaoke-swept text rasterizes once into an arena `Surface` and blits in `< 0.6 ms/frame`.
- **`stdlib/vir/cinera/gpu.vri`:** Added reusable unified-memory Metal `MTLBuffer` pool inside `CineraGpuContext` (released cleanly in `cineraGpuShutdown`) plus zero-copy `cineraGpuStageSurface` and `cineraGpuRgbaToNv12View` (`0` Metal allocs and `0` GPU↔CPU copies per frame).
- **`examples/multimedia/vir_lyric_showcase.vri`:** Adopted `cineraGpuStageSurface`, `surfaceCopyInto`, `renderTextSurface`, `drawTextLayerClipped`, `cineraGpuRgbaToNv12View`, and 4096-entry wavetable audio synthesis.

## 5. Changes by Component

### `stdlib/vir/pictura/{model,draw,pictura}.vri`

- change: Added `surfaceCopyInto`, `compositeSurfaceClipped`, fixed-point integer blenders/span fills, and analytic scanline algorithms for `fillRoundedRect`, `drawEllipse`, `fillEllipse`, `drawLineAa`, `drawRoundedRect`, `fillLinearGradient`, and `fillRadialGradient`.
- reason: Eliminate 92.3% CPU 2D scalar-float drawing bottleneck measured in `STLB-ISS-0071`.
- impact: Cuts 180-frame 1080p 2D drawing from `~9.3s` down to `< 0.9s` while keeping visual output and GPU parity (`<= 1/255`) intact.

### `stdlib/vir/glyphora/{render,glyphora}.vri`

- change: Added and exported `renderTextSurface` and `drawTextLayerClipped`.
- reason: Eliminate redundant 4×4 TrueType Bézier re-rasterization on every karaoke video frame.
- impact: Cuts 180-frame lyric rendering from `~1,854 ms` to `95 ms` (**19.5× faster**).

### `stdlib/vir/cinera/gpu.vri`

- change: Added internal unified-memory `MTLBuffer` pool in `CineraGpuContext` plus exported `cineraGpuStageSurface` and `cineraGpuRgbaToNv12View`.
- reason: Eliminate per-frame `metal_alloc_buffer`/`metal_free_buffer` churn and 11.4 MB/frame redundant copies on Apple Silicon unified memory.
- impact: Cuts 180-frame GPU NV12 conversion from `~522 ms` to `229 ms` (`1.27 ms/frame`, zero per-frame Metal allocations).

### `examples/multimedia/vir_lyric_showcase.vri`

- change: Updated 6-second 1920x1080@30fps showcase to use the optimized APIs and 4096-entry sine LUT audio synthesizer (`pcm_ms: 1,100 ms -> 16 ms`).
- reason: Provide reproducible end-to-end showcase benchmark against Python + Pillow + FFmpeg.
- impact: Renders, encodes (H.264 10 Mbps + AAC 320 kbps), and muxes faststart MP4 in **2.03s total** (`1.294s` render+encode = **139.1 fps**).

## 6. Deviations from Plan

- Named the zero-copy GPU NV12 helper `cineraGpuRgbaToNv12View` + `cineraGpuStageSurface` (instead of `cineraGpuRgbaToNv12Into`) so both input RGBA and output NV12 stay directly in unified-memory Metal buffers with zero `memcpy` in either direction.

## 7. Verification

### Tests

| Benchmark / Test | Result | Evidence |
|---|---|---|
| **Vir 3.0 Showcase (warm run, 180f 1080p@30fps)** | **PASS** | `render_encode_180f_ms = 1294 ms` (**139.1 fps**), `setup_ms = 647 ms`, `total_ms = 2030 ms` (`2.038s` wall-clock, `1.51s user`), **0 `ffmpeg -v error` decode errors**. |
| **Vir 3.0 Showcase (cold first run, 180f 1080p)** | **PASS** | `render_encode_180f_ms = 1481 ms` (**121.5 fps**), `total_ms = 2315 ms`. |
| **Apples-to-apples Python + Pillow + NumPy + FFmpeg (`h264_videotoolbox`)** | Baseline | `render+encode = 2.43s` (**74.0 fps**), `total = 2.59s`. Vir is **1.88× faster on render+encode** and **1.27× faster end-to-end**. |
| **Apples-to-apples Python + Pillow + NumPy + FFmpeg (`libx264`)** | Baseline | `render+encode = 2.96s` (**60.8 fps**), `total = 3.14s`. Vir is **2.29× faster on render+encode**. |
| Visual verification of frame 45 PNG | **PASS** | Inspected `examples/multimedia/vir_showcase_preview.png`: crisp AA rounded bars, smooth ripples/rain, glowing bokeh, razor-sharp Vietnamese diacritics & karaoke `ClipRect` sweep. |
| `./run_tests.sh 33` (Multimedia Suite) | **PASS** | **4/4 PASS** (Pictura CPU+GPU parity `<= 1/255`, Glyphora `.ttf`/`.ttc`, Cinera GPU parity `<= 1` LSB + H.264/HEVC/AAC MP4, 1080p E2E). |

### Regression

- `./run_tests.sh 32`: **20/20 PASS** (zero regressions across Audio, Resona, Muxera, Flexion).

### Conformance

- `python3 tools/check_registry_naming.py`: **PASS** (`62/62` files conform to `VIR-SPC-0020`).

## 8. Acceptance Criteria

Mapping 1:1 with `STLB-ISS-0071`:

- [x] `vir.pictura.model` adds `surfaceCopyInto(target, source)` and fast unrolled non-zeroing `surfaceClone`.
- [x] `vir.pictura.draw` optimizes `fillRoundedRect`, `drawEllipse`, `fillEllipse`, `drawLineAa`, `drawRoundedRect`, gradients, and adds fast integer `compositeSurfaceClipped`.
- [x] `vir.glyphora.render` adds and exports `renderTextSurface` and `drawTextLayerClipped`.
- [x] `vir.cinera.gpu` caches and reuses Metal `MTLBuffer`s inside `CineraGpuContext` with clean shutdown release and `<= 1` LSB CPU parity.
- [x] `examples/multimedia/vir_lyric_showcase.vri` renders the full 180-frame 1920x1080@30fps H.264 + AAC faststart MP4 faster than Python + Pillow + FFmpeg (**`2.03s` total / `139.1 fps` render+encode** vs **`2.59s` / `74.0 fps`**) with 0 decode errors.
- [x] `run_tests.sh 33` (`4/4`), `run_tests.sh 32` (`20/20`), and `python3 tools/check_registry_naming.py` pass 100%.

## 9. Known Limitations

- `cineraGpuRgbaToNv12View` returns an `Nv12Frame` borrowing `CineraGpuContext`'s pooled Metal output buffers; callers must consume/push the frame (e.g., via `videoEncoderPushNv12`) before the next GPU dispatch on the same context (use `cineraGpuRgbaToNv12` if an owned copy is needed).
- `setup_ms` (`~647 ms`) includes runtime MSL shader compilation (`picturaGpuInit` + `cineraGpuInit`), which is amortized to near-zero on longer videos (e.g., 3–5 minute songs).

## 10. Remaining Work

None for `STLB-ISS-0071`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0071` (source issue)
- `STLB-PLN-0061` (optimization plan)
- `STLB-ISS-0069`, `STLB-ISS-0070` (prior multimedia suite issues)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Initial performance verification report authored and accepted (`READY_FOR_CLOSE`). |
