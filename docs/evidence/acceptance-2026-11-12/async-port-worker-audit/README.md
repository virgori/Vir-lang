# Async, port và worker — audit và quyết định thiết kế

Ngày 2026-11-12; repository HEAD trong `revision.txt`, checkout có thay đổi chưa
commit. `compiler-version.txt` ghi phiên bản compiler. `inputs.sha256` ghi
snapshot binary cùng các source/fixture chính trước lượt chạy evidence cuối.
Checksum không chứng minh binary được build từ source working tree hiện tại.

Lệnh từ repository root:

```sh
./run_tests.sh 22
./run_tests.sh 23
./bin/vir-test --manifest tests/spec_gap_contract/manifest.tsv \
    --fixtures tests/spec_gap_contract --virc ./bin/virc \
    --target macos-arm64 --filter '| ASYNC $- @0!3 |' --verbose
```

`group22.log`: 13 PASS, exit 0. `group23.log`: 1 PASS, exit 0.
`async-contracts.log`: 0 PASS, 0 FAIL, 2 BLOCKED (ASYNC-003 và ASYNC-009), exit 1.
Các TSV exit codes đi kèm từng command. Nhóm 23 chỉ chạy import fixture;
test xanh không chứng minh port hoạt động. Nhóm 22 có legacy synchronous await
fixtures. Đây là evidence hiện trạng, không phải chứng nhận concurrency.

Source audit: `ast_to_mir/expr.vri` hạ child trước await marker; backend
`lir_to_mc/arm64.vri` và `x86_64.vri` chuyển giá trị cho await. Task runtime
`task_wait` đọc result field; port library hiện mô tả SPSC, payload int.
Không nâng các source observations thành kết luận cho mọi driver/backend.

Người dùng đã xác nhận trong cuộc trao đổi này:

- Bounded-full send cooperative-suspend trong async, không block OS thread.
- Public API không chờ tên `trySend()`, camelCase; public/keyword không dùng
  snake_case. Runtime/internal symbol có thể giữ snake_case, không expose public.
- Compiler/minimal runtime giữ primitive/contract tối thiểu; library/executor
  được chọn tường minh quyết định worker model.
- Single-thread, multi-thread pool, actor/mailbox là các hướng library độc lập;
  không gắn worker cố định với bất kỳ mô hình nào.
- Nhiều compatible executors có thể cùng tồn tại; semantics không thay theo
  thứ tự import. Suspend/wake/port protocol phải đủ tổng quát.
- Serial executor có thể làm reference đầu tiên, không là model duy nhất.

Không diễn giải câu trả lời thành cho phép retire source forms hiện hành.
VIR-SPC-0028 và VIRC-PLN-0092 ở REVIEW; VIRC-ISS-0105 OPEN. Chưa sửa compiler,
chưa activate SPEC, chưa qualified target/provider khác.

Tool `./paper link` hiện chỉ hỗ trợ quan hệ reciprocal ISSUE/PLAN/REPORT,
không hỗ trợ SPEC. SPC dùng `related.issues`/`related.plans` hợp lệ cùng body
backlinks từ ISSUE/PLAN; registry/validator được chạy trên toàn bộ paper tree.
