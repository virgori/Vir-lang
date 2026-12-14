# Case biên cho luồng điều khiển và ưu tiên toán tử

40 fixture độc lập: 22 bài luồng điều khiển (14 chạy, 8 từ chối biên dịch)
và 18 bài toán tử (14 chạy, 4 từ chối biên dịch). Các file không import/include
lẫn nhau, không tạo thành một project nhiều module.

Nguồn hợp đồng: `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md`
§9, §10, §30; đối chiếu parser hiện hành và mã chẩn đoán trong
`compiler/src/frontend/parser/` và `compiler/src/semantic/`.

## Chạy

Từ thư mục gốc repository:

```sh
./run_tests.sh 9
./run_tests.sh 30
```

Hai nhóm gọi native `vir-test` với các manifest ở đây, tại cả `-O0` và `-O3`,
trong chế độ `min`, chạy riêng và `full`. Mặc định kiểm tra thực thi trên
`macos-arm64`; chưa xác nhận trên target khác. Mỗi lượt phải có metadata,
so sánh stdout và exit code; bài âm phải bị từ chối, không sinh artifact,
và khớp mã cùng nội dung chẩn đoán khi có quy định trong manifest.

Header `EXPECT` trong fixture giữ cùng kết quả với oracle của manifest.
Manifest là đầu vào của native runner. Khi sửa kết quả kỳ vọng, cập nhật cả hai.
Runner dùng timeout để lỗi lặp vô hạn không treo cả suite.

## Luồng điều khiển

- `control_if_boundaries`: ngay dưới, bằng và ngay trên cận các nhánh.
- `control_branch_order`: trace tác dụng phụ chứng minh điều kiện được xét
  đúng thứ tự và ngừng ngay sau nhánh đầu tiên khớp. Trace cuối là
  `1 | 12 | 123 | 123` ghép thành `112123123`.
- `control_nested_else`: đủ bốn tổ hợp điều kiện, kiểm tra `else` thuộc đúng
  khối và giá trị được nối lại sau nhánh.
- `control_empty_branches`: thân `if`/`eif` rỗng, không có `else`, giữ giá trị cũ.
- `control_when_condition`: điều kiện sai ngay lần đầu, kiểm tra lại sau từng
  vòng, tính cả lần kiểm tra cuối cùng trả về false.
- `control_when_skip_break`, `control_for_skip_break`: `skip` ở đầu vòng,
  cập nhật biến/counter đúng một lần, bỏ qua thân phía sau, `break` dừng đúng chỗ.
- `control_for_bounds`: range rỗng, đúng một phần tử, cận âm qua zero,
  cận trên loại trừ.
- `control_range_integer_limits`: hai phần tử gần mỗi đầu miền `int` 64-bit;
  phát hiện cắt xuống 32-bit, sai dấu hoặc sai cận mà không lặp miền lớn.
- `control_nested_loop_targets`, `control_when_for_targets`: cả `for` chứa
  `when` và `when` chứa `for`; `break`/`skip` chỉ tác động vòng gần nhất,
  vòng ngoài và lệnh sau vòng trong vẫn chạy.
- `control_out_nested`: `out` thoát toàn hàm từ trong hai vòng lồng nhau;
  vẫn kiểm tra đường đi không tìm thấy và nhánh fallback.
- `control_loop_carried`: Fibonacci cùng checksum thay đổi qua cả `if` và
  `else`, giúp lộ lỗi SSA/phi hoặc tối ưu hóa trạng thái qua back-edge.
- `control_for_condition_combo`: ưu tiên toán tử trong điều kiện quyết định
  nhánh bên trong vòng lặp.
- Bài âm: `break`/`skip` ngoài loop, `else:`, `when ... do`, thiếu `in`,
  `eif` thiếu điều kiện, hai `else`, `eif` đứng sau `else`.

## Ưu tiên toán tử

- `precedence_arithmetic`: nhân trước cộng, trừ/chia kết hợp trái,
  ngoặc đổi kết quả.
- `precedence_mod_multiply`: `*`/`/` cao hơn `mod`, `mod` cao hơn cộng/trừ.
  Ví dụ `10 mod 3 * 2 = 4`, còn `(10 mod 3) * 2 = 2`.
- `precedence_power_associativity`: `2^3^2 = 512`, khác `(2^3)^2 = 64`;
  lũy thừa trước cộng và số mũ zero.
- `precedence_negative_power`: mũ âm trực tiếp và có ngoặc, cơ số âm,
  kết quả float khi kết hợp phép cộng.
- `precedence_shift_add`: theo Vir v3.11.0 §30, cộng/trừ (16) cao hơn dịch bit (14); hai phép dịch
  cùng mức kết hợp trái. Ví dụ `1 + 3 shl 1 = 8`, khác `1 + (3 shl 1) = 7`.
- `precedence_bitwise`: theo Vir v3.11.0 §30, `and` (12) > `xor` (11) > `or` (10).
  Các cặp có ngoặc cho kết quả khác nhau để tránh test đúng tình cờ.
- `precedence_logical`, `precedence_unary`, `precedence_unary_power`: `^` (30) > unary `-`/`!` (28),
  nên `-2^2 = -4`, `!0^2 = true`, `!1^2 = false`, `2^-3 = 0.125`; viết `!(!value)` để tránh token postfix nguyên tử `!!`.
