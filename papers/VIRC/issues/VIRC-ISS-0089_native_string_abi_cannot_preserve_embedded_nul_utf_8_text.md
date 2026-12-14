---
id: "VIRC-ISS-0089"
type: "ISSUE"
domain: "VIRC"
title: "Native string ABI cannot preserve embedded NUL UTF-8 text"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-23"
updated: "2026-10-24"
owners:
  - "compiler"
components:
  - "string-abi"
  - "runtime"
  - "stdlib"
related:
  issues:
    - "STLB-ISS-0041"
    - "STLB-ISS-0043"
  plans:
    - "STLB-PLN-0009"
    - "VIRC-PLN-0066"
  reports:
    - "STLB-RPT-0008"
    - "VIRC-RPT-0084"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0089 — Native string ABI cannot preserve embedded NUL UTF-8 text

## 1. Summary

CONFIRMED: native string storage dùng NUL terminator thay cho length-bearing
text contract. Bytes UTF-8 hợp lệ `41 00 42` được copy đầy đủ nhưng length API
chỉ quan sát `A`. STLB-ISS-0041 ngăn mất dữ liệu bằng cách trả Failure khi
`string.fromBytes(Slice)` gặp NUL; hỗ trợ thành công U+0000 cần sửa compiler ABI.

## 2. Context

Observed on macOS ARM64, `virc 2026.2.19` during the original audit and
`2026.2.20` during implementation verification. The latter binary SHA-256 is
`3a7eb66e6e9c709024ff6674af16437efb5860ea431544587162e6df3eba59f6`.
The working tree contains unrelated uncommitted compiler changes. This issue
does not attribute the behavior to those changes.

## 3. Expected Behavior

VIR-SPC-0017 §4.2 defines immutable length-bearing UTF-8 strings. U+0000 is a
valid scalar. Construction, length, indexing, comparison and output must retain
all bytes of `A\0B`; binary/text conversion must not silently truncate.

## 4. Actual Behavior

Legacy byte construction copies three payload bytes and adds a terminator;
`str_byte_len` returns 1. Runtime length helpers also scan to NUL. Canonical
strict construction now returns `ErrorKind.InvalidData` with an embedded-NUL
message. This is a temporary recoverable failure, not full U+0000 support.

## 5. Reproduction

Compile and run this standalone source from the repository root:

```vir
import alloc, free from alloc
import str_from_bytes, str_byte_len, str_free from string.legacy
func main:
    let raw = alloc(3)
    native_write_u8(raw, 0, 65)
    native_write_u8(raw, 1, 0)
    native_write_u8(raw, 2, 66)
    let text = str_from_bytes(raw as ptr, 3)
    print(str_byte_len(text))
    str_free(text)
    free(raw)
    out 0
end.
```

`./bin/virc -O1 /private/tmp/vir-0041-nul-abi.vri -o /private/tmp/vir-0041-nul-abi`
and the resulting executable both exit 0. Actual stdout: `1`; expected: `3`.

## 6. Evidence

CONFIRMED: reproduction above re-run on 2026-10-23. Compile log:
`/private/tmp/vir-0041-nul-abi.compile.log`; source is retained inline.
`stdlib/vir/str/legacy.vri` implements `_strCstrLen` and `_strCopy`;
`stdlib/vir/rt/string_rt.vri` also implements C-string length.
`compiler/src/lower/lir_codegen/rt_stubs_base.vri` emits the NUL-scanning
`emit_lir_rt_str_len_stub`. The checked-in strict fixture
`tests/strict_v2/string_utf8_contract_e2e.vri` verifies explicit Failure in the
canonical constructor and retained NUL in binary encoding bridges.

## 7. Scope

### Affected

- Compiler-native literal/storage/length and string runtime interoperability.
- Successful canonical text construction with embedded NUL.

### Not affected / Unknown

- Equality by address is independently tracked in VIRC-ISS-0088.
- Binary Slice/Buffer UTF-8, normalization and encoding preserve NUL.
- Other targets and a compatible migration design are NOT_VERIFIED.

## 8. Impact

Valid text is silently shortened by compatibility APIs. Strict canonical APIs
must reject a valid scalar sequence until native length-aware storage exists.
This prevents STLB-ISS-0041 from claiming complete text conformance.

## 9. Preliminary Analysis

- CONFIRMED: library and emitted runtime lengths scan NUL.
- OBSERVED: literal, cast and pointer helpers expose C-string assumptions.
- HYPOTHESIS: repair needs coordinated literal/runtime/stdlib ABI migration,
  rather than a constructor-only allocation change.
- NOT_VERIFIED: migration compatibility, cross-target layout and ownership.

## 10. Acceptance Criteria

- [x] Successful strict construction preserves `A\0B`, leading/trailing NUL,
  empty strings and multibyte text through all length/index/slice/output paths.
- [x] Storage and literal ABI have one documented length contract across targets.
- [x] Compatibility and ownership migration are explicitly verified.
- [x] Native O0–O3 tests cover NUL, content equality and runtime interoperability.
- [x] Compiler-changing completion follows compiler versioning and rebuild gates.

## 11. Related Papers

### Issues

- STLB-ISS-0041 owns strict text/codec implementation; VIRC-ISS-0088 owns equality.

### Plans

- STLB-PLN-0009 records the temporary strict Failure boundary.
- VIRC-PLN-0066 records native string ABI implementation plan.

### Reports

- STLB-RPT-0008 records implementation evidence and this unresolved dependency.
- VIRC-RPT-0084 records native string ABI implementation and verification.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Opened with native reproduction and ABI source evidence; separated strict library mitigation from compiler storage repair. |
| 2026-10-23 | Linked STLB-ISS-0041 |
| 2026-10-23 | Linked STLB-PLN-0009 |
| 2026-10-23 | Linked STLB-RPT-0008 |
| 2026-10-24 | Linked VIRC-PLN-0066 |
| 2026-10-24 | Advanced to IMPLEMENTING under approved VIRC-PLN-0066. |
| 2026-10-24 | Linked VIRC-RPT-0084 |
| 2026-10-24 | CLOSED: Implemented length-bearing native string ABI conforming to VIR-SPC-0017 §4.2. 4-stage bootstrap converged with bit-for-bit identical Stage 3/4 binaries. Verified on tests/strict_v2/string_embedded_nul_e2e.vri, string_utf8_contract_e2e.vri, and full regression test suite across O0-O3 with accepted report VIRC-RPT-0084. |
| 2026-10-24 | Linked STLB-ISS-0043 |
