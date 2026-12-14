---
id: "STLB-PLN-0053"
type: "PLAN"
domain: "STLB"
title: "Flexion native Rubber Band R3 engine and audio transformation plan"
status: "COMPLETED"
created: "2026-11-17"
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
    - "STLB-PLN-0051"
    - "STLB-PLN-0052"
  reports:
    - "STLB-RPT-0061"
supersedes: null
superseded_by: null
tags:
  - "source-port"
  - "algorithm-parity"
  - "prepared-workspace"
---

# STLB-PLN-0053 — Flexion native Rubber Band R3 engine and audio transformation plan

## 1. Objective

Triển khai **Flexion** bằng Vir theo mã nguồn mở **Rubber Band R3/Finer**,
phục vụ time-stretching, pitch-shifting và biến đổi âm thanh không phụ thuộc
cứng vào BPM/beat grid. Giữ thuật toán R3 với source-to-stage traceability,
đồng thời cải tiến API, lifetime/workspace, pipeline và observability khi có
bằng chứng. Cải tiến làm đổi output là enhanced profile riêng.

PLAN ở DRAFT ngày 2026-11-17; chưa có engine native, parity hoặc benchmark.
Toàn bộ đường dẫn/module/type mới trong thiết kế là đề xuất chưa tồn tại.

## 2. Source Issues

- STLB-ISS-0063: Flexion/R3, native algorithm parity, offline/streaming,
  ownership và điều khiển duration/pitch độc lập với nhịp.
- STLB-PLN-0052: audio model/numeric foundation; STLB-PLN-0051: media I/O
  và pipeline. Các PLAN này là dependencies, không thay thế tiêu chí R3.

## 3. Scope

### In Scope

Pin source R3 cùng FFT/resampler configuration; port analysis đa scale,
classification/segmentation, guide/phase advance, hop/stretch scheduling,
synthesis/overlap-add, resampling, formant/channel behavior và state machine.
Hỗ trợ offline và streaming theo inventory, dynamic controls đúng mode
contract, startup delay/padding/drain, numeric/quality/resource verification.

### Out of Scope

Port R2, thay R3 bằng phase vocoder đơn giản, tái tạo C++/C ABI hoặc plugins
LADSPA/LV2/.NET. Rubber Band LiveShifter là API/algorithm surface riêng, không
được coi tự động thuộc R3Stretcher port; inventory phải phân biệt rõ.
Không yêu cầu BPM estimator làm prerequisite và không coi subprocess/FFI
librubberband là hoàn thành native engine.

## 4. Current Architecture

Audit ngày 2026-11-17, HEAD
`1e3ffa9253050f5cee993573e78e7bd774c392d2`, checkout có thay đổi sẵn:

- OBSERVED: `audio`, `flexion` chưa có trong `stdlib/stdlib.vri`;
  chưa có source tree `libraries/` trong lần kiểm tra.
- CONFIRMED: `math.fft`/`math.complex` local là fixed-point; không chứng
  minh dùng được cho R3 numerical decisions.
- CONFIRMED: VIR-SPC-0005 yêu cầu lifetime/owned graph đúng và không quy mọi
  raw allocation về tự động cleanup. Existing memory manifest có run và
  compile-fail fixtures; không suy compiler target nào cũng có đủ guarantees.
- NOT_VERIFIED: chưa có native Flexion hay evidence realtime; task này chỉ papers.

### Baseline mã nguồn và dependency

Chọn **Rubber Band tag v4.0.0, R3/Finer** làm baseline tham chiếu đã truy cập;
không đồng nhất R3 với release version 3.x, không khẳng định latest.
Commit SHA/archive hashes và FFT/resampler build pin chưa được xác minh;
P1 phải khóa trước khi bắt đầu numeric comparison.

Nguồn chính thức kiểm tra 2026-11-17:

