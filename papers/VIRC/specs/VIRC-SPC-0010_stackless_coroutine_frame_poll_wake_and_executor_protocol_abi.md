---
id: "VIRC-SPC-0010"
type: "SPEC"
domain: "VIRC"
title: "Stackless coroutine frame poll wake and executor protocol ABI"
status: "ACTIVE"
version: "1.0.0"
language: "en"
spec_class: "SPECIFICATION"
aliases: []
created: "2026-12-08"
updated: "2026-12-08"
owners:
  - "compiler"
  - "runtime"
  - "stdlib"
components:
  - "async"
  - "coroutine-abi"
  - "executor-protocol"
  - "port"
  - "worker-executor"
related:
  issues:
    - "VIRC-ISS-0105"
  plans:
    - "VIRC-PLN-0092"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "async"
  - "coroutine-abi"
  - "executor"
  - "port"
  - "runtime-separation"
---

# VIRC-SPC-0010 — Stackless coroutine frame poll wake and executor protocol ABI

## 1. Purpose

This specification defines the concrete compiler–library ABI for Vir stackless coroutines (`async func`), task frames, poll/resume/wake transitions, replaceable library executors, typed MPSC ports, and lifecycle cleanup. It completes Phase 0 of `VIRC-PLN-0092` and refines the semantics and capability boundaries established in `VIR-SPC-0028` (ACTIVE v1.2.0), `VIR-SPC-0018` §22–23, and `VIR-SPC-0007`.

The compiler owns state-machine lowering, frame slot layout, borrow/ownership barriers, and ABI calls through the frame's bound executor vtable. Libraries own ready queues, scheduling policy, timers, multi-threaded worker pools, actor mailboxes, and port buffers. Non-async binaries MUST link zero executor, queue, mailbox, or worker symbols.

## 2. Specification

### 2.1 Compilation Model for `async func`

Every `async func f(p0, ..., pk) -> R` is compiled into two native symbols:

1. **Frame Constructor (`f(p0, ..., pk) -> int`)**:
   - Heap-allocates a task-owned `CoroFrame` of size `128 + slotCount * 8` bytes via `alloc`, independent of any caller stack frame or temporary scratch arena.
   - Initializes the 128-byte canonical header, stores `&__vir_poll_<f>` in `POLL_FN`, initializes `STATE = 0`, `STATUS = CORO_READY (0)`, `FLAGS = 0`, `GENERATION = nextGen`, `SLOT_COUNT = slotCount`, and spills all parameters `p0..pk` into frame slots `0..k`.
   - Returns the `CoroFrame` pointer as the task handle / unscheduled coroutine object. Direct calls do NOT synchronously execute the coroutine body.
2. **State-Machine Poll Function (`__vir_poll_<f>(frame: int, waker: int) -> int`)**:
   - Dispatches on `frame[+16]` (`STATE`):
     - `STATE == 0`: executes initial entry up to the first suspension or completion.
     - `STATE == 1..N`: reloads live locals from `frame[+128 + slot * 8]` and resumes immediately after suspension point `STATE`.
     - `STATE == -1`: terminal; returns immediately without re-executing body or cleanup.
   - At every suspension point (`await`, `await pass`, `recv`, `select`, bounded `send`):
     - Checks cooperative cancellation (`(frame[+32] & FLAG_CANCEL_REQUESTED) != 0`). If set, transitions to cleanup (`ensure` runs once), marks `STATE = -1`, `STATUS = CORO_CANCELLED`, `ERROR_CODE = 99`, and returns `POLL_CANCELLED (3)`.
     - Saves all locals live across the suspension into their dedicated frame slots, advances `frame[+16]` to the resume state ID, registers any required wake/waiter condition, and returns `POLL_PENDING (0)`.
   - On normal completion (`out val`): runs `ensure` once (if not already run), stores `val` in `frame[+40]`, sets `STATE = -1`, `STATUS = CORO_COMPLETED (3)`, wakes any waiters, and returns `POLL_READY (1)`.
   - On error (`throw code` or propagated child failure): runs `revert` (if present) and `ensure` once, stores `code` in `frame[+48]`, sets `STATE = -1`, `STATUS = CORO_FAILED (4)`, wakes any waiters, and returns `POLL_FAILED (2)`.

### 2.2 Canonical `CoroFrame` Header Layout (128 Bytes, 8-Byte Aligned)

