---
id: "STLB-PLN-0060"
type: "PLAN"
domain: "STLB"
title: "Implement Cinera native H.264/HEVC codec engine and Muxera AAC/MP4 zero-FFmpeg pipeline"
status: "COMPLETED"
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
    - "STLB-PLN-0059"
  reports:
    - "STLB-RPT-0063"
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

# STLB-PLN-0060 — Implement Cinera native H.264/HEVC codec engine and Muxera AAC/MP4 zero-FFmpeg pipeline

## 1. Objective

Design and implement the zero-FFmpeg video encoding, AAC audio encoding, and ISO-BMFF MP4 container muxing stack in the **Vir Multimedia Suite** to resolve `STLB-ISS-0070`:
- **Cinera** (`vir.cinera` + opt-in `vir.cinera.gpu`): deterministic BT.709/BT.601 `RGBA -> NV12 / YUV420p` color conversion (CPU + opt-in Metal GPU) and streaming hardware-accelerated H.264 / HEVC video encoding (macOS Apple Silicon VideoToolbox native provider under `VIR-SPC-0007`).
- **Muxera** (`vir.muxera.aac` + `vir.muxera.mp4`): native streaming AAC-LC audio encoding (macOS AudioToolbox provider, 48 kHz / up to 320 kbps + `AudioSpecificConfig`) and a 100% pure-Vir ISO-BMFF MP4 container muxer with synchronized A/V timestamps and `faststart` (`moov` before `mdat`).

Combined with `STLB-PLN-0059` (**Pictura** + **Glyphora**), this enables Vir programs to render and write production 1080p/4K H.264/HEVC + AAC `.mp4` files with zero runtime `ffmpeg` dependency.

## 2. Source Issues

- `STLB-ISS-0070` — Cinera and Muxera need zero-FFmpeg native video encoding (H.264/HEVC), AAC audio encoding, and MP4/ISO-BMFF container muxing.

## 3. Scope

### In Scope

- New `stdlib/vir/cinera/` package registered in `stdlib/stdlib.vri`:
  - `cinera.vri` (public facade)
  - `model.vri` (`VideoCodec`, `PixelLayout`, `ColorMatrix`, `VideoEncodeConfig`, `EncodedVideoPacket`, `VideoCodecConfig`)
  - `color.vri` (pure-Vir deterministic CPU `rgbaToNv12`, `rgbaToYuv420p` for BT.709 limited/full and BT.601)
  - `gpu.vri` (opt-in Metal GPU `RGBA -> NV12 / YUV420p` compute kernels with `<= 1` LSB parity)
  - `encoder.vri` (streaming H.264/HEVC encoder API + fail-closed capability probing)
  - `apple.vri` (opt-in macOS VideoToolbox provider via `dlopen` runtime bridge under `VIR-SPC-0007`)
- Extensions to `stdlib/vir/muxera/` registered in `stdlib/stdlib.vri`:
  - `aac.vri` (streaming PCM -> AAC-LC encoder API, ISO 14496-3 `AudioSpecificConfig`, opt-in macOS AudioToolbox provider)
  - `mp4.vri` (100% pure-Vir ISO-BMFF MP4 muxer: `ftyp`, `moov`, `mvhd`, `trak`, `avc1`/`avcC`, `hvc1`/`hvcC`, `mp4a`/`esds`, `stts`/`ctts`/`stss`/`stsc`/`stsz`/`stco`/`co64`, `mdat`, `faststart`)
- Optional lightweight macOS native media provider shim (`runtime/media_apple` or `tools/media_apple` building `libvir_media_apple.dylib`, loaded lazily via `dlopen`) to bridge C-ABI callbacks from Apple `VideoToolbox` / `AudioToolbox` safely without exposing Vir's arena-register calling convention to OS worker threads.
- Conformance, synthetic A/V muxing, and independent `ffprobe`/`ffmpeg` decode-oracle test suites registered in `run_tests.sh`.

### Out of Scope

