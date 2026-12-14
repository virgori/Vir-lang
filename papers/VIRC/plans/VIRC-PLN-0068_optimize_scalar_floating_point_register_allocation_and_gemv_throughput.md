---
id: "VIRC-PLN-0068"
type: "PLAN"
domain: "VIRC"
title: "Optimize scalar floating-point register allocation and GEMV throughput"
status: "COMPLETED"
created: "2026-10-24"
updated: "2026-10-26"
owners:
  - "compiler"
components:
  - "scalar-codegen"
  - "register-allocation"
  - "lir"
  - "mc"
  - "performance-tests"
related:
  issues:
    - "VIRC-ISS-0091"
  plans:
    - "VIRC-PLN-0067"
    - "VIRC-PLN-0069"
    - "VIRC-PLN-0070"
  reports:
    - "VIRC-RPT-0095"
supersedes: null
superseded_by: null
tags:
  - "scalar-fp"
  - "gemv"
  - "spills"
  - "gemma"
---

# VIRC-PLN-0068 — Optimize scalar floating-point register allocation and GEMV throughput

## 1. Objective

Giảm median scalar kernel time ít nhất 20% trên reference host/input đã pin,
không đổi precision, số worker hay bật SIMD/GPU; giữ regression set trong 5%.
Giải quyết ISS-0091 bằng attribution và cải thiện codegen có numerical proof.

## 2. Source Issues

- VIRC-ISS-0091: scalar f64 GEMV có nhiều GPR/FP transfers và spills.
- Baseline điều tra: `docs/evidence/gemma-performance-2026-10-24/`; Q median
  13.959 ms, gate 89.369 ms, vocab 1435.290 ms trong lần đo exploratory.
- PLN-0067/ISS-0090 cung cấp correctness prerequisite; baseline 3 samples chưa
  đủ thay cho performance acceptance được yêu cầu ở PLAN này.

## 3. Scope

### In Scope

Model-independent scalar FP/Q8 benchmarks, typed register classes, liveness,
spills/reloads, scalar instruction selection và consumer attribution. ARM64 là
reference host đầu tiên; giữ hành vi các native target khác.

### Out of Scope

General auto-vectorization ISS-0036; GPU/worker implementation; đổi f64 thành
f32; reassociation/FMA không được numerical contract cho phép; mở lại kết quả
B06 integer của ISS-0041 hoặc thay tiêu chí IRC riêng của ISS-0002.

## 4. Current Architecture

CONFIRMED: consumer `src/kernel/arm64/neon_gemv.vri` dùng scalar f64 và Q8
dequant từng byte. Scoped assembly audit có frame 1248 byte, nhiều `fmov` và
stack loads/stores, không có vector arithmetic. Đây là static observations,
chưa định lượng phần trăm thời gian mỗi contributor.

`compiler/src/target/lir_target_desc.vri` cung cấp register palettes;
`compiler/src/ir/lir/lir_regalloc_color.vri` thực hiện allocation;
`compiler/src/lower/lir_to_mc/arm64.vri` và scalar emitter code thể hiện FP
operations đi qua GPR/FP transfers. Kiểm tra path thực sự được pipeline dùng
trước khi sửa; không tối ưu một legacy emitter chưa được gọi.

## 5. Proposed Architecture

Giữ numeric values ở register class phù hợp qua live ranges và loop iterations;
cross-bank moves chỉ ở conversion/call/ABI boundaries cần thiết. Spill slots,
call clobbers và MC operands phải mang class/width, verifier phát hiện mismatch.
Các cải thiện đơn giản về redundant moves/address formation được đo riêng
trước khi quyết định mở rộng register allocator. Scalar algorithm không đổi.

## 6. Design Decisions

### Decision 1 — Attribution trước khi mở rộng allocator

**Decision:** pin scalar baseline, đo variants ít/nhiều live values, unroll,
load/store và int-to-float conversion, rồi chọn patch có evidence.
**Rationale:** frame lớn chưa tự chứng minh allocator là nguyên nhân duy nhất.
**Alternatives considered:** tăng unroll hoặc thay stdlib SIMD ngay; audit hiện
không chứng minh hai cách đó nhanh hơn. **Trade-offs:** cần harness và IR dump.

### Decision 2 — Typed register classes, bảo toàn ABI

**Decision:** nếu trace xác nhận bottleneck cross-bank, thêm/hoàn thiện class
selection, class-compatible coalescing và spill/call handling trong canonical
LIR/MC path; triển khai theo patch nhỏ, ARM64 trước với cross-target guards.
**Rationale:** tránh chuyển từng phép cộng/nhân qua GPR và scratch FP liên tục.
**Alternatives considered:** hard-code kernel name trong compiler, phát assembly
riêng cho Gemma, đổi dtype. Bị loại khỏi scalar compiler fix.
**Trade-offs:** live ranges/call-save có thể phức tạp; không tái sử dụng cùng
physical register encoding cho khác class mà thiếu metadata/verifier.

## 7. Implementation Plan

### Phase 1 — Baseline và oracle bền vững

- Files: `tests/perf_contract/`, `tests/spec_gap_contract/`, owning native runner
  và `run_tests.sh`; tham khảo runner B06 hiện có nhưng không thay ngưỡng B06.
- Thêm scalar FP/Q8 workloads độc lập model: signed bytes, nhiều row/block,
  tails hợp lệ, deterministic nonzero activations và checked outputs.
- Pin source/binary hashes, CPU/power policy, flags; >=7 samples sau warmup,
  ba lượt độc lập, paired ordering, giữ raw data và exclude compile time.
- Dependency: oracle được PLN-0067 sửa/xác minh hoặc oracle độc lập đúng.
- Result: baseline được chấp nhận và attribution không suy từ wall time đơn lẻ.

