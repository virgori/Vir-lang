---
id: "VIRC-ISS-0081"
type: "ISSUE"
domain: "VIRC"
title: "ARM64 MC encoder lacks conditional-branch relaxation for out-of-range imm19 targets"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-17"
updated: "2026-11-17"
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
    - "VIRC-ISS-0082"
    - "VIRC-ISS-0109"
  plans:
    - "VIRC-PLN-0063"
  reports:
    - "VIRC-RPT-0081"
supersedes: null
superseded_by: null
tags:
  - "arm64"
  - "branch-relaxation"
  - "imm19"
  - "o0"
  - "codegen"
---

# VIRC-ISS-0081 — ARM64 MC encoder lacks conditional-branch relaxation for out-of-range imm19 targets

## 1. Summary

Final closure verification (2026-10-18): all acceptance gates now pass.
Canonical min is 914/914 PASS, exit 0. The installed 2026.2.18 compiler matches
consecutive self-host stage5/stage6 at SHA-256
`d2175a0ab28f886b17acabd28ebcaa159165f7b85294356450a4ddd127e41d60`.
Current O0 self-build: 3,134 functions, 21,755,132 bytes code, four relaxed
branches up to 2,657,600 bytes; the resulting compiler builds/runs an exact
11-line intrinsic probe. Full backend aggregate and O0/O2 memory gates pass.
See accepted VIRC-RPT-0081 section 15, READY_FOR_CLOSE. The revalidation below
is the preserved pre-correction failed baseline, not the latest status.

Historical pre-correction revalidation (2026-10-18): the original overflow and pair-key defects
are repaired. On installed 2026.2.18, the large O0 compiler build succeeds
(3,133 functions, 21,053,960 bytes code); four branches up to 2,493,240 bytes
are relaxed and the resulting compiler executes and compiles a passing test.
The current driver consumes encoded MC for native executables, unlike the
historical bypass snapshot. Canonical min rerun exits 1, 900/914 PASS with 14
failures under linked ISS-0073, ISS-0040 and ISS-0082. Retain VERIFYING because
the required full regression gate is not green. The canonical
backend aggregate now passes: all 12 unit cases per O0–O3, 624 exact-text
comparisons, 444 executions and 16 full-layout imm26 boundaries. See accepted
VIRC-RPT-0081 section 14 and retained scratch/vir-0081-verify.hkml0u evidence.
The description below records the original failure, not the current behavior.

ARM64 MC encoder từ chối một chương trình Vir hợp lệ khi đích của conditional
branch vượt miền signed `imm19` đã scale theo 4 byte, tức khoảng `-1 MiB` đến
`+1 MiB`. Encoder hiện chỉ kiểm tra range trong bước fixup rồi abort; nó không
relax branch thành một chuỗi long-branch tương đương.

Lỗi đã tái hiện khi build I Ching server ở `O0`. Cùng source pass ở `O1`, `O2`
và `O3`, cho thấy optimization đang vô tình giữ code layout trong range chứ
không phải là điều kiện hợp lệ của chương trình.

## 2. Context

Trên AArch64, `B.cond`, `CBZ` và `CBNZ` dùng immediate 19-bit theo đơn vị 4
byte. Khi target nằm ngoài range, backend phải chọn một sequence có reach xa
hơn, thí dụ đảo điều kiện để nhảy qua một unconditional `B imm26`, hoặc dùng
veneer tương đương.

`compiler/src/backend/mc_encoder_arm64.vri` hiện thu branch site, label và width
rồi resolve sau khi encode module. `arm64_patch_pc_relative()` hỗ trợ width 26
và 19, nhưng width 19 ngoài range chỉ in diagnostic rồi trả failure. Vì độ dài
instruction stream có thể thay đổi khi relax branch, lời giải phải sở hữu layout
và fixup tới trạng thái ổn định thay vì chỉ patch một lần trên layout cũ.

