---
id: "VIRC-ISS-0003"
type: "ISSUE"
domain: "VIRC"
title: "Q8_0 tensor path lacks production storage and optimized kernels"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-02"
updated: "2026-10-12"
owners:
  - "compiler"
  - "stdlib"
components:
  - "tensor"
  - "quantization"
  - "arm64"
  - "x86-64"
  - "simd"
  - "memory-mapping"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0005"
  plans:
    - "VIRC-PLN-0002"
  reports:
    - "VIRC-RPT-0001"
supersedes: null
superseded_by: null
tags:
  - "q8-0"
  - "tensor-view"
  - "gemv"
  - "gemm"
  - "neon"
---

# VIRC-ISS-0003 — Q8_0 tensor path lacks production storage and optimized kernels

## 1. Summary

Vir lacked a compiler/stdlib-owned Q8_0 storage/view contract and optimized
Q8_0 GEMV/GEMM path. The resolved scope is compiler and standard-library
correctness: one 40-byte codec, safe borrowed external views, scalar oracles,
typed `infer:` calls, native SIMD, and verified scalar fallback.

Gemma-Vir is a separate application. Its source, model artifacts, token parity,
RSS, and throughput are not compiler acceptance criteria and do not gate this
ISSUE. This scope correction was explicitly approved on 2026-10-12.

## 2. Context

The original investigation used Gemma-Vir to expose the need for packed Q8_0
support, but application integration was incorrectly carried forward as a
closure requirement. Compiler behavior is now judged solely from repository
contracts and native target evidence.

## 3. Expected Behavior

- A typed external-storage tensor/view carries base pointer, byte length,
  element/storage kind, shape, strides, alignment, ownership, and lifetime.
- Q8_0 block layout has one authoritative byte-level contract and rejects
  malformed dimensions, offsets, lengths, and alignment.
- Decode dispatches Q8_0 weight × dense activation to native SIMD GEMV and a
  batched GEMM path, both with scalar oracles.
- `infer:` can invoke the typed stdlib Q8_0 path rather than a consumer-only
  scalar pointer loop. First-class packed-tensor IR metadata and automatic
  dispatch are tracked separately by VIRC-ISS-0005.
- External bytes remain borrowed without full-matrix unpacking, and their
  lifetime token outlives every derived view.

## 4. Actual Behavior

- `math.tensor_q8_0` defines the 40-byte Q8_0 layout and a typed borrowed
  `Q80TensorView`.
- Public validation covers range, overflow, shape, stride, alignment,
  read-only state, borrowed ownership, and generation lifetime.
- Scalar GEMV, two-lane f64 SIMD GEMV, and batched GEMM execute without
  unpacking the weight matrix.
- Directly constructed external views retain Q8_0 identity in semantic checks.
- With `--no-simd`, compiler lowering redirects public Q8 dispatch to
  `q80GemvScalar`; default builds retain native vector lowering.
- Eleven Q80 contracts pass at O0–O3 on macOS ARM64, and linux-x86_64 runtime
  plus scalar fallback are verified independently.

First-class packed IR metadata and automatic compiler-directed dispatch remain
follow-up scope in VIRC-ISS-0005.

## 5. Reproduction

```sh
bin/vir-test --manifest tests/spec_gap_contract/manifest.tsv \
  --fixtures tests/spec_gap_contract \
  --virc bin/virc-tensor-q8-candidate \
  --filter Q80 --opt-level -O3 --compile-timeout 120

VIRC=bin/virc-tensor-q8-candidate \
  tests/test_x86_quantization_contract.sh
```

Repeat the native Q80 command at O0, O1, O2, and O3.

## 6. Evidence

- VERIFIED: Q80-001 through Q80-011 pass at O0, O1, O2, and O3: 44
  executions, zero failures or blocked cases.
- VERIFIED: Q80-011 directly constructs an external view, validates it with
  code `0`, and executes scalar GEMV with result `32.0`.
- VERIFIED: macOS ARM64 default and `--no-simd` output are byte-identical;
  default disassembly contains `fmul.2d`/`fadd.2d`, while no-SIMD contains none.
- VERIFIED: linux-x86_64 quantization and Q8_0 runtime contracts pass at O0–O3.
- VERIFIED: linux-x86_64 `--no-simd` executes the complete Q80-001 oracle and
  contains no `mulpd`/`addpd` instructions.