### Phase 2 — Trace và patch scalar codegen tối thiểu

- Files: `compiler/src/lower/lir_lower.vri`, `compiler/src/lower/lir_to_mc/arm64.vri`,
  `compiler/src/ir/lir/lir_liveness.vri`, `lir_interference.vri`,
  `lir_regalloc_color.vri`, `lir_verifier.vri` trong cùng LIR tree.
- Ghi IR và allocation maps; loại redundant moves/address recomputation nơi
  đã chứng minh hợp lệ. Đo từng patch và dừng patch không tạo lợi ích.
- Result: phân biệt class transfers, spills và consumer algorithm overhead.

### Phase 3 — Register-class handling nếu attribution yêu cầu

- Files: `compiler/src/ir/lir/lir.vri`, LIR allocator/verifier ở Phase 2,
  `compiler/src/target/lir_target_desc.vri`, canonical target MC lowerers và
  encoders/printer khi cần. Không thay serialization bằng optimization mới.
- Class-aware allocation/coalescing; FP spill width/alignment; caller/callee
  save và foreign-call boundaries; integer-only paths giữ semantics cũ.
- Dependency: Phase 2 proof và target ABI evidence. Không bật global mặc định
  khi target/class combination chưa có tests.
- Result: FP live values qua loops/calls đúng và giảm traffic đo được.

### Phase 4 — Performance rollout và consumer attribution

- Chạy same scalar algorithm, one worker, SIMD disabled where relevant, cùng
  input trên baseline/candidate; gate >=20% median reduction và <=5% regression.
- Đo Gemma decode/prefill bằng source-current build; phân biệt kernel,
  allocation/scratch và sequential prefill. Consumer refactor, nếu cần, là
  patch đo riêng; không dùng nó để chứng minh compiler-only speedup.
- Q8 model block 40 byte không đổi; so logits/top-k/margin nếu đo consumer.

### Phase 5 — Compiler và governance gates

- Sync canonical/generated source bằng `tools/sync_virc.py`; native suites,
  MC binary/assembly parity, stage1 → stage2 → stage3 fixed point cùng flags.
- Bump một lần cho ISS-0091 theo `compiler/VERSIONING.md` sau khi xác minh
  official release baseline; không hard-code phiên bản tương lai.
- REPORT map mỗi acceptance criterion vào artifact và raw measurements.

## 8. Compatibility

Giữ source API, float semantics, Q8_0 layout và external calling ABI. Internal
LIR/MC thay đổi phải cập nhật class verifier, dumps, spill maps và mọi affected
target. Không tự cho phép reassociation, precision narrowing hoặc unsafe alias.

## 9. Migration

Không migrate model. Compiler candidate dùng để rebuild consumer có provenance;
giữ binary baseline. Consumer kernel switch chỉ sau parity và performance gate.

## 10. Validation Plan

Native fixtures O0–O3 cho FP values sống qua loop/branch/call, spills, conversion,
alias barriers và numerical edge cases. Chạy `./run_tests.sh min`,
`./run_tests.sh 27`, `./tests/backend_convergence/test_backend_convergence_gates.sh`,
Q8 gate `./tests/test_q80_codegen_contract.sh`, generated-source/fixed-point
checks. Chỉ chạy B06 bằng source/runner đã inspect; không sửa gate để đạt PASS.
Các lệnh là planned checks, chưa được chạy cho implementation này.

Performance evidence phải ghi confidence/noise và cả regression samples, không
cherry-pick best run. Static opcode count và dynamic runtime được báo riêng.

## 11. Risks

- FP caller-save/erx/runtime registers bị clobber: target ABI và call-heavy tests.
- Giảm moves nhưng tăng spills: attribution từng patch và scalar workload mix.
- Sai số do fusion/reassociation: giữ operation ordering hoặc chặn transform.
- Timing noise/thermal: paired runs và reference environment metadata.
- Target chưa có FP class support: guard, fallback và NOT_VERIFIED rõ ràng.

## 12. Rollback Strategy

Chia patch theo baseline, cleanup, class allocation và rollout; candidate chưa
đạt gate không thay compiler đang dùng. Revert patch gây regression, giữ harness,
raw data và ISSUE mở; không rollback unrelated dirty worktree changes.

## 13. Exit Criteria

- [x] ISS-0091 acceptance criteria đều được đánh giá bằng evidence.
- [x] Reference scalar median giảm >=20%, regression set không quá 5%.
- [x] Precision/parity đúng; compiler vs consumer contributions tách rõ.
- [x] Native regression, ABI, MC parity, fixed point và version gates đạt.
- [x] REPORT ghi target coverage và deviations; giữ scope ISS-0002/0036 độc lập.

## 14. Related Papers

PLN-0067 là numerical prerequisite; PLN-0069/0070 có thể khảo sát độc lập nhưng
benchmark phải ghi compiler/kernel baseline sau thay đổi. ISS-0041/B06 đã đóng
cho phạm vi khác; không tái dùng nó làm closure evidence scalar f64.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Initial DRAFT with scalar-only attribution, typed register-class proposal, measured rollout and independent compiler/consumer gates. |
| 2026-10-24 | Linked VIRC-PLN-0067 |
| 2026-10-24 | Linked VIRC-PLN-0069 |
| 2026-10-24 | Linked VIRC-PLN-0070 |
| 2026-10-26 | Approved plan to begin Phase 1 baseline and scalar codegen optimization |
| 2026-10-26 | Linked VIRC-RPT-0095 |
| 2026-10-26 | Completed plan execution; direct FP stack memory lowering implemented, bit-for-bit fixed point verified, marked COMPLETED. |
