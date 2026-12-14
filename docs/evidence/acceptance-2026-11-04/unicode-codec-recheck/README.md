# Independent review of canonical codec and regex range repair

Date: 2026-11-05, Asia/Ho_Chi_Minh.
Submitted transcript: attachment fa1a7bf0-ec53-429e-8465-83e63ec03646.
Installed compiler: bin/virc 2026.2.30, SHA-256
`e4c916b899fe53693b67b54cf24171b57236389483933f281f6e7a52571faf3a`.

## Result

The two previous scoped fixes are confirmed: block/script boundary mismatches
are repaired for the retained samples, and the engine now actually delegates
to `str.unicode`. The submitted five-probe matrix passes **224/224 checks**.
No new formatting regression was observed in error.vri's tested paths.

Two qualifications prevent certifying the report's unrestricted 100% parity
and its submitted malformed-input evidence: the original malformed probe does
not contain the bytes it claims, and Unicode-category export still depends on
the consumer's Unicode version. No implementation, SPEC or paper state was
changed by this review.

## Independently confirmed checks

- `unicodeRegexParity.vri` and Node oracle: **48/48 comparisons PASS**, twelve
  per O0/O1/O2/O3; executable and oracle exits 0.
- `unicodeRegexExport.vri` and Node oracle: **32/32 PASS**, eight per level.
- `unicodeRingReuse.vri`: **16/16 PASS**, four per level.
- `unicodeClosureEdges.vri`: **84/84 PASS**, 21 per level.
- `unicodeAtomMatching.vri`: **44/44 PASS**, eleven per level.
- Correctly constructed malformed inputs in new
  `../unicodeMalformedBytesAudit.vri`: **20/20 PASS**, five per level,
  executable exits 0.
- New `../errorFormatAudit.vri`: **12/12 checks PASS**, plain formatting,
  embedded-NUL message and cause-chain formatting per level, executable exits
  0. The binary message and expected output are constructed from actual bytes;
  the resulting formatted string has length 21 and retains its NUL and tail.
- Seven native-regression rows at O0: **PASS 7 / FAIL 0 / BLOCKED 0**, runner
  exit 0. Exact stdout/exit oracles cover three pattern integrations,
  error_text_dependency, string_utf8_contract, Unicode algorithms and buffer
  growth. See regressions.tsv and logs/regressions.log.
- Paper registry check and validate exit 0: **549 production / 3 examples**.
  Native architecture checker: five gates, zero errors. Source sync, compiler
  metadata and version policy pass at 2026.2.30. The maintained Python
  maintenance workflows have no verified native replacement; contracts use
  native vir-test. Its source/module.list were inspected; no src file was
  newer than the installed runner.
- `git diff --check` for the three implementation files under review returns
  clean. This is scoped, not a claim that every unrelated dirty file is clean.

## P2: Submitted malformed test uses ASCII instead of malformed UTF-8

The submitted test was found at `/private/tmp/test_utf8_malformed.vri`, not as
a retained repository fixture. Its snapshot is saved here as
submittedMalformedProbe.txt. It builds/runs at O0 with exit 0 and five PASS
messages, matching the transcript.

However, `compiler/src/frontend/lexer/strings.vri` handles the listed simple
escapes and retains an unknown escaped character as itself; it does not decode
`\xHH` in this path. The submitted spelling `"\xE4\xB8"` therefore has:

```text
actual length:     6
actual first byte: 120 ('x')
actual text:       xE4xB8
claimed bytes:     E4 B8
```

The other claimed malformed literals have the same problem. Rejecting a
multi-character ASCII string with a single-scalar atom does not verify
malformed-byte decoding. Finding A in ASCII `x80A` does not verify recovery
after byte 0x80. Consequently STLB-RPT-0049 §7.6 must not use that original
probe as its malformed-input evidence.

The reviewer added a durable replacement, `unicodeMalformedBytesAudit.vri`,
using `native_write_u8` and verified `stringFromBytes` to construct E4 B8,
C1 81, ED A0 80, F4 90 80 80, and 80 41. All five real cases pass at every
optimization level. This repairs the evidence gap for those cases and supports
the codec implementation; it does not establish every malformed-prefix or
Unicode maximal-subpart rule. There is no need to add hex-escape syntax to
the language merely to fix this test.

