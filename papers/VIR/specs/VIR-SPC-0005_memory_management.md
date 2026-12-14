---
id: "VIR-SPC-0005"
type: "SPEC"
domain: "VIR"
title: "Vir Memory Management Architecture & Specification"
status: "ACTIVE"
version: "1.2.0"
language: "en"
spec_class: "ARCHITECTURE"
created: "2026-08-30"
updated: "2026-12-10"
owners:
  - "VIR"
  - "VIRC"
components: []
aliases:
  - "docs/MEMORY_MANAGEMENT.md"
related:
  issues:
    - "VIR-ISS-0021"
    - "VIR-ISS-0022"
    - "VIR-ISS-0025"
  plans:
    - "VIR-PLN-0017"
  reports:
    - "VIR-RPT-0018"
    - "VIRC-RPT-0139"
supersedes: null
superseded_by: null
tags:
  - "migrated-from-docs"
---

# VIR-SPC-0005 — Vir Memory Management Architecture & Specification

**Language contract baseline**: `VIR-SPC-0017` / `VIR-SPC-0018` v3.8.0; historical implementation results may use older compiler baselines.
**Scope**: Memory architecture, allocator cost model, and implementation boundaries (Spec §11)
**Target scope**: Native OS-backed allocation and target-specific backends; WebAssembly requires a separate linear-memory implementation.

This document distinguishes design intent from implementation observations. The presence of an API or compiler pass does not establish that every backend implements its contract. Performance and safety claims require validation against a particular compiler build, target, and workload.

---

## 1. Design Philosophy

Vir separates memory management into five layers with different lifetime and cost models:

```text
1. Compile-time escape analysis / SROA → registers or stack where eligible
2. Region-based bump arenas           → phase or request lifetime
3. Free-list heap                     → independent dynamic lifetimes
4. Size-class slab pools              → repeated buffer allocation and reuse
5. Platform page allocator            → backing virtual memory
```

These are cooperating mechanisms, not five mandatory steps for every allocation. Slab pools and general heaps can obtain backing memory directly from the platform layer.

The intended rule is: **non-escaping entities are candidates for scalar/register/stack placement; escaping data requires an allocator and an explicit lifetime policy.** Escape alone does not choose the allocator: an escaping object may still fit a caller-owned arena. The arena must outlive every use of that object.

### Core principles

- **No required tracing GC in these allocator paths.** This removes tracing-GC pauses, not all latency: allocation can still incur page faults, kernel work, synchronization, or scheduling delays.
- **Explicit allocation paths.** `arena_alloc` expresses region lifetime; general heap allocation requires a matching ownership and release policy. API names alone do not prove the selected backend implementation.
- **Backend-specific runtime dependencies.** The native `vir/rt/alloc` path uses syscall-backed allocation. The separate `vir/mem/alloc` interface calls `native_malloc`, `native_calloc`, `native_realloc`, and `native_free`; their lowering determines the actual runtime dependency. Zero-libc is not a blanket guarantee for every Vir allocation API.
- **Alignment is a contract.** The native runtime declares 16-byte alignment. This does not satisfy every possible SIMD or over-aligned type requirement; those require an appropriate aligned-allocation path.
- **Defined lifetimes.** Stack, arena, and heap lifetimes must be respected. Raw-pointer operations require additional care beyond what static analysis can establish.

---

## 2. Compile-Time Memory Passes

### 2.1. Escape analysis and SROA

Escape analysis and scalar replacement can remove eligible aggregate allocations, place scalars in registers, or reserve stack storage. Non-escaping status is an optimization opportunity, not a guarantee that every local entity or temporary buffer avoids the heap. Address-taking, aliasing, representation constraints, and backend support affect the result.

Verify allocation elimination in generated IR or machine code for the exact build and optimization settings. Stack placement still consumes stack space; register values may spill.

### 2.2. Borrow and ownership analysis

