---
id: "VIRC-ISS-0202"
type: "ISSUE"
domain: "VIRC"
title: "Loop auto sub-arena disables on any ref parameter call and non-escaping small entities still allocate on bump arena"
status: "RESOLVED"
severity: "S2"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "arena-scan"
  - "escape-analysis"
  - "sroa"
  - "memory"
related:
  issues: []
  plans:
    - "VIRC-PLN-0177"
  reports:
    - "VIRC-RPT-0209"
supersedes: null
superseded_by: null
tags:
  - "memory"
  - "arena"
  - "loop-sub-arena"
  - "sroa"
  - "escape-analysis"
  - "vir-spc-0005"
---

# VIRC-ISS-0202 — Loop auto sub-arena disables on any ref parameter call and non-escaping small entities still allocate on bump arena

## 1. Summary

Long-running event loops (such as `when window.isOpen loop` in `examples/ui/vir_calculator.vri`) experience linear cumulative bump-arena RSS growth unless the developer manually wraps loop bodies in explicit `arena: ... end` blocks. Two verified compiler gaps cause this behavior:
1. **Per-function arena reset missing (`VIR-SPC-0017` §4.x lines 1122–1131):** The language specification specifies that every `func` has a function arena reset on `end.` (`arr dropped here (function arena reset)`), yet `compiler/src/lower/ast_to_mir/func.vri` currently emits zero `MIR_MEM_MARK` / `MIR_MEM_RESET` intrinsics — so temporary entities allocated inside callees (`hitTest`, `buildCalcUi`) leak into the caller's outer arena instead of being reclaimed on function return.
2. `should_enable_loop_auto_arena` conservatively disables implicit loop sub-arenas whenever the loop calls **any** function with a `RefParam` or `OutParam` (`arena_scan.vri:166`), even when that callee only mutates scalar fields (`int`/`float`/`bool`) and stores no arena pointers into the `ref` receiver.
3. Small non-escaping `entity` literals (`Point`, `Rect`, `Color`, `UiEvent`, `Modifiers`, `Size`) are still allocated on the runtime bump arena rather than placed in registers or stack slots via Layer-1 escape analysis / SROA as specified in `VIR-SPC-0005` §1–2.1.

## 2. Context

- `VIR-SPC-0005` (§1 Design Philosophy, lines 48–58) explicitly defines Vir's 5-layer memory model:
  - **Layer 1:** Compile-time escape analysis / SROA → registers or stack where eligible ("non-escaping entities are candidates for scalar/register/stack placement").
  - **Layer 2:** Region-based bump arenas → phase, request, or loop-iteration lifetime (`MIR_MEM_MARK` / `MIR_MEM_RESET`).
- In real-world Vir applications (desktop UI event loops, game loops, servers), almost every `when ... loop` calls helper functions taking `ref state` or `ref window` that only mutate scalar fields or write into pre-allocated buffers.

## 3. Expected Behavior

1. **Scalar-safe `ref` analysis for loop auto sub-arena:**
   - `scan_func_has_indirect_escape_depth` distinguishes between (a) a `ref`/`out` parameter that receives a newly allocated arena pointer/non-scalar store (true indirect escape → must disable auto-arena or promote) and (b) a `ref` parameter whose callee only reads or mutates scalar fields (`int`, `float`, `bool`, enum) or writes scalars into pre-existing buffers (no indirect escape → loop auto sub-arena remains enabled).
2. **Layer-1 Stack / Register Placement (SROA) for non-escaping small entities:**
   - Small non-escaping `entity` values (e.g., `Point`, `Rect`, `Color`, `Size`, `UiEvent`) that do not escape the enclosing function or loop iteration are lowered to registers or stack slots rather than advancing the runtime bump-arena cursor.
3. **Result:**
   - An event loop calling scalar-mutating `ref` helpers and constructing transient `entity` values runs with flat, bounded RSS (0 bytes/iteration bump-arena drift) without requiring manual `arena: ... end` workarounds.

## 4. Actual Behavior

- In `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri:166`:
  ```vir
  if cht == AstType.RefParam || cht == AstType.OutParam do out 1 end
  ```
  Any call to a function with a `ref` parameter (e.g., `requestRedraw(window)`, `pollEvent(window)`, `handleActionTag(state, ...)`) unconditionally forces `scan_loop_has_indirect_escape(body)` to return `1`, disabling `should_enable_loop_auto_arena(body)` for the entire `when ... loop`.
- Every `entity` literal created inside each 8ms iteration (`UiEvent`, `Modifiers`, `Point`, `Rect`, `Style`, `Color`) allocates on the outer `main()` bump arena and accumulates linearly until process exit unless manually wrapped in `arena: ... end`.

## 5. Reproduction

1. Write a `when` loop (e.g., `10000` iterations) that:
   - calls a helper `func touch(ref counter: Counter)` which only mutates a scalar field (`counter.ticks = counter.ticks + 1`), and
   - constructs non-escaping `entity` values (`Point(x: 1.0, y: 2.0)`, `Rect(...)`) without an explicit `arena: ... end` block.
2. Measure `native_read_i64(native_runtime_header(), 0)` (bump-arena cursor) before and after the loop.
3. Observe monotonic bump-arena growth proportional to iteration count because loop auto-arena was disabled by `RefParam` and the non-escaping entities allocated on the bump arena.

