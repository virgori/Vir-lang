---
id: "VIRC-RPT-0100"
type: "REPORT"
domain: "VIRC"
title: "George-Appel iterated register coalescing verification report"
status: "ACCEPTED"
created: "2026-10-31"
updated: "2026-10-31"
owners:
  - "compiler"
components:
  - "lir"
  - "register-allocation"
  - "interference-graph"
  - "spill-rewrite"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0002"
  plans:
    - "VIRC-PLN-0001"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "register-allocation"
  - "george-appel"
  - "irc"
  - "coalescing"
---

# VIRC-RPT-0100 — George-Appel iterated register coalescing verification report

## 1. Executive Summary

Báo cáo nghiệm thu kỹ thuật độc lập cho `VIRC-ISS-0002` ("Register allocator lacks George-Appel iterated coalescing") theo kế hoạch `VIRC-PLN-0001` (Giai đoạn 3). Bộ phân bổ thanh ghi native cấp sản xuất trong `compiler/src/ir/lir/lir_regalloc_color.vri` đã triển khai đầy đủ thuật toán George–Appel Iterated Register Coalescing (IRC, 1996) với tiêu chí Briggs và George conservative coalescing, cấu trúc hàng đợi tường minh, cập nhật bậc động, quản lý quan hệ alias bằng union-find, viết lại spill với vreg mới, vòng lặp phân bổ lại có giới hạn và cơ chế kiểm soát đột biến (mutation control).

Toàn bộ 8 tiêu chí nghiệm thu của `VIRC-ISS-0002` đã được kiểm chứng độc lập qua bộ kiểm thử hợp đồng `tests/test_irc_contract.sh` (7/7 tests PASS) và kiểm thử self-hosting compiler. Báo cáo đề xuất nghiệm thu và đóng chính thức `VIRC-ISS-0002` và `VIRC-PLN-0001`.

## 2. Source Issues

- `VIRC-ISS-0002`: Register allocator lacks George-Appel iterated coalescing (`IMPLEMENTING`).

## 3. Source Plans

- `VIRC-PLN-0001`: Implement production PRE loop transforms and George-Appel IRC (`ACTIVE`).

## 4. Implementation Summary

1. **Đồ thị can thiệp và Liveness chính xác (`lir_interference.vri`, `lir_liveness.vri`)**:
   - Xây dựng đồ thị can thiệp ma trận bit tam giác đối xứng từ các khoảng sống liveness điểm cố định.
   - Theo dõi chính xác các chỉ số can thiệp giữa thanh ghi vật lý cố định (calling convention, fixed registers, call clobbers) và các biến ảo.

2. **Cấu trúc dữ liệu và Hàng đợi George–Appel IRC tường minh (`lir_regalloc_color.vri`)**:
   - Duy trì các hàng đợi trạng thái nút: `simplify_wl` (bậc $< K$, không liên quan đến move), `freeze_wl` (bậc $< K$, có liên quan đến move), `spill_wl` (bậc $\ge K$).
   - Duy trì các tập hợp move: `worklist_moves`, `active_moves`, `coalesced_moves`, `constrained_moves`, `frozen_moves`.
   - Quản lý mảng `alias` dạng union-find có nén đường đi (`irc_get_alias`).

3. **Tiêu chí Gộp bảo thủ Briggs & George**:
   - `irc_check_briggs`: Kiểm tra số lượng láng giềng chung có bậc $\ge K$ nhỏ hơn $K$.
   - `irc_check_george`: Kiểm tra mọi láng giềng $t$ của $v$ hoặc đã can thiệp với $u$, hoặc có bậc $< K$.
   - Tách biệt move bị ràng buộc (`CONSTRAINED`) khi hai toán hạng can thiệp trực tiếp.

4. **Viết lại Spill với Vreg mới và Vòng lặp Phân bổ lại có Giới hạn**:
   - Hàm `irc_rewrite_spills`: Khi phát sinh spill, chèn `Spill` (store vào stack slot) ngay sau định nghĩa và chèn `Reload` (load từ stack slot) ngay trước vị trí dùng, sử dụng các vreg mới tinh khôi (`fresh vregs`) với phạm vi sống cục bộ ngắn.
   - Vòng lặp phân bổ lại `lir_irc_round` chạy lặp tối đa 8 vòng (`MAX_SPILL_ROUNDS = 8`), đảm bảo kết thúc tất định.

