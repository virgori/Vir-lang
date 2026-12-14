---
id: "VIR-ISS-0024"
type: "ISSUE"
domain: "VIR"
title: "Update JIT contract for immutable generations ABI layout evolution and safepoint OSR"
status: "VERIFYING"
severity: "S2"
priority: "P1"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "language"
components:
  - "jit-language-contract"
related:
  issues:
    - "VIR-ISS-0023"
    - "VIR-ISS-0025"
    - "VIRC-ISS-0132"
    - "VIRC-ISS-0133"
  plans:
    - "VIR-PLN-0017"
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

# VIR-ISS-0024 — Update JIT contract for immutable generations ABI layout evolution and safepoint OSR

## 1. Summary

Cần cập nhật JIT contract hiện hành cho kiến trúc người dùng đã chọn: code
bất biến, affected-generation transaction, ABI/layout evolution, cooperative
safepoint migration và OSR. SPEC §8 hiện mô tả dual Safe/Fast variants, 4-byte
JMP-offset patch và automatic fault/spill rollback; chưa phân định các bảo đảm
đó với versioned ABI/state/frame migration.

Đây gồm độ lệch contract/prescription và khoảng trống normative, không phải
khẳng định mọi jump-table implementation mâu thuẫn immutable executable code.
Mở ISSUE để cập nhật SPEC; chưa sửa normative text hoặc implementation.

## 2. Context

VIR-SPC-0001/0002/0003 ACTIVE v2.2.0 §8 là current JIT architecture.
VIR-SPC-0017/0018 ACTIVE v3.9.0 §11.4, §14.1.1 và FFI/type contracts vẫn chi
phối typed callables, ABI, defaults và ownership. VIRC-PLN-0112 REVIEW ghi
các lựa chọn mới, không tự có thẩm quyền thay ACTIVE SPEC.

## 3. Expected Behavior

- Phân biệt fixed-ABI Safe/Fast dispatch với ABI/layout evolution và OSR.
  Mỗi capability có explicit contract/target scope, không quảng bá universal
  no-pause patch hoặc automatic recovery của arbitrary faults.
- Code hoàn chỉnh bất biến, version/dependencies giữ bởi lease; compilation
  artifacts độc lập scratch và program data ownership.
- ABI/layout update build/validate affected dependency generation, cooperative
  session safepoint rendezvous, stage migration và commit nhất quán.
- Pre-commit failure giữ bản cũ; post-commit rollback chỉ với verified
  compatibility/reverse migration; không tự hoàn tác external side effects.
- OSR chỉ tại supported safepoints với đủ state/ownership maps; FFI/unsupported
  frames hoãn hoặc từ chối.
- Giữ language type safety: function values/callers cũ không âm thầm nhận ABI/
  layout mới; no implicit raw ptr-to-callable conversion hoặc type-derived
  default initialization phát sinh từ hotpatch.

## 4. Actual Behavior

Các facts dưới đây ghi audit baseline trước normative revision ngày 2026-12-03;
không mô tả SPC revisions sau sửa. Kết quả hiện hành ở §9 và VIR-RPT-0018.

- CONFIRMED: VIR-SPC-0001/0002:563–568 gắn patch với 4-byte relative JMP offset,
  không process interruption và rollback khi fault/spill; 0003:568–573 tương ứng.
- CONFIRMED: §8 mô tả dual variants, CPU-pressure policy và blacklist chung,
  không định nghĩa affected generations, live layout migration hoặc OSR.
- OBSERVED: việc ghi RW dispatch data có thể tương thích immutable RX code;
  không lấy từ "patch" một mình làm bằng chứng sửa executable instructions.
- OBSERVED: các promises cũ chưa được qualify theo mode khi mode mới cần pause/
  migration hoặc không thể rollback state sau commit.
- CONFIRMED: language §11.4 không cho implicit ptr-to-callable; §14.1.1 duy trì
  một callable identity/full-arity ABI cho declaration. Quan hệ qua generation
  chưa được chốt trong current JIT contract.

## 5. Reproduction

```sh
sed -n '519,568p' papers/VIR/specs/VIR-SPC-0001_vir_architecture.md
sed -n '519,568p' papers/VIR/specs/VIR-SPC-0002_vir_architecture_english.md
sed -n '524,573p' papers/VIR/specs/VIR-SPC-0003_vir_architecture_vietnamese.md
sed -n '2016,2025p' papers/VIR/specs/VIR-SPC-0017_language_specification_english.md
sed -n '2645,2658p' papers/VIR/specs/VIR-SPC-0017_language_specification_english.md
```

Audit ngày 2026-12-03 tại dirty HEAD
`1e3ffa9253050f5cee993573e78e7bd774c392d2`; đây là contract comparison,
không runtime fault reproducer.

## 6. Evidence

CONFIRMED: normative passages và approved PLAN nêu trên.
CONFIRMED_USER: immutable code + leases; both ABI/layout and OSR in phases;
cooperative safepoints; automatic migration only when proven compatible plus
explicit initialization/migration; affected-generation atomic transition;
verified rollback; native pointers with precise maps/pinning.
NOT_VERIFIED: runtime support, OS API qualification hoặc fault recovery.
VIR-SPC-0008/0024 đang DRAFT, không được dùng để override các ACTIVE contracts.

## 7. Scope

### Affected