- 2D image decoding/FX and typography — handled in `STLB-PLN-0059` (**Pictura** + **Glyphora**).
- **Scaena** (`vir.scaena` scene/timeline composition) — deferred.
- MP4/H.264/HEVC/AAC decoding & demuxing, live RTMP/HLS/WebRTC streaming, Linux/Windows hardware providers (VA-API/NVENC/MediaFoundation), and pure-software x264-class H.264 encoding.
- Breaking changes to existing `vir.muxera` audio APIs (WAV, FLAC, OggFLAC, filters, dynamics, resampler, `muxera.parallel`).

## 4. Current Architecture

Audited codebase state (`2026-12-03`):
- `stdlib/vir/muxera/`: 13 audio-only `.vri` files (`muxera.vri`, `model.vri`, `codec.vri`, `container.vri`, `resample.vri`, `pipeline.vri`, `filter.vri`, `dynamics.vri`, `flacbit.vri`, `flac.vri`, `ogg.vri`, `fileio.vri`, `parallel.vri`) verified 100% in `run_tests.sh` Group 32 (`20/20 PASS`).
- `stdlib/vir/cinera/`: does not exist; zero collisions in `stdlib/` or `papers/`.
- `stdlib/vir/gpu/metal.vri` and `stdlib/vir/ffi/ffi.vri`:
  - Vir supports direct `extern from "/System/Library/Frameworks/..."` and runtime `dlopen`/`dlsym` (`stdlib/vir/ffi/ffi.vri`, `stdlib/vir/gpu/vulkan.vri`).
