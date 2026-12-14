---
id: "VIR-ISS-0022"
type: "ISSUE"
domain: "VIR"
title: "Clarify implicit sub-arena lifecycle watermark reset and escape preservation for when and loop constructs"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-11-09"
updated: "2026-12-07"
owners:
  - "language-spec"
  - "memory-management"
components:
  - "specification"
  - "memory-architecture"
  - "control-flow"
related:
  issues:
    - "VIR-ISS-0021"
    - "VIRC-ISS-0133"
  plans:
    - "VIR-PLN-0011"
    - "VIR-PLN-0015"
    - "VIR-PLN-0016"
    - "VIRC-PLN-0115"
  reports:
    - "VIR-RPT-0011"
    - "VIR-RPT-0015"
    - "VIR-RPT-0016"
    - "VIR-RPT-0017"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "arena"
  - "loops"
  - "watermark"
  - "memory-model"
---

# VIR-ISS-0022 — Clarify implicit sub-arena lifecycle watermark reset and escape preservation for when and loop constructs

> Correction 2026-11-12: prior closure withdrawn; CLOSED → REOPENED → TRIAGED
> after review. Original investigation text below is historical. The current
> normative decision/disposition is recorded after Revision History, and the
> acceptance criteria below distinguish completed specification from pending code.

## 1. Summary

In the Vir programming language, long-running loops (`when <cond> loop` and `loop <count>`) employ an **implicit per-iteration sub-arena watermark mechanism** to achieve bounded, $O(1)$ memory consumption (flat RSS) without garbage collection or reference counting. While the runtime behavior is implemented in `compiler/src/lower/ast_to_mir/stmt_control/loops.vri` and validated by contracts (`tests/memory_contract/loop_implicit_arena_rss.vri` and `loop_implicit_arena_escape.vri`), the language specification (`VIR-SPC-0017` §4.6) focuses primarily on explicit `arena:` blocks and lacks a comprehensive, normative explanation of how implicit loop sub-arenas operate, how watermark rewinds are triggered, and how loop-carried escaping accumulators are preserved. This issue documents and clarifies this mechanism.

## 2. Context

In a linear bump-pointer arena model, allocations (`arr_new`, string interpolations, array literals) advance the bump pointer (`X28` on ARM64, `R15` on x86_64). Without iteration-level reclamation, executing $N$ iterations in a loop that allocates temporary values within its body would consume $O(N)$ memory, quickly exhausting address space or triggering out-of-memory termination.

To solve this, Vir provides two levels of sub-arena reclamation:
1. **Explicit sub-arena blocks (`arena: ... end`)**: Developer-controlled lexical blocks with optional byte capacities (`arena(capacity: N): ... end`).
2. **Implicit loop sub-arenas (`when ... loop` and `loop`)**: Compiler-injected per-iteration watermark checkpoints that automatically rewind the bump pointer at the end of each iteration unless a loop-carried escape is detected.

The compiler's AST-to-MIR lowering pass (`compiler/src/lower/ast_to_mir/stmt_control/loops.vri`) implements the following pipeline for both `lower_stmt_while` (`when ... loop`) and `lower_stmt_loop` (`loop <count>`):

### 2.1. Local Allocation Detection (`scan_has_local_arena_alloc`)
Before emitting the loop body blocks, the compiler traverses the loop body AST to determine if local arena allocations occur:
- `scan_has_local_arena_alloc(body_block)` returns `1` if an allocating AST construct is present (currently scanning `AstType.ArrayLiteral`).
- If no local arena allocation is detected, no watermark instrumentation is injected, ensuring zero runtime overhead for pure scalar loops.

### 2.2. Loop-Carried Escape Detection (`scan_arena_escaped_var`)
The compiler traverses the loop body to identify whether any variable assigned inside the loop body outlives the loop:
- `scan_arena_escaped_vars_into(node, list)` checks:
  1. `AstType.Assign`: checks if the assignment target symbol exists in enclosing variable buckets (`g_current_func_buckets`). If the target variable was declared outside the loop, it is classified as a loop-carried accumulator.
  2. `AstType.ReturnStmt`: checks if an `out` statement returns a local binding to the caller.
