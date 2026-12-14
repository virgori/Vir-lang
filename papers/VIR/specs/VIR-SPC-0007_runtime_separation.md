---
id: "VIR-SPC-0007"
type: "SPEC"
domain: "VIR"
title: "Runtime Separation — Language / Compiler / Library"
status: "ACTIVE"
version: "1.2.0"
language: "en"
spec_class: "ARCHITECTURE"
created: "2026-08-27"
updated: "2026-12-03"
owners:
  - "VIR"
  - "VIRC"
  - "STLB"
components: []
aliases:
  - "docs/RUNTIME_SEPARATION.md"
related:
  issues:
    - "VIR-ISS-0012"
    - "VIR-ISS-0023"
    - "VIR-ISS-0024"
  plans:
    - "VIR-PLN-0016"
    - "VIR-PLN-0017"
  reports:
    - "VIR-RPT-0018"
supersedes: null
superseded_by: null
tags:
  - "migrated-from-docs"
---

# VIR-SPC-0007 — Runtime Separation — Language / Compiler / Library

*ACTIVE boundary specification. VIR-SPC-0017/0018 §1.2 and the focused ACTIVE
VIR-SPC-0028 contract govern source execution semantics. VIR-SPC-0008 remains
a detailed DRAFT; it cannot override ACTIVE specifications.*

Vir must remain replaceable at the execution layer without changing the language.
The scheduler separation below concerns execution of the compiled program,
not the compiler host's own compilation scheduling.

---

## 1. Hard boundary

The approved ownership matrix in VIR-SPC-0017/0018 §1.2 and the active
VIR-SPC-0028 capability contract govern async/task/port integration. Compiler
knowledge of suspension/frame/ownership primitives is required; knowledge of
one particular scheduling policy is not. Task handles/results have native
semantics while the scheduling unit and executor implementation belong to the
library. These distinctions qualify the shorthand used below.

| Layer | Responsibility | Must not own |
|-------|----------------|--------------|
| **Language** | Syntax, type system, ownership, lifetime, memory model | A single mandated scheduler or allocator policy |
| **Compiler (generated-program execution)** | Analysis, optimization, codegen; Arena / watermark / Static | A mandated application Worker, Scheduler, ArenaPool, mailbox or green-thread runtime |
| **Library** | Thread, async executor, scheduler, actor, work stealing, ArenaPool | Changing language semantics |

Goal: swap concurrency / allocator implementations **without** changing the language or the compiler core.

---

## 2. Principle: the compiler must not know a scheduler exists

Parallel language forms (e.g. `parallel for`, when present) lower only to IR or intrinsics:

```text
parallel_begin
parallel_chunk
parallel_end
```

They must **not** expand into a hard-coded Worker / Scheduler / ArenaPool tree inside the compiler.

Backends and libraries decide the mapping:

| Choice | `parallel_*` becomes |
|--------|----------------------|
| A | `pthread` |
| B | work-stealing |
| C | OpenMP |
| D | serial |

Interchangeable library targets for the same source:

```text
vir/thread/pthread     # Linux / POSIX
vir/thread/win32       # Windows
vir/thread/spin        # kernel / bare-metal
vir/thread/none        # embedded — serialize parallel regions
```

An import makes a provider available; it MUST NOT select or replace an executor
implicitly. Execution requires explicit provider binding, with inheritance
only from an already-bound task under VIR-SPC-0028. The provider paths above
are architectural examples, not a declaration of registered module APIs.

Future competing packages (`vir-thread-io_uring`, `vir-thread-fiber`, `vir-thread-seastar`, …) plug in the same way: new library, same language, same compiler.

---

### 2.1. Compiler-host workers and opt-in JIT

The compiler MAY schedule its own work on native threads while preserving the
mandatory AST → HIR → MIR → LIR chain, semantic dependency barriers and
deterministic artifacts/diagnostics. Its approved design uses immutable worker
snapshots/local caches, deterministic coordinator publication, private job
scratch, artifact-owned regions and budgeted work-stealing. An embedded JIT
compilation service shares that host budget with distinct queues/contexts;
program execution threads do not implicitly become compilation workers.

This host scheduling does not bind an application executor, make an import
select a runtime, require cross-process pools, or put compiler workers in every
generated binary. Application executor choice remains explicit and replaceable
under VIR-SPC-0028. JIT generation activation and OSR are opt-in capabilities
under VIR-SPC-0001/0002/0003 §8; their safepoint/metadata contract does not
mandate one application scheduling policy.

## 3. Arena vs ArenaPool

| Concept | Layer | Role |
|---------|-------|------|
| **Arena** | Language + compiler | Lifetime unit: bump allocate, scope / watermark reset |
| **ArenaPool** | Library | Reuse arenas across short tasks on a long-lived worker |

Recommended ownership when a parallel library is used:

```text
Worker
  └── owns ArenaPool
        └── lends Arena → Task
              └── Task End → Arena.reset() → return to pool
```

- **Task** = scheduling unit (library).
- **Arena** = memory lifetime unit (language/compiler).
- They are related but **not** identified with each other.

The compiler never assumes an ArenaPool exists. A serial program may use only the default / scoped Arena.

---

## 4. Zero-cost = unused means absent

Zero-cost is not only “not slow”. It also means:

> **If the program does not use it, it must not exist in the binary.**

Minimal program:

```vir
@entry
func main:
    print("Hello")
end.
```

Acceptable shape:

```text
_start → main → syscall
```

**Failure condition:** a minimal binary that still contains a thread scheduler, work-stealing runtime, async executor, or mailbox.

`async` / `await` / `task` may exist as **thin language semantics** (state machine, suspension points). Driving those points is library code linked only when included.

---

## 5. Why this is Vir’s identity

- The **language** does not prescribe one execution model.
- The **compiler** does not depend on one fixed runtime.
- **Libraries** compete: pthread, work-steal, fiber, io_uring, Seastar-style, …

If a better parallel runtime appears than Rayon, Tokio, or TBB, Vir adds a library — it does not revise the language, rewrite the compiler, or tax every hello-world binary.

This keeps “write close to the metal” compatible with opt-in high-level concurrency.

---

## 6. Spec cross-references

| Topic | Spec |
|-------|------|
| **Full Execution Model (normative draft)** | [`VIR_EXECUTION_MODEL.md`](VIR-SPC-0008_execution_model.md) |
| Short summary in language spec | `vir_language_spec_v2.0_*.md` §1.1 |
| Memory model (Arena / Static / Stack) | §4.5–4.6 |
| Async semantics vs library scheduler | §22.5 |
| Port (typed signals; not a mandatory runtime) | §23 |

## 99. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-11-20 | 1.1.0 | Linked approved VIR-ISS-0012 ownership boundary; separated native task semantics from library scheduling and removed import-order-based provider selection. |
| 2026-10-02 | 1.0.0 | Migrated from `docs/RUNTIME_SEPARATION.md` and assigned stable ID `VIR-SPC-0007` |
| 2026-12-03 | 1.2.0 | VIR-ISS-0023/0024/0025: distinguished compiler-host workers and opt-in JIT from application executors and absence cost; clarified that DRAFT SPC-0008 cannot override ACTIVE contracts. |
