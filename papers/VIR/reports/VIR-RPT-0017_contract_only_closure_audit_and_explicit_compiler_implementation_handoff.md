---
id: "VIR-RPT-0017"
type: "REPORT"
domain: "VIR"
title: "Contract only closure audit and explicit compiler implementation handoff"
status: "ACCEPTED"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "language"
components: []
related:
  issues:
    - "VIR-ISS-0001"
    - "VIR-ISS-0002"
    - "VIR-ISS-0003"
    - "VIR-ISS-0012"
    - "VIR-ISS-0015"
    - "VIR-ISS-0016"
    - "VIR-ISS-0022"
  plans:
    - "VIR-PLN-0016"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIR-RPT-0017 — Contract only closure audit and explicit compiler implementation handoff

## 1. Executive Summary

Người dùng xác nhận ngày 2026-12-03: VIR-ISS là hợp đồng ngôn ngữ; phần hiện
tại không cần code. Báo cáo này đánh giá contract-only closure của bảy source
issues và explicit handoff các implementation obligations sang VIRC.
Không sửa canonical SPEC hoặc tuyên bố compiler/runtime hoàn thiện.

## 2. Source Issues

VIR-ISS-0001, VIR-ISS-0002, VIR-ISS-0003, VIR-ISS-0012, VIR-ISS-0015,
VIR-ISS-0016 và VIR-ISS-0022.

## 3. Source Plans

VIR-PLN-0016; scope correction do người dùng chỉ dẫn ngày 2026-12-03.
VIRC-PLN-0113 là kế hoạch implementation tiếp nhận, giữ DRAFT.

## 4. Implementation Summary

Chỉ thay governance papers: ghi current contract-only acceptance, giữ historical
implementation checklists, map residual obligations sang VIRC-ISS-0133,
VIRC-ISS-0121, VIRC-ISS-0105/0106 và VIRC-PLN-0113.

Agent đã lấn sang code/tests trước scope correction; các hunk/fixtures/runner
registration mới đó đã được rút. `walk_decl.vri` và defaults manifest được
so sánh khớp baseline trước patch; không promote binary hoặc bump version.
Intermediate build/probe logs không phải deliverable implementation.

## 5. Changes by Component

- Language issues: tách normative contract khỏi implementation acceptance,
  giữ lịch sử closure/reopening và phần implementation chưa xong.
- VIR-PLN-0016: ghi user-directed scope amendment; old implementation phases
  được giữ như historical intent, chuyển sang VIRC owner.
- VIRC-ISS-0133/VIRC-PLN-0113: giữ residual work mở; không chọn architecture
  hoặc hạ implementation gates.
- Canonical SPECs/source/tests: không chỉnh normative text hay source trong
  phạm vi contract/handoff được nghiệm thu bởi REPORT này.

## 6. Deviations from Plan

Original VIR-PLN-0016 gộp implementation closure và language contracts.
Theo chỉ dẫn người dùng, scope hiện tại chỉ là contract completion và handoff.
Đây là scope correction có căn cứ, không phải kết luận implementation đã pass.
VIR-RPT-0016 vẫn giữ kết luận chỉ hoàn thành một phần cho bằng chứng
implementation lịch sử.

## 7. Verification

### Tests

Không viết/thêm compiler regression code để đóng language contracts theo
chỉ dẫn no-code. Dùng đọc/đối chiếu các ACTIVE contracts, existing document
consistency gate `./run_tests.sh language-boundary`, `./paper registry --check`
và `./paper validate`. Kết quả cuối được ghi trong revision của REPORT.

### Regression

Không thay code đang giao. Các gate compiler, runtime, memory, backend,
bootstrap và regression vẫn là acceptance mở tại VIRC owners; không dùng
contract-only disposition để xóa hoặc đánh dấu các gate đó đã đạt.

### Conformance

- VIR-ISS-0001: canonical `of (...)` contract tại VIR-SPC-0017/0018 §4.2.1
  đã ACTIVE; compiler encoding/migration/tooling/bootstrap chuyển VIRC-ISS-0133.
