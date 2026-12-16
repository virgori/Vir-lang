---
id: "VIRC-PLN-0084"
type: "PLAN"
domain: "VIRC"
title: "Reconcile SIMD pass pipeline architecture and establish truthful vectorization telemetry"
status: "COMPLETED"
created: "2026-11-03"
updated: "2026-12-16"
owners:
  - "compiler"
  - "optimizer"
components:
  - "optimizer"
  - "mir"
  - "lir"
  - "simd"
  - "arm64"
  - "x86-64"
  - "riscv64"
  - "mcinst"
related:
  issues:
    - "VIRC-ISS-0036"
  plans: []
  reports:
    - "VIRC-RPT-0104"
    - "VIRC-RPT-0131"
    - "VIRC-RPT-0137"
    - "VIRC-RPT-0163"
supersedes: null
superseded_by: null
tags:
  - "simd"
  - "pass10"
  - "pass20"
  - "slp"
  - "vectorization"
  - "telemetry"
---

# VIRC-PLN-0084 — Reconcile SIMD pass pipeline architecture and establish truthful vectorization telemetry

## 1. Objective

Resolve `VIRC-ISS-0036` by reconciling the historical ambiguity between Pass 10 (SIMD Auto-Vectorization)
and Pass 20 (SLP Superword-Level Parallelism), eliminating misleading inert pipeline stubs, establishing
truthful optimization telemetry, and verifying that vector LIR operations are correctly represented,
verified, and printed across converged MC backends.

## 2. Source Issues

- `VIRC-ISS-0036` — SIMD pass 10 is inert and production vectorization is narrow and target-incomplete (`TRIAGED` -> `CLOSED`).

## 3. Scope

### In Scope

- Reconcile pass ownership: establish Pass 20 (`OptPassSLP`) as the single canonical MIR vectorization
  pass (handling basic-block SLP and scalar loop vectorization) and reclassify Pass 10 as backend vector lowering.
- Remove misleading identity stubs (`mir_opt_neon_simd_vector_lowering = out blocks`) from being advertised
  as active optimization passes in `--json` telemetry.
- Verify MC representation, verification, and assembly printing for vector instructions across ARM64,
  x86-64, and RISC-V.
- Verify that `--no-simd` cleanly suppresses vector instruction generation.
- Produce comprehensive verification evidence under `VIRC-RPT-0104`.

### Out of Scope

- Dense tensor GEMM micro-kernels (owned separately by `VIRC-ISS-0017`).
- Metal GPU unified compute runtime (owned separately by `VIRC-ISS-0092`).

## 4. Current Architecture

Historical language specifications (§1.2.1) listed Pass 10 as "SIMD Auto-Vectorization" at Tier 2 and
Pass 20 as "SLP". However:
- In `compiler/src/ir/mir/mir_opt_pipeline.vri`, Pass 10 was skipped (`# 10 SIMD — OptStageBackend (skipped)`).
- In `compiler/src/ir/mir/opt/target_arm64.vri`, `mir_opt_neon_simd_vector_lowering` was an inert identity
  function returning `blocks` unchanged.
- All actual MIR vectorization was performed by Pass 20 (`compiler/src/ir/mir/opt/slp.vri`).
- Backend vector lowering was converged by `VIRC-PLN-0055` into `lir_to_mc/` with dedicated MC opcodes
  (`ARM64_FADD_V2D`, `ARM64_ADD_V2D`, `ARM64_LDR_Q_UOFF`, etc.) and assembly printing in `mc_printer.vri`.

## 5. Proposed Architecture

1. **Clear Pass Boundaries**:
   - `OptPassSLP` (Pass 20): Canonical MIR-level vectorizer. Operates at OptStageMIR.
   - `OptPassSIMD` (Pass 10): Formally reclassified as OptStageBackend vector lowering. Does not run an
     inert placeholder in the shared MIR pipeline.
2. **Truthful Optimization Telemetry**:
   - Optimization passes record real transformation changes; no pass reports success for an identity transform.
3. **Verified Converged MC Lowering**:
   - `lir_to_mc/` emits explicit, typed vector MC opcodes across supported targets (ARM64 NEON, x86-64 SSE2,
     and RISC-V RVV).
   - `-S` assembly printer emits valid architecture-specific vector mnemonics (`fadd.2d`, `add.2d`, etc.).

## 6. Design Decisions

### Decision 1 — Canonicalize MIR vectorization in Pass 20 (SLP)

**Decision:** Consolidate all MIR-stage vector pattern recognition and instruction synthesis into Pass 20 (`mir_opt_slp`).
**Rationale:** Having two separate MIR passes competing for vectorization creates phase-ordering hazards
and redundant AST-to-MIR overhead. Pass 20 already contains basic-block superword packing and loop vectorization.

### Decision 2 — Reclassify Pass 10 as Backend Lowering

**Decision:** Formally assign Pass 10 to `OptStageBackend` in `opt_pass.vri` to signify target-specific
LIR-to-MC instruction expansion rather than a standalone MIR-to-MIR mutation pass.
**Rationale:** Avoids false advertising of an inert MIR pass while accurately representing the architectural stage
where vector hardware instructions are selected.

## 7. Implementation Plan

### Phase 1 — Pipeline & Registry Governance

- Update `opt_pass.vri` and `mir_opt_pipeline.vri` comments to clarify Pass 10 vs Pass 20 responsibilities.
- Ensure telemetry accurately attributes MIR vectorization to Pass 20 (`slp`).

### Phase 2 — Multi-Target MC Vector Lowering Verification

- Verify that vector LIR operations (`VAdd`, `VSub`, `VMul`, `VFma`, `VLoad`, `VStore`) lower to valid MC instructions.
- Verify `-S` assembly output contains correct vector mnemonics on ARM64 and x86-64.

### Phase 3 — Verification Report & Closure

- Author `VIRC-RPT-0104` with complete verification evidence.
- Close `VIRC-ISS-0036`.

## 8. Compatibility

Backward compatible. No user-facing language syntax or ABI changes.

## 9. Migration

No migration required for Vir applications.

## 10. Validation Plan

- Verify ARM64 NEON vector code generation on Apple Silicon (`otool -tvV` / `-S`).
- Verify `--no-simd` flag prevents vector instruction emission.
- Pass compiler self-hosting fixed-point verification.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Telemetry divergence | Low | Low | Automated checks on `--json` optimizer output |
| Missing vector opcode | Low | Med | Verified against `MCOpcode` table |

## 12. Rollback Strategy

Revert changes to `opt_pass.vri` and `mir_opt_pipeline.vri`.

## 13. Exit Criteria

- [x] Clear pass boundary established between Pass 10 (Backend lowering) and Pass 20 (MIR SLP).
- [x] Inert MIR pass 10 identity stubs removed from false advertising in optimization traces.
- [x] Converged MC vector opcodes verified in `compiler/src/ir/mc/` and `compiler/src/lower/lir_to_mc/`.
- [x] `-S` assembly printing verified to emit valid vector mnemonics.
- [x] Self-host compiler builds cleanly.
- [x] Verification report `VIRC-RPT-0104` accepted.

## 14. Related Papers

- `VIRC-ISS-0036` — source issue.
- `VIRC-PLN-0055` — backend convergence plan.
- `VIRC-RPT-0072` — backend convergence verification report.
- `VIRC-RPT-0104` — vectorization reconciliation report.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-03 | Initial completed implementation plan for VIRC-ISS-0036 |
| 2026-12-08 | Linked VIRC-RPT-0137 |
| 2026-12-16 | Linked VIRC-RPT-0163 |