`sem_pass8_borrow.vri` is the compiler's borrow-analysis pass. Its existence does not establish complete pointer-provenance tracking or universal detection of double-free and use-after-free. Document guarantees only for cases supported and exercised by regression tests, particularly around raw pointers, casts, foreign calls, and explicit allocator operations.

### 2.3. Lexical-scope and sub-arena escape

The language contract applies one ownership/lifetime rule to ordinary control
scopes (`if`, `when`, `loop`, and `for`) and explicit `arena:` blocks. No
separate `escape` keyword is required:

- Moving an owned value into an owner that outlives the current scope, or
  returning it with `out`, is an escape.
- The compiler assigns the allocation to the nearest enclosing arena or other
  region that outlives every use. An implementation should select that region
  before code generation instead of allocating in the child arena and copying
  later.
- Promotion covers the complete reachable owned graph. Copying only an array,
  string, entity, or dictionary header while leaving its backing storage in the
  child arena is invalid.
- The source binding is invalid after the move. Borrows (`&` and `&mut`) may not
  outlive the source owner/arena. Raw pointers do not extend lifetime.
- Scope exit resets only non-escaping allocations. Escaping one value does not
  retain the entire child arena.

For nested arenas, promotion targets the nearest ancestor region satisfying the
required lifetime. A value that later crosses a function or task boundary may
require a second promotion under the target's ownership and synchronization
rules.

This is a language/backend requirement, not a claim that every current backend
already implements complete graph promotion. Until validated by positive,
negative, nested-graph, early-exit, and mutation tests, incomplete promotion must
be treated as unsupported rather than implemented with a shallow copy.

---

### 2.4. JIT relocation, pinning and frame migration

These rules refine §2.3 for the opt-in JIT generation transitions defined in
VIR-SPC-0001/0002/0003 §8; they do not weaken ordinary lexical ownership.

- **Distinct owners.** Compilation worker/job scratch, artifact-owned regions,
  session metadata, executable generations, application-owned graphs and
  suspended task frames have distinct lifetimes. Artifact ownership MUST be
  transferred before scratch reset. Code/metadata/dependencies remain live
  through every batch/call/frame/callback lease that can use them; reclamation
  MUST close new admission and wait for outstanding users. A code-version
  lease is not universal object reference counting or ownership of user data.
- **Precise native references.** At a cooperative session safepoint, relocation
  MUST identify every affected live root/reference using verified type,
  provenance, layout and final code-location maps. Maps MUST distinguish
  references from pointer-shaped scalar bits and preserve valid aliases,
  cycles and interior-reference offsets wherever supported. No address-range
  guessing is permitted. Missing, stale or incomplete maps require defer/reject.
- **Pinning.** Pinning preserves an address only while its existing legal owner
  and borrow/FFI contract remain valid. Raw pointers do not create ownership,
  extend a lexical lifetime, permit use after reset, or retain an entire arena
  implicitly. Untracked raw/FFI references require a valid scoped pin or
  defer/reject; if the new layout cannot coexist with that pin, the affected
  generation transaction cannot commit. Pin release MUST be tied to a proven
  end of the relevant obligation, not guessed from thread activity.
- **Complete graph migration.** Migration MUST preserve logical identity,
  allowed alias/cycle relationships, provenance and shared/exclusive loans.
  An exclusive borrow cannot become multiple independent mutable loans.
  Automatic migration requires a proof of compatibility; added fields/types
  need explicit initialization or migration, never invented zero/null values.
  Unsupported interior, foreign or owned-resource cases require defer/reject.
  Staging MUST NOT create two semantic owners of a Move value or resource.
- **OSR.** Frame replacement is permitted only at a supported safepoint with
  complete locals/register/stack-slot, initialization/moved-value, borrow,
  arena/owner and continuation/cleanup maps for the actual optimized code.
  OSR MUST neither resurrect a moved value nor skip/replay observable work.
  Normal/error/cancel paths and pending ensure/revert obligations execute
  exactly once, with required data live. Arena marks/owned allocations must
  remain valid for the continuation. An unsupported FFI or frame defers/rejects
  the transition; cooperative OSR does not rewrite arbitrary native PCs.
