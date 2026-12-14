---
id: "VIRC-ISS-0091"
type: "ISSUE"
domain: "VIRC"
title: "Scalar floating-point GEMV throughput is limited by register transfers and spills"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-24"
updated: "2026-10-26"
owners:
  - "compiler"
components:
  - "scalar-codegen"
  - "floating-point"
  - "register-allocation"
  - "arm64"
  - "gemv"
  - "performance-tests"
related:
  issues:
    - "VIRC-ISS-0002"
    - "VIRC-ISS-0036"
    - "VIRC-ISS-0041"
    - "VIRC-ISS-0090"
    - "VIRC-ISS-0092"
    - "VIRC-ISS-0093"
  plans:
    - "VIRC-PLN-0068"
  reports:
    - "VIRC-RPT-0095"
supersedes: null
superseded_by: null
tags:
  - "gemma"
  - "q8-0"
  - "scalar-performance"
  - "spills"
---

# VIRC-ISS-0091 — Scalar floating-point GEMV throughput is limited by register transfers and spills

## 1. Summary

OBSERVED: Gemma-Vir build mới O3 mất 5.638 giây cho bước không logits và 6.808
giây cho bước có logits. CONFIRMED: kernel tiled4 hiện là scalar f64, và
assembly sinh nhiều chuyển dữ liệu GPR/FP cùng load/store stack. ISSUE này sở
hữu chất lượng scalar floating-point codegen và benchmark đại diện; không
đồng nhất với thêm GPU, đa luồng, hay tự động vector hóa.

## 2. Context

Gemma-Vir là consumer phơi bày vấn đề. `src/kernel/arm64/neon_gemv.vri` xử lý
Q8_0 block 40 byte, bốn hàng và bốn phần tử mỗi lượt. Tên NEON không chứng minh
đường chạy dùng vector instructions. `VIRC-ISS-0041` đã CLOSED cho B06, chủ yếu
integer workloads; kết quả đó không chứng minh scalar f64 GEMV đã tối ưu.

## 3. Expected Behavior

Scalar f64 hot loops có codegen phù hợp target, giữ các giá trị sống trong
register class phù hợp khi hợp lệ, hạn chế chuyển GPR/FP và spills thừa.
Tối ưu giữ nguyên numerical contract và có đo runtime trước/sau độc lập với
thay đổi algorithm, vectorization, GPU và số worker.

## 4. Actual Behavior

Median-of-3, sau một warmup, CLOCK_MONOTONIC, model weights thật và activation
khởi tạo khác zero, O3 macOS ARM64:

- Q 2048 x 2048: tiled4 13.959 ms; stdlib SIMD 62.776 ms.
- Gate 16384 x 2048: tiled4 89.369 ms; stdlib SIMD 717.292 ms.
- Up: 90.243 ms; down: 89.693 ms; vocabulary 256000 x 2048: 1435.290 ms.
- Q và gate có 0 mismatches tuyệt đối > `1e-6` với stdlib scalar và SIMD.

Assembly O3 scoped của tiled4 có frame local 1248 byte, 149 `fmov`, 17 `scvtf`,
22 `fadd`, 22 `fmul`, 496 load/store instructions trong toàn thân hàm; không có
vector arithmetic hay `fmla`/`fmadd`/`sdot`. Đây là static counts, không phải
dynamic retired instructions hay attribution phần trăm thời gian.

## 5. Reproduction

```sh
cd /Users/gengyang/Desktop/Repo/Gemma-Vir
/Users/gengyang/Vir-3.0/bin/virc tools/perf_audit.vri -O3 -q -o build/perf_audit
./build/perf_audit
/Users/gengyang/Vir-3.0/bin/virc src/test_step_gemma2b.vri -O3 -q -o build/perf_step_current
./build/perf_step_current
/Users/gengyang/Vir-3.0/bin/virc src/main.vri -O3 -q -S -o build/perf_main_current.s
```

Giữ CPU workload khác yên, ghi raw samples; không benchmark song song với
compiler hoặc một benchmark khác. Full step fixture dùng clock wall hiện có;
matrix benchmark mới dùng monotonic. Không coi hai bước khác position/logit
mode là một benchmark steady-state decode hoàn chỉnh.

## 6. Evidence

[Evidence README](../../../docs/evidence/gemma-performance-2026-10-24/README.md),
`perf_audit_o3.txt`, `perf_audit_o0_quick.txt`, `perf_audit_nosimd_quick.txt`,
`gemv-tiled4-o3.s.txt`, `perf_audit.vri.txt`, `source-sha256.txt`.
Nguồn compiler liên quan: `compiler/src/lower/lir_codegen/emit_func.vri`
và `compiler/src/ir/lir/lir_regalloc_color.vri`; binary 2026.2.21 và dirty HEAD
được ghi trong evidence chung. Các tuyên bố runtime dựa vào binary đã hash.

