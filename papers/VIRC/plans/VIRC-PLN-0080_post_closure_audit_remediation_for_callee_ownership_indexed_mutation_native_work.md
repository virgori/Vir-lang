---
id: "VIRC-PLN-0080"
type: "PLAN"
domain: "VIRC"
title: "Post closure audit remediation for callee ownership indexed mutation native workers and backend qualification"
status: "COMPLETED"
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
    - "VIRC-ISS-0097"
  plans:
    - "VIRC-PLN-0055"
    - "VIRC-PLN-0070"
    - "VIRC-PLN-0072"
    - "VIRC-PLN-0074"
  reports:
    - "VIRC-RPT-0097"
    - "VIRC-RPT-0098"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-PLN-0080 — Post closure audit remediation for callee ownership indexed mutation native workers and backend qualification

## 1. Objective

Khắc phục các điểm còn thiếu được audit độc lập sau khi đóng VIRC-ISS-0085,
0087, 0093 và 0073. Giữ nguyên bằng chứng lịch sử; chỉ đóng lại khi có bằng
chứng hiện hành cho từng acceptance criterion. Đây là kế hoạch khắc phục,
không phải xác nhận implementation đã hoàn tất.

## 2. Source Issues

- VIRC-ISS-0085: bỏ sót move qua module-qualified call và indirect function value.
- VIRC-ISS-0087: compound indexed-field assignment đánh giá index hai lần.
- VIRC-ISS-0093: arena thread chưa được thu hồi; lifecycle/performance/consumer gates chưa đầy đủ.
- VIRC-ISS-0073: verifier chấp nhận opcode thiếu encoder; native MC gate hiện trả 139 và qualification chưa đóng kín.
- Audit và raw evidence: VIRC-RPT-0097, `tests/closure_audit_20261028/evidence/`.

## 3. Scope

### In Scope

Callee identity/argument ownership; single-evaluation indexed lvalues;
thread context ownership và pool lifecycle; numerical/performance gates;
MC opcode completeness; qualification và tính truy vết của closure.

### Out of Scope

Không đổi language SPEC, không viết lại các kết quả lịch sử thành PASS mới,
không chữa compiler trong phiên audit này, không tái sử dụng số version để
biến audit thành implementation release. Không giả định Linux/RISC-V runtime
đã được kiểm chứng từ việc tạo được ELF/assembly trên macOS.

## 4. Current Architecture

CONFIRMED trên binary virc 2026.2.27 SHA-256
`74f362f9bb3e7308a18eaab34e6a2dee8f95f1900db9b1cc1448464d8b9421eb`:

- Ma trận 44 ca: 32 PASS, 12 FAIL ở O0–O3. Ba phản ví dụ lặp lại ở cả bốn mức:
  module-owned call và indirect-owned call không bị reject; compound lvalue
  cho `2,10,15` thay vì `1,15,30`.
- `native_thread_spawn` cấp arena 4 MiB nhưng chỉ free khi pthread_create thất
  bại; join/detach không giữ metadata để thu hồi arena thành công.
- Benchmark Q8 hiện có chỉ cảnh báo khi hụt 25%, không biến điều kiện này
  thành exit failure. Checksum làm tròn qua `(value * 100) as int`, không chứng
  minh bitwise parity; small shape chưa có latency measurements.
- 288 tên MCOpcode nhưng coverage manifest chỉ có 286. RISCV_BGT/BLE được
  verifier coi là hợp lệ, printer có nhánh, encoder trả 0/unhandled 216/217.
- Native MC roundtrip gate hiện compile exit 139, không có executable. Root
  cause chưa xác định. Không coi lần compile này là PASS hoặc lỗi encoder đã
  được chứng minh nguyên nhân.

Các positive/control hiện qua được là baseline phải giữ, không bị xoá để
làm gate xanh. Chi tiết kỳ vọng/thực tế nằm trong VIRC-RPT-0097.

## 5. Proposed Architecture

