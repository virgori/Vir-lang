---
id: "VIRC-RPT-0147"
type: "REPORT"
domain: "VIRC"
title: "Local scope and BindingId lookup parity and serial native scaling"
status: "ACCEPTED"
created: "2026-12-11"
updated: "2026-12-11"
owners: []
components: []
related:
  issues:
    - "VIRC-ISS-0140"
  plans:
    - "VIRC-PLN-0120"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRC-RPT-0147 — Local scope and BindingId lookup parity and serial native scaling

## 1. Executive Summary

The VIRC-ISS-0140 implementation adds an append-aware local name
index and direct Pass 5 lookup by canonical BindingId. At 2,400 wide
groups, median Pass 3 fell from 79.667 to 6.896 ms and Pass 5 from
76.254 to 2.808 ms. Compile CPU fell from 623.064 to 491.763 ms.
The differential lookup, diagnostic and machine-code checks passed
on native macOS ARM64.

The clean 2026.2.61 release passed the complete standalone
identity gate, the registered scope regression and independent
binding, type, diagnostic and machine-code checks. The qualified
binary is installed and the version is allocated to VIRC-ISS-0140.

## 2. Source Issues

- VIRC-ISS-0140

## 3. Source Plans

- VIRC-PLN-0120

## 4. Implementation Summary

Pass 3 uses an exact-spelling index on each populated scope.
It keeps the first symbol in append order and synchronizes new
symbols on lookup, including appends from a child to its parent.
The original chain traversal and global lookup remain in place.
Small scopes retain a bounded forward scan.

Pass 5 publishes the association between a current-generation
BindingId and the existing inference slot when the declaration
or parameter is registered. It reads the slot for an eligible
reference in an active scope. Root bindings, unstamped or unset
bindings, spelling changes and callee expressions evaluated in
the caller context take the compatibility lookup. That lookup also
uses the new index for local scopes.

## 5. Changes by Component

- `scope_tree.vri` and `symbol_table.vri` own lazy name-index state
  and ordered lookup. `names/lookup.vri` uses it for Pass 3.
- `sem_pass5_infer.vri` and `infer/{context,walk,expr,calls}.vri`
  manage the generation, register slots, dispatch direct lookups
  and preserve caller-context inference.
- `compiler/tests/semanticScopeLookupProbe.vri` checks first-symbol
  choice, scope isolation, parent appends and bounded growth.
  `tests/perf_contract/test_hotspots.sh` runs it under
  `./run_tests.sh perf-hotspots`. The module registry and generated
  bundle are synchronized.

## 6. Deviations from Plan

Initial timing and integrated differential checks used one private
diagnostic build with diagnostics disabled for timing. In that turn
the standalone `semantic-identity` gate exceeded its 30-second
outer wrapper window, and a direct O0 replay reached its 24-second
compiler deadline during lowering. The release runs preserve the
original O1 gate and all five native checks. The maintained runner
now enforces separate deadlines on the compiler and on the test
executable.

## 7. Verification

### Tests

- The registered `VIRC="$candidate_wrapper" ./run_tests.sh perf-hotspots`
  case passed with 6,481 indexed entries processed on its 2,400-item
  append test. The same run passed the existing 0138, 0139 and 0041 gates.
- All 12 `--check` diagnostics matched after removing only the
  compilation elapsed fields in the structured output. This includes
  scope shadowing, declaration groups, use before declaration, name
  duplicates, contextual selectors and a type mismatch. Successful
  fixtures returned identical stdout.
- Five individual `--ide-semantic` pairs matched exact occurrences,
  symbol records and type facts along with the structured diagnostics.
- The integrated replay matched every checked scope result and
  selected BindingId slot against the legacy scan. In the wide
  2,400-group replay, it checked 19,481 Pass 3 scope results and
  12,050 direct Pass 5 resolutions. Selecting the same live slot
  also compares the inference type read from it in the same state.

### Regression

All samples ran serially at O1. The medians at 600, 1,200 and
2,400 wide groups were:

- Pass 3 changed from 6.972/22.526/79.667 ms to
  1.779/3.525/6.896 ms.
- Pass 5 changed from 5.806/20.956/76.254 ms to
  0.719/1.407/2.808 ms.
- Whole-compile wall time changed from 172.954/312.203/627.232 ms to
  152.671/259.745/498.546 ms. CPU changed from
  170.275/301.974/623.064 ms to 150.419/257.386/491.763 ms.
