---
id: "VIRC-RPT-0097"
type: "REPORT"
domain: "VIRC"
title: "Independent closure audit of ISS 0085 0087 0093 and 0073"
status: "REVIEW"
created: "2026-10-28"
updated: "2026-10-28"
owners:
  - "compiler"
components: []
related:
  issues:
    - "VIRC-ISS-0073"
    - "VIRC-ISS-0085"
    - "VIRC-ISS-0087"
    - "VIRC-ISS-0093"
  plans:
    - "VIRC-PLN-0055"
    - "VIRC-PLN-0070"
    - "VIRC-PLN-0072"
    - "VIRC-PLN-0074"
    - "VIRC-PLN-0080"
  reports:
    - "VIRC-RPT-0098"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0097 — Independent closure audit of ISS 0085 0087 0093 and 0073

## 1. Executive Summary

Closure audit không đạt cho cả bốn ISS. Có counterexamples mới cho ownership,
compound lvalues và MC opcode coverage; successful native thread arena chưa
có cleanup path. Existing positive fixtures vẫn pass, nên không phủ nhận mọi
phần sửa trước đây. Hướng khắc phục đã ghi vào VIRC-PLN-0080 (REVIEW).

Binary pin: virc 2026.2.27, SHA-256
`74f362f9bb3e7308a18eaab34e6a2dee8f95f1900db9b1cc1448464d8b9421eb`.
Host Darwin arm64; HEAD `1e3ffa9253050f5cee993573e78e7bd774c392d2`, working
tree dirty. Source manifest ghi snapshot đã đọc; version trùng không chứng
minh binary được build từ mọi file dirty hiện tại. Không rebuild/promote compiler.

## 2. Source Issues

VIRC-ISS-0085, VIRC-ISS-0087, VIRC-ISS-0093, VIRC-ISS-0073.

## 3. Source Plans

Corrective plan: VIRC-PLN-0080. Audit các completed plans VIRC-PLN-0072,
VIRC-PLN-0074, VIRC-PLN-0070, VIRC-PLN-0055 và accepted reports
VIRC-RPT-0087, VIRC-RPT-0089, VIRC-RPT-0096, VIRC-RPT-0072.

## 4. Implementation Summary

Phiên này chỉ audit, thêm fixtures/runner/evidence và cập nhật papers. Không
sửa compiler, stdlib hoặc language SPEC. Bốn ISS được REOPENED; completed
plans được giữ nguyên trạng thái lịch sử với addendum chỉ sang PLN-0080.

## 5. Changes by Component

### F1 — P1 / 0085: module và indirect owned calls lọt use-after-move

CONFIRMED: `module_owned.vri` dùng `owned.touch(item)` rồi đọc lại `item.name`
được --check chấp nhận ở O0–O3. Control `module_owned_direct.vri` selective-import
cùng hàm và gọi `touch(item)` bị reject E5001 đúng. Bản runtime O0 của module
call in `consumed` hai lần, exit 0. `indirect_move.vri` có structural
`func(AuditOwned)` by-value, gọi qua local callback rồi dùng lại owner cũng
được chấp nhận ở O0–O3; runtime O0 in `owned` hai lần.

Source: `borrow/funcs.vri::pass8_resolve_callee` còn fallback theo tên và không
có signature path cho function-value; `borrow/walk_call.vri` dùng param_idx=i
cho builtin_id 203 và chỉ mark move khi tìm được FuncDef/parameter. Cơ chế
namespace child-vs-UFCS receiver là hướng root-cause cần AST/metadata trace,
không khẳng định đã chứng minh toàn bộ mapping nội bộ chỉ từ stdout.

Hướng xử lý: W1 PLN-0080, normalized call-kind/argument mapping và callable
signature ownership. Giữ positive ref fixture và direct-owned negative control.

### F2 — P1 / 0087: compound field mutation đánh giá index hai lần