- **Tasks and external resources.** Suspended frames, pending payloads/results
  and late callbacks participate in affected-root/dependency accounting;
  stopping runnable OS threads alone does not establish their safety.
  Task thread-affinity pinning is distinct from object relocation pinning.
  Neither memory reset nor generation retirement closes files/sockets/locks
  in place of their normal cleanup contract; foreign callbacks must not retain
  raw addresses into retired storage.
- **Representation and cost.** Precise maps may be out-of-band metadata for
  opted-in migration/OSR. They MUST NOT mandate per-value headers, boxing,
  handles, GC/ARC or scheduler infrastructure for ordinary programs. Native
  unboxed/flat representations remain governed by VIR-SPC-0017/0018 §4.8.10.
  O(1) watermark bookkeeping does not imply constant graph-migration cost,
  zero pause, bounded RSS independent of live data, or zero retained versions.

This is the normative memory contract, not an assertion that the current
compiler/JIT implements relocation or OSR. VIRC-ISS-0121/0131/0132/0133 retain
implementation, negative/mutation, target and measured-memory qualification.

## 3. Runtime Allocator Architecture

### 3.1. Platform page allocation

`stdlib/vir/rt/alloc.vri` provides `page_alloc` and `page_free` as backing-memory operations for the native runtime.

**Page size belongs to the target platform, not the instruction-set name alone.** The current source declares `PAGE_SIZE = 16384` with a macOS ARM64 comment. Treat this as a target-specific implementation choice, not a universal constant. An ARM64 target does not by itself establish a 4 KiB or 16 KiB page size.

A portable backend must obtain the applicable granularity from platform initialization or a validated target configuration. A future query such as `platform_page_size()` would be an API proposal, not an existing API asserted by this document. WebAssembly linear-memory pages must be handled under its own backend contract.

The required allocation contract is:

1. Validate the size and check for overflow before rounding.
2. Round to the applicable allocation granularity.
3. Request backing memory and interpret failure using the platform syscall/error convention.
4. Preserve the mapping extent needed for release.

Do not assume a raw syscall failure is always represented by a negative integer. The platform adapter must normalize errors consistently with callers.

Mapping or unmapping memory involves OS work. Reserving virtual memory does not guarantee that all pages are resident or that later accesses avoid page faults.

### 3.2. Region-based bump arenas

An arena groups allocations under one lifetime. Its bookkeeping is:

```text
[base address | capacity | current offset]

base → [allocated, aligned ranges][remaining capacity] ← base + capacity
```

- **`arena_new(size)`** obtains backing memory. The current native implementation enforces a minimum backing size, so a small request need not produce an equally small mapping.
- **`arena_alloc(arena, size)`** checks capacity and advances an aligned offset. Within an existing arena, allocator bookkeeping is O(1); touching the returned memory may still fault. The current implementation returns 0 when capacity is insufficient.
- **`arena_reset(arena)`** resets the offset and invalidates prior allocations for further use. Bookkeeping is O(1), with no per-object walk in this implementation. It does not zero memory, run object cleanup, or release the mapping. “One CPU cycle” is not a valid latency guarantee.
- **`arena_destroy(arena)`** releases the backing mapping. It is independent of the number of objects allocated inside a single arena, but `munmap` has kernel and virtual-memory costs. It is not a constant-cycle operation. A future arena with multiple segments must also account for those segments.

Before reset or destruction, finish all uses of the arena's objects and release any non-memory resources they own. Releasing an arena does not automatically close file descriptors or perform arbitrary per-object cleanup.

For compiler-managed lexical/sub-arenas, escape analysis must place or promote
escaping owned graphs before the child watermark is restored. Consequently,
reset invalidates all allocations that remain in that arena, while promoted
values continue under their destination owner's lifetime. Manually calling
`arena_reset` on an explicit low-level arena handle does not perform promotion;
the caller must ensure that no live value or pointer still refers to it.

