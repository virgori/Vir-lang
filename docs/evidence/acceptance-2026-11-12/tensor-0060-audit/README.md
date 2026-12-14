# Audit STLB-ISS-0060 — 2026-11-12

Kết luận: **CHƯA ĐẠT; đề nghị reopen STLB-ISS-0060**. Tuyên bố trong transcript
“sửa dứt điểm toàn bộ lỗi logic toán học và chuẩn hoá API” vượt quá bằng chứng.
Đây là audit trên working tree hiện tại; không sửa implementation hay trạng thái issue.

## Kết quả thực thi

Compiler SHA-256: `ec7d47babc2b515824e38a6e7dc3de75960f8286c360095a395a9c4f247c24fd`.
Tensor source SHA-256: `d5d96fbdfaa71e2395499cf4751d3fd457af5e7d74fbc661fe9262c054ab8b1b`.
Accuracy fixture SHA-256: `ab3a91b8efd0ad8c86ee712c66517e9c1356b3c79a4a9274a604694419eedc3a`.
Source diff tại thời điểm kiểm: `tensor-working.diff`.

- `original-O0.log` đến `original-O3.log`: mỗi lần **1 PASS, 1 FAIL, 0 BLOCKED**,
  runner exit 1. Test tensor cũ pass cả bốn mức. Test accuracy mới fail cả bốn mức.
- `stride-O0.log`, `stride-O3.log`: mỗi lần **0 PASS, 1 FAIL, 0 BLOCKED**, runner exit 1.
- `apiExp.log`, `apiLog.log`, `apiTanh.log`: cả ba compiler check exit 1, E3001 tại
  lời gọi method, trước khi truy cập kết quả.
- `registry.log`: synchronized, exit 0.
- `papers.log`: **8 errors**, exit 1.

Các binary test chạy trả exit 0 nhưng output sai; exit 0 không chứng minh test pass.
Native runner được build lại từ `tools/vir-test/src/main.vri`, dùng registry
`tools/vir-test/module.list`, output `/tmp/vir-tensor-audit-runner`, rồi codesign.

## Findings

1. **P1 — CONFIRMED bằng source: softmax giảm theo chiều đầu có thể vượt buffer.**
   `stdlib/vir/math/tensor.vri:1489–1514` tính `start_off = s * dim_size`, sau đó
   dùng `start_off + j * dim_stride` cho cả input và output. Với tensor contiguous
   shape `[2,3]`, strides `[3,1]`, dim 0: ba slice truy cập `[0,3]`, `[2,5]`,
   `[4,7]`; index 7 vượt numel 6, còn các cột đúng phải là `[0,3]`, `[1,4]`,
   `[2,5]`. Đây là lỗi đã có ở HEAD, chưa được sửa trong phạm vi AC5; thay exp
   không sửa indexing. Không chạy trường hợp vượt biên; kết luận này từ phép
   thế trực tiếp vào source. Cần tách offset input theo strides khỏi output
   contiguous và kiểm mọi chiều, tensor transpose/broadcast, shape rỗng.

2. **P1 — CONFIRMED bằng runtime: activation bỏ qua strides.**
   `tensor_sigmoid` tại dòng 1437–1445 đọc tuần tự buffer thay vì thứ tự logic
   của view. Probe transpose `[[1,2],[3,4]]` rồi sigmoid kỳ vọng flat positions
   1/2 là sigmoid(3)/sigmoid(2), in `952/880`; thực tế in `880/952` ở O0 và O3.
   Các vòng lặp relu/silu/gelu/tanh cũng có cùng mẫu đọc flat (xác nhận source;
   runtime riêng cho các hàm đó chưa chạy). Giữ stride metadata của input nhưng
   tạo output contiguous làm kết quả mất ngữ nghĩa view. Wrapper method mới vẫn
   đưa người dùng vào đường lỗi cũ; `tensor_tanh` mới cũng lặp lại mẫu này.

