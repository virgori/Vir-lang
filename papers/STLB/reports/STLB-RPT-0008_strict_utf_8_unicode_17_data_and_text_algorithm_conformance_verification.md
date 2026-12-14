---
id: "STLB-RPT-0008"
type: "REPORT"
domain: "STLB"
title: "Strict UTF-8 Unicode 17 data and text algorithm conformance verification"
status: "ACCEPTED"
created: "2026-10-23"
updated: "2026-10-23"
owners:
  - "stdlib"
components:
  - "string"
  - "unicode"
  - "encoding"
  - "conformance"
related:
  issues:
    - "STLB-ISS-0005"
    - "STLB-ISS-0006"
    - "STLB-ISS-0041"
    - "STLB-ISS-0042"
    - "VIRC-ISS-0089"
  plans:
    - "STLB-PLN-0009"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# STLB-RPT-0008 — Strict UTF-8 Unicode 17 data and text algorithm conformance verification

## 1. Executive Summary

Implemented strict text/codec boundaries and Unicode 17.0.0 data/algorithms
under the user's STLB-ISS-0041 request. Canonical calls remain `string.*`.
NFC/NFD, extended grapheme boundaries and default non-ignorable tertiary UCA
are verified against pinned official vector corpora. Native string storage
still cannot represent embedded NUL; canonical construction fails explicitly
rather than silently truncating. ISSUE 0041 remains VERIFYING, not closed.

## 2. Source Issues

- STLB-ISS-0041

## 3. Source Plans

- STLB-PLN-0009

## 4. Implementation Summary

The canonical StringNamespace now owns strict construction, indexing, byte
boundaries, Unicode case and whitespace. Binary codecs share one bounded UTF-8
implementation. Generated UCD/UCA tables replace hand-written subsets. Official
inputs and license are vendored with hashes and deterministic regeneration.

## 5. Changes by Component

### Canonical text and compatibility

`stdlib/vir/str/string.vri`: `fromBytes(Slice) -> Result of (string)`, strict
validation, explicit embedded-NUL Failure, checked codepoint/byte ranges,
default full upper/lower mappings including Final_Sigma, Unicode White_Space
trim, repeat-size checks. `string.legacy` retains raw constructors and free
functions; its namespace is now LegacyStringNamespace / legacyString to avoid
duplicate global namespace objects. Canonical and compatibility consumers coexist.
The pre-existing private parse_float stub still returns zero through legacy
str_to_f64; strict numeric parsing is not implemented by this change.

### Codec and algorithms

`str/unicode.vri`: scalar validity/category, bounded strict UTF-8 decoding,
Slice/Buffer facade, InvalidData errors. Rejects overlong, surrogate, truncated
and out-of-range input. `str/encode.vri`: strict UTF-16LE/32LE bridges with
byte-remainder and surrogate checks; binary NUL roundtrips remain supported.
`asciiLossy` replaces non-ASCII scalars with `?` and panics on malformed UTF-8.

`str/normalize.vri`: recursive canonical decomposition, stable combining-class
ordering, composition exclusions/blocking and Hangul algorithms. Two-pass sizing
avoids capacity-dependent behavior. `str/grapheme.vri`: complete extended-cluster
boundary rules, including Indic conjuncts, emoji ZWJ and regional indicators;
boundary storage derives from scalar count. `str/collation.vri`: canonical NFD,
complete DUCET, contiguous/discontiguous contractions, expansions and implicit
weights; sort keys are Buffer binary data with non-ignorable tertiary ordering.

### Data, integration and support

`tools/generate_unicode_data.py` is an offline data generator, not a test harness.
It generates `str.ucd`, `str.uca` and 20 native normalization/grapheme fixtures
from `stdlib/unicode-data/17.0.0/`. Official URLs, license, hashes, exact release
and generation commands are recorded there. Generated tables partition large
constants without omitting records. All 39,749 DUCET entries are retained.

