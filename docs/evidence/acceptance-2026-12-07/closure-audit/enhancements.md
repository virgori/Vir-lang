# Closure audit enhancements — 2026-12-07

Frozen scope: 37 IDs in scope.tsv, selected by the user for 2026-11-22..2026-12-07.
Production compiler/stdlib fixes are excluded; test oracles and fixtures may change.

1. Compiler control/identity/global-reference cases: add nonconstant truth-table
   side effects in value, argument, loop and nested contexts; call all namespace
   collision helpers (the old fixture leaves two helpers uncalled); grow global
   Vec and validate every element plus all entity fields and out writeback.
2. Dense case: replace sum-only and enum-sum checks with element-by-element
   expected results, signed bases and all boundary/hole paths. A swapped-arm
   mutant must fail even when the total sum stays 2016.
3. Sort stability: replace sum-only record identity proof with an ID bijection
   and key-to-original identity checks; retain the independent integer oracle.
4. Audio: scalar tolerance helpers using only abs(actual-expected)>tol can pass
   NaN. Reject nonfinite comparison results explicitly and prove this with an
   injected NaN negative control. Add independent signal/codec edge coverage.
5. Multimedia: require explicit GPU/encoder execution markers for hardware
   claims; classify unavailable devices as BLOCKED, not CPU-only PASS. Check
   both NV12 Y and UV planes (old Scaena parity checks Y only), full-frame
   tensor results/alpha/immutability and independent media decoding when tools exist.
6. Test oracles: extend DT_NEEDED controls with CRLF/whitespace/duplicate tags,
   malformed rows and regex-like names; static raw-offset scanner needs
   positive/negative fixtures so a disabled scanner cannot PASS.
7. Viron: retain real child/env and byte-for-byte tar extraction controls,
   add archive empty/binary/UTF-8 members and large environment boundary cases.
8. Performance issues: replay real self-build O0/O1, memory and phase timings,
   source/metadata gates and current native suites; measure fixed-point separately.
9. IVIR HTTP: inspect external checkout and independently decode emitted gzip,
   header lengths and negotiation/failure paths. Inaccessible external sources/
   unavailable capabilities remain NOT_VERIFIED, never a fabricated PASS.
10. Seven VIR contract-only closures: check normative contracts, traceability
    and explicit residual implementation handoff, not compiler runtime completeness.

All cases get exact command/exit/log. Only product-semantic counterexamples
reopen the corresponding ISS. Bad test/environment failures get corrected or
classified before disposition. Coverage gaps still missing evidence are not
counted as independently confirmed CLOSED.

Final execution qualification: this file records proposals. `dispositions.tsv`
and VIRC-RPT-0133 distinguish implemented/run improvements from remaining work.
Signed-base case expansion was withdrawn after ambiguous parsing; no signed-case
defect is claimed. CRLF-specific DT_NEEDED controls and the complete external
DSP/throughput matrices were not run. Six full qualifications remain explicitly
NOT_VERIFIED under VIRC-ISS-0136. JPEG uses independent libjpeg-turbo fancy chroma,
matching the accepted reference policy, rather than FFmpeg's different default.
