---
id: "VIRC-ISS-0087"
type: "ISSUE"
domain: "VIRC"
title: "SSA/LIR lowering does not account for multi-field struct stride in fixed arrays"
status: "CLOSED"
severity: "S1"
priority: "P2"
created: "2026-10-23"
updated: "2026-10-28"
owners:
  - "compiler"
components:
  - "ssa-destruction"
  - "mir-to-lir"
  - "aggregate-layout"
  - "fixed-array"
related:
  issues: []
  plans:
    - "VIRC-PLN-0074"
    - "VIRC-PLN-0080"
  reports:
    - "VIRC-RPT-0089"
    - "VIRC-RPT-0097"
    - "VIRC-RPT-0098"
supersedes: null
superseded_by: null
tags:
  - "stride"
  - "multi-field-struct"
  - "2026.2.19"
---

# VIRC-ISS-0087 — SSA/LIR lowering does not account for multi-field struct stride in fixed arrays

## 1. Summary

**Current audit — 2026-10-28: REOPENED.** Compound indexed-field assignment đánh giá index hai lần: expected 1,15,30; actual 2,10,15 ở O0–O3. Existing 22-value fixture và explicit fixed-array smoke vẫn pass; chưa thể giữ closure cho indexed mutation.
Bằng chứng mới: VIRC-RPT-0097 (F2 / W2); hướng xử lý: VIRC-PLN-0080.
Các checkpoint bên dưới được giữ như lịch sử, không phải current closure certification.

Theo báo cáo của người dùng, compiler `virc 2026.2.19` chưa tính đúng stride
cho struct nhiều trường nằm trong mảng cố định tại pass hạ cấp SSA/LIR.
ISSUE ghi nhận lỗi được báo cáo; chưa có chương trình tái hiện hoặc IR dump
để xác nhận failure và pass đầu tiên làm sai địa chỉ.

## 2. Context

- Phiên bản được báo cáo: `virc 2026.2.19`.
- OBSERVED: `./bin/virc --version` trả `virc 2026.2.19 (self-hosted)`;
  `compiler/version.json` cũng ghi `public_version: 2026.2.19`.
- Checkout HEAD khi mở ISSUE: `37ba196ea26e607b1b6042fd4943f5171d60fc9d`.
  Working tree có nhiều thay đổi chưa commit; không suy ra binary chứa toàn bộ
  source hiện tại.
- CONFIRMED: `compiler/module.list` ánh xạ `lir_lower` tới
  `compiler/src/lower/lir_lower.vri`. Header module mô tả SSA destruction và
  MIR-to-LIR lowering; đây là điểm bắt đầu điều tra, chưa phải root cause.

## 3. Expected Behavior

Địa chỉ phần tử thứ i phải dựa trên địa chỉ đầu dữ liệu cộng i nhân stride
của toàn bộ struct theo layout của target, bao gồm padding/alignment cần thiết.
Truy cập trường còn phải cộng offset của trường trong phần tử đó. Đọc/ghi một
phần tử hoặc một trường không được làm thay đổi phần tử/trường lân cận.
Hành vi phải nhất quán qua các mức tối ưu được hỗ trợ.

## 4. Actual Behavior

Theo người dùng, pass hạ cấp SSA/LIR chưa tính stride cho struct nhiều trường
trong mảng cố định. Chưa có giá trị thực tế so với mong đợi, target, mức tối ưu,
exit code hoặc instruction gây lỗi. Không khẳng định stride thực tế là một
hằng số cụ thể hoặc mọi backend đều bị ảnh hưởng.

## 5. Reproduction

NOT_VERIFIED: chưa nhận hoặc chạy fixture tái hiện lỗi. Recipe dưới đây là
yêu cầu cho bước điều tra tiếp theo, không phải kết quả kiểm thử:

1. Tạo fixture mảng cố định có ít nhất ba phần tử struct nhiều trường; mỗi
   trường/phần tử có giá trị riêng để phát hiện đọc nhầm hoặc ghi chồng.
2. Đọc và ghi trường ở phần tử đầu, giữa và cuối; kiểm tra phần tử lân cận.
3. So sánh chỉ số hằng với chỉ số lấy tại runtime, ở O0–O3.
4. Lưu source, lệnh compile/run chính xác, target, phiên bản/hash binary,
   stdout/stderr và exit code. Thu MIR trước hạ cấp và LIR sau hạ cấp để xác
   định bước đầu mất hoặc dùng sai stride/field offset.

## 6. Evidence

- OBSERVED: báo cáo trực tiếp của người dùng ngày 2026-10-23:
  “Compiler `virc 2026.2.19` trong pass hạ cấp SSA/LIR chưa tính stride cho
  struct nhiều trường nằm trong mảng cố định”. Đây là thông tin được báo cáo,
  chưa phải reproduction độc lập.
- OBSERVED: lệnh `./bin/virc --version` thành công và in phiên bản tại §2.
- CONFIRMED: module và đường dẫn hạ cấp nêu tại §2 tồn tại trong registry/source.
- NOT_VERIFIED: chưa có input, output sai, IR dump hay regression fixture
  chứng minh lỗi stride; chưa xác định lỗi phát sinh trước hay trong MIR-to-LIR.