- If an escaping variable is detected, `scan_arena_escaped_var` returns the variable name.

### 2.3. Per-Iteration Watermark Checkpoint & Rewind (Non-Escaping Case)
When `has_arena == 1` and `fat_str_len(esc_name) == 0`:
1. **Watermark Capture (`MIR_MEM_MARK`)**:
   At the entry of each iteration (`body_id`), the compiler allocates a new virtual register `iter_mark` and emits:
   ```vir
   emit_intrinsic(b_mark, MIR_MEM_MARK, mir_opnd_vreg(iter_mark), mir_opnd_none())
   ```
   This captures the current arena bump pointer into `iter_mark`.
2. **Mark Stack Tracking**:
   `iter_mark` is pushed onto `g_arena_mark_stack` so that nested blocks or early exit handlers can inspect active watermarks.
3. **Body Lowering**:
   The loop body statements are lowered normally into the MIR builder. Temporary objects allocated during this iteration are bumped into the current arena.
4. **Watermark Reset (`MIR_MEM_RESET`)**:
   At the end of the iteration, if the current basic block is not terminated by an early jump/return, the compiler emits:
   ```vir
   emit_intrinsic(b_body, MIR_MEM_RESET, mir_opnd_none(), mir_opnd_vreg(iter_mark))
   ```
   This resets the arena bump pointer back to `iter_mark` in $O(1)$ time (a single register copy instruction), reclaiming all iteration-local allocations immediately.

### 2.4. Escape Preservation (Escaping Case)
When `fat_str_len(esc_name) > 0`:
- If an outer variable is assigned an allocation inside the loop (e.g. `result = [42, 99]`), executing `MIR_MEM_RESET` at the end of each iteration would destroy the backing storage of `result`, resulting in use-after-free or memory corruption on subsequent iterations.
- Therefore, when an escape is detected, the compiler **suppresses per-iteration watermark capture and reset**. All allocations remain live in the parent/function arena, and their lifetime is bound to the enclosing function.

## 3. Expected Behavior

1. **Normative Language Documentation**:
   `VIR-SPC-0017` and `VIR-SPC-0018` §4.6 MUST explicitly document this implicit loop sub-arena behavior alongside explicit `arena:` blocks.
2. **Clear Distinction Between Implicit Loop Sub-Arenas vs Explicit `arena:`**:
   - Implicit loop sub-arenas are automatic, uncapacitated, and automatically suppressed if an outer escape is detected.
   - Explicit `arena:` blocks enforce a hard boundary, can specify explicit capacities (e.g. `arena(capacity: 64KB):`), and handle escape promotion explicitly via graph promotion.
3. **Transparent Heuristic Boundaries**:
   The specification MUST document current heuristic limits: `scan_has_local_arena_alloc` inspects `ArrayLiteral`. Other allocating expressions (dynamic string concatenation, dict literals, or function calls that return newly allocated objects) should be documented so developers understand when an explicit `arena:` block is recommended.

## 4. Actual Behavior

The per-iteration sub-arena mechanism exists and functions in compiler lowering (`compiler/src/lower/ast_to_mir/stmt_control/loops.vri`) and is verified by contracts (`tests/memory_contract/`), but neither `VIR-SPC-0017` nor `VIR-SPC-0018` §4.6 provides a dedicated explanation of how `when ... loop` and `loop` manage their per-iteration arena lifecycle or how escape detection suppresses reset.

## 5. Reproduction

1. Inspect `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md` §4.6: observe that the section solely discusses explicit `arena:` syntax, mentioning loop scopes only briefly without explaining the per-iteration reset mechanism or escape preservation rules.
2. Inspect `compiler/src/lower/ast_to_mir/stmt_control/loops.vri` lines 67–94 and 125–150: observe the injection of `MIR_MEM_MARK` and `MIR_MEM_RESET` based on `scan_has_local_arena_alloc` and `scan_arena_escaped_var`.
3. Inspect `tests/memory_contract/loop_implicit_arena_rss.vri`: observe that 10,000 iterations run in constant RSS due to this unwritten contract.

