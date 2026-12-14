---
id: "VIR-SPC-0017"
type: "SPEC"
domain: "VIR"
title: "Vir Language Specification v3.11.0"
status: "ACTIVE"
version: "3.11.0"
language: "en"
spec_class: "SPECIFICATION"
created: "2026-05-12"
updated: "2026-12-13"
owners:
  - "VIR"
components: []
aliases:
  - "docs/vir_language_spec_v2.0_en.md"
related:
  issues:
    - "VIR-ISS-0012"
    - "VIR-ISS-0015"
    - "VIR-ISS-0016"
    - "VIR-ISS-0021"
    - "VIR-ISS-0022"
    - "VIR-ISS-0003"
    - "VIR-ISS-0004"
    - "VIR-ISS-0005"
    - "VIR-ISS-0006"
    - "VIR-ISS-0007"
    - "VIR-ISS-0008"
    - "VIR-ISS-0014"
    - "VIR-ISS-0017"
    - "VIR-ISS-0018"
    - "VIR-ISS-0019"
    - "VIR-ISS-0020"
    - "VIRC-ISS-0046"
    - "VIRC-ISS-0065"
    - "VIR-ISS-0023"
    - "VIR-ISS-0024"
    - "VIR-ISS-0025"
    - "VIR-ISS-0027"
  plans:
    - "VIR-PLN-0016"
    - "VIR-PLN-0001"
    - "VIR-PLN-0003"
    - "VIR-PLN-0005"
    - "VIR-PLN-0017"
    - "VIR-PLN-0018"
  reports:
    - "VIR-RPT-0001"
    - "VIR-RPT-0003"
    - "VIR-RPT-0005"
    - "VIR-RPT-0018"
supersedes: null
superseded_by: null
tags:
  - "migrated-from-docs"
---

# VIR-SPC-0017 — Vir Language Specification v3.11.0

*Version: 3.11.0 | Date: December 13, 2026 | Status: Living Document*
*Supersedes: v1.2 (March 2026)*

---

## Table of Contents

