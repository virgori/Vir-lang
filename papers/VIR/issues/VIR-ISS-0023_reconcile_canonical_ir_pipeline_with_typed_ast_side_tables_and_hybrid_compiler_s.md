---
id: "VIR-ISS-0023"
type: "ISSUE"
domain: "VIR"
title: "Preserve mandatory HIR and reconcile typed semantic side tables with streaming IR architecture"
status: "VERIFYING"
severity: "S2"
priority: "P1"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "language"
components:
  - "compiler-ir-contract"
related:
  issues:
    - "VIR-ISS-0024"
    - "VIR-ISS-0025"
    - "VIRC-ISS-0121"
    - "VIRC-ISS-0131"
    - "VIRC-ISS-0132"
    - "VIRC-ISS-0133"
  plans:
    - "VIR-PLN-0017"
    - "VIRC-PLN-0111"
    - "VIRC-PLN-0112"
    - "VIRC-PLN-0113"
  reports:
    - "VIR-RPT-0018"
supersedes: null
superseded_by: null
tags:
  - "spec-alignment"
  - "contract-gap"
  - "planning-only"
---

# VIR-ISS-0023 — Preserve mandatory HIR and reconcile typed semantic side tables with streaming IR architecture

## 1. Summary

Chuỗi IR chính thức AST → HIR → MIR → LIR được người dùng xác nhận luôn đúng.
Các architecture SPEC ACTIVE lại vừa mô tả chuỗi đó vừa cho phép direct AST→MIR,
tạo mâu thuẫn nội bộ. Các PLAN VIRC vừa chọn semantic side-table nhưng ban đầu
mô tả không bắt buộc Typed HIR; hướng đó phải được chỉnh để tuân canonical chain.

CONFIRMED_USER (2026-12-03): chọn phương án lai, semantic dùng side-table,
tạo Typed HIR chuẩn hóa theo từng hàm trước MIR, xử lý cuốn chiếu để giảm RAM.
ISSUE này cập nhật hợp đồng kiến trúc; không bỏ HIR, không sửa code hoặc SPEC
trong lượt mở ISSUE.

## 2. Context

Authoritative baselines:
- VIR-SPC-0017/0018 ACTIVE v3.9.0, §1.2 quy định một chuỗi IR chính thức.
- VIR-SPC-0001/0002/0003 ACTIVE v2.2.0, §3 mô tả HIR/MIR architecture.
- VIRC-PLN-0111/0113 và VIRC-ISS-0121 đang lập kế hoạch typed boundary, parallel
  DAG và context/metadata ownership.

Logical stage/dependency order không tự bắt buộc toàn compiler chạy tuần tự.
DAG schedule và streaming là refinement được phép chỉ khi không bỏ semantic
validation, typed HIR hoặc các dependency barriers cần thiết.

## 3. Expected Behavior

- Giữ AST → HIR → MIR → LIR là canonical chain trong mọi ACTIVE bản ngôn ngữ/
  kiến trúc liên quan. Không hợp thức hóa direct AST→MIR hoặc gọi raw AST là HIR.
- Semantic tạo canonical structural TypeId facts theo NodeId/BindingId.
  Typed HIR của từng hàm phải thực sự được chuẩn hóa và mang các facts/provenance
  đã xác thực trước MIR; side-table không thay thế tầng HIR.
- Cho phép streaming per-function, stage fusion vật lý hoặc lifetime tối ưu
  khi vẫn chứng minh đủ stage roles và invariants. Không yêu cầu giữ HIR của
  toàn chương trình cùng lúc chỉ vì có một logical HIR stage.
- Parallel compiler-host scheduling không đổi source semantics hoặc ngầm áp
  scheduler/thread runtime lên chương trình được biên dịch.

## 4. Actual Behavior

Các facts dưới đây ghi audit baseline trước normative revision ngày 2026-12-03;
không mô tả SPC revisions sau sửa. Kết quả hiện hành ở §9 và VIR-RPT-0018.

- CONFIRMED: VIR-SPC-0017:302–320 và 0018:299–317 quy định một official IR chain
  đi qua HIR.
- CONFIRMED: VIR-SPC-0001/0002:247 yêu cầu AST→HIR→MIR→LIR nhưng :258 cho phép
  lower trực tiếp từ AST. VIR-SPC-0003:247 và :258 có cùng độ lệch.
- OBSERVED: PLAN draft trước phản hồi người dùng ghi Typed AST/side-table thay
  mandatory HIR. Đã có chỉ dẫn mới phải sửa PLAN, không sửa chain trong SPEC.
- NOT_VERIFIED: compiler hiện hành đạt typed HIR/streaming contract này; đó là
  implementation qualification của VIRC, không phải kết quả mở VIR-ISS.

## 5. Reproduction

Từ repository root trên dirty working tree, HEAD
`1e3ffa9253050f5cee993573e78e7bd774c392d2`, audit ngày 2026-12-03:

```sh
sed -n '302,320p' papers/VIR/specs/VIR-SPC-0017_language_specification_english.md
sed -n '299,317p' papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md
sed -n '245,258p' papers/VIR/specs/VIR-SPC-0001_vir_architecture.md
sed -n '245,258p' papers/VIR/specs/VIR-SPC-0002_vir_architecture_english.md
sed -n '245,258p' papers/VIR/specs/VIR-SPC-0003_vir_architecture_vietnamese.md
```