Pass 6 công bố identity và normalized argument mapping cho Pass 8, phân biệt
entity method, module-qualified function, free UFCS và structural callable.
Indexed lvalue được hạ thành địa chỉ/temporaries đánh giá đúng một lần.
Thread runtime có metadata sở hữu context/arena cho tới join/cleanup hoàn tất.
Qualification gates dùng tập opcode/capability chính thức và báo riêng PASS,
FAIL, BLOCKED; closure cần runtime oracle và artifact/source identity.

## 6. Design Decisions

### Decision 1 — Dùng quyết định callee của semantic pass, không đoán lại theo tên

Không gộp namespace qualifier và receiver UFCS thành argument zero. Signature
của indirect callable cũng phải tham gia ownership. Việc không tìm thấy một
FuncDef không được mặc nhiên coi mọi argument là không move. Phương án lookup
thêm theo tên bị loại vì vẫn phụ thuộc thứ tự/import/rehash.

### Decision 2 — Địa chỉ lvalue chỉ tính một lần

Giữ root/index/field path trong temporaries hoặc IR lvalue thích hợp, rồi
load–operator–store trên cùng địa chỉ. Không sửa bằng cách sao chép AST index
vào cả vế đọc và vế ghi. Giữ đúng thứ tự evaluation hiện hành, không đổi SPEC.

### Decision 3 — Cleanup thread cần metadata và chính sách allocator rõ

Giữ arena pointer và native handle đến khi join thành công; detached cleanup
cần reaper hoặc cơ chế được chứng minh an toàn. Không free arena đang chứa
runtime context trước khi callback/trampoline dùng xong, không chuyển free
sang worker nếu allocator chung chưa thread-safe theo STLB-SPC-0002.

### Decision 4 — Gate kiểm tra tập đầy đủ và kết quả thật

Tập opcode phải đối chiếu hai chiều với declaration/legality; alias phải được
normalize hoặc encode đúng, hay bị reject nhất quán trước khi emit. Không bỏ
hai dòng khỏi manifest để làm xanh. CI qualification có thể yêu cầu target
runner cụ thể; thiếu runner phải BLOCKED, không trở thành all-target PASS.

## 7. Implementation Plan

### W1 — P1 / VIRC-ISS-0085: ownership ở mọi call form

- Files: `compiler/src/semantic/borrow/funcs.vri`, `walk_call.vri`, semantic
  call resolution/metadata, các call/parameter-mode fixtures hiện hành.
- Chốt selected callee identity và argument map dùng chung, tách namespace
  qualifier khỏi receiver thật; áp dụng đồng nhất Identifier/projected args,
  `ref`, shared/mutable borrow và `out`.
- Bổ sung negative controls cho module aliases, selective imports, indirect
  functions, callable fields; positive ref/out/borrow, declaration/import
  permutations và function-index growth/rehash.
- Giữ direct-owned control hiện reject E5001 và method-body negative hiện pass.
- Thu hồi workload 462 diagnostics gốc, phân loại từng nhóm có binary/source
  hashes. Nếu không còn input, ghi NOT_VERIFIED, không đánh dấu AC đó hoàn tất.
- Exit: `module_owned.vri` và `indirect_move.vri` reject E5001 ở O0–O3; mọi
  positive control vẫn giữ đúng output; normalized mapping được kiểm tra ở IR/AST.

### W2 — P1 / VIRC-ISS-0087: single evaluation và layout matrix

- Files: `compiler/src/frontend/parser/stmt_dispatch/name_stmt.vri`,
  AST/MIR lvalue lowering trong `lower/ast_to_mir/stmt.vri`, `expr.vri`,
  `layout/field_layout.vri`, `type_infer.vri`, `calls.vri` theo causal trace.
- Tách base/index evaluation khỏi load–store compound operation. Kiểm tra cả
  root/index/RHS có side effects, nested field, alias và ref projection.
- Thêm explicit `[T; N]` regular/packed fixtures; mixed-width, padding/alignment,
  đầu–giữa–cuối, constant/runtime indices, scalar/single-field controls.
  Literal-only fixture không tự chứng minh static extent hoặc inline layout.
- Lưu AST/MIR/LIR chứng minh chỉ số chỉ được tính một lần và xác định đúng
  stride/offset/access width theo representation target; không giả định mọi
  entity nằm inline hoặc mọi slot là 8 byte.
