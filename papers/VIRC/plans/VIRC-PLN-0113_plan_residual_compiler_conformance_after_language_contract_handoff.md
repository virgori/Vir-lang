---
id: "VIRC-PLN-0113"
type: "PLAN"
domain: "VIRC"
title: "Plan residual compiler conformance after language contract handoff"
status: "COMPLETED"
created: "2026-12-03"
updated: "2026-12-11"
owners:
  - "compiler"
components: []
related:
  issues:
    - "VIR-ISS-0023"
    - "VIR-ISS-0024"
    - "VIR-ISS-0025"
    - "VIRC-ISS-0105"
    - "VIRC-ISS-0121"
    - "VIRC-ISS-0133"
  plans:
    - "VIR-PLN-0016"
    - "VIR-PLN-0017"
    - "VIRC-PLN-0111"
    - "VIRC-PLN-0112"
  reports:
    - "VIR-RPT-0018"
    - "VIRC-RPT-0139"
    - "VIRC-RPT-0140"
    - "VIRC-RPT-0142"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0113 — Plan residual compiler conformance after language contract handoff

## 1. Objective

Lập PLAN truy vết compiler conformance tách khỏi language-contract closure.
Không triển khai code. Kiến trúc chỉ được chốt sau ý kiến người dùng.

## 2. Source Issues

VIRC-ISS-0133 cho residual handoff, VIRC-ISS-0121 cho typed boundary,
VIRC-ISS-0105 cho async/port execution. GPU-specific execution giữ owner
VIRC-ISS-0106, không được coi là đã nghiệm thu bởi PLAN này.

## 3. Scope

### In Scope

Inventory/mapping từng implementation criterion của bảy VIR-ISS, architectural
alternatives, dependency phases và future verification/closure gates.

### Out of Scope

Không code, không sửa language SPEC, không đóng compiler ISSUE bằng việc
language contract đã ACTIVE; không tự thay historical CLOSED/REJECTED records.

## 4. Current Architecture

VIR-RPT-0016 ghi canonical binding foundation, defaults/selectors/Saga changes
và partial evidence; source còn textual type inference trong lowering.
VIRC-ISS-0121 mô tả boundary cần hoàn thiện. Loop lowering còn escape-dependent
reset suppression; current language contract yêu cầu selective reclamation.
Các facts này là đầu vào PLAN, không phải kiến trúc đã duyệt.

## 5. Proposed Architecture

CONFIRMED_USER: chuỗi chính thức luôn là AST → HIR → MIR → LIR. Chọn phương án
lai: semantic tạo canonical structural TypeId facts trong side-table theo
NodeId/BindingId; chuẩn hóa Typed HIR thực sự từng hàm trước MIR và xử lý cuốn
chiếu để giảm RAM. HIR mang facts/provenance đã xác thực, không suy kiểu lại từ
strings/names, không bypass AST→MIR hoặc chỉ đổi tên raw AST thành HIR.
Trước khi thu hồi HIR, metadata còn cần phải chuyển sang owner hợp lệ.
Storage growable, identity/provenance và missing/stale-fact rejection là
acceptance của VIRC-ISS-0121, không được bỏ khi chuyển từng phase.

CONFIRMED_USER: immutable worker snapshots/local caches và deterministic session
coordinator publication; artifact-owned memory chuyển ownership; work-stealing
với CPU/RAM admission và compilation/JIT service chung. JIT dùng native pointers
và precise root/reference maps; pin hoặc hoãn/từ chối untracked raw/FFI cases.
Các lựa chọn này là dependency của VIRC-PLN-0111/0112, không chứng nhận selective
lexical graph reclamation hoặc toàn bộ conformance residual đã triển khai.
Allocator/promotion design cho lexical reclamation còn cần đề xuất và duyệt.
Lựa chọn concurrency và memory phải tương thích với ownership/lifetime
ngôn ngữ, không sửa semantics để khớp implementation.