## 6. Evidence

- CONFIRMED: `compiler/src/lower/ast_to_mir/stmt_control/loops.vri:74` emits `MIR_MEM_MARK` before the loop body.
- CONFIRMED: `compiler/src/lower/ast_to_mir/stmt_control/loops.vri:93` emits `MIR_MEM_RESET` at the end of the loop body.
- CONFIRMED: `compiler/src/lower/ast_to_mir/stmt_control/arena_scan.vri:17` detects escaping outer variables to suppress reset.
- CONFIRMED: Contract test `tests/memory_contract/loop_implicit_arena_rss.vri` (MEM-LOOP-001) passes deterministically with flat memory usage.
- CONFIRMED: Contract test `tests/memory_contract/loop_implicit_arena_escape.vri` (MEM-LOOP-002) passes deterministically, proving escape suppression preserves data.

## 7. Scope

### Affected

- Documentation in `VIR-SPC-0017` §4.6 and `VIR-SPC-0018` §4.6.
- Architecture reference documentation in `VIR-SPC-0005` §3.5.
- Developer guidance on memory optimization in loops.

### Not affected / Unknown

- No compiler code change is required for this issue (this is an explanatory/specification issue).

## 8. Impact

Severity S3 (Documentation & Specification Completeness), Priority P2.
Provides complete clarity on how Vir manages memory in loops, eliminating ambiguity for developers writing high-throughput servers, game loops, or data processing pipelines.

## 9. Preliminary Analysis

- CONFIRMED: The implementation in `loops.vri` matches the behavior described in `VIR-SPC-0005` §3.5.
- CONFIRMED: `scan_has_local_arena_alloc` currently detects `AstType.ArrayLiteral`.
- CONFIRMED: `scan_arena_escaped_var` safely suppresses watermark reset when outer variables are assigned.

## 10. Acceptance Criteria

### Current contract-only acceptance (user scope correction 2026-12-03)

Người dùng xác nhận VIR-ISS là hợp đồng ngôn ngữ; hiện không triển khai code.
Các implementation checklists lịch sử bên dưới được giữ nguyên và chuyển sang
VIRC owners, không còn là điều kiện đóng contract record này. Không đánh dấu
implementation đã xong bằng language closure.

- [x] Có active normative contract hoặc explicit compiler-only handoff:
  VIR-SPC-0017/0018 §4.6.1 và VIR-SPC-0005 v1.1.0: lexical lifetime, live graph preservation, selective reclamation và cost boundaries; implementation measurement/targets tại VIRC-ISS-0133.
- [x] Residual compiler/runtime/tooling obligations được giữ OPEN tại
  VIRC-ISS-0133, phối hợp VIRC-ISS-0121/0105/0106 theo phạm vi, cùng
  VIRC-PLN-0113 DRAFT; không bỏ historical criteria.
- [x] VIR-RPT-0017 ACCEPTED xác nhận contract-only disposition, document
  consistency và VPS gates; không chứng nhận compiler implementation.

### Historical criteria / implementation handoff inventory

- [x] A dedicated subsection explaining implicit per-iteration loop sub-arenas, watermark save/restore, and escape-suppression rules is added to `VIR-SPC-0017` and `VIR-SPC-0018` under §4.6.
- [x] Guidelines on when to use explicit `arena:` blocks versus relying on implicit loop sub-arenas are clearly documented.
- [x] Heuristic coverage of `scan_has_local_arena_alloc` is clearly noted.
- [x] Paper validation passes cleanly with `./paper validate`.

- [ ] Memory IR or machine-code oracles plus measured live-memory/RSS evidence
  establish reclamation independently of stdout; allocator retention is scoped.
