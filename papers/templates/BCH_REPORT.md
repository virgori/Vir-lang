---
id: "<ID>"
type: "REPORT"
domain: "BCH"
title: "<TITLE>"
status: "DRAFT"
created: "YYYY-MM-DD"
updated: "YYYY-MM-DD"
owners: []
components: []
related:
  issues: []
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# <ID> — <TITLE>

## 1. Executive Summary

Tóm tắt ngắn gọn đợt chạy benchmark, phiên bản `virc`, điểm nổi bật và thay đổi chính so với baseline trước.

## 2. Environment

| Field | Value |
|---|---|
| Host CPU | ... |
| OS / Arch | ... |
| Power State / Low Power Mode | ... |
| `virc` version | ... |
| `clang` / `clang++` version | ... |
| `rustc` version | ... |
| `go` version | ... |
| Git revision | ... |

## 3. Methodology & Compliance

- Spec governing rules: `BCH-SPC-0001`
- Spec governing algorithms: `BCH-SPC-0002`
- Output oracle verification: ...
- Warmup / interleaved runs: ...

## 4. Results Summary

| Code | Benchmark | Vir (`-O3`) | C (`-O3`) | C++ (`-O3`) | Rust (`-O3`) | Go | Ratio (Vir / Best) |
|---|---|---:|---:|---:|---:|---:|---:|
| `BCH-001` | ... | ... | ... | ... | ... | ... | ... |

## 5. Analysis & Findings

Phân tích điểm mạnh, điểm nghẽn và so sánh với baseline trước (dán nhãn `CONFIRMED` / `OBSERVED` / `HYPOTHESIS`).

## 6. Known Limitations

Ghi rõ các yếu tố ngoại lai, biến thể thuật toán, hoặc giới hạn phần cứng/môi trường.

## 7. Follow-up Issues

- ...

## 8. Conclusion

BASELINE_RECORDED

## 9. Related Papers

### Specifications

- `BCH-SPC-0001`
- `BCH-SPC-0002`

### Issues

- ...

## 10. Revision History

| Date | Change |
|---|---|
| YYYY-MM-DD | Initial benchmark report |