A request can allocate a 1 KiB input buffer and a 4 KiB parse workspace from the same arena, check both allocation results, use them, and destroy the arena when the request finishes. This expresses the intended lifetime without promising that the entire operation has constant latency.

### 3.3. Two-Level Segregated Fit (TLSF) O(1) heap and real `free()`

The native runtime (`stdlib/vir/rt/alloc.vri`) implements a segregated Two-Level Segregated Fit (TLSF) allocator for independently released heap allocations with strict $O(1)$ worst-case time complexity, eliminating all linear search loops:

- **Segregated free lists with two-level bitmapped indexing**:
  - First-level ($FL$) size classes: 28 classes ($FL = 0 \dots 27$), spanning power-of-two ranges from $2^5 = 32\text{ B}$ up to $2^{32} = 4\text{ GB}$.
  - Second-level ($SL$) linear subdivisions: 16 subdivisions per $FL$ class ($SL = 0 \dots 15$, $SL\_INDEX = 4$), providing a total of $28 \times 16 = 448$ segregated bins.
  - Primary bitmap `fl_bitmap: i64` and secondary bitmap array `sl_bitmap: [i64; 28]` record non-empty bins.
  - Constant-time bin search uses branchless bit-scan routines `tlsf_fls` (finding the most significant set bit) and `tlsf_ffs` (finding the least significant set bit) to map requested sizes to bins and locate the smallest non-empty suitable bin in bounded instruction count.
- **Intrusive doubly-linked lists**:
  - Each segregated bin head points to a circular intrusive doubly-linked list of free blocks via `prev_free` and `next_free` pointers embedded directly in free block payloads.
  - Insertion and unlinking operations execute in strict $O(1)$ time without traversing any list nodes.
- **Boundary-tag layout & bidirectional coalescing**:
  - Block header layout:
    ```text
    Allocated block:
    [size_and_flags: i64][prev_size: i64][payload (16-byte aligned)...]
    Free block:
    [size_and_flags: i64][prev_size: i64][prev_free: i64][next_free: i64][unused...]
    ```
  - Allocation flags: bit 0 encodes `PREV_FREE (1)`, bit 1 encodes `CURR_FREE (2)`.
  - Right/forward neighbor lookup: calculated directly via `ptr + size`. If bit 1 (`CURR_FREE`) is set, the right neighbor is unlinked in $O(1)$ and merged.
  - Left/backward neighbor lookup: if bit 0 (`PREV_FREE`) is set, the preceding neighbor is located at `ptr - prev_size`, unlinked in $O(1)$, and merged.
  - Sentinel blocks: a 0-size allocated block marks the end of each mapped heap region to prevent coalescing past segment boundaries.
- **Exact accounting and integrity verifier**:
  - `g_heap.used` tracks strictly live payload bytes, decremented only by the payload of the freed block without double-counting previously merged neighbors.
  - `heap_verify() -> int` validates internal consistency: bitmap-to-bin correspondence, doubly-linked list symmetry, neighbor boundary tag reciprocity, and allocation flag sanity.
- **Backend lowering status**:
  - ARM64 and x86-64 lower `free`/`vir_free` to the native heap runtime.
  - Wasm uses its separate linear-memory slab/free-list implementation.
  - The direct RISC-V executable emitter rejects calls and arena/heap memory
    intrinsics with `E-RISCV-UNSUPPORTED`; it must not emit a no-op that appears
    to implement release or promotion.
- **Empirical verification**:
  - Storage reuse: `tests/memory_contract/heap_alloc_free_reuse.vri` (exact pointer identity on sequential allocation and release).
  - Bounded kernel RSS: `tests/memory_contract/heap_bounded_rss_reuse.vri` (10,000 iterations $\times 4\text{ KB}$ with OS kernel measurement via `sys_getrusage`, asserting $\Delta\text{RSS} \le 128\text{ KB}$ and `heap_verify() == 1`).
  - Adversarial TLSF-bin complexity contract: `tests/memory_contract/heap_complexity_adversarial.vri` (fragmented small allocations with worst-case bin inspection steps $\le 8$).
  - Direct-map collision deletion: `tests/memory_contract/direct_hash_collision_delete.vri` inserts colliding keys, removes the cluster head, and verifies that later entries remain reachable.
  - Structural disassembly verification: `tools/gap_contract_runner.py` disassembles binaries via `otool -tv` / `objdump -d` asserting branch instructions (`bl vir_free` / `heap_free`).

