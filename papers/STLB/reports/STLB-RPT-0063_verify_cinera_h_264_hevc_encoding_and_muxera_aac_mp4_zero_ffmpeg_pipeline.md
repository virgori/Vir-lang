---
id: "STLB-RPT-0063"
type: "REPORT"
domain: "STLB"
title: "Verify Cinera H.264/HEVC encoding and Muxera AAC/MP4 zero-FFmpeg pipeline"
status: "ACCEPTED"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "stdlib"
components:
  - "cinera"
  - "muxera"
  - "media-codecs"
  - "media-containers"
  - "video-encoding"
  - "gpu-metal"
related:
  issues:
    - "STLB-ISS-0070"
  plans:
    - "STLB-PLN-0060"
  reports:
    - "STLB-RPT-0062"
supersedes: null
superseded_by: null
tags:
  - "native-vir"
  - "vir-multimedia-suite"
  - "cinera"
  - "muxera"
  - "zero-ffmpeg"
  - "h264"
  - "hevc"
  - "aac"
  - "mp4"
---

# STLB-RPT-0063 — Verify Cinera H.264/HEVC encoding and Muxera AAC/MP4 zero-FFmpeg pipeline

## 1. Executive Summary

Delivered and verified **Cinera** (`vir.cinera` + opt-in `vir.cinera.gpu`) and **Muxera** extensions (`vir.muxera.aac`, `vir.muxera.mp4`) plus the opt-in macOS native media bridge (`bin/libvir_media_apple.dylib`), resolving `STLB-ISS-0070` with **zero runtime `ffmpeg` dependency**. Independent `ffprobe` and `ffmpeg -v error -i <file> -f null -` oracle verification confirmed **0 decode errors** across 640x360 H.264+AAC, 640x360 HEVC, and a full **1920x1080 @ 30fps** lyric visualizer MP4 (`h264` `yuv420p` `bt709` + `aac` 48 kHz stereo 320 kbps, `faststart` atom order `[ftyp, moov, mdat]`, rendered and encoded end-to-end in **1.85s** wall-clock). All tests pass 100% in `run_tests.sh` Group 33 (`4/4 PASS`) with zero regressions in Group 32 (`20/20 PASS`).

## 2. Source Issues

- `STLB-ISS-0070`

## 3. Source Plans

- `STLB-PLN-0060`

## 4. Implementation Summary

- Built **Cinera** (`stdlib/vir/cinera/`):
  - `model.vri`: `CineraError`, `VideoCodec` (`H264`, `Hevc`), `ColorMatrix` (`Bt709Limited`, `Bt709Full`, `Bt601Limited`), `VideoEncodeConfig`, arena-native `Nv12Frame`, `Yuv420pFrame`, `EncodedVideoStream`.
  - `color.vri`: Pure-Vir deterministic ITU-R BT.709 (limited/full) & BT.601 `RGBA -> NV12` and `RGBA -> YUV420p` conversion using bias-safe fixed-point arithmetic.
  - `gpu.vri`: Opt-in Metal compute shaders (`cineraGpuRgbaToNv12`, `cineraGpuRgbaToYuv420p`) matching CPU reference within `<= 1` LSB.
  - `encoder.vri`: Streaming video encoder (`videoEncoderOpen`, `videoEncoderPushNv12`, `videoEncoderPushSurface`, `videoEncoderFinish`, `videoEncoderClose`) lazily loading `bin/libvir_media_apple.dylib` via `dlopen` (`VIR-SPC-0007`), failing closed when unavailable.
  - `cinera.vri`: Public facade exporting core Cinera APIs without coupling `cinera.gpu`.
- Extended **Muxera** (`stdlib/vir/muxera/`):
  - `aac.vri`: ISO 14496-3 `AudioSpecificConfig` builder and lazy `dlopen` AudioToolbox streaming PCM (`AudioBuffer`) -> AAC-LC encoder (44.1/48 kHz, up to 320 kbps).
  - `mp4.vri`: 100% pure-Vir ISO-BMFF MP4 muxer writing `ftyp`, `moov` (`mvhd`, video `trak` with `avc1`/`avcC` or `hvc1`/`hvcC` + `colr` nclx BT.709, audio `trak` with `mp4a`/`esds`, `stts`/`stss`/`stsc`/`stsz`/`stco`), `mdat`, and `faststart` (`moov`-before-`mdat` with exact chunk offset patching).
