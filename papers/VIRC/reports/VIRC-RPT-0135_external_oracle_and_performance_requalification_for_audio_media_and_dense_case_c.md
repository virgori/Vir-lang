---
id: "VIRC-RPT-0135"
type: "REPORT"
domain: "VIRC"
title: "External oracle and performance requalification for audio media and dense case closures"
status: "ACCEPTED"
created: "2026-12-08"
updated: "2026-12-08"
owners:
  - "compiler"
  - "stdlib"
components:
  - "muxera"
  - "resona"
  - "flexion"
  - "pictura"
  - "glyphora"
  - "cinera"
  - "codegen-arm64"
  - "verification"
related:
  issues:
    - "VIRC-ISS-0136"
  plans:
    - "VIRC-PLN-0116"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "external-oracle"
  - "qualification"
  - "audio"
  - "multimedia"
  - "performance"
  - "closure"
---

# VIRC-RPT-0135 — External oracle and performance requalification for audio media and dense case closures

## 1. Executive Summary

This report completes `VIRC-ISS-0136` and finishes the final open item under `VIRC-PLN-0116` by implementing, registering, and running a maintained, reproducible external-oracle and performance requalification suite (`./run_tests.sh closure-audit external-oracles`, **`5/5 PASS`, `FAIL=0`, `BLOCKED=0`**) on promoted **`virc 2026.2.51`** (`macos-arm64`).

Every one of the six historically closed issues previously annotated `NOT_VERIFIED` in `VIRC-RPT-0133` has been independently re-verified against pinned external reference tools (`FFmpeg 8.0.1`, `ffprobe 8.0.1`, `librosa 1.0.0`, `numpy 2.2.6`, `scipy 1.16.2`, `Rubber Band 4.0.0 -3`, `Pillow 11.3.0`) with controlled warmup/repetitions, resource measurement, and mutation/negative controls:

| Source Issue | Historical Report | Fresh Requalification Gate | Fresh Disposition |
|---|---|---|---|
| `STLB-ISS-0061` (Muxera) | `STLB-RPT-0059` | `external-muxera-ffmpeg` (`FFmpeg 8.0.1` / `ffprobe 8.0.1` / `scipy 1.16.2`) | **`CONFIRMED_CLOSED`** |
| `STLB-ISS-0062` (Resona) | `STLB-RPT-0060` | `external-resona-librosa` (`librosa 1.0.0` / `numpy 2.2.6` / `scipy 1.16.2`) | **`CONFIRMED_CLOSED`** |
| `STLB-ISS-0063` (Flexion) | `STLB-RPT-0061` | `external-flexion-rubberband` (`Rubber Band 4.0.0 -3` / `librosa 1.0.0`) | **`CONFIRMED_CLOSED`** |
| `STLB-ISS-0071` (Pictura/Glyphora/Cinera perf) | `STLB-RPT-0064` | `external-showcase-pillow` (180f 1080p showcase vs `Pillow 11.3.0` + `FFmpeg 8.0.1`) | **`CONFIRMED_CLOSED`** |
| `STLB-ISS-0074` (Native Vir audio/media syntax) | `STLB-RPT-0067` | `external-showcase-pillow` + `external-muxera/resona/flexion` (`204.5 fps` median observed) | **`CONFIRMED_CLOSED`** |
| `VIRC-ISS-0135` (Dense `case` jump-table & ARM64 x26 pruning) | `VIRC-RPT-0132` | `external-case-x26-bench` (`2.23×` at `-O1`, `1.96×` at `-O3`, multi-target + WinARM64 `.xdata`) | **`CONFIRMED_CLOSED`** |

No product defect was reproduced; zero tolerances were weakened.

## 2. Source Issues

- `VIRC-ISS-0136` (requalifying `STLB-ISS-0061`, `STLB-ISS-0062`, `STLB-ISS-0063`, `STLB-ISS-0071`, `STLB-ISS-0074`, `VIRC-ISS-0135`)

## 3. Source Plans

- `VIRC-PLN-0116`

## 4. Implementation Summary

Added five maintained, fail-closed external-oracle suites under `tests/external_oracles/` and registered them in `tests/test_recent_closure_audit.sh` as mode `external-oracles` (invocable via `./run_tests.sh closure-audit external-oracles`), with explicit `PASS` (`0`), `FAIL` (`nonzero`), and missing-tool/hardware `BLOCKED` (`77`) separation:

1. **Muxera vs FFmpeg/ffprobe/SciPy (`STLB-ISS-0061`)**: `tests/external_oracles/oracle_muxera.vri` + `tests/external_oracles/test_muxera_ffmpeg_oracle.sh`.
2. **Resona vs librosa/NumPy/SciPy (`STLB-ISS-0062`)**: `tests/external_oracles/oracle_resona.vri` + `tests/external_oracles/test_resona_librosa_oracle.sh`.
3. **Flexion R3 vs Rubber Band 4.0.0 `-3` (`STLB-ISS-0063`)**: `tests/external_oracles/oracle_flexion.vri` + `tests/external_oracles/test_flexion_rubberband_oracle.sh`.
4. **180-frame 1080p@30fps Showcase vs Python + Pillow + NumPy + FFmpeg (`STLB-ISS-0071` / `STLB-ISS-0074`)**: `tests/external_oracles/test_showcase_pillow_oracle.sh`.
5. **Dense 64-arm `case` vs `if`-chain, ARM64 x26 leaf pruning, & Windows ARM64 `.xdata` unwind (`VIRC-ISS-0135`)**: `tests/external_oracles/bench_case_and_x26.vri` + `tests/external_oracles/test_case_x26_bench_oracle.sh`.

## 5. Changes by Component

### `tests/external_oracles/oracle_muxera.vri`, `tests/external_oracles/test_muxera_ffmpeg_oracle.sh`
- change: Independent multi-tone PCM/FLAC/OggFLAC/seek/EOF/resample/biquad emitter and `FFmpeg 8.0.1` / `ffprobe 8.0.1` / `scipy 1.16.2` oracle with corrupted-FLAC and 1-LSB negative controls.
- reason: Provide a reproducible, maintained external oracle for `STLB-ISS-0061`.
- impact: Verifies bit-exact `0.000e+00` codec/seek parity, `< 2e-3` Kaiser resample parity, and `< 1e-5` RBJ biquad parity.

### `tests/external_oracles/oracle_resona.vri`, `tests/external_oracles/test_resona_librosa_oracle.sh`
- change: Full-precision `f64` Resona 16-metric emitter and `librosa 1.0.0` / `numpy 2.2.6` / `scipy 1.16.2` parity checker with `NaN` and `+5%` centroid-drift negative controls.
- reason: Requalify all quantitative FFT/STFT/ISTFT/Mel/MFCC/CQT/YIN/effect metrics for `STLB-ISS-0062`.
- impact: Reproduces `0.0` to `3.9e-4` relative error across all 16 metrics and rejects nonfinite outputs.

### `tests/external_oracles/oracle_flexion.vri`, `tests/external_oracles/test_flexion_rubberband_oracle.sh`
- change: Multi-transform R3 emitter (stretch, pitch, combined, stereo `PhaseLocked`, impulse transient, live 256/512 chunked streaming, 1 warmup + 3 reps timing) paired with `Rubber Band 4.0.0 -3`, `librosa.yin`, `/usr/bin/time -l`, and truncation/pitch-error negative controls.
- reason: Requalify `STLB-ISS-0063` precision, streaming/stereo/transient invariants, and controlled throughput.
- impact: Confirms exact sample counts, `1.42–1.75 cents` F0 accuracy (within `0.18 cents` of `rubberband -3`), and `25.51–27.07× RT` throughput.

### `tests/external_oracles/test_showcase_pillow_oracle.sh`
- change: Runs actual `examples/multimedia/vir_lyric_showcase.vri` (1 warmup + 3 measured reps with `/usr/bin/time -l`) alongside an apples-to-apples Python + `Pillow 11.3.0` + `numpy 2.2.6` + `FFmpeg 8.0.1` (`h264_videotoolbox` and `libx264`) 180-frame 1080p@30fps comparison, independent `ffprobe`/faststart/`ffmpeg -xerror` decode checks on all MP4s, and a corrupted-MP4 negative control.
- reason: Requalify `STLB-ISS-0071` and `STLB-ISS-0074` with explicit separation of functional correctness, observed throughput, and baseline comparison.
- impact: Measures `204.5 fps` median render+encode (`880.0 ms`, `1549.0 ms` total, `131.95 MiB` peak footprint), beating Python+Pillow+VT (`103.6 fps`) by `1.97×` and Python+Pillow+x264 (`100.7 fps`) by `2.03×` with 0 decode errors.

### `tests/external_oracles/bench_case_and_x26.vri`, `tests/external_oracles/test_case_x26_bench_oracle.sh`
- change: Registered dense 64-arm `case` vs 64-arm `if/eif` benchmark (5M calls, warmup + 3 reps) and x26 leaf-call loop benchmark (2M calls × 6 leaf calls) at `-O1` and `-O3`, paired with `macos-arm64`, `windows-arm64` (`.xdata` callee-saved unwind), `linux-x86_64`, `windows-x86_64` codegen checks and swapped-arm negative control.
- reason: Requalify `VIRC-ISS-0135` quantitatively and structurally from a registered command.
- impact: Confirms `2.23×` dense `case` speedup at `-O1`, `1.96×` at `-O3`, pruned macOS ARM64 leaf prologues, and intact Windows ARM64 `stp x26, x27` unwind saves.