## 6. Evidence

CONFIRMED: exact normative passages tại §4. CONFIRMED_USER: official chain giữ
nguyên và hybrid per-function Typed HIR được chọn sau khi người dùng làm rõ.
OBSERVED: architecture documents tự có hai đường mô tả không nhất quán.
NOT_VERIFIED: current source/runtime conformance hoặc benchmark; không chạy
compiler tests trong công việc mở contract ISSUE.

## 7. Scope

### Affected

IR-stage contracts, logical versus physical pipeline, typed facts/normalization/
provenance, permitted function streaming và dependency-preserving scheduling.

### Not affected / Unknown

Không thay grammar, ownership, public ABI, optimization semantics hoặc source
module rules. Không triển khai HIR, side-table hay worker pool ở VIR ISSUE.

## 8. Impact

SPEC/PLAN không thống nhất dễ làm bypass HIR trở thành conformance claim sai.
S2/P1 phản ánh scoped architecture-contract conflict cần chốt trước code.

## 9. Preliminary Analysis

CONFIRMED: không phải DAG/work-stealing tự mâu thuẫn canonical IR order.
CONFIRMED: việc bỏ mandatory HIR mới là điểm cần sửa.
CONFIRMED_USER: hybrid side-table + actual normalized per-function Typed HIR.
Không chọn lại mandatory whole-program HIR hoặc thay canonical chain.

### Normative revision result — 2026-12-03

VIR-SPC-0001/0002/0003 v2.3.0 §3 và VIR-SPC-0017/0018 v3.10.0
§1.2 giữ mandatory AST → HIR → MIR → LIR, semantic side-table và actual
normalized Typed HIR từng hàm, streaming và metadata-lifetime/fail-closed gates.
Diagrams/direct-bypass allowance đã sửa; VIRC-ISS-0121 và PLN-0111/0113
phải qualification implementation, không dùng paper edits thay runtime evidence.

VIR-PLN-0017 và VIR-RPT-0018 ghi actual edits, acceptance mapping và checks.
Các SPC trên vẫn ACTIVE; ISSUE chuyển VERIFYING cho contract closure evidence,
không giữ mâu thuẫn cũ như current normative rule. Chưa CLOSED: không có
registered regression mới được thêm/chạy trong phạm vi chỉ sửa giấy tờ.
Compiler/runtime criteria và architecture mechanisms chi tiết vẫn ở VIRC.

## 10. Acceptance Criteria

- [x] Approved normative revision giữ canonical chain và bỏ/correct direct
  AST→MIR allowance trong cả ba architecture SPEC ACTIVE.
- [x] Main English/Vietnamese §1.2 và architecture §3 thống nhất vai trò HIR;
  nếu cần làm rõ physical streaming, cập nhật song ngữ/version/history đúng VPS.
- [x] Định nghĩa HIR normalization, TypeId/binding/source provenance, generic
  instantiation facts, validation và error/poison gates trước MIR.
- [x] Quy định per-function lifetime/streaming giữ facts/metadata còn cần cho
  optimization, debug và JIT/OSR; không phát minh một no-op renamed AST stage.
- [x] Phân biệt dependency-preserving parallel scheduling với đổi semantic
  order; không đưa compiler worker policy thành language scheduler.
- [x] VIRC-PLN-0111/0113 và VIRC-ISS-0121 được chỉnh theo quyết định đã chốt;
  không còn conformance claim hoặc planned active path bỏ HIR.
- [ ] Contract REPORT/consistency review, reciprocal links và VPS validation
  đủ trước closure; compiler execution gates giữ ở VIRC.

## 11. Related Papers

### Issues

VIRC-ISS-0121, VIRC-ISS-0131 và VIRC-ISS-0133.

### Plans

VIRC-PLN-0111 và VIRC-PLN-0113; future VIR contract revision PLAN chưa tạo.

### Reports

Chưa có REPORT nghiệm thu cập nhật SPEC. Không sửa historical REPORTs để giả
rằng SPEC hoặc compiler đã đổi.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | OPEN từ ACTIVE SPEC/PLAN audit; user giữ mandatory canonical HIR và chọn semantic side-table + normalized per-function Typed HIR, streaming trước MIR; ghi normative update gate, chưa sửa SPEC/code. |
| 2026-12-03 | Linked VIRC-ISS-0121 |
| 2026-12-03 | Linked VIRC-ISS-0131 |
| 2026-12-03 | Linked VIRC-ISS-0132 |
| 2026-12-03 | Linked VIRC-ISS-0133 |
| 2026-12-03 | Linked VIRC-PLN-0111 |
| 2026-12-03 | Linked VIRC-PLN-0112 |
| 2026-12-03 | Linked VIRC-PLN-0113 |
| 2026-12-03 | Linked VIR-ISS-0024 |
| 2026-12-03 | Linked VIR-ISS-0025 |
| 2026-12-03 | Linked VIR-PLN-0017 |
| 2026-12-03 | Linked VIR-RPT-0018 |
| 2026-12-03 | VERIFYING: normative changes implemented in ACTIVE SPC revisions under explicit user authorisation; historical baseline preserved, acceptance mapped in VIR-RPT-0018, compiler qualification and registered-regression closure gate remain separate. |