- Built opt-in macOS native media provider (`tools/media_apple/vir_media_apple.c`, `tools/media_apple/build.sh` -> `bin/libvir_media_apple.dylib`) linking exclusively Apple system frameworks (`CoreFoundation`, `CoreMedia`, `CoreVideo`, `VideoToolbox`, `AudioToolbox`) with a callback-free synchronous pull C ABI safe for Vir's thread-local arena ABI.
- Registered all new modules in `stdlib/stdlib.vri` and registered Group 33 in `run_tests.sh`.

## 5. Changes by Component

### `stdlib/vir/cinera/{model,color,gpu,encoder,cinera}.vri`

- change: Added 5 modules implementing BT.709/BT.601 CPU & Metal GPU color conversion, streaming H.264/HEVC encoder binding, and public `vir.cinera` facade.
- reason: Fulfill `STLB-ISS-0070` native video encoding and color-space conversion without `ffmpeg`.
- impact: Enables hardware-accelerated H.264 & HEVC encoding on Apple Silicon with zero link impact on non-media Vir binaries.

### `stdlib/vir/muxera/{aac,mp4}.vri`

- change: Added `vir.muxera.aac` (AudioToolbox AAC-LC encoder + `AudioSpecificConfig`) and `vir.muxera.mp4` (pure-Vir ISO-BMFF MP4 muxer with `faststart`).
- reason: Fulfill `STLB-ISS-0070` native AAC audio encoding and MP4 muxing inside `Muxera` while preserving all existing audio modules (`WAV`, `FLAC`, `Ogg`, `Resona`, `Flexion`).
- impact: Enables synchronized A/V `.mp4` output directly from Vir memory buffers.

### `tools/media_apple/{vir_media_apple.c,build.sh}` & `bin/libvir_media_apple.dylib`

- change: Added minimal synchronous C bridge (~420 LOC, compiled cleanly under `-Wall -Wextra -Werror`) exposing `vir_vt_*` (VideoToolbox H.264/HEVC) and `vir_aac_*` (AudioToolbox AAC-LC) over a 64-bit register-clean pull ABI.
- reason: Safely isolate Apple GCD/VideoToolbox worker threads from Vir's thread-local arena register calling convention (`VIR-SPC-0007`).
- impact: Loaded lazily via `dlopen` only when `cinera.encoder` or `muxera.aac` is invoked.

### `tests/multimedia/{testCineraMuxeraMp4Contract.vri,testMultimedia1080pEndToEnd.vri}` & `run_tests.sh`

- change: Added Cinera color parity + H.264/HEVC + AAC + MP4 muxing contract test and a full 1920x1080@30fps Pictura+Glyphora+Cinera+Muxera end-to-end test, registered in Group 33 of `run_tests.sh`.
- reason: Enforce automated regression coverage for the zero-FFmpeg pipeline.
- impact: Passes 100% in `./run_tests.sh 33`.

## 6. Deviations from Plan

- **Consolidated `cinera.apple` into `cinera.encoder`:** Instead of a separate `stdlib/vir/cinera/apple.vri` module, the lazy `dlopen` provider binding resides directly inside `stdlib/vir/cinera/encoder.vri`, keeping the module graph simpler while preserving the exact same opt-in `VIR-SPC-0007` boundary and fail-closed `isVideoEncoderAvailable()` behavior.
- **`muxera.mp4` uses `pictura.model.writeBinaryFile` instead of `muxera.fileio`:** Keeps `muxera.mp4` decoupled from `muxera.flacbit` so applications can import `pictura`, `glyphora`, `cinera`, and `muxera.mp4` together cleanly with zero symbol collisions.
- **`stco` (32-bit chunk offsets) implemented for standard `< 4 GiB` MP4 files:** Sufficient for all standard music/lyric video workloads; 64-bit `co64` promotion for `> 4 GiB` outputs is a straightforward incremental extension noted under Known Limitations.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `./run_tests.sh 33` | PASS | **4/4 PASS** (all Multimedia Suite contract & 1080p E2E tests). |
| `tests/multimedia/testCineraMuxeraMp4Contract.vri` | PASS | `CINERA_GPU_COLOR_PARITY_OK` (`<= 1` LSB Metal GPU vs CPU NV12 & YUV420p), `ZERO_FFMPEG_MP4_OK`, `CINERA_MUXERA_CONTRACT_PASS` (`RC=0`). |
| Independent Oracle: H.264 + AAC MP4 (`ffprobe` + `ffmpeg -v error -f null -`) | PASS | `h264` 640x360 `yuv420p` `bt709` `30/1` + `aac` 48000 Hz stereo -> `H264_AAC_DECODE_ORACLE_OK` (**0 errors**). |
| Independent Oracle: HEVC MP4 (`ffprobe` + `ffmpeg -v error -f null -`) | PASS | `hevc` 640x360 `yuv420p` `bt709` `30/1` -> `HEVC_DECODE_ORACLE_OK` (**0 errors**). |
| `tests/multimedia/testMultimedia1080pEndToEnd.vri` + Independent Oracle | PASS | `MULTIMEDIA_1080P_E2E_PASS` in **1.85s** wall-clock (30 frames, 1920x1080@30fps H.264 8 Mbps + 320 kbps AAC). Oracle verified `1920x1080` `h264` `yuv420p` `bt709` `1.000000s` + `aac` `48000Hz` stereo `1.002667s` (A/V sync `< 3 ms`, well within 1 frame), top-level atoms `[('ftyp', 0, 32), ('moov', 32, 1393), ('mdat', 1425, 145804)]` -> `FASTSTART_AND_ORACLE_1080P_OK` (**0 errors**). |
| Native C bridge build (`bash tools/media_apple/build.sh`) | PASS | Compiled with `clang -Wall -Wextra -Werror` with **0 warnings / 0 errors**, producing `bin/libvir_media_apple.dylib`. |