## 6. Design Decisions

CONFIRMED_USER: VIR-ISS chỉ là hợp đồng; hiện chỉ lập PLAN.
CONFIRMED_USER: semantic NodeId/BindingId structural TypeId side-table và
normalized per-function Typed HIR bắt buộc trước MIR, streaming theo canonical
chain; immutable snapshots/coordinator publication và context/region/
scheduler architecture đã ghi tại VIRC-PLN-0111/0112. Lựa chọn mới này được
người dùng trả lời tường minh, thay pending representation trong bản DRAFT đầu.
PENDING_USER: concrete conversion/poison verification design, selective lexical
graph reclamation và tooling migration khi được trình; không tự suy rằng
approval typed boundary đã chọn mọi thuật toán compiler/runtime còn lại.
Compiler design decisions không được dùng để thay semantics của VIR contracts.

## 7. Implementation Plan

Các phase dự kiến, chưa triển khai:
1. Map mỗi historical checkbox sang owner/evidence, giữ nguyên failure oracles.
2. Cụ thể hóa semantic side-table → normalized per-function Typed HIR → MIR →
   LIR đã duyệt và trình phần type/compatibility core
   chi tiết; tách thành reviewable VIRC phases, giữ fail-closed mutation/growth
   gates và không triển khai code trong công việc planning hiện tại.
3. Trình scope/ownership/default/selector/generic/Saga conformance work dựa
   trên kiến trúc đã duyệt; không dựa vào string spelling exemptions.
4. Trình region/graph promotion/reclamation và all-exit cleanup contract của
   implementation, gồm resource và memory measurement boundaries.
5. Sau authorization code riêng, chạy native registered gates, target matrix,
   self-host/version/sync và lập accepted implementation REPORTs.

Source owners dự kiến: `compiler/src/semantic/**`, `lower/ast_to_mir/**`,
`ir/**`, `rt/alloc/**`, tooling và owning tests nêu trong source issues.
Chưa cấp API/module name mới hoặc chọn implementation cụ thể.

## 8. Compatibility

SPEC prerequisite: VIR-ISS-0023 giải quyết IR architecture conflict và giữ HIR;
VIR-ISS-0025 làm rõ JIT-specific pinning/OSR lifetime và allocator guarantees.
Nếu tích hợp JIT evolution, VIR-ISS-0024 cũng là prerequisite. Các phần phụ thuộc
cần approved ACTIVE SPEC revision trước implementation conformance. Không mở
lại bảy language contracts chỉ vì các scope bổ sung này; PLAN vẫn DRAFT/no-code.

Giữ nguyên approved language semantics và migration policy. Không thu hẹp
type/lifetime contract chỉ vì một backend chưa hỗ trợ; unsupported cases
phải explicit và được qualification riêng.

Normative update 2026-12-03: VIR-SPC-0001/0002/0003 v2.3.0,
VIR-SPC-0017/0018 v3.10.0 và VIR-SPC-0005/0007/0028 v1.2.0 đã ACTIVE
sau yêu cầu cập nhật SPC của người dùng; VIR-PLN-0017 / VIR-RPT-0018 ghi
actual paper changes. SPEC prerequisites trên đã có văn bản hiện hành;
implementation vẫn phải chứng minh tuân thủ từng capability/invariant. Không
coi trạng thái VIR-ISS hoặc paper validation là compiler/runtime PASS; không
authorise code hoặc chọn cơ chế kiến trúc chi tiết mới.

## 9. Migration

Chỉ chuyển governance ownership và links trong lượt này.
Historical evidence/closure corrections được giữ, không retroactively biến
compiler tests thành language-design decisions.

## 10. Validation Plan

Typed-boundary gates phải chứng minh actual normalized HIR trước MIR cho mọi
hàm, không raw-AST relabel/bypass, không thiếu/stale/poison facts; kiểm metadata
handoff và measured peak live IR/RAM khi streaming.

