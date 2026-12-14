---
id: "STY-STLB-0001"
domain: "STLB"
tier: "T2"
category: "api-discipline"
status: "ONGOING"
date: "2026-11-29"
title: "Soi diff ai_prompt.vri bắt quả tang import mem_zero, lộ nợ snake_case trong stdlib copy"
parent: null
children: []
vps_refs:
  - "VIR-SPC-0020"
tags:
  - "naming"
  - "camelCase"
  - "stdlib"
  - "ai-oversight"
---

# STY-STLB-0001 — Soi diff `ai_prompt.vri` bắt quả tang `import mem_zero`, lộ nợ `snake_case` trong stdlib `copy`

## 1. Tóm tắt một dòng
Trong lúc review diff sửa `libiching/presentation/ai_prompt.vri`, tác giả bắt quả tang AI tự chèn `+ import mem_zero from copy` vi phạm luật `camelCase` (`VIR-SPC-0020`) — từ đó soi ngược ra nguyên nhân gốc nằm ngay tại `stdlib/vir/mem/copy.vri`.

## 2. Diễn biến
- Trên diff của `libiching/presentation/ai_prompt.vri`, ngay dưới `include jsonText` (chuẩn `camelCase`), AI thêm dòng `+ import mem_zero from copy`.
- Tác giả chặn ngay lập tức: *"nhưng m đang dùng API dạng snake_case là sai rồi."*
- Kiểm tra ngược vào `stdlib/vir/mem/copy.vri` trong `Vir-3.0` xác nhận toàn bộ export hiện tại của module `copy` (`mem_copy`, `mem_set`, `mem_zero`, `mem_move`, `mem_cmp`, `mem_eq` và các bản `_scalar`) vẫn đang là tên legacy `snake_case`, chưa được chuẩn hóa theo `VIR-SPC-0020`.

## 3. Bài học rút ra
- Khi một module stdlib còn giữ export legacy `snake_case`, AI sẽ tự động lan truyền tên cũ sang các ứng dụng mới mà không tự cảnh báo nợ chuẩn API trừ khi tác giả soi diff trực tiếp.
- Luật `VIR-SPC-0020` đòi hỏi khi đụng nợ legacy ở stdlib thì phải ghi nhận/mở `STLB-ISS` xử lý tận gốc thay vì lẳng lặng kéo `snake_case` vào code mới.
