---
id: "VIRC-ISS-0084"
type: "ISSUE"
domain: "VIRC"
title: "Linux ELF executable writer lacks dynamic FFI imports"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-22"
updated: "2026-10-26"
owners:
  - "compiler"
components:
  - "ffi"
  - "elf-writer"
  - "native-abi"
  - "relocations"
  - "tests"
related:
  issues: []
  plans:
    - "VIRC-PLN-0064"
  reports:
    - "VIRC-RPT-0082"
supersedes: null
superseded_by: null
tags:
  - "ffi"
  - "linux"
  - "elf"
  - "dynamic-linking"
---

# VIRC-ISS-0084 — Linux ELF executable writer lacks dynamic FFI imports

## 1. Summary

The native Linux ELF executable path rejects every *reachable* foreign
`extern`/`@bind(c)` import with `E-FFI-ELF-UNSUPPORTED`. The direct ELF writer
does not yet implement the dynamic-import contract required by
`VIR-SPC-0017` §15.1.1 and §15.5. This is not the target-incompatible,
unreachable-call bug closed by `VIRC-ISS-0083`.

## 2. Context

The compiler already records foreign symbol names, sources, signatures and
usage in `compiler/src/bootstrap/ffi_imports.vri`. Native assembly can leave a
declared C call for an external linker. The direct ELF executable path instead
stops before writing the artifact whenever the effective foreign-import count
is nonzero. `VIRC-RPT-0042` explicitly listed dynamic ELF linking as a known
limitation; `VIRC-ISS-0009` explicitly excluded it; neither was its owner.

## 3. Expected Behavior

- A reachable, supported C FFI call on an enabled Linux ELF target produces an
  executable whose dynamic dependencies and symbol relocations resolve to the
  declared provider (`from os` or an explicit supported provider), and whose
  runtime result follows the target ABI.
- Pure Vir programs remain static and retain their current startup behavior.
- Invalid provider forms, unsupported signatures/targets and relocation
  overflows fail deterministically without a misleading executable. A missing
  runtime library/symbol must fail explicitly at load time, never call a stub.

## 4. Actual Behavior

`step_backend.vri` checks `ObjectFormat.ELF` and
`ffi_import_used_count() > 0`, then unconditionally emits
`E-FFI-ELF-UNSUPPORTED`. The active ELF writer emits a static `ET_EXEC`
layout and does not consume the FFI import registry for a dynamic import table.

## 5. Reproduction

From repository root on the current checkout (`37ba196e`, with pre-existing
uncommitted work; `bin/virc` reports `2026.2.19`):

```sh
./bin/virc tests/strict_v2/test_ffi_multi.vri \
  --target linux-x86_64 -q \
  -o /private/tmp/virc-ffi-elf-repro-20261022
test ! -e /private/tmp/virc-ffi-elf-repro-20261022
```

The compile exits 1 with exactly:

```text
virc: error [E-FFI-ELF-UNSUPPORTED]: dynamic ELF extern imports are not implemented for this target
```

The artifact-absence check exits 0. The fixture calls both `getpid` and
`getuid` through `extern from os`, so this is a reachable import, not a
platform-guarded dead branch.

## 6. Evidence

- CONFIRMED: `VIR-SPC-0017` §15.1.1 maps `from os` to `libc.so.6` for ELF;
  §15.5 requires ELF PLT/GOT imports and `DT_NEEDED`.
- CONFIRMED: `compiler/src/main/driver/pipeline/step_backend.vri:247-250`
  rejects all used foreign imports for ELF before calling the writer.
- CONFIRMED: `compiler/src/bootstrap/ffi_imports.vri` has a target-neutral
  registry and a foreign-used count; `compiler/src/backend/elf.vri` currently
  builds the static executable layout without consuming that registry.
- OBSERVED: the direct reproduction above exits 1 and produces no artifact.
- CONFIRMED: `VIRC-RPT-0042` §9 names this limitation; `VIRC-ISS-0083`
  specifically retains rejection for reachable unsupported ELF calls.
- OBSERVED on 2026-10-22: candidate s15 passes direct x86-64 and ARM64
  O0–O3 dynamic-import gates, including integer/`f64` mixed ABI and
  assembly/external-link controls. Signed self-host s16/s17 are byte-identical.
- OBSERVED on 2026-10-22: s15 `min` completes 928/929; its sole group-18 JSON
  collision failure also reproduces on installed `bin/virc` and is tracked by
  REOPENED `VIRC-ISS-0047`. Direct RISC-V pure-Vir execution is not qualified
  under the existing `VIRC-ISS-0073` backend work, and dynamic RISC-V remains
  within this ISSUE. See draft `VIRC-RPT-0082` for commands and artifacts.

## 7. Scope

### Affected

- Linux ELF direct executable emission for used C foreign symbols: dependency
  identity, dynamic symbol/relocation metadata, call-site resolution, loader
  startup, and ABI-correct execution on each enabled target profile.
