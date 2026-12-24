---
id: "VIRC-ISS-0205"
type: "ISSUE"
domain: "VIRC"
title: "Implement Saga §13.7 runtime try(timeout: T>0) & emit and resolve conflicts with async/task/port"
status: "OPEN"
severity: "S2"
priority: "P2"
created: "2026-12-24"
updated: "2026-12-24"
owners:
  - "compiler"
components:
  - "compiler/src/lower/ast_to_mir"
  - "compiler/src/lower/lir_lower"
  - "compiler/src/lower/lir_codegen"
  - "runtime-async"
related:
  issues:
    - "VIR-ISS-0003"
    - "VIRC-ISS-0133"
    - "VIRC-ISS-0206"
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "saga"
  - "timeout"
  - "emit"
  - "async"
  - "task"
  - "port"
  - "isolate"
---

# VIRC-ISS-0205 — Implement Saga §13.7 runtime try(timeout: T>0) & emit and resolve conflicts with async/task/port

## 1. Summary

While core Saga control-transfer semantics (`try: ... revert ... end`, `retry`, `rethrow`, `erx`, `W302`, `W4010`, `try(isolate:)` in synchronous functions, `saga_migrate`, and LSP completion) are implemented and closed under `VIR-ISS-0003` / `VIRC-ISS-0133`, two §13.7 constructs remain backend no-ops (`try(timeout: T > 0)` and `emit`), and auditing Saga lowering against `async` / `task` / `port` (`coro.vri` + `async_arena.vri`) uncovered concrete state and deadline conflicts across suspension points.

## 2. Context

Governed by `VIR-SPC-0030` (*Async task port and Saga control flow cooperation policy contract*, `ACTIVE` v1.0.0) alongside `VIR-SPC-0017` §13.7, `VIR-SPC-0028` v1.2.0, `VIR-SPC-0005` v1.2.0, `VIR-SPC-0029` v1.1.0, and `VIRC-SPC-0010` v1.0.0:
- `try(timeout: T): ... revert ... end` must abort after duration `T` and enter local `revert` with `erx = 2` without global locks, OS signals, or background timer threads.
- `try(isolate: [x, y]): ...` is restricted to `Copy` bindings (compile-time fail-closed rejection for `Move` and `ptr`-tainted bindings per `VIR-SPC-0030` §2.2.1) and must snapshot listed variables on `try` entry into dedicated frame slots so `retry` restores them across suspension points.
- Explicit `arena: ... end` blocks must not contain suspension points (`VIR-SPC-0030` §2.1.2) so multi-threaded work-stealing never corrupts per-worker thread-local bump arenas.
- `emit EVENT(...)` must dispatch structured events/logs via a lock-free fast-path runtime hook rather than being silently dropped.

## 3. Expected Behavior

1. **`try(timeout: T > 0)`:**
   - Enforces actual deadline expiration in both synchronous functions (monotonic clock checks at loop backedges / call boundaries) and `async` functions (integrating with `coro_emit_now_ns` and executor wakeups), entering local `revert` with `erx = 2` on expiration.
2. **No `CORO_OFF_DEADLINE` collision with `select(timeout:)` / `recv(port, timeout:)`:**
   - Nested `try(timeout:)`, `select(timeout:)`, and `recv(port, timeout:)` must maintain independent deadlines (e.g., per-try coroutine frame temp slot + setting `CORO_OFF_DEADLINE = min(active_deadlines)` before suspending, restoring the outer deadline on exit instead of unconditionally zeroing `CORO_OFF_DEADLINE`).
3. **Suspension-safe `try(isolate: [x])` in `async` functions:**
   - Pre-`try` snapshot values (`target_vreg`) must be stored in dedicated coroutine frame temp slots (`coro_alloc_temp_slot()`) so `await` / `port send`/`recv` / `select` suspensions inside `try(isolate:)` do not lose or overwrite the snapshot before `retry`.
4. **Enforce `VIR-SPC-0030` §2.4–§2.5 `task` / `cancel` vs local `revert` contract:**
   - External cooperative cancellation (`CORO_FLAG_CANCEL`, `erx = 99`) is terminal non-retryable teardown: it bypasses `retry`-capable local `revert` blocks and runs `ensure` cleanup once.
   - When `try(timeout:)` expires while directly `await`-ing a `CHILD_FRAME` (`frame[+80]`), set `CORO_FLAG_CANCEL` on `CHILD_FRAME`, atomically detach `WAITER_FRAME`, and enter local `revert` with `erx = 2`. Independently spawned `task` handles (`let h = task ...`) are not implicitly cancelled unless cancelled in `revert`/`ensure`.