- VERIFIED: bare `Q80TensorView` resolves to the Q8_0 codec in semantic checks.
- VERIFIED: modular source and `compiler/generated/virc.vri` are synchronized;
  compiler version `2026.1.23` belongs to this completed ISSUE.
- VERIFIED: self-host fixed-point hashes are recorded in VIRC-RPT-0001.

## 7. Scope

### Affected

- external-storage tensor/view ABI and lifetime validation;
- authoritative Q8_0 codec/storage descriptor and typed stdlib dispatch;
- scalar reference plus native ARM64/x86-64 SIMD GEMV/GEMM;
- typed `infer:` integration, feature gating, parity, and native contracts.
  First-class packed metadata and compiler dispatch are assigned to
  VIRC-ISS-0005.

### Not affected / Already complete

- dense owned tensor allocation/indexing and basic shape checks;
- existing dense naive/tiled matmul functionality;
- general-purpose SIMD infrastructure unrelated to Q8 projection;
- application integration, including Gemma-Vir and model artifacts;
- application logits, tokens, RSS, latency, and throughput;
- new public syntax or language-spec changes, which are out of scope unless
  separately authorized.

## 8. Impact

Vir now has a release-auditable, zero-copy-capable Q8_0 surface instead of
requiring application-local pointer arithmetic and ambiguous layouts. Invalid
views fail before data access, and feature disabling preserves numerical
behavior through the scalar oracle.

## 9. Preliminary Analysis

- CONFIRMED: dense tensor/matmul foundations remain unchanged.
- CONFIRMED: the scalar kernel is the portable numerical oracle.
- CONFIRMED: Q8_0 means exactly f64-le scale plus signed int8[32].
- CONFIRMED: native SIMD and scalar fallback share view validation and output
  contracts.
- DEFERRED: first-class packed IR metadata and compiler-directed dispatch are
  tracked by VIRC-ISS-0005.

## 10. Acceptance Criteria

- [x] One authoritative Q8_0 byte layout is documented from the active packer
  and a freshly packed VWM2 artifact, with independent codec fixtures and
  malformed-input negatives.
- [x] External storage/view validates byte length, offset overflow, shape,
  stride, alignment, read-only state, ownership, and mmap lifetime.
- [x] Scalar Q8_0 GEMV/GEMM references pass exact small-input oracles without
  unpacking the full matrix.
- [x] macOS ARM64 optimized GEMV and batched GEMM are invoked through typed
  dispatch; disassembly proves vector arithmetic.
- [x] `infer:` can execute the typed stdlib Q8_0 path. Persistent compiler
  dtype/storage/shape metadata and automatic packed dispatch are follow-up
  scope in VIRC-ISS-0005, not a closure criterion for this ISSUE.
- [x] linux-x86_64 SIMD execution and feature-disabled scalar fallback are
  verified; unsupported target behavior remains governed by target diagnostics.
- [x] Dense tensor regressions, modular/bundle sync, and fixed-point bootstrap
  remain green.
- [x] A VPS PLAN and REPORT link this ISSUE before closure.

## 11. Related Papers

### Issues

- VIRC-ISS-0005 — first-class quantized format, shape, storage metadata, and
  compiler-directed packed dispatch split from this stdlib/integration ISSUE.

### Plans

- VIRC-PLN-0002 — Implement production Q8_0 external tensor views and packed
  kernels.

### Reports

- VIRC-RPT-0001 — accepted Q8_0 implementation and verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-02 | Created and triaged from Vir plus Gemma-Vir audit; excluded completed dense tensor and consumer prototype work |
| 2026-10-02 | Linked VIRC-PLN-0002 |
| 2026-10-02 | Entered implementation under VIRC-PLN-0002 |
| 2026-10-02 | Linked VIRC-RPT-0001 |
| 2026-10-02 | Linked VIRC-ISS-0005 |
| 2026-10-02 | Split first-class quantized IR metadata and automatic dispatch into VIRC-ISS-0005 |
| 2026-10-12 | Verified Q80-001..011 at O0-O3, native SIMD/fallback behavior, bundle sync, and compiler fixed point |
| 2026-10-12 | Corrected scope: Gemma-Vir is an unrelated application and not a compiler closure gate |
| 2026-10-12 | Closed after linux-x86_64 and `--no-simd` fallback verification with compiler version 2026.1.23 |
