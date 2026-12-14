---
id: "VIR-RPT-0018"
type: "REPORT"
domain: "VIR"
title: "Active IR JIT and memory specification alignment audit"
status: "ACCEPTED"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "language"
components: []
related:
  issues:
    - "VIR-ISS-0023"
    - "VIR-ISS-0024"
    - "VIR-ISS-0025"
  plans:
    - "VIR-PLN-0017"
    - "VIRC-PLN-0111"
    - "VIRC-PLN-0112"
    - "VIRC-PLN-0113"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIR-RPT-0018 — Active IR JIT and memory specification alignment audit

## 1. Executive Summary

Đã cập nhật tám ACTIVE SPEC theo yêu cầu “xử lí SPC đi” ngày 2026-12-03.
Canonical AST → HIR → MIR → LIR giữ bắt buộc; semantic side-table kết hợp
normalized per-function Typed HIR và streaming. JIT generations/ABI/layout/OSR,
pinning/cleanup và heap provider contract được đồng bộ, có version/history.

Đây là kết quả normative paper edits, không compiler/runtime implementation.
VIR-ISS-0023/0024/0025 ở VERIFYING vì closure regression gate chưa hoàn tất;
không dùng VPS validation thay implementation/target/performance qualification.

## 2. Source Issues

VIR-ISS-0023, VIR-ISS-0024, VIR-ISS-0025.

## 3. Source Plans

VIR-PLN-0017 là contract-edit plan. VIRC-PLN-0111/0112/0113 nhận SPC versions
hiện hành, vẫn giữ REVIEW/REVIEW/DRAFT và không authorise code.

## 4. Implementation Summary

Lượt này chỉ sửa canonical SPC, ISSUE/PLAN/REPORT và paper registry.
Không sửa compiler, stdlib source, tests, generated source, binary hoặc compiler
version. Working tree có nhiều thay đổi sẵn; chúng không là kết quả REPORT này.
Snapshot tám SPC trước sửa nằm tại /private/tmp/vir-spc-revision-20261203/
để hỗ trợ session review; canonical evidence là các section/version bên dưới.

## 5. Changes by Component

- VIR-SPC-0001/0002/0003: 2.2.0 → 2.3.0. §3 và overview diagrams giữ actual
  normalized HIR; §6.2 bỏ blanket heap thread-safety và instant-all-memory
  wording; §8 thay unqualified dual-variant/JMP/no-pause/automatic-fault-rollback
  prescriptions bằng immutable generations, capability modes, transaction,
  migration/OSR, leases, verified rollback và target/provider obligations.
- VIR-SPC-0017/0018: 3.9.0 → 3.10.0. §1.2 làm rõ actual typed HIR/streaming,
  §1.2.2 quy định opt-in generation transitions, §4.6.2 giữ memory/cleanup/
  native-representation invariants. Metadata/display versions đồng bộ Anh–Việt.
- VIR-SPC-0005: 1.1.0 → 1.2.0. §2.4 phân owners, precise native root/reference
  maps, legal pinning, graph/Move/loan/OSR/task/cleanup và cost; §3.3.1 phân
  actual allocator provider, shared heap và legal release-owner protocols.
- VIR-SPC-0007: 1.1.0 → 1.2.0. §2.1 phân compiler-host scheduling và program
  executor; sửa authority note để DRAFT SPC-0008 không override ACTIVE contracts.
- VIR-SPC-0028: 1.1.0 → 1.2.0. §2.8 tính suspended frames/payloads/callbacks
  vào JIT safety; tách task affinity pin và object relocation pin, giữ task
  affiliation và exactly-once continuation/effects/cleanup.
- ISSUE/PLAN trace: giữ baseline evidence/historical choices, ghi normative
  result và current versions. SPEC metadata trỏ ISSUE/PLAN/REPORT; reverse prose
  references ở đây và source papers. Paper CLI hiện chỉ hỗ trợ reciprocal
  ISSUE/PLAN/REPORT links; không thay schema hoặc tool trong lượt này.

## 6. Deviations from Plan

Không có code implementation. Không hỏi lại affected-generation policy đã chốt:
câu hỏi ABI lặp đã được rút. Câu hỏi bổ sung về migration effects cũng được
rút; văn bản chỉ giữ abort/rollback guarantees đã duyệt, không chọn external
compensation framework hoặc tự cấp phép unsafe side effects.

Không đóng source ISSUE khi thiếu registered regression. Đây là giới hạn closure,
không là khoảng trống của các normative revisions nêu trên.

## 7. Verification

### Document and registry checks

PASS: ./paper registry --write; ./paper registry --check; ./paper validate.
Validator kiểm 705 production papers và 3 examples ở snapshot kiểm tra.
PASS: git diff --check -- papers.

### Consistency review

PASS: trực tiếp đối chiếu §3 và §8 của hai architecture bản English, nội dung
giống nhau; review bản Vietnamese tương ứng và hai bản language specification.
Kiểm mandatory HIR, semantic identities/normalization/provenance/poison gates,
streaming metadata lifetime, canonical diagrams và loại direct-bypass allowance.
Kiểm bỏ CPU <80%, fixed 4-byte jump, automatic fault/spill rollback/blacklist
như universal guarantees; giữ policy/provider distinction.
Kiểm pin không tăng lifetime, native unboxed representation, suspended-task
accounting, shared-heap capability và exactly-once cleanup.
Metadata/date/version/history và source links đã kiểm.