- Đưa fixture gốc `fixed_array_struct_stride_e2e.vri` và counterexamples vào
  runner/manifest thích hợp sau sửa; hiện chưa tìm thấy đăng ký fixture gốc
  trong run_tests.sh hay TSV manifests.
- Exit: `index_side_effect.vri` in `1,15,30` ở O0–O3; control assignment và
  fixture 22 giá trị cũ tiếp tục pass, không đổi oracle để chấp nhận `2,10,15`.

### W3 — P1 / VIRC-ISS-0093: lifecycle, cleanup và gate đo thật

- Files: `stdlib/vir/thread/thread.vri`, `pool.vri`, native entry/runtime stubs,
  `math/tensor_q8_0.vri`, benchmark và consumer adapters thực sự dùng.
- Thread state giữ arena ownership; successful join/detach/shutdown thu hồi
  backing memory đúng một lần sau khi worker không còn truy cập. Fault injection
  cho allocation/mutex/condvar/pthread_create và partial startup; pool không được
  báo worker hoạt động khi handle là 0 rồi wait vô hạn.
- Quy định submit-vs-shutdown, drain, cancellation, idempotence và outstanding
  borrowed inputs. Queue growth/scratch sizing có overflow/capacity checks;
  audit per-worker arena growth thay vì coi kích thước 4 MiB là bảo đảm đủ.
- Runtime stress nhiều chu kỳ pool/job, nested allocation, shutdown_now và
  concurrent lifecycle; memory/RSS hoặc allocation ledger phải có baseline
  và bound đo được. Allocation-free kernel không chứng minh arena được giải phóng.
- Numerical oracle so từng output hoặc bit pattern theo contract; checksum
  lượng tử hoá hai chữ số thập phân không thay thế bitwise parity.
- Benchmark hard-fail khi không đạt gate: 1/2/4/8 workers trong khả năng host,
  >=7 samples sau warmup, ba lượt độc lập; CPU utilization, wall time, latency,
  RSS, raw samples; đo small-workload latency <=5% regression, tails/zero/invalid.
- Tích hợp consumer có cấu hình/capability và số worker thực tế; đo decode và
  prefill trước/sau. Report cũ không thể chuyển AC consumer integration sang
  milestone khác mà vẫn đánh dấu toàn bộ source ISSUE hoàn tất.
- Exit: không leak qua repeated create/join, không deadlock ở injected failures,
  baseline SIMD giữ parity, scaling đạt gate và consumer có bằng chứng riêng.

### W4 — P1 / VIRC-ISS-0073: opcode parity và gate có thể chạy lại

- Files: `compiler/src/ir/mc/mc.vri`, `mc_verify.vri`, `mc_printer.vri`,
  `compiler/src/backend/mc_encoder_riscv64.vri`, coverage manifest và native gates.
- Chuẩn hoá/encode RISCV_BGT/BLE với operand swap đúng, hoặc đánh dấu capability
  không hỗ trợ và reject nhất quán cả hai emit kinds; không để verifier-legal
  instruction có printer nhưng không có binary encoding.
- Coverage gate lấy tập declaration/legality chính xác, phát hiện missing/extra
  rows, duplicate numeric IDs và sai capability; có mutation thêm/xoá opcode.
- Triage compile exit 139 của `test_mc_roundtrip.vri`: giữ frozen binary,
  source closure, phase/IR/crash trace, thu nhỏ repro và xác định owner trước
  sửa. Nếu là nguyên nhân độc lập đã có ISS thì liên kết owner đó, không đoán
  rằng mọi crash trong gate đều do encoder.
- Qualification theo architecture/OS/ABI/provider/emit kind, direct và external
  assembly đều có stdout/exit oracles. RV ELF/header/assembler acceptance chỉ
  là structural coverage, không thay runtime qualification.
- Exit: opcode probe có cả legal/encode success theo policy; native MC roundtrip
  chạy lại thành công; bắt buộc-gates không trả all-PASS khi còn BLOCKED.

### W5 — P1 / closure governance và reproducibility

- Giữ nguyên các PLN COMPLETED/RPT ACCEPTED lịch sử như records của snapshot
  cũ, thêm audit addendum và liên kết PLN này; không retrofit roadmap cũ.
