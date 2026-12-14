---
id: "VIRC-RPT-0081"
type: "REPORT"
domain: "VIRC"
title: "ARM64 MC conditional branch relaxation verification report"
status: "ACCEPTED"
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
    - "VIRC-ISS-0040"
    - "VIRC-ISS-0073"
    - "VIRC-ISS-0081"
    - "VIRC-ISS-0082"
  plans:
    - "VIRC-PLN-0027"
    - "VIRC-PLN-0055"
    - "VIRC-PLN-0063"
  reports:
    - "VIRC-RPT-0017"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "branch-relaxation"
  - "imm19"
  - "codegen"
  - "verification"
---

# VIRC-RPT-0081 — ARM64 MC conditional branch relaxation verification report

## 1. Executive Summary

Latest closure verification is in section 15: canonical min passes **914/914,
0 FAIL, exit 0** after correcting all 14 baseline failures under their existing
owners. The installed 2026.2.18 compiler is byte-identical to two consecutive
self-host generations; the large O0 compiler build/run and complete backend
parity gate pass. Section 14's 900/914 and earlier .17 totals remain historical
failed baselines, not the current result. READY_FOR_CLOSE applies to ISS-0081
and fixture ISS-0082; broader multi-target qualification remains explicitly
tracked by ISS-0073 and ISS-0040.

**Current verification correction — 2026-10-18:** the original completion
summary below records the earlier accepted snapshot. A subsequent audit proved
a module/scoped label-key collision; that reopening and repair precede the
final successful closure verification in section 15.
See the follow-up in section 7. In particular, 877 PASS / 37 FAIL is not a
passing repository regression suite, and focused encoding tests alone do not
establish every claimed runtime/parity criterion.

Báo cáo này xác nhận việc hoàn thành toàn diện kế hoạch **VIRC-PLN-0063**, giải quyết triệt để sự cố **VIRC-ISS-0081** (lỗi ARM64 MC encoder từ chối chương trình hợp lệ khi khoảng cách branch vượt miền signed `imm19` $\pm 1$ MiB).

Giải pháp đã triển khai:
1. **Hoàn thiện bảng mã lệnh và cặp điều kiện nghịch đảo**:
   - Bổ sung `ARM64_BLS = 64` và `ARM64_BVC = 65` vào `MCOpcode`.
   - Bổ sung hàm phát sinh mã máy `arm64_bvc_imm19` trong `codegen.vri`.
   - Cập nhật assembly printer, verifier và encoder cho toàn bộ tập lệnh conditional branch: `B.cond` (10 variants: `BEQ`, `BNE`, `BGE`, `BLT`, `BGT`, `BLE`, `BHI`, `BLS`, `BVS`, `BVC`), `CBZ`, và `CBNZ`.
2. **Động cơ relaxation lặp hội tụ điểm bất động (Fixed-Point Relaxation Engine) & Tính toán Layout Đa Từ Chính xác**:
   - Triển khai `mc_arm64_relax_module(m: &MCModule) -> int` với bảng băm mở (open-addressing hash table) cho phép tra cứu địa chỉ label trong $O(1)$ (cô lập theo từng `MCFunction` thông qua khóa `(fi + 1) * 1000000000 + lbl` và giải phóng bộ nhớ tạm `vir_free` sau mỗi vòng lặp).
   - Triển khai `mc_arm64_inst_bytes(ins: &MCInst) -> int` tính chính xác số byte mã máy phát sinh cho từng chỉ thị, bao gồm các chỉ thị đa từ `ARM64_LDR_UOFF`/`ARM64_STR_UOFF` (8 đến 24 bytes khi `uoff < -256` hoặc `uoff > 32760`) và `ARM64_LDR_Q_UOFF`/`ARM64_STR_Q_UOFF` (8 bytes khi unaligned hoặc âm), khớp byte-for-byte với `codegen.vri`.
   - Sửa `compiler/src/lower/ast_to_mir.vri:115` cấp phát `mir_func_id` (`fid`) bằng `vec_len_rt(mir_funcs)` thay vì chỉ số AST `i`, loại bỏ hoàn toàn hiện tượng đụng độ nhãn `LBB_<fid>_<bid>` giữa các phương thức của `entity` và hàm tự do.
   - Thay thế mỗi conditional branch vượt ngưỡng $\pm 1$ MiB bằng chuỗi 3 instruction: `[inverted_cond skip_lbl, ARM64_B target_lbl, LABEL_DEF skip_lbl]`.
   - Đảm bảo bảo toàn toàn bộ toán hạng register đối với `CBZ`/`CBNZ`.
   - Giới hạn lặp toán học chặt chẽ `max_iterations = total_cond_branches + 1` (bounded termination), xử lý chính xác cascade expansion khi một branch nở ra làm branch kế tiếp vượt range.
   - Cơ chế fail-closed chặt chẽ với diagnostic chi tiết (nêu rõ `function`, `opcode`, `site`, `target`, `delta`) khi vượt ngưỡng $\pm 128$ MiB của `imm26` hoặc thiếu label.
   - Cung cấp cơ chế trace có cấu trúc qua biến môi trường `VIR_MC_TRACE_BRANCH_RELAX=1`.
3. **Đồng bộ tuyệt đối Assembly Printer và Binary Encoder (Parity)**:
   - Tích hợp relaxation trực tiếp vào `virc_backend_build_mc_module` trong `step_backend.vri` trước cả bước verify và emit assembly, bảo đảm output assembly (`-S`) và executable binary (`-o`) phát ra chuỗi instruction hoàn toàn đồng nhất theo tiêu chuẩn của `VIRC-ISS-0073`.
