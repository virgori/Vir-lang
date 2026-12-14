# Review of imported FFI remediation — 2026-11-18

Tracking added on 2026-11-18: `VIRC-ISS-0110` owns the three selective-import/
alias findings below. Their implementation owner is the compiler, separate
from `STLB-ISS-0060` tensor math work.

The three imported-FFI failures from the 2026-11-17 follow-up now pass. However,
three additional selective-import cases still fail on the same compiler.
One silently returns the wrong numerical result. The existing green suites
therefore do not establish complete imported-FFI conformance.

## Snapshot and method

- Target/host: macOS ARM64.
- Compiler CLI: `2026.2.34`.
- `bin/virc` SHA-256:
  `fc089af0c691ed2b3d30ff7c0aad537880ba5dc4f8a2234ec65bf7decebd03aa`.
  This matches the supplied remediation report.
- `compiler/src/main/import_expander.vri` SHA-256:
  `41a7c684afbd4b5a2dd28c9c68c0904eaa4d3dfd60b8ca15373defbdcafa3c0d`.
- Dirty working tree, HEAD `1e3ffa9253050f5cee993573e78e7bd774c392d2`.
- Native runner rebuilt from `tools/vir-test/src/main.vri` and its existing
  `tools/vir-test/module.list` to `/tmp/vir-ffi-review-20261118/runner`.
- No implementation, language specification, or paper lifecycle state was
  modified by this review. New files are review evidence only.

## Findings

### P1 — Selective import drops `@bind(c)` and emits an empty Vir function

CONFIRMED by execution and assembly at all O0–O3.

`bound.vri` exports `@bind(c) func exp(x: float) -> float`. `bindAlias.vri`
uses `import exp as exponential from review.bound` and prints
`exponential(1.0) as int`. Expected: `2`. Actual: `0`, executable exit 0.

`text_extract_func` in `compiler/src/main/import_expander.vri:491-496`
starts the extracted chunk at the `func` line, excluding the preceding
`@bind(c)`. The rename path at lines 830–875 then creates an ordinary Vir
function with the empty declaration body. `bindAlias.s` shows a local
`_exponential` returning zero and no call to C `_exp`.

The namespace control `bindNamespaceControl.vri` uses the identical provider
and returns the correct `2`. This is a selective-import failure, not an
unavailable C symbol or numerical library error. Preserve the binding identity
and foreign signature across extraction/aliasing rather than turning a foreign
declaration into an empty local body. The report's claim that `@bind(c)` exports
work with selective aliasing is contradicted by this case. Its historical
first occurrence was not established in this review.

### P2 — Extern alias wrapper introduces the original name into consumer scope

CONFIRMED at all O0–O3.

`shadow.vri` imports only `exp as exponential`, defines its own local
`func exp(x: float) -> float`, and calls both functions. Expected output:
`2\n1001`. Actual: compiler exit 1, `E2004` duplicate symbol.

The wrapper generator at `compiler/src/main/import_expander.vri:801-804`
copies the original bare `extern func exp` into the consumer, then defines
`exponential` forwarding to the bare `exp` at lines 819–823. The alias-only
source operation should introduce the chosen local binding, not occupy the
original source name as an additional consumer declaration. This conflicts
with `VIR-SPC-0006` section 5.1: an alias changes the local binding. Keep the
foreign target identity separate from consumer-visible names.

### P2 — Extern alias wrapper recognizes only comma-separated parameters

CONFIRMED at all O0–O3.

`foreign.vri` exports `extern func pow(base: float; exponent: float) -> float`.
`semicolon.vri` imports it as `power` and calls `power(2.0, 3.0)`. Expected:
`8`. Actual: compiler exit 1, `E3004`, with argument-count mismatch detail.

`text_build_extern_alias_wrapper` at
`compiler/src/main/import_expander.vri:714-728` splits argument names only
on ASCII 44 (comma). It preserves the two-parameter declaration but emits a
forwarding call with only the first argument. Canonical parameter lists also
support semicolon/newline separators (`VIR-SPC-0017` section 6.2 and the
declaration/function reference in `vir-clean-code`).

Both controls pass: `semicolonControl.vri` directly declares and calls the
same semicolon-separated extern; `commaControl.vri` imports a comma-separated
two-parameter declaration as an alias. Both print `8`. Use the language's
parameter grammar when generating the forwarding argument list.

## Independent verification

- New `alias-review-manifest.tsv`: 3 PASS, 3 FAIL, 0 BLOCKED at each O0,
  O1, O2, O3; exit 1. The three controls pass at every level.
- Previous `imported-ffi-manifest.tsv`: 5/5 PASS at O0–O3; exit 0.
- Previous `review-manifest.tsv`: 4/4 PASS at O0–O3; exit 0.
- Original stride probe: 1/1 PASS at O0–O3; exit 0.
- AI manifest selection: 43/43 PASS at O0–O3; exit 0.
- FFI manifest selection: 17/17 PASS at O1–O3; exit 0. O0: 16 PASS,
  1 FAIL (`FFI-008` native ABI assembly oracle), 0 BLOCKED; exit 1.
  `FFI-013` through `FFI-017` pass at every optimization level.
- `./run_tests.sh 15`: 24/24 PASS; exit 0, including the default FFI
  manifest selection (17/17).
- `bash tests/test_registry_naming_gate.sh`: PASS for 62 files; exit 0.
- `VIRC=./bin/virc bash tests/test_tensor_negative.sh`: 6/6 PASS; exit 0.
- `python3 tools/sync_virc.py --check`: generated bundle identical; exit 0.
- `./paper registry --check`: synchronized; exit 0.
- `./paper validate`: 609 production papers, 3 examples; exit 0.

The broad Group 3 claim (102/102) is recorded in `STLB-RPT-0053` but was
not independently rerun during this review. No independent Group 3 pass is
claimed here. Linux/Windows/Wasm execution, VirAI/Metal, and the full
repository suite were not exercised.

## Reproduce

Build the native runner from the repository root:

```sh
./bin/virc tools/vir-test/src/main.vri --target macos-arm64 -O0 \
  -o /tmp/vir-ffi-alias-review-runner
```

Run the six supplemental cases with each of `-O0`, `-O1`, `-O2`, `-O3`:

```sh
/tmp/vir-ffi-alias-review-runner \
  --manifest docs/evidence/acceptance-2026-11-18/ffi-alias-review/alias-review-manifest.tsv \
  --fixtures docs/evidence/acceptance-2026-11-18/ffi-alias-review \
  --virc ./bin/virc --target macos-arm64 \
  --opt-level -O0 --require-metadata --verbose
```

All probe files and their `module.list` are stored here. Original suite logs
reference the temporary runner path. Expected result on this snapshot:
3 PASS, 3 FAIL, runner exit 1.
