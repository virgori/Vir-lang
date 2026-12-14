# Tái hiện VIRC-ISS-0103 và VIRC-ISS-0104

Ngày: 2026-11-12. Target: `macos-arm64`.

`results.tsv` ghi fixture, mức tối ưu, exit code, artifact có/không và
diagnostic đầu tiên. Sáu file `.log` giữ toàn bộ stdout/stderr compiler.
Chỉ biên dịch các negative fixture, không chạy executable không hợp lệ.
Artifact tạm được xóa sau khi kiểm tra sự tồn tại.

`compiler-version.txt` lấy từ `./bin/virc --version`;
`revision.txt` lấy từ `git rev-parse HEAD`. Checkout không sạch và có thay đổi
parser chưa commit. `inputs.sha256` xác định binary cùng fixture thực sự được
kiểm tra; không chứng minh quan hệ build giữa binary và source HEAD.

Lệnh biên dịch dùng cho mỗi cặp fixture/mức tối ưu:

```sh
VIRC_UI=classic ./bin/virc "tests/control_precedence/$edge_name.vri" \
    "$edge_opt" --target macos-arm64 -o "$edge_output"
```

`edge_opt` lần lượt là `-O0`, `-O3`; `edge_name` lần lượt là
`control_break_outside_rejected`, `control_skip_outside_rejected`,
`control_eif_missing_condition_rejected`. `edge_output` là đường dẫn duy nhất
dưới `/tmp/`, được xóa trước và sau mỗi lần biên dịch. Đường dẫn thực tế của
artifact thành công xuất hiện trong log.

Kết quả: bốn lượt break/skip trả exit 0 và có artifact; hai lượt eif trả exit 1,
không artifact, báo `E2001`. Mã lỗi mong đợi lần lượt là `E4004`, `E1004`.
Đây là evidence tái hiện lỗi, không phải báo cáo sửa lỗi hoặc đóng ISSUE.

Chưa chạy lại full suite hoặc target khác trong lần mở ISSUE này.
