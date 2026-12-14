---
id: "STLB-PLN-0059"
type: "PLAN"
domain: "STLB"
title: "Implement Pictura and Glyphora native JPEG, GPU 2D FX, and advanced typography"
status: "COMPLETED"
created: "2026-12-03"
updated: "2026-12-03"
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
    - "STLB-ISS-0069"
  plans:
    - "STLB-PLN-0060"
  reports:
    - "STLB-RPT-0062"
supersedes: null
superseded_by: null
tags:
  - "native-vir"
  - "vir-multimedia-suite"
  - "pictura"
  - "glyphora"
  - "jpeg"
  - "image-fx"
  - "typography"
  - "gpu"
---

# STLB-PLN-0059 — Implement Pictura and Glyphora native JPEG, GPU 2D FX, and advanced typography

## 1. Objective

Design and implement two cohesive libraries in the **Vir Multimedia Suite** to resolve `STLB-ISS-0069`:
- **Pictura** (`vir.pictura` + opt-in `vir.pictura.gpu`): native JPEG baseline/progressive decoding, PNG interoperability, high-quality resampling (`Bicubic`, `Lanczos3`), separable convolution filters (`gaussianBlur`, `unsharpMask`), anti-aliased 2D shapes and masks (`ellipse`, `roundedRect`, circular/radial alpha masks, gradients), extended blend modes (`Additive`, `Screen`, `Multiply`), and opt-in Metal GPU 2D FX acceleration.
- **Glyphora** (`vir.glyphora`): TrueType `.ttf` and TrueType Collection `.ttc` (`ttcf` indexed face) loading, `kern` kerning pair layout, rectangular clipped text rendering (`clipRect` for karaoke sweep), and text stroke/shadow/glow helpers.

Together with `STLB-PLN-0060` (**Cinera** + **Muxera**), this unlocks 100% pure-Vir 1080p/4K video frame rendering with zero Python/Pillow/OpenCV dependencies.

## 2. Source Issues

- `STLB-ISS-0069` — Pictura and Glyphora need native JPEG decoding, GPU-accelerated 2D FX filters, and advanced typography for video frame rendering.

## 3. Scope

### In Scope

- New `stdlib/vir/pictura/` package registered in `stdlib/stdlib.vri`:
  - `pictura.vri` (public facade)
  - `model.vri` (types, blend modes, resampling kernels, rects, PNG/Image interop)
  - `jpeg.vri` (pure-Vir baseline + progressive JPEG decoder)
  - `filter.vri` (separable `gaussianBlur`, `unsharpMask`, `resizeBicubic`, `resizeLanczos`)
  - `draw.vri` (`drawEllipse`, `fillEllipse`, `drawRoundedRect`, `fillRoundedRect`, circular/radial alpha masks, gradients, `Additive`/`Screen`/`Multiply` compositing)
  - `gpu.vri` (opt-in Metal GPU 2D FX compute pipeline with CPU parity)
- New `stdlib/vir/glyphora/` package registered in `stdlib/stdlib.vri`:
  - `glyphora.vri` (public facade)
  - `collection.vri` (`.ttf` + `.ttc` `ttcf` parser and `kern` table loader)
  - `layout.vri` (UTF-8 decoding, kerning-aware measurement, baseline metrics)
  - `render.vri` (subpixel-AA glyph rasterizer with `ClipRect` clipping, stroke/outline, soft shadow/glow helpers)
- Regression, conformance, golden-parity, and end-to-end 1920x1080 frame composition tests registered in `run_tests.sh`.

### Out of Scope

- Video encoding (H.264/HEVC), BT.709 color conversion, AAC encoding, and MP4 muxing — handled in `STLB-PLN-0060` (**Cinera** + **Muxera**).
- **Scaena** (`vir.scaena` — high-level scene graph, timeline, keyframe animation engine) — intentionally deferred until low-level frame rendering and encoding are proven end-to-end.
- WebP/AVIF/HEIF image codecs, JPEG encoding (unless needed later), complex HarfBuzz-class OpenType script shaping (Arabic/Indic/GSUB ligatures), and 3D rendering.
- Breaking changes to existing `vir.image` or `vir.font` public APIs.

## 4. Current Architecture

