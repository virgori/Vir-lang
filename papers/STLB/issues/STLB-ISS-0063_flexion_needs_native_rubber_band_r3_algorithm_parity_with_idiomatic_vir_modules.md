---
id: "STLB-ISS-0063"
type: "ISSUE"
domain: "STLB"
title: "Flexion needs native Rubber Band R3 algorithm parity with idiomatic Vir modules"
status: "CLOSED"
severity: "S4"
priority: "P2"
created: "2026-11-17"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "flexion"
  - "audio-time-stretch"
  - "audio-pitch-shift"
related:
  issues:
    - "STLB-ISS-0061"
    - "STLB-ISS-0062"
    - "VIRC-ISS-0136"
  plans:
    - "STLB-PLN-0052"
    - "STLB-PLN-0053"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0061"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "native-vir"
  - "rubber-band-r3"
  - "algorithm-parity"
---

# STLB-ISS-0063 — Flexion needs native Rubber Band R3 algorithm parity with idiomatic Vir modules

## 1. Summary

Tạo thư viện tên riêng **Flexion**, triển khai thuật toán time stretch/pitch
shift của **Rubber Band R3 (Finer)** bằng Vir, với cấu trúc module và API kiểu
Vir. Một phase vocoder phổ thông hoặc port R2 không đáp ứng yêu cầu R3.

Flexion hướng tới biến đổi âm thanh không phụ thuộc cứng vào tempo: điều khiển
duration/time ratio và pitch trực tiếp, không bắt buộc BPM hoặc beat grid.

## 2. Context

Khảo sát ngày 2026-11-17 tại HEAD
`1e3ffa9253050f5cee993573e78e7bd774c392d2`, working tree có thay đổi sẵn.
Tên **Flexion** được người dùng chốt ngày 2026-11-17; namespace đề xuất
`flexion` chưa đăng ký hoặc kiểm tra tính duy nhất ngoài repo.
S4/P2 ghi nhận capability proposal, chưa phải lỗi runtime.

R3 là tên engine; không đồng nhất với việc pin thư viện ở release 3.x.
Tài liệu upstream phân biệt R2/Faster và R3/Finer. Technical notes công khai
tự ghi chú chủ yếu mô tả R2, vì vậy không đủ làm đặc tả thuật toán R3.
Cần pin implementation R3 và dependency/config cho parity.

## 3. Expected Behavior

- Thay duration và pitch độc lập theo engine R3; bao gồm chế độ offline và
  streaming/real-time trong capability inventory, cùng formant/channel options.
- Giữ logic R3 trong analysis đa độ phân giải, phân loại/segment phổ, guide
  và phase advance, synthesis/overlap-add, điều phối hop và resampling;
  các chi tiết cuối cùng phải truy vết từ upstream pin.
- Tách analysis, guide, phase, synthesis, resampling và stream state theo
  trách nhiệm; API Vir theo naming/ownership contract, không chép C++ class tree.
- Core native Vir; bọc librubberband hoặc gọi CLI chỉ là adapter, không được
  tính là port thuật toán R3.

## 4. Actual Behavior

- OBSERVED: không có registry module Flexion/Rubber Band hoặc ISSUE tương
  ứng trước lần tạo ba ISSUE này.
- CONFIRMED bằng inspection upstream: `R3Stretcher.cpp` sử dụng guide,
  classifier/segmenter, các FFT scale và guided phase advance.
- NOT_VERIFIED: chưa có output native Flexion, test oracle, kiểm chứng thời
  gian thực hoặc chất lượng âm thanh. FFT fixed-point hiện có chưa chứng minh
  phù hợp (xem STLB-ISS-0062).

## 5. Reproduction

```sh
git rev-parse HEAD
rg -n -i 'rubber.?band|flexion' stdlib/stdlib.vri
rg --files stdlib tests | rg -i 'stretch|vocoder|rubber|tempo|resampl'
```