CONFIRMED: `index_side_effect.vri` kỳ vọng `1,15,30`, nhưng O0–O3 đều in
`2,10,15`, exit 0. Tức index callback chạy hai lần và phần tử kế tiếp bị sửa.
Control `index_control.vri` dùng assignment đơn cho `1,15,30` ở O0–O3.
Parser `name_stmt.vri` tạo FieldAccess đọc và FieldAssign ghi dùng cùng
base_obj AST, không tạo single-evaluation lvalue temporary ở nhánh op=.

Fixture 22 giá trị cũ vẫn pass ở O0–O3. Explicit `[AuditCell; 3]` mới cũng
pass; không tuyên bố mọi stride vẫn sai. Khoảng trống nằm ở single evaluation
và phạm vi layout proof: literal không tự chứng minh static extent hoặc inline
representation. Hướng xử lý: W2, kèm AST/MIR/LIR/address oracle và packed matrix.

### F3 — P1 / 0093: arena không được thu hồi sau successful thread

CONFIRMED by source: `thread/thread.vri::native_thread_spawn` alloc 4194304
bytes, lưu context ngay trong arena, rồi chỉ trả pthread handle. Nhánh duy nhất
`free(arena)` là pthread_create thất bại. `native_thread_join` chỉ gọi
pthread_join(handle,0); detach chỉ gọi pthread_detach. Trampoline ARM64/x86
không free backing allocation; ThreadPool shutdown chỉ free workers/tasks buffers.
Không có successful-thread arena cleanup path trong các owner được audit.

Đây là ownership/lifetime gap độc lập với việc worker hot path không alloc.
Không đo RSS slope và không khẳng định mỗi thread chạm đủ 4 MiB physical RAM.
Hướng xử lý: W3, thread state + post-join/deferred cleanup đúng allocator policy,
allocation ledger/repeated lifecycle tests; không free context còn đang chạy.

### F4 — P1 / 0093: partial startup và lifecycle thiếu error handling

CONFIRMED by source: `thread_pool_new` ghi mọi handle kể cả 0 và giữ num_workers
bằng số yêu cầu; không rollback partial startup. Mutex/condvar initialization
return codes bị bỏ qua. Submit không kiểm tra shutdown trước khi enqueue.
Queue growth nhân đôi capacity mà chưa kiểm tra integer overflow/allocation failure.
Runtime failure injection, concurrent shutdown/cancel/deadlock và memory growth
chưa được chạy trong audit; không biến source risk thành claim race đã tái hiện.

Hướng xử lý: W3, explicit lifecycle/error outcomes, rollback/join, fault/stress
fixtures và scratch/queue bounds. Không stress làm cạn tài nguyên host để tái hiện.

### F5 — P2 / 0093: numerical/performance gates không đủ cho closure claim

CONFIRMED: benchmark chỉ in WARNING khi cả 2/4 workers hụt ngưỡng 25%, không
set passed=0. Checksum dùng `(value*100) as int`, nên không phải bitwise output
comparison. Small shape chỉ kiểm checksum, không đo latency; không có vòng đo
8 workers, ba lượt độc lập, CPU utilization/RSS hoặc consumer prefill/decode.

OBSERVED: benchmark O3 hiện chạy thành công, baseline 36.249 ms, 2 workers
16.536 ms, 4 workers 14.110 ms, checksum 550127425 cả ba mode. Chỉ là một lần
chạy đạt speedup; không dùng nó để chứng minh các AC còn thiếu. Không tìm thấy
worker/pool dispatch trong ba consumer files được kiểm tra (Gemma layer,
session, main); không audit toàn bộ consumer repository và không khẳng định
mọi adapter khác đều không tồn tại. Report cũ chuyển consumer integration sang
milestone sau trong khi AC tương ứng đã được đánh dấu xong: cần reconcile.

Hướng xử lý: W3, actual element/bitwise oracle, fail-closed performance thresholds,
raw multi-run data, small-shape timing và consumer evidence.

### F6 — P1 / 0073: verifier-legal MC opcodes không có encoder coverage

CONFIRMED: declared MCOpcode có 288 tên; manifest có 286; thiếu RISCV_BGT=216
và RISCV_BLE=217. `mc_opcode_is_legal` chấp nhận cả hai. Printer có nhánh
normalize thành blt/bge với operand swap. Encoder không xử lý hai opcode.

