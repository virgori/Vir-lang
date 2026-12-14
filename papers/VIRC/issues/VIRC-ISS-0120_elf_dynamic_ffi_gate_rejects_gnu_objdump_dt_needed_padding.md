---
id: "VIRC-ISS-0120"
type: "ISSUE"
domain: "VIRC"
title: "ELF dynamic FFI gate rejects GNU objdump DT_NEEDED padding"
status: "CLOSED"
severity: "S3"
priority: "P2"
created: "2026-11-26"
updated: "2026-12-07"
owners: []
components:
  - "backend-verification"
related:
  issues: []
  plans:
    - "VIRC-PLN-0099"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0119"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "linux-arm64"
  - "ffi"
  - "test-oracle"
---

# VIRC-ISS-0120 — ELF dynamic FFI gate rejects GNU objdump DT_NEEDED padding

## 1. Summary

The maintained ELF dynamic FFI gate rejects valid GNU objdump output because
its DT_NEEDED predicate requires exactly two spaces between NEEDED and the
library name. Debian 13 GNU objdump aligns that column with additional spaces.

## 2. Context

The Linux ARM64 verification requested on 2026-11-26 used the unchanged
macOS compiler bin/virc 2026.2.38, SHA-256
cae529776d041a6ee2d4bc4950f25ae9033b8a2e00631509859ae65661141a35,
to cross-compile executables for native execution on SSH host quizzman
(Debian 13, aarch64). The isolated replay copied the maintained gate's ELF
assertions. All 32 stdlib runtime cases and both 56-case Viron integration
runs passed; the FFI replay stopped at its first structural check.

## 3. Expected Behavior

Accept the exact DT_NEEDED library field independently of the disassembler's
column padding, while rejecting missing libraries, wrong names, and suffix or
substring lookalikes. Preserve independent symbol, relocation, PLT/GOT,
runtime output, and negative loader assertions.

## 4. Actual Behavior

At tests/backend_convergence/test_elf_dynamic_ffi.sh:70 the predicate is:

```sh
grep -Fq "NEEDED  $library" "$elf.headers"
```

The real header contains `NEEDED               libc.so.6`. The predicate
returns 1 and prevents execution of the first FFI case despite valid dynamic
symbols and R_AARCH64_GLOB_DAT relocations for abs, getpid, and write.

## 5. Reproduction

From the repository root:

```sh
header=docs/evidence/acceptance-2026-11-26/linux-arm64-runtime/bin/ffi-bind_c-O0.elf.headers
grep -Fq 'NEEDED  libc.so.6' "$header"
```

Observed exit: 1. Compare the exact library field:

```sh
awk -v expected='libc.so.6' '$1 == "NEEDED" && $2 == expected && NF == 2 {found=1} END {exit !found}' "$header"
```

Observed exit: 0. Substituting libc.so.6.evil returns 1.

## 6. Evidence

- CONFIRMED: original replay exit 1; portable replay exit 0. The only predicate
  change in run-ffi-portable.sh compares the NEEDED field rather than padding.
- CONFIRMED: the portable replay executes 24/24 FFI cases at O0/O1/O2/O3 and
  passes static/pruning, missing-symbol/provider, and wrong-symbol mutation
  checks without LD_PRELOAD.
- Evidence root: docs/evidence/acceptance-2026-11-26/linux-arm64-runtime/.
- Raw results: ffi.exit, ffi-portable.exit, ffi-portable.log,
  needed-oracle-control.log, objdump-version.txt, and bin/ffi-bind_c-O0.elf.*.
- Comparison inputs: run-ffi.sh and run-ffi-portable.sh. These are verification
  replay harnesses; the maintained script has not been changed by this audit.

## 7. Scope

### Affected

- DT_NEEDED matching in the shell ELF FFI verification gate.
- The gate's Linux/GNU binutils host portability.

### Not affected / Unknown

- No compiler writer, ABI, loader, or library-resolution change is established
  or required by this reproduced defect.
- Native Linux compiler bootstrap and the complete Linux Group 3 suite were
  not exercised by the cross-compiled runtime replay.

## 8. Impact

Correct ELF programs produce a false failing verification gate on Linux.
This obscures whether a failure originates in code generation or test tooling.
Severity is S3 because the defect is confined to a test predicate with a
demonstrated field-based workaround. Priority P2 tracks a planned portability fix.

## 9. Preliminary Analysis

- CONFIRMED: literal column padding is the immediate cause of this false fail.
- OBSERVED: matching the exact second field accepts the GNU output and still
  rejects a wrong library name; all runtime assertions then pass.
- NOT_VERIFIED: a production fix, automated GNU/LLVM whitespace regression
  registration, and the owning registered test mode after such a fix.

## 10. Acceptance Criteria

- [x] Maintained gate accepts valid GNU and LLVM DT_NEEDED column formatting.
- [x] Negative controls reject missing and non-exact library names.
- [x] Symbol/relocation/PLT/GOT, runtime, and loader mutation assertions remain.
- [x] A regression is registered and passes through the owning run_tests.sh
  group or applicable mode; live Linux runtime evidence is retained.
- [x] An accepted verification report and clean VPS validation precede closure.

## 11. Related Papers

### Issues

None linked; this is an independent verification-tool defect.

### Plans

- `VIRC-PLN-0099`

### Reports

- `VIRC-RPT-0119`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0120). |
| 2026-11-26 | OPEN: reproduced GNU objdump padding false failure; retained original failed gate and successful exact-field workaround with native Linux ARM64 runtime evidence. |
| 2026-11-28 | CLOSED via `VIRC-PLN-0099` and `VIRC-RPT-0119`: exact-field `awk` DT_NEEDED matcher and registered `test_elf_dynamic_ffi_needed_oracle.sh` passed inside `test_backend_convergence_gates.sh`. |
| 2026-11-28 | Linked VIRC-PLN-0099 |
| 2026-11-28 | Linked VIRC-RPT-0119 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