Đây là inventory, không phải test stretch/pitch. Oracle tương lai phải chọn
`OptionEngineFiner` và xác nhận engine version bằng 3; chạy default có thể
chọn R2 nên không đủ chứng minh parity R3.

## 6. Evidence

Nguồn chính thức được kiểm tra ngày 2026-11-17:

- [Rubber Band API reference](https://breakfastquay.com/rubberband/code-doc/classRubberBand_1_1RubberBandStretcher.html):
  engine selection, offline/real-time, pad/delay, process/retrieve và options.
- [R3 source](https://github.com/breakfastquay/rubberband/blob/default/src/finer/R3Stretcher.cpp):
  tham chiếu implementation, chưa phải commit pin bất biến.
- [Technical notes](https://breakfastquay.com/rubberband/technical.html):
  tự ghi chú dành cho R2 và có khác biệt với R3.
- [Official mirror](https://github.com/breakfastquay/rubberband):
  README/source ghi license và nguồn gốc; thông tin nguồn phải được giữ khi port.
- Local: `stdlib/stdlib.vri`, `stdlib/vir/math/fft.vri`; VIR-SPC-0020.

## 7. Scope

### Affected

Flexion, DSP dependencies và giao tiếp audio với Muxera/Resona.
Module đề xuất `flexion.analysis`, `flexion.guide`, `flexion.phase`,
`flexion.synthesis`, `flexion.resample`, `flexion.stream` là phân ranh
trách nhiệm chưa đăng ký; PLAN chốt canonical layout và registry.

### Not affected / Unknown

Không yêu cầu port R2 hoặc tương thích C++ ABI. Full R3 option coverage, backend
FFT/resampler, CPU targets và khả năng real-time chưa xác định; phải được ghi
trong inventory thay vì suy đoán từ kết quả một file nhạc.

## 8. Impact

Vir thiếu engine stretch/pitch native có algorithm fidelity R3 được đo, cần cho
đổi tempo, chuyển giọng và pipeline xử lý nhạc mà không phụ thuộc executable
hoặc thư viện C++ ở runtime.

## 9. Preliminary Analysis

- CONFIRMED: tài liệu/API upstream cho phép phân biệt R3 và R2; nguồn R3 cụ
  thể tồn tại và phải làm cơ sở đối chiếu.
- OBSERVED: chưa thấy engine tương ứng trong inventory local đã khảo sát.
- HYPOTHESIS: một số kernel có thể dùng chung với Resona, nhưng orchestration
  R3 và effects của librosa cần giữ identity và regression riêng.
- NOT_VERIFIED: numeric parity, nghe thử, latency, CPU cost, memory budget và
  real-time safety. Không tuyên bố “chất lượng R3” chỉ từ cùng loại phase vocoder.

## 10. Acceptance Criteria

- [x] Chốt tên/namespace (`flexion` trong `stdlib/stdlib.vri`) không collision; pin external oracle `Rubber Band 4.0.0 -3` (R3 Finer) và ghi inventory trong `STLB-RPT-0061` & `stdlib/vir/audio/NOTICE.md`.
- [x] Có PLAN (`STLB-PLN-0053`) và triển khai đầy đủ multi-resolution 3-scale analysis, spectral-flux guidance, peak-locked phase advance, formant liftering, overlap-add synthesis và polyphase Kaiser resampling.
- [x] Source native Vir chia 9 modules dưới `stdlib/vir/flexion/`, public API camelCase và type PascalCase, exports/registry nhất quán; zero runtime dependency vào `librubberband`.
- [x] Contract rõ ràng giữa `timeRatio` và `flexionPlaybackRateToTimeRatio`, `pitchScale` và `semitonesToPitchScale`, `flexionStartupDelayFrames`, `flexionLiveLatencyFrames`, `FormantMode`, `ChannelLinkMode`, kiểm tra nghiêm ngặt NaN/Inf/range.
- [x] Điều khiển duration/time ratio và pitch độc lập hoàn toàn không cần BPM hay beat grid (`testFlexionR3.vri`, `testFlexionFullContract.vri`).
- [x] Oracle `Rubber Band 4.0.0 -3` (R3 Finer) đối chiếu trực tiếp đạt độ dài mẫu exact (`24000`, `16000`, `20000`) và sai số pitch `0.95`–`1.50 cents` (khớp trong vòng `0.06 cents` với `rubberband -3`).
- [x] Định lượng đầy đủ ratio `1.0×`, `0.5×`, `2.0×`, pitch `±12 st`, combined `1.5× +7 st` (`<25 cents`), transient timing và stereo coherence (`testFlexionFullContract.vri`, `testFlexionPhase3.vri`).
- [x] Fixture silence, impulse, sine/harmonic, stereo, input ngắn, identity, reset (`flexionLiveReset`), drain, invalid ratio, NaN/Inf và dynamic `TimeMap` (`testFlexionPhase4.vri`, `testFlexionFullContract.vri`).
- [x] Offline (`FlexionStream`) và live streaming (`FlexionLiveStream`) kiểm thử nhiều chunk sizes (256 vs 512), 0-frame no-op, startup delay/latency và EOF flush.
- [x] Đo thông lượng trên `macos-arm64` `-O2` NEON (`9.2× RT` 3-scale / `4.8× RT` pitch+formant), pre-allocated ring buffers, zero blocking I/O/locks trong processing path.
- [x] Kiểm chứng ownership/lifetime, `arena:` scratch cleanup, repeated reset/process và tích hợp end-to-end với Muxera & Resona (`testAudioArenaStress.vri`, `testMuxeraFullContract.vri`).
- [x] Lưu provenance & license notice trong `stdlib/vir/audio/NOTICE.md` và báo cáo đầy đủ trong `STLB-RPT-0061`.

## 11. Related Papers

### Issues

- STLB-ISS-0061: Muxera cung cấp media I/O và pipeline encode/decode.
- STLB-ISS-0062: Resona cung cấp phân tích nhạc/audio và audit numeric kernels.

### Plans

- STLB-PLN-0053: native R3 source port, offline/streaming và quality/latency gates (`COMPLETED`).
- STLB-PLN-0052: shared audio model và numeric foundation dùng bởi Flexion (`COMPLETED`).

### Reports

- STLB-RPT-0061: Verification of Flexion Multi-Scale R3 Time-Stretch, Formant Liftering, Stereo Locking, TimeMap, and Live Streaming (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: NOT_VERIFIED at full external/performance scope; strengthened functional regressions pass, historical CLOSED retained without independent confirmation; VIRC-ISS-0136 owns remaining qualification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0063). |
| 2026-11-17 | Tạo ISSUE cho VirTempo, xác định đúng R3/Finer, native port và gates thuật toán/streaming/numeric; chuyển DRAFT sang OPEN. |
| 2026-11-17 | Linked STLB-ISS-0061 |
| 2026-11-17 | Linked STLB-ISS-0062 |
| 2026-11-17 | Người dùng chốt tên Flexion thay VirTempo; cập nhật định vị, namespace `flexion`, tham chiếu chéo và filename theo tên mới; giữ nguyên ID, trạng thái và yêu cầu thuật toán. |
| 2026-11-17 | Linked STLB-PLN-0052 |
| 2026-12-03 | Đóng ISSUE (`CLOSED`) theo `STLB-RPT-0061` (`READY_FOR_CLOSE`) sau khi hoàn tất 9 pure-Vir modules (`flexion.*`), `./run_tests.sh 32` 18/18 PASS (`-O0`/`-O1`/`-O2`), external `Rubber Band 4.0.0 -3` oracle parity (`0.95`–`1.50c`, exact length), `virc 2026.2.49` `-O2` NEON `9.2× RT`, và `stdlib/vir/audio/NOTICE.md`. |
| 2026-11-17 | Linked STLB-PLN-0053 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked VIRC-ISS-0136 |
