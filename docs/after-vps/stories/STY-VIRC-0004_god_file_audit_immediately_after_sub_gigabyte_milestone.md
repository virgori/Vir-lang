---
id: "STY-VIRC-0004"
domain: "VIRC"
tier: "T1"
category: "architecture"
status: "CONCLUDED"
date: "2026-11-29"
title: "Chặn God File ngay sau kỷ lục Sub-Gigabyte: tách 4 god file thành 18 module (<= 705 dòng) và bất ngờ tăng tốc -O1 thêm 13 giây"
parent: null
children: []
vps_refs:
  - "VIRC-ISS-0128"
  - "VIRC-RPT-0127"
tags:
  - "god-file"
  - "modularization"
  - "clean-code"
  - "performance"
  - "ai-oversight"
---

# STY-VIRC-0004 — Chặn God File ngay sau kỷ lục Sub-Gigabyte: tách 4 god file thành 18 module (`<= 705` dòng) và tăng tốc `-O1` thêm `13.0 s`

## 1. Tóm tắt một dòng
Ngay sau khi `virc 2026.2.45` lập kỷ lục cắt `-83%` đỉnh RAM (`784 MiB`) và `12 ms` codegen, tác giả lập tức gõ còi chặn God File (*"có god file là chưa đạt nhé, t thấy có file gần 2000 line rồi"*). Cú tách 4 god file thành **18 module gọn (`<= 705` dòng/file)** không chỉ dọn sạch cấu trúc mà còn tạo cú twist cực đắt: **cắt nhỏ hàm đơn 1,800 dòng `lir_func_to_mc_arm64` làm self-build `-O0` nhanh thêm `4.5 s` và `-O1` nhanh thêm hẳn `13.0 s`!**

## 2. Cú gõ còi & Audit ban đầu
Lệnh kiểm toán kích thước `.vri` trong `compiler/src/` lập tức phơi bày 4 file lớn vượt ngưỡng gọn gàng (tổng top 8 file lên tới `10,483` dòng):
- `2,280` dòng — `compiler/src/lower/lir_to_mc/arm64.vri` (chứa hàm đơn khổng lồ ~1,800 dòng `lir_func_to_mc_arm64`)
- `2,250` dòng — `compiler/src/backend/mc_encoder_arm64.vri`
- `1,471` dòng — `compiler/src/ir/lir/lir_regalloc_color.vri`
- `1,111` dòng — `compiler/src/main/driver/pipeline/step_backend.vri`

## 3. Kết quả sau khi tách 4 god file → 18 module gọn (`<= 705` dòng/file)
- **`-O0` (`virc.vri`):** `37.37 s` → **`32.91 s`** (`-4.5 s`), đỉnh RAM giảm thêm xuống **`760.9 MiB`** (`0.743 GiB`).
- **`-O1` (`virc.vri`):** `80.76 s` → **`67.76 s`** (**nhanh hơn hẳn `13.0 s`!**), đỉnh RAM giảm thêm xuống **`782.1 MiB`** (`0.764 GiB`).
- **Xác minh bản chốt `2026.2.45` (`VIRC-RPT-0127` / `VIRC-ISS-0128 CLOSED`):**
  - 3-Stage Fixpoint `Stage-2 === Stage-3` khớp bit-exact cả raw SHA-256 (`915d0c01...f81213`) lẫn Mach-O `__TEXT,__text` (`cfc1523d...6025ca`).
  - `./bin/vir-lsp-test` **`121/121 PASS`**, Nhóm 1 **`64/64 PASS`**, Nhóm 3 **`118/118 PASS`** (`module_resolver` + `backend_convergence`), cùng toàn bộ các nhóm `4, 9, 13, 15, 27` pass sạch.

## 4. Bài học rút ra
- **Clean architecture và hiệu năng compiler không hề mâu thuẫn nhau:** các pass phân tích theo hàm (SSA, liveness, interference/regalloc) tăng chi phí siêu tuyến tính theo kích thước hàm — cắt nhỏ một hàm 1,800 dòng vừa cứu khả năng bảo trì vừa bớt luôn 13 giây thời gian biên dịch `-O1`!
- Giữ kỷ luật chống God File ngay giữa lúc AI đang ăn mừng benchmark là thứ phân biệt một codebase bền vững với một bản tối ưu chắp vá.