- [ ] Helper allocation effects, nested graphs, accumulator replacement and
  borrow/alias negatives cover fallthrough, skip, break, out and errors at O0–O3
  on each advertised backend; unsupported cases fail explicitly.
- [ ] An accepted implementation REPORT maps those gates and limitations before
  claiming loop reclamation conformance or re-closing the issue.

## 11. Related Papers

### Specs

- `VIR-SPC-0005`: Memory management specification (§3.5).
- `VIR-SPC-0017`: Language specification English (§4.5, §4.6).
- `VIR-SPC-0018`: Language specification Vietnamese (§4.5, §4.6).

### Issues

- `VIR-ISS-0021`: Memory architecture in Section 4.5 contradicts Bacon-Rajan ARC in Section 4.8.5.

### Plans

- `VIR-PLN-0011`

### Reports

- `VIR-RPT-0011`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CONTRACT_CLOSED only: current normative text and open compiler handoff checked; no implementation completion claim. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIR-ISS-0022). |
| 2026-11-11 | Formalized §4.6.1 in English and Vietnamese specifications and closed VIR-ISS-0022 |
| 2026-11-09 | Initial issue capture and detailed mechanism explanation |
| 2026-11-12 | Linked VIR-PLN-0015 |
| 2026-11-12 | Linked VIR-RPT-0015 |
| 2026-11-12 | Withdrew prior closure after independent audit; REOPENED → TRIAGED; adopted corrected normative contract and reset unsupported implementation/evidence criteria under VIR-PLN-0015 |

| 2026-11-20 | Linked VIR-PLN-0016 |
| 2026-11-21 | Linked VIR-RPT-0016 |
| 2026-12-03 | Linked VIR-RPT-0017 |
| 2026-12-03 | Linked VIRC-ISS-0133 |
| 2026-12-03 | User-directed scope correction: VERIFYING contract-only disposition; preserve historical implementation checklists and hand off to open VIRC-ISS-0133 / existing owners under VIRC-PLN-0113; no code or implementation closure claimed. |

| 2026-12-03 | RESOLVED: accepted VIR-RPT-0017 verifies current normative contract or compiler-only handoff; document/VPS gates pass; historical implementation criteria remain open under VIRC owners. |

| 2026-12-03 | RESOLVED → CLOSED for the language-contract record only; VIRC-ISS-0133/0121/0105/0106 and their implementation obligations are not closed or certified by this disposition. |

| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
## 13. Current Correction and Disposition (2026-11-12)

The corrected normative lifetime contract is VIR-SPC-0017/0018
§4.6.1 (v3.8.0), aligned with VIR-SPC-0005 §§2.3, 3.2 and revised §3.5 (v1.1.0).
Each iteration has a lexical lifetime; preserve only live escaping owned
graphs and reclaim/reuse unrelated temporaries on normal and early exits.
No mandatory explicit arena wrapper or unconditional flat-RSS/zero-time
guarantee is introduced. Bounded temporary usage is conditional on bounded
per-iteration work and a bounded retained live set; OS/allocator retention and
promotion/cleanup cost are separate concerns.

CONFIRMED: scan_has_local_arena_alloc recognizes array literals recursively;
it has no general helper allocation-effect summary. Current loops.vri suppresses
reset for loop-carried escape. That conservative retention is not the complete
language contract. The existing MEM-LOOP-001/002 stdout oracles establish
functional values only, not RSS, deep selective reclamation or all exit paths.

The prior closure is withdrawn. Add measured memory/structural oracles, nested
graph/helper/accumulator-replacement and borrow/alias negatives, early exits,
O0–O3 and per-backend evidence before accepting implementation completeness.
Those remaining gates are explicit in the revised acceptance criteria;
VIR-ISS-0021 owns the now-completed specification reconciliation.

Evidence: `docs/evidence/acceptance-2026-11-12/vir-contract-correction/`;
prior audit: `docs/evidence/acceptance-2026-11-12/closed-issue-audit/AUDIT.md`.
Current plan/report: VIR-PLN-0015 and VIR-RPT-0015.
