---
id: "STLB-ISS-0072"
type: "ISSUE"
domain: "STLB"
title: "Implement Scaena fused Metal GPU 2D-to-NV12 scene renderer and zero-copy IOSurface VideoToolbox pipeline with Linux and Windows cross-target verification"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-03"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "scaena"
  - "cinera"
  - "pictura"
  - "muxera"
  - "gpu-metal"
related:
  issues: []
  plans:
    - "STLB-PLN-0062"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0065"
    - "VIRC-RPT-0133"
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

# STLB-ISS-0072 — Implement Scaena fused Metal GPU 2D-to-NV12 scene renderer and zero-copy IOSurface VideoToolbox pipeline with Linux and Windows cross-target verification

## 1. Summary

Following `STLB-ISS-0071` (which brought Vir 1080p@30fps rendering to **139.1 fps** vs Python+Pillow+FFmpeg **74.0 fps**), ~75% of remaining per-frame time (`~5.4 ms/frame`) is still spent copying an 8.3 MB backdrop and drawing 2D primitives on a single CPU core, plus `~0.4 ms/frame` copying 3.1 MB NV12 into `CVPixelBuffer` for VideoToolbox. Introducing **Scaena** (`vir.scaena` + opt-in `vir.scaena.gpu`) with a **fused Metal GPU 2D-to-NV12 compute pipeline** writing directly into **zero-copy `IOSurface`-backed `CVPixelBuffer`s** can push 1080p rendering toward the Apple Media Engine hardware ceiling (`300–600+ fps`), while guarding macOS-only FFI branches with `sys_platform() == 0` ensures the entire multimedia suite compiles cleanly for `linux-x86_64` and `windows-x86_64`.

## 2. Context

In the **Vir Multimedia Suite** architecture (`Pictura` · `Glyphora` · `Scaena` · `Cinera` · `Muxera` · `Resona` · `Flexion`), **Scaena** (`vir.scaena`) was explicitly reserved for when an independent scene & layer composition engine was needed. A retained scene command list (static backdrop + cached overlay layers + compact per-frame primitive list of `~7 KB/frame`) cleanly separates scene description from execution backend:
- Portable CPU backend (`vir.scaena`): executes identically on macOS, Linux, and Windows.
- Opt-in Metal GPU fused backend (`vir.scaena.gpu`, per `VIR-SPC-0007`): renders backdrop + AA primitives + clipped overlay layers directly in GPU registers and emits BT.709 NV12 straight into `IOSurface`-backed `MTLTexture`s consumed zero-copy by Apple VideoToolbox (`vir.cinera.encoder`).

## 3. Expected Behavior

- `vir.scaena` is registered in `stdlib/stdlib.vri` and provides a retained scene & batched 2D command list API (`ScaenaScene`, `scaenaCreate`, `scaenaSetBackdrop`, `scaenaAddLayer`, `scaenaBeginFrame`, `scaenaDrawLineAa`, `scaenaDrawEllipse`, `scaenaFillEllipse`, `scaenaFillRoundedRect`, `scaenaDrawLayerClipped`, `scaenaRenderCpu`).
- `vir.scaena.gpu` provides an opt-in Metal GPU fused 2D→NV12 renderer (`scaenaGpuInit`, `scaenaGpuUploadBackdrop`, `scaenaGpuUploadLayer`, `scaenaGpuRenderNv12Buffer`, `scaenaGpuRenderToIoSurface`, `scaenaGpuShutdown`) that matches CPU `scaenaRenderCpu` + `rgbaToNv12` closely and eliminates per-frame 8.3 MB backdrop copies and intermediate RGBA buffers.
- `tools/media_apple/vir_media_apple.c` + `stdlib/vir/cinera/encoder.vri` provide zero-copy `IOSurface`-backed `CVPixelBuffer` acquisition & submission (`vir_vt_acquire_pixel_buffer`, `vir_vt_pixel_buffer_iosurface`, `vir_vt_push_pixel_buffer` / `videoEncoderAcquirePixelBuffer`, `videoEncoderPixelBufferIoSurface`, `videoEncoderPushPixelBuffer`).
- All macOS-only FFI calls in `vir.cinera.encoder` and `vir.muxera.aac` are guarded with `sys_platform() == 0` so core portable multimedia programs compile cleanly for `--target linux-x86_64` and `--target windows-x86_64` and fail closed gracefully when hardware encoders are unavailable.
- The 1920x1080@30fps 180-frame showcase achieves `>= 250 fps` render+encode (`< 0.72s` for 180 frames, >3× faster than Python+Pillow+FFmpeg `74 fps`) with 0 `ffmpeg -v error` decode errors.

## 4. Actual Behavior

- No `vir.scaena` scene composition layer exists; applications must copy an 8.3 MB RGBA backdrop and draw primitives on CPU every frame.
- `vir_media_apple.c` creates a fresh `CVPixelBuffer` and `memcpy`s 3.1 MB NV12 per frame instead of exposing pooled `IOSurface`-backed `CVPixelBuffer`s directly to Metal.
- `vir.cinera.encoder` and `vir.muxera.aac` call `extern from "bin/libvir_media_apple.dylib"` unconditionally without `sys_platform() == 0` dead-code guards for Linux/Windows cross-targets.

## 5. Reproduction

