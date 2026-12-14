---
id: "VIR-PLN-0017"
type: "PLAN"
domain: "VIR"
title: "Align active IR JIT generation and arena memory contracts with approved architecture"
status: "COMPLETED"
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
    - "VIRC-PLN-0111"
    - "VIRC-PLN-0112"
    - "VIRC-PLN-0113"
  reports:
    - "VIR-RPT-0018"
supersedes: null
superseded_by: null
tags: []
---

# VIR-PLN-0017 — Align active IR JIT generation and arena memory contracts with approved architecture

## 1. Objective

Cập nhật ACTIVE SPEC theo quyết định người dùng, giải quyết IR/JIT/memory
contract alignment của VIR-ISS-0023/0024/0025. Chỉ sửa papers; không triển khai
compiler/runtime/tests, không đổi compiler version hoặc nghiệm thu performance.

## 2. Source Issues

VIR-ISS-0023: giữ mandatory HIR; VIR-ISS-0024: JIT generations/ABI/layout/OSR;
VIR-ISS-0025: relocation/pinning/cleanup và allocator thread safety.

## 3. Scope

### In Scope

Architecture SPC-0001/0002/0003; focused memory SPC-0005; boundary SPC-0007;
bilingual language SPC-0017/0018; task-lifetime cross-reference SPC-0028.
Version/history, reciprocal links, specification consistency and report.

### Out of Scope

Compiler/stdlib/LSP code, new APIs, target qualification, worker algorithms,
performance thresholds, new automatic tiering policy và runtime recovery.

## 4. Current Architecture

Audit trước sửa: architecture vừa cho direct AST→MIR vừa yêu cầu HIR; JIT §8
prescribe 4-byte jump/no-pause/automatic rollback; §6.2 gọi heap thread-safe.
Focused STLB-SPC-0002 và stdlib TLSF xác nhận shared heap chưa synchronized.
Current compiler legacy lowerers không phải bằng chứng canonical HIR conformance.

## 5. Proposed Architecture

AST → HIR → MIR → LIR bắt buộc. Semantic NodeId/BindingId structural TypeId
side-table → normalized Typed HIR từng hàm → MIR, xử lý cuốn chiếu; giữ facts,
provenance, ownership và metadata còn dùng. Dependency DAG không bỏ stage.

JIT giữ immutable code, batch/call leases và artifact ownership. Fixed-ABI
publication tách khỏi affected-generation ABI/layout transaction và supported
safepoint OSR. Giữ cooperative pause, proven/explicit migration, precise native
reference maps, pin/defer/reject và pre/post-commit rollback đã chốt.

Pin không là lifetime extension; migration/OSR bảo toàn complete graph, loans,
Move/initialization, task/arena/cleanup và native representation. Thread-safe
allocation là provider capability, không phải hệ quả của private scratch.

## 6. Design Decisions

CONFIRMED_USER: toàn bộ lựa chọn trên đã được trả lời trong conversation;
yêu cầu “xử lí SPC đi” ngày 2026-12-03 authorise normative paper edits.
Không hỏi lại ABI/affected-generation policy đã duyệt. Lựa chọn kiến trúc mới
nếu có phải hỏi trước; không tự biến compile/JIT service thành program executor.

Alternatives đã xét và không chọn: bỏ HIR, whole-program HIR bắt buộc, global
pipeline lock, mandatory handles/boxing, deep-copy mọi artifact, arbitrary-PC
OSR và áp ABI mới lên old callers. Trade-off streaming là metadata-lifetime
discipline; safepoint/migration có pause và memory cost cần đo về sau.

## 7. Implementation Plan

1. Snapshot các SPC hiện hành, ghi contradictions và user decisions.
2. Đồng bộ HIR roles/normalization/streaming, diagram và provider-qualified heap.
3. Đồng bộ JIT modes/generation/ABI/layout/OSR/rollback và memory contract.
4. Tăng version/date/history, liên kết ISSUE/PLAN/REPORT và cập nhật VIRC gates.
5. Chạy paper registry/validation, diff và independent consistency review.

Đây là implementation của tài liệu, không là compiler implementation.

## 8. Compatibility

Giữ syntax, source typing, callable full-arity/default rules, borrow/lifetime
và native representation. Không đổi serialized compiler formats hoặc public API.
Loại inaccurate blanket prescriptions; không claim feature hiện đã chạy.

## 9. Migration

Existing compiler/JIT paths cần conformance work riêng tại VIRC-ISS-0121,
0131/0132/0133. Giữ historical evidence. DRAFT execution-model/backend papers
không override ACTIVE SPEC. Không update generated source hoặc binary.

## 10. Validation Plan

Registry synchronization, VPS reciprocal/schema/template gates, diff whitespace;
review English/Vietnamese parity, no-HIR-bypass, no unconditional heap safety,
JIT failure/lease/migration/cleanup constraints và version histories.
Không dùng paper validation làm runtime/regression qualification.

## 11. Risks

Đổi wording có thể vô tình đổi ownership hoặc ép provider policy. Mitigation:
precise scope, preserved baseline rules, conservative unsupported outcomes và
review từng approved decision. Các low-level mechanisms chưa duyệt vẫn ở VIRC.

## 12. Rollback Strategy

Nếu normative wording sai, sửa bằng versioned revision với user decision và
evidence; không reset working tree hoặc xóa lịch sử. Không có code cần rollback.

## 13. Exit Criteria

- [x] SPC revisions đồng bộ về IR, JIT và memory/provider boundaries.
- [x] Từng source ISSUE criterion được map sang normative evidence hoặc owner.
- [x] Registry/VPS/diff checks sạch và REPORT ghi actual changes/limitations.
- [x] VIRC plans nhận current SPEC versions, không coi normative edits là code PASS.

Không tự đóng ISSUE khi thiếu các closure gates hiện hành.

## 14. Related Papers

VIR-ISS-0023/0024/0025; VIRC-PLN-0111/0112/0113 và source compiler issues.
VIR-ISS-0022 là lexical baseline đã chốt, không mở lại vì scope JIT bổ sung.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | ACTIVE contract-only plan under explicit user request to update SPCs; records existing approved architecture without code, performance or implementation claims. |
| 2026-12-03 | Linked VIR-ISS-0024 |
| 2026-12-03 | Linked VIR-ISS-0025 |
| 2026-12-03 | Linked VIRC-PLN-0111 |
| 2026-12-03 | Linked VIRC-PLN-0112 |
| 2026-12-03 | Linked VIRC-PLN-0113 |
| 2026-12-03 | Linked VIR-RPT-0018 |
| 2026-12-03 | COMPLETED requested SPC-edit scope with eight ACTIVE versioned revisions and accepted VIR-RPT-0018; source issues remain VERIFYING for registered-regression closure evidence, VIRC implementation not authorised or qualified. |
