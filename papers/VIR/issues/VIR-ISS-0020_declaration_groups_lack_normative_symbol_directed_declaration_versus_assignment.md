---
id: "VIR-ISS-0020"
type: "ISSUE"
domain: "VIR"
title: "Declaration groups lack normative symbol-directed declaration-versus-assignment resolution"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-14"
updated: "2026-10-14"
owners:
  - "VIR"
components:
  - "language-specification"
  - "declaration-groups"
  - "name-resolution"
  - "lexical-scope"
  - "shadowing"
related:
  issues:
    - "VIRC-ISS-0074"
  plans:
    - "VIR-PLN-0005"
  reports:
    - "VIR-RPT-0005"
supersedes: null
superseded_by: null
tags:
  - "declarations"
  - "assignment"
  - "separator"
  - "symbol-resolution"
  - "indentation-independent"
---

# VIR-ISS-0020 — Declaration groups lack normative symbol-directed declaration-versus-assignment resolution

## 1. Summary

Active language specifications define newline and `;` as declaration-group
separators and do not define indentation as declaration-group syntax, but they
also do not define how an unprefixed `name = expr` inside an active
`var`/`let`/`const` group is classified as either a new declaration or an
assignment to an accessible binding.

This omission makes §5.3 grouped declarations and §5.4 reassignment ambiguous.
The language needs a normative, source-order, symbol-directed rule that
preserves multiline declaration groups without commas or semantic indentation.

## 2. Context

`VIR-SPC-0017` and `VIR-SPC-0018` §1.0 define one list separator:

```ebnf
separator := ";" | NEWLINE
list      := item (separator item)*
```

The grouped-declaration section says a `var` group uses newline or `;` and ends
at the next keyword or end of context. The immediately following reassignment
section uses this same token shape:

```vir
var x = 5
x = x + 1
```

Neither active SPEC defines:

- whether the second `name = expr` is syntactically a declaration candidate;
- which visible symbols make that candidate an assignment;
- whether lookup is source-order or may see declarations registered later;
- how `var`, `let`, or `const` is inherited when no symbol exists;
- whether an invalid assignment may fall back to a declaration;
- whether a binding in an outer scope is assigned or shadowed;
- the exact non-indentation boundary of the active declaration group.

`VIRC-ISS-0074` separately tracks the current compiler divergence, where raw
source columns determine the group boundary and reindentation changes program
semantics.

## 3. Expected Behavior

The language contract should define the following symbol-directed semantics:

1. An explicit `var`, `let`, or `const` keyword starts a declaration group and
   forces its keyword-bearing binding to be a declaration, even when an outer
   binding has the same name.
2. A subsequent unprefixed `name = expr` candidate is resolved against symbols
   accessible at that exact source position.
3. If `name` already resolves, the candidate is an assignment. Assignment
   validity, including mutability and assignable symbol kind, is checked
   normally.
4. If `name` does not resolve, the candidate is a new declaration inheriting
   the active group's `var`, `let`, or `const` kind.
5. An assignment that targets an immutable or otherwise non-assignable symbol
   is an error and MUST NOT be reinterpreted as a declaration.
6. An accessible outer-scope binding therefore receives an assignment from
   bare `name = expr`; intentional shadowing requires an explicit declaration
   keyword.
7. Declaration and assignment candidates are processed left-to-right. A new
   declaration becomes visible only according to the ordinary declaration
   visibility rule; later or pre-registered declarations must not alter an
   earlier candidate's classification.
8. Indentation is formatting only and cannot affect group membership,
   declaration kind, shadowing, assignment, diagnostics, or runtime behavior.
9. A new declaration keyword begins a new group. The SPEC must also define the
   remaining group boundaries and behavior for non-candidate statements.

For example, both layouts below must have identical meaning:

```vir
var a = 10
    b = 20
    a = 30
    c = 40
```

```vir
var a = 10
b = 20
a = 30
c = 40
```

