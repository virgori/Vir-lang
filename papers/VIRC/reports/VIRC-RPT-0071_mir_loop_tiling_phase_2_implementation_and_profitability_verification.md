---
id: "VIRC-RPT-0071"
type: "REPORT"
domain: "VIRC"
title: "MIR loop tiling phase 2 implementation and profitability verification"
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
  - "loop-analysis"
  - "performance-tests"
related:
  issues:
    - "VIRC-ISS-0027"
  plans:
    - "VIRC-PLN-0053"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "loop-tiling"
  - "affine-analysis"
  - "cfg-rewrite"
  - "profitability"
  - "verification"
---

# VIRC-RPT-0071 — MIR loop tiling phase 2 implementation and profitability verification

## 1. Executive Summary

`VIRC-ISS-0027` is resolved for the conservative affine-memory domain approved
by `VIRC-PLN-0053`. The compiler now proves a perfect rectangular two-level
integer loop nest, independent affine accesses, a single injective store, and
distinct owned allocation roots before constructing a real four-level
tile/point CFG. Point-loop conditions preserve non-zero lower bounds and
non-divisible tails without arithmetic reassociation.

The registered native runner passes all 25 PRE/loop tests, including O0/O2/O3
differential matrices, stable negative reasons, and identity/corrupt-CFG
mutation controls. The retained Darwin ARM64 benchmark on hardware model
`Mac14,2` selects a 32x32 tile and reports a 42.041% median benefit with 11/11
paired wins, zero code-size growth, and -2.500% batched compile-time growth.
The same compiler with `--disable-loop-tiling` is the control.

Default rollout is therefore enabled only for Darwin ARM64 at O2/O3. Every
unmeasured target remains explicit-only, and `--disable-loop-tiling` remains a
hard rollback control. Compiler version `2026.2.8`, generated-source sync,
879/879 minimal tests, 1339/1339 full tests, and the byte-identical three-stage
self-host fixed point support `READY_FOR_CLOSE`.

## 2. Source Issues

- `VIRC-ISS-0027`

## 3. Source Plans

- `VIRC-PLN-0053`

## 4. Implementation Summary

1. Reused the fresh block/VReg and complete CFG refresh infrastructure landed
   before phase 2, with fail-closed successor, predecessor, dominator, Phi,
   and SSA verification after the rewrite.
2. Added an affine classifier for constant rectangular domains, unit positive
   induction, integer affine indices, distinct allocation provenance, and an
   injective single-store body.
3. Added a real tile-i, tile-j, point-i, point-j CFG rewrite. Point loops test
   both the original bound and tile endpoint, so exact, inner-tail, both-tail,
   and non-zero-lower-bound cases share one semantics-preserving construction.
4. Preserved the verified legacy reduction matcher as a default-mode fallback.
   Explicit phase-2 requests expose the phase-2 legality reason directly.
5. Added a Darwin ARM64 default policy with tile size 32, an explicit tile-size
   override, and a hard disable control. Other targets remain explicit-only.
6. Added structural, differential, mutation, benchmark, version, generated
   bundle, and fixed-point evidence and promoted the verified compiler.

## 5. Changes by Component

### `compiler/src/ir/mir/opt/loop_affine.vri`

- change: conservative affine access/dependence and allocation-provenance
  analysis with stable rejection reasons;
- reason: separate legality from profitability and reject unknown aliasing;
- impact: only independently iterable integer memory loops enter the rewrite.

### `compiler/src/ir/mir/opt/loop_tiling_phase2.vri`

- change: target policy, profitability checks, and four-level tile/point CFG
  construction with tail-safe bounds;
- reason: replace exact algebraic aggregation with a general transform for the
  approved domain;
- impact: supported nests tile without depending on constants 16 or 120.

### `compiler/src/ir/mir/opt/loops_advanced.vri`

- change: target-gated phase-2 dispatch, explicit override semantics, legacy
  matcher fallback, and disable precedence;
- reason: enable only the measured target while retaining prior behavior;
- impact: Darwin ARM64 O2/O3 uses phase 2 by default; unsupported/default-
  rejected loops can still use the verified legacy reduction transform.

### `tests/opt/pre_loop_test.vri` and `tests/opt_structural/`

- change: tests 22–25 cover positive CFG shape, negative proof boundaries,
  mutation controls, default policy, and four differential boundary matrices;
- reason: require runtime and structural evidence rather than trace labels;
- impact: the native PRE/loop runner passes 25/25.

### `tests/perf_contract/`

- change: retained candidate selection and paired same-compiler benchmark for a
  2048x2048 transposed-read/local-write locality kernel;
- reason: bind default rollout to measurable target evidence;
- impact: tile 32 satisfies runtime, paired-win, compile-time, and code-size
  thresholds on the measured host.

### Compiler version and generated bundle

- change: synchronized `compiler/generated/virc.vri`, bumped the internal
  lineage once to `2026.2.8`, and promoted the fixed-point compiler;
- reason: record the completed compiler-changing issue after `2026.2.7`;
- impact: source metadata, generated source, and `bin/virc --version` agree.

## 6. Deviations from Plan

No material deviation from the approved semantic domain. The measured tile is
32 rather than assuming 16. Candidate medians for 8, 16, 32, and 64 are ranked
with a documented stability rule: choose the smallest candidate within 5% of
the best median. This avoids selecting a larger tile on insignificant noise.

