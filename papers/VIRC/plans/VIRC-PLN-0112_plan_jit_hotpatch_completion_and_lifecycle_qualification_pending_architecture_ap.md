---
id: "VIRC-PLN-0112"
type: "PLAN"
domain: "VIRC"
title: "Plan JIT generations with ABI layout migration and safepoint OSR"
status: "REVIEW"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "compiler"
components:
  - "jit-hotpatch"
  - "memory-ownership"
related:
  issues:
    - "VIR-ISS-0023"
    - "VIR-ISS-0024"
    - "VIR-ISS-0025"
    - "VIRC-ISS-0132"
  plans:
    - "VIR-PLN-0017"
    - "VIRC-PLN-0111"
    - "VIRC-PLN-0113"
  reports:
    - "VIR-RPT-0018"
supersedes: null
superseded_by: null
tags:
  - "planning-only"
  - "architecture-review"
---

# VIRC-PLN-0112 — Plan JIT generations with ABI layout migration and safepoint OSR

## 1. Objective

Lập kế hoạch hoàn thiện JIT hotpatch theo kiến trúc người dùng chọn, có
lifecycle/code-memory contract và qualification tường minh. Không triển khai code.
CONFIRMED_USER: scope đích bao gồm cả đổi ABI/layout và chuyển frame đang chạy
(on-stack replacement, OSR), triển khai theo từng phase với gate riêng.

## 2. Source Issues

VIRC-ISS-0132; lịch sử VIRC-ISS-0096 / VIRC-PLN-0082 / VIRC-RPT-0101.

## 3. Scope

### In Scope

Immutable code versions; publication, per-batch/call leases, admission/shutdown,
reclamation, dependency lifetimes, compiler service, profiling và target gates.
Bao gồm ABI/layout evolution, live-data migration và OSR theo scope người dùng
đã chọn; các cơ chế activation/migration/frame mapping đang được trình duyệt.

### Out of Scope

Không sửa source hoặc SPEC trong lượt lập PLAN. Transparent arbitrary fault
recovery và automatic tiering policy mới chưa được duyệt. Không tự suy rằng
scope ABI/layout/OSR đồng nghĩa được chuyển mọi layout, mọi frame hoặc mọi
instruction; phạm vi thực thi và unsupported behavior cần được chốt riêng.

## 4. Current Architecture

CONFIRMED: `jit/bridge.vri` có RW patch table, RX finalisation/cache hook,
Safe/Fast variants và mutex-protected active worker counter. Free kiểm counter
rồi destroy/free; source fields đã đọc chưa có explicit closing/generation
state. `tiered.vri` có mutable counters/tier state. Callback/patch storage
khởi tạo theo 64/256 constants. Historical tests tồn tại dưới `tests/jit/`;
không rerun hoặc sửa các tests trong công việc planning-only.

## 5. Proposed Architecture

Các quyết định sau đã được người dùng chọn, chỉ áp dụng cho PLAN; không phải
implementation claim hoặc authorization code.

1. Code versions bất biến, artifact-owned regions chuyển ownership sang session/
   JIT; code, metadata, callbacks và dependencies sống tới lease/reference cuối,
   độc lập với compilation scratch.
2. Compiler embedding dùng chung work-stealing compilation service và CPU/RAM
   budget, queue ưu tiên và context riêng theo loại job. Không nhập execution
   threads của chương trình vào pool compilation một cách ngầm định.
3. Scope đích gồm cả ABI/layout evolution và OSR, theo từng phase. Khi đổi ABI/
   layout, build/validate toàn bộ nhóm hàm và dependencies bị ảnh hưởng thành
   một generation để chuyển trong một giao dịch; không chọn adapter-only làm
   cơ chế mặc định giữ callers cũ.
4. Activation: thread chạy Vir thuộc session cùng tới cooperative safepoints,
   tạm dừng trong lúc chuyển và tiếp tục sau khi transaction hoàn tất.
   Không mặc định concurrent migration hoặc sửa instruction đang execute.
5. Migration tự động chỉ khi chứng minh được tương thích. Trường/kiểu mới cần
   giá trị khởi tạo hoặc hàm migration tường minh; không tự suy zero/null/default
   theo type. Không chứng minh/chuyển được đúng thì từ chối bản cập nhật.
6. OSR chỉ ở safepoints có đủ mapping locals/registers/ownership. FFI hoặc frame
   chưa hỗ trợ phải hoãn/từ chối chuyển; không chọn arbitrary-PC/native-FFI OSR.