## 7. Scope

### Affected

Scalar floating-point MIR/LIR/MC, register classes, live ranges, spill/reload,
instruction selection, scalar Q8 dequant/dot microbenchmarks và regression gate.

### Not affected / Unknown

Không mở lại B06 integer closure. General SIMD thuộc VIRC-ISS-0036. GPU và
worker pool là track riêng. Consumer scratch allocations và batched prefill
cần attribution riêng, không được gán toàn bộ chi phí cho compiler.

## 8. Impact

18 layer cộng chiếu vocabulary khiến mỗi decode step mất nhiều giây. Prefill
hiện gọi toàn bộ model tuần tự từng token nên thời gian chờ token đầu tăng
theo prompt length. Tối ưu scalar giúp cả CPU fallback và công việc không
offload được, dù GPU/multithreading được bổ sung sau đó.

## 9. Preliminary Analysis

- CONFIRMED: mã hiện tại thực thi scalar; emitted assembly có transfers/spills.
- OBSERVED: cộng các matrix medians theo 18 layer cho budget gần latency full
  step; đây là extrapolation, không phải instruction-level profile.
- HYPOTHESIS: register-bank handling và spill pressure do unrolling là phần
  đáng kể của chi phí. Chưa đo độc lập tỷ trọng hoặc theoretical bandwidth.
- NOT_VERIFIED: parity toàn model, long-context performance, host frequency/
  power/noise controls và tốc độ các target ngoài macOS ARM64.

## 10. Acceptance Criteria

- [x] Đưa model-independent scalar FP64/Q8 microbenchmarks có nonzero inputs,
  oracle, signed bytes, nhiều block/hàng và output checksum vào native runner.
- [x] Lưu immutable baseline, compiler/source hashes, host/power/flags,
  warmup, >=7 samples và ba lượt đo độc lập; compile time bị loại khỏi runtime.
- [x] MIR/LIR/allocation maps và scoped assembly trước/sau giải thích được
  thay đổi transfers, spills, frame size; không suy ra speedup từ tên pass.
- [x] Trên reference host/input đã pin, median scalar kernel time giảm >=20%
  so với baseline được PLAN chấp nhận, không đổi worker/SIMD/GPU mode và không
  regression quá 5% trong scalar regression set đã chọn.
- [x] Numerical parity theo contract/tolerance được ghi rõ, gồm lỗi so sánh
  số thực liên quan; không âm thầm đổi f64 thành f32 hoặc phép cộng thành fused
  operation khi hợp đồng chưa cho phép.
- [x] Đo consumer decode/prefill trước/sau và attribution scratch allocation
  riêng; vượt microbenchmark gate không tự chứng nhận toàn model chính xác.
- [x] Chạy compiler native regression, fixed-point/version gates và báo target
  coverage; giữ tiêu chí của ISS-0002 và ISS-0036 độc lập.

## 11. Related Papers

### Issues

VIRC-ISS-0041: B06 integer scope đã đóng. VIRC-ISS-0002: allocator/coalescing
algorithm scope độc lập. VIRC-ISS-0036: general SIMD scope độc lập. CLI links
ghi quan hệ hai chiều, không thay đổi trạng thái các ISSUE này.

### Plans

VIRC-PLN-0068 — scalar floating-point codegen và GEMV throughput; COMPLETED.

### Reports

VIRC-RPT-0095 — scalar floating-point register allocation and GEMV throughput verification report; ACCEPTED.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Created and opened from real-weight GEMV measurements and scalar codegen evidence; kept B06, SIMD, GPU and worker scopes distinct. |
| 2026-10-24 | Linked VIRC-ISS-0090 |
| 2026-10-24 | Linked VIRC-ISS-0092 |
| 2026-10-24 | Linked VIRC-ISS-0093 |
| 2026-10-24 | Linked VIRC-ISS-0041 |
| 2026-10-24 | Linked VIRC-ISS-0002 |
| 2026-10-24 | Linked VIRC-ISS-0036 |
| 2026-10-24 | Linked VIRC-PLN-0068 |
| 2026-10-24 | Added the linked DRAFT implementation plan reference and preserved OPEN issue status. |
| 2026-10-26 | Approved VIRC-PLN-0068 and advanced issue status to IMPLEMENTING |
| 2026-10-26 | Linked VIRC-RPT-0095 |
| 2026-10-26 | Verified direct FP stack load/store lowering, fixed point parity, accepted VIRC-RPT-0095, marked CLOSED. |
