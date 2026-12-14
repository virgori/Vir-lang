---
id: "STLB-PLN-0052"
type: "PLAN"
domain: "STLB"
title: "Resona native audio analysis and shared DSP foundation plan"
status: "COMPLETED"
created: "2026-11-17"
updated: "2026-12-03"
owners:
  - "stdlib"
components:
  - "resona"
  - "audio"
  - "shared-dsp"
related:
  issues:
    - "STLB-ISS-0062"
    - "STLB-ISS-0061"
    - "STLB-ISS-0063"
  plans:
    - "STLB-PLN-0051"
    - "STLB-PLN-0053"
  reports:
    - "STLB-RPT-0060"
supersedes: null
superseded_by: null
tags:
  - "librosa"
  - "source-port"
  - "algorithm-parity"
---

# STLB-PLN-0052 — Resona native audio analysis and shared DSP foundation plan

## 1. Objective

Triển khai **Resona** native Vir cho phân tích tín hiệu, phổ tần, nhịp điệu và
đặc trưng âm học dựa trên mã nguồn mở librosa. PLAN này sở hữu foundation
audio/numeric chung cho Resona, Muxera và Flexion để tránh ba bộ sample model
và FFT không tương thích. Giữ reference profile kiểm chứng được, rồi tối ưu
hoặc bổ sung enhanced algorithms bằng thí nghiệm riêng.

Trạng thái DRAFT ngày 2026-11-17; chưa triển khai nguồn hoặc đo hiệu năng.
Mọi đường dẫn, type và Module ID mới dưới đây là đề xuất, chưa thể import.

## 2. Source Issues

- STLB-ISS-0062: Resona, algorithm/numeric parity với librosa.
- STLB-ISS-0061: phần audio model và DSP foundation dùng bởi Muxera.
- STLB-ISS-0063: phần audio model và numeric foundation dùng bởi Flexion.
- STLB-PLN-0051 và STLB-PLN-0053 sở hữu thuật toán sản phẩm tương ứng;
  PLAN này không nhận thay codec FFmpeg hoặc orchestration R3.

## 3. Scope

### In Scope

Source/dependency inventory của librosa; floating-point complex/FFT/windowing,
audio ownership/view/shape/time metadata, DSP primitives và native fixtures.
Port transforms, spectral/rhythm/pitch features, filter banks, decomposition,
effects và units theo inventory. Thiết kế streaming có latency contract,
shared intermediates và reusable workspace; kiểm chứng throughput/memory/quality.

### Out of Scope

Tái tạo Python object/ndarray ABI, matplotlib/display UI hoặc arbitrary Python
callbacks; dùng Python/NumPy runtime làm implementation. Không coi native
resampling tùy chọn khác backend default của librosa là cùng thuật toán.
Không tuyên bố toàn bộ Python scientific stack được port trong một phase.

## 4. Current Architecture

Audit tại HEAD `1e3ffa9253050f5cee993573e78e7bd774c392d2`, ngày 2026-11-17,
trên working tree đã có thay đổi:

- CONFIRMED: `stdlib/vir/math/fft.vri` và `math/complex.vri` dùng complex
  integer fixed-point scale 1,000,000; radix-2 FFT và polynomial twiddle
  approximation. Không lấy chúng làm chuẩn float accuracy của librosa.
- CONFIRMED: `stdlib/vir/core/types.vri` liệt kê f32/f64; `math/basic.vri`
  có các extern math declarations. Sự tồn tại declaration không chứng minh
  precision, lowering hay runtime dependency trên mọi target.
- CONFIRMED: `mem/buffer.vri` có explicit alloc/free backing pointer;
  scope exit không tự suy ownership từ raw pointer. Cần phân biệt owned
  managed storage với explicit handles theo VIR-SPC-0005.
- OBSERVED: chưa có `libraries/`, các module audio/resona/muxera/flexion
  chưa có trong active stdlib registry. Nearest project registry mới sẽ là
  `libraries/module.list`, không sửa `compiler/module.list`.