### 3.3.1. Allocator concurrency capability

STLB-SPC-0002 governs the native stdlib TLSF provider: its shared heap control
state is single-threaded and MUST NOT be treated as synchronized. The separate
compiler TLSF provider also declares HEAP_THREAD_SAFE false in the inspected
source; qualification of one provider does not qualify another.

Worker-private scratch or thread-owned arenas do not synchronize heap globals.
Concurrent allocate/free/reallocate and allocator-metadata inspection require
a provider with proven synchronization or exclusive ownership over that state.
Artifact-region handoff MUST include the owner/release protocol, including
whether release can legally occur on another worker. The contract does not
select a new allocator algorithm, impose a pipeline-wide lock or make a
single-threaded provider silently safe. Bounds for bin bookkeeping do not
bound lock contention, page faults, OS work or total allocation latency.

### 3.4. Size-class slab pools

`core/src/slab_alloc.c` contains a C implementation of reusable size-class pools. Its presence does not establish that a particular self-hosted native compiler uses this path.

The configured region classes are 64 KiB, 1 MiB, 8 MiB, and 64 MiB. Headers occupy part of these regions; class size must not be presented as an unconditional usable-payload size. Oversized allocations use a separate mapping path.

Reusing a cached region requires O(1) stack bookkeeping. Pool misses obtain fresh backing memory; oversized frees and frees to a full cache may release mappings.

Reuse can avoid a new mapping syscall and often reuses resident pages. It does **not** guarantee absence of page faults: memory pressure or explicit page reclamation can make future accesses fault again.

The current implementation uses a global singleton with ordinary pool counters and free-stack accesses. Do not describe it as a lock-free thread-local allocator or promise safe concurrent use without a defined synchronization or ownership policy.

### 3.5. Loop lifetimes, reclamation and implementation boundary

**Normative contract.** Each iteration of `when ... loop`, `loop`, and
`for ... do` is a lexical lifetime boundary under §2.3 for compiler-managed
owned storage. Raw allocations/explicit low-level handles retain their API's
ownership and release obligations; scope exit does not infer ownership or
automatic free from a raw pointer. Reclaim or reuse
non-escaping temporary storage after its last use on fallthrough, `skip`,
`break`, `out` and error propagation. Run required cleanup while its inputs
remain live. A proven allocation-free path may omit physical mark/reset work.
Place escaping owned graphs in the nearest sufficient ancestor/destination
region, or promote the complete graph before child storage is invalidated.
Escaping one value does not retain unrelated iteration temporaries. No borrow
or raw pointer extends its referent's lifetime.

With bounded per-iteration temporary work and a bounded program-retained live
set, temporary arena usage must not grow merely with completed iterations.
A program that retains one additional result per iteration can legitimately
grow its live set. This does not guarantee flat OS RSS: retained allocator pages,
fragmentation, mappings, stacks and external resources have separate costs and
policies. Reset bookkeeping for one arena segment is O(1); promotion can depend
on graph size, and cleanup/OS work is not free. Normal code does not require
explicit `arena:` wrapping. Explicit arenas remain useful for narrower scratch
phases or byte budgets and obey the same lifetime rules.

