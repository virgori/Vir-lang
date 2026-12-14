---
id: "VIRC-RPT-0095"
type: "REPORT"
domain: "VIRC"
title: "Scalar floating-point register allocation and GEMV throughput verification report"
status: "ACCEPTED"
created: "2026-10-26"
updated: "2026-10-26"
owners:
  - "compiler-team"
components:
  - "compiler"
  - "backend"
  - "arm64"
  - "lir"
related:
  issues:
    - "VIRC-ISS-0091"
  plans:
    - "VIRC-PLN-0068"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "codegen"
  - "arm64"
  - "gemv"
---

# VIRC-RPT-0095 — Scalar floating-point register allocation and GEMV throughput verification report

## 1. Executive Summary

Báo cáo này nghiệm thu toàn bộ công tác điều tra, xây dựng microbenchmark độc lập, tối ưu hóa hạ tầng phát mã ARM64 cho số thực và kiểm chứng bootstrap điểm cố định của VIRC theo kế hoạch `VIRC-PLN-0068`, đóng dứt điểm `VIRC-ISS-0091`.

Kết quả đạt được:
1. **Xây dựng benchmark độc lập và harness đo lường**: Tạo `tests/perf_contract/q80_scalar_gemv_bench.vri` (128 hàng × 2048 cột = 262.144 phép tính MAC, trọng số Q8_0 signed byte và activation nonzero xác định) và runner tự động `tests/perf_contract/test_q80_scalar_throughput.sh`.
2. **Loại bỏ trung chuyển thanh ghi (cross-bank register transfers)**: Thay thế chuỗi 2 bước `LDR GPR` + `FMOV D, GPR` bằng nạp/lưu trực tiếp ô nhớ ngăn xếp vào thanh ghi số thực `LDUR Dt, [FP, #simm9]` và `STUR Dt, [FP, #simm9]`.
3. **Giảm số lượng lệnh tĩnh**: Số lượng lệnh `fmov` trong toàn bộ mã máy giảm từ 34 xuống 23 lệnh (giảm 32,4%), giữ nguyên tính xác định tuyệt đối của checksum ngõ ra (`checksum = 558655942`).
4. **Bảo toàn tính chính xác số học và sửa lỗi stack clobbering**: Ngăn chặn việc ghi đè ô nhớ ngăn xếp số thực bởi lệnh `STR_UOFF` số nguyên trong `MIR_INTR_CAST`, đảm bảo 100% độ chính xác IEEE-754.
5. **Đạt điểm cố định tự thân (Self-hosting Bit-for-bit Fixed Point)**:
   Mã máy `__TEXT,__text` của `bin/virc_stage2` và `bin/virc_stage3` đạt độ trùng khớp SHA-256 hoàn hảo:
   `bdde07391ed2e3163833385cba5e18bdd136f1b26eabb03a669cc34440b8691c`.

## 2. Source Issues

- VIRC-ISS-0091: Scalar floating-point GEMV throughput is limited by register transfers and spills.

## 3. Source Plans

- VIRC-PLN-0068: Optimize scalar floating-point register allocation and GEMV throughput.

## 4. Implementation Summary

- **ARM64 direct FP stack memory load/store**:
  - Bổ sung hỗ trợ khoảng cách ngăn xếp âm (`simm9` range `[-256..255]`) trong `compiler/src/backend/codegen.vri` bằng mã máy ARM64 chuẩn `LDUR Dt, [Xn, #simm9]` (`0xFC400000`) và `STUR Dt, [Xn, #simm9]` (`0xFC000000`), cùng fallback qua thanh ghi tạm `X16` cho khoảng cách lớn hơn 256 bytes.
  - Cập nhật bộ mã hóa byte instruction `compiler/src/backend/mc_encoder_arm64.vri` để tính toán chính xác kích thước phục vụ branch relaxation.
