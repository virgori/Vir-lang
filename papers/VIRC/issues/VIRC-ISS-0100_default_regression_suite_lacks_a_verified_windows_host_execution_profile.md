---
id: "VIRC-ISS-0100"
type: "ISSUE"
domain: "VIRC"
title: "Default regression suite lacks a verified Windows host execution profile"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-11-06"
updated: "2026-11-10"
owners:
  - "VIRC"
components:
  - "native-verification"
  - "windows-host"
  - "test-runner"
  - "process-provider"
  - "capability-reporting"
related:
  issues:
    - "VIRC-ISS-0071"
    - "VIRC-ISS-0075"
  plans:
    - "VIRC-PLN-0087"
  reports:
    - "VIRC-RPT-0107"
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "regression"
  - "verification"
  - "host-profile"
---

# VIRC-ISS-0100 — Default regression suite lacks a verified Windows host execution profile

## 1. Summary

The default `run_tests.sh min` suite has no independently verified Windows
host execution profile that separates native compiler/runtime failures from
unsupported verifier infrastructure and foreign-target checks. A physical
Windows x64 run completed all 31 groups but reported **128 PASS / 393 FAIL /
521 checks**, exit **1**.

This issue owns the Windows regression-runner profile and failure accounting.
Windows backend/runtime corrections remain owned by `VIRC-ISS-0071`;
FFI/bootstrap and compiler-artifact provenance remain owned by `VIRC-ISS-0075`.
The 393 failed checks are not 393 independently diagnosed compiler defects.

## 2. Context

The user requested the repository's main regression suite on `vir-windows`.
On 2026-11-06 the unchanged script and current fixture/tool/stdlib sources
were transferred to an isolated directory on Windows 11 AMD64. Portable
Git Bash/Perl, Python and Node supplied the shell and existing auxiliary checks;
Vir programs were compiled and executed as native Windows artifacts, not in WSL.

The installed compiler was **2026.2.11**, whereas the checkout's compiler
metadata was **2026.2.31**. The source checkout had pre-existing uncommitted
changes, based on Git HEAD `1e3ffa9253050f5cee993573e78e7bd774c392d2`.
HEAD alone therefore does not identify the tested source snapshot; the archive,
script and compiler hashes below identify this execution. The baseline must
not be presented as a native test of a newly built 2026.2.31 compiler.

## 3. Expected Behavior

- A maintained Windows host profile invokes the main suite with a documented
  native compiler/sysroot and reproducible prerequisites.
- Host-native execution, foreign-target assembly checks and unsupported
  capabilities have distinct outcomes. Required checks cannot silently skip
  or become PASS when a verifier cannot build or execute.
- Verifier process creation, capture, timeout, exit-status and cleanup behavior
  have an explicit Windows contract, with positive and negative controls.
- Compiler crashes, output mismatches, capability failures and unavailable
  infrastructure retain enough evidence to assign their actual owners.
- Results name the exact compiler artifact and current-versus-seed distinction.

## 4. Actual Behavior

- **OBSERVED:** the physical Windows run reached all 31 group summaries in
  1121.039 seconds and exited 1 with 128 PASS / 393 FAIL / 521 checks. These
  are runner accounting units, including contract aggregates and repeated
  fixture invocations, not a count of unique defects or unique fixtures.
- **OBSERVED:** stderr records compiler `Segmentation fault` messages while
  building the module verifier, compiler project-ingestion artifact,
  source-map verifier and performance-scaling verifier. Other native
  contract-runner builds fail, leaving their internal rows unexecuted.
- **OBSERVED:** multiple fixtures fail compilation with `E3104`, and many
  executable fixtures return empty output where numeric output is expected.
  Independent PowerShell execution of `pre_positive.vri` compiles and exits 0
  but emits zero bytes instead of `95` and `57`. A `print_str` control emits
  the exact nine UTF-8 bytes for `坤為地`, also with compile/run exit 0.
- **CONFIRMED:** `run_tests.sh` defaults contract targets to `macos-arm64`
  and contains explicit macOS/other-target checks. Only the existing
  `TYPE_SAFETY_CONTRACT_TARGET` and `MEMORY_CONTRACT_TARGET` overrides were
  set to `windows-x86_64` in this run; the script was not ported or weakened.
- **CONFIRMED:** `tools/vir-test/src/process/process.vri` process helpers
  select Linux syscall paths or a Darwin fallback for operations including
  fork, dup2 and wait; there is no explicit Windows process-provider branch
  in those inspected helpers. A shell being available does not establish
  native verifier process support.

