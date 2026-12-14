---
id: "VIRC-PLN-0067"
type: "PLAN"
domain: "VIRC"
title: "Repair typed runtime floating-point comparisons across native lowering"
status: "COMPLETED"
created: "2026-10-24"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "lir"
  - "floating-point"
  - "native-backends"
  - "conformance-tests"
related:
  issues:
    - "VIRC-ISS-0090"
  plans:
    - "VIRC-PLN-0068"
    - "VIRC-PLN-0069"
    - "VIRC-PLN-0070"
  reports:
    - "VIRC-RPT-0085"
supersedes: null
superseded_by: null
tags:
  - "negative-float"
  - "correctness"
  - "gemma"
---

# VIRC-PLN-0067 — Repair typed runtime floating-point comparisons across native lowering

## 1. Objective

Sửa ISS-0090 từ operand typing tới machine code, để runtime f32/f64 comparison
đúng ở O0–O3, gồm NaN, infinity và signed zero. Tạo oracle tin cậy cho các PLAN
hiệu năng sau. Đây là kế hoạch DRAFT; chưa triển khai, chưa duyệt phát hành.

## 2. Source Issues

- VIRC-ISS-0090: runtime `-1.0 > -2.0` trả false; O3 probe dùng integer CMP.
- Evidence: `docs/evidence/gemma-performance-2026-10-24/README.md` và scoped
  `negative-float-compare-o3.s.txt`. Binary audit 2026.2.21, dirty checkout.

## 3. Scope

### In Scope

Sáu phép comparison scalar; tách operand type khỏi boolean result; constant
folding/runtime consistency; MIR/LIR/MC predicates, native binary/assembly;
durable regressions không phụ thuộc model; compiler release verification.

### Out of Scope

Đổi language SPEC; sửa bằng phép trừ hai operands; thay numerical precision;
GPU, multithreading, vector comparison và scalar speedup riêng của PLN-0068.

## 4. Current Architecture

CONFIRMED từ source hiện tại: `compiler/src/lower/ast_to_mir/expr_ops.vri`
chỉ truy vấn `bin_lt/bin_rt` cho nhóm arithmetic/modulo và equality 13/14;
relational operators 15–18 không nằm trong điều kiện đó. Annotation float ở
cuối đường này dùng `MirType.F64`. Đây là điểm cần trace, chưa chứng minh nó
là toàn bộ nguyên nhân cho mọi phép so sánh.

`compiler/src/lower/lir_lower.vri` chuyển instruction type từ MIR sang LIR.
`compiler/src/lower/lir_to_mc/arm64.vri` chọn integer CMP hoặc FP compare theo
LIR type, rồi chọn condition. Một FP opcode đúng chưa đủ chứng minh unordered
NaN predicate đúng. Probe audit O0/O3/no-SIMD đều cho kết quả sai.

## 5. Proposed Architecture

Operand numeric kind/width phải được quyết định ở typed lowering và giữ đến
MC; destination vẫn là boolean. Giữ representation hiện hành nếu đủ phân biệt
operand type/result type; nếu không, thêm metadata có verifier, không đoán từ
bit pattern hoặc destination register. Mỗi target chọn ordered/unordered
predicate đúng theo SPEC. Binary encoder và assembly printer dùng cùng MC.

## 6. Design Decisions

### Decision 1 — Sửa tại nơi đầu tiên mất thông tin kiểu

**Decision:** trace AST, MIR, optimized MIR, LIR và MC trước khi patch; mở rộng
type-directed lowering cho sáu phép comparison và kiểm tra width/conversions.
**Rationale:** sửa riêng emitter có thể che lỗi ở upstream hoặc target khác.
**Alternatives considered:** đảo integer ordering khi sign âm; phép trừ rồi
so zero. Cả hai bị loại vì không bảo toàn NaN, infinity và signed zero.
**Trade-offs:** có thể cần chỉnh verifier/IR thay vì một điều kiện codegen.

### Decision 2 — Correctness không phụ thuộc optimizer

**Decision:** dùng cùng predicate contract cho branch và boolean-value result,
constant-fold và runtime. Không coi native ARM64 PASS là mọi target PASS.
**Rationale:** compare fusion hoặc unordered flags có thể tạo sai biệt riêng.
**Alternatives considered:** chỉ test O3 consumer; không đủ coverage.
**Trade-offs:** matrix tests lớn hơn, đổi lại bug không được optimizer che đi.

## 7. Implementation Plan

### Phase 1 — Durable reproduction và semantic matrix

- Files: `tests/strict_v2/`, `tests/spec_gap_contract/manifest.tsv`,
  `run_tests.sh`; tham chiếu numerical sections của ACTIVE VIR-SPC-0017/0018.
- Tách `compareProbe` khỏi model; thêm dynamic memory/parameter operands,
  negative pairs, mixed signs, signed zero, subnormals, infinities và quiet NaN.
- Ghi expected truth values cho cả sáu toán tử, branch/value/constant paths;
  không dùng chính float comparison đang lỗi làm oracle duy nhất.
- Dependency: chưa cần PLAN hiệu năng; output là fail trước patch có thể lặp.

### Phase 2 — Typed comparison lowering

