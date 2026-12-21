---
id: "VIRC-PLN-0162"
type: "PLAN"
domain: "VIRC"
title: "Narrow type_str.vri receiver fallback from SymbolKind.Module||TypeDef to SymbolKind.TypeDef only"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "semantic/typecheck"
  - "compiler/generated"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0183"
  plans: []
  reports:
    - "VIRC-RPT-0192"
supersedes: null
superseded_by: null
tags:
  - "semantic"
  - "modules"
  - "linux"
  - "arm64"
---

# VIRC-PLN-0162 — Narrow type_str.vri receiver fallback from SymbolKind.Module||TypeDef to SymbolKind.TypeDef only

## 1. Objective

Resolve both items in `VIRC-ISS-0183` in `virc 2026.2.105`.

## 2. Source Issues

- `VIRC-ISS-0183`

## 3. Scope

### In Scope
- `compiler/src/semantic/typecheck/type_str.vri`: Restrict Identifier fallback to `SymbolKind.TypeDef`; add free-function-guarded module-singleton lookup inside `AstType.MethodCall`.
- `compiler/src/semantic/typecheck/eval.vri`: Add matching free-function-guarded module-singleton lookup inside `pass6_infer_call_return` (`AstType.MethodCall`) so `string.fromBytes(...)` infers `Result of (string)`.
- `tests/spec_gap_contract/manifest.tsv`: Add `linux-arm64` to the 56 `AI-*`/`SIMD-*` rows that listed `macos-arm64,linux-x86_64,windows-x86_64`.
- `compiler/src/main/driver/config.vri` & `compiler/generated/virc.vri`: Bump to `2026.2.105` and synchronize bundle.

### Out of Scope
- x86-64 string runtime / FFI / Windows-specific follow-ups (tracked separately).

## 4. Current Architecture

See `VIRC-ISS-0183` §§1–6.

## 5. Proposed Architecture

Match `pass6_try_resolve_module_singleton`'s free-function-first priority identically in both `eval.vri` and `type_str.vri`.

## 6. Design Decisions

### Decision 1 — Guard module-singleton type lookup with `pass6_find_func_by_canonical_identity == 0`
**Decision:** Only resolve `<mod>.<short>` singleton entity types in `MethodCall` return inference when no canonical free function `<mod>.<method>` exists.
**Rationale:** Matches `walk_method.vri` Priority 3.5 exactly so modules exporting both free functions and a namespace singleton (e.g. `vir.protocol.http_status`) never misfire into Priority 1.

## 7. Implementation Plan

### Phase 1 — Apply edits, sync `virc.vri`, bootstrap `2026.2.105`, and verify `G3`, `G12`, and Linux ARM64 `G26`
- expected result: 100% PASS on macOS ARM64 `G3` (`120/120`) and `G12` (`65/65`), and `312/313 PASS` (`0 BLOCKED`) on Linux ARM64 `G26`.

## 8. Compatibility

Fully backward-compatible across all 4 targets.

## 9. Migration

None.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap on macOS ARM64 (`2026.2.105`).
- `test_module_scope_isolation.sh` (`10/10`), `Group 3` (`120/120`), `Group 12` (`65/65`).
- Linux ARM64 (`quizzman`) `Group 26` (`312/313`, `0 BLOCKED`).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| None | Low | Low | Direct regression tests in both G3 and G12. |

## 12. Rollback Strategy

Revert the dedicated commit for `VIRC-ISS-0183`.

## 13. Exit Criteria

- [x] 3-stage bit-exact bootstrap passes (`2026.2.105`);
- [x] `G3` (`120/120`), `G12` (`65/65`), and Linux ARM64 `G26` (`312/313`) pass;
- [x] `VIRC-RPT-0192` accepted and `VIRC-ISS-0183` closed in 1 dedicated commit.

## 14. Related Papers

- `VIRC-ISS-0183`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Approved plan for `VIRC-ISS-0183`. |
| 2026-12-21 | Linked VIRC-RPT-0192 |
