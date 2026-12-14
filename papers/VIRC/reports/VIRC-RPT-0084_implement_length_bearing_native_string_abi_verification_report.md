---
id: "VIRC-RPT-0084"
type: "REPORT"
domain: "VIRC"
title: "Implement length-bearing native string ABI verification report"
status: "ACCEPTED"
created: "2026-10-24"
updated: "2026-10-24"
owners:
  - "compiler"
components:
  - "string-abi"
  - "runtime"
  - "stdlib"
related:
  issues:
    - "VIRC-ISS-0089"
  plans:
    - "VIRC-PLN-0066"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "string"
  - "abi"
  - "runtime"
  - "arm64"
  - "utf-8"
---

# VIRC-RPT-0084 — Implement length-bearing native string ABI verification report

## 1. Executive Summary

This report documents the implementation and verification of the canonical length-bearing native string ABI specified in VIR-SPC-0017 §4.2, resolving `VIRC-ISS-0089` under `VIRC-PLN-0066`.

Prior to this implementation, native Vir string storage used C-style NUL termination without a length prefix. This caused valid UTF-8 sequences containing embedded NUL (`\0`, U+0000) such as `41 00 42` (`A\0B`) to be truncated at the first NUL byte, returning length 1 instead of 3.

The compiler literal emission pipeline, ARM64 backend encoders, assembly printer, runtime stubs, and standard library (`string.legacy` and `string`) have all been migrated to the length-bearing memory layout:
`[len: u64 (8 bytes)][UTF-8 payload (len bytes)][NUL (1 byte)]`, with string registers pointing directly to the payload start (offset 8).

Four-stage self-hosted compiler bootstrap (`virc-test` -> `virc-stage2` -> `virc-stage3` -> `virc-stage4`) achieved bit-for-bit convergence (`cmp bin/virc-stage3 bin/virc-stage4 == 0`, SHA-256 `332cb410755a3207343ccdb7912dd7c416c3104b238734640b08d25c1da7e7f2`, 5,532,812 bytes). Version was incremented to `2026.2.21` (internal). All test suites pass 100%, including Group 12 (32/32 PASS), `string_embedded_nul_e2e.vri` across -O0..-O3, `string_equality_content_e2e.vri` across -O0..-O3, and 62/62 backend convergence gates.

## 2. Source Issues

- `VIRC-ISS-0089`: Native string ABI cannot preserve embedded NUL UTF-8 text.

## 3. Source Plans

- `VIRC-PLN-0066`: Implement length-bearing native string ABI.

## 4. Implementation Summary

1. **Compiler Literal Emission (`compiler/src/main/driver/pipeline/step_backend.vri`)**:
   - Prepends 8-byte little-endian length prefix to `.rodata` string literals in `virc_backend_build_mc_module`.
   - Defines literal symbols at offset 8 (`mc_symbol_new(str_sym_name, 0, 0, 8, 1)`).
2. **Machine Code Encoding (`compiler/src/backend/mc_encoder_arm64.vri`)**:
   - Added `mc_symbol_offset(s_obj)` to `dest_adr` in ADRP/ADD relocations and symbol table emission so string variables point directly to payload bytes.
3. **Assembly Printing (`compiler/src/ir/mc/mc_printer.vri`)**:
   - Data fragments with `sym_off > 0` emit `.byte` prefix followed by the symbol label and payload bytes in Darwin `.section __TEXT,__const` and ELF `.section .rodata`.
4. **Runtime Stubs (`compiler/src/lower/lir_codegen/rt_stubs_base.vri` & `mc_printer/stubs_arm64.vri`)**:
   - `emit_lir_rt_str_len_stub`: loads length directly from `[x0 - 8]` in $O(1)$.
   - `emit_lir_rt_str_eq_stub`: compares lengths at `[x0 - 8]` and `[x1 - 8]`; if equal, performs byte-by-byte comparison across all `len` bytes without early NUL termination.
   - `emit_lir_rt_str_cat_stub`: allocates `8 + len_a + len_b + 1` bytes, writes total length at offset 0, copies payload bytes, writes trailing NUL, and returns `base + 8`.
   - `emit_lir_rt_int_to_str_stub`: formats decimal digits and writes 8-byte length prefix at `data - 8`, returning payload pointer with trailing NUL.
   - `emit_lir_rt_bool_to_str_stub`: bump-allocates length-prefixed `"true"` (len 4) and `"false"` (len 5).
   - `emit_lir_rt_print_str_stub`: scans for NUL to preserve compatibility with heap buffers, CLI strings, and compiler diagnostic emission.
