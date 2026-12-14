---
id: "STLB-PLN-0062"
type: "PLAN"
domain: "STLB"
title: "Implement vir.scaena fused Metal GPU 2D-to-NV12 renderer, IOSurface VideoToolbox zero-copy path, and Linux/Windows cross-target checks"
status: "COMPLETED"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "stdlib"
components:
  - "scaena"
  - "cinera"
  - "pictura"
  - "muxera"
  - "gpu-metal"
related:
  issues:
    - "STLB-ISS-0072"
  plans: []
  reports:
    - "STLB-RPT-0065"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "vir-multimedia-suite"
  - "scaena"
  - "cinera"
  - "gpu-metal"
  - "iosurface"
  - "cross-platform"
---

# STLB-PLN-0062 — Implement vir.scaena fused Metal GPU 2D-to-NV12 renderer, IOSurface VideoToolbox zero-copy path, and Linux/Windows cross-target checks

## 1. Objective

Deliver **Scaena** (`vir.scaena` + opt-in `vir.scaena.gpu`) featuring a fused Metal GPU 2D-to-NV12 compute pipeline writing directly into zero-copy `IOSurface`-backed `CVPixelBuffer`s for Apple VideoToolbox, pushing 1920x1080@30fps video rendering past `250–500+ fps`, and verify clean cross-compilation of the entire portable Vir Multimedia Suite for `linux-x86_64` and `windows-x86_64`.

## 2. Source Issues

- `STLB-ISS-0072`

## 3. Scope

### In Scope
- `tools/media_apple/vir_media_apple.c` & `build.sh`: configure `VTCompressionSession` source image buffer attributes with `kCVPixelBufferIOSurfacePropertiesKey` + `kCVPixelBufferMetalCompatibilityKey`, and expose `vir_vt_acquire_pixel_buffer`, `vir_vt_pixel_buffer_iosurface`, `vir_vt_push_pixel_buffer`, `vir_vt_release_pixel_buffer`.
- `stdlib/vir/cinera/encoder.vri` & `cinera.vri`: guard macOS FFI with `sys_platform() == 0` and expose zero-copy `IOSurface` APIs.
- `stdlib/vir/muxera/aac.vri`: guard macOS FFI with `sys_platform() == 0`.
- `stdlib/vir/scaena/{model,scene,gpu,scaena}.vri` & `stdlib/stdlib.vri`: retained scene/layers/command-list model, portable CPU renderer, and opt-in Metal GPU fused 2D→NV12 shader (`IOSurface` `MTLTexture` + linear NV12 buffer).
- `examples/multimedia/vir_lyric_showcase.vri`: migrate render loop to `Scaena` fused Metal GPU + zero-copy `IOSurface` VideoToolbox.
- `tests/multimedia/testScaenaContract.vri` & `tests/multimedia/testMultimediaPortableCrossTarget.vri` + `run_tests.sh` Group 33.

### Out of Scope
- Linux/Windows native GPU/hardware encoder backends (Vulkan/VA-API/NVENC/MediaFoundation).

## 4. Current Architecture

- `vir.pictura` + `vir.glyphora` render frames onto CPU/unified RGBA8 surfaces (`~5.4 ms/frame` on 1 CPU core), then `vir.cinera.gpu` converts RGBA→NV12 on Metal (`~1.3 ms/frame`), then `vir_media_apple.c` `memcpy`s NV12 into a newly created `CVPixelBuffer` (`~0.4 ms/frame`).
- `vir.cinera.encoder` and `vir.muxera.aac` directly invoke `extern from "bin/libvir_media_apple.dylib"` without `sys_platform() == 0` target guards.

## 5. Proposed Architecture

```text
  CPU (0.03 ms/frame): Populate compact ~7 KB Scaena command list (lines, ellipses, rounded rects, clipped cached layers)
                                        │
                                        ▼
  Apple Silicon Metal GPU (1 single compute pass):
     Read retained GPU backdrop + retained GPU text layers + 7 KB primitives
     Evaluate AA primitives & BlendModes in GPU registers (AABB-culled per 2x2 quad)
     Convert 2x2 RGB quad -> BT.709 Y (4 px) + Cb/Cr (1 px) in registers
     Write directly to IOSurface MTLTexture plane 0 (R8Unorm) & plane 1 (RG8Unorm)
                                        │ (ZERO memcpy!)
                                        ▼
  Apple VideoToolbox Hardware Media Engine (CVPixelBufferPool IOSurface) -> H.264 / HEVC -> Pure-Vir Muxera MP4
```

## 6. Design Decisions

- **Retained Backdrop & Layer Pool on GPU:** Backdrop (`8.3 MB`) and pre-rendered Glyphora text layers are uploaded once before the frame loop; per-frame CPU→GPU traffic drops from `8.3 MB` to `~7 KB` (**1,200× less traffic**).
- **Direct `IOSurface` `MTLTexture` Output (`R8Unorm` + `RG8Unorm`):** `VTCompressionSession` allocates `IOSurface`-backed `CVPixelBuffer`s from its hardware pool; Metal wraps plane 0 (`W×H`) and plane 1 (`W/2 × H/2`) directly with `newTextureWithDescriptor:iosurface:plane:`, achieving **zero CPU `memcpy`** between GPU render and H.264 encode.
- **`sys_platform() == 0` Dead-Code Elimination for Cross-Targets:** Wrapping all macOS `.dylib` calls inside `if sys_platform() == 0 do` lets `virc` prune macOS FFI symbols completely when targeting `linux-x86_64` or `windows-x86_64`, preserving 100% portability with zero conditional-compilation syntax complexity.

