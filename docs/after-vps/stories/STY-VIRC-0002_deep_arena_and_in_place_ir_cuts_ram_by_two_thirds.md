---
id: "STY-VIRC-0002"
domain: "VIRC"
tier: "T0"
category: "performance-memory"
status: "CONCLUDED"
date: "2026-11-29"
title: "Đợt 2 siết sâu Arena & In-Place IR: cắt tổng cộng -66.7% đỉnh RAM tự biên dịch (virc 2026.2.44)"
parent: "STY-VIRC-0001"
children:
  - "STY-VIRC-0003"
vps_refs:
  - "VIRC-ISS-0124"
  - "VIRC-PLN-0106"
  - "VIRC-RPT-0126"
  - "VIR-SPC-0005"
tags:
  - "arena"
  - "memory-leak"
  - "in-place-ir"
  - "ssa"
  - "regalloc"
  - "fixpoint"
---

# STY-VIRC-0002 — Đợt 2 siết sâu Arena & In-Place IR: cắt tổng cộng `-66.7%` đỉnh RAM tự biên dịch (`virc 2026.2.44`)

## 1. Tóm tắt một dòng
Không dừng lại sau cú cắt nửa RAM ở `STY-VIRC-0001` (`4.51 GiB → 2.33 GiB`), câu chốt *"Tuy nhiên đỉnh RAM vẫn còn khá lớn, chứng tỏ còn nhiều vòng chưa có arena block"* mở ra `VIRC-ISS-0124` — kéo đỉnh RAM tự biên dịch `virc.vri` (`5.34 MB`, `966k` token, `3,462` hàm) xuống còn **`1.33 GiB` (`-O0`) / `1.54 GiB` (`-O1`)**, giảm tổng cộng **~2/3 RAM** so với `2026.2.42`, kèm 3-Stage Fixpoint khớp bit-exact.

## 2. Cú hích tiếp diễn từ `STY-VIRC-0001`
Ngay khi `VIRC-ISS-0123` (`2026.2.43`) cắt gần nửa RAM và tăng tốc codegen ~40×, tác giả vẫn không chấp nhận mốc `2.12–2.33 GiB` và đẩy tiếp câu lệnh:
> *"Tuy nhiên đỉnh RAM vẫn còn khá lớn, chứng tỏ còn nhiều vòng chưa có arena block."*

## 3. Các đòn vá kiến trúc chính (`VIRC-ISS-0124` / `VIRC-PLN-0106`, `41 files changed +992 -809`)
1. **MIR SSA sửa tại chỗ + `arena:` (`mir.vri`, `mir_ssa.vri`):** Loại bỏ nhân bản ~1.5 triệu `MirInstr` / `MirPhi` / `MirBlock`; chuyển toàn bộ bảng tạm SSA (`vreg_defs`, `def_blocks`, `has_phi`, `worklist`, `stacks`, `pushed`) sang `avec_*` trong `arena: ... end` (không cần `vec_free_rt` thủ công). Tăng trưởng RSS của `MIR CFG+SSA` giảm từ `+328 MB` → **`+131 MB`**.
2. **LIR RegAlloc sửa tại chỗ + Intern Operand (`lir.vri`, `lir_regalloc_color.vri`, `mc.vri`):** Xóa nhân bản ~1.4 triệu `LirInstr` khi gán thanh ghi, cache các operand stack/mem/imm/label lặp lại. Tăng trưởng RSS của RegAlloc giảm từ `+160 MB` → **`~0 MB`**.
3. **Frontend `arena:`, cập nhật `SourceSpan` tại chỗ & $O(1)$ Identifier Interning (`source_manager.vri`, `lexer/*`, `step_frontend.vri`):** Bọc `tokenize + parse_program` trong `arena: ... end` để thu hồi ~966k `Token` tạm, đổi `ident_intern_span` sang bảng băm FNV-1a $O(1)$ không cấp phát khi hit. RSS sau parse giảm từ `649 MB` → **`493.6 MB`**.
4. **Phủ kín `arena:` / `avec_*` toàn tầng Semantic (`Pass 2, 3, 5, 6, 7, 8, 9`):** Bỏ `vec_copy_rt` bảng hằng mỗi hàm ở Pass 9 (từ `+46.6 MB` → **`+0.9 MB`**), chuyển toàn bộ bảng tạm Pass 8 Borrow vào per-function `arena:` (`+48.5 MB` tiết kiệm). Tổng tăng trưởng Semantic giảm từ `+214 MB` → **`+88.3 MB`**.
5. **Gộp vòng lặp `MIR -> LIR -> giải phóng MIR -> RegAlloc` theo từng hàm (`pipeline.vri`, `lir_lower.vri`, `arm64.vri`):** Không để MIR và LIR tồn tại song song trên toàn bộ `3,462` hàm; tăng trưởng RSS gộp `MIR->LIR + RegAlloc` rơi thẳng từ `+347 MB` xuống chỉ còn **`+39.5 MB`**.

