# Follow-up review of STLB-ISS-0060 compiler remediation

Date: 2026-11-17. Host: macOS ARM64.

The two P1 defects from `../tensor-0060-review/README.md` no longer reproduce
on the supplied rebuilt compiler. The original audit remains a historical
record of the earlier binary, not a statement about this repaired snapshot.

Compiler: `2026.2.33`; SHA-256:
`0c8623bfdcfc24723174753af4f6c70598b87602cfe78ae0d660a862264aadb9`.
The supplied hash matches the current binary. This review did not change
implementation files, specifications, or paper lifecycle states.

## Confirmed results

The runner was rebuilt from `tools/vir-test/src/main.vri`, using
`tools/vir-test/module.list`, to `/tmp/vir-tensor-followup-review/runner`.

- Original review manifest: 4/4 PASS at each O0, O1, O2, O3.
- AI manifest selection: 43/43 PASS at each O0, O1, O2, O3.
- Original stride probe: 1/1 PASS at each O0, O1, O2, O3.
- FFI manifest selection: 14/14 PASS at default, O1, O2, O3.
- FFI explicit O0: 13 PASS, 1 FAIL, 0 BLOCKED; `FFI-008` assembly oracle
  still fails. Both `FFI-013` and `FFI-014` pass at all four levels.
- `./run_tests.sh 15`: 21/21 PASS, exit 0. This verifies the permanent
  regression cases are reached through the owning repository group.
- `bash tests/test_registry_naming_gate.sh`: exit 0.
- `VIRC=./bin/virc bash tests/test_tensor_negative.sh`: 6 PASS, exit 0.
- Absolute-path `ffi_local_collision_e2e.vri --check` from `/private/tmp`:
  exit 0, confirming the real regression entry resolves outside repo CWD.
- `python3 tools/sync_virc.py --check`: identical generated source, exit 0.
- `./paper registry --check`: synchronized, exit 0.
- `./paper validate`: 608 production papers, 3 examples, exit 0.

`./run_tests.sh 3` was also started. Its module registry/dependency closure
and pass architecture/dependency hygiene checks passed. The broader group
then entered expensive ARM64 backend parity builds. It was intentionally
interrupted with exit 130 after the focused review had already established
the remaining import failures. The partial log is retained; group 3 as a
whole is NOT_VERIFIED and is not counted as a passing suite.

## Additional limitation: importing exported C functions

CONFIRMED on the repaired binary, at O0 and O3. These cases are outside the
two original collision repros. Their historical origin and whether the current
patch introduced them are NOT_VERIFIED.

1. `foreign.vri` exports `extern func exp` and `extern func sqrt`.
   `qualifiedForeign.vri` imports this provider as `mathematics`, then calls
   `mathematics.exp(1.0)` and `mathematics.sqrt(9.0)`.
   Compilation fails in semantic analysis with `E2002`.
2. `aliasedForeign.vri` selectively imports the same exports as `exponential`
   and `squareRoot`. Both local aliases fail with `E2002`.
3. `bindProvider.vri` declares and exports the same C functions with
   `@bind(c)`. `qualifiedBind.vri` passes semantic analysis but fails lowering:
   `virc: error: lowering unresolved UFCS free function target: followup.bound.exp`.
4. Direct declarations in `directExtern.vri` and `bindControl.vri` compile and
   execute successfully, printing the expected `2\n3`.

The focused `imported-ffi-manifest.tsv` therefore reports 2 PASS, 3 FAIL,
0 BLOCKED at O0 and O3; runner exit 1. Logs and providers are stored here.
The module/import and FFI forms are defined by `VIR-SPC-0006` sections 5.1,
5.3–5.4 and `VIR-SPC-0017` section 15.1.

The new exact FFI lookup correctly fixes the two original false-positive
collisions. However, the report's module-qualified extern canonicalization
claim is not sufficient evidence that importing genuine C declarations works
end to end. These cases require separate coverage and diagnosis; the failure
above does not establish which earlier compiler revision first broke them.

## Reproduction

Build the runner from the repository root:

```sh
./bin/virc tools/vir-test/src/main.vri --target macos-arm64 -O0 \
  -o /tmp/vir-tensor-followup-review-runner
```

Run the new cases with O0 and O3:

```sh
/tmp/vir-tensor-followup-review-runner \
  --manifest docs/evidence/acceptance-2026-11-17/tensor-0060-followup-review/imported-ffi-manifest.tsv \
  --fixtures docs/evidence/acceptance-2026-11-17/tensor-0060-followup-review \
  --virc ./bin/virc --target macos-arm64 \
  --opt-level -O0 --require-metadata --verbose
```

The copied fixtures have their own `module.list`. The failing import manifest
was rerun at O0 and O3 using these stored fixtures and reproduced the same
2 PASS / 3 FAIL results.

## Scope

The focused results establish the repaired collision behavior on macOS ARM64.
They do not establish full compiler conformance, Linux/Windows/Wasm runtime
behavior, or VirAI/Metal correctness. No claim of historical cause is made for
the additional import failures or `FFI-008`.
