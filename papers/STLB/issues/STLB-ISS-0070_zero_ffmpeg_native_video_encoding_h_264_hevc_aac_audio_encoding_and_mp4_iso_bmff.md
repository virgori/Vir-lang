---
id: "STLB-ISS-0070"
type: "ISSUE"
domain: "STLB"
title: "Cinera and Muxera need zero-FFmpeg native video encoding (H.264/HEVC), AAC audio encoding, and MP4/ISO-BMFF container muxing"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-03"
updated: "2026-12-07"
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
    - "STLB-ISS-0069"
  plans:
    - "STLB-PLN-0060"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0063"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "native-vir"
  - "vir-multimedia-suite"
  - "cinera"
  - "muxera"
  - "zero-ffmpeg"
  - "video-encoding"
  - "h264"
  - "hevc"
  - "aac"
  - "mp4"
---

# STLB-ISS-0070 — Cinera and Muxera need zero-FFmpeg native video encoding (H.264/HEVC), AAC audio encoding, and MP4/ISO-BMFF container muxing

## 1. Summary

Vir's multimedia stack currently has audio-only codecs and containers in **Muxera** (`vir.muxera`: WAV, FLAC, OggFLAC, PCM) and has no **Cinera** (`vir.cinera`) video codec engine. Consequently, Vir cannot convert RGBA frames to BT.709 NV12/YUV420p, encode H.264/HEVC video streams, encode AAC audio, or mux synchronized audio+video MP4 (ISO-BMFF) files — forcing applications to spawn an external `ffmpeg` subprocess to produce a playable `.mp4`.

## 2. Context

Under the **Vir Multimedia Suite** architecture (`Pictura` · `Glyphora` · `Scaena` · `Cinera` · `Muxera` · `Resona` · `Flexion`), responsibilities for zero-FFmpeg video output split cleanly along codec vs. container boundaries:

- **Cinera** (`vir.cinera`): Video Codec Engine — BT.709/BT.601 color-space conversion (`RGBA -> NV12 / YUV420p`, CPU + opt-in Metal GPU `cinera.gpu`), streaming hardware-accelerated H.264/HEVC video encoding (macOS VideoToolbox native provider under `VIR-SPC-0007`), and future video codec extensions.
- **Muxera** (`vir.muxera`): Multimedia Containers & Pipelines — retains MP4/ISO-BMFF container muxing (`muxera.mp4`) and AAC audio encoding (`muxera.aac`) alongside its existing WAV, Ogg, FLAC, PCM, DSP filter, dynamics, and resampling modules (`STLB-ISS-0061`, CLOSED).

Pairing **Cinera** + **Muxera** (this issue) with **Pictura** + **Glyphora** (`STLB-ISS-0069`) completes an end-to-end **100% pure-Vir, zero-FFmpeg** video rendering pipeline (e.g., 1920x1080 @ 30fps or 4K H.264/HEVC + 320 kbps AAC `.mp4`).

## 3. Expected Behavior

A pure-Vir application importing `vir.cinera` and `vir.muxera` should be able to encode and write a standards-compliant `.mp4` file with zero runtime dependency on `ffmpeg`:
1. **Cinera (`vir.cinera` & `vir.cinera.gpu`) — Color-Space Conversion (`RGBA -> NV12 / YUV420p`)**:
   - Deterministic BT.709 (and optional BT.601) conversion from 8-bit `RGBA` framebuffers to planar `YUV420p` and bi-planar `NV12` (1080p/4K), with both CPU reference and opt-in Metal GPU acceleration (`VIR-SPC-0007`).
2. **Cinera (`vir.cinera`) — Native Video Encoding (H.264 / HEVC)**:
   - Streaming frame encoder API accepting sequential video frames with explicit timestamps/frame rates (`fps`), target bitrate/quality mode, keyframe interval (GOP), pixel format, and color primaries (`BT.709`).
   - Hardware-accelerated native provider on macOS via Apple VideoToolbox (`VTCompressionSession` or equivalent OS framework bridge under `VIR-SPC-0007`) producing Annex-B / AVCC H.264 (`avc1`) and HEVC (`hvc1`) elementary bitstreams with SPS/PPS/VPS parameter sets.
   - Clean, explicit fail-closed capability probing (`isVideoEncoderAvailable`) and backend abstraction so unsupported platforms report structured errors rather than crashing or invoking external CLIs.
