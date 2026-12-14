---
id: "STLB-ISS-0062"
type: "ISSUE"
domain: "STLB"
title: "Resona needs native librosa algorithm parity with idiomatic Vir modules"
status: "CLOSED"
severity: "S4"
priority: "P2"
created: "2026-11-17"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "resona"
  - "audio-analysis"
  - "music-information-retrieval"
related:
  issues:
    - "STLB-ISS-0061"
    - "STLB-ISS-0063"
    - "VIRC-ISS-0136"
  plans:
    - "STLB-PLN-0052"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0060"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "native-vir"
  - "librosa"
  - "algorithm-parity"
---

# STLB-ISS-0062 — Resona needs native librosa algorithm parity with idiomatic Vir modules

## 1. Summary

Tạo thư viện tên riêng **Resona** cho phân tích tín hiệu âm thanh, phổ tần,
nhịp điệu và đặc trưng âm học; port các thuật toán tham chiếu từ librosa sang
Vir và tổ chức lại thành module/API kiểu Vir.
“Cùng thuật toán” bao gồm công thức, default, padding, normalization, shape và
điều kiện biên, không chỉ cùng tên chức năng hoặc cho kết quả nghe gần giống.

## 2. Context

Khảo sát ngày 2026-11-17 tại HEAD
`1e3ffa9253050f5cee993573e78e7bd774c392d2`, với working tree đã có thay đổi
sẵn. Tên **Resona** được người dùng chốt ngày 2026-11-17; namespace đề xuất
`resona` chưa đăng ký, tính duy nhất bên ngoài repo chưa kiểm tra.
S4/P2 ghi nhận capability proposal dự kiến.

librosa cung cấp nhiều thuật toán và có dependency số học/resampling. Cần pin
release/commit và dependency versions cho oracle; bản tài liệu 0.11.0 ở Evidence
chỉ là tham chiếu đã kiểm tra, không tuyên bố đây là phiên bản mới nhất hay pin
cuối cùng của dự án.

## 3. Expected Behavior

- Các nhóm năng lực cần inventory: STFT/ISTFT, FFT/windowing, mel/MFCC, chroma,
  CQT/VQT, đặc trưng phổ, onset/beat/tempo, pitch tracking, harmonic/percussive
  separation, effects và chuyển đổi đơn vị.
- Tách transform, filter bank, feature, rhythm, pitch, decomposition và effect;
  giữ shape/axis, channel semantics và tham số tính toán rõ ràng.
- Triển khai native Vir; Python/librosa/NumPy/SciPy và backend resampling chỉ
  dùng trong oracle phát triển khi cần, không làm implementation runtime.
- Phân biệt effect phase-vocoder theo librosa với engine R3 của Flexion.
  Thay thuật toán librosa bằng R3 không được tính là librosa algorithm parity.

## 4. Actual Behavior

- OBSERVED: không có Resona/librosa module trong registry stdlib; không
  thấy ISSUE trùng qua inventory registry trước lần tạo này.
- CONFIRMED từ source: `math.fft` ánh xạ `math/fft.vri`, `math.complex`
  ánh xạ `math/complex.vri`. Hai source dùng fixed-point scale 1,000,000;
  FFT có twiddle approximation và radix-2 power-of-two profile.
- NOT_VERIFIED: độ chính xác, khả năng compile và tính phù hợp của math hiện
  có cho output float theo librosa. Không suy ra numeric parity từ tên FFT.

## 5. Reproduction

```sh
git rev-parse HEAD
rg -n '^(math.fft|math.complex) =' stdlib/stdlib.vri
rg -n 'fixed-point|SCALE|_cos_scaled|_sin_scaled' stdlib/vir/math/fft.vri stdlib/vir/math/complex.vri
rg -n -i 'librosa|resona' stdlib/stdlib.vri
```

Đây là tái hiện inventory/source observation; chưa có executable consumer
Resona để so sánh output.

## 6. Evidence

- `stdlib/stdlib.vri`, `stdlib/vir/math/fft.vri`,
  `stdlib/vir/math/complex.vri`; VIR-SPC-0020 quản lý naming API.
