# Independent Unicode and closure review

Review date: 2026-11-05, Asia/Ho_Chi_Minh.
Submitted transcript: attachment b1d69791-40da-4eb9-90ec-8fd445923bc3.
Installed compiler: 2026.2.30, macOS ARM64, SHA-256
`e4c916b899fe53693b67b54cf24171b57236389483933f281f6e7a52571faf3a`.
The working tree contains extensive pre-existing changes. This review adds only
the focused probe, its nearest registry mapping, this manifest and evidence;
it does not change implementation, SPECs, paper status, or installed binaries.

## Decision

**FAILED_VERIFICATION for the claim that STLB-ISS-0056 is ready to close.**
The original 11 fullMatch checks now pass, but search/capture/replacement and
Unicode classification still fail deterministically. Recommend REOPENED for
STLB-ISS-0056 and a follow-up conclusion for STLB-RPT-0049 under STANDARD §15.
These are review recommendations; paper states have not been changed here.

LRU collision repair and the retained allocator repairs continue to pass.
Their closure documents still require reconciliation with active contracts and
current evidence. This review found no new allocator failure in the tested
native matrix and does not infer that its implementation must be reopened
merely because report metadata needs correction.

## Confirmed findings

1. **P1 — Tagged search still advances by one byte.** In
   `stdlib/vir/pattern/engine.vri:1539`, epsilon closure receives
   `pos + step_bytes`, but the single next-thread list is consumed after
   `pos = pos + 1` at 1544, and the overall match end is overwritten with that
   one-byte position at 1553/1561. Unlike the fast paths, this function has no
   ring of future byte positions. VPS atoms are automatically capture-wrapped
   in `virgex.vri:620–622`, so this affects ordinary public calls, not just an
   obscure internal capture configuration. `compile("@cjk").find("中")`
   returns a one-byte string instead of the three-byte scalar. Supplementary
   CJK returns one byte instead of four; two-scalar and mixed scalar/ASCII
   searches return empty. `extract` truncates; `replace`/`replaceAll` leave
   invalid UTF-8 tail bytes. The fullMatch and findAll controls pass.

2. **P1 — Scalar property tables are incomplete and disagree with the SPEC's
   single-source requirement.** `virgex.vri:438–507` duplicates hardcoded
   script/category ranges instead of using the canonical codec and property
   registry required by VIR-SPC-0027 §2.2. The alpha range U+00C0..U+024F
   incorrectly includes multiplication U+00D7. Public `@alpha` rejects `中`
   and `Ω`, yet accepts `×`; `@digit` rejects Bengali digit `১`; `@space`
   rejects Ogham space U+1680, although the newly added char helper includes
   that value. These failures contradict §§2.2/3.1, independently of captures.
   The dedicated decoder also duplicates the existing bounded codec in
   `stdlib/vir/str/unicode.vri`.

3. **P2 — New exported snake_case API.** `is_unicode_space`, added at
   `stdlib/vir/str/char.vri:107` and exported at 135, is a new Vir-facing stdlib
   API with no cited ABI or compatibility requirement. It violates
   VIR-SPC-0020 §§1–3/11 and the mandatory clean-code gate. Existing snake_case
   helpers do not exempt this new export. Use the canonical public naming and
   update its callers, or keep an implementation-only helper private.

4. **P2 — Closure assertions disagree with current documents.**
   STLB-RPT-0037 §§4/8 claims `status: stable` and twelve stable API entries;
   `stdlib/registry/lru.md:8` and all twelve entries still say `draft`.
   `LruCache` and stored key/value fields are int-only, while the draft target
   is generic. A specification issue can be resolved by an explicit supported
   classification and migration boundary; it does not require implementing
   every draft API. The accepted report must describe that real boundary rather
   than certify an implemented stable generic surface. The new
   `STLB-ISS-0026` history also asserts all eleven deep probes at O0–O3 without
   linking a corresponding retained matrix; the prior independent review ran
   all eleven at O0 and only the three LRU cases at all four levels.
   STLB-RPT-0009 remains dated 2026-10-25 with no revision documenting the
   November provenance, forwarding and string-layout repairs now used for
   STLB-ISS-0042 closure. STANDARD §§8.4/15 requires reproducible current
   evidence and dated meaningful changes. In SUPERSEDING-STATUS.md the summary
   table says CLOSED for allocator/LRU, while §§2.2/2.9 still say REOPENED;
   §2.5 also retains the obsolete byte-only Unicode implementation description.