**Implementation status (`virc 2026.2.55`, 2026-12-10 — `VIRC-RPT-0139`).**
`scan_has_local_arena_alloc_depth` in `compiler/src/lower/ast_to_mir/expr.vri`
recognizes `ArrayLiteral`, `EntityLiteral`, `DictLiteral`, `TupleExpr`,
`EnumConstruct`, `InterpExpr`, `MapExpr`, `BundleExpr`, string `+`/concat
helpers, positional entity constructors, `flux`/`flux_splat`, and transitive
Vir helper calls (`find_func_ast` up to depth 6, including module-qualified
calls). `should_enable_loop_auto_arena` and `scan_loop_has_indirect_escape` in
`compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri` govern all six loop
forms (`when`, `while`, `loop`, `for i in a..b`, `for x in arr`, `for k, v in dict`)
with `MIR_MEM_MARK`, selective deep-graph `MIR_MEM_PROMOTE` of escaped loop-carried
bindings on normal/skip/break/out exits, and `MIR_MEM_RESET` of unrelated scratch,
while guarding coroutine frames (`g_coro_active == 0`) and nested-loop early
returns.

Conservative suppression remains active for loops that perform raw pointer/memory
operations, FFI/extern/unknown calls, `ref`/`out` parameter mutations, indirect
closure calls, global non-scalar stores, dict/non-scalar container mutations, or
explicit `arena:`/`try`/`throw` blocks; those low-level or indirectly mutating
paths continue to use explicit `arena:` scopes when narrower reclamation is
desired.

`tests/language_closure/loopHelperReclamation.vri` (`LIFETIME-HELPER-001`) and
`tests/language_closure/loopReplacement.vri` (`LIFETIME-REPLACEMENT-001`) verify
bounded active arena cursor movement (`ending - beginning <= 4096`) across 4,096+
iterations for helper-only loops, entity/tuple loops, helper replacement, nested
owned-graph promotion, scalar array stores, and `skip`/`break`/`out` exits across
`-O0`..`-O3`, alongside `tests/memory_contract/manifest.tsv` (150/150 PASS).
`tests/memory_contract/loop_implicit_arena_rss.vri` and
`loop_implicit_arena_escape.vri` remain functional controls. Backend coverage for
Wasm/RISC-V promotion remains tracked separately under §6.1. The bilingual
normative language counterparts are `VIR-SPC-0017` / `VIR-SPC-0018` §4.6.1.

### 3.6. Runtime bounds enforcement of `arena(capacity: N)`

Lexical arena blocks specifying explicit byte capacities (`arena(capacity: N) do ... end`) enforce runtime bounds checks at block boundary:

- **Hardware watermark check**: At the end of the block, the total allocation volume within the arena is evaluated against the capacity: `(cur_bump - mark_vreg) > cap_opnd`.
- **Deterministic trap**: If the allocated bytes exceed the declared capacity, execution immediately traps with process exit status `99`.
- **Contract tests**: Verified by `tests/memory_contract/arena_capacity_enforced_exceeded.vri` (traps with exit 99 when exceeded) and `tests/memory_contract/arena_capacity_enforced_ok.vri` (succeeds with exit 0 when within capacity).

---

## 4. Standard Library API Boundaries

`vir/mem/alloc` and `vir/rt/alloc` are distinct interfaces. Resolve the imported module and backend before reasoning about an allocation's implementation.

The general-memory interface provides `alloc`, `alloc_zeroed`, `try_alloc`, `realloc`, and `free` through native allocation hooks. The native runtime defines arena operations `arena_new`, `arena_alloc`, `arena_reset`, and `arena_destroy`, along with its heap and page operations. This listing describes API roles, not interchangeable signatures or a guarantee of identical failure semantics.

A complete allocator contract must state:

- Zero-size and allocation-failure behavior.
- Alignment and overflow handling.
- Whether memory is initialized.
- Ownership, valid release operations, and behavior on failed reallocation.
- Thread-safety and backend dependencies.

Read source together with the selected native-hook lowering to determine the concrete memory path. Generated code and runtime tests establish whether the intended path is actually taken.

---

## 5. Cost Model and Comparison Method

No fixed runtime-size or pause-time ranking is specified here. Allocator/runtime code occupies space even without a GC; binary size also depends on linking, optimization, enabled features, and the target.

