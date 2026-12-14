# AI/ML issue intake — 2026-11-17

Scope: VIRC-ISS-0108, STLB-ISS-0064 and STLB-ISS-0065. This intake opens work;
it does not implement or close any compiler/library defect.

## Snapshot

- HEAD: `1e3ffa9253050f5cee993573e78e7bd774c392d2`, with pre-existing local changes.
- Host/target: macOS ARM64; compiler CLI reports `2026.2.33`.
- Compiler SHA-256: `10f1a1a9c77100acceb77a20644a80a1d0b6bd1adeb7e3d7d4c0db6313f203b3`.
- `ai/train.vri` SHA-256: `1e4d3de55a685c7a38788c900347f0ec8e03c207ce0502b9d3664961a025abb2`.
- `ai/infer.vri` SHA-256: `5ba60361293328be1814953490c276fc0a8a540e07e723f3798e46086b5db2d1`.
- `ai/quantize.vri` SHA-256: `5d3b7620fc2433c2b9d2d8368b5c9267b360ec1e62724a9a9242a1f403b872be`.

## Reproduced library failures

```sh
./bin/virc stdlib/vir/ai/train.vri --check -q
./bin/virc stdlib/vir/ai/infer.vri --check -q
./bin/virc stdlib/vir/ai/quantize.vri --check -q
```

All three commands exit 1 with E2115: conflicting include/import dependency
on `stdlib::/alloc`. Raw outputs are `train-check.log`, `infer-check.log` and
`quantize-check.log`. Later errors are masked; no post-repair behavior is claimed.

## Native AI baseline

The preceding status investigation in this same chat rebuilt the runner:

```sh
./bin/virc tools/vir-test/src/main.vri --target macos-arm64 -O0 \
  -o /tmp/vir-ai-status-runner
/tmp/vir-ai-status-runner --manifest tests/spec_gap_contract/manifest.tsv \
  --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 \
  --filter AI --opt-level -O0 --require-metadata --verbose
/tmp/vir-ai-status-runner --manifest tests/spec_gap_contract/manifest.tsv \
  --fixtures tests/spec_gap_contract --virc ./bin/virc --target macos-arm64 \
  --filter AI --opt-level -O3 --require-metadata --verbose
```

Runner build and both suite commands exit 0. Each suite reports 43 PASS,
0 FAIL and 0 BLOCKED. Raw outputs copied from that investigation are
`vir-ai-status-O0.log` and `vir-ai-status-O3.log`. These cover native constructs
and tensor APIs; they do not certify the separate registered AI library modules.

## Source observations and limits

- `emit_aot_backward` in `compiler/src/lower/ast_to_mir/calls.vri` implements
  static dense f32 matmul reverse kernels and explicit capability checks.
- `stdlib/vir/ai/train.vri:226-252` does not call forward, loss or backward;
  its Tape parameter is unused. This is source evidence, not an executed
  optimizer/convergence failure.
- No implementation, language SPEC, compiler version or lifecycle closure was
  changed by this intake. Cross-target execution, GPU acceleration and general
  training convergence remain NOT_VERIFIED.
- Existing VIRC-ISS-0107 owns quantize allocation hardening; no duplicate is
  allocated. Optional INT4 acceleration is not established as a correctness bug.
