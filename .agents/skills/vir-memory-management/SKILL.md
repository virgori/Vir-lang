---
name: vir-memory-management
description: >-
  Design, write, audit, and verify Vir ownership, moves, borrows, escape
  analysis, lexical lifetimes, explicit and implicit sub-arenas, promotion,
  cleanup, and allocator/backend behavior.
---

# Vir memory, ownership, and arenas

Use after `vir-lang`. Read
[`references/arena-ownership.md`](references/arena-ownership.md) for source-level
work and [`references/verification.md`](references/verification.md) for compiler,
runtime, or backend claims.

## Governing contract

Read `VIR-SPC-0005`, the memory sections of `VIR-SPC-0017` / `0018`, and the
relevant current fixture under `tests/memory_contract/`. For allocator APIs,
inspect the exact imported module and implementation; `vir/mem/alloc` and
`vir/rt/alloc` are not interchangeable.

## Core rules

- **Lexical Scopes are Natural Arenas**: Normal Vir code does **not** need explicit `arena:` blocks. Every function body (`func ... end.`), control block (`if ... do ... end`, `when ... loop ... end`, `loop ... end`, `for ... do ... end`), and loop iteration is already a lexical lifetime boundary with automatic mark/reset semantics (`VIR-SPC-0005 §2.3, §3.5`).
- **No Mandatory `arena:` Wrapping**: Never wrap ordinary functions, scripts, or application code in an `arena:` block. Write natural Vir code.
- **When Explicit `arena:` is Used**: Use explicit `arena:` or `arena(capacity: N):` strictly when enforcing a hard capacity watermark ceiling (`capacity: N`) or isolating a localized scratchpad hotspot within a single large routine without splitting functions.
- **Copy vs Move**: Copy values may be copied. Move values transfer ownership and invalidate the source binding.
- **Borrow Lifetime**: `&` is a shared borrow; `&mut` is exclusive. A borrow cannot outlive its owner or arena boundary and cannot cross an arena reset.
- **Owned Escape and Promotion**: An owned graph may escape a child scope by move or `out`. The compiler automatically promotes the complete reachable graph into the nearest enclosing region with sufficient lifetime. Do not shallow-copy only a header.
- **Raw Pointers**: A raw pointer (`ptr`) does not extend lifetime or participate in automatic promotion.
- **External Resources**: Arena reset reclaims memory only. Use `ensure`/`revert` or explicit close methods for file descriptors, sockets, locks, and other external OS resources.

## Arena Boundaries (Ranh giới Arena)

An arena boundary defines a discrete lifetime frame in Vir:

1. **Boundary Definition**:
   - Function boundary: `func ... end.`
   - Block boundary: `if ... do ... end`, `when ... loop ... end`, `loop ... end`, `for ... do ... end`
   - Loop iteration boundary: per-iteration watermark save and reset for non-escaping loop-local allocations
   - Explicit sub-arena boundary: `arena: ... end` or `arena(capacity: N): ... end`
2. **Boundary Entry (Mark)**:
   - Captures the current allocation watermark. Allocations inside the boundary are scoped to this frame.
3. **Boundary Exit (Reset)**:
   - On scope exit (normal exit, early `out`, `break`, `skip`, or error unwind), the watermark is reset in $O(1)$ time, instantly reclaiming all non-escaping allocations.
4. **Boundary Escape (Graph Promotion)**:
   - When an owned value escapes across the boundary (via `out` or assignment to an outer binding), the compiler automatically promotes the entire reachable graph to the enclosing ancestor arena.
5. **Borrow Barrier**:
   - Borrows (`&` and `&mut`) are strictly forbidden from crossing an arena boundary to an outer scope or surviving across an arena reset. Compile-time borrow analysis enforces this with `[E5001]` / `[E5002]`.

## Important corrections to avoid false claims

- Do not claim that wrapping code in `arena:` is necessary for automatic memory management; normal scopes already manage lifetimes.
- Do not apply the obsolete blanket rule “a value created in an arena can never escape.” Current contract tests permit owned moves and `out` with graph promotion.
- Do not claim that manual `free` is required in idiomatic Vir; scope boundaries reclaim memory deterministically.

## Completion gate

For memory-sensitive changes, test positive and negative ownership paths,
nested arenas, every early exit (`break`, `skip`, `out`, `throw`), cleanup,
optimization levels, and each affected backend. Report unsupported backends
separately instead of generalizing one native result.
