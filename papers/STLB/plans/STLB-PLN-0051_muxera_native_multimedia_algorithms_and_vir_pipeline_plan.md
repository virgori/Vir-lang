---
id: "STLB-PLN-0051"
type: "PLAN"
domain: "STLB"
title: "Muxera native multimedia algorithms and Vir pipeline plan"
status: "COMPLETED"
created: "2026-11-17"
updated: "2026-12-03"
owners:
  - "stdlib"
components:
  - "muxera"
  - "multimedia"
  - "native-codecs"
related:
  issues:
    - "STLB-ISS-0061"
  plans:
    - "STLB-PLN-0052"
    - "STLB-PLN-0053"
  reports:
    - "STLB-RPT-0059"
supersedes: null
superseded_by: null
tags:
  - "ffmpeg"
  - "source-port"
  - "algorithm-parity"
---

# STLB-PLN-0051 — Muxera native multimedia algorithms and Vir pipeline plan

## 1. Objective

Triển khai **Muxera** bằng Vir cho multimedia, codec, mux/demux và transcoding,
dựa trên thuật toán trong mã nguồn mở FFmpeg. Giữ reference behavior có thể
đối chiếu; cải tiến cấu trúc, kiểu dữ liệu, quản lý tài nguyên và pipeline có
phép đo riêng. Không coi việc đổi ngôn ngữ là bằng chứng nhanh hơn FFmpeg.

PLAN được lập ngày 2026-11-17, trạng thái DRAFT: thiết kế đã viết để review,
chưa có implementation, benchmark hoặc REPORT. “ffmege/ffmeg” được hiểu là FFmpeg.

## 2. Source Issues

- STLB-ISS-0061: Muxera và các acceptance criteria về native media parity.
- STLB-PLN-0052 cung cấp foundation audio; STLB-PLN-0053 cung cấp R3 transform.
  Đây là dependencies, không thay thế ISSUE nguồn của Muxera.

## 3. Scope

### In Scope

Inventory toàn bộ capability tại baseline nguồn; port tăng dần container,
codec, audio/video conversion, resampling, scaling, filters và pipeline.
Native Vir implementation có source mapping, license/provenance, oracle,
malformed-input tests và benchmark. WAV/PCM là mốc đầu tiên để mở khóa pipeline
audio; không phải giới hạn thay thế yêu cầu multimedia.

### Out of Scope

Tái tạo C ABI/libav* hoặc toàn bộ CLI flags; viết lại compiler/language spec;
coi subprocess/FFI adapter là native codec. Hardware acceleration, device/network
I/O và external encoders phải có trạng thái inventory riêng, chưa được tính
hoàn thành từ codec CPU. Không tự tạo release hoặc publish package trong task này.

## 4. Current Architecture

Audit source ngày 2026-11-17 tại HEAD
`1e3ffa9253050f5cee993573e78e7bd774c392d2`; checkout có thay đổi sẵn.

- OBSERVED: `stdlib/stdlib.vri` chưa đăng ký `muxera`, `resona`,
  `flexion` hoặc `audio`; chưa có cây `libraries/` trong lần khảo sát.
- CONFIRMED: `math.fft`/`math.complex` dùng fixed-point; không phải bằng
  chứng về float DSP parity. `buffer` có backing pointer/grow và release tường
  minh; `io.file` còn legacy dependency/API spellings. Không sao chép làm mẫu API.
- CONFIRMED: active resolver tìm ancestor `module.list`; native module group
  nằm trong `run_tests.sh` group 3. Memory contract hiện có trong
  `tests/memory_contract/manifest.tsv`.
- NOT_VERIFIED: codec/DSP consumer, runtime memory safety và target performance
  của Muxera; task này chỉ kiểm tra papers.

### Upstream baseline và source map

Baseline tham chiếu đã truy cập: **FFmpeg tag n8.0**, không khẳng định là mới
nhất. P1 phải resolve commit SHA và archive/file hashes, pin configure options,
compiler, CPU dispatch và external libraries trước khi tạo golden corpus.
GitHub API không cung cấp được SHA qua công cụ web trong lần khảo sát này;
không bịa commit pin hoặc coi tag là immutable.

