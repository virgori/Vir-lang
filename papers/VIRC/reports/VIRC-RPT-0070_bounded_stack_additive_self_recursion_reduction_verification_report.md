---
id: "VIRC-RPT-0070"
type: "REPORT"
domain: "VIRC"
title: "Bounded-stack additive self-recursion reduction verification report"
status: "ACCEPTED"
created: "2026-10-13"
updated: "2026-10-13"
owners:
  - "compiler"
components:
  - "mir"
  - "optimizer"
  - "cfg"
  - "ssa"
  - "native-codegen"
  - "conformance-tests"
related:
  issues:
    - "VIRC-ISS-0052"
  plans:
    - "VIRC-PLN-0054"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "recursion"
  - "loop-conversion"
  - "bounded-stack"
  - "verification"
---

# VIRC-RPT-0070 — Bounded-stack additive self-recursion reduction verification report

## 1. Executive Summary

`VIRC-ISS-0052` is resolved for the deliberately narrow class approved by
`VIRC-PLN-0054`: direct, pure, single-parameter integer recursion of the form
`f(n) = B` when `n <= 0`, otherwise `n + f(n - 1)` (either additive operand
order). At `-O2` and `-O3`, the MIR optimizer proves the complete shape and
rewrites it into an accumulator loop before LIR lowering. All unproven forms
remain ordinary calls.

The positive fixture executes at depth 1,000,000 on macOS ARM64 and returns
`500000500000` without a recursive linked call. Linux x86-64 assembly also has
no recursive call. Boundary and wrapping cases match `-O0`; subtraction,
effects, multiple recursion, cleanup, arena use, and floating-point forms are
rejected and preserve call semantics. Existing direct TCO and controlled stack
exhaustion contracts remain green.

The generated compiler is synchronized, versioned as internal `2026.2.7` from
the verified official `2026.2.0` lineage, and reaches a byte-identical unsigned
self-host fixed point. The minimal suite passes 879/879. The evidence below
supports `READY_FOR_CLOSE` for the documented class, not for general recursion
elimination.

## 2. Source Issues

- VIRC-ISS-0052

## 3. Source Plans

- VIRC-PLN-0054

## 4. Implementation Summary

1. Added `mir_opt_recursion_reduce`, a fail-closed classifier and rewrite for
   the exact additive recurrence approved by the PLAN.
2. Inserted the transform into the MIR optimization pipeline at `-O2`/`-O3`,
   leaving `-O0`/`-O1` and the existing LIR tail-call pass unchanged.
3. Synthesized accumulator and control Phi nodes with fresh block/vreg IDs,
   then rebuilt and verified CFG, predecessor, dominator, dominance-frontier,
   and SSA metadata.
4. Added native positive, boundary, structural, trace, cross-target, and
   negative proof-boundary coverage to the registered group-6 runner.
5. Synchronized the modular source into `compiler/generated/virc.vri`, bumped
   the internal compiler version once, and promoted the verified candidate.

## 5. Changes by Component

### `compiler/src/ir/mir/opt/recursion_reduce.vri`

- change: proof-gated recognition and accumulator-loop construction;
- reason: eliminate linear stack consumption only where semantic equivalence
  is structurally established;
- impact: eligible O2/O3 functions use O(1) stack, while rejected functions are
  unchanged.

### `compiler/src/ir/mir/mir_opt_pipeline.vri`

- change: register `recursive_reduction` as a named, traced MIR transform;
- reason: make the decision observable and mutation-testable;
- impact: positive traces report `changed=1`, rejected shapes report a stable
  fail-closed reason.

### `compiler/src/ir/mir/opt/snapshot.vri`

- change: retain the stronger CFG/SSA verification shared with loop tiling;
- reason: reject stale edges, invalid Phi predecessors, duplicate IDs, and
  malformed rewritten graphs;
- impact: the recursion transform cannot be accepted on marker-only evidence.

### `tests/opt/tail_call_test.vri` and `tests/opt/fixtures/rec_reduce_*`

- change: tests 13–16 cover million-depth execution, O0/O2/O3 parity,
  ARM64/x86-64 structure, negative proof boundaries, and trace evidence;