| Offset | Field | Meaning |
|---:|---|---|
| `+0` | `ABI_MAGIC` | `0x564952434F524F01` (`VIRCORO\x01`, ABI v1) |
| `+8` | `POLL_FN` | Function pointer to `__vir_poll_<f>(frame, waker) -> int` |
| `+16` | `STATE` | State discriminant (`0` = start, `1..N` = resume, `-1` = terminal) |
| `+24` | `STATUS` | Atomic lifecycle state: `0=READY`, `1=RUNNING`, `2=SUSPENDED`, `3=COMPLETED`, `4=FAILED`, `5=CANCELLED` |
| `+32` | `FLAGS` | Bitmask: `1=CANCEL_REQUESTED`, `2=IS_QUIET`, `4=CLEANUP_DONE`, `8=RESULT_TAKEN`, `16=REPOLL_REQUESTED`, `32=FRAME_DETACHED` |
| `+40` | `RESULT` | Completed return value (Copy value or owned Move graph pointer) |
| `+48` | `ERROR_CODE` | Terminal error code (`0=none`, `2=timeout`, `99=cancelled`, `100=port_closed`, user code) |
| `+56` | `EXECUTOR` | Pointer to bound `ExecutorVTable` (`0` = unbound) |
| `+64` | `EXECUTOR_ID` | Unique monotonic instance ID of the bound executor |
| `+72` | `GENERATION` | Monotonic frame generation token (incremented on terminal/reclaim to reject stale wakes) |
| `+80` | `CHILD_FRAME` | Currently awaited child `CoroFrame` pointer (`0` when idle) |
| `+88` | `WAITER_FRAME` | Waiting parent/observer `CoroFrame` pointer (`0` when none) |
| `+96` | `WAIT_CTX` | Active port/select/timer registration pointer for clean deregistration |
| `+104` | `DEADLINE_NS` | Monotonic clock deadline in nanoseconds (`0` = none) |
| `+112` | `SLOT_COUNT` | Number of 8-byte spilled local slots following the header |
| `+120` | `OWNER_PIN` | Worker thread pin / affinity metadata (`0` = unpinned) |
| `+128+8k` | `SLOT[k]` | Spilled parameters and live-across-suspension local variables |

### 2.3 Poll Return Codes and Exclusive Poll Protocol

| Constant | Value | Meaning |
|---|---:|---|
| `POLL_PENDING` | `0` | Coroutine suspended; control returned to executor |
| `POLL_READY` | `1` | Coroutine completed; value stored at `frame[+40]` |
| `POLL_FAILED` | `2` | Coroutine failed; error code stored at `frame[+48]` |
| `POLL_CANCELLED` | `3` | Coroutine cancelled; cleanup completed once |

**Exclusive Poll & Lost-Wakeup Invariant:**
1. Before invoking `POLL_FN(frame, waker)`, an executor MUST atomically transition `frame[+24]` from `CORO_READY (0)` to `CORO_RUNNING (1)` via `atomic_cas`. If CAS fails, the executor MUST NOT poll `frame`.
2. Any concurrent `wake(frame, generation)` checks `frame[+72] == generation`:
   - If mismatch or terminal (`STATUS >= 3`), the wake is a safe no-op (stale wake token rejected).
   - If `STATUS == CORO_SUSPENDED (2)`, CAS `2 -> 0` and enqueue `frame` onto the executor's ready queue.
   - If `STATUS == CORO_RUNNING (1)`, atomically set `FLAG_REPOLL_REQUESTED (16)` on `frame[+32]`.
3. After `POLL_FN` returns `POLL_PENDING (0)`:
   - The executor checks and clears `FLAG_REPOLL_REQUESTED`. If it was set during the poll (or `CANCEL_REQUESTED` arrived), transition `STATUS` back to `CORO_READY (0)` and immediately re-enqueue `frame`.
   - Otherwise transition `STATUS` from `CORO_RUNNING (1)` to `CORO_SUSPENDED (2)`.

### 2.4 Replaceable Executor VTable ABI (`ExecutorHeader`, 96 Bytes)

Every compatible library executor begins with a 96-byte `ExecutorHeader`:

| Offset | Field | Signature / Meaning |
|---:|---|---|
| `+0` | `ABI_MAGIC` | `0x5649524558454301` (`VIREXEC\x01`, ABI v1) |
| `+8` | `EXEC_ID` | Unique non-zero monotonic instance ID |
| `+16` | `CAPS` | Capability bitmask: `1=SERIAL`, `2=MULTI_THREAD`, `4=TIMERS`, `8=CROSS_EXEC_WAKE` |
| `+24` | `SPAWN_FN` | `func(exec: int, frame: int, is_quiet: int) -> int` |
| `+32` | `WAKE_FN` | `func(exec: int, frame: int, generation: int) -> int` |
| `+40` | `WAIT_FN` | `func(exec: int, frame: int) -> int` |
| `+48` | `CANCEL_FN` | `func(exec: int, frame: int) -> int` |
| `+56` | `STEP_FN` | `func(exec: int) -> int` (deterministic single-step test hook) |
| `+64` | `NOW_NS_FN` | `func(exec: int) -> int` (monotonic clock in ns) |
| `+72` | `SHUTDOWN_FN` | `func(exec: int) -> int` (drain quiet tasks, notify error observer, join workers) |
| `+80` | `QUIET_ERR_FN` | `func(exec: int, frame: int, err_code: int) -> int` |
| `+88` | `RESERVED` | Provider-specific state pointer or flags |

