---
name: vir-clean-code
description: >-
  Apply idiomatic Vir source structure, grouped var/let/const declarations,
  readable function signatures, correct in/ref/out parameter blocks, and
  mandatory camelCase API naming for stdlib and frameworks. Use for every Vir
  code creation, edit, refactor, or review, including API design and examples.
---

# Clean Vir source

Use after `vir-lang`. Read
[`references/declarations-functions.md`](references/declarations-functions.md)
before changing declarations or function interfaces.

## Stdlib and framework API naming — mandatory

Read the complete active
`papers/VIR/specs/VIR-SPC-0020_vir_api_naming_standard.md` before designing or
changing an API. Apply §§1–3, 6 and 10–11 to public APIs of the Vir standard
library and frameworks, including InterVir, even when nearby code uses legacy
spellings. Naming priorities are semantic correctness, consistency, brevity,
then aesthetics (§12).

- **MUST NOT introduce `snake_case` API names.** This includes public functions
  (exported or receiver-style free functions), methods, fields and properties,
  public parameters (including named arguments and `in`/`ref`/`out` slots),
  constants, and module segments.
  Adding an export or public alias makes the name part of the API too.
- Use one complete lowercase word when accurate, otherwise `camelCase`:
  `readFile`, `socketAddress`, `maxSize`, `defaultTimeout`.
  Types and enum variants use `PascalCase`. Do not introduce
  `UPPER_SNAKE_CASE` public constants.
- Use full words; do not evade the rule with shortened names such as `cfg`,
  `addr`, `idx`, or `len`. Follow §3.3 for established acronyms (`ipAddress`,
  `parseHttpResponse`). Preserve §3.4's contextual technical parameter names
  such as `i`, `x`, `y`, `n`, `id`, `ms` and `ns` when unambiguous.
- Follow §§4–5: prefer `is` for state predicates; natural relation names such
  as `contains` and `equal` remain valid. Constructors use lowercase/camelCase;
  the empty collection/builder with reserved capacity contract uses `alloc`,
  not `withCap`. Do not add a factory solely to change capitalization.
- Apply the same rule to API proposals, documentation, examples, fixtures,
  generated API templates and wrappers. Do not copy a legacy snake_case API
  as the naming pattern for new work, even if that code compiles.
- Existing API calls must use the verified exported spelling. Keeping a legacy
  declaration or compatibility alias requires an existing, explicit documented
  compatibility contract; legacy code alone is not an exception. Do not invent
  snake_case aliases for new APIs. When a rename is in scope, update definitions,
  exports, callers, registries, docs and tests together, with migration evidence.
  Do not bulk-rename unrelated existing APIs as part of another task.
- Respect §11: compiler internal symbols, external ABI, foreign bindings,
  protocol-defined names and explicitly documented compatibility requirements
  are not automatically subject to public-API renaming. Verify the requirement;
  do not use it to exempt a newly designed Vir-facing API. Do not automatically
  add aliases or wrappers (§§1, 9–10). Convenience, consistency with old code,
  and another language's conventions do not establish an exception.

Before completion, inspect changed declarations, exports, public signatures,
registries and API examples for underscore-separated names. Treat new
snake_case API names as a defect: correct them and verify the public callers.
If scope prevents correction of an existing violation, report it explicitly;
do not certify the API as naming-conformant merely because tests pass.

## Binding policy

- Prefer `let` when a binding is initialized once; use `var` only when it is
  reassigned. Use `const` for compile-time constants.
- Group two or more adjacent, related bindings with one `let`, `var`, or
  `const` keyword. Do not repeat the keyword on every line.
- Keep groups cohesive. Do not combine unrelated lifetimes or distant logic
  merely to reduce keyword count.
- Group members are ordered and become available from left to right; do not use
  a later member before its declaration.
- Indent multiline members for readability only. Indentation is non-semantic.
  Resolve a bare `name = expression` left-to-right: assign an accessible
  binding, otherwise declare with the active `var`/`let`/`const` kind. Never
  reinterpret an invalid assignment as declaration; use explicit declaration
  syntax to shadow an outer binding.

## Function interface policy

- One or two short parameters: prefer the parenthesized signature.
- Three or more parameters, a long signature, or mixed ownership modes: prefer
  a block signature with `in`, `ref`, and `out` groups.
- In parentheses, pass-by-value is the default: do not write `in`. `ref name`
  is valid there. Caller-facing `out` slots use the block form.
- In block form write `func name:` with no parameter list, then declare each
  group once and indent its members. Separate parameters by newline or `;`.
- Use `ref` only for intentional mutation of caller-owned state. Use `out`
  parameters for multiple caller-facing outputs; require definite assignment
  on all successful paths. Prefer `out expression` for one natural return.
- Preserve ABI-required explicit types at FFI boundaries.

## Local structure

Keep dependency declarations at the top in canonical module order, then
declarations and exports. Keep early one-line exits only when they remain clear;
do not compress nested ownership or cleanup logic. Use `ensure` for external
resources because arena reset does not close files, sockets, locks, or handles.

## Verification

Compare the edited style with current canonical sources and strict fixtures,
especially `tests/strict_v2/decl_group_positive_e2e.vri` and parameter-group
tests. Compile focused fixtures; do not treat legacy syntax in bootstrap copies
as the preferred style.