Native host probe `tests/backend_convergence/closure_audit_riscv_opcodes.vri`
compile/run exit 0, nhưng legal/encode lần lượt là `1,0,1,0`, kèm unhandled
216/217, thay vì `1,1,1,1`. Đây là MC contract test, không phải RV64 hardware
execution và không khẳng định LIR selector đang phát hai alias trong source
program thông thường. Coverage script chỉ kiểm các rows đã liệt kê và minimum
row count, không đối chiếu đầy đủ legality/declaration set, nên bỏ sót gap này.

Hướng xử lý: W4, canonicalize/encode aliases hoặc reject nhất quán, complete-set
manifest và mutation test phát hiện missing opcode.

### F7 — P1 / 0073: native roundtrip gate hiện không chạy lại được

OBSERVED: pinned compiler compile `tests/backend_convergence/test_mc_roundtrip.vri`
ở O0 trả exit 139, không có executable; log kết thúc quanh regalloc function
750/1246. Lần chạy bounded độc lập giữ nguyên tình trạng này, không phải timeout.
Root cause chưa xác định; không quy kết encoder hoặc ISS-0095 khi chưa có
crash/IR minimization. Các kết quả PASS lịch sử không thay thế gate hiện tại.

Hướng xử lý: W4, giữ binary/source closure, collect trace và minimal repro,
map owner thực tế; sau sửa gate phải compile/run thật với exact exit/output.

### F8 — P2 / 0073: structural PASS và runtime qualification còn bị trộn

CONFIRMED by source: backend aggregate in BLOCKED khi thiếu Linux x86/ARM64
runner rồi vẫn kết thúc bằng `PASS: all backend convergence gates passed`.
RISC-V subgate kiểm ELF/header/sltu text, không chạy chương trình RV64.
Latest report section 31 ghi command `run_tests.sh min` 948/948, nhưng các đoạn
khác gọi đó là full test suite/all-target conformance. Không chạy lại full/min
trong audit này, không khẳng định tổng test hiện hành là 948 hay các historical
runs không từng xảy ra.

Hướng xử lý: W4/W5, per-profile capability/qualification manifest, required
runner policy và tách structural/runtime counts, không biến BLOCKED thành đủ
bằng chứng để đóng AC mọi supported architecture.

### F9 — P2 / chung: closure traceability và runner coverage cần sửa

CONFIRMED: ISS-0087 CLOSED nhưng toàn bộ acceptance checkboxes còn unchecked,
body còn nói chưa có PLAN/REPORT dù front matter đã linked. ISS-0085 đánh dấu
workload 462 đã phân loại, nhưng report không có dataset/mapping/command cho
AC này. Các cases hiện tại không chứng minh declaration/import permutations,
rehash và out/borrow negative matrix mà report đã đánh dấu đầy đủ.

Không tìm thấy `fixed_array_struct_stride_e2e.vri`,
`entity_method_body_borrow_rejected.vri` hoặc multithread benchmark được gọi bởi
owning run_tests.sh/TSV manifests trước audit. Runner mới chỉ phục vụ audit,
không tự biến runner-registration AC của closure cũ thành đã đạt.
Các PLN/RPT lịch sử chứa nhiều checkpoint hợp lệ nhưng summary/status không
phân biệt snapshot; W5 giữ lịch sử và thêm current audit pointers.

## 6. Deviations from Plan

Phiên audit không triển khai W1–W5. Không đổi SPEC, không thay oracle để nhận
output sai, không cài compiler hoặc sửa source implementation. PLN-0080 là
kế hoạch follow-up mới; không retrofit các PLN COMPLETED trước đây.

## 7. Verification

### Tests

Command cho ma trận: `VIRC=<wrapper supplies --sysroot /Users/gengyang/Vir-3.0>
AUDIT_LOG_DIR=<logs> bash tests/closure_audit_20261028/run.sh`.

- 44 cases ở O0–O3: 32 PASS, 12 FAIL; audit runner exit 1 đúng với các lỗi còn lại.
  Gồm 28 compile/run positive-oracle cases và 16 expected-E5001 semantic cases.
