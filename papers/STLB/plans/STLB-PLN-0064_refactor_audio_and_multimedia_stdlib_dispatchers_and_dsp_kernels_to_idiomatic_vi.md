---
id: "STLB-PLN-0064"
type: "PLAN"
domain: "STLB"
title: "Refactor Audio and Multimedia stdlib dispatchers and DSP kernels to idiomatic Vir case, native tensor FMA ><, and fluent UFCS"
status: "COMPLETED"
created: "2026-12-03"
updated: "2026-12-03"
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
    - "STLB-ISS-0074"
  plans: []
  reports:
    - "STLB-RPT-0067"
supersedes: null
superseded_by: null
tags:
  - "vir-multimedia-suite"
  - "audio"
  - "syntax-alignment"
  - "case"
  - "fma-tensor"
---

# STLB-PLN-0064 — Refactor Audio and Multimedia stdlib dispatchers and DSP kernels to idiomatic Vir case, native tensor FMA ><, and fluent UFCS

## 1. Objective

Align both the Audio (`audio`, `resona`, `muxera`, `flexion`) and Multimedia (`pictura`, `glyphora`, `scaena`, `cinera`) stdlib suites with idiomatic Vir syntax (`case` dispatch, native `tensor[T; S...]` + `><` FMA, zero-branch window loops, fluent UFCS) and re-benchmark all affected workloads.

## 2. Source Issues

- `STLB-ISS-0074`

## 3. Scope

### In Scope
- `stdlib/vir/audio/{window,model}.vri`
- `stdlib/vir/muxera/{aac,filter,muxera}.vri`
- `stdlib/vir/pictura/jpeg.vri`
- `stdlib/vir/cinera/gpu.vri`
- `stdlib/vir/scaena/{model,gpu}.vri`
- `examples/multimedia/vir_lyric_showcase.vri`
- `tests/audio/testMuxeraFullContract.vri`

### Out of Scope
- Breaking API changes or external C/FFmpeg dependencies.

## 4. Current Architecture

Long `if`/`eif` chains in `window.vri`, `model.vri`, `aac.vri`, `filter.vri`, `jpeg.vri`, `cinera/gpu.vri`, `scaena/{model,gpu}.vri`; no native `tensor[f64; 2, 2]` + `><` FMA stereo processor in `muxera`.

## 5. Proposed Architecture

Replace enum/integer cascades with native Vir `case` blocks, hoist `fillWindow` dispatch outside the inner sample loop, add `applyStereoMatrix` (`tensor[f64; 2, 2]` + `><` FMA) to `muxera.filter`, and adopt `tensor[f64; 4, 5]` + flat UFCS in the showcase.

## 6. Design Decisions

- **Preserve 100% arena-native portability (`VIR-SPC-0005`):** All native `tensor[T; S...]` operations compile cleanly without `mem/alloc` `@bind(c)` across macOS, Linux, and Windows.
- **Avoid `[W4001]` warnings on `case` returns:** Assign a local result variable inside `case` arms and `out` cleanly after `end`.

## 7. Implementation Plan

### Phase 1 — Audio Suite Refactor & FMA Stereo Matrix
- Refactor `audio/window.vri` (hoisted `case kind`), `audio/model.vri`, `muxera/aac.vri`, `muxera/filter.vri` (`case kind` + `applyStereoMatrix` using `tensor[f64; 2, 2]` + `><`), and export in `muxera.vri`.

### Phase 2 — Multimedia Suite & Showcase Refactor
- Refactor `pictura/jpeg.vri` (`jpegZigzag` 64-arm `case`), `cinera/gpu.vri`, `scaena/{model,gpu}.vri`, and `examples/multimedia/vir_lyric_showcase.vri` (`tensor[f64; 4, 5]` chord table + flat UFCS).

### Phase 3 — Verification & Re-Benchmark
- Add `applyStereoMatrix` contract check to `tests/audio/testMuxeraFullContract.vri`.
- Run `./run_tests.sh 32`, `./run_tests.sh 33`, `check_registry_naming.py`, Audio/JPEG micro-benchmarks, and 1080p showcase benchmark.

## 8. Compatibility

100% backward-compatible; `applyStereoMatrix` is purely additive.

## 9. Migration

None required.

## 10. Validation Plan

- `./run_tests.sh 32` (`20/20 PASS`) & `./run_tests.sh 33` (`10/10 PASS`).
- `python3 tools/check_registry_naming.py` & `./paper validate`.
- Re-benchmark `fillWindow`, `decodeJpeg`, `applyStereoMatrix`, and 1920x1080@30fps 180-frame showcase.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `case` multi-statement arm comma syntax subtle parser issue | Low | Low | Use comma-separated statements inside multi-statement `case` arms or native `tensor[...]` lookup tables; verify with full Group 32 & 33 compilation. |

## 12. Rollback Strategy

Localized edits across 9 stdlib/example/test files; trivial to revert cleanly.

## 13. Exit Criteria

- [x] All `case` and native `tensor[T; S...]` + `><` refactors completed.
- [x] Group 32 (`20/20`), Group 33 (`10/10`), naming check, and showcase benchmark (`205.2 fps`) pass 100%.
- [x] Verification report `STLB-RPT-0067` accepted and `STLB-ISS-0074` closed.

## 14. Related Papers

- `STLB-ISS-0074` (source issue)
- `STLB-RPT-0067` (verification report, `ACCEPTED`, `READY_FOR_CLOSE`)

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | Created plan, executed all phases, verified 30/30 tests, linked `STLB-RPT-0067`, marked `COMPLETED`. |