## 6. Evidence

- `CONFIRMED`: `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md:1122-1131` specifies per-function arena watermark reset on `end.`, whereas `grep -rn "MIR_MEM_MARK\|MIR_MEM_RESET" compiler/src/lower/ast_to_mir/` shows `func.vri` emits neither `MIR_MEM_MARK` nor `MIR_MEM_RESET`.
- `CONFIRMED`: `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri:158-176` returns `1` immediately on any `AstType.RefParam` or `AstType.OutParam` without inspecting whether any non-scalar/arena pointer is stored through that parameter.
- `CONFIRMED`: `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri:273-281` disables loop auto sub-arena whenever `scan_loop_has_indirect_escape(body) != 0`.
- `CONFIRMED`: `papers/VIR/specs/VIR-SPC-0005_memory_management.md:48-58` and `:74` specify Layer-1 escape analysis / SROA (register/stack placement for non-escaping entities) as the intended first layer cooperating with Layer-2 bump arenas.
- `OBSERVED`: `examples/ui/vir_calculator.vri` exhibited linear cumulative RSS growth while running `when window.isOpen loop` until manual `arena: ... end` blocks were added around `pollEvent` + `hitTest` and `buildCalcUi` + `renderWindowWithFont`.

## 7. Scope

### Affected

- `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri` (refine `scan_func_has_indirect_escape_depth` for scalar-only `ref` mutations)
- `compiler/src/lower/ast_to_mir/` & MIR/LIR SROA/stack-allocation passes (Layer-1 stack/register placement for non-escaping small entities)
- `tests/memory_contract/` & `./run_tests.sh` Group 27 (add regression tests proving bounded bump-arena cursor across `ref`-calling loops and non-escaping entity loops)

### Not affected / Unknown

- Explicit `arena: ... end` semantics and `MIR_MEM_PROMOTE` graph promotion (`VIR-SPC-0005` §2.3) — must remain sound; any `ref` parameter that *does* store an arena-allocated pointer/entity/string into an outer owner MUST still trigger promotion or suppress unsafe reset.
- `NOT_VERIFIED`: Exact soundness interactions between stack-allocated non-escaping entities and raw-pointer casts (`as ptr`) in existing stdlib/compiler code must be audited during PLAN design.

## 8. Impact

- **Ergonomics & Memory Safety:** Prevents unexpected linear RSS leaks in idiomatic Vir loops (`when`/`for`) that call `ref` helpers without forcing developers to manually sprinkle `arena: ... end` everywhere.
- **Performance:** Eliminates unnecessary bump-arena traffic and memory writes for short-lived value entities (`Point`, `Rect`, `Color`, `Size`, `UiEvent`) across UI, graphics, audio, and server workloads.

## 9. Preliminary Analysis

- `CONFIRMED`: Disabling loop auto-arena solely because a callee declares `ref x: T` is a conservative over-approximation; inspecting `FieldAssign` targets inside the callee already checks `is_arena_known_scalar_expr` (`arena_scan.vri:213-218`), so extending that check to `ref`-parameter field writes is well-aligned with existing infrastructure.
- `HYPOTHESIS`: Combining (1) scalar-only `ref` allowance in `arena_scan.vri` and (2) stack-slot lowering for non-escaping small fixed-size entities (with no `as ptr` escape) will eliminate the majority of accidental bump-arena growth in loops with minimal compile-time overhead.

## 10. Acceptance Criteria

- [x] A `when` loop calling a `ref`-parameter helper that mutates only scalar fields retains implicit loop sub-arena reclamation (bump-arena cursor remains flat across 10,000+ iterations without manual `arena: ... end`).
- [x] A `when` loop calling a `ref`-parameter helper that stores a newly allocated non-scalar/entity/string into an outer owner remains memory-safe (does not dangle or corrupt memory on reset).
- [x] Eligible small non-escaping `entity` literals (`Point`, `Rect`, `Color`, etc.) are placed on stack/registers (verified via IR/machine-code inspection or zero bump-arena cursor delta).
- [x] Positive and negative regression tests are registered in `./run_tests.sh` (Group 27 memory contract) and pass across `-O0`–`-O3`, with zero regressions in existing memory/stdlib suites.
- [x] Compiler version is bumped once per `compiler/VERSIONING.md` upon completion, and `./paper registry --check` + `./paper validate` pass cleanly.

## 11. Related Papers

### Issues

- Context: `STLB-ISS-0079` (`vir.ui` event loop observed linear RSS growth before manual `arena:` wrapping), `VIRC-ISS-0148` (memoization of `should_enable_loop_auto_arena` scanning).

### Plans

- None yet.

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial issue opened documenting conservative `RefParam` loop auto-arena suppression and Layer-1 non-escaping entity SROA gap |
| 2026-12-22 | Added confirmed `VIR-SPC-0017#L1122-L1131` spec-vs-compiler gap: `func.vri` does not yet emit per-function arena `MIR_MEM_MARK`/`MIR_MEM_RESET` |
| 2026-12-22 | Resolved via `VIRC-PLN-0177` and `VIRC-RPT-0209` (`virc 2026.2.122`, `READY_FOR_CLOSE`) |
| 2026-12-22 | Linked VIRC-PLN-0177 |
| 2026-12-22 | Linked VIRC-RPT-0209 |