- VIR-ISS-0002: observable type/identity/compatibility semantics thuộc active
  language type/function contracts; internal structural representation, poison,
  type facts, verifier và complexity là compiler architecture tại VIRC-ISS-0121
  và residual mapping của VIRC-ISS-0133. Không chọn TypeId hay Typed HIR ở đây.
- VIR-ISS-0003: §13.7 và VIR-SPC-0026 định nghĩa canonical retry/rethrow,
  placement/state/error semantics và compatibility/migration boundary;
  tooling/compiler qualification chuyển VIRC-ISS-0133.
- VIR-ISS-0012: bilingual ownership matrix §1.2 cùng VIR-SPC-0028 ACTIVE;
  native type guarantee, library policy và framework/tooling ownership đã chốt.
  §24.4 giữ cả `lock` và `!!` theo revision hiện hành; qualification atomic/
  provider/runtime giữ tại VIRC-ISS-0133/0105/0106, không đổi source form ngầm.
- VIR-ISS-0015: §14.1.1 định nghĩa explicit trailing defaults, declaration scope,
  order/effects/errors/ownership, generic/import và full-arity indirect ABI;
  implementation residual giữ VIRC-ISS-0133, không dựa vào closure hẹp 0062.
- VIR-ISS-0016: §14.1.2 định nghĩa expected-type nominal zero-payload enum
  lookup, lexical priority, visibility, exact-or-fold ambiguity và qualification;
  implementation residual giữ VIRC-ISS-0133, không dựa vào closure hẹp 0063.
- VIR-ISS-0022: §4.6.1 và VIR-SPC-0005 v1.1.0 định nghĩa per-iteration lifetime,
  live graph preservation và reclaim unrelated temporaries trên mọi exit;
  không hứa flat RSS vô điều kiện. Selective reclamation/measurement/targets
  chuyển VIRC-ISS-0133.

Both language SPECs: ACTIVE v3.9.0; memory SPEC ACTIVE v1.1.0;
deprecation/concurrency contracts ACTIVE v1.1.0. Không tạo semantics mới.

## 8. Acceptance Criteria

- Contract-only scope do người dùng chỉ dẫn rõ; đã ghi current disposition
  vào từng source issue và PLAN, không sửa lịch sử cũ.
- Mỗi source issue có normative decision/reference hiện hành hoặc explicit
  transfer của compiler-only architectural obligations.
- Implementation obligations có open VIRC owner và DRAFT PLAN; các gate cũ
  còn nguyên để future REPORT đánh giá, không bị xem là completed.
- Existing document gate và VPS validation phải sạch trước status closure.
- Closure ở REPORT này chỉ áp dụng bảy VIR contract records, không áp dụng
  VIRC-ISS-0133/0121/0105/0106 hoặc compiler implementation qualification.

## 9. Known Limitations

Compiler/type core, migration tools, default/selector/ownership and memory
qualification còn việc. Các pending architecture decisions phải hỏi người dùng.
Report này không chứng nhận runtime, speedup, target completeness hoặc self-host.

## 10. Remaining Work

VIRC-ISS-0133 + VIRC-PLN-0113 giữ residual implementation; VIRC-ISS-0121 là typed
boundary owner và VIRC-ISS-0105/0106 giữ async/GPU execution. Compiler multi-thread
và JIT completion có VIRC-ISS-0131/0132, VIRC-PLN-0111/0112, chỉ planning.
Các implementation records tiếp tục mở sau contract closure.

## 11. Conclusion

READY_FOR_CLOSE

Chỉ cho contract-only disposition của bảy VIR source issues sau document/VPS
gates. Không kết luận compiler implementation READY_FOR_CLOSE.

## 12. Related Papers

VIR-PLN-0016, VIR-RPT-0016; VIR-SPC-0017/0018/0005/0026/0028;
VIRC-ISS-0133/0121/0105/0106 và VIRC-PLN-0113.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | REVIEW: ghi explicit user scope correction, no-code rollback, normative contract audit và implementation handoff; acceptance/status closure chờ document/VPS gates. |
| 2026-12-03 | ACCEPTED for contract-only closure/handoff: existing language-boundary gate PASS, registry synchronized and VPS validation PASS (700 production papers, 3 examples); no implementation qualification or code change accepted. |
