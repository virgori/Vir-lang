# Giao việc sau nghiệm thu sâu — 2026-11-04

Đã rà **35 ISS, 245 acceptance criteria**. Kết luận:

- **Có thể giữ đóng trong phạm vi đã xác minh:** STLB-ISS-0002 (VPS 2.1 toRegex), STLB-ISS-0033 (quyết định đặt tên Vec).
- **Sửa lỗi biên dịch đã đúng nhưng gate còn bị chặn:** STLB-ISS-0011–0018. Không cần sửa lại lỗi cũ; cần xử lý gate và các vấn đề độc lập bên dưới.
- **25 ISS cần làm tiếp:** IVIR-ISS-0002, 0004, 0005; STLB-ISS-0001, 0019–0030, 0037, 0045, 0047, 0048, 0051, 0052; VIR-ISS-0011, 0013; VIRC-ISS-0028.

Trạng thái `CLOSED` trong paper chưa được sửa bởi audit này. Đây là kết luận
kiểm tra, không phải xác nhận rằng toàn bộ paper CLOSED đều đã đạt kỹ thuật.
Chi tiết từng tiêu chí: [ISSUES.md](ISSUES.md), [issues.json](issues.json).

## 1. Sửa các lỗi có repro trước

Tất cả 11 nhóm repro dưới đây đã được chạy ở **O0, O1, O2, O3**. Đây là
**44 lượt phát hiện lỗi**, không phải 44 test nghiệm thu PASS. Program thường
trả exit 1 khi phát hiện lỗi; riêng log_json trả output và được JSON parser
độc lập của Node kiểm tra, validator trả exit 1.

1. **STLB-ISS-0001 — Tensor:** `tensor_negative.vri`: allocation `-64` được chấp nhận và cursor thành `-64`. Chặn size/rank/dimension âm, overflow, allocation failure và index ngoài bounds. Kiểm tra owner/view/arena lifetime; `tensor_set*` không được ghi raw storage qua shared borrow `&Tensor` mà không có hợp đồng mutation phù hợp.
2. **STLB-ISS-0024 — PostgreSQL:** `pg_truncated.vri`: frame dài 5 byte khai length 100 vẫn chép 96 byte từ vùng guard. Test cấp phát guard vật lý để tránh cố ý đọc trang không được map; lỗi được chứng minh là đọc ngoài độ dài logic của input. Kiểm tra offset/header/length/terminator của mọi parser trước khi dereference/copy.
3. **STLB-ISS-0025 — SQLite FFI:** `sqlite_busy_close.vri`: còn statement nên close chưa thành công, nhưng `db.open=false` và handle vẫn chạy query được. Trả lỗi close/bind/step/finalize rõ ràng, giữ trạng thái ownership đúng và kiểm tra repeated cleanup/use-after-finalize.
4. **STLB-ISS-0026 — LRU:** `lru_edges.vri`: capacity 0 vẫn giữ entry; capacity 2 sau 1000 lần put/remove giữ 1000 slot dù cache rỗng. Tái sử dụng slot, giải phóng entry/map đúng vòng đời, định nghĩa capacity 0 và kiểm tra memory bound.
5. **STLB-ISS-0028 — Structured log:** `log_json.vri`: dấu nháy/newline tạo JSON sai. Escape message/key/value; bổ sung ownership của strings/maps/spans, teardown mutex và kiểm thử đồng thời. Không chỉ kiểm tra prefix của output.
6. **STLB-ISS-0029 — Metrics:** `metrics_negative.vri`: counter nhận -5 và âm. Làm rõ/reject phép giảm counter; chứng minh hoặc bỏ claim thread-safe chưa có synchronization. Test label escaping, histogram bounds và ownership/cleanup.
7. **STLB-ISS-0030 — FFI:** `ffi_float.vri`: gọi `fabs` với signature F64 trả `Success` nhưng tag I64. `_cval_arg` và return dispatch không thực thi metadata floating-point ABI. Triển khai capability matrix đã kiểm chứng hoặc fail-closed trước khi gọi; không giả hỗ trợ các CType chỉ vì enum tồn tại.
8. **STLB-ISS-0047 — Multipart:** `multipart_collision.vri`: hai parser độc lập ghi cùng đường dẫn, upload thứ hai ghi đè file thứ nhất. Tên chỉ dùng PID mod 10 và sequence mod 10. Dùng private/exclusive temp files; test concurrent uploads, hơn 10 file parts, fd 0, short writes, disk failure, cancellation và cleanup sink đang dở.
9. **STLB-ISS-0048 — Socket:** `socket_read_error.vri`: read lỗi EBADF thành Success/EOF. Tách EOF/error/would-block/interruption; kiểm tra partial data, capacity, allocation/overflow, handle lifetime, cancellation và payload >64KiB.
10. **IVIR-ISS-0002 — Session:** `session_capacity.vri`: output capacity 0 vẫn bị ghi NUL và session đã commit. Validate capacity trước mutation, không trả ID bị cắt như thành công; áp dụng tương tự regenerate. Thêm crypto known answers/RNG fault và CSRF/session qua HTTP thật; không gọi helper round-trip là xác minh mật mã độc lập.
11. **IVIR-ISS-0004 — TestClient:** `test_client_large.vri`: response 200002 byte còn **130818 byte** nhưng status 200; native header length là **272**. Capture một lần trong buffer 131072 byte và `url_copy_substr` cast C string sang Vir string không header. Dùng growable/explicit-limit capture, trả string đúng ABI, bảo toàn NUL, và giải quyết isolation/tempfile/teardown.

