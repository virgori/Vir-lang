# Kiểm tra báo cáo sửa allocator/generic/port — 2026-11-04

Kết luận: **có sửa code thật và nhiều lỗi đã được khắc phục; vẫn chưa đủ điều
kiện nghiệm thu toàn bộ bản vá**. Audit này không sửa runtime/compiler, SPEC,
binary đã cài hoặc trạng thái ISSUE.

## 1. P1 — STLB-ISS-0042 vẫn crash với allocation hợp lệ 64 MiB

`large_arena_realloc.vri` cấp phát 67108864 byte, ghi dữ liệu hợp lệ, rồi
`realloc(data, 32)`. Kết quả:

- Compiler đã cài: O0/O3, exit **134**.
- Stage2 mới theo báo cáo: O0/O1/O2/O3, exit **134**.
- Ca đối chứng `arena_below_limit.vri`: 67108848 byte (64 MiB − 16), stage2
  O0–O3, exit **0**, giữ đúng dữ liệu sau realloc.
- Repro growth nhỏ hiện có (`allocator_realloc_growth_e2e.vri`) chạy bằng
  compiler đã cài ở O0: **PASS**, exit 0.

Nguyên nhân trực tiếp là điều kiện `arena_total_sz <= 67108864` trong
[stdlib allocator](/Users/gengyang/Vir-3.0/stdlib/vir/rt/alloc.vri:939) và
[compiler allocator](/Users/gengyang/Vir-3.0/compiler/src/rt/alloc/slab.vri:474).
Header của allocation 64 MiB vượt ngưỡng này, dù allocation ban đầu thành
công và `MAX_ALLOC_SIZE` của allocator là 1 GiB. Đây là giới hạn nhận diện
arena theo kích thước; không phải một allocation failure có thông báo lỗi.

Việc cần làm: mở lại STLB-ISS-0042; xác minh provenance/header một cách nhất
quán thay vì dùng trần 64 MiB để đoán nguồn con trỏ; tập trung logic dùng chung
cho realloc/free/promote; kiểm tra các ranh giới lớn, overflow, OOM, shrink,
growth, preservation và cleanup. Không chỉ tăng con số để pass đúng một ca.

## 2. P1 — Compiler mới chưa được tích hợp đầy đủ vào toolchain đang dùng

Đã kiểm tra trực tiếp hai file stage2/stage3 được nêu trong báo cáo:

- `cmp`: exit **0**.
- Cả hai SHA-256: `7192a9fc45e02bc9a81ee94af49f738df79bfe61bd700575102b05122f291313`.
- `bin/virc` đang dùng vẫn có SHA-256
  `34515e2142ec356630f47c017c77b07bd550747679ae6f296048e6cf76027655`.

Với cùng fixture `deep/documented_sort.vri`:

- `bin/virc --check`: exit 0; build executable ở O0/O3 lại **thất bại**, có
  `unresolved function address` và `MCInst verification failed`.
- Stage2 mới, cùng sysroot, build và chạy O0/O3: **exit 0**.

Các gate thực thi lại trên checkout hiện tại:

- `python3 tools/sync_virc.py --check`: **exit 1**.
- `python3 tools/bump_virc_version.py --check`: **exit 1**, do bundle không đồng bộ.
- `python3 tests/test_virc_version_policy.py`: **exit 1**, phụ thuộc gate trên.
- Metadata/CLI vẫn `2026.2.30`, `last_completed_issue = VIRC-ISS-0036`.

Việc cần làm: gắn bản sửa generic lowering/monomorphization vào ISSUE compiler
đúng phạm vi, hoàn tất version gate theo `compiler/VERSIONING.md`, sync qua
công cụ chính thức, cài binary đã kiểm chứng và chạy lại runtime regression
bằng chính `bin/virc`. Fixed point của hai binary tạm không tự hoàn tất các
gate này. Audit không tự sửa generated bundle hay thay binary.