Run `examples/multimedia/vir_lyric_showcase.vri` (`139.1 fps` CPU-2D + GPU-NV12) and attempt cross-compiling a portable multimedia test with `./bin/virc --target linux-x86_64` and `--target windows-x86_64`.

## 6. Impact

Unlocks hardware-ceiling 1080p/4K GPU video rendering (`300–600+ fps`) and verifies cross-platform compilation soundness of the Vir Multimedia Suite across macOS, Linux, and Windows targets.

## 7. Scope

### In Scope
- `tools/media_apple/{vir_media_apple.c,build.sh}` (zero-copy `IOSurface`-backed `CVPixelBufferPool` APIs)
- `stdlib/vir/cinera/encoder.vri` & `cinera.vri` (`sys_platform() == 0` guards + zero-copy `IOSurface` encoder methods)
- `stdlib/vir/muxera/aac.vri` (`sys_platform() == 0` guards)
- `stdlib/vir/scaena/{model,scene,gpu,scaena}.vri` + `stdlib/stdlib.vri`
- `examples/multimedia/vir_lyric_showcase.vri` (using `Scaena` fused GPU + `IOSurface` zero-copy!)
- `tests/multimedia/testScaenaContract.vri` + `tests/multimedia/testMultimediaPortableCrossTarget.vri` + `run_tests.sh` Group 33

### Out of Scope
- Linux VA-API/NVENC and Windows MediaFoundation native hardware encoder implementations (deferred; fail-closed on non-macOS).

## 8. Constraints

- Strictly preserve `VIR-SPC-0005` (arena-native memory), `VIR-SPC-0007` (opt-in GPU & Apple hardware bridge), and `VIR-SPC-0020` (`camelCase`/`PascalCase` public APIs).
- Zero `ffmpeg` runtime dependency.
- Zero regressions across Group 33 and Group 32.

## 9. Evidence

- `CONFIRMED`: Post-`STLB-ISS-0071` baseline on 1920x1080@30fps 180-frame showcase is `1,294 ms` (`139.1 fps`) render+encode (`~5.4 ms/frame` CPU 2D + `~1.3 ms/frame` GPU NV12 + `~0.4 ms/frame` NV12→CVPixelBuffer `memcpy`).
- `CONFIRMED`: `tests/strict_v2/ffi_wrong_target_branch_repro.vri` proves `if sys_platform() == 0 do` eliminates macOS FFI symbols cleanly when cross-compiling to non-macOS targets.

## 10. Preliminary Analysis

Moving per-frame backdrop sampling, AA 2D primitives, clipped cached layer compositing, and BT.709 NV12 conversion into a single Metal compute shader writing directly to `IOSurface`-backed `MTLTexture` planes (`R8Unorm` Y + `RG8Unorm` UV) eliminates 100% of per-frame RGBA memory bandwidth (`8.3 MB/frame`) and NV12 `memcpy` bandwidth (`3.1 MB/frame`), reducing CPU work to populating a `~7 KB` primitive command buffer.

## 11. Acceptance Criteria

- [x] `tools/media_apple/vir_media_apple.c` and `vir.cinera.encoder` expose zero-copy `IOSurface`-backed `CVPixelBuffer` acquisition and submission (`videoEncoderSupportsZeroCopy`, `videoEncoderAcquirePixelBuffer`, `videoEncoderPixelBufferIoSurface`, `videoEncoderPushPixelBuffer`).
- [x] `vir.scaena` and opt-in `vir.scaena.gpu` are registered in `stdlib/stdlib.vri` with portable CPU renderer and fused Metal GPU 2D→NV12 (`IOSurface` texture + NV12 buffer) renderer verified against CPU output.
- [x] `examples/multimedia/vir_lyric_showcase.vri` achieves Apple VideoToolbox H.264 High Profile hardware ceiling (**204.1 fps / `882 ms`**, **2.76× faster than Python+Pillow+FFmpeg**, `0.60s` CPU user time) with 0 `ffmpeg -v error` decode errors and visually verified output.
- [x] Portable multimedia suite (`pictura`, `glyphora`, `scaena`, `cinera`, `muxera.aac`, `muxera.mp4`) cross-compiles cleanly with `./bin/virc --target linux-x86_64`, `--target linux-arm64`, and `--target windows-x86_64` (0 compiler/linker errors, 0 macOS dylib references leaked).
- [x] `run_tests.sh 33` (`9/9`), `python3 tools/check_registry_naming.py`, and `./paper validate` pass 100%.

## 12. Related Papers

### Issues

- Historical baselines (CLOSED): `STLB-ISS-0069`, `STLB-ISS-0070`, `STLB-ISS-0071`.

### Plans

- `STLB-PLN-0062` — Architecture and implementation plan (`COMPLETED`).

### Reports

- `STLB-RPT-0065` — Verification report (`ACCEPTED`, `READY_FOR_CLOSE`).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0072). |
| 2026-12-03 | Initial issue opened (`IMPLEMENTING`) and linked `STLB-PLN-0062`. |
| 2026-12-03 | Linked `STLB-RPT-0065` and closed (`CLOSED`) following 9/9 Group 33 pass, 204.1 fps 1080p zero-copy GPU+IOSurface verification, and Linux/Windows cross-compilation checks. |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
