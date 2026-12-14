# Recheck of the November 3 closure transcript — November 4, 2026

Conclusion: do not use the submitted transcript or CONTINUATION-2026-11-03.md
to certify aggregate closure. This is a focused recheck, not a fresh audit of
every acceptance criterion of all 37 issues. No source or paper status changed.

Compiler: installed bin/virc, 2026.2.30; SHA-256
ccb3d28a310038d1202b31fde6f660092edcef9c0acd26943f2f9159c590fc72.

## Confirmed remaining compiler defect

VIRC-ISS-0036 §10.1 requires one-rounding fused semantics or an explicit legal
fallback/diagnostic. compiler/src/lower/lir_to_mc/x86_64.vri:446–451 still
emits MULPD followed by ADDPD for VFma. This is source inspection, not execution
on an x86 machine. Recompiling the retained native C reference with
`clang -O0 -ffp-contract=off` gives:

```text
mul_then_add=0x0p+0
fused=-0x1p-54
```

The current Wasm source calls wasm_lir_unsupported for VFma in both SIMD and
scalar branches; it has already stopped silently emitting the transcript's
mul+add sequence. Exact fused Wasm support is not demonstrated by this change.

VIRC-RPT-0104 remains ACCEPTED and READY_FOR_CLOSE, says there is no remaining
work, describes mul+add as the repair and says all target lowering is fully
verified. Those conclusions do not describe the current code or satisfy the
strict FMA requirement. The issue itself is correctly REOPENED.

## Current results, including repaired defects

Using the installed compiler, rebuilt password_edges.vri and
compression_headers.vri at O0 and O3: all four executions exit 0.

- Password embedded-NUL and short-salt cases: PASSWORD_EDGES_REJECTED.
- HTTP response: Content-Length: 5 and CONTENT_LENGTH_HEADER_VALID.

Do not repeat these old reproductions as current failures. Their issues,
STLB-ISS-0046 and IVIR-ISS-0003, remain REOPENED; these narrow positive tests
alone do not evaluate every acceptance criterion.

Re-ran the native 21-row contract manifest at O0:

```sh
./bin/vir-test --manifest docs/evidence/acceptance-2026-11-03/contracts.tsv --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 --opt-level -O0
```

Runner totals: PASS 20, FAIL 1, BLOCKED 0. The failing socket fixture cannot
complete UDP/TCP loopback; direct execution prints UDP_LOOPBACK_IO_OK: 0,
LISTEN_FAIL, TCP_LOOPBACK_IO_OK: 0. An independent Node TCP server binding an
ephemeral 127.0.0.1 port fails with EPERM in this sandbox. Therefore this is an
environment-limited verification result, not a confirmed socket implementation
defect. The fixture reports the environmental restriction as a stdout mismatch.
The remaining 20 contract rows pass their exact stdout/exit oracle. O1–O3 of
the complete manifest were not re-run; this review does not certify 84/84.

Paper registry check and validation both exit 0: 547 production papers and
3 examples. Structural validation does not evaluate numeric semantics.

## Governance discrepancy

CONTINUATION-2026-11-03.md currently says 46 CLOSED and zero REOPENED.
The live ISSUE files show VIRC-ISS-0036, STLB-ISS-0046 and IVIR-ISS-0003 as
REOPENED. Treat the continuation document as historical evidence and add an
explicit correction/superseding assessment before reusing its aggregate count.
Compiler version synchronization does not resolve this acceptance discrepancy.

Commands, build/run logs and compiler artifacts for this focused recheck are
under /private/tmp/vir-transcript-review-20261104/. Earlier retained fixtures
remain under docs/evidence/acceptance-2026-11-04/.