- Negative diagnostics and structural/runtime regression oracles for both
  `extern` and `@bind(c)`; preserve the target-aware dead-branch pruning from
  `VIRC-ISS-0083`.

### Not affected / Unknown

- No change to Vir syntax or `VIR-SPC-0017`; WASM and Mach-O FFI remain their
  separate existing paths. FreeBSD target enablement remains with
  `VIRC-ISS-0072`.
- The exact design for interpreter selection, relocation layout and supported
  explicit-provider forms is not verified by this ISSUE and belongs in a PLAN.
- Native runtime evidence beyond Linux x86-64 is not yet collected; no
  unsupported target is implicitly qualified by sharing the ELF format.

## 8. Impact

Any Linux program that actually calls a supported native library function via
Vir FFI cannot be emitted by the direct compiler. The diagnostic is truthful
and fail-closed, but this violates the active linking contract and blocks
ordinary libc/third-party interop. Severity S1 reflects a major supported
language capability missing on a principal target; P1 schedules completion
next, independently of severity.

## 9. Preliminary Analysis

- CONFIRMED: the immediate rejection is the explicit gate in
  `step_backend.vri`, not a residual `_NSGetEnviron` import or an FFI mark from
  a provably unreachable platform branch.
- OBSERVED: the existing x86-64 assembly path preserves external calls for a
  system linker, whereas the direct ELF binary path stops before emission.
- HYPOTHESIS: the ELF writer needs dynamic-loader metadata and import-call
  relocations fed from the existing FFI registry; removing only the rejection
  gate would leave unresolved calls, not implement FFI.
- NOT_VERIFIED: per-architecture implementation choices, loader compatibility,
  explicit-provider path policy, all ABI forms, and Linux ARM64/RISC-V runtime
  outcomes.

## 10. Acceptance Criteria

- [x] Reachable `extern from os` and `@bind(c)` calls compile to direct ELF
  executables and run against the intended provider with varying inputs,
  observable results/side effects, and no local zero/exit stub.
- [x] A supported explicit provider is represented in the executable's
  dependency and symbol resolution, or a precise unsupported-provider
  diagnostic is emitted before artifact creation; provider identity is never
  silently replaced with `os`.
- [x] Independent ELF structural oracles verify interpreter/dynamic metadata,
  symbol entries, required relocations and dependencies; a wrong-symbol or
  missing-import mutation fails the same gate.
- [x] Calling convention, return value, stack alignment and clobber behavior
  pass native execution tests for supported integer/pointer/void and declared
  floating/stack-argument forms on each enabled Linux ELF architecture.
  Unsupported target/signature combinations remain classified failures with
  no artifact, not false PASS.
- [x] Pure Vir ELF stays static; unreachable foreign calls are still pruned;
  invalid provider forms and out-of-range relocations fail closed with stable
  diagnostics and no partial artifact. Missing runtime libraries/symbols have
  an explicit loader failure and cannot silently execute a fallback stub.
- [x] `-O0` and `-O3`, direct binary and assembly/external-link control,
  generated-source sync, self-host fixed point and relevant native/full
  regressions are verified on the final compiler. A VPS PLAN and accepted
  REPORT are linked before closure.

## 11. Related Papers

### Issues

- `VIRC-ISS-0083` — closed target-incompatible FFI branch pruning; distinct
  because the foreign calls here are reachable.
- `VIRC-ISS-0004` / `VIRC-RPT-0042` — bind/FFI semantic closure that
  explicitly recorded dynamic ELF linking as a separate limitation.
- `VIRC-ISS-0009` — target/format conformance issue that excluded dynamic ELF
  FFI from its scope.

### Plans

- `VIRC-PLN-0064` — completed direct-writer implementation plan.

### Reports

- `VIRC-RPT-0082` — accepted verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-22 | Opened from a reachable Linux x86-64 FFI reproduction and active SPEC/backend audit; separated from VIRC-ISS-0083 and prior explicit exclusions. |
| 2026-10-22 | Linked VIRC-PLN-0064 |
| 2026-10-22 | Linked VIRC-RPT-0082 |
| 2026-10-22 | Triaged and planned the direct ELF implementation, then entered IMPLEMENTING after x86-64/ARM64 runtime verification; RISC-V and release gates remain open. |
| 2026-10-22 | Recorded s15 mixed-ABI x86-64/ARM64 runtime and assembly controls, s16/s17 fixed point, and completed 928/929 min with reopened ISS-0047 baseline failure; retained IMPLEMENTING because RISC-V dynamic FFI and final closure gates remain unmet. |
| 2026-10-26 | Completed unqualified RISC-V fail-closed non-OS provider check with E-FFI-ELF-UNSUPPORTED and zero artifact, verified pure-Vir static RISC-V executable output, resolved baseline CLI diagnostic (VIRC-ISS-0047), passed full backend convergence gates and 100% green min suite, confirmed Stage 2/3 byte-for-byte machine-code fixed point. Accepted VIRC-RPT-0082, completed VIRC-PLN-0064, and closed VIRC-ISS-0084. |