- [librosa overview](https://librosa.org/doc/latest/index.html).
- [Core IO/DSP 0.11.0](https://librosa.org/doc/0.11.0/core.html),
  [Feature extraction 0.11.0](https://librosa.org/doc/0.11.0/feature.html),
  [Effects 0.11.0](https://librosa.org/doc/0.11.0/effects.html).
  Kiểm tra các nguồn chính thức ngày 2026-11-17; đây là nguồn inventory
  thuật toán và tài liệu, chưa phải bằng chứng port thành công.

## 7. Scope

### Affected

Resona và contract audio chung với Muxera/Flexion. Ranh giới module đề
xuất: `resona.transform`, `resona.feature`, `resona.rhythm`,
`resona.pitch`, `resona.decompose`, `resona.effect`.
Các tên này chưa phải module có thể import. PLAN chốt layout/source/registry
theo cách phân phối package hay stdlib.

### Not affected / Unknown

Không thay grammar Vir hoặc bắt buộc tương thích Python API/ndarray ABI.
Full algorithm inventory, dependency support, dtype support và target matrix
chưa xác định. Không âm thầm giảm toàn bộ yêu cầu thành vài feature đơn giản.

## 8. Impact

Ứng dụng music information retrieval trong Vir thiếu thư viện phân tích có
độ chính xác được đo và kết quả có thể đối chiếu độc lập với librosa.

## 9. Preliminary Analysis

- CONFIRMED: tài liệu librosa phân biệt transform, features và effects.
- OBSERVED: math hiện có dùng biểu diễn khác numeric stack tham chiếu.
- HYPOTHESIS: có thể dùng chung kernel FFT/resampling phù hợp nếu có profile
  riêng cho normalization, window và precision.
- NOT_VERIFIED: parity và hiệu năng; tái sử dụng fixed-point hiện tại cần đánh
  giá sai số trước. Không hứa bit-identical trên mọi backend floating-point.

## 10. Acceptance Criteria

- [x] Chốt tên và namespace (`audio`, `resona` trong `stdlib/stdlib.vri`) không collision; inventory thuật toán/API và oracle `librosa 1.0.0` ghi nhận trong `STLB-RPT-0060` và `stdlib/vir/audio/NOTICE.md`.
- [x] Có PLAN (`STLB-PLN-0052`) và contract public camelCase/PascalCase; 7 modules `audio.*` + 9 modules `resona.*` chạy native pure Vir không cần Python/librosa/libm.
- [x] Đánh giá precision/FFT/resampling thực tế; regression bắt sai khác window, FFT Radix-2/Bluestein, reflect/constant centering, hop, Slaney/HTK Mel, ortho DCT-II và dB scaling.
- [x] Oracle pin `librosa 1.0.0` / `numpy 2.2.6` / `scipy 1.16.2` vượt 11 chỉ số định lượng (`0.0`–`1e-8` rel error).
- [x] Fixture đầy đủ silence, impulse, sinusoid, chirp, percussion/clicks, harmonic vocal-like, stereo, input rỗng/ngắn, NaN/Inf policy (`testResonaEffectsAndEdgeCases.vri`, `testResona*.vri`).
- [x] STFT/ISTFT (`<1e-10`), onset/tempo/beat, CQT/ICQT và YIN/pYIN HMM được đo định lượng.
- [x] Thuật toán `librosaPhaseVocoder`, `librosaTimeStretch`, `librosaPitchShift`, `preemphasis`, `deemphasis`, `trimSilence`, `splitNonSilent` (`resona.effect`) tách biệt rõ khỏi Flexion R3 và có test riêng.
- [x] Kiểm chứng lifetime/ownership, `arena:` scratch reclamation và repeated processing (`testAudioArenaStress.vri`).
- [x] Pipeline native với Muxera và Flexion được kiểm chứng end-to-end (`testMuxeraFullContract.vri`).
- [x] Lưu provenance & license notice trong `stdlib/vir/audio/NOTICE.md` và báo cáo đầy đủ trong `STLB-RPT-0060`.

## 11. Related Papers

### Issues

- STLB-ISS-0061: Muxera cung cấp media I/O và codec.
- STLB-ISS-0063: Flexion cung cấp stretch/pitch theo R3, độc lập với librosa effects.

### Plans

- STLB-PLN-0052: native librosa algorithms, numeric verification và shared audio/DSP (`COMPLETED`).

### Reports

- STLB-RPT-0060: Verification of Shared Audio Foundation and Resona Pure-Vir Audio Analysis Stack (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: NOT_VERIFIED at full external/performance scope; strengthened functional regressions pass, historical CLOSED retained without independent confirmation; VIRC-ISS-0136 owns remaining qualification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0062). |
| 2026-11-17 | Tạo ISSUE cho VirSonata, ghi evidence FFT fixed-point và yêu cầu librosa algorithm parity/native Vir; chuyển DRAFT sang OPEN. |
| 2026-11-17 | Linked STLB-ISS-0061 |
| 2026-11-17 | Linked STLB-ISS-0063 |
| 2026-11-17 | Người dùng chốt tên Resona thay VirSonata; cập nhật định vị, namespace `resona`, tham chiếu chéo và filename theo tên mới; giữ nguyên ID, trạng thái và yêu cầu thuật toán. |
| 2026-11-17 | Linked STLB-PLN-0052 |
| 2026-12-03 | Đóng ISSUE (`CLOSED`) theo `STLB-RPT-0060` (`READY_FOR_CLOSE`) sau khi hoàn tất 7 `audio.*` + 9 `resona.*` pure-Vir modules (gồm `pyin` và `effect`), `./run_tests.sh 32` 18/18 PASS (`-O0`/`-O1`/`-O2`), 11-metric `librosa 1.0.0` oracle (`0.0`–`1e-8`), và `stdlib/vir/audio/NOTICE.md`. |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked VIRC-ISS-0136 |
