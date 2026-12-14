# Four VIR contract corrections — 2026-11-12

Canonical result: `papers/VIR/reports/VIR-RPT-0015_default_argument_selector_and_lexical_arena_contract_correction_verification.md`.
Plan: VIR-PLN-0015. Language SPECs 0017/0018 are v3.8.0; memory SPEC 0005 is v1.1.0.

- VIR-ISS-0021: CLOSED for specification-only reconciliation, with corrected
  accepted VIR-RPT-0010. No all-backend runtime certification.
- VIR-ISS-0015, VIR-ISS-0016, VIR-ISS-0022: reopened and TRIAGED, with explicit
  completed normative decisions and pending implementation/verification ACs.

The pre-correction snapshot preserves the original four issues/plans/reports,
three specifications and registry. `correction.diff` compares those exact
pre-correction working-tree files with the final versions; it does not treat
the repository HEAD as the entire current implementation.

## Executed controls

From `/Users/gengyang/Vir-3.0`:

```sh
./bin/virc tools/vir-test/src/main.vri -o /tmp/vir-contract-correction-runner
codesign -s - -f /tmp/vir-contract-correction-runner
/tmp/vir-contract-correction-runner \
  --manifest docs/evidence/acceptance-2026-11-12/vir-contract-correction/controls.tsv \
  --fixtures /Users/gengyang/Vir-3.0 \
  --virc /Users/gengyang/Vir-3.0/bin/virc \
  --target macos-arm64 --opt-level -O0 --require-metadata
```

`controls.log`: **6 PASS / 3 FAIL / 0 BLOCKED**, exit **1**. The three failures
are declaration-scope shadowing, enum case-fold ambiguity and factory receiver
selector resolution. They remain failed conformance gates against the revised
contract. Qualified receiver, basic default/selector outputs and the placement
example's functional result pass.

```sh
/tmp/vir-contract-correction-runner \
  --manifest tests/memory_contract/manifest.tsv \
  --fixtures tests/memory_contract \
  --virc /Users/gengyang/Vir-3.0/bin/virc \
  --target macos-arm64 --opt-level -O0 \
  --filter '| MEM $- LOOP $- @0!3 |'
```

`loop-functional.log`: **2 PASS / 0 FAIL / 0 BLOCKED**, exit **0**. These check
stdout/value preservation; they do not measure RSS or selective reclamation.

Individual compile/run logs retain actual program output and exit codes.
`compiler-baseline.txt` identifies the unchanged compiler/generated bundle.
Earlier O0–O3/macOS/Windows observations are retained in the sibling
`closed-issue-audit` pack; this run does not claim a fresh cross-target matrix.

## Document checks

`registry-check.log`, `paper-validate.log` and `diff-check.log` record the owning
paper/registry and focused whitespace gates. `review-check.log` supplements
manual semantic review with version/date, balanced-fence, introduced-whitespace
and bilingual-example checks. Pre-existing unrelated whitespace is preserved.
Passing these checks does not imply that the compiler implements every clause.

`SHA256SUMS` covers this evidence pack and the changed paper records. The
historical snapshot and native failure oracles are retained; no production
compiler source or binary was modified by this correction package.
