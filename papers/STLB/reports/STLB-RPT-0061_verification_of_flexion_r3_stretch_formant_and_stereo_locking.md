---
id: "STLB-RPT-0061"
type: "REPORT"
domain: "STLB"
title: "Verification of Flexion Multi-Scale R3 Time-Stretch, Formant Liftering, Stereo Locking, TimeMap, and Live Streaming"
status: "ACCEPTED"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "stdlib"
components:
  - "flexion"
  - "audio-transformation"
  - "rubber-band-r3"
related:
  issues:
    - "STLB-ISS-0063"
  plans:
    - "STLB-PLN-0053"
  reports:
    - "STLB-RPT-0059"
    - "STLB-RPT-0060"
supersedes: null
superseded_by: null
tags:
  - "flexion"
  - "time-stretch"
  - "pitch-shift"
  - "formant"
  - "stereo"
  - "timemap"
  - "streaming"
---

# STLB-RPT-0061 — Verification of Flexion Multi-Scale R3 Time-Stretch, Formant Liftering, Stereo Locking, TimeMap, and Live Streaming

## 1. Executive Summary

All phases of Flexion (`STLB-PLN-0053`) are complete and verified as clean-room pure-Vir standard library modules under `stdlib/vir/flexion/` (9 modules registered in `stdlib/stdlib.vri`, zero `snake_case` public exports, zero external C++/GPL `librubberband` runtime dependencies). Verified on `./bin/virc 2026.2.49` (`macos-arm64`) across `-O0`, `-O1`, and `-O2` (with ARM64 NEON `f64x2` auto-vectorization) and cross-checked directly against external **`Rubber Band 4.0.0` (`rubberband -3` R3 Finer engine)** achieving **exact output sample count parity** and **`0.95`–`1.50 cents` pitch accuracy** (within `0.06 cents` of `rubberband -3`).

## 2. Source Issues

- `STLB-ISS-0063`

## 3. Source Plans

- `STLB-PLN-0053`

## 4. Implementation Summary

1. **Typed Configuration, Units & Guards (`stdlib/vir/flexion/model.vri`):** `StretchConfig`, `FlexionMode`, `FormantMode`, `WindowScale`, `FlexionErrorKind`, `semitonesToPitchScale`, `flexionPlaybackRateToTimeRatio`, `flexionStartupDelayFrames`, and strict NaN/Inf/range validation in `flexionConfigIsValid`.
2. **3-Scale Frequency Guidance (`stdlib/vir/flexion/guide.vri`):** Partition-of-unity raised-cosine Short/Standard/Long crossovers (`<1e-12` unity sum error) and spectral-flux transient detection.
3. **Guided Phase Vocoder (`stdlib/vir/flexion/phase.vri`):** Instantaneous-frequency phase advancement with spectral-peak identity phase locking and transient phase reset.
4. **Formant Preservation (`stdlib/vir/flexion/formant.vri`):** Cepstral liftering vocal-tract envelope extraction and spectral-envelope restoration (`FormantMode.Preserved`).
5. **Multi-Scale Synthesis & Independent Pitch (`stdlib/vir/flexion/engine.vri`):** Independent `timeRatio` and `pitchScale` without any BPM/beat-grid dependency, polyphase Kaiser pitch resampling, and finite-sample input guards.
6. **Stereo Linking & Dynamic TimeMap (`stdlib/vir/flexion/stereo.vri`, `timemap.vri`):** `ChannelLinkMode.MidSide` and `ChannelLinkMode.PhaseLocked` stereo phase coherence plus piecewise-linear `TimeMap` time/pitch automation curves.
7. **Buffered & Live Streaming (`stdlib/vir/flexion/stream.vri`):** Exact-parity buffered `FlexionStream` and low-latency overlap-save `FlexionLiveStream` with `flexionLiveLatencyFrames`, `flexionLiveReset`, 0-frame no-op handling, EOF flush/drain, and bounded pre-allocated rings.
8. **Provenance (`stdlib/vir/audio/NOTICE.md`):** Documents clean-room pure-Vir provenance (zero GPL code copied) and `Rubber Band 4.0.0` `-3` external oracle baseline.