In both forms, `a`, `b`, and `c` are mutable declarations; `a = 30` is an
assignment to the first binding.

## 4. Actual Behavior

The active SPECs provide separator and broad group-boundary prose but no
declaration-versus-assignment resolution algorithm. As written, the same
`identifier = expression` sequence can be read as:

- a newline-separated declaration inheriting the active group keyword; or
- a reassignment statement as shown in §5.4.

The compiler fills the gap with indentation in the parser. Separately, name
resolution already treats an unresolved ordinary `Assign` node as an implicit
mutable local. These implementation choices do not establish the missing
language contract and cannot preserve inherited `let`/`const` semantics.

## 5. Reproduction

Interpret the following source using only the active normative text:

```vir
var a = 10
b = 20
a = 30
c = 40
```

§1.0 and §5.3 support reading each newline as a declaration-group separator,
which makes `b`, `a`, and `c` group members. §5.4 supports reading at least
`a = 30` as reassignment. No normative rule selects declaration for `b` and
`c`, assignment for `a`, or defines whether an outer binding changes the
result.

The ambiguity is observable through `const` in the current compiler:

```vir
func main:
    const A = 10
    B = 20
    B = 21
    print A + B
end.
```

`VIRC-ISS-0074` records that the unindented form compiles and prints `31`,
whereas indenting only `B = 20` causes `B = 21` to fail with immutable-binding
diagnostic `E3003`.

## 6. Evidence

- CONFIRMED: `VIR-SPC-0017`/`VIR-SPC-0018` §1.0 defines newline and `;` as the
  unified separators and does not define indentation as a separator.
- CONFIRMED: grouped-declaration §5.3 says a group ends at the next keyword or
  end of context but does not specify symbol-directed candidate resolution.
- CONFIRMED: reassignment §5.4 uses an unprefixed, same-column
  `identifier = expression` immediately after `var x = 5`.
- CONFIRMED: the active SPECs do not state whether an accessible outer binding
  is assigned or shadowed by an unprefixed group candidate.
- CONFIRMED: `compiler/src/semantic/names/walk.vri` currently performs lexical
  lookup for `Assign` and registers an unresolved assignment as a mutable
  implicit local.
- CONFIRMED: `compiler/src/semantic/names/walk_decl.vri` processes existing
  `VarDeclGroup` children left-to-right and resolves each initializer before
  registering its declaration name.
- OBSERVED: `VIRC-ISS-0074` reproduced indentation-dependent `const` semantics
  on self-hosted `virc 2026.2.9` at commit
  `b1e64226b88ced0eb26cba17cd2638e2442276ca`.
- HYPOTHESIS: a neutral binding-candidate representation resolved during
  source-order name resolution can implement the proposed contract without
  making whitespace semantic.
- NOT_VERIFIED: final AST representation, behavior of compound/field/index
  assignments inside an active group, and compatibility with programs relying
  on implicit locals outside declaration groups.

## 7. Scope

### Affected

- normative grammar and semantics for grouped `var`, `let`, and `const`;
- declaration versus assignment classification for `name = expr`;
- lexical visibility at an exact source position;
- outer-scope assignment and explicit shadowing rules;
- mutability inheritance and invalid-assignment diagnostics;
- module, function, and nested-block behavior;
- conformance expectations for compiler, LSP, formatter, and other tools.

### Not affected / Unknown

- no canonical SPEC text is changed merely by opening this issue;
- implementation design and migration are owned by a future PLAN and
  `VIRC-ISS-0074`;
- comma remains invalid as a declaration-group separator;
- same-line members continue to require `;` under the unified separator rule;
- parameter groups `in`/`ref`/`out` are outside scope unless they share the
  same declaration-versus-assignment ambiguity;
- general import, member-call, and UFCS shadowing rules are independent.

## 8. Impact

Without a normative classification rule, conforming tools may build different
ASTs and symbol graphs from identical source. Formatting alone can change
mutability and runtime behavior, and compiler fixes risk choosing semantics
that contradict future language decisions.