7. Trước commit: failure hủy generation mới và tiếp tục generation cũ. Sau commit:
   chỉ rollback khi compatibility hoặc migration ngược đã được kiểm chứng.
   Không giữ snapshot/replay toàn bộ trạng thái làm baseline mặc định, và không
   tuyên bố rollback hoàn tác external side effects.
8. Batch/frame consistency phải theo cùng generation transaction: không trộn
   callers, callees, layouts hoặc frame maps khác generation sau commit.
   Frame cũ giữ version lease tới khi kết thúc hoặc được chuyển có kiểm chứng;
   OSR không tự xóa reference, borrow hay cleanup obligation đang sống.
9. Target ban đầu: macOS ARM64 và Linux x86-64. Qualification, W^X/protection,
   cache synchronization, publication ordering và ABI capability phải được
   chứng minh riêng theo target.

10. Giữ native pointers cho hotpatchable data. Compiler dùng precise root/
    reference maps để cập nhật tại safepoint; objects còn raw pointer/FFI không
    theo dõi được phải pin hoặc hoãn/từ chối migration. Không bắt buộc stable
    handles hay indirection mới cho mọi đối tượng.
11. Workers tính trên immutable snapshots và local caches; session coordinator
    merge/publish metadata theo thứ tự xác định, không khóa toàn pipeline.
12. Chuỗi chính thức luôn là AST → HIR → MIR → LIR. Semantic tạo structural
    TypeId/facts trong side-table theo NodeId/BindingId; chuẩn hóa Typed HIR
    thực sự từng hàm trước MIR, xử lý cuốn chiếu. HIR mang facts/provenance đã
    xác thực; không direct AST→MIR, không đổi tên raw AST hoặc suy kiểu từ chuỗi.
    Metadata cần cho final code/root/frame maps phải chuyển sang owner sống
    đủ lâu trước khi thu hồi per-function HIR/scratch.

Các lựa chọn trên đã được người dùng duyệt. State-machine/mapping/provider
details phải cụ thể hóa chúng và không âm thầm mở rộng supported cases hoặc
chọn architecture khác. Code/artifact region lifetime và application-owned
data lifetime phải được phân biệt: migration không được làm user data sống
nhờ compile scratch hoặc giải phóng nó cùng code version khi owner còn sống.

## 6. Design Decisions

- CONFIRMED_USER: immutable code, per-batch/call leases và reclaim sau lease cuối.
- CONFIRMED_USER: artifact-owned regions; ownership handoff trước scratch reset;
  shared budgeted compilation/JIT worker service với queues/context riêng.
- CONFIRMED_USER: cả ABI/layout evolution và OSR, triển khai theo phase.
- CONFIRMED_USER: affected dependency generation được build/validate và commit
  như một giao dịch, không chỉ patch từng hàm với ABI mới lên callers cũ.
- CONFIRMED_USER: cooperative session safepoint rendezvous, pause khi chuyển.
- CONFIRMED_USER: proven-compatible automatic migration kết hợp explicit
  initialization/migration; không chuyển đúng được thì từ chối update.
- CONFIRMED_USER: OSR chỉ ở supported safepoints có complete state/ownership maps;
  FFI/unsupported frames hoãn hoặc từ chối.
- CONFIRMED_USER: abort generation mới trước commit; post-commit rollback chỉ
  với compatibility/reverse migration đã kiểm chứng, không implicit external undo.
- CONFIRMED_USER: macOS ARM64 + Linux x86-64 trước.
- CONFIRMED_USER: native pointers + precise root/reference maps tại safepoints;
  raw/FFI references không theo dõi được phải pin hoặc hoãn/từ chối migration.
- CONFIRMED_USER: immutable worker snapshots/local caches; deterministic
  coordinator metadata publication, không global pipeline lock.
- CONFIRMED_USER: semantic NodeId/BindingId-to-structural-TypeId side-table,
  normalized Typed HIR từng hàm bắt buộc trước MIR và streaming; giữ canonical
  AST → HIR → MIR → LIR, không textual type re-inference.
- Automatic tiering policy mới, cụ thể ABI/layout change matrix, migration effect
  safety và publication/lease state machine cần specification trong PLAN trước
  implementation. Không coi unavailable metadata hoặc unprovable migration là
  lý do đoán layout/frame hay nhận success giả.

## 7. Implementation Plan

Chỉ là các phase dự kiến sau khi architecture được duyệt, chưa triển khai:
1. Inventory current owners/evidence, profile serial/parallel baselines và lập
   supported ABI/layout/frame/target matrix. Ghi explicit unsupported cases.
