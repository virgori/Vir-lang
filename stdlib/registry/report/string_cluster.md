# Report — String cluster

**Registry:** [`../string.md`](../string.md) · [`../builder.md`](../builder.md) · [`../char.md`](../char.md) · [`../unicode.md`](../unicode.md) · [`../collation.md`](../collation.md) · [`../grapheme.md`](../grapheme.md) · [`../normalize.md`](../normalize.md) · [`../encode.md`](../encode.md)  
**Status:** design **closed**; implementation remains incomplete. See the dated
namespace update below; the original smoke table records an earlier audit.

## 2026-10-23 — Strict text and Unicode implementation

STLB-ISS-0041 / STLB-PLN-0009 now implement strict UTF-8 Slice/Result construction,
checked codepoint/byte slicing, Unicode 17.0.0 full default case/whitespace,
UTF-16LE/32LE bridges, generated NFC/NFD, extended grapheme segmentation and
complete non-ignorable tertiary DUCET data. Official inputs, hashes and license
are vendored under `stdlib/unicode-data/17.0.0/`; verification runs native Vir
fixtures with `bash tests/test_unicode_conformance.sh`. STLB-RPT-0008 records
the exact target, optimization matrix and remaining limits.

`string.fromBytes` rejects embedded NUL explicitly pending VIRC-ISS-0089.
Compiler equality remains VIRC-ISS-0088; legacy char heuristics remain outside
the data conformance claim. Registry maturity stays draft. The namespace-only
update and smoke table below are historical evidence, not current failures.

## 2026-10-23 — Canonical string namespace

The public entry is `import string` and calls use `string.*`. The built-in
`string` type coexists with that namespace in the executable strict fixture.
`vir/str/string.vri` exports only the namespace and its type; legacy free
functions moved to the explicit `string.legacy` compatibility entry at
`vir/str/legacy.vri`. Existing stdlib legacy dependency declarations now use
that compatibility identity.

This is a naming/export-boundary migration. It does not resolve compiler
string equality, NUL-based storage, strict UTF-8 construction, Unicode case
mapping, normalization or the encoding-module dependency failures observed in
the preceding survey. Public language equality remains `==`; for affected
compiler builds, use `string.cmp(a, b) == 0` for content comparison.

Current executable evidence is recorded in
[`STLB-RPT-0007`](../../../papers/STLB/reports/STLB-RPT-0007_canonical_string_namespace_and_legacy_export_isolation_verification.md)
for `STLB-PLN-0008`; the earlier table below is retained as history.

## Scope

| Module | Source |
|---|---|
| `string` | `str/string.vri` |
| `builder` | `str/builder.vri` |
| `char` | `str/char.vri` |
| `unicode` | `str/unicode.vri` |
| `collation` | `str/collation.vri` |
| `grapheme` | `str/grapheme.vri` |
| `normalize` | `str/normalize.vri` |
| Unicode `encode` | `str/encode.vri` — **clash** with flat `encode` → `encode/encode.vri` |

## Compile smoke

| Module | Result | Notes |
|---|---|---|
| `char` | **OK** | |
| `string` | FAIL | E3008 `char_len` / `byte_len` |
| `builder` | FAIL | via string |
| `encode` (flat) | FAIL | via string |
| `unicode` | FAIL | E1004 `*` |
| `collation` | FAIL | via string |
| `grapheme` / `normalize` | FAIL | E1001 |

## Naming

```text
string.len / string.slice / builder.append / char.isAscii
unicode.decode / grapheme.count / normalize.nfc
```

Public `str_*` is migration debt — registry wants `string.*`.

## Verdict

Docs closed under Decision B1 (pre-UCD). First fix: soft vs fat string entity fields so `string`/`builder` include. Resolve `encode` name collision (Unicode bridges vs wire base64/hex).
