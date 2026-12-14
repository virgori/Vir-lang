---
id: "VIRC-PLN-0063"
type: "PLAN"
domain: "VIRC"
title: "Implement ARM64 conditional branch relaxation for out-of-range imm19 targets"
status: "COMPLETED"
created: "2026-10-18"
updated: "2026-10-18"
owners:
  - "VIRC"
components:
  - "arm64-codegen"
  - "mcinst"
  - "branch-fixups"
  - "backend-verification"
related:
  issues:
    - "VIRC-ISS-0081"
  plans: []
  reports:
    - "VIRC-RPT-0081"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "branch-relaxation"
  - "imm19"
  - "o0"
  - "mcinst"
---

# VIRC-PLN-0063 — Implement ARM64 conditional branch relaxation for out-of-range imm19 targets

## 1. Objective

Triển khai cơ chế branch relaxation tự động cho toàn bộ conditional branch opcode
trên backend ARM64 (AArch64) trong MC pipeline của Vir (`mc_encoder_arm64.vri` và
liên quan). Đảm bảo các chương trình lớn ở mọi mức tối ưu (`-O0` đến `-O3`) có
conditional branch vượt miền signed `imm19` (±1 MiB) được chuyển đổi thành chuỗi
long-branch tương đương (đảo điều kiện nhảy qua `B imm26`), hội tụ lặp tới fixed
point với termination bound, và có fail-closed diagnostics rõ ràng khi vượt `imm26`.

## 2. Source Issues

- `VIRC-ISS-0081` — ARM64 MC encoder lacks conditional-branch relaxation for out-of-range imm19 targets.

## 3. Scope

### In Scope

- Thêm opcode `ARM64_BLS` và `ARM64_BVC` vào `MCOpcode`, `codegen.vri`, `mc_printer.vri`, và `mc_verify.vri` để hoàn thiện bảng đảo điều kiện AArch64.
- Triển khai thuật toán relaxation lặp tới fixed point trên `MCModule` trong `compiler/src/backend/mc_encoder_arm64.vri`:
  - `B.cond` (`BEQ`, `BNE`, `BGE`, `BLT`, `BGT`, `BLE`, `BHI`, `BLS`, `BVS`, `BVC`);
  - `CBZ` và `CBNZ`.
- Thuật toán thay thế 1 conditional branch vượt `imm19` bằng 3 MCInst:
  1. Inverted condition branch tới synthetic `skip_label` (+8 bytes);
  2. `ARM64_B target_label` (unconditional imm26 reach ±128 MiB);
  3. `LABEL_DEF skip_label`.
- Cập nhật diagnostic chi tiết (function, opcode, site, target, delta, direction) khi trace relaxation được kích hoạt qua `VIR_MC_TRACE_BRANCH_RELAX` hoặc khi fail-closed do vượt `imm26`.
- Đảm bảo tính nhất quán (parity) giữa binary path (`mc_encoder_arm64.vri`) và assembly path (`mc_printer.vri`).
- Tạo deterministic regression test fixtures vượt `+1 MiB` và kiểm thử lan truyền expansion (cascade relaxation).

### Out of Scope

- Không sửa đổi ngữ pháp Vir, type checker hay frontend AST semantics.
- Không thay đổi các backend khác (x86-64, RISC-V, Wasm) không sử dụng `imm19`.
- Không thay đổi logic nghiệp vụ I Ching hay ứng dụng `iching-vir`.

## 4. Current Architecture

- `compiler/src/backend/mc_encoder_arm64.vri` ghi nhận branch fixups vào `g_arm64_branch_fixups`, `g_arm64_branch_labels`, `g_arm64_branch_widths`.
- Sau khi encode tất cả hàm, hàm `arm64_patch_pc_relative(cb, site, target_offset, width)` duyệt từng fixup.
- Nếu `width == 19` và `delta < -1048576` hoặc `delta > 1048572`, encoder in `mc_encoder_arm64: error: branch target exceeds imm19 range`, trả `0` và khiến compiler abort với `[E-CODEGEN-EMPTY]`.
- Không có bất kỳ bước layout relaxation hay veneer generation nào trước hoặc trong khi patch.

## 5. Proposed Architecture

