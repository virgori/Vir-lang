---
id: "VIRC-PLN-0066"
type: "PLAN"
domain: "VIRC"
title: "Implement length-bearing native string ABI"
status: "COMPLETED"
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
  plans: []
  reports:
    - "VIRC-RPT-0084"
supersedes: null
superseded_by: null
tags:
  - "string"
  - "abi"
  - "runtime"
  - "arm64"
  - "utf-8"
---

# VIRC-PLN-0066 — Implement length-bearing native string ABI

## 1. Objective

Resolve VIRC-ISS-0089 by implementing the canonical length-bearing native string ABI specified in VIR-SPC-0017 §4.2, preserving embedded NUL (`\0`, U+0000) throughout construction, byte length calculation, indexing, slicing, equality checking, and I/O.

## 2. Source Issues

- VIRC-ISS-0089: Native string ABI cannot preserve embedded NUL UTF-8 text.

## 3. Scope

### In Scope

- Compiler literal emission: Prepend 8-byte little-endian length to `.rodata` string literals and define literal symbols at offset 8.
- Machine code encoding: Update ARM64 (and x86-64) symbol and data fragment address resolution to add symbol offset (+8).
- Assembly printing: Emit length-prefixed data fragments in `.section __TEXT,__const` (Darwin) / `.section .rodata` (ELF) with symbol label at offset 8.
- Runtime stubs: Update `rt_str_len`, `rt_print_str`, and `rt_str_eq` to read length from `[ptr - 8]` and preserve all bytes without early NUL truncation.
- Standard library `string.legacy`: Update `_strCopy`, `str_byte_len`, `str_free`, `str_concat`, `str_cmp`, and text transformers to allocate and manage the 8-byte length prefix.
- Standard library `string`: Update `_textLength` to read length from `data - 8` in $O(1)$; remove temporary embedded-NUL rejection in `_textFromBytes`.
- Strict tests: Update `tests/strict_v2/string_utf8_contract_e2e.vri` to assert `Result.Success` for `string.fromBytes` on embedded NUL; add `tests/strict_v2/string_embedded_nul_e2e.vri`.
- Self-hosted bootstrap: Execute 4-stage compiler bootstrap (`virc-test` -> `virc-stage2` -> `virc-stage3` -> `virc-stage4`) to ensure bit-for-bit convergence.

### Out of Scope

- Compiler internal data structures: `StringBuilder` and `fat_str_*` inside the compiler already preserve raw byte lengths.
- C FFI boundary functions: POSIX OS environment parsing (`stdlib/vir/env.vri`) that consumes raw external C strings from libc `environ`.

## 4. Current Architecture

- `stdlib/vir/str/legacy.vri`: `_strCopy` allocates `len + 1` bytes and stores only payload + trailing NUL. `str_byte_len` scans memory byte-by-byte via `_strCstrLen` until reaching `0`. Consequently, `str_from_bytes(raw, 3)` with bytes `41 00 42` returns length 1.
- `stdlib/vir/str/string.vri`: `_textLength` scans until NUL. `_textFromBytes` scans input bytes and explicitly returns `ErrorKind.InvalidData` when encountering NUL to avoid silent truncation under the legacy ABI.
- `compiler/src/main/driver/pipeline/step_backend.vri`: String literals in `f_strs` are emitted into data fragments as raw payload bytes followed by a single NUL byte with symbol offset 0.
- `compiler/src/ir/mc/mc_printer/stubs_arm64.vri` and `compiler/src/lower/lir_codegen/calls.vri`: `rt_print_str` scans for NUL to compute length for `write(1, buf, len)`. `rt_str_eq` terminates comparison early upon encountering byte 0.

## 5. Proposed Architecture

Conforming to VIR-SPC-0017 §4.2, all native strings share an identical memory layout:

```
┌──────────────────────┬──────────────────────────────┬──────────────────┐
│  len: u64 (8 bytes)  │  UTF-8 payload (len bytes)   │  NUL (1 byte)    │
└──────────────────────┴──────────────────────────────┴──────────────────┘
                       ▲
                       │
              string register points here
```

Key invariant properties:
1. **Direct payload access**: String registers point to offset 8. Indexing `s[i]` accesses `native_read_u8(s, i)` with zero offset math.
2. **C FFI transparency**: Passing `s as ptr` to C functions (`write`, `puts`, `open`) yields a null-terminated C string pointing to the payload.
3. **$O(1)$ Length retrieval**: Byte length is retrieved instantaneously via `native_read_i64(s - 8, 0)` without scanning.
4. **Embedded NUL preservation**: Binary data and UTF-8 scalars including U+0000 are fully preserved. Length and content operations never truncate on NUL.
5. **Memory deallocation**: `str_free(s)` frees `((s as ptr) as int - 8) as ptr`.

## 6. Design Decisions

### Decision 1: Register points to payload start (offset 8) rather than allocation start (offset 0)

- **Rationale:** If the pointer addressed offset 0, every string access and every C FFI call would require adding 8, adding instruction overhead and complicating FFI bindings. Pointing to offset 8 keeps payload indexing identical to raw pointers and retains C compatibility.
- **Alternatives considered:** Pointer at offset 0 with a two-word fat pointer `(ptr, len)`. Rejected because it would change calling conventions and ABI registers across all compiler backends.

### Decision 2: Retain trailing NUL byte after payload

