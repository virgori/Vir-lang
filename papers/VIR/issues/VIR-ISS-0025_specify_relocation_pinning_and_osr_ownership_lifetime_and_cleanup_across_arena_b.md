---
id: "VIR-ISS-0025"
type: "ISSUE"
domain: "VIR"
title: "Specify relocation pinning and OSR ownership lifetime and cleanup across arena boundaries"
status: "VERIFYING"
severity: "S2"
priority: "P1"
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "language"
components:
  - "memory-lifetime-contract"
related:
  issues:
    - "VIR-ISS-0023"
    - "VIR-ISS-0024"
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

# VIR-ISS-0025 — Specify relocation pinning and OSR ownership lifetime and cleanup across arena boundaries

## 1. Summary

Artifact/worker arenas, immutable metadata và ownership handoff không tự mâu
thuẫn với arena model. Tuy nhiên JIT data relocation/pinning và frame migration
cần normative contract rõ để không tạo ngoại lệ ngầm cho borrow/lifetime,
Copy/Move, cleanup và native representation guarantees.

Đây là contract gap/ambiguity: raw pointer không tự kéo dài lifetime trong SPEC
hiện hành, còn PLAN cho phép pin hoặc hoãn/từ chối khi không theo dõi được
reference. Pinning phải được định nghĩa để không bị hiểu thành tự giữ cả arena
sống hoặc cho raw pointer/borrow thoát lexical lifetime.

Ngoài khoảng trống đó, có mâu thuẫn thread-safety cần qualify: architecture
§6.2 gọi heap thread-safe chung, nhưng focused allocator contract quy định
native stdlib TLSF heap single-threaded. Scratch riêng không sửa shared heap.

## 2. Context

VIR-SPC-0005 ACTIVE v1.1.0 §§2.3, 3.2, 3.5;
VIR-SPC-0017/0018 ACTIVE v3.9.0 §§4.6/4.6.1, 4.8.10, 11, 13;
VIR-SPC-0028 ACTIVE v1.1.0 §2.8.
VIR-SPC-0001/0002 ACTIVE v2.2.0 §6.2 và STLB-SPC-0002 ACTIVE v1.0.0
quy định khác nhau về thread safety; phải xác định đúng provider/capability.
VIRC-PLN-0111/0112 chọn scratch riêng, artifact-owned regions, native pointers,
precise reference maps và safepoint ABI/layout/OSR migration.

VIR-ISS-0022 đã chốt ordinary lexical lifetimes; ISSUE mới chỉ bổ sung JIT
relocation/frame contracts, không rút lại closure hoặc hạ memory semantics cũ.

## 3. Expected Behavior

- Chuyển artifact ownership phải chuyển complete owned storage hoặc giữ owner
  hợp lệ; không làm borrowed pointer vào scratch thành owned result.
- Phân biệt storage/code-version retention lease với language object ownership,
  lexical lifetime, resource ownership và code/data layout identity.
- Pinning ngăn relocation trong phạm vi hợp lệ; raw pointer không tự tạo owner
  hoặc giữ lexical arena sống. Nếu không bảo toàn lifetime/borrow/FFI contract
  thì hoãn/từ chối migration, không đoán.
- Precise relocation giữ alias/cycle identity, phân biệt pointer với scalar,
  bảo toàn exclusive/shared loans và provenance; không shallow-copy graph.
- OSR preserve move/initialization/borrow/arena state và cleanup obligations
  đúng một lần; không dùng frame migration để resurrect moved values, kéo dài
  borrow hoặc chạy lại/đánh rơi ensure/revert/cancel obligations.
- Giữ native unboxed/flat representation; metadata/maps là explicit optional
  capability infrastructure, không ngầm đưa object ARC/GC/boxing/handles vào
  mọi program hoặc gắn task lifetime vào worker scratch.
- Heap thread-safety phải nêu provider và synchronization/ownership guarantee;
  thread-private arenas không biến global TLSF thành thread-safe. Không suy
  mọi allocator implementation có cùng contract hoặc tự chọn cơ chế mới.

## 4. Actual Behavior

Các facts dưới đây ghi audit baseline trước normative revision ngày 2026-12-03;
không mô tả SPC revisions sau sửa. Kết quả hiện hành ở §9 và VIR-RPT-0018.

- CONFIRMED: VIR-SPC-0005:84–106 quy định complete graph promotion, source invalid
  after move, borrows/raw pointers không kéo dài lifetime, và chỉ giữ live graph.
- CONFIRMED: VIR-SPC-0017:850–861 và :893–913 có cùng lifetime/cost constraints.
- CONFIRMED: §4.8.10:1165–1172 quy định native unboxed primitives và flat POD
  representation, không metadata-header/vtable/GC-tag overhead ngầm.