STLB-RPT-0049 §4 additionally claims the tagged search uses an eight-slot ring
and performs zero heap reallocation in simulation loops. Source contradicts
the ring claim and contains `vec_new`/`vec_push` in `nfa_search` and
`_add_thread`. No allocation trace or performance proof was supplied by this
review; do not treat the report as evidence for those stronger guarantees.

## Executed checks

- Original `unicodeAtomMatching.vri`: **44/44 assertions PASS**, 11 per level,
  O0/O1/O2/O3, executable exit 0.
- New `unicodeClosureEdges.vri`: 21 checks per level, **8 PASS / 13 FAIL** at
  each O0/O1/O2/O3; executable exit 1 in all four runs. ASCII find, CJK
  fullMatch, findAll, negated scalar, and mixed-branch controls are included.
- Three claimed regressions, rebuilt at O0 and independently checked by the
  native runner against their expected stdout: **PASS 3 / FAIL 0 / BLOCKED 0**.
  This includes the multilingual fixture's fifty output checks.
- LRU contract using native vir-test, O0/O1/O2/O3: exactly one selected row per
  invocation, **PASS 1 / FAIL 0 / BLOCKED 0**, four runner exits 0.
- Allocator `arenaAfterString`, `arenaCountLimit`, `arenaAfterPromotion`, and
  `allocator_realloc_growth_e2e`: **16/16 positive executions exit 0**, four
  fixtures times four optimization levels. The growth fixture checks payload
  preservation during growth, shrink, null realloc and release.
- `post-resolution-review/arena_forged_header.vri`: **4/4 expected rejections**,
  executable exit **134**, not exit 0. This is an invalid-pointer negative
  case, not a failed positive test. The transcript's grouped “12/12 exit 0”
  wording must not include this fixture as a successful exit-0 execution.
- Registry check and paper validation exit 0: **549 production / 3 examples**.
- Native pass checker: five gates, zero errors, exit 0.
- Maintained source-sync, version metadata and version-policy workflows exit
  0; version 2026.2.30. These Python maintenance workflows have no verified
  native equivalent; contract tests use the native runner.

The native runner's source and module.list were inspected; no canonical source
file in tools/vir-test/src is newer than bin/vir-test. Green architecture and
paper-format checks do not detect the runtime and classification failures.

## Reproduction

From the repository root:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/unicodeClosureEdges.vri -O0 -o /private/tmp/unicode-closure-edges
/private/tmp/unicode-closure-edges
```

Repeat at O1/O2/O3. Expected for a conforming implementation: every check true,
FAILED_CHECKS 0, exit 0. Observed: FAILED_CHECKS 13, exit 1.

```sh
./bin/vir-test --manifest docs/evidence/acceptance-2026-11-04/unicode-closure-recheck/regressions.tsv --fixtures tests/strict_v2 --virc ./bin/virc --target macos-arm64 --opt-level -O0
./bin/vir-test --manifest docs/evidence/acceptance-2026-11-03/contracts.tsv --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 --filter lru --opt-level -O0
```

Retained stdout and runner logs are in logs/. Build logs and executables are in
`/private/tmp/vir-unicode-closure-review/`.

## Required follow-up and limits

Fix tagged transitions by scheduling threads at their actual destination byte
offset, preserving tags and match indices across mixed byte/scalar paths.
Share the transition/decoding logic where practical instead of maintaining
divergent copies. Replace matcher-owned Unicode tables with the canonical
registry/codec, correct the new export naming, and run search, capture,
replacement, negation, mixed byte/scalar, malformed UTF-8, supplementary and
quantifier tests before claiming closure again. Reconcile LRU support status
and update allocator evidence plus contradictory status sections.

NOT_VERIFIED: the full repository suite, other targets, concurrent use, all
allocator invariants, allocation counts, asymptotic performance, toRegex
Unicode serialization, and malformed UTF-8/maximal-subpart recovery. No new
out-of-bounds memory write, use-after-free or multithread safety guarantee is
claimed. UTF-8 truncation of returned strings is confirmed; it is distinct
from proving an out-of-bounds memory access.
