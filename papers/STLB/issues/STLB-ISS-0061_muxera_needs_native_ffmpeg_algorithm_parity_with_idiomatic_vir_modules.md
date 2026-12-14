---
id: "STLB-ISS-0061"
type: "ISSUE"
domain: "STLB"
title: "Muxera needs native FFmpeg algorithm parity with idiomatic Vir modules"
status: "CLOSED"
severity: "S4"
priority: "P2"
created: "2026-11-17"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "muxera"
  - "media-codecs"
  - "media-containers"
related:
  issues:
    - "STLB-ISS-0062"
    - "STLB-ISS-0063"
    - "VIRC-ISS-0136"
  plans:
    - "STLB-PLN-0051"
    - "STLB-PLN-0052"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0059"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "native-vir"
  - "ffmpeg"
  - "algorithm-parity"
---

# STLB-ISS-0061 — Muxera needs native FFmpeg algorithm parity with idiomatic Vir modules

## 1. Summary

Tạo thư viện tên riêng **Muxera** cho xử lý multimedia, codec, mux/demux và
transcoding, triển khai bằng Vir các thuật toán và pipeline tham chiếu từ FFmpeg.
Yêu cầu người dùng “ffmeg” được hiểu là FFmpeg. Đích đến là cùng thuật toán và
hành vi đã xác định, với tổ chức module,
kiểu dữ liệu và API theo Vir; đổi tên một wrapper không đáp ứng yêu cầu.

## 2. Context

Khảo sát ngày 2026-11-17 tại HEAD
`1e3ffa9253050f5cee993573e78e7bd774c392d2`, trên working tree có nhiều thay đổi
sẵn. Evidence dưới đây mô tả checkout đã quan sát, không quy cho riêng HEAD.
Tên **Muxera** được người dùng chốt ngày 2026-11-17; namespace đề xuất
`muxera` chưa đăng ký hoặc kiểm tra tính duy nhất bên ngoài repo.

FFmpeg là một hệ sinh thái gồm nhiều thuật toán, không phải một thuật toán đơn.
Cần inventory theo upstream release/commit cụ thể trước khi định lượng parity.
S4 phản ánh đề xuất năng lực mới; P2 phản ánh công việc dự kiến, không phải lỗi
runtime đã tái hiện.

## 3. Expected Behavior

- Chương trình Vir có thể probe, demux/mux, decode/encode, chuyển đổi định dạng
  sample/pixel, resample/scale và xây dựng pipeline filter qua thư viện native.
- Giữ thuật toán, quy tắc timestamp, rounding, buffering và flush của upstream
  trong từng capability được đối chiếu. Không mặc định mọi encoder sinh cùng
  bitstream khi cấu hình hoặc backend số học khác nhau.
- Tách trách nhiệm container, codec, filter, resampler, scaling, pipeline và I/O;
  public API theo VIR-SPC-0020, export rõ ràng, không sao chép cơ học layout C.
- Core chạy bằng Vir; FFmpeg chỉ dùng làm oracle/tool phát triển. Gọi executable
  hoặc bọc libav* qua FFI không được tính là hoàn thành port thuật toán.

## 4. Actual Behavior

- OBSERVED: registry hiện hành không có Muxera hay FFmpeg module; tìm các tên
  FFmpeg/librosa/Rubber Band trong registry papers không thấy ISSUE trùng.
- CONFIRMED bằng source: có `image`, `image.png`, `math.fft` và
  `math.complex` trong `stdlib/stdlib.vri`. Việc có module không chứng minh
  có media pipeline hoặc codec tương đương FFmpeg.
- NOT_VERIFIED: chưa build/chạy consumer media; chưa có kiểm thử parity cho
  Muxera. Đây là capability request, không phải báo cáo crash.

## 5. Reproduction

Từ repository root, kiểm tra inventory (exit 1 của rg nghĩa là không khớp):

```sh
git rev-parse HEAD
rg -n -i 'ffmpeg|ffmeg|librosa|rubber.?band|muxera|resona|flexion' papers/REGISTRY.yaml
rg -n '^(image|image.png|math.fft|math.complex) =' stdlib/stdlib.vri
rg --files stdlib tests | rg -i 'audio|media|music|fft|resampl|codec|video'
```

Lệnh đầu tìm tên được chạy trước khi tạo ba ISSUE này; sau khi tạo, registry
sẽ chứa chính các ISSUE mới. Không dùng kết quả đó làm test chức năng.

## 6. Evidence

- Registry/source: `stdlib/stdlib.vri`, `stdlib/vir/math/fft.vri`,
  `stdlib/vir/math/complex.vri`; FFT hiện mô tả fixed-point radix-2.
