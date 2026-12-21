---
id: "VIRC-RPT-0192"
type: "REPORT"
domain: "VIRC"
title: "Verify module-singleton TypeDef/MethodCall guard (G3 120/120, G12 65/65, macOS 33/33) and Linux ARM64 AI/SIMD manifest parity (G26 312/313) in virc 2026.2.105"
status: "ACCEPTED"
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
  plans:
    - "VIRC-PLN-0162"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "semantic"
  - "modules"
  - "linux"
  - "arm64"
  - "macos"
---

# VIRC-RPT-0192 — Verify module-singleton TypeDef/MethodCall guard (G3 120/120, G12 65/65, macOS 33/33) and Linux ARM64 AI/SIMD manifest parity (G26 312/313) in virc 2026.2.105

## 1. Executive Summary

Both items in `VIRC-ISS-0183` are resolved and verified in `virc 2026.2.105` (3-stage bit-exact self-host bootstrap: `8,878,268` bytes identical). On macOS ARM64, `Group 3` reached `120/120 PASS` (including `test_module_scope_isolation.sh` `10/10`) and `Group 12` remained `65/65 PASS` (bringing macOS ARM64 to `33/33` groups / `2,027/2,027` = `100% PASS`). On Linux ARM64 (`quizzman`), adding `linux-arm64` to the 56 `AI-*`/`SIMD-*` rows in `tests/spec_gap_contract/manifest.tsv` raised `Group 26` from `128/313` to `312/313 PASS` (`0 BLOCKED`).

## 2. Source Issues

- `VIRC-ISS-0183`

## 3. Source Plans

- `VIRC-PLN-0162`

## 4. Implementation Summary

1. Narrowed `type_str.vri:85` bare-identifier receiver lookup from `SymbolKind.Module || SymbolKind.TypeDef` to `SymbolKind.TypeDef` only so `walk_method.vri` never misfires Priority 1 on module-qualified free-function calls like `status.isSuccess(201)`.
2. Added free-function-guarded (`pass6_find_func_by_canonical_identity == 0`) module-singleton return-type resolution inside `AstType.MethodCall` in `type_str.vri` and `eval.vri`, preserving `string.fromBytes(...) -> Result of (string)`.
3. Added `linux-arm64` to the 56 `AI-*`/`SIMD-*` rows in `tests/spec_gap_contract/manifest.tsv` that previously listed only `macos-arm64,linux-x86_64,windows-x86_64`.
4. Bumped `virc` to `2026.2.105` and synchronized `compiler/generated/virc.vri`.

## 5. Changes by Component

### `compiler/src/semantic/typecheck/type_str.vri` & `eval.vri`
- change: Narrowed bare-identifier fallback to `SymbolKind.TypeDef` and placed free-function-guarded module-singleton lookup inside `AstType.MethodCall` inference.
- reason: Modules exporting both free functions and a namespace singleton (e.g. `vir.protocol.http_status`) must dispatch free functions via Priority 3.5 while namespace-only methods (e.g. `string.fromBytes`) still infer their return types.
- impact: `Group 3: 120/120 PASS` and `Group 12: 65/65 PASS`.

### `tests/spec_gap_contract/manifest.tsv`
- change: Added `linux-arm64` to 56 `AI-*`/`SIMD-*` rows.
- reason: `vir-test` marked 185 portable AI/SIMD tests `BLOCKED: Unsupported target: linux-arm64`.
- impact: Linux ARM64 (`quizzman`) `Group 26` jumped from `128/313` to `312/313 PASS` (`0 BLOCKED`).

## 6. Deviations from Plan

No material deviations from the approved plan.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| macOS ARM64 3-stage bit-exact bootstrap (`virc 2026.2.105`) | PASS | `STAGE2_STAGE3_BIT_EXACT=PASS` (`8,878,268` bytes identical) |
| macOS ARM64 `benchmarks/suite/vm/vm.vri` (`-O0..-O3`) | PASS | `1679159690` across all 4 opt levels |
| `python3 tools/sync_virc.py --check` | PASS | `virc.vri is already identical to source modules.` |
| macOS ARM64 `tests/test_module_scope_isolation.sh` | PASS | `10/10 checks` PASS |
| macOS ARM64 `./run_tests.sh 3` | PASS | `120/120 PASS` (100%) |
| macOS ARM64 `./run_tests.sh 12` | PASS | `65/65 PASS` (100%) |
| Linux ARM64 (`quizzman`) `./run_tests.sh 26` | PASS | `312/313 PASS` (`0` manifest `BLOCKED`, up from `128/313`) |

### Regression

Zero regressions observed; macOS ARM64 reaches `33/33` groups (`2,027/2,027 = 100.0% PASS`).

### Conformance

All acceptance criteria verified.

## 8. Acceptance Criteria

- [x] 3-stage bit-exact self-host bootstrap succeeds on macOS ARM64 (`virc 2026.2.105`).
- [x] `tests/test_module_scope_isolation.sh` (`10/10`), `Group 3` (`120/120`), and `Group 12` (`65/65`) all pass 100% on macOS ARM64.
- [x] `python3 tools/sync_virc.py --check` passes cleanly.
- [x] Linux ARM64 (`quizzman`) `Group 26` passes `312/313` (`0` manifest `BLOCKED`).

## 9. Known Limitations

- Remaining x86-64 / Windows-specific runtime issues (`string_embedded_nul_e2e`, x86-64 string namespace/bridge tests, `ffi_wrong_target_*`, `UFCS linux-x86_64 fn ptr spill`, Linux ARM64 `vir-lsp` stdio handshake) are separate cross-platform follow-ups.

## 10. Remaining Work

Address remaining x86-64 string runtime and Windows x86_64 runtime failures in follow-up issues.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0183`
- `VIRC-PLN-0162`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Accepted verification report for `virc 2026.2.105`. |