Issue này theo dõi correctness của ARM64 MC encoding. Nó không thay đổi Vir
language semantics và không thuộc thuật toán gieo quẻ của ứng dụng tái hiện.

## 3. Expected Behavior

- Chương trình hợp lệ phải build được trên ARM64 bất kể chọn `O0`, `O1`, `O2`
  hay `O3`, nếu không có giới hạn tài nguyên khác được chẩn đoán rõ ràng.
- Conditional branch ngoài `imm19` phải được relax thành sequence tương đương,
  ví dụ inverted condition tới local skip rồi `B imm26` tới target xa.
- Relaxation phải bao phủ mọi conditional opcode dùng `imm19`, gồm các biến thể
  `B.cond`, `CBZ` và `CBNZ` mà MC encoder hỗ trợ.
- Layout/fixup phải lặp có giới hạn tới fixed point để branch expansion không
  làm một branch khác vượt range mà không được xử lý.
- Assembly và executable paths phải có cùng semantics và diagnostic policy,
  phù hợp boundary của `VIRC-ISS-0073`.
- Chỉ fail khi ngay cả long-branch/veneer hợp lệ cũng không thể biểu diễn; khi
  đó diagnostic phải nêu function, opcode, site, target và byte delta.

## 4. Actual Behavior

`arm64_patch_pc_relative()` kiểm tra `delta < -1048576` hoặc
`delta > 1048572` cho width 19. Nếu đúng, nó in:

```text
mc_encoder_arm64: error: branch target exceeds imm19 range
```

rồi trả `0`. Module encoder lập tức trả `0 as EncodedModule`; driver tiếp tục
báo `E-CODEGEN-EMPTY`. Không có branch relaxation, island hoặc veneer trong
đường fixup này.

## 5. Reproduction

Trên macOS ARM64, từ repository `iching-vir`:

```sh
python3 tests/test_server_transport.py \
  --compiler /Users/gengyang/Vir-3.0/bin/virc_stage2 \
  --opt-levels all
```

Observed ngày 2026-10-17:

```text
O0: mc_encoder_arm64: error: branch target exceeds imm19 range
O0: virc: error [E-CODEGEN-EMPTY]: target backend emitted no machine code
O1: PASS (276/276)
O2: PASS (276/276)
O3: PASS (276/276)
```

Focused casting suites pass ở cả `O0`–`O3`; trigger đã quan sát là build server
lớn ở `O0`, không phải phân phối/xác suất của thuật toán gieo quẻ.

## 6. Evidence

- CONFIRMED: compiler tái hiện là `virc 2026.2.11`, file
  `bin/virc_stage2`, SHA-256
  `436951d0fe9c725218a2f81914c6bd15709a0d835543314bc5bb1e81a4697b23`.
- OBSERVED: input server dài `53,359` byte; sau preprocess là `1,036,745` byte,
  `180,178` tokens và `1,640` functions được lower trước khi ARM64 MC encoding
  thất bại.
- CONFIRMED: `compiler/src/backend/mc_encoder_arm64.vri`, function
  `arm64_patch_pc_relative()`, lines 62–74 trong checkout được audit, encode
  `imm19` khi còn range và fail ngay khi vượt range.
- CONFIRMED: cùng file ghi các `B.cond` và `CBZ`/`CBNZ` fixup với width 19, rồi
  resolve toàn bộ branch labels ở cuối module mà không có relaxation pass.
