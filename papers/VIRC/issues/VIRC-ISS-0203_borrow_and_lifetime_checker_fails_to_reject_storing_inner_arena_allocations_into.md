---
id: "VIRC-ISS-0203"
type: "ISSUE"
domain: "VIRC"
title: "Borrow and lifetime checker fails to reject storing inner arena allocations into outer owner or ref parameter fields"
status: "RESOLVED"
severity: "S1"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "semantic-borrow"
  - "arena"
  - "lifetime"
  - "diagnostics"
related:
  issues:
    - "VIR-ISS-0029"
  plans:
    - "VIRC-PLN-0178"
  reports:
    - "VIRC-RPT-0210"
supersedes: null
superseded_by: null
tags:
  - "memory-safety"
  - "borrow-checker"
  - "arena"
  - "dangling-pointer"
  - "vir-spc-0029"
---

# VIRC-ISS-0203 — Borrow and lifetime checker fails to reject storing inner arena allocations into outer owner or ref parameter fields

## 1. Summary

The Vir semantic borrow/lifetime checker (`compiler/src/semantic/sem_pass8_borrow.vri` and `compiler/src/semantic/borrow/**`) currently accepts programs that derive a **non-promotable raw `ptr`** (`alloc(...)` or `&local`) inside a lexical `arena: ... end` block and store it into a field of an outer-scoped owner — either directly (`outer.buf = alloc(n)`) or indirectly through a `ref` parameter (`grow(outer)`). Unlike typed owned values (`entity`, `string`, `array`, `dict`), raw `ptr` values cannot be auto-promoted by `MIR_MEM_PROMOTE`, so `MIR_MEM_RESET` silently turns `outer.buf` into a dangling pointer with zero compiler diagnostics.

## 2. Context

Governed by `VIR-ISS-0029` and DRAFT contract `VIR-SPC-0029` (Sub-Arena Lifetime Escape and Outer-Mutation Safety Contract). Surfaced directly during `vir.ui` implementation (`STLB-ISS-0079`), where `UiTree.nodeBuffer`, `UiTree.textPool`, `PaintList.buffer`, and `TextInputState.buffer` can call `alloc(newCap)` inside a `ref`-taking helper; invoking such helpers inside a per-frame `arena: ... end` block compiles silently today and will dangle as soon as capacity growth triggers.

## 3. Expected Behavior

- `sem_pass8_borrow.vri` tracks lexical `arena:` region depth $d$ for every local binding and **raw `ptr`** derived from built-in `alloc()` or `&local`.
- **Direct raw-`ptr` escape rejection:** Assigning an inner-arena raw `ptr` into a field or element of an outer-depth variable (`d_owner < d_alloc`) fails compilation with a dedicated `E5xxx` diagnostic naming the inner `arena:` scope and the outer target.
- **Inter-procedural `ref` raw-`ptr` escape rejection:** Functions that write a freshly allocated sub-arena raw `ptr` into a `ref` or `out` parameter are summarized as raw-`ptr` arena-mutating on that parameter; calling such a function inside an `arena:` block with an argument owned outside that `arena:` block fails compilation with the same `E5xxx` diagnostic.
- **Preserves auto-promotion & scalar mutations:** Typed owned values (`entity`, `string`, `array`, `dict`) continue to use `VIR-SPC-0005` auto-promotion (`MIR_MEM_PROMOTE`), and scalar-only `ref` mutations inside `arena:` continue to compile with zero diagnostics.

## 4. Actual Behavior

- Both direct (`outer.data = alloc(128) as ptr`) and `ref`-mediated (`grow(outer)` inside `arena: ... end`) sub-arena escapes compile cleanly with exit code 0 and produce binaries with dangling pointers after `MIR_MEM_RESET`.

## 5. Reproduction

Compile and check with `./bin/virc --check`:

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
        holder.data = alloc(128) as ptr  # Direct escape — should be rejected
        grow(holder)                      # Ref-mediated escape — should be rejected
    end
    out 0
