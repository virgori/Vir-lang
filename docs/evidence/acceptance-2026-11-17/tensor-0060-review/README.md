# Independent review of STLB-ISS-0060 remediation — 2026-11-17

Conclusion: the reported tensor acceptance suite results are reproducible, but
the compiler symbol/FFI repair still has two confirmed correctness defects.
Do not treat the existing 43/43 AI result as complete compiler regression
coverage. No implementation or paper lifecycle state was changed by this review.

## Snapshot

- Host/target: macOS ARM64; compiler reports `2026.2.32`.
- Working tree has pre-existing changes; HEAD is
  `1e3ffa9253050f5cee993573e78e7bd774c392d2`.
- SHA-256 `bin/virc`:
  `f715e9f17b42d75c64876df2a432ac98dce7d7cca3d07c2b832abf2968545590`.
- SHA-256 `stdlib/vir/math/tensor.vri`:
  `99ecdd2c13eb3c03af243a13dfc346d4d9e1c045a09ca17c2d423088cf2135db`.
- SHA-256 accuracy fixture:
  `1fb6710e53a5b4f99897422b0f3dbf32a147ea2ad13ba384051b1d49fada6aa0`.
- Runner rebuilt from `tools/vir-test/src/main.vri` with its project registry:
  `./bin/virc tools/vir-test/src/main.vri --target macos-arm64 -O0 -o /tmp/vir-tensor-review-runner`.
  The compiler emitted an already signed executable.

## Findings

### P1 — FFI lookup takes precedence over the current module's own function

CONFIRMED at `compiler/src/lower/ast_to_mir/layout/field_layout.vri:487-494`.
The added `ffi_import_find` early return runs before lookup of the current
module's qualified function. With `math.basic` present elsewhere in the
translation unit, `review.math.evaluate()` calls C `exp` instead of its own
`review.math.exp`.

`customMath.vri` defines `exp(x: float) -> float` as `x + 1000.0` and
`evaluate()` as `exp(1.0)`. `collisionProbe.vri` expects
`1001\n1001\n2`, but prints `1\n1001\n4613303445314885481` at O0 and O3.
The control without `math.basic` prints the expected `1001\n1001`.

Assembly for `review.math.evaluate` contains `mov x0, x20; bl _exp;
fmov x0, d0`: the selected symbol is foreign, while the argument was staged
using the internal Vir integer-register representation. This is silent
miscompilation; the executable exits 0.

The function in the current module must be resolved before foreign fallback;
the selected callee identity and ABI must remain consistent through lowering.

### P1 — Qualified Vir free functions are still classified as foreign calls

CONFIRMED at `compiler/src/bootstrap/ffi_imports.vri:160-178` and
`compiler/src/lower/lir_to_mc/arm64.vri:1182-1216`.
Rejecting uppercase qualifiers prevents the specific `Tensor.exp` collision,
but a legitimate lowercase module qualifier such as `review.integer.exp`
still suffix-matches C `exp`.

`integerMath.vri` defines `exp(value: int) -> int` as `value + 7`.
`qualifiedProbe.vri` expects `1\n12`, but prints
`4607182418800017408\n4607182418800017408` at both O0 and O3.
Assembly calls `_review.integer.exp` and immediately emits `fmov x0, d0`,
discarding the correct integer return in X0 because the backend applies the
unrelated C `exp(double) -> double` ABI. The first line also demonstrates
inconsistent typing of the unqualified foreign call when a same-suffix Vir
function exists.

Foreign classification must use the resolved target rather than qualifier
capitalization or a suffix alone. Skipping FFI lookup in AST-to-MIR when an
AST exists does not protect a backend that repeats that lookup independently.

## Reproduced verification

- AI manifest: 43 PASS, 0 FAIL, 0 BLOCKED at each O0, O1, O2, O3; exit 0.
- Original stride probe: 1 PASS, 0 FAIL, 0 BLOCKED at each O0, O1, O2, O3;
  exit 0.
- Review manifest: 2 PASS, 2 FAIL, 0 BLOCKED at both O0 and O3; exit 1.
  The two passing rows are the no-FFI control and Tensor method chaining.
- FFI suite default: 12 PASS, 0 FAIL, 0 BLOCKED; exit 0.
- FFI suite explicit O0: 11 PASS, 1 FAIL, 0 BLOCKED; exit 1, `FFI-008`
  assembly oracle failure. This review did not establish its historical origin.
- `bash tests/test_registry_naming_gate.sh`: exit 0.
- `VIRC=./bin/virc bash tests/test_tensor_negative.sh`: 6 PASS; exit 0.
- `python3 tools/sync_virc.py --check`: exit 0; generated bundle identical.
  This is the repository generator check, not a Python test harness.
- `./paper registry --check`: exit 0; synchronized.
- `./paper validate`: exit 0; 602 production and 3 example papers.

Raw runner logs and standalone repro sources are stored beside this file.
The review manifest was rerun using these stored sources and their
self-contained `module.list`; both runs reproduced the same failures.

## Reproduce the remaining defects

From the repository root, rebuild the runner as above, then run each command
with `-O0` and `-O3`:

```sh
/tmp/vir-tensor-review-runner \
  --manifest docs/evidence/acceptance-2026-11-17/tensor-0060-review/review-manifest.tsv \
  --fixtures docs/evidence/acceptance-2026-11-17/tensor-0060-review \
  --virc ./bin/virc --target macos-arm64 \
  --opt-level -O0 --require-metadata --verbose
```

Expected review outcome on this snapshot: 2 PASS, 2 FAIL, runner exit 1.

## Limits

Linux, Windows, Wasm, VirAI/Metal, the full repository suite, and historical
before/after behavior of these compiler defects were NOT_VERIFIED. Passing VPS
validation establishes structural consistency, not correctness of every claim
in the accepted report. Reassess the compiler repair and its regression coverage
before certifying it complete.