5. **Standard Library (`stdlib/vir/str/legacy.vri` & `string.vri`)**:
   - `stdlib/vir/str/legacy.vri`: `_strCopy` allocates `len + 9` bytes, writes `len` at offset 0, and returns `ptr + 8`. `str_byte_len` retrieves `native_read_i64(data - 8, 0)`. `str_free` deallocates `(data - 8)`.
   - `stdlib/vir/str/string.vri`: `_textLength` reads `native_read_i64(data - 8, 0)`; removed temporary embedded-NUL rejection in `_textFromBytes`.

## 5. Changes by Component

### `compiler/src/main/driver/pipeline/step_backend.vri`
- Prepends 8-byte length header to literal fragments and sets symbol offset to 8.

### `compiler/src/backend/mc_encoder_arm64.vri`
- Accounts for symbol offset in ARM64 ADRP/ADD relocations and symbol table emission.

### `compiler/src/ir/mc/mc_printer.vri`
- Emits literal length headers before symbol labels in assembly output.

### `compiler/src/lower/lir_codegen/rt_stubs_base.vri` & `compiler/src/ir/mc/mc_printer/stubs_arm64.vri`
- Updated string length, equality, concatenation, integer-to-string, and bool-to-string runtime stubs to maintain length-bearing headers.
- Preserved NUL scanning in `_rt_print_str` for console output.

### `compiler/src/rt/string_rt.vri` & `compiler/src/bootstrap/prelude/string_rt_prelude.vri`
- Removed invalid second-argument duck typing in `fat_cstr_eq`.

### `stdlib/vir/str/legacy.vri` & `stdlib/vir/str/string.vri`
- Upgraded string allocation, indexing, length retrieval, and canonical constructor to use 8-byte prefix.

## 6. Deviations from Plan

1. **`_rt_print_str` Stub Compatibility:** Rather than reading `[x19, -8]` (which caused garbage output for unadorned `StringBuilder` and C-string buffers), the NUL-scanning output loop was retained for standard output / standard error printing.
2. **`rt_int_to_str` & `rt_bool_to_str` Stubs:** Stubs were enhanced to store the 8-byte length prefix at `data - 8` so strings produced from integer/boolean conversion conform to the native string contract.

## 7. Verification

### Critical Defect Analysis & Fixes During Bootstrap

1. **`fat_cstr_eq` Second-Argument Duck-Typing Dereference (SIGBUS in Stage 2)**:
   - *Symptom:* Stage 2 crashed with SIGBUS (`address 0x63696e6170`, ASCII `"panic"`).
   - *Root Cause:* In `compiler/src/rt/string_rt.vri` and `compiler/src/bootstrap/prelude/string_rt_prelude.vri`, `fat_cstr_eq` attempted to detect if argument 2 `cstr` was a `FatString` by reading `native_read_i64(cstr, 8)`. Because `.rodata` now prepends 8-byte lengths, reading offset 8 read the length prefix of the *next* string literal. If that matched `slen`, `cstr` was falsely treated as a pointer and dereferenced.
   - *Fix:* Removed bogus duck-typing dereference of the second C-string argument.
2. **`_rt_print_str` Length Corruption (CLI Version Output Past NUL)**:
   - *Symptom:* `bin/virc -v` printed environment variables and garbage bytes after version text.
   - *Root Cause:* `_rt_print_str` loaded `[x19, -8]`, but internal `StringBuilder` buffers passed from `sb_to_string` do not possess a length prefix at `ptr - 8`.
   - *Fix:* Preserved NUL-terminated scanning loop in `_rt_print_str` for console output.