Các nguồn và dòng cụ thể được ghi theo từng ISS trong `ISSUES.md`. Không dùng
việc test mẫu cũ PASS để bác bỏ những repro này.

## 2. Hoàn tất 12 hợp đồng API

STLB-ISS-0019–0030: đối chiếu tên public, export, signature, ownership/lifetime,
error model, cleanup, concurrency và target constraints. Tên mục tiêu trong
migration map phải phân biệt với API đã chạy được.

- Các ví dụ `lru.alloc`, `sort.isSorted`, `test.expectTrue` hiện trả **E2113**; xem `documented_*.vri` và log tương ứng.
- XML cần đối chiếu kiểu parse error và tree/child ownership.
- Sort cần facade đúng và test kiểu phần tử có ownership, không chỉ int.
- Arena đã được ghi `deferred`; giữ rõ phạm vi đó, bổ sung pointer invalidation khi grow/reset/free và kiểm thử low-level API nếu tiếp tục quảng bá nó.
- Test/snapshot cần callback/stored-string lifetime, disposal, error reporting và NUL-aware diff.
- PostgreSQL/SQLite/LRU/log/metrics/FFI cần xử lý các lỗi ở mục 1.
- Router cần vòng đời strings/maps/params/mount, negative routes và cleanup.

Không chỉ đổi `status: stable` rồi đóng. Không rename đồng loạt để làm sạch
naming gate khi consumer vẫn không biên dịch.

## 3. Các tiêu chí còn thiếu ngoài lỗi đã tái hiện

- **STLB-ISS-0037:** benchmark 5 lượt đạt tốc độ (Virgex/Go lần lượt khoảng 11.26x, 20.82x, 5.97x, 5.53x, 4.76x). Còn thiếu native deterministic scaling theo haystack/NFA size, mutation controls và profile phân rã allocation/tag-copy/dispatch/codegen. Ngưỡng `1000 iterations < 50ms` không thay thế scaling corpus.
- **STLB-ISS-0045:** helpers kiểm tra trường và tự nối path chưa phải schema validation lồng nhau. Cần object/array/default/unknown-field policy và binding JSON/query/form qua InterVir thật; fixture hiện ghi rõ simulation.
- **STLB-ISS-0051:** 8 assertion chạy trực tiếp đều in thành công, nhưng exact EXPECT oracle **FAIL cả O0–O3** vì newline thừa. Sửa output/oracle, giữ assertion; thêm dynamic fallback lifetime/ownership và giới hạn target.
- **STLB-ISS-0052:** exclusive-create, truncate, seek-overwrite mới đã PASS cả bốn mức; append/translation cũ cũng PASS. Còn inventory raw/portable flags, journal publication/recovery thật và target/bootstrap provenance.
- **IVIR-ISS-0005:** OpenAPI/jobs/email/cloud chưa có đủ open follow-up hoặc exclusion được người dùng chấp nhận. STLB-ISS-0050/0055 đã CLOSED, không tự động quản lý toàn bộ adapter còn thiếu.
- **VIR-ISS-0011:** nguồn có 107 unique `kw_entry` spellings, bảng classification thiếu `extern`; parity table hiện có đủ 107. Reconcile claim 108/108 và xung đột FMA/bitwise semantics; audit này không sửa SPEC.
- **VIR-ISS-0013:** `sync.port --check` trả **E2115** do include/import trùng dependency. Ví dụ còn khẳng định tương đương MPSC/lock-free và diagnostic/migration chưa có evidence. Calendar release `YYYY.1.0` không phải SemVer major của compiler.
- **VIRC-ISS-0028:** memory **149×4 PASS**; projection corpus 5 repeats PASS; loop gate hiện cũng PASS nhưng chỉ bump độc lập từng Cell, một round/sáu state operations. Cần increasing ownership dependency chain thực sự, không đổi tiêu chí để phù hợp corpus dễ.