1. [Overview](#1-overview) — includes [§1.0 Separator](#10-separator----or-newline), [§1.1 Block openers](#11-block-openers--do--loop--), [§1.2 Language / Compiler / Library Separation](#12-language--compiler--library-separation) (includes [compiler IR pipeline](#compiler-ir-pipeline-hir--mir--lir))
2. [Comments](#2-comments)
3. [Module System](#3-module-system)
4. [Types](#4-types)
5. [Variables & Constants](#5-variables--constants)
6. [Functions](#6-functions)
7. [Entity & Packed Entity](#7-entity--packed-entity)
8. [Enum](#8-enum)
9. [Control Flow](#9-control-flow)
10. [Operators](#10-operators)
11. [UFCS — Uniform Function Call Syntax](#11-ufcs--uniform-function-call-syntax)
12. [String Interpolation](#12-string-interpolation)
13. [Error Handling — throw / ensure / revert](#13-error-handling--throw--ensure--revert)
14. [Parameter Blocks — in / ref / out](#14-parameter-blocks--in--ref--out)
15. [FFI — @bind](#15-ffi--bind)
16. [Register & Mold — Bit-level Structs](#16-register--mold--bit-level-structs)
17. [Compile-time Execution — precomp](#17-compile-time-execution--precomp)
18. [Entry Point — @entry](#18-entry-point--entry)
19. [Arrays](#19-arrays)
20. [Dict & Map](#20-dict--map)
21. [Case Expression](#21-case-expression)
22. [Async / Task](#22-async--task)
23. [Port — Inter-worker Signal Coordination](#23-port--inter-worker-signal-coordination)
24. [GPU, SIMD & Atomic Primitives](#24-gpu-simd--atomic-primitives)
25. [UI / Reactive](#25-ui--reactive)
26. [AI / Machine Learning](#26-ai--machine-learning)
27. [System Intrinsics](#27-system-intrinsics)
28. [Single Canonical Syntax](#28-single-canonical-syntax)
29. [Keyword Reference](#29-keyword-reference)
30. [Operator Precedence Table](#30-operator-precedence-table)
31. [Changes from v1.2](#31-changes-from-v12)

---

## 1. Overview

Vir is a compiled, structured, block-scoped systems programming language. It compiles to native ARM64 (Mach-O), x86-64 (ELF), and WebAssembly — with zero external dependencies (no libc, no linker).

**Core principles:**
- **Block closers — single rule:**
  - **Top-level definitions / declarations** (`func`, `async func`, `entity`, `enum`, `register`, `mold`, `@bind` stubs, …) → close with **`end.`**
  - **Nested member, control-flow, and statement blocks** (entity `method`, `if` / `eif` / `else`, `when`, `for`, `loop`, `case`, `try`, `arena`, `map`, `select`, `isolate`, …) → close with **`end`**
- **Separator — one concept** (see §1.0): every list (statements, declaration groups, named-args, `case` arms, …) is separated by **`;` or newline (`NEWLINE`)**. Multiple items on the **same line** require `;`
- **Block openers — two principles** (see §1.1): (1) only an independent block gets an opener; continuations (`else`, `ensure`, `revert`, …) take no `:` — (2) expression before the body → `do`/`loop`; otherwise → `:`
- Colon `:` is also used for type annotation and key-value mapping (dict, case, map)
- `out` has **one** meaning: send a result outward (replaces `return`); destinations differ by context — see §6.1
- `eif` replaces `elif`, `skip` replaces `continue`
- `when ... loop` replaces `while`

```vir
func main:
    var name = "Vir"
    print("Hello from $name!")
end.
```

### 1.0 Separator — `;` or newline

Vir does **not** give `;` many unrelated roles. There is **one** separator concept for every list form.

Canonical text: `VIR-SPC-0018` §1.0.

```ebnf
separator := ";" | NEWLINE
list      := item (separator item)*
```

**Rules:**
1. A separator is `;` **or** a newline.
2. Multiple items on the **same line** → `;` is required between them.
3. End of a list/group is determined by the owning construct's grammar, never
   by indentation or a “missing `;`”. Declaration-group boundaries and
   symbol-directed candidates are defined in §5.1.1.
4. **A trailing `;` before a newline is still accepted** (redundant but valid). Multi-line `var` with `;` on each line is fine — not required, not an error:

```vir
var
    x: int;
    y: int;
    z: int
```

equivalent without `;`:

```vir
var
    x: int
    y: int
    z: int
```

**Equivalents:**

```vir
print("A")
print("B")
```

```vir
print("A");
print("B")
```

```vir
print("A"); print("B")    # same line → must use ;
```

The same rule applies to `var` / `in` / `ref` / `out` groups, named args, and `case` arms (§5.3, §6.4, §14, §21).

> **Note:** `,` remains for other flat lists (positional `f(a, b)`, list/mold elements, etc.) — that is not the block/group separator above.

### 1.1 Block openers — `do` / `loop` / `:`

Canonical: `VIR-SPC-0018` §1.1.

#### Principle 1 — independent block vs continuation

**Only a construct that opens its own independent block and closes with `end` / `end.` needs a block opener (`:` or `do` / `loop`). Continuation clauses do not open a new block — they do not use `:`.**

**Independent blocks** (paired with `end` / `end.`):

```vir
try:
    ...
end

isolate:
    ...
end

func foo:
    ...
end.
```

```vir
if cond do
    ...
end

when cond loop
    ...
end

map x in xs:
    out x
end
```

These create a new statement/block and finish with `end` (or `end.` for definitions).

**Continuations — no new independent block:**

```vir
if cond do
    ...
else
    ...
end
```

`else` / `eif` have no private `end` and are not standalone statements — they only switch branches inside the same `if`.

```vir
try:
    ...
ensure
    ...
revert
    ...
end.
```

(Function-level `ensure` / `revert` close with the function’s `end.`; local `ensure` / `revert` inside `try` close with that `try`’s `end`.)

`ensure` and `revert` do not exist outside the enclosing `try` / function — they are clauses, not independent block openers.

```text
IfStatement
├── if-clause
├── eif-clause* (optional)
├── else-clause (optional)
└── end

TryStatement  /  MapStatement  /  FuncDef
└── independent, self-closed with end / end.
```

Readers can predict future keywords: **independent block → needs an opener; continuation → no `:`.** No exception list to memorize.

#### Principle 2 — choose `do` / `loop` or `:`

Among constructs that **do** open an independent block, pick the opener from whether an expression precedes the body:

| Situation | Opener | Why |
|-----------|--------|-----|
| **Complex expression before the body** | Dedicated keyword: `do`, `loop` | Clear end of expression; any number of `:` inside the expression cannot be confused with the opener |
| **No expression before the body** | `:` | Short; `:` does not compete with an expression |

**Expression first — use `do` / `loop`:**

```vir
if expr do
    ...
end

when expr loop
    ...
end

for i in 0..10 do
    ...
end
```

If the grammar were `if expr:` / `when expr:`, the parser would have to decide which `:` belongs to the expression (type annotation, pattern, label, …) and which opens the block. Tokens `do` / `loop` separate the expression boundary from the body.

**No leading expression — use `:`:**

```text
try ":" block
isolate ":" block
arena ":" block
map … ":" block
func name ":" … end.
```

The two principles complement each other: (1) only independent blocks get an opener; (2) that opener is `do`/`loop` or `:` depending on whether an `<expr>` precedes the body — not arbitrary.

### 1.2 Language / Compiler / Library Separation

Vir **does not** bind the language to a single execution runtime (unlike Go, Erlang, and similar). Concurrency and allocator strategies must be replaceable **without changing the language**, and unused machinery must **not** appear in the binary.

**Hard boundary:**

| Layer | Responsibility |
|-------|----------------|
| **Language** | Syntax, type system, ownership, lifetime, memory model |
| **Compiler** | Analysis, optimization, codegen |
| **Library** | Threads, async executors, schedulers, actors, work stealing, ArenaPool |

#### Compiler IR pipeline (HIR → MIR → LIR)

The Vir compiler uses **one** official IR chain. Source of truth: soft modules `hir.vri`, `mir.vri`, `lir.vri` (and their lowerers/codegen). The Spec does not enumerate every opcode; it fixes order and roles:

```text
AST
 ↓
HIR   — near-source semantics (after parse / before full SSA)
 ↓
MIR   — CFG / SSA, mid-level optimization
 ↓
LIR   — near-machine: virtual/physical regs, stack, RT stubs
 ↓
Optimizer passes (on the appropriate tier)
 ↓
Codegen → machine code (ARM64, …)
```

Borrow checking and ownership analyses run on this pipeline (typically once a CFG-capable IR exists — see §4.8). Historical names **Q-IR** / **QIR-H/M/L** are not the official architecture.

The canonical **AST → HIR → MIR → LIR** chain is mandatory for every function.
Semantic analysis produces canonical structural TypeId facts in side-tables
keyed by NodeId/BindingId. Before MIR, the compiler MUST construct and validate
actual normalized Typed HIR with resolved operations/calls/conversions, generic
instantiation identities, source provenance and control/ownership/cleanup
obligations. It MUST NOT re-infer required types from strings or call raw AST
a HIR stage. Missing, stale, unresolved or poison facts fail closed.

The selected implementation architecture streams normalized HIR per function
into MIR to reduce live IR memory. Whole-program HIR retention is not required;
dependencies and semantic barriers still apply. Physical stage fusion MUST
preserve the actual HIR representation/validation and every stage invariant,
not permit AST→MIR bypass. Required optimization/debug/JIT metadata MUST move
to a sufficiently long-lived owner before HIR/scratch reclamation.
Parallel module/dependency and function jobs preserve this order per dependency;
compiler-host work-stealing is not an implicit program executor. See
VIR-SPC-0001/0002/0003 §3 and VIR-SPC-0007 §2.1.

#### 1.2.1 Vir Compiler Optimization System (26 Standard Compiler Passes)

The Vir compiler implements a complete suite of 26 industry-standard optimization algorithms structured into 6 continuous tiers across the SSA / MIR / LIR pipeline:

```
[ AST ] 
   │
   ▼
[ MIR SSA Lowering ]
   │
   ├── Tier-1: Local & Arithmetic Optimizations
   │   1. Constant Folding & Algebraic Identities
   │   2. Peephole Strength Reduction (x * 2^k → x shl k, x / 2^k → x shr k)
   │   3. Common Subexpression Elimination (Local CSE)
   │   4. Dead Code Elimination (DCE / Liveness analysis)
   │
   ├── Tier-2: Loop & Matrix Optimizations
   │   5. Loop Invariant Code Motion (LICM - Invariant computation hoisting)
   │   6. Induction Variable Strength Reduction (IVSR)
   │   7. Loop Unrolling Engine (2-way / 4-way loop unroller)
   │   8. Symbolic Loop Collapse (Gauss Closed-Form O(N) → O(1))
   │   9. Polyhedral Loop Tiling & Cache Blocking (L1/L2 Cache locality)
   │
   ├── Tier-3: Memory, Vector & Register Allocator
   │   10. SIMD Auto-Vectorization (NEON 128-bit / AVX2 256-bit)
   │   11. Tail-Call Optimization (TCO - Direct branch B / JMP emission)
   │   12. George–Appel Iterated Register Coalescing (IRC Coalescing)
   │   13. Bounds Check Elimination (BCE)
   │   14. Escape Analysis & Stack/Arena Promotion
   │   15. Linear Sub-Arena Watermark Reset & Stack/Caller Promotion
   │   16. Multi-Pass Pipeline Orchestrator (O1, O2, O3 iterative convergence)
   │
   ├── Tier-4: Advanced Inter-block & Inter-procedural Optimizations (IPA/SSA)
   │   17. Inter-procedural Function Inlining (IPA Inliner for leaf callees ≤ 6 instrs)
   │   18. Global Value Numbering (GVN over Dominator Tree / Commutative)
   │   19. Partial Redundancy Elimination (PRE / Lazy Code Motion - Knoop et al.)
   │   20. Superword-Level Parallelism (SLP Auto-Vectorization for scalar packing)
   │
   ├── Tier-5: Backend Hyper-Optimizations & Aggregate Decomposition
   │   21. Shrink-Wrapping (Sinks STP/LDP callee-saved to heavy blocks, fast-path zero overhead)
   │   22. CFG Simplification & Jump Threading (Trampoline jump collapsing, empty block pruning)
   │   23. Scalar Replacement of Aggregates (SROA - Promotes structs/tuples to VRegs)
   │
   └── Tier-6: Whole-Program & Advanced Link-Time Optimizations (LTO)
       24. Sparse Conditional Constant Propagation (SCCP - Wegman & Zadeck lattice)
       25. Dead Argument Elimination & Arg Promotion (DAE - Lean ABI calling convention)
       26. Devirtualization (Monomorphic indirect vtable call to direct branch & inline)
```

#### 1.2.2 Opt-in JIT Generation Transitions

VIR-SPC-0001/0002/0003 §8 defines separate fixed-ABI publication, ABI/layout
evolution and supported-safepoint OSR capabilities. Published code is immutable;
batch/call/frame/callback users retain valid generation/dependency leases.
ABI/layout evolution builds and validates the complete affected group, then
uses a cooperative session safepoint pause to commit code/data/frame changes
as one observable transaction. Old callers and typed function values MUST NOT
silently receive an incompatible new ABI.

Automatic migration requires proven compatibility; added fields/types require
explicit initialization/migration. OSR requires complete final code/state/
ownership maps; unsupported FFI/frames or untracked roots defer/reject.
Pre-commit failure must preserve the valid old state; post-commit rollback
requires verified compatibility/reverse migration and does not undo external
side effects. Callable typing, full-arity defaults (§11.4, §14.1.1), lexical
lifetimes and exactly-once cleanup remain unchanged. §4.6.2 and VIR-SPC-0005
§2.4 govern native reference relocation/pinning. These are source/host safety
contracts, not evidence that every backend already supports the capabilities.

#### Principle: the compiler must not know that a scheduler exists

Language-level parallel forms (e.g. `parallel for`, if present) lower only to intermediate IR or intrinsics — they **must not** hard-code Workers, Schedulers, or ArenaPools.

```text
parallel_begin
parallel_chunk
parallel_end
```

The chosen backend / library decides the mapping:

| Backend / lib | `parallel_*` becomes |
|---------------|----------------------|
| A | `pthread` |
| B | work-stealing |
| C | OpenMP |
| D | serial — zero overhead when parallelism is unused |

The same source can run on interchangeable implementations:

```text
vir/thread/pthread     # Linux / POSIX
vir/thread/win32       # Windows
vir/thread/spin        # kernel / bare-metal
vir/thread/none        # embedded — serialize all parallel regions
```

Importing a provider only makes it available. Executor selection is explicit
under VIR-SPC-0028; import/link order MUST NOT choose a provider or alter a
task's affiliation. The paths above illustrate architecture, not registered APIs.

The language stays the same. The compiler stays the same. Only the implementation changes.

#### Arena vs ArenaPool

The compiler knows only **Arena** (bump, watermark, `arena:`, Static/Stack — §§4.5–4.6).

**ArenaPool**, `mmap` / `malloc` / custom allocator policy, and Worker→task arena lending with `reset` belong to the **Library**. The compiler must not assume a pool exists.

#### Zero-cost means unused code is absent from the binary

Zero-cost is not only “not slow”; it also means:

> **If you do not use it, it must not exist in the binary.**

```vir
@entry
func main:
    print("Hello")
end.
```

A valid binary is essentially pure C:

```text
_start → main → syscall
```

If a minimal binary still contains a thread scheduler, work-stealing runtime, async executor, or mailbox, that is a **violation** of this principle.

#### Architectural identity

- The **language** does not prescribe an execution model.
- The **compiler** does not depend on a fixed runtime.
- **Libraries** supply competing concurrency models.

When a better scheduler appears (Rayon, Tokio, TBB, …), Vir only needs a new library — no language change, no compiler change, and no mandatory tax on every program. Full specification: [`VIR_EXECUTION_MODEL.md`](VIR-SPC-0008_execution_model.md). Short EN note: [`RUNTIME_SEPARATION.md`](VIR-SPC-0007_runtime_separation.md).

---

#### Approved ownership boundary (VIR-ISS-0012)

This contract governs the ownership of the forms described in §§22–25 and
overrides any wording there that would mandate one scheduler, UI framework or
GPU resource provider. It does not assert that the current compiler implements
every form. The three governing principles are:

1. **Native Type Guarantee.** A type recognized by this specification retains
   compiler typing, representation, ownership and native lowering. Moving policy
   into a library MUST NOT box or erase native vector, `flux`, tensor or other
   specified type metadata merely to reduce grammar.
2. **Library Utility Principle.** Policy/utilities belong in libraries when
   typing, lifetime, observable semantics and optimization remain available.
   Intrinsics may bridge native lowering; unused providers MUST be absent.
3. **ECMAScript capability parity.** Parity claims refer to the ECMAScript
   language and its specified built-ins, including async functions, `await` and
   Promise capability. Native capability need not introduce a separate keyword.
   Browser/Node APIs and framework conventions do not independently create a
   language requirement. Vir's task/port/cancellation contracts stand on their
   own specification, not on an assumed equivalence to Web APIs.

| Forms | Language/compiler responsibility | Library/framework/tooling responsibility |
|---|---|---|
| `async`, `await`, `await pass` | Typed suspension, frame lifetime, ownership/borrow barriers, completion and cleanup | Poll driving, ready queues, reactor and fairness |
| `task`, `wait`, `cancel`, `quiet`, timeout | Typed task/result transfer, cooperative cancellation, one terminal outcome, cleanup; quiet does not propagate errors | Explicit executor binding, scheduling, supervision, shutdown and error observation |
| `select` | Typed suspension; commit one ready arm; do not implicitly cancel losers | Readiness registration, wake delivery and documented tie-breaking |
| `port`, `send`, `recv` | Typed endpoints and complete owned-message transfer, suspension/close outcomes | Queue allocation/capacity policy, synchronization and executor/thread capabilities |
| `flux`, swizzle `~` | Native SIMD type/layout and typed vector operations | Optional convenience APIs; no opaque replacement wrapper |
| `lock`, postfix `!!` | Existing native atomic memory semantics and target lowering; neither spelling is removed by this revision | Multi-operation mutex/resource protocols and provider policy |
| `deck` | Preserve specified native type/layout and ownership guarantees at the typed boundary | GPU mapping, resource allocation, synchronization and backend selection |
| `reactive`, `morph`, block `isolate` (§25.5) | Ordinary type/ownership checks for values crossing the framework boundary | Reactive graph, UI mapping and sandbox policy; no mandatory UI runtime |
| `bundle`, `expose` | Type-check any generated Vir source and its declared FFI boundary | Resource packaging, endpoint generation, web authentication, deployment and host integration |

The parity inventory for this review scope is:

| Capability | External category | Vir decision |
|---|---|---|
| Async function and `await` | ECMAScript language syntax/semantics ([ECMA-262](https://tc39.es/ecma262/multipage/ecmascript-language-functions-and-classes.html#sec-async-function-definitions)) | Native suspension capability |
| Deferred result, Promise/Job capability | ECMAScript built-ins ([Promise Objects](https://tc39.es/ecma262/multipage/control-abstraction-objects.html#sec-promise-objects)) | Native typed task/result capability; no claim that Vir task scheduling, cancellation or ownership equals JavaScript Promise behavior |
| AbortController and MessagePort | Host Web APIs ([DOM](https://dom.spec.whatwg.org/#interface-abortcontroller), [HTML](https://html.spec.whatwg.org/multipage/web-messaging.html#message-ports)) | No automatic parity obligation; Vir cancel/port/select follow their independently approved contracts |
| Reactive hooks, UI mapping, resource bundling and web endpoints | Framework/build/host capabilities | Framework/tooling ownership; no mandatory native framework |

`tensor`, `**`, `><`, `infer`, `train` and `quantize` remain native under their
focused contracts. `desk` is not a language feature. The block `isolate` in
§25.5 does not redefine the native Saga `try(isolate: ...)` clause.

The source forms in §§22–25 remain compatibility surface; classification alone
does not remove or silently reinterpret an existing form. Provider-independent
capabilities require explicit executor affiliation, compatible cross-executor
operations, no binding by import order, exclusive frame polling and safe late
wake handling, as specified by
[VIR-SPC-0028](VIR-SPC-0028_extensible_concurrency_executor_and_port_policy_contract.md).
Concrete protocol ABI/API and provider qualification are implementation work;
an unavailable capability MUST produce an explicit diagnostic rather than a
synchronous fallback or unsafe behavior. Replacement APIs and migration tools
must exist before deprecation/removal under VIR-ISS-0013. API names are not
declared by examples in this boundary matrix.

## 2. Comments

```vir
# single-line comment

#*#
  block comment
  spanning multiple lines
#*#
```

The legacy `## ... ##` delimiter remains accepted for backward compatibility.

---

## 3. Module System

Vir resolves public Module IDs through registries. `VIR-SPC-0006` is the
canonical detailed contract for registry discovery, identity, resolution,
deduplication, and diagnostics. A directory layout alone does not publish a
module.

### 3.1 Module Ordering

Modules follow a strict declaration order:

```
include → import → const → var → entity → func → export → share
```

### 3.2 Include — Implementation Composition

`include` composes one or more implementation fragments into the current
logical module. Included declarations participate in its unqualified scope and
retain source provenance, but include creates no module namespace or separate
export boundary. Only explicit exports of the composed module are public.

```vir
include math;
include internal.logging;
include math, io.file, internal.logging;
```

`include M as A` is invalid because no include namespace exists to rename.
Multi-include is equivalent to separate composition directives. Duplicate
declarations across fragments or between a fragment and consumer are
compile-time errors independent of include order; later fragments never win.

The dot `.` is the only separator inside a Module ID. `A::B` is not valid Vir
syntax and must be rejected in every context. Direct filesystem paths are a
separate compatibility target and use `/`:

```vir
include "provider.vri";
include provider.vri;
include "helpers/provider.vri";
```

Registered dotted Module IDs remain the preferred project/stdlib form. A direct
path does not publish a Module ID. If its normalized physical path matches a
registry entry, resolution uses that registered canonical identity; otherwise
it uses a path-derived identity. An unregistered dotted spelling may fall back
to dot-to-slash lookup for legacy compatibility, but new projects should declare
the ID in `module.list`.

The complete composition, namespace, visibility, identity, and migration
contract is normative in `VIR-SPC-0021`.

### 3.3 Import — Exported Symbols and Namespaces

```vir
import add, sub from math;           # selective import
import MAX_RETRY from net.config;    # constants use the same selective form
import get from net.http as fetch;   # `get` is an ordinary export name
import answer from "provider.vri";   # direct-path compatibility provider
import net.http;                     # whole-module namespace
import net.http as web;              # whole-module namespace
```

Import does not require a preceding include. Selective import applies uniformly
to exported functions, types, constants, and variables. `from` is valid only
after a non-empty selective symbol list. `import module` creates the canonical
whole-module namespace, and `import module as alias` binds it under an explicit
local name; neither form injects all exports as unqualified names. `import from
module` is invalid syntax.

### 3.4 Export / Share / Port

```vir
export add, subtract;            # export functions to other modules
share counter, mode;             # share module-level state (raw data, same process)
port signals, commands;          # expose named signal ports (inter-worker coordination)
```

**`share` vs `port`:**

| | `share` / `ref` | `port` |
|---|---|---|
| Purpose | Pass raw data between modules in the same process | Coordinate signals between workers / tasks |
| Access model | Direct memory read/write | Send/receive message (queue-backed) |
| Ownership | Borrow (`&`) or move | Message copy — sender retains no handle |
| Typical use | Framebuffer, audio buffers, lookup tables | Gateway ↔ Satellite, producer ↔ consumer pipelines |
| Blocking | No | `recv` blocks until a message arrives (or timeout) |

### 3.5 Usage

```vir
func main:
    var resp = http.get("/api")     # qualified call via namespace
    var resp2 = fetch("/api")       # aliased import
    print MAX_RETRY                 # selectively imported constant
end.
```

### 3.6 Registries and Dependency Graph

The project registry is `module.list`. Its containing directory is the initial
base; optional `root` changes the base for following mappings, so the registry
need not be at repository root. The standard-library registry belongs to the
active Vir toolchain and must not be copied into the project.

Active stdlib Module IDs are reserved against exact project-ID collisions.
Validation occurs when registries are loaded, even if source never references
the colliding ID. Prefix-only relationships remain valid: stdlib `http` does
not reserve project `http.app`.

Dependencies are deduplicated and cycle-checked by canonical Module ID. A cycle
is a compile-time error; Vir 3.0 has no deferred type-only module exception.

---

## 4. Types

### 4.1 Primitive Types

| Group | Type | Size | Description |
|-------|------|------|-------------|
| **Signed integer** | `i8`, `i16`, `i32`, `i64` | 1, 2, 4, 8 bytes | Two's complement |
| **Unsigned integer** | `u8`, `u16`, `u32`, `u64` | 1, 2, 4, 8 bytes | Registers, counters, raw data |
| **Flexible integer** | `int`, `uint` | Platform word | 8 bytes on 64-bit CPUs |
| **Floating point** | `float` | 8 bytes | IEEE 754 double precision |
| **Boolean** | `bool` | 1 byte | `true` or `false` |
| **String** | `string` | Pointer + length | Immutable, Arena-allocated |
| **Pointer** | `ptr` | Platform word | Raw pointer, FFI-compatible |

#### 4.1.1 String Memory Model

Strings in Vir are **immutable, length-prefixed byte sequences** stored in an arena allocator.

```
┌──────────┬──────────────────────────┐
│ len (u64)│  UTF-8 bytes (no NUL)    │
└──────────┴──────────────────────────┘
      ↑
   string variable points here
```

**Key properties:**

| Property | Detail |
|----------|--------|
| **Encoding** | UTF-8 |
| **Mutability** | Immutable — concatenation creates a new string |
| **Allocation** | Arena-allocated (bump allocator, freed at scope exit or program end) |
| **Terminator** | No NUL terminator (length-prefixed). FFI functions use explicit `ptr` + length |
| **Comparison** | Byte-by-byte (`==` compares content, not pointer) |
| **Interpolation** | `"$var"` / `"$(expr)"` creates a new string via `StrCat` chain |

**String operations:**

```vir
var s = "Hello"
var t = "$s World"           # interpolation → new string "Hello World"
print len(s)                 # → 5  (byte length)
print s[0]                   # → 72 (ASCII 'H', returns u8)
```

**FFI interop:**

```vir
@bind(c)
func puts(s: ptr) -> int:
end.

func main:
    var msg = "Hello\n"
    puts(msg as ptr)         # cast to raw pointer — caller must ensure NUL or use length
end.
```

**Ownership:** Strings are never freed individually. The arena allocator reclaims all string memory in bulk when the enclosing scope (function or module) exits. This eliminates use-after-free and double-free bugs without a garbage collector.

### 4.2 Compound Types

| Type | Description | Semantics |
|------|-------------|----------|
| `entity` | Struct-like named record | **Move** |
| `packed entity` | Contiguous layout, no padding (FFI/mmap) | **Move** |
| `enum` | Named integer constants | **Copy** |
| `register` | Bit-level hardware register mapping | **Copy** |
| `mold` | General-purpose bit-field (data packing) | **Copy** |
| `array` | Dynamic growable array | **Move** |
| `dict` | Key-value dictionary | **Move** |
| `map` | Transformation expression | expression |
| `flux of (T, N)` | Fixed-width SIMD vector — N elements of type T | **Copy** |
| `deck` | Shared CPU-GPU buffer (typed, fixed-size) | **Move** (handle) |

#### 4.2.1 Generic syntax — `of (...)`

Vir uses **`of (...)`** as its sole canonical syntax for generic parameters. `of` is contextual: it opens a generic argument list only after a generic-capable declaration name, type name, or callee.

```text
generic-declaration := name "of" "(" generic-parameter ("," generic-parameter)* ")"
generic-application := name "of" "(" generic-argument  ("," generic-argument)*  ")"
```

```vir
entity Vec of (T):
    data: ptr
    len: int
    cap: int
end.

enum Result of (T, E):
    Ok(value: T)
    Err(error: E)
end.

func identity of (T)(value: T) -> T:
    out value
end.

var names: Vec of (string)
var index: dict of (string, Vec of (int))
var answer = identity of (int)(42)
var lanes: flux of (f32, 4)
var weights: tensor[f32; 784, 128]
```

Rules:

- The `(...)` immediately after `of` contains **generic parameters/arguments**; a following `(...)` remains the runtime call or constructor argument list.
- `of (...)` applies only to ordinary generics. `tensor` is a shape-carrying specialized type with its own `tensor[T; S...]` production; `tensor of (T)[S...]` is not canonical syntax.
- `[T]` remains the dynamic-array type. In `tensor[T; S...]`, `;` separates element type `T` from the static shape `S...`.
- Nested generics repeat `of (...)`, for example `dict of (string, Vec of (User))`.
- Rust/C++-style `Name<T>` is **no longer canonical syntax**. The compiler may temporarily accept it in compatibility mode with a deprecation warning, but new code and documentation must use `Name of (T)`.
- This syntax change does not alter type identity, ownership, ABI, or type inference.

### 4.3 Literals

```vir
42                # int
3.14              # float
"hello"           # string
"Hello $name"     # interpolated string
true / false      # boolean
none              # null
[1, 2, 3]         # array (list)
["a": 1, "b": 2]  # dict (has : → dict)
```

**List vs Dict rule:** Both use `[]`. If an element has `:`, it is a Dict; otherwise it is a List.

### 4.4 Type Annotations

Type annotations are optional for local variables (inferred) but required for FFI and packed entity fields.

```vir
var x = 42               # inferred as int
var y: i32 = 42           # explicit i32
func add(a: i32, b: i32) -> i32:
    out a + b
end.
```

### 4.5 Memory Architecture

Vir uses three memory regions with no garbage collector:

| Region | Allocation | Deallocation | Used for |
|--------|-----------|-------------|----------|
| **Stack** | Automatic (push/pop) | On function exit | Local variables, parameters, temporaries |
| **Arena** | Bump allocator | Entire arena freed when scope ends | Entity, dynamic strings, arrays, dicts |
| **Static** | Compile-time | Never | `const`, string literals, `precomp` |

**Arena allocator:**
- Allocates via bump pointer — O(1), no fragmentation
- No per-object deallocation — the entire arena is freed at once
- Each `main` function (or large scope) creates a default arena
- No GC, no reference counting
- **ArenaPool / backing allocation strategy (mmap, malloc, …)** belong to libraries — the compiler only sees Arena (§1.2)

**String:**
- Immutable — all concatenation/interpolation creates a new string
- Internal representation: `{ ptr: *u8, len: u64 }`
- String literals → Static region (zero-cost, no runtime allocation)
- Interpolated / concatenated strings → allocated in Arena

**Arena + borrow (complementary, not alternatives):**
- **Runtime:** arena-scoped lifetime — bump allocate, reclaim by scope / `arena:` / reset; no GC, no RC (§4.6–4.7; architecture: `MUST_READ_CONTEXT/PLAN/07_Arena_Borrow_Checker.md`)
- **Compile-time:** borrow checker (§4.8) tracks ownership, `&` / `&mut`, moves, and inserts drops — memory safety **without** runtime RC
- For FFI or bare-metal manual management: `ptr` + `malloc`/`free` via `@bind(c)`

### 4.6 Sub-arena Block — `arena:`

Ordinary lexical scopes and loop iterations are lifetime boundaries; normal
programs do not need an `arena:` wrapper to obtain automatic memory management.
An explicit `arena:` establishes an optional narrower scratch lifetime or an
explicit capacity budget. It follows the same ownership and escape rules as
ordinary scopes. The following example deliberately isolates a scratch phase;
it is not a required pattern for every server loop.

```vir
func serve_forever:
    loop
        var conn = accept()

        arena:
            # All allocations here (strings, entities, arrays)
            # live in a fresh sub-arena
            var req = parse_request(conn)
            var resp = build_response(req)
            send(conn, resp)
        end
        # Sub-arena freed here — all request-scoped memory reclaimed
    end
end.
```

**Semantics:**

| Property | Behavior |
|----------|----------|
| Scope | Block-scoped — at `end`, only non-escaping allocations are reclaimed |
| Nesting | `arena:` blocks can nest; each has its own bump pointer |
| Default capacity | Compiler-chosen (e.g. 64KB); resizable via `arena(capacity: 256KB):` |
| Interaction with `try` | `arena:` inside `try:` is freed before local `revert` runs |
| Stack variables | Unaffected — only heap-allocated objects (entity, string, array, dict) use the sub-arena |
| Owned-value escape | Move/assignment/`out` automatically promotes to a parent arena or another sufficiently long-lived region |
| Borrow escape | Forbidden — `&`/`&mut` may not outlive the owner or source arena |

**With explicit capacity:**

```vir
arena(capacity: 1MB):
    var big_buf = arr_new(100000)
    process(big_buf)
end
```

**Unified escape rule:** `arena:` follows the same ownership and lifetime rules
as `when`, `loop`, `if`, and ordinary scopes. There is no separate `escape`
keyword.

- An owned value may escape by being moved into an owner with a longer lifetime
  or by `out`. The source binding becomes invalid immediately after the move.
- The compiler must place the allocation directly in the nearest arena that
  outlives every use. If direct placement cannot be selected, promotion must
  cover the entire owned object graph; shallow-copying a header before resetting
  its backing storage is invalid.
- A borrow (`&` or `&mut`) into sub-arena data may not escape. A raw pointer does
  not extend lifetime, and retaining one after the source arena resets is invalid.
- At `end`, the compiler resets/reclaims only non-escaping allocations. For
  nested arenas, a value is promoted to the nearest ancestor arena satisfying
  its lifetime; if it later escapes the function, §4.8.5 promotion applies again.

```vir
func buildResult() -> [int]:
    var result = [0]

    arena:
        let temporary = [1, 2, 3]
        result = temporary          # move; allocation belongs to function arena
    end                             # sub-arena resets; result remains valid

    out result                      # ownership transfers to caller
end.
```

Escape does not extend the lifetime of the entire sub-arena: only the owned
graph reachable from the moved value is promoted; all remaining temporaries are
still reclaimed in bulk at `end`.

#### 4.6.1 Implicit Loop Lifetimes and Reclamation

The following requirements apply to `when ... loop`, `loop`, and `for ... do`
and refine `VIR-SPC-0005` §§2.3, 3.2, and 3.5:

They concern compiler-managed owned storage. Low-level raw allocations and
explicit arena handles retain their allocator API's ownership/release
obligations; iteration exit does not invent ownership or automatic `free` for
an unowned raw pointer.

1. **Per-iteration lifetime.** Each iteration is a lexical lifetime boundary.
   Non-escaping temporary allocations MUST be reclaimed or reused after their
   last use on every exit path: fallthrough, `skip`, `break`, `out`, and error
   propagation. Required `ensure`/`revert` work MUST run while its data remains
   live. An implementation MAY elide a physical mark/reset when it proves that
   no allocation or observable lifetime effect requires one.
2. **Live owned escape.** An owned value moved to an outer binding or returned
   with `out` MUST remain valid under the destination owner's lifetime. Prefer
   placement in the nearest sufficiently long-lived region; otherwise preserve
   its complete reachable owned graph before resetting the child region.
   Escaping one graph MUST NOT make all unrelated iteration temporaries live
   until function exit. Borrows and raw pointers do not extend source lifetime.
3. **Memory bounds.** With bounded temporary work per iteration and a bounded
   live set retained by the program, temporary arena usage MUST NOT grow merely
   with the number of completed iterations. Retaining one new result on every
   iteration legitimately grows the live set. This is not an unconditional
   O(1) RSS promise: allocator retention, mappings, fragmentation, stacks and
   external resources require separate measurement and policies.
4. **Cost and resources.** A single-segment watermark reset has O(1) bookkeeping,
   not zero elapsed time. Promotion may cost time/space proportional to the
   graph preserved; OS operations and resource cleanup have their own costs.
   Arena reset does not close files, sockets or locks. Use ordinary resource
   cleanup, including `ensure`, independently of memory reclamation.
5. **Explicit arenas.** `arena:` MAY isolate a narrower scratch phase and
   `arena(capacity: N):` MAY impose a byte budget. Neither is a prerequisite for
   ordinary loop lifetimes, and neither bypasses ownership or permits a borrow
   to survive invalidation of its referent.

**Implementation status, not language semantics (2026-11-12).** The current
`scan_has_local_arena_alloc` recursively detects `AstType.ArrayLiteral`; it
does not establish an allocation-effect summary for helper calls, strings,
entities, or explicit allocator APIs. `stmt_control/loops.vri` suppresses
per-iteration reset when its escape scan finds a loop-carried value. That is a
conservative preservation mechanism, not proof of graph-selective reclamation
or bounded retention. These limitations remain conformance work under
`VIR-ISS-0021` / `VIR-ISS-0022`; they MUST NOT redefine the source contract.
Unsupported lifetime/escape cases MUST receive an explicit diagnostic rather
than a shallow copy, invalid reset, or a claim of complete support.

Verification MUST cover allocation through helpers, nested graphs, replacement
of an outer accumulator, alias/borrow negatives, all exit paths, O0–O3 and each
advertised backend. Inspect memory IR or machine code and measure live memory
or OS RSS independently. A stdout-only loop test does not establish reclamation.

#### 4.6.2 JIT Relocation, Pinning and OSR

Opt-in JIT generation transitions obey VIR-SPC-0001/0002/0003 §8 and the focused
memory rules in VIR-SPC-0005 §2.4. They do not create exceptions to §4.6.1:

- Worker/job scratch, artifact storage, code/metadata leases, application-owned
  graphs and suspended task frames have distinct owners/lifetimes. Handoff
  MUST complete before reset; code retention does not own user data.
- Native pointer relocation uses complete verified root/reference maps at
  cooperative safepoints, preserving legal aliases/cycles/provenance and
  shared/exclusive loans. Pointer-shaped scalars MUST NOT be rewritten as roots.
  Missing or stale maps require defer/reject, never address-range guessing.
- A pin prevents movement only within an existing valid ownership/borrow/FFI
  lifetime. A raw pointer or pin MUST NOT create an owner, extend a lexical
  lifetime, permit use after reset or retain an unrelated whole arena.
  Untracked raw/FFI references require legal pinning or defer/reject; a pin
  incompatible with the changed layout blocks the affected transaction.
- Migration preserves the complete owned graph and Move/initialization state.
  New fields/types need explicit initialization or migration; there is no
  type-derived zero/null fallback or duplicated semantic resource ownership.
- OSR is limited to supported safepoints with final code-location, locals/
  register/stack, ownership/borrow/arena and continuation/cleanup maps.
  It MUST NOT resurrect moved values, replay observable work, lose cleanup
  or run ensure/revert/cancel obligations twice. FFI/unsupported frames defer
  or reject; suspended frames and pending task payload/results remain live.
- Native unboxed/flat representation (§4.8.10) remains required. Optional
  out-of-band maps do not mandate object headers, boxing, handles or GC/ARC.
  Scope bookkeeping cost does not bound migration cost, pause or retained RSS.
- Thread-private scratch/arenas do not synchronize a shared heap. The actual
  allocator provider MUST support the concurrency and release-owner protocol;
  STLB-SPC-0002's native stdlib TLSF has no blanket thread-safety guarantee.

### 4.7 Allocator API

```vir
# Default arena — created automatically by the compiler for `main`
var buf = arena_alloc(1024)           # allocate 1024 bytes from current arena
arena_reset()                          # free all arena allocations at once

# Custom arena for subsystems
var scratch = arena_new(64 * 1024)     # 64KB arena
var ptr = arena_alloc_from(scratch, 512)
arena_free(scratch)                    # free entire arena
```

| Function | Description |
|----------|-------------|
| `arena_alloc(size)` | Allocate from default arena (bump pointer) |
| `arena_reset()` | Reset default arena (free all at once) |
| `arena_new(capacity)` | Create a new arena with given capacity |
| `arena_alloc_from(arena, size)` | Allocate from a specific arena |
| `arena_free(arena)` | Destroy an arena and all its allocations |

For FFI or bare-metal scenarios requiring manual management, use `ptr` + `malloc`/`free` via `@bind(c)`.

### 4.8 Ownership, Borrow Checker, and Move Semantics

Vir has a **compile-time borrow checker** that enforces memory safety without garbage collection or reference counting. The borrow checker runs as a compiler pass on the IR pipeline (after appropriate HIR/MIR lowering), before codegen.

#### Ownership Rules

```
Rule 1:  Each value has exactly ONE owner at any point in time.
Rule 2:  When the owner leaves scope → value is dropped automatically.
Rule 3:  Values can be BORROWED:
             &     = shared borrow    (read-only, many simultaneous)
             &mut  = exclusive borrow (read-write, one at a time)
Rule 4:  Shared borrows (&) and mutable borrows (&mut) cannot coexist.
Rule 5:  A borrow cannot outlive its owner.
Rule 6:  MOVE transfers ownership — the old owner becomes invalid.
```

**Type categories:**

| Category | Types | Semantics |
|----------|-------|-----------|
| **Copy** | `int`, `i8`–`i64`, `u8`–`u64`, `float`, `bool` | Implicit copy — no borrow needed |
| **Static** | String literals | Static lifetime — no borrow/move |
| **Move** | `string`, `array`, `entity`, `dict` | Move on assignment; borrow with `&`/`&mut` |

#### Ownership Syntax

```vir
# Owned parameter — caller moves value in
func process(data: [i32]) -> [i32]:
    out data                        # ownership transferred to caller
end.

# Shared borrow — read-only, does not consume
func sum_all(data: &[i32]) -> int:
    var total = 0
    for x in data:
        total = total + x
    end
    out total
end.

# Mutable borrow — exclusive write access
func zero_first(data: &mut [i32]):
    data[0] = 0
end.
```

#### Move semantics

```vir
# Copy types — assignment is a copy, original stays valid
let x = 10
let y = x           # COPY — x still valid
print(x + y)        # OK

# Move types — assignment transfers ownership
let arr = [1, 2, 3]
let arr2 = arr      # MOVE — arr is now invalid
# print(arr[0])     # COMPILE ERROR: use of moved value 'arr'

# To keep original, borrow instead
let s = sum_all(&arr2)   # shared borrow — arr2 still valid after
```

#### Borrow conflicts

```vir
let arr = [1, 2, 3]

# OK — multiple shared borrows
let s1 = sum_all(&arr)
let s2 = sum_all(&arr)   # &arr + &arr → OK

# ERROR — shared + mutable borrow overlap
let r = &arr             # shared borrow begins
zero_first(&mut arr)     # COMPILE ERROR: cannot borrow as &mut
                         # while shared borrow is live
print(r[0])              # r is still in scope here → conflict
```

#### Auto-drop and arena scoping

Arena-allocated objects (`array`, `entity`, `string`, `dict`) are dropped automatically when their owner leaves scope. The borrow checker inserts drop points at the computed death point — no `free()` calls needed.

```vir
func example:
    let arr = [1, 2, 3]     # allocated in function arena
    if condition do
        let tmp = [4, 5]    # allocated in scope arena (watermark)
        process(tmp)
    end                      # tmp dropped here (watermark restore)
    print(arr[0])            # arr still alive
end.                          # arr dropped here (function arena reset)
```

Objects that escape through `out` or a move belong to the destination owner.
The compiler must select a region that outlives every use, as defined by
`VIR-SPC-0005` §2.3. Escape does not unconditionally select the general heap.

#### 4.8.5 3-Tier Automatic Escape Analysis & Arena/Stack Promotion Engine

The following classifications describe placement opportunities and ownership
requirements, not guaranteed optimization or target-independent instruction
costs. Compile-time analysis selects where allocation and release happen;
required allocation, promotion and cleanup still execute at runtime.

- **`NoEscape`:** eligible values may be scalarized, placed in registers or
  stored on the stack. Address-taking, aliases, representation and backend
  support can require allocated storage. There is no zero-instruction guarantee.
- **`ScopeEscape`:** a value that crosses a child scope but not its destination
  owner's lifetime may use an enclosing arena. Only the reachable owned graph
  is preserved; unrelated child allocations are reclaimed under §4.6.1.
- **`GlobalEscape`:** this compiler classification means that a value needs a
  region beyond its creating function/scope; it does not by itself mean static
  lifetime. Use a caller/ancestor-owned arena when sufficient, otherwise an
  explicitly owned heap allocation with a defined release policy. Task/shared
  lifetimes must also satisfy the relevant ownership/synchronization contract.

There is no implicit ARC, cycle collector, or runtime reference counting in
this model. A heap is an allocator/lifetime mechanism, not evidence of GC or
RC. Placement/promotion must preserve the entire owned graph, alias relations
and destination lifetime; a raw address does not create ownership. Reset/drop
must not invalidate any still-live value. See `VIR-SPC-0005` for allocator costs
and §4.6.1 for the current implementation boundary.

```vir
func computePipeline(data: [int]) -> [int]:
    var total = 0
    for item in data do
        let scratch = [item, item + 1]
        total = total + scratch[0]
    end                 # scratch does not escape its iteration
    out [total]         # result belongs to the caller; placement is compiler work
end.
```

#### 4.8.6 Interprocedural Optimization & Inlining Cascade (Zero-Cost Abstraction Engine)

To guarantee that fine-grained modular abstractions (getters, math helpers, type wrappers, closures) produce zero runtime overhead, the compiler incorporates the **IPO & Inlining Cascade Engine**:

1. **Inlining Heuristics:**
   - **Leaf Functions ($\le 32$ LIR instructions):** 100% automatically inlined.
   - **Hot Call Sites in Loops (`loop`, `when`):** Inlining budget multiplied by $3\times$.
   - **Single Call-Site (Function called in exactly 1 place):** Always inlined to shrink binary size and eliminate call overhead.
2. **Optimization Cascade Effect:**
   - After inlining completes, the compiler automatically triggers the downstream chain: **Inlining $\to$ SCCP $\to$ SROA $\to$ DAE $\to$ Constant Folding**.
   - Nested function calls, `clamp` boundary checks, and local struct allocations dissolve entirely into scalar constants or direct CPU registers, reducing abstraction cost to **0 ns**.

```vir
# Example: Multi-tier abstraction dissolves completely via IPO Inlining Cascade:
func ipo_clamp(val: i64, min_v: i64, max_v: i64) -> i64:
    if val < min_v do out min_v end
    if val > max_v do out max_v end
    out val
end.

func vec2_add_and_scale(x1, y1, x2, y2, scale):
    let rx = (x1 + x2) * scale
    let ry = (y1 + y2) * scale
    out ipo_clamp(rx + ry, 0, 100)
end.

# Call with constants:
# Compiler collapses entire pipeline into exactly 1 instruction: MOV X0, #80
let val = vec2_add_and_scale(10, 20, 5, 5, 2) # -> 80 (0 ns call overhead!)
```

#### 4.8.7 Polyhedral Loop Optimizations (Tiling, Fusion & Interchange)

To maximize L1/L2 data cache reuse and break through the "Memory Wall", the compiler incorporates the **Polyhedral Loop Optimization Engine**:

1. **Loop Tiling (L1 Cache 32KB/64KB Partitioning):**
   - Automatically decomposes large matrix or array loops into cache-fitting blocks (Tiles) of size $B \times B$, ensuring all data within the tile is completely reused in L1 cache before loading the next tile.
2. **Loop Fusion (Single-Pass Memory Traversal):**
   - Merges adjacent loops iterating over the same memory buffer, halving RAM-to-cache traffic by streaming data through L1 cache in a single pass.
3. **Loop Interchange (Stride-1 Sequential Access):**
   - Swaps outer/inner loop induction variables from `Stride-N` (scattered cache misses) to `Stride-1` (sequential row-major traversal), achieving a 5x–10x speedup in memory scanning.

#### 4.8.8 Hot/Cold Layout Partitioning & Spatial Co-location

Leveraging Vir's static ownership, lifetime inference, and isolate encapsulation, the compiler optimizes data layout:

1. **Hot/Cold Field Partitioning:**
   - Decomposes structs into **Hot Partitions** (tightly packed in L1 cache lines for active computational loops) and **Cold Partitions** (metadata and auxiliary payloads stored in secondary memory to prevent cache pollution).
2. **Spatial Co-location (Zero Second-Access Cache Misses):**
   - Objects sharing ownership and equal lifetimes (e.g. `Order` and `OrderItem`) are contiguous co-located within the **same 64-byte Cache Line** on Arena `X28`.
3. **Automatic AoS $\to$ SoA Transformation:**
   - Transforms Arrays of Structures `[Point(x, y, z)]` into planar Structure of Arrays `[x...]`, `[y...]`, `[z...]` enabling **ARM64 NEON / AVX** 128-bit vector lane streaming.

#### 4.8.9 ARM64 Codegen Tuning, Redundant Load/Store Elimination & NEON Vectorization

To extract maximum execution throughput on modern ARM64 silicon (Apple Silicon M-Series, ARM Neoverse), the compiler incorporates hardware-tuned low-level codegen optimizations:

1. **Instruction Selection & Immediate Folding:**
   - Replaces multi-instruction sequences (`MOV #imm + STR + LDR + OP`) with direct single-cycle ARM64 immediate forms: `AND/ADD/SUB/EOR Xd, Xn, #imm`, eliminating up to 85% of loop ALU instructions.
2. **Redundant Load/Store Elimination:**
   - Automatically detects and eliminates adjacent `STR Xr, [sp, #off]` followed by `LDR Xr, [sp, #off]`, forwarding values directly in registers without touching the stack.
3. **Register Pressure Tuning & Temp Allocation:**
   - Allocates 8 caller-saved temporary registers `X8..X15` for intermediate expression subtrees instead of stack spill slots `[x29, #offset]`.
4. **Instruction Scheduling (Load-to-Use Latency Hiding):**
   - Interleaves independent instructions between `LDR` and its first consumer, hiding the 3–4 cycle CPU load-to-use pipeline stall.
5. **ARM64 NEON 128-bit SIMD Vector Lowering:**
   - Lowers parallelized loops into 128-bit NEON vector instructions on `V0..V31` (`ADD/SUB V0.2D, V1.2D, V2.2D` or `EOR V0.16B, V1.16B, V2.16B`), delivering a 2x–4x arithmetic throughput speedup.

#### 4.8.10 Zero-Cost ABI & Primitive Semantics

To prevent the runtime from silently introducing invisible overhead:

1. **Raw Unboxed Primitives:** All `int, i64, u64, float` types are raw 64-bit scalars stored directly in CPU registers without boxing or type-tagging.
2. **Zero-Stack Tuple Returns:** Functions returning tuples `(a, b)` or `Result` return values directly in register pairs `X0, X1`, eliminating memory allocation.
3. **Leaf Function Frame Stripping:** Leaf functions do not modify `SP` or save `X29/X30`, executing purely in registers and returning in a single cycle.
4. **Flat POD Struct Layout:** Structs are flat, contiguous memory sequences with **0 bytes metadata header**, incurring zero vtable or GC tag overhead.

#### 4.8.11 Inline Bump Arena Fast-Path & ARM64 Addressing Modes

1. **Inline Bump Arena Fast-Path on Pinned Register `X28`:**
   - Within allocation loops, `arena_alloc` calls are inlined into 2 bare instructions (`MOV Xd, X28; ADD X28, X28, #sz`), eliminating 50 instructions of function call overhead and stack frame thrashing.
2. **ARM64 Post-Index & Register-Offset Addressing Modes:**
   - Emits direct single-instruction memory operations: `LDRB Wt, [Xn, Xm]` / `LDRB Wt, [Xn], #1` and `STRB Wt, [Xn, Xm]`.
3. **Register-Resident Loop Induction Variables:**
   - Locks loop induction variables (`hash`, `i`, `mult`, `p`, `count`) inside callee-saved registers `X19..X26` for the entire loop lifecycle, strictly forbidding stack spill traffic inside loop bodies.

#### Borrow checker pipeline position

```
AST → HIR → MIR → ★ Borrow Check ★ → LIR → Optimizer → Codegen
                        │
                        ├── Ownership inference
                        ├── Borrow conflict validation
                        ├── Lifetime analysis
                        └── Drop point insertion
```

(Opcode/pass details: see compiler modules and [`ARCHITECTURE.md`](VIR-SPC-0001_vir_architecture.md). A flat “Q-IR” pipeline is no longer the standard.)

**Compile-time cost:** +5–10% compile time for the borrow check pass. Zero runtime overhead — all checks are resolved at compile time.

---

## 5. Variables & Constants

### 5.1 Variable Declaration

```vir
var counter = 0           # mutable, inferred type
var name: string = "Vir"  # mutable, explicit type
let result = compute()    # immutable binding
```

- `var` — mutable variable
- `let` — immutable binding (cannot reassign after initialization)

**Grouped declaration** — use `var` once, then list members with the unified separator (§1.0):

```vir
var
    x = 10
    y = 20
    z = 30
```

```vir
var x = 10; y = 20; z = 30    # same line → must use ;
```

Same rule as parameter groups (see [§14](#14-parameter-blocks--in--ref--out)).

#### 5.1.1 Declaration-group candidates and assignment resolution

`var`, `let`, or `const` opens an **active declaration mode**. The
keyword-bearing head is an explicit declaration, whether it appears on the
same line as the keyword or after one or more newlines.

After the head, these forms are **binding candidates**:

```ebnf
bare-binding-candidate    := IDENT "=" expression
typed-binding-candidate   := IDENT ":" type ["=" expression]
pattern-binding-candidate := binding-pattern "=" expression
```

Candidates are separated by the unified separator (§1.0). Multiple candidates
on the same line therefore require `;`. Blank lines and comments do not change
declaration mode. **Indentation is formatting only:** changing columns MUST NOT
change group membership, symbol kind, mutability, diagnostics, or runtime
behavior.

Classification is left-to-right and normative:

1. The keyword-bearing head is always a declaration in the current scope. It
   may explicitly shadow an outer binding.
2. A typed or destructuring candidate is declaration-only and inherits the
   active `var`, `let`, or `const` kind. Its ordinary duplicate/shadowing rules
   apply; it is never interpreted as assignment.
3. For a bare `name = expression`, resolve `name` in the lexical environment
   visible at that exact source position.
4. If an accessible symbol is found, the candidate is assignment. Mutability,
   assignable-symbol-kind, ownership, and type rules apply normally.
5. If no accessible symbol is found, the candidate is a declaration inheriting
   the active `var`, `let`, or `const` kind.
6. Once lookup selects assignment, any assignment error is terminal. The
   compiler MUST NOT retry the candidate as a declaration.
7. A candidate classified as assignment does not end the active declaration
   mode; a later unresolved candidate still inherits the active kind.
8. Resolve a new declaration's initializer before introducing that binding,
   then make it visible to later candidates. Later source declarations MUST NOT
   affect an earlier candidate merely because an implementation pre-registers
   symbols.

An active declaration mode ends before:

- another `var`, `let`, or `const` keyword, which starts a new mode;
- a logical statement that is not a binding candidate;
- `end`, `end.`, end of the current block/module context, or end of file.

Compound assignment (`+=`, `-=`, and peers), field assignment, index
assignment, and swizzle assignment are assignment statements, not binding
candidates. They terminate the active declaration mode before being parsed and
never introduce a binding through this rule.

Outside an active declaration mode, bare `name = expression` uses the same
source-position lookup: an accessible symbol selects assignment; if none is
found, Vir declares an implicit mutable `var` in the current lexical scope.
This implicit form never inherits an earlier declaration keyword. A structured
or compound assignment with an unresolved base is an error, not an implicit
declaration.

Consequently a bare reference to an accessible outer binding is assignment,
not shadowing. To create a new binding with that name, use explicit declaration
syntax: a new declaration keyword, or an unambiguous typed/pattern declaration
where that form is allowed.

These layouts are semantically identical:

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

Both declare mutable `a`, `b`, and `c`; `a = 30` assigns the first binding.
The same classification applies to `let` and `const`: unresolved candidates
inherit immutability/compile-time constness, while assignment to an accessible
immutable binding fails without declaration fallback.

Outer assignment and explicit shadowing are distinct:

```vir
func example:
    var outer = 1
    if true do
        let first = 2
        outer = 3       # assignment to the accessible outer var; let mode remains active
        second = 4      # new immutable binding inherited from let
        var outer = 6   # new explicit var group; shadows outer in this block
    end
end.
```

Assignment to an immutable candidate is terminal:

```vir
let first = 1
first = 2           # error: assignment to first; never a new declaration
```

Typed and destructuring candidates are declaration-only; same-line groups use
`;`:

```vir
var
    count: int = 2
    (left, right) = split()

const MIN = 1; MAX = 10
```

### 5.2 Constants

```vir
const PI = 3.14159
const MAX_SIZE = 1024
const BANNER = "Hello Vir"
```

Constants use `=` for the value (same as variables). They are evaluated at compile time and cannot be reassigned.

### 5.3 Module-level State

```vir
var
    counter: int;
    mode: string;
```

Module-level variables are accessible by all functions within the module. Use `share` to expose them to other modules.

**`var` groups use the unified separator (§1.0):** `;` or newline between
members. Group candidates, boundaries, assignment classification, and
indentation independence follow §5.1.1.

```vir
var
    counter: int
    mode: string
```

### 5.4 Reassignment

```vir
var x = 5
x = x + 1         # reassign
x = compute(x)    # reassign with function result
```

Bare reassignment uses the source-position lookup in §5.1.1. A visible binding
is assigned; an immutable or non-assignable target produces a terminal error.
If no binding is visible and no declaration mode is active, the simple bare
form introduces an implicit mutable `var` in the current lexical scope.

---

## 6. Functions

### 6.1 Basic Function

```vir
func add(a, b):
    out a + b
end.
```

- `func <name>(<params>):` — defines a function
- `out` — **one meaning: send a result outward.** Only the **destination** changes, not the keyword’s sense:
  - `out <expr>` in a function body → return value (replaces `return`)
  - `out` parameter group (§14) → write results into caller-facing output slots
  - `out <expr>` inside `map` (§20) → put an element into the result array
- `end.` — closes the function body (definition block)

This is **keyword reuse with a unified semantic**, not three unrelated meanings of `out`.

### 6.2 Typed Parameters — exactly two forms

Both **paren `()`** and **`in` / `ref` / `out` group blocks** are valid — developers choose. The language does **not** require one form.

**Vir source convention** (`virc_*.vri`, aligned stdlib): keep it readable — prefer `()` for **1–2 parameters**; use an `in` block for **≥ 3 parameters**. Style only; the other form is not a compile error.

**Wrong** — do not put the group keyword `in` inside `()` (`in` is the default; nobody writes `in` in parentheses):

```vir
# WRONG
func add(
    in
        a: Int;
        b: Int
):
    out a + b
end.
```

**Correct — form 1: parentheses `()`** — list in parens; `;` (multi-line) or `,` (one line). **`ref`** before a parameter name is allowed (by-reference). Do not write `in` inside `()`.

```vir
func add(
        a: Int;
        b: Int
) -> Int:
    out a + b
end.

func increment(ref x: Int):
    x = x + 1
end.

func swap(ref a: Int, ref b: Int):
    var tmp = a
    a = b
    b = tmp
end.
```

Shorthand (pass-by-value default — no `in`):

```vir
func add(a, b):
    out a + b
end.

func add(a: Int, b: Int) -> Int:
    out a + b
end.
```

**Correct — form 2: `in` / `ref` / `out` blocks** — `func name:` then groups **outside** parens (see §14). Here `in` is useful (multi-param groups / split from `ref`/`out`):

```vir
func add:
    in
        a: Int;
        b: Int

    out a + b
end.
```

### 6.3 Multi-parameter

Three or more parameters — Vir’s own sources use an `in` block (user code may still write `func clamp(value, lo, hi):`):

```vir
func clamp:
    in
        value
        lo
        hi
    if value < lo do
        out lo
    end
    if value > hi do
        out hi
    end
    out value
end.
```

### 6.4 Named Arguments

Unified separator (§1.0): `;` or newline between named args. Same line → `;` required.

**Style:** a few short args → **one line** with `;`. Break lines only for long lists / per-arg comments — then put `;` after each arg (except the last); bare newlines are legal but harder to read.

```vir
sum(a = 5; b = 10)

# long / annotated
sum(
    timeout = 30;
    retry = true;
    path = "/tmp/out"
)
```

**Do not confuse with entity field initializers.** These are two different grammars — by design:

| | Entity / literal | Function call (named-arg) |
|--|------------------|---------------------------|
| Meaning | Initialize a **field** | Bind **argument → parameter** |
| Syntax | `IDENT : expr` | `IDENT = expr` |
| List | field list → `,` | argument list → separator §1.0 (`;` \| `NEWLINE`) |
| Example | `User(name: "A", age: 30)` | `f(a = 1; b = 2)` |

```text
field_initializer := IDENT ":" expr     # name → field value association
named_argument    := IDENT "=" expr     # pass value to a parameter
```

`:` is association (same family as `x: Int`, `name: "Alice"`).  
`=` is assigning/passing a value to a parameter (`timeout = 10`).  
Treating both as one “named assignment” merges two distinct concepts and wrongly concludes inconsistency.

Canonical: `VIR-SPC-0018` §6.4.

### 6.5 Declaration Order

Function definitions in a source unit are collected independently of source
order. A call may refer to a function defined later without a separate forward
declaration. Bodyless foreign declarations use the fully typed `extern func`,
`extern from ... func`, or binding forms defined in §15.

### 6.6 Higher-Order Functions

Functions can be passed as values:

```vir
func double(x):
    out x * 2
end.

func apply(f, value):
    out f(value)
end.

func main:
    var f = double        # typed function value
    print f(5)            # → 10
    print apply(double, 7) # → 14
end.
```

### 6.7 Recursion

```vir
func factorial(n):
    if n <= 1 do
        out 1
    end
    out n * factorial(n - 1)
end.
```

### 6.8 Scope Guards (ensure / revert)

See [§13 Error Handling](#13-error-handling--throw--ensure--revert).

---

## 7. Entity & Packed Entity

### 7.1 Entity (struct)

```vir
entity User:
    name: string
    age: int
end.
```

**Creating an instance:**

```vir
var u = User(name: "Alice", age: 30)
print u.name          # field access
u.age = 31            # field assignment
```

This is a **field initializer** (`name: expr`), not a named argument. See the distinction from `f(a = 1)` in §6.4.

**Internal layout:** Arena-allocated, fields addressed by slot index.

### 7.2 Method

Vir has a `method` keyword for defining functions bound to an entity. Methods receive the entity instance as an implicit `this`:

```vir
entity User:
    name: string
    age: int

    method greet:
        print("Hello, $this.name")
    end

    method birthday:
        this.age = this.age + 1
    end
end.

var u = User(name: "Alice", age: 30)
u.greet()              # calls method — prints "Hello, Alice"
u.birthday()           # mutates u.age → 31
```

`method` is an entity-member declaration, not a module-level declaration. A
member method closes with `end`; the owning entity closes with `end.`. A
module-level extension uses `func` with an explicit first receiver parameter
and may be called through UFCS. Module-level `method` is invalid.

The focused declaration contract, including ownership, implicit `this`, and
terminators, is normative in `VIR-SPC-0022`.

**Additionally**, standalone functions can be called as methods via UFCS (see [§11 UFCS](#11-ufcs--uniform-function-call-syntax)). Member access and calls are distinguished syntactically: `x.foo` is always field access, while `x.foo(args)` is a call. When the compiler sees `x.foo(args)`:
1. If `foo` is a `method` of the entity type → method call (implicit `this`)
2. If `foo` is a **callable field** (field of structural function type) → indirect call via field value
3. If `foo(x, args)` exists as a standalone function → UFCS call
4. Otherwise → compile error

### 7.3 Packed Entity

A `packed entity` guarantees contiguous memory layout with no padding, suitable for FFI interop, memory-mapped I/O, and binary protocols.

```vir
packed entity Vec2:
    x: int
    y: int
end.

packed entity TCPHeader:
    src_port: u16
    dst_port: u16
    seq_num: u32
    ack_num: u32
    flags: u16
end.
```

| Property | `entity` | `packed entity` |
|----------|----------|-----------------|
| Memory layout | Arena slots | Contiguous, no padding |
| Field access | Slot index | Byte offset |
| Alignment | Platform-dependent | 1-byte aligned |
| Use case | General purpose | FFI, mmap, hardware |
| `sizeof` | Runtime | Compile-time (`Σ field_sizes`) |

**Usage is identical to regular entity:**

```vir
var v = Vec2(x: 3, y: 4)
print v.x                 # → 3
```

---

## 8. Enum & Tagged Union

Vir supports both fieldless enums (unboxed integer values) and payload enums (tagged unions).

### 8.1 Fieldless Enum

```vir
enum Color:
    Red
    Green
    Blue
end.

enum Priority:
    Low
    Medium
    High
end.
```

**Access:**

```vir
var c = Color.Red
if c == Color.Green do
    print("Go!")
end
```

Enum values are integer constants starting from 0.

### 8.2 Tagged Union / Payload Enum

An enum with at least one payload-bearing variant is a tagged union. Variants may carry one or more typed fields and may use generic type parameters.

```vir
enum Option of (T):
    Some(value: T)
    None
end.

enum Result of (T, E):
    Ok(value: T)
    Err(error: E)
end.
```

### 8.3 Construction Syntax

Variants may be constructed in two forms:

1. Qualified with a dot: `Option.Some(42)`.
2. Unqualified: `Some(42)`, only when the variant name is unique in program scope.

`Enum::Variant` is **not valid Vir syntax**. There is no `::` token in the language; the compiler must reject it in every syntactic context.

```vir
let a = Option.Some(10)
let b = Some(20)
let c = Option.None
```

### 8.4 `case` Pattern Matching

Use `case` to destructure tagged-union payloads (full grammar: §21):

```vir
case a
    Option.Some(value):
        print(value)
    Option.None:
        print(0)
    else print(-1)
end
```

- Binder types are inferred from the variant declaration.
- Default arm: `else …` — a **continuation**, **no** colon (not `else:`; see §21).
- Direct `==` or `!=` comparison between payload-bearing tagged-union values is forbidden (`E3043`); use `case` instead.
- Arm boundaries follow the **case-pattern grammar** (`pattern ":"`), not arbitrary `expr:` — so statements inside an arm are not mistaken for new arms (§21.1).

---

## 9. Control Flow

### 9.1 If / Eif / Else

```vir
if x > 10 do
    print x
eif x > 5 do
    print("medium")
else
    print("small")
end
```

- `eif` replaces `elif`/`else if`
- `else` has no colon
- `end` closes the entire `if` / `eif` / `else` chain (control-flow block — not `end.`)

### 9.2 When Loop (while)

```vir
when x > 0 loop
    x = x - 1
end
```

### 9.3 For Range

```vir
for i in 0..10 do
    print i         # prints 0 through 9
end
```

Here `in` is part of the `for` syntax (“iterate in”), **not** the parameter-group section keyword. Distinction from §14 `in`: see the note at the start of §14.

### 9.4 Loop (infinite)

```vir
loop
    if done do
        break
    end
end
```

### 9.5 Loop N (counted)

```vir
loop 5:
    print 7         # prints 7 five times
end
```

**`loop` — one meaning, related loop productions (not an overload):**

In every form, `loop` means: **what follows is repeated.** Differences are in **condition / count**, not in the keyword’s sense.

| Form | Meaning |
|------|---------|
| `loop … end` | Unconditional loop (until `break`) — like `for (;;)` / Rust `loop` |
| `when cond loop … end` | Loop while the condition holds — `when` supplies the condition; `loop` opens the body |
| `loop N: … end` | Repeat exactly N times |

Not treated as a confusing multi-meaning keyword — the same word in related loop grammar rules. Canonical: VI §9.2–9.5.

### 9.6 Break / Skip

```vir
break        # exit the innermost loop
skip         # skip to next iteration (replaces 'continue')
```

---

## 10. Operators

### 10.1 Arithmetic

| Operator | Description | Precedence |
|----------|-------------|------------|
| `^` | Power | 30 |
| `*` | Multiply | 20 |
| `/` | Divide | 20 |
| `%` | Percent (e.g. `10%` = 0.1) — **not** remainder | 18 |
| `mod` | Remainder / modulo (e.g. `7 mod 3` = 1) | 18 |
| `+` | Add | 16 |
| `-` | Subtract | 16 |

> **Note:** Use `mod` for remainder. `%` is the percent operator, not a modulo substitute.

**Scalar power `^` rules:**

- `^` is right-associative: `2^3^2` means `2^(3^2)` and produces `512`.
- With an integer base and exponent, a non-negative exponent produces an
  integer. `x^0` is `1`, including `0^0`. Overflow follows the destination
  integer type's wrapping policy.
- A negative exponent is valid and produces a binary64 `float`, numerically
  equivalent to `1.0 / (x^abs(n))`. The magnitude is evaluated in the
  floating domain so an overflowing intermediate integer power cannot corrupt
  the result.
- `^` (precedence 30) binds tighter than unary prefix operators (`-`, `!`, `&`, `&mut` at precedence 28): `-x^2` means `-(x^2)` and `!x^2` means `!(x^2)`. Right-hand unary exponents (`2^-3`) remain valid because `^` is right-associative and parses a unary exponent operand.
- The exponent may be direct (`2^-3`), parenthesized (`2^(-3)`), a constant,
  or a constant expression. A negative base preserves the sign implied by
  exponent parity: `(-2)^-3 == -0.125`, `(-2)^-2 == 0.25`.
- `0` raised to a negative exponent produces positive infinity under IEEE-754
  division-by-zero behavior. The compiler must handle the full signed exponent
  range, including the minimum value, without overflowing while taking its
  magnitude.
- Missing-operand forms such as `2^`, `^2`, `2^^3`, and `2^-` are syntax
  errors; they are not confused with a valid negative exponent.

### 10.2 Comparison

| Operator | Description | Precedence |
|----------|-------------|------------|
| `==` | Equal | 5 |
| `!=` | Not equal | 5 |
| `?=` | Safe equal (nil-safe) | 5 |
| `?=/=` | Safe not-equal | 5 |
| `>` | Greater than | 6 |
| `<` | Less than | 6 |
| `>=` | Greater or equal | 6 |
| `<=` | Less or equal | 6 |

### 10.3 Logical

| Operator | Description | Precedence |
|----------|-------------|------------|
| `&` | Logical AND (short-circuit) | 3 |
| <code>&#124;&#124;</code> | Logical OR (short-circuit) | 2 |
| `!` | Logical NOT (unary) | 28 |

> **Contextual `&`:** `&` is resolved unambiguously by syntactic context — prefix `&expr` / `&mut expr` (borrow, level 28), type annotation `&T` (§4.8), and binary infix `a & b` (logical AND, level 3; with documented integer compatibility per compiler migration rules).

### 10.4 Bitwise

| Keyword | Description | Precedence |
|---------|-------------|------------|
| `shl` | Shift left | 14 |
| `shr` | Shift right | 14 |
| `and` | Bitwise AND | 12 |
| `xor` | Bitwise XOR | 11 |
| `or` | Bitwise OR | 10 |
| `bnot(x)` | Bitwise NOT (unary, prefix call) | — |
| `__not(x)` | Bitwise NOT — alias of `bnot`, kept for compiler compatibility | — |

### 10.5 Special

| Operator | Description | Precedence |
|----------|-------------|------------|
| `.` | Member access / UFCS call | 40 |
| `?.` | Safe member access | 40 |
| `?` | Existence check | — |
| `:~` | Pattern match | 8 |
| `>>` | Type cast | 26 |
| `as` | Type conversion | 26 |

### 10.6 Assignment

```vir
x = 10               # simple assignment
x = x + 1            # assignment from expression
x += 1               # compound assignment (same as x = x + 1)
x -= 1
```

Compound forms (`+=`, `-=`, …) are valid. Especially used in atomic RMW: `lock x += 1`, `x!! += 1` (§24.4).

---

## 11. UFCS — Uniform Function Call Syntax

Any function can be called using dot-syntax on its first argument. This enables method-like calls without a class system.

### 11.1 Basic UFCS

```vir
func double(val):
    out val * 2
end.

func add_n(val, n):
    out val + n
end.

var x = 10
var a = x.double()           # → double(10) → 20
var b = x.add_n(5)           # → add_n(10, 5) → 15
```

### 11.2 The `this` Keyword

When a function's first parameter is named `this`, it signals the function is designed for UFCS usage:

```vir
func scale(this, n):
    out this * n
end.

func clamp(this, lo, hi):
    if this < lo do out lo end
    if this > hi do out hi end
    out this
end.

var x = 7
print x.scale(3)             # → 21
print x.clamp(0, 10)         # → 7
print 15.clamp(0, 10)        # → 10 (works on literals too)
```

### 11.3 UFCS Chaining

```vir
var result = x.double().add_n(3).clamp(0, 100)
# equivalent to: clamp(add_n(double(x), 3), 0, 100)
```

### 11.4 UFCS on Entity

```vir
entity User:
    name: string
    age: int
end.

func display(this: User):
    print("User: $this.name, age: $this.age")
end.

var u = User(name: "Alice", age: 30)
u.display()                  # → display(u)
```

**Resolution rule:**

| Syntax | Meaning |
|--------|--------|
| `x.foo` | Always **field access** — never calls a function |
| `x.foo()` | Function call — resolved in the order below |
| `x.foo(a, b)` | Function call with args — same resolution |

When the compiler sees `x.foo(args)`:
1. If `foo` is a `method` of the entity type → method call (implicit `this`)
2. If `foo` is a **callable field** (field of structural function type) → indirect call via field value
3. If `foo(x, args)` exists as a standalone function → UFCS call
4. Otherwise → compile error

Method and callable-field selection are terminal by name: an arity or type
failure after either selection is a compile error and MUST NOT fall back to a
lower-priority candidate. A same-named non-callable field is not a call
candidate and MUST NOT prevent step 3. See `VIR-SPC-0023`.

Step 2 enables event-driven patterns where entity fields store callbacks:

```vir
entity Button:
    label: string
    on_click: func()        # typed function-value field
end.

func handle_click:
    print("clicked!")
end.

var btn = Button(label: "OK", on_click: handle_click)
btn.on_click()              # step 2 → indirect call via field value
```

> **Note:** `btn.on_click` (no parens) is still a field access — it reads the typed function value. `btn.on_click()` (with parens) **calls** that value and passes only the arguments written inside the parentheses. Callable-field dispatch does not inject `btn` as an implicit receiver.

Only a field declared with a structural function type, `func(P...) -> R` or its no-result form `func(P...)`, is callable. The raw `ptr` type is an opaque address and is never implicitly callable or implicitly convertible to a function type. Vir 2.1 defines no raw-address-to-callable conversion. A future FFI facility for such conversion must use explicit unsafe syntax and declare the complete function signature, ABI/calling convention, provenance, and lifetime constraints.

### 11.5 Field vs Function — No Ambiguity

Parentheses are the **sole** disambiguator between field access and function calls:

```vir
entity User:
    name: string
end.

func name(this: User) -> string:
    out "display: $this.name"
end.

var u = User(name: "Alice")
print u.name               # → "Alice"              (field access — no parens)
print u.name()             # → "display: Alice"     (UFCS call  — has parens)
```

This means a field and a function can share the same identifier without conflict. The compiler **never** guesses — `x.foo` is always a field, `x.foo()` is always a call.

**UFCS resolution and callable shadowing.** For `receiver.member(args)`, the
compiler MUST try an entity method, then a structural callable field, then an
eligible visible free function. A non-callable field MUST NOT prevent the free
UFCS step. Once a method or callable field is selected by name, any
argument-count, type, ownership, or other call-check failure MUST be reported;
the compiler MUST NOT fall back to a lower-priority candidate.

Adding an entity method or callable field MAY redirect an existing free UFCS
call. Changing a same-named field from a data type to a structural function
type MAY do the same. These are potentially source-breaking API changes. To
explicitly select a free function, callers SHOULD use
`member(receiver, args)`, with module qualification when necessary. The full
normative contract is `VIR-SPC-0023`; entity method declarations are specified
by `VIR-SPC-0022`.

---

## 12. String Interpolation

Vir supports inline string interpolation using the `$` prefix inside double-quoted strings.

### 12.1 Variable Interpolation

```vir
var name = "World"
print("Hello $name")             # → Hello World
```

### 12.2 Property Interpolation

```vir
var user = User(name: "Alice", age: 30)
print("Name: $user.name")        # → Name: Alice
```

### 12.3 Expression Interpolation

```vir
var price = 100
print("VAT: $(price * 10 / 100)")       # → VAT: 10
```

### 12.4 Escape Dollar Sign

```vir
print("Price: $$100")            # → Price: $100
```

### 12.5 Summary

| Type | Syntax | Example | Output |
|------|--------|---------|--------|
| Variable | `$var` | `"Hello $name"` | `Hello World` |
| Property | `$obj.prop` | `"User: $user.id"` | `User: 42` |
| Expression | `$(expr)` | `"Sum: $(a + b)"` | `Sum: 15` |
| Escape | `$$` | `"Price: $$100"` | `Price: $100` |

**Internal mechanism:** The lexer splits interpolated strings into `InterpStart`/`InterpEnd` tokens around identifier/expression tokens. The IR lowers them to a chain of `StrCat` operations, auto-wrapping integer values with `i_to_str()`.

### 12.6 Lexer Boundary Rules

The `$` interpolation is **not** greedy. The lexer consumes only what the grammar defines:

| Pattern | Lexer consumes | Example | Result |
|---------|---------------|---------|--------|
| `$ident` | One identifier (letters, digits, `_`) | `"val: $x"` | value of `x` |
| `$ident.ident` | Identifier + `.` + identifier (one dot-chain) | `"name: $user.name"` | field access |
| `$ident.ident.ident` | Up to N dot-chains | `"$a.b.c"` | nested field |
| `$(expr)` | Everything inside `()` as an expression | `"$(list[0])"` | element access |
| `$ident[...]` | **NOT consumed** — `[` stops the lexer | `"val: $list[0]"` | ❌ literal `[0]"` |

**Rule:** The `$` short form stops at the **first non-identifier, non-dot** character. Square brackets `[`, operators, and spaces are **not** consumed. For array indexing, dict access, or complex expressions, use the `$(...)` form:

```vir
var list = [10, 20, 30]
print("Bad:  $list[0]")          # → prints list value + literal "[0]"
print("Good: $(list[0])")        # → prints "10"

var m = ["a": 1]
print("Bad:  $m[a]")             # → prints m value + literal "[a]"
print("Good: $(m[\"a\"])")       # → prints "1"
```

**Summary:** `$ident` and `$ident.prop` are convenience shortcuts. For **anything more complex** (indexing, arithmetic, method calls), use `$(expr)`.

---

## 13. Error Handling — throw / ensure / revert

Vir uses a function-local error model with three keywords:

| Keyword | Role | Analogous to |
|---------|------|-------------|
| `throw` | Raise an error, abort normal flow | `throw` (Java), `panic!` (Rust) |
| `ensure` | Code that **always** runs when leaving a function | `defer` (Go), `scope(exit)` (D) |
| `revert` | Code that runs **only** when `throw` occurs | `catch` (Java), `scope(failure)` (D) |

### 13.1 throw

```vir
func safe_div(a, b):
    if b == 0 do
        throw 1               # error code 1 = division by zero
    end
    out a / b
end.
```

Without `revert`/`ensure` in the function, `throw` terminates the process (emits ARM64 `BRK #1`).

### 13.2 ensure — Always Execute on Exit

```vir
func process_file(path):
    var fd = open(path)
    # ... work with file ...
    print 42
ensure
    close(fd)                  # always runs, even after throw
end.
```

**Output:** `42` then `close(fd)` executes.

`ensure` is the last block before the function’s `end.`. It runs on both normal exits and thrown errors.

### 13.3 revert — Execute Only on Error

```vir
func transfer(from, to, amount):
    withdraw(from, amount)
    deposit(to, amount)
ensure
    log("transfer completed or rolled back")
revert
    refund(from, amount)       # only runs if throw occurred
end.
```

### 13.4 Combined Flow

```vir
func example:
    # body code runs here
    if bad_condition do
        throw 42
    end
    print("success")
ensure
    print("cleanup")           # always runs
revert
    print("error handler")     # runs only on throw
end.
```

**Execution order:**

| Scenario | Flow |
|----------|------|
| Normal exit (no throw) | body → ensure → return |
| Throw exit | body → throw → revert → ensure → return |

### 13.5 Error Value — `erx`

The thrown value is stored in the `erx` error register. The `revert` block can read it:

```vir
func compute(x):
    if x < 0 do
        throw 1        # negative input
    end
    if x > 1000 do
        throw 2        # overflow
    end
    out x * x
revert
    # erx contains 1 or 2
    print("Error occurred: $erx")
end.
```

### 13.6 Error Types and Convention

`throw` transmits a single integer value (stored in a dedicated register: ARM64 X19, x86-64 r12). Vir does not have exception objects — errors are **numeric codes**.

**Pattern 1: Error codes only (bare-metal safe)**

```vir
const ERR_NONE      = 0
const ERR_DIV_ZERO  = 1
const ERR_OVERFLOW  = 2
const ERR_NOT_FOUND = 100
const ERR_IO        = 101

func safe_div(a, b):
    if b == 0 do
        throw ERR_DIV_ZERO
    end
    out a / b
revert
    # error register == ERR_DIV_ZERO
    print("division error")
end.
```

**Pattern 2: Error entity + out parameter (rich errors)**

For functions that need to carry a message or context alongside the code:

```vir
entity Error:
    code: int
    message: string
end.

func parse_config(path: string):
    out result: Config;
        err: Error

    if !file_exists(path) do
        err = Error(code: ERR_NOT_FOUND, message: "file not found: $path")
        throw ERR_NOT_FOUND
    end
    # ... parse ...
end.
```

**Pattern 3: Module-level error (shared state)**

```vir
var last_error: Error

func safe_div(a, b):
    if b == 0 do
        last_error = Error(code: 1, message: "division by zero")
        throw 1
    end
    out a / b
end.
```

**Why integer only?** — Keeps `throw`/`revert` simple and zero-cost on bare-metal. The error code occupies a single register. Additional context is passed via `out` parameters or module-level variables — no heap allocation required for error handling.

| Code range | Convention |
|-----------|-----------|
| 0 | No error |
| 1–99 | Application logic errors |
| 100–199 | I/O errors |
| 200–255 | System/hardware errors |

### 13.7 try / revert — Local Error Handling with Compensation

`try:` creates a **local error boundary** inside a function body. Each `try` block has its own `revert` section for local compensation. Additional features: **timeout**, **isolate**, **retry**, **rethrow**, and **emit** for structured logging.

**Basic structure:**

```vir
try:
    # risky operations
revert
    # local compensation / recovery
end
```

The canonical terminal statements in a local `revert` are described by:

```text
local_revert_transfer := retry | rethrow
```

Both statements are valid only inside the local `revert` of an enclosing `try` and terminate their control-flow path. `retry` restarts that exact `try` after the documented `isolate` restoration. `rethrow` preserves the current `erx` value and propagates it to the next enclosing compensation boundary, or to the function-level `revert` when no outer local boundary exists. Code after either statement on the same path is unreachable.

For source compatibility throughout Vir 2.x, implementations may accept the legacy two-token spellings `resume retry` and `resume revert`. When accepted, they must emit a stable deprecation diagnostic, must interpret them exactly as `retry` and `rethrow`, and formatters and generators must emit only the canonical forms. Removal is permitted no earlier than Vir 3.0.

**With `timeout` — automatic abort after duration:**

```vir
try(timeout: 5s):
    download_large_file()
revert
    emit LOG_ERROR("Download timed out or failed: $erx")
    rethrow
end
```

The `timeout` parameter is optional. If the operation exceeds the specified duration, the try block is aborted and the local `revert` runs with a timeout error code in `erx`.

**`retry` — restart the current try block:**

If the local `revert` determines the error is recoverable, `retry` restarts the `try` block from the top. Use a counter to prevent infinite loops.

**⚠ Dirty state warning:** Vir has no transactional memory. Variables modified before the `throw` inside `try:` **retain their mutated values** when `retry` restarts the block. The developer **must** reset any dirty state inside the local `revert` before calling `retry`. Failure to do so means the retry runs on corrupted/partial data.

```vir
var retry_limit = 3

try(timeout: 5s):
    connect_to_server()
revert
    retry_limit -= 1
    if retry_limit > 0 do
        retry           # restart this try block
    end
    rethrow              # give up — propagate to function revert
end
```

**Best practice — clean up before retry:**

```vir
var retry_limit = 3;
    partial_result = 0

try:
    partial_result = step_one()   # modifies partial_result
    step_two(partial_result)      # may throw
revert
    partial_result = 0            # ← MUST reset dirty state before retry
    retry_limit -= 1
    if retry_limit > 0 do
        retry
    end
    rethrow
end
```

The compiler emits a **warning** if `retry` is used and the `revert` block does not reassign any variable that was modified inside the `try` body. This is a best-effort heuristic, not a guarantee — complex control flow may require manual auditing.

**`isolate` — automatic snapshot & restore:**

**Isolation** = create an **execution context independent** of the current context.

Both `isolate` forms share that root; they differ in the **attached policy**:

| Form | Syntax | Execution context + |
|------|--------|---------------------|
| Block `isolate` | `isolate: … end` | **sandbox policy** (VI §25.5; security sandbox) |
| `try(isolate:)` | `try(isolate: […]):` | **snapshot / retry policy** (this section) |

`try(isolate:)` declares external variables the compiler automatically **snapshots onto the stack** on `try` entry and **restores** before each `retry`. This eliminates manually resetting dirty state in `revert`.

Canonical: `VIR-SPC-0018` §13.7 / §25.5.

```vir
try(isolate: [retry_limit, partial_result]):
    partial_result = step_one()
    step_two(partial_result)
revert
    retry_limit -= 1
    if retry_limit > 0 do
        retry       # partial_result auto-restored to its pre-try value
    end
    rethrow
end
```

Can be combined with `timeout`:

```vir
try(timeout: 5s, isolate: [retry_limit]):
    connect_to_server()
revert
    retry_limit -= 1
    if retry_limit > 0 do
        retry
    end
    rethrow
end
```

**Semantics:**
- **On `try` entry:** snapshot values of all `isolate`-listed variables are pushed to the enclosing stack frame (copy semantics; for Move types only the header/pointer is copied — heap contents are *not* rolled back).
- **On `retry`:** listed variables are **restored** from snapshot before the `try` body restarts. The snapshot is kept for subsequent retries.
- **On normal exit or `rethrow`:** snapshot is discarded.
- Variables **not** in the `isolate` list are unaffected — their mutations remain live.

**Compile-time dirty state detection (W302):**

If the compiler detects that a variable is:
1. Declared **outside** the `try` block
2. **Mutated** inside the `try` body (assigned, `+=`, `-=`, etc.)
3. In a block that uses `retry`
4. **Not** listed in `isolate`
5. And **not** reassigned in the `revert` block

→ The compiler emits a **W302 warning**:

```
Warning W302: Variable 'retry_limit' is mutated before retry.
  State may be dirty. Use isolate: [retry_limit] or reset manually in revert.
```

**`rethrow` — propagate to function-level revert:**

`rethrow` inside a local `revert` block escalates the error to the function-level `revert`. This implements the **Saga compensation pattern** — each level cleans up locally, then propagates upward.

**`emit` — structured event logging:**

`emit` sends a structured event/log. The argument is an event constructor with a message string. Events are compile-time typed; the runtime decides routing (console, file, telemetry).

```vir
emit LOG_INFO("message")
emit LOG_ERROR("error: $erx")
emit LOG_CRITICAL("system failure")
```

**Comprehensive example — leveled try blocks (Saga pattern):**

```vir
func sync_satellite_data:
    var retry_limit = 3;
        connection = none;
        data_buffer = none

    # Level 1: Connect
    try(timeout: 5s):
        emit LOG_INFO("Connecting to satellite...")
        connection = open_satellite_link()
    revert
        emit LOG_ERROR("Connection failed (error $erx)")
        retry_limit -= 1
        if retry_limit > 0 do
            retry
        end
        rethrow
    end

    # Level 2: Fetch data
    try(timeout: 10s):
        emit LOG_INFO("Fetching telemetry data...")
        data_buffer = fetch_telemetry(connection)
    revert
        emit LOG_ERROR("Fetch failed (error $erx)")
        close_satellite_link(connection)
        rethrow
    end

    # Level 3: Write to storage
    try:
        emit LOG_INFO("Writing data to storage...")
        write_storage(data_buffer)
    revert
        emit LOG_ERROR("Write failed (error $erx)")
        rethrow
    end

    emit LOG_INFO("Sync complete.")

revert
    emit LOG_CRITICAL("sync_satellite_data failed, rolling back...")
    rollback_all_changes()

ensure
    if connection != none do
        close_satellite_link(connection)
    end
    if data_buffer != none do
        free_buffer(data_buffer)
    end
    emit LOG_INFO("Resources released.")
end.
```

**`erx` — Error Register:**

The `erx` keyword reads the current error code (the value passed to `throw`). Available inside `revert` and `ensure` blocks (both local and function-level).

**Semantics summary:**

| Construct | Where | Behavior |
|-----------|-------|----------|
| `try: ... revert ... end` | Inside function body | Error boundary with local compensation |
| `try(timeout: T): ...` | Inside function body | Error boundary with automatic timeout |
| `try(isolate: [x, y]): ...` | Inside function body | Auto-snapshot vars on entry; restore on `retry` |
| `retry` | Inside local `revert` | Restart the current try block |
| `rethrow` | Inside local `revert` | Propagate error to function-level revert |
| `revert` | End of function | Runs only when error propagates via `rethrow` or `throw` |
| `ensure` | End of function | Always runs on function exit |
| `emit` | Anywhere | Structured event/log emission |
| `erx` | revert / ensure | Reads the thrown error code |

**Execution flow:**

| Scenario | Flow |
|----------|------|
| try succeeds | try body → code after try end → ensure → return |
| try throws + retry | try body → throw → local revert → retry → try body (restart) |
| try throws + retry (isolate) | try body → throw → local revert → retry → **restore snapshots** → try body (restart) |
| try throws + rethrow | try body → throw → local revert → rethrow → function revert → ensure → return |
| try timeout | timeout fires → local revert (erx = timeout code) |
| throw outside try | body → throw → function revert → ensure → return |

---

## 14. Parameter Blocks — in / ref / out

Vir has **exactly two** parameter declaration forms — free choice, neither required.

Canonical rules follow the Vietnamese spec (`VIR-SPC-0018` §6.2, §14).

| Form | Signature | Inside `()` / blocks |
|------|-----------|----------------------|
| **1. Parentheses** | `func name(…):` | **`ref name` allowed**; do **not** write `in` (pass-by-value is default). `out` uses group-block form. |
| **2. Group blocks** | `func name:` | `in` / `ref` / `out` before the body |

**Vir source style:** ≥ 3 parameters → form 2 (`in`); 1–2 → form 1 is usually finer. See §6.2.

Default is pass-by-value. `ref` is by-reference (allowed in both `()` and group blocks).

**`in` is not a confusing overload:** the same token appears in **two different productions**; parser and readers disambiguate from the preceding context:

| Role | Example | Kind |
|------|---------|------|
| **Section keyword** | `func add:` then `in` / `a: Int` | Opens the input-parameter group |
| **Part of `for`** | `for x in range do` | “iterate in” a collection/range (§9.3) |

```text
func … → in …     # section
for  … → in …     # for grammar
```

No production forces the parser to guess between the two. Like many languages reusing keywords across productions (Python `import` / `in`, SQL `IN`, …). **Not treated as a syntax inconsistency.**

### 14.1 Form 1 — parentheses `()`

```vir
func add(
        a: Int;
        b: Int
) -> Int:
    out a + b
end.

func add(a: Int, b: Int) -> Int:
    out a + b
end.

# ref inside () — valid
func increment(ref x: Int):
    x = x + 1
end.

func swap(ref a: Int, ref b: Int):
    var tmp = a
    a = b
    b = tmp
end.
```

### 14.1.1 Trailing Default Arguments

Named function and entity-method declarations may provide trailing by-value
parameters with explicit default expressions using `= expression`. The rule
also applies when a named free function is selected through UFCS. Defaults
belong to the resolved declaration, not to the parameter's type.

```vir
func connect(host: string, port: int = 8080):
    # ...
end.

connect("localhost")          # supplies the declared default 8080
connect("localhost", 9000)    # default is not evaluated
```

#### Invariants & Semantic Rules
1. **Declaration and arity.** A parameter is optional only if its declaration
   contains `= expression`. Defaulted parameters MUST form a contiguous suffix;
   a required parameter after one is rejected (`E3053`). `ref` and `out`
   parameters MUST NOT have defaults (`E3055`). Omitting a required argument
   is an error. No zero/null/type-derived default or `Default` trait is implied.
2. **Declaration-scope binding.** Resolve every name in a default expression
   in the declaration's lexical/module environment, using ordinary visibility
   rules. Preserve those symbol identities through imports, specialization and
   lowering; do not re-resolve text in the caller's scope. Caller shadowing MUST
   NOT change a default's meaning. Formal value parameters, including earlier
   parameters, and implicit `this` are not in default-expression scope in this
   revision; referring to them is a declaration error. Declaration-visible
   generic type parameters remain subject to the normal generic constraints.
3. **Evaluation time and order.** Evaluate the callee/receiver once under the
   ordinary call rules, then explicit argument expressions in source order,
   then omitted defaults in parameter order. Each needed default is evaluated
   exactly once per call, before entering the body. An explicit argument
   suppresses its default completely. A default is not evaluated once at
   declaration time, cached between calls, or implicitly made `precomp`.
4. **Typing, effects and failure.** Type-check defaults at the declaration
   under its generic constraints and validate the instantiated argument types.
   Use normal Copy/move/borrow/lifetime rules. Omission MUST NOT introduce a
   clone or lifetime extension beyond ordinary argument-passing semantics, or
   permit repeated moves from the same owner. Side effects and errors follow ordinary
   expression/call rules. If argument/default evaluation fails, do not evaluate
   subsequent defaults or enter the body; clean up already-created temporaries
   and propagate the error normally. Evaluation order does not waive ownership.
5. **Generics and call selection.** Select the callee using the normal rules
   before applying defaults. Infer generic arguments from explicit type
   arguments, receiver and explicit value arguments under the existing generic
   contract. Omitted defaults MUST NOT guess an otherwise unresolved type
   parameter or introduce overload ranking. An unresolved required type is a
   diagnostic. A default cannot rescue an invalid higher-priority method call.
6. **Named calls, methods and UFCS.** When named arguments are supported by the
   ordinary call grammar, map explicit arguments to parameters before deciding
   which defaults are needed; the same evaluation order applies. For methods,
   implicit `this` supplies the receiver; for free UFCS, the receiver supplies
   argument zero. Neither may be omitted or supplied by a default. Normalize
   written arguments and defaults to the selected declaration's full signature.
7. **Function values and ABI.** There is one callable identity and one full-arity
   ABI signature. Defaults are not part of structural `func(P...) -> R` types
   and do not travel with a function value, alias variable or callable field.
   Indirect/function-value calls MUST supply every argument, even if their
   current target originated from a declaration with defaults. Named imported
   declarations may use defaults only when resolved declaration/default
   metadata is available; missing metadata requires a diagnostic for omission,
   not guessed defaults or caller-scope lookup. This revision adds no automatic
   partial-application wrapper, overload or abbreviated FFI entry point.

For example, a declaration-visible `defaultValue` remains bound to that symbol
even when the caller declares another `defaultValue`. If the declaration-visible
symbol is mutable, its value is read at the required call-time evaluation, not
captured as a constant. A default enum value is written with ordinary qualified
syntax such as `OperationMode.Preserve`; declaration defaults are not contextual
call-argument selector positions under §14.1.2.

**Conformance boundary (2026-11-12).** Existing literal-default tests establish
basic arity normalization, not the complete contract above. The current caller-
context AST materialization in `ast_to_mir/calls.vri` permits caller shadowing
to change a default. That is pending conformance work, not declaration-scope
semantics. `VIR-ISS-0015` remains open for scope/effect/ownership/import/indirect-
call and target verification; historical `VIRC-ISS-0062` evidence is narrower.

### 14.1.2 Contextual Typed Operation Selectors

Contextual selectors are a spelling convenience for existing nominal enum
values, not a separate type, global constant facility or overload mechanism.
At a call-argument position with a uniquely known expected enum type, an
otherwise unresolved bare identifier may name a visible zero-payload variant
of that type. This applies to ordinary, method, free-UFCS and structural
function-value calls when their parameter signature is known.

```vir
enum OperationMode:
    Swap
    Preserve
end.

func readMode(operation: OperationMode) -> int:
    out operation as int
end.

readMode(swap)       # resolves to OperationMode.Swap when no lexical swap exists
readMode(OperationMode.Preserve)    # ordinary explicit qualification
```

#### Invariants & Resolution Contract
1. **Resolve the call first.** Apply `VIR-SPC-0023` method/callable-field/free-UFCS
   priority and terminal failure rules, or determine the structural call
   signature. Obtain the parameter type after receiver normalization and any
   generic substitution supported by ordinary inference. Factory results,
   member accesses and chained receivers use their resolved types. Scanning
   unrelated same-named methods is not callee resolution.
2. **Ordinary binding wins.** Perform normal lexical/module identifier lookup
   first, including imports. A resolved variable, constant, parameter or other
   ordinary binding keeps its ordinary meaning. If that value has the wrong
   type, report the error; do not retry it as a selector. Names such as `swap`
   remain available for variables, fields, methods and functions.
3. **One nominal expected type.** Fallback is available only for a concrete,
   uniquely determined enum type, including a resolved nominal generic enum
   instantiation. Never search all enum types to infer an unresolved generic
   parameter or choose an overloaded callee from the selector spelling. With
   no usable expected type, require ordinary binding or explicit qualification.
4. **Visible zero-payload members.** Consider only variants of that expected
   enum visible under the existing module/enum export rules. Importing the
   expected type need not inject variant names into ordinary scope. This rule
   grants no access to otherwise hidden declarations. A payload-bearing
   variant requires its ordinary explicit constructor and payload expressions;
   bare selector syntax MUST NOT synthesize zero/uninitialized payloads.
5. **Deterministic matching and ambiguity.** Compare the bare spelling with
   each visible zero-payload variant using exact equality or ASCII case-folded
   equality (only `A`–`Z` fold to `a`–`z`; other bytes stay unchanged). Count
   distinct matching members once each. Exactly one match succeeds; zero is an
   unknown selector and more than one is ambiguous. Exact spelling does not
   break a case-fold collision: an enum containing `North` and `NORTH` makes
   bare `north`, `North` and `NORTH` ambiguous. Never choose the first declaration.
6. **Qualification and other contexts.** Ordinary qualified `EnumType.Variant`
   syntax is case-sensitive and selects that declared member without contextual
   case folding; it also avoids lexical shadowing. Payload constructors retain
   the existing enum syntax. Outside call-argument positions, including default
   declarations, initializers and `out`, this revision adds no bare-selector
   fallback. Use ordinary binding or qualified enum values there. Qualified
   values may be stored, returned or matched under the ordinary enum contract.
7. **Representation and diagnostics.** Lower a successful selector as the
   ordinary typed enum construction, preserving nominal identity, tag, layout
   and ABI (including tagged-union layout where applicable). It is not a new
   string protocol, serialization format or implicit FFI integer conversion.
   Diagnostics MUST be source-located and distinguish missing expected type,
   unknown member, ambiguity and required payload; ambiguity should name the
   competing qualified members. Missing support must not pick a magic tag.

**Conformance boundary (2026-11-12).** The current resolver returns the first
case-insensitive match and has incomplete receiver-type discovery. It therefore
does not satisfy the ambiguity/receiver contract above. Four basic fixtures
do not establish imported/generic/indirect/payload coverage. `VIR-ISS-0016` and
the compiler work identified by `VIRC-ISS-0063` require further verification.

**Wrong** — `in` inside `()` (redundant and not paren-form syntax):

```vir
# WRONG
func add(
    in
        a: Int;
        b: Int
):
    out a + b
end.
```

### 14.2 Form 2 — `in` / `ref` / `out` blocks

`func name:` (no parameter list in `()`). Each keyword opens a group. Members use the unified separator (§1.0): `;` or newline. **End of group** = next group keyword (`ref` / `out` / …) or the function body — not “a line without `;`”.

```vir
func process_data:
    in
        path: String
        timeout: Int
        retry: Bool
    ref buffer: Array
    out
        status: Bool
        error: String

    # function body here
end.
```

```vir
func process_data:
    in  path: String;
        timeout: Int;
        retry: Bool
    ref buffer: Array
    out status: Bool;
        error: String

    var fd = open(path)
end.
```

```vir
func increment:
    ref x: Int

    x = x + 1
end.

func swap:
    ref a: Int;
        b: Int

    var tmp = a
    a = b
    b = tmp
end.
```

**Compiler safety** (form 2): Groups end at keywords; a bare identifier line that is not a valid continuation is an orphan. Checks:

| Check | Condition | Diagnostic |
|-------|-----------|------------|
| **Orphan parameter** | Bare identifier line not in an open group and without `in`/`ref`/`out` | **Error:** "parameter `X` has no group" |
| **Empty group** | `in`/`ref`/`out` with no parameters before the next group or body | **Error:** "empty parameter group `ref`" |
| **Type mismatch hint** | Parameter used as `ref` but declared under `in` | **Warning:** "parameter `X` is passed by value but modified — consider `ref`" |
| **Indentation guide** | Continuation members should be indented under the group keyword | **Warning:** "continuation line should be indented under its group keyword" |

Same separator rule for `var` (§5.3, §1.0):

```vir
var
    x: int
    y: int
    z: int
```

### 14.3 Usage

```vir
func main:
    var n = 10
    increment(n)
    print(n)              # → 11 (original was modified)

    var x = 1
    var y = 2
    swap(x, y)
    print(x)              # → 2
    print(y)              # → 1
end.
```

### 14.4 Mixed in / ref / out example

```vir
func read_sensor:
    in  sensor_id: Int;
        channel: Int
    ref calibration: Float
    out value: Int;
        timestamp: Int

    # read from sensor, adjust calibration, write outputs
end.
```

### 14.5 Semantics

| Parameter style | Caller passes | Callee sees | Callee writes affect original? |
|----------------|---------------|-------------|-------------------------------|
| `in` (default) | Copy of value | Local copy | No |
| `ref` | Address of variable | Dereferenced original | **Yes** |
| `out` | Uninitialized slot | Callee assigns | **Yes** (after return) |

**Internal:** `ref` parameters emit `LoadAddr` (address of stack slot) at the call site, `DerefLoad`/`DerefStore` at the callee.

---

## 15. FFI — @bind

The `@bind(target)` attribute enables Vir to interface with external code via FFI (Foreign Function Interface). Three targets are supported: `c`, `asm`, `wasm`.

### 15.1 @bind(c) — External C Function

Declare an external C function for dynamic linking.

```vir
@bind(c)
func puts(s: ptr) -> int:
end.

@bind(c)
func malloc(size: u64) -> ptr:
end.

@bind(c)
func free(p: ptr):
end.
```

- `@bind(c)` functions have **no body** — they are external symbols
- Type annotations are **required** (the C ABI needs exact parameter sizes)
- Return type uses `-> type` after the parameter list
- Terminated with `end.` (`@bind` stubs are definition blocks)

### 15.1.1 Direct import declaration

Native backends also accept a compact declaration with no function body:

```vir
extern from os func getpid() -> int
extern from "/usr/lib/libSystem.B.dylib" func getuid() -> int
```

- `from os` selects the target's standard C provider (`libSystem.B.dylib` on
  macOS and `libc.so.6` when the ELF backend is selected).
- A string is an explicit dylib path/name and is preserved as a dependency.
- `extern func name(...)` is shorthand for `extern from os func name(...)`.
- An extern is declaration-only; MIR/LIR never materialize an empty `ret`
  function for it.

**Usage:**

```vir
func main:
    var msg = "Hello from Vir via FFI!\n"
    puts(msg)

    var buf = malloc(1024)
    # ... use buf ...
    free(buf)
end.
```

### 15.2 @bind(asm) — Inline Assembly Function

Declare a function containing target-architecture assembly.

```vir
@bind(asm)
func halt:
    # body contains assembly instructions or Vir logic
    # compiled directly to machine code
    print 0
end.
```

- `@bind(asm)` functions **have a body** — containing logic compiled directly to machine code
- Use for hot paths, trap handlers, or special CPU instructions
- The compiler does **not** optimize `@bind(asm)` function bodies — emits as-is

### 15.3 @bind(wasm) — External WebAssembly Function

Declare a function imported from the WebAssembly host environment.

```vir
@bind(wasm)
func console_log(msg: ptr):
end.

@bind(wasm)
func wasm_alloc(size: u32) -> ptr:
end.
```

- `@bind(wasm)` functions have **no body** — they are host-imported symbols
- Similar to `@bind(c)` but linked via the WASM import table
- Parameter types map to WASM value types (`i32`, `i64`, `f32`, `f64`)

### 15.4 Calling Convention

| Architecture | Parameter registers | Return register |
|-------------|-------------------|-----------------|
| ARM64 (AAPCS64) | X0–X7 | X0 |
| x86-64 (SysV) | rdi, rsi, rdx, rcx, r8, r9 | rax |
| WASM | Stack machine (no registers) | Stack top |

### 15.5 Linking

- **Mach-O (macOS):** Generates `__stubs` + `__la_symbol_ptr`, links `/usr/lib/libSystem.B.dylib`
- **ELF (Linux):** Generates `.plt` + `.got`, links via `DT_NEEDED`
- **WASM:** Generates `import` section, host provides functions at instantiation
- `@bind(c)` and `@bind(wasm)` trigger dynamic linking mode; pure Vir programs remain fully static
- `@bind(asm)` does not change linking mode — code is embedded directly

---

## 16. Register — Bit-level Hardware Struct

The `register` keyword defines a bit-mapped hardware register structure for systems programming and embedded development.

### 16.1 Single-bit Fields

```vir
register UART_SR: u32
    PE:     0          # bit 0 — Parity Error
    FE:     1          # bit 1 — Framing Error
    NF:     2          # bit 2 — Noise Flag
    ORE:    3          # bit 3 — Overrun Error
    IDLE:   4          # bit 4 — IDLE line detected
    RXNE:   5          # bit 5 — Read Data Register Not Empty
    TC:     6          # bit 6 — Transmission Complete
    TXE:    7          # bit 7 — Transmit Data Register Empty
end.
```

### 16.2 Multi-bit Fields

```vir
register GPIO_MODER: u32
    MODE0:  0..1       # bits 0-1 (2 bits)
    MODE1:  2..3       # bits 2-3
    MODE2:  4..5       # bits 4-5
end.
```

### 16.3 Usage

```vir
func uart_init:
    var sr = volatile_read(0x40011000) as UART_SR

    if sr.RXNE do # read bit 5
        var data = volatile_read(0x40011004)
    end

    sr.TXE = 1                            # set bit 7
    volatile_write(0x40011000, sr as u32)  # write back
end.
```

### 16.4 Internal Mechanism

| Operation | Generated code |
|-----------|---------------|
| **Read single bit** `reg.FIELD` | `(value shr bit_pos) and 1` |
| **Write single bit** `reg.FIELD = v` | `(value and bnot(1 shl bit_pos)) or (v shl bit_pos)` |
| **Read multi-bit** `reg.FIELD` | `(value shr lo) and ((1 shl (hi-lo+1)) - 1)` |
| **Write multi-bit** `reg.FIELD = v` | `(value and bnot(mask shl lo)) or ((v and mask) shl lo)` |

On ARM64, the compiler emits native `UBFX` (extract) and `BFI` (insert) instructions.

### 16.5 Volatile Intrinsics

```vir
volatile_read(addr: ptr): int    # load with memory barrier
volatile_write(addr: ptr, val)   # store with memory barrier
```

These prevent the compiler from reordering or eliding memory accesses to hardware registers.

### 16.6 Mold — General-purpose Bit-field

While `register` is designed for hardware register mapping (volatile, memory-mapped I/O), `mold` defines **general-purpose bit-fields** for data packing — pixel formats, protocol headers, compact flags, etc.

```vir
mold Pixel: u16
    r: 5, g: 6, b: 5
end.

mold TCPFlags: u8
    FIN: 1, SYN: 1, RST: 1, PSH: 1, ACK: 1, URG: 1
end.
```

**Syntax:** `mold Name: <backing_type>` followed by comma-separated `field: width` pairs, closed by `end.`

**Usage:**

```vir
var p = Pixel(r: 31, g: 0, b: 0)    # pure red
print p.r                             # 31
p.g = 63                              # set green to max
var raw = p as u16                    # pack to u16
```

**Difference from `register`:**

| Aspect | `register` | `mold` |
|--------|-----------|--------|
| Purpose | Hardware register I/O | Data packing / bit protocol |
| Access | Via `volatile_read`/`volatile_write` | Normal variable |
| Volatile | Yes — compiler preserves all accesses | No — compiler may optimize |
| Use case | UART, GPIO, DMA | Pixel, network header, flags |
| Semantics | **Copy** | **Copy** |

**Internal mechanism:** Same bit-extraction/insertion as `register` (§16.4) — `UBFX`/`BFI` on ARM64, shift-and-mask elsewhere.

---

## 17. Compile-time Execution — precomp

The `precomp` keyword is a **modifier** that marks a declaration or expression to be evaluated during compilation. The result is inlined into the binary as a constant. Unlike a block construct, `precomp` is placed directly before the expression or function it applies to — no braces needed.

### 17.1 Compile-time Constants

```vir
const TABLE_SIZE = precomp 1 shl 16          # → 65536
const MASK       = precomp 0xFF and 0x0F      # → 0x0F
```

### 17.2 Compile-time Functions

```vir
precomp func factorial(n):
    if n <= 1 do
        out 1
    end
    out n * factorial(n - 1)
end.

const FACT_10 = precomp factorial(10)         # → 3628800

func main:
    print FACT_10             # prints 3628800 (computed at compile time)
end.
```

### 17.3 Compile-time Assertions

```vir
precomp if TABLE_SIZE > 1000000 do
    throw "TABLE_SIZE too large!"             # compile error, not runtime
end
```

### 17.4 Limitations

| Supported in precomp | Not supported |
|----------------------|---------------|
| Integer arithmetic | I/O (`print`) |
| `if`/`eif`/`else` | Arrays, entities |
| Function calls, recursion | String operations |
| `throw` (becomes compile error) | System calls |
| Comparison operators | Allocation |

---

## 18. Entry Point — @entry

By default, the compiler looks for `func main` as the program entry point. In bare-metal/kernel environments, use `@entry` to designate a custom entry.

```vir
@entry
func kmain:
    # Kernel initialization — no libc, no allocator
    # Direct hardware access only
end.
```

The `@entry` function is exported as `_start` (or a custom symbol name via linker script).

---

## 19. Arrays

### 19.1 Array Literal

```vir
var nums = [10, 20, 30, 40, 50]
print nums[0]            # → 10
print len(nums)          # → 5
```

### 19.2 Dynamic Array

```vir
var list = arr_new(64)   # create with initial capacity
push(list, 42)           # append element
push(list, 99)
print list[0]            # → 42
print len(list)          # → 2
list[0] = 100            # assign by index
```

### 19.3 Array in Loops

```vir
var sum = 0
for i in 0..len(nums):
    sum = sum + nums[i]
end
print sum                # → 150
```

### 19.4 Resize and Arena Dead Space

When a dynamic array exceeds its capacity, it allocates a new, larger block (2× growth) and copies elements over. Because Vir uses a bump allocator, the **old block becomes unreclaimable dead space** until the entire arena is freed.

**Impact:** An array that resizes repeatedly (e.g. in a loop that pushes millions of items) can consume arena memory much faster than the live data size suggests.

**Mitigation strategies:**

| Strategy | When to use |
|----------|------------|
| Pre-size with `arr_new(N)` | When the maximum size is known or estimable |
| Use `arena:` block (§4.6) | When arrays are loop-scoped — dead space is reclaimed each iteration |
| Use `arr_compact(list)` | Explicitly reclaim dead space by reallocating to exact fit |

```vir
# Pre-size to avoid resize
var data = arr_new(10000)

# Or compact after bulk inserts
for i in 0..10000:
    push(data, compute(i))
end
arr_compact(data)          # reallocate to exact length, old block becomes dead space (one-time)
```

| Function | Description |
|----------|-------------|
| `arr_new(capacity)` | Create array with pre-allocated capacity |
| `arr_compact(arr)` | Reallocate to exact-fit size (shrinks arena waste) |
| `len(arr)` | Current number of elements |
| `cap(arr)` | Current allocated capacity |

---

## 20. Dict & Map

### 20.1 Dict — Key-value Data

Dict is a key-value data structure (hash table).

#### 20.1.1 Declaration

```vir
var ages = ["Alice": 30, "Bob": 25]
```

Explicit type annotation:

```vir
var ages: dict of (string, int) = ["Alice": 30, "Bob": 25]
```

- `[key: value, ...]` — dict literal; the compiler infers types from the first element
- `dict of (K, V)` type annotation is optional
- Key type `K` must satisfy **`Hashable`** (see §20.1.4): built-ins are provided; entities define their own
- Key identity uses **equality** (`equals` / `operator ==`), not hash alone

Canonical: `VIR-SPC-0018` §20.1.

#### 20.1.2 Operations

```vir
var m: dict of (string, int) = []  # empty dict (type annotation required for empty dict)

m["Alice"] = 30                    # set
print m["Alice"]                   # get → 30

var exists = m ? "Alice"           # existence check → true
del m["Bob"]                       # delete
print len(m)                       # element count
```

#### 20.1.3 Iteration

```vir
for k, v in ages do
    print("$k: $v")
end

for k in keys(ages) do
    print k
end

for v in values(ages) do
    print v
end
```

Iteration order is **not guaranteed** (hash table does not preserve insertion order).

#### 20.1.4 Hashable — Hash & Equality

`dict of (K, V)` accepts only `K: Hashable`. Hash selects the bucket; **key identity** requires equality to return true (same hash does not imply same key).

##### Contract

```vir
interface Hashable:
    method hash -> u64
    method equals(other: Self) -> bool
end.
```

| Rule | Detail |
|------|--------|
| `hash` return type | Always **`u64`** — never `int` (no negative hashes; independent of `int` width; fits FNV / SipHash / xxHash) |
| `equals` | Required for entity keys (`Self` = same type) |
| `operator ==` | If the type defines `operator ==(a: T, b: T) -> bool`, `dict` may use `==` instead of `equals` (same semantics) |
| Compile-time constraint | `dict of (K, V)` is a type error unless `K` is `Hashable` |

Built-in types are treated as already implementing `Hashable` (no explicit `interface` declaration required).

##### Default hash table

| Key type | Hash (`-> u64`) |
|----------|-----------------|
| Integer (`int`, `i32`, `i64`, `u32`, `u64`, …) | Identity (zero-extend / bit-cast to `u64`, then mod bucket count) |
| `bool` | `0` / `1` |
| `string` | FNV-1a (result `u64`) |
| Entity / type implementing `Hashable` | User-defined `hash() -> u64` |

Built-in equality: value comparison. Entities: **only** via `equals` or `operator ==` — no silent field-by-field synthesis.

##### Entity key example

```vir
entity Point:
    x: int
    y: int

    method hash -> u64
        out (this.x as u64) * 31 + (this.y as u64)
    end

    method equals(other: Point) -> bool
        out this.x == other.x and this.y == other.y
    end
end.

var grid: dict of (Point, string) = [Point(x: 0, y: 0): "origin"]
```

Equality via operator (if using `==` instead of `equals`):

```vir
operator ==(a: Point, b: Point) -> bool
    out a.x == b.x and a.y == b.y
end.
```

> **Implementation note:** A poorly distributed `hash` only hurts performance (more probes); incorrect `equals`/`==` breaks lookup semantics.

Canonical: `VIR-SPC-0018` §20.1.4.

#### 20.1.5 Internals

| Property | Detail |
|----------|--------|
| **Collision** | Open addressing, linear probing |
| **Load factor** | Resize at 75% |
| **Allocation** | Arena-allocated bucket array |
| **Lookup** | Bucket ← `hash(key) mod capacity` |
| **Equality** | Primitive: value comparison. Entity / `Hashable`: `equals` or `operator ==` after hash match |

### 20.2 Map — Transformation Expression

`map` transforms each element of an iterable, producing a new array.

```vir
var doubled = map x in numbers:
    out x * 2
end

var names = map u in users:
    out u.name
end
```

**Syntax:**

```
map <var> in <iterable>:
    out <expression>
end
```

- `<var>` — loop variable bound to each element
- `<iterable>` — any iterable (array, range, keys/values of a dict)
- `out <expression>` — emit an element into the result array (same `out` as §6.1: result outward; destination = map sequence)

- Result type is `array` whose element type is inferred from `<expression>`

**With index:**

```vir
var labeled = map i, v in items:
    out "$i: $v"
end
```

**Chaining with filter:**

```vir
var evens = map x in numbers:
    if x mod 2 == 0 do
        out x
    end
end
```

**Nested map:**

```vir
var flat = map row in matrix:
    out map col in row:
        out col * 2
    end
end
```

---

## 21. Case Expression

`case` is a **control-flow** block — close with `end` (not `end.`).

`:` marks only the **start of an arm** (after `pattern`). The arm body is a normal Vir `statement-list`: separator `;` or `NEWLINE` (§1.0). No `do`, `=>`, or `{}`.

`else` is a **continuation / default arm**, not a pattern — **no** colon (same rule as `else` in `if`, §1.1).

### 21.1 Grammar

```text
case-expression :=
    "case" expression
    case-arm+
    ["else" statement-list]
    "end"

case-arm :=
    pattern ":" statement-list

statement-list :=
    statement (separator statement)*

separator :=
    NEWLINE | ";"
```

**Arm-boundary rule (important):** the parser must **not** treat every arbitrary `expr:` as a new arm. A new arm starts only when the token sequence at the start of a logical statement matches the **case-pattern grammar** (`pattern ":"`) or the keyword `else`. `Pattern` is the set of patterns allowed in `case`, **not** an arbitrary expression — this avoids ambiguity with later statements such as `something: value` inside an arm body (typed constructs / maps / labels).

Inside `case`, `pattern :` at the start of a logical statement begins a new arm; `else` ends the current arm and starts the default arm.

### 21.2 Allowed patterns

In Spec v2.0, `pattern` in a `case-arm` includes (not expanded to arbitrary expressions):

| Form | Examples |
|---|---|
| Numeric / string / bool literals | `0`, `1`, `"red"`, `true`, `false` |
| Enum / tagged-union variants (with or without binders) | `Option.None`, `Option.Some(val)`, `Some(x)` |
| Wildcard (when allowed in patterns) | `_` |

Tagged-union matching details: §8.4. Exhaustiveness / diagnostics: `E3032`–`E3043` (§8.6).

### 21.3 Standard form

```vir
case x
    1: print("one")
    2: print("two")
    else print("other")
end
```

```vir
case v.virgex_fullmatch(pattern, p)
    true: print("✅ $p")
    false: print("❌ $p")
end
```

Multiple statements in one arm — same line (`;`) or multiple lines:

```vir
case x
    1: foo(); bar()
    2: baz()
end
```

```vir
case x
    1:
        print("one")
        out 1
    2:
        print("two")
end
```

**A newline immediately after `:` is allowed** (separator / formatting only). Indentation is **not** semantic.

Multiple arms on one line require `;` between arms:

```vir
case x
    1: print("one"); 2: print("two")
end
```

```vir
case color
    "red": log("stop", 1); out 1
    "green": log("go", 2); out 2
    else log("unknown", 0); out 0
end
```

### 21.4 Mandatory rules

1. `case <expression>`, then at least one `case-arm`; optional one `else` statement-list; close with `end`.
2. Separators inside an arm and between arms: `;` or `NEWLINE` (§1.0).
3. Default arm: `else …` — do **not** write `else:`.
4. **Empty arms are illegal** — after `pattern:` there must be at least one statement before the next arm / `else` / `end`. The following is a **syntax error** (must not treat `2:` as belonging to the body of `1`):

```vir
case x
    1:
    2: foo()
end
```

5. Do not use indentation to split arms; arm boundaries follow only the `pattern ":"` / `else` grammar at the start of a logical statement.

---

## 22. Async / Task

Vir supports asynchronous programming via **stackless coroutines** — each `async` function is transformed by the compiler into a state machine.

### 22.1 Async Functions

```vir
async func fetch_data(url: string):
    var conn = await connect(url)
    var data = await read(conn)
    out data
end.
```

- `async func` declares an asynchronous function
- `await` suspends the function, yielding control to the scheduler
- The compiler generates a state machine — each `await` is a suspension point

### 22.2 Task — Spawn Work

```vir
var t = task fetch_data("https://api.example.com")
# t is a handle; fetch_data has not completed yet
```

`task` creates an async task and places it on the scheduler queue. Returns a task handle.

### 22.3 Wait — Await Result

```vir
var result = wait t               # blocks until t completes
```

### 22.4 Multiple Tasks

```vir
var t1 = task fetch_data("/api/a")
var t2 = task fetch_data("/api/b")

var r1 = wait t1
var r2 = wait t2
```

Tasks run concurrently — not in parallel unless the program `include`s a thread-pool / work-stealing library (see §1.2).

### 22.5 Scheduler Model

| Property | Value |
|----------|-------|
| Type | Cooperative (stackless coroutine) — language semantics |
| Context switch | At each `await` or `await pass` |
| Event loop | Provided by a **library** when included — not baked into every binary |
| Thread pool / work-steal | Optional via `include` (POSIX, win32, spin, none, …) |
| Overhead when unused | **None** — a minimal binary contains no scheduler (§1.2) |

The compiler lowers `async` / `await` / `task` to a state machine and suspension points. The **compiler does not know** that a Scheduler, Worker, or ArenaPool exists — how those points are driven is a library choice (single-thread polling, thread pool, work-stealing, or serial on embedded). See [`VIR_EXECUTION_MODEL.md`](VIR-SPC-0008_execution_model.md) §7.

### 22.6 Explicit Yielding — `await pass`

In the cooperative model, a long-running synchronous loop inside an `async func` will block the scheduler. `await pass` inserts an **explicit yield point** — the current task suspends for one scheduler tick, allowing other ready tasks to run.

```vir
async func process_big_list(items: array):
    var i = 0
    loop:
        if i >= items.len do
            stop
        end
        do_heavy_work(items[i])
        i += 1
        if i mod 100 == 0 do
            await pass           # yield every 100 iterations
        end
    end
end.
```

- `await pass` is only valid inside `async func`
- Cost: one scheduler round-trip (no I/O, just yield and re-queue)
- Use it in CPU-intensive loops to prevent task starvation

### 22.7 Task Cancellation — `cancel`

`cancel` requests graceful termination of a running task. The cancelled task's next `await` (including `await pass`) raises an internal error that routes to its `revert` block.

```vir
var t = task long_running_job()

# ... later, if conditions change:
cancel t

# the task's revert block (if any) runs for cleanup
```

**Semantics:**

| Aspect | Behavior |
|--------|----------|
| Immediate? | No — cancellation is **cooperative**. Delivery happens at the next `await` |
| Task in `await` | Woken immediately with cancel error code |
| Task running (no await) | Cancel flag set; delivered at next `await` or `await pass` |
| Cancelled task's `revert` | Runs normally — `erx` contains the cancel error code |
| Cancel already-finished | No-op |
| Cancel from non-async | Allowed — `cancel` does not require `async func` |

### 22.8 Event Multiplexing — `select`

`select` waits on **multiple task handles** simultaneously and returns when the **first** one completes. The result is a `(index, value)` pair indicating which task completed.

```vir
async func race_fetch:
    var t1 = task fetch_data("/api/primary")
    var t2 = task fetch_data("/api/mirror")

    select:
        on t1 as result:
            print "Primary responded: $result"
        end
        on t2 as result:
            print "Mirror responded: $result"
            cancel t1
        end
    end
end.
```

**With timeout:**

```vir
select(timeout: 10s):
    on t1 as result:
        process(result)
    end
    on timeout:
        cancel t1
        emit LOG_ERROR("All tasks timed out")
    end
end
```

**Rules:**
- `select` is only valid inside `async func`
- Each `on <handle> as <binding>:` branch runs when that task completes first
- Only **one** branch executes — the first to complete wins
- Remaining tasks are **not** auto-cancelled — use `cancel` explicitly if needed
- `on timeout:` is the fallback if no task completes within the duration
- Nested `select` is allowed

### 22.9 Detached Task — `quiet`

`quiet` spawns a **fire-and-forget** task that is detached from the caller. The caller receives no handle — the task runs independently until completion or error. Its `revert`/`ensure` blocks execute normally; errors are logged via `emit` but do not propagate.

```vir
quiet send_analytics(event_data)
quiet flush_cache()
```

**Semantics:**

| Aspect | Behavior |
|--------|----------|
| Return value | None — `quiet` discards the result |
| Handle | None — cannot `wait`, `cancel`, or `select` a quiet task |
| Error handling | Task's own `revert`/`ensure` runs; error logged via `emit`, not propagated |
| Lifetime | Until task completes or scheduler shuts down |
| Use case | Telemetry, logging, cache warming, background cleanup |

**⚠ Warning:** Because `quiet` tasks are detached, resource leaks are possible if the task opens resources without `ensure`. Always use `ensure` blocks for cleanup in quiet tasks.

### 22.10 Limitations

- `await` / `await pass` / `select` are only valid inside `async func`
- `cancel` is cooperative — a task stuck in non-async C FFI cannot be cancelled until control returns to Vir
- For raw data buffers shared between modules without messaging overhead, use `share` variables or `ref` parameters instead of `port`

### 22.11 Port — Inter-worker Signal Coordination

See **§23 Port** for the full specification.

---

## 23. Port — Inter-worker Signal Coordination

`port` is Vir's primitive for **message-based coordination between async workers**. It is distinct from `share`/`ref`, which provide direct memory access to raw data buffers (e.g., a Framebuffer). A `port` carries **typed signals** through a queue; send/receive may cooperatively suspend the task as specified in §23.6, without blocking an OS thread to wait for queue capacity.

**When to use `port` vs `share`/`ref`:**

| Scenario | Use |
|----------|---------|
| Framebuffer, audio buffer, lookup table | `share` or `deck` — direct memory, no copy |
| Gateway receiving telemetry from Satellite nodes | `port` — typed signals, queue-backed, safe across tasks |
| Passing a large array into a function for in-place work | `ref` parameter |
| Sending a command or event from producer to consumer | `port` |

### 23.1 Declaration

```vir
port signals: SatSignal          # typed signal port (MPSC — many-producer, single-consumer)
port commands: GatewayCmd        # another port on the same module
```

Ports are declared at module level with `port name: MessageType`. The declared module **owns** the port (consumer end). Any other module that imports the port can send to it.

### 23.2 Sending a Signal

```vir
send signals <- SatSignal(id: 7, lat: 21.03, lon: 105.8)
send commands <- GatewayCmd.Ping
```

`send <port> <- <value>` enqueues a message without blocking an OS thread to wait for capacity. A bounded-full port cooperatively suspends the async task; synchronous code uses non-waiting `trySend` (§23.6, VIR-SPC-0028).

### 23.3 Receiving a Signal

```vir
async func gateway_loop:
    loop:
        var msg = recv signals        # suspend until a message arrives
        process(msg)
    end
end.
```

`recv <port>` suspends the current `async func` until a message is available, then returns the value. It is a suspension point (like `await`).

**With timeout:**

```vir
async func gateway_loop:
    loop:
        var msg = recv(signals, timeout: 500ms)
        case msg:
            SatSignal as s: handle_signal(s)
            timeout:        emit LOG_WARN("No signal in 500 ms")
        end
    end
end.
```

### 23.4 Port with `select`

Multiple ports can be multiplexed using `select`:

```vir
async func gateway_loop:
    loop:
        select:
            on recv(signals) as s:
                process_signal(s)
            end
            on recv(commands) as cmd:
                process_command(cmd)
            end
            on timeout(1s):
                emit LOG_WARN("Idle timeout")
            end
        end
    end
end.
```

### 23.5 Exporting a Port

A module exposes its port by listing the port name in `port`:

```vir
# gateway.vri
port signals: SatSignal          # owns the consumer end
port commands: GatewayCmd
```

A satellite module sends to it:

```vir
# satellite.vri
include gateway;

func report_position(lat: f32, lon: f32):
    send gateway.signals <- SatSignal(id: NODE_ID, lat: lat, lon: lon)
end.
```

### 23.6 Semantics

| Property | Behaviour |
|----------|-----------|
| Queue model | MPSC — many producers, single consumer |
| Message ownership | **Copy** on send (Move types are moved into queue; old binding invalid) |
| Blocking | `send` never waits for capacity by blocking an OS thread; bounded-full send cooperatively suspends the async task. `recv` suspends until message, close or timeout |
| Buffer capacity | Unbounded by default; bounded variant: `port(cap: N) name: T` |
| Bounded full behaviour | Keep the pending payload owned by the send operation; suspend until capacity/close/cancel/timeout, and enqueue at most once. Synchronous code uses non-waiting `trySend` with distinct success/full/closed outcomes |
| Type safety | Compile-time — type mismatch on `send` or `recv` is a type error |
| Thread safety | Provider capability must explicitly cover same-executor, cross-executor or cross-thread use; a source `lock` alone does not establish complete queue/frame thread safety |

### 23.7 Comparison with `share` and `deck`

```vir
# Raw data path — no copy, direct memory
share framebuf: Pixel[SCREEN_W * SCREEN_H]   # modules read/write directly

# GPU shared buffer — mapped region
deck render_target: Pixel[1920 * 1080]        # CPU-GPU mapped, lock for atomic write

# Signal coordination — typed queue
port frame_done: FrameEvent                  # renderer notifies compositor
port user_input: InputEvent                  # input module notifies UI
```

---

## 24. GPU, SIMD & Atomic Primitives

Vir provides first-class keywords for SIMD vectors, GPU shared buffers, swizzle operations, and atomic memory access — enabling graphics and high-performance computing without external libraries.

### 24.1 SIMD Vector — `flux`

`flux of (T, N)` declares a fixed-width SIMD vector of `N` elements of type `T`. The compiler maps operations to native SIMD instructions (ARM NEON, x86 SSE/AVX, WASM SIMD).

```vir
var pos: flux of (f32, 4) = flux(1.0, 2.0, 3.0, 1.0)
var vel: flux of (f32, 4) = flux(0.1, 0.0, -0.5, 0.0)

var next_pos = pos + vel          # element-wise add — single SIMD instruction
```

**Supported element types:** `f32`, `f64`, `i8`–`i64`, `u8`–`u64`
**Common widths:** 2, 4, 8, 16 (must be power of 2)

| Operation | Syntax | Generated |
|-----------|--------|-----------|
| Element-wise arithmetic | `a + b`, `a * b`, `a - b` | SIMD `FADD`/`FMUL`/`FSUB` |
| Scalar broadcast | `flux(s, s, s, s)` or `flux.splat(s)` | `DUP` / broadcast |
| Dot product | `flux.dot(a, b)` | fused multiply-add chain |
| Length / normalize | `flux.len(v)`, `flux.norm(v)` | `SQRT` + reciprocal |
| Load from memory | `flux.load(ptr)` | aligned SIMD load |
| Store to memory | `flux.store(ptr, v)` | aligned SIMD store |

**Semantics:** `flux` is a **Copy** type (fixed-size, register-width). No heap allocation.

### 24.2 Swizzle — `~`

The swizzle operator `~` reorders or replicates vector channels by name. Channel names follow the `xyzw` convention (positions) or `rgba` (colors).

```vir
var v: flux of (f32, 4) = flux(1.0, 2.0, 3.0, 4.0)

var xyz  = v~xyz              # flux of (f32, 3) — drop w
var zyx  = v~zyx              # flux of (f32, 3) — reverse xyz
var xxxx = v~xxxx             # flux of (f32, 4) — broadcast x
var rg   = v~rg               # flux of (f32, 2) — synonymous with xy
```

**Rules:**
- Channel letters: `x`=0, `y`=1, `z`=2, `w`=3 (equivalently `r`, `g`, `b`, `a`)
- Result width equals the number of letters: `v~xy` → `flux of (T, 2)`
- Channels may repeat: `v~xxyy` → `flux of (T, 4)`
- Swizzle is compile-time — no runtime cost (maps to shuffle instruction or is folded)

**Pipeline integration:**

```vir
v~xyz |> project |> draw      # swizzle, then pipe through functions
```

### 24.3 Shared Buffer — `deck`

`deck` declares a **shared data buffer** for CPU-GPU communication or multi-stage rendering pipelines. A deck is a typed, fixed-size memory region that can be mapped for read/write by both CPU and GPU.

```vir
deck screen: Pixel[1920 * 1080]

func clear_screen:
    for i in 0..screen.len:
        screen[i] = Pixel(r: 0, g: 0, b: 0)
    end
end.
```

**Declaration:** `deck name: Type[size]`

| Property | Description |
|----------|-------------|
| Type | Any Copy type (`mold`, sized ints, `flux`) |
| Access | Indexed like array: `deck[i]` |
| Memory | Allocated in shared/mapped region (platform-dependent) |
| Lifetime | Module-level — lives for program duration |
| Semantics | **Move** (buffer handle); elements are **Copy** |
| Use case | Framebuffer, vertex buffer, compute staging area |

**Atomic write to deck — see §24.4.**

### 24.4 Atomic — `lock` / `!!`

`lock` provides **atomic read-modify-write** access to a memory location. This prevents data races when multiple tasks or hardware units access the same address.

**Prefix form — `lock`:**

```vir
lock screen[coord] = p           # atomic store
lock counter += 1                 # atomic increment
var val = lock shared_flag        # atomic load
```

**Postfix form — `!!`:**

```vir
screen[coord]!! = p              # atomic store
counter!! += 1                    # atomic increment
var val = shared_flag!!           # atomic load
```

Both forms are equivalent. `lock` reads left-to-right ("lock this, then operate"). `!!` reads right-to-left as a postfix warning ("this is sensitive!").

**Semantics:**

| Operation | `lock` form | `!!` form | Generated |
|-----------|------------|-----------|-----------|
| Atomic store | `lock x = v` | `x!! = v` | `STLR` (ARM64) / `XCHG` (x86) |
| Atomic load | `var v = lock x` | `var v = x!!` | `LDAR` (ARM64) / `MOV` + fence (x86) |
| Atomic RMW | `lock x += 1` | `x!! += 1` | `LDAXR`/`STLXR` loop (ARM64) / `LOCK ADD` (x86) |
| Compare-and-swap | `lock.cas(x, old, new)` | — | `CAS` / `CMPXCHG` |

**Memory ordering:** All `lock`/`!!` operations use **sequentially consistent** ordering by default. For relaxed ordering in performance-critical paths, use intrinsics `__atomic_load_relaxed` / `__atomic_store_relaxed`.

**⚠ Warning:** `lock`/`!!` protects a **single operation**. For multi-step critical sections, combine with `try`/`revert` or a mutex protocol.

### 24.5 Combined Example

```vir
mold Pixel: u16
    r: 5, g: 6, b: 5
end.

deck screen: Pixel[1920 * 1080]

func render:
    var p = Pixel(r: 31, g: 0, b: 0)
    var v: flux of (f32, 4) = get_pos()

    # Swizzle + pipeline
    v~xyz |> project |> draw

    # Atomic write to shared buffer
    lock screen[coord] = p
end.
```

---

## 25. UI / Reactive

Vir provides language-level primitives for reactive UI and resource packaging — with no external UI framework runtime.

Canonical: `VIR-SPC-0018` §25.

### 25.1 State variables — `reactive`

```vir
reactive var count: i32 = 0
reactive var username: string = ""
```

`reactive` declares a state variable. When its value changes, the compiler automatically emits updates for every dependent view/component — no manual refresh, no observable wrapper.

**Rules:**
- `reactive` is valid only at module scope or inside an `entity`
- Ordinary assignment (`count = count + 1`) triggers propagation
- Reading a `reactive` from an `infer` / `train` block does not trigger propagation

### 25.2 Struct-to-UI mapping — `morph`

```vir
entity UserCard:
    name: string
    score: i32
end.

morph UserCard -> Panel:
    Label(text: name)
    ProgressBar(value: score, max: 100)
end
```

`morph` declares a static mapping from an entity/struct to UI components. The compiler generates bindings at compile time — no runtime reflection, no hidden heap allocation. When an entity field changes, only the corresponding component re-renders.

**Semantics:**

| Property | Description |
|----------|-------------|
| Timing | Compile-time binding generation |
| Updates | Granular — only components affected by the changed field |
| DOM/layout | Platform backend (native widget, WebAssembly DOM, GPU canvas) |

### 25.3 Embed resources — `bundle`

```vir
bundle icon_png:   u8[]   = embed "assets/icon.png"
bundle shader_src: string = embed "shaders/main.vert"
bundle config:     u8[]   = embed "config/default.toml"
```

`bundle` embeds a resource file into the binary at compile time. The result is a constant slice (`u8[]` or `string`) — zero-overhead access, no runtime I/O, no filesystem required.

**Rules:**
- Paths are relative to the declaring `.vri` file
- Type `u8[]` for binary data; `string` for UTF-8 text
- File size is checked at compile time

### 25.4 Export API — `expose`

```vir
expose func get_user(id: u64) -> UserInfo:
    out db.lookup(id)
end.

expose func update_score(id: u64, delta: i32):
    db.users[id].score += delta
end.
```

`expose` annotates a function so the compiler generates ABI endpoint glue. The endpoint target is selected by build flag: REST (HTTP handler), gRPC (stub), IPC (message handler), or WASM export.

**Type constraints:**
- Parameters and return types must be serializable: entity, sized integers, `string`, `bool`
- Not allowed: `ptr`, `&mut`, raw `deck`, `flux` (non-serializable)
- `expose async func` generates an async endpoint (streaming / SSE)

### 25.5 Security sandbox — `isolate` (block)

**Isolation** = create an **execution context independent** of the current context.

Both `isolate` forms share that root; they differ in the **attached policy**:

| Form | Syntax | Execution context + |
|------|--------|---------------------|
| Block `isolate` | `isolate: … end` | **sandbox policy** (this section) |
| `try(isolate:)` | `try(isolate: […]):` | **snapshot / retry policy** (§13.7) |

```vir
isolate:
    var result = untrusted_plugin.run(input)
    out result
end
```

A block `isolate` runs code in a sandbox with a restricted capability set: no access to memory outside the block except passed parameters, no direct I/O, no calls unless `expose`d into the sandbox.

Not two unrelated meanings of `isolate` — one Isolation concept, two productions / two policies.

---

## 26. AI / Machine Learning

Vir integrates language-level AI/ML primitives: aligned tensors, native matmul, autodiff, and quantization — with no external ML library dependency.

Canonical: `VIR-SPC-0018` §26.

### 26.1 Tensor type — `tensor[T; S...]`

```vir
var weights: tensor[f32; 784, 128]
var input:   tensor[f32; 1, 784]
var output:  tensor[f32; 1, 128]
```

```text
tensor-type := "tensor" "[" element-type ";" dimension ("," dimension)* "]"
```

`tensor[T; S...]` declares an N-dimensional array with NPU/GPU-friendly alignment. This extends the `[T]` array-type convention: `T` remains the element type, while the portion after `;` is the static shape. A tensor is a specialized type carrying both an element type and a shape, not an ordinary generic, so it does not use `of`. Both `tensor of (T)[S...]` and `tensor(T)[S...]` are invalid. Memory is aligned automatically; layout is row-major. The compiler emits aligned SIMD loads/stores.

**Element types T:** `f32`, `f16`, `f64`, `i8`, `u8` (quantized), `i32` (accumulator)  
**Rank:** any D ≥ 1; sizes checked at compile time

A parsed tensor type carries structured type information:

```text
tensor[i32; 3, 2]
    element_type = i32
    rank         = 2
    shape        = [3, 2]
```

Type checking and lowering must dispatch on the parsed `element_type` (`f32`/`f64` are floating-point; `i32` is integer), never by scanning characters in the complete type-name string.

| Property | Description |
|----------|-------------|
| Memory | Heap-allocated, 64-byte aligned (cache line) |
| Semantics | Move (tensor handle); elements are Copy |
| Lifetime | Ownership-managed — no GC |
| Access | `weights[i, j]` (multi-index) |

### 26.2 Matrix multiply — `**` and `><`

```vir
var output = weights ** input          # standard matmul: [M,K] ** [K,N] → [M,N]
var fused  = a >< b                    # fused multiply-accumulate (FMA)
```

`**` maps to the platform’s native tensor-core/SIMD ops: **ARM NEON FMMLA**, **x86 AVX-512 DPBF16**, **WASM simd128** dot product.

`><` is **fused multiply-accumulate** — multiply then accumulate in one hardware instruction, avoiding intermediate round-off; used in optimized dot-product loops.

**Matmul type check:**

```
tensor[T; M, K]  **  tensor[T; K, N]  →  tensor[T; M, N]
```

Shape mismatch is a **compile-time type error** — no runtime panic.

**Operator precedence:** `**` and `><` at level 22 (above `*`/`/` at 20).

### 26.3 Gradient-free inference — `infer`

```vir
infer:
    var pred = model.forward(input)
    out pred
end
```

An `infer` block is forward-only. The compiler does not generate derivative
code, gradient buffers, or backward-only activation/execution-state storage for
operations whose lifetime is wholly inside the block. No fixed memory-saving
ratio is part of the language contract.

**Semantics:**
- All `tensor` / `**` ops inside are optimized for forward-only
- `.backward()` is not allowed inside or on values produced by `infer`
- `infer` and `train` must not nest

### 26.4 Training with native autodiff — `train`

```vir
train:
    var pred = model.forward(input)
    var loss = cross_entropy(pred, label)
    loss.backward()
    optimizer.step(model)
end
```

A `train` block enables **native ahead-of-time reverse-mode autodiff**. After
type, shape, effect, and ownership analysis, the compiler transforms the typed
HIR/MIR/SSA operation graph into a coupled forward program and reverse program.
`.backward()` invokes statically generated reverse code; it does not create or
traverse runtime operator nodes, parent links, or an implicit dispatch tape.

The generated program may retain tensor activations and compact execution state
(for example, the branch taken or loop iteration count) when required by the
derivative. Such state is ordinary compiler-planned native storage, not a
dynamic computation graph. The compiler must not silently fall back to runtime
graph tracing.

**Differentiability and compile-time boundary:**

- Tensor dtype, rank, shape, operator derivative, and target capability must be
  resolved before artifact emission. Native static-shape tensor operations are
  eligible when the active target supplies the required forward and reverse
  kernels.
- Scalar/tensor arithmetic, function calls, branches, and loops are
  differentiable only when every value-dependent path has a typed derivative
  and the compiler can construct a reverse CFG. A target or compiler revision
  that lacks this capability must reject the program with a stable diagnostic;
  dynamic control flow alone never authorizes runtime tracing.
- Data-dependent tensor rank or shape is outside the static tensor contract and
  must be rejected. Recursion, indirect/extern calls, custom operators, or
  side-effecting calls require an approved derivative contract; otherwise they
  fail closed.
- Mutation and aliasing are valid only when ownership/borrow analysis can
  identify the differentiated value version and preserve every activation
  required by reverse execution. Observable I/O and external effects are not
  replayed by the reverse program.
- Custom-gradient and stop-gradient syntax, higher-order derivatives, and an
  opt-in runtime graph API are not defined in v3.2.0. Their use must not be
  inferred implicitly and is rejected unless a later SPEC adds the contract.

**Gradient contract:**

- For a tensor root, `.backward()` seeds the root gradient with ones of the
  root's static shape and dtype. Gradients have the primal tensor's shape and
  differentiable accumulation dtype.
- Contributions from fan-out paths are summed by the generated reverse
  program. Each `.backward()` invocation replaces the reachable gradient set;
  accumulation occurs within that invocation, so repeating the call is
  deterministic and does not implicitly add the preceding invocation.
- `value.grad` is a public tensor projection after a successful backward call
  for a reachable train value. Reading it before backward, outside `train`, or
  for an unreachable/unsupported value is a compile-time error.

**Storage and cleanup:**

- Activation, execution-state, and gradient storage obey the ordinary
  ownership, borrow, arena, promotion, and alignment rules. The compiler plans
  their lifetimes and must clean them on normal, early-return, and error exits.
- Buffer reuse and checkpoint/recompute are permitted optimizations only when
  they preserve observable values and effects. The SPEC promises no fixed RAM
  multiplier or speed ratio between `infer` and `train`.

**`infer` vs `train`:**

| | `infer` | `train` |
|---|---|---|
| Gradient tracking | Off | On |
| Backward storage | None | Compiler-planned activations, execution state, and gradients |
| Reverse execution | None | Statically generated reverse program |
| `.backward()` | Not allowed | Yes |
| Purpose | Deployment / serving | Model training |

### 26.5 Precision compression — `quantize`

```vir
var model_q8 = quantize(model, bits: 8)    # INT8 — 75% RAM reduction
var model_q4 = quantize(model, bits: 4)    # INT4 — 87.5% RAM (needs native NPU)
```

`quantize` converts `f32`/`f16` tensors to a compact form for faster inference and lower RAM. The compiler inserts dequantize at the matching `infer` site — transparent to logic code.

| Level | Storage | RAM cut | Notes |
|-------|---------|---------|-------|
| `bits: 32` | `f32` | 0% | Full precision |
| `bits: 16` | `f16` | 50% | Small loss — fine for most models |
| `bits: 8`  | `i8`  | 75% | Enough for production inference |
| `bits: 4`  | INT4  | 87.5% | Needs NPU with native INT4 |

---

## 27. System Intrinsics

Vir provides low-level intrinsics for systems programming (available without `@bind(c)`):

| Intrinsic | Description |
|-----------|-------------|
| `__syscall(num, a0, a1, a2)` | Raw system call |
| `__memcpy(dst, src, n)` | Memory copy |
| `__memset(dst, val, n)` | Memory fill |
| `__clz(x)` | Count leading zeros |
| `__ctz(x)` | Count trailing zeros |
| `__popcnt(x)` | Population count |
| `__bswap(x)` | Byte swap |
| `__neg(x)` | Negate |
| `__not(x)` / `bnot(x)` | Bitwise NOT — `bnot` is canonical; `__not` is legacy alias |
| `__fence()` | Memory fence (barrier) |
| `__trap()` | Trigger hardware trap |
| `volatile_read(addr)` | Volatile load + barrier |
| `volatile_write(addr, val)` | Volatile store + barrier |

---

## 28. Single Canonical Syntax

Vir has **one** canonical, English-keyword source syntax, defined normatively by §29 (Keyword Reference) and the grammar in this specification. The compiler (`virc`) lexes exactly this keyword set.

Localized keyword sets (Vietnamese, Chinese, Japanese, Korean), the SubLib natural-language adapter system, and the KeywordRegistry phrase-mapping layer are **not part of the language** and are not supported by the compiler. Source files are UTF-8: string literals and comments may contain any Unicode text, and Unicode scalar / CJK matching is provided by Virgex (see VIR-SPC-0019 and VIR-SPC-0027), not by alternative language keywords.

This section number is retained so that cross-references to §29–§31 in other papers remain stable.

---

## 29. Keyword Reference

### Core

| Keyword | Purpose |
|---------|---------|
| `func` | Define a function |
| `end.` | Close a top-level definition / declaration block (`func`, `entity`, `enum`, `register`, `mold`, `@bind` stubs, …); an entity `method` is nested and closes with `end` — see §1 and §7.2 |
| `end` | Close a control-flow / statement block (`if`, `when`, `for`, `loop`, `case`, `try`, `arena`, `map`, `select`, …) — see §1 |
| `out` | Send a result outward — return / `out` params / `map` element (one meaning; destinations differ — §6.1) |
| `var` | Mutable variable declaration |
| `let` | Immutable variable binding |
| `const` | Compile-time constant |
| `arena` | Sub-arena block — scoped memory region (§4.6) |

### Control Flow

| Keyword | Purpose |
|---------|---------|
| `if` | Conditional branch |
| `eif` | Else-if branch |
| `else` | Default branch |
| `when ... loop` | While loop |
| `for ... in` | Range-based for loop |
| `loop` | What follows is repeated — bare / after `when` / `loop N` (§9.2–9.5); one meaning |
| `break` | Exit loop |
| `skip` | Continue to next iteration |
| `case` | Switch/match expression |

### Data Types

| Keyword | Purpose |
|---------|---------|
| `entity` | Define a struct-like type |
| `packed` | Modifier for contiguous-layout entity |
| `enum` | Define named integer constants |
| `register` | Define bit-mapped hardware register |
| `mold` | Define general-purpose bit-field (data packing) |
| `method` | Define a function bound to an entity |
| `dict` | Declare key-value dictionary |
| `map` | Transformation expression (functional map) |

### Hardware & SIMD

| Keyword / Operator | Purpose |
|-------------------|---------|
| `mold` | Declare general-purpose bit-field — compact data packing, not hardware-volatile (§16.6) |
| `flux of (T, N)` | SIMD vector type — N elements of type T; maps to ARM NEON / x86 SSE-AVX / WASM SIMD (§24.1) |
| `deck` | Shared buffer — typed, fixed-size region for CPU-GPU or multi-stage pipelines (§24.3) |
| `~` | Swizzle postfix — reorder or replicate `flux` channels: `v~xyz`, `v~rgba` (§24.2) |
| `lock` | Atomic read-modify-write prefix — sequentially consistent (§24.4) |
| `!!` | Atomic postfix — equivalent to `lock`; marks a location as sensitive (§24.4) |

### Module System

| Keyword | Purpose |
|---------|---------|
| `include` | Compose an implementation fragment into the current logical module; creates no namespace |
| `import` | Bring exported declarations into local scope or bind a module namespace |
| `from` | Specify source module |
| `as` | Alias a whole-module/selective import, or perform a type cast; not valid on include |
| `export` | Export functions to other modules |
| `share` | Share module-level state |

### Ownership & Borrowing

| Keyword / Syntax | Purpose |
|---------|----------|
| `&expr` | Shared borrow — read-only reference, non-consuming |
| `&mut expr` | Mutable borrow — exclusive write reference |
| `let` | Immutable binding; move semantics for non-copy types |
| `var` | Mutable binding; move semantics for non-copy types |

> Copy types (`int`, `float`, `bool`, sized integers) are implicitly copied on assignment. Move types (`string`, `array`, `entity`, `dict`) transfer ownership — borrow with `&` to avoid moving.

### Error Handling

| Keyword | Purpose |
|---------|---------|
| `throw` | Raise an error (abort normal flow) |
| `ensure` | Scope guard — always runs on function exit |
| `revert` | Scope guard — runs only on error/throw (function-level and local try-level) |
| `try` | Open local error boundary block |
| `erx` | Read the thrown error code (error register) |
| `emit` | Structured event/log emission |
| `timeout` | Parameter for `try` — automatic abort after duration |
| `isolate` | Isolation: independent execution context — `try(isolate:)` = snapshot/retry (§13.7); block = sandbox (VI §25.5) |
| `retry` | Inside local `revert` — restart current try block |
| `rethrow` | Inside local `revert` — propagate to function-level revert |

### Parameters

| Keyword | Purpose |
|---------|---------|
| `in` | (1) Input parameter-group section §14 — (2) part of `for … in` §9.3; two productions, non-competing |
| `ref` | Reference parameter group (read-write, affects caller) |
| `out` | Output parameter group — `out` destination is the caller-facing slot (§6.1, §14) |
| `this` | Implicit self in entity methods; UFCS convention for first param |

### FFI & System

| Keyword | Purpose |
|---------|---------|
| `@bind(c)` | Declare external C function |
| `@bind(asm)` | Inline assembly function |
| `@bind(wasm)` | Declare external WASM function |
| `@entry` | Mark kernel/bare-metal entry point |
| `ptr` | Raw pointer type |
| `precomp` | Compile-time evaluation modifier (keyword, not block) |

### Async

| Keyword | Purpose |
|---------|---------|
| `async` | Declare async function |
| `await` | Suspend function and wait for async operation to complete |
| `await pass` | Explicit yield — suspend for one scheduler tick to prevent CPU hogging (§22.6) |
| `task` | Spawn async task; returns a task handle |
| `wait` | Await task completion — block caller until task finishes |
| `cancel` | Request cooperative cancellation of a running task (§22.7) |
| `select` | Event multiplexing — wait on first-completed among multiple tasks (§22.8) |
| `quiet` | Spawn detached fire-and-forget task — no handle, no error propagation (§22.9) |
| `port` | Declare a typed MPSC signal port for inter-worker coordination (§23) |
| `send` | Enqueue a message: `send port <- value`; bounded-full cooperatively suspends, without blocking an OS thread for capacity (§23.2) |
| `recv` | Dequeue from a port: suspends until message arrives or timeout (§23.3) |

### UI / Reactive

| Keyword | Purpose |
|---------|---------|
| `reactive` | State variable that auto-updates dependent UI — no manual refresh (§25.1) |
| `morph` | Compile-time static map from entity/struct to UI components (§25.2) |
| `bundle` | Embed a resource file into the binary; constant slice — no runtime I/O (§25.3) |
| `expose` | Annotate a function for compiler-generated API endpoint glue (§25.4) |
| `isolate` (block) | Isolation + sandbox policy — same root as `try(isolate:)` (§13.7, §25.5) |

### AI / Machine Learning

| Keyword / operator | Purpose |
|---------|---------|
| `tensor[T; S...]` | N-D NPU/GPU-aligned array — row-major, 64-byte aligned (§26.1) |
| `**` | Matmul — maps to SIMD/tensor-core (§26.2) |
| `><` | Fused multiply-accumulate (FMA) (§26.2) |
| `infer` | Gradient-free inference block — autodiff off, lower RAM (§26.3) |
| `train` | Training block with native autodiff — `.backward()` (§26.4) |
| `quantize` | Compress tensor precision (INT8/INT4) for inference (§26.5) |

### Other

| Keyword | Purpose |
|---------|---------|
| `none` | Null value |
| `true` / `false` | Boolean literals |
| `mod` | Modulo operator |
| `xor` / `shl` / `shr` | Bitwise operators |
| `and` / `or` | Bitwise AND / OR |
| `bnot(x)` / `__not(x)` | Bitwise NOT — `bnot` is the canonical form; `__not` is a legacy alias |

---

## 30. Operator Precedence Table

From highest to lowest:

| Precedence | Operators | Associativity |
|-----------|-----------|---------------|
| 40 | `.` `?.` | Left |
| 39 | `~` (swizzle postfix) | Left |
| 38 | `!!` (atomic postfix) | Left |
| 30 | `^` (power) | Right |
| 28 | `!` `-` `&` `&mut` (unary prefix) | Right |
| 26 | `as` `>>` (type conversion / cast) | Left |
| 22 | `**` `><` | Left |
| 20 | `*` `/` | Left |
| 18 | `%` `mod` | Left |
| 16 | `+` `-` | Left |
| 14 | `shl` `shr` (bitwise shifts) | Left |
| 12 | `and` (bitwise AND) | Left |
| 11 | `xor` (bitwise XOR) | Left |
| 10 | `or` (bitwise OR) | Left |
| 8 | `:~` (pattern match) | Left |
| 6 | `>` `<` `>=` `<=` | Left |
| 5 | `==` `!=` `?=` `?=/=` | Left |
| 3 | `&` (logical AND, short-circuit) | Left |
| 2 | <code>&#124;&#124;</code> (logical OR, short-circuit) | Left |
| 1 | `=` `+=` `-=` `*=` `/=` `%=` `&=` <code>&#124;=</code> `^=` | Right |

> **Notes (v3.11.0 — `VIR-ISS-0027`, `VIR-PLN-0018`):**
> - Casts (`as`, `>>` at 26) bind looser than unary prefix (`-1 as ptr` ≡ `(-1) as ptr`, `&x as ptr` ≡ `(&x) as ptr`) and tighter than multiplicative/additive operators (`a * b as i32` ≡ `a * (b as i32)`).
> - Bitwise operators (`shl`/`shr` 14 > `and` 12 > `xor` 11 > `or` 10) bind tighter than comparisons (`flags and MASK == 0` ≡ `(flags and MASK) == 0`), while logical `&` (3) and `||` (2) bind looser than comparisons.
> - `&` is syntactically disambiguated across prefix borrow (`&arr`), reference type (`&T`), and binary logical AND (`a & b`).
> - Power `^` (30) binds tighter than all unary prefix operators (28): `-x^2` ≡ `-(x^2)` and `!x^2` ≡ `!(x^2)`, while direct unary exponents (`2^-3`) remain valid per §10.1. Compiler rollout and corpus migration are tracked by `VIRC-ISS-0146`.

---

## 31. Changes from v1.2

| Feature | v1.2 | v2.0 |
|---------|------|------|
| Negative exponentiation | No normative contract | `x^-n` is valid and returns a binary64 reciprocal `float` |
| UFCS | — | `x.func()` ≡ `func(x)` with `this` keyword |
| Entity method | — | `method` keyword inside entity for bound functions |
| Packed entity | — | `packed entity` with contiguous layout |
| String interpolation | — | `"Hello $name"`, `"$(expr)"`, `"$$"` |
| throw | — | `throw <expr>` with error codes |
| ensure | — | `ensure` scope guard (always runs) |
| revert | — | `revert` scope guard (on error only) |
| ref parameters | — | `in`/`ref`/`out` grouped parameter blocks |
| FFI | — | `@bind(c)` for C interop, `@bind(asm)` for assembly, `@bind(wasm)` for WASM |
| Register | — | `register Name: u32 ... end.` for bit fields |
| precomp | — | `precomp` keyword modifier for compile-time evaluation |
| @entry | — | Custom bare-metal entry point |
| try / revert | — | `try: ... revert ... end` local error boundary with Saga compensation |
| emit | — | `emit LOG_INFO(...)` structured event/log emission |
| timeout | — | `try(timeout: 5s):` automatic abort after duration |
| retry / rethrow | — | Terminal flow control inside local `revert`; legacy `resume retry` / `resume revert` are deprecated through 2.x |
| erx | — | Error register — reads thrown error code |
| Return type arrow | `func f(): int` | `func f() -> int:` |
| dict (was map) | `map[K,V]` | Type `dict of (K, V)` + literal `[key: value, ...]` — same `[]` syntax; presence of `:` means dict |
| `Hashable` / dict key | `method hash -> int`; field-by-field entity eq | `interface Hashable`: `hash -> u64` + `equals` (or `operator ==`); `dict of (K, V)` requires `K: Hashable` (§20.1.4) |
| Map expression | — | `map x in list: out expr end` — transformation |
| Sized types | `int`, `float`, `string`, `bool` | + `i8`–`i64`, `u8`–`u64`, `ptr` |
| Include paths | `include math;` | + `include net.http;` (dot-path directory mapping) |
| Include composition | — | `include internal;` adds same-module declarations without a namespace or automatic export |
| Import alias | — | `import get from net.http as fetch;` |
| Borrow checker | — | Compile-time ownership, borrow, move safety — zero runtime overhead (§4.8) |
| `&` / `&mut` | — | Shared / mutable borrow syntax — no move, validated by borrow checker |
| Move semantics | — | Non-copy types move on assignment; old binding invalidated (§4.8) |
| arena block | — | `arena: ... end` scoped sub-arena for loop memory reclamation (§4.6) |
| Runtime separation | — | Hard Language / Compiler / Library split; compiler must not know schedulers; zero-cost = unused code absent from the binary (§1.2, `VIR_EXECUTION_MODEL.md`) |
| arr_compact | — | `arr_compact(arr)` — reclaim array resize dead space (§19.4) |
| Callable field | — | UFCS step 2: `x.callback()` calls a typed function-value field and passes only explicit arguments (§11) |
| Interpolation boundary | — | `$ident` stops at non-identifier chars; use `$(expr)` for `[]` access (§12.6) |
| Semicolon / separator | — | Unified list separator `;` \| `NEWLINE` (§1.0); compiler detects orphan parameters in group blocks (§14.2) |
| isolate | — | Isolation = independent execution context; `try(isolate:)` = snapshot/retry; block `isolate` = sandbox (VI §13.7, §25.5) |
| retry safety | — | Compiler emits W302 if variable mutated in try body, block uses `retry`, and variable not in `isolate` list or reset in `revert` (§13.7) |
| `await pass` | — | Explicit yield point — prevents CPU hogging in cooperative async loops (§22.6) |
| `cancel` | — | Cooperative task cancellation — delivered at next `await` (§22.7) |
| `select` | — | Event multiplexing — `select: on t1 as r: ... end` races multiple tasks (§22.8) |
| `quiet` | — | Detached fire-and-forget task — no handle, errors logged not propagated (§22.9) |
| `mold` | `register` (data packing use) | `mold Name: u16 r:5, g:6, b:5 end.` — general-purpose bit-field (§16.6) |
| `flux` | — | `flux of (T, N)` — SIMD vector type, mapped to NEON/SSE-AVX/WASM SIMD (§24.1) |
| Swizzle `~` | — | `v~xyz` — postfix channel reorder/replicate for `flux` (§24.2) |
| `deck` | — | `deck name: Type[size]` — shared CPU-GPU buffer (§24.3) |
| `lock` / `!!` | — | Atomic read-modify-write: `lock x += 1` or `x!! += 1` (§24.4) |
| `atomic` (var) | — | Variable modifier for retry logic — mutations survive `retry`, suppress W302 (§13.7) |
| Swizzle write-mask | — | `v~xy = flux(a, b)` — selective channel write; omitted channels unchanged (§24.2) |
| `reactive` | — | UI state variable with compile-time propagation — no runtime refresh (§25.1) |
| `morph` | — | Static entity/struct → UI component map — compile-time bindings (§25.2) |
| `bundle` | — | Embed resources into the binary at compile time — constant slice, no I/O (§25.3) |
| `expose` | — | Annotate a function as an API endpoint — compiler emits REST/IPC/WASM glue (§25.4) |
| `isolate` (block) | `try(isolate:)` (snapshot/retry) | Same Isolation: block = sandbox policy; try = snapshot/retry (§13.7, §25.5) |
| `tensor[T; S...]` | — | N-D NPU/GPU-aligned array — row-major, 64-byte aligned, sizes checked at compile time (§26.1) |
| `**` | — | Matmul — `[M,K]**[K,N]→[M,N]`; NEON FMMLA / AVX-512 / WASM simd128 (§26.2) |
| `><` | — | Fused multiply-accumulate (FMA) — multiply+accumulate in one instruction (§26.2) |
| `infer` | — | Gradient-free forward-only block; no derivative program or backward state (§26.3) |
| `train` | — | Native autodiff training block — `.backward()` (§26.4) |
| `quantize` | — | Compress tensor precision INT8/INT4 — faster inference, less RAM (§26.5) |
| `port` | — | `port name: T` — typed MPSC signal port for inter-worker coordination (§23) |
| `send` / `recv` | — | Bounded-full `send port <- v` and `recv port` may suspend the async task (§23.2–23.3) |

---

*Vir Language Specification v3.7 — Systems programming language with zero-dependency native compilation.*
*Targets: ARM64 (Mach-O), x86-64 (ELF), WebAssembly.*
*Self-hosting compiler: virc.vri (written entirely in Vir).*

## 99. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-11-20 | 3.9.0 | Approved VIR-ISS-0012 native type/ECMAScript/library boundary and §§22–25 ownership matrix; activated provider-independent concurrency semantics, clarified bounded-full suspension and preserved compatibility pending explicit migration. |
| 2026-10-14 | 3.7.0 | Defined source-order symbol-directed declaration-group candidates, inherited var/let/const kind, terminal assignment errors, explicit shadowing, indentation-independent boundaries, and outside-group implicit var behavior under VIR-ISS-0020 |
| 2026-10-10 | 3.6.0 | Activated VIR-SPC-0021: include is alias-free same-module implementation composition, whole-module import alone binds an export-limited namespace, and implementation conformance remains tracked by VIRC-ISS-0065 |
| 2026-10-10 | 3.5.0 | Added focused entity/method and UFCS references, made callable-only shadowing and terminal no-fallback resolution explicit, preserved non-callable-field UFCS fallthrough, and documented direct-call pinning and API compatibility risk under VIR-ISS-0019 |
| 2026-10-10 | 3.4.0 | Made entity methods nested `end` blocks, reserved `end.` for their owning entity declaration, rejected module-scope `method`, and retained free-function UFCS as the standalone extension mechanism under VIR-ISS-0018 |
| 2026-10-10 | 3.3.0 | Made `import module` the canonical whole-module form, restricted `from` to non-empty selective imports, removed `import from module`, and recorded the decision under VIR-ISS-0017 |
| 2026-10-09 | 3.2.0 | Editorial correction: aligned §7.2 member-call resolution with §11.4–11.5—`x.foo` is field access, while `x.foo(args)` resolves method, callable field, then free-function UFCS |
| 2026-10-08 | 3.2.0 | Defined AOT-first reverse-mode autodiff, fail-closed differentiation and target rules, compiler-planned activation lifetimes, public gradient/repeated-backward semantics, and removed fixed tracing/RAM claims |
| 2026-10-06 | 3.1.1 | Corrected all Vir shift examples to `shl`/`shr` and preserved `>>` exclusively as the cast operator |
| 2026-10-06 | 3.1.0 | Documented registered dotted Module IDs, direct `.vri` path compatibility, legacy dot-to-path fallback, and canonical convergence across equivalent spellings |
| 2026-10-06 | 3.0.0 | Standardized the registry-based module contract, multi-include and namespace/umbrella imports; unified selective imports across declaration kinds; removed untyped forward and deferred module forms; reserved exact stdlib Module IDs |
| 2026-10-04 | 2.1.0 | Canonicalized local compensation transfers as `retry`/`rethrow` and separated typed callable fields from raw `ptr` |
| 2026-10-02 | 2.0.0 | Migrated from `docs/vir_language_spec_v2.0_en.md` and assigned stable ID `VIR-SPC-0017` |
| 2026-11-12 | 3.8.0 | Corrected declaration defaults, contextual selector ambiguity, lexical escape/reclamation and cost/evidence boundaries under VIR-ISS-0015/0016/0021/0022 and VIR-PLN-0015 |
| 2026-12-03 | 3.10.0 | VIR-ISS-0023/0024/0025: mandatory normalized per-function Typed HIR with semantic side-tables/streaming; opt-in generation/ABI/layout/OSR and precise relocation/pinning/cleanup boundaries; preserved ordinary ownership/native representation and separate implementation qualification. |
| 2026-12-12 | 3.10.1 | Removed the obsolete §28 "Multilingual Support" tables (Vietnamese/Chinese/Japanese/Korean keyword sets, SubLib adapters, KeywordRegistry mapping); §28 now states the single canonical English syntax, matching the compiler and the architecture papers (VIR-SPC-0001/0002). No change to the keyword set in §29. |
| 2026-12-13 | 3.11.0 | VIR-ISS-0027 / VIR-PLN-0018: elevated casts (`as`, `>>`) to precedence 26 (below unary 28, above `**`/`*`/`/`/`+`/`-`); separated bitwise (`shl`/`shr` 14, `and` 12, `xor` 11, `or` 10) above comparisons from logical (`&` 3, `||` 2) below comparisons while explicitly retaining contextual `&`; fixed §30 row ordering (`^` 30 above unary `!`/`-`/`&`/`&mut` 28) and portable `||` table encoding; fixed EN duplicate `§4.2` (`#### 4.1.1 String Memory Model`) and corrected erroneous `s :~ " World"` example to string interpolation `"$s World"`. Compiler implementation & corpus migration tracked by `VIRC-ISS-0146`. |
