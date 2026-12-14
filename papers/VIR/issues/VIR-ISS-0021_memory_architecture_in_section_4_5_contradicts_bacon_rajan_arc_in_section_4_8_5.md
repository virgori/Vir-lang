---
id: "VIR-ISS-0021"
type: "ISSUE"
domain: "VIR"
title: "Memory architecture in Section 4.5 contradicts Bacon-Rajan ARC in Section 4.8.5 of VIR-SPC-0017"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-09"
updated: "2026-11-12"
owners:
  - "language-spec"
  - "memory-management"
components:
  - "specification"
  - "memory-architecture"
  - "escape-analysis"
related:
  issues:
    - "VIR-ISS-0022"
  plans:
    - "VIR-PLN-0010"
    - "VIR-PLN-0015"
  reports:
    - "VIR-RPT-0010"
    - "VIR-RPT-0015"
supersedes: null
superseded_by: null
tags:
  - "spec-inconsistency"
  - "arena"
  - "arc"
  - "borrow-checker"
---

# VIR-ISS-0021 — Memory architecture in Section 4.5 contradicts Bacon-Rajan ARC in Section 4.8.5 of VIR-SPC-0017

> Correction 2026-11-12: architecture wording re-verified and closed for
> specification reconciliation only; see the current disposition below. Original
> investigation/closure text is historical; no all-backend conformance is claimed.

## 1. Summary

There is a direct architectural contradiction within `VIR-SPC-0017` (Language Specification English) and `VIR-SPC-0018` (Language Specification Vietnamese) between Section 4.5 ("Memory Architecture") and Section 4.8.5 ("3-Tier Automatic Escape Analysis & Arena/Stack Promotion Engine"). Section 4.5 explicitly establishes that Vir uses three memory regions (Stack, Arena, Static) with zero garbage collection and no reference counting, achieving memory safety through compile-time borrow checking and scope/sub-arena resets. Conversely, Section 4.8.5 claims that Level 2 (`GlobalEscape`) allocations target "Thread-Safe Heap ARC" managed automatically via a "Bacon–Rajan ARC" (Atomic Reference Counting with Cycle Collector). This introduces an unverified runtime RC mechanism that contradicts Vir's foundational zero-GC, zero-RC architecture.

## 2. Context

- `VIR-SPC-0017` §4.5 explicitly dictates:
  - "Vir uses three memory regions with no garbage collector: Stack, Arena, Static."
  - "No GC, no reference counting."
  - "Compile-time: borrow checker (§4.8) tracks ownership, `&` / `&mut`, moves, and inserts drops — memory safety without runtime RC."
- Furthermore, `VIR-SPC-0017` §4.6 and `VIR-SPC-0005` (Memory Management Specification) §2.3 dictate that owned objects escaping lexical scopes or child sub-arenas are promoted into enclosing arenas with sufficient lifetime (or parent arena bump allocation).
- However, in `VIR-SPC-0017` §4.8.5 (and `VIR-SPC-0018` §4.8.5), the 3-Tier table defines:
  ```text
  | Level 2 (GlobalEscape) | Thread-Safe Heap ARC | Syscall / Heap | Automatic via Bacon–Rajan ARC |
  ```
  and the accompanying code example states:
  ```vir
  # Level 2 (GlobalEscape): Return value escapes to caller and is safely allocated on Heap ARC
  let result = [sum, dot]
  out result
  ```
- The Vir self-hosted compiler (`compiler/src/`) and runtime (`stdlib/vir/rt/alloc.vri`) implement bump arenas, watermark resets, and TLSF segregated fit pools, without any trace of Bacon-Rajan ARC or cycle collection.

## 3. Expected Behavior

- The Vir Language Specification (`VIR-SPC-0017` and `VIR-SPC-0018`) MUST remain internally consistent across all memory architecture and escape analysis sections.
- Section 4.8.5 MUST align with Section 4.5 and `VIR-SPC-0005`: Level 2 escaping allocations MUST be defined in terms of parent arena / caller arena promotion or long-lived heap allocation governed by compile-time ownership and drop insertion, NOT runtime Bacon-Rajan reference counting.
- Any reference to ARC or cycle-collecting garbage collection MUST be removed or explicitly identified as a historical/rejected design alternative.

## 4. Actual Behavior

- Section 4.5 and Section 4.8.5 present diametrically opposed memory paradigms in the same normative document: Section 4.5 repudiates reference counting ("no reference counting", "without runtime RC"), whereas Section 4.8.5 presents Bacon-Rajan ARC as the canonical engine for GlobalEscape values.

## 5. Reproduction

1. Inspect `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md` lines 715–742 (§4.5): observe explicit rule "No GC, no reference counting".
2. Inspect lines 939–967 (§4.8.5): observe Table entry `| Level 2 (GlobalEscape) | Thread-Safe Heap ARC | Syscall / Heap | Automatic via Bacon–Rajan ARC |`.
3. Inspect `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md` lines 668–685 (§4.5) and lines 881–890 (§4.8.5) for the identical discrepancy.
4. Grep compiler sources (`compiler/src/`): observe zero implementations of Bacon-Rajan ARC headers, cycle collection queues, or atomic refcount fields.

