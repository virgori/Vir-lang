# Independent review of three submitted follow-up reports

Date: 2026-11-04. Installed compiler 2026.2.30; SHA-256:
`e4c916b899fe53693b67b54cf24171b57236389483933f281f6e7a52571faf3a`.

Conclusion: the string layout repair passes retained tests. Two other changes
are not ready for acceptance: the LRU facade breaks existing consumers, and
Unicode atom matching remains unimplemented despite successful tokenization.
This review changes only a registered diagnostic fixture and review evidence;
it does not repair implementation, edit SPECs or change ISSUE status.

## P1 — New LRU facade breaks selective-import consumers

`stdlib/vir/collections/lru.vri:53` introduces a generic free function named
`alloc`. The retained `deep/lru_edges.vri` now fails compilation at O0/O1/O2/O3:

```text
E2004: Duplicate symbol definition in current scope
stdlib/vir/collections/lru.vri:53
```

The canonical `tests/spec_gap_contract/test_stdlib_lru_contract.vri` also fails
with the same diagnostic at O0. The namespace-only `deep/documented_lru.vri`
passes; that does not demonstrate compatibility with existing selective imports
or exercise insertion, lookup, eviction and cleanup.

Of the 11 deep repros rebuilt at O0, **10 execute with exit 0 and one fails to
compile**. The aggregate 11/11 claim is therefore stale for this checkout.

Required follow-up: fix namespace/dependency resolution or facade placement so
canonical allocation naming can coexist with internal allocation dependencies.
Test both namespace and selective-import consumers. Re-evaluate STLB-ISS-0026
closure; it currently remains CLOSED despite the regression. The new public
parameter `cap` should also be reviewed against VIR-SPC-0020 §§3.3–3.4, which
use complete names such as `capacity`; legacy spellings are not a new-API model.

## P1 — Unicode atoms tokenize but do not match Unicode scalars

`../vps_scalar.vri` calls only `vps_tokenize("@cjk")`; it never compiles a
pattern or matches input. Its CJK_ATOM_ACCEPTED marker proves lexical acceptance.

New public-API repro `../unicodeAtomMatching.vri`, built/run at O0/O1/O2/O3:

- ASCII @AZ / A control: true.
- UTF-8 literal / identical literal control: true.
- @cjk / 中: false.
- @cjk / supplementary ideograph 𠀀: false.
- @cjk!2 / 中文: false.
- @hangul / 한, @hiragana / あ, @katakana / ア: false.
- @alpha / é, @digit / Arabic-Indic ١, @space / ideographic space: false.

Each executable exits **1**, flagging nine incorrect negative results.

The frontend now inserts Unicode ranges into ordinary character classes, but
`pattern/engine.vri:662–663` and the search path at 762–763 still fetch one byte
and advance by one byte. Character-class masks represent 256 byte values.
Adding codepoint ranges to this byte machine does not implement scalar decoding,
scalar quantifiers or the required byte-offset behavior.

The hardcoded ranges in `virgex.vri:438` onward also violate VIR-SPC-0027 §2.2,
which requires canonical Unicode codec/property registries rather than ad hoc
matcher tables. Integrate UTF-8 decoding and canonical predicates into the
engine/IR, preserve the byte-mode path, and test actual matches, quantifiers,
negation, malformed UTF-8 and offsets. Keep STLB-ISS-0056 OPEN. SUPERSEDING-STATUS
currently labels it RESOLVED while its actual ISSUE metadata is OPEN.

## P2 — Loop telemetry is narrower than the acceptance claim

Independently ran the maintained phase-2 harness for loop sizes 8/16/32/64/128,
one measurement repeat. All five report **2 rounds / 12 state operations** and
the command exits 0. This is a real improvement over the old independent-bump
corpus. The maintained Python harness is used here because the native performance
runner covers independent named borrows, not this phase-2 loop corpus.

However `loop_state_ops` is incremented six times per round around merge/equality
helper invocations (`semantic/borrow/walk_loops.vri:98–108`). It does not count
elements traversed within those helpers; a constant 12 is not evidence of
constant or linear total merge work as N grows. The harness checks an upper
round bound and a positive operation counter, not the expected alias/ownership
state, semantic diagnostics or monotonicity itself. Retain functional positive
and negative back-edge tests and measure actual state work before generalizing
this result to complete fixed-point correctness/scalability acceptance. No new
compiler semantic defect is asserted from this coverage limitation alone.

## P2 — SPEC edits lack matching lifecycle metadata

The submitted reports explicitly change the normative FMA and retirement rules
in VIR-SPC-0025 and VIR-SPC-0026. Both files still say version 1.0.0 and
updated 2026-11-03, with no dated revision row for these changes. SPC-0025's
history still says 108 tokens even though its body now says 107.

papers/STANDARD.md §§6.1 and 8.1 require a normative change to update version,
updated date and revision history. Even an editorial-only count correction
requires a history entry. Structural paper validation does not establish this
historical/versioning consistency. This review does not change normative SPECs.

## Positive results confirmed

- String/interpolation repro, realloc after promotion and 1,000,001 allocations:
  **12/12 exit 0** across O0–O3.
- Ten of eleven deep probes execute with exit 0 at O0; the structured log also
  passes independent Node JSON parsing and exact message comparison. LRU is the
  compile failure described above.
- Three documented API construction examples: **3/3 exit 0**, O0.
- Native extra-positive manifest (environment headers and two Vec consumers):
  **3 PASS, 0 FAIL, 0 BLOCKED**, O0. O1–O3 of this manifest were not re-run.
- Validator contract, real open-modes repro and open-flags contract: **3/3
  exit 0**, O0. These are scoped contract results; raw-C-pointer fallback and
  complete validation/memory safety are not certified by them.
- Keyword registrations: **107 unique spellings** from actual kw_entry calls.
- Source sync, version metadata, version-policy regression: exit 0.
- Native architecture gate: five gates, zero errors, exit 0.
- Paper registry/validation: exit 0, 547 production papers and three examples.

Full repository tests, full memory/borrow manifests, all scaling corpora and a
new self-hosting fixed point were not run. No claim of aggregate ISSUE closure
or cross-thread SPSC certification is made.

## Reproduce and evidence

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/deep/lru_edges.vri -O0 -o /private/tmp/lru-review
./bin/virc docs/evidence/acceptance-2026-11-04/unicodeAtomMatching.vri -O0 -o /private/tmp/unicode-review
/private/tmp/unicode-review
python3 tests/perf_contract/test_borrow_checker_scaling.py --virc ./bin/virc --corpus loop --loop-sizes 8,16,32,64,128 --repeats 1
```

Run from /Users/gengyang/Vir-3.0; repeat the two compiler cases at O1/O2/O3.
Retained logs are in logs/; compiled artifacts and full build logs are under
/private/tmp/vir-three-reports-review/.