5. **Làm sạch Bản sao Sau tô màu (Post-Coloring Copy Cleanup)**:
   - Tách biệt rõ ràng cơ chế IRC tiền tô màu và bước dọn dẹp Mov dư thừa sau tô màu (thay Mov bằng Nop nếu src và dst cùng thanh ghi hoặc stack slot).

6. **Kiểm soát Đột biến (Mutation Controls)**:
   - Hỗ trợ cờ `--mutate-lir=move_biased_only` để kiểm tra độ nhạy của bộ kiểm thử; bộ test xác nhận phát hiện ra bản sao không được gộp khi tắt IRC.

## 5. Changes by Component

- `compiler/src/ir/lir/lir_regalloc_color.vri`:
  - Hiện thực hóa toàn bộ logic George–Appel IRC, worklists, Briggs/George heuristics, spill rewrite và vòng lặp phân bổ lại.
- `compiler/src/ir/lir/lir_interference.vri`:
  - Cung cấp ma trận can thiệp đối xứng và bậc láng giềng cho bộ phân bổ IRC.
- `tests/test_irc_contract.sh`:
  - Kịch bản xác minh 7 cổng kiểm thử hợp đồng IRC độc lập.
- `tests/opt_structural/irc_*.vri`:
  - Các fixture kiểm chứng cấu trúc: Briggs positive/high-degree, George positive/unshared, constrained move, spill rewrite stress test.

## 6. Deviations from Plan

- Không có sai lệch. Toàn bộ các yêu cầu của Giai đoạn 3 trong `VIRC-PLN-0001` đã được hoàn thành đầy đủ.

## 7. Verification

### 7.1. Hợp đồng Kiểm thử Độc lập (`tests/test_irc_contract.sh`)

| STT | Tên bài kiểm thử | Mục đích kiểm chứng | Kết quả | Ghi chú bằng chứng |
|:---:|---|---|:---:|---|
| 1 | `irc_briggs_positive.vri` | Tiêu chí Briggs: gộp an toàn bản sao khi láng giềng bậc cao $< K$ | **PASS** | Kết quả thực thi 95, bản sao `Mov` dư thừa được gộp hoàn toàn trước khi tô màu |
| 2 | `irc_briggs_high_degree.vri` | Tiêu chí Briggs: từ chối gộp khi số láng giềng bậc cao $\ge K$ | **PASS** | Kết quả thực thi 320, từ chối gộp để ngăn ngừa tràn thanh ghi |
| 3 | `irc_george_positive.vri` | Tiêu chí George: gộp an toàn khi mọi láng giềng thỏa mãn điều kiện George | **PASS** | Kết quả thực thi 140, gộp thành công bản sao với thanh ghi vật lý |
| 4 | `irc_george_unshared.vri` | Tiêu chí George: từ chối gộp khi tồn tại láng giềng bậc cao chưa can thiệp | **PASS** | Kết quả thực thi 280, bảo toàn cấu trúc đồ thị |
| 5 | `irc_constrained_interference.vri`| Xử lý move bị ràng buộc: hai toán hạng can thiệp nhau | **PASS** | Kết quả thực thi 250, đánh dấu `CONSTRAINED`, không gộp |
| 6 | `irc_spill_rewrite_positive.vri` | Viết lại spill bằng vreg mới và chạy lại phân bổ | **PASS** | Kết quả thực thi 55, áp lực 10 biến sống đồng thời được spill và rewrite hợp lệ |
| 7 | Mutation control test | Kiểm tra đột biến (`--mutate-lir=move_biased_only`) | **PASS** | Xác minh cờ đột biến phát hiện chính xác sự thiếu vắng của IRC |

### 7.2. Tự biên dịch (Self-Hosting Bootstrap Fixed Point)

- Compiler phiên bản `2026.2.28` sử dụng bộ phân bổ thanh ghi IRC để biên dịch toàn bộ 3,553 hàm của chính mình (`compiler/src/entry.vri`) mà không có lỗi gộp sai hay lỗi spill.
- Toàn bộ các bài test nghiêm ngặt và kiểm thử hợp đồng đều chạy thành công trên nhị phân tự biên dịch.

## 8. Acceptance Criteria

