# Independent verification of the Unicode closure follow-up

Date: 2026-11-05 (Asia/Ho_Chi_Minh).
Submitted transcript: attachment 2f66ab39-188d-49d4-9466-474e9b1313ef.
Compiler: installed bin/virc 2026.2.30, native macOS ARM64, SHA-256
`e4c916b899fe53693b67b54cf24171b57236389483933f281f6e7a52571faf3a`.

**Decision: the previous thirteen failing checks are repaired, but the complete
Unicode closure claim still fails independent verification.** Recommend
STLB-ISS-0056 REOPENED and revising STLB-RPT-0049's READY_FOR_CLOSE conclusion.
No paper states or implementation were changed by this reviewer.

## Repairs independently confirmed

- `unicodeClosureEdges.vri`: **84/84 assertions PASS**, 21 per O0/O1/O2/O3,
  all four executables exit 0 and print FAILED_CHECKS 0.
- `unicodeAtomMatching.vri`: **44/44 assertions PASS**, 11 per level, all
  executable exits 0. Combined retained probes: **128/128 assertions PASS**.
- Public scalar predicates now use camelCase and dispatch to UCD classification
  for letters, decimal digits and whitespace. Matcher-owned script/property
  range branches are removed. The new `is_unicode_space` export is removed;
  existing legacy exports were not treated as new naming violations.
- Three claimed integration regressions at O0: native vir-test **PASS 3,
  FAIL 0, BLOCKED 0**, runner exit 0, exact stdout/exit oracle comparisons.
- LRU contract: one selected row, **PASS 1 / FAIL 0 / BLOCKED 0** at each
  O0/O1/O2/O3; all runner exits 0.
- `arenaAfterString.vri`: **4/4 PASS**, both realloc markers, exits 0.
  The other allocator fixtures were not repeated in this follow-up; their
  immediately preceding independent 16-positive/4-negative matrix remains
  recorded in unicode-closure-recheck/README.md.
- LRU report now describes draft generic migration separately from the verified
  integer implementation. The allocator report has dated November repair and
  verification entries, with updated 2026-11-05.
- SUPERSEDING-STATUS.md now consistently marks the reviewed allocator/LRU/
  Unicode entries CLOSED. Its former OPEN/REOPENED contradictions are repaired;
  this consistency does not establish that the Unicode closure is correct.
- Paper registry check and validate: exits 0, **549 production / 3 examples**.
  Native pass checker: five gates, zero errors. Maintained sync/version checks
  and version-policy regression exit 0 (2026.2.30). These Python maintenance
  workflows have no verified native equivalents; contract verification uses
  native vir-test. Its source and module.list were inspected and no src file
  was newer than the installed runner.

## P1: Empty ring slots retain visited epochs across byte positions

`stdlib/vir/pattern/engine.vri:1644–1646` resets the ring slot and advances its
visited epoch only inside `if cur_count > 0`. Epsilon traversal can mark a
Save, AnchorEnd or Match state visited without adding a consuming thread.
When that byte position has zero consuming threads, its epoch survives until
the same slot is reused eight bytes later. `_add_thread:1432–1435` then drops
a valid new traversal as already visited.

Retained public-API probe: `../unicodeRingReuse.vri`.

```text
pattern: | :( @-0 | @cjk @AZ!6 :) |
text:    中ABCDEF
fullMatch: true
find:      ""   (length 0, expected length 9)
```

The byte branch at position 1 touches the shared end-anchor closure without
leaving a consuming thread in slot 1. The longer scalar branch reaches the
same end-anchor at position 9 (also slot 1), but is suppressed by the old epoch.
This is an anchored pattern, so the expected result does not depend on a
choice between greedy and leftmost-first alternative semantics: the one-byte
branch cannot satisfy the end anchor, and the nine-byte branch is the valid
full match.

The probe includes 8-byte and 10-byte controls, which both pass, plus the
9-byte case with alternative order reversed, which also fails. At **every
O0/O1/O2/O3**, the probe builds successfully, records **2/4 failed checks**
and exits **1**. This is a deterministic capacity-dependent semantic error,
not an observed out-of-bounds memory access.

Required correction: retire the epoch at every processed absolute byte
position, including positions with only epsilon visits and no consuming
threads. Preserve the mixed byte/scalar regression and both branch orders.

