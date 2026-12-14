---
id: "STLB-RPT-0062"
type: "REPORT"
domain: "STLB"
title: "Verify Pictura and Glyphora native JPEG, Metal GPU 2D FX, and advanced typography"
status: "ACCEPTED"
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
    - "STLB-PLN-0059"
  reports:
    - "STLB-RPT-0063"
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

# STLB-RPT-0062 — Verify Pictura and Glyphora native JPEG, Metal GPU 2D FX, and advanced typography

## 1. Executive Summary

Delivered and verified **Pictura** (`vir.pictura` + opt-in `vir.pictura.gpu`) and **Glyphora** (`vir.glyphora`) under the **Vir Multimedia Suite** architecture, resolving `STLB-ISS-0069` end-to-end. All acceptance criteria pass: pure-Vir baseline (`SOF0`) and progressive (`SOF2`) JPEG decoding achieves **57.41–65.76 dB PSNR** against independent `Pillow`/`libjpeg-turbo` decodes; CPU & opt-in Metal GPU 2D FX (`gaussianBlur`, `unsharpMask`, `resizeLanczos`, `compositeSurface`) verify numerical parity (`<= 1/255` blur/resize/composite, `<= 2/255` unsharp mask); `Glyphora` loads `.ttf` and macOS `.ttc` (`Avenir Next.ttc` face 4) with `kern` kerning, zero-leak `ClipRect` karaoke clipping, outline, shadow, and additive glow; and all contract and 1920x1080 end-to-end tests pass **100%** in `run_tests.sh` Group 33 (`4/4 PASS`) with zero regressions in Group 32 (`20/20 PASS`).

## 2. Source Issues

- `STLB-ISS-0069`

## 3. Source Plans

- `STLB-PLN-0059`

## 4. Implementation Summary

- Built **Pictura** (`stdlib/vir/pictura/`) as an arena-native (`VIR-SPC-0005`), zero-external-dependency 2D graphics & image codec suite:
  - Pure-Vir ITU-T T.81 JPEG decoder (`SOF0` baseline + `SOF2` progressive, grayscale + YCbCr 4:4:4/4:2:2/4:2:0/4:4:0, fancy bilinear chroma upsampling, integer fixed-point 2D IDCT, 8/16-bit DQT, DRI/RST, fail-closed bounds checks).
  - Self-contained arena-native PNG encoder/decoder (`pictura.png`) avoiding legacy `vir.image.png` / `vir.muxera.flacbit` `BitReader` symbol collisions.
  - Separable CPU convolution & resampling (`gaussianBlur`, `unsharpMask`, `resizeSurfaceNearest`, `resizeSurfaceBilinear`, `resizeBicubic`, `resizeLanczos`, `cropSurface`).
  - Anti-aliased 2D vector drawing, masks, gradients, and multi-mode compositor (`drawLineAa`, `fillEllipse`, `drawEllipse`, `fillRoundedRect`, `drawRoundedRect`, `applyCircleMask`, `applyAlphaMask`, `fillLinearGradient`, `fillRadialGradient`, `blendPixelMode`, `compositeSurface` with `SourceOver`/`Additive`/`Screen`/`Multiply`).
  - Opt-in Metal GPU compute shaders (`pictura.gpu` under `VIR-SPC-0007`) accelerating Gaussian blur, UnsharpMask, Lanczos3 resize, and multi-mode compositing.
- Built **Glyphora** (`stdlib/vir/glyphora/`) for production typography:
  - TrueType `.ttf` & TrueType Collection `.ttc` (`ttcf` header + indexed face) parser and Microsoft v0 / Apple AAT v1.0 `kern` format-0 binary-search kerning loader.
  - Kerning-aware UTF-8 layout (`measureTextMetrics`, `measureTextWidth`) and antialiased rendering (`drawTextClipped`, `drawTextOnSurface`, `drawTextOutline`, `drawTextShadow`, `drawTextGlow`).
- Registered all 11 new `pictura.*` and `glyphora.*` modules in `stdlib/stdlib.vri` and registered Group 33 in `run_tests.sh`.

## 5. Changes by Component

### `stdlib/vir/pictura/{model,png,jpeg,filter,draw,gpu,pictura}.vri`

