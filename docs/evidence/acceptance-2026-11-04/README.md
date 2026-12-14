# Independent closure recheck — 2026-11-04

The two submitted completion transcripts claim all 46 issues from the November 3
audit are closed. This recheck confirms several repaired gates, but does **not**
accept that aggregate closure claim. Compiler/runtime source, canonical SPECs,
ISSUE statuses, and accepted REPORT statuses were not changed by this recheck.

Follow-up: the remaining 35 issues have now been reviewed against all 245
acceptance criteria, with additional memory/resource probes. Two scoped
closures are supported, eight build repairs are confirmed but blocked by a
verification gate, and 25 issues need further work. See the
[handoff](deep/HANDOFF.md) and [per-issue review](deep/ISSUES.md). The original
four blockers below remain separate outstanding work. The verification limits
at the end of this initial recheck are historical; the follow-up records the
new full-memory, benchmark and fixed-point evidence.

Checkout HEAD: `1e3ffa9253050f5cee993573e78e7bd774c392d2`, with substantial pre-existing
uncommitted changes. Current compiler: `2026.2.30`, last completed issue
`VIRC-ISS-0036`, SHA-256
`34515e2142ec356630f47c017c77b07bd550747679ae6f296048e6cf76027655`.
External InterVir source: `/Users/gengyang/Desktop/Repo/intervir`.

## Confirmed closure blockers

1. **P1 — STLB-ISS-0046: distinct password byte strings authenticate as the same password.**
   `passwordHash` and `passwordVerify` compute password length by scanning to NUL
   (`stdlib/vir/crypto/password.vri:305,446`), despite Vir strings carrying explicit
   byte lengths. A seven-byte string `abc\0def` successfully authenticates against
   a hash of `abc`. A second checked-policy defect is also reproduced: setting
   `saltLength = 1` returns a successful hash, but verification of that same hash
   and password fails because the verifier requires at least eight salt bytes
   (`password.vri:296,427`). `password_edges.vri` reproduces both defects at every
   optimization level, each exiting **1** with both failure markers. The existing
   green contract fixture lacks these negative cases, independent known-answer
   derivation, and injected RNG failures. Reopen this issue and correct the report
   before accepting closure; preserve the distinction between unsupported Argon2id
   and implemented PBKDF2.

2. **P1 — VIRC-ISS-0036: repaired accumulator remains non-fused.**
   Wasm `VFma` now emits multiply followed by add, both SIMD
   (`compiler/src/lower/lir_codegen_wasm.vri:455–458`) and scalar fallback
   (`:583–585`). The issue's §10.1 explicitly forbids ordinary mul+add as a
   substitute for one-rounding FMA; no approved semantic relaxation or exact
   helper is identified in RPT-0104. x86 also emits `MULPD` then `ADDPD`
   (`compiler/src/lower/lir_to_mc/x86_64.vri:446–451`). The native C reference
   demonstrates why the distinction matters: with `a=1+2^-27`, `b=1-2^-27`,
   `c=-1`, separate multiply/add returns zero while `fma` returns `-2^-54`.
   This reference is **not** a generated-Wasm execution test. Source inspection
   confirms the forbidden opcode sequence. The new version gate is satisfied;
   it does not resolve the numeric acceptance criterion. Reopen and require an
   exact implementation or explicit unsupported-operation diagnostic, together
   with rounding-sensitive target tests.

3. **P1 — IVIR-ISS-0003: HTTP Content-Length headers are truncated.**
   `intervir/middleware/compress.vri:434,451,453` passes lengths **81,55,32** for
   strings whose actual byte lengths are **84,60,37**. The fallback emits
   `Content-Len5` for a five-byte body. `compression_headers.vri` invokes the real
   application router, test client, and `compress_send_response`; all four
   optimization levels return **1**, with `CONTENT_LENGTH_HEADER_INVALID`.
   The HEAD body guard is present, but this independent wire-format defect still
   prevents closure. Full-body allocation at `:426–437` also does not establish
   the issue's incremental output/backpressure/cancellation requirement.