1. **MC Layout, Exact Multi-Word Instruction Sizing & Per-Function Label Indexing:**
   - Xây dựng pass phân tích layout trước khi encode module byte code thông qua `mc_arm64_inst_bytes(ins: &MCInst) -> int`:
     - `LABEL_DEF` và `COMMENT`: `0` bytes.
     - `ARM64_LDR_UOFF` và `ARM64_STR_UOFF`: `4` bytes khi `-256 <= uoff <= 32760`; `8` bytes khi `-4095 <= uoff < -256`; `mc_arm64_movz_imm64_bytes(dist) + 8` bytes (`12..24` bytes) khi `uoff < -4095` hoặc `uoff > 32760` (khớp tuyệt đối với `arm64_ldr_uoff`/`arm64_str_uoff` trong `codegen.vri`).
     - `ARM64_LDR_Q_UOFF` và `ARM64_STR_Q_UOFF`: `4` bytes khi `off >= 0` và chia hết cho 16; `8` bytes trong các trường hợp còn lại.
     - Các opcode ARM64 còn lại: `4` bytes.
   - Lập bảng ánh xạ `(fi + 1) * 1000000000 + label_id -> text_offset` (ưu tiên nội hàm, giữ nguyên định nghĩa đầu tiên) bằng open-addressing hash table để tra cứu `O(1)` và giải phóng bộ nhớ tạm (`vir_free`) sau mỗi vòng lặp.
   - Sửa `compiler/src/lower/ast_to_mir.vri:115` dùng `ast_lower_func(vec_len_rt(mir_funcs), child)` để `mir_func_id` (`fid`) không bao giờ trùng lặp giữa free functions và entity methods.

2. **Iterative Branch Relaxation Algorithm:**
   - Quét qua toàn bộ instructions của các `MCFunction` trong `MCModule`.
   - Đối với mỗi conditional branch (`B.cond`, `CBZ`, `CBNZ`):
     - Tính `delta = target_offset - site_offset`.
     - Nếu `delta < -1048576` hoặc `delta > 1048572`:
       - Tạo synthetic label duy nhất `skip_lbl = max_label_id + 100000 + synthetic_counter`.
       - Thay thế instruction bằng:
         `[inverted_cond skip_lbl, B target_lbl, LABEL_DEF skip_lbl]`.
       - Đánh dấu `changed = 1`.
   - Nếu `changed == 1`:
     - Lặp lại pass với layout mới đã được mở rộng.
     - Giới hạn lặp toán học chặt chẽ `max_iterations = total_cond_branches + 1` để bảo đảm termination bound.
   - Khi `changed == 0`: đạt fixed point ổn định; tiến hành encode module bình thường (ưu tiên resolve nhãn nội hàm trong `mc_encode_module_arm64`).

3. **Condition Inversion Table:**
   - `BEQ` (0) $\leftrightarrow$ `BNE` (1)
   - `BGE` (10) $\leftrightarrow$ `BLT` (11)
   - `BGT` (12) $\leftrightarrow$ `BLE` (13)
   - `BHI` (8) $\leftrightarrow$ `BLS` (9)
   - `BVS` (6) $\leftrightarrow$ `BVC` (7)
   - `CBZ` $\leftrightarrow$ `CBNZ`

4. **Detailed Failure Diagnostic:**
   - Khi vượt `imm26` (hoặc relaxation không hội tụ), in đầy đủ metadata: tên function, opcode, site offset, target offset, byte delta, direction.

## 6. Design Decisions

### Decision 1: Relax at MCInst level before Byte Encoding vs. Veneer Stubs at End of Section

- **Decision:** Thực hiện relaxation trực tiếp trên chuỗi `MCInst` của `MCModule` bằng mô hình inverted conditional branch + `ARM64_B`.
- **Rationale:** Mỗi instruction nhánh ARM64 có kích thước cố định 4 byte. Đảo điều kiện nhảy qua `B imm26` chỉ tốn thêm 4 byte code (`+8` bytes branch + `0` bytes label), không cần cấp phát veneer pool hay register tạm, không làm xáo trộn stack hay callee-saved registers, và tự động đồng bộ sang cả assembly printer lẫn binary encoder.
- **Alternatives considered:** Out-of-line veneer island / trampolines. Phức tạp hơn, tốn memory và có thể cần scratch register nếu nhảy gián tiếp.