Useful distinctions are:

- **Scalar/stack placement:** can eliminate a heap operation for eligible values; does not imply zero instructions or zero memory use.
- **Arena reset:** constant bookkeeping for one arena; does not perform object-specific cleanup.
- **Arena destruction:** releases backing mappings; measure OS cost separately from object count.
- **General heap:** search, fragmentation, and release costs depend on implementation and allocation history.
- **Slab reuse:** cheap cached allocation, with retained-memory and size-class tradeoffs.

Language ownership rules alone do not determine fragmentation. Cross-language comparisons must name the actual allocator, runtime version, target, build flags, and workload. Compare equivalent resource-cleanup semantics rather than treating bulk arena release, individual destruction, and tracing collection as identical operations.

For reproducible measurements, record binary size and runtime dependencies, allocation throughput, tail latency, peak/resident memory, retained pool capacity, page faults, and syscall counts. Separate warmed-cache results from first-touch and pool-growth behavior.

---

## 6. Verification and Memory Diagnostics

Validation should cover zero-initialization, alignment, allocation isolation, capacity exhaustion, size overflow, failure propagation, realloc behavior, and arena lifetime boundaries. Tests must assert expected results; the existence of a test file is not evidence of a passing implementation.

Inspect IR or machine code to verify stack/SROA claims. Test actual coalescing cases and free-list invariants before claiming stronger heap behavior. Concurrent use requires separate synchronization tests.

Debug symbols alone do not enable AddressSanitizer instrumentation or make a custom allocator visible to Valgrind. Tool support depends on the backend, platform, generated instrumentation, and any custom-allocator integration. No automatic sanitizer integration is guaranteed by this document.

### 6.1. Empirical Contract Verification Matrix

The following historical results describe their named fixtures and recorded
targets; they are not universal backend or lifetime guarantees. The active
contract execution path is the native `bin/vir-test` runner. Functional output,
structural memory checks and OS measurements are separate evidence classes.

| Category | Test Fixture | Contract / Invariant Verified | Result |
| :--- | :--- | :--- | :--- |
| **TLSF Bin Complexity** | `MEM-HEAP-003` | Bounded bin inspection on fragmented small-block allocation | **PASS** (1) |
| **Direct-Map Collision Deletion** | `MEM-HEAP-007` | Removing a collided hash-cluster head preserves lookup of subsequent entries | **PASS** (1) |
| **Wasm Slab Reuse** | `MEM-WASM-001` | A released linear-memory size-class slot is reused by the next equal-size allocation | **PASS** (1) |
| **Kernel RSS Reuse** | `MEM-HEAP-002` | 10,000 iterations $\times 4\text{ KB}$ allocations with OS kernel RSS check (`sys_getrusage`), $\Delta\text{RSS} \le 128\text{ KB}$ | **PASS** (10000) |
| **Storage Reuse** | `MEM-HEAP-001` | Sequential allocate-free-allocate returns identical virtual address pointer | **PASS** (1) |
| **Disassembly Structural** | `MEM-STRUCT-001` | Machine code disassembled via `otool -tv` / `objdump -d` asserts concrete branch `bl vir_free` / `heap_free` | **PASS** (1) |
| **Implicit Loop Functional Control** | `MEM-LOOP-001` | Stdout confirms 10,000 literal-allocation iterations; no RSS or mark/reset oracle | Functional **PASS**; memory conformance pending |
| **Loop Escape Functional Control** | `MEM-LOOP-002` | Stdout confirms retained values after 10 iterations; no reclamation oracle | Functional **PASS**; graph reclamation pending |
| **Arena Capacity Trapping** | `MEM-CAP-001` | Runtime watermark check aborts process with exit status `99` when allocation exceeds capacity | **PASS** (exit 99) |
| **Arena Capacity Pass** | `MEM-CAP-002` | Executing within capacity limit completes normally with exit status `0` | **PASS** (exit 0) |
| **Deep Graph Promotion** | `MEM-DEEP-001..004`| Native macOS ARM64 execution of recursive graph promotion and early-exit paths | **PASS** (100%) |
| **Owned Graph Promotion** | `MEM-ESC-001..010`| Escape across nested arenas preserves deep graph backing memory across multiple scopes | **PASS** (100%) |
| **Borrow Invalidation** | `MEM-BOR-001..010` | Compile-time rejection with stable diagnostic when borrowing across arena resets | **PASS** (100%) |
| **CFG Escape Propagation** | `MEM-CFG-001..003` | CFG-wide phi equivalence propagation prevents premature sub-arena reset | **PASS** (100%) |
| **Cleanup & Reset Invariants**| `MEM-CLEAN-001..005`| Arena unwinding across normal exit, break, skip, out, throw, and ensure | **PASS** (100%) |

