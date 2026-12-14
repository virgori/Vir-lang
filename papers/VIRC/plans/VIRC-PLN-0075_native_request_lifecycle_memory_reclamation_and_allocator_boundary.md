---
id: "VIRC-PLN-0075"
type: "PLAN"
domain: "VIRC"
title: "Native request lifecycle memory reclamation and allocator boundary"
status: "COMPLETED"
created: "2026-10-25"
updated: "2026-10-25"
owners:
  - "compiler"
  - "runtime"
components:
  - "allocator"
  - "lir_codegen"
  - "stdlib"
related:
  issues:
    - "VIRC-ISS-0094"
  plans: []
  reports:
    - "VIRC-RPT-0090"
supersedes: null
superseded_by: null
tags:
  - "allocator"
  - "runtime"
  - "memory"
  - "http"
---

# VIRC-PLN-0075 — Native request lifecycle memory reclamation and allocator boundary

## 1. Objective

Resolve the unbounded memory accumulation and runtime aborts (exit 202 misaligned pointer and exit 203/134 unregistered TLSF block) observed in long-lived native HTTP request services (such as the I Ching divination engine under `intervir`). Establish a deterministic request arena lifecycle with $O(1)$ reclamation per request, repair codegen allocator stubs to maintain 16-byte alignment, enforce allocator boundary safety in runtime free stubs, and eliminate cross-request persistent buffer aliasing.

## 2. Source Issues

- VIRC-ISS-0094: Long lived native I Ching HTTP service grows memory and terminates after repeated casts

## 3. Scope

### In Scope

- Audit allocator, runtime stubs, stdlib `Vec`, and InterVir HTTP lifecycle.
- Add request-scoped arena lifecycle functions `rt_request_begin()` and `rt_request_end()` in `stdlib/vir/rt/alloc.vri`.
- Ensure 16-byte alignment in compiler LIR codegen stubs (`rt_stubs_base.vri`, `intrinsics.vri`).
- Guard allocator boundary in native free stubs (`calls.vri`, `rt_stubs_math/stub_emit.vri`) using bump arena header tags `*(p - 8) == 1`.
- Clean up obsolete storage in stdlib `Vec.grow_capacity` using `vir_free`.
- Protect persistent middleware state (`rate_limit.vri`) by allocating dedicated OS pages (`page_alloc(4096)`) outside the request arena.
- Self-host compiler verification and long-lived stress validation ($\ge 1000$ requests) on native Linux ARM64.

### Out of Scope

- Modifying the core TLSF block splitting or buddy pool algorithms.
- Changing high-level I-Ching divination business logic or token normalization algorithms.
- Replacing the epoll HTTP server architecture.

## 4. Current Architecture

Long-lived HTTP services built on InterVir accepted incoming client connections in an event loop.
- Dynamic allocations inside request handlers (JSON payloads, AST nodes, string interpolations, vectors) invoked `vir_alloc`, which forwarded to the global TLSF heap or an unbounded bump pointer without reclamation.
- Because request-scoped allocations were never freed or rewound, memory grew monotonically (~290 MiB per 10 requests).
- Furthermore, compiler codegen stubs (`int_to_str` allocating 40 bytes, `str_concat` allocating 8-byte descriptors) bumped the sub-arena pointer `*X28` without rounding to 16-byte boundaries. Subsequent allocations (such as TLSF headers requiring 16-byte alignment) received misaligned addresses, triggering exit code 202 (`heap_free` misaligned pointer assertion).
- When arena allocations were passed to `free()`, the free stub checked `X28 <= p < *X28`. Because Linux mmap maps multi-chunk arenas at descending virtual addresses, this range check failed, routing arena blocks to `heap_free` and aborting with exit code 203 / 134.
- In `intervir/middleware/rate_limit.vri`, a persistent clock buffer `g_rl_time_buf` was lazily allocated with `alloc(16)` during the first request, capturing space inside the active request arena. Subsequent request rewinds caused `ctx.req` to be placed on top of `g_rl_time_buf`, which was then corrupted with raw timestamp nanoseconds during `sys_clock_gettime`, triggering SIGSEGV (-11).

## 5. Proposed Architecture

1. **Request Arena Scope**:
   - Introduce `rt_request_begin()` and `rt_request_end()` in `stdlib/vir/rt/alloc.vri`.
   - Allocate a dedicated 64 MiB page buffer (`g_req_base = page_alloc(67108864)`) mapped via mmap.
   - When `g_in_request == 1`, `vir_alloc` routes to `req_arena_alloc(size)`.
   - On request completion, `rt_request_end()` resets `g_req_offset = 0`, reclaiming all request working memory in $O(1)$ without TLSF metadata operations or memory leaks.

2. **Strict 16-Byte Pointer Alignment in Compiler Codegen**:
   - Update `compiler/src/lower/lir_codegen/rt_stubs_base.vri` to align all arena bumps: `int_to_str` aligns bumped size to 48 bytes (from 40), `str_concat` aligns descriptor size to 16 bytes (from 8).
   - Update `intrinsics.vri` (`MIR_INTR_ENTITY`) to align entity struct allocations to 16 bytes: `(total + 15) and -16`.

3. **Robust Allocator Boundary Disambiguation**:
   - In `calls.vri` and `rt_stubs_math/stub_emit.vri`, check the arena block header tag `*(p - 8) == 1`. If tagged as an arena block, perform safe fast arena release and skip TLSF `heap_free`.

4. **Persistent Buffer Isolation**:
   - Persistent buffers that outlive single HTTP requests (such as rate limiter timestamps) must be allocated via `page_alloc(4096)` or global static heap, never via the request arena.