3. **P2 — CONFIRMED: GELU implementation khác contract đang kiểm và còn cutoff.**
   Dòng 87–91 dùng `x * sigmoid(1.702*x)`: tại ±1 kết quả xấp xỉ
   `0.8457957659/-0.1542042341`; test đòi `0.8413447461/-0.1586552539`.
   Runtime in `845/-154`, khác oracle `841/-158` ở cả bốn optimization levels.
   GELU chuẩn là `x*Phi(x)` theo [bài báo gốc](https://arxiv.org/abs/1606.08415).
   Xấp xỉ sigmoid có thể là lựa chọn thiết kế, nhưng phải công bố dạng xấp xỉ,
   sai số và oracle phù hợp; không thể báo đã kiểm đúng giá trị exact GELU.
   Hai nhánh hardcode ±8 còn tạo bước nhảy khoảng `9.77e-6` so với chính công
   thức xấp xỉ ở ngưỡng, trái mô tả “continuous”.

4. **P2 — CONFIRMED: AC6/API parity chưa đạt.**
   Entity Tensor dòng 240–298 không có method `exp`, `log`, `tanh`. Cả ba probe
   gọi method đều bị E3001. Có hàm `tensor_tanh` mới nhưng không có method tương
   ứng; export snake_case mới dòng 1701 trái VIR-SPC-0020 §1.4, không thể giải
   thích bằng giữ tương thích một symbol cũ. Các constructor/các nhóm API khác
   vẫn chưa có đường canonical đầy đủ. Không chứng minh được tuyên bố “100%”.

5. **P1 — CONFIRMED: regression gate chưa tích hợp và oracle không đủ chính xác.**
   Không có fixture accuracy trong `tests/spec_gap_contract/manifest.tsv` hoặc
   danh sách explicit của `run_tests.sh`. Test chỉ print, không assert; runner
   phải đọc EXPECT_START mới phát hiện sai. Audit dùng manifest riêng để chạy
   đúng oracle hiện có. Ngoài hai dòng GELU, softmax sum in `999` thay `1000`
   do nhân rồi truncate số float gần 1; đó là lỗi oracle mong manh, không phải
   bằng chứng tổng xác suất sai đáng kể. Print 3 chữ số không chứng minh sai số
   `<1e-7`; cần kiểm tolerance và reject NaN rõ ràng, coverage nhiều chiều,
   biên số, nonfinite/domain và APIs còn thiếu.

6. **P1 — CONFIRMED: đóng issue sai gate VPS.**
   Issue CLOSED, reports `[]`, AC1–7 đều được đánh dấu đạt. `paper validate`
   báo thiếu Evidence, Impact, Preliminary Analysis, Related Papers; ba liên
   kết không reciprocal; và thiếu ACCEPTED READY_FOR_CLOSE report. Registry
   synchronized chỉ chứng minh registry cập nhật, không chứng minh closure hợp lệ.

7. **P2 — CONFIRMED trong nội dung issue: yêu cầu exp có ngưỡng sai.**
   Expected Behavior nói x <= -708.4 underflow về 0. Binary64 còn biểu diễn
   subnormal, ví dụ exp(-710) khoảng `4.47628622567513e-309`, khác 0. AC yêu cầu
   sai số tuyệt đối `<1e-7` trên toàn trục số cũng chưa xác định phép đo với
   infinity/NaN hoặc giá trị rất lớn. Cần sửa tiêu chí có thể kiểm chứng, không
   sửa implementation để thỏa một ngưỡng underflow sai.

## Phần đã cải thiện và giới hạn

Các mẫu exp/log/tanh/sigmoid trong fixture hiện cho giá trị phù hợp ở độ phân
giải print 0.001. Softmax 1D không còn one-hot; tensor regression cũ pass O0–O3.
Điều đó xác nhận thay đổi có tác dụng, chưa xác nhận độ chính xác toàn miền,
đầy đủ ownership/UFCS, autodiff hoặc tương thích toàn bộ API.

Chỉ thực thi macOS ARM64. Windows/Linux/Wasm, VirAI và full suite:
**NOT_VERIFIED trong audit này**. Không suy rộng kết quả từ native macOS.

## Tái chạy

Từ repository root, build runner:

```sh
./bin/virc tools/vir-test/src/main.vri --target macos-arm64 -O0 -o /tmp/vir-tensor-audit-runner
codesign -s - /tmp/vir-tensor-audit-runner
```

Với mỗi `-O0`, `-O1`, `-O2`, `-O3`:

```sh
/tmp/vir-tensor-audit-runner --manifest docs/evidence/acceptance-2026-11-12/tensor-0060-audit/original-manifest.tsv --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 --opt-level -O0 --verbose
```

Probe strides đã chạy O0 và O3:

```sh
/tmp/vir-tensor-audit-runner --manifest docs/evidence/acceptance-2026-11-12/tensor-0060-audit/probe-manifest.tsv --fixtures docs/evidence/acceptance-2026-11-12/tensor-0060-audit --virc ./bin/virc --target macos-arm64 --opt-level -O0 --verbose
```

API checks dùng `./bin/virc <apiExpProbe.vri|apiLogProbe.vri|apiTanhProbe.vri> --check`.
Chạy `./paper registry --check` và `./paper validate` cho governance.

Ưu tiên xử lý: reopen issue; sửa softmax/stride; chốt contract GELU và cutoff;
hoàn thiện API; đưa tolerance tests vào native manifest; chạy targets cần cam
kết; bổ sung report và liên kết rồi mới xét đóng lại.