**Summary Gate Verification:**
- Memory Contract Suite (`tools/gap_contract_runner.py`):
  - `-O0`: **51 / 51 PASS (100%)**
  - `-O1`: **51 / 51 PASS (100%)**
  - `-O2`: **51 / 51 PASS (100%)**
  - `-O3`: **51 / 51 PASS (100%)**
  - Total across all 4 opt levels: **204 / 204 PASS (100%)**
- Compiler Group 27 Integration Suite (`./run_tests.sh 27`): **57 / 57 PASS (100%)**
- Compiler Full Min Suite (`./run_tests.sh min`): **276 / 276 PASS (100%)**

The Wasm row establishes slab reuse only; the remaining native results do not
establish equivalent Wasm or RISC-V behavior.
Wasm rejects `MIR_MEM_PROMOTE` with `E-WASM-UNSUPPORTED` until it has a
persistent parent-region allocator and recursive graph copier. The direct
RISC-V emitter likewise rejects calls and memory intrinsics rather than
silently emitting no-ops. Backend support must be reported separately from the
native contract suite.

### 6.2. Bit-for-Bit Self-Host Bootstrap Convergence

Self-host fixed-point convergence is verified by compiling the unchanged source
with one repaired self-host generation and then recompiling it with the result.
The two final executables are bit-for-bit identical: 17,269,807 bytes with
SHA-256 `00a32bcfe690c3af95b80bf4aecceedb6d2f3a0886747c1f49e54d105e1f0948`.

- **Bit-for-Bit Comparison**:
  ```shell
  cmp scratch/virc_phase2_repair_s4 scratch/virc_phase2_repair_s5
  # Exit code: 0 (0 byte differences)
  ```
- **Cryptographic Hash (SHA-256)**:
  - Final generation 1: `00a32bcfe690c3af95b80bf4aecceedb6d2f3a0886747c1f49e54d105e1f0948`
  - Final generation 2: `00a32bcfe690c3af95b80bf4aecceedb6d2f3a0886747c1f49e54d105e1f0948`
- **Installed Compiler**: `bin/virc` is synchronized to the second converged generation.

## 99. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-10-02 | 1.0.0 | Migrated from `docs/MEMORY_MANAGEMENT.md` and assigned stable ID `VIR-SPC-0005` |
| 2026-11-12 | 1.1.0 | Reconciled lexical/loop escape requirements, separated current scanner/reset limitations from semantics, corrected stdout-only loop evidence and allocator cost claims under VIR-ISS-0021/0022 and VIR-PLN-0015 |
| 2026-12-03 | 1.2.0 | VIR-ISS-0025: specified JIT-native reference relocation, scoped pinning, complete-graph/OSR ownership and exactly-once cleanup, distinct artifact/code/task lifetimes, provider-qualified allocator safety and cost/absence boundaries; implementation qualification remains separate. |
| 2026-12-10 | 1.2.0 | Updated §3.5 implementation status note to reflect `virc 2026.2.55` (`VIRC-RPT-0139`): transitive helper/aggregate loop auto-arena reclamation across all 6 loop forms with selective graph promotion and measured bump-cursor contract coverage (`LIFETIME-HELPER-001`); normative contract unchanged. |