## 3. P1 — Port qua semantic check nhưng chưa đạt hợp đồng channel

`stdlib/vir/sync/port.vri --check`: **exit 0** sau sửa dependency và constructor.
Tuy nhiên `port_capacity.vri`, build bằng stage2 mới ở O0/O3, trả exit **1**:

```text
CAPACITY_ONE_PORT_REJECTS_FIRST_MESSAGE
```

[port_new](/Users/gengyang/Vir-3.0/stdlib/vir/sync/port.vri:33) chuyển capacity
thẳng cho ring buffer. Ring dùng một slot trống để phân biệt full/empty, nên
capacity 1 không chứa được message nào.

Ngoài ra, file quảng bá MPSC/lock-free, nhưng
[ring_buffer_push](/Users/gengyang/Vir-3.0/stdlib/vir/embedded/ring_buffer.vri:56)
đọc head, ghi slot, rồi ghi head bằng các thao tác thường, không CAS hoặc lock
để dành slot giữa nhiều producer. Hai producer có thể chọn cùng head và ghi
đè cùng slot; memory barrier không cung cấp quyền sở hữu slot. Nhận xét này
được xác nhận từ source; audit chưa chạy stress nhiều producer.

Việc cần làm: định nghĩa capacity hữu dụng và kiểm tra 1/N/full/empty; triển
khai đồng bộ MPSC đúng hoặc ghi rõ chỉ hỗ trợ SPSC; rà borrow/mutation modes,
close/free và lỗi sau close; chạy producer/consumer stress với kiểm tra mất,
trùng và thứ tự message. Chưa thể dùng `--check` để chứng nhận đa luồng.

Fixture dùng include đường dẫn vật lý đã kiểm chứng để gọi implementation.
Thử whole-module `import sync.port as ports` còn bị parser từ chối ở keyword
`port`; public consumer syntax cũng cần được xác minh riêng.

## Những kết quả đã xác nhận tốt

- Native `vir-pass-check` rebuild bằng compiler đã cài: **5/5 gate PASS**,
  exit 0. SHA-256 trùng `bin/vir-pass-check`:
  `af5bb0fc058e3f61850bbbb1b84b2eb014b2d0eac3713cfefc4b8ac3dd919339`.
- LRU edge probe: O0/O3 bằng cả compiler đã cài và stage2 mới đều exit 0.
- Cả 11 probe của đợt review sâu, build lại bằng stage2 mới ở **O0**, đều không
  còn phát hiện lỗi cũ. Riêng JSON log được kiểm tra thêm bằng Node JSON parser.
  Kết quả này không được suy rộng thành toàn bộ AC của 35 ISSUE đã đạt.
- Các trạng thái báo cáo nêu là đúng: STLB-ISS-0046, VIRC-ISS-0036,
  IVIR-ISS-0003 hiện REOPENED; STLB-ISS-0056 hiện OPEN.
- Paper registry/validation PASS: 547 production, 3 example papers.

Audit này **không chạy lại toàn bộ `run_tests.sh min`**, do đó không xác nhận
độc lập con số 981/981. Các lỗi ranh giới/runtime và gate hiện tại ở trên vẫn
phải được xử lý dù suite đã từng xanh.

## Reproduction và log

Các fixture đã đăng ký trong `module.list`. Từ `/Users/gengyang/Vir-3.0`:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/recheck-allocator-generic-port/large_arena_realloc.vri -O0 -o /private/tmp/realloc-64m-review
/private/tmp/realloc-64m-review
```

Stage2 được kiểm tra tại `/private/tmp/vir-review-20261104/virc-stage2`; khi dùng
binary ngoài toolchain, truyền `--sysroot /Users/gengyang/Vir-3.0`.
Toàn bộ output build/run, hash nguồn, version record và gate failures nằm
trong `logs/`. Tên log có prefix `virc-` là compiler đang cài; prefix
`virc-stage2-` là binary mới được nêu trong báo cáo.