5. **Enforce `VIR-SPC-0030` §2.1–§2.2 & §2.7 memory/compile-speed invariants:**
   - Reject `Move` / `ptr`-tainted bindings in `try(isolate: [...])`, reject suspension points inside `arena: ... end`, enforce borrow barriers across suspension/`retry`, and replace fixed `CORO_TEMP_SLOTS = 16` with exact $O(N)$ single-pass slot sizing.
6. **`emit` runtime dispatch (`VIR-SPC-0030` §2.6):**
   - Lower `MIR_INTR_EMIT` to a lock-free fast-path runtime event/log hook instead of a no-op marker.

## 4. Actual Behavior

1. **`try(timeout: T > 0)` is a no-op:**
   - `compiler/src/lower/ast_to_mir/stmt_control/async_arena.vri:331-339` only handles `timeout <= 0` (`timeout_immediate = true`, jumping immediately to `revert` with `erx = 2`). For `T > 0`, it emits `MIR_INTR_TIMEOUT`, which is discarded as a no-op in `compiler/src/lower/lir_lower.vri:490`, `compiler/src/lower/lir_codegen/types.vri:1140`, and `compiler/src/lower/lir_codegen_x86/types.vri:102`.
   - `tests/vri/test_try_timeout.vri` has `# EXPECT: 0` (loop finishes normally without timing out).
2. **`CORO_OFF_DEADLINE` (+104) is a single unstacked slot:**
   - Both `lower_stmt_select` (`async_arena.vri:147, 244, 287`) and `coro_emit_port_recv` (`coro.vri:1141, 1189, 1204, 1224`) overwrite and zero `CORO_OFF_DEADLINE`. Adding `try(timeout:)` directly to `CORO_OFF_DEADLINE` would conflict with inner `select(timeout:)` / `recv(port, timeout:)` and nested `try(timeout:)`.
3. **`try(isolate: [x])` loses snapshot across `async` suspension points:**
   - `lower_stmt_try` (`async_arena.vri:350-420`) keeps the snapshot in an unbound MIR vreg (`target_vreg`) and rebinds `iso_name` to `work_vreg`. `coro_spill_all_locals` (`coro.vri:319-333`) only spills variables present in `g_coro_slot_names` via `get_var_vreg(cur_b, nm)`. Thus any `await`, `send`, `recv`, or `select` inside `try(isolate:)` spills `work_vreg` into `x`'s sole coroutine slot and never spills `target_vreg`, breaking `isolate` restoration on `retry`.
4. **Cancellation bypasses local `try ... revert`:**
   - `coro_emit_cancel_check` (`coro.vri:408-416`) jumps directly to `g_coro_cancel_block` (which only runs function-level `ensure` in `func.vri:576-588`), bypassing any active local `try ... revert` compensation block.
5. **`emit` is a no-op:**
   - `MIR_INTR_EMIT` is silently dropped in `lir_lower.vri:490` and `lir_codegen/types.vri:1140`.

## 5. Reproduction

1. **Timeout no-op:** Compile and run `tests/vri/test_try_timeout.vri` — `try(timeout: 1)` never fires (`outcome = 0` instead of `erx = 2`).
2. **`isolate` + `await` corruption:** Inside an `async func`, place `var x = 10`, enter `try(isolate: [x]): x = 99; await pass; throw 1 revert retry end` — `coro_spill_all_locals` overwrites `x`'s slot with `99` and `target_vreg` is not spilled across the `await` resume block.
3. **`emit` no-op:** Any `emit LOG_INFO("hello")` compiles without emitting runtime output or calling a logger hook.

## 6. Evidence

- `CONFIRMED`: `compiler/src/lower/ast_to_mir/stmt_control/async_arena.vri:329-339`, `:410-465`
- `CONFIRMED`: `compiler/src/lower/ast_to_mir/coro.vri:41`, `:319-345`, `:408-416`, `:1138-1230`
- `CONFIRMED`: `compiler/src/lower/ast_to_mir/func.vri:576-588`
- `CONFIRMED`: `compiler/src/lower/lir_lower.vri:490`, `compiler/src/lower/lir_codegen/types.vri:1140`, `compiler/src/lower/lir_codegen_x86/types.vri:102`
- `CONFIRMED`: `tests/vri/test_try_timeout.vri` (`# EXPECT: 0`)