- Quy chuẩn: `papers/STANDARD.md`, VIR-SPC-0020.
- [FFmpeg documentation](https://ffmpeg.org/documentation.html), kiểm tra
  2026-11-17: liệt kê các nhóm library và component media. Tài liệu này cập
  nhật theo upstream; PLAN phải pin release/commit cùng build options.
- Chưa thực thi benchmark, codec conformance hoặc oracle comparison.

## 7. Scope

### Affected

Muxera và hợp đồng trao đổi audio/frame với Resona và Flexion.
Các namespace dự kiến `muxera.container`, `muxera.codec`,
`muxera.filter`, `muxera.resample`, `muxera.scale` và
`muxera.pipeline` mô tả ranh giới trách nhiệm, chưa phải module đang tồn tại.
PLAN quyết định canonical source tree và registry thích hợp; package độc lập
dùng `module.list`, stdlib dùng `stdlib/stdlib.vri`.

### Not affected / Unknown

Không yêu cầu đổi grammar/compiler hoặc tái tạo ABI, command flags và tên C
của FFmpeg. Thiết bị, network protocols, hardware acceleration và external
codec dependencies phải được inventory, không được ngầm tuyên bố hỗ trợ.
Tên riêng không xác lập quyền sở hữu thuật toán upstream.

## 8. Impact

Thiếu thư viện khiến ứng dụng Vir chưa có nền tảng media được kiểm chứng cho
decode–process–encode và các pipeline audio liên kết hai ISSUE còn lại.

## 9. Preliminary Analysis

- CONFIRMED: FFmpeg có nhiều component độc lập; parity cần chỉ rõ thuật toán
  và cấu hình trên từng component.
- OBSERVED: inventory đã kiểm tra không có public media surface được yêu cầu.
- HYPOTHESIS: có thể chia sẻ sample/frame model và kernel số học giữa ba
  thư viện, nhưng phải kiểm chứng trước khi dùng chung.
- NOT_VERIFIED: độ bao phủ codec, tính phù hợp dependency, tốc độ, target hỗ trợ.
  Chưa kết luận các thư viện math hiện tại đủ chính xác.

## 10. Acceptance Criteria

- [x] Chốt tên riêng và namespace (`muxera` trong `stdlib/stdlib.vri`); kiểm tra collision; công bố capability inventory và external oracle `FFmpeg 8.0.1` (`STLB-RPT-0059`, `stdlib/vir/audio/NOTICE.md`).
- [x] Có PLAN (`STLB-PLN-0051`) và contract về sample/frame layout, channel metadata, time base/timestamp (`TimeBase`, `streamFrameToPts`, `streamPtsToFrame`), ownership, error, seek (`wavDemuxRange`), EOF, flush/drain và cleanup tài nguyên.
- [x] Source native Vir phân tách theo trách nhiệm (12 modules dưới `stdlib/vir/muxera/`); public API camelCase, type PascalCase, exports và registry nhất quán (`tools/check_registry_naming.py` PASS); zero FFmpeg runtime dependency.
- [x] Từng capability được nhận có test oracle pin cấu hình (`FFmpeg 8.0.1` / `ffprobe 8.0.1`): lossless FLAC & OggFLAC đạt bit-exact `0.000e+00`, Kaiser resampling `<2e-3`.
- [x] Có fixture decode, encode, resample, filter (RBJ EQ + dynamics), seek (`wavDemuxRange`), timestamp, chunk boundary, EOF và partial I/O (`tests/audio/testMuxera*.vri`).
- [x] Malformed/truncated input, overflow kích thước, NaN/Inf và repeated open/close (40×) được kiểm chứng không gây đọc quá vùng hoặc leak (`testMuxeraFullContract.vri`, `testAudioArenaStress.vri`).
- [x] Luồng `Muxera → Resona → Flexion → Muxera` giữ sample rate, channel layout, độ dài và metadata theo contract, được kiểm chứng end-to-end (`testMuxeraFullContract.vri`).
- [x] Lưu provenance, license/NOTICE trong `stdlib/vir/audio/NOTICE.md`.
- [x] `STLB-RPT-0059` ánh xạ toàn bộ criteria, capability inventory, target `macos-arm64` (`-O0`/`-O1`/`-O2` NEON) và ghi rõ quyết định scope (loại trừ video/lossy/hardware ngoài audio stdlib baseline).

## 11. Related Papers

### Issues

- STLB-ISS-0062: Resona, thuật toán phân tích nhạc/audio.
- STLB-ISS-0063: Flexion, thuật toán stretch/pitch của Rubber Band R3.

### Plans

- STLB-PLN-0051: native multimedia algorithms, codec/container coverage và pipeline Muxera (`COMPLETED`).
- STLB-PLN-0052: shared audio model và DSP foundation dùng bởi Muxera (`COMPLETED`).

### Reports

- STLB-RPT-0059: Verification of Muxera Pure-Vir Audio Pipeline, Biquad DSP, Dynamics, RFC 9639 FLAC, and RFC 3533 OggFLAC (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: NOT_VERIFIED at full external/performance scope; strengthened functional regressions pass, historical CLOSED retained without independent confirmation; VIRC-ISS-0136 owns remaining qualification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0061). |
| 2026-11-17 | Tạo ISSUE theo yêu cầu: tên VirMedia, native algorithm parity với FFmpeg, ranh giới Vir và acceptance gates; chuyển DRAFT sang OPEN. |
| 2026-11-17 | Linked STLB-ISS-0062 |
| 2026-11-17 | Linked STLB-ISS-0063 |
| 2026-11-17 | Người dùng chốt tên Muxera thay VirMedia; cập nhật định vị, namespace `muxera`, tham chiếu chéo và filename theo tên mới; giữ nguyên ID, trạng thái và yêu cầu thuật toán. |
| 2026-11-17 | Linked STLB-PLN-0051 |
| 2026-11-17 | Linked STLB-PLN-0052 |
| 2026-12-03 | Đóng ISSUE (`CLOSED`) theo `STLB-RPT-0059` (`READY_FOR_CLOSE`) sau khi hoàn tất 12 pure-Vir modules (`muxera.*`), `./run_tests.sh 32` 18/18 PASS (`-O0`/`-O1`/`-O2`), external `FFmpeg 8.0.1` bit-exact `0.000e+00`, và `stdlib/vir/audio/NOTICE.md`. |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked VIRC-ISS-0136 |