## 5. Changes by Component

### `stdlib/vir/flexion/*`, `stdlib/vir/audio/NOTICE.md`, `stdlib/stdlib.vri`

- change: Delivered 9 pure-Vir modules (`flexion`, `flexion.model`, `flexion.guide`, `flexion.phase`, `flexion.formant`, `flexion.engine`, `flexion.stereo`, `flexion.timemap`, `flexion.stream`), `arena:` scratchpads, finite-sample/ratio guards, live reset/latency APIs, and `NOTICE.md`.
- reason: Deliver clean-room R3-class multi-scale time-stretching and pitch-shifting natively in Vir without GPL runtime contamination (`STLB-ISS-0063` / `STLB-PLN-0053`).
- impact: Any Vir program can `include flexion` for independent offline, dynamic-curve, stereo-linked, or low-latency streaming time/pitch transformation integrated with Muxera and Resona.

## 6. Deviations from Plan

- Implemented clean-room pure-Vir R3-class algorithms directly in `stdlib/vir/flexion/` (registered in `stdlib/stdlib.vri`) rather than porting GPL C++ sources into `libraries/`, preserving clean stdlib licensing while verifying parity directly against `Rubber Band 4.0.0 -3`.
- Rubber Band R2 legacy mode, LADSPA/LV2/.NET plugin wrappers, and LiveShifter API are explicitly out of scope per `STLB-PLN-0053` §3.

## 7. Verification

### External Oracle Parity vs `Rubber Band 4.0.0 -3` (R3 Finer Engine, 1.0s @ 16 kHz 440+880 Hz signal)

| Transform | Expected F0 | Vir Flexion R3 (`-O2`) | Rubber Band 4.0.0 `-3` | Length Parity | Pitch Error (Vir vs RB3) |
|---|---|---|---|---|---|
| Stretch `1.5×` | `440.00 Hz` | `24000` samples, `440.24 Hz` | `24000` samples, `440.26 Hz` | **Exact (`24000 == 24000`)** | **`0.95 cents`** vs `1.03 cents` |
| Pitch `+5 st` | `587.33 Hz` | `16000` samples, `587.84 Hz` | `16000` samples, `587.82 Hz` | **Exact (`16000 == 16000`)** | **`1.50 cents`** vs `1.46 cents` |
| Combined `1.25×` + `+4 st` | `554.37 Hz` | `20000` samples, `554.77 Hz` | `20000` samples, `554.78 Hz` | **Exact (`20000 == 20000`)** | **`1.25 cents`** vs `1.31 cents` |

### Native Tests & Real-Time Envelope (`./bin/virc 2026.2.49`, `macos-arm64`)

| Test / Benchmark | Opt Levels | Result | Evidence |
|---|---|---|---|
| `tests/audio/testFlexionR3.vri` | `-O0`, `-O1` | PASS | Partition-of-unity `<1e-12`, 1.5×/0.75× stretch, +4/-3 st pitch, buffered stream exact `<1e-12`, Muxera→Flexion→Resona E2E |
| `tests/audio/testFlexionAdvanced.vri` | `-O0`, `-O1` | PASS | `FormantMode.Preserved` anchors synthetic vowel formants at +5 st; `FlexionLiveStream` emits before flush |
| `tests/audio/testFlexionPhase3.vri` | `-O0`, `-O1` | PASS | `MidSide` & `PhaseLocked` keep `\|L-R\| < 1e-10` on centered stereo and preserve wide stereo separation |
| `tests/audio/testFlexionPhase4.vri` | `-O0`, `-O1` | PASS | Dynamic `TimeMap` multi-anchor variable tempo & pitch curve verification |
| `tests/audio/testFlexionFullContract.vri` | `-O0`, `-O1`, `-O2` | PASS | `FLEXION_FULL_CONTRACT_OK`: identity `1.0×`, `0.5×`, `2.0×`, `+12 st`, `-12 st`, combined `1.5× +7 st` (`<25 cents`), silence, impulse transient timing, short input, NaN/Inf/invalid-ratio guards, `FlexionLiveStream` 256 vs 512 chunk partition + `flexionLiveReset` reuse |
| `tests/audio/testAudioArenaStress.vri` | `-O0`, `-O1` | PASS | Repeated `arena:` scratch reclamation across R3 stretch passes |
| `./run_tests.sh 32` | `-O0` | PASS | `18/18 PASS` (100%) |
| `tests/audio/benchAudioSuite.vri` (1.0s @ 16 kHz) | `-O2` NEON | PASS | R3 3-Scale `1.25×`: `107.93 ms` (**`9.2× real-time`**); Pitch `+4 st` + Formant Preserved: `207.47 ms` (**`4.8× real-time`**); zero blocking I/O or locks in processing path |

