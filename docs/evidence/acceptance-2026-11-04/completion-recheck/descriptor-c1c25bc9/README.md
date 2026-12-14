# Descriptor and provider-bound repair verification

Date: 2026-11-05, Asia/Ho_Chi_Minh. Submitted attachment:
`c1c25bc9-3634-4080-b33f-24a8139abe33`.

Result: both findings from the preceding review are repaired within the
tested Metal scope. No new implementation defect was found in this focused
verification. Existing public API names and probe oracles were retained.

## Source verification

- GPU facade, Metal and Vulkan entry points explicitly reject nonpositive
  matrix, activation and output descriptor sizes before extent checks.
- The unexplained 2147483600 cap is removed. The declared uint32 transport
  bound is 4294967295 and includes matrix_offset. Metal's source confirms
  four-byte arguments and uint shader parameters; row base arithmetic widens
  the offset and both multiplication operands to ulong before evaluating them.
- Positive extents are compared against remaining buffer capacity after
  validating the offset, with checked host multiplication.
- Durable Metal matrix Gate 8 now includes all six nonpositive-descriptor
  cases and a successful valid-dispatch control.
- RPT-0106 explicitly labels direct x86 hardware execution NOT_VERIFIED.

## Executed results

All entries below were freshly compiled with installed bin/virc at each
O0/O1/O2/O3. Runtime tests used physical Metal access outside the sandbox.

- gpuGemvSizeAudit: all six invalid descriptors reject at each level,
  **24/24 correct rejections**, INVALID_DESCRIPTORS_ACCEPTED 0; all four
  executable exits 0.
- gpuCopyOverflowAudit: valid copy control passes and overflowing offset
  rejects; **4/4 executable runs PASS**, exits 0.
- Current comprehensive Metal matrix: **9/9 gates at every level**, 36/36
  gate results, all four executable exits 0. Gate 8 reports invalid returns
  0 and valid control return 1; Gate 9 verifies ordinary bounds and valid copy.
- All 12 compilations and all 12 executions exit 0; see logs/results.log and
  individual compile/run logs.
- Scoped implementation diff whitespace check is clean. Paper registry and
  validation exit 0: **552 production papers / 3 examples**.

Commands from repository root:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/gpuGemvSizeAudit.vri -O0 -o /private/tmp/gpu-size-check
/private/tmp/gpu-size-check
./bin/virc docs/evidence/acceptance-2026-11-04/gpuCopyOverflowAudit.vri -O0 -o /private/tmp/gpu-copy-check
/private/tmp/gpu-copy-check
./bin/virc tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri -O0 -o /private/tmp/gpu-matrix-check
/private/tmp/gpu-matrix-check
```

Repeat at O1/O2/O3 with physical Metal access. Executed binaries remain at
`/private/tmp/vir-gpu-c1c25bc9-review/`; retained source hashes and logs are
beside this file. Compiler binary hash remains
0697b08483d3cdc6bbf5e0a0963dbc51f2a5d0cf6e2c5a2f4490c0456f7c8864
(2026.2.31), unchanged from the accepted previous promotion recheck.

This review does not repeat compiler promotion, the full memory manifest,
group 28, consumer inference/performance, concurrency, Windows or Vulkan
hardware execution. Large uint32 boundary allocations were not executed;
their transport and arithmetic checks are source-verified only. This is
acceptance evidence for the two requested repairs, not a general memory-safety
or cross-platform certification.

VIRC-ISS-0092 remains REOPENED and RPT-0102 remains REVIEW with follow-up
required in the current papers. This review adds supporting evidence only;
it does not alter production code or lifecycle states. The previously reported
two findings should no longer be treated as unresolved on this tested path.
