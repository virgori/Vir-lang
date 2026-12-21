---
id: "VIRC-ISS-0183"
type: "ISSUE"
domain: "VIRC"
title: "Restrict type_str module-singleton receiver fallback to SymbolKind.TypeDef so module-qualified free-function calls preserve rewrite order"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "semantic/typecheck"
  - "compiler/generated"
  - "tests"
related:
  issues: []
  plans:
    - "VIRC-PLN-0162"
  reports:
    - "VIRC-RPT-0192"
supersedes: null
superseded_by: null
tags:
  - "semantic"
  - "modules"
  - "linux"
  - "arm64"
  - "regression"
---

# VIRC-ISS-0183 — Restrict type_str module-singleton receiver fallback to SymbolKind.TypeDef so module-qualified free-function calls preserve rewrite order

## 1. Summary

1. Full 33-group verification of `virc 2026.2.104` on macOS ARM64 reached `2,026 / 2,027 PASS (99.95%)`, uncovering 1 regression in `Group 3` (`tests/modules/scope_isolation/order_imp_before_inc.vri`): `type_str.vri:85` matched `SymbolKind.Module` during bare-identifier receiver resolution and returned `HttpStatusNamespace` for `status.isSuccess(201)` even though `pass6_try_resolve_module_singleton` intentionally left `status` unrewritten so Priority 3.5 would dispatch the free function `vir.protocol.http_status.isSuccess`.
2. Full 33-group verification on Linux ARM64 (`quizzman`) reached `1,803 / 2,025 PASS`, showing 185 of the remaining 222 fails came solely from 56 `AI-*`/`SIMD-*` rows in `tests/spec_gap_contract/manifest.tsv` listing `macos-arm64,linux-x86_64,windows-x86_64` while omitting `linux-arm64`.

## 2. Context

Discovered immediately during full 33-group `./run_tests.sh full` validation of `virc 2026.2.104` (`3e5c924b`) across macOS ARM64 and Linux ARM64 (`quizzman`).

## 3. Expected Behavior

- `tests/test_module_scope_isolation.sh` (`10/10`) and `Group 3` (`120/120`) pass 100% on macOS ARM64, alongside `Group 12` (`65/65`, including `string_utf8_contract_e2e.vri`), bringing macOS ARM64 to `2,027 / 2,027 (100% PASS)`.
- All 56 `AI-*`/`SIMD-*` rows in `tests/spec_gap_contract/manifest.tsv` execute natively on `linux-arm64` (`Group 26`: `312/313 PASS` on `quizzman`, `0 BLOCKED`).

## 4. Actual Behavior

- `order_imp_before_inc.vri` fails lowering with `lowering unresolved identifier: status`.
- `quizzman` (`linux-arm64`) marks 185 `AI-*`/`SIMD-*` checks `BLOCKED: Unsupported target: linux-arm64`.

## 5. Reproduction

```sh
VIRC=./bin/virc bash tests/test_module_scope_isolation.sh
./run_tests.sh 3
./run_tests.sh 12
```

## 6. Evidence

- `CONFIRMED`: Narrowing `type_str.vri:85` to `SymbolKind.TypeDef` only and moving the free-function-guarded module-singleton lookup to `eval.vri:360` & `type_str.vri:232` preserves Priority 3.5 for `status.isSuccess(201)` while resolving `string.fromBytes(...) -> Result of (string)`.
- `CONFIRMED`: Adding `linux-arm64` to the 56 `AI-*`/`SIMD-*` rows in `tests/spec_gap_contract/manifest.tsv` immediately took Linux ARM64 `Group 26` from `128/313` to `312/313 PASS` (`0 BLOCKED`).

## 7. Scope

### Affected
- `compiler/src/semantic/typecheck/type_str.vri`
- `compiler/src/semantic/typecheck/eval.vri`
- `compiler/src/main/driver/config.vri`
- `compiler/generated/virc.vri`
- `tests/spec_gap_contract/manifest.tsv`

### Not affected
- Backend codegen, allocator, and stdlib modules.

## 8. Impact

Brings macOS ARM64 to `33/33` groups (`2,027/2,027 = 100.0% PASS`) and adds `+184 PASS` on Linux ARM64 (`quizzman`).

## 9. Preliminary Analysis

Directly verified from `walk_method.vri`, `type_str.vri`, `eval.vri`, and live `quizzman` logs.

## 10. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap succeeds on macOS ARM64 (`virc 2026.2.105`).
- [x] `tests/test_module_scope_isolation.sh` (`10/10`), `Group 3` (`120/120`), and `Group 12` (`65/65`) all pass 100% on macOS ARM64.
- [x] `python3 tools/sync_virc.py --check` passes cleanly.
- [x] Linux ARM64 (`quizzman`) `Group 26` passes `312/313` (`0` manifest `BLOCKED`).

## 11. Related Papers

### Issues
- None.

### Plans
- `VIRC-PLN-0162`

### Reports
- `VIRC-RPT-0192`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0183`. |
| 2026-12-21 | Linked VIRC-RPT-0192 |