### 2.5 D5 Lifecycle, Ownership & Policy Decision Ledger

This section resolves every design decision listed in `VIRC-PLN-0092` §6 (D5) and `VIR-SPC-0028` §2.9:

1. **Frame & Handle Ownership / Move Result Consumption**:
   - Each `task` handle has a single consuming owner for `wait` / `select` result extraction. `FLAG_RESULT_TAKEN (8)` is atomically set on extraction; attempting to consume a Move result twice fails deterministically.
   - Dropping a non-awaited handle without calling `cancel` does NOT implicitly cancel the running task (cooperative policy per `VIR-SPC-0028` §2.9).
2. **Explicit Executor Binding & Inheritance**:
   - Synchronous functions MUST bind roots explicitly through an executor instance (`runOnExecutor`, `spawnOnExecutor`, `waitOnExecutor`, `spawnQuietOnExecutor`). Bare `task`/`quiet` in synchronous code without an explicit executor is rejected at compile time with `E3162`.
   - Inside an `async func`, `task`, `quiet`, `await`, `select`, `recv`, and bounded `send` inherit `frame[+56]` (`EXECUTOR`).
   - Multiple compatible executors MAY coexist in one process; import order MUST NOT affect which executor any task binds to.
   - Cross-executor `wait`/`join` between two executors whose `EXEC_ID`s differ is explicitly rejected with `EXEC_ERR_CROSS_EXECUTOR (-4)` unless an explicit adapter/cross-wake capability (`CAP_CROSS_EXEC_WAKE`) is requested and verified.
3. **`quiet` Shutdown Drain & Error Observation**:
   - `quiet` tasks set `FLAG_IS_QUIET (2)` and `FLAG_FRAME_DETACHED (32)`.
   - Errors from a `quiet` task do NOT propagate to the parent task; `ensure`/`revert` cleanup runs exactly once, and the terminal error code is delivered to the bound executor's `QUIET_ERR_FN` observer (if registered) or recorded in the executor's quiet-error counter.
   - `shutdownExecutor(exec)` stops accepting new spawns, drains active `quiet` tasks to completion (or cancels and drains them if a shutdown deadline expires), runs all pending cleanups once, joins any OS workers, and releases resources.
4. **Typed MPSC `Port` & `trySend` Contract**:
   - Public API uses canonical camelCase (`createPort`, `trySend`, `send`, `recv`, `closePort`, `portLen`, `portIsClosed`, `freePort`). Legacy snake_case compatibility (`port_new`, `port_send`, `port_recv`, `port_try_recv`, `port_count`, `port_close`, `port_free`) is preserved for existing `PORTCOMPAT` consumers without re-exporting internal runtime hooks as new protocol API.
   - `trySend(port, value)` is non-blocking and valid in synchronous and async code; it returns a structured `SendOutcome` (`SEND_OK = 0`, `SEND_FULL = 1`, `SEND_CLOSED = 2`, `SEND_ERR_ALLOC = 3`) along with the unconsumed payload on `Full`/`Closed` so Move ownership is never lost or silently dropped.
   - Bounded `send` in `async func` suspends the calling task cooperatively when full (never blocks the OS thread) and resumes when capacity frees, `close` occurs, or cancellation/timeout triggers.
   - Unbounded ports (`capacity == 0`) grow dynamically beyond 64/1024 elements without an artificial hard ceiling.
   - `select` registers waiters across all arms, commits at most one winning arm, deregisters all losing arms cleanly, and NEVER consumes a message from a losing port or implicitly cancels losing tasks.
5. **Borrow Barrier Coverage**:
   - Pass 8 borrow analysis forbids live borrows across ALL suspension points: `await`, `await pass`, `recv`, `select`, and bounded `send` (`E5011`).
6. **Target Qualification & Fail-Closed Rejection**:
   - `macos-arm64` is execution-qualified for serial and multi-threaded worker executors (`virc 2026.2.54`).
   - Targets without native coroutine/indirect-call qualification (`wasm32`, `linux-riscv64`) MUST fail closed at compile time with `E3164` rather than silently lowering `async func` to synchronous execution.

## 3. Compatibility

- Preserves all active §22–23 syntax (`async func`, `await`, `await pass`, `task`, `wait`, `cancel`, `quiet`, `select`, `timeout`, `port`, `send`, `recv`, `ensure`, `revert`).
- Preserves zero-cost absence (`VIR-SPC-0007`): programs without async/port constructs emit zero coroutine or executor symbols.
- Preserves existing `PORTCOMPAT-001..004` and `WORKER-001..005` contracts without breaking regressions.

## 4. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-12-08 | 1.0.0 | Initial ACTIVE Phase 0 ABI specification resolving VIRC-PLN-0092 D5, CoroFrame/ExecutorVTable layouts, exclusive-poll wake protocol, typed MPSC port & trySend contract, and target qualification policy. |