### Regression and runtime qualification

NOT_RUN: compiler/runtime/JIT/target/performance suites; không có implementation
được giao để qualification trong lượt này. Không thêm hoặc mở rộng registered
automated regression vì phạm vi user chỉ cho paper work. Ad-hoc section comparison
và paper validator không được báo là registered language regression.

[vir-paper-management](../../../.agents/skills/vir-paper-management/SKILL.md),
Workflow D yêu cầu: “Before closing each ISSUE, add or extend at least one
automated regression test”. Gate này chưa đáp ứng; source issues giữ VERIFYING.
Không tuyên bố runtime support hoặc closure chỉ từ document review.

## 8. Acceptance Criteria

### VIR-ISS-0023

- AC1: architecture v2.3.0 §3 và diagrams giữ canonical chain, bỏ bypass.
- AC2: language v3.10.0 §1.2 và cả ba architecture §3 thống nhất HIR role.
- AC3: architecture §3.1 quy định normalization, structural facts, generic/
  binding/source provenance và missing/stale/unresolved/poison rejection.
- AC4: §3.1 giữ per-function streaming, actual HIR và surviving metadata owners.
- AC5: language §1.2 và SPC-0007 §2.1 phân dependency DAG và program executor.
- AC6: VIRC-ISS-0121 / PLN-0111/0113 ghi current mandatory-HIR decision/versions.
- AC7: report/links/consistency/VPS evidence có ở đây; closure regression gate
  tại §7 chưa đạt nên không đánh dấu contract closure hoàn tất.

### VIR-ISS-0024

- AC1: ba architecture §8/version/history đồng bộ, qualify old prescriptions.
- AC2: §8.2 tách fixed-ABI publication, ABI/layout evolution và OSR, supported
  versus defer/reject outcomes; §8.5 ghi initial target qualification scope.
- AC3: §8.1–8.3 gắn generation với exact callable/type/layout/dependency facts,
  queued/in-flight/new users, generics/closures/callbacks và verified transitions.
- AC4: §8.3 cooperative session rendezvous và observable whole-group commit;
  unsupported foreign/frame/root states hoãn/từ chối, không partial visibility.
- AC5: §8.4 giữ staging/abort invariant, verified post-commit reverse migration
  và external-effect/resource boundaries, không invent compensation framework.
- AC6: §8.5 giữ callable/full-arity/default semantics và no implicit ptr-call.
- AC7: §8.1/8.5 cùng SPC-0007 §2.1 phân host/provider/absence/target boundaries.
- AC8: VIRC-PLN-0112 ghi normative revisions và implementation approval gates;
  VIRC-ISS-0132 acceptance vẫn yêu cầu conformance với SPEC, không paper PASS.
- AC9: report/links/VPS có; registered closure regression còn thiếu (§7).

### VIR-ISS-0025

- AC1: SPC-0005 §2.4, language §4.6.2 và SPC-0028 §2.8 đã version đồng bộ.
- AC2: §2.4 scoped pin/owner/release không tạo lifetime/whole-arena retention.
- AC3: precise graph/reference/loan/identity rules không rewrite scalar bits
  hoặc clone semantic Move/resource ownership.
- AC4: OSR preserves final code maps, definite initialization/moved state,
  borrow/arena/continuation và ensure/revert/cancel cleanup đúng một lần.
- AC5: artifact/session/code/application/task/external owners được phân rõ.
- AC6: native unboxed/flat representation và absence cost được giữ.
- AC7: architecture §6.2 và memory §3.3.1 reconcile provider thread-safety
  với STLB-SPC-0002; không suy shared TLSF safe từ private scratch.
- AC8: memory §2.4 và architecture §8.5 qualify pause/graph/RSS/retention costs.
- AC9: VIRC-PLN-0111/0112/0113 ghi revisions; unsupported transitions defer/reject.
- AC10: report/consistency/VPS có; registered closure regression còn thiếu (§7).

## 9. Known Limitations

Không chứng minh current compiler đã lower qua actual normalized HIR, có
concurrent allocator, native migration/OSR maps hoặc JIT generation lifecycle
hoàn chỉnh. Không có speedup/RAM/pause/target-support claim mới. Các low-level
mechanisms chưa duyệt phải trình người dùng khi thiết kế, không diễn giải
normative constraints thành approval cho bất kỳ algorithm/ABI encoding nào.

## 10. Remaining Work

Contract closure evidence còn tại VIR-ISS-0023/0024/0025. Compiler qualification
giữ ở VIRC-ISS-0121/0131/0132/0133 và VIRC-PLN-0111/0112/0113.
Không mở lại bảy language contracts đã chốt trong VIR-PLN-0016.

## 11. Conclusion

REQUIRES_FOLLOWUP

Requested SPC edits hoàn tất, ACTIVE và có paper/consistency verification.
Không nghiệm thu compiler hoặc đóng ISSUE khi thiếu registered regression gate.

## 12. Related Papers

VIR-PLN-0017; VIR-ISS-0023/0024/0025; VIR-SPC-0001/0002/0003,
VIR-SPC-0005/0007/0017/0018/0028; STLB-SPC-0002; VIRC-PLN-0111/0112/0113.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | ACCEPTED paper-change audit: eight ACTIVE SPC revisions, bilingual/architecture consistency and VPS evidence; source issues VERIFYING, registered-regression closure and all compiler implementation qualification remain unclaimed. |