- `precedence_comparison`, `precedence_bitwise_compare`: số học > dịch bit (`shl`/`shr`) > bitwise (`and` > `xor` > `or`) > so sánh quan hệ (`>` `<` `>=` `<=`) > bằng/khác (`==` `!=` `?=` `?=/=`) > logic AND (`&`) > logic OR (`||`).
- `precedence_cast`, `precedence_cast_arith`: cả `as` và `>>` ở mức 26 (dưới unary 28, trên `**`/`><` 22, `*`/`/` 20, `mod` 18, `+`/`-` 16), bảo toàn `-1 as i64`, `&x as int`, và `a * b as u8 ≡ a * (b as u8)`.
- `precedence_logical_contextual_amp`: chứng minh short-circuit cho `&`/`||` cùng tính đa nghĩa có quy tắc của `&` (`&x`, `&T`, `a & b`, và tương thích số nguyên `6 & 3`).
- `precedence_safe_eq_and_compound_assign`: kiểm tra `?=`/`?=/=` (mức 5) cùng đủ các toán tử gán hợp thành (`*=`, `/=`, `%=`, `&=`, `|=`, `^=`, mức 1).
- `precedence_tensor_matmul_fma`: kiểm tra `**` và `><` (mức 22) cao hơn `+` (mức 16) trên tensor.
- `precedence_full_chain`: kiểm tra chuỗi tích hợp từ mức 40 (`~xy`, `.`) qua 30 (`^`), 28 (`-`, `!`, `&mut`), 26 (`as`), 20 (`*`), 18 (`mod`), 16 (`+`/`-`), 14 (`shl`), 12 (`and`), 11 (`xor`), 10 (`or`), 6 (`>`), 5 (`==`), 3 (`&`), 2 (`||`) tới 1 (`=`).
- `precedence_assignment`: chuỗi gán kết hợp phải, biểu thức bên phải và
  compound assignment. Kiểm tra cả ba biến sau gán.
- `precedence_postfix`: field, index và function call bên trong số học;
  `precedence_percent`: phần trăm postfix cùng nhân/cộng và ngoặc;
  `precedence_multiline`: dấu xuống dòng không đổi cây biểu thức.
- Bài âm: thiếu vế phải sau `+`/`^`, `2^^3`, cast thiếu kiểu đích.

Các hàm nhận tham số giúp kiểm tra đường xử lý giá trị ngoài literal;
vẫn chạy cả hai mức tối ưu vì optimizer có thể inline hoặc fold các lời gọi.
Kết quả vàng là giá trị cố định tính độc lập, không lấy từ compiler đang test.

Phạm vi này tập trung vào control flow và toán tử vô hướng. Chưa bổ sung các
tổ hợp ưu tiên của tensor `**`/`><`, swizzle `~`, atomic `!!`, nil-safe
`?.`/`?=`/`?=/=` và pattern `:~`. Không áp đặt short-circuit cho `&`/`||`
khi chưa có hợp đồng rõ trong các mục được đối chiếu. Quan hệ unary minus
với power chưa có case không ngoặc: thứ tự dòng và số ưu tiên 28/30 trong
§30 cần được làm rõ trước khi chốt oracle cho `-2^2`.

## Lỗi hiện được bắt

Theo dõi bằng [VIRC-ISS-0103](../../papers/VIRC/issues/VIRC-ISS-0103_break_and_skip_outside_loops_are_accepted_and_produce_executables.md)
cho `break`/`skip` ngoài loop và
[VIRC-ISS-0104](../../papers/VIRC/issues/VIRC-ISS-0104_missing_eif_condition_is_misdiagnosed_as_an_undefined_variable.md)
cho diagnostic `eif` thiếu điều kiện. Log tái hiện và checksum nằm trong
[`docs/evidence/acceptance-2026-11-12/control-flow-edge-issues/`](../../docs/evidence/acceptance-2026-11-12/control-flow-edge-issues/).

Xác nhận ngày 2026-11-12, compiler `2026.2.32`, target `macos-arm64`:

- `CONTROL-EDGE-013`: `break` ngoài loop vẫn sinh executable; phải báo `E4004`.
- `CONTROL-EDGE-014`: `skip` trong `if` ngoài loop vẫn sinh executable;
  phải báo `E4004`.
- `CONTROL-EDGE-018`: `eif do` thiếu biểu thức nhưng báo `E2001` (undefined
  variable), thay vì lỗi parser `E1004` / `expected expression` như đường
  xử lý biểu thức không hợp lệ trong `expr/primary.vri`.

Cả ba thất bại ở cả `-O0` và `-O3`. Không đánh dấu expected-failure,
không nới oracle để suite xanh: nhóm 9 phải trả exit 1 cho tới khi sửa compiler.
Đây là thay đổi test; chưa sửa compiler.

Kết quả mới: 74/80 lượt PASS, 6 FAIL, 0 BLOCKED. Khi tính cả test cũ:
nhóm 9 đạt 73/79 (exit 1), nhóm 30 đạt 40/40 (exit 0).
Chưa chạy toàn bộ `min`/`full` hoặc xác nhận backend khác.