### `tests/test_recent_closure_audit.sh`
- change: Registered `external_oracle_cases` under mode `external-oracles`.
- reason: Expose the complete external qualification matrix through `./run_tests.sh closure-audit external-oracles`.
- impact: Single maintained entry point produces `results.tsv` and per-oracle logs with distinct `PASS`/`FAIL`/`BLOCKED` accounting.

## 6. Deviations from Plan

No deviations from `VIRC-PLN-0116`. Historical closed reports (`STLB-RPT-0059/0060/0061/0064/0067`, `VIRC-RPT-0132`, `VIRC-RPT-0133`) are preserved unaltered.

## 7. Verification

### Environment & Pinned External Oracle Versions

- Host: `macos-arm64` (Apple Silicon), compiler `./bin/virc 2026.2.51` (`RAW S2==S3 = acd494e3c30750f360797b02b092904c449259cbd68a7d75fa5243187a234a67`).
- External tools: `FFmpeg 8.0.1`, `ffprobe 8.0.1`, `Rubber Band 4.0.0` (`-3` R3 Finer), `Python 3.13`, `librosa 1.0.0`, `numpy 2.2.6`, `scipy 1.16.2`, `Pillow 11.3.0`.
- Evidence logs: `docs/evidence/acceptance-2026-12-07/audit-fixes/external-oracles/` (`results.tsv` and 5 per-suite logs).

### Tests & Measured Results (`./run_tests.sh closure-audit external-oracles`)

| Suite | Result | Key Verified Metrics & Negative Controls |
|---|---|---|
| `external-muxera-ffmpeg` (`STLB-ISS-0061`) | **PASS** (`exit 0`) | S16 WAV / FLAC 16-bit / OggFLAC `.oga` / 24-bit WAV vs FLAC24 / `wavDemuxRange` seek `[4000:12000)` & partial EOF tail `[15000:16000)` (`1000` frames): all **`0.000e+00`** max error; F32 vs S24 `1.192e-07`; Kaiser 16k→48k interior max `6.588e-04` (`rms=3.012e-04`); RBJ LowPass 1500 Hz vs SciPy `lfilter` `3.442e-08`. Negatives: corrupt FLAC rejected (`ffmpeg exit=183`), 1-LSB shift detected. |
| `external-resona-librosa` (`STLB-ISS-0062`) | **PASS** (`exit 0`) | All 16 metrics PASS: `stft_frames=126` (`0`), `stft_istft_err=9.763e-12`, `centroid` rel `1.358e-13`, `bandwidth` rel `9.155e-13`, `rolloff85` `0`, `flatness` abs `1.381e-20`, `rms` rel `2.053e-08`, `zcr` `0`, `mel_bin5` rel `8.575e-09`, `mfcc_c1` rel `1.584e-10`, `preemph_100` `0`, `yin_f0` `440.12 Hz` vs `440.29 Hz` (rel `3.907e-04`), `cqt_a4_bin=24`, `librosaTimeStretch` `10667==10667`, `librosaPitchShift +4st` `553.65 Hz` vs `554.37 Hz`. Negatives: `NaN` rejected, `+5%` centroid drift rejected. |
| `external-flexion-rubberband` (`STLB-ISS-0063`) | **PASS** (`exit 0`) | `stretch_1.5x` `24000==24000` (`440.36 Hz` / `1.42c` vs RB3 `440.34 Hz` / `1.36c`); `pitch_+5st` `16000==16000` (`587.92 Hz` / `1.75c` vs RB3 `587.86 Hz` / `1.57c`); `comb_1.25x_+4st` `20000==20000` (`554.86 Hz` / `1.55c` vs RB3 `554.87 Hz` / `1.59c`); stereo `PhaseLocked` `\|L-R\| < 1e-10`; impulse peak aligned; live 256/512 streaming PASS. Throughput (1 warmup + 3 reps, 1.0s @ 16 kHz `1.25×` R3): Vir `36.95 / 39.20 / 37.87 ms` (`25.51–27.07× RT`, `3.11 MiB` peak) vs RB3 `0.02s real` (`3.11 MiB` peak). Negatives: truncated WAV & +2 st pitch error rejected. |
| `external-showcase-pillow` (`STLB-ISS-0071`/`0074`) | **PASS** (`exit 0`) | 180-frame 1920x1080@30fps Vir 3.0 Showcase (1 warmup + 3 reps): `874 / 880 / 882 ms` render+encode (**median `880.0 ms` = `204.5 fps`**, range `204.1–205.9 fps`), `1547 / 1549 / 1564 ms` total (median `1549.0 ms`), `131.89–132.00 MiB` peak footprint. Comparison: Python+Pillow+`h264_videotoolbox` `1737.4 ms` (`103.6 fps`) / `1800.0 ms` total (Vir **`1.97×`** render+encode, **`1.16×`** total); Python+Pillow+`libx264` `1788.0 ms` (`100.7 fps`) / `1845.8 ms` total (Vir **`2.03×`** render+encode, **`1.19×`** total). Independent `ffprobe` + faststart (`moov < mdat`) + `ffmpeg -xerror` (`0` decode errors) PASS on all 3 MP4s. Negative: corrupted MP4 header rejected. |
| `external-case-x26-bench` (`VIRC-ISS-0135`) | **PASS** (`exit 0`) | 5M calls (1 warmup + 3 reps), exact checksum `157500000`: `-O1` `case_median=27.30 ms` vs `if_median=60.77 ms` (**`2.23×`** faster), `leaf_median=19.93 ms`; `-O3` `case_median=30.61 ms` vs `if_median=60.05 ms` (**`1.96×`** faster), `leaf_median=6.20 ms`. Multi-target checks: `macos-arm64` `adr x16`+`br x16` & pruned `leafStep` (no `stp x26, x27`), `windows-arm64` preserves `stp x26, x27`, `linux-x86_64` ELF & `windows-x86_64` PE `jmp r11` PASS. Negative: swapped arm rejected (`exit=61`). |