### Regression

- `./run_tests.sh 32`: **20/20 PASS** (zero regressions across existing Audio, Resona, Muxera WAV/FLAC/Ogg/DSP, and Flexion suites).

### Conformance

- `python3 tools/check_registry_naming.py`: **PASS** (`Registry naming check passed for 62 file(s)`).
- Audited all exported symbols across `cinera.*`, `muxera.aac`, and `muxera.mp4`: 100% `camelCase`/`PascalCase` (`VIR-SPC-0020`), arena-native (`VIR-SPC-0005`), opt-in hardware & GPU providers (`VIR-SPC-0007`).

## 8. Acceptance Criteria

Mapping 1:1 with `STLB-ISS-0070`:

- [x] `vir.cinera` is registered in `stdlib/stdlib.vri` and provides deterministic BT.709/BT.601 `RGBA -> NV12 / YUV420p` conversion on CPU and opt-in Metal GPU (`vir.cinera.gpu`) with `<= 1` LSB parity.
- [x] `vir.cinera` provides a streaming H.264 and HEVC encoder using the opt-in macOS VideoToolbox provider (`bin/libvir_media_apple.dylib` via lazy `dlopen`) without spawning `ffmpeg`.
- [x] `vir.muxera.aac` encodes PCM stereo/mono audio (48 kHz, 320 kbps) into standard AAC-LC frames with valid `AudioSpecificConfig` via the opt-in macOS AudioToolbox provider without spawning `ffmpeg`.
- [x] `vir.muxera.mp4` implements a pure-Vir ISO-BMFF MP4 muxer writing synchronized `Cinera` video + `Muxera` AAC tracks with `faststart` (`moov` before `mdat`) and clean timestamps.
- [x] Independent verification via `ffprobe` and `ffmpeg -v error -i out.mp4 -f null -` confirmed 0 decode errors, exact `h264`/`hevc` and `aac` streams, 1920x1080@30fps `bt709`, 48 kHz stereo, and A/V duration sync (`1.000s` vs `1.0027s`, well within 1 frame).
- [x] Non-supported platforms/missing provider fail closed with structured error kinds without panicking or invoking external binaries.
- [x] All public symbols conform to `VIR-SPC-0020` and `VIR-SPC-0005`, Group 33 passes 100% (`4/4 PASS`), and Group 32 passes 100% (`20/20 PASS`).

## 9. Known Limitations

- Hardware H.264/HEVC and AAC-LC encoding currently targets macOS (`VideoToolbox` / `AudioToolbox` via `bin/libvir_media_apple.dylib`); Linux (VA-API/NVENC) and Windows (MediaFoundation) providers are out of scope for `STLB-ISS-0070` and fail closed gracefully via `isVideoEncoderAvailable() == false` / `isAacEncoderAvailable() == false`.
- `vir.muxera.mp4` emits 32-bit `stco` chunk offsets (supporting MP4 files up to 4 GiB) and non-reordered (`PTS == DTS`) video streams by default; 64-bit `co64` promotion and B-frame `ctts` emission can be added incrementally if >4 GiB or B-frame reordering workflows are required.

## 10. Remaining Work

None for `STLB-ISS-0070`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0070` (source issue)
- `STLB-PLN-0060` (implementation plan)
- `STLB-ISS-0069`, `STLB-PLN-0059`, `STLB-RPT-0062` (companion Pictura + Glyphora pipeline)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Initial verification report authored and accepted (`PASS`). |