Severity `S2` reflects a scoped but semantic language ambiguity with available
workarounds. Priority `P1` reflects that the contract blocks a principled fix
for the open compiler conformance issue.

## 9. Preliminary Analysis

- CONFIRMED: separators alone cannot distinguish a new declaration from
  reassignment because both use `identifier = expression`.
- CONFIRMED: indentation cannot be used as the discriminator without making it
  normative and contradicting the current indentation-independent model.
- CONFIRMED: ACTIVE `VIR-SPC-0017`/`0018` v3.7.0 now use symbol-directed
  resolution to preserve declaration groups and reassignment without adding
  commas or a new separator.
- CONFIRMED: the active contract assigns a bare reference to an accessible
  outer binding and requires an explicit declaration form for shadowing.
- HYPOTHESIS: the parser can retain an active group kind and emit unresolved
  binding candidates, while semantic name resolution classifies them in source
  order before type checking and lowering.
- CONFIRMED: outside an active declaration mode, an unresolved bare assignment
  introduces an implicit mutable `var`; structured/compound assignment does
  not introduce a binding.

## 10. Acceptance Criteria

- [x] A linked PLAN defines the normative change, compatibility analysis,
  bilingual SPEC synchronization, conformance examples, and verification.
- [x] Active English and Vietnamese language SPECs define an unambiguous
  declaration-group grammar and semantic classification rule.
- [x] The SPEC defines active group start, continuation, termination, and the
  effect of encountering another `var`, `let`, or `const` keyword.
- [x] For unprefixed `name = expr` candidates, the SPEC normatively defines
  source-order lexical lookup, assignment when a symbol is accessible, and
  inherited declaration kind when no symbol is accessible.
- [x] Invalid assignment to `let`, `const`, function, type, or another
  non-assignable symbol fails without declaration fallback.
- [x] Bare assignment to an accessible outer-scope binding is distinguished
  from explicit keyword-driven shadowing.
- [x] Explicit keyword-bearing declarations are defined independently of an
  outer binding with the same name.
- [x] Indentation is explicitly non-semantic for group membership and
  declaration-versus-assignment classification.
- [x] The SPEC defines whether symbol visibility is source-order at module
  scope even when an implementation pre-registers later declarations.
- [x] The SPEC defines typed members, destructuring, compound assignment,
  field/index assignment, and unknown assignment outside an active group, or
  explicitly marks each form outside the candidate grammar.
- [x] Normative examples cover `var`, `let`, and `const`, assignment between
  new members, immutable-assignment failure, outer-scope assignment, explicit
  shadowing, same-line `;`, and indentation-equivalent layouts.
- [x] Relevant SPEC versions and revision histories are updated, and an
  accepted REPORT maps evidence to every criterion before closure.

## 11. Related Papers

### Issues

- `VIRC-ISS-0074` — compiler currently uses undocumented indentation to resolve
  the ambiguity tracked by this language issue.

### Plans

- `VIR-PLN-0005` — completed normative specification and derived-guidance plan.

### Reports

- `VIR-RPT-0005` — accepted verification report with `READY_FOR_CLOSE`.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-14 | Opened after confirming that active grouped-declaration and reassignment sections do not define symbol-directed classification, source-order visibility, or outer-scope shadowing. |
| 2026-10-14 | Linked VIRC-ISS-0074 |
| 2026-10-14 | Linked VIR-PLN-0005 |
| 2026-10-14 | Triaged, planned, and advanced to IMPLEMENTING under active VIR-PLN-0005. |
| 2026-10-14 | Linked VIR-RPT-0005 |
| 2026-10-14 | Normative v3.7.0 changes completed; advanced through VERIFYING and RESOLVED after bilingual parity and validation passed. |
| 2026-10-14 | CLOSED after accepting VIR-RPT-0005 with READY_FOR_CLOSE; compiler conformance remains tracked independently by VIRC-ISS-0074. |