3. **Muxera (`vir.muxera.aac`) — Native AAC Audio Encoding**:
   - Streaming stereo/mono float32/int16 PCM -> AAC-LC encoder (e.g., 44.1/48 kHz, configurable bitrate up to 320 kbps) via native platform AudioToolbox (`AudioConverter`) provider and/or pure-Vir codec backend, emitting standard raw AAC frames + `AudioSpecificConfig` (`esds`).
4. **Muxera (`vir.muxera.mp4`) — Native ISO-BMFF MP4 Container Muxing**:
   - Pure-Vir MP4 writer generating valid `ftyp` (`isom`/`mp42`), `moov` (`mvhd`, video `trak` with `avcC`/`hvcC`, audio `trak` with `mp4a`/`esds`, sample tables `stts`, `ctts`, `stss`, `stsc`, `stsz`, `stco`/`co64`), and `mdat`, supporting `faststart` (`moov` before `mdat`) and exact A/V PTS/DTS synchronization.
   - Independently testable on raw elementary H.264/HEVC + AAC bitstreams produced by `Cinera` and `Muxera`.
5. **Vir Architectural & Memory Discipline**:
   - Public APIs conform strictly to `VIR-SPC-0020` (`camelCase`/`PascalCase`).
   - Vir-side buffers, packets, and container tables use native Vir arenas/ownership (`VIR-SPC-0005`); only OS hardware encoder handles require explicit lifecycle `finish`/`close` semantics.

## 4. Actual Behavior

Inspecting `stdlib/vir/` and `stdlib/stdlib.vri` confirms:
1. `stdlib/vir/cinera/` does not exist yet (`grep` confirms zero collisions across `stdlib/` and `papers/`).
2. `stdlib/vir/muxera/` contains only 13 audio modules: `codec.vri`, `container.vri`, `dynamics.vri`, `fileio.vri`, `filter.vri`, `flac.vri`, `flacbit.vri`, `model.vri`, `muxera.vri`, `ogg.vri`, `parallel.vri`, `pipeline.vri`, `resample.vri`.
3. There is no `RGBA -> NV12/YUV420p` video pixel-format converter.
4. There is no H.264 or HEVC encoder module or VideoToolbox native bridge.
5. There is no AAC audio encoder module (`muxera.aac`) or AudioToolbox bridge.
6. There is no MP4 / ISO-BMFF container muxer (`muxera.mp4`).
7. Consequently, any Vir program producing an `.mp4` video must currently spawn an external `ffmpeg` process via `vir.process`.

## 5. Reproduction

Minimal reproduction of the missing zero-FFmpeg video output surface:
1. Check `stdlib/stdlib.vri`: `cinera.*`, `muxera.aac`, and `muxera.mp4` are absent.
2. Attempt to encode 30 frames of 1920x1080 RGBA plus 1.0 s of 48 kHz stereo PCM into a playable `output.mp4` using only Vir stdlib imports (`vir.cinera`, `vir.muxera`): no native Vir API exists to convert pixels to NV12/YUV420p, compress H.264/HEVC or AAC, or write an MP4 container.

## 6. Evidence

- `CONFIRMED` — `stdlib/stdlib.vri` (`2026-12-03`): registers `muxera.*` (audio-only), `resona.*`, `flexion.*`; zero entries for `cinera.*`, `muxera.aac`, or `muxera.mp4`.
- `CONFIRMED` — Repository-wide search (`2026-12-03`): zero name collisions for `cinera` in `stdlib/` and `papers/`.
- `CONFIRMED` — Directory listing of `stdlib/vir/muxera/` (`2026-12-03`): 13 audio-focused `.vri` files; zero video codec, AAC, YUV conversion, or MP4 container files.
- `CONFIRMED` — Directory listing of `stdlib/vir/gpu/` (`2026-12-03`): `metal.vri` exists and demonstrates Vir's opt-in macOS native framework interop pattern.
- `CONFIRMED` — Reference lyric video workload (`/Users/gengyang/Desktop/Repo/audioMastering/chuyen_do_khong_em_project/kiep_ngheo_ho_31_render_lyric_video.py`): currently relies on `ffmpeg -c:v h264_videotoolbox -b:v 8M -pix_fmt yuv420p` + `aac -b:a 320k` + `-movflags +faststart` to produce the final `.mp4`.