- Peak RSS changed from 26.641/43.266/76.734 MiB to
  26.594/43.219/76.688 MiB.

The wide-case totals of small-scope scanned candidates, hash probes
and indexed entries were 10,406/20,343/39,965 in Pass 3 and
6,397/12,608/24,940 in Pass 5. Direct Pass 5 reads were
3,050/6,050/12,050, with 619/1,221/2,427 compatibility queries.
These measurements include reindexing during growth. Each combined
work count meets the 2.5× per-doubling criterion.

The narrow 600-group control showed 168.996 → 199.211 ms in the
original three-pair wall-time series. Three additional alternating
pairs measured 166.832 → 165.613 ms and 165.003 → 163.309 ms CPU.
The repeat did not reproduce the initial whole-compile slowdown.

### Conformance

All 36 pressure compiles and executions across the two variants,
plus six repeated narrow-control executions, matched their fixture's
stdout and complete Mach-O `__TEXT,__text` bytes. The wide hashes
also match the original .60 release qualification. The
[raw evidence](../../../docs/evidence/acceptance-2026-12-11/semantic-binding-0140/README.md)
records sample timings, counters, hashes, diagnostics and the exact
verification patch.

### Clean release qualification

The verified official GitHub tag `v2026.2.0` resolves to
`5d26482681f774ed21022db1b8cd2c9297bdb1d2`. The internal ledger
contains one new allocation, `2026.2.61` for VIRC-ISS-0140. The
qualified source is clean commit
`f855919481d0c10b023f115c2a231b00ac603e0e`, based on the qualified
.60 source. The .60 binary built the modular compiler entry at
O0 without the private diagnostic patch.

- `VIRC=./bin/virc ./run_tests.sh semantic-identity` passed on
  the clean snapshot in 32.913 s. Running the same gate on that
  snapshot with the .60 compiler passed in 33.633 s. It used
  1,544,306,688 → 1,796,341,760 bytes of peak RSS. That is a
  standalone harness build measurement. The release pressure
  fixtures retained approximately the same peak RSS as .60.
- The original .60 source expanded the harness to 1.77 MB and
  lowered 1,464 functions. Its O1 compiler stage took 20.587 s,
  while the test executable used 11 ms CPU. The 45-second compiler
  and five-second runtime limits retain the five semantic checks.
  A signaled compiler returned status 142 with the build timeout
  diagnostic.
- `VIRC=./bin/virc ./run_tests.sh perf-hotspots` passed on the
  clean checkout and again using the installed release. The
  version-policy test, generated-source sync, ledger validation
  and binary `--version` passed.
- The 12 structured diagnostic pairs and five exact IDE facts
  pairs matched the .60 reference. All 36 O1 compiles and
  executions produced matching stdout and complete Mach-O
  `__TEXT,__text` bytes.
- On the wide 2,400-group fixture the final release reduced
  median Pass 3 from 78.936 to 7.012 ms and Pass 5 from 76.840
  to 2.863 ms. Compile wall time fell from 623.299 to 481.117 ms
  and CPU from 620.748 to 478.563 ms. Peak RSS measured 76.734
  and 76.750 MiB. See all three sizes, controls, timestamps and
  artifact hashes in the
  [release evidence](../../../docs/evidence/acceptance-2026-12-11/semantic-binding-0140/release/provenance.log).

The clean checkout remained clean after the gates. Workspace
`bin/virc` matches the qualified SHA-256
`71832a28e56e6f89918973758a841607b971c3da03bb3c73fee223bee6b8393f`.

## 8. Acceptance Criteria

- [x] Register and run a bounded scope lookup regression.
- [x] Compare bindings, inferred types, diagnostics, output and code
  through the focused compiler and IDE cases.
- [x] Measure timing, CPU, peak RSS and actual candidate work at the
  three sizes and on narrow-scope controls.
- [x] Complete standalone identity-gate and clean release checks.

## 9. Known Limitations

Evidence is scoped to native macOS ARM64. The private diagnostic
samples retain disabled guards in ordinary timing mode. The separate
clean release samples use the production code without those guards.

## 10. Remaining Work

None for the scoped native release gate.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- VIRC-RPT-0146 qualifies the .60 baseline.
- VIRC-ISS-0141 and VIRC-PLN-0121 track the separate Pass 7 work.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-11 | Recorded the native implementation, binding/type parity and paired performance measurements. |
| 2026-12-11 | Accepted the standalone identity gate and the clean 2026.2.61 internal release. |