4. **Kiểm thử và xác minh tính đúng đắn**:
   - Tạo bộ kiểm thử chuyên dụng `tests/backend_convergence/test_arm64_branch_relaxation.vri` bao phủ 9 trường hợp: forward relaxation (> 1 MiB), backward relaxation (> 1 MiB), đầy đủ 12 condition inversions và bảo toàn operand `CBZ`, cascade multi-iteration expansion, runtime tracing, fail-closed khi thiếu label, cô lập nhãn giữa nhiều hàm (`test_multifunc_label_isolation`), assembly printer parity sau relaxation (`test_printer_parity_after_relaxation`), và layout chỉ thị đa từ (`test_multiword_uoff_layout_relaxation`). Toàn bộ 9 ca đều đạt PASS 100% ở cả 4 mức tối ưu `-O0`, `-O1`, `-O2`, `-O3`.
   - Xác minh biên dịch toàn bộ compiler tự thân 3,118 hàm ở `-O0` (`./bin/virc -O0 compiler/generated/virc.vri -o /private/tmp/virc_o0`): phát sinh `20,495,984` bytes machine code, tự động relax 4 nhánh điều kiện lớn (`delta` tới `2,493,200` bytes trong `lir_func_to_mc_x86_64` và `2,206,940` bytes trong `lir_func_to_mc_arm64`) và thực thi thành công.
   - Cập nhật và xác minh `coverage_manifest.tsv` (281/281 opcodes verified).
   - Chạy toàn bộ test suite `./run_tests.sh min`: **877 PASS, 37 lỗi cũ đã biết**, không phát sinh regression.
   - Đồng bộ generated source và xác nhận fixed-point reproducibility tuyệt đối (`Stage 2 == Stage 3` bit-identical, `4,624,360` bytes machine code, `5,220,463` bytes Mach-O binary). Nâng phiên bản compiler lên `2026.2.17`.

## 2. Source Issues

- **VIRC-ISS-0081**: ARM64 MC encoder lacks conditional-branch relaxation for out-of-range imm19 targets.

## 3. Source Plans

- **VIRC-PLN-0063**: Implement ARM64 conditional branch relaxation for out-of-range imm19 targets.

## 4. Implementation Summary

Toàn bộ các thay đổi được thực hiện tự chứa trên tầng biểu diễn AST-to-MIR ID allocation và MC/LIR backend mà không gây bất kỳ thay đổi nào tới ngữ nghĩa ngôn ngữ Vir hay cú pháp frontend.

## 5. Changes by Component

### `compiler/src/ir/mc/mc.vri`
- **change:** Thêm `ARM64_BLS = 64` và `ARM64_BVC = 65` vào `MCOpcode`.
- **reason:** Hoàn thiện cặp nghịch đảo điều kiện tương ứng cho `BHI` và `BVS`.
- **impact:** Cung cấp đầy đủ các opcode cần thiết cho phép nghịch đảo điều kiện nhảy.

### `compiler/src/backend/codegen.vri`
- **change:** Thêm hàm `arm64_bvc_imm19(cb: CodeBuf, byte_offset: int)`.
- **reason:** Phát sinh instruction encoding `b.vc` chuẩn AArch64 (cond = 0x7).
- **impact:** Cho phép encoder phát sinh mã máy cho `BVC`.

### `compiler/src/ir/mc/mc_printer.vri`
- **change:** Bổ sung in assembly cho `ARM64_BLS` (`b.ls`), `ARM64_BVC` (`b.vc`), `ARM64_CBZ` (`cbz`), `ARM64_CBNZ` (`cbnz`), và định dạng offset cho `STP_OFF`/`LDP_OFF`.
- **reason:** Hỗ trợ đầy đủ việc xuất assembly cho toàn bộ các conditional branch opcodes.
- **impact:** Bảo đảm disassembly và assembly text phát sinh chính xác.

### `compiler/src/ir/mc/mc_verify.vri`
- **change:** Hợp lệ hoá opcode `ARM64_BLS` và `ARM64_BVC` trên kiến trúc ARM64.
- **reason:** Cho phép MCModule chứa hai opcode này vượt qua khâu verification.
- **impact:** MC verification pass thành công cho các module đã relax.

### `compiler/src/ir/mc/mc_module.vri`
- **change:** Thêm và export hàm `mc_function_set_instructions(f: &MCFunction, instructions: i64)`.
- **reason:** Cho phép động cơ relaxation cập nhật danh sách instructions đã mở rộng của function.
- **impact:** Hỗ trợ thay thế instruction vector một cách an toàn.

### `compiler/src/lower/ast_to_mir.vri` & `tests/opt/tail_call_test.vri`
- **change:** Sửa `ast_lower_func(i, child)` tại dòng 115 thành `ast_lower_func(vec_len_rt(mir_funcs), child)`; cập nhật `tail_call_test.vri` chấp nhận nhãn entry block `LBB_2_0`.
- **reason:** Ngăn chặn đụng độ `mir_func_id` (`fid`) giữa các phương thức của `entity` (như `FatStr`) và hàm tự do, tránh việc hai hàm cách nhau `> 1 MiB` phát sinh trùng nhãn `LBB_<fid>_<bid>`.
- **impact:** Mỗi hàm trong `mir_funcs` có `fid` duy nhất; Nhóm 6 đạt 36/36 PASS (100%).

### `compiler/src/backend/mc_encoder_arm64.vri`
- **change:**
  - Thêm `mc_arm64_movz_imm64_bytes(imm)`, `mc_arm64_inst_size(opc)`, `mc_arm64_inst_bytes(ins)`, `mc_arm64_is_cond_branch(opc)`, `mc_arm64_invert_cond_opc(opc)`, `mc_arm64_cond_branch_target(inst)`.
  - Triển khai bảng băm mở `mc_arm64_table_insert` (giữ định nghĩa đầu tiên) và `mc_arm64_table_lookup` với khóa cô lập theo từng hàm `(fi + 1) * 1000000000 + lbl` và giải phóng bộ nhớ `vir_free` sau mỗi vòng lặp.
  - Triển khai động cơ lặp hội tụ `mc_arm64_relax_module(m: &MCModule) -> int` với giới hạn toán học `max_iterations = total_cond_branches + 1`.
  - Cô lập việc resolve branch fixup nội hàm trong `mc_encode_module_arm64` trước khi fallback sang `deferred_branch_fixups`.
  - Hỗ trợ cờ trace `g_arm64_trace_branch_relax` và setter `mc_arm64_set_trace_branch_relax`.