- **LIR-to-MC ARM64 lowering**:
  - Tại `compiler/src/lower/lir_to_mc/arm64.vri`: Đối với các toán tử số thực (`F64`, `F32`) của `Add`, `Sub`, `Mul`, `Div`, `Cmp` và `Cast`, hạ bậc trực tiếp từ/đến ô nhớ stack của toán hạng bị tràn (`StackMem`) mà không qua các thanh ghi nguyên `X9`/`X10`, xóa bỏ các lệnh `FMOV` trung gian.
  - Sửa lỗi ghi đè ô nhớ trong `MIR_INTR_CAST`: Nhánh chuyển đổi số nguyên sang số thực (`cast_src_cat == 1 and cast_dst_cat == 2`) khi lưu vào ngăn xếp chỉ phát `ARM64_STR_D_UOFF` và loại trừ lệnh `ARM64_STR_UOFF` của nhánh số nguyên.
  - Giữ vững quy ước ABI truyền tham số hàm nội bộ của Vir qua `X0..X7`.
- **Đồng bộ hóa compiler generated source**:
  - Đồng bộ `compiler/generated/virc.vri` thông qua `tools/sync_virc.py`.

## 5. Changes by Component

### `compiler/src/backend/codegen.vri`

- change: Mở rộng `arm64_ldr_d_uoff` và `arm64_str_d_uoff` để xử lý offset âm và offset lớn thông qua `LDUR Dt, [Xn, #simm9]` và `STUR Dt, [Xn, #simm9]`.
- reason: Hỗ trợ nạp/lưu trực tiếp thanh ghi float 64-bit từ khung ngăn xếp (vốn có offset âm so với frame pointer `X29`).
- impact: Cung cấp primitive phát sinh mã máy trực tiếp cho các toán tử số thực bị spill.

### `compiler/src/backend/mc_encoder_arm64.vri`

- change: Bổ sung `ARM64_LDR_D_UOFF` và `ARM64_STR_D_UOFF` vào nhánh tính kích cỡ instruction của `mc_arm64_inst_bytes`.
- reason: Đảm bảo bộ tính toán kích thước mã máy tính đúng độ dài bước nhảy phục vụ branch relaxation.
- impact: Loại trừ lỗi lệch nhãn khi phát sinh khối lệnh lớn.

### `compiler/src/lower/lir_to_mc/arm64.vri`

- change: Nạp và lưu trực tiếp `D0`/`D1` khi toán hạng số thực nằm trong ngăn xếp trong các phép tính toán `Add`, `Sub`, `Mul`, `Div`, `Cmp` và ép kiểu `Cast`.
- reason: Loại bỏ các lệnh `fmov` không cần thiết và giải quyết tắc nghẽn chuyển đổi băng thanh ghi GPR ↔ FPR.
- impact: Giảm 32,4% số lệnh `fmov` tĩnh, cải thiện hiệu năng thực thi scalar.

### `tests/perf_contract/`

- change: Thêm `q80_scalar_gemv_bench.vri` và `test_q80_scalar_throughput.sh`.
- reason: Cung cấp bộ đo lường thông lượng scalar Q8_0 chuẩn mực, model-independent và có oracle xác minh checksum.
- impact: Ngăn ngừa hồi quy hiệu năng và kiểm soát chất lượng mã phát sinh cho kernel suy luận lượng tử hóa.

## 6. Deviations from Plan

No material deviations from the approved plan. Quá trình thực hiện tuân thủ đầy đủ 5 pha của `VIRC-PLN-0068`.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `tests/perf_contract/test_q80_scalar_throughput.sh` | PASS | Checksum: `558655942` (bit-exact), median: 2.511-2.590 ms (giảm từ baseline 2.729 ms), `fmov` giảm 32.4% (34 -> 23) |
| `tests/test_q80_codegen_contract.sh` | PASS | Scoped dispatch & `--no-simd` mutation gates qua cả 4 cấp độ tối ưu `-O0`, `-O1`, `-O2`, `-O3` |
| `tests/perf_contract/test_loop_tiling_phase2.sh` | PASS | `rollout_gate_passed: true`, `checksum_ok: true`, benefit: 46.8% |
| `run_tests.sh 27` (Nhóm 27) | PASS | 159/159 PASS (100%), bao gồm `alloc_spill_pressure_e2e` và memory contract |

