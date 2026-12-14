# Canonical Unicode pattern contracts

Run `./run_tests.sh 28` from the repository root. It includes both native
fixtures at O0–O3, the exhaustive exported-set oracle, and existing Virgex
regressions. A focused native run is:

```sh
./bin/vir-test --manifest tests/virgex_unicode/manifest.tsv \
  --fixtures tests/virgex_unicode --virc ./bin/virc \
  --target macos-arm64 --opt-level -O0
bash tests/virgex_unicode/testExport.sh
```

The export driver compiles the real `virgex.toRegex` consumer at O0–O3 and
checks its six positive/negative alpha, digit, and space sets in Node with the
ECMAScript `u` flag. The independent oracle reads pinned UnicodeData.txt and
PropList.txt directly, including UnicodeData First/Last ranges. It compares
every valid scalar: 6,672,384 comparisons per level, plus isolated-surrogate
rejection checks. It rejects property escapes that delegate to the consumer's
Unicode version. Node must be installed; missing tools fail the command.

`nativeParity.vri` covers the Unicode 17 U+16EA0 counterexample, positive and
negative predicates, supplementary scalars, quantifiers, and CJK controls.
`malformedBytes.vri` constructs ten malformed sequences with native byte writes
and `stringFromBytes`, checks the resulting lengths and contents, verifies
rejection under both polarities, and covers two recovery cases and a valid CJK
control. It releases its scratch buffers and copied general-heap strings after
synchronous use. It deliberately does not use `\xHH` string literals: the
compatibility lexer does not decode them into the claimed bytes.

The generated private `virgex.unicodeClasses` fragment uses immutable literal
ranges without mutable caches or runtime range construction. Regenerate it
with the maintained offline `python3 tools/generate_unicode_data.py` workflow;
do not edit its ranges by hand. This does not remove existing parser or regex
serialization allocations. Native pattern input containing embedded NUL, PCRE,
other targets, concurrent execution, and allocation/performance profiling are
outside these tests.