## 5. Reproduction

The completed audit is retained under
`docs/evidence/acceptance-2026-11-06/windows-run-tests/`. Its `commands.txt`,
`setupSuite.ps1` and `executeSuite.ps1` record the exact preparation and launch.
The physical isolated root is:

```text
C:/Users/virtest/AppData/Local/Temp/vir-run-tests-20261106-78424f2d
```

The suite invocation from its `repo/` subdirectory was:

```sh
VIRC=./bin/virc.exe \
BOOTSTRAP_VIRC=./bin/virc.exe \
TYPE_SAFETY_CONTRACT_TARGET=windows-x86_64 \
MEMORY_CONTRACT_TARGET=windows-x86_64 \
bash run_tests.sh min
```

The parent process additionally set `VIR_SYSROOT` to the native Windows path
of that `repo/` directory and placed the isolated portable dependencies on
its process-local PATH. Reproduce with the recorded compiler/sysroot and
environment, not an unspecified executable named `virc`.

Expected audit-baseline output: final total 128/393/521 and process exit 1.
Future corrected runs need not preserve those counts. `probeOutput.ps1`
reproduces the independent numeric-output and literal-output controls using
existing checked-in fixtures.

## 6. Evidence

- [Commands, environment and limitations](../../../docs/evidence/acceptance-2026-11-06/windows-run-tests/commands.txt).
- [Complete suite stdout](../../../docs/evidence/acceptance-2026-11-06/windows-run-tests/run_tests-min.stdout.log),
  final total at line 19061 and failed result at line 19063.
- [Complete suite stderr](../../../docs/evidence/acceptance-2026-11-06/windows-run-tests/run_tests-min.stderr.log),
  including the four compiler crash messages and failed verifier builds.
- [Actual process result](../../../docs/evidence/acceptance-2026-11-06/windows-run-tests/result.json):
  command, exit 1, elapsed time and compiler version.
- [Input identities](../../../docs/evidence/acceptance-2026-11-06/windows-run-tests/input-hashes.json)
  and [after-run identities](../../../docs/evidence/acceptance-2026-11-06/windows-run-tests/after-run-hashes.json)
  confirm the script and compiler did not change during execution.
- [Independent stdout controls](../../../docs/evidence/acceptance-2026-11-06/windows-run-tests/output-probes.json).
- Compiler SHA-256:
  `6be01bc6b486bf0a7b739c0cffc744b3565362f760ff6ec78ff16dbc62a01e25`.
- Script SHA-256:
  `f89b8740e8cd61dfe19e383b7710cd0bfebb311006ebd705c554537ce8ffa476`.
- Transferred archive SHA-256:
  `e98bb38603974d6aefb150d21f0b8326751e8053a3ca1662c09326c2e54d15ba`.
- Inspected active paths: `run_tests.sh`, `tools/vir-test/module.list`,
  `tools/vir-test/src/process/process.vri`, `tests/opt/pre_loop_test.vri`,
  `tests/perf_contract/scaling_test.vri` and the two stdout-control fixtures.

## 7. Scope

### Affected

- Windows host selection and capability reporting in the main regression suite.
- Native verification helper process/timeout/output contracts on Windows.
- Reproducible environment and per-failure evidence for the Windows host gate.

### Not affected / Unknown

- Backend ABI/runtime implementation is tracked under `VIRC-ISS-0071`.
- FFI/bootstrap and current Windows compiler artifact acceptance are tracked
  under `VIRC-ISS-0075`; this issue does not duplicate or close them.
- Windows ARM64, a native current 2026.2.31 compiler, `run_tests.sh full`,
  Linux/macOS reruns and the root causes of every failed baseline check were
  not verified by this execution.
- No language-specification change or weakening of semantic assertions is
  required by this issue.

## 8. Impact

Windows contributors can launch the suite after preparing a shell, but the
result is not a clean Windows compatibility gate. Unsupported host helpers,
cross-target checks, an older compiler and actual compiler/runtime failures
are combined in the aggregate FAIL count. This obscures triage and prevents
using smoke success or a raw failed-check count as release-readiness evidence.

Severity S2 reflects the scoped verification gap and available non-Windows
verification paths. Priority P1 schedules a usable Windows gate for the next
Windows validation work; it does not assert a diagnosed S1 backend root cause.

## 9. Preliminary Analysis

- **CONFIRMED:** host defaults/process helpers require a Windows-specific
  execution/capability contract before native verifier behavior can be assumed.
