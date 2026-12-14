---
id: "VIRC-ISS-0090"
type: "ISSUE"
domain: "VIRC"
title: "Runtime negative floating-point comparisons use incorrect integer ordering"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-24"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "floating-point"
  - "mir"
  - "lir"
  - "arm64"
  - "comparison-lowering"
related:
  issues:
    - "VIRC-ISS-0091"
    - "VIRC-ISS-0092"
    - "VIRC-ISS-0093"
  plans:
    - "VIRC-PLN-0067"
  reports:
    - "VIRC-RPT-0085"
supersedes: null
superseded_by: null
tags:
  - "gemma"
  - "correctness"
  - "negative-float"
  - "runtime-reproducer"
---

# VIRC-ISS-0090 — Runtime negative floating-point comparisons use incorrect integer ordering

## 1. Summary

CONFIRMED trên macOS ARM64 với `virc 2026.2.21`: hai giá trị f64 đọc từ bộ nhớ,
`left = -1.0`, `right = -2.0`, cho `left > right == false`. Phép so sánh đúng
phải trả về true. Assembly của probe dùng `cmp x22, x20; cset x20, gt` trên bit
pattern thay vì một phép so sánh số thực có ngữ nghĩa tương đương.

## 2. Context

Lỗi được phát hiện khi đối chiếu kernel Gemma-Vir. Kiểm tra sai số dùng nhánh
`difference < -epsilon` ban đầu báo lệch giả dù hai kết quả chỉ khác vài ULP.
Sau khi kiểm tra độ lớn sai số bằng bình phương và so với zero, các kernel
tiled4, stdlib scalar và stdlib SIMD khớp trong ngưỡng tuyệt đối `1e-6` trên
hai projection đã đo. Không được diễn giải sai lệch giả thành lỗi Q8_0.

## 3. Expected Behavior

So sánh runtime f32/f64 phải giữ đúng ngữ nghĩa toán học và quy tắc NaN,
infinity, signed zero của hợp đồng hiện hành. Đặc biệt `-1.0 > -2.0` là true,
`-1.0 < -2.0` là false, không phụ thuộc constant folding hay optimization level.

## 4. Actual Behavior

- CONFIRMED: probe runtime trả `negative_float_direct_gt_expected_1=0` tại O0,
  O3 và O3 `--no-simd`.
- OBSERVED: `(left - right) > 0.0` trả true trên cặp hữu hạn này; đây chỉ là
  control chẩn đoán, không phải sửa lỗi tổng quát cho NaN/infinity/overflow.
- CONFIRMED: assembly O3 của probe chứa integer `cmp` trên hai giá trị đã load.
- NOT_VERIFIED: toàn bộ sáu toán tử, f32, các target khác và chính xác pass đầu
  tiên làm mất operand type. Không suy rộng kết quả ARM64 thành mọi backend.

## 5. Reproduction

Trong checkout Gemma-Vir được audit:

```sh
cd /Users/gengyang/Desktop/Repo/Gemma-Vir
/Users/gengyang/Vir-3.0/bin/virc tools/perf_audit.vri -O3 -q -o build/perf_audit
./build/perf_audit quick
```

Hai dòng đầu thực tế là `negative_float_direct_gt_expected_1=0` và
`negative_float_difference_gt_expected_1=1`; dòng đầu mong đợi bằng 1. Lặp lại
với `-O0`, và `-O3 --no-simd`. `compareProbe()` store hai f64 vào vùng nhớ rồi
load lại trước khi so sánh, tránh chỉ kiểm tra biểu thức được constant-fold.
Lệnh quick còn chạy Q-projection nên cần model; phần compareProbe tự nó không
phụ thuộc model và phải được tách thành regression compiler khi triển khai.

## 6. Evidence

Evidence chung: [README](../../../docs/evidence/gemma-performance-2026-10-24/README.md).
Các file cùng thư mục: `perf_audit.vri.txt`, `perf_audit_o0_quick.txt`,
`perf_audit_o3.txt`, `perf_audit_nosimd_quick.txt`,
`negative-float-compare-o3.s.txt`, `source-sha256.txt`.

Compiler SHA-256: `332cb410755a3207343ccdb7912dd7c416c3104b238734640b08d25c1da7e7f2`.
HEAD `37ba196ea26e607b1b6042fd4943f5171d60fc9d`, dirty worktree: hash binary và
snapshot source, không riêng HEAD, xác định lần tái hiện này.

## 7. Scope

### Affected

Runtime floating comparison typing/lowering, điều kiện nhánh và kết quả boolean
trên đường native ARM64 đã tái hiện; numerical validation và consumer dùng nó.

### Not affected / Unknown

Chưa có bằng chứng phép cộng/nhân f64 hay codec Q8_0 sai. Kernel throughput và
GPU/multithreading là các ISSUE riêng. Không sửa language SPEC trong ISSUE này.

## 8. Impact

Lỗi core correctness có thể đảo thứ tự các giá trị âm, làm sai threshold,
argmax hoặc kiểm tra sai số. Gemma-Vir hiện dùng hiệu hai logits so với zero ở
một số chỗ, nhưng workaround cục bộ không chứng minh compiler đã đúng.

## 9. Preliminary Analysis

- CONFIRMED: native probe thực hiện integer ordering trên bit pattern f64.
- HYPOTHESIS: operand/result type bị nhầm ở MIR/LIR comparison; cần trace từ
  AST tới emitted MC trước khi gán root cause cho một pass cụ thể.
- NOT_VERIFIED: tác động lên toàn bộ model output và các backend khác.

## 10. Acceptance Criteria

- [x] Thêm regression runtime độc lập model, được native runner/manifest thực
  sự chạy; có input load từ bộ nhớ để tránh constant-fold-only coverage.
- [x] Kiểm tra `==`, `!=`, `<`, `<=`, `>`, `>=` với hai số âm, khác dấu, hai số
  dương, signed zero, infinity và NaN theo SPEC hiện hành; kiểm tra f32/f64.
- [x] O0/O1/O2/O3 cho kết quả đúng; constant-fold và runtime nhất quán.
- [x] Trace MIR/LIR/MC giữ đúng operand type; assembly và executable thực thi
  phép so sánh số thực đúng thay vì dựa trên signed integer bit ordering.
- [x] Chạy differential consumer tests cho ordering/argmax/error tolerance;
  không dùng phép trừ như thay thế tổng quát cho float comparison.
- [x] Xác minh từng native backend trong phạm vi sửa, báo riêng target chưa
  chạy; thực hiện fixed-point, version và regression gates của compiler.

## 11. Related Papers

### Issues

Các ISSUE hiệu năng mới được liên kết qua CLI; không gộp correctness với tốc độ.

### Plans

VIRC-PLN-0067 — typed runtime floating-point comparison repair; COMPLETED.

### Reports

VIRC-RPT-0085 — typed runtime floating-point comparison verification; READY_FOR_CLOSE.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Created and opened from native O0/O3/no-SIMD probes and scoped assembly; separated confirmed comparison defect from GEMV rounding noise. |
| 2026-10-24 | Linked VIRC-ISS-0091 |
| 2026-10-24 | Linked VIRC-ISS-0092 |
| 2026-10-24 | Linked VIRC-ISS-0093 |
| 2026-10-24 | Linked VIRC-PLN-0067 |
| 2026-10-24 | Added the linked DRAFT implementation plan reference and preserved OPEN issue status. |
| 2026-10-25 | Closed following typed lowering fix in AST->MIR, ARM64 cset mi/ls opcodes, fixed-point verification, and Gemma-Vir live confirmation (VIRC-RPT-0085). |
