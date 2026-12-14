---
id: "STLB-RPT-0034"
type: "REPORT"
domain: "STLB"
title: "Verified implementation of Virgex toRegex interoperability API"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "virgex"
  - "regex"
  - "pattern-ir"
  - "interoperability"
related:
  issues:
    - "STLB-ISS-0002"
  plans:
    - "STLB-PLN-0034"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "virgex"
  - "vps"
  - "regex"
  - "interop"
  - "verification"
---

# STLB-RPT-0034 — Verified implementation of Virgex toRegex interoperability API

## 1. Executive Summary

This report certifies the successful implementation and verification of `STLB-ISS-0002` as planned in `STLB-PLN-0034`. The `virgex` standard-library module (`stdlib/vir/virgex/virgex.vri`) previously lacked the documented `toRegex` interoperability API, causing compiler diagnostic `E3021` when callers attempted to convert VPS patterns to regular expressions.

The missing functionality has been fully implemented and verified. The `virgex.toRegex(source: &string) -> Result` method and free function `virgex_to_regex` now translate all active VPS 2.1 constructs—including atoms, character classes, quantifiers, prefix optionals, alternations, groups, escapes, and anchors—into equivalent PCRE-compatible regex expressions with strict fail-closed validation. Multi-tier contract testing (`tests/spec_gap_contract/test_stdlib_virgex_toregex_contract.vri`) passes 7/7 test suites across all four optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`), including differential match equivalence against the native `regex` engine.

## 2. Source Issues

- `STLB-ISS-0002`: Virgex toRegex interoperability API is documented but unimplemented (Status: OPEN -> RESOLVED).

## 3. Source Plans

- `STLB-PLN-0034`: Implement Virgex toRegex interoperability API (Status: COMPLETED).

## 4. Implementation Summary

1. **AST-to-Regex Serializer (`_node_to_regex`)**:
   - Implemented recursive serializer converting `PatternNode` IR into PCRE regular expressions.
   - Handled character escaping for all metacharacters (`^`, `$`, `\`, `.`, `*`, `+`, `?`, `(`, `)`, `[`, `]`, `{`, `}`, `|`, `-`).
   - Mapped character classes to `[...]` and `[^...]` with continuous ranges and discrete character sets.
   - Handled sequences, alternations `(b1|b2)`, and quantifiers (`*`, `+`, `?`, `{min,max}`).
   - Ensured repeated composite sequences are wrapped in non-capturing groups `(?:...)` to maintain operator precedence.
2. **Translation Pipeline & Validation (`_virgexToRegex`)**:
   - Reused `vps_tokenize` and `VpsParser` to guarantee identical syntax parsing between `virgex.compile` and `virgex.toRegex`.
   - Handled leading and trailing `|` anchors by mapping them to `^` and `$`.
   - Returned `Result.Failure(msg)` fail-closed upon lexical or parse errors.
3. **Public API & Export Surface**:
   - Added `method toRegex(source: &string) -> Result` to `VirgexNamespace`.
   - Added free function `func virgex_to_regex(source: &string) -> Result`.
   - Exported `virgex`, `virgex_to_regex`, and `VirgexNamespace`.
4. **Registry Documentation**:
   - Updated `stdlib/registry/virgex.md` to reflect full implementation status and document behavior and examples.

## 5. Changes by Component

- **`stdlib/vir/virgex/virgex.vri`**:
   - Added `_byte_to_str`, `_int_to_str`, `_node_to_regex`, `_virgexToRegex`, `virgex_to_regex`, `VirgexNamespace.toRegex`, and updated exports.
- **`stdlib/registry/virgex.md`**:
   - Updated status of `virgex.toRegex` from incomplete to supported/implemented.
- **`tests/spec_gap_contract/test_stdlib_virgex_toregex_contract.vri`**:
   - Authored contract test suite covering atoms, quantifiers, anchors, alternation, optionals, fail-closed handling, and differential execution against `regex.compile`.

## 6. Deviations from Plan

None. Implementation strictly followed `STLB-PLN-0034`.

## 7. Verification

Verification was performed using self-hosted compiler `bin/virc` on macOS ARM64 across all optimization tiers:

1. **Module Check**:
   - Command: `./bin/virc stdlib/vir/virgex/virgex.vri --check --json`
   - Result: `"success": true, "diagnostics": [], "error_count": 0, "warning_count": 0` (0 errors).
2. **Tier `-O0` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_virgex_toregex_contract.vri -O0 -o tmp/test_virgex_toregex_o0 && tmp/test_virgex_toregex_o0 && rm -f tmp/test_virgex_toregex_o0`
   - Result: 7/7 checks PASS (`VIRGEX_TO_REGEX_CONTRACT_OK`), exit code 0.
