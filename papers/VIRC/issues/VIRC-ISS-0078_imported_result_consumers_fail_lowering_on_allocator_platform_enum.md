---
id: "VIRC-ISS-0078"
type: "ISSUE"
domain: "VIRC"
title: "Imported Result consumers fail lowering on allocator Platform enum"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-16"
updated: "2026-10-17"
owners:
  - "compiler"
components:
  - "module-loader"
  - "ast-to-mir"
  - "enum-lowering"
  - "stdlib-result"
related:
  issues:
    - "VIRC-ISS-0077"
  plans:
    - "VIRC-PLN-0061"
  reports:
    - "VIRC-RPT-0079"
supersedes: null
superseded_by: null
tags:
  - "selective-import"
  - "dependency-closure"
  - "enum"
  - "lowering"
  - "result"
---

# VIRC-ISS-0078 — Imported Result consumers fail lowering on allocator Platform enum

## 1. Summary

Compiling a consumer that selectively imports the public `Result` API reaches
AST-to-MIR lowering and exits on an unresolved `Platform.Linux_ARM64` field.
The same Result operations compile and run when `result` is composed with
`include`, so the defect is specific to imported provider dependency state.

## 2. Context

`result` includes the core `vec` prelude, which includes `alloc`. The allocator
selectively imports `Platform` and syscall functions from `syscall`, and its
`vm_alloc` implementation compares against qualified `Platform` variants.

`VIR-SPC-0006` section 5.1 requires a selective import to resolve and load its
provider without a preceding include. Sections 4 and 6 require canonical
dependency loading and deduplication across the dependency graph.

## 3. Expected Behavior

- A consumer importing exported Result declarations compiles through machine
  code generation without needing to include Result's private dependencies.
- Imported provider functions retain the enums, constants, and functions from
  their own dependency closure during AST-to-MIR lowering.
- Selective import and include produce equivalent executable behavior for the
  exported Result operation used by the consumer.

## 4. Actual Behavior

- Parser and all ten semantic passes succeed.
- AST-to-MIR begins lowering the imported dependency closure, reaches
  `vm_alloc`, and terminates the compiler process with:

  ```text
  virc: error: unresolved symbol or enum: base=
  Platform
   field=
  Linux_ARM64
  ```

- The failure has no structured diagnostic code or source span and leaves no
  executable.
- Replacing the selective import with `include result` compiles and runs.

## 5. Reproduction

From the repository root with `virc 2026.2.10 (self-hosted)`:

```sh
./bin/virc tests/strict_v2/result_import_lowering_platform_enum_repro.vri \
  -o /tmp/result_import_lowering_platform_enum_repro
```

The fixture imports `Result`, `Success`, and `isSuccess` from `result`, creates
one success value, and calls `isSuccess` directly. The command exits nonzero at
AST-to-MIR lowering.

## 6. Evidence

- **CONFIRMED:**
  `tests/strict_v2/result_import_lowering_platform_enum_repro.vri` passes
  parsing and semantic analysis, then fails while lowering `vm_alloc`.
- **CONFIRMED:** `stdlib/vir/core/result.vri` includes `vec`,
  `stdlib/vir/core/vec.vri` includes `alloc`, and
  `stdlib/vir/rt/alloc.vri` imports `Platform` from `syscall`.
- **CONFIRMED:** the include-based control
  `tests/strict_v2/canonical_result_direct_compat_e2e.vri` lowers 180
  functions, links, and runs, proving the enum and allocator sources are valid
  when composed into the consumer's logical module.
- **CONFIRMED:** the fatal path is the field-access fallback in
  `compiler/src/lower/ast_to_mir/expr.vri`, after enum and constant lookup fail.
- **CONFIRMED:** `VIR-SPC-0006` sections 5.1 and 6 require selective-import
  provider loading and canonical dependency-graph handling.
- **OBSERVED (2026-10-16, virc 2026.2.12):** the original Result reproduction
  now compiles after the stdlib removed Result's unnecessary dependency on Vec
  for the still-planned `Result.all`. This removes the triggering allocator
  closure from that fixture; it does not verify or repair the general imported
  provider enum/dependency-closure defect required by the acceptance criteria.

