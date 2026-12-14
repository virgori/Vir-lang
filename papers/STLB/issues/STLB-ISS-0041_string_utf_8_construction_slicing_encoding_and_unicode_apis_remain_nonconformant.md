---
id: "STLB-ISS-0041"
type: "ISSUE"
domain: "STLB"
title: "String UTF-8 construction slicing encoding and Unicode APIs remain nonconformant"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-23"
updated: "2026-10-24"
owners:
  - "stdlib"
components:
  - "string"
  - "utf8"
  - "encoding"
  - "unicode"
  - "public-api"
related:
  issues:
    - "STLB-ISS-0005"
    - "STLB-ISS-0006"
    - "STLB-ISS-0031"
    - "STLB-ISS-0035"
    - "STLB-ISS-0042"
    - "STLB-ISS-0043"
    - "VIRC-ISS-0088"
    - "VIRC-ISS-0089"
  plans:
    - "STLB-PLN-0009"
  reports:
    - "STLB-RPT-0008"
supersedes: null
superseded_by: null
tags:
  - "correctness"
  - "utf8-boundary"
  - "pre-ucd"
  - "2026.2.19"
---

# STLB-ISS-0041 — String UTF-8 construction slicing encoding and Unicode APIs remain nonconformant

Current implementation (2026-10-23): STLB-PLN-0009 / STLB-RPT-0008 repair strict
UTF-8, Slice/Result construction, checked slicing, Unicode 17.0.0 case/trim,
LE bridges, NFC/NFD, extended graphemes and default non-ignorable DUCET. The
original audit below is preserved as historical reproduction. Native `string`
still cannot represent NUL: construction now returns explicit Failure; binary
Slice/Buffer paths preserve NUL. VIRC-ISS-0089 owns that remaining dependency.
This ISSUE stays open for full text conformance. STLB-ISS-0042 separately owns
a realloc abort discovered by growth testing; Buffer has a verified mitigation.

## 1. Summary

CONFIRMED: chuẩn hoá namespace `string.*` chưa giải quyết semantics thư viện.
Với compiler `2026.2.19`, mảng bytes chứa NUL bị quan sát như chuỗi ngắn hơn;
`byteSlice` cho phép cắt giữa codepoint; `lower` và `trim` chưa có đầy đủ
Unicode semantics. Các module encode/Unicode liên quan còn bị chặn frontend.

ISSUE này theo dõi conformance cụ thể của text/codec sau đợt chuẩn hoá tên.
Lỗi toán tử `==` do compiler được quản lý riêng tại VIRC-ISS-0088.

## 2. Context

- Checkout HEAD khi khảo sát: `37ba196ea26e607b1b6042fd4943f5171d60fc9d`,
  working tree có thay đổi chưa commit.
- Binary dùng cho reproduction: `bin/virc`, `2026.2.19 (self-hosted)`;
  runtime đã kiểm tra: macOS ARM64, O1 cho probe bên dưới.
- `stdlib/stdlib.vri` đăng ký `string` và `string.legacy`; facade public là
  `stdlib/vir/str/string.vri`, implementation hiện tại ở `str/legacy.vri`.
- Contract API: `stdlib/registry/string.md`, `encode.md`, `unicode.md`.
  `string` vẫn ở maturity `draft`; Unicode data pin là `pre-UCD`.
- Naming/export migration đã được ghi nhận tại STLB-PLN-0008 và
  STLB-RPT-0007; việc hoàn thành migration không chứng nhận Unicode conformance.

## 3. Expected Behavior

- Public `string.fromBytes(Slice)` xác thực UTF-8 và trả `Result of (string)`;
  không âm thầm mất dữ liệu khi bytes hợp lệ chứa U+0000.
- `string.byteSlice` chỉ nhận biên codepoint hợp lệ; cắt giữa codepoint phải
  fail theo contract panic, không tạo `string` UTF-8 hỏng.
- `lower`/`upper` và `trim*` tuân theo Unicode case/whitespace contract,
  phân biệt byte count, codepoint count và grapheme count.
- Encoding bridges dùng Slice/Buffer, UTF-16LE/UTF-32LE, strict malformed-input
  failures; không bỏ bytes dư, không tự đoán BOM hay silently lossy.
- Unicode scalar/UTF-8 codec có một implementation nhất quán, facade đúng
  contract và provenance/version UCD trước khi tuyên bố full conformance.

## 4. Actual Behavior

Probe §5 compile 0, run 0, in lần lượt `1, 1, 195, 0, 5`:

1. Bytes `41 00 42` được đưa vào `fromBytes(ptr, 3)` nhưng `string.bytes`
   trả 1 thay vì giữ cả ba bytes.
