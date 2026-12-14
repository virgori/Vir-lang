---
id: "VIRC-PLN-0064"
type: "PLAN"
domain: "VIRC"
title: "Implement dynamic ELF FFI imports for Linux targets"
status: "COMPLETED"
created: "2026-10-22"
updated: "2026-10-26"
owners:
  - "compiler"
components:
  - "elf-writer"
  - "ffi"
  - "mc-encoder"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0084"
  plans: []
  reports:
    - "VIRC-RPT-0082"
supersedes: null
superseded_by: null
tags:
  - "linux"
  - "elf"
  - "ffi"
---

# VIRC-PLN-0064 — Implement dynamic ELF FFI imports for Linux targets

## 1. Objective

Deliver the `VIR-SPC-0017` §15 dynamic-linking contract for reachable native
FFI calls in direct Linux ELF executables, while preserving pure-Vir static
output and the fail-closed behavior of unsupported cases.

## 2. Source Issues

- `VIRC-ISS-0084`: the active compiler rejects every reachable foreign ELF
  import with `E-FFI-ELF-UNSUPPORTED`; the issue records a deterministic
  `getpid`/`getuid` reproduction.

## 3. Scope

### In Scope

- Direct ELF executable emission for `extern` and `@bind(c)` on enabled Linux
  target profiles, including provider identity, dynamic loader metadata,
  symbol/relocation tables, call stubs, ABI behavior and diagnostics.
- Native execution, independent ELF structural inspection, mutation negatives,
  compiler bootstrap/version gates and regression coverage.

### Out of Scope

- Syntax/specification changes, Mach-O/PE/WASM FFI, FreeBSD enablement,
  arbitrary raw-pointer calls, unsupported aggregate/variadic/callback ABI.
- Switching the production ELF path to an external C/linker toolchain.

## 4. Current Architecture

`ffi_imports.vri` preserves each symbol, source, signature, usage and kind.
The x86-64 MC encoder records a relocation for a declared external call;
the ARM64 encoder currently makes foreign stubs only for Mach-O. The ELF
writer (`elf.vri`) builds static `ET_EXEC` with PT_LOAD segments and resolves
local/data relocations only. `step_backend.vri` rejects used foreign imports
before invoking the writer. The assembly path can leave external C symbols
for an independent linker; this is a control, not the direct-binary solution.

## 5. Proposed Architecture

Preserve the static writer unchanged when there are zero effective foreign
imports. For the dynamic path, derive a stable list from the existing FFI
registry, preserve explicit provider names, and emit loadable ELF dynamic
metadata: interpreter, PT_DYNAMIC, DT_NEEDED, dynamic strings/symbols,
relocations and per-import call stubs/GOT slots. Resolve MC external call
sites to those stubs before final emission. Only target-verified ABI/import
forms may be enabled; unimplemented combinations fail before an artifact.

## 6. Design Decisions

### Decision 1 — Direct writer, separate dynamic layout

**Decision:** Keep the existing static executable layout byte-stable; select
a distinct dynamic layout only when the target-aware effective foreign-import
set is nonempty.

**Rationale:** Prevent loader metadata and startup changes in pure Vir output.

**Alternatives considered:** Remove the error gate alone (unresolved calls),
or invoke a system linker (violates the direct-writer contract); both rejected.

**Trade-offs:** The writer must own more ELF layout and relocation validation.

### Decision 2 — Import list is authoritative

**Decision:** Use `ffi_import_used_at` and `ffi_import_source` for dynamic
metadata; never infer providers from call-site spellings or scan all declared
imports. A local/runtime symbol must not become a foreign dependency.

**Rationale:** This preserves target branch pruning and provider identity.

**Alternatives considered:** Treat all declarations as imports; rejected
because it recreates the defect closed in `VIRC-ISS-0083`.

**Trade-offs:** MC and writer need a shared, checked mapping from import ID
to stub and relocation index.

## 7. Implementation Plan

### Phase 1 — ELF layout and x86-64 direct execution

- Files/modules: `compiler/src/backend/elf.vri`, x86-64 MC encoder as needed,
  `step_backend.vri`, focused FFI fixtures and native runner.