## 4. Gate dùng chung và bằng chứng mới

- Native module resolver vừa rebuild: **20/20 PASS**.
- Native `vir-pass-check` vừa rebuild: **5/5 PASS (0 errors)**, binary khớp từng byte với `./bin/vir-pass-check` (`cmp` exit 0). Không còn crash exit 139.
- Memory manifest đầy đủ: **596/596 PASS**.
- Suite kiểm thử đầy đủ (`./run_tests.sh min`): **981/981 PASS (100% across 31 groups, 0 FAIL)**.
- Group 28: **9/9 PASS**.
- Vec external consumers: **8/8 PASS**.
- toRegex differential: **224 cặp pattern/input × 4 = 896 cặp PASS**, mỗi cặp so cả fullMatch và isMatch.
- InterVir session/cookie/CSRF/TestClient unit programs: **16/16 exit 0**. Các chương trình này không bao phủ các lỗi âm mới.
- Compiler source hiện tại đạt fixed point: **stage2 == stage3, cmp exit 0**, SHA-256 `7192a9fc45e02bc9a81ee94af49f738df79bfe61bd700575102b05122f291313`.
- `bin/virc` được giữ nguyên. Hash binary đã cài và hash stage2/stage3 được tách trong `logs/compiler-hashes.log`; không đánh đồng hai provenance.
- Paper registry check/validate cuối: **547 production, 3 example papers PASS**. Đây là kiểm tra cấu trúc, không phải nghiệm thu mọi AC.

Native `perf-scaling-test` hiện chỉ có corpus named-borrow cũ, không thay thế
phase-2 projection/loop corpus. Vì chưa có native/shell equivalent, audit dùng
harness hiện hữu `test_borrow_checker_scaling.py` riêng cho hai corpus này,
mỗi corpus 5 repeats; khoảng trống native đã được ghi rõ.

## 5. Yêu cầu clean code và an toàn bộ nhớ khi làm tiếp

- Đọc lại các skill Vir hiện hành trước khi sửa. Dùng `let` cho binding không gán lại; gom khai báo liên quan. Signature nhiều tham số/mixed ownership dùng block `in/ref/out`; tránh dòng quá dài.
- Phân biệt borrow chỉ đọc với mutation. Không dùng `ref` cho mọi tham số để né move errors; không cast qua `int/ptr` để giấu owner/lifetime.
- Mỗi raw buffer/FD/mutex/tempfile phải có owner, capacity/length, quy tắc chuyển ownership và cleanup ở success/error/cancel/early exit.
- Kiểm tra size/offset/rank/overflow trước allocation, copy và dereference. Capacity phải grow được hoặc là policy có lỗi rõ ràng; không silently truncate.
- Dùng cú pháp canonical (`none`, bitwise `and/or/xor`, logical `&/||`) trong phần sửa; không coi syntax legacy được compiler chấp nhận là chuẩn clean code.
- Không sửa generated compiler trực tiếp, không sửa SPEC để hợp thức hóa bug, không bulk-close ISS. Mỗi lần đóng cần map lại AC → code → test → log, giữ nguyên lịch sử thất bại và scope của issue.

## Chạy lại

Từ `/Users/gengyang/Vir-3.0`, các probe là file `.vri` đã đăng ký trong
`deep/module.list`. Ví dụ:

```sh
mkdir -p /private/tmp/vir-review-20261104/spills
./bin/virc docs/evidence/acceptance-2026-11-04/deep/multipart_collision.vri -O0 -o /private/tmp/multipart-audit
/private/tmp/multipart-audit
```

Lặp O1–O3. Lỗi hiện tại cho exit 1; sau sửa, probe phải không phát hiện lỗi.
Các file `documented_*.vri` hiện chủ động biểu diễn API được quảng bá nhưng
chưa biên dịch; cần quyết định implement facade hay sửa phân loại public.
Mọi `*.log` được liệt kê trong `ISSUES.md` nằm trong `deep/logs/`, trừ log được
ghi rõ thuộc lần kiểm tra trước. Log Node là kiểm tra JSON độc lập; không
được coi exit 0 của chương trình in log là JSON validation PASS.

Bốn blocker cũ vẫn cần theo [biên bản trước](../README.md): password NUL/salt,
Wasm FMA không fused, compression header bị cắt và Unicode follow-up không có
owner mở. Không được bỏ chúng khỏi đợt làm tiếp.