## P2: Unicode toRegex output fails its declared interoperability boundary

`stdlib/vir/virgex/virgex.vri:695–708` now emits Unicode property escapes, but
uses property names incompatible with ECMAScript Unicode regex syntax.
`../unicodeRegexExport.vri`, rebuilt at O0, exits 0 and returns Success strings
including `\p{IsCJKUnifiedIdeographs}`, `\p{IsHangulSyllables}`,
`\p{IsHiragana}`, `\p{IsKatakana}`, `\p{Digit}`, `\p{Space}`, and negated
`\P{IsCJKUnifiedIdeographs}`. Node.js **v22.14.0** rejects all seven with
SyntaxError / Invalid property name when compiling with the `u` flag.

`@alpha` emits `\p{Alphabetic}`, which compiles but matches U+0345 (category
Mn). Native isAlpha uses categories 1..5, corresponding to Letter (L), and
VIR-SPC-0027 §3.1 explicitly specifies L. Alphabetic therefore changes the
recognized language during conversion. The maintained local Node oracle
`checkRegexExport.cjs` reports **FAILED_CHECKS 8**, exit 1: seven syntax
failures plus one semantic mismatch. This is a direct local interoperability
test; PCRE behavior and cross-version engines were not tested.

VIR-SPC-0027 §5.3 requires standard Unicode property equivalents for toRegex.
Choose and document the supported regex dialect/flags, preserve canonical
property semantics and negation, and test generated expressions in that
consumer. Successful ASCII regex-equivalence tests do not cover this boundary.

## Remaining report and architecture qualifications

- The dedicated decoder `engine.vri:636` still duplicates UTF-8 decoding
  instead of using the canonical codec in `str/unicode.vri`, despite
  VIR-SPC-0027 §2.2 binding scalar decoding to that source. Predicate dispatch
  is corrected; complete codec single-source conformance is not established.
- STLB-RPT-0049 §4 still claims zero heap reallocation during all simulation
  loops. Tagged search calls `vec_new`/`vec_push` for tags and replaces slots
  with new vectors inside the loop; `_add_thread` also clones vectors.
  No generated-allocation proof, allocator trace, or matching memory-lifetime
  verification accompanies that blanket claim. Withdraw or substantiate it.
  This review does not label it a proven heap leak or memory corruption.
- STLB-RPT-0037 has a new 2026-11-05 revision row and changed accepted content,
  but its frontmatter `updated` remains 2026-11-03. Complete the metadata
  correction required by papers/STANDARD.md §8.4.
- The pasted transcript links shortened/invented SPC filenames; the actual
  authoritative files are `VIR-SPC-0020_vir_api_naming_standard.md` and
  `VIR-SPC-0027_vir_pattern_syntax_vps_unicode_scalar_and_cjk_matching_specification.md`.
  Resolve actual paths from the repository when preparing subsequent reports.

## Reproduce and evidence

From the repository root:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/unicodeRingReuse.vri -O0 -o /private/tmp/unicode-ring-reuse
/private/tmp/unicode-ring-reuse
./bin/virc docs/evidence/acceptance-2026-11-04/unicodeRegexExport.vri -O0 -o /private/tmp/unicode-regex-export
/private/tmp/unicode-regex-export > /private/tmp/unicode-regex-export.log
node docs/evidence/acceptance-2026-11-04/unicode-followup-recheck/checkRegexExport.cjs /private/tmp/unicode-regex-export.log
```

Repeat the ring probe at O1/O2/O3. Retained stdout and native-runner logs are
in logs/. Build logs and executables are in
`/private/tmp/vir-unicode-followup-review/`.

Reviewer writes are limited to two focused `.vri` probes, their mappings in
the existing nearest module.list, the local interoperability oracle and this
evidence directory. Prior review logs and probes are preserved. No installed
binary, implementation, canonical SPEC or ISSUE state was changed.

NOT_VERIFIED: full repository suite, other native/Wasm targets, actual
multithreaded execution, all allocator invariants, allocation counts/lifetimes,
asymptotic matching performance, complete malformed-UTF-8/maximal-subpart
matrix, and PCRE interoperability. No general memory-safety or thread-safety
certification follows from the green scoped cases.
