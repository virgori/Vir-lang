---
id: "STLB-RPT-0007"
type: "REPORT"
domain: "STLB"
title: "Canonical string namespace and legacy export isolation verification"
status: "ACCEPTED"
created: "2026-10-23"
updated: "2026-10-23"
owners: ["stdlib"]
components: ["public-api", "string", "compatibility"]
related:
  issues: ["STLB-ISS-0031"]
  plans: ["STLB-PLN-0008"]
  reports: []
supersedes: null
superseded_by: null
tags: ["namespace", "compatibility", "verification"]
---

# STLB-RPT-0007 — Canonical string namespace and legacy export isolation verification

## 1. Executive Summary

The canonical application API is `import string` with `string.*` calls.
The built-in `string` type coexists with this namespace in the executable
fixture at O0–O3. The public module no longer exports old free functions;
those remain explicitly available through `string.legacy`.

The naming/export migration is implemented and focused verification passes.
Repository-wide naming, compiler equality and Unicode conformance are not
claimed complete. Integration results are evaluated separately below.

## 2. Source Issues

- STLB-ISS-0031: broader canonical API naming and compatibility migration.

## 3. Source Plans

- STLB-PLN-0008: scoped canonical string namespace/export-boundary migration.

## 4. Implementation Summary

- Replaced `stdlib/vir/str/string.vri` with a facade selecting and exporting
  only `StringNamespace` and `string`.
- Relocated the existing working-tree implementation to `str/legacy.vri`;
  `stdlib/stdlib.vri` now registers `string.legacy` for that file.
- Changed 137 existing stdlib consumer files to explicitly name the legacy
  provider in dependency declarations. Function call names and bodies retain
  their previous behavior. Lexer-only embedded strings remain lexer inputs.
- Documented canonical spelling, compatibility migration and current
  content-comparison workaround; corrected implementation-source mappings.
- Registered compatibility and public-import negative fixtures in both Group 3
  branches; expanded the canonical fixture with typed string coexistence and
  content comparison of a dynamically constructed string.

## 5. Changes by Component

### Public facade and compatibility

`string` is the sole canonical text namespace. No `str` or `str.string` alias
was introduced. Compatibility exports retain their existing behavior under
`string.legacy`; the public facade does not expose `str_eq` or raw UTF-8 helpers.

### Dependency migration

Existing stdlib `include string` composition and legacy selective imports now
name `string.legacy`. The pre-existing implementation and owner changes were
preserved: comparison with the task-start snapshot of the old implementation
shows only the explanatory header changed in the relocated source.

### API reference and tests

`stdlib/registry/string.md` records the public facade, compatibility source and
migration provider. Existing strict methods continue using the same bodies.
No public equality wrapper was invented: language equality still requires
content semantics, while `string.cmp(a, b) == 0` works around VIRC-ISS-0088.

## 6. Deviations from Plan

The first `./run_tests.sh 3` invocation was interrupted after more than five
minutes without another outer log line; partial logs showed its first two
contract checks passing. A second invocation uses a logging compiler wrapper
with an explicit 90-second per-compile alarm to identify long-running steps.
Its results must not be described as an uncapped suite pass.

No compiler, language specification, generated compiler source, runtime ABI or
Unicode algorithm was changed. The implementation relocation preserves rather
than repairs legacy semantic debt.

## 7. Verification

### Tests

Binary under test: `bin/virc`, `2026.2.19 (self-hosted)`, native macOS ARM64.

- PASS: for O0, O1, O2 and O3, compile and execute
  `tests/strict_v2/canonical_string_namespace_e2e.vri`; exit 0 and all 17 output
  lines exactly match EXPECT_START/EXPECT_END.
- PASS: the same four-level matrix for
  `tests/strict_v2/string_legacy_compat_e2e.vri`; exit 0 and outputs `1, 1, 3`
  match expectations. This fixture imports both providers and uses a typed
  primitive string, exercising coexistence and imported method closure.
- PASS: `bin/virc tests/strict_v2/string_legacy_public_import_rejected.vri
  --check --json` exits 1 with E2113, naming the unexported `str_eq`.
- PASS: public facade and compatibility implementation each pass standalone
  `--check --json` with no diagnostics.
- PASS: from `/private/tmp`, the absolute compiler and canonical fixture paths
  pass `--check --json`, exit 0, verifying alternate-CWD resolution.
- PASS: task diff whitespace check; paper registry/schema checks.

Focused artifacts are retained at
`/private/tmp/vir-string-standardize-<fixture-name>-O<level>` with
`.compile.log`, `.run.log` and `.expected` siblings. Negative diagnostics are
at `/private/tmp/vir-string-standardize-negative.json`; source fixtures and
commands above remain reproducible after temporary files disappear.

### Regression

The traced Group 3 invocation completed with exit 1: **96/99 PASS**, three
failures. Its canonical string, compatibility, public-import rejection,
standalone stdlib, dependency-form and registry naming checks all passed.

One failure was caused by this migration inserting a registry line: the JSON
stdlib-collision fixture still expected its related location at line 58.
Updated it to the actual line 59 and re-ran that fixture with `--check --json`:
exit 1, E2123, related location `stdlib/stdlib.vri:59`, as expected. The full
suite was not rerun after this one-line expectation correction.

