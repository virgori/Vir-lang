---
id: "VIRC-ISS-0132"
type: "ISSUE"
domain: "VIRC"
title: "Complete JIT hotpatch lifecycle publication and compiler integration qualification"
status: "OPEN"
severity: "S1"
priority: "P2"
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
    - "VIRC-ISS-0096"
    - "VIRC-ISS-0131"
  plans:
    - "VIRC-PLN-0112"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "planning-only"
  - "architecture-review"
---

# VIRC-ISS-0132 — Complete JIT hotpatch lifecycle publication and compiler integration qualification

## 1. Summary

Lập kế hoạch hoàn thiện JIT hotpatch với code bất biến, version pinning theo
batch/call, reclaim khi hết lease, ABI/layout evolution, OSR và tích hợp compiler.
Người dùng đã chọn cả đổi ABI/layout lẫn chuyển frame đang chạy theo từng phase.
Chỉ lập ISSUE/PLAN,
không viết code hoặc tuyên bố qualification mới trong công việc ngày 2026-12-03.

## 2. Context

`VIRC-ISS-0096` đã CLOSED, `VIRC-PLN-0082` COMPLETED và
`VIRC-RPT-0101` ACCEPTED. Các paper cũ ghi smoke/concurrent/batch evidence
cho phạm vi đã nghiệm thu. ISSUE này là follow-up cho qualification đầy đủ,
giữ nguyên lịch sử đó; không coi tên hoặc kết luận REPORT là bằng chứng mọi
lifecycle/target/integration case hiện tại đã đạt.

Owners: `stdlib/vir/jit/bridge.vri`, `tiered.vri`, `pgo.vri`,
`stdlib/vir/thread/pool.vri`, compiler pipeline và `tests/jit/`.

## 3. Expected Behavior

- Code version hoàn chỉnh và bất biến trước publication; code/data permissions,
  cache synchronization, ABI và failure handling đúng theo target.
- Batch/call pin đúng version/dependencies, kể cả queued work; không đổi
  generation tự phát. Nếu chuyển frame/layout giữa batch thì phải là một
  coordinated generation transaction giữ đầy đủ data/frame/ABI consistency.
- Admission/shutdown/reclaim có điểm hiệu lực rõ; không unmap khi còn reference
  hoặc cho acquire mới vào version/bridge đã đóng.
- Pre-commit failure hủy bản mới và tiếp tục bản cũ; post-commit rollback
  cần compatibility hoặc migration ngược đã kiểm chứng; không tự hoàn tác
  external side effects đã xảy ra.
- Compiler job/context và allocator độc lập; không giả định compiler reentrant.

## 4. Actual Behavior

- CONFIRMED: bridge có RW patch table, Safe/Fast offsets và worker counter dưới
  `lease_mutex`; đây là cơ sở đã có, không phải công việc mới thực hiện.
- CONFIRMED: `jit_bridge_free` kiểm counter rồi unlock, destroy mutex và free;
  `jit_worker_enter` tăng counter dưới cùng mutex. Bridge fields đã đọc chưa
  thể hiện closing state hoặc generation-specific lease.
- CONFIRMED: callback/patch tables được cấp theo constants 64/256.
- CONFIRMED: tiered entry cập nhật counters/tier bằng read-modify-write thường.
- NOT_VERIFIED: external admission protocol có loại trừ shutdown race hay không;
  memory-order guarantees của publication trên từng target; capacity growth;
  fault handling và compiler/JIT integration. Không ghi các điểm này là crash
  đã tái hiện.

## 5. Reproduction

```sh
sed -n '35,165p' stdlib/vir/jit/bridge.vri
sed -n '325,442p' stdlib/vir/jit/bridge.vri
sed -n '125,170p' stdlib/vir/jit/tiered.vri
rg -n 'jit_bridge_free|jit_worker_enter' tests/jit
```

Đây là source inspection phục vụ planning, không phải concurrent runtime repro.

## 6. Evidence

CONFIRMED từ source: storage/lifecycle functions nêu trên. OBSERVED từ paper cũ:
có native tests và kết quả lịch sử; chưa rerun trong lượt này.
HYPOTHESIS: explicit close/admission/generation protocol và worker ownership
cần được hoàn thiện/qualification để bao phủ queue, in-flight frames và reclaim.
NOT_VERIFIED: race reachability và all-target completeness.

## 7. Scope

### Affected

Publication, leases, queue admission, rollback, reclamation, metadata/callback
dependencies, code cache growth, compiler background jobs, profiling, target
capabilities và executable-memory providers.
Scope đích bổ sung versioned ABI/callers, live-data/layout migration và OSR,
với phase/acceptance riêng; cơ chế cụ thể phải được người dùng duyệt.

### Not affected / Unknown

Không thay semantics ngôn ngữ; không triển khai trong lượt này; không tự chốt
transparent OS-fault recovery. Người dùng đã yêu cầu ABI/layout-change hoặc
chuyển frame đang chạy và đã làm rõ cần cả hai. Activation tại cooperative
safepoints, proven-compatible/explicit migration và supported-safepoint OSR đã
được duyệt trong VIRC-PLN-0112. Supported change/frame matrix và mechanisms phải
được cụ thể hóa/kiểm chứng theo các lựa chọn đó, không coi approval PLAN là
qualification hoặc authorization implementation.

## 8. Impact

Code lifetime/publication sai có thể gây gọi code hết hạn hoặc output không
nhất quán. S1 phản ánh hậu quả tiềm tàng; không phải khẳng định đã tái hiện crash.
P2 phản ánh yêu cầu lập kế hoạch, chưa bật implementation.

## 9. Preliminary Analysis

- CONFIRMED_USER: immutable versions và leases; artifact-owned regions chuyển
  ownership; common budgeted work-stealing compilation/JIT service.