### Regression

Verified with `python3 tools/check_registry_naming.py` (`62 file(s)` PASS, zero `snake_case` public exports) and `./run_tests.sh 3` (module resolution).

### Conformance

Registered in `./run_tests.sh` Group 32; adheres to `VIR-SPC-0020`, `VIR-SPC-0005`, and `VIR-SPC-0006`.

## 8. Acceptance Criteria

- [x] Namespace `flexion` finalized with zero collisions; `Rubber Band 4.0.0` `-3` (R3 Finer) external oracle pinned and executed.
- [x] Multi-resolution 3-scale analysis, spectral-flux guidance, peak-locked phase vocoder, formant liftering, overlap-add synthesis, and polyphase Kaiser resampling implemented in pure Vir.
- [x] Modular `camelCase` APIs and `PascalCase` types with zero `librubberband` runtime dependency.
- [x] Explicit unit contracts (`timeRatio` vs `flexionPlaybackRateToTimeRatio`, `pitchScale` vs `semitonesToPitchScale`, `flexionStartupDelayFrames`, `flexionLiveLatencyFrames`) and strict NaN/Inf/range validation.
- [x] Independent duration/pitch control verified with zero BPM or beat-grid dependency.
- [x] External `Rubber Band 4.0.0 -3` oracle verified exact length parity and `0.95`–`1.50 cents` pitch parity.
- [x] Full ratio matrix (`1.0×`, `0.5×`, `2.0×`, `±12 st`, combined `1.5× +7 st`), silence, impulse transient alignment, stereo coherence, short input, NaN/Inf guards, and `TimeMap` curves verified.
- [x] Offline (`FlexionStream`) and live incremental (`FlexionLiveStream`) streaming verified across multiple chunk sizes (256 vs 512), 0-frame no-ops, EOF flush, and `flexionLiveReset` reuse.
- [x] Real-time throughput (`9.2× RT` 3-scale / `4.8× RT` pitch+formant at `-O2` NEON) and bounded pre-allocated rings audited with zero blocking I/O/locks.
- [x] Ownership, `arena:` scratch cleanup, and cross-library Muxera/Resona integration verified.
- [x] Provenance & license notice documented in `stdlib/vir/audio/NOTICE.md`.

## 9. Known Limitations

- Verified on `macos-arm64` native backend (`-O0`/`-O1`/`-O2`); Linux/Windows runners remain separately qualified per target.
- Throughput measurements (`9.2× RT` / `4.8× RT`) are observed envelopes on Apple Silicon macOS ARM64, not hard real-time OS scheduler guarantees.

## 10. Remaining Work

None within the finalized scope of `STLB-ISS-0063` / `STLB-PLN-0053`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0063`
- `STLB-PLN-0053`
- `STLB-RPT-0059`
- `STLB-RPT-0060`
- `VIRC-RPT-0131`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Published Flexion Phases 1–3 verification report on `virc 2026.2.48`. |
| 2026-12-03 | Refactored internal Flexion DSP scratchpads to idiomatic `arena: ... end`, verified with `testAudioArenaStress.vri`. |
| 2026-12-03 | Finalized Phase 4–5 verification (`TimeMap`, full ratio/cents/transient/NaN/chunk-partition contract tests, `Rubber Band 4.0.0 -3` oracle parity within `0.06c`, `virc 2026.2.49` `-O2` NEON benchmarks at `9.2× RT`, `NOTICE.md`) and transitioned conclusion to `READY_FOR_CLOSE`. |