2. `byteSlice("é", 0, 1)` trả thành công, độ dài 1; byte đầu là 195 (`C3`),
   thiếu byte continuation của UTF-8 cho `é`.
3. `lower("Đ")` chưa bằng `"đ"` qua content comparison.
4. `trim` trên U+00A0 + `A` + U+00A0 vẫn dài 5 bytes, thay vì chỉ còn `A`.

CONFIRMED qua source: `fromBytes` vẫn nhận `(ptr, len)` và trả chuỗi trực tiếp,
khác signature đích Slice/Result. Standalone checks của `str.encode`,
`str.unicode`, `str.normalize`, `str.grapheme`, `str.collation` đều exit 1 với
E2115 do include/import trùng dependency. Đây là blocker đầu tiên hiện tại,
không phải bằng chứng các lỗi sâu hơn đã được sửa.

## 5. Reproduction

Lưu source sau thành file standalone; NBSP quanh `A` ở dòng `trim` là U+00A0.
Đây là observational probe, không phải passing correctness test. Khi sửa,
cần tách ca `byteSlice` không hợp lệ thành negative test riêng vì đúng contract
phải panic, không tiếp tục tới các dòng sau.

```vir
import string
import alloc from alloc

func main:
    let data = (alloc(3) as ptr) as int
    native_write_u8(data, 0, 65)
    native_write_u8(data, 1, 0)
    native_write_u8(data, 2, 66)
    print(string.bytes(string.fromBytes(data as ptr, 3)))
    print(string.bytes(string.byteSlice("é", 0, 1)))
    print(string.byte(string.byteSlice("é", 0, 1), 0))
    if string.cmp(string.lower("Đ"), "đ") == 0 do print(1) else print(0) end
    print(string.bytes(string.trim(" A ")))
    out 0
end.
```

Lệnh đã chạy từ repository root:

```sh
./bin/virc -O1 /private/tmp/vir-string-boundary-audit.vri \
    -o /private/tmp/vir-string-stlb-issue-probe
/private/tmp/vir-string-stlb-issue-probe
```

Compile và run đều exit 0; output thực tế tại §4.

Standalone frontend checks:

```sh
./bin/virc stdlib/vir/str/encode.vri --check --json
./bin/virc stdlib/vir/str/unicode.vri --check --json
./bin/virc stdlib/vir/str/normalize.vri --check --json
./bin/virc stdlib/vir/str/grapheme.vri --check --json
./bin/virc stdlib/vir/str/collation.vri --check --json
```

Cả năm lệnh exit 1 với E2115. Dependency đầu tiên: `result` cho encode,
`option` cho unicode, `vec` cho normalize/grapheme/collation.

## 6. Evidence

- CONFIRMED: compile/run probe và năm frontend checks ở §5 đã kiểm tra lại khi
  mở ISSUE ngày 2026-10-23.
- Logs: `/private/tmp/vir-string-stlb-issue-probe.compile.log`, `.run.log`;
  diagnostic JSON: `/private/tmp/vir-string-stlb-issue-<module>.json`.
  Source inline và commands giữ reproduction khi temporary artifacts bị xoá.
- CONFIRMED: `str/legacy.vri` dùng `_strCstrLen`, copy thêm NUL terminator;
  `str_slice_bytes` chưa kiểm tra codepoint boundary; case/trim dùng ASCII.
- OBSERVED qua source, chưa kiểm thử runtime: `is_valid_codepoint` thiếu điều
  kiện không âm; validator chưa kiểm tra đầy đủ các ràng buộc scalar/overlong;
  các wrapper UTF-16/32 chia `s.len / 2` hoặc `/ 4` mà không kiểm tra bytes dư.
- CONFIRMED: `str/unicode.vri` chưa có public facade/category accessor đầy đủ
  như registry mô tả; registry Unicode ghi `pre-UCD`.

## 7. Scope

### Affected

Public text construction/slicing/case/trim; shared Unicode codec và encoding
bridges; conformance tests và implementation readiness của text cluster.

### Not affected / Unknown

- Public naming decision giữ nguyên `string.*`; không mở lại lựa chọn `str.*`.
- Compiler equality thuộc VIRC-ISS-0088; storage ABI có thể cần phối hợp compiler
  sau khi có analysis/PLAN, chưa kết luận sửa ở stdlib là đủ.
- STLB-ISS-0005 và STLB-ISS-0006 vẫn sở hữu lỗi compile cụ thể của normalize
  và grapheme đã ghi nhận trước đây; ISSUE này không thay thế chúng.
- Chưa chạy malformed-codec runtime tests do các module còn bị chặn frontend.
  Chưa chứng minh behavior trên Linux, Windows, x86-64, Wasm hoặc RISC-V.