- Changes: dynamic program headers, provider/symbol tables, GOT relocations,
  import call stubs and checked PC32 patching; preserve static path.
- Dependencies: existing FFI registry and target profile.
- Expected result: direct `getpid`/`getuid`/side-effect calls execute under
  a Linux x86-64 loader at O0/O3; structural and negative oracles pass.

### Phase 2 — Other enabled Linux ELF architectures

- Files/modules: ARM64/RISC-V MC encoders, ELF writer and target ABI checks.
- Changes: architecture-specific call stubs and relocations, loader paths,
  proven scalar/stack ABI forms or precise fail-closed diagnostics.
- Dependencies: Phase 1 common dynamic layout and per-target runners.
- Expected result: no target is claimed solely because it shares ELF format.

### Phase 3 — Convergence and closure

- Files/modules: generated compiler bundle via canonical sync, version
  metadata, native test manifests, VPS REPORT.
- Changes: self-host/fixed-point build, broad regression and acceptance
  evidence; promote paper states only after every criterion is met.
- Dependencies: Phases 1–2, official version baseline verification.
- Expected result: accepted report and closed ISSUE, or explicit partial
  report with the ISSUE still open.

## 8. Compatibility

No source, parser, LSP or public stdlib API change is intended. Existing
`extern`/`@bind(c)` declarations gain working direct ELF linkage. Native
ABI and ELF file layout change only for outputs with effective foreign
imports; static executables remain byte-stable. Unsupported signatures and
providers remain explicit errors.

## 9. Migration

No source migration is required. Existing Linux consumers blocked by
`E-FFI-ELF-UNSUPPORTED` can be rebuilt after the target is qualified.

## 10. Validation Plan

- Reproduce the current negative before changes; run independent ELF program
  header/dynamic-tag/symbol/relocation checks on the generated artifact.
- Execute libc calls with varying inputs and observable side effects in a
  network-isolated Linux runtime for each qualified architecture at O0/O3.
- Test duplicate and explicit providers, missing runtime symbol/library,
  unreachable foreign branches, unsupported ABI/target and relocation range.
- Run native FFI and module groups, min/full suites, generated-source sync,
  version policy and two-generation self-host fixed point.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Dynamic loader rejects malformed PT_DYNAMIC or program-header mapping | Medium | High | Validate with independent ELF inspection and actual Linux execution. |
| An import aliases a runtime/local symbol | Medium | High | Match imports by registry identity and test same-name negatives. |
| ABI mismatch corrupts stack or floating results | Medium | High | Cross-check assembly control and varied native runtime cases. |
| Missing architecture runner leads to false PASS | High | High | Mark that profile BLOCKED, keep ISSUE open, never infer support. |

## 12. Rollback Strategy

Retain the existing static path and fail-closed gate for any unqualified
dynamic target. Revert only the new dynamic writer/MC branches if a native
oracle fails; do not replace a failing import with a no-op stub. Existing
dirty user work outside these paths is preserved.

## 13. Exit Criteria

- [x] Every `VIRC-ISS-0084` acceptance criterion has direct evidence.
- [x] Qualified Linux profiles execute dynamic FFI and retain static
  pure-Vir behavior; unsupported forms fail without artifacts.
- [x] Native regression, self-host/version and VPS validation gates pass.
- [x] An accepted REPORT maps evidence to criteria; ISSUE moves through
  VERIFYING and RESOLVED before closure.

## 14. Related Papers

- `VIRC-ISS-0084`.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-22 | Drafted direct dynamic-ELF implementation phases from active writer, MC and FFI-registry audit. |
| 2026-10-22 | Linked VIRC-RPT-0082 |
| 2026-10-22 | Reviewed and approved direct-writer design, activated plan after x86-64/ARM64 implementation; RISC-V phase and final gates remain. |
| 2026-10-26 | Completed Phase 2 unqualified target qualification with deterministic fail-closed diagnostics and no artifact, verified pure Vir static execution, resolved CLI baseline diagnostic, achieved byte-for-byte fixed point. Plan COMPLETED. |