JIT capability/mode semantics; versioned callable/type/ABI identity; generation
activation, state migration, OSR, failure/rollback, library/provider ownership,
target qualification và cost/absence boundaries.

### Not affected / Unknown

Không chốt mới automatic tiering thresholds, platform API spellings hoặc nguồn
động phải được chấp nhận ở mọi target. Graph/borrow/pinning details do
VIR-ISS-0025 sở hữu; compiler IR contract do VIR-ISS-0023 sở hữu.
Không sửa compiler, runtime, public API hoặc SPEC trong lượt mở ISSUE.

## 8. Impact

Contract chưa phân mode có thể dẫn tới false conformance hoặc state/ABI safety
assumptions sai khi triển khai. S2/P1; chưa có runtime correctness claim.

## 9. Preliminary Analysis

Định hướng đã được người dùng duyệt, không cần chọn lại architecture đó.
Future normative revision phải phân biệt safety guarantee với scheduling/tiering
policy và target mechanism. Compiler-host worker service không được trở thành
implicit executor cho mọi generated program; VIR-SPC-0007 và §1.2 vẫn áp dụng.

Cần quyết định rõ old/new function values, defaults, callbacks, suspended tasks,
cleanup states và unavailable migration. Không giả định OSR hoặc migration
tự cho phép thay source type, bypass borrow rules hoặc dùng raw addresses như
typed functions. Các chi tiết mới chưa được duyệt phải hỏi người dùng.

### Normative revision result — 2026-12-03

VIR-SPC-0001/0002/0003 v2.3.0 §8 và VIR-SPC-0017/0018 v3.10.0
§1.2.2 phân modes, immutable leases, affected-generation/old-callable safety,
cooperative migration, OSR, abort/verified rollback và target/provider contracts.
VIR-SPC-0007/0028 v1.2.0 giữ host/executor và suspended-task boundaries.
Không chọn thêm external compensation framework; giữ abort invariant đã duyệt.

VIR-PLN-0017 và VIR-RPT-0018 ghi actual edits, acceptance mapping và checks.
Các SPC trên vẫn ACTIVE; ISSUE chuyển VERIFYING cho contract closure evidence,
không giữ mâu thuẫn cũ như current normative rule. Chưa CLOSED: không có
registered regression mới được thêm/chạy trong phạm vi chỉ sửa giấy tờ.
Compiler/runtime criteria và architecture mechanisms chi tiết vẫn ở VIRC.

## 10. Acceptance Criteria

- [x] Cập nhật đồng bộ JIT §8 trong ba architecture SPEC bằng approved
  normative version/history; loại bỏ hoặc qualify prescription/promise không
  áp dụng cho generation/ABI/layout/OSR mode.
- [x] Chốt capability và transition matrix cho fixed-ABI dispatch, ABI/layout
  evolution, migration và OSR; targets và unsupported outcomes explicit.
- [x] Chốt generation identity/commit, queued/in-flight/new calls, callables,
  generic instances, callback provenance và layout/type compatibility.
- [x] Cooperative safepoint và affected-generation transaction được quy định;
  no partial generation/frame/data visibility và không tùy tiện force FFI.
- [x] Chốt staging/migration effect safety, pre-commit abort, verified
  post-commit rollback và external-resource/side-effect boundaries.
- [x] Giữ explicit defaults, full-arity callable ABI và no implicit ptr-call;
  mọi extension cần có contract riêng được duyệt thay vì API/code workaround.
- [x] Phân compiler-host workers khỏi program executor/provider policy, giữ
  zero-cost absence và target-specific executable-memory qualification.
- [x] VIRC-PLN-0112 và VIRC-ISS-0132 ghi SPEC prerequisite; prior design approval
  không được coi là ACTIVE language contract hoặc implementation authorization.
- [ ] Contract review/REPORT và VPS gates trước closure; runtime/compiler tests
  và implementation acceptance giữ tại VIRC owner.

## 11. Related Papers

### Issues

VIR-ISS-0023/0025; VIRC-ISS-0132 và VIRC-ISS-0096 (historical implementation).

### Plans

VIRC-PLN-0112; future VIR SPEC revision PLAN chưa tạo.

### Reports

VIRC-RPT-0101 là historical execution evidence, không nghiệm thu contract
ABI/layout/OSR mới. Chưa có REPORT chốt normative revision này.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | OPEN: ghi current JIT architecture prescription/contract gaps so với approved generation/ABI/layout/OSR design; phân biệt ambiguity/extension với blanket contradiction, giữ no-code/no-SPEC-edit scope. |
| 2026-12-03 | Linked VIRC-ISS-0132 |
| 2026-12-03 | Linked VIRC-ISS-0133 |
| 2026-12-03 | Linked VIRC-PLN-0112 |
| 2026-12-03 | Linked VIRC-PLN-0113 |
| 2026-12-03 | Linked VIR-ISS-0023 |
| 2026-12-03 | Linked VIR-ISS-0025 |
| 2026-12-03 | Linked VIR-PLN-0017 |
| 2026-12-03 | Linked VIR-RPT-0018 |
| 2026-12-03 | VERIFYING: normative changes implemented in ACTIVE SPC revisions under explicit user authorisation; historical baseline preserved, acceptance mapped in VIR-RPT-0018, compiler qualification and registered-regression closure gate remain separate. |
