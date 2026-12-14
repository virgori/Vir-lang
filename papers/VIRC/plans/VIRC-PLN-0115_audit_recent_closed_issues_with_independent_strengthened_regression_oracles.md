---
id: "VIRC-PLN-0115"
type: "PLAN"
domain: "VIRC"
title: "Audit recent closed issues with independent strengthened regression oracles"
status: "COMPLETED"
created: "2026-12-07"
updated: "2026-12-07"
owners:
  - "verification"
components: []
related:
  issues:
    - "IVIR-ISS-0003"
    - "STLB-ISS-0061"
    - "STLB-ISS-0062"
    - "STLB-ISS-0063"
    - "STLB-ISS-0067"
    - "STLB-ISS-0068"
    - "STLB-ISS-0069"
    - "STLB-ISS-0070"
    - "STLB-ISS-0071"
    - "STLB-ISS-0072"
    - "STLB-ISS-0073"
    - "STLB-ISS-0074"
    - "VIR-ISS-0001"
    - "VIR-ISS-0002"
    - "VIR-ISS-0003"
    - "VIR-ISS-0012"
    - "VIR-ISS-0015"
    - "VIR-ISS-0016"
    - "VIR-ISS-0022"
    - "VIRC-ISS-0103"
    - "VIRC-ISS-0104"
    - "VIRC-ISS-0109"
    - "VIRC-ISS-0119"
    - "VIRC-ISS-0120"
    - "VIRC-ISS-0122"
    - "VIRC-ISS-0123"
    - "VIRC-ISS-0124"
    - "VIRC-ISS-0125"
    - "VIRC-ISS-0126"
    - "VIRC-ISS-0127"
    - "VIRC-ISS-0128"
    - "VIRC-ISS-0129"
    - "VIRC-ISS-0130"
    - "VIRC-ISS-0135"
    - "VIRON-ISS-0005"
    - "VIRON-ISS-0006"
    - "VLSP-ISS-0003"
  plans: []
  reports:
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0115 — Audit recent closed issues with independent strengthened regression oracles

## 1. Objective

Audit mọi ISSUE đã CLOSED trong khoảng 2026-11-22..2026-12-07 theo user.
Đọc lỗi gốc/acceptance/test logic; đề xuất và bổ sung missing oracles, chạy
enhanced tests thật; xác nhận CLOSED khi đủ evidence, reopen khi lỗi tái hiện.

## 2. Source Issues

Frozen scope: docs/evidence/acceptance-2026-12-07/closure-audit/scope.tsv.
Có 37 ISSUE: 30 implementation và 7 language-contract-only closures.
Năm papers thiếu explicit close-date row được chọn vì created trong window
và currently CLOSED; không dùng updated date làm chính xác ngày đóng.

## 3. Scope

### In Scope

Current native binary/source snapshot, test logic, strengthened fixtures and
runner registration, existing owning suites, independent outputs/negative/
mutation controls, optimization coverage và governance disposition từng ISSUE.

### Out of Scope

Không tự sửa compiler/stdlib production code để che fail. Không đổi semantics/
architecture hoặc compiler version trong verification-only audit. Không dùng
runtime fail để reopen một language contract chỉ được đóng ở normative scope.

## 4. Current Architecture

run_tests.sh dùng native virc và registered native contract tools. Scope có
native/cross-target compiler, memory/performance, stdlib/audio/media, Viron/HTTP,
LSP và language papers. Source tree dirty, git HEAD 1e3ffa92; current binary
2026.2.50. Hash snapshot compiler-baseline.sha256 lưu trước execution.
Các historical REPORTs giữ nguyên claim context, audit mới bổ sung evidence.

## 5. Proposed Architecture

Không thay production architecture. Audit oracle độc lập với implementation:
expected values/format parsers/byte comparisons; positive controls tách
compile failures khỏi semantics; negative/mutation cases chứng minh test thật
sự bắt bug thay vì chỉ thấy PASS marker hay nonzero code bất kỳ.

Thiếu tool/hardware/dependency là NOT_VERIFIED/BLOCKED, không CONFIRMED_CLOSED,
không suy là product regression. Scope/coverage thiếu phải ghi rõ.

## 6. Design Decisions

CONFIRMED_USER: cửa sổ 15 ngày, không chỉ quanh 22/11; user authorise bổ sung
và chạy test, reopen khi enhanced tests chứng minh lỗi. Test-only work không
là permission sửa bug production hoặc tự chốt architecture.
Contract-only VIR closures phải dùng đúng normative acceptance và handoff owner.

## 7. Implementation Plan

1. Freeze scope/versions, đọc source ISSUE/REPORT và runner registration.
2. Ghi test gaps/proposed enhancements theo ISSUE, thêm test/registration.
3. Run owning suites và enhanced coverage với exact logs/status; kiểm oracle
   mutation và positive controls; kiểm current artifact/binary consistency.
4. Map evidence vào từng criterion: CONFIRMED_CLOSED, REOPENED hoặc NOT_VERIFIED.
5. REPORT accepted và reciprocal paper/registry validation; giữ audit không
   hoàn tất khi còn required ISSUE chưa có disposition/evidence.

## 8. Compatibility