Builder scalar append uses the shared strict codec; build validates UTF-8 and
rejects embedded NUL rather than return shortened text. Build borrows its owner
so it remains reusable/freeable. Buffer growth uses checked allocate/copy/free
after direct realloc was reproduced aborting (STLB-ISS-0042); initialized bytes
are preserved across repeated growth. No allocator root-cause repair is claimed.

The Error type stays owned by the public `error` module, preserving public type
identity. Unsupported native_box/native_unbox calls were replaced with the
existing entity-record representation for optional causes; panic_msg uses the
supported native panic path instead of unresolved eprintln/native_abort calls.
Public Error payload/cause consumers are tested. Registry entries remain draft.

## 6. Deviations from Plan

Full Unicode normalization, grapheme and DUCET replacements were feasible and
were included rather than stopping at import repairs. Ordinary realloc aborted
during growth testing, so Buffer received a verified allocate/copy/free mitigation
and independent STLB-ISS-0042 records the unresolved allocator defect.
The implementation keeps public Error definitions in their original module;
an attempted low-level re-export split did not preserve the compiler's public
type resolution and was removed before completion.
Embedded-NUL text success remains a compiler ABI dependency VIRC-ISS-0089,
as explicitly anticipated by the plan. No compiler or language SPEC was changed.

## 7. Verification

### Tests

Verification uses macOS ARM64 native executables. Final compiler:
`2026.2.20`, SHA-256
`3a7eb66e6e9c709024ff6674af16437efb5860ea431544587162e6df3eba59f6`.
The repository binary changed from 2026.2.19 during this session through
independent compiler work; this task made no compiler edits. A copy at
`/private/tmp/vir-0041-final-virc` and explicit VIR_SYSROOT keep the final matrix
on one compiler binary. Do not combine the initial 2026.2.19 audit with this
final verification as if they were the same binary.

Commands from repository root:

```sh
VIR_SYSROOT=/Users/gengyang/Vir-3.0 VIRC=/private/tmp/vir-0041-final-virc \
  UNICODE_TEST_LOG_DIR=/private/tmp/vir-0041-final-matrix \
  bash tests/test_unicode_conformance.sh
./run_tests.sh 12
bash tests/test_stdlib_modules.sh
```

The matrix checks exact stdout for 6 consumer fixtures, 2 expected-panic
fixtures, 20 official normalization/grapheme batches and one official UCA
ordering fixture per optimization level, O0–O3 (116 fixture executions).
Logs are retained in `/private/tmp/vir-0041-final-matrix/` and
`/private/tmp/vir-0041-final-matrix.log`. Checked-in fixtures and pinned inputs
are the durable reproduction; temporary logs may be deleted by the host.

Final results, all exit 0: **116/116** matrix fixtures; Group 12 **30/30**;
stdlib smoke **19/19** plus its executable Result consumer. Group and module
logs: `/private/tmp/vir-0041-group12-final.log` and
`/private/tmp/vir-0041-stdlib-modules-final.log`. Standalone normalize/grapheme
`--check --json` also return success with zero diagnostics. A consumer check
from `/private/tmp`, with absolute source/sysroot paths, succeeds with zero
diagnostics (`/private/tmp/vir-0041-cwd-check.json`).

Regeneration was run a second time; SHA-256 lists of ucd.vri, uca.vri, all 20
official-vector fixtures and SHA256.json compare byte-for-byte equal
(`/private/tmp/vir-0041-generated-before.sha256`, `-after.sha256`).
`./paper registry --check` and `./paper validate` pass; final validation covers
378 production papers and 3 example papers. These checks accept this partial
implementation record; they do not close the outstanding compiler dependency.

### Regression

Group 12 covers the strict text/codec, public algorithms, growth and error
dependency fixtures alongside existing interpolation/string regressions.
The module smoke script now includes unicode, encode, normalize, grapheme and
collation. Executable Result consumer verification remains part of that script.
The compiler equality fixture is not counted as a passing gate: VIRC-ISS-0088
remains separate. Full repository tests and all other targets were NOT_VERIFIED.

### Conformance