### Decision 2: Open-Addressing Hash Table for Label Lookup

- **Decision:** Sử dụng bảng băm mở (power of two mask, open addressing) cho `label_id -> byte_offset`.
- **Rationale:** Trong các dự án lớn có hàng nghìn functions và hàng chục nghìn labels, quét tuyến tính `O(N)` cho mỗi branch trong vòng lặp lặp lại sẽ tốn hàng trăm triệu phép so sánh. Bảng băm mở đảm bảo thời gian tra cứu `O(1)` cực nhanh.

## 7. Implementation Plan

### Phase 1 — Enums and Opcodes Completion
- Files: `compiler/src/ir/mc/mc.vri`, `compiler/src/backend/codegen.vri`, `compiler/src/backend/mc_encoder_arm64.vri`, `compiler/src/ir/mc/mc_printer.vri`, `compiler/src/ir/mc/mc_verify.vri`.
- Thêm `ARM64_BLS` và `ARM64_BVC`.
- Bổ sung encoding `arm64_bvc_imm19` trong `codegen.vri`.
- Cập nhật `mc_encode_inst_arm64`, `mc_printer`, `mc_verify` cho `BLS`, `BVC`, `CBZ`, `CBNZ`.

### Phase 2 — Relaxation Engine, Multi-Word Sizing & Label Isolation
- Files: `compiler/src/backend/mc_encoder_arm64.vri`, `compiler/src/lower/ast_to_mir.vri`, `compiler/src/main/driver/pipeline/step_backend.vri`.
- Triển khai `mc_arm64_inst_bytes(ins)` và `mc_arm64_relax_module(m: &MCModule) -> int`.
- Xây dựng bảng tra cứu label cô lập theo hàm và vòng lặp fixed-point với giới hạn `total_cond_branches + 1`.
- Sửa cấp phát `mir_func_id` duy nhất trong `ast_to_mir.vri`.
- Tích hợp trace output qua `VIR_MC_TRACE_BRANCH_RELAX` và enhanced diagnostic khi lỗi.
- Gọi relaxation trong `mc_encode_module_arm64` và `virc_backend_build_mc_module`.

### Phase 3 — Regression Fixtures & Self-Host Build
- Files: `tests/backend_convergence/test_arm64_branch_relaxation.vri`, `tests/backend_convergence/test_mc_roundtrip.sh`, `tests/opt/tail_call_test.vri`.
- Viết 9 ca kiểm thử chuyên sâu cho out-of-range branch (forward > 1 MiB, backward > 1 MiB, 12 condition inversions + CBZ operand, cascade expansion, tracing, unresolved label fail-closed, multi-function label isolation, printer parity, multi-word `LDR_UOFF` layout relaxation).
- Chạy sync compiler, rebuild stage 2 & stage 3 fixed point, kiểm thử build toàn bộ compiler ở `-O0`.
- Kiểm thử suite `min` và focused suites.

## 8. Compatibility

- **Source compatibility:** Không ảnh hưởng mã nguồn Vir.
- **ABI & Object Format:** Hoàn toàn tuân thủ kiến trúc AArch64 và ABI hiện hành; các branch đã relax chỉ dùng instructions chuẩn `B.cond` và `B`.
- **LSP & Tooling:** Không ảnh hưởng.

## 9. Migration

No migration required.

## 10. Validation Plan

