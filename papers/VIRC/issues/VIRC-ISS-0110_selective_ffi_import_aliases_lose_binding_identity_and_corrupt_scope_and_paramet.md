---
id: "VIRC-ISS-0110"
type: "ISSUE"
domain: "VIRC"
title: "Selective FFI import aliases lose binding identity and corrupt scope and parameter forwarding"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-18"
updated: "2026-11-18"
owners:
  - "compiler"
components:
  - "source-preprocessing"
  - "selective-import"
  - "import-alias"
  - "ffi"
  - "declaration-extraction"
related:
  issues:
    - "STLB-ISS-0060"
  plans:
    - "VIRC-PLN-0094"
  reports:
    - "VIRC-RPT-0113"
supersedes: null
superseded_by: null
tags:
  - "alias"
  - "ffi"
  - "bind"
  - "silent-miscompilation"
  - "symbol-collision"
  - "parameter-forwarding"
---

# VIRC-ISS-0110 — Selective FFI import aliases lose binding identity and corrupt scope and parameter forwarding

## 1. Summary

Selective imports of foreign functions do not consistently preserve binding
identity, consumer scope, or the complete parameter list. On compiler
`2026.2.34`, three independent probes fail at every optimization level O0–O3:
an aliased `@bind(c)` call silently returns zero, an aliased extern conflicts
with a consumer's same-named local function, and a semicolon-separated extern
signature generates an incomplete forwarding call.

This is a **VIRC compiler import/alias defect**, separate from the tensor math
implementation tracked by `STLB-ISS-0060`. The C math functions used by the
probes execute correctly through the corresponding controls.

## 2. Context

The findings were isolated while reviewing the compiler changes accompanying
`STLB-ISS-0060`. The original tensor, method/FFI collision, and imported-FFI
namespace probes now pass; further selective-alias probes exposed these three
remaining failures.

The implementation responsible is
`compiler/src/main/import_expander.vri`, registered as `main_import_expander`
in `compiler/module.list`. The evidence project has its own `module.list` at
`docs/evidence/acceptance-2026-11-18/ffi-alias-review/module.list`.

Governing contracts are `VIR-SPC-0006` section 5.1 (selective local bindings),
`VIR-SPC-0017` section 6.2 (parameter separators), and section 15.1 (C binding
identity). This issue changes neither those specifications nor library math.

Related historical issues were checked before allocation: `VIRC-ISS-0004`
covered the general bind-to-backend contract, `VIRC-ISS-0065` covered
whole-module/include boundaries, and `VIRC-ISS-0068` covered entity declaration
terminators. They are CLOSED and do not record these three selective-FFI alias
reproductions. This issue groups the failures by their shared compiler import
pipeline, rather than opening duplicate library issues for the same probes.

## 3. Expected Behavior

- Importing `exp as exponential` from an exported `@bind(c)` declaration must
  call the original C function with its declared ABI and return value.
- An alias must introduce the selected local binding without also occupying
  the provider's original name in the consumer's declaration scope.
- Generated forwarding calls must preserve every parameter from a valid
  source signature, including supported semicolon/newline separators.
- The aliased and control forms must have the same observable behavior across
  supported optimization levels.

## 4. Actual Behavior

1. **Silent wrong result:** `bindAlias.vri` expects `2` from aliased C
   `exp(1.0)`, but prints `0` and exits 0. The same provider through
   `bindNamespaceControl.vri` prints `2`.
2. **Consumer-scope collision:** `shadow.vri` imports only `exp as exponential`
   and defines its own `exp`. Expected output is `2\n1001`; compilation fails
   with `E2004` because the original extern name is copied into consumer scope.
3. **Incomplete forwarding:** `semicolon.vri` aliases the exported
   semicolon-separated two-parameter C `pow` declaration. Expected output is
   `8`; compilation fails with `E3004` and argument-count mismatch detail.
   Direct semicolon and aliased comma controls both print `8`.

All three failures and all three passing controls were observed at O0–O3.

## 5. Reproduction

From the repository root, build the native runner:

```sh
./bin/virc tools/vir-test/src/main.vri --target macos-arm64 -O0 \
  -o /tmp/vir-ffi-alias-issue-runner
```

Run the preserved evidence manifest with each of `-O0`, `-O1`, `-O2`, `-O3`:

```sh
/tmp/vir-ffi-alias-issue-runner \
  --manifest docs/evidence/acceptance-2026-11-18/ffi-alias-review/alias-review-manifest.tsv \
  --fixtures docs/evidence/acceptance-2026-11-18/ffi-alias-review \
  --virc ./bin/virc --target macos-arm64 \
  --opt-level -O0 --require-metadata --verbose
```

Current outcome at each optimization level: **3 PASS, 3 FAIL, 0 BLOCKED**,
runner exit 1. Failing case IDs are `ALIAS-BIND-RUNTIME`,
`ALIAS-ORIGINAL-COLLISION`, and `ALIAS-SEMICOLON-PARAMETERS`.

## 6. Evidence

- Audit and classification:
  `docs/evidence/acceptance-2026-11-18/ffi-alias-review/README.md`.
- Raw results: `alias-O0.log`, `alias-O1.log`, `alias-O2.log`, `alias-O3.log`
  in that directory; providers, consumers, and `module.list` are preserved there.
- Assembly: `bindAlias.s` defines a local `_exponential` returning zero and
  contains no call to C `_exp`.