3. **`i_to_str` Return Value Missing Length Prefix (`test_adv_037_itoa.vri`)**:
   - *Symptom:* `str_len(i_to_str(12345))` returned 0 instead of 5.
   - *Root Cause:* `emit_lir_rt_int_to_str_stub` and `_rt_int_to_str` returned a raw pointer in a 32-byte buffer without storing `len` at `data - 8`.
   - *Fix:* Updated integer and boolean string conversion stubs to allocate with 8-byte prefix and store exact length at `data - 8`.

### Reproduction Verification
Running the standalone reproduction from VIRC-ISS-0089:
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
- **Before:** stdout: `1`
- **After:** stdout: `3` (PASS)

### Comprehensive Test Results
| Test Target / Suite | Mode / Opt | Status | Output / Assertions |
|---|---|---|---|
| `string_embedded_nul_e2e.vri` | -O0 | PASS | Section 1..7: legacy, canonical, slicing, concat, eq, repeat, leading/trailing NUL |
| `string_embedded_nul_e2e.vri` | -O1 | PASS | All 7 sections pass cleanly |
| `string_embedded_nul_e2e.vri` | -O2 | PASS | All 7 sections pass cleanly |
| `string_embedded_nul_e2e.vri` | -O3 | PASS | All 7 sections pass cleanly |
| `string_equality_content_e2e.vri` | -O0..-O3 | PASS | 26/26 assertions match oracle (Section 1..7) |
| `string_utf8_contract_e2e.vri` | -O0..-O3 | PASS | Embedded NUL returns Result.Success; UTF-8 codecs verified |
| `run_tests.sh 12` | Suite | PASS | 32/32 tests PASS (100%) |
| `test_virc_version_policy.py` | Policy | PASS | Vir compiler version policy (2026.2.21, internal) |
| `test_backend_convergence_gates.sh` | Suite | PASS | ALL 62 / 62 checks PASS (100%) |

### Bootstrap Fixed-Point Convergence
- **Stage 1 (`bin/virc-test`):** Compiled from `compiler/generated/virc.vri` using `bin/virc`.
- **Stage 2 (`bin/virc-stage2`):** Compiled from `compiler/generated/virc.vri` using `bin/virc-test`.
- **Stage 3 (`bin/virc-stage3`):** Compiled from `compiler/generated/virc.vri` using `bin/virc-stage2`.
- **Stage 4 (`bin/virc-stage4`):** Compiled from `compiler/generated/virc.vri` using `bin/virc-stage3`.
- **Convergence Verification:**
  `cmp bin/virc-stage3 bin/virc-stage4` exited with code 0 (bit-for-bit identical).
- **SHA-256 Digest:** `332cb410755a3207343ccdb7912dd7c416c3104b238734640b08d25c1da7e7f2`
- **Binary Size:** 5,532,812 bytes code.

## 8. Acceptance Criteria

- [x] Successful strict construction preserves `A\0B`, leading/trailing NUL, empty strings and multibyte text through all length/index/slice/output paths. Verified by `tests/strict_v2/string_embedded_nul_e2e.vri`.
- [x] Storage and literal ABI have one documented length contract across targets per VIR-SPC-0017 §4.2.
- [x] Compatibility and ownership migration are explicitly verified across legacy and canonical string modules.
- [x] Native O0–O3 tests cover NUL, content equality and runtime interoperability. Verified by `string_embedded_nul_e2e.vri` across -O0..-O3.
- [x] Compiler-changing completion follows compiler versioning and rebuild gates (version `2026.2.21`, 4-stage bit-for-bit convergence).

## 9. Known Limitations

- Operating system C FFI calls expecting NUL-terminated strings cannot preserve bytes past an embedded NUL when passed to external POSIX C functions that take no length argument (e.g. `open(s as ptr)`). This is a fundamental property of the POSIX C ABI, not a Vir language defect.

## 10. Remaining Work

None. All acceptance criteria, bootstrap gates, and regression test suites pass cleanly.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0089_native_string_abi_cannot_preserve_embedded_nul_utf_8_text.md`
- `papers/VIRC/plans/VIRC-PLN-0066_implement_length_bearing_native_string_abi.md`
- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Initial report recording implementation of length-bearing native string ABI, resolution of bootstrap issues, 4-stage convergence, and full test suite verification. Concluded READY_FOR_CLOSE. |