## 6. Evidence

- CONFIRMED: `VIR-SPC-0017` line 729: `- No GC, no reference counting`.
- CONFIRMED: `VIR-SPC-0017` line 740: `- Compile-time: borrow checker (§4.8) tracks ownership, & / &mut, moves, and inserts drops — memory safety without runtime RC`.
- CONFIRMED: `VIR-SPC-0017` line 947: `| Level 2 (GlobalEscape) | Thread-Safe Heap ARC | Syscall / Heap | Automatic via Bacon–Rajan ARC |`.
- CONFIRMED: `VIR-SPC-0017` line 964: `# Level 2 (GlobalEscape): Return value escapes to caller and is safely allocated on Heap ARC`.
- CONFIRMED: `compiler/src/lower/ast_to_mir/` and `compiler/src/backend/` only emit arena bump allocations, watermark marks/resets, and stack allocations.

## 7. Scope

### Affected

- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md` §4.8.5.
- `papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md` §4.8.5.
- Any downstream documentation or training materials referencing "Bacon–Rajan ARC" in Vir.

### Not affected / Unknown

- Compiler codebase and runtime binaries (already free of Bacon-Rajan ARC).
- Section 4.5, 4.6, 4.7 canonical arena models.

## 8. Impact

Severity S2 (Specification Integrity / Core Architectural Contradiction), Priority P2.
Causes severe confusion for runtime engineers, compiler authors, and users regarding Vir's true memory guarantees. If taken literally, implementers would expect refcount fields and cycle collector routines, which directly undermine Vir's deterministic low-latency guarantees.

## 9. Preliminary Analysis

- CONFIRMED: Section 4.8.5 was written during a speculative proposal phase (or drafted from an earlier draft concept) without reconciling with the canonical Section 4.5 zero-RC invariant.
- CONFIRMED: The active compiler operates purely on Bump Arenas, watermark restores, and lexical scope lifetimes (as formalized in `VIR-SPC-0005`).
- HYPOTHESIS: Updating §4.8.5 to replace "Thread-Safe Heap ARC / Bacon–Rajan ARC" with "Parent Arena / Enclosing Arena Promotion" will restore 100% internal consistency between §4.5, §4.6, §4.8.5, and `VIR-SPC-0005`.

## 10. Acceptance Criteria

- [x] Section 4.8.5 in `VIR-SPC-0017` is updated to replace "Thread-Safe Heap ARC" and "Bacon–Rajan ARC" with the canonical parent/caller arena promotion model.
- [x] Section 4.8.5 in `VIR-SPC-0018` is updated with corresponding Vietnamese terminology.
- [x] Cross-references between §4.5, §4.6, §4.8.5, and `VIR-SPC-0005` are audited and confirmed aligned.
- [x] `./paper validate` passes cleanly with updated revision history.

## 11. Related Papers

### Issues

- VIR-ISS-0022 — remaining loop/runtime conformance work.

### Plans

- None.

### Reports

- None.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-11 | Reconciled §4.8.5 with canonical §4.5 zero-RC memory architecture across English and Vietnamese specifications; closed issue |
| 2026-11-09 | Initial issue capture and triage |
| 2026-11-12 | Linked VIR-PLN-0015 |
| 2026-11-12 | Linked VIR-RPT-0015 |
| 2026-11-12 | Re-reviewed architecture closure, corrected cross-spec lifetime/cost contradictions and narrowed accepted evidence to specification reconciliation; remaining runtime gates owned by reopened VIR-ISS-0022 |

## 13. Current Correction and Disposition (2026-11-12)

The specification-only reconciliation has been re-verified in
VIR-SPC-0017/0018 v3.8.0 and VIR-SPC-0005 v1.1.0. Removing ARC is retained.
The memory chapters now use destination ownership, nearest sufficient region
and whole-owned-graph preservation; escape does not imply general-heap/static
storage or retaining an entire child arena. The previous 0 ns/one-cycle
placement/reset table is replaced by a qualified runtime cost model.

The contradictory blanket-reset-suppression text in §4.6.1 and memory §3.5 is
now explicitly an observed implementation limitation, not the language rule.
This closes the documented architecture inconsistency; it does not certify
all compiler/runtime backends. Unverified loop/graph reclamation and its test
requirements remain explicitly tracked by the reopened VIR-ISS-0022.
VIR-RPT-0010 is corrected and accepted for this narrow specification closure;
VIR-RPT-0015 records the cross-issue correction and remaining work.

Evidence: `docs/evidence/acceptance-2026-11-12/vir-contract-correction/`;
prior audit: `docs/evidence/acceptance-2026-11-12/closed-issue-audit/AUDIT.md`.
Current plan/report: VIR-PLN-0015 and VIR-RPT-0015.