- F1: 8 expected-rejection cases bị accept (hai fixtures × bốn opt levels).
- F2: 4 runtime output mismatches (một fixture × bốn opt levels), compiler và
  process đều trả 0 nên cần stdout oracle.
- Controls: existing callee/stride positives, explicit fixed array, borrowed
  namespace call, assignment đơn, native thread entry và direct-owned/method-body
  negatives đều pass theo oracle của từng loại.
- Native thread entry direct và external-assembled O0–O3 đều in 42/exit 0.
  Đây là startup/callback smoke, không chứng minh cleanup/stress/target khác.
- Q8 O3 benchmark một lần: PASS runtime, số đo tại F5, chưa phải complete perf gate.
- MC alias probe O0: semantic mismatch `1,0,1,0`, process exit 0; native MC
  roundtrip compile O0: FAIL exit 139, không chạy executable bị thiếu.

### Regression

Không chạy full repository, fresh bootstrap hoặc cross-platform execution.
Không dùng một host smoke để xác nhận mọi backend. Không sửa borrowed/owned
API để né negative controls. Required error matching là E5001, không tính
mọi compile failure bất kỳ thành expected rejection.

### Conformance

Normative sources: VIR-SPC-0005, VIR-SPC-0017 §4.8, VIR-SPC-0022 receiver
semantics, VIR-SPC-0023 call selection, VIR-SPC-0024 native/assembly boundary,
STLB-SPC-0002 allocator contract. Governance: papers/STANDARD.md §15 yêu cầu
REOPENED khi evidence sau closure thất bại. Compiler version không bump vì
phiên này chỉ thêm tests/evidence/papers.

## 8. Acceptance Criteria

- 0085: original method collision smoke được giữ; correct-call ownership và
  negative-control AC thất bại; workload 462/rehash/out matrix chưa qualified.
- 0087: constant/runtime layout smoke pass; compound index side effects fail;
  IR/layout/registration closure evidence chưa đầy đủ.
- 0093: one-host callback/numerical/performance smoke pass; arena cleanup,
  partial startup, stress, exact parity, small timing và consumer gates chưa đạt.
- 0073: known positives không phủ nhận; complete legal-opcode coverage fail,
  current native MC gate fail, all-target runtime qualification chưa đạt.

## 9. Known Limitations

Compiler binary provenance với toàn bộ dirty source chưa được xác minh bằng
fresh bootstrap. Không đo memory slope, không tạo pthread resource exhaustion,
không rerun workload 462, không chạy consumer decode/prefill hoặc Linux/RV64
runtime. Root cause compile exit 139 và exact call-node metadata cần follow-up.
Source snapshots và behavioral results được phân biệt rõ trong F1–F9.

## 10. Remaining Work

VIRC-PLN-0080 W1–W5 nêu owner files, thiết kế, positive/negative controls,
triển khai theo phase và exit gates. Bốn ISS được REOPENED; report này REVIEW.
Không coi audit hoàn tất là các compiler defects đã được sửa.

## 11. Conclusion

FAILED_VERIFICATION

Bằng chứng hiện tại không hỗ trợ giữ closure của bốn ISS. Audit và kế hoạch
khắc phục đã hoàn tất; implementation follow-up chưa bắt đầu.

## 12. Related Papers

VIRC-ISS-0085, 0087, 0093, 0073; VIRC-PLN-0080; historical plans/reports nêu
ở §3. Raw artifacts: `tests/closure_audit_20261028/evidence/`, compiler/source
SHA-256 manifests và reproduction runner trong cùng thư mục cha.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Independent post-closure audit: preserve positive controls, reproduce ownership/lvalue/MC gaps, record thread lifecycle/performance limitations, reopen four owners and create corrective PLN-0080. |
| 2026-10-28 | Linked VIRC-PLN-0072 |
| 2026-10-28 | Linked VIRC-PLN-0074 |
| 2026-10-28 | Linked VIRC-PLN-0070 |
| 2026-10-28 | Linked VIRC-PLN-0055 |