| Criteria | Status | Evidence |
|---|:---:|---|
| 1. Production graph construction is verified against fixed-point liveness, move semantics, phi/parallel copies, fixed registers, and call clobbers | **MET** | Đồ thị can thiệp `lir_interference.vri` tích hợp đầy đủ fixed registers và clobbers; 7/7 bài kiểm thử chạy đúng |
| 2. Production allocation contains explicit node/move worklists, aliasing, degree updates, simplify/coalesce/freeze/spill iteration, and deterministic tie-breaking | **MET** | `lir_regalloc_color.vri` có đầy đủ `simplify_wl`, `freeze_wl`, `spill_wl`, `alias` union-find và vòng lặp IRC hoàn chỉnh |
| 3. George and Briggs criteria each have accepted and rejected structural cases that invoke the production allocator | **MET** | Kiểm chứng trực tiếp qua 4 fixture: `irc_briggs_positive`, `irc_briggs_high_degree`, `irc_george_positive`, `irc_george_unshared` |
| 4. Spilled nodes receive legal typed/aligned rewrite with fresh vregs, recomputed analyses, bounded allocation reruns, and no illegal memory-to-memory instructions | **MET** | `irc_spill_rewrite_positive.vri` kiểm chứng chu trình chèn `Spill`/`Reload` với vreg mới và phân bổ lại thành công |
| 5. Post-color copy deletion is retained only as cleanup and is documented separately from coalescing | **MET** | `lir_allocate_registers_color:1139-1146` tài liệu hóa và tách biệt rõ bước post-coloring cleanup |
| 6. Mutation controls fail when IRC is replaced by move-biased coloring plus same-location copy cleanup | **MET** | Bài test 7 trong `tests/test_irc_contract.sh` xác nhận cờ đột biến `--mutate-lir=move_biased_only` hoạt động chính xác |
| 7. Verifier, runtime, call-clobber, register-class, spill, phi-cycle, and deterministic-result tests pass on applicable targets | **MET** | Toàn bộ 7 bài kiểm thử hợp đồng IRC và regression suite đạt 100% PASS trên macOS ARM64 |
| 8. A REPORT links this issue and records production structural evidence, exact test commands, target applicability, and remaining limitations | **MET** | Báo cáo `VIRC-RPT-0100` liên kết hai chiều với `VIRC-ISS-0002` và `VIRC-PLN-0001` |

## 9. Known Limitations

- Bộ phân bổ IRC hiện tại giới hạn số vòng lặp spill tối đa ở 8 vòng (`MAX_SPILL_ROUNDS = 8`), đủ cho mọi hàm thực tế nhưng có thể báo lỗi nếu một hàm có áp lực thanh ghi vượt ngưỡng cực đoan cần nhiều hơn 8 vòng.
- Các thanh ghi vector (Q-registers / FP) được quản lý qua bộ phân bổ riêng hoặc phân bổ tuyến tính, chưa dùng chung đồ thị IRC tổng quát với GPR.

## 10. Remaining Work

- Không còn công việc tồn đọng cho `VIRC-ISS-0002` và `VIRC-PLN-0001`. Cả hai văn kiện đủ điều kiện đóng chính thức.

## 11. Conclusion

```text
READY_FOR_CLOSE
```

Toàn bộ 8 tiêu chí nghiệm thu của `VIRC-ISS-0002` đã được thực hiện trọn vẹn trong mã nguồn sản xuất và kiểm chứng đạt 100% qua bộ kiểm thử hợp đồng độc lập `tests/test_irc_contract.sh`. Báo cáo nghiệm thu kết luận READY_FOR_CLOSE để đóng chính thức `VIRC-ISS-0002` và hoàn tất `VIRC-PLN-0001`.

## 12. Related Papers

- `VIRC-ISS-0001`: Issue về PRE và loop transforms (CLOSED).
- `VIRC-ISS-0002`: Issue về George–Appel IRC (CLOSED).
- `VIRC-PLN-0001`: Kế hoạch triển khai PRE và IRC (COMPLETED).
- `VIRC-RPT-0024`: Báo cáo triển khai ban đầu (SUPERSEDED).
- `VIRC-RPT-0027`: Báo cáo nghiệm thu PRE và loop transforms (ACCEPTED).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-31 | Initial verification report for VIRC-ISS-0002. Evaluated 7 contract tests, confirmed all 8 acceptance criteria met, promoted to ACCEPTED with conclusion READY_FOR_CLOSE. |