## 4. Bảng tiến độ 3 thế hệ (`macos-arm64`, `compiler/generated/virc.vri`)

| Chỉ số | Trước `ISS-0123` (`2026.2.42`) | Sau `ISS-0123` (`2026.2.43`) | Sau `ISS-0124` (`2026.2.44`) | Tổng thay đổi vs `2026.2.42` |
| :--- | ---: | ---: | ---: | ---: |
| `-O0` Peak RAM | `3.99 GiB` | `2.12 GiB` | **`1.33 GiB`** (`1,425,786,248 B`) | **`-66.7%`** |
| `-O0` Wall Time | `60.20 s` *(120–126s trước tối ưu)* | `41.67 s` | **`38.21 s`** | **`-36.5%`** |
| `-O1` Peak RAM | `4.51 GiB` | `2.33 GiB` | **`1.54 GiB`** (`1,649,706,520 B`) | **`-65.9%`** |
| `-O1` Wall Time | `124.75 s` *(166–184s trước tối ưu)* | `86.59 s` | **`81.19 s`** | **`-34.9%`** |
| `test_mc_roundtrip -O0` | `7.25 s` codegen / `12.18 s` | `204 ms` / `5.12 s` | **`180 ms` / `4.54 s`** (`350 MiB` peak) | **~40× codegen** |

### Thác nước RSS theo từng pha (`-O0`, `2026.2.43` → `2026.2.44`)
- `Preprocess`: `247 MB` → **`22.6 MB`** (`-224.4 MB`)
- `Lex (966k tokens)`: `497 MB` → **`273.0 MB`** (`-224.0 MB`)
- `Parse (AST)`: `649 MB` → **`493.6 MB`** (`-155.4 MB`)
- `Semantic Passes 1–9`: `863 MB` → **`581.9 MB`** (`-281.1 MB`)
- `AST -> MIR`: `1,261 MB` → **`891.4 MB`** (`-369.6 MB`)
- `MIR CFG + SSA`: `1,589 MB` → **`1,022.1 MB`** (`-566.9 MB`)
- `MIR -> LIR + RegAlloc (3,462 funcs)`: `1,936 MB` → **`1,061.6 MB`** (`-874.4 MB`)
- `LIR -> MC + Encode + Link`: `2,148 MB` → **`1,251.9 MB`** (`-896.1 MB`)

## 5. Xác minh & Đóng hồ sơ (`VIRC-RPT-0126` — `ACCEPTED`)
- **3-Stage Fixpoint (`2026.2.43 → S1 → S2 === S3`):** Khớp bit-exact cả raw SHA-256 (`26f7085d...`) lẫn Mach-O `__TEXT,__text` SHA-256 (`7f22f55b...`).
- **LSP & Gates:** `./bin/vir-lsp-test` **`121/121 PASS`**, `test_no_raw_struct_offsets.sh` **`0/332`**, `test_arena_and_codegen_perf.sh` **PASS**, `./run_tests.sh` 7 nhóm (`1, 3, 4, 9, 13, 15, 27`) 0 regression, `./paper validate` `0 errors / 676 production papers`.
- **Trạng thái hồ sơ:** `VIRC-ISS-0124 (CLOSED)` · `VIRC-PLN-0106 (COMPLETED)` · `VIRC-RPT-0126 (ACCEPTED)`.

## 6. Diễn biến tiếp theo (`CONCLUDED` → nối tiếp sang `STY-VIRC-0003`)
Vừa đóng xong `VIRC-ISS-0124` với mức giảm `-66.7%` RAM, tác giả lập tức gõ tiếp đúng 7 chữ kích hoạt đợt 3:
> *"Vẫn còn có thể tối ưu thêm nữa"*

→ Xem tiếp tại [STY-VIRC-0003](STY-VIRC-0003_sub_gigabyte_self_hosted_compiler_763mib_and_12ms_codegen.md) (`VIRC-ISS-0128` / `VIRC-PLN-0107`, phá mốc Sub-Gigabyte xuống `763 MiB` và `12 ms` codegen).