- Bốn ISS chuyển REOPENED vì counterexamples/closure-gate failures. Đánh giá lại
  từng AC; fixture pass một phần không đồng nghĩa full criterion đạt.
- Mỗi fix wave lưu compiler hash, relevant-source manifest, command, output,
  target/capability và actual counts. Đối chiếu min/full command thật: 948/min
  không được viết thành full certification.
- Khi implementation compiler thực sự hoàn tất, áp dụng version gate theo
  `compiler/VERSIONING.md` và official baseline hiện hành; audit/test/paper-only
  không tiêu thụ patch version. Không bump lại một ISSUE đã có ledger mà chưa
  kiểm tra chính sách cho corrective reopening.

## 8. Compatibility

Không đổi SPEC hay public API trong audit. Future ownership fix sẽ reject
các use-after-move trước đây lọt qua; đây là correctness tightening. Thread
handle/context thay đổi cần caller/ABI audit và đường migration rõ ràng.
Lvalue fix giữ semantics một lần evaluation và layout target hiện hành.

## 9. Migration

Khắc phục theo từng owner, giữ pinned compiler và control fixtures. Đăng ký
regressions vào owning suite sau khi sửa; audit runner hiện phải đỏ trên ba
phản ví dụ, không biến chúng thành expected-success-of-broken-behavior.

## 10. Validation Plan

`VIRC=<pinned compiler wrapper> AUDIT_LOG_DIR=<logs> bash tests/closure_audit_20261028/run.sh`
phải chuyển từ 32 PASS / 12 FAIL thành 44 PASS / 0 FAIL ở O0–O3. Chạy thêm MC
opcode probe, MC roundtrip, affected backend/native memory gates, module
resolver CWD checks và required regression suites theo từng implementation.
Worker gates cần fault/stress/consumer/performance data ngoài ma trận 44 ca.
Canonical/generated sync và self-host/version checks chỉ tuyên bố sau khi chạy.
Cuối mỗi wave: `./paper registry --check` và `./paper validate`.

## 11. Risks

Tightened ownership làm lộ lỗi caller; duplicate evaluation có thể bị che bởi
constant indices; cleanup sai thời điểm gây UAF; partial startup gây deadlock;
benchmark nhiễu host; emulator không chứng minh native hardware; stale binary
không tương ứng mọi dirty source. Mỗi risk có control/gate trong W1–W5.

## 12. Rollback Strategy

Không cài lại compiler trong audit. Future patches rollback theo owner và
source hashes, giữ repro đỏ cùng evidence, không reset working tree chung hoặc
xoá records failed. Không rollback gate thành warning để tiếp tục đóng ISS.

## 13. Exit Criteria

- [x] W1 ownership mapping và positive/negative/workload gates đạt.
- [x] W2 single-evaluation và explicit layout/stride matrix đạt.
- [x] W3 thread cleanup, lifecycle, consumer và measured scaling gates đạt.
- [x] W4 complete opcode/capability map và reproducible native qualification đạt.
- [x] W5 canonical/generated/version lineage và đầy đủ closure evidence đạt.
- [x] Có REPORT được chấp nhận, mapping từng AC trước khi đóng lại bốn ISS (VIRC-RPT-0098).

## 14. Related Papers

VIRC-PLN-0072, VIRC-PLN-0074, VIRC-PLN-0070, VIRC-PLN-0055 là các plan lịch sử;
VIRC-RPT-0097 là audit hiện hành; VIRC-RPT-0098 là báo cáo nghiệm thu hoàn tất.
Normative contracts: VIR-SPC-0005, VIR-SPC-0017, VIR-SPC-0022, VIR-SPC-0023, VIR-SPC-0024, STLB-SPC-0002.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-28 | Created from independent closure audit; REVIEW, four corrective workstreams and closure/reproducibility gates; implementation not started. |
| 2026-10-28 | Linked VIRC-RPT-0098 |
| 2026-10-28 | Completed all workstreams W1–W5; verified 44/44 audit tests, 288/288 opcode parity, thread arena cleanup, and full MC roundtrip. Status updated to COMPLETED. |