## 7. Scope

### Affected

- `stdlib/vir/cinera/` (new **Cinera** video codec engine: `RGBA -> NV12/YUV420p` color conversion, opt-in `cinera.gpu` Metal converter, streaming H.264/HEVC encoder interface + native macOS VideoToolbox provider).
- `stdlib/vir/muxera/` (extend **Muxera** with `aac.vri` native AAC encoder interface/provider and `mp4.vri` pure-Vir ISO-BMFF MP4 container muxer).
- `stdlib/stdlib.vri` (registration of `cinera.*`, `muxera.aac`, and `muxera.mp4`).
- Native runtime/linker configuration if macOS `VideoToolbox`, `CoreMedia`, `CoreVideo`, and `AudioToolbox` frameworks must be loaded dynamically under `VIR-SPC-0007`.
- `tests/` and `run_tests.sh` (synthetic video+audio encode & mux conformance tests, plus independent `ffprobe`/`ffmpeg` decode verification in test harnesses only).

### Not affected / Unknown

- **Pictura** (JPEG decoding, 2D FX filters, compositing) and **Glyphora** (typography, `.ttc`, kerning, karaoke clip) are tracked separately in `STLB-ISS-0069`.
- **Scaena** (`vir.scaena` scene/timeline composition) is deferred until an independent composition layer is needed.
- Full video decoding/demuxing (MP4/MKV -> RGBA frames), live RTMP/WebRTC streaming, hardware encoders on Linux/Windows (VA-API/NVENC/MediaFoundation), and pure-software x264-class H.264 encoding are out of scope for the initial milestone unless explicitly promoted in a follow-up plan.
- Existing `vir.muxera` audio APIs (WAV, FLAC, OggFLAC, biquad filters, dynamics, resampler, `muxera.parallel`) must remain backward-compatible with zero regressions.

## 8. Impact

- **Suite Consistency:** Separates video codec mechanics (**Cinera**) cleanly from container muxing and audio pipelines (**Muxera**), matching the broader **Vir Multimedia Suite** (`Pictura` · `Glyphora` · `Scaena` · `Cinera` · `Muxera` · `Resona` · `Flexion`).
- **Zero-Dependency Deployment:** Eliminates the need to ship or invoke external `ffmpeg` binaries when generating H.264/HEVC + AAC `.mp4` videos from Vir applications.
- **Performance & Memory Bandwidth:** Eliminates IPC pipe serialization of uncompressed 1920x1080 RGBA frames (`~248 MB/s` at 30fps, `~995 MB/s` at 4K@30fps) between Vir and an external `ffmpeg` process, allowing direct in-process NV12 / `CVPixelBuffer` handoff to Apple Silicon's hardware Media Engine.

## 9. Preliminary Analysis

- `CONFIRMED`: On macOS Apple Silicon, Apple's `VideoToolbox` (`VTCompressionSession`) and `AudioToolbox` (`AudioConverter`) are system frameworks available on every macOS host without third-party dependencies, matching the same hardware encoder that `ffmpeg -c:v h264_videotoolbox` delegates to.
- `CONFIRMED`: ISO-BMFF MP4 muxing (`ftyp`/`moov`/`mdat`) for single-video + single-audio H.264/HEVC + AAC tracks is well-specified and deterministic to implement in pure Vir inside `vir.muxera.mp4` with arena-backed byte buffers (`VIR-SPC-0005`).
- `HYPOTHESIS`: Directly feeding Metal-converted NV12 buffers from `cinera.gpu` into `VideoToolbox` in-process will avoid RGBA-to-pipe copies and run faster than piping raw RGB/RGBA frames from Python/Vir to `ffmpeg`.
- `NOT_VERIFIED`: Whether Vir's runtime/FFI layer should load `VideoToolbox`/`CoreMedia`/`AudioToolbox` via `dlopen` (zero link-flag impact on non-media binaries, matching `VIR-SPC-0007` opt-in separation) or compile-time framework linking; this architectural choice belongs in the subsequent `STLB-PLN`.