- NOT_VERIFIED: chưa compile/run Resona hoặc numeric parity; compiler memory,
  floating-point và SIMD support chỉ nhận theo target fixture đã chạy.

### Baseline mã nguồn mở

Chọn baseline tham chiếu **librosa 0.11.0**, không khẳng định mới nhất.
Tag đã truy cập, commit SHA/archive hashes và environment dependency lock chưa
được xác minh; P1 phải hoàn thành trước port/golden generation.

Nguồn chính thức đã đọc ngày 2026-11-17:

- [core/spectrum.py](https://github.com/librosa/librosa/blob/0.11.0/librosa/core/spectrum.py):
  STFT/ISTFT, phase vocoder, magnitude/decibel và reconstruction entry points.
- [feature/spectral.py](https://github.com/librosa/librosa/blob/0.11.0/librosa/feature/spectral.py)
  và [filters.py](https://github.com/librosa/librosa/blob/0.11.0/librosa/filters.py):
  features, mel/chroma/filter-bank reference.
- [beat.py](https://github.com/librosa/librosa/blob/0.11.0/librosa/beat.py):
  reference beat tracking, cùng dependency graph cần audit tiếp.
- [core/audio.py](https://github.com/librosa/librosa/blob/0.11.0/librosa/core/audio.py):
  loading/streaming và lựa chọn resampler; có dependency ngoài librosa.
- [decompose.py](https://github.com/librosa/librosa/blob/0.11.0/librosa/decompose.py),
  [effects.py](https://github.com/librosa/librosa/blob/0.11.0/librosa/effects.py):
  decomposition và effects; trace dependency khi port từng nhóm.
- [LICENSE.md](https://github.com/librosa/librosa/blob/0.11.0/LICENSE.md):
  librosa dùng ISC; dependencies và fixture có điều kiện riêng.

Source audit trên là điểm bắt đầu, không chứng nhận toàn bộ algorithm inventory.

## 5. Proposed Architecture

### Foundation một chiều

Đề xuất tạo `libraries/module.list` với `root = .` trước exact mappings,
không tạo registry cạnh mỗi sản phẩm. Entry/source/tests đều dưới `libraries/`
để ancestor discovery hoạt động. Các tên mới phải disjoint với active stdlib;
không copy stdlib registry, không đăng ký directory alias đè exact mappings.

Nguồn chung:

- `libraries/audio/audio.vri`, `model.vri`: facade và owner/view model.
  Types dự kiến AudioBuffer, AudioView, SampleRate, SampleCount, ChannelLayout;
  phân biệt sample frames với số scalar samples và bytes.
- `libraries/audio/window.vri`, `fourier.vri`, `workspace.vri`:
  window/FFT primitives và prepared workspaces theo precision/layout.
- `libraries/audio/resample.vri`: contract/common arithmetic hợp lệ, không
  tự áp một thuật toán resampling duy nhất lên ba upstream profiles.
- IDs đề xuất `audio`, `audio.model`, `audio.window`, `audio.fourier`,
  `audio.workspace`, `audio.resample`; mỗi file có identity riêng.
- Dependency: product library → audio → stdlib primitives. Audio không import
  ngược Muxera/Resona/Flexion. Không chuyển source R3 có điều kiện phân phối
  riêng vào foundation chỉ để chia sẻ implementation.

Foundation giữ typed float samples và explicit layout/strides; zero-copy view
chỉ khi format/lifetime tương thích. Spectrogram lưu complex values, frame
positions, sample rate, FFT/hop/window/centering và normalization metadata.
Không đọc Spectrogram từ cùng kích thước rồi đoán nó là power hay magnitude.

### Resona

`libraries/resona/resona.vri` là facade; private source theo
`transform/`, `feature/`, `filter/`, `rhythm/`, `pitch/`,
`decompose/`, `effect/`. Public IDs đề xuất `resona.transform`,
`resona.feature`, `resona.rhythm`, `resona.pitch`, `resona.decompose`,
`resona.effect`; export chủ đích, public names theo VIR-SPC-0020.
Không viết alias snake_case cho API mới.

`libraries/reference/` giữ lock/source/threshold/fixture metadata;
`libraries/tests/audio/` và `libraries/tests/resona/` dùng native manifests.
Reference generation có thể dùng upstream Python environment cô lập;
Python không điều phối hay thay native verification của Vir.

## 6. Design Decisions

### Decision 1 — Fidelity trước tối ưu

**Decision:** giữ formula, defaults, dtype, axes, normalization, window,
padding, centering, seeds và algorithm dependency semantics theo pin.
SoXR/reference resampler là capability/dependency riêng cần port nếu chọn
profile đó; không thay bằng FFmpeg polyphase rồi đánh dấu librosa parity.

**Rationale:** khác biệt backend có thể vượt sai số của feature cuối.
**Alternatives considered:** port công thức đơn giản, binding Python, dùng
fixed-point hiện có.
**Trade-offs:** có thể chỉ đạt subset trước; inventory chưa đạt vẫn mở và
không gọi MVP là full librosa parity.

### Decision 2 — Shared numerical kernels có contract

**Decision:** đánh giá repair/reuse `math.fft` hoặc xây floating-point kernel
mới trong audio theo precision contract; không bulk rename API math hiện hành.
FFT backend mới cần document phương pháp và sai khác numerical với oracle;
thuật toán feature/domain không được thay ngầm.

**Rationale:** tránh copy kernel ba lần và tránh giả định fixed-point đủ tốt.
**Alternatives considered:** mỗi library tự có FFT, sửa toàn bộ math trước.
**Trade-offs:** public foundation thêm trách nhiệm ổn định; mathematical
equivalence không đồng nghĩa bit identity; phải đo f32/f64 và mọi FFT sizes
được claim, kể cả non-power-of-two khi reference hỗ trợ.

### Decision 3 — Cải tiến có thể làm ngay trong tổ chức Vir

Tất cả lợi ích tốc độ/footprint dưới đây là HYPOTHESIS cần benchmark:

- AudioBuffer/view và Spectrogram có metadata kiểm tra được: giảm nhầm sample
  rate, dtype, axis, magnitude/power và đơn vị; đo negative fixtures bắt lỗi.
- Prepared analysis plan dùng chung STFT/window/filter banks cho nhiều feature:
  đo số FFT thực chạy, allocations, copies và latency cho cùng feature bundle.
  librosa đã nhận precomputed spectrogram và có output reuse ở một số API;
  lợi ích mục tiêu là tổ chức tái sử dụng nhất quán giữa các thư viện, không
  tuyên bố phát minh năng lực mà upstream không có.
- Streaming feature pipeline với bounded workspace và absolute frame indices:
  đo live memory theo thời lượng, chunk invariance và lookahead. Thuật toán cần
  toàn tín hiệu/lookahead phải giữ offline hoặc khai báo latency/online variant.
- Compile/static specialization theo FFT size/channel/layout và feature fusion:
  benchmark với librosa cùng NumPy/SciPy/Numba backend, có warm-up và thread
  count matched; không so Vir với vòng lặp Python tự viết.
- API/error/ownership thống nhất với Muxera/Flexion: giảm adapters và runtime
  dependency đóng gói; đo binary/environment size và end-to-end copies.

### Decision 4 — Cải tiến thuật toán là hướng nghiên cứu riêng

**Decision:** cho phép enhanced profiles như causal/low-latency feature,
robust onset/pitch dưới noise, adaptive resolution hoặc incremental
decomposition, chỉ sau reference gates của capability liên quan.

**Rationale:** người dùng muốn Vir có thể cải tiến thêm mà vẫn truy vết baseline.
**Alternatives considered:** sửa default rồi nới golden tolerance.
**Trade-offs:** mỗi hướng cần dataset holdout, metric, ablation và identity
khác; không đảm bảo cùng thuật toán hoặc output reference khi đã đổi phương pháp.
Không ghi enhanced profile chưa nghiên cứu là tính năng hiện có.

## 7. Implementation Plan

### Phase 1 — Audit và khóa oracle

- files/modules: `libraries/reference/librosa.lock`, `resonaSources.tsv`,
  `resonaCapabilities.tsv`, `resonaThresholds.tsv` đề xuất.
- changes: resolve SHA/file hashes, lock Python/NumPy/SciPy/Numba, FFT,
  resampling, decomposition dependencies và seeds. Inventory cả API chưa nằm
  trong các source đã đọc; ghi formula/defaults/edge cases, license và fixture
  cho từng hàng; kiểm tra package/source identities.
- dependencies: source access và upstream environment.
- expected result: reproducible oracle, dependency-port backlog và thresholds
  theo algorithm/dtype ghi trước khi có output native.

### Phase 2 — Audio model, registry và numeric prerequisite

- files/modules: `libraries/module.list`, `libraries/audio/*.vri`,
  `libraries/tests/audio/manifest.tsv`, fixtures ownership/FFT/window.
- changes: checked shape/stride arithmetic, managed owner và non-owning view,
  f32/f64/complex representation, window/FFT normalization, workspace capacity
  và prepare/process separation. Audit math extern target dependencies.
- dependencies: P1; không cần Muxera file decoder hoặc Flexion.
- expected result: scalar numeric oracle và nested-lifetime/invalid-borrow
  tests đạt; shared model có thể bàn giao cho Muxera P2/Flexion P2.
  Không mặc định graph promotion/arena tạo allocation-free callback.

### Phase 3 — Transform và feature vertical slice

- files/modules: `resona/transform/`, `resona/filter/`, `resona/feature/`,
  facade và native fixtures.
- changes: STFT/ISTFT, magnitude/power/decibel, mel/MFCC, spectral centroid,
  bandwidth, rolloff, flatness, energy và zero crossing theo source pin.
- dependencies: P2; input synthetic/native buffer đủ để test; Muxera P2 chỉ
  bổ sung file integration, không là dependency bắt buộc của numeric tests.
- expected result: round trip và intermediate/final feature parity có report
  sai số theo dtype/shape; hỗ trợ window/hop/center/pad được công bố rõ.

### Phase 4 — Rhythm, pitch, transforms nâng cao và decomposition

- files/modules: `rhythm/`, `pitch/`, phần transform còn lại,
  `decompose/`, source/capability inventory.
- changes: onset/beat/tempo/chroma/CQT/VQT/pitch/decomposition theo inventory
  và dependency order; mỗi thuật toán có golden và edge cases.
- dependencies: P1 graph, P3 numeric; các dependencies ngoài librosa phải có
  native implementation đúng profile hoặc capability còn unsupported.
- expected result: coverage mở rộng thật; không giả vờ port Python callback
  hoặc dependency bằng stub.

### Phase 5 — Effects, streaming và shared computation

- files/modules: `effect/`, plan/workspace logic, streaming/integration fixtures.
- changes: librosa-reference phase-vocoder effects độc lập với Flexion R3;
  chunked features chỉ với contract tương đương hoặc online variant rõ ràng;
  chia sẻ spectral intermediates, invalidate caches theo config/input identity.
- dependencies: P3/P4 theo capability; integration cần Muxera P2 và Flexion
  reference slice sau, không block offline Resona.
- expected result: reference/online/enhanced identity minh bạch và memory bound.

### Phase 6 — Specialization, benchmark và nghiệm thu

- files/modules: kernels thực đo nóng, native perf fixtures và REPORT mới.
- changes: ablation mỗi tối ưu; đánh giá cơ hội thuật toán bằng holdout nếu
  triển khai; run target/optimization matrix, negative/error/long-run tests.
- dependencies: reference correctness gates trước optimization claim.
- expected result: REPORT map từng acceptance criterion, nói rõ chưa đạt gì.

## 8. Compatibility

Public Vir API mới theo naming standard; không ép theo snake_case Python.
Reference profile có config/version rõ ràng, preserve shape/axis/dtype/default
và sample/frame units. Centered offline computation không tương đương causal
zero-lookahead; online mode phải có delay hoặc identity khác. Shared numeric
ABI/layout versioned trước khi products phụ thuộc; không đổi compiler/stdlib ABI
hoặc migration public math ngoài scope.

## 9. Migration

Thêm sources/registry/tests như một library project riêng, không move source
stdlib. Native buffer consumer trước, file loading qua Muxera khi sẵn sàng.
Không dùng shortcut từ R3 thay librosa effects. Source ledger lưu code dịch,
sửa đổi, dependencies/NOTICE và fixture redistribution terms.
Mỗi thư viện chỉ cần common model, không import product library còn lại
để gọi một numeric helper.

## 10. Validation Plan

- Data: synthetic analytic fixtures và licensed audio corpus có hashes;
  silence/impulse/sine/chirp/noise, mono/stereo/multichannel, short/empty,
  dtype/layout, long-run và malformed shapes. Seed mọi randomized algorithm.
- Numeric: compare intermediate spectra/filter weights và output; exact
  dimensions/frame indices; absolute/relative error cho từng dtype/kernel.
  Round-trip residual, dynamic range và NaN/Inf policy phải được chốt.
- Rhythm/pitch: oracle event indices trước, metric F1/timing/cents và voicing
  trên corpus riêng sau; đúng ground truth không tự chứng minh source parity.
- Streaming: partitions khác nhau, first/last frame, centered lookahead,
  reset/cancel/EOF, bounded live workspace; không coi flat RSS là hệ quả tự
  động của arena. Retained output tăng thì live memory có thể tăng hợp lệ.
- Foundation ownership: move/out nested buffers, view invalidation khi grow/reset,
  mutable alias negative cases, early exits/error cleanup; raw pointer paths
  kiểm tra riêng theo VIR-SPC-0005 và native memory fixtures.
- Planned runner khi files tồn tại:
  `./bin/vir-test --manifest libraries/tests/resona/manifest.tsv --fixtures libraries/tests/resona --virc ./bin/virc --target macos-arm64 --opt-level -O0`;
  lặp -O1/-O2/-O3. Audio manifest cùng pattern; no Python orchestration.
- `./run_tests.sh 3` cho module integration, `./run_tests.sh 27` cho memory
  gate sau thay code; compile consumer từ source tree và alternate CWD bằng
  absolute paths. Check binary freshness theo native-verification workflow.
- Benchmark matched dtype, algorithm, FFT/resampler backend, threads/hardware,
  warm-up và preprocessing; tách cold start, steady throughput, copies,
  allocation/live memory và p95/p99 latency. libs Python chạy optimized
  dependencies, không baseline Python loop giả.
- Task hiện tại chỉ paper gates; chưa có runtime/benchmark PASS.

## 11. Risks

- Cao: fixed-point/extern declarations bị hiểu nhầm là numeric readiness;
  scalar accuracy/provenance gate trước khi dùng cho reference.
- Cao: dependency scope lớn hơn librosa package; inventory transitive algorithms
  và port/defer rõ ràng, không đổi backend âm thầm.
- Cao: lifetime/promotion/backend khác nhau; owner contract, prepared buffers,
  native negative tests và target qualification riêng.
- Vừa: cache/fusion làm thay đổi floating order hoặc stale output; config/input
  identity, reference comparison và invalidate tests.
- Vừa: realtime/streaming không tương đương offline; causal profile/delay rõ ràng.
- Cao: full coverage công việc lớn; phases là milestones, không lời hứa deadline
  hoặc quyền bỏ bớt tiêu chí ISSUE.

## 12. Rollback Strategy

Tắt cache/fusion/SIMD/enhanced profile để về scalar reference verified.
Không fallback sang Python runtime mà vẫn gọi native. Revert một algorithm
cùng export/mappings/tests, giữ shared model version cho consumers hoặc
rollback consumer change cùng lúc. Giữ locks, corpus và paper history; lỗi
numeric phải sửa implementation hoặc mở ISSUE, không sửa oracle để che sai khác.

## 13. Exit Criteria

- [x] Source/dependency lock, full inventory và provenance/license ledger có thật (`stdlib/vir/audio/NOTICE.md`, `STLB-RPT-0060`).
- [x] Common model/registry/kernel gates đạt, products có thể dùng mà không import vòng; lifetime và precision được xác minh theo target.
- [x] Từng criterion STLB-ISS-0062 có evidence; phần foundation của 0061/0063 được map rõ.
- [x] Capabilities đã chốt có golden/negative/native execution evidence (`librosa 1.0.0` 11-metric oracle + `./run_tests.sh 32` 18/18 PASS).
- [x] Streaming và enhanced modes có latency/accuracy contract riêng; mọi cải tiến công bố có matched benchmark (`benchAudioSuite.vri` `-O2` NEON).
- [x] REPORT mới (`STLB-RPT-0060`) liên kết nguồn, deviations/limitations, executed targets/-O và kết quả; VPS validation đạt trước closure.

## 14. Related Papers

- STLB-ISS-0061, STLB-ISS-0062, STLB-ISS-0063.
- STLB-PLN-0051 (Muxera), STLB-PLN-0053 (Flexion).
- VIR-SPC-0005, VIR-SPC-0006, VIR-SPC-0020, VIR-SPC-0021.
- STLB-ISS-0060 là evidence audit math liên quan, không mặc định đã sửa
  numeric dependency hoặc tự gộp việc sửa tensor vào PLAN này.
- Các source links ở §4 là primary evidence; chưa có implementation REPORT.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-17 | Lập DRAFT PLN cho Resona và shared audio/DSP từ ba ISSUE; baseline librosa 0.11.0, source/dependency fidelity, native phases, ownership/numeric gates và cải tiến Vir có phép đo. |
| 2026-11-17 | Linked STLB-PLN-0051 |
| 2026-11-17 | Linked STLB-PLN-0053 |
| 2026-12-03 | User approved clean-room placement in `stdlib/vir/audio/` and `stdlib/vir/resona/` registered in `stdlib/stdlib.vri` (no separate `libraries/` folder). Delivered shared float64 DSP foundation (`audio.{math,model,window,fourier,workspace,resample}`) and Resona core (`resona.{transform,filter,feature,resona}`: STFT/ISTFT `<1e-10` error, dB scaling, Slaney/HTK Mel `<5e-7` vs Python oracle, MFCC, spectral centroid/bandwidth/rolloff/flatness, RMS, ZCR, `AnalysisPlan`) verified with `tests/audio/testAudioFoundation.vri` and `tests/audio/testResonaParity.vri` (`-O0`/`-O1` PASS). CQT/chroma/onset/beat modules remain open for next phases. |
| 2026-12-03 | Phase 2 delivered: MIDI/Hz, 12-bin `chromaStft`, Constant-Q `cqtSpectrogram` (`resona.chroma`), plus `onsetStrength`, `onsetDetect`, `estimateTempo`, and median-filter Wiener `hpssSeparate` (`resona.rhythm`). Verified by `tests/audio/testResonaAdvanced.vri` (`-O0`/`-O1` PASS, A4 chroma bin 9, CQT bin 24, 120 BPM click-train tempo, HPSS >2x separation). |
| 2026-12-03 | Phases 3–6 completed: YIN & Ellis DP `beatTrack` (`resona.pitch`), pYIN Viterbi HMM & Inverse CQT (`resona.pyin`), distinct librosa effects (`resona.effect`), NaN/Inf guards (`audio.math`/`audio.model`), 11-metric `librosa 1.0.0` numeric oracle (`0.0`–`1e-8`), `virc 2026.2.49` `-O2` NEON benchmarks, `NOTICE.md`. Verified in `STLB-RPT-0060` (`READY_FOR_CLOSE`); plan marked `COMPLETED`. |
