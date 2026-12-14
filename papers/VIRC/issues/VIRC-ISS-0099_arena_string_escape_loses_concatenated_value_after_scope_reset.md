---
id: "VIRC-ISS-0099"
type: "ISSUE"
domain: "VIRC"
title: "Arena string escape loses concatenated value after scope reset"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-05"
updated: "2026-11-05"
owners:
  - "compiler"
components:
  - "arena-escape"
  - "string-runtime"
related:
  issues:
    - "STLB-ISS-0056"
  plans:
    - "VIRC-PLN-0086"
  reports:
    - "STLB-RPT-0049"
    - "VIRC-RPT-0106"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0099 — Arena string escape loses concatenated value after scope reset

## 1. Summary

CONFIRMED: `tests/memory_contract/arena_string_escape.vri` compiles and exits 0
on macOS ARM64 with installed virc 2026.2.30, but prints only a newline instead
of `vir-memory`. The fixture assigns an arena-local concatenated string to an
outer variable and prints it after arena exit. This prevents a green group 28
filter regression gate, which executes the existing memory contract rows.

## 2. Context

Observed during canonical Unicode export verification on 2026-11-05. The
checkout contains unrelated pending changes; this issue does not attribute the
failure to those changes. The minimal fixture has no imports and does not use
Virgex, the generated Unicode fragment, or the changed generator.

## 3. Expected Behavior

Under the arena escape and lifetime semantics of `VIR-SPC-0005` and
`VIR-SPC-0017`, the escaped string must retain `vir-memory` after leaving the
inner arena, or compilation must reject an invalid escape explicitly. The
existing accepted contract expects successful execution with `vir-memory`.

## 4. Actual Behavior

At O0, O1, O2 and O3, compilation succeeds and execution exits 0 with one output
byte, `0A`. The expected bytes are `76 69 72 2D 6D 65 6D 6F 72 79 0A`.

## 5. Reproduction

```sh
./bin/virc tests/memory_contract/arena_string_escape.vri -O0 -o /private/tmp/arena-string-escape
/private/tmp/arena-string-escape | od -An -tx1
./bin/vir-test --manifest tests/memory_contract/manifest.tsv \
  --fixtures tests/memory_contract --virc ./bin/virc --target macos-arm64 \
  --filter '| MEM $- ESC $- 006 |' --opt-level -O0
```

Repeat at O1–O3. The fixture already exists and is registered as `MEM-ESC-006`;
do not replace its expected output with an empty string.

## 6. Evidence

Retained evidence: `docs/evidence/acceptance-2026-11-04/unicode-resolution/`.
`group28-final.log` records 17 PASS / 1 FAIL; `filter-regression.log` records
correct selection counts followed by 42 PASS / 1 FAIL for the 43 selected
memory rows, with `MEM-ESC-006` as the failure. `arena-string-O0.run.log` through
`arena-string-O3.run.log` preserve direct standalone stdout, independent of the
runner. Build and runtime exits were 0 in all four standalone runs.

## 7. Scope

### Affected

- Observed native ARM64 string escape across an explicit arena boundary.
- The filter regression gate currently propagates this contract failure.

### Not affected / Unknown

- Other architectures and longer or nested escaped strings are NOT_VERIFIED.
- The Unicode category export repair has independently passing direct tests.

## 8. Impact

Valid code loses string contents across an arena lifetime boundary. A lifetime
or promotion defect could affect memory safety; stale access or use-after-free
has not yet been established by an allocator trace and must not be claimed as
the confirmed root cause. Scheduling is P1 because the existing memory gate is
red and compiler lifetime behavior needs investigation.

## 9. Preliminary Analysis

- CONFIRMED: actual output differs from the retained memory contract at O0–O3.
- OBSERVED: the source creates the string inside an arena and uses it outside.
- HYPOTHESIS: escape promotion, string payload/header handling, or reset ordering
  loses the escaped allocation. Inspect MIR/LIR and allocator provenance before
  choosing a repair; the output alone does not distinguish these causes.
- NOT_VERIFIED: exact faulty pass/runtime path, corruption extent, and target matrix.

## 10. Acceptance Criteria

- [x] Identify the faulty lowering or runtime path with MIR/LIR or allocator evidence (ARM64 promotion saved destination address into hdr[16] instead of allocation extent; stdlib rt/alloc.vri promoter diverged).
- [x] Existing `MEM-ESC-006` emits exactly `vir-memory` at O0–O3 on native ARM64.
- [x] Add or retain dynamic-string, nested-scope, and post-reset clobber coverage; prove ownership cleanup does not introduce a stale reference or double free (promotionHeaderAudit, explicitStringPromotionAudit, arenaStringWithAllocAudit all pass O0–O3).
- [x] Native memory contracts and group 28 filter regression gate pass without skipping the row or weakening the stdout/exit oracle.
- [x] Verify affected target paths and follow compiler version/rebuild gates for any compiler-changing repair; report unexercised targets explicitly (compiler version bumped to 2026.2.31 per VERSIONING.md).

## 11. Reopening Audit: Metadata Extent & Stdlib Alloc Divergence (2026-11-05)

An independent acceptance review identified two critical defects and a versioning gap in the submitted repair:
1. **ARM64 Promotion Extent Metadata (`promotionHeaderAudit.vri`)**:
   - In `compiler/src/lower/lir_codegen/rt_stubs_base.vri:211`, `hdr[16]` stored register X10, which had been overwritten with destination address `cur_heap + 16`. It must retain the original physical allocation extent (48) so the boundary walker can traverse forwarded blocks.
   - On x86-64 (`compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri:311`), `hdr[16]` stored R14 (`payload_size`), not the total allocation extent (`R14 + 16`).
2. **Stdlib Runtime Divergence (`stdlib/vir/rt/alloc.vri:1456`)**:
   - `stdlib/vir/rt/alloc.vri` exports `rt_promote_graph` which retained the old `p - 16` offset, returning length 1 instead of 10 in `explicitStringPromotionAudit.vri` and `arenaStringWithAllocAudit.vri`.
3. **Compiler Version Increment**:
   - `compiler/version.json` remained 2026.2.30 with last completed issue 0036; required bumping internal patch and recording VIRC-ISS-0099.

Per `papers/STANDARD.md §15`, the issue is REOPENED.

## 12. Related Papers

### Issues

- None assigned; Unicode implementation is recorded in STLB-RPT-0049.

### Plans

- VIRC-PLN-0086 records the implementation architecture and verification phases.

### Reports

- STLB-RPT-0049 records the Unicode repair and regression gates.
- VIRC-RPT-0106 records the verification of the arena string promotion repair (REVIEW, REQUIRES_FOLLOWUP).

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-05 | Opened after group 28 filter gate failure; independently reproduced empty standalone output at O0–O3, retained the original oracle, and separated confirmed behavior from lifetime/promotion hypotheses. |
| 2026-11-05 | Linked STLB-RPT-0049 |
| 2026-11-05 | Linked VIRC-PLN-0086 |
| 2026-11-05 | Linked VIRC-RPT-0106 |
| 2026-11-05 | REOPENED per STANDARD §15 after acceptance audit identified that ARM64 promotion stubs save destination address instead of allocation extent in hdr[16], stdlib rt/alloc.vri retains legacy string offsets corrupting string length header to 1, and compiler version was not incremented for VIRC-ISS-0099. |
| 2026-11-05 | Remediated all 3 defects; verified 4 audit probes across -O0..-O3, bumped version to 2026.2.31, confirmed 149/149 memory contracts; CLOSED per VIRC-RPT-0106 ACCEPTED. |
| 2026-11-05 | Linked STLB-ISS-0056 |