- change: Added 7 arena-native modules implementing `Surface`, pure-Vir JPEG (`SOF0`/`SOF2`) and PNG codecs, separable filters/resamplers, AA shapes/masks/gradients/blends, opt-in Metal GPU 2D FX, and public `vir.pictura` facade.
- reason: Fulfill `STLB-ISS-0069` image decoding, 2D FX, and GPU frame compositing requirements in 100% pure Vir without Pillow/OpenCV.
- impact: Enables 1080p/4K pure-Vir frame rendering while leaving legacy `stdlib/vir/image/*` untouched.

### `stdlib/vir/glyphora/{collection,layout,render,glyphora}.vri`

- change: Added 4 modules implementing `.ttf`/`.ttc` collection loading, `kern` format-0 table parsing, kerning-aware UTF-8 text measurement, `ClipRect` karaoke clipping, and outline/shadow/glow text rendering.
- reason: Fulfill `STLB-ISS-0069` typography requirements including macOS `.ttc` system fonts and Vietnamese diacritics.
- impact: Enables crisp karaoke lyric sweeps and styled typography without CoreText/FreeType, leaving `stdlib/vir/font/*` untouched.

### `stdlib/stdlib.vri`

- change: Registered `pictura`, `pictura.{model,png,jpeg,filter,draw,gpu}`, `glyphora`, `glyphora.{collection,layout,render}`.
- reason: Expose canonical module IDs to Vir consumers.
- impact: Verified clean by `python3 tools/check_registry_naming.py`.

### `tests/multimedia/{testPicturaContract.vri,testGlyphoraContract.vri,testMultimedia1080pEndToEnd.vri,fixtures/*.jpg}` & `run_tests.sh`

- change: Added self-contained baseline/progressive JPEG fixtures, CPU & Metal GPU contract tests, Glyphora `.ttf`/`.ttc` contract tests, a 1920x1080@30fps end-to-end lyric visualizer test, and registered Group 33 in `run_tests.sh`.
- reason: Provide permanent automated regression and parity coverage.
- impact: Group 33 runs cleanly in `./run_tests.sh 33` and full test runs.

## 6. Deviations from Plan

- **Self-contained arena-native `pictura.png` instead of importing `vir.image.png`:** `STLB-PLN-0059` originally proposed bridging PNG I/O through `vir.image.png`. During integration with `vir.muxera`, `vir.image.png` and `vir.muxera.flacbit` both declared an entity named `BitReader`, causing a duplicate-symbol collision when a single program imported both `pictura` and `muxera`. Adding an arena-native `stdlib/vir/pictura/png.vri` eliminated the collision completely and kept `pictura` 100% arena-backed without legacy `alloc_zeroed`/`free` code paths.
- **No `GPOS` kerning table yet:** As documented in `STLB-PLN-0059` Decision 4, `Glyphora` parses both Microsoft v0 and Apple AAT v1.0 `kern` format-0 tables; fonts with `GPOS`-only kerning gracefully fall back to horizontal advance widths.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `./run_tests.sh 33` | PASS | **4/4 PASS** (`testPicturaContract.vri`, `testGlyphoraContract.vri`, `testCineraMuxeraMp4Contract.vri`, `testMultimedia1080pEndToEnd.vri`). |
| `tests/multimedia/testPicturaContract.vri` | PASS | `PICTURA_JPEG_SOF0_SOF2_OK`, `PICTURA_GPU_PARITY_OK`, `PICTURA_CONTRACT_PASS` (`RC=0`): PNG 0-diff round-trip, SOF0/SOF2 JPEG fixture decode & parity (`<= 1`), Additive/Multiply/Screen blends, circle mask, AA shapes, Metal GPU parity (`<= 1/255` blur/Lanczos/composite, `<= 2/255` unsharp mask). |
| Independent JPEG PSNR oracle (`Pillow` / `libjpeg-turbo` vs `vir.pictura.jpeg`) | PASS | 320x240 complex RGB/gray corpus: `base_420` **57.41 dB** (`maxDiff=3`), `base_422` **59.17 dB** (`maxDiff=3`), `base_444` **62.16 dB** (`maxDiff=3`), `prog_420` (`SOF2`) **57.41 dB** (`maxDiff=3`), `gray` **65.76 dB** (`maxDiff=1`) — all far exceeding the `>= 45 dB` acceptance bar. |
| `tests/multimedia/testGlyphoraContract.vri` | PASS | `GLYPHORA_TTC_OK` (`/System/Library/Fonts/Avenir Next.ttc` face 4, zero-leak `ClipRect` karaoke sweep, Vietnamese `"Kiếp Nghèo"` outline + glow), `GLYPHORA_TTF_OK` (`Georgia Bold.ttf`), `GLYPHORA_CONTRACT_PASS` (`RC=0`). |
| `tests/multimedia/testMultimedia1080pEndToEnd.vri` | PASS | `MULTIMEDIA_1080P_E2E_PASS` (`1.85s` wall-clock for 30 frames of 1920x1080@30fps full visualizer: Pictura GPU UnsharpMask + AA rain/ripples + 56-bar rounded EQ + Glyphora `.ttc` Vietnamese karaoke sweep). |