Future execution phải cover đủ các criteria của source issues, bao gồm
negative/no-artifact, metadata mutation, complexity, measured memory,
ownership/exits, O0–O3, targets, sync, fixed point và version ledger.
Planning-only kiểm registry, reciprocal links và VPS validation; không
tuyên bố runtime hoặc implementation PASS.

## 11. Risks

Bỏ sót checkbox khi handoff, dùng narrow tests thay architectural evidence,
hoặc tự chọn representation/memory policy. Mitigation: explicit mapping,
pending decision log và owner-specific REPORTs.

## 12. Rollback Strategy

Không có code để rollback. Nếu scope/owner mapping sai, sửa paper bằng
revision history, giữ identity và source evidence.

## 13. Exit Criteria

Mỗi criterion có owner và thiết kế được duyệt; implementation sau này có
accepted REPORT theo VIRC-ISS gates. PLAN giữ DRAFT và không authorise code.

## 14. Related Papers

VIR-PLN-0016, VIR-RPT-0016/0017, bảy VIR source issues và VIRC source issues.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | DRAFT: tách compiler implementation khỏi language contracts; giữ architecture pending và phạm vi no-code. |
| 2026-12-03 | Linked VIR-PLN-0016 |
| 2026-12-03 | User explicitly selected mandatory semantic Typed AST/NodeId/BindingId structural TypeId side-tables and associated snapshot/coordinator/ownership decisions; representation is no longer pending, remaining residual architecture stays DRAFT and no-code. |
| 2026-12-03 | Linked VIRC-PLN-0111 |
| 2026-12-03 | Linked VIRC-PLN-0112 |
| 2026-12-03 | User clarified canonical AST → HIR → MIR → LIR is always mandatory and selected semantic side-table plus normalized per-function Typed HIR streaming; replaced earlier HIR-optional decision, added VIR-ISS-0023/0024/0025 prerequisites and preserved DRAFT/no-code scope. |
| 2026-12-03 | Linked VIR-ISS-0023 |
| 2026-12-03 | Linked VIR-ISS-0024 |
| 2026-12-03 | Linked VIR-ISS-0025 |
| 2026-12-03 | Linked VIR-PLN-0017 |
| 2026-12-03 | Linked VIR-RPT-0018 |
| 2026-12-03 | Recorded ACTIVE IR/JIT/memory SPC revisions from VIR-PLN-0017 and VIR-RPT-0018; normative text is now available while implementation approval/qualification gates and PLAN status remain unchanged. |
| 2026-12-10 | Linked VIRC-RPT-0139 |
| 2026-12-10 | IMPLEMENTING (`VIRC-RPT-0139`, `virc 2026.2.55`): completed and verified implicit loop/helper auto-arena reclamation, default-parameter nominal/structural typing, and selector callable-field conformance; remaining canonical Typed HIR streaming tracked under `VIRC-ISS-0121`. |
| 2026-12-10 | Linked VIRC-RPT-0140 |
| 2026-12-10 | IMPLEMENTING (`VIRC-RPT-0140`, `virc 2026.2.56`): closed `VIRC-ISS-0121` (canonical semantic side-table + mandatory streaming normalized per-function Typed HIR + fail-closed verifier + zero legacy string-name lowering, bit-exact Stage-2/3 fixed point, `-33.6%` user CPU, `124/124` LSP checks); residual generic/Saga migration tooling and cross-target matrix remain open on `VIRC-ISS-0133`. |
| 2026-12-11 | Linked VIRC-RPT-0142 |
| 2026-12-11 | COMPLETED (`VIRC-RPT-0142`, `virc 2026.2.58`): `VIRC-ISS-0133` CLOSED with all 11 ACs verified on bit-exact self-hosted `virc 2026.2.58`, rebuilt `vir-lsp 1.3.2` & `viron 2.1.0`, full 7-issue traceability matrix, and GPU execution preserved on `VIRC-ISS-0106`. |
