---
id: "VIR-SPC-0029"
type: "SPEC"
domain: "VIR"
title: "Sub-Arena Lifetime Escape and Outer-Mutation Safety Contract"
status: "DRAFT"
version: "1.1.0"
language: "en"
spec_class: "CONTRACT"
aliases: []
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
    - "VIR-ISS-0029"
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
  - "contract"
---

# VIR-SPC-0029 — Sub-Arena Lifetime Escape and Outer-Mutation Safety Contract

## 1. Purpose

This contract specifies the normative compile-time safety rules preventing **dangling sub-arena raw pointers** when code inside an `arena: ... end` block (or a callee invoked within one) derives a **non-promotable raw `ptr`** (`alloc(size)` or address-of `&local`) from the inner sub-arena and stores it into an owner that outlives that `arena:` block. It operationalizes `VIR-SPC-0005` §2.3 **without conflicting with automatic graph promotion (`MIR_MEM_PROMOTE`)** for typed owned values (`entity`, `string`, `array`, `dict`).

## 2. Region Depth Model

Every lexical execution context has a statically known **arena region depth** $d \ge 0$:

- Function entry (caller-provided region): $d = 0$.
- Entering an explicit `arena: ... end` block (or compiler-inserted implicit loop sub-arena): $d' = d + 1$.
- Exiting the `arena: ... end` block restores depth $d$ and executes `MIR_MEM_RESET`, invalidating **all** non-promoted memory allocated at depth $\ge d'$.

Every local variable, `ref` parameter, and allocation carries a static region depth:

- A local variable declared at depth $d$ has owner depth $d_{\text{owner}} = d$.
- A `ref` or `out` parameter of a function has symbolic owner depth $d_{\text{param}} = d_{\text{caller}}$ (strictly outer to any `arena:` block entered inside the callee, and potentially outer to any `arena:` block active at a call site).
- Global variables have $d_{\text{owner}} = -1$ (process lifetime).
- Any value produced by built-in `alloc(size)`, or an arena-allocated `entity`/`array`/`dict`/`string` constructed at depth $d$, has allocation depth $d_{\text{alloc}} = d$ unless explicitly promoted to an outer depth.

## 3. Normative Rules

### Rule 1 — Typed Auto-Promotion vs. Non-Promotable Raw `ptr` Dominance

For any escape of value $v$ to an outer depth — via field store (`target.field = v`), index store (`target[i] = v`), raw pointer write, or direct `out v` from a function or `arena:` block:

- **Scalars:** If $v$ is an untainted scalar (`int`, `i8..i64`, `u8..u64`, `float`, `f32`, `bool`, non-payload `enum`), the store/return is **ALWAYS LEGAL** regardless of region depth.
- **Pure typed owned values (`entity`, `string`, `array`, `dict` with no tainted raw `ptr`):** Governed by `VIR-SPC-0005` **auto-promotion** (`MIR_MEM_PROMOTE` / `rt_promote_graph`). When escaping to an outer owner ($d_{\text{owner}}(\text{target}) < d_{\text{alloc}}(v)$), the compiler MUST promote the owned graph to the target's outer region rather than blanket-forbidding escape.
- **Non-promotable raw pointers (`ptr`) and tainted aggregates:**
  - Any raw `ptr` derived from built-in `alloc(size)` or `&local` at depth $d_{\text{alloc}}$ carries region taint $d_{\text{alloc}}$.
  - **Transitive aggregate taint:** Any `entity`, `array`, or `dict` containing (directly or transitively) a field/element with raw-`ptr` region taint $d_{\text{alloc}}$ is **excluded from auto-promotion** because `rt_promote_graph` lacks size/layout metadata for the raw memory behind the `ptr`.
  - **Integer-cast taint propagation (`ptr as int`):** Taint MUST propagate across `ptr as int`, integer pointer arithmetic (`base + offset`), and `int as ptr` so casting through `int` cannot bypass the check.
  - **Direct `out` rejection:** Returning a tainted raw `ptr` (`out alloc(n) as ptr`, `out &local`) or tainted aggregate out of an `arena:` block or function where $d_{\text{dest}} < d_{\text{alloc}}$ is **ILL-FORMED** and MUST be rejected identically to outer field assignment.
  - **External / FFI `ptr` exemption:** Raw pointers returned by `extern` / FFI calls or explicit persistent allocators (e.g., OS handles `NSWindow*`/`HWND`, manual TLSF heap per `STLB-ISS-0080`) carry external lifetime ($d_{\text{alloc}} = -1$) and are **NOT** tainted by the enclosing `arena:` block.

### Rule 2 — Inter-Procedural `ref` / `out` Parameter Propagation

A function `func f(ref target: T, ...)` that stores a freshly allocated sub-arena **raw `ptr`** (or tainted aggregate / tainted `ptr as int`) into `target` or a field reachable from `target` has the **mutates-ref-with-raw-arena-ptr** effect:

- Calling `f(outerVar)` from inside an `arena:` block where $d_{\text{current}} > d_{\text{owner}}(\text{outerVar})$ MUST be rejected at compile time (unless `outerVar` is itself owned within the same or deeper `arena:` block, i.e., $d_{\text{owner}}(\text{outerVar}) \ge d_{\text{current}}$).
- Conversely, a function `func g(ref target: T)` that only reads `target`, mutates **scalar** fields of `target`, stores external/FFI pointers, or stores pure auto-promotable typed values does NOT trigger raw-`ptr` rejection (and scalar-only `ref` callees MUST NOT needlessly suppress loop auto sub-arenas per `VIRC-ISS-0202`).
- **Call-chain depth, recursion, and indirect calls (function pointers):**
  - *Normative soundness target:* Inter-procedural `ref`/`out` effect inference SHOULD converge via fixed-point (SCC) over recursive call graphs, and unresolved indirect calls / function pointers accepting `ref`/`out` parameters inside an inner `arena:` block on an outer owner SHOULD fail-closed (`E5014`) unless annotated scalar-only.
  - *v1.1.0 implementation boundary (`virc 2026.2.123`):* Direct and transitive calls up to 4 hops are checked; call chains beyond 4 hops, recursive back-edges (beyond direct stores in the cycle), and unresolved function pointers are currently **fail-open** and tracked for follow-up fixed-point hardening.

### Rule 3 — Approved Patterns for Cross-Frame Growable Buffers & RSS Note

When a long-lived container (e.g., `UiTree`, `PaintList`, `TextInputState`) must grow while used inside a loop with sub-arenas, callers MUST use one of three legal patterns:

1. **Typed owned storage:** Use compiler-tracked typed `array` / owned collections eligible for `MIR_MEM_PROMOTE` instead of raw `ptr`.
2. **Outer-region pre-allocation / resize:** Ensure or grow backing buffers at the owner's outer region depth before entering the inner `arena:` block (e.g., `ensureWindowSurface(window)`).
3. **Explicit persistent allocator:** Back cross-arena growable buffers with the explicit manual TLSF heap / slab allocator (tracked by `STLB-ISS-0080`, $d_{\text{alloc}} = -1$) paired with deterministic `ensure` cleanup.

> **Operational note on Auto-Promotion vs. RSS:** `MIR_MEM_PROMOTE` guarantees **memory safety (no dangling pointers after `MIR_MEM_RESET`)**, NOT bounded RSS. Repeatedly allocating and promoting new strings/entities into an outer bump-arena variable inside a 60–120fps loop will still accumulate superseded copies in the outer bump arena unless storage is reused in-place or backed by a free-list/slab allocator.

## 4. Diagnostic Contract

Violations of Rules 1 or 2 MUST emit a deterministic compile-time error in the borrow/lifetime diagnostic family (`E5xxx`) containing:

1. The source location of the offending store or `ref`-mutating call inside the `arena:` block.
2. The origin of the inner `arena:` scope (region depth / line).
3. The outer target variable or `ref` parameter that outlives the `arena:` block.
4. Actionable remediation guidance (move the grow/allocation outside the `arena:`, pass a target owned inside the same `arena:`, or use an explicit outer-lifetime allocator).

## 5. Examples

### Rejected (Rule 1 & Rule 2)

```vir
entity Buffer:
    data: ptr
end.

func grow(ref buf: Buffer):
    buf.data = alloc(256) as ptr
end.

func bad() -> int:
    var buf = Buffer(data: alloc(64) as ptr) # depth 0
    arena:                                   # depth 1
        grow(buf)                            # ERROR [E5xxx]: inner-arena alloc stored into outer ref 'buf'
    end
    out 0
end.
```

### Accepted (Scalar `ref` mutation inside `arena:`)

```vir
entity WindowState:
    needsRedraw: bool
end.

func markDirty(ref state: WindowState):
    state.needsRedraw = true
end.

func good() -> int:
    var state = WindowState(needsRedraw: false) # depth 0
    arena:                                      # depth 1
        markDirty(state)                        # OK: scalar-only mutation
    end
    out 0
end.
```

## 6. Revision History

| Version | Date | Change |
|---|---|---|
| 1.0.0 | 2026-12-22 | Initial DRAFT contract for sub-arena lifetime escape and outer-mutation safety |
| 1.0.1 | 2026-12-22 | Scoped compile-time rejection strictly to non-promotable raw `ptr` (`alloc()` / `&local`) escapes, preserving `VIR-SPC-0005` auto-promotion for typed owned values |
| 1.1.0 | 2026-12-22 | Added transitive aggregate raw-`ptr` taint, `ptr as int` taint propagation, direct `out &local` rejection, FFI `ptr` exemption, approved cross-frame growable buffer patterns, and auto-promotion RSS note |
