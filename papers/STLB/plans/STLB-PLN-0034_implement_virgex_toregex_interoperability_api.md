---
id: "STLB-PLN-0034"
type: "PLAN"
domain: "STLB"
title: "Implement Virgex toRegex interoperability API"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "virgex"
  - "regex"
  - "pattern-ir"
  - "interoperability"
related:
  issues:
    - "STLB-ISS-0002"
  plans: []
  reports:
    - "STLB-RPT-0034"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "virgex"
  - "vps"
  - "regex"
  - "interop"
---

# STLB-PLN-0034 — Implement Virgex toRegex interoperability API

## 1. Objective

Implement the documented `virgex.toRegex(source: &string) -> Result` interoperability API
in `stdlib/vir/virgex/virgex.vri` to allow bidirectional inspection, debugging, and cross-engine
conversion of Vir Pattern Syntax (VPS) patterns into equivalent PCRE/ECMAScript regular expressions.

## 2. Source Issues

- `STLB-ISS-0002`: Virgex toRegex interoperability API is documented but unimplemented (Status: OPEN).

## 3. Scope

### In Scope
- Recursive translation from Virgex Pattern IR AST (`PatternNode`) into standard regex string syntax.
- Full support for VPS 2.1 syntax primitives:
  - Literal characters with standard regex metacharacter escaping (`^`, `$`, `\`, `.`, `*`, `+`, `?`, `(`, `)`, `[`, `]`, `{`, `}`, `|`, `-`).
  - Wildcard dot (`.`).
  - Predefined and negated character classes (`@0`, `@-0`, `@az`, `@AZ`, `@Az`).
  - Quantifiers (`!n`, `!n~m`, `!n~`, `!~`) mapped to regex quantifiers (`{n}`, `{min,max}`, `{min,}`, `*`, `+`).
  - Prefix optional (`?expr` -> `expr?`).
  - Groups and alternations (`:( cat | dog :)` -> `(cat|dog)`).
  - Leading and trailing boundary anchors (`| ... |` -> `^...$`).
- Strict fail-closed error handling returning `Result.Failure(msg)` on malformed VPS patterns or unexpected tokens.
- Public export of `virgex.toRegex` method on `VirgexNamespace` and free function `virgex_to_regex`.
- Update of registry documentation in `stdlib/registry/virgex.md`.
- Contract test suite `tests/spec_gap_contract/test_stdlib_virgex_toregex_contract.vri` verified across `-O0..-O3`.

### Out of Scope
- Unimplemented future Unicode/CJK extensions tracked separately under `VIR-ISS-0010`.

## 4. Current Architecture

Virgex (`stdlib/vir/virgex/virgex.vri`) parses VPS syntax using `vps_tokenize` and `VpsParser` into
an internal `Vec of (PatternNode)` arena, which is then lowered into Thompson NFA fragments for matching.
The public `VirgexNamespace` provided `compile`, `isMatch`, `fullMatch`, `search`, `find`, `findAll`,
`extract`, `extractAll`, `replace`, `replaceAll`, `split`, and `tokenize`, but lacked the documented
`toRegex` method, causing compiler diagnostic `E3021` when invoked.

## 5. Proposed Architecture

1. **AST-to-Regex Serializer (`_node_to_regex`)**:
   Recursively traverse the `PatternNode` arena starting from the root node:
   - `PatternOp.Literal`: emit escaped character if byte matches regex metacharacters, else raw byte.
   - `PatternOp.Dot`: emit `.`.
   - `PatternOp.CharClass`: emit `[...]` with character ranges `lo-hi` and individual characters.
   - `PatternOp.Sequence`: emit concatenation of child node expressions.
   - `PatternOp.Alternation`: emit `(b1|b2|...)` branch choices.
   - `PatternOp.Repeat`: wrap sequences in non-capturing groups `(?:...)` if needed and append quantifier suffix (`?`, `*`, `+`, `{m,n}`).
   - `PatternOp.Group`: emit `(...)` capturing groups unless marked as an atom grouping wrapper.
2. **Translation Entrypoint (`_virgexToRegex`)**:
   Tokenize input via `vps_tokenize`, validate start/end anchors (`|`), parse into AST arena,
   verify EOF, serialize to regex string, and wrap in `Result.Success(regex_str)` or `Result.Failure(err_msg)`.
3. **Namespace Method & Free Function**:
   Expose `method toRegex(source: &string) -> Result` on `VirgexNamespace` and `func virgex_to_regex`.

## 6. Design Decisions

- **Direct Tokenizer/Parser Reuse**: Reusing `vps_tokenize` and `VpsParser` ensures 100% lexical and grammar fidelity with `virgex.compile`. Any pattern accepted by `compile` is validated identically by `toRegex`.
- **Precedence Preservation**: Sequences inside repeated constructs are wrapped in `(?:...)` so quantifiers bind to the entire sub-pattern rather than the trailing literal.
- **Fail-Closed Policy**: Unclosed groups, trailing invalid tokens, or syntax errors immediately yield `Result.Failure` without partial string leaks or undefined behavior.

## 7. Implementation Plan

1. Implement `_byte_to_str`, `_int_to_str`, `_node_to_regex`, and `_virgexToRegex` in `stdlib/vir/virgex/virgex.vri`.
2. Add `toRegex` method to `VirgexNamespace` and export `virgex_to_regex`.
3. Update `stdlib/registry/virgex.md` to reflect full implementation status.
4. Author contract test `tests/spec_gap_contract/test_stdlib_virgex_toregex_contract.vri`.
5. Verify clean compilation and multi-tier execution (`-O0`, `-O1`, `-O2`, `-O3`).
6. Update VPS papers and registry.

## 8. Compatibility

- Fully backward-compatible. Adds a new public method and export without altering existing matching behavior or signatures.

## 9. Migration

- Callers can immediately invoke `virgex.toRegex(source)` to produce regex patterns for inspection or interop with external engines.

## 10. Validation Plan

- Verify `./bin/virc stdlib/vir/virgex/virgex.vri --check --json` yields 0 diagnostics.
- Verify `test_stdlib_virgex_toregex_contract.vri` passes all 7 check suites across `-O0..-O3`.
- Verify existing `test_stdlib_virgex_contract.vri` passes without regression.

## 11. Risks

- None. Implementation is localized to `virgex.vri` and reuses established pattern IR structures.

## 12. Rollback Strategy

- Revert changes to `stdlib/vir/virgex/virgex.vri` via Git revision tracking if regressions occur.

## 13. Exit Criteria

- [x] `virgex.toRegex` exposed and callable with `Result` return type.
- [x] All VPS 2.1 syntax constructs properly lowered to regex string.
- [x] Differential matching verified between `virgex.compile` and `regex.compile`.
- [x] Contract tests pass across `-O0..-O3`.
- [x] Registry and VPS papers updated and validated.

## 14. Related Papers

### Issues
- `STLB-ISS-0002`: Virgex toRegex interoperability API is documented but unimplemented.

### Plans
- None.

### Reports
- `STLB-RPT-0034`: Verified implementation of Virgex toRegex interoperability API.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Authored STLB-PLN-0034 for virgex.toRegex interoperability implementation |
