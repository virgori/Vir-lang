---
id: "VIRC-RPT-0214"
type: "REPORT"
domain: "VIRC"
title: "Live linux-x86_64 verification of LIR_RT_FREE RDI preservation (VIRC-ISS-0117)"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler"
components:
  - "backend"
  - "x86_64"
  - "allocator"
  - "runtime-stubs"
related:
  issues:
    - "VIRC-ISS-0117"
  plans:
    - "VIRC-PLN-0098"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "linux-x86_64"
  - "rt_free"
  - "allocator"
  - "wsl2"
---

# VIRC-RPT-0214 — Live linux-x86_64 verification of LIR_RT_FREE RDI preservation (VIRC-ISS-0117)

## 1. Executive Summary

Completed the final pending acceptance criteria for `VIRC-ISS-0117` by cross-compiling `ALLOC-FREE-001` and `AI-044`..`AI-049` with `virc 2026.2.124` (`--target linux-x86_64`) at both `-O0` and `-O3` and executing all 14 native ELF binaries live on WSL2 `linux-x86_64` (`Linux MSI 6.18.58.1-microsoft-standard-WSL2 x86_64 GNU/Linux` via `vir-windows`). All 14/14 runs passed with zero `exit=134` aborts. Verdict: **READY_FOR_CLOSE**.

## 2. Source Issues

- `VIRC-ISS-0117`

## 3. Source Plans

- `VIRC-PLN-0098`

## 4. Implementation Summary

The `X86_RCX = RDI - 16` fix in `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` (preserving `RDI` intact across the `LIR_RT_FREE` tail-jump to `vir_free`) was previously shipped in `virc 2026.2.40` and verified via `objdump -d` plus live `macos-arm64` and `linux-arm64` runs. This report records the final live `linux-x86_64` execution evidence completing all remaining acceptance criteria.

## 5. Changes by Component

- No code changes required in this verification pass; the shipped fix in `compiler/src/lower/lir_codegen_x86/rt_stubs_math/stub_emit.vri` passed all live `linux-x86_64` tests cleanly.

## 6. Deviations from Plan

None.

## 7. Verification

Live `linux-x86_64` execution on `Linux MSI 6.18.58.1-microsoft-standard-WSL2 #1 SMP PREEMPT_DYNAMIC x86_64 GNU/Linux` (14/14 PASS):

- `ALLOC-FREE-001` (`test_alloc_free_heap_forwarding_contract.vri`):
  - `-O0`: `RC=0` (`ZEROED_OK: 1`, `REALLOC_OK: 1`, `ALLOC_FREE_FORWARDING_OK`) — **PASS**
  - `-O3`: `RC=0` (`ZEROED_OK: 1`, `REALLOC_OK: 1`, `ALLOC_FREE_FORWARDING_OK`) — **PASS**
- `AI-044` (`test_ai_infer_contract.vri`): `-O0` (`RC=0`, `135 / 3 / 8`) & `-O3` (`RC=0`, `135 / 3 / 8`) — **PASS**
- `AI-045` (`test_ai_quantize_contract.vri`): `-O0` (`RC=0`, `3 / 7 / 0`) & `-O3` (`RC=0`, `3 / 7 / 0`) — **PASS**
- `AI-046` (`test_ai_train_workflow_contract.vri`): `-O0` (`RC=0`, `true / 400 / true`) & `-O3` (`RC=0`, `true / 400 / true`) — **PASS**
- `AI-047` (`test_ai_module_namespace_contract.vri`): `-O0` (`RC=0`, `-40 / 20 / 50`) & `-O3` (`RC=0`, `-40 / 20 / 50`) — **PASS**
- `AI-048` (`test_ai_train_invalid_input_negative.vri`): `-O0` (`RC=1`, expected diagnostic) & `-O3` (`RC=1`, expected diagnostic) — **PASS**
- `AI-049` (`test_ai_quantize_invalid_bits_negative.vri`): `-O0` (`RC=1`, expected diagnostic) & `-O3` (`RC=1`, expected diagnostic) — **PASS**

## 8. Acceptance Criteria

- [x] `stub_emit.vri` preserves `X86_RDI` intact when forwarding non-arena pointers to `vir_free`.
- [x] `mc_encoder_x86_64.vri` tail-jump invariant (`0xE9`) preserved.
- [x] `ALLOC-FREE-001` passes on `macos-arm64`, `linux-arm64`, and live `linux-x86_64` at `-O0` and `-O3`.
- [x] `AI-044`..`AI-049` pass 100% on live `linux-x86_64` at `-O0` and `-O3`.
- [x] Accepted `VIRC-RPT-0214` recorded.

## 9. Known Limitations

None.

## 10. Remaining Work

- Dedicated closure commit transitioning `VIRC-ISS-0117` from `RESOLVED` to `CLOSED` once `papers/REGISTRY.yaml` is cleanly staged.

## 11. Conclusion

`VIRC-ISS-0117` is verified across all required platforms including live `linux-x86_64` (WSL2) and is **READY_FOR_CLOSE**.

## 12. Related Papers

### Issues

- `VIRC-ISS-0117`

### Plans

- `VIRC-PLN-0098`

### Reports

- None

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Live linux-x86_64 WSL2 verification completed (14/14 PASS) for VIRC-ISS-0117 |