Giữ APIs/source semantics; không downgrade assertion để đạt PASS. Existing tests
được giữ, oracle thêm phải đúng active contract và error/target capabilities.

## 9. Migration

Không migration production. Tests mới đăng ký qua owning run_tests.sh mode/
group; proof/logs trong dated evidence path. Reopen giữ historical accepted
REPORT, bổ sung audit revision/report và status REOPENED rồi TRIAGED.

## 10. Validation Plan

Per-issue semantic edge cases, optimizer O0–O3 khi áp dụng, exact diagnostics/
no-artifact, independent data oracle, repeat/stress and runner-negative controls.
Performance/target claims cần measured evidence riêng; compile-only không hardware
PASS. Registry --check, paper validate và diff --check khi final.

## 11. Risks

False pass do constant inputs, same implementation as oracle, conditional hardware
skip hoặc tests chỉ in marker. False reopen do broken test/environment. Mitigation:
independent expected data, adversarial input, positive/mutation controls, stable
binary hashes và classification rõ. Không retain malformed test as product fail.

## 12. Rollback Strategy

Chỉ chỉnh test/paper hunks do audit tạo; không reset dirty tree. Nếu test sai,
sửa oracle và rerun trước disposition; không xóa actual failing product evidence.

## 13. Exit Criteria

- [x] 37 ISSUE có logic audit + gap/proposal + current evidence/disposition.
- [x] Enhanced tests registered/run; confirmations chỉ trong exact scope;
  six full qualifications explicitly NOT_VERIFIED, tracked by VIRC-ISS-0136.
- [x] Reproduced failures reopen đúng ISSUE, không tự sửa production.
- [x] REPORT map logs/limitations và registry/VPS checks clean.

Audit completion does not mean every source ISSUE is closed or every test is
green: accepted VIRC-RPT-0133 concludes FAILED_VERIFICATION. Fix/requalification
work remains at reopened IVIR-ISS-0003/VIRC-ISS-0130 and new
STLB-ISS-0075/VIRC-ISS-0136; no production implementation is completed here.

## 14. Related Papers

Frozen source IDs tại scope.tsv; accepted historical reports được đối chiếu.
VIR-RPT-0017 xác định seven contract-only closures; VIRC residual issues giữ
implementation obligations, không bị coi đã xong bởi normative closure.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | ACTIVE → COMPLETED after accepted VIRC-RPT-0133: 37 dispositions, registered strengthened tests, two reopenings, six pending full qualifications and explicit follow-up owners; completion is of the audit, not production fixes. |
| 2026-12-07 | ACTIVE under explicit audit request; froze 37 recent CLOSED issues, current binary/source evidence and strengthened-oracle/disposition rules; tests authorised, production fixes excluded. |
| 2026-12-07 | Linked VIRC-RPT-0133 |
| 2026-12-07 | Linked IVIR-ISS-0003 |
| 2026-12-07 | Linked STLB-ISS-0061 |
| 2026-12-07 | Linked STLB-ISS-0062 |
| 2026-12-07 | Linked STLB-ISS-0063 |
| 2026-12-07 | Linked STLB-ISS-0067 |
| 2026-12-07 | Linked STLB-ISS-0068 |
| 2026-12-07 | Linked STLB-ISS-0069 |
| 2026-12-07 | Linked STLB-ISS-0070 |
| 2026-12-07 | Linked STLB-ISS-0071 |
| 2026-12-07 | Linked STLB-ISS-0072 |
| 2026-12-07 | Linked STLB-ISS-0073 |
| 2026-12-07 | Linked STLB-ISS-0074 |
| 2026-12-07 | Linked VIR-ISS-0001 |
| 2026-12-07 | Linked VIR-ISS-0002 |
| 2026-12-07 | Linked VIR-ISS-0003 |
| 2026-12-07 | Linked VIR-ISS-0012 |
| 2026-12-07 | Linked VIR-ISS-0015 |
| 2026-12-07 | Linked VIR-ISS-0016 |
| 2026-12-07 | Linked VIR-ISS-0022 |
| 2026-12-07 | Linked VIRC-ISS-0104 |
| 2026-12-07 | Linked VIRC-ISS-0109 |
| 2026-12-07 | Linked VIRC-ISS-0119 |
| 2026-12-07 | Linked VIRC-ISS-0120 |
| 2026-12-07 | Linked VIRC-ISS-0122 |
| 2026-12-07 | Linked VIRC-ISS-0123 |
| 2026-12-07 | Linked VIRC-ISS-0124 |
| 2026-12-07 | Linked VIRC-ISS-0125 |
| 2026-12-07 | Linked VIRC-ISS-0126 |
| 2026-12-07 | Linked VIRC-ISS-0127 |
| 2026-12-07 | Linked VIRC-ISS-0128 |
| 2026-12-07 | Linked VIRC-ISS-0129 |
| 2026-12-07 | Linked VIRC-ISS-0130 |
| 2026-12-07 | Linked VIRC-ISS-0135 |
| 2026-12-07 | Linked VIRON-ISS-0005 |
| 2026-12-07 | Linked VIRON-ISS-0006 |
| 2026-12-07 | Linked VLSP-ISS-0003 |