- Verified compiler: `2026.2.34`, SHA-256
  `fc089af0c691ed2b3d30ff7c0aad537880ba5dc4f8a2234ec65bf7decebd03aa`.
- Import expander SHA-256:
  `41a7c684afbd4b5a2dd28c9c68c0904eaa4d3dfd60b8ca15373defbdcafa3c0d`.
- The audit used a dirty working tree at HEAD
  `1e3ffa9253050f5cee993573e78e7bd774c392d2`; the hashes identify the tested
  binary and affected source more precisely than HEAD alone.
- Existing controls remain green: imported-FFI manifest 5/5, AI 43/43,
  original review 4/4, and stride 1/1 at O0–O3; Group 15 24/24.

## 7. Scope

### Affected

- Compiler selective declaration extraction and alias rewriting.
- Preservation of `@bind(c)` metadata and external symbol identity.
- Consumer-visible symbol bindings and generated argument forwarding.

### Not affected / Unknown

- CONFIRMED: the three controls in the supplemental manifest pass; these
  failures are not evidence of incorrect C `exp` or `pow` implementations.
- CONFIRMED: the existing tensor/FFI namespace remediation probes pass.
- NOT_VERIFIED: first introducing revision, Linux/Windows/Wasm behavior,
  and the full cross-target impact of the shared import code.
- Outside this issue: tensor math implementation and the separately observed
  `FFI-008` O0 assembly oracle failure.

## 8. Impact

An accepted source program can execute the wrong computation without a
diagnostic or failing exit status. Other valid imports are rejected depending
on local naming or parameter formatting. These failures can affect any library
exporting foreign functions; the math library is only a compact reproducer.

Severity is S1 because of silent miscompilation. Priority is P1 for the next
compiler remediation work; no implementation is claimed by opening this issue.

## 9. Preliminary Analysis

- CONFIRMED: `text_extract_func` at `import_expander.vri:491-496` starts a
  selected function chunk at `func`, losing the preceding `@bind(c)`.
  `text_rename_func_chunk_ex` then renames an empty ordinary function body.
- CONFIRMED: `text_build_extern_alias_wrapper` at lines 801–804 copies the
  bare original extern into the consumer; lines 819–823 forward to that bare
  name, causing the demonstrated original-name collision.
- CONFIRMED: its argument scanner at lines 714–728 splits on ASCII 44 only,
  omitting the second argument of the semicolon-separated signature.
- OBSERVED: namespace import and comma-separated alias controls work on the
  same binary and C provider.
- NOT_VERIFIED: whether additional foreign attributes, declaration forms,
  pointer/void signatures, or repeated aliases have related failures.
- No specific repair architecture is mandated here. A fix must preserve the
  source binding and ABI contracts rather than merely change these outputs.

## 10. Acceptance Criteria

- [x] **AC1 — Binding identity:** selective import of exported `@bind(c)`
  declarations, including an `as` alias, retains the C target and signature;
  `ALIAS-BIND-RUNTIME` prints `2`, with no synthetic empty Vir callee.
- [x] **AC2 — Local scope:** `ALIAS-ORIGINAL-COLLISION` prints `2\n1001`;
  the consumer's original-name function coexists with the imported alias.
  Add a negative visibility check for using an unimported original name.
- [x] **AC3 — Parameters:** `ALIAS-SEMICOLON-PARAMETERS` prints `8`, and
  forwarding preserves all parameters for valid comma, semicolon, and newline
  forms accepted by the governing signature grammar.
- [x] **AC4 — Controls and optimization:** all six preserved cases pass at
  O0, O1, O2, O3 on macOS ARM64, with additional affected-target evidence or
  explicitly documented verification limits.
- [x] **AC5 — Permanent registration:** register regression tests for all
  three failures in a suite/manifest actually invoked by `./run_tests.sh`.
  Run the owning group/mode and record executed case IDs and results in the
  linked implementation REPORT; an evidence-only manifest is insufficient.
- [x] **AC6 — Regression boundaries:** keep `FFI-013` through `FFI-017`,
  namespace/direct controls, and related module/FFI gates passing. Record
  `FFI-008` O0 separately rather than hiding or attributing it to this issue.
- [x] **AC7 — Compiler completion:** follow `compiler/VERSIONING.md` for
  the eventual compiler-changing completion of this ISSUE, verify generated
  source synchronization and rebuilt compiler identity, and satisfy VPS
  validation and accepted verification-report gates before closure.

## 11. Related Papers

### Issues

- `STLB-ISS-0060` — provenance of the tensor review that exposed the compiler
  failures; remediation of this ISSUE is owned separately by VIRC.

### Plans

- `VIRC-PLN-0094` — Selective FFI import aliases preserve binding identity, scope isolation, and multiline parameter signatures

### Reports

- `VIRC-RPT-0113` — Verification of selective FFI import alias binding, scope isolation, and parameter signature preservation

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-18 | Opened from the independent alias audit; classified all three failures as compiler selective-import/alias defects, attached O0–O3 reproductions and controls, and defined acceptance criteria. |
| 2026-11-18 | Linked STLB-ISS-0060 |
| 2026-11-18 | Linked VIRC-PLN-0094 |
| 2026-11-18 | Linked VIRC-RPT-0113 |
| 2026-11-18 | Fixed in virc 2026.2.35 (VIRC-PLN-0094 / VIRC-RPT-0113); AC1-AC7 verified and moved to CLOSED. |