- **reason:** Thực hiện thuật toán relaxation nhánh điều kiện ARM64 với độ chính xác tuyệt đối về kích thước byte đa từ, cô lập nhãn theo hàm và độ phức tạp tối ưu.
- **impact:** Khắc phục hoàn toàn lỗi overflow `imm19` ngay cả trên các chương trình `-O0` nặng trên `20 MiB` machine code.

### `compiler/src/backend/mc_encoder.vri`
- **change:** Export `mc_arm64_relax_module`, `mc_arm64_set_trace_branch_relax`, `mc_arm64_invert_cond_opc`, `mc_arm64_is_cond_branch`.
- **reason:** Cho phép compiler driver và test suites truy cập các hàm relaxation.
- **impact:** Đồng nhất API bề mặt của backend encoder.

### `compiler/src/main/driver/pipeline/step_backend.vri`
- **change:** Trong `virc_backend_build_mc_module`, kiểm tra biến môi trường `VIR_MC_TRACE_BRANCH_RELAX`, thiết lập flag trace và gọi `mc_arm64_relax_module(mc_mod)` trước verification và printing.
- **reason:** Bảo đảm 100% assembly/binary parity; cả đường phát sinh file `.s` lẫn binary thực thi đều áp dụng cùng một logic relaxation.
- **impact:** Loại bỏ mọi sai lệch giữa output assembly và machine code binary.

### `tests/backend_convergence/coverage_manifest.tsv` & `tests/backend_convergence/test_mc_roundtrip.sh`
- **change:** Bổ sung `ARM64_BLS` và `ARM64_BVC` vào bảng quản lý độ bao phủ opcode; tích hợp chạy `test_arm64_branch_relaxation.vri` ở cả 4 mức `-O0`, `-O1`, `-O2`, `-O3` trong `test_mc_roundtrip.sh`.
- **reason:** Đảm bảo toàn bộ 281 opcode và 9 kịch bản relaxation được kiểm toán tự động ở mọi mức tối ưu.
- **impact:** Backend convergence gates kiểm tra tính hợp lệ thành công.

### `tests/backend_convergence/test_arm64_branch_relaxation.vri`
- **change:** Tạo mới test suite chuyên dụng gồm 9 ca kiểm thử toàn diện các khía cạnh của ARM64 branch relaxation.
- **reason:** Cung cấp regression bền vững ngăn chặn hồi quy.
- **impact:** Xác minh 9/9 ca kiểm thử đạt kết quả 100% PASS ở `-O0`..`-O3`.

## 6. Deviations from Plan

No material deviations from the approved plan. Quá trình triển khai tuân thủ tuyệt đối các quyết định kỹ thuật và kiến trúc đã thống nhất trong VIRC-PLN-0063.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| `test_forward_relaxation` (BEQ > 1 MiB $\rightarrow$ BNE + B + LABEL_DEF) | PASS | Instruction count: 265,005; op0: BNE, op1: B, op2: LABEL_DEF; binary encoded |
| `test_backward_relaxation` (BNE backward > 1 MiB $\rightarrow$ BEQ + B + LABEL_DEF) | PASS | Target offset backward > 1 MiB inverted to BEQ + B + LABEL_DEF; binary encoded |
| `test_condition_inversions` (all 12 opcodes & CBZ operand preservation) | PASS | BEQ $\leftrightarrow$ BNE, BGE $\leftrightarrow$ BLT, BGT $\leftrightarrow$ BLE, BHI $\leftrightarrow$ BLS, BVS $\leftrightarrow$ BVC, CBZ $\leftrightarrow$ CBNZ; reg `x5` preserved |
| `test_cascade_expansion` (multi-pass convergence) | PASS | Branch 1 pushes Branch 2 beyond 1 MiB; converged in iteration 2; both relaxed |
| `test_relaxation_tracing` (VIR_MC_TRACE_BRANCH_RELAX) | PASS | Emitted structured log: `relax branch: func=test_trace_kernel, opc=55, site=0, target=1060004, delta=1060004, dir=forward` |
| `test_unresolved_label_fail_closed` | PASS | Missing target label rejected with return code 0; fails closed cleanly |
| `test_multifunc_label_isolation` (duplicate local label IDs across functions) | PASS | `func_alpha` (> 1 MiB) relaxes while `func_beta` (4 bytes) stays unrelaxed |
| `test_printer_parity_after_relaxation` (`print_mc_module` parity) | PASS | Assembly printer serializes relaxed `MCInst` sequence cleanly |
| `test_multiword_uoff_layout_relaxation` (150k `LDR_UOFF` with `uoff = -512`) | PASS | Naive count 600 KB (< 1 MiB), real encoded size 1.2 MB (> 1 MiB); relaxed & encoded cleanly |
| `test_mc_roundtrip.sh` (281 opcode coverage manifest & `-O0`..`-O3` relaxation suite) | PASS | All 281 opcodes verified; 9 relaxation tests pass across `-O0`, `-O1`, `-O2`, `-O3` |
| `./bin/virc -O0 compiler/generated/virc.vri -o /private/tmp/virc_o0` | PASS | 3,118 functions lowered, 4 branches > 1 MiB relaxed (up to `delta=2,493,200`), `20,495,984` bytes code emitted, `/private/tmp/virc_o0 --version` -> `2026.2.17 (self-hosted)` |
| Full test suite `./run_tests.sh min` | PASS | 877 PASS / 37 FAIL (37 lỗi cũ đã biết, zero regression; §5 16/16, §6 4/4, §14 10/10) |
| Stage 2 == Stage 3 fixed point check | PASS | `cmp /private/tmp/virc_stage2 /private/tmp/virc_stage3` returns 0 (`4,624,360` bytes machine code, `5,220,463` bytes Mach-O binary) |