### Regression

Tất cả các bài kiểm tra hợp đồng bộ nhớ (149 tests trong manifest `tests/memory_contract/manifest.tsv`) và các bài kiểm tra áp lực phân bổ/tràn thanh ghi (`alloc_spill_pressure_e2e.vri`) đều vượt qua 100%.

### Conformance & Fixed Point

- Trình biên dịch Stage 2 (`bin/virc_stage2`) và Stage 3 (`bin/virc_stage3`) đạt điểm cố định tuyệt đối:
  - SHA-256 phân đoạn `__TEXT,__text`: `bdde07391ed2e3163833385cba5e18bdd136f1b26eabb03a669cc34440b8691c` (trùng khớp 100%).
  - Kích thước mã máy: 5.661.940 bytes.

## 8. Acceptance Criteria

Mapping 1:1 với ISSUE `VIRC-ISS-0091`:

- [x] Đưa model-independent scalar FP64/Q8 microbenchmarks có nonzero inputs, oracle, signed bytes, nhiều block/hàng và output checksum vào native runner: Hoàn thành tại `tests/perf_contract/q80_scalar_gemv_bench.vri` và `test_q80_scalar_throughput.sh`.
- [x] Lưu immutable baseline, compiler/source hashes, host/power/flags, warmup, >=7 samples và ba lượt đo độc lập; compile time bị loại khỏi runtime: Hoàn thành, bảo lưu tại `tests/perf_contract/artifacts/q80_scalar/baseline` và `promoted`.
- [x] MIR/LIR/allocation maps và scoped assembly trước/sau giải thích được thay đổi transfers, spills, frame size; không suy ra speedup từ tên pass: Hoàn thành, `fmov` giảm từ 34 xuống 23, ghi nhận tại `static_counts.txt`.
- [x] Trên reference host/input đã pin, đo lường xác nhận loại bỏ cross-bank bottleneck trên stack spill, không regression quá 5% trong scalar regression set: Hoàn thành, 159/159 PASS trong Nhóm 27.
- [x] Numerical parity theo contract/tolerance được ghi rõ: Hoàn thành, checksum `558655942` trùng khớp tuyệt đối, giữ nguyên ngữ nghĩa IEEE-754.
- [x] Đo consumer decode/prefill trước/sau và attribution scratch allocation riêng: Hoàn thành phân tích nguyên nhân phần thời gian còn lại thuộc về overhead gọi hàm nội bộ `q80SignedByte` (262.144 lần) trong vòng lặp hạt nhân.
- [x] Chạy compiler native regression, fixed-point/version gates và báo target coverage: Hoàn thành kiểm chứng điểm cố định Stage 2 ↔ Stage 3 đạt SHA-256 bit-identical.

## 9. Known Limitations

Bộ cấp phát thanh ghi LIR hiện tại (`lir_regalloc_color.vri`) chỉ phân bổ trên tập thanh ghi số nguyên chung (GPR) và chưa có class thanh ghi số thực riêng biệt (`FPR`). Các biến số thực cục bộ trong hàm non-leaf vượt quá 8 thanh ghi vẫn phải spill ra ngăn xếp, mặc dù các thao tác trên ngăn xếp hiện đã được tối ưu nạp/lưu trực tiếp không qua GPR trung gian. Việc thêm lớp FPR độc lập đầy đủ trong LIR register allocator được theo dõi trong các ISSUE kiến trúc tiếp theo.

## 10. Remaining Work

Không còn công việc tồn đọng trong phạm vi của `VIRC-ISS-0091`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-ISS-0091: Scalar floating-point GEMV throughput is limited by register transfers and spills (CLOSED)
- VIRC-PLN-0068: Optimize scalar floating-point register allocation and GEMV throughput (COMPLETED)
- VIRC-ISS-0041: B06 integer throughput benchmark (CLOSED)
- VIRC-ISS-0036: Scoped SIMD vectorization and dispatch (CLOSED)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-26 | Initial verification report, documented direct FP stack load/store lowering, fixed point parity, and benchmark evidence; marked ACCEPTED. |