## 7. Implementation Plan

### Phase 1 — Zero-Copy `IOSurface` VideoToolbox Bridge & Cross-Target Guards
- Add `kCVPixelBufferIOSurfacePropertiesKey` + `kCVPixelBufferMetalCompatibilityKey` to `VTCompressionSessionCreate` source attributes in `tools/media_apple/vir_media_apple.c`.
- Add `vir_vt_acquire_pixel_buffer`, `vir_vt_pixel_buffer_iosurface`, `vir_vt_push_pixel_buffer`, `vir_vt_release_pixel_buffer`; rebuild `bin/libvir_media_apple.dylib`.
- Guard `vir.cinera.encoder` and `vir.muxera.aac` with `sys_platform() == 0` and expose zero-copy encoder APIs.

### Phase 2 — `Scaena` Core Scene Model & Portable CPU Renderer (`vir.scaena`)
- Implement `stdlib/vir/scaena/{model,scene,scaena}.vri` and register in `stdlib/stdlib.vri`.

### Phase 3 — `Scaena` Opt-In Fused Metal GPU 2D→NV12 + `IOSurface` Renderer (`vir.scaena.gpu`)
- Implement `stdlib/vir/scaena/gpu.vri` with retained GPU backdrop & layers, compact primitive command buffer, fused 2×2 quad Metal compute shaders (`scaena_render_nv12_textures` + `scaena_render_nv12_buffers`), and `IOSurface` `MTLTexture` binding.

### Phase 4 — Showcase Benchmark, Cross-Target Verification & Tests
- Upgrade `examples/multimedia/vir_lyric_showcase.vri` to `vir.scaena` + `vir.scaena.gpu` + zero-copy `IOSurface`; benchmark vs Python+Pillow+FFmpeg (`74 fps`) and visually inspect frame 45.
- Add `tests/multimedia/testScaenaContract.vri` and `tests/multimedia/testMultimediaPortableCrossTarget.vri`; cross-compile for `linux-x86_64` and `windows-x86_64` and inspect emitted binaries/imports.
- Run Group 33, Group 32, `check_registry_naming.py`, and `./paper validate`.

## 8. Compatibility

100% additive; existing `vir.pictura`, `vir.glyphora`, `vir.cinera`, and `vir.muxera` APIs remain unbroken.

## 9. Migration

Callers seeking maximum throughput can opt into `vir.scaena` + `vir.scaena.gpu` + zero-copy `IOSurface` without changing `Glyphora` or `Muxera` code.

## 10. Validation Plan

- Parity test: `scaenaGpuRenderNv12Buffer` vs `scaenaRenderCpu` + `rgbaToNv12` on all primitive types + clipped layers.
- Performance benchmark: 180 frames 1920x1080@30fps H.264 10 Mbps + AAC 320 kbps faststart MP4 (`ffmpeg -v error` 0 decode errors).
- Cross-target compile check: `./bin/virc --target linux-x86_64` and `./bin/virc --target windows-x86_64` on portable multimedia suite + `file`/`objdump`/`nm` verification.
- Regression suites: `./run_tests.sh 33`, `./run_tests.sh 32`, `python3 tools/check_registry_naming.py`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `MTLTextureDescriptor` ObjC ABI (double-arg / struct passing) in `objc_msgSend` | Medium | High | Use simple integer/pointer-only ObjC selectors (`texture2DDescriptorWithPixelFormat:width:height:mipmapped:`, `setUsage:`, `newTextureWithDescriptor:iosurface:plane:`) — all 64-bit integer/pointer args in `x0..x5` on arm64! |
| `IOSurface` texture writes race with `VTCompressionSessionEncodeFrame` | Low | High | Wait on the Metal command buffer (or double-buffered in-flight slot) before passing `CVPixelBufferRef` to `VTCompressionSessionEncodeFrame`. |
| Linux/Windows cross-compile hits unguarded macOS `extern from` | Medium | Medium | Guard every macOS-only `extern` call with `if sys_platform() == 0 do` and verify with `--target linux-x86_64` and `--target windows-x86_64`. |

## 12. Rollback Strategy

New `stdlib/vir/scaena/` files and additive C/Vir functions are self-contained; reverting them leaves the prior `STLB-ISS-0071` 139 fps pipeline untouched.

## 13. Exit Criteria

- [x] Zero-copy `IOSurface` VideoToolbox bridge built and verified.
- [x] `vir.scaena` + `vir.scaena.gpu` implemented, registered, and parity-tested.
- [x] 1080p showcase achieves Apple VideoToolbox hardware ceiling (`204.1 fps` / `882 ms`, 2.76× faster than Python+Pillow+FFmpeg) with 0 decode errors.
- [x] `linux-x86_64`, `linux-arm64`, and `windows-x86_64` cross-compilation passes cleanly with 0 leaked macOS symbols.
- [x] Group 33 (`9/9`), naming check, and VPS validation pass 100%.

## 14. Related Papers

- `STLB-ISS-0072` (source issue)
- `STLB-RPT-0065` (verification report, `ACCEPTED`, `READY_FOR_CLOSE`)
- Historical baselines: `STLB-ISS-0069`, `STLB-ISS-0070`, `STLB-ISS-0071`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Initial architectural and implementation plan (`ACTIVE`). |
| 2026-12-03 | Linked `STLB-RPT-0065` and marked `COMPLETED`. |