## 10. Acceptance Criteria

- [x] `vir.cinera` is registered in `stdlib/stdlib.vri` and provides verified `RGBA -> NV12` and `RGBA -> YUV420p` (BT.709 limited/full range) converters on CPU, plus an opt-in `vir.cinera.gpu` Metal path with `<= 1` LSB channel parity against CPU reference.
- [x] `vir.cinera` natively encodes streaming H.264 (and optionally HEVC) video frames on macOS via hardware VideoToolbox with configurable resolution, framerate, bitrate, and GOP/keyframe interval, with zero `ffmpeg` subprocess calls at runtime.
- [x] `vir.muxera.aac` natively encodes stereo/mono PCM audio to AAC-LC (including 48 kHz @ 320 kbps) with valid `AudioSpecificConfig` and zero `ffmpeg` subprocess calls at runtime.
- [x] `vir.muxera.mp4` implements a pure-Vir ISO-BMFF MP4 muxer writing valid `.mp4` files with synchronized `Cinera` video + `Muxera` AAC tracks, `faststart` (`moov` before `mdat`) support, and clean duration/PTS/DTS timestamps.
- [x] Independent verification via `ffprobe` and `ffmpeg -v error -i out.mp4 -f null -` (used strictly as an external test oracle, never as a runtime dependency) confirms zero decode errors, exact stream codecs (`h264`/`hevc`, `aac`), resolution, framerate, sample rate, and A/V duration sync within 1 frame.
- [x] Non-supported platforms/codecs fail closed with structured `Result` errors without panicking or invoking external binaries.
- [x] All new public symbols conform to `VIR-SPC-0020` (`python3 tools/check_registry_naming.py` passes) and `VIR-SPC-0005` memory management rules, and regression tests are registered in `run_tests.sh` and pass 100% with zero regressions in existing Nhóm 32 audio/muxera tests.

## 11. Related Papers

### Issues

- `STLB-ISS-0069` — Companion issue for **Pictura** (JPEG decoding, GPU 2D FX filters, compositing) and **Glyphora** (typography, `.ttc`, kerning, karaoke clipping).
- Historical baseline (CLOSED): `STLB-ISS-0061` (`vir.muxera` audio codec/container foundation).

### Plans

- `STLB-PLN-0060` — Phased architecture and implementation plan for **Cinera** (`vir.cinera`, `vir.cinera.gpu`) and **Muxera** (`vir.muxera.aac`, `vir.muxera.mp4`) zero-FFmpeg pipeline.

### Reports

- `STLB-RPT-0063` — Verification report (`ACCEPTED`, `PASS`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0070). |
| 2026-12-03 | Initial issue opened for Mức 2 zero-FFmpeg native video encoding (H.264/HEVC), AAC audio encoding, and MP4/ISO-BMFF container muxing. |
| 2026-12-03 | Aligned module architecture and naming to the **Vir Multimedia Suite**: **Cinera** (`vir.cinera`) for video codec & color conversion, keeping MP4/ISO-BMFF (`vir.muxera.mp4`) and AAC (`vir.muxera.aac`) inside **Muxera**. |
| 2026-12-03 | Linked `STLB-PLN-0060` and transitioned issue status to `PLANNED`. |
| 2026-12-03 | Linked STLB-PLN-0060 |
| 2026-12-03 | Linked STLB-RPT-0063 |
| 2026-12-03 | Closed (`CLOSED`) after completing `STLB-PLN-0060` and accepting verification report `STLB-RPT-0063`. |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