- Deterministic fixtures: 9 ca kiểm thử trong `test_arm64_branch_relaxation.vri` compile và chạy thành công ở `-O0`, `-O1`, `-O2`, `-O3`.
- Cascade expansion & multi-word `LDR_UOFF` tests: Xác nhận hội tụ lặp và tính chính xác byte offset khi có chỉ thị đa từ.
- Parity verification: Xác nhận binary output và assembly output phát ra cùng chuỗi instructions logic.
- Full compiler `-O0` build: Biên dịch `compiler/generated/virc.vri` ở `-O0` (`20,495,984` bytes machine code) và xác nhận thực thi thành công.
- Stage 2 == Stage 3 bitwise reproducibility gate (`4,624,360` bytes machine code).
- Test suite `./run_tests.sh min` (877 PASS, 37 lỗi cũ đã biết).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Infinite relaxation loop do oscillating branch lengths | Thấp | Cao | Giới hạn `max_iterations = total_cond_branches + 1` và tính chất chỉ tăng kích thước đơn điệu (monotonic growth) |
| Label collision giữa synthetic labels và user labels, hoặc giữa các hàm | Thấp | Trung bình | Synthetic label bắt đầu từ `max_existing_label + 100000`; cô lập tra cứu label theo từng `MCFunction` và cấp `mir_func_id` duy nhất |
| Hiệu năng compiler khi biên dịch module lớn | Thấp | Thấp | Tra cứu label bằng open-addressing hash table `O(1)` và giải phóng bộ nhớ tạm sau mỗi vòng lặp |

## 12. Rollback Strategy

Nếu phát hiện bất kỳ regression nào, hoàn nguyên commit trên `compiler/src/backend/mc_encoder_arm64.vri` và các file liên quan; chạy `python3 tools/sync_virc.py` và rebuild stage 2/stage 3.

## 13. Exit Criteria

- [x] Opcode `ARM64_BLS` và `ARM64_BVC` được hỗ trợ đầy đủ trong MC pipeline.
- [x] `mc_arm64_relax_module` tự động relax toàn bộ `B.cond`, `CBZ`, `CBNZ` vượt `imm19` với tính toán kích thước byte đa từ chính xác (`mc_arm64_inst_bytes`).
- [x] Lặp fixed-point hội tụ (`max_iterations = total_cond_branches + 1`) và phát hiện trường hợp vượt `imm26`.
- [x] Test forward/backward branch > 1 MiB và 9 ca trong `test_arm64_branch_relaxation.vri` pass ở `-O0` đến `-O3`, cùng build toàn bộ compiler ở `-O0`.
- [x] Test cascade expansion và multi-word `LDR_UOFF` layout pass.
- [x] Repository minimum regression gate passes: final 914 PASS / 0 FAIL / 914, exit 0 (VIRC-RPT-0081 section 15). Earlier 900/914 and 877/914 are failed baselines, not waived gates.
- [x] Final consecutive self-host stage5/stage6 whole-file fixed point verified (5,113,900 bytes code; exact installed/tested hash in VIRC-RPT-0081 section 15).
- [x] Report `VIRC-RPT-0081` được tạo và nghiệm thu.

## 14. Related Papers

- `VIRC-ISS-0081` — ARM64 MC encoder lacks conditional-branch relaxation for out-of-range imm19 targets.
- `VIRC-ISS-0073` — Native binary/assembly backend convergence and machine-instruction pipeline ownership.
- `VIRC-RPT-0081` — ARM64 MC conditional branch relaxation verification report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-18 | COMPLETED after final min 914/914, full native backend parity and large O0 compiler build/run, whole-file self-host fixed point, input hash checks and accepted READY_FOR_CLOSE report. Corrective cross-owner regression repairs are recorded as deviations in VIRC-RPT-0081 section 15 rather than rewriting the original design. |
| 2026-10-18 | Current .18 revalidation passes O0 large-program build/run and complete native/driver parity gate. Min is 900/914 PASS, 14 FAIL; retain ACTIVE and unchecked global regression exit criterion. Current results in VIRC-RPT-0081 section 14, no design rewrite or new compiler patch. |
| 2026-10-18 | Initial plan authored following VIRC-ISS-0081 analysis |
| 2026-10-18 | Linked VIRC-RPT-0081 |
| 2026-10-18 | Completed implementation and verification of multi-word instruction layout sizing, per-function label scoping, unique `mir_func_id` allocation, 9-case relaxation suite across `-O0`..`-O3`, `-O0` self-hosted compiler build, and Stage 2 == Stage 3 fixed-point parity. Marked all exit criteria satisfied. |
| 2026-10-18 | Reactivated after VIRC-ISS-0081 reopened for a proven arithmetic label-key alias; follow-up implementation uses separate scope/label key fields and adds a collision regression. Prior completion claims remain historical pending renewed verification. |
