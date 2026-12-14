# Pinned Unicode 17.0.0 inputs

These files are official Unicode data, distributed under [LICENSE.txt](LICENSE.txt).
`SHA256.json` records the SHA-256 of every vendored `.txt` input. Version upgrades
require changing the pin and re-running the native conformance suite.

Sources:

- [UCD.zip](https://www.unicode.org/Public/17.0.0/ucd/UCD.zip): UnicodeData,
  SpecialCasing, PropList, DerivedCoreProperties, DerivedNormalizationProps,
  CompositionExclusions, NormalizationTest, ReadMe;
  `auxiliary/GraphemeBreakProperty.txt`, `auxiliary/GraphemeBreakTest.txt`,
  `emoji/emoji-data.txt` are stored here by basename.
- [allkeys.txt](https://www.unicode.org/Public/17.0.0/uca/allkeys.txt): complete
  Default Unicode Collation Element Table (DUCET).
- [CollationTest.zip](https://www.unicode.org/Public/17.0.0/uca/CollationTest.zip):
  `CollationTest_NON_IGNORABLE_SHORT.txt`.
- [Unicode license](https://www.unicode.org/license.txt).

From the repository root, regenerate tables and official-vector fixtures with
`python3 tools/generate_unicode_data.py`. Python is used only for offline data
generation; verification compiles and executes Vir fixtures natively through
`bash tests/test_unicode_conformance.sh` (O0–O3 by default).

Generated outputs are `stdlib/vir/str/ucd.vri`, `stdlib/vir/str/uca.vri`,
`stdlib/vir/virgex/unicodeClasses.vri`, and the
20 normalization fixtures under `tests/unicode_conformance/`. They contain all
20,034 normalization rows and 766 grapheme rows. DUCET verification reads the
vendored official ordering file, checks 208,039 adjacent valid scalar sequences,
and rejects its 30 rows containing ill-formed surrogate sequences. Strict UTF-8
has no representation for surrogate code points.

The pinned data covers Unicode categories, combining classes, White_Space,
default full upper/lower mappings (including contextual Final_Sigma), canonical
decomposition/composition, grapheme properties, and non-ignorable tertiary UCA.
Locale tailoring, compatibility normalization, case folding, and legacy `char`
script heuristics are outside this implementation claim. Binary Slice/Buffer
codecs preserve U+0000; native `string` storage is still constrained by
VIRC-ISS-0089.

Virgex serializes Letter, Nd, and White_Space classes from these same inputs,
including scalar-only negations, instead of delegating to an external regex
engine's Unicode version. Run `bash tests/virgex_unicode/testExport.sh` for
exhaustive ECMAScript Unicode-mode checks of the six exported sets at O0–O3;
`./run_tests.sh 28` also runs the native matching and malformed-byte contracts.
