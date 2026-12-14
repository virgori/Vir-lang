---
id: "STLB-RPT-0022"
type: "REPORT"
domain: "STLB"
title: "Verified classification and API contract of low-level arena module"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "memory"
  - "arena"
  - "ownership"
  - "public-api"
  - "api-registry"
related:
  issues:
    - "STLB-ISS-0021"
  plans:
    - "STLB-PLN-0022"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "arena"
  - "api-registry"
  - "verification"
---

# STLB-RPT-0022 — Verified classification and API contract of low-level arena module

## 1. Executive Summary

This report documents the verification and closure of `STLB-ISS-0021` ("The low-level
arena module lacks a canonical API specification"). An exhaustive investigation of compiler
lowering revealed that bare identifiers `arena_new`, `arena_alloc`, and `arena_free` are
treated as compiler builtins mapped directly to runtime allocator syscalls. Consequently,
`mem.arena` has been classified as `deferred` in `stdlib/registry/arena.md`, directing users
to first-class lexical `arena: ... end.` blocks while fully specifying the low-level batch
reservation primitives. A consumer contract test suite verified both first-class lexical
arenas and low-level batch layouts across all four optimization tiers (`-O0`, `-O1`, `-O2`,
`-O3`).

## 2. Source Issues

- `STLB-ISS-0021` — The low-level arena module lacks a canonical API specification (P1/S4).

## 3. Source Plans

- `STLB-PLN-0022` — Classify low-level arena module and define canonical API specification.

## 4. Implementation Summary

1. **Registry Specification**:
   Authored `stdlib/registry/arena.md` conforming strictly to `stdlib/registry/SCHEMA.md`,
   containing metadata frontmatter with `status: deferred`, clear boundary and migration map,
   and documented contracts for `Arena`, `ArenaBatchLayout`, `arena_batch_reserve2`,
   and bulk memory operations.
2. **Contract Fixture**:
   Created `tests/spec_gap_contract/test_stdlib_arena_contract.vri` covering:
   - Language-level first-class `arena: ... end.` allocation and read/write;
   - Nested lexical sub-arenas with scoped teardown;
   - Low-level batch reservation (`arena_batch_reserve2`) layout and offset calculation;
   - Negative validation for arithmetic overflow and non-power-of-two alignment.

## 5. Changes by Component

- `stdlib/registry/arena.md`: Added canonical API specification and migration documentation.
- `tests/spec_gap_contract/test_stdlib_arena_contract.vri`: Added external consumer contract verification test.
- `stdlib/vir/mem/arena.vri`: Minor cleanup of module header and return annotations.

## 6. Deviations from Plan

None. The execution adhered precisely to the plan laid out in `STLB-PLN-0022`.

## 7. Verification

The contract test fixture was compiled and executed across all compiler optimization levels:

```sh
for opt in -O0 -O1 -O2 -O3; do
    ./bin/virc tests/spec_gap_contract/test_stdlib_arena_contract.vri $opt -o tmp/test_arena_opt
    ./tmp/test_arena_opt
done
```

### Results Matrix

| Tier | Compilation | Execution | Output Invariants Verified | Status |
|---|---|---|---|---|
| `-O0` | PASS (439 ms) | PASS (exit 0) | `FIRST_CLASS_ARENA_OK: 1`, `NESTED_ARENA_OK: 1`, `OUTER_ARENA_OK: 1`, `BATCH_RESERVE_OK: 1`, `BATCH_ALIGN_OK: 1`, `BATCH_NEG_OK: 1`, `ARENA_CONTRACT_OK` | PASS |
| `-O1` | PASS (451 ms) | PASS (exit 0) | `FIRST_CLASS_ARENA_OK: 1`, `NESTED_ARENA_OK: 1`, `OUTER_ARENA_OK: 1`, `BATCH_RESERVE_OK: 1`, `BATCH_ALIGN_OK: 1`, `BATCH_NEG_OK: 1`, `ARENA_CONTRACT_OK` | PASS |
| `-O2` | PASS (480 ms) | PASS (exit 0) | `FIRST_CLASS_ARENA_OK: 1`, `NESTED_ARENA_OK: 1`, `OUTER_ARENA_OK: 1`, `BATCH_RESERVE_OK: 1`, `BATCH_ALIGN_OK: 1`, `BATCH_NEG_OK: 1`, `ARENA_CONTRACT_OK` | PASS |
| `-O3` | PASS (590 ms) | PASS (exit 0) | `FIRST_CLASS_ARENA_OK: 1`, `NESTED_ARENA_OK: 1`, `OUTER_ARENA_OK: 1`, `BATCH_RESERVE_OK: 1`, `BATCH_ALIGN_OK: 1`, `BATCH_NEG_OK: 1`, `ARENA_CONTRACT_OK` | PASS |

## 8. Acceptance Criteria

- [x] Decide and record whether `mem.arena` is public stable, public experimental, deferred, or internal (recorded as `deferred`).
- [x] Add a schema-conforming API document at `stdlib/registry/arena.md` with migration map.
- [x] Define exported types and functions, parameter/return contracts, and lifecycle behavior.
- [x] Align documentation and remove misleading public assumptions.
- [x] Add external consumer contract test with negative validation.
- [x] Verify implementation buildability and runtime execution across all optimization tiers.
- [x] Link VPS PLAN (`STLB-PLN-0022`) and REPORT (`STLB-RPT-0022`).

## 9. Known Limitations

Direct manual use of bare `arena_alloc` remains non-recommended due to collision with compiler builtins; first-class `arena:` blocks must be used for application code.

## 10. Remaining Work

None for this issue.

## 11. Conclusion

The specification gap for `mem.arena` is comprehensively resolved with clear architectural
guidance, authoritative registry documentation, and multi-tier verification.

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0021` — The low-level arena module lacks a canonical API specification.
- `STLB-PLN-0022` — Classify low-level arena module and define canonical API specification.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Initial authored report and successful acceptance. |