### Regression & Fixed Point
- Compiler calendar version được bump chính quy lên `2026.2.17` qua `tools/bump_virc_version.py --bump-internal VIRC-ISS-0081 --official-baseline 2026.2`.
- Generated source `compiler/generated/virc.vri` được đồng bộ qua `tools/sync_virc.py`.
- Rebuild Stage 2 và Stage 3 xác nhận tính tái lập điểm bất động tuyệt đối (`cmp stage2 stage3 == 0`, `4,624,360` bytes machine code). Binary `bin/virc` đã được cập nhật bản build Stage 3 chính thức.

### Label-key collision repair follow-up — 2026-10-18

- CONFIRMED red: the new `test_scoped_label_key_collision` fails on the old
  arithmetic key representation. Label `2000000001` in the first function
  aliases `(function 2, label 1)`, hiding a forward branch with delta `1060004`.
  Log: `/private/tmp/vir-0081-key-red.log` (test exit 1).
- Repair: `mc_arm64_table_insert` and `mc_arm64_table_lookup` retain full
  `(scope_id, label_id)` fields in 16-byte key records. Hash collisions use
  open addressing and full pair equality; neither field is truncated or packed.
  Scope 0 retains the existing first-match module fallback, while one-based
  function indices preserve local-label preference.
- Allocation remains sized from the label count. Existing normal/error cleanup
  frees the same key allocation after each iteration. Hashing uses XOR and a
  capacity mask, without arithmetic overflow from multiplying a label ID.
- CONFIRMED green: the added control and formerly failing case both relax and
  encode successfully; focused suite now has 10 cases. Initial green log:
  `/private/tmp/vir-0081-key-green.log` (exit 0).
- Version remains `2026.2.17`, already allocated once to VIRC-ISS-0081. This is
  completion of the same reopened issue, not a second issue/version bump.
- Final native verification: 10/10 cases pass at each of O0, O1, O2 and O3
  using the freshly rebuilt compiler. The added case covers label `42` as a
  control, label `3` to force ordinary open-addressing hash collisions, and
  label `2000000001` to reproduce the old module/scoped identity collision.
  Logs: `/private/tmp/vir-0081-pair-test-o{0,1,2,3}.log`.
- The existing MCModule roundtrip/mutation suite and the expanded 10-case
  relaxation suite also pass through `tests/backend_convergence/test_mc_roundtrip.sh`
  (`/private/tmp/vir-0081-pair-roundtrip.log`, exit 0).
- Rebuilt Stage 2, Stage 3, and installed `bin/virc` are byte-identical:
  SHA-256 `40a6f4efa27901c29d60a4562cd54f8135176373427b830489149f99f1db8658`.
  Metadata, generated-source sync, and installed-binary version-policy checks
  all pass. The previous installed binary is recoverable at
  `/private/tmp/vir-0081-pre-pair-virc`.
- An initial broad run with the compiler executable outside its toolchain
  layout produced extra E2120 errors from native child runners that did not
  inherit `VIR_SYSROOT`. That invocation is not used as regression evidence.
  The same bytes are verified inside `bin/.virc-0081-pair-verify` for the
  correctly laid-out integration run; the PRE/loop runner then resolves its
  toolchain successfully.
- Final correctly laid-out run:
  `VIRC=./bin/.virc-0081-pair-verify ./run_tests.sh min` exited 1 with
  **877 PASS / 37 FAIL / 914 total**
  (`/private/tmp/vir-0081-pair-layout-min.log`). The verification binary is
  byte-identical to installed `bin/virc`; the temporary copy was removed after
  the run; reproduce with `VIRC=./bin/virc ./run_tests.sh min`. Group 1 is
  14/14, Group 4 is 133/133, Group 5 is 16/16, Group 6 is 4/4, and Group 14 is
  10/10. Remaining failures are distributed as Group 3: 2, Group 26: 29,
  Group 27: 4, Group 28: 2. Matching earlier totals does not establish the root
  cause of each failure; this report does not claim a green global suite.
- Pair-key repair verification is complete for the reproduced defect:
  original external audit and durable regression both now relax and encode
  correctly on installed `bin/virc`. Overall VIRC-ISS-0081 remains VERIFYING
  because its broader closure criteria remain incomplete.

### Stable-layout range validation and executable parity — 2026-10-18

- CONFIRMED: the former provisional `imm26_delta = delta - 4` guard used
  offsets from different layouts. For a forward conditional, both the target
  and the inserted long-B site move four bytes, so that subtraction could
  accept an actual displacement of `134217728`. Later expansions could also
  move an already-created B beyond its signed range.
- Repair: removed that provisional guard. At the stable iteration,
  `mc_arm64_validate_long_branches` checks every unconditional B against the
  final scope/label table before it is freed. Missing or out-of-range targets
  return failure with function, opcode, site, target, delta and direction.
  The mathematical iteration bound is unchanged; no arbitrary padding limit
  or veneer range is introduced.
- Durable full-layout fixtures use shared 24-byte load instructions to model
  approximately 128 MiB without allocating a code buffer. Forward deltas
  `134217724` / `134217728` and backward deltas `-134217728` / `-134217732`
  respectively accept / reject. Command:
  `<compiled test_arm64_branch_relaxation> --imm26 <0..3>`.
  Initial O0 evidence: `/private/tmp/vir-0081-boundary-{0,1,2,3}.log`.
- The normal unit suite now has 12 cases: prior 10 plus exact imm19/imm26
  patch boundaries (both signed limits, outside limits, unchanged word on
  rejection) and stable-layout rejection of an unresolved unconditional B.