## P2: Unicode version drift still changes exported regex semantics

The checked-in `stdlib/vir/str/ucd.vri` uses **Unicode 17.0.0**.
`stdlib/unicode-data/17.0.0/UnicodeData.txt:30291` records U+16EA0 (BERIA ERFE
CAPITAL LETTER ARKAB) as Lu, and the native isAlpha predicate accepts it.
The actual tested regex consumer is **Node.js v22.14.0**, whose
`process.versions.unicode` reports **16.0**.

At `stdlib/vir/virgex/virgex.vri:720–730`, Letter and Decimal_Number are still
delegated to the external engine's property tables, without a Unicode data
version contract. New `../unicodeVersionParity.vri` emits actual native
matching results and actual toRegex output; the existing parity oracle then
checks those outputs without rewriting them:

```text
@alpha  U+16EA0: native=true  regex=false
@-alpha U+16EA0: native=false regex=true
```

At every O0/O1/O2/O3: Vir build/run exit 0, parity oracle **FAILED_CHECKS 2**,
exit **1**. These are eight mismatches across eight executed comparisons.
Both inputs are valid UTF-8 scalars, so this is independent of malformed-byte
or JavaScript lone-surrogate semantics. The original twelve parity samples
remain passing; the newer character is outside that sample coverage.

VIR-SPC-0027 §§2.2/3.1 binds native categories to the canonical registry.
For the declared export boundary, either require and verify a consumer with
compatible Unicode data, or serialize the canonical category sets when older
consumers are supported. Record the Unicode version in the support matrix,
cover positive and negated atoms, and qualify STLB-RPT-0049's “100% parity”
claim. Do not infer complete equivalence from twelve passing examples or
silently change the canonical UCD to fit one consumer.

## Source and scope

- `engine.vri` imports utf8_width/utf8_scalar from str.unicode and its decoding
  wrapper calls both. The prior unintegrated-codec finding is resolved.
- Script exports now use ranges agreeing with the four native block predicates
  for the retained boundary samples, including negation. The prior Script vs
  Block mismatch is resolved within that coverage.
- `error.vri` no longer imports string.legacy and uses native string operations
  and literals for formatting. Scoped dependent consumers and formatting
  probes pass; no error-kind, cause-chain or binary-message regression was
  found in those runs.
- The error formatting checks are runtime observations, not a general lifetime
  or memory-safety proof. Full repository regressions, cross-target behavior,
  concurrent access, long-run allocation profiles and complete malformed-input
  recovery were not verified.
- The previous GPU/Windows audit is separate work and was not rerun or modified
  for this Unicode follow-up.

## Reproduction and artifacts

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/unicodeVersionParity.vri -O0 -o /private/tmp/unicode-version-parity
/private/tmp/unicode-version-parity > /private/tmp/unicode-version-parity.log
node docs/evidence/acceptance-2026-11-04/unicode-epoch-export-recheck/checkRegexParity.cjs /private/tmp/unicode-version-parity.log
./bin/virc docs/evidence/acceptance-2026-11-04/unicodeMalformedBytesAudit.vri -O0 -o /private/tmp/unicode-malformed-bytes
/private/tmp/unicode-malformed-bytes
./bin/vir-test --manifest docs/evidence/acceptance-2026-11-04/unicode-codec-recheck/regressions.tsv --fixtures tests/strict_v2 --virc ./bin/virc --target macos-arm64 --opt-level -O0
```

Repeat the first two probes at O1/O2/O3. Retained stdout/oracle logs are in
logs/. Build logs and executables are in
`/private/tmp/vir-unicode-codec-review/`. Reviewer additions are the three
focused probes and their mappings in the existing module.list, the regression
manifest and this evidence directory. Prior evidence is preserved.

Source hashes at verification:

- engine.vri: `e1e9de380421b31ad7e327f6e0f58db24f101447d4f710c9de4a689e9435e026`
- virgex.vri: `b3de209ea447a26ad4b08255dc86df6745f89676d75877951b52c943748bbd8f`
- error.vri: `b88944ba17919bdbb1acb87c47a2d5fc626dbfdc00d47e5bdde130c98ac61cf9`
