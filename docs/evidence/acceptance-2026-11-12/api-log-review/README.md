# Review of the pasted API-error and acceptance report

Date: 2026-11-12. Repository HEAD: 1e3ffa9253050f5cee993573e78e7bd774c392d2.
The working tree is extensively modified; SHA256SUMS identifies the compiler
and relevant source snapshot. Compiler reports 2026.2.32, macOS arm64.

Verdict: several substantive fixes are confirmed, but the report's blanket
100% acceptance conclusion is not established for the current tree.

## Confirmed by execution

Thirteen focused compile/run executions returned exit 0:

- Previous glyphAudit at O0 and O3: Arial A/S/á/ế/ộ now have filled interiors
  and intermediate coverage. For á/ế/ộ at O0, nonzero interior counts are
  406/478/413; partial coverage counts are 158/203/160.
- Previous pngTruncatedStoredAudit at O0 and O3 now returns
  EXPECTED_FAILURE_RETURNED; it no longer times out.
- O0 test_image_core, test_image_draw, test_image_png and test_font_text pass.
- O0 test_modern_canvas passes.
- O0 pngEdges reports true for both NONEMPTY_IEND_REJECTED and
  ANCILLARY_BEFORE_IHDR_REJECTED.
- On actual Metal, O0 gpuNan preserves quiet NaN: dispatch=1,
  result bits=9221120237041090560 (0x7ff8000000000000), final predicate=true.
- On actual Metal, O0 test_gpu_q8_gemv_f64_parity and
  test_gpu_ufcs_api_parity pass, including the latter's six gates.

The native programs were compiled from the existing source fixtures with
`bin/virc <fixture> -O0|-O3 -q -o /tmp/vir-log-review-1112/bin/<name>`.
Execution used `perl -e 'alarm 20; exec @ARGV' <binary>` for the old probes
and a 30-second guard for the other fixtures. GPU binaries ran outside the
sandbox to access Metal. CPU fixture working directory was
/tmp/vir-log-review-1112, with bin and tmp subdirectories for relative outputs.
Their source-controlled fixture registries were retained; no production code
was modified. Detailed stdout/stderr and compilation logs are in logs/.

## Acceptance/report problems

1. `./paper validate` currently exits 1 with eight errors in STLB-ISS-0060:
   four missing required sections, three nonreciprocal links, and CLOSED
   without an ACCEPTED READY_FOR_CLOSE report. `./paper registry --check`
   passes. Registry synchronization is not lifecycle validation. The pasted
   historical 587-paper PASS cannot certify this newer working tree.
2. `tests/backend_convergence/test_backend_convergence_gates.sh:90-103`
   prints BLOCKED for absent Linux x86/ARM64 runtime runners, then unconditionally
   prints `PASS: all backend convergence gates passed`. An exit-0 log from this
   script therefore does not establish complete cross-target execution.
   Report target/capability-specific PASS and BLOCKED separately; required
   unavailable coverage must prevent full acceptance.
3. Metal's f64 path still converts activations to binary32, accumulates in
   binary32 and widens output. RPT-0109 section 9 explicitly documents that
   limitation. The passing suite checks an exactly representable test
   distribution. General bit-identical FP64 GEMV is not proven by that suite;
   the NaN fix is independently confirmed above.
4. The 31 row counts in the pasted table sum correctly to 989 PASS and 1 FAIL.
   A subsequent gate retry can be recorded as a successful retry, but it is
   not evidence of a fresh complete `min` run. Preserve the original failure,
   retry command, compiler/source hashes and remaining BLOCKED coverage.
   CPU contention is a proposed timeout cause, not established by the excerpt.

The existing 21-issue scope currently contains 13 CLOSED, 5 REOPENED and
3 TRIAGED entries. This review did not rerun every acceptance criterion for
all 21 issues, the full min suite, or the complete backend convergence gate.
Do not interpret the thirteen focused successes as that broader validation.

The font issue still marks all criteria complete while raster.vri contains
a depth >8 guard and fixed composite capacities of 65536. Any claimed closure
against the no-arbitrary-cap criterion needs a justified format/profile or
resource policy and matching evidence; raising an old constant alone is not
that evidence. This review did not reproduce a failing large composite font.

## API error in the attachment

`dial tcp: lookup daily-cloudcode-pa.googleapis.com: i/o timeout` reports
timeout resolving the service hostname. This failed attempt did not reach
HTTP authentication or content generation. The excerpt does not identify
whether the resolver, VPN/proxy, network or upstream DNS caused the timeout.
It does not demonstrate a Vir compiler error. Current DNS connectivity was
not tested as part of this acceptance review.