Audited codebase state (`2026-12-03`):
- `stdlib/vir/image/{image,draw,canvas,png}.vri` (`STLB-ISS-0057`):
  - `Image` entity holds `width`, `height`, `format` (`Gray8`, `Rgb8`, `Rgba8`), `stride`, `byteCount`, `data: ptr` (allocated via `alloc_zeroed` / freed explicitly).
  - Supports PNG encode/decode (`image.png`), nearest/bilinear resize, lines/AA lines, rectangles, circles, polygons, and basic source-over alpha compositing.
  - Lacks JPEG decoding, Bicubic/Lanczos resampling, Gaussian blur, unsharp mask, ellipses, rounded rects, alpha masks, Additive/Screen/Multiply blends, and GPU 2D FX.
- `stdlib/vir/font/{font,layout,raster}.vri` (`STLB-ISS-0058`):
  - `parseFontBytes` validates single-face SFNT headers (`0x00010000`, `'true'`, `'OTTO'`) and parses `cmap` (4/12), `head`, `hhea`, `hmtx`, `maxp`, `loca`, `glyf`.
  - Lacks `.ttc` (`0x74746366` / `'ttcf'`) container parsing, `kern` table parsing, `ClipRect`-clipped text drawing, and stroke/shadow rendering.
- `stdlib/vir/gpu/metal.vri`:
  - Proven zero-C-wrapper Apple Metal compute provider via `extern from "/System/Library/Frameworks/Metal.framework/Metal"` and `/usr/lib/libobjc.A.dylib`, supporting runtime MSL shader compilation (`newLibraryWithSource:options:error:`), shared unified-memory `MTLBuffer`, and `dispatchThreads:threadsPerThreadgroup:`.
- `stdlib/stdlib.vri`:
  - Registers `resona.*`, `muxera.*`, `flexion.*`, `image.*`, and `font.*`; zero entries or collisions for `pictura.*` or `glyphora.*`.

## 5. Proposed Architecture

```text
Application / Frame Renderer
   │
   ├── vir.pictura (facade)
   │     ├── pictura.model   (FrameBuffer / Color / Rect / BlendMode / PNG interop)
   │     ├── pictura.jpeg    (Pure-Vir JPEG SOF0/SOF2 Huffman + IDCT + YCbCr->RGBA)
   │     ├── pictura.filter  (Separable GaussianBlur, UnsharpMask, Bicubic, Lanczos3)
   │     ├── pictura.draw    (AA Ellipse, RoundedRect, Masks, Gradients, Blend Compositor)
   │     └── pictura.gpu     (Opt-in Metal compute pipeline: Blur, Resize, Blend) [VIR-SPC-0007]
   │
   └── vir.glyphora (facade)
         ├── glyphora.collection (SFNT + TTC 'ttcf' face loader + 'kern' format-0 table)
         ├── glyphora.layout     (UTF-8 decode, kerning-aware measureText & line metrics)
         └── glyphora.render     (AA rasterizer + ClipRect karaoke sweep + Stroke/Shadow)
```

- **Memory model (`VIR-SPC-0005`):** New `Pictura` framebuffers and `Glyphora` scratch buffers use Vir native arrays/arena-managed storage (`[]u8` / `[]f32` / `[]int`) so normal callers never manually `alloc`/`free` pixels. Lightweight conversion helpers bridge to/from legacy `vir.image.Image` when interoperating with `vir.image.png`.
- **Naming (`VIR-SPC-0020`):** All exported functions, methods, and fields use `camelCase`; all entities and enums use `PascalCase`; verified by `python3 tools/check_registry_naming.py`.
- **Opt-in GPU (`VIR-SPC-0007`):** `vir.pictura` core compiles and executes purely on CPU without linking or loading `Metal.framework`. Importing `vir.pictura.gpu` explicitly opts into Metal acceleration with `picturaGpuIsAvailable()` probing and deterministic CPU fallback.

## 6. Design Decisions

### Decision 1 — Introduce `vir.pictura` and `vir.glyphora` alongside legacy `vir.image` / `vir.font`

**Decision:** Place the new multimedia-grade image/FX and typography APIs under `stdlib/vir/pictura/` and `stdlib/vir/glyphora/` while keeping `stdlib/vir/image/` and `stdlib/vir/font/` intact and unbroken.

**Rationale:** Matches the Vir Multimedia Suite naming (`Pictura`, `Glyphora`, `Cinera`, `Muxera`, `Resona`, `Flexion`), lets `Pictura` adopt native Vir arena-backed buffers (`VIR-SPC-0005`) instead of legacy raw `ptr` + `free` patterns in `vir.image`, and guarantees zero breaking changes for existing tests.