## 7. Scope

### Affected

- selective-import consumers of `result` that require executable lowering;
- imported providers whose implementation includes a module that selectively
  imports an enum used in lowered function bodies;
- build/test gates that stop at frontend `--check` and therefore miss this
  provider-closure failure.

### Not affected / Unknown

- `--check` succeeds because the semantic layer resolves the same symbols.
- Include-based Result consumers compile and run.
- `collections.vec` imports `rt.alloc` through a different dependency shape
  and its registered consumer test passes; the exact divergence is not yet
  verified.
- Other imported enum closures are not yet exhaustively audited.

## 8. Impact

`Result` is a foundational stdlib type, so normal selective-import consumers
cannot produce an executable even when using the direct-call workaround for
`VIRC-ISS-0077`. Users must broaden composition to `include result`, which
changes namespace and implementation exposure. The compiler exits with an
unstructured internal lowering message rather than a recoverable diagnostic.

## 9. Preliminary Analysis

- **CONFIRMED:** this is a lowering/module-state defect rather than a parser or
  semantic type error; all semantic passes complete before the fatal message.
- **CONFIRMED:** `lower_expr` recognizes a qualified enum only when
  `enum_index_from_type_name(base_name_str)` finds it; otherwise it tries
  constants and variables, then terminates on the unresolved base.
- **OBSERVED:** the imported allocator function body is present, while its
  selectively imported `Platform` enum is absent from the lowering enum table.
- **HYPOTHESIS:** provider body composition is copied into the consumer's AST,
  but nested import-owned enum registration is not propagated into the
  lowering context used for that copied body.
- **NOT_VERIFIED:** whether the correct repair belongs in preprocessing,
  module-to-AST provenance transfer, enum-table registration, or a shared
  symbol identity used by lowering.

## 10. Acceptance Criteria

- [x] The selective-import reproduction compiles, links, and exits `0`.
- [x] Its include-based control continues to compile and produce identical
  Result predicate output.
- [x] Imported provider dependency closure preserves enum types, qualified
  variants, constants, and functions required by provider bodies.
- [x] A focused negative test proves private dependency symbols are not leaked
  into the consumer's public scope by the repair.
- [x] The frontend-only stdlib gate gains an executable imported-Result case
  so lowering regressions cannot pass on `--check` alone.
- [x] Internal lowering lookup failures become structured, source-located,
  fail-closed diagnostics and emit no artifact.
- [x] Canonical sources and generated compiler source are synchronized, the
  compiler version is bumped once, and self-host fixed-point plus module and
  enum regressions pass before closure.
- [x] An approved PLAN and accepted REPORT provide closure evidence.

## 11. Related Papers

### Issues

- None.

### Plans

- VIRC-PLN-0061

### Reports

- VIRC-RPT-0079

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-16 | Opened from the differential selective-import/include Result consumer reproduction |
| 2026-10-16 | Linked VIRC-ISS-0077 |
| 2026-10-16 | Rechecked on virc 2026.2.12: the original fixture now passes because Result no longer composes Vec/allocator; kept OPEN because imported enum closure, private-symbol isolation, structured diagnostics, fixed point, PLAN, and REPORT criteria remain unverified |
| 2026-10-17 | Linked VIRC-PLN-0061 |
| 2026-10-17 | Audited and verified closure: fixed whole-module/alias import regression in import_expander.vri, implemented structured DiagnosticEngine lowering error with JSON integration, added permanent regression suite in tests/modules/ and run_tests.sh Group 3 (89/89 PASS), verified stage2 == stage3 fixed point, and 908/908 full test suite pass (100%) under accepted VIRC-RPT-0079 |
| 2026-10-17 | Supplemented accepted VIRC-RPT-0079 with a direct post-semantic lowering-fallback regression: E2002, decoded JSON/classic source span, O0–O3, and no binary/assembly output all PASS. Retained existing CLOSED state for this scope; recorded later integration run 874/912 with 38 failures and version skew separately, without claiming a green current worktree or allocating a duplicate ISSUE |