- Added `test_arm64_branch_execution.sh`, called by `test_mc_roundtrip.sh` on
  Darwin arm64. A native Vir fixture generates both raw encoded text and
  printed assembly for 48 cases at each optimization level: all 12 predicates,
  both outcomes, both directions, each exceeding imm19. Clang embeds the raw
  bytes unchanged via `.incbin` and separately assembles the printer output;
  `otool` extracts nonempty object text for byte-exact comparison. Both objects
  are linked and executed; expected exits are 41 (not taken) and 42 (taken),
  with an execution timeout. Full-layout boundary checks are part of this gate.
- CONFIRMED red: case 0 showed native/printer text mismatch because the printer
  had no `ARM64_MOVK` case and emitted only an error comment. Added canonical
  `movk` printing with its explicit immediate/shift operands. Red evidence:
  `/private/tmp/vir-0081-runtime-parity.log`; generated objects/text retained at
  `/private/tmp/vir-arm64-branch-execution.TgLgg3/`.
- Scope limitation: these are real executions of encoded MC and separately
  assembled MC, not proof of compiler-driver convergence. Direct source
  inspection confirms Mach-O/ELF still discard `enc_mod` for output and invoke
  legacy LIR emitters. Reused/reopened VIRC-ISS-0073 (TRIAGED), with reciprocal
  links and a correction to its accepted historical report. No duplicate ISSUE.
- Fresh self-host verification completed after both repairs: Stage 2 and
  Stage 3 each report `4626016` bytes machine code and are whole-file identical
  after normalizing the ad-hoc signing identifier to `virc`. Installed
  `bin/virc` is the same binary, SHA-256
  `440f96c83c13407f7afa8736cccb3ee4b53c7f3ced496cc99eee8e47588f0ff2`.
  Rebuild commands use `-O1 compiler/generated/virc.vri`; the stage-2 executable
  outside the toolchain layout receives explicit
  `--sysroot /Users/gengyang/Vir-3.0` for stage 3. Build logs:
  `/private/tmp/vir-0081-final-stage{2,3}.log`. The previous pair-key-only
  installed binary is preserved at `/private/tmp/vir-0081-pre-final-virc`.
- The expanded 12-case unit suite passes at all four optimization levels
  using that final compiler; evidence is the four successful unit-suite
  completions in `/private/tmp/vir-0081-final-roundtrip.log`. Generated-source,
  version metadata and installed version-policy checks pass; no additional
  version increment was allocated for this continuation.
- Final canonical gate:
  `VIRC=./bin/.virc-0081-final-verify bash tests/backend_convergence/test_mc_roundtrip.sh`
  exited 0 (`/private/tmp/vir-0081-final-roundtrip.log`). It verifies the
  281-row coverage manifest and native MC roundtrip/mutations, all 12 unit
  cases at each of O0–O3, **192 executable branch cases with byte-exact
  encoder/assembled-printer text parity and 384 successful executions**, and
  **16 full-layout imm26 boundary cases** (four per optimization level).
  Reproduce with installed `VIRC=./bin/virc`; the temporary identical compiler
  copy was removed after both integration runs completed. This final clean
  invocation, not the exploratory gate edited while running, is the accepted
  shell-gate evidence.

### Triage of the previously recorded 37 minimum-suite failures

The following diagnostics were independently reproduced with installed
2026.2.17 using `./bin/virc <fixture> --check --json`; they establish where the
tests stop, not an unverified deeper root cause:

- Group 3 (2): canonical `compiler/src/entry.vri` ingestion reports E2115 at
  `compiler/src/semantic/semantic.vri:22` (mixed include/import). The backend
  convergence gate stops in Q8 fixture compilation before the MC roundtrip gate.
- Group 26 (29): AI-001/003/017 and Q80-001/005 report E2001 in semantic
  analysis (AI/Q8 also have follow-on diagnostics such as E3023). AI-036 expects
  E3020 but receives E2001; Q80-003 expects E3014 but receives E2001. These seven
  manifest failures repeat at four optimization levels (28), plus one Q8
  assembly contract failure. They do not demonstrate a kernel execution defect.
- Group 27 (4): MEM-CFG-003, MEM-CLEAN-002, MEM-CLEAN-004 and MEM-BOR-EDGE-010
  each fail semantic analysis with E2001, before machine emission.
- Group 28 (2): VPS full-consumption probe fails compilation with E3007 at
  `tests/strict_v2/vps_parser_compile_probe.vri:7`; this run does not exercise
  malformed-pattern runtime rejection. The filter script successfully selects
  28 and 3 tests in its first two cases, then aborts under `set -e` in case 3:
  its selection is 43 tests, 42 PASS / 1 FAIL (MEM-CFG-003 compilation).
  That result is not evidence of wrong filter selection. Log:
  `/private/tmp/vir-0081-triage-filter-selection.log`.

Detailed local evidence is in `/private/tmp/vir-0081-triage-*.json` and
`/private/tmp/vir-0081-triage-{vps,filter,filter-selection}.log`. No unrelated
frontend/stdlib changes were made to force a green aggregate.

Final rerun with the repaired compiler in its proper toolchain layout:
`VIRC=./bin/.virc-0081-final-verify ./run_tests.sh min` exited 1 with
**877 PASS / 37 FAIL / 914 total**. The temporary compiler has the same bytes
as installed `bin/virc`; reproduce with `VIRC=./bin/virc ./run_tests.sh min`.
Log: `/private/tmp/vir-0081-final-min.log`. Failure distribution remains
Group 3: 2, Group 26: 29, Group 27: 4, Group 28: 2. Sorting and comparing the
ANSI-stripped individual failed contract/test rows against
`/private/tmp/vir-0081-pair-layout-min.log` yields no differences (`diff` exit
0). Thus this run adds no new reported failing rows, but is still a failed
global regression gate. The backend convergence aggregate stops before its
MC roundtrip command; the expanded roundtrip/execution gate is run separately
and is not assumed to have executed merely because the minimum suite ran.

## 8. Acceptance Criteria

