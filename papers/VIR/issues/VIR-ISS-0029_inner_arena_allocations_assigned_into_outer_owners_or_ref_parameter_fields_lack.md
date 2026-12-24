---
id: "VIR-ISS-0029"
type: "ISSUE"
domain: "VIR"
title: "Inner arena allocations assigned into outer owners or ref parameter fields lack a normative compile-time rejection contract"
status: "OPEN"
severity: "S1"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "language"
components:
  - "memory-model"
  - "arena"
  - "borrow-checker"
  - "lifetime"
related:
  issues:
    - "VIRC-ISS-0203"
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "memory-safety"
  - "arena"
  - "dangling-pointer"
  - "lifetime"
  - "vir-spc-0005"
  - "vir-spc-0029"
---

# VIR-ISS-0029 — Inner arena allocations assigned into outer owners or ref parameter fields lack a normative compile-time rejection contract

## 1. Summary

While `VIR-SPC-0005` §2.3 establishes that lexical `arena: ... end` scopes automatically promote escaping **typed owned values** (`entity`, `string`, `array`, `dict` via `MIR_MEM_PROMOTE` / `rt_promote_graph`), **raw pointers (`ptr`)** derived from built-in `alloc(size)` or address-of inside an inner `arena:` carry no size/type/graph metadata and **cannot be auto-promoted**. The language specification currently lacks a focused normative **compile-time rejection contract** for storing inner-sub-arena **raw `ptr`** allocations into a field of an outer-lived owner or `ref` parameter (e.g., `tree.nodeBuffer = alloc(newCap)`), where `MIR_MEM_RESET` silently turns the field into a dangling pointer.

## 2. Context

Discovered while auditing per-frame `arena: ... end` wrapping in `vir.ui` (`examples/ui/vir_calculator.vri` + `stdlib/vir/ui/{layout,paint,widget}.vri`):
- Growable containers (`UiTree`, `PaintList`, `TextInputState`) allocated outside a loop keep a `ptr` field (`nodeBuffer`, `textPool`, `buffer`).
- If a helper taking `ref tree: UiTree` or `ref state: TextInputState` is called inside an `arena: ... end` block and triggers growth (`let newBuffer = alloc(newCap); tree.nodeBuffer = newBuffer`), `newBuffer` lives in the inner sub-arena while `tree` outlives the `arena:` block.
- When the `arena:` block exits (`MIR_MEM_RESET`), `tree.nodeBuffer` dangles into reclaimed memory, causing silent corruption or crashes on subsequent iterations.

## 3. Expected Behavior

- A dedicated normative language contract (`VIR-SPC-0029`) defines:
  1. **Clean Separation from Auto-Promotion:** Typed owned values (`entity`, `string`, `array`, `dict`) escaping an `arena:` remain governed by `VIR-SPC-0005` **auto-promotion** (`MIR_MEM_PROMOTE`), NOT blanket rejection.
  2. **Raw-Pointer Lifetime Dominance Invariant:** Storing a non-promotable sub-arena **raw `ptr`** (derived from built-in `alloc(size)` or `&local` at region depth $L_{\text{inner}}$) into a field or element of an owner with strictly longer lifetime ($L_{\text{outer}} > L_{\text{inner}}$), including through `ref` parameters or nested callees, is **ill-formed** and MUST be rejected at compile time.
  3. **Compile-Time Diagnostic Contract:** The borrow/lifetime checker MUST reject direct and inter-procedural `ref`-field raw-`ptr` sub-arena escapes with a stable, source-located diagnostic explaining the inner `arena:` origin and the outer target owner.
  4. **Safe Patterns:** Clarifies what is legal (scalar field writes, auto-promoted typed owned values, reading outer owners, or allocating persistent raw buffers outside the inner `arena:` / via an outer-lifetime allocator).

## 4. Actual Behavior

- `VIR-SPC-0005` §2.3 states that raw pointers do not extend lexical lifetimes, but neither `VIR-SPC-0005` nor a focused contract specifies the exact compile-time rejection rules, `ref`-parameter taint propagation, or diagnostic contract for storing inner-arena allocations into outer owner fields.
- As a result, `virc` currently compiles the dangling-pointer pattern silently with 0 errors and 0 warnings (`VIRC-ISS-0203`).

## 5. Reproduction

```vir
entity Holder:
    data: ptr
end.

func grow(ref holder: Holder):
    holder.data = alloc(128) as ptr
end.

func main() -> int:
    var holder = Holder(data: alloc(64) as ptr)
    arena:
        grow(holder) # Allocates inside inner arena and stores into outer holder!
    end
    # holder.data is now a dangling pointer into the reset sub-arena.
    out 0
end.
```

## 6. Evidence

- `CONFIRMED`: `stdlib/vir/ui/layout.vri` (`uiEnsureNodeSlot`, `uiTreeInternText`), `stdlib/vir/ui/paint.vri` (`paintEnsureSlot`), and `stdlib/vir/ui/widget.vri` (`textInputEnsureCapacity`) all perform `target.buffer = alloc(newCap)` through `ref` parameters; invoking them inside an `arena: ... end` block compiles with 0 diagnostics in `virc 2026.2.121`.
- `CONFIRMED`: `papers/VIR/specs/VIR-SPC-0005_memory_management.md` §2.3 mentions raw pointers do not extend lifetimes, but lacks a focused compile-time rejection and `ref`-mutation contract.

## 7. Scope

### Affected

- `papers/VIR/specs/VIR-SPC-0029_sub_arena_lifetime_escape_and_outer_mutation_safety_contract.md` (new `CONTRACT` spec, currently `DRAFT`)
- Compiler implementation tracked separately in `VIRC-ISS-0203`

### Not affected / Unknown

- Scalar-only field mutations on outer owners or `ref` parameters inside `arena:` (e.g., `window.needsRedraw = true`, `state.cursor = 5`) remain 100% legal.

## 8. Impact

- **Memory Safety (S1):** Closes a major soundness hole in Vir's arena memory model where `arena: ... end` + `ref` mutation can silently create dangling pointers without any compile-time diagnostic.

## 9. Preliminary Analysis

- `CONFIRMED`: The rule is directly enforceable at compile time by assigning each lexical `arena:` block a region depth $d$, tagging every `alloc()` / non-promoted entity allocation with the active region depth $d_{\text{alloc}}$, and rejecting any field/index store into a target with region depth $d_{\text{target}} < d_{\text{alloc}}$ (propagating conservatively across `ref` parameters).

## 10. Acceptance Criteria

- [ ] `VIR-SPC-0029` is reviewed and promoted from `DRAFT` to `ACTIVE` with normative rules covering direct outer assignment, `ref`-parameter field assignment, `alloc()` pointer tainting, scalar-write exemptions, and diagnostic requirements.
- [ ] `VIRC-ISS-0203` implements and verifies the contract with positive and negative regression tests in `./run_tests.sh`.
- [ ] `./paper registry --check` and `./paper validate` pass cleanly.

## 11. Related Papers

### Issues

- `VIRC-ISS-0203` (compiler enforcement of this contract).

### Plans

- None yet.

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial language issue opened alongside DRAFT contract `VIR-SPC-0029` and compiler issue `VIRC-ISS-0203` |
| 2026-12-22 | Clarified scope to non-promotable raw `ptr` / `alloc()` escapes so contract does not conflict with `VIR-SPC-0005` auto-promotion of typed owned values |
| 2026-12-22 | Linked VIRC-ISS-0203 |
