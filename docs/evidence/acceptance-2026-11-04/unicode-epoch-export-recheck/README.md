# Independent review of the epoch and regex-export repair

Date: 2026-11-05, Asia/Ho_Chi_Minh.
Submitted transcript: attachment abd38022-96bc-41dc-9cd6-e2d42e66d6f2.
Compiler: installed bin/virc 2026.2.30, native macOS ARM64, SHA-256
`e4c916b899fe53693b67b54cf24171b57236389483933f281f6e7a52571faf3a`.
Local ECMAScript consumer: Node.js v22.14.0 with Unicode `u` flag.

## Decision

The ring epoch bug and the previously reported invalid regex-property names
are repaired. All four submitted probes pass independently. However,
**Unicode regex-export equivalence is still not verified: a new deterministic
parity probe finds eight semantic mismatches at every optimization level.**
The blanket READY_FOR_CLOSE / complete-spec-conformance claim is not supported.
Recommend keeping STLB-ISS-0056 open/reopened until these mismatches are fixed
or remaining work has an explicitly accepted, linked follow-up owner under
papers/STANDARD.md §15. No implementation or paper state was changed here.

## Confirmed repairs and executed checks

- `unicodeRingReuse.vri`: four checks per optimization level, **16/16 PASS**,
  executable exits 0. Reset and epoch advancement are now outside the
  `cur_count > 0` branch, fixing empty epsilon-only slots.
- `unicodeRegexExport.vri` plus the retained `checkRegexExport.cjs`: eight
  checks per level, **32/32 PASS**, both executable and Node oracle exits 0.
  `Letter`, `Decimal_Number`, `White_Space` and script aliases compile in the
  tested ECMAScript consumer. U+0345 is no longer accepted as a Letter.
- `unicodeClosureEdges.vri`: **84/84 PASS**, 21 per level, exits 0.
- `unicodeAtomMatching.vri`: **44/44 PASS**, 11 per level, exits 0.
- Combined four submitted probes: **176/176 checks PASS**, O0/O1/O2/O3.
- Three integration fixtures at O0, using native vir-test and exact expected
  stdout/exit oracles: **PASS 3 / FAIL 0 / BLOCKED 0**, runner exit 0.
- Paper registry check and validation exit 0: **549 production / 3 examples**.
  Native architecture checker: five gates, zero errors. Maintained sync,
  version-metadata and version-policy checks exit 0 (2026.2.30).
- STLB-RPT-0037 frontmatter now has updated 2026-11-05. STLB-RPT-0049 now
  distinguishes dynamic tagged capture vectors from fixed untagged scratch
  buffers, withdrawing its previous blanket zero-allocation statement.

Native runner source/module.list were inspected; no source under its src tree
was newer than bin/vir-test. Python was used only for maintained sync/version
workflows that have no verified native equivalent.

## P2: Script properties do not preserve the native predicates

At `stdlib/vir/virgex/virgex.vri:697–700`, scalar properties are serialized
using `sc=Han`, `sc=Hangul`, `sc=Hiragana` and `sc=Katakana`. The native
predicates in `stdlib/vir/str/char.vri:39–58` are block/range predicates.
Unicode Script membership differs from these block ranges. Correct property
spelling fixes syntax but does not make the recognized languages equivalent.

Retained `../unicodeRegexParity.vri` emits each source, input, native fullMatch
result and actual toRegex output. `checkRegexParity.cjs` compiles that exact
output with `new RegExp(..., 'u')` and compares results. It does not reconstruct
or substitute the proposed regex in the oracle.

Observed counterexamples:

- `@cjk`, U+3005 `々`: native false; exported regex true.
- `@hangul`, U+A960 `ꥠ`: native false; exported regex true.
- `@hiragana`, U+3099 combining dakuten: native true; exported regex false.
- `@katakana`, U+30FC `ー`: native true; exported regex false.
- Each corresponding negated atom also disagrees in the opposite direction.

Four ordinary script controls (`中`, `한`, `あ`, `ア`) agree. For each
O0/O1/O2/O3: Vir compilation and execution exit 0; the parity oracle reports
**4 PASS / 8 FAIL**, FAILED_CHECKS 8, exit **1**. This is 32 mismatches over
48 executed comparisons across optimization levels, independent of the old
syntax errors and independent of the repaired ring buffer.

VIR-SPC-0027 §2.2 binds evaluation to the canonical predicates and §3.1 lists
their block/range scopes, while §5.3 illustrates Unicode property export.
The current implementation chooses different sets on the two sides. Generate
the regex from the same canonical classification policy, including negation,
and retain tests at script/block boundaries. If the intended contract changes,
resolve the normative ambiguity explicitly; do not silently widen native
predicates or edit a SPEC merely to make a narrow export probe pass.

## Remaining architecture and verification limits

- `pattern/engine.vri:636` still contains its own UTF-8 decoder. This snapshot
  does not import/call `str.unicode`, `utf8_width` or `utf8_scalar`; therefore
  canonical codec delegation required by VIR-SPC-0027 §2.2 remains unfinished.
  The transcript's attempted delegation is not evidence of active integration.
- No new memory corruption was observed in the focused executions. No heap
  allocation trace, lifetime proof, full malformed-UTF-8 matrix, concurrency
  stress or asymptotic performance verification was performed. Qualified
  allocation wording is an improvement, not complete memory-safety evidence.
- The full repository suite, other compiler targets, PCRE consumers, all
  allocator fixtures and LRU were not rerun in this scoped follow-up. Prior
  independently recorded passing matrices are historical evidence, not new
  executions here.
- `git diff --check` still reports an extra blank line at engine.vri EOF; this
  is a minor formatting issue and not the reason verification failed.

## Reproduce

From the repository root:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/unicodeRegexParity.vri -O0 -o /private/tmp/unicode-regex-parity
/private/tmp/unicode-regex-parity > /private/tmp/unicode-regex-parity.log
node docs/evidence/acceptance-2026-11-04/unicode-epoch-export-recheck/checkRegexParity.cjs /private/tmp/unicode-regex-parity.log
```

Repeat at O1/O2/O3. Expected for equivalent engines: FAILED_CHECKS 0, exit 0.
Observed: FAILED_CHECKS 8, exit 1. Build logs/executables are under
`/private/tmp/vir-unicode-final-review/`; retained stdout and runner logs are
under logs/ beside this document.

Reviewer changes are limited to the focused parity fixture, its mapping in
the existing nearest module.list, this Node interoperability oracle and
evidence directory. Prior probes and evidence were preserved. No installed
tool, implementation, canonical SPEC, or ISSUE/REPORT state was modified.