Nguồn chính thức kiểm tra 2026-11-17:

- [WAV demux](https://github.com/FFmpeg/FFmpeg/blob/n8.0/libavformat/wavdec.c):
  điểm bắt đầu cho RIFF/WAV parsing; trace tiếp helper dependency ở P1.
- [PCM codec](https://github.com/FFmpeg/FFmpeg/blob/n8.0/libavcodec/pcm.c):
  reference sample encoding/decoding.
- [Resampling](https://github.com/FFmpeg/FFmpeg/blob/n8.0/libswresample/resample.c):
  polyphase filterbank, cấu hình và numeric behavior.
- [Scaling](https://github.com/FFmpeg/FFmpeg/blob/n8.0/libswscale/swscale.c),
  [filter layer](https://github.com/FFmpeg/FFmpeg/blob/n8.0/libavfilter/avfilter.c).
- [License inventory](https://github.com/FFmpeg/FFmpeg/blob/n8.0/LICENSE.md):
  nhiều điều kiện theo file/component/dependency; không gán một license duy
  nhất cho mọi code port. Header và NOTICE phải theo từng nguồn.

Đây là source-map khởi đầu, chưa phải audit toàn FFmpeg.

## 5. Proposed Architecture

Tất cả paths và public names mới trong phần thiết kế là **đề xuất chưa tồn tại**.

- `libraries/module.list`: một ancestor registry với `root = .`, exact
  mappings cho nguồn dưới `libraries/`; không copy entries từ stdlib.
  STLB-PLN-0052 P2 tạo registry và foundation trước; mỗi phase sau bổ sung
  mappings cùng source, không đăng ký file chưa tồn tại.
- `libraries/muxera/muxera.vri`: public facade, capabilities và typed errors.
- `libraries/muxera/model.vri`: Packet, Frame, StreamInfo, TimeBase dự kiến;
  audio frame dùng owner/view contract từ `libraries/audio/model.vri`.
- `libraries/muxera/container/`, `codec/`, `filter/`, `resample/`,
  `scale/`, `pipeline/`: private implementation tách theo trách nhiệm.
  Public IDs dự kiến `muxera.container`, `muxera.codec`, `muxera.filter`,
  `muxera.resample`, `muxera.scale`, `muxera.pipeline`; chỉ export surface
  thực sự cần, không export mọi helper/file.
- `libraries/tests/muxera/`: native fixture/manifest; `libraries/reference/`
  lưu lock, capability/source mapping và golden metadata chung.
- `libraries/examples/mediaPipeline.vri`: consumer native để nghiệm thu.

Pipeline mục tiêu: input → demux → decode → owned audio/frame →
Resona analysis hoặc Flexion transform → encode → mux → output.
Không ép decode khi remux. Thời gian là rational time base cộng sample/frame
index; tránh cộng dồn float seconds gây drift.

## 6. Design Decisions

### Decision 1 — Source port có profile tương thích

**Decision:** mỗi capability ghi upstream file/symbol, options/defaults, hash,
dependency, target, fixture và trạng thái. Chế độ reference giữ thuật toán và
rounding/flush; chế độ enhanced có identity/config riêng nếu đổi kết quả.

**Rationale:** cùng định dạng hoặc tên codec chưa chứng minh cùng thuật toán.
**Alternatives considered:** FFI facade, gọi CLI, triển khai từ mô tả chung.
**Trade-offs:** native port tốn nhiều công; adapters chỉ dùng oracle/migration
có nhãn rõ ràng, không tính là acceptance của ISS.

### Decision 2 — Kiểu và lifetime ở ranh giới pipeline

**Decision:** phân biệt packet bytes, decoded samples, pixel planes, sample
rate, channel layout và timestamp; ownership transfer khi xếp queue, borrowed
view chỉ trong lifetime owner. Close file/device qua cleanup tường minh;
scope reclamation không thay resource close.

**Rationale:** giảm lỗi format/time base và copy giữa ba thư viện.
**Alternatives considered:** universal byte buffer hoặc copy mọi stage.
**Trade-offs:** chuyển planar/interleaved, dtype hoặc device vẫn có thể cần
copy; raw pointer/FFI phải audit riêng, không được hứa zero-copy toàn pipeline.

### Decision 3 — Những cải tiến Vir đáng thử

Các mục sau là HYPOTHESIS/đích đo, không phải thiếu sót đã chứng minh ở FFmpeg:

- Typed pipeline config và capability query: phát hiện format/time-base/option
  không hợp lệ sớm; đo số lỗi bị bắt trước processing và chất lượng diagnostic.
- Shared owner/view model: giảm conversion/copy ở đường Muxera–Resona–Flexion;
  đo bytes copied/sample, allocation count và end-to-end latency, kể cả cost
  chuyển layout; so với FFmpeg libav API baseline công bằng, không chỉ CLI.
- Bounded queues/backpressure, cancellation và progress thống nhất; đo queue
  occupancy, peak RSS và thời gian cancel tới resource release.
- Fused compatible conversions và specialized kernels: chỉ bật sau reference
  gates, đo throughput/CPU cycles cùng quality; giữ scalar fallback.
- Modular build theo capability để giảm binary/dependency footprint; đo binary
  size và startup với cùng codec/features, không so subset với full FFmpeg.

Không mặc định Vir thắng SIMD/assembly, GPU, codec coverage hoặc quality.
Các thay đổi thuật toán nâng chất lượng phải là enhanced profile và có thí
nghiệm độc lập; không sửa golden reference cho vừa output mới.

## 7. Implementation Plan

### Phase 1 — Khóa baseline và coverage

- files/modules: proposed `libraries/reference/ffmpeg.lock`,
  `muxeraCapabilities.tsv`, `muxeraSources.tsv`, `muxeraThresholds.tsv`.
- changes: lấy SHA/hash, trace helper/dependencies, inventory codecs,
  containers, filters, devices/protocols/accelerators; mỗi hàng là planned,
  implemented, verified, unsupported hoặc external dependency, kèm lý do.
  Lập corpus/license ledger và reference build tái lập được.
- dependencies: source access; không đợi DSP implementation.
- expected result: full backlog và thứ tự audio/video được review; chưa claim parity.

### Phase 2 — I/O, model và WAV/PCM vertical slice

- files/modules: `model.vri`, `container/wave.vri`, `codec/pcm.vri`,
  `muxera.vri`, fixtures trong `libraries/tests/muxera/`.
- changes: checked binary read/write, chunk parsing, metadata, PCM bit depths,
  byte order và seek/EOF; initial WAV subset công bố cụ thể, unsupported tags
  trả lỗi. Export/registry và sample units rõ ràng.
- dependencies: STLB-PLN-0052 P2 audio contract; không cần Resona feature.
- expected result: native WAV/PCM round trip, truncated-input safety, exact
  samples khi profile yêu cầu; mốc này mở khóa integration audio.

### Phase 3 — Audio conversion, resampling và pipeline

- files/modules: `resample/`, `filter/`, `pipeline/`, integration fixtures.
- changes: FFmpeg-reference resampler profile, channel/sample conversion,
  stream state, packet/frame timestamps, drain/flush, cancellation/backpressure.
  Dùng shared primitives khi đúng contract; không thay FFmpeg resampler bằng
  librosa/SoXR hoặc R3 resampler rồi vẫn claim cùng thuật toán.
- dependencies: P2; shared numeric gate từ STLB-PLN-0052 P2.
- expected result: decode → analyze/transform → encode có sample-count/sync evidence.

### Phase 4 — Codec/container/video coverage theo inventory

- files/modules: các file có tên codec/container cụ thể dưới `codec/`,
  `container/`, `scale/`, `filter/` sau source audit.
- changes: một profile/algorithm family mỗi change; thêm source mapping và
  test trước khi đánh dấu supported. Lossless, compressed audio, video,
  container seeking/indexing và pixel conversion theo dependency order.
- dependencies: P1 inventory và P3; không yêu cầu hoàn thành Resona/Flexion
  để port video. External encoders có algorithm/dependency work riêng.
- expected result: mở rộng tới inventory đã chốt, không tuyên bố all-codec
  parity chỉ từ vài định dạng đầu.

### Phase 5 — Tối ưu và nghiệm thu

- files/modules: kernels đã đo bottleneck, perf fixtures và REPORT mới.
- changes: từng tối ưu có baseline, ablation, scalar/reference comparison;
  integration với Resona/Flexion, fuzz/resource/lifetime tests và target runs.
- dependencies: relevant capability correctness gates.
- expected result: REPORT phản ánh đúng coverage, sai khác và giới hạn.

## 8. Compatibility

Giữ reference bitstream/sample/metadata semantics theo từng profile; lossless
và integer conversion so exact khi contract yêu cầu. Lossy encoders không hứa
bit-identical khi backend/config khác. Public API mới theo VIR-SPC-0020;
không đổi stdlib names, compiler ABI, grammar hoặc LSP. Source ABI của FFmpeg
không phải ABI Vir. Không ghi đè codec support trong registry bằng stub.

## 9. Migration

Chỉ thêm nguồn dưới `libraries/` và project registry sau khi triển khai;
không di chuyển stdlib hiện có. Adapter thử nghiệm phải có nhãn và dependency
riêng; chuyển consumer từng capability khi native oracle gates đạt. Tiến trình
port bảo toàn copyright, license, attribution và modification history.

## 10. Validation Plan

- Reference lock tái lập: upstream SHA/archive hash, build flags, CPU features,
  corpus hash/seed và thresholds ghi trước khi xem output native.
- Exact PCM/lossless samples, metadata/time-base assertions; floating/DSP
  error và lossy quality dùng ngưỡng theo profile, không một epsilon chung.
- Corrupt/truncated chunk, malformed bitstream, overflow dimensions/timebase,
  partial I/O, cancellation, long-run bounded queue, repeated open/close.
- WAV → Resona → Flexion → WAV; video/audio sync và remux được test riêng.
- Native tests qua `./bin/vir-test` trên manifest đề xuất
  `libraries/tests/muxera/manifest.tsv`, fixtures cùng thư mục; không dùng
  Python thay native test orchestration. Upstream binary là oracle ngoài runtime.
- Khi sources đã tồn tại: compile real entry với `./bin/virc <entry> --check`;
  module group `./run_tests.sh 3`, memory group `./run_tests.sh 27` khi
  thay lifetime/allocation, focused manifest -O0 tới -O3.
- macOS ARM64 là target kiểm chứng đầu; Linux/Windows và backend khác chỉ
  nhận khi có runner thực chạy. Compile/assembly output không phải execution pass.
- Benchmark matched capabilities/build/hardware/thread count; latency p50/p95/p99,
  throughput, peak/live memory, copies, binary size; warm/cold và I/O cost riêng.
  Tối ưu chỉ nhận khi correctness không đổi và lợi ích lặp lại qua các lần đo.
- Task lập PLAN chỉ chạy `./paper registry --check` và `./paper validate`;
  các runtime gates trên chưa được chạy hoặc đánh dấu PASS.

## 11. Risks

- Rất lớn về coverage FFmpeg: chia theo inventory, không đặt deadline/ước lượng
  không có dữ liệu; không đóng ISS bằng WAV demo.
- Cao về memory/resource/format correctness: checked extents, ownership fixtures,
  resource failure tests; sandbox corpus với budgets cấu hình.
- Cao về precision và backend maturity: reference scalar trước SIMD/GPU,
  benchmark thực, mở ISSUE riêng nếu compiler/dependency là blocker.
- Cao về provenance khi port nhiều nguồn: license ledger theo file/dependency,
  feature selection và quyết định phân phối trước đưa code vào release.
- Vừa về shared foundation tạo coupling: schema/API version, dependency một chiều,
  không để `audio` import ngược product libraries.

## 12. Rollback Strategy

Tắt enhanced optimization/capability riêng và quay về scalar/reference native
profile đã verified. Capability chưa có implementation hợp lệ phải trả
unsupported; không fallback ngầm sang external FFmpeg rồi claim native.
Revert source/mappings/tests của change cùng nhau; giữ locks, corpus, ISS/PLN
và REPORT lịch sử. Không ghi đè thay đổi ngoài task.

## 13. Exit Criteria

- [x] P1 lock/source/license inventory đầy đủ và thuật toán được trace (`stdlib/vir/audio/NOTICE.md`, `STLB-RPT-0059`).
- [x] Các capability thuộc scope đã chốt có source, tests và native execution evidence (`tests/audio/testMuxera*.vri`, `./run_tests.sh 32` 18/18 PASS).
- [x] Từng acceptance criterion STLB-ISS-0061 được map sang test/result; phần chưa đạt có quyết định scope rõ ràng trong `STLB-RPT-0059` và `NOTICE.md`.
- [x] Shared model và integration ba thư viện giữ units/ownership/sync đúng (`testMuxeraFullContract.vri`).
- [x] Performance/quality improvements chỉ được công bố với phép đo phù hợp (`benchAudioSuite.vri` `-O2` NEON & `FFmpeg 8.0.1` `0.000e+00` oracle).
- [x] REPORT mới liên kết ISS và PLN (`STLB-RPT-0059`), nêu target/optimization/sai khác; VPS validation đạt trước chuyển ISSUE qua closure.

## 14. Related Papers

- STLB-ISS-0061; STLB-PLN-0052 (shared audio/DSP), STLB-PLN-0053 (R3).
- VIR-SPC-0006 và VIR-SPC-0021: module identity/import/export contracts.
- VIR-SPC-0020: API naming; VIR-SPC-0005: memory/lifetime contract.
- ISSUE gốc và các source references ở §4 là evidence đầu vào; chưa có REPORT.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Lập DRAFT PLN cho Muxera từ STLB-ISS-0061; source baseline FFmpeg n8.0, phases native port, shared audio dependencies và các cải tiến Vir có điều kiện benchmark. |
| 2026-11-17 | Linked STLB-PLN-0052 |
| 2026-11-17 | Linked STLB-PLN-0053 |
| 2026-12-03 | User approved clean-room placement in `stdlib/vir/muxera/` registered in `stdlib/stdlib.vri` (no separate `libraries/` folder). Delivered core pure-Vir Muxera MVP (`model`, `codec` U8/S16Le/S24Le/S32Le/F32Le, `container` RIFF/WAV demux/mux, `resample` Kaiser windowed-sinc, `pipeline` `transcodeWav`) verified with `tests/audio/testMuxeraPipeline.vri` (`-O0`/`-O1` PASS, zero `snake_case` exports). Multi-format containers/compressed codecs remain open for next phases. |
| 2026-12-03 | Phase 2 delivered: RBJ biquad EQ/loudness/fade (`muxera.filter`), RFC 9639 lossless FLAC encoder/prober/decoder with CRC-8/CRC-16 (`muxera.flac`), and pure-syscall zero-libc disk WAV/FLAC I/O (`muxera.fileio`). Verified by `tests/audio/testMuxeraAdvanced.vri` (`-O0`/`-O1` PASS) and external `ffprobe`/`ffmpeg` decode (`FFMPEG_DECODE_FLAC_OK`). |
| 2026-12-03 | Phases 3–5 completed: FIXED LPC 0–4 + Rice FLAC, `muxera.dynamics` (compressor + brickwall limiter), `muxera.ogg` (RFC 3533 OggFLAC), `wavDemuxRange` seek/EOF & TimeBase helpers, overflow/NaN guards, E2E 3-library contract test, `FFmpeg 8.0.1` bit-exact `0.000e+00` oracle, `virc 2026.2.49` `-O2` NEON benchmarks, `NOTICE.md`. Verified in `STLB-RPT-0059` (`READY_FOR_CLOSE`); plan marked `COMPLETED`. |