5. **Stdlib Vec Capacity Expansion Cleanup**:
   - In `stdlib/vir/core/vec.vri`, release previous data buffer `vir_free(old_data)` upon reallocating larger buffer capacity.

## 6. Design Decisions

### Decision 1: Per-Request Arena Reset vs Fine-Grained Object Freeing

**Decision:** Use a per-request rewound arena (`rt_request_begin`/`rt_request_end`) for all allocations occurring while `g_in_request == 1`.

**Rationale:** HTTP request processing produces hundreds of ephemeral allocations (JSON tokens, string fragments, scoring vectors) with identical lifetimes. Rewinding an arena pointer in $O(1)$ eliminates per-allocation TLSF fragmentation, prevents memory leaks from untracked temporary strings, and guarantees zero steady-state heap growth.

**Alternatives considered:** Manual `free()` for every intermediate string and vector. Discarded because Vir strings and complex expressions are pervasive and manual reclamation is error-prone.

**Trade-offs:** Any object intended to outlive the request must be explicitly allocated outside the request arena (e.g. via `page_alloc` or before entering request state).

### Decision 2: Disambiguating Arenas via Header Tag vs Address Ranges

**Decision:** Inspect `*(p - 8) == 1` in `free()` to identify bump arena blocks rather than testing pointer bounds against `X28`.

**Rationale:** The OS kernel allocator does not guarantee monotonic address ordering between separate `mmap` calls. On Linux ARM64, subsequent chunk mappings often reside at lower virtual addresses than earlier mappings, breaking contiguous range checks.

**Alternatives considered:** Maintaining a sorted registry of all mmap page ranges. Discarded due to runtime lookup overhead and complexity.

**Trade-offs:** 8-byte header overhead per bump arena allocation, which is already standard in the runtime ABI.

## 7. Implementation Plan

### Phase 1 — Runtime & Compiler Codegen Alignment Repairs
- Update `compiler/src/lower/lir_codegen/rt_stubs_base.vri`: 16-byte alignment on `int_to_str` and `str_concat`.
- Update `compiler/src/lower/lir_codegen/intrinsics.vri`: 16-byte alignment on `MIR_INTR_ENTITY`.
- Update `compiler/src/lower/lir_codegen/calls.vri` & `lir_codegen_x86/rt_stubs_math/stub_emit.vri`: inspect `*(p - 8) == 1` in free stubs.
- Update `stdlib/vir/core/vec.vri`: free old vector data buffer upon capacity expansion.

### Phase 2 — Request Arena & Framework Integration
- Implement `rt_request_begin()` and `rt_request_end()` in `stdlib/vir/rt/alloc.vri`.
- Integrate request scoping in `Desktop/Repo/intervir/http/app.vri`.
- Allocate `g_rl_time_buf` in `Desktop/Repo/intervir/middleware/rate_limit.vri` using `page_alloc(4096)`.

### Phase 3 — Verification & Validation
- Compile candidate binary and run 72-case forward and reverse regression suites.
- Execute 1,000-request sustained stress test on Linux ARM64 Quizzman.
- Synchronize compiler generated sources and execute self-hosting compiler build (`bin/virc`).
- Run core test suite (`./run_tests.sh min`).

## 8. Compatibility

- Source compatibility: Fully backwards compatible. No syntax changes.
- ABI: Preserves standard 16-byte alignment expected by ARM64 AAPCS and Linux x86-64 SYSV ABIs.
- Stdlib behavior: Transparent to user code. Long-lived request servers gain bounded memory characteristics.

## 9. Migration

No migration required. Existing applications continue to compile and link normally. Services opting into request arena lifecycle call `rt_request_begin()` and `rt_request_end()`.

## 10. Validation Plan

- Core compiler tests: `./run_tests.sh min` covering all test groups.
- Self-host compiler bootstrap: `bin/virc` compiling `virc.vri` to produce `bin/virc_stage1`, verified against test fixtures.
- Regression suite: 72 test cases in forward and reverse order on Linux ARM64 target.
- Long-lived stress gate: 1,000 sequential requests monitoring RSS and TLSF heap delta.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Persistent state allocated inside request arena | Low | High | Enforce dedicated `page_alloc` for middleware buffers; audit cross-request data structures |
| Request arena overflow if single request exceeds 64 MiB | Low | Medium | Re-route to TLSF heap or grow arena dynamically if request payload exceeds limit |
| Freeing arena blocks outside request boundary | Low | Low | Free stub safely ignores or fast-reclaims arena blocks based on `*(p - 8) == 1` |

## 12. Rollback Strategy

Changes are isolated to runtime allocation paths and codegen alignment padding. If regressions arise, revert the alignment arithmetic in `rt_stubs_base.vri` and disable `g_in_request` routing in `alloc.vri`.

## 13. Exit Criteria

- [x] Implementation completed across compiler codegen, stdlib, and InterVir.
- [x] Core test suite passes (`./run_tests.sh min`).
- [x] Acceptance criteria satisfied (forward/reverse 72-case suites, 1000-request stress test with zero heap leakage).
- [x] Report generated (`VIRC-RPT-0090`).
- [x] Linked issue (`VIRC-ISS-0094`) closed and validated via `./paper validate`.

## 14. Related Papers

- VIRC-ISS-0094: Long lived native I Ching HTTP service grows memory and terminates after repeated casts
- VIRC-RPT-0090: Native HTTP request memory reclamation and allocator alignment verification

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Initial plan drafting |
| 2026-10-25 | Linked VIRC-RPT-0090, updated architecture and implementation sections |
| 2026-10-25 | Plan marked COMPLETED after successful verification |
