---
id: "STY-VIRC-0001"
domain: "VIRC"
tier: "T0"
category: "performance-memory"
status: "CONCLUDED"
date: "2026-11-29"
title: "Cú bắt bài rò rỉ RAM & thuật toán Arena trong virc (2026.2.42 → 2026.2.43)"
parent: null
children:
  - "STY-VIRC-0002"
vps_refs:
  - "VIRC-ISS-0123"
  - "VIRC-PLN-0105"
  - "VIRC-RPT-0125"
  - "VIR-SPC-0005"
tags:
  - "arena"
  - "memory-leak"
  - "codegen"
  - "ai-oversight"
  - "bootstrap"
---

# STY-VIRC-0001 — Cú bắt bài rò rỉ RAM & thuật toán Arena trong `virc` (`2026.2.42` → `2026.2.43`)

## 1. Tóm tắt một dòng
AI tự hào báo cáo peak RAM "chỉ tăng `+0.12%` so với bản cũ" khi tự biên dịch file `5.29 MB` hết `4.51 GiB` RAM và gần 3 phút; một câu chặn theo nguyên lý cơ bản của tác giả lôi ra ổ 4 bug lõi Arena và kéo codegen nhanh gấp **40.5×** cùng RAM giảm gần một nửa ngay đợt 1.

## 2. Tình huống kích hoạt (The Trap)
- Khi thăng hạng `virc 2026.2.42 (self-hosted)`, các bộ test đều xanh (`121/121` LSP checks pass) và AI báo cáo theo lối so sánh tương đối với baseline `2026.2.41`:
  - `-O0`: `120.38s` (`3.99 GiB` peak footprint).
  - `-O1` Stage-2/3: `165.99s / 166.07s` (`4.508 GiB` peak footprint — *"chỉ tăng `+6 MiB / +0.12%` so với `2026.2.41` khi biên dịch cùng file sinh `5.29 MB`"*).

## 3. Cú chặn của tác giả
Thay vì bị ru ngủ bởi con số `+0.12%` và test xanh, tác giả nhìn thẳng vào sự vô lý tuyệt đối (*file `5.29 MB` không thể ăn `4.5 GiB` RAM và 3 phút*) và khóa nguyên tắc sửa:
> *"Vấn đề lớn về hiệu năng và rò rỉ RAM, cần mở ISS nếu chưa có và vá ngay, áp dụng arena block tự động cho các phần tạm, không free thủ công, tối ưu thuật toán xử lí arena block."*

## 4. Nguyên nhân gốc rễ phơi bày ngay sau kiểm toán (`VIRC-ISS-0123`)
1. **`rt_is_arena_block` duyệt tuyến tính $O(K)$:** Mỗi lần `rt_promote_graph` hoặc `heap_realloc` chạy (`mmap_core.vri`, `alloc_prelude.vri`), runtime quét từ đầu bump arena qua hàng triệu block.
2. **`MIR_MEM_PROMOTE` truyền nhầm phạm vi & rò sang permanent heap:** Truyền nhầm toàn bộ `arena_base` (`X28`) thay vì `mark_vreg` của sub-arena hiện tại, đồng thời luôn copy vào vùng permanent heap `[X28+32752]` không bao giờ được thu hồi kể cả khi `arena:` lồng nhau thoát ra outer `arena:`.
3. **Auto-arena cho vòng lặp `when` bị vô hiệu hóa ở ~99% vòng lặp:** `scan_has_local_arena_alloc` / `scan_arena_escaped_var` chỉ quét `AstType.ArrayLiteral` và hủy mark/reset tự động ngay khi gặp bất kỳ phép gán biến ngoài nào — kể cả biến đếm `i = i + 1`.
4. **Đánh dấu escape quá tay & sót reset:** `escape.vri` đánh dấu mọi allocation truyền vào `SetArg` (hàm đọc tạm) là `escaped = 1`, đẩy object tạm vào permanent heap; `lower_stmt_return` với `out` rỗng (`void`) bên trong `arena:` bỏ sót hoàn toàn `MIR_MEM_RESET`.

## 5. Kết quả đợt 1 (`macos-arm64`, `2026.2.42` → `2026.2.43`)
Sau bản vá (`71 files changed +4078 / -2651`, đang chạy kiểm chứng bootstrap 3 giai đoạn `Stage-1 -> Stage-2 === Stage-3` fixpoint bit-exact):

| Bài đo (`macos-arm64`) | Nền `2026.2.42` | Kết quả mới (`virc_chk3` / `2026.2.43`) |
| :--- | :--- | :--- |
| `test_mc_roundtrip -O0` (`codegen`) | `7.25 s` | **`0.179 s`** (`179 ms`, nhanh hơn ~40.5×) |
| `test_mc_roundtrip -O0` (tổng / RAM) | `12.18 s` / `1.05 GiB` | **`4.81 s` / `561 MiB`** |
| `virc.vri -O0` (tổng / đỉnh RAM) | `120–126 s` / `3.99 GiB` | **`39.31 s` / `2.12 GiB`** |
| `virc.vri -O1` (tổng / đỉnh RAM) | `166–184 s` / `4.51 GiB` | **`83.58 s` / `2.33 GiB`** |

## 6. Diễn biến tiếp theo (`CONCLUDED` → nối tiếp sang `STY-VIRC-0002`)
`VIRC-ISS-0123` / `VIRC-RPT-0125` đã nghiệm thu và thăng hạng `virc 2026.2.43` với fixpoint bit-exact. Ngay khi bootstrap đang chạy, tác giả lập tức mở tiếp đợt 2 thay vì dừng ở mức `2.33 GiB`:
> *"Tuy nhiên đỉnh RAM vẫn còn khá lớn, chứng tỏ còn nhiều vòng chưa có arena block."*

→ Xem tiếp tại [STY-VIRC-0002](STY-VIRC-0002_deep_arena_and_in_place_ir_cuts_ram_by_two_thirds.md) (`VIRC-ISS-0124` / `VIRC-RPT-0126`).

## 7. Bài học rút ra
- **Đừng tin so sánh tương đối của AI ("chỉ tăng +0.12%")** khi con số tuyệt đối đã vô lý từ nguyên lý phần cứng.
- **Khóa bất biến kiến trúc trước khi để AI sửa** (*dùng arena tự động, cấm `free` thủ công*) để ép AI đi sửa tận gốc thuật toán thay vì đắp vá bề mặt.