### Regression

- `./run_tests.sh 32`: **20/20 PASS** (zero regressions across Audio, Resona, Muxera, and Flexion).

### Conformance

- `python3 tools/check_registry_naming.py`: **PASS** (`Registry naming check passed for 62 file(s)`).
- Audited all exported symbols across `pictura.*` and `glyphora.*`: 100% `camelCase`/`PascalCase` (`VIR-SPC-0020`), arena-native (`VIR-SPC-0005`), strictly opt-in GPU (`VIR-SPC-0007`).

## 8. Acceptance Criteria

Mapping 1:1 with `STLB-ISS-0069`:

- [x] `vir.pictura` is registered in `stdlib/stdlib.vri` and natively decodes baseline (`SOF0`) and progressive (`SOF2`) JPEG images (RGB and grayscale, 4:4:4, 4:2:2, 4:2:0) into RGBA framebuffers with deterministic error handling on invalid/truncated inputs (`PSNR = 57.41–65.76 dB >= 45 dB`) and seamless PNG interop (`0` diff round-trip).
- [x] `vir.pictura` provides verified CPU implementations of `gaussianBlur`, `unsharpMask`, `resizeBicubic`, `resizeLanczos`, `drawEllipse`/`fillEllipse`, `drawRoundedRect`/`fillRoundedRect`, circular/alpha masking, and `Additive`/`Screen`/`Multiply` blend modes.
- [x] `vir.pictura.gpu` provides an opt-in Metal GPU 2D FX path on macOS accelerating Gaussian blur, UnsharpMask, Lanczos3 resampling, and multi-mode compositing with CPU parity (`<= 1/255` blur/resize/composite, `<= 2/255` unsharp) and clean fail-closed probing.
- [x] `vir.glyphora` is registered in `stdlib/stdlib.vri`, loads `.ttf` and `.ttc` faces by index (`loadFontFace` / `parseFontCollection`), applies `kern` pair kerning, and supports `ClipRect`-bounded `drawTextClipped` plus outline/shadow/glow helpers.
- [x] All new public symbols conform to `VIR-SPC-0020` (`python3 tools/check_registry_naming.py` passes) and `VIR-SPC-0005` native arena ownership with zero regressions.
- [x] Contract and 1920x1080 end-to-end tests are registered in `run_tests.sh` (Group 33) and pass 100%.

## 9. Known Limitations

- JPEG arithmetic coding (`SOF9`/`SOF10`) and 12-bit/CMYK/YCCK JPEGs return `PicturaError.UnsupportedFormat` (fail-closed); standard 8-bit Huffman baseline (`SOF0`) and progressive (`SOF2`) RGB/grayscale JPEGs are fully supported.
- OpenType `GPOS`-only kerning and complex script shaping (Arabic/Indic `GSUB`) are out of scope for `STLB-ISS-0069`; `kern` format-0 tables (both Microsoft v0 and Apple AAT v1.0) are supported.
- `stdlib/conformance/modules.tsv` and `stdlib/registry/*.md` inventory docs for the entire Multimedia/Audio suite (`audio.*`, `resona.*`, `muxera.*`, `flexion.*`, `pictura.*`, `glyphora.*`, `cinera.*`) are not yet authored; they can be tracked in a dedicated conformance inventory pass if desired.

## 10. Remaining Work

None for `STLB-ISS-0069`. Future scene/timeline composition (`vir.scaena`) remains intentionally deferred until needed.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0069` (source issue)
- `STLB-PLN-0059` (implementation plan)
- `STLB-ISS-0070`, `STLB-PLN-0060`, `STLB-RPT-0063` (companion Cinera + Muxera MP4/AAC pipeline)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Initial verification report authored and accepted (`PASS`). |
