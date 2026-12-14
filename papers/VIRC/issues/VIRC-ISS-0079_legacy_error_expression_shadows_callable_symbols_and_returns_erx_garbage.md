---
id: "VIRC-ISS-0079"
type: "ISSUE"
domain: "VIRC"
title: "Legacy error expression shadows callable symbols and returns ERX garbage"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-10-16"
updated: "2026-10-17"
owners:
  - "compiler"
components:
  - "lexer"
  - "parser"
  - "name-resolution"
  - "ast-to-mir"
  - "stdlib-result"
related:
  issues:
    - "VIRC-ISS-0077"
  plans:
    - "VIRC-PLN-0060"
  reports:
    - "VIRC-RPT-0078"
supersedes: null
superseded_by: null
tags:
  - "legacy-syntax"
  - "reserved-word"
  - "silent-miscompile"
  - "erx"
  - "result"
---

# VIRC-ISS-0079 — Legacy error expression shadows callable symbols and returns ERX garbage

## 1. Summary

The compiler accepts a function declaration named `error`, but every source
call `error(value)` is parsed as a legacy error-register expression instead of
the declared callable. A minimal program compiles and links successfully, then
prints an arbitrary ERX register value rather than the function result.

## 2. Context

The active Vir language specification names `erx` as the sole expression for
reading the thrown error register. `error` is absent from the normative keyword
reference. The stdlib Result contract nevertheless exposes the canonical
operation `self.error()`, implemented by the exported free function `error`.

The compiler still maps the source word `error` to `TokType.ErrorKw` and
unconditionally constructs `AstType.ErrorExpr` in primary-expression parsing.
That compatibility path predates the normative `erx` spelling.

## 3. Expected Behavior

- A declared or imported callable named `error` participates in ordinary call
  resolution and `error(9)` evaluates to its return value.
- The only error-register expression accepted by the active language is `erx`,
  with its existing context validation.
- Retired legacy syntax is rejected explicitly if a compatibility window is
  still required; it must never silently shadow a callable.
- `Result.error` remains a usable canonical public operation.

## 4. Actual Behavior

- `func error(value: int) -> int` is accepted and lowered as a function.
- `let actual = error(9)` does not call that function. The parser creates an
  `ErrorExpr`; the compiler still consumes enough tokens to accept the program.
- The executable prints an arbitrary nonzero machine-register value (observed
  as `6102215144` on the reproduction run) instead of `9` and exits `0`.
- Nesting the same spelling in another call can instead produce a parser error
  because the `(` remains after the zero-argument legacy expression.

## 5. Reproduction

From the repository root with `virc 2026.2.10 (self-hosted)`:

```sh
./bin/virc tests/strict_v2/legacy_error_keyword_function_call_repro.vri \
  -o /tmp/legacy_error_keyword_function_call_repro
/tmp/legacy_error_keyword_function_call_repro
```

The fixture expects `9`. The observed executable prints an unrelated ERX value
and returns success.

## 6. Evidence

- **CONFIRMED:**
  `tests/strict_v2/legacy_error_keyword_function_call_repro.vri` compiles,
  lowers three functions, links, and prints a value other than `9`.
- **CONFIRMED:** `compiler/src/frontend/lexer/tokens.vri` registers `error` as
  `TokType.ErrorKw`.
- **CONFIRMED:** `compiler/src/frontend/parser/expr/primary.vri` converts every
  `ErrorKw` primary into `AstType.ErrorExpr` without checking whether a call or
  visible callable symbol follows.
- **CONFIRMED:** `compiler/src/lower/ast_to_mir/expr.vri` lowers that node to
  `MIR_INTR_ERROR`, so the declared function is never called.
- **CONFIRMED:** `VIR-SPC-0017` sections 13.5 and 29 define `erx` as the error
  register expression; the normative keyword reference does not include
  `error`.
- **CONFIRMED:** `stdlib/vir/core/result.vri` exports `error`, and
  `stdlib/registry/result.md` specifies `self.error() -> Option of (E)`.

## 7. Scope

### Affected

- any declaration or imported callable named `error`;
- the canonical stdlib `Result.error` implementation target;
- parser composition when the legacy expression is followed by call syntax;
- native code that reads an uninitialized or stale ERX value on a nominally
  successful path.

### Not affected / Unknown

- The normative `erx` spelling remains distinct and is not claimed broken.
- Dotted `self.error()` parsing is not covered by this minimal reproduction;
  payload-enum free-function UFCS currently fails earlier under
  `VIRC-ISS-0077`.
- Function declarations named `error` are accepted; declaration parsing itself
  is not the failing path.

## 8. Impact

This is a silent miscompile: valid-looking source compiles and exits normally
while returning uncontrolled register data. It also makes the direct-call
compatibility path for Result's error-side conversion unsafe while receiver
UFCS is unavailable. Because the compiler emits no diagnostic and the value can
vary with register state, the issue is `S1/P0`.

## 9. Preliminary Analysis

- **CONFIRMED:** lexer classification prevents ordinary identifier/call parsing
  before semantic name resolution can select the declared function.
- **CONFIRMED:** the parser comment explicitly describes `error` as a legacy
  error-value expression even though the active spec standardizes `erx`.
- **OBSERVED:** the generated executable reads a non-deterministic-looking ERX
  register value on a path that has not thrown.
- **HYPOTHESIS:** removing `ErrorKw` from the keyword table and deleting the
  legacy AST/MIR path is sufficient, provided migration diagnostics and all
  remaining generated-source references are handled deliberately.
- **NOT_VERIFIED:** whether any supported source still intentionally uses bare
  legacy `error`; a repository-wide migration audit is required before removal.

## 10. Acceptance Criteria

- [x] The minimal fixture prints `9` by resolving and calling the declared
  function.
- [x] An imported `Result.error` direct call returns `Some(e)` with the exact
  failure payload once its provider can lower.
- [x] `erx` retains its specified ensure/revert context rules and runtime ABI.
- [x] Bare legacy `error` is either removed or rejected with a structured
  migration diagnostic; it never lowers silently to an ERX read.
- [x] Nested calls such as `print(error(9))` parse consistently as ordinary
  calls when the symbol is callable.
- [x] Lexer, parser, semantic, MIR, diagnostics, language-conformance, and
  Result consumer regressions cover positive and negative behavior.
- [x] Canonical sources and generated compiler source are synchronized, the
  compiler version is bumped once, and self-host fixed-point plus the full
  regression suite pass before closure.
- [x] An approved PLAN and accepted REPORT provide closure evidence.

## 11. Related Papers

### Issues

- `VIRC-ISS-0077`

### Plans

- `VIRC-PLN-0060`

### Reports

- `VIRC-RPT-0078`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-16 | Opened from a three-function silent-miscompile reproduction and Result.error audit |
| 2026-10-16 | Linked VIRC-ISS-0077 |
| 2026-10-16 | Reconfirmed on virc 2026.2.12 after the stdlib wave: fixture still exits 0 with uncontrolled output (`6091319776` observed) instead of `9`; retained OPEN S1/P0 |
| 2026-10-16 | Linked VIRC-PLN-0060 and transitioned to IMPLEMENTING |
| 2026-10-16 | Resolved under VIRC-PLN-0060; verified with fixed-point bootstrap and 900/900 tests; closed via VIRC-RPT-0078 |
| 2026-10-17 | Completed automated regression registration for the callable positive and both unbound-name negatives in all Group 13 modes, with migration-message assertions; Group 13 passed 31/31 and min passed 903/903. Retained CLOSED and compiler 2026.2.14; test-only follow-up. |