## 7. Scope

- `compiler/src/lower/ast_to_mir/stmt_control/async_arena.vri` (`lower_stmt_try`, `lower_stmt_select`, `lower_stmt_emit`)
- `compiler/src/lower/ast_to_mir/coro.vri` (`CORO_OFF_DEADLINE` stacking/min, `coro_emit_port_recv`, `coro_emit_await_frame`, `coro_emit_cancel_check`)
- `compiler/src/lower/lir_lower.vri`, `compiler/src/lower/lir_codegen/`, `compiler/src/lower/lir_to_mc/` (`MIR_INTR_TIMEOUT`, `MIR_INTR_EMIT`)
- Regression tests covering sync & async `try(timeout: T > 0)`, `try(isolate:)` across `await`/`port`/`select`, nested `try(timeout:)` + `select(timeout:)` + `recv(port, timeout:)`, `cancel` inside `try`, and `emit`.

## 8. Impact

Prevents silent timeout bypass, silent `isolate` state corruption across `async` suspension points, `CORO_OFF_DEADLINE` clobbering between `try`/`select`/`port`, and unimplemented `emit` statements, bringing Saga §13.7 to full runtime parity with the language specification.

## 9. Preliminary Analysis

- `CORO_OFF_DEADLINE` can be kept as a single executor-facing field (`+104`) representing the **earliest** active deadline, while individual `try(timeout:)` scopes store their own deadline in a `coro_alloc_temp_slot()` and recompute `min(outer_deadline, inner_deadline)` on entry/exit.
- `try(isolate: [x])` inside `g_coro_active == 1` can allocate a dedicated `coro_alloc_temp_slot()` per isolated variable to hold the pre-`try` snapshot, loading it at `try_entry` so it survives arbitrary `await` / `port` / `select` suspensions.
- Sync `try(timeout: T > 0)` can record an entry timestamp via monotonic clock and insert deadline checks at loop backedges / call return sites within the `try` body.
- `cancel` vs local `revert` needs an explicit decision (either `cancel` unwinds active local `revert` frames with `erx = 99` before `ensure`, or spec §13.7/§20 explicitly specifies that cancellation skips `revert` and only runs `ensure`).

## 10. Acceptance Criteria

- [ ] `try(timeout: T > 0)` fires on real elapsed duration and enters local `revert` with `erx = 2` in both sync and `async` functions (`VIR-SPC-0030` §2.3).
- [ ] `try(timeout:)` nested with `select(timeout:)` and `recv(port, timeout:)` preserves outer deadlines via `minDeadline` slot stacking without clobbering `CORO_OFF_DEADLINE` (`VIR-SPC-0030` §2.3–§2.4).
- [ ] `try(isolate: [x])` rejects `Move`/`ptr`-tainted types at compile time and preserves `Copy` snapshots across `await`, `port send`/`recv`, and `select` before `retry` (`VIR-SPC-0030` §2.2).
- [ ] Suspension points inside `arena: ... end` and borrows live across suspension/`retry` are rejected at compile time (`VIR-SPC-0030` §2.1.2, §2.2.3, §2.8).
- [ ] Direct `await` child cancellation/waiter-detachment on `try(timeout:)`, single-outcome `port` commit under timeout race, and dynamic $O(N)$ coroutine temp-slot sizing (> 32 slots, removing fixed `CORO_TEMP_SLOTS = 16` ceiling) pass multi-threaded tests (`VIR-SPC-0030` §2.4, §2.5, §2.7, §2.9).
- [ ] `emit` dispatches through a lock-free fast-path runtime handler (`VIR-SPC-0030` §2.6).
- [ ] Full `vir-test` and async/port/saga regression suites pass across `-O0`..`-O3` with 0 regressions.

## 11. Related Papers

- Specs: `VIR-SPC-0030`
- Issues: `VIR-ISS-0003`, `VIRC-ISS-0133`

## 12. Revision History

- 2026-12-24: Opened after auditing §13.7 Saga runtime completeness and conflicts with `async` / `task` / `port` / `select`.
- 2026-12-24: Aligned expected behavior and acceptance criteria with `VIR-SPC-0030` v1.0.0.