**Alternatives considered:** Retrofitting everything directly into `vir.image` and `vir.font` with mixed `ptr`/arena APIs.

**Trade-offs:** Small bridge code for PNG reuse (`vir.image.png`), offset by dramatically cleaner public APIs and zero regression risk.

### Decision 2 — Pure-Vir JPEG Decoder (SOF0 Baseline + SOF2 Progressive)

**Decision:** Implement JPEG decoding directly in pure Vir (`stdlib/vir/pictura/jpeg.vri`) rather than calling macOS `ImageIO`/`CoreGraphics` or `libjpeg`.

**Rationale:** Guarantees identical deterministic decoding across macOS, Linux, and Windows with zero external runtime dependencies, zero C-wrapper bloat, and clean bounds-checked parsing against malformed inputs.

**Alternatives considered:** Wrapping macOS `ImageIO` (`CGImageSource`) or linking `libjpeg-turbo`.

**Trade-offs:** Higher initial implementation effort for progressive multi-scan spectral selection and successive approximation (SOF2), mitigated by staging SOF0 baseline first and validating SOF2 immediately against real `.jpg` fixtures (including the project's artwork assets and Pillow/ImageIO reference outputs).

### Decision 3 — Separable CPU Reference + Opt-in Metal GPU Compute Shaders (`vir.pictura.gpu`)

**Decision:** Implement deterministic separable horizontal/vertical passes for `gaussianBlur`, `unsharpMask`, `resizeBicubic`, and `resizeLanczos` in `pictura.filter` (CPU), then add tiled/separable MSL compute shaders in `pictura.gpu` using `vir.gpu.metal` unified-memory buffers with reusable scratch buffers across frames.

**Rationale:** Separable 1D passes reduce complexity from $O(R^2)$ to $O(2R)$ per pixel; Metal compute shaders on Apple Silicon unified memory avoid PCIe copies and allow multi-pass 1080p blur + composite in `< 2 ms/frame`.

**Alternatives considered:** CPU-only multithreading or CoreImage (`CIContext`) Objective-C bridging.

**Trade-offs:** Maintaining two implementations (CPU + MSL) requires strict parity tests (`max channel diff <= 1/255`), which are straightforward to automate in the contract test suite.

### Decision 4 — TrueType Collection (`.ttc`) + `kern` Table in `Glyphora`

**Decision:** Parse `ttcf` collection headers (`version`, `numFonts`, `offsetTable[faceIndex]`) directly in `glyphora.collection`, reusing SFNT table parsing (`cmap` 4/12, `head`, `hhea`, `hmtx`, `maxp`, `loca`, `glyf`) and adding `kern` subtable format-0 binary search for pair kerning, plus a `ClipRect` scissor check directly in the glyph alpha blender.

**Rationale:** Covers macOS system collections (e.g., `Avenir Next.ttc` face index 4) and Vietnamese diacritics / Latin kerning pairs while enabling zero-allocation karaoke sweep clipping (`drawTextClipped`) without rendering into temporary full-screen scratch layers.

**Alternatives considered:** Wrapping macOS `CoreText` (non-portable) or implementing full OpenType `GPOS`/`GSUB` layout immediately (disproportionate complexity for current scope).

**Trade-offs:** Fonts whose kerning exists exclusively in `GPOS` (without a legacy `kern` table) will degrade gracefully to advance-width spacing until optional `GPOS` PairPos format 1/2 support is added in a follow-up phase.

## 7. Implementation Plan

### Phase 1 — `Pictura` Core Model & Pure-Vir JPEG Decoder
- **files/modules:** `stdlib/vir/pictura/model.vri`, `stdlib/vir/pictura/jpeg.vri`, `stdlib/vir/pictura/pictura.vri`, `stdlib/stdlib.vri`
- **changes:**
  - Define arena-backed `Surface` (RGBA8 framebuffer), `Color`, `Rect`, `BlendMode`, `ResampleKernel`, PNG load/save interop via `vir.image.png`.
  - Implement marker scanner, quantization tables (`DQT`), Huffman tables (`DHT`), restart intervals (`DRI`/`RST`), integer 8x8 IDCT, baseline (`SOF0`) and progressive (`SOF2`) decoding, chroma upsampling (4:4:4, 4:2:2, 4:2:0), and YCbCr -> RGBA8 conversion.
- **dependencies:** `vir.image.png`, `vir.rt.syscall`, `vir.result`.
- **expected result:** `loadJpeg` / `decodeJpeg` decodes baseline, progressive, grayscale, and subsampled `.jpg` files cleanly with `PSNR >= 45 dB` vs reference decode and returns `Failure` on truncated/corrupt inputs.

### Phase 2 — `Pictura` 2D Filters, Resamplers, AA Primitives & Blend Compositor (CPU)
- **files/modules:** `stdlib/vir/pictura/filter.vri`, `stdlib/vir/pictura/draw.vri`, `stdlib/vir/pictura/pictura.vri`
- **changes:**
  - Implement separable `gaussianBlur`, `unsharpMask`, `resizeBicubic`, `resizeLanczos`.
  - Implement AA `drawEllipse` / `fillEllipse`, `drawRoundedRect` / `fillRoundedRect`, `applyCircleMask`, `applyAlphaMask`, linear/radial gradient fill, and `compositeWithMode` (`SourceOver`, `Additive`, `Screen`, `Multiply`, opacity).
- **dependencies:** Phase 1 (`pictura.model`).
- **expected result:** All 2D FX operations pass mathematical invariants (energy conservation on blur/resize, exact alpha compositing formulas, bounded channel clamping `[0, 255]`).

### Phase 3 — Opt-in Metal GPU 2D FX (`vir.pictura.gpu`)
- **files/modules:** `stdlib/vir/pictura/gpu.vri`, `stdlib/stdlib.vri`
- **changes:**
  - Add runtime-compiled MSL compute kernels for horizontal/vertical Gaussian blur, unsharp mask, Lanczos/Bicubic resize, and multi-mode alpha/additive compositing.
  - Expose reusable `PicturaGpuContext` (cached pipelines + shared `MTLBuffer` pool) and `picturaGpuIsAvailable()`.
- **dependencies:** Phase 2 (`pictura.filter`, `pictura.draw`), `vir.gpu.metal`.
- **expected result:** GPU outputs match CPU reference within `<= 1/255` max channel diff on 1080p surfaces and gracefully fall back / report unavailable when Metal is absent.

### Phase 4 — `Glyphora` Typography Engine (`.ttc`, Kerning, Clipping & Text FX)
- **files/modules:** `stdlib/vir/glyphora/collection.vri`, `stdlib/vir/glyphora/layout.vri`, `stdlib/vir/glyphora/render.vri`, `stdlib/vir/glyphora/glyphora.vri`, `stdlib/stdlib.vri`
- **changes:**
  - Parse `.ttf` and `.ttc` (`ttcf` header + face count + indexed SFNT offset table) with full bounds checking.
  - Parse `kern` format-0 subtable (and optional simple `GPOS` PairPos lookup) and apply pair offsets in `measureText` and `drawText`.
  - Implement subpixel-AA glyph rasterizer writing directly onto `Pictura` `Surface` with optional `ClipRect` (`drawTextClipped`), plus `drawTextOutline` and `drawTextShadow` / `drawTextGlow`.
- **dependencies:** Phase 2 (`pictura.model`, `pictura.filter`), `vir.font` algorithms.
- **expected result:** Loads real macOS `.ttf` and `.ttc` faces (including `Avenir Next.ttc` index 4), renders Vietnamese/Unicode strings accurately with kerning, karaoke clipping, and soft glow/outline.

### Phase 5 — Contract Tests, End-to-End 1080p Frame Fixture & Naming/Registry Gate
- **files/modules:** `tests/multimedia/testPicturaContract.vri`, `tests/multimedia/testPicturaGpuContract.vri`, `tests/multimedia/testGlyphoraContract.vri`, `run_tests.sh`
- **changes:**
  - Add deterministic unit, parity, negative/fuzz-bounds, and full 1920x1080 composite frame tests (JPEG load + blur/unsharp + circular mask + AA ellipses + additive glow + `.ttc` karaoke-clipped text).
  - Register the new test group in `run_tests.sh` and verify `tools/check_registry_naming.py`.
- **dependencies:** Phases 1–4.
- **expected result:** 100% pass rate in `run_tests.sh`, `tools/check_registry_naming.py` PASS, zero regressions in existing image/font/audio groups.

## 8. Compatibility

- **Source compatibility:** Fully additive; existing `vir.image` and `vir.font` modules and symbols are untouched.
- **ABI:** Pure Vir modules; `vir.pictura.gpu` reuses existing `vir.gpu.metal` FFI contract (`VIR-SPC-0007`).
- **Parser / LSP / Serialized formats:** No language grammar changes; standard JPEG (ITU-T T.81) and OpenType/TTC (ISO/IEC 14496-22) binary formats.
- **Public API:** Strictly compliant with `VIR-SPC-0020` (`camelCase` / `PascalCase`).

## 9. Migration

No migration required. Existing callers of `vir.image` and `vir.font` continue working without modification; new applications import `vir.pictura` and `vir.glyphora`.

## 10. Validation Plan

- **Unit tests:** JPEG marker parser bounds checks, IDCT accuracy vs floating-point DCT reference, Gaussian kernel normalization, Bicubic/Lanczos impulse response, blend mode exact algebra, `.ttc` face index bounds, `kern` binary search, `ClipRect` pixel boundary invariants.
- **Integration tests:** Decode real `.jpg` fixtures (baseline 4:2:0, 4:4:4, grayscale, progressive) and compare pixel PSNR against Pillow/ImageIO reference; render a full 1920x1080 composite frame combining `Pictura` FX + `Glyphora` `.ttc` text + karaoke sweep and save PNG for visual verification.
- **GPU parity tests:** Run `pictura.filter` (CPU) vs `pictura.gpu` (Metal) on identical 1920x1080 buffers and assert `maxAbsChannelDiff <= 1`.
- **Regression & Naming gates:** `./run_tests.sh` (existing image/font + new multimedia group) and `python3 tools/check_registry_naming.py`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Progressive JPEG (`SOF2`) edge cases (multi-scan AC successive approximation, EOB runs, restart markers) cause visual artifacts | Medium | High | Implement strict bit-level Huffman/EOB state machine, test against diverse real `.jpg` files (Pillow, Photoshop, camera, macOS exports), and verify `PSNR >= 45 dB`. |
| Pure-Vir CPU 1080p Gaussian blur / Lanczos is slow for large radii | Medium | Medium | Use separable H+V passes, hoist loop invariants, support opt-in `pictura.gpu` Metal path, and benchmark 1080p ms/frame explicitly. |
| Some modern `.ttc` fonts store kerning only in `GPOS` rather than legacy `kern` | Medium | Low | Implement `kern` format-0 first and add minimal `GPOS` LookupType 2 (PairPos Format 1) fallback if verified on target macOS fonts (`Avenir Next.ttc`, `Georgia`). |
| Arena memory growth when rendering thousands of 1080p frames in a loop | Medium | High | Reuse pre-allocated frame/scratch `Surface` buffers across frames and use lexical sub-arenas per frame per `VIR-SPC-0005`. |

## 12. Rollback Strategy

All changes are isolated to new directories (`stdlib/vir/pictura/`, `stdlib/vir/glyphora/`), additive entries in `stdlib/stdlib.vri`, and new tests in `tests/` + `run_tests.sh`. Reverting those additive files and entries restores the repository cleanly with zero impact on existing modules.

## 13. Exit Criteria

- [x] Implementation of `vir.pictura`, `vir.pictura.gpu`, and `vir.glyphora` completed and registered in `stdlib/stdlib.vri`;
- [x] All contract, parity, negative, and 1080p integration tests pass in `run_tests.sh`;
- [x] `python3 tools/check_registry_naming.py` passes with zero violations;
- [x] Every acceptance criterion in `STLB-ISS-0069` is verified with reproducible evidence;
- [x] Verification `STLB-RPT` report generated and accepted (`STLB-RPT-0062`);
- [x] `STLB-ISS-0069` moved through `VERIFYING` -> `RESOLVED` -> `CLOSED`.

## 14. Related Papers

- `STLB-ISS-0069` — Source issue (Pictura & Glyphora).
- `STLB-ISS-0070` — Companion issue (Cinera & Muxera zero-FFmpeg video/AAC/MP4).
- `STLB-PLN-0060` — Companion plan (Cinera & Muxera implementation).
- `STLB-RPT-0062` — Verification report (`ACCEPTED`, `PASS`).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Initial architectural and phased implementation plan for **Pictura** (`vir.pictura`) and **Glyphora** (`vir.glyphora`). |
| 2026-12-03 | Linked STLB-RPT-0062 |
| 2026-12-03 | Marked `COMPLETED` following accepted verification report `STLB-RPT-0062`. |