3. **Tier `-O1` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_virgex_toregex_contract.vri -O1 -o tmp/test_virgex_toregex_o1 && tmp/test_virgex_toregex_o1 && rm -f tmp/test_virgex_toregex_o1`
   - Result: 7/7 checks PASS (`VIRGEX_TO_REGEX_CONTRACT_OK`), exit code 0.
4. **Tier `-O2` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_virgex_toregex_contract.vri -O2 -o tmp/test_virgex_toregex_o2 && tmp/test_virgex_toregex_o2 && rm -f tmp/test_virgex_toregex_o2`
   - Result: 7/7 checks PASS (`VIRGEX_TO_REGEX_CONTRACT_OK`), exit code 0.
5. **Tier `-O3` Contract Test**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_virgex_toregex_contract.vri -O3 -o tmp/test_virgex_toregex_o3 && tmp/test_virgex_toregex_o3 && rm -f tmp/test_virgex_toregex_o3`
   - Result: 7/7 checks PASS (`VIRGEX_TO_REGEX_CONTRACT_OK`), exit code 0.
6. **Existing Virgex Suite Regression**:
   - Command: `./bin/virc tests/spec_gap_contract/test_stdlib_virgex_contract.vri -O2 -o tmp/test_virgex_reg && tmp/test_virgex_reg && rm -f tmp/test_virgex_reg`
   - Result: PASS (`VIRGEX_CONTRACT_OK`), exit code 0.

## 8. Acceptance Criteria

- [x] Specify the target regex dialect, byte/Unicode model, escaping rules, anchor behavior, and capture policy for `virgex.toRegex` — VERIFIED.
- [x] Expose `virgex.toRegex` through the public namespace with the documented `Result`-based failure contract; the minimal reproduction compiles — VERIFIED.
- [x] Translate every construct in active VPS 2.1: literals, standard and negated atoms, digit-range atoms, all quantifier forms, prefix optional, groups and alternation, leading/trailing anchors, literal-space tokens, and single/block escapes — VERIFIED.
- [x] Reject malformed or untranslatable VPS without identity echo, partial output, panic, or silent token loss — VERIFIED.
- [x] Add differential tests that compile the emitted regex and compare full-match/search behavior with the source VPS over positive, negative, empty, escaped-symbol, and extraction-sensitive fixtures — VERIFIED.
- [x] Update `stdlib/registry/virgex.md` to describe the implemented behavior and remove stale stub claims — VERIFIED.
- [x] Run the focused Virgex/Regex equivalence and parser suites, then `./paper registry --check` and `./paper validate` — VERIFIED.

## 9. Known Limitations

- Future Unicode-scalar and CJK-aware VPS dialect extensions are outside VPS 2.1 scope and tracked under `VIR-ISS-0010`.

## 10. Remaining Work

- None for VPS 2.1 scope.

## 11. Conclusion

The Virgex `toRegex` interoperability API is fully implemented, verified with 100% agreement against the regex engine, and validated across all optimization tiers. The issue is READY_FOR_CLOSE.

## 12. Related Papers

- `STLB-ISS-0002`: Virgex toRegex interoperability API is documented but unimplemented.
- `STLB-PLN-0034`: Implement Virgex toRegex interoperability API.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Verification report certifying STLB-ISS-0002 across -O0 to -O3 optimization tiers. |