2. Cụ thể hóa semantic side-table → normalized per-function Typed HIR → MIR →
   LIR và dependency identities, metadata handoff trước HIR reclamation; immutable
   code/version descriptors, precise root/reference và frame/ownership maps và
   dependency graph không được suy lại từ identifier/type strings.
3. Artifact-region ownership, shared compilation/JIT work-stealing service,
   context isolation, priority queues và CPU/RAM admission.
4. Qualification baseline fixed-ABI immutable publication, leases/admission/
   closing/reclaim và failure handling theo target.
5. Build/validate affected dependency generation; stage typed data/layout
   migration, native-reference rewriting/pinning, cooperative safepoint
   rendezvous và atomic observable commit.
   Trước commit thất bại phải hủy staged state và tiếp tục bản cũ hợp lệ.
6. OSR tại supported safepoints: mapping frames/locals/registers/owned graphs/
   cleanup và generation consistency. FFI/unsupported frame hoãn hoặc từ chối.
   Post-commit rollback chỉ khi có verified compatibility/reverse migration.
7. Integrated native qualification, stress/failure/mutation/retention gates,
   O0–O3, scalability/latency/RAM measurements và REPORT. Một phase PASS không
   thay qualification của ABI/layout/OSR phases chưa đạt.

Owners dự kiến: `stdlib/vir/jit/{bridge,tiered,pgo}.vri`,
`stdlib/vir/thread/pool.vri`, target memory providers, compiler service theo
VIRC-PLN-0111, typed boundary theo VIRC-ISS-0121/VIRC-PLN-0113 và `tests/jit/`.
Module/API/CLI names và concrete mechanisms chưa được tự cấp hoặc triển khai.

## 8. Compatibility

SPEC prerequisite: VIR-ISS-0023 giữ mandatory HIR; VIR-ISS-0024 cập nhật JIT
generation/ABI/layout/OSR contract; VIR-ISS-0025 làm rõ relocation/pinning,
ownership/cleanup và allocator guarantees. Phần phụ thuộc phải có approved
ACTIVE SPEC revision trước implementation conformance. PLAN giữ REVIEW;
approval kiến trúc không override SPEC hoặc authorise code.

Giữ language/runtime semantics và ABI đã duyệt. Đổi version không tự rollback
side effects đã commit; queued batch cần version/dependency contract tường minh.
Nếu có public API migration, phải dùng VIR-SPC-0020 và ghi source compatibility.
Scope mới cho phép thay ABI/layout có kiểm soát: phải định nghĩa old/new
callers, values, references và frames chuyển tiếp thế nào; không gọi code mới
bằng ABI cũ khi chưa có compatibility/migration mechanism đã được duyệt.

Normative update 2026-12-03: VIR-SPC-0001/0002/0003 v2.3.0,
VIR-SPC-0017/0018 v3.10.0 và VIR-SPC-0005/0007/0028 v1.2.0 đã ACTIVE
sau yêu cầu cập nhật SPC của người dùng; VIR-PLN-0017 / VIR-RPT-0018 ghi
actual paper changes. SPEC prerequisites trên đã có văn bản hiện hành;
implementation vẫn phải chứng minh tuân thủ từng capability/invariant. Không
coi trạng thái VIR-ISS hoặc paper validation là compiler/runtime PASS; không
authorise code hoặc chọn cơ chế kiến trúc chi tiết mới.

## 9. Migration

Giữ nguyên historical closure; map current Safe/Fast/trampoline/worker-counter
API sang contract mới bằng migration inventory. Không sửa callers trong lượt này.

## 10. Validation Plan

Kiểm normalized Typed HIR thực sự trước MIR, provenance/generation checks và
fail-closed missing/stale/poison facts. Kiểm maps/dependency metadata vẫn hợp lệ
sau khi streaming thu hồi HIR; không suy final register/stack maps chỉ từ AST.