The remaining failures are backend-convergence and native compiler project
ingestion. The trace reaches the O2 ARM64 branch-relaxation compiler command;
then the gate exits before O3. Compiler ingestion explicitly reports SIGALRM
from the 90-second wrapper. These paths use compiler runtime modules rather
than the public string/compatibility implementation; no compiler source was
changed by this task. They were initially recorded as incomplete rather than
certified as pre-existing compiler defects.

Uncapped follow-up: `./bin/virc compiler/src/entry.vri -o
/private/tmp/vir-string-standardize-ingestion` completed with exit 0 after
278033.27 ms, lowering 3501 functions and emitting 5352680 bytes of machine
code. Ad-hoc signing with identity `virc` exited 0, and the rebuilt output's
`--version` exited 0 with `virc 2026.2.19 (self-hosted)`. This resolves the
compiler-ingestion timeout; the 90-second diagnostic cap was insufficient.
Logs are `/private/tmp/vir-string-standardize-ingestion.log`,
`...-ingestion-sign.log` and `...-ingestion-version.log`.

Uncapped backend follow-up:
`VIRC=/Users/gengyang/Vir-3.0/bin/virc
tests/backend_convergence/test_backend_convergence_gates.sh` completed with
exit 0 and `PASS: all backend convergence gates passed`. The log records
MC roundtrip/mutations, RISC-V artifacts, ARM64 relaxation/parity/native
execution O0–O3, array-growth and stack-argument boundaries, plus x86 ELF/ASM
checks (62/62). Evidence:
`/private/tmp/vir-string-standardize-backend-uncapped.log`.

The gate explicitly reports Linux x86 runtime/oracle and Linux ARM64 dynamic
FFI runtime BLOCKED without Linux runners. These are not claimed as executed.
All three failures from the diagnostic Group 3 run have now been addressed by
the targeted retests above. This is a 96/99 aggregate run plus three successful
targeted retests, not a fresh single 99/99 aggregate invocation.
The traced invocation is:

```sh
VIRC=/private/tmp/vir-string-audit-compiler.sh ./run_tests.sh 3
```

Wrapper: log arguments, then execute `/usr/bin/perl -e
'alarm 90; exec @ARGV; die "exec failed: $!"' -- <absolute bin/virc> "$@"`.
Logs: `/private/tmp/vir-string-standardize-group3-traced.log` and
`/private/tmp/vir-string-standardize-compiler-trace.log`.

### Conformance

CONFIRMED: primitive type annotations and public namespace calls coexist;
legacy imports from the public entry are rejected, and explicit compatibility
imports execute. This establishes naming/export behavior on the tested native
target, not Unicode/storage conformance or runtime parity on other targets.

## 8. Acceptance Criteria

Scoped plan evidence:

- [x] Public entry exports only the namespace and its namespace type.
- [x] Type/namespace coexistence and compatibility pass O0–O3.
- [x] Legacy selective imports from public `string` are rejected with E2113.
- [x] Group 3 final results evaluated; registry-line regression corrected and
  retested, compiler ingestion and backend gates both passed uncapped.
- [x] Migration, preservation evidence and semantic limitations are recorded.

STLB-ISS-0031 remains OPEN: this wave addresses its string facade/export
migration only. It does not satisfy the issue's independent library-wide
naming/schema/compatibility criteria.

## 9. Known Limitations

- Changing the import provider is an intentional source migration for old
  callers: `str_*` selective imports now use `string.legacy`.
- `string.fromBytes` still has its legacy `(ptr, len)` signature/behavior,
  rather than the documented target `Slice -> Result of (string)`.
- NUL-based storage, strict UTF-8 slicing/construction, Unicode-aware case/trim,
  Unicode tables and encoding dependencies remain unresolved; draft maturity
  is retained. See STLB-ISS-0035 and STLB-PLN-0005 for conformance work.
- VIRC-ISS-0088 records the independently reproduced language equality defect.
  Naming tests compare content through `string.cmp`; they do not claim `==`
  is fixed. The compiler version is unchanged because no compiler source changed.
- The original capped Group 3 aggregate log is not green; its three failing
  items passed targeted retests. No fresh whole-suite pass is asserted.
- Linux runtime parity/FFI checks remain blocked on external runners, as
  explicitly reported by the backend gate; native evidence is macOS ARM64.

## 10. Remaining Work

Repository-wide naming/compatibility: STLB-ISS-0031 and STLB-PLN-0005.
Conformance/maturity: STLB-ISS-0035. Compiler equality: VIRC-ISS-0088.
No closure of these issues is requested or implied by this scoped migration.

## 11. Conclusion

PARTIALLY_RESOLVED

Canonical naming/export isolation is implemented with focused evidence.
The broader source issue and independent semantic work remain open.

## 12. Related Papers

- STLB-ISS-0031; STLB-PLN-0008; STLB-PLN-0005; STLB-ISS-0035.
- VIRC-ISS-0088; VIR-SPC-0020; VIR-SPC-0022; VIR-SPC-0023.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Recorded canonical facade, explicit legacy migration, O0–O3/negative/CWD evidence and unresolved semantic work; integration evaluation remains pending. |
| 2026-10-23 | Evaluated Group 3 result 96/99, corrected and individually retested the registry diagnostic line, and recorded incomplete compiler/backend checks without claiming suite success. |
| 2026-10-23 | Rebuilt and signed the complete compiler without the diagnostic cap; compile and rebuilt --version both passed, resolving the ingestion timeout. |
| 2026-10-23 | Accepted the scoped naming verification after the uncapped backend gate exited 0; recorded successful retests of all three aggregate failures and retained Linux runtime limitations. |