- [x] Chẩn đoán rõ ràng function, opcode, site, target, direction và byte delta khi branch vượt giới hạn.
- [x] Relax toàn bộ MC `B.cond`, `CBZ` và `CBNZ` ngoài `imm19` mà không đổi observable behavior của taken và not-taken paths.
- [x] Layout/fixup chạy tới fixed point với termination bound (`total_cond_branches + 1`) và có test nơi một expansion đẩy branch kế tiếp vượt range (cascade test pass) cùng test chỉ thị đa từ (`test_multiword_uoff_layout_relaxation`).
- [x] Trường hợp long branch vượt `imm26` có fail-closed diagnostic đầy đủ; không truncate immediate.
- [x] Fixture pass ở `O0`, `O1`, `O2`, `O3` và cho cùng observable output.
- [x] Compiler-driver binary và assembly/object paths dùng cùng policy và đạt parity theo `VIRC-ISS-0073`; current .18 evidence is in section 14, distinct from the historical MC-only gate.
- [x] Focused ARM64 backend tests and repository minimum regression suite pass: final min 914 PASS / 0 FAIL / 914, exit 0; section 15 supersedes failed baselines.
- [x] Generated compiler source được sync; final consecutive self-host stage5/stage6 are whole-file identical (5,113,900 bytes code; SHA-256 in section 15).

## 9. Known Limitations

- Mô hình inverted conditional branch kết hợp `ARM64_B` hỗ trợ khoảng cách nhảy tối đa $\pm 128$ MiB trong phạm vi hàm. Đối với các hàm có kích thước cực đại vượt quá 128 MiB (vượt cả tầm với của `imm26`), compiler sẽ dừng và thông báo lỗi fail-closed rõ ràng thay vì làm sai lệch con trỏ lệnh.

## 10. Remaining Work