- CONFIRMED: ba nguyên nhân gốc rễ kết hợp đã được xác định khi kiểm toán toàn bộ pipeline:
  1. Thiếu bước branch relaxation lặp hội tụ cho `B.cond`, `CBZ`, `CBNZ` vượt ngưỡng signed `imm19` ($\pm 1$ MiB).
  2. Các chỉ thị truy cập bộ nhớ frame/offset lớn (`ARM64_LDR_UOFF`, `ARM64_STR_UOFF` với `uoff < -256` hoặc `uoff > 32760`, và `ARM64_LDR_Q_UOFF`, `ARM64_STR_Q_UOFF` khi unaligned/âm) phát sinh từ 8 đến 24 bytes mã máy trong `codegen.vri`, khiến ở `-O0` thân các hàm lớn (`lir_func_to_mc_arm64`, `lir_func_to_mc_x86_64`) nở ra tới 1.2–2.5 MiB và đẩy khoảng cách nhảy vượt `imm19`.
  3. `compiler/src/lower/ast_to_mir.vri:115` truyền chỉ số AST `i` thay vì `vec_len_rt(mir_funcs)` cho hàm tự do trong khi method của `EntityDef` dùng `vec_len_rt(mir_funcs)`, dẫn tới đụng độ `mir_func_id` (`fid`) và nhãn `fid * 10000 + bid` giữa các hàm cách nhau `> 1 MiB` khi tra cứu label toàn module.
- OBSERVED: direct LIR codegen còn có diagnostic riêng `FATAL: ARM64
  conditional branch out of range (+/-1MB)` trong
  `compiler/src/lower/lir_codegen/emit_func.vri`, vì vậy fix phải xét parity và
  tránh thêm một implementation lệch nhau.

## 7. Scope

### Affected

- ARM64 MC conditional-branch encoding và label fixups;
- `B.cond`, `CBZ`, `CBNZ` và các opcode width-19 tương đương;
- code layout (tính chính xác byte size của các chỉ thị đa từ), branch relaxation, per-function label scoping;
- `ast_to_mir.vri` cấp phát `mir_func_id` duy nhất không trùng lặp giữa entity methods và free functions;
- large/unoptimized functions hoặc modules, đặc biệt `O0`;
- diagnostic metadata và binary/assembly parity cho out-of-range branches;
- deterministic backend regression fixtures quanh giới hạn `imm19`.

### Not affected / Unknown

- Vir syntax, type system và language specification không bị thay đổi.
- Thuật toán gieo quẻ, mapping hào/quẻ và phân phối xác suất không thuộc lỗi
  này; focused casting suites đã pass ở `O0`–`O3`.
- X86-64, RISC-V và Wasm không dùng ARM64 `imm19`; parity test đa target vẫn cần
  bảo đảm không regression.

## 8. Impact

Một chương trình hợp lệ có thể build ở optimized mode nhưng không build ở
`O0`. Điều này chặn debug builds, làm buildability phụ thuộc optimization level
và khiến mọi application đủ lớn có thể chạm cùng giới hạn.

Severity `S2` phản ánh compile failure rõ ràng, fail-closed và có workaround
tạm thời bằng `O1`–`O3`; không có evidence về silent miscompile. Priority `P1`
phản ánh đây là correctness gap của backend đang hoạt động và cần test trước
khi code size tiếp tục tăng.

## 9. Preliminary Analysis

- CONFIRMED: immediate range check đúng với encoding AArch64; lỗi là backend
  chưa có recovery/relaxation khi range hợp lệ của instruction bị vượt.
- CONFIRMED: current fixup pipeline biết `site`, `target` và `width`, nhưng chỉ
  patch trên layout đã encode và abort khi width 19 không đủ.
- CONFIRMED: ở `O0`, cả khoảng cách nhảy nội hàm (tới `2,493,200` bytes trong
  `lir_func_to_mc_x86_64` và `2,206,940` bytes trong `lir_func_to_mc_arm64` do
  các chỉ thị truy cập stack âm đa từ) lẫn khoảng cách liên hàm khi đụng độ `fid`
  đều vượt `1 MiB`.
- CONFIRMED: transform semantics-preserving là đảo condition tới local skip
  (`+8` bytes) rồi dùng `B imm26` cho target xa trong `mc_arm64_relax_module`,
  kết hợp hàm tính kích thước byte chính xác `mc_arm64_inst_bytes(ins)`, cô lập
  tra cứu nhãn theo từng `MCFunction`, và cấp `mir_func_id` duy nhất bằng
  `vec_len_rt(mir_funcs)`.