The benchmark uses separately allocated raw buffers rather than large literal
fixed arrays. This both avoids source/literal expansion and gives the legality
proof two distinct owned allocation roots. The consequence is narrower, more
auditable alias evidence; globals and parameter-derived pointers remain
rejected.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Native PRE/loop runner | PASS | 25/25; positive, negative, differential, default-policy, and mutation controls |
| Differential boundary matrices | PASS | O0/O2/O3 parity for exact 32x64, inner tail 32x65, both tail 33x65, and non-zero 33x63 domains |
| Stable negative reasons | PASS | aliases, non-affine index, calls, unsupported step/domain, reduction/order hazard, and unprofitable work reject safely |
| Benchmark rollout gate | PASS | tile 32; 11/11 paired wins; 42.041% median benefit |
| Benchmark p95 | PASS | disabled 20,725,000 ns; tiled 18,531,000 ns |
| Benchmark compile-time budget | PASS | 25-compile batches: 1.200 s disabled, 1.170 s tiled, -2.500% |
| Benchmark code-size budget | PASS | 16,591 bytes in both modes; 0.000% growth |
| Benchmark correctness | PASS | checksum `257` for all paired samples |
| Minimal repository suite | PASS | 879/879 across 31 groups |
| Full repository suite | PASS | 1339/1339 across 31 groups |
| Pass architecture/dependencies | PASS | native pass checker accepts the registered compiler graph |
| Generated-source synchronization | PASS | `python3 tools/sync_virc.py --check` |
| Version policy | PASS | internal `2026.2.8`, completion key `VIRC-ISS-0027` |
| Self-host fixed point | PASS | stages 1, 2, and 3 share SHA-256 `40b9db759d5df7c7268b267c895405538c36e3aa4f3089fa5f546b3a667649c1` |

### Benchmark provenance

The retained artifacts under
`tests/perf_contract/artifacts/loop_tiling_phase2/latest/` record revision
`8f888e1d361ca5ed834f1023888e32ec5024228d`, compiler `virc 2026.2.8
(self-hosted)`, Darwin ARM64, hardware model `Mac14,2`, AC power, one warm-up,
11 candidate samples per tile, 11 alternating paired samples, raw candidate and
paired timings, three batched compile samples per mode, and binary sizes.

### Regression

The default policy is guarded by target identity and does not enable phase 2 on
unmeasured targets. Small/unprofitable loops remain unchanged. The legacy
reduction contract still runs when default phase 2 makes no change. Explicit
phase-2 and tile-size requests retain exact phase-2 rejection reasons, while
the global disable flag always wins. Min/full, memory, CLI, module, and pass
architecture gates remain green.

### Conformance

No source syntax, ABI, serialized format, LSP protocol, or stdlib API changes.
The transform preserves per-iteration instruction order and changes only the
iteration schedule after proving independence. It performs no integer or
floating-point reassociation.

## 8. Acceptance Criteria

Mapping 1:1 with `VIRC-ISS-0027`:

- [x] The approved PLAN defines legality, non-goals, CFG/tail strategy,
  arithmetic policy, profitability, target rollout, and rollback.
- [x] Production phase 2 removes the exact instruction-position dependency and
  constructs a real verified tile/point CFG without constants 16/120 as
  semantic prerequisites.
- [x] Positive structural fixtures cover multiple pure operations, non-zero
  lower bounds, and non-empty tails with before/after MIR evidence.
- [x] Negative fixtures cover carried dependence/order hazards, unsupported
  domains and steps, calls/barriers, alias uncertainty, and unprofitable work
  with stable reasons.
- [x] O0/O2/O3 differential execution covers deterministic, programmatically
  initialized boundary matrices; identity and malformed CFG mutations fail the
  structural/verifier oracles.
- [x] Retained benchmark evidence records target/hardware, revision, warm-up,
  samples, variance, runtime, compile time, code size, correctness, and the
  same-compiler disabled control, and passes every rollout threshold.
- [x] Tile selection is documented and tested for the only default-enabled
  target; override and explicit-only policies remain available elsewhere.
- [x] CFG/SSA, memory, PRE/loop, CLI, pass architecture, min/full, generated
  sync, version, and self-host fixed-point gates pass.
- [x] This ACCEPTED REPORT states limitations and concludes production
  readiness for the measured target and approved domain.

## 9. Known Limitations

- The accepted domain is a perfect rectangular 2D nest with constant integer
  bounds, `<` comparisons, unit positive steps, straight-line integer affine
  accesses, one injective store, and distinct locally owned allocation roots.
- Reductions, floats, calls, early exits, exceptions, cleanup, arenas,
  atomics/volatile operations, triangular or irregular domains, multiple
  stores, globals, parameter-derived bases, and unproven aliases remain
  untiled.
- Default enablement and performance claims apply only to Darwin ARM64 on the
  measured `Mac14,2` host. Other targets require explicit phase-2 enablement
  and retain conservative target-specific fallback tile sizes.
- The benchmark establishes one representative memory-locality win, not a
  universal speedup. Workloads outside the profitability/legality gates remain
  unchanged and can be forced off with `--disable-loop-tiling`.

## 10. Remaining Work

Broader target rollout and broader affine/polyhedral coverage require separate
issues with their own correctness and performance evidence. They are not
required to close the conservative phase-2 domain accepted here.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0027`
- `VIRC-PLN-0053`
- `VIRC-ISS-0001`
- `VIRC-RPT-0027`
- `VIRC-SPC-0008`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Accepted implementation, correctness, benchmark, integration, version, and fixed-point evidence; concluded READY_FOR_CLOSE |
