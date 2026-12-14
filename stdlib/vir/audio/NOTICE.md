# Vir Audio, Muxera, Resona & Flexion — Provenance & Attribution Notice

All modules under `stdlib/vir/audio/`, `stdlib/vir/muxera/`, `stdlib/vir/resona/`, and `stdlib/vir/flexion/` are **100% clean-room pure-Vir implementations** authored natively for the Vir 3.0 Standard Library with **zero runtime dependencies** on FFmpeg (`libav*`), librosa, NumPy/SciPy, Rubber Band (`librubberband`), C `libm`, or GPL/LGPL binaries.

## Architectural Provenance & Standards

1. **Shared Foundation (`stdlib/vir/audio/`)**
   - Pure-Vir IEEE-754 float64 math primitives (`audio.math`), typed planar `AudioBuffer` / non-owning `AudioView` / `Spectrogram` ownership model (`audio.model`), Hann/Hamming/Blackman/Kaiser windows (`audio.window`), Radix-2 Cooley-Tukey & Bluestein Chirp-Z arbitrary-length FFT (`audio.fourier`), reusable workspaces (`audio.workspace`), and 256-phase Polyphase Kaiser-Windowed Sinc resampler + cubic Hermite interpolation (`audio.resample`).
   - One-way dependency root: `audio` does not import `muxera`, `resona`, or `flexion`.

2. **Muxera (`stdlib/vir/muxera/`, `STLB-ISS-0061` / `STLB-PLN-0051`)**
   - Clean-room pure-Vir implementations based on open specifications and DSP literature:
     - **RIFF/WAV** container probe, demux, sample-accurate seek (`wavDemuxRange`), and canonical muxer (`muxera.container`) with PCM U8/S16Le/S24Le/S32Le and IEEE-754 F32Le (`muxera.codec`, `muxera.model`).
     - **FLAC** lossless bitstream encoder, prober, and decoder (`muxera.flacbit`, `muxera.flac`) following **IETF RFC 9639** (FIXED LPC orders 0–4, Golomb-Rice residual coding, CRC-8 polynomial `0x07`, CRC-16 polynomial `0x8005`).
     - **Ogg / OggFLAC** page encapsulation, demuxer, and CRC-32 (`0x04C11DB7`) following **IETF RFC 3533** & Xiph OggFLAC mapping (`muxera.ogg`).
     - **Audio EQ & Dynamics**: Robert Bristow-Johnson (RBJ) Audio EQ Cookbook biquad filters (`muxera.filter`), soft-knee RMS/peak compressor and lookahead brickwall limiter (`muxera.dynamics`), zero-libc OS syscall file I/O (`muxera.fileio`).
   - **External Verification Oracle:** `FFmpeg 8.0.1` / `ffprobe 8.0.1` (development-time cross-check only; never linked or invoked by Vir runtime).
   - **Scope Boundary:** Covers pure-Vir lossless/PCM audio containers, codecs, resampling, EQ, dynamics, and E2E audio pipelines. Video codecs, hardware acceleration, network protocols, and patent-encumbered/lossy codecs (MP3/AAC/Opus/MP4) are explicitly outside the audio stdlib baseline.

3. **Resona (`stdlib/vir/resona/`, `STLB-ISS-0062` / `STLB-PLN-0052`)**
   - Clean-room pure-Vir implementations of standard MIR / signal-processing algorithms:
     - STFT / COLA ISTFT & power/amplitude/dB conversions (`resona.transform`).
     - Slaney & HTK Mel filter banks and orthonormal DCT-II (`resona.filter`).
     - Spectral centroid, bandwidth, rolloff, flatness, RMS, ZCR, MFCC (`resona.feature`).
     - 12-bin STFT chroma, Constant-Q Transform & Inverse CQT (`resona.chroma`, `resona.pyin`).
     - Onset strength/detection, autocorrelation tempo estimation, median-filter Wiener HPSS (`resona.rhythm`).
     - YIN fundamental frequency estimator (de Cheveigné & Kawahara 2002), Ellis (2007) dynamic-programming beat tracker (`resona.pitch`), and pYIN Viterbi HMM probabilistic pitch tracker (Mauch & Dixon 2014, `resona.pyin`).
     - Classic librosa-reference effects (`preemphasis`, `deemphasis`, `trimSilence`, `splitNonSilent`, `librosaPhaseVocoder`, `librosaTimeStretch`, `librosaPitchShift` in `resona.effect`), explicitly separated from Flexion R3.
   - **External Verification Oracle:** `librosa 1.0.0`, `numpy 2.2.6`, `scipy 1.16.2` (development-time numeric parity oracle only).

4. **Flexion (`stdlib/vir/flexion/`, `STLB-ISS-0063` / `STLB-PLN-0053`)**
   - Clean-room pure-Vir R3-class multi-resolution time-stretching and pitch-shifting engine:
     - Three-scale (Short/Standard/Long) raised-cosine partition-of-unity frequency crossovers and spectral-flux transient detection (`flexion.guide`).
     - Guided phase vocoder with peak identity phase locking and transient phase reset (`flexion.phase`).
     - Cepstral liftering spectral-envelope formant preservation (`flexion.formant`).
     - Independent duration/pitch control without BPM/beat-grid dependency (`flexion.engine`), Mid/Side and Phase-Locked stereo channel coupling (`flexion.stereo`), dynamic `TimeMap` automation curves (`flexion.timemap`), and buffered (`FlexionStream`) + low-latency incremental (`FlexionLiveStream`) streaming (`flexion.stream`).
   - **External Verification Oracle:** `Rubber Band 4.0.0` CLI (`rubberband -3` / R3 Finer engine, development-time quality & parity benchmark only; no upstream GPL source code copied into Vir).