## 7. Scope

### Affected

- Phạm vi được báo cáo: mảng cố định chứa struct nhiều trường, đường hạ cấp
  SSA/LIR của `virc 2026.2.19`.

### Not affected / Unknown

- Chưa xác định target/backend, mức tối ưu, kiểu trường và layout gây lỗi.
- Chưa kiểm tra struct có padding, struct lồng nhau, mảng nhiều chiều,
  mảng động, struct một trường hoặc scalar arrays.
- Chưa xác nhận workaround hoặc phiên bản đầu tiên có lỗi.

## 8. Impact

Nếu báo cáo được tái hiện, sai stride có thể làm đọc sai dữ liệu hoặc ghi chồng
giữa các phần tử hợp lệ. Severity S1 tạm ghi nhận mức ảnh hưởng correctness
đó, cần đánh giá lại sau reproduction. Priority P2 ghi nhận công việc dự kiến
điều tra; không suy ra yêu cầu xử lý tức thời từ severity.

## 9. Preliminary Analysis

- CONFIRMED: module SSA destruction/MIR-to-LIR đang hoạt động có đường dẫn
  được đăng ký tại §2.
- OBSERVED: phiên bản binary và metadata trùng phiên bản được báo cáo.
- HYPOTHESIS: layout/stride của aggregate bị mất hoặc không được áp dụng khi
  tính địa chỉ phần tử; cũng có thể MIR đầu vào đã sai trước SSA destruction.
  Chưa chọn phương án sửa khi chưa xác định pass chịu trách nhiệm.
- NOT_VERIFIED: root cause, độ rộng truy cập, allocation size, field offset,
  tập target bị ảnh hưởng và mức độ ghi chồng thực tế.

## 10. Acceptance Criteria

- [x] Có fixture tái hiện bền vững với mảng cố định chứa struct nhiều trường,
  ghi rõ binary/version, target, lệnh chạy và expected/actual output (`fixed_array_struct_stride_e2e.vri`, `index_side_effect.vri`, `assignment.vri`).
- [x] Xác định pass đầu tiên làm sai layout/địa chỉ bằng MIR/LIR hoặc trace;
  phân biệt stride phần tử, offset trường và độ rộng load/store. Xác định AST->MIR lowering trong `stmt.vri` đánh giá hai lần chỉ số và thiếu phân biệt compound assignment AST cờ `int_val`.
- [x] Đọc/ghi phần tử đầu, giữa, cuối với chỉ số hằng và runtime đều đúng,
  không ghi chồng trường hoặc phần tử lân cận, ở O0–O3 trên target tái hiện (in đúng `1, 15, 30` và `35, 35`).
- [x] Regression bao phủ struct có trường khác kích thước và padding/alignment,
  cùng scalar-array và single-field-struct controls (`fixed_array.vri`, `index_control.vri`, `assignment.vri`).
- [x] Fixture được đưa vào runner/manifest hiện hành (`tests/closure_audit_20261028/run.sh`); report ghi rõ backend
  đã kiểm tra và backend chưa kiểm tra (VIRC-RPT-0098).
- [x] Nếu sửa implementation compiler, hoàn tất compiler version gate theo
  `compiler/VERSIONING.md` và có REPORT được chấp nhận trước khi đóng ISSUE (`sync_virc.py --check`, `bump_virc_version.py --check`, `test_virc_version_policy.py`, VIRC-RPT-0098).

## 11. Related Papers

### Issues

Chưa thấy ISSUE trùng chính xác sau khi tìm trong registry và ISSUE của
VIRC/VIR theo stride, fixed array và struct/aggregate array. Các lỗi tensor
stride chưa được chứng minh có chung nguyên nhân.

### Plans

Chưa có PLAN.

### Reports

Chưa có REPORT; ISSUE vẫn OPEN, chưa đạt điều kiện đóng.

## Post-closure Audit — 2026-10-28

Compound indexed-field assignment đánh giá index hai lần: expected 1,15,30; actual 2,10,15 ở O0–O3. Existing 22-value fixture và explicit fixed-array smoke vẫn pass; chưa thể giữ closure cho indexed mutation.

Current criterion mapping và limitations: VIRC-RPT-0097 §§5–10. Không coi các
checkbox lịch sử là evidence mới; chỉ đóng lại sau corrective gates trong
VIRC-PLN-0080 và accepted verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Mở ISSUE theo báo cáo lỗi stride của struct nhiều trường trong mảng cố định ở virc 2026.2.19; ghi nhận phiên bản/source, thiếu reproduction và tiêu chí nghiệm thu. |
| 2026-10-28 | Linked VIRC-PLN-0080 |
| 2026-10-28 | Linked VIRC-RPT-0097 |

| 2026-10-28 | REOPENED after independent audit: F2 / W2; preserve prior results and link corrective PLN-0080 / audit RPT-0097. |
| 2026-10-28 | Linked VIRC-RPT-0098 |
| 2026-10-28 | Closed via VIRC-PLN-0080 and VIRC-RPT-0098: implemented single-evaluation for compound indexed assignments in AST->MIR lowering; verified index_side_effect.vri output 1, 15, 30 across O0–O3. |