- reason: bind the optimization claim to runtime and structural oracles;
- impact: group 6 now passes 36/36.

## 6. Deviations from Plan

No material deviation from the approved semantic domain. Runtime execution was
performed on macOS ARM64; Linux x86-64 is verified structurally through emitted
assembly because it is not executable on the host. RISC-V and Wasm remain
outside this issue's approved target scope and keep their separately tracked
backend limitations.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Native tail-call/recursion runner | PASS | 16/16 logical tests; registered group 6 totals 36/36 |
| Million-depth additive recurrence | PASS | ARM64 result `500000500000`; O2/O3 assembly has no recursive call |
| Boundary and wrapping parity | PASS | O0, O2, and O3 outputs match |
| Negative proof boundaries | PASS | subtraction, effects, multi-call, cleanup, arena, and float retain calls |
| Existing direct TCO/exhaustion contracts | PASS | group-6 regression coverage remains green |
| PRE/loop shared-infrastructure suite | PASS | 24/24 native tests |
| Minimal repository suite | PASS | 879/879 across 31 groups |
| Full repository suite | PASS | 1339/1339 across 31 groups |
| Generated-source synchronization | PASS | `python3 tools/sync_virc.py --check` |
| Version policy | PASS | internal `2026.2.7`, completion key `VIRC-ISS-0052` |
| Self-host fixed point | PASS | unsigned candidate/stage-2 payloads byte-identical |

### Regression

The existing `+1` non-tail negative remains a linked call at O1–O3, proving the
LIR TCO definition was not broadened. Unsupported operators and effectful or
lifetime-sensitive bodies are rejected before any CFG mutation. Group 1,
group 3, group 6, CLI, module resolution, and the complete minimal suite pass.

### Conformance

The implementation adds no source syntax or language-spec change. It preserves
the specified recursive semantics for the accepted integer class under Vir's
wrapping arithmetic and declines every class where ordering, cleanup, errors,
ownership, borrows, aliases, or lifetimes are not proven equivalent.

## 8. Acceptance Criteria

Mapping 1:1 with `VIRC-ISS-0052`:

- [x] Conservative eligibility contract defines the base, progress, type, and
  direct-recursion requirements.
- [x] Evaluation/overflow behavior is tested; errors, cleanup, effects,
  ownership-sensitive, arena, and other unproven forms are rejected.
- [x] The registered additive fixture converts at O2/O3.
- [x] Depth 1,000,000 executes with the correct result and bounded stack.
- [x] ARM64 and x86-64 structural checks prove no recursive linked call.
- [x] Negative fixtures cover non-associative operations, effects, multiple
  recursion, cleanup, arena lifetime, and floating point.
- [x] Existing direct TCO regressions remain green.
- [x] Target evidence is explicitly separated into ARM64 runtime and x86-64
  structural verification.
- [x] Rejected shapes retain ordinary call semantics and the controlled
  exhaustion fallback.
- [x] Linked PLAN, this ACCEPTED REPORT, generated sync, fixed point, version
  policy, and integration suites complete the lifecycle.

## 9. Known Limitations

- Only exact direct additive-current-parameter recursion over `int`/`i64` is
  transformed.
- Constant reductions, subtraction and other operators, floats, multiple or
  mutual recursion, indirect calls, multiple base cases, alternative progress,
  observable effects, errors, cleanup, arenas, references, aggregates, aliases,
  and ownership-sensitive paths remain calls.
- Runtime evidence is host ARM64; x86-64 evidence is structural. This report
  makes no new RISC-V or Wasm support claim.

## 10. Remaining Work

General recursion conversion is intentionally not remaining work for this
issue. Unsupported recursion continues to use the controlled stack-exhaustion
behavior owned by `VIRC-ISS-0053`; broader backend TCO limits remain owned by
`VIRC-ISS-0030`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0052`
- `VIRC-PLN-0054`
- `VIRC-ISS-0024`
- `VIRC-ISS-0030`
- `VIRC-ISS-0053`
- `VIRC-SPC-0001`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Accepted implementation and verification evidence; concluded READY_FOR_CLOSE |
