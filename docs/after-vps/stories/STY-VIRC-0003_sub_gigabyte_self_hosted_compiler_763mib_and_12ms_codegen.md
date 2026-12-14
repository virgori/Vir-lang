---
id: "STY-VIRC-0003"
domain: "VIRC"
tier: "T0"
category: "performance-memory"
status: "CONCLUDED"
date: "2026-11-29"
title: "Đợt 3 phá mốc Sub-Gigabyte: đỉnh RAM tụt xuống 760.9 MiB (-83%) & codegen 12 ms (~604×) trên virc 2026.2.45"
parent: "STY-VIRC-0002"
children: []
vps_refs:
  - "VIRC-ISS-0128"
  - "VIRC-PLN-0107"
  - "VIRC-RPT-0127"
  - "VIR-SPC-0005"
tags:
  - "sub-gigabyte"
  - "arena"
  - "streaming"
  - "codegen"
  - "fixpoint"
  - "trilogy"
---

# STY-VIRC-0003 — Đợt 3 phá mốc Sub-Gigabyte: đỉnh RAM xuống `763 MiB` (`-83%`) & codegen `12 ms` (`~604×`) trên `virc 2026.2.45`

## 1. Tóm tắt một dòng
Tiếp nối đúng 7 chữ *"Vẫn còn có thể tối ưu thêm nữa"* ở cuối `STY-VIRC-0002`, đợt 3 (`VIRC-ISS-0128` / `VIRC-PLN-0107`, per-function arena streaming + TLSF `MCInst` compaction + pre-size `mc_inst_buf_new(cap = 64)`) kéo đỉnh RAM tự biên dịch `virc.vri` xuống sâu **dưới 800 MiB cho cả `-O0` lẫn `-O1`**, giảm **`-81.3%` đến `-83.0%`** (nhẹ hơn **5.3× đến gần 6×**) so với nền `2026.2.42`, và đẩy `test_mc_roundtrip` codegen xuống còn **`12 ms`** (từ `7.25 s` — nhanh hơn **~604×**).

## 2. Toàn cảnh 4 thế hệ trong đúng một ngày (`2026-11-29`, `macos-arm64`)

| Chỉ số (`compiler/generated/virc.vri`) | Nền `2026.2.42` | `ISS-0123` (`2026.2.43`) | `ISS-0124` (`2026.2.44`) | `ISS-0128` chốt (`2026.2.45`) | Tổng đột phá vs `2026.2.42` |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `-O0` Peak RAM | `3.99 GiB` | `2.12 GiB` | `1.33 GiB` | **`760.9 MiB`** (`0.743 GiB`) | **`-81.4%`** (**nhẹ hơn ~5.4×**) |
| `-O0` Wall Time | `120–126 s` *(60.2s baseline)* | `41.67 s` | `38.21 s` | **`32.91 s`** *(giảm thêm `-4.5 s` sau tách god file)* | **Nhanh hơn ~3.7×** |
| `-O1` Peak RAM | `4.51 GiB` | `2.33 GiB` | `1.54 GiB` | **`782.1 MiB`** (`0.764 GiB`) | **`-83.1%`** (**nhẹ hơn ~5.9×**) |
| `-O1` Wall Time | `166–184 s` *(124.8s baseline)* | `86.59 s` | `81.19 s` | **`67.76 s`** *(nhanh thêm hẳn `13.0 s` sau tách god file!)* | **Nhanh hơn ~2.5×** |
| `test_mc_roundtrip -O0` (`codegen`) | `7.25 s` (`7,251 ms`) | `179–204 ms` | `180 ms` | **`12–13 ms`** (`213.8 MiB` peak) | **Nhanh hơn ~558–604×** |

## 3. Xác minh & Đóng hồ sơ (`VIRC-ISS-0128 CLOSED`, `VIRC-RPT-0127`)
- **3-Stage Fixpoint bản chốt (`2026.2.45`, sau tách 4 god file thành 18 module `<= 705` dòng/file):** Khớp bit-exact cả raw SHA-256 (`915d0c01...f81213`) lẫn Mach-O `__TEXT,__text` (`cfc1523d...6025ca`).
- **Promote, LSP & Hồi quy:** `./bin/virc` (`2026.2.45`) và `./bin/vir-lsp` đã promote, codesign; `./bin/vir-lsp-test` **`121/121 PASS`**, `test_arena_and_codegen_perf.sh` `codegen = 12 ms`, `./run_tests.sh` vượt qua đủ 7 nhóm (`1: 64/64`, `3: 118/118`, `4, 9, 13, 15, 27`) → chốt **`VIRC-RPT-0127`** và đóng **`VIRC-ISS-0128 (CLOSED)`**.
- **Câu chuyện song hành:** Việc tách 4 god file (xem [STY-VIRC-0004](STY-VIRC-0004_god_file_audit_immediately_after_sub_gigabyte_milestone.md)) cắt nhỏ hàm đơn 1,800 dòng `lir_func_to_mc_arm64` đã cộng hưởng trực tiếp làm `-O0` nhanh thêm `4.5 s` và `-O1` nhanh thêm `13.0 s`!

## 4. Ý nghĩa lịch sử
Bộ ba `STY-VIRC-0001` → `STY-VIRC-0002` → `STY-VIRC-0003` (`VIRC-ISS-0123` → `0124` → `0128`) là minh chứng rõ nét nhất cho triết lý quản trị bộ nhớ của Vir (`VIR-SPC-0005` — lexical arena) khi được thực thi triệt để trong chính trình biên dịch self-hosted: từ `4.51 GiB` xuống `784 MiB` mà **không dùng `free` thủ công chắp vá**, vẫn giữ fixpoint bit-exact 3 giai đoạn.
