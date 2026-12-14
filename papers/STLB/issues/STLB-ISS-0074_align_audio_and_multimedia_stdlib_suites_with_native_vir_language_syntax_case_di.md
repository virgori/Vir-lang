---
id: "STLB-ISS-0074"
type: "ISSUE"
domain: "STLB"
title: "Align Audio and Multimedia stdlib suites with native Vir language syntax (case dispatch, native tensor FMA ><, zero-branch windowing, and fluent UFCS)"
status: "CLOSED"
severity: "S3"
priority: "P1"
created: "2026-12-03"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "audio"
  - "muxera"
  - "pictura"
  - "cinera"
  - "scaena"
related:
  issues:
    - "VIRC-ISS-0135"
    - "VIRC-ISS-0136"
  plans:
    - "STLB-PLN-0064"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0067"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "vir-multimedia-suite"
  - "audio"
  - "syntax-alignment"
  - "case"
  - "fma-tensor"
  - "ufcs"
---

# STLB-ISS-0074 — Align Audio and Multimedia stdlib suites with native Vir language syntax (case dispatch, native tensor FMA ><, zero-branch windowing, and fluent UFCS)

## 1. Summary

A full audit of all 8 Vir Audio & Multimedia stdlib packages (`audio`, `resona`, `muxera`, `flexion`, `pictura`, `glyphora`, `scaena`, `cinera`) identified multiple places using verbose `if`/`eif` chains instead of Vir's native `case` pattern matching, missing native `tensor[T; S...]` + `><` FMA audio matrix support, per-sample branch dispatch inside `audio.window.fillWindow`, and nested `()` call expressions in `examples/multimedia/vir_lyric_showcase.vri`.

## 2. Context

Vir provides first-class `case` pattern matching (§21), `tensor[T; S...]` static-shape tensors (§26.1), the `><` FMA operator (§26.2), and UFCS chaining (§11). Standard library modules and examples should showcase idiomatic Vir language constructs rather than C-style `if` cascades or nested wrapper calls.

## 3. Expected Behavior

- All long enum/integer dispatch cascades across `audio.window`, `audio.model`, `muxera.aac`, `muxera.filter`, `pictura.jpeg`, `cinera.gpu`, `scaena.model`, and `scaena.gpu` use native Vir `case` syntax.
- `audio.window.fillWindow` hoists `case kind` outside the sample loop and precomputes `step = mathTwoPi / denom`.
- `muxera.filter` (and `muxera` facade) exposes native Vir `tensor[f64; 2, 2]` + `><` FMA stereo mixing (`applyStereoMatrix`), verified in `tests/audio/testMuxeraFullContract.vri`.
- `examples/multimedia/vir_lyric_showcase.vri` uses native `tensor[f64; 4, 5]` for its chord table and flattened UFCS layer additions without nested `()`.
- Full benchmarks and test suites (`run_tests.sh 32`, `run_tests.sh 33`, `check_registry_naming.py`, `./paper validate`) pass 100%.

## 4. Actual Behavior

- `pictura.jpeg.jpegZigzag` used 64 consecutive `if index == k` statements; `muxera.aac.aacSampleRateIndex` used 13 `if` statements; `muxera.filter.biquadDesign` used 7 `if` blocks; `audio.window.fillWindow` ran 4 `if/eif` checks on every sample inside the hot loop.
- `muxera` had no native `tensor[f64; 2, 2]` + `><` FMA stereo matrix processor.
- `examples/multimedia/vir_lyric_showcase.vri` used nested `scaenaAddLayer(scene, renderTextSurface(...))` and `if/eif` chord branching.

## 5. Reproduction

Grep `stdlib/vir/{audio,resona,muxera,flexion,pictura,glyphora,scaena,cinera}/` for `case ` and `tensor[` (0 `case` uses across all 8 packages prior to this audit).

## 6. Impact

Improves readability, removes C-style boilerplate, showcases Vir's native `case` and `tensor[T; S...]` + `><` FMA across both Audio and Video domains, and reduces per-sample branching.

## 7. Scope

### In Scope
- `stdlib/vir/audio/{window,model}.vri`
- `stdlib/vir/muxera/{aac,filter,muxera}.vri`
- `stdlib/vir/pictura/jpeg.vri`
- `stdlib/vir/cinera/gpu.vri`
- `stdlib/vir/scaena/{model,gpu}.vri`
- `examples/multimedia/vir_lyric_showcase.vri`
- `tests/audio/testMuxeraFullContract.vri`

### Out of Scope
- Changing numerical algorithms or public signatures of existing Audio/Multimedia functions.

## 8. Constraints

- Zero regressions in Group 32 (20/20) and Group 33 (10/10), including Linux & Windows cross-compilation.
- Full conformance to `VIR-SPC-0005` and `VIR-SPC-0020`.

## 9. Evidence

- `CONFIRMED`: Audit found 0 uses of `case` across all 8 audio/multimedia packages and 0 uses of native `tensor[T; S...]` / `><` in the audio suite (`audio`/`resona`/`muxera`/`flexion`).
- `CONFIRMED`: Post-refactor verification passed **30/30** tests across Group 32 (`20/20`) + Group 33 (`10/10`) and reached **205.2 fps** (`877 ms` / 180f) on the 1080p showcase.

## 10. Preliminary Analysis

Targeted refactoring of enum/integer dispatch cascades to `case`, hoisting `window.vri` dispatch outside the inner loop, adding `applyStereoMatrix` with `tensor[f64; 2, 2]` + `><`, and converting the showcase chord table to `tensor[f64; 4, 5]` achieves clean idiomatic Vir syntax with zero breaking changes.

## 11. Acceptance Criteria

- [x] Enum/integer dispatch cascades in `audio.window`, `audio.model`, `muxera.aac`, `muxera.filter`, `pictura.jpeg`, `cinera.gpu`, `scaena.model`, and `scaena.gpu` refactored to native Vir `case`.
- [x] `muxera.filter` adds and exports `applyStereoMatrix(audio, matrix: tensor[f64; 2, 2])` using Vir's `><` FMA operator, verified in `tests/audio/testMuxeraFullContract.vri`.
- [x] `examples/multimedia/vir_lyric_showcase.vri` uses native `tensor[f64; 4, 5]` and flattened UFCS layer registration, verified at **205.2 fps** (`877 ms` / 180 frames) with 0 `ffmpeg -v error` decode errors.
- [x] `./run_tests.sh 32` (`20/20`), `./run_tests.sh 33` (`10/10`), `python3 tools/check_registry_naming.py`, and `./paper validate` pass 100%.

## 12. Related Papers

### Issues
- Historical baselines (CLOSED): `STLB-ISS-0069`, `STLB-ISS-0070`, `STLB-ISS-0071`, `STLB-ISS-0072`, `STLB-ISS-0073`.

### Plans
- `STLB-PLN-0064` (`COMPLETED`)

### Reports
- `STLB-RPT-0067` (`ACCEPTED`, `READY_FOR_CLOSE`)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: NOT_VERIFIED at full external/performance scope; strengthened functional regressions pass, historical CLOSED retained without independent confirmation; VIRC-ISS-0136 owns remaining qualification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0074). |
| 2026-12-03 | Opened `STLB-ISS-0074`, refactored audio & multimedia suites, re-benchmarked, verified 30/30 tests (`STLB-RPT-0067`), and closed (`CLOSED`). |
| 2026-12-04 | Linked VIRC-ISS-0135 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked VIRC-ISS-0136 |