- Files: `compiler/src/lower/ast_to_mir/expr_ops.vri`, `compiler/src/lower/lir_lower.vri`,
  `compiler/src/ir/lir/lir.vri`, `compiler/src/ir/lir/lir_verifier.vri` khi cần.
- Trace kiểu, sửa điểm mất loại/width, kiểm tra mixed numeric conversions theo
  SPEC; bảo toàn integer/pointer/string comparison. Thêm structural tests.
- Dependency: Phase 1; output là MIR/LIR rõ operand semantics và boolean result.

### Phase 3 — MC predicates và target parity

- Files: `compiler/src/lower/lir_to_mc/arm64.vri`, `x86_64.vri`,
  `riscv64/branch.vri` trong cùng tree; `compiler/src/backend/mc_encoder*.vri`
  và `compiler/src/ir/mc/mc_printer.vri` chỉ khi MC coverage thiếu.
- Kiểm tra ordered/unordered conditions và branch/value consistency; sửa
  canonical MC path. Không thêm heuristic sửa IR vào encoder/printer.
- Dependency: Phase 2; output là binary và assembly có cùng kết quả.

### Phase 4 — Consumer và release verification

- Chạy O0/O1/O2/O3, native regression và backend-convergence gates.
- Sync canonical modules bằng `tools/sync_virc.py`, build stage1 → stage2 →
  stage3 bằng cùng flags, kiểm tra stage2 == stage3 và hashes. Nếu workflow
  hiện tại cần thêm bootstrap stage, ghi seed và fixed point thực tế.
- Đối chiếu Gemma error tolerance/argmax với scalar reference đúng; không xóa
  workaround consumer trước khi parity đạt.
- Theo `compiler/VERSIONING.md`, xác minh official baseline rồi bump đúng một
  lần cho ISS-0090 khi compiler change hoàn tất; không đoán patch number.
- Tạo REPORT từ diff/evidence, không đánh dấu ISSUE CLOSED từ compile-only.

## 8. Compatibility

Giữ syntax, public source API, model serialization và native calling ABI.
Chương trình dựa vào kết quả comparison sai sẽ đổi hành vi theo SPEC. Mọi thay
đổi IR nội bộ phải cập nhật verifier/dumps và không làm lệch backend ownership.

## 9. Migration

Không cần migration dữ liệu. Rebuild consumer bằng compiler đã kiểm chứng;
chỉ bỏ workaround sau differential tests, giữ test đã tái hiện lỗi.

## 10. Validation Plan

Commands hiện có để triển khai dùng sau khi đăng ký fixture:

```sh
./run_tests.sh min
./run_tests.sh 27
./tests/backend_convergence/test_backend_convergence_gates.sh
python3 tools/sync_virc.py --check
./paper registry --check
./paper validate
```

Chạy thêm exact new native fixture matrix O0–O3 qua owning runner. Targets đã
chạy phải có stdout/exit và MC/disassembly evidence; target chưa chạy ghi
NOT_VERIFIED. Không dùng emission-only thay cho runtime conformance. Các lệnh
ở đây là kế hoạch tương lai, chưa phải kết quả PASS của tác vụ tạo PLAN.

## 11. Risks

- Unordered flags có thể làm `<`/`<=` đúng với finite nhưng sai với NaN: test
  từng predicate và cả branch inversion.
- f32 có thể đang được canonicalize thành f64: trace representation và đúng
  conversion semantics trước khi chọn width opcode.
- Source/generated/binary có thể không cùng revision: pin hashes và rebuild.
- Integer/string regressions: giữ coverage cũ và typed negative tests.

## 12. Rollback Strategy

Giữ compiler binary đã hash và diff theo phase. Khi patch sai, dừng promotion,
quay về binary kiểm chứng cho công việc khác; giữ ISSUE OPEN và repro failing.
Rollback không được gọi compiler cũ là đã sửa correctness; không xóa evidence.

## 13. Exit Criteria

- [x] Tất cả acceptance criteria của ISS-0090 có evidence trực tiếp.
- [x] Dynamic f32/f64 six-predicate matrix đúng O0–O3, gồm special values.
- [x] Binary/assembly parity, native regressions và fixed point đạt.
- [x] Official baseline/version gate đạt cho compiler-changing ISSUE.
- [x] REPORT liên kết, ghi đầy đủ target coverage và deviations; chuyển lifecycle
  theo VPS sau khi nghiệm thu, không tự đóng các ISSUE hiệu năng.

## 14. Related Papers

PLN-0068/0069/0070 dùng kết quả này cho numerical oracle; chúng có thể khảo sát
kiến trúc trước nhưng không dùng comparator lỗi để chứng nhận parity. Liên kết
hai chiều được quản lý qua `./paper link`. Không sửa ACTIVE language SPEC.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Initial DRAFT from ISS-0090 and active typed-lowering/MC inspection; defined correctness, target and release gates. |
| 2026-10-24 | Linked VIRC-PLN-0068 |
| 2026-10-24 | Linked VIRC-PLN-0069 |
| 2026-10-24 | Linked VIRC-PLN-0070 |
| 2026-10-25 | Marked COMPLETED upon verification of typed AST->MIR lowering, ARM64 cset mi/ls opcodes, bootstrap fixed-point bit-identity, and Gemma-Vir live confirmation. |