4. **P2 — VIR-ISS-0010: remaining Unicode engine work has no valid open owner.**
   RPT-0009 §9–10 delegates scalar token/NFA implementation to `STLB-ISS-0002`.
   That issue is CLOSED and explicitly excludes Unicode extensions beyond VPS
   2.1 from its initial scope. `vps_scalar.vri` directly exercises the current
   lexer `vps_tokenize("@cjk")`, producing `Unknown atom name after @`, exit **1**.
   Publishing a design specification can be a separate milestone, but it does
   not establish runtime support or close the deferred engine work. Create and
   reciprocally link a focused open follow-up, reconcile criterion changes, and
   avoid the aggregate claim that no work remains. RPT-0009's test-criteria
   reference to SPC-0027 §8 also does not resolve: that SPEC ends at §7.

## Independently executed checks

- Rebuilt native runner from `tools/vir-test/src/main.vri` using current compiler,
  `-O2`, into `/private/tmp/vir-review-20261104/vir-test`; ad-hoc signed.
- Existing 21-row contract matrix from November 3: inside sandbox, **20 PASS,
  1 FAIL** per level. The sole failure was TCP/UDP loopback denied by the
  environment. Retried the socket row outside sandbox: **1 PASS, 0 FAIL** at
  each level. Combined verified result: **84/84 PASS across O0–O3**, with the
  network execution context explicitly separated in `socket-native-O*.log`.
  Sandbox socket failure is not attributed to a library regression.
- Borrow subset selected by `^MEM-BOR` from the current memory manifest:
  **96 PASS, 0 FAIL, 0 BLOCKED** at each level, **384/384 PASS**. This is a subset
  of the full memory suite; it does not reproduce all 149 historical cases.
- Compiler source sync, version metadata, version-policy regression, paper
  registry check and VPS validation all PASS. VPS: **546 production, 3 example**
  papers. Registry naming: **62 documents PASS**. See `gates.log`.
- New password and HTTP probes: **4/4 reproductions each**, exit **1** at every
  level. These are failure-detecting probes, not passing acceptance tests.
- Unicode lexer probe: O0 only. FMA numeric reference: native C only.

## Reproduction

From `/Users/gengyang/Vir-3.0`, rebuild/sign the runner, then run one optimization
level at a time (repeat for `-O1`, `-O2`, `-O3`):

```sh
./bin/virc tools/vir-test/src/main.vri -O2 -o /private/tmp/vir-review-runner
codesign -s - -f /private/tmp/vir-review-runner
/private/tmp/vir-review-runner --manifest docs/evidence/acceptance-2026-11-03/contracts.tsv --fixtures tests/spec_gap_contract --virc /Users/gengyang/Vir-3.0/bin/virc --target macos-arm64 --opt-level -O0
```

Compile/run each probe directly; `compression_headers.vri` uses the external
checkout through this directory's registered `intervir` prefix:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/password_edges.vri -O0 -o /private/tmp/password_edges
codesign -s - -f /private/tmp/password_edges
/private/tmp/password_edges
./bin/virc docs/evidence/acceptance-2026-11-04/compression_headers.vri -O0 -o /private/tmp/compression_headers
codesign -s - -f /private/tmp/compression_headers
/private/tmp/compression_headers
./bin/virc docs/evidence/acceptance-2026-11-04/vps_scalar.vri -O0 -o /private/tmp/vps_scalar
codesign -s - -f /private/tmp/vps_scalar
/private/tmp/vps_scalar
clang -O0 -ffp-contract=off docs/evidence/acceptance-2026-11-04/fma_reference.c -o /private/tmp/fma_reference
/private/tmp/fma_reference
```

Borrow manifest selection and execution:

```sh
awk -F '\t' '$1 ~ /^MEM-BOR/ {print}' tests/memory_contract/manifest.tsv > /private/tmp/borrow-review.tsv
/private/tmp/vir-review-runner --manifest /private/tmp/borrow-review.tsv --fixtures tests/memory_contract --virc /Users/gengyang/Vir-3.0/bin/virc --target macos-arm64 --opt-level -O0
```

## Verification limits

VIRC-ISS-0028's version completion blocker is addressed in submitted records
(`2026.2.29`, followed by `2026.2.30`). No new Pass 8 correctness failure was
found in the executed subset. This recheck did **not** rerun its full performance
corpus, full memory suite, or three-stage compiler fixed point. RPT-0103's
`5a846e...` binary hash belongs to the older compiler and must remain historical
evidence; it is not the hash of the current executable.

The other issues in the 46-issue set, SQLite/index matrices, full Unicode shards,
Viron integration, remote Windows execution, and native x86/RISC-V/Wasm runtime
matrices are not independently certified by this recheck. Passing the paper
validator confirms governance structure, not every technical closure criterion.