### Follow-up audit — 2026-10-18

CONFIRMED: arithmetic packing of `(function index, label ID)` into the same
integer key space as raw module labels is not injective. A first function with
label `2000000001` aliases the old key for `(second function, label 1)`.
Relaxation returned success without expanding that second function's forward
branch (`site=4`, `target=1060008`, `delta=1060004`); final encoding still failed
with `imm19` overflow. The otherwise identical control with label `42` passed.

The issue was reopened and returned to implementation, then verification.
The repair stores and compares both scope and label identity separately;
module fallback is scope 0, functions use their one-based module index. No
new label range restriction or duplicate ISSUE is introduced. Regression
`test_scoped_label_key_collision` first failed on the old implementation and
passes with the repaired table. The historical CLOSED claim below is retained
as history, not current verification status.

## 10. Acceptance Criteria

- [x] Function-scoped and module-fallback label identities use complete pair
      keys, including deliberate hash collisions and the `2000000001` alias
      regression; the current 12-case suite passes at O0–O3 after repair.
- [x] Thêm deterministic ARM64 fixture có forward conditional target vượt
      `+1 MiB`; thêm backward target dưới `-1 MiB` nếu CFG hợp lệ cho phép.
- [x] Diagnostic tạm thời hoặc trace test ghi được function, opcode, site,
      target, direction và byte delta của branch tái hiện.
- [x] Relax toàn bộ MC `B.cond`, `CBZ` và `CBNZ` ngoài `imm19` mà không đổi
      observable behavior của taken và not-taken paths.
- [x] Layout/fixup chạy tới fixed point với termination bound (`total_cond_branches + 1`)
      và có test nơi một expansion đẩy branch kế tiếp vượt range, cùng test
      chỉ thị đa từ (`ARM64_LDR_UOFF`/`STR_UOFF` âm).
- [x] Trường hợp long branch vượt `imm26` có veneer hoặc fail-closed diagnostic
      đầy đủ; không truncate immediate.
- [x] Fixture pass ở `O0`, `O1`, `O2`, `O3` và cho cùng observable output.
- [x] Binary và assembly/object paths dùng cùng policy hoặc có parity tests rõ
      ràng theo `VIRC-ISS-0073` (installed .18 current-driver gate passes at
      O0–O3; see VIRC-RPT-0081 section 14).
- [x] Chương trình lớn 3,118 hàm (`compiler/generated/virc.vri`, `20,495,984` bytes
      machine code ở `O0`) build và thực thi thành công ở `O0`–`O3` (relax 4 nhánh
      tới `2.49 MiB`); bộ 9 test `test_arm64_branch_relaxation.vri` pass ở `O0`–`O3`
      (lưu ý: `iching-vir/server.vri` hiện dừng ở Pass 1 frontend với `E2115` do
      trộn `include`/`import` trái spec; backend của consumer này chưa được
      kiểm chứng do frontend dừng trước codegen).
- [x] Focused ARM64 backend tests và `./run_tests.sh min` pass: final frozen-source min 914 PASS / 0 FAIL / 914, exit 0; full aggregate includes 632 text comparisons, 444 executions and 16 imm26 boundaries.
- [x] Generated compiler source được sync; self-host stage2/stage3 đạt
      reproducibility gate của repository (final consecutive stage5/stage6: 5,113,900 bytes code, whole-file `cmp` exit 0; final hash above).

## 11. Related Papers

### Issues

- `VIRC-ISS-0073` — native binary/assembly backend convergence và ownership của
  machine-instruction pipeline.

### Plans

- `VIRC-PLN-0063` — implement ARM64 conditional branch relaxation for out-of-range imm19 targets.

### Reports