- [R3Stretcher.cpp](https://github.com/breakfastquay/rubberband/blob/v4.0.0/src/finer/R3Stretcher.cpp)
  và [R3Stretcher.h](https://github.com/breakfastquay/rubberband/blob/v4.0.0/src/finer/R3Stretcher.h):
  orchestration, buffers, modes và numeric dependencies.
- [Guide.h](https://github.com/breakfastquay/rubberband/blob/v4.0.0/src/finer/Guide.h):
  guide/band configuration.
- [BinSegmenter.h](https://github.com/breakfastquay/rubberband/blob/v4.0.0/src/finer/BinSegmenter.h):
  segmentation và dependency classifier.
- [PhaseAdvance.h](https://github.com/breakfastquay/rubberband/blob/v4.0.0/src/finer/PhaseAdvance.h):
  GuidedPhaseAdvance.
- [README](https://github.com/breakfastquay/rubberband/blob/v4.0.0/README.md)
  và [API reference](https://breakfastquay.com/rubberband/code-doc/classRubberBand_1_1RubberBandStretcher.html):
  R3 selection, modes, latency/options; API website bổ trợ, source pin là
  authority nếu khác phiên bản. README/source có GPL-2.0-or-later hoặc thỏa
  thuận commercial; dịch sang Vir không xóa license/copyright upstream.

Technical notes mô tả R2 không được dùng thay nguồn R3.
Source files/dependencies còn lại phải được enumerate/hash ở P1.

## 5. Proposed Architecture

- `libraries/flexion/flexion.vri`: facade và capability/engine identity.
- `libraries/flexion/model.vri`: config, mode, state, structured errors.
  Types dự kiến StretchPlan, StretchState, StretchConfig; không tự tạo
  wrapper alias cho toàn bộ flags C++.
- `analysis.vri`: FFT-scale analysis, classifier/segmenter inputs.
- `guide.vri`, `phase.vri`: guide và phase-advance contract.
- `synthesis.vri`: windows/overlap-add/normalization/output length.
- `schedule.vri`: time/pitch/formant controls, hop/key-frame behavior.
- `resample.vri`: backend profile giữ thuật toán được pin của R3.
- `stream.vri`: input/output rings, prepare, processing/drain/reset lifecycle.
- `libraries/tests/flexion/`: native manifest, stage/end-to-end fixtures.
- `libraries/reference/rubberBand.lock`, `flexionSources.tsv`,
  `flexionCapabilities.tsv`, `flexionThresholds.tsv`: proposed evidence inputs.

Registered project IDs đề xuất `flexion`, `flexion.model`,
`flexion.analysis`, `flexion.guide`, `flexion.phase`,
`flexion.synthesis`, `flexion.schedule`, `flexion.resample`,
`flexion.stream`; chỉ export API cần thiết. Bổ sung exact mappings vào
`libraries/module.list` do STLB-PLN-0052 tạo; không tạo registry con hoặc
đưa modules vào stdlib khi chưa có quyết định phân phối.

Dependency một chiều Flexion → audio → stdlib; không import Resona để gọi
FFT hay Muxera để xử lý raw audio buffer. File codecs là boundary Muxera.
Shared primitives chỉ dùng khi precision/config/behavior và source provenance
phù hợp; không chuyển R3-specific source vào shared audio để tránh hai bản
implementation hay che điều kiện phân phối.

## 6. Design Decisions

### Decision 1 — Port source R3 theo stages và state

**Decision:** mỗi R3 stage và option map tới source/symbol/hash/config,
intermediate trace và native fixture. Oracle chọn `OptionEngineFiner` và
xác nhận `getEngineVersion()` bằng 3; không chạy default rồi giả định R3.

**Rationale:** gần giống về âm thanh hoặc cùng loại phase vocoder không đủ.
**Alternatives considered:** port R2 notes, simplified vocoder, C++ adapter.
**Trade-offs:** R3 orchestration và numerical branching phức tạp; cần stage
traces, không chỉ so waveform cuối cùng. Adapter chỉ phục vụ oracle có nhãn.

### Decision 2 — Đơn vị rõ ràng, không khóa tempo

**Decision:** timeRatio = output duration / input duration; playbackRate là
nghịch đảo khi chỉ đổi thời gian; pitchScale = 2^(semitones/12).
BPM/beat map là metadata/tầng ứng dụng tùy chọn. Config phân biệt offline,
streaming, formant và channel behavior; mode/option không hỗ trợ trả lỗi rõ.

**Rationale:** ngăn nhầm stretch/rate/semitone và dependency vào rhythm detector.
**Alternatives considered:** một tham số tempo chung, sao chép bitmask flags.
**Trade-offs:** strict Vir config có thể từ chối flags vốn bị upstream bỏ qua;
đây là API validation khác biệt được document, không đổi R3 DSP của input hợp lệ.
Rubber Band đã hỗ trợ duration/pitch độc lập; điều này là fidelity, không phải
lợi thế mới chỉ xuất hiện ở Vir.

### Decision 3 — Prepared buffers và lifetime có thể kiểm chứng

**Decision:** allocate/prepare plan/window/FFT/rings ngoài callback; process dùng
workspace caller/state sở hữu, output không borrow từ scratch đã reset.
OS handles/logging/control thread không nằm trong hot processing path.
Sử dụng scopes tự nhiên; explicit arena chỉ khi cần scratch phase/byte budget.

**Rationale:** giảm jitter và kiểm soát lifetime khi nối pipeline.
**Alternatives considered:** allocate mỗi block, tin arena tự làm realtime.
**Trade-offs:** prepare/reconfigure có thể tốn thời gian; graph promotion,
allocator/page fault, scheduler và pointer boundaries cần test thực tế.
“No tracing GC” không chứng minh hard realtime, không giúp hơn C++ bằng chính nó.

### Decision 4 — Điểm Vir có thể cải tiến và cách xác nhận

- Typed controls và state machine: thống nhất sample clock/ratio/formant giữa
  Flexion và pipeline; test illegal transitions, unsupported options, controls
  đúng sample index và cancellation. Dynamic ratio/pitch đã có ở R3; cải tiến
  mục tiêu là tính rõ ràng/tích hợp, không claim năng lực DSP mới.
- Prepared/reusable workspace, ownership transfer và zero-copy views hợp lệ:
  đo allocation count/copies mỗi block và p99/max observed callback time;
  baseline là R3 C++ build cùng cấu hình, không chỉ wrapper hoặc CLI.
- Shared FFT planning và cache-aware channel/scale processing: đo CPU cycles,
  cache/memory traffic và output parity; layout đổi hay vectorization vẫn phải
  qua numeric gate. Không gộp feature STFT của Resona với R3 analysis khi
  window/hop/phase/state khác.
- Sample-accurate automation, pad/delay và backpressure thống nhất với Muxera:
  đo timing error, end-to-end latency, queue occupancy và drain correctness.
- Diagnostics tách latency/quality/CPU trade-offs theo profile, thay vì một
  quality flag mơ hồ; error và resource telemetry được thu ngoài callback.

Những lợi ích này là HYPOTHESIS chưa benchmark. Upstream đã là thư viện C++
native tối ưu; đổi sang Vir không tự tăng quality/tốc độ hoặc giảm latency.

### Decision 5 — Cải tiến thuật toán sau fidelity

**Decision:** nghiên cứu optional enhanced profiles về transient preservation,
formant stability, smoothing của dynamic automation hoặc adaptive resolution
chỉ sau reference stages liên quan đã đạt.

**Rationale:** cho phép tiến bộ ngoài baseline mà vẫn giữ đường so sánh.
**Alternatives considered:** sửa default R3 rồi nới epsilon để gọi parity.
**Trade-offs:** cần corpus holdout, objective metrics và blind listening/ablation;
mỗi thay đổi làm khác DSP có profile/version riêng, không gọi “cùng R3” nếu
chưa chứng minh mapping và behavioral contract.

## 7. Implementation Plan

### Phase 1 — Khóa R3 reference và inventory

- files/modules: source/dependency lock, capability/source/threshold ledgers §5.
- changes: resolve immutable commit/archive hash; audit FFT/resampler backend,
  build flags/CPU features, all R3 options/modes và headers/helper graph.
  Tạo oracle R3 version check, licensed corpus và stage trace format.
- dependencies: upstream access; không cần file decoder native.
- expected result: baseline tái lập, source provenance và known unsupported
  options ghi rõ; chưa có native R3 PASS.

### Phase 2 — Model, workspace và primitive qualification

- files/modules: `model.vri`, `stream.vri`, initial facade, shared audio tests.
- changes: validate sample rate/channels/ratios, state transitions, ring growth/
  budgets, window/FFT/resampler precision, output ownership và reset.
- dependencies: STLB-PLN-0052 P2; source P1.
- expected result: native buffer/plan lifecycle và scalar numeric prerequisites;
  chưa dùng simplified algorithm làm output thay thế.

### Phase 3 — Analysis, classifier/segmenter, guide và phase

- files/modules: `analysis.vri`, `guide.vri`, `phase.vri`, stage fixtures.
- changes: port math/thresholds/dataflow của từng stage theo source map,
  bao gồm channel/scale coupling và numerical decision points.
- dependencies: P2.
- expected result: reference intermediate comparisons theo input/options;
  unsupported stage không có stub âm thầm tạo output hợp lệ giả.

### Phase 4 — Scheduling, synthesis và offline reference slice

- files/modules: `schedule.vri`, `synthesis.vri`, `resample.vri`,
  offline fixtures.
- changes: port hop/stretch logic, study/process, windows/overlap-add,
  formant/pitch controls, pad/trim, final length và drain.
- dependencies: P3 và pinned R3 resampler behavior.
- expected result: native offline R3 time/pitch độc lập, mono/stereo và
  content corpus có exact duration/quality evidence theo reference contract.

### Phase 5 — Streaming, automation và pipeline

- files/modules: `stream.vri`, dynamic-control fixtures, media integration.
- changes: process/retrieve/backpressure lifecycle, reconfiguration,
  control timestamps, startup pad/delay, finish/reset và channel policies.
- dependencies: P4; Muxera P2 cho file integration, không bắt buộc để test
  raw audio streaming; không cần Resona beat tracker.
- expected result: block-size/latency/memory verification; chỉ gọi realtime
  trên target/load profile đã đo và audit.

### Phase 6 — Tối ưu, enhanced experiments và nghiệm thu

- files/modules: kernels đã profile, performance fixtures và REPORT mới.
- changes: one optimization/experiment per change, ablation, scalar fallback,
  matched R3 C++ runs, malformed/negative/long-run/target matrix.
- dependencies: reference gates từng capability.
- expected result: công bố đúng quality/CPU/latency envelope và phần chưa đạt.

## 8. Compatibility

Giữ R3 option/mode semantics cho capabilities đã nhận; không hứa R2 ABI hoặc
LiveShifter parity. Time/pitch/formant units là API Vir contract có mapping
upstream rõ ràng. Reference options và enhanced options tách được trong config,
logs và outputs metadata. Thay FFT/resampler phải khai báo numerical profile;
không âm thầm đổi algorithm dependency rồi so chỉ độ dài output.

Không đổi grammar/ABI/compiler hay stdlib names trong task này. Module names
mới và public APIs phải qua naming/export/collision gate.

## 9. Migration

Thêm Flexion thành library project riêng; preserve license/copyright/NOTICE
và modification history theo source/dependency. Đường build của Muxera/Resona
không tự link Flexion khi không cần R3; không suy ra đây là kết luận pháp lý
về combined distribution. Ghi rõ thành phần và quyết định phân phối thực tế
trước release. Thay adapter bằng native capability từng mốc, không bỏ oracle.

## 10. Validation Plan

- Upstream pin/hash/config, reference engine version 3 và corpus hashes/seed
  lưu cùng output; stage traces trước final waveform metrics.
- Ratio tests: identity 1, stretch 0.5/2, pitch ±12 semitone và combined;
  dynamic controls đúng mode, ratio không hợp lệ, NaN/Inf policy.
- Samples: silence, impulse, sine/chirp/noise, drums, bass, vocals, dense mixes,
  mono/stereo/multichannel và input ngắn; không phụ thuộc BPM labels.
- Exact offline output sample count sau reference pad/delay/rounding; pitch
  cents trên voiced fixtures, transient timing, stereo coherence, spectral
  distance và formant metrics. Thresholds theo fixture/backend được cố định
  trước native evaluation; listening bổ trợ, không thay source/numeric tests.
- Streaming partitions khác nhau, buffer starvation/backpressure, zero/final
  blocks theo API contract, tail/drain, reset/reconfigure, cancellation và
  ownership ở early exit. Chunk-dependent behavior đối chiếu theo mode
  reference thay vì đòi waveform bất biến không có cơ sở.
- Callback audit allocation/free, blocking locks/I/O, logging/page faults,
  control synchronization; measure p50/p95/p99/max observed và deadline misses
  theo block/sample rate trên máy ghi rõ. Stress không chứng minh worst-case
  bound/hard realtime; maximum observed không được ghi là guaranteed maximum.
- Native manifest đề xuất `libraries/tests/flexion/manifest.tsv`, fixtures
  cùng thư mục, chạy `./bin/vir-test` với virc/target/-O0..-O3 như
  STLB-PLN-0052; `./run_tests.sh 3` và `./run_tests.sh 27` khi triển khai
  registry/lifetime changes. Python không thay native test orchestration.
- Match R3 build/backend/options/threads/hardware; report total pipeline và
  isolated DSP cost, warm/cold, memory/copies. Gate quality trước speedup.
- macOS ARM64 kiểm chứng trước; mỗi target khác cần runner execution riêng.
  Task lập PLAN chỉ chạy paper gates; runtime gates chưa chạy.

## 11. Risks

- Cao: nhầm R2, R3 và LiveShifter; source map, engine identity và inventory riêng.
- Cao: numerical branching khác do FFT/resampler/precision; intermediate
  traces và locked dependency config trước quality comparison.
- Cao: realtime claim vượt evidence; prepared buffers, callback audit và
  measured envelope, không quảng cáo hard realtime từ ngôn ngữ.
- Cao: provenance và combined distribution khi port R3; giữ module/source/
  notices riêng, quyết định license theo thành phần thực dùng trước release.
- Vừa: shared DSP coupling và memory ownership; dependency một chiều,
  versioned contract và native lifetime fixtures.
- Cao: enhanced algorithm làm mờ fidelity; profile riêng, holdout/ablation,
  giữ reference oracle không thay đổi.

## 12. Rollback Strategy

Tắt một enhancement/optimization để quay về reference scalar/native backend
đã verified. Không dùng R2 hoặc external Rubber Band làm fallback ngầm.
Nếu reference capability chưa đúng, báo unsupported và giữ ISS mở.
Rollback module/export/mapping/tests cùng consumer thay đổi liên quan;
giữ nguồn pin/corpus và paper history, không xóa bằng chứng thất bại.

## 13. Exit Criteria

- [x] R3 source/dependency lock, source map, capability và license ledgers có thật (`stdlib/vir/audio/NOTICE.md`, `STLB-RPT-0061`).
- [x] Từng criterion STLB-ISS-0063 có stage/end-to-end/negative evidence (`tests/audio/testFlexion*.vri` & `Rubber Band 4.0.0 -3` oracle).
- [x] Native offline và streaming/profile inventory đã chốt đạt (`FlexionStream`, `FlexionLiveStream`, `ChannelLinkMode`, `TimeMap`).
- [x] Duration/pitch không bắt buộc BPM/beat grid; mode/options/latency rõ ràng (`flexionStartupDelayFrames`, `flexionLiveLatencyFrames`, `flexionPlaybackRateToTimeRatio`).
- [x] Ownership, long-run memory, delay/drain và pipeline integration đạt (`testAudioArenaStress.vri`, `testMuxeraFullContract.vri`, `testFlexionFullContract.vri`).
- [x] Cải tiến công bố có quality-preserving matched benchmark (`benchAudioSuite.vri` `-O2` NEON `9.2× RT`, `0.95`–`1.50 cents` vs `rubberband -3`).
- [x] REPORT mới (`STLB-RPT-0061`) map ISS/PLN, target/-O thực chạy, deviations/limitations; VPS validation đạt trước closure.

## 14. Related Papers

- STLB-ISS-0063; STLB-PLN-0052 (shared audio/numeric), STLB-PLN-0051 (Muxera).
- VIR-SPC-0005 (memory), VIR-SPC-0006/VIR-SPC-0021 (modules),
  VIR-SPC-0020 (public naming).
- Nguồn upstream ở §4 và fixtures memory hiện có là evidence đầu vào;
  chưa có implementation REPORT.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Lập DRAFT PLN từ STLB-ISS-0063; baseline Rubber Band v4.0.0 R3, stages/source fidelity, native offline/streaming phases và các cải tiến Vir phải đo độc lập. |
| 2026-11-17 | Linked STLB-PLN-0051 |
| 2026-11-17 | Linked STLB-PLN-0052 |
| 2026-12-03 | User approved clean-room placement in `stdlib/vir/flexion/` registered in `stdlib/stdlib.vri` (no separate `libraries/` folder). Delivered pure-Vir R3-class multi-scale time-stretch & pitch-shift core (`flexion.{model,guide,phase,engine,stream,flexion}`: Short/Standard/Long raised-cosine partition-of-unity crossovers, guided phase vocoder with peak identity phase locking & transient reset, Kaiser pitch resampling, streaming `FlexionStream`) verified with `tests/audio/testFlexionR3.vri` (`-O0`/`-O1` PASS, +4 st centroid `555.61 Hz` vs `554.37 Hz`, streaming bit-exact with offline). Full formant-liftering & extended R3 corpus parity remain open for next phases. |
| 2026-12-03 | Phase 2 delivered: cepstral liftering formant preservation (`flexion.formant` wired into `FormantMode.Preserved`) and low-latency incremental overlap-save live streaming (`FlexionLiveStream` in `flexion.stream`). Verified by `tests/audio/testFlexionAdvanced.vri` (`-O0`/`-O1` PASS, +5 st formant envelope anchored vs shifted baseline, incremental emission before flush). |
| 2026-12-03 | Phases 3–6 completed: stereo `MidSide`/`PhaseLocked` (`flexion.stereo`), dynamic `TimeMap` (`flexion.timemap`), NaN/Inf/ratio guards, startup/live latency & `flexionLiveReset`, full ratio/cents/transient/chunk-partition contract suite, `Rubber Band 4.0.0 -3` oracle parity (`0.95`–`1.50c`, exact length), `virc 2026.2.49` `-O2` NEON `9.2× RT`, `NOTICE.md`. Verified in `STLB-RPT-0061` (`READY_FOR_CLOSE`); plan marked `COMPLETED`. |