- **Rationale:** Allocating `8 + len + 1` bytes and placing `0` at `8 + len` costs 1 extra byte per string, but provides zero-cost interoperability with external C libraries whenever strings do not contain internal NULs.
- **Trade-offs:** 1 byte per string allocation overhead.

### Decision 3: Length comparison before byte comparison in equality checks

- **Rationale:** Comparing `*(a - 8) == *(b - 8)` provides an immediate $O(1)$ inequality check. When lengths match, full byte comparison over `len` bytes guarantees correctness even when bytes contain NUL.

## 7. Implementation Plan

### Phase 1 — Compiler literal emission and backend symbol offset

- `compiler/src/main/driver/pipeline/step_backend.vri`: Prepend 8-byte little-endian length to literal data fragments; set `mc_symbol_new(..., offset: 8)`.
- `compiler/src/backend/mc_encoder_arm64.vri`: Add symbol offset (+8) when resolving ADRP/ADD targets and exporting data symbols.
- `compiler/src/ir/mc/mc_printer.vri`: Emit `.section __TEXT,__const` on Darwin; place symbol label after length header.

### Phase 2 — Runtime stubs

- `compiler/src/lower/lir_codegen/calls.vri`: Update `emit_lir_rt_print_str_stub` to load length from `[x19, -8]`.
- `compiler/src/lower/lir_codegen/rt_stubs_base.vri`: Update `emit_lir_rt_str_len_stub` and `emit_lir_rt_str_eq_stub` to use length at offset -8.
- `compiler/src/ir/mc/mc_printer/stubs_arm64.vri`: Update assembly stubs for `_rt_print_str`, `_rt_str_len`, `_rt_str_eq`.

### Phase 3 — Bootstrap convergence

- Sync generated source: `python3 tools/sync_virc.py`.
- Run 4-stage self-hosted bootstrap (`virc-test` -> `virc-stage2` -> `virc-stage3` -> `virc-stage4`).
- Verify bit-for-bit identity between Stage 3 and Stage 4.
- Install Stage 3 to `bin/virc`.

### Phase 4 — Standard library updates

- `stdlib/vir/str/legacy.vri`: Update `_strCopy`, `str_byte_len`, `str_free`, `str_concat`, `str_cmp`, and all transformers.
- `stdlib/vir/str/string.vri`: Update `_textLength` to read length at offset -8; remove embedded NUL rejection in `_textFromBytes`.

### Phase 5 — Verification and Regression Testing

- Update `tests/strict_v2/string_utf8_contract_e2e.vri`.
- Create `tests/strict_v2/string_embedded_nul_e2e.vri`.
- Run full Group 12 test suite and backend convergence gates across -O0 to -O3.

## 8. Compatibility

- **Source compatibility**: 100% compatible. No user syntax changes.
- **ABI compatibility**: Internal string layout is upgraded to VIR-SPC-0017 §4.2.
- **C FFI compatibility**: Retained via trailing NUL byte at `8 + len`.
- **LSP / Tooling**: No impact.

## 9. Migration

- All components are migrated atomically across the bootstrap compiler rebuild.

## 10. Validation Plan

- Reproduction execution: Verify `str_from_bytes(raw, 3)` outputs `3`.
- Strict contract test: Verify `string.fromBytes(Slice(data: raw, len: 3))` returns `Result.Success` with byte length 3.
- Embedded NUL suite: Test leading NUL, trailing NUL, multiple internal NULs, indexing, slicing, concatenation, equality, and output across -O0, -O1, -O2, -O3.
- Group 12 and backend convergence: 100% PASS.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Unaligned memory access on strict platforms | Low | Medium | Align string data fragments to 8-byte boundaries. |
| Use of external C string pointers without prefix | Low | High | Legacy `_strCstrLen` retained for raw C-pointer interop; length-bearing ABI applied to Vir `string` type. |
| Stage 3/4 bootstrap divergence | Low | High | Ensure deterministic code generation and verify bit-for-bit hash match. |

## 12. Rollback Strategy

Revert changes in `compiler/src/main/driver/pipeline/step_backend.vri`, `compiler/src/backend/mc_encoder_arm64.vri`, and `stdlib/vir/str/` and rebuild bootstrap compiler from last stable checkpoint.

## 13. Exit Criteria

- [x] `VIRC-ISS-0089` reproduction script outputs `3` instead of `1`.
- [x] Strict construction `string.fromBytes(Slice(data: raw, len: 3))` returns `Result.Success(text)` with `string.bytes(text) == 3`.
- [x] Durable test `string_embedded_nul_e2e.vri` passes across `-O0..-O3`.
- [x] Group 12 tests pass 32/32.
- [x] Backend convergence gates pass 62/62.
- [x] 4-stage bootstrap bit-for-bit identical (`cmp bin/virc-stage3 bin/virc-stage4 == 0`).
- [x] Accepted implementation report `VIRC-RPT-0084` generated.
- [x] `./paper validate` passes with 0 errors.

## 14. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0089_native_string_abi_cannot_preserve_embedded_nul_utf_8_text.md`
- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md`
- `papers/VIRC/reports/VIRC-RPT-0084_implement_length_bearing_native_string_abi_verification_report.md`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-24 | Created plan for length-bearing native string ABI implementation under VIRC-ISS-0089. |
| 2026-10-24 | COMPLETED: Implemented length-bearing native string ABI, 4-stage bootstrap convergence verified, all exit criteria satisfied with VIRC-RPT-0084. |