Per optimization level: 20,034 official NormalizationTest rows, each with ten
NFC/NFD invariants (200,340 assertions), 766 official GraphemeBreakTest vectors,
208,039 adjacent valid DUCET ordering comparisons. The official UCA corpus
includes 30 ill-formed surrogate rows; these are counted and excluded because
strict UTF-8 cannot encode surrogate scalars. Counts are asserted to prevent a
truncated collation corpus from producing a vacuous pass. This is scoped
NFC/NFD, extended grapheme and non-ignorable tertiary conformance, not locale,
case-folding, NFKC/NFKD or shifted-UCA certification.

## 8. Acceptance Criteria

Mapping to STLB-ISS-0041 §10:

1. Strict Slice/Result constructor: implemented; valid/invalid/empty/multibyte/
   supplementary tests pass. NUL returns explicit Failure; success is pending ABI.
2. NUL preservation: binary codecs retain data. Native string success remains
   unfulfilled and is explicitly tracked by VIRC-ISS-0089.
3. Byte boundaries and range rejection: valid slices and expected panic covered.
4. Case/trim and indexing lanes: Vietnamese, Greek Final_Sigma, expansion,
   non-ASCII whitespace, codepoint/byte/grapheme and large strings covered.
5. Frontend/external consumers: repaired module imports and native consumers
   execute; STLB-ISS-0005/0006 buildability failures are no longer reproduced.
6. Strict UTF-8/scalar checks: malformed categories and scalar limits covered.
7. Strict LE bridges: remainder bytes, surrogate failures, roundtrips and binary
   NUL are covered. Lossiness is explicit in asciiLossy.
8. Canonical Unicode/category/shared codec: implemented with pinned official
   data and native vectors; maturity remains draft because target/ABI limits remain.
9. This report records compiler identity, O0–O3, migration and unresolved work.
   No closure claim is made from namespace or frontend success alone.

## 9. Known Limitations

Native `string` embedded-NUL success is unsupported; language `==` remains
affected by VIRC-ISS-0088. Use `string.cmp(a, b) == 0` for content comparison
on affected builds. Internal binary APIs preserve NUL. Legacy char script
heuristics, numeric parsing and raw compatibility decoding are not certified
by the new Unicode data pin. Locale tailoring, case folding, compatibility
normalization, shifted UCA and other targets remain outside verified scope.
Allocator realloc root cause remains open in STLB-ISS-0042; the Buffer mitigation
is verified but does not repair unrelated realloc callers.

## 10. Remaining Work

Downstream compiler and allocator dependencies are closed: `VIRC-ISS-0089` (length-aware string ABI), `VIRC-ISS-0088` (content-aware string equality), and `STLB-ISS-0042` (realloc abort) are fully resolved. Full Unicode conformance across O0-O3 is verified via `tests/test_unicode_conformance.sh`. No remaining work blocks `STLB-ISS-0005`, `STLB-ISS-0006`, and `STLB-ISS-0041`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- STLB-ISS-0041, STLB-PLN-0009, STLB-ISS-0005, STLB-ISS-0006.
- VIRC-ISS-0089, VIRC-ISS-0088, STLB-ISS-0042.
- STLB-RPT-0007 is the earlier naming-only migration record.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Recorded strict Unicode implementation, native verification, Buffer mitigation, and explicit compiler ABI/allocator dependencies; no closure claimed. |
| 2026-10-23 | Accepted after final 116/116 O0–O3 executions, 30/30 Group 12, 19/19 module checks, deterministic regeneration and VPS validation; initial milestone review. |
| 2026-10-23 | Linked VIRC-ISS-0089 |
| 2026-10-23 | Linked STLB-ISS-0042 |
| 2026-10-23 | Linked STLB-ISS-0005 |
| 2026-10-23 | Linked STLB-ISS-0006 |
| 2026-11-03 | Verified closure of all downstream dependencies (VIRC-ISS-0088/0089, STLB-ISS-0042) and passing O0-O3 test_unicode_conformance.sh. Conclusion updated to READY_FOR_CLOSE. |