- `stdlib/vir/thread/thread.vri`:
  - Confirmed Vir functions use a dedicated thread-local arena register (`native_thread_trampoline()` initializes the worker arena before jumping into Vir code). Consequently, foreign OS threads (such as Apple VideoToolbox's internal encoder thread) **must not** invoke a raw Vir function pointer directly as a C callback without an ABI boundary trampoline.

## 5. Proposed Architecture

```text
  Pictura RGBA Frame ──► Cinera Color (CPU or cinera.gpu Metal) ──► NV12 / YUV420p
                                                                          │
                                                                          ▼
                                                             Cinera Video Encoder
                                                     (macOS VideoToolbox H.264 / HEVC)
                                                          │ (AVCC/HVCC packets +
                                                          │  SPS/PPS/VPS + PTS/DTS)
                                                          ▼
  PCM Audio (f32) ──► Muxera AAC (AudioToolbox) ──► Muxera MP4 (Pure-Vir ISO-BMFF)
                      (raw AAC frames + esds)             │
                                                          ▼
                                             Standard .mp4 (faststart, A/V synced)
                                                 [Zero runtime ffmpeg]
```

- **Strict separation of concerns (`VIR-SPC-0007`):**
  - `vir.cinera.color` and `vir.muxera.mp4` are **100% pure Vir** with zero OS framework dependencies; they run identically on every target OS and can be unit-tested on synthetic elementary streams everywhere.
  - `vir.cinera.gpu` is strictly opt-in (`vir.gpu.metal`).
  - Hardware encoding (`vir.cinera.apple` and `vir.muxera.aac` Apple provider) loads the optional macOS media provider lazily via `dlopen`, failing closed with structured `Result.Failure` when unavailable. Non-media Vir programs incur zero link or startup cost.

## 6. Design Decisions

### Decision 1 — Pure-Vir ISO-BMFF MP4 Muxer (`vir.muxera.mp4`) vs OS-Only `AVAssetWriter`

**Decision:** Implement a 100% pure-Vir ISO-BMFF MP4 container writer inside `stdlib/vir/muxera/mp4.vri` consuming elementary H.264 (`avc1`/`avcC`) or HEVC (`hvc1`/`hvcC`) packets from `Cinera` and raw AAC-LC packets (`mp4a`/`esds`) from `Muxera`.

**Rationale:** Keeps container muxing portable, deterministic, auditable, and testable on any platform; allows clean `faststart` (`moov` before `mdat`) layout and exact `stts`/`ctts`/`stss`/`co64` control; naturally aligns with `Muxera`'s container role alongside `WAV` and `Ogg`.

**Alternatives considered:** Delegating the entire encode+mux pipeline to Apple `AVAssetWriter` (`AVFoundation`).

**Trade-offs:** Writing `stbl` sample tables and `esds`/`avcC`/`hvcC` boxes requires strict byte-level conformance testing, mitigated by validating every generated `.mp4` against `ffprobe` and `ffmpeg -v error -i out.mp4 -f null -` in tests.

### Decision 2 — Safe C-ABI Callback Boundary for Apple `VideoToolbox` & `AudioToolbox`

**Decision:** Wrap macOS `VTCompressionSession` (H.264/HEVC) and `AudioConverter` (PCM -> AAC-LC) in a minimal, self-contained, opt-in macOS dynamic provider (`libvir_media_apple.dylib`, ~200 LOC of C linking only Apple system frameworks `VideoToolbox`, `CoreMedia`, `CoreVideo`, `CoreFoundation`, `AudioToolbox`) exposing a **synchronous, callback-free pull C ABI** (`vir_vt_*` and `vir_aac_*`) loaded lazily via `dlopen` (`vir.ffi`).

**Rationale:** Audited `stdlib/vir/thread/thread.vri` confirms Vir functions expect an initialized Vir arena register; Apple's `VTCompressionSession` invokes its output callback from internal GCD/encoder threads that lack Vir's arena state. A minimal synchronous queue bridge eliminates ABI/thread-safety hazards completely, extracts exact `avcC`/`hvcC` parameter sets and AVCC length-prefixed NALUs cleanly from `CMSampleBufferRef`, and keeps `virc` and non-media binaries completely untouched (`VIR-SPC-0007`).

**Alternatives considered:**
1. Calling `VTCompressionSessionCreate` directly from Vir with a raw Vir function pointer callback — **unsafe** due to missing Vir arena register on foreign VideoToolbox threads.
2. Adding compiler-level `@c_abi` callback trampolines in `virc` — requires a `VIRC` compiler spec/issue outside `STLB` scope.
3. Spawning `ffmpeg` subprocess — explicitly violates the zero-FFmpeg objective of `STLB-ISS-0070`.

**Trade-offs:** Requires compiling/bundling `libvir_media_apple.dylib` on macOS hosts (built cleanly by `clang -shared` using built-in macOS SDK frameworks, zero third-party deps), with automatic search paths and clean fail-closed `Result.Failure` when absent.

### Decision 3 — AVCC/HVCC Length-Prefixed Packet Contract & Non-B-Frame Default

**Decision:** Configure `VTCompressionSession` with `kVTCompressionPropertyKey_AllowFrameReordering = false` by default (optional opt-in for B-frames with `ctts` box emission) and emit ISO-BMFF native 4-byte length-prefixed NALUs (`AVCC`/`HVCC`) directly from `CMSampleBuffer` along with extracted `avcC`/`hvcC` decoder configuration records.

**Rationale:** VideoToolbox natively emits 4-byte length-prefixed AVCC/HVCC payloads (the exact format MP4 `mdat` requires), eliminating Annex-B start-code scanning/re-framing overhead. Disabling frame reordering by default yields `PTS == DTS` with lower latency and deterministic seeking while still supporting `ctts` when B-frames are explicitly enabled.

**Alternatives considered:** Converting VideoToolbox output to Annex-B and re-parsing back into AVCC inside `muxera.mp4`.

**Trade-offs:** Slight bitrate efficiency difference (~5–10%) without B-frames at very low bitrates, negligible at 8+ Mbps 1080p production bitrates and opt-in configurable via `VideoEncodeConfig.allowBFrames`.

### Decision 4 — Deterministic BT.709 Integer Color Conversion + Opt-in Metal GPU (`vir.cinera.gpu`)

**Decision:** Implement exact BT.709 limited-range (`Y in [16, 235]`, `Cb/Cr in [16, 240]`) and full-range (`[0, 255]`) `RGBA -> NV12` and `RGBA -> YUV420p` in `cinera.color` (CPU) and mirror the exact formula in `cinera.gpu` (Metal compute shader writing directly to contiguous Y + interleaved UV buffers).

**Rationale:** `NV12` (`kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange`) is Apple Media Engine's native hardware input format, avoiding an extra CPU/GPU pixel-format conversion inside VideoToolbox. BT.709 matches HD/1080p/4K standards (`colr` nclx atom `1/1/1` in MP4).

**Alternatives considered:** Sending `BGRA` directly to VideoToolbox and letting CoreVideo convert internally.

**Trade-offs:** Having explicit `rgbaToNv12` + `cinera.gpu` gives deterministic color fidelity, explicit BT.709 tagging, and reusable YUV420p/NV12 primitives for future codecs.

## 7. Implementation Plan

### Phase 1 — `Cinera` Model & Deterministic Color Conversion (CPU + Opt-in Metal GPU)
- **files/modules:** `stdlib/vir/cinera/model.vri`, `stdlib/vir/cinera/color.vri`, `stdlib/vir/cinera/gpu.vri`, `stdlib/vir/cinera/cinera.vri`, `stdlib/stdlib.vri`
- **changes:**
  - Define video codec enums, pixel layouts (`Rgba8`, `Nv12`, `Yuv420p`), color matrices (`Bt709Limited`, `Bt709Full`, `Bt601Limited`), `VideoEncodeConfig`, `EncodedVideoPacket`, `VideoCodecConfig`.
  - Implement CPU `rgbaToNv12` / `rgbaToYuv420p` and opt-in Metal compute shader `cineraGpuRgbaToNv12` / `cineraGpuRgbaToYuv420p`.
- **dependencies:** `vir.gpu.metal`, `vir.result`.
- **expected result:** CPU color conversion matches ITU-R BT.709 reference equations for pure colors (black, white, red, green, blue, gray ramps); Metal GPU matches CPU within `<= 1` LSB.

### Phase 2 — Pure-Vir ISO-BMFF MP4 Container Muxer (`vir.muxera.mp4`)
- **files/modules:** `stdlib/vir/muxera/mp4.vri`, `stdlib/vir/muxera/muxera.vri`, `stdlib/stdlib.vri`
- **changes:**
  - Implement big-endian ISO-BMFF box writer (`ftyp`, `free`, `mdat`, `moov`, `mvhd`, `trak`, `tkhd`, `mdia`, `mdhd`, `hdlr`, `minf`, `vmhd`, `smhd`, `dinf`/`dref`, `stbl`, `stsd` with `avc1`/`avcC`, `hvc1`/`hvcC`, `colr` nclx, `mp4a`/`esds`, `stts`, `ctts`, `stss`, `stsc`, `stsz`, `stco`/`co64`).
  - Support `faststart` (`moov` written before `mdat` with exact patched chunk offsets) and 64-bit `co64` automatic promotion for files `> 4 GiB`.
- **dependencies:** `vir.muxera.model`, `vir.muxera.fileio`.
- **expected result:** Synthetic H.264/AAC elementary streams mux into a valid `.mp4` with clean `ftyp`/`moov`/`mdat` structure and zero `ffprobe` errors.

### Phase 3 — Opt-in macOS Hardware Provider Bridge (`VideoToolbox` + `AudioToolbox`)
- **files/modules:** `tools/media_apple/vir_media_apple.c` (plus build target/script producing `bin/libvir_media_apple.dylib` on macOS), `stdlib/vir/cinera/apple.vri`, `stdlib/vir/cinera/encoder.vri`, `stdlib/vir/muxera/aac.vri`
- **changes:**
  - Build minimal synchronous C bridge wrapping `VTCompressionSession` (H.264 + HEVC, NV12 `CVPixelBufferPool`, `avcC`/`hvcC` extraction, bitrate/GOP/BT.709 properties, packet queue) and `AudioConverter` (f32 stereo/mono PCM -> AAC-LC 44.1/48 kHz up to 320 kbps, `AudioSpecificConfig` extraction).
  - Bind via lazy `dlopen` (`vir.ffi`) in `cinera.apple` and `muxera.aac`; expose clean `Result`-based Vir APIs with fail-closed `isVideoEncoderAvailable()` / `isAacEncoderAvailable()`.
- **dependencies:** Phase 1 (`cinera.model`, `cinera.color`), Phase 2 (`muxera.mp4`), `vir.ffi`.
- **expected result:** Encodes streaming 1920x1080 NV12 frames to H.264/HEVC and 48 kHz stereo PCM to 320 kbps AAC-LC in-process with zero `ffmpeg` subprocess calls.

### Phase 4 — End-to-End Zero-FFmpeg MP4 Pipeline, Oracle Verification & Regression Suite
- **files/modules:** `tests/multimedia/testCineraColorContract.vri`, `tests/multimedia/testMuxeraMp4Contract.vri`, `tests/multimedia/testZeroFfmpegVideoPipeline.vri`, `run_tests.sh`
- **changes:**
  - Write contract tests for CPU/GPU color conversion parity, pure-Vir MP4 box structure (`faststart`, `avcC`, `esds`, `stts`/`stss`/`stco`), and end-to-end 60-frame 1920x1080 @ 30fps H.264 + 48 kHz 320 kbps AAC `.mp4` generation (plus HEVC test).
  - Verify generated `.mp4` files with independent external test oracle (`ffprobe` stream inspection + `ffmpeg -v error -i out.mp4 -f null -` asserting 0 errors, exact codec/resolution/fps/sample-rate, and A/V duration sync within 1 frame).
  - Verify fail-closed behavior when provider library is absent/disabled and zero regressions in `run_tests.sh` Group 32 (`muxera`/`audio`/`resona`/`flexion`).
- **dependencies:** Phases 1–3.
- **expected result:** 100% pass rate in `run_tests.sh`, `tools/check_registry_naming.py` PASS, verified playable `.mp4` produced with zero runtime `ffmpeg`.

## 8. Compatibility

- **Source compatibility:** Fully additive; zero modifications to existing `vir.muxera` audio function signatures or behaviors.
- **ABI / Runtime (`VIR-SPC-0007`):** No new mandatory dynamic library dependencies for `virc` or normal Vir executables; `libvir_media_apple.dylib` is loaded lazily via `dlopen` only when a program calls hardware video/AAC encoding on macOS.
- **Serialized formats:** Conforms to ISO/IEC 14496-12 (ISO-BMFF), ISO/IEC 14496-15 (`avc1`/`avcC`, `hvc1`/`hvcC`), ISO/IEC 14496-14 (`mp4a`/`esds`), and ITU-R BT.709 color signaling (`colr` nclx).
- **Public API:** Strictly compliant with `VIR-SPC-0020` (`camelCase` / `PascalCase`).

## 9. Migration

No migration required. Existing `vir.muxera` audio pipelines continue unchanged; new video applications import `vir.cinera` and `vir.muxera`.

## 10. Validation Plan

- **Unit tests:** BT.709/BT.601 color matrix math on known RGB vectors; `AudioSpecificConfig` bitpacking (`44100`/`48000` Hz, mono/stereo); ISO-BMFF box length/header/offset math including `faststart` offset patching and `co64` threshold logic.
- **GPU parity tests:** Compare `cinera.color` (CPU) vs `cinera.gpu` (Metal) on 1920x1080 RGBA gradients and natural images (`maxAbsDiff <= 1`).
- **Integration & Independent Oracle tests:** Render & mux 2.0 s of 1920x1080 @ 30fps H.264 + 48 kHz stereo 320 kbps AAC (and HEVC variant) purely in Vir, then run `ffprobe` and `ffmpeg -v error -i out.mp4 -f null -` (test oracle only) to verify zero bitstream errors, valid `moov`-first `faststart`, exact dimensions/fps/codecs, and A/V sync within `<= 1/30 s`.
- **Negative / Fail-closed tests:** Invalid dimensions (odd width/height for 4:2:0), zero bitrate, unsupported codec/host path -> deterministic `Result.Failure` without crash.
- **Regression & Naming gates:** `./run_tests.sh 32` + new multimedia group + `python3 tools/check_registry_naming.py`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `avcC` / `hvcC` extradata or `esds` descriptor byte layout mismatch causes QuickTime / Safari / FFmpeg decode failure | Medium | High | Extract `avcC`/`hvcC` directly from `CMFormatDescription` extensions (`SampleDescriptionExtensionAtoms`) and validate every output file with both `ffprobe`/`ffmpeg` and macOS QuickTime/AVFoundation metadata checks. |
| A/V timestamp drift between 30 fps video (`timescale 30000` / `90000`) and 48 kHz AAC (`1024 samples/frame`) | Medium | High | Use exact integer rational timescales (`videoTimescale = 90000`, `audioTimescale = sampleRate`) and emit exact per-sample `stts` durations; assert A/V duration delta `<= 1 frame` in tests. |
| Memory spike on long videos if `mdat` + all frames are buffered in RAM for `faststart` | Medium | Medium | Stream compressed packets directly to a temporary `mdat` file (or reserve/two-pass copy `ftyp` + `moov` + streamed `mdat`) so peak RAM stays proportional to sample-table metadata, not total video size. |
| `libvir_media_apple.dylib` lookup path fragility across dev workspace vs installed binaries | Medium | Low | Resolve via ordered search (`VIR_MEDIA_LIB` env override -> executable sibling `bin/` -> repo `bin/` -> system lib path) and fail closed with a clear diagnostic error if missing. |

## 12. Rollback Strategy

All additions live in `stdlib/vir/cinera/`, two new files in `stdlib/vir/muxera/` (`aac.vri`, `mp4.vri`), optional `tools/media_apple/`, additive `stdlib/stdlib.vri` lines, and new test files. Removing these additive artifacts restores the exact pre-change state with zero effect on existing audio/compiler functionality.

## 13. Exit Criteria

- [x] `vir.cinera`, `vir.cinera.gpu`, `vir.muxera.aac`, and `vir.muxera.mp4` implemented and registered in `stdlib/stdlib.vri`;
- [x] Optional macOS `VideoToolbox` + `AudioToolbox` dynamic bridge built and lazily loaded under `VIR-SPC-0007`;
- [x] End-to-end zero-FFmpeg 1080p H.264/HEVC + AAC `.mp4` tests pass independent `ffprobe` / `ffmpeg -v error` decode verification;
- [x] `python3 tools/check_registry_naming.py` and `run_tests.sh` (including Group 32 and Group 33) pass 100%;
- [x] Verification `STLB-RPT` report generated and accepted (`STLB-RPT-0063`);
- [x] `STLB-ISS-0070` moved through `VERIFYING` -> `RESOLVED` -> `CLOSED`.

## 14. Related Papers

- `STLB-ISS-0070` — Source issue (Cinera & Muxera).
- `STLB-ISS-0069` — Companion issue (Pictura & Glyphora).
- `STLB-PLN-0059` — Companion plan (Pictura & Glyphora implementation).
- `STLB-RPT-0063` — Verification report (`ACCEPTED`, `PASS`).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Initial architectural and phased implementation plan for **Cinera** (`vir.cinera`) and **Muxera** (`vir.muxera.aac`, `vir.muxera.mp4`) zero-FFmpeg pipeline. |
| 2026-12-03 | Linked STLB-RPT-0063 |
| 2026-12-03 | Marked `COMPLETED` following accepted verification report `STLB-RPT-0063`. |