- CONFIRMED: VIR-SPC-0028:212–228 giữ task/frame lifetime độc lập worker scratch,
  áp borrow barriers, không dùng unsynchronized shared allocator và không reset
  thay OS-resource cleanup.
- OBSERVED: các đoạn trên không định nghĩa precise root rewriting/pinning hoặc
  continuation/cleanup migration của OSR. Borrow barrier ở async suspension
  không tự là một đầy đủ JIT safepoint/OSR contract.
- CONFIRMED: VIR-SPC-0001/0002 §6.2 gọi `vir_alloc`/`vir_free`/`vir_realloc`
  thread-safe free-list allocator nhưng STLB-SPC-0002 quy định native stdlib
  TLSF heap không thread-safe. `stdlib/vir/rt/alloc.vri:1403–1422` routes các
  wrappers đó sang heap; :67 khai báo HEAP_THREAD_SAFE false. Compiler TLSF
  riêng tại `compiler/src/rt/alloc/tlsf_core.vri:28` cũng khai báo false;
  đây là provider evidence riêng, không đồng nhất mọi allocator với stdlib.

## 5. Reproduction

```sh
sed -n '78,106p' papers/VIR/specs/VIR-SPC-0005_memory_management.md
sed -n '133,155p' papers/VIR/specs/VIR-SPC-0005_memory_management.md
sed -n '850,913p' papers/VIR/specs/VIR-SPC-0017_language_specification_english.md
sed -n '1165,1172p' papers/VIR/specs/VIR-SPC-0017_language_specification_english.md
sed -n '212,228p' papers/VIR/specs/VIR-SPC-0028_extensible_concurrency_executor_and_port_policy_contract.md
sed -n '441,446p' papers/VIR/specs/VIR-SPC-0001_vir_architecture.md
sed -n '441,446p' papers/VIR/specs/VIR-SPC-0002_vir_architecture_english.md
sed -n '30,40p' papers/STLB/specs/STLB-SPC-0002_allocator_thread_safety_contract.md
sed -n '56,68p' stdlib/vir/rt/alloc.vri
sed -n '1403,1422p' stdlib/vir/rt/alloc.vri
sed -n '24,29p' compiler/src/rt/alloc/tlsf_core.vri
```

Contract audit 2026-12-03 trên dirty HEAD
`1e3ffa9253050f5cee993573e78e7bd774c392d2`; không phải runtime memory test.

## 6. Evidence

CONFIRMED: active lifetime and representation rules nêu trên.
CONFIRMED_USER: native pointers + root/reference maps; untracked raw/FFI cases
pin hoặc hoãn/từ chối; artifact ownership và safepoint OSR.
HYPOTHESIS: pin semantics mơ hồ có thể bị implement thành implicit lifetime
extension hoặc cả-arena retention sai; chưa khẳng định PLAN bắt buộc làm vậy.
NOT_VERIFIED: pointer-provenance coverage, relocation/pin support, pause/RSS cost,
actual OSR cleanup/migration; các gate đó thuộc VIRC implementation.

## 7. Scope

### Affected

JIT-specific relocation/pinning, reference/borrow/provenance, data/code/frame
owners và leases, owned graph migration, arenas, resource/continuation cleanup
và absence/cost model.
Provider-qualified heap thread safety và shared allocation ownership là scope
alignment bổ sung; không chọn concrete concurrent allocator ở VIR ISSUE.

### Not affected / Unknown

Không bỏ ordinary lexical reclamation, no mandatory arena wrappers, native type
guarantee hoặc provider independence. Không xem code-version leases là universal
object reference counting. ABI/publication transitions do VIR-ISS-0024 sở hữu;
IR metadata/stages do VIR-ISS-0023 sở hữu.

## 8. Impact

Thiếu contract làm một optimization hoặc hotpatch có thể vô tình nới lifetime/
borrow rules hoặc gây double/missed cleanup. S2/P1 cho normative gap có explicit
reject/defer workaround; không báo runtime crash đã tái hiện.

## 9. Preliminary Analysis

Không cần chọn lại native-pointer versus handle architecture: người dùng đã
chọn native pointers và precise maps. Future revision cần xác định legal
pin owner, scope/release, FFI obligations, async suspension, external resources,
graph identity và unsupported outcomes mà không làm yếu active ownership rules.

Hợp đồng phải tách O(1) watermark bookkeeping khỏi chi phí graph/frame migration,
safepoint pause và retained memory. Không hứa flat RSS hoặc zero-time OSR,
và không biến optional JIT infrastructure thành default generated runtime.