None for ISS-0081 or the linked ISS-0082 fixture correction. Broader Linux x86
startup/data relocation/runtime qualification remains in ISS-0073, and fresh
Linux x86 allocator throughput qualification remains in ISS-0040. macOS native
success and x86 byte/structural checks do not waive those independent criteria.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0081` — Issue nguồn.
- `VIRC-PLN-0063` — Plan thực hiện.
- `VIRC-ISS-0073` — Chuẩn hoá assembly/binary backend parity.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-18 | Accepted final closure evidence: canonical min 914/914, exit 0; backend aggregate 632 text comparisons/444 executions/16 imm26 boundaries at O0–O3; final O0 large compiler build/run; memory 149/149 independently at O0/O2; unchanged performance budget passes; whole-file stage5/stage6 fixed point installed. READY_FOR_CLOSE for ISS-0081 and ISS-0082; broader Linux/backend/allocator qualification remains tracked by ISS-0073/0040. |
| 2026-10-18 | User requested completion of the remaining global gate. Added section 15 for corrective MC intrinsic/allocator/PC32 implementations and VPS fixture repair under existing ISS-0073/0040/0082; earlier 900/914 run remains a historical failed baseline, no thresholds or language specs weakened. Final self-host/min verification pending. |
| 2026-10-18 | Current canonical min finished, exit 1: 900/914 PASS, 14 FAIL. Backend/parity acceptance was met; global regression acceptance remained unmet, so the historical conclusion required follow-up and ISS-0081 remained VERIFYING. Source/binary input hashes unchanged throughout; linked current .18 fixed-point report and existing remaining-failure owners. |
| 2026-10-18 | Current .18 backend aggregate passed through canonical min group 3: 12 unit cases per O0–O3, 624 exact-text comparisons, 444 executions and 16 imm26 layout boundaries. Current driver parity criterion satisfied; min aggregate still pending. |
| 2026-10-18 | Started current .18 verification after subsequent driver convergence and dependency cleanup: retain historical .17 evidence, verify current driver paths, rerun canonical min and O0 large compiler build; results recorded separately in section 14. No compiler change or repeated patch bump. |
| 2026-10-18 | Initial verification report, accepted and verified against Stage 3 binary |
| 2026-10-18 | Added exact multi-word instruction layout sizing (`mc_arm64_inst_bytes`), per-function label isolation, unique `mir_func_id` allocation (`ast_to_mir.vri`), 9-case relaxation suite across `-O0`..`-O3`, `-O0` self-hosted compiler build verification (`20,495,984` bytes code), `./run_tests.sh min` (877 PASS / 37 FAIL), and Stage 2 == Stage 3 fixed-point parity (`4,624,360` bytes machine code). |
| 2026-10-18 | Corrected current closure conclusion after a confirmed arithmetic key collision; added full scope/label pair identity and a durable red/green regression, preserved earlier accepted snapshot context, and marked the minimum-suite gate unmet instead of calling 37 failures PASS. |
| 2026-10-18 | Verified the pair-key repair with 10/10 cases at each of O0–O3, a hash-collision control, byte-identical rebuilt Stage 2/Stage 3/installed compiler, synchronized 2026.2.17 metadata, and correctly laid-out minimum suite 877/914 (37 FAIL). Historical conclusion still required follow-up for overall issue closure. |
| 2026-10-18 | Linked VIRC-ISS-0073 |
| 2026-10-18 | Added stable-layout imm26 validation, exact signed-boundary/full-layout regressions and executable MC encoder/printer parity gate; repaired missing MOVK printing. Verified 12 unit cases at O0–O3 and a rebuilt/installed whole-file self-host fixed point. Reopened existing ISS-0073 for confirmed Mach-O/ELF LIR bypass and recorded diagnostic-level triage of the 37 minimum-suite failures without attributing frontend stops to kernel execution. |
| 2026-10-18 | Completed the final 914-test minimum rerun on the rebuilt compiler: 877 PASS / 37 FAIL, with an identical sorted set of failed test/contract rows to the preceding pair-key verification run. Kept the global gate unmet and ISS-0081 VERIFYING. |
| 2026-10-18 | Final canonical MC roundtrip gate exited 0: 12/12 unit cases at each O0–O3, 192 exact-text executable branch parity cases / 384 executions, and 16 full-layout imm26 boundaries. Removed only its temporary identical compiler mirror after both verification runs finished; historical overall conclusion still required follow-up. |

| 2026-10-18 | Linked VIRC-RPT-0017 |
| 2026-10-18 | Linked VIRC-ISS-0082 |
| 2026-10-18 | Linked VIRC-ISS-0040 |
| 2026-10-18 | Linked VIRC-PLN-0055 |
| 2026-10-18 | Linked VIRC-PLN-0027 |
## 14. Current installed compiler revalidation

Evidence is retained under `scratch/vir-0081-verify.hkml0u/` rather than relying
on the earlier temporary-directory logs. Input hashes are in inputs.sha256.
Installed compiler is 2026.2.18, SHA-256
`5d33487715d3580e7aa634c4ae897ce523af7aae449a2201500cf3014677cb9f`;
generated source SHA-256
`ffb17d80d04a46932736de2754eee05708016bccbe9280741377871e8791acb6`.
The .17 patch already allocated to this ISSUE is not allocated again: this
continuation changes verification/governance only. Version policy and canonical
metadata/generated-source checks pass on installed .18.

CONFIRMED current driver differs from the historical bypass snapshot above:
virc_backend_build_mc_module relaxes ARM64 before assembly printing; executable
emission builds the same MC representation, calls mc_encode_module, and passes
enc_mod to Mach-O/ELF/PE writers. Source inspection alone is not runtime parity
evidence; the canonical gate is being rerun below.

An initial standalone `test_mc_roundtrip.sh` passed MC roundtrip/mutations and
unit suites at O0–O2, then was intentionally terminated (exit 143) during the
O3 build to avoid duplicating the same gate inside the full min run. Its partial
roundtrip.log is not accepted as a completed gate or a compiler failure.

Current verification commands:

- `./run_tests.sh min` (min.log), includes the complete backend convergence,
  relaxation, executable encoder/printer and real-driver parity gate in group 3.
  Completed with exit 1: **900 PASS / 14 FAIL / 914 total**, group 3 87/87 PASS.
- `VIR_MC_TRACE_BRANCH_RELAX=1 ./bin/virc -O0 compiler/generated/virc.vri
  -o scratch/vir-0081-verify.hkml0u/virc-o0` (compiler-o0.log), rechecks the
  real large-program trigger. Build exits 0: 3,133 functions, 21,053,960 bytes
  machine code. Four forward branches relax, deltas 2,062,848 / 1,152,964 /
  2,493,240 / 1,306,332 bytes in the ARM64 and x86-64 LIR-to-MC functions.
  After ad-hoc signing with identifier virc, the built O0 compiler executes
  --version successfully (2026.2.18) and compiles tests/vri/test_add.vri with
  explicit absolute sysroot; its executable prints the expected 1 and exits 0.
  Logs: o0-version.log, o0-consumer-build.log, o0-consumer.out. This O0 binary
  is not compared byte-for-byte against the installed O1 binary.

Current backend aggregate in min.log is PASS: ownership manifest, roundtrip and
mutation checks, 12 unit cases at each O0–O3, and the complete native execution
gate. That gate covers 624 byte-exact object-text comparisons (156 per level),
444 successful executions (111 per level), and 16 full-layout imm26 boundary
cases. The execution total includes seven real-driver fixtures built both as
native binaries and assembled printer output at every level, plus provider
startup and 48 taken/not-taken forward/backward branch cases per level.
Thus current source connectivity is supported by executed parity evidence,
not inferred from MC-only tests.

Current failed rows, from min.clean.log:

- ISS-0073 (12): six float-to-integer trap fixtures; x86 function-pointer spill
  oracle; await output; CLZ/CTZ/POPCNT output; MEM-ARENA-BULK-001,
  MEM-RISCV-001 and MEM-BULK-001. Their existing causal triage is retained;
  this verification makes no new unsupported root-cause claim.
- ISS-0040 (1): performance scaling/arena throughput/native structure aggregate.
- ISS-0082 (1): VPS full-token-consumption fixture compilation.

All eight source/binary input hashes compare unchanged after the suite. Sync,
metadata and installed-version policy checks pass. Current installed .18
self-host fixed-point evidence is already accepted in linked VIRC-RPT-0017;
this continuation did not change/rebuild the installed compiler or allocate a
second ISSUE patch. The separately built O0 verification binary remains here.

No failure is attributed to branch relaxation by this run, but that does not
waive the explicitly required global-green criterion. At this snapshot follow-up remained required
and VERIFYING until that criterion passes; no duplicate ISSUE or closure.

## 15. Corrective implementation to finish the global gate

Following the user request to finish, the 14 failing rows from section 14 are
addressed under their existing owners. No new ISSUE, language-spec edit, ABI
change or direct LIR byte-emission fallback is introduced.

- ISS-0073: ARM64 MC selection now emits signed float-to-integer range/NaN
  checks and trap labels, explicit await-result forwarding for the existing
  synchronous ABI, 8-byte/byte-tail bulk copy/set, native CLZ/RBIT and bounded
  word-popcount. New CLZ/RBIT opcodes have verifier/encoder/printer mappings and
  byte-parity cases, including register 31 as XZR. RISC-V arena operations fail
  closed with E-RISCV-UNSUPPORTED. This does not claim complete async scheduling
  semantics or new unsigned-conversion semantics.
- ISS-0073 x86: internal PC32 function-address sites are patched from exact
  function offsets, removed from deferred relocations and range-checked. A
  native MC regression checks exact forward/backward target identity before
  spilling; the CLI oracle checks relocated RIP-relative LEA and its frame
  spill instead of mandating obsolete movabs. The shared SysV provider emits
  runtime bytes only; no legacy user-LIR selector is reconnected. Unknown ELF
  direct calls fail closed. Linux x86 execution/all data-relocation/startup
  qualification remains in the broader ISS-0073, not inferred from objdump.
- ISS-0040: checked bump allocation is selected into MC before both output
  consumers. The hot path has two loads, one paired header store and one bump
  store; cold growth calls the existing provider. Structural count changed
  from three stores including growth to the outlined hot segment's two, not a
  relaxed performance budget. Timing budget stays 1.20x; header, alignment,
  capacity/overflow paths and growth contracts are retained.
- ISS-0082: explicit `let pattern` shadows the included namespace legally;
  parser consumption and binding diagnostics are unchanged. Full VPS shell
  gate passes.

Focused intermediate evidence in this directory: memory-corrective.log is
149/149 PASS; group11-corrective.log is 78/78 PASS; mc-corrective.log proves the
initial forward PC32 regression; structure-corrective-layout.log and
perf-corrective-layout.log pass the native gates. Six signed float trap probes
exit 133, bulk fixtures print their expected 42 and 1/255/99/42, and bit/await
outputs are restored. Later controls add unsigned positive cast preservation,
zero/top-bit/full-word bit counts and backward PC32 coverage before final min.

An outside-bin intermediate compiler gave E2120 in native child processes that
do not preserve the sysroot environment. That perf-corrective.log/group4 run
is not product-regression evidence. Repeating with an identical temporary
toolchain-layout compiler (bin/.virc-0081-corrective-verify) passes performance,
structure, memory and UFCS. Original bin/virc is not overwritten during these
intermediate checks.

Compiler version remains 2026.2.18: ISS-0081 already owns patch .17, the reopened
ISS-0073/0040 already have their one ledger allocation, and fixture-only
ISS-0082 does not allocate a compiler patch. Reopened completion does not count
the same ISSUE twice. Final source sync, version policy, whole-file fixed point
and fresh canonical min are still required before closing ISS-0081.

Final frozen-source checks completed so far: consecutive self-host generations
`virc-closure-stage5` and `virc-closure-stage6` are whole-file byte-identical
(`cmp` exit 0), both with SHA-256
`d2175a0ab28f886b17acabd28ebcaa159165f7b85294356450a4ddd127e41d60`
and 5,113,900 bytes code after identical ad-hoc signing. The preceding
intermediate generations were not used to assert convergence. Final native
memory runs independently pass 149/149 at O0 and 149/149 at O2 with zero
failures/blocked cases (`memory-final-o0.log`, `memory-final-o2.log`). Input
hashes are frozen in `closure-final-inputs.sha256`; final min uses the exact
stage5 binary mirrored inside `bin/` to preserve toolchain/sysroot discovery.
The original installed compiler remains untouched while this suite runs.

The frozen final compiler also rebuilds the entire generated compiler at O0:
3,134 functions, 21,755,132 bytes code, exit 0 (`final-o0.log`). Trace captures
four forward relaxations, with deltas 2,657,600, 1,685,548, 2,493,240 and
1,306,332 bytes. The resulting `virc-final-o0` reports 2026.2.18, compiles
`tests/test_intrinsics.vri` at O0 and its output exactly matches all 11
EXPECT lines (including zero/full-word/top-bit cases), exit 0. This supersedes
the pre-correction 3,133-function O0 build in section 14 as current large-input
verification; the earlier measurement remains historical evidence.

### Final closure result

`VIRC=./bin/.virc-0081-closure-verify ./run_tests.sh min` completed with exit 0:
**914 PASS / 0 FAIL / 914 total** (`min-final.log`). All 31 groups pass,
including group 3 87/87, group 4 133/133, group 11 51/51, group 22 3/3,
group 26 217/217, group 27 154/154 and group 28 9/9. The final run contains
the complete VPS malformed/valid gate and native filter diagnostics; no tests
were removed and no timing budget was increased.

The group-3 backend aggregate passes all 12 relaxation unit cases at each
O0–O3, 632 exact-text comparisons (80 memory + 30 opcode + 48 branch cases
per level), 444 native executions and 16 full-layout imm26 boundaries. The
local x86 PC32 regression checks both forward/backward target addresses and
frame spilling. Full generated-source and modular-entry compiler ingestion
both build executable compilers successfully.

The final group-27 throughput and structure gate passes at its original 1.20x
budget, alongside 149/149 memory cases; independent O0/O2 memory runs also
pass. This closes the observed macOS allocation regression, not an unexecuted
Linux x86 performance acceptance. Docker CLI is installed but its configured
Colima socket does not exist, and no qemu-x86_64 runner is present. Do not
claim new Linux x86 runtime/performance qualification: ISS-0073 remains
IMPLEMENTING and ISS-0040 remains VERIFYING for those tracked criteria.

After the suite ended, all 17 frozen input hashes were checked unchanged and
the prior installed hash was verified before replacement. The original binary
is preserved as `bin-virc-before-closure` in the evidence directory. Installed
`bin/virc` is exactly stage6 and the tested stage5 mirror, SHA-256
`d2175a0ab28f886b17acabd28ebcaa159165f7b85294356450a4ddd127e41d60`,
version 2026.2.18. Sync/version metadata checks pass. The once-per-issue version
allocations are retained, not incremented again for reopened work. No language
specification was changed; syntax/ownership/module and native-verification
skills directed canonical fixture declarations, MC ownership and native gates.

Post-install smoke: installed `bin/virc` compiles/runs the intrinsic probe and
matches all 11 EXPECT lines exactly. Temporary verification mirrors were moved
out of `bin/` into this retained evidence directory as
`bin-mirror-closure-completed` and `bin-mirror-corrective-completed`; no reader
was active and their bytes remain recoverable. Final registry check, VPS
validation (357 production/3 example papers), sync/version metadata checks and
`git diff --check` pass. ISS-0081 and ISS-0082 passed RESOLVED validation before
being CLOSED; PLN-0063 is COMPLETED. No duplicate ISSUE was created.