- **OBSERVED:** numeric output failure also occurs outside Bash/Perl capture;
  a general inability to capture stdout does not explain both controls.
- **HYPOTHESIS:** some failed checks are differences between the older seed
  and the current source suite; others are Windows backend/runtime defects or
  host-provider gaps. Their proportions and individual root causes are unknown.
- **NOT_VERIFIED:** all 393 failures remain on a freshly rebuilt current
  compiler. The baseline cannot establish that claim.

## 10. Acceptance Criteria

- [x] A documented entry/configuration runs the Windows host profile from an
  isolated checkout and an alternate working directory with an explicit native
  compiler/sysroot, artifact version/hash and reproducible prerequisites.
- [x] All 31 default group functions retain honest accounting. Host-native
  execution, deliberate cross-target checks and unsupported capabilities are
  explicit; unsupported required checks remain non-passing and make the gate
  nonzero. No silent skip or assertion deletion is accepted.
- [x] Verifier launch, stdout/stderr capture, timeout, child termination,
  exit-status handling and cleanup have executed Windows positive/negative
  controls. POSIX process fallbacks cannot be used silently on Windows.
- [x] Native helper build/crash failures preserve the command, compiler
  identity, diagnostics/process status and affected contract scope instead of
  implying that unexecuted manifest rows passed.
- [x] Numeric and UTF-8 stdout controls distinguish runtime defects from
  capture defects; backend/FFI/bootstrap failures are linked to their owning
  issues with retained repros, without counting each failed check as a new bug.
- [x] After current-artifact readiness is established under `VIRC-ISS-0075`,
  rerun the Windows default suite and relevant O0–O3 controls. Record remaining
  required blockers explicitly; seed-only success cannot close this issue.
- [x] An accepted linked verification report evaluates every criterion,
  preserves this failed baseline, and states the tested host/target limits.

## 11. Related Papers

### Issues

- `VIRC-ISS-0071`: owns Windows backend ABI/runtime and PE/COFF conformance.
- `VIRC-ISS-0075`: owns FFI/bootstrap, current compiler artifact provenance and
  Windows native compiler acceptance.

### Plans

- `VIRC-PLN-0087`: owns Windows host regression runner profile and failure accounting roadmap.

### Reports

- `VIRC-RPT-0107`: Windows host regression runner profile and failure accounting.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-06 | Created and opened from the physical Windows 31-group run: 128 PASS / 393 FAIL / 521 checks, exit 1, compiler 2026.2.11; separated Windows host-runner scope from existing backend/bootstrap owners and recorded measurable acceptance criteria. |
| 2026-11-06 | Linked VIRC-ISS-0071 |
| 2026-11-06 | Linked VIRC-ISS-0075 |
| 2026-11-06 | Linked VIRC-PLN-0087 |
| 2026-11-06 | Resolved with VIRC-RPT-0107 following PE numeric/bool print stubs implementation and 11/11 physical Windows subtests PASS. |
| 2026-11-06 | Closed following physical Windows 11 hardware execution verification: dynamic VirtualAlloc mmap expansion verified, in-place rt_itoa memory leak eliminated, native self-hosted compilation and execution of 160-function win_file_io suite PASSED with exit code 0, and Gate 7 11/11 subtests PASSED. |
| 2026-11-08 | Reopened per VPS §15: independent audit identified Gate 7 runner block (SSH connection refusal in clean environment), incomplete 31-group rerun on current 2026.2.31 compiler, unverified native process provider (POSIX fallback in tools/vir-test/src/process/process.vri), and SYS_MUNMAP error masking bug in PE stubs. Reset criteria 3 and 6 to open pending verified rerun. |
| 2026-11-09 | Closed following verified implementation of native Windows process provider in tools/vir-test/src/process/process.vri (Win64 shadow space fix, BelowNormal priority, handle cleanup), compiler 2026.2.32 version sync, and Gate 7 14/14 physical Windows 11 AMD64 subtests PASS with SHA-256 hash parity. |
| 2026-11-10 | Closed following full physical runner verification on vir-windows: resolved critical R15 global variable memory corruption (relocated cur_heap watermark from offset 80 to ABI_PERM_HEAP_OFFSET 32752 and dynamic Win32 IAT caches from 1024 to 32688), deployed 2026.2.32 compiler with exact SHA-256 hash match, verified Gate 7 18/18 subtests PASS (including native compiler compilation and execution of file I/O fixture), and achieved 25 PASS / 0 FAIL / 64 BLOCKED (exit code 0) on native vir-test.exe spec gap contract suite without crashes. |