### Normative revision result — 2026-12-03

VIR-SPC-0005 v1.2.0 §2.4/§3.3.1, VIR-SPC-0017/0018 v3.10.0
§4.6.2 và VIR-SPC-0028 v1.2.0 §2.8 định nghĩa precise roots, scoped pin,
complete-graph/Move/loan/cleanup preservation và distinct owners. Architecture
v2.3.0 §6.2 sửa blanket thread-safe claim theo provider. Không đổi ordinary
lexical lifetime hoặc nghiệm thu current TLSF/OSR implementation.

VIR-PLN-0017 và VIR-RPT-0018 ghi actual edits, acceptance mapping và checks.
Các SPC trên vẫn ACTIVE; ISSUE chuyển VERIFYING cho contract closure evidence,
không giữ mâu thuẫn cũ như current normative rule. Chưa CLOSED: không có
registered regression mới được thêm/chạy trong phạm vi chỉ sửa giấy tờ.
Compiler/runtime criteria và architecture mechanisms chi tiết vẫn ở VIRC.

## 10. Acceptance Criteria

- [x] Approved update làm rõ JIT relocation/pinning và OSR liên quan
  VIR-SPC-0005, bilingual language memory/cleanup sections, và nếu cần §2.8
  VIR-SPC-0028; normative versions/history và references đồng bộ.
- [x] Pin không tự tạo ownership/lifetime extension cho raw pointer hoặc borrow,
  không giữ toàn arena vì một unrelated reference; legal owner/release và
  reject/defer rules explicit.
- [x] Owned graph migration bảo toàn alias/cycle identity/provenance và loans,
  không clone Move state hoặc rewrite pointer-shaped scalar.
- [x] Frame migration có definite initialization, moved-value, borrow/arena và
  continuation/error/ensure/revert/cancel cleanup contract, exactly-once effects.
- [x] Phân biệt artifact regions, live application data, task frames, code/
  metadata leases và external resources; không reset/unmap khi owner còn sống.
- [x] Giữ native representations và zero-cost absence; precise metadata
  requirement không ngầm cho boxing/header/GC/ARC cho mọi giá trị.
- [x] Architecture §6.2 thread-safe claim được reconcile với STLB-SPC-0002 và
  actual provider capability; phân biệt private arena và shared heap, không
  coi global unsynchronized TLSF safe cho workers chỉ nhờ scratch isolation.
- [x] Pause/migration/promotion cost và retained memory được qualify; không sửa
  semantics cho khớp một backend thiếu metadata.
- [x] VIRC-PLN-0111/0112/0113 ghi prerequisite; unsupported lifetime transitions
  phải reject/defer tới khi contract và implementation được qualification.
- [ ] Contract REPORT/consistency review và VPS gates trước closure; runtime
  regression, maps/mutation và measured-memory gates vẫn ở VIRC.

## 11. Related Papers

### Issues

VIR-ISS-0024 và VIR-ISS-0022 (baseline lexical contract);
VIRC-ISS-0131/0132/0133 và VIRC-ISS-0121.

### Plans

VIRC-PLN-0111/0112/0113; future VIR contract revision PLAN chưa tạo.

### Reports

Chưa có REPORT nghiệm thu JIT ownership/pinning/OSR contract mới.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | OPEN: phân biệt arena compatibility với normative pinning/relocation/OSR gap; bảo toàn raw-pointer/borrow lifetime, native representation và exactly-once cleanup, chưa sửa SPEC/code. |
| 2026-12-03 | Added confirmed unqualified architecture heap thread-safety conflict against focused STLB allocator contract and separately identified stdlib/compiler TLSF evidence; require provider-qualified reconciliation, no allocator design or code change. |
| 2026-12-03 | Linked VIRC-ISS-0121 |
| 2026-12-03 | Linked VIRC-ISS-0131 |
| 2026-12-03 | Linked VIRC-ISS-0132 |
| 2026-12-03 | Linked VIRC-ISS-0133 |
| 2026-12-03 | Linked VIRC-PLN-0111 |
| 2026-12-03 | Linked VIRC-PLN-0112 |
| 2026-12-03 | Linked VIRC-PLN-0113 |
| 2026-12-03 | Linked VIR-ISS-0023 |
| 2026-12-03 | Linked VIR-ISS-0024 |
| 2026-12-03 | Linked VIR-PLN-0017 |
| 2026-12-03 | Linked VIR-RPT-0018 |
| 2026-12-03 | VERIFYING: normative changes implemented in ACTIVE SPC revisions under explicit user authorisation; historical baseline preserved, acceptance mapped in VIR-RPT-0018, compiler qualification and registered-regression closure gate remain separate. |