Future tests: real machine code execution; publish/rollback đồng thời; queued
lease, delayed start, cancel, failure và closing/admission race; reclaim sau
generation cuối; batch consistency; compiler-context isolation; capacity growth.
Có protection/cache/publication failure injection, allocation/version ledger và
không Success giả. Đo compile/publication cost, throughput, tail latency và RAM
với workloads/policy cố định; không dùng %CPU làm correctness oracle.
Qualification native riêng cho macOS ARM64/Linux x86-64, O0–O3 và conformance
runner registration. Historical evidence phải tách khỏi evidence mới.
ABI/layout tests phải bao phủ dependent callers, changed signatures, nested
owned graphs, alias/cycle preservation, external handles và cleanup. OSR phải
kiểm frame locals/registers/stack slots, suspended/error/cleanup states, generic
instances, inlining/optimization metadata và unsupported cases theo phạm vi
người dùng chốt. Migration failure không được để frame hoặc data ở trạng thái
chuyển dở. Qualification phải chứng minh abort-before-commit và verified reverse
migration/compatibility cho post-commit rollback theo lựa chọn người dùng.
Precise-map mutation controls phải phân biệt native reference với scalar có
bit pattern giống pointer, giữ alias/cycle identity và reject maps/facts thiếu,
sai hoặc thuộc generation cũ. FFI/untracked pointers phải thực sự giữ pin hoặc
làm update bị hoãn/từ chối, không rewrite bằng cách đoán vùng địa chỉ.
Frame maps phải khớp final code/register/stack placement của từng optimization
level; thiếu mapping hoặc không đạt safepoint an toàn thì không commit OSR.

## 11. Risks

Acquire sau shutdown, premature unmap, stale callbacks, metadata races, cache/
permission mismatch và compile memory pressure. Proposal mitigation là explicit
ownership/admission/version protocol và failure gates; chi tiết chưa duyệt.

## 12. Rollback Strategy

Planning-only chưa đổi code. Implementation sau này phải có safe fallback;
rollback publication và rollback program side effects là hai contract khác nhau.

## 13. Exit Criteria

Decision log được duyệt đầy đủ; scope pending giải quyết hoặc loại trừ tường minh.
Implementation chỉ hoàn tất khi VIRC-ISS-0132 có accepted qualification REPORT
và các gate VPS/version/regression phù hợp. Các nhánh kiến trúc chính đã được
duyệt; PLAN ở REVIEW để rà chi tiết/coverage, chưa authorise code. Quyết định
architecture mới hoặc thay đổi lựa chọn phải hỏi người dùng trước.

## 14. Related Papers

VIRC-ISS-0132, VIRC-ISS-0096, VIRC-PLN-0082, VIRC-RPT-0101;
VIRC-ISS-0131 và VIRC-PLN-0111 cho compiler-job execution architecture.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | DRAFT planning-only; ghi user-approved immutable code, batch/call leases và hai target; giữ các quyết định lifecycle/rollback/ABI chi tiết pending. |
| 2026-12-03 | Linked VIRC-PLN-0111 |
| 2026-12-03 | User approved isolation from compiler scratch, explicit output ownership handoff, immutable shared metadata, lease-owned JIT code lifetime and CPU/RAM budgeting; retain detailed publication/lifecycle/allocator choices as pending and do not implement code. |
| 2026-12-03 | User selected artifact-owned regions and budgeted work-stealing; requested ABI/layout-change or running-frame capability beyond fixed-ABI patching. Exact ABI migration versus OSR scope is being clarified; no mechanism chosen and no code authorised. |
| 2026-12-03 | User explicitly selected both ABI/layout evolution and OSR with phased delivery; expanded target scope and verification obligations, keeping activation/migration/frame mechanisms pending user decisions and retaining planning-only authorisation. |
| 2026-12-03 | User selected cooperative safepoint activation, proven-compatible automatic plus explicit migration, supported-safepoint OSR, affected-generation transactions, abort-before-commit/verified post-commit rollback, and common budgeted compilation/JIT service; consolidated design and phases while preserving pending identity/metadata representation choices and no-code scope. |
| 2026-12-03 | User selected native pointers with precise root/reference maps and pin/defer/reject for untracked references, immutable snapshots/coordinator metadata publication, and mandatory Typed AST/structural TypeId side-tables; moved DRAFT → REVIEW, preserving planning-only scope. |
| 2026-12-03 | Linked VIRC-PLN-0113 |
| 2026-12-03 | User preserved mandatory AST → HIR → MIR → LIR and selected semantic side-table plus normalized per-function Typed HIR streaming; corrected prior HIR-optional wording and added VIR-ISS-0023/0024/0025 SPEC prerequisites, without code or SPEC edits. |
| 2026-12-03 | Linked VIR-ISS-0023 |
| 2026-12-03 | Linked VIR-ISS-0024 |
| 2026-12-03 | Linked VIR-ISS-0025 |
| 2026-12-03 | Linked VIR-PLN-0017 |
| 2026-12-03 | Linked VIR-RPT-0018 |
| 2026-12-03 | Recorded ACTIVE IR/JIT/memory SPC revisions from VIR-PLN-0017 and VIR-RPT-0018; normative text is now available while implementation approval/qualification gates and PLAN status remain unchanged. |