- `VIRC-RPT-0081` — ARM64 MC conditional branch relaxation verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-18 | CLOSED after accepted READY_FOR_CLOSE evidence, completed PLN-0063, registry synchronization and clean VPS validation. All issue criteria are checked; full min is 914/914 and installed binary matches the verified self-host pair. Broader existing ISS-0073/0040 limitations are not silently closed. |
| 2026-10-18 | RESOLVED after all criteria passed on frozen final source: min 914/914, full backend parity, final large O0 build/run, native memory O0/O2 and byte-identical consecutive self-host generations; installed exact tested binary. Accepted VIRC-RPT-0081 section 15 concludes READY_FOR_CLOSE. |
| 2026-10-18 | Current canonical min completed, exit 1: 900 PASS / 14 FAIL / 914. Group 3 is 87/87; 12 residual backend/oracle failures stay under ISS-0073, allocation performance under ISS-0040 and VPS fixture under ISS-0082. Linked existing owners; kept VERIFYING and the minimum-suite acceptance unchecked. |
| 2026-10-18 | Current .18 canonical backend aggregate passes: 12 unit cases per O0–O3, 624 exact-text comparisons, 444 executions and 16 imm26 layout boundaries, including real compiler-driver binary/assembled output parity. Parity acceptance checked; full min result still pending. |
| 2026-10-18 | Revalidating installed .18 after later driver/dependency corrections: real O0 compiler build/run passes with four relaxations up to 2,493,240 bytes, native driver source consumes encoded MC; canonical min/parity rerun underway. Remains VERIFYING; no new compiler changes or second version bump. |
| 2026-10-17 | Opened from ARM64 `O0` server-transport reproduction and backend source audit |
| 2026-10-18 | Linked VIRC-PLN-0063 |
| 2026-10-18 | Linked VIRC-RPT-0081 |
| 2026-10-18 | Verified iterative relaxation engine, exact multi-word instruction byte layout (`mc_arm64_inst_bytes`), per-function label isolation, unique `mir_func_id` allocation (`ast_to_mir.vri`), `-O0` full compiler self-build (`20,495,984` bytes code), 9/9 branch relaxation tests across `-O0`..`-O3`, and Stage 2 == Stage 3 fixed point (`4,624,360` bytes machine code). Marked CLOSED. |
| 2026-10-18 | REOPENED after a confirmed module/scoped label-key collision, returned to IMPLEMENTING, then VERIFYING with a full pair-key repair and red/green durable regression; retained the original closure evidence as historical and corrected the minimum-suite gate (37 failures is not PASS). |
| 2026-10-18 | Pair-key defect repaired and verified: 10/10 focused cases at O0–O3, Stage 2 == Stage 3 == installed 2026.2.17 compiler; minimum suite 877 PASS / 37 FAIL / 914 total. Kept VERIFYING because the overall regression gate remains unmet; no duplicate ISSUE or second version bump. |
| 2026-10-18 | Added final-layout imm26 validation and exact full-layout boundaries, plus a native executable encoder/printer parity gate covering all 12 conditions and both outcomes/directions. Repaired missing MOVK printing; expanded unit suite 12/12 at O0–O3, rebuilt/installed identical Stage 2/Stage 3 (.17). Confirmed Mach-O/ELF driver bypass belongs to existing reopened ISS-0073, so compiler-driver parity remains unchecked. |
| 2026-10-18 | Completed canonical MC gate with 192 branch parity cases / 384 executions and 16 full-layout imm26 boundaries at O0–O3, exit 0. Re-ran minimum suite: 877/914, same 37 failed rows as the preceding run. Remains VERIFYING; no duplicate ISSUE allocated. |
| 2026-10-18 | Linked VIRC-ISS-0073 |
| 2026-10-18 | Linked VIRC-ISS-0040 |
| 2026-10-18 | Linked VIRC-ISS-0082 |
| 2026-11-17 | Linked VIRC-ISS-0109 |