## 8. Impact

Text hợp lệ có thể bị mất phần sau NUL, thao tác slice có thể tạo UTF-8 hỏng,
và thao tác Unicode có thể trả kết quả sai dù API tên đã chuẩn. Encoding và
Unicode modules chưa dùng được qua frontend hiện tại. S1 phản ánh correctness
và silent truncation; P1 là ưu tiên điều tra/sửa tiếp theo, không phải release
certification cho toàn bộ thư viện.

## 9. Preliminary Analysis

- CONFIRMED: public facade vẫn gọi implementation legacy có các semantics trên.
- OBSERVED: có nhiều UTF-8 decoder và bảng/range Unicode viết tay; chưa có UCD pin.
- HYPOTHESIS: cần điều chỉnh storage/length contract xuyên compiler-runtime và
  stdlib để hỗ trợ U+0000 đúng; không thể coi đổi tên wrapper là đủ.
- NOT_VERIFIED: thiết kế sửa, mức tương thích ABI, malformed runtime behavior,
  conformance suite đầy đủ hoặc giải pháp UCD generation.

## 10. Acceptance Criteria

- [x] `string.fromBytes(Slice)` có strict UTF-8 validation và Result, cùng test
  valid/invalid input, empty, U+0000, multibyte và supplementary scalars.
- [x] Độ dài/content không mất dữ liệu quanh NUL; xác minh storage contract
  giữa compiler/runtime/stdlib hoặc ghi rõ dependency compiler cần sửa.
- [x] `byteSlice` đúng biên chạy đúng; cắt giữa codepoint và range không hợp lệ
  bị từ chối theo contract, không tạo string UTF-8 hỏng.
- [x] Unicode case/trim xử lý tiếng Việt, non-ASCII whitespace và các mapping
  nhiều codepoint; byte/codepoint/grapheme lanes có regression riêng.
- [x] Encoding/Unicode modules qua frontend và external consumer, phối hợp các
  compile ISSUE hiện hữu; strict codec tests không bị blocker che mất.
- [x] UTF-8 loại overlong, surrogate, truncated và out-of-range sequences;
  scalar APIs loại số âm, surrogate và giá trị trên U+10FFFF.
- [x] UTF-16/32 LE bridges kiểm tra bytes dư, surrogate pairs, invalid scalars;
  round-trip và failure paths có test; lossiness chỉ ở API ghi rõ `asciiLossy`.
- [x] Canonical Unicode facade/category và shared codec theo contract; có UCD
  provenance/version và conformance evidence trước khi nâng maturity.
- [x] Verification report ghi rõ O0–O3/targets đã và chưa kiểm tra, migration và
  known limitations; không đóng ISSUE chỉ nhờ đổi namespace hoặc frontend pass.

## 11. Related Papers

### Issues

- VIRC-ISS-0088: compiler string equality.
- STLB-ISS-0031: naming migration; STLB-ISS-0035: library-wide maturity/gates.
- STLB-ISS-0005, STLB-ISS-0006: existing normalize/grapheme compile issues.

### Plans

STLB-PLN-0009 implements strict text/Unicode contracts. STLB-PLN-0008 is the
completed naming wave; STLB-PLN-0005 owns broader conformance work.

### Reports

STLB-RPT-0008 records implementation and scoped native conformance; conclusion
READY_FOR_CLOSE. STLB-RPT-0007 remains the earlier naming-only evidence.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Advanced to VERIFYING with strict Unicode implementation evidence; retained NUL criterion open under VIRC-ISS-0089, tracked allocator discovery in STLB-ISS-0042. |
| 2026-10-23 | Mở ISSUE theo yêu cầu người dùng; kiểm tra lại boundary probe và năm frontend blockers, phân biệt runtime facts với source-only analysis, giữ OPEN. |
| 2026-10-23 | Linked VIRC-ISS-0088 |
| 2026-10-23 | Linked STLB-ISS-0031 |
| 2026-10-23 | Linked STLB-ISS-0035 |
| 2026-10-23 | Linked STLB-ISS-0005 |
| 2026-10-23 | Linked STLB-ISS-0006 |
| 2026-10-23 | Linked STLB-PLN-0009 |
| 2026-10-23 | Linked STLB-RPT-0008 |
| 2026-10-23 | Linked VIRC-ISS-0089 |
| 2026-10-23 | Linked STLB-ISS-0042 |
| 2026-10-24 | Linked STLB-ISS-0043 |
| 2026-11-03 | Verified all acceptance criteria with VIRC-ISS-0089 string ABI closure and O0-O3 test_unicode_conformance.sh. Marked CLOSED. |