end.
```

Expected: compile-time `E5xxx` diagnostic on both lines.
Actual: compiles with 0 errors and 0 warnings (`virc 2026.2.121`).

## 6. Evidence

- `CONFIRMED`: `stdlib/vir/ui/layout.vri` (`uiEnsureNodeSlot`, `uiTreeInternText`), `stdlib/vir/ui/paint.vri` (`paintEnsureSlot`), and `stdlib/vir/ui/widget.vri` (`textInputEnsureCapacity`) execute `ref`-parameter `alloc(newCap)` stores; calling `buildCalcUi(tree, ...)` inside `arena: ... end` in `examples/ui/vir_calculator.vri` compiled with 0 errors and 0 warnings on `virc 2026.2.121`.
- `CONFIRMED`: `compiler/src/semantic/sem_pass8_borrow.vri` has no region-depth taint tracking for `alloc()` pointers stored into outer owner fields or across `ref` parameters.

## 7. Scope

### Affected

- `compiler/src/semantic/borrow/context.vri`, `funcs.vri`, `walk_func.vri`, `compiler/src/semantic/sem_pass8_borrow.vri`
- Diagnostic catalog (`E5xxx` code + guidance message)
- `tests/memory_contract/` & `./run_tests.sh` Group 27 (positive scalar `ref` + negative direct & `ref`-mediated sub-arena escape fixtures)
- Audit any existing stdlib/example callers flagged by the new checker (such as `examples/ui/vir_calculator.vri` calling `buildCalcUi` inside `arena:`)

### Not affected / Unknown

- Direct value promotion (`out expr` or top-level owned variable escape handled by `MIR_MEM_PROMOTE` per `VIR-SPC-0005`).
- Scalar-only `ref` mutations inside `arena:`.

## 8. Impact

- **Severity S1 (Memory Safety):** Prevents silent use-after-reset / dangling-pointer bugs across all Vir applications and stdlib libraries using `arena: ... end` with `ref` parameters.

## 9. Preliminary Analysis

- `CONFIRMED`: Region-depth tracking in `sem_pass8_borrow.vri` can be implemented in two clean passes:
  1. Intra-procedural region depth stack (`arenaDepth`), tagging every `alloc()` expression (and pointers copied/cast from it) with `arenaDepth` and rejecting `FieldAssign` / `IndexAssign` where `targetDepth < valueDepth`.
  2. Function summary bitmask (`refParamReceivesArenaAlloc`) computed per function in pass 8 (or pre-scan), rejecting call sites inside `arena:` where `argOwnerDepth < currentArenaDepth`.
- This summary directly complements `VIRC-ISS-0202` (once `sem_pass8_borrow` knows which `ref` params actually store arena allocations vs scalar-only mutations, `arena_scan.vri` can use the exact same summary to keep loop auto sub-arenas enabled safely!).

## 10. Acceptance Criteria

- [ ] `VIR-SPC-0029` v1.1.0 contract is finalized/approved and enforced by `sem_pass8_borrow.vri`.
- [ ] Direct inner-`arena:` raw `ptr` (`alloc()` / `&local`), `ptr as int` cast-laundered pointers, tainted aggregates containing inner-arena `ptr`, and `out &local` escapes are rejected with a stable `E5xxx` diagnostic.
- [ ] Inter-procedural `ref`-parameter raw-`ptr` arena stores called inside an inner `arena:` on an outer owner are rejected with a stable `E5xxx` diagnostic.
- [ ] FFI-returned `ptr` (external lifetime), pure typed auto-promoted values, scalar-only `ref` mutations, and same-depth `arena:` allocations continue to pass cleanly with 0 false positives across the full test suite.
- [ ] Positive and negative regression tests are registered in `./run_tests.sh` Group 27 and pass, compiler version is bumped per `compiler/VERSIONING.md`, and `./paper registry --check` + `./paper validate` pass cleanly.

## 11. Related Papers

### Issues

- `VIR-ISS-0029` (normative language issue).
- Related synergy: `VIRC-ISS-0202` (scalar-safe `ref` analysis for loop auto sub-arenas).

### Plans

- None yet.

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial compiler issue opened to enforce `VIR-SPC-0029` sub-arena lifetime escape checking in `sem_pass8_borrow.vri` |
| 2026-12-22 | Scoped rejection strictly to non-promotable raw `ptr` (`alloc()` / `&local`) escapes, preserving `VIR-SPC-0005` auto-promotion for typed owned values |
| 2026-12-22 | Aligned acceptance criteria with `VIR-SPC-0029` v1.1.0 (tainted aggregates, `ptr as int` tainting, `out &local`, and FFI `ptr` exemption) |
| 2026-12-22 | Linked VIR-ISS-0029 |
| 2026-12-22 | Linked VIRC-PLN-0178 |
| 2026-12-22 | Linked VIRC-RPT-0210 |