- CONFIRMED_USER: cả ABI/layout evolution và OSR, theo từng phase.
- CONFIRMED_USER: affected dependency generation build/validate đầy đủ rồi
  chuyển trong một transaction; session cooperative safepoint rendezvous.
- CONFIRMED_USER: automatic migration chỉ khi chứng minh tương thích, còn lại
  cần explicit initialization/migration; không chuyển đúng thì từ chối update.
- CONFIRMED_USER: OSR chỉ ở supported safepoints có state/ownership mapping;
  FFI hoặc unsupported frames hoãn hoặc từ chối.
- CONFIRMED_USER: pre-commit failure hủy bản mới/tiếp tục bản cũ; post-commit
  rollback chỉ với verified compatibility/reverse migration, không external undo.
- CONFIRMED_USER: macOS ARM64 + Linux x86-64 trước.
- CONFIRMED_USER: native pointers và precise root/reference rewriting tại
  safepoints; untracked raw/FFI references phải pin hoặc hoãn/từ chối migration.
- CONFIRMED_USER: immutable worker snapshots/local caches và deterministic
  coordinator publication; semantic NodeId/BindingId structural TypeId side-table
  cấp facts cho normalized Typed HIR từng hàm bắt buộc trước MIR, xử lý cuốn
  chiếu theo AST → HIR → MIR → LIR, không textual re-inference hoặc bypass HIR.
- NOT_VERIFIED: current source đáp ứng complete architecture trên; đây là
  approved planning direction, không qualification hoặc authorization code.

## 10. Acceptance Criteria

- [ ] VIR-ISS-0023/0024/0025 normative prerequisites được giải quyết bằng
  approved ACTIVE SPEC revisions cho phần phụ thuộc. Design approval không
  override SPEC hoặc chứng nhận JIT migration/OSR đã được qualification.
- [ ] PLAN ghi các quyết định đã duyệt và pending; không tự chọn architecture.
- [ ] Formal lifecycle/version/admission/lease/reclaim protocol bao phủ queued,
  running, cancelled và failed work; đóng admission trước reclaim.
- [ ] Publication/rollback không torn state và có memory-order/cache/W^X
  qualification theo target; errors giữ fallback và không báo success giả.
- [ ] Code, callback, metadata và runtime dependencies sống tới reference cuối;
  không nằm trong scratch arena sắp reset.
- [ ] Pinning giữ batch consistency; rollback semantics không hứa hoàn tác
  side effects hoặc arbitrary fault recovery.
- [ ] ABI/layout evolution có old/new caller/callee/value/reference contract,
  migration và failure behavior được duyệt, có acceptance riêng cho từng lớp
  thay đổi; không áp ABI mới lên callers/frames cũ một cách ngầm định.
- [ ] OSR có supported frame/state mapping và code/data/cleanup lifetime
  contract, migration/rollback qualification theo target/optimization; unsupported
  frames/points và batch consistency được xử lý đúng policy người dùng chọn.
- [ ] Growth/capacity/overflow/OOM có contract; không lấy constants 64/256 thành
  giới hạn semantic ngầm của chương trình.
- [ ] Background compilation, profiling và allocator synchronization có owner
  rõ; deduplicate jobs và xử lý stale generation.
- [ ] Native smoke, queue/shutdown stress, failure injection, memory ledger,
  target matrices và benchmark chạy qua owning runner trong implementation.
- [ ] Có accepted REPORT, version/sync/self-host gates phù hợp và VPS validation
  trước khi đóng; planning-only không đạt implementation acceptance.

## 11. Related Papers

### Issues

`VIRC-ISS-0096`: lịch sử đã nghiệm thu;
`VIRC-ISS-0131`: compiler multi-thread execution service.

### Plans

`VIRC-PLN-0112`: completion plan;
`VIRC-PLN-0082`: historical implementation context.

### Reports

`VIRC-RPT-0101` là evidence lịch sử; chưa có completion REPORT mới.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | OPEN follow-up theo yêu cầu planning-only; ghi source evidence, giữ closure lịch sử, ghi lựa chọn immutable code/lease và hai target do người dùng chốt. |
| 2026-12-03 | Linked VIRC-ISS-0131 |
| 2026-12-03 | Linked VIRC-ISS-0096 |
| 2026-12-03 | Recorded user-approved high-level compiler/JIT memory ownership and CPU/RAM budgeting; detailed publication/lifecycle/allocator decisions remain pending, no implementation performed. |
| 2026-12-03 | Recorded artifact-region/work-stealing choices and requested ABI/layout or running-frame capability; exact migration/OSR scope remains a user question, planning-only scope preserved. |
| 2026-12-03 | User selected both ABI/layout evolution and OSR with phased delivery; added separate compatibility/migration/frame qualification criteria, keeping detailed architecture pending and no code authorised. |
| 2026-12-03 | Consolidated user-approved common compilation/JIT worker service, safepoint/generation/migration/OSR and rollback decisions as applicable; identity/metadata representation choices remain under review, planning-only scope preserved. |
| 2026-12-03 | User selected native-pointer precise maps/pinning, immutable snapshot/coordinator metadata publication and mandatory Typed AST/structural TypeId side-tables; VIRC-PLN-0112 is REVIEW with phased ABI/layout/OSR qualification, no implementation authorised. |
| 2026-12-03 | User retained mandatory AST → HIR → MIR → LIR and selected semantic side-table plus normalized per-function Typed HIR streaming; synchronized current decision and VIR-ISS-0023/0024/0025 prerequisites as applicable, preserving OPEN and planning-only scope. |
| 2026-12-03 | Linked VIR-ISS-0023 |
| 2026-12-03 | Linked VIR-ISS-0024 |
| 2026-12-03 | Linked VIR-ISS-0025 |