### Regression

- All five new suites are registered under `./run_tests.sh closure-audit external-oracles` and exited `0` (`AUDIT TOTAL=5 FAIL=0 BLOCKED=0`).

### Conformance

- Functional parity and throughput are reported distinctly in every suite; observed speeds (`204.5 fps` showcase, `25.5–27.1× RT` Flexion, `2.23×`/`1.96×` dense `case`) are distinguished from hard correctness invariants.
- `./paper registry --check` and `./paper validate` pass cleanly.

## 8. Acceptance Criteria

Mapping 1:1 with `VIRC-ISS-0136`:

- [x] `STLB-0061`: Maintained `FFmpeg 8.0.1`/`ffprobe 8.0.1` oracle for PCM/FLAC/OggFLAC, resampling/filter/seek/timestamps/chunk/EOF/partial I/O on independent sample data passes.
- [x] `STLB-0062`: Pinned `librosa 1.0.0`/`numpy 2.2.6`/`scipy 1.16.2` quantitative FFT/STFT/Mel/MFCC/CQT/YIN/effects matrix passes with nonfinite output strictly rejected.
- [x] `STLB-0063`: Pinned `Rubber Band 4.0.0 -3` duration/pitch/transient/stereo/chunk matrices and controlled throughput repetitions with resource measurements pass.
- [x] `STLB-0071/0074`: Actual 180-frame 1080p showcase and Python+Pillow+NumPy+FFmpeg comparison rerun with render/encode/total times, independent decoded artifacts, and explicit distinction between observed speed and correctness thresholds.
- [x] `VIRC-0135`: Registered quantitative dense-case scaling and x26 leaf/callee benchmark paired with exact correctness and Windows ARM64 `.xdata` unwind controls pass.
- [x] Every new oracle includes mutation/negative controls, `run_tests.sh` registration (`closure-audit external-oracles`), and distinct `PASS`/`FAIL`/`BLOCKED` handling.
- [x] This accepted report assigns an explicit fresh disposition (`CONFIRMED_CLOSED`) to all six source issues without weakening tolerances or hiding limitations.

## 9. Known Limitations

- The 180-frame Metal/VideoToolbox showcase oracle (`external-showcase-pillow`) is `macos-arm64` specific and returns `BLOCKED` (`exit 77`) on non-Darwin/non-ARM64 hosts.
- Observed wall-clock speeds vary mildly with host thermal/CPU load; correctness thresholds are enforced separately from observed throughput comparisons.
- Non-macOS Linux/Windows live runtime hardware qualification remains outside this macOS ARM64 oracle run.

## 10. Remaining Work

None for `VIRC-ISS-0136` or `VIRC-PLN-0116`. All five issues under `VIRC-PLN-0116` (`STLB-ISS-0075`, `VIRC-ISS-0137`, `IVIR-ISS-0003`, `VIRC-ISS-0130`, `VIRC-ISS-0136`) are now `CLOSED`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0136`
- `VIRC-PLN-0116`
- `VIRC-RPT-0133`
- `VIRC-RPT-0134`
- `STLB-ISS-0061`, `STLB-ISS-0062`, `STLB-ISS-0063`, `STLB-ISS-0071`, `STLB-ISS-0074`, `VIRC-ISS-0135`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-08 | Initial report drafted and accepted (`READY_FOR_CLOSE`) qualifying `VIRC-ISS-0136` (`5/5 PASS` via `./run_tests.sh closure-audit external-oracles`) and confirming `CONFIRMED_CLOSED` dispositions for `STLB-ISS-0061`, `0062`, `0063`, `0071`, `0074`, and `VIRC-ISS-0135`. |
