---
id: "VIRC-ISS-0076"
type: "ISSUE"
domain: "VIRC"
title: "PE/COFF backend is a monolithic god file with coupled format runtime and architecture responsibilities"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-15"
updated: "2026-10-16"
owners:
  - "VIRC"
components:
  - "pe-coff"
  - "object-writer"
  - "windows-runtime"
  - "windows-abi"
  - "x86-64-codegen"
  - "arm64-codegen"
  - "compiler-architecture"
related:
  issues:
    - "VIRC-ISS-0009"
    - "VIRC-ISS-0071"
    - "VIRC-ISS-0073"
    - "VIRC-ISS-0075"
  plans:
    - "VIRC-PLN-0058"
  reports:
    - "VIRC-RPT-0075"
supersedes: null
superseded_by: null
tags:
  - "modularization"
  - "god-file"
  - "pe-coff"
  - "windows"
  - "runtime-stubs"
  - "unwind"
---

# VIRC-ISS-0076 — PE/COFF backend is a monolithic god file with coupled format runtime and architecture responsibilities

## 1. Summary

`compiler/src/backend/pe.vri` is a 2,389-line monolithic module that owns PE/COFF
container serialization, imports and IAT layout, relocation emission, x86-64
and ARM64 unwind metadata, function discovery, Windows process startup, syscall
adaptation, runtime allocation, argument and output helpers, architecture-
specific import thunks, and the `__vir_pow` implementation.

The largest routine, `pe_append_thunks()`, spans 1,226 lines and emits both
x86-64 and ARM64 machine code through hand-maintained byte and word literals.
Changes to one runtime helper therefore share offsets, padding, branch fixups,
and section-layout assumptions with unrelated helpers and with both target
architectures. The file has become a god module whose coupling increases the
risk of silent ABI and control-flow defects and makes focused verification or
ownership review difficult.

This issue owns decomposition of that module into explicit PE format, Windows
runtime, unwind, relocation, and per-architecture stub boundaries while
preserving observable binary behavior. It does not by itself approve a final
module graph or authorize a behavior-changing rewrite; those decisions belong
in a linked PLAN.

## 2. Context

The PE backend expanded during the Windows x86-64 and ARM64 conformance work
tracked by `VIRC-ISS-0071` and the native compiler bootstrap work tracked by
`VIRC-ISS-0075`. The active source now emits four PE sections, ten Kernel32
imports, exception metadata, startup code, runtime-provider bridges, and
compiler runtime helpers from one module.

The earlier architecture split under `VIRC-ISS-0009` established distinct
target and object-format ownership, but it did not prevent the PE object writer
from accumulating architecture-specific runtime code. `VIRC-ISS-0073` further
requires object writers to consume verified machine code and relocations rather
than becoming an additional instruction-selection owner. The present file
crosses both boundaries: it serializes the PE image and also creates substantial
instruction streams that are not represented by the normal MC encoder modules.

The immediate Windows audit on 2026-10-15 exposed the maintenance cost directly:
expanding the runtime stub region required coordinated edits to hard-coded
offsets in `pe.vri`, `mc_encoder_x86_64.vri`, and `mc_encoder_arm64.vri`. A
subsequent `__vir_pow` correction fixed branch bytes but left an x86-64 argument
selection mismatch between the normal LIR-to-MC call convention and the PE-only
stub. That correctness defect remains owned by the Windows implementation work;
it is evidence of the architectural coupling, not acceptance evidence for this
modularization issue.

## 3. Expected Behavior

- PE/COFF data structures, section layout, headers, directories, imports, base
  relocations, exception tables, and final file serialization have explicit
  modules with narrow interfaces.
- Windows runtime/startup behavior is not embedded in the generic PE container
  serializer. Runtime helpers have explicit ownership and contracts.
- x86-64 and ARM64 stub instruction streams are separated and verified by their
  architecture-specific encoders or by another reviewed machine-code boundary;
  one architecture's offset or padding change cannot silently move the other's
  entry points.
- Stub identity and placement use symbolic layout data rather than duplicated
  numeric offsets spread across the PE builder and MC encoders.
- Unwind metadata is derived from explicit function/frame descriptions and can
  be tested independently from import-table and file-header construction.
- `vir.compiler.pe` remains a small integration facade for callers; internal
  source decomposition does not leak PE implementation detail into the driver.
- Modularization preserves PE bytes or an explicitly reviewed normalized
  equivalence for existing fixtures, including entry points, section RVAs,
  imports, relocations, unwind behavior, and runtime ABI.
- Unsupported layouts, missing stub symbols, overlapping ranges, and unresolved
  fixups fail closed instead of depending on padding bytes or incidental order.

## 4. Actual Behavior

The active module contains only 17 functions, but responsibility is concentrated
in three oversized routines:

- `pe_build_rdata()` spans 439 lines and combines IAT, ILT, import descriptors,
  symbol names, relocation data, and x86-64/ARM64 `.xdata` construction;
- `pe_append_thunks()` spans 1,226 lines and emits process startup, argument
  parsing, output, ten import thunks, syscall routing, allocator/free helpers,
  and power helpers for both architectures;
- `pe_emit()` spans 378 lines and combines layout calculation, user-data
  relocation patching, PE/COFF headers, section headers, and raw section writes.

`pe_append_thunks()` assigns runtime entry points through fixed offsets such as
`start_offset + 256`, `+304`, `+384`, `+480`, `+1152`, `+1216`, and `+1248`.
The MC encoders independently refer to the same layout. Local growth is managed
with padding loops, so a helper crossing a reserved boundary can corrupt the
next helper before the error is visible in a native execution gate.

Architecture-neutral PE concerns and target machine instructions are therefore
reviewed, changed, and verified together. The current conformance script checks
many final-image properties, but there is no focused module contract or layout
manifest that proves each helper's range, relocation owner, calling convention,
and unwind record independently.

## 5. Reproduction

From the repository root:

```sh
wc -l compiler/src/backend/pe.vri

awk '
/^func / {
    if (name != "") print start, NR - 1, NR - start, name
    start = NR
    name = $0
}
END {
    if (name != "") print start, NR, NR - start + 1, name
}
' compiler/src/backend/pe.vri

rg -n 'start_offset \+ (256|304|384|480|1152|1216|1248)' \
  compiler/src/backend/pe.vri \
  compiler/src/backend/mc_encoder_x86_64.vri \
  compiler/src/backend/mc_encoder_arm64.vri

rg -n 'IAT|ILT|IDT|xdata|pdata|rt_alloc|rt_free|rt_syscall|__vir_pow' \
  compiler/src/backend/pe.vri
```

Observed on 2026-10-15:

- the file contains 2,389 lines;
- `pe_build_rdata`, `pe_append_thunks`, and `pe_emit` span 439, 1,226, and 378
  lines respectively;
- PE format serialization, unwind analysis, imports, relocations, startup,
  syscalls, allocation, console I/O, and math runtime code all match inside the
  same source module;
- the fixed runtime offsets are consumed outside `pe.vri` by both MC encoders.

## 6. Evidence

- CONFIRMED: `compiler/src/backend/pe.vri` has 2,389 lines and exports the
  `PeBuilder` facade plus construction and file-write entry points.
- CONFIRMED: `pe_append_thunks()` alone occupies more than half of the file and
  hand-emits instruction bytes for x86-64 and instruction words for ARM64.
- CONFIRMED: the module constructs DOS/PE/COFF headers, `.text`, `.rdata`,
  `.pdata`, `.reloc`, IAT/ILT/IDT, x86-64 and ARM64 unwind records, base
  relocations, and user-data relocation fixups.
- CONFIRMED: the same module owns Windows startup and runtime behavior for
  arguments, console/file I/O, syscalls, allocation, free, and integer power.
- CONFIRMED: runtime stub offsets are duplicated across `pe.vri` and the two
  architecture MC encoders rather than exposed through one symbolic manifest.
- CONFIRMED: `compiler/module.list` registers the implementation as one `pe`
  source mapping, and `compiler/src/entry.vri` includes that facade directly.
- OBSERVED: `./bin/vir-pass-check` and the PE structural conformance gates pass,
  but neither enforces a maximum responsibility boundary or proves that runtime
  helpers are outside the object writer.
- OBSERVED: recent runtime-stub changes required synchronized slot changes and
  regenerated compiler source, increasing the review surface for a localized
  fix.
- HYPOTHESIS: explicit submodules and a single symbolic stub-layout contract
  will reduce offset drift and allow per-architecture unit verification before
  full PE assembly.
- NOT_VERIFIED: the final module names, whether runtime stubs should consume the
  common `MCInst` stream immediately or through a staged migration, and whether
  byte-for-byte output can be preserved for every generated compiler artifact.

## 7. Scope

### Affected

- `compiler/src/backend/pe.vri` responsibility and dependency boundaries;
- PE headers, sections, directories, imports/IAT, relocations, and unwind data;
- Windows x86-64 and ARM64 startup/runtime stub construction;
- shared symbolic layout for stub entry points and relocation targets;
- `compiler/module.list`, `compiler/src/entry.vri`, and generated-source sync;
- PE-specific unit, structural, disassembly, fixed-point, and native gates;
- architecture ownership shared with MC encoders and the native backend.

### Not affected / Unknown

- This issue does not change Vir syntax, semantics, public language ABI, or
  source-level FFI policy.
- It does not replace the correctness and native-runner obligations in
  `VIRC-ISS-0071` or the compiler-bootstrap work in `VIRC-ISS-0075`.
- It does not reopen the completed target-dimension split in `VIRC-ISS-0009`.
- It does not decide the full native MC convergence design owned by
  `VIRC-ISS-0073`, though the eventual module boundary must be compatible with
  that work.
- ELF, Mach-O, Wasm, FreeBSD, packaging, and arbitrary third-party DLL support
  are out of scope except for regression verification.
- Performance changes, import-surface expansion, and allocator redesign are
  not implied by a source-only decomposition.

## 8. Impact

The current layout makes a small change to one Windows helper a high-coupling
backend change. Reviewers must reason simultaneously about two instruction
sets, fixed slot sizes, relative branches, PE section RVAs, IAT thunks, unwind
records, and generated-source synchronization. Structural gates can still pass
when a helper's runtime calling convention is wrong, so the god file raises both
maintenance cost and the probability that defects remain hidden until a
physical Windows runner is available.

Severity `S2` reflects architectural debt with demonstrated correctness risk,
without claiming that file size alone is a production outage. Priority `P1`
reflects that active Windows compiler/bootstrap changes are continuing in this
module, so its coupling directly increases the risk and cost of current P1
delivery work.

## 9. Preliminary Analysis

- CONFIRMED: the principal problem is responsibility coupling, not merely the
  raw line count. Splitting arbitrary line ranges without changing ownership
  would preserve the god module across files.
- CONFIRMED: PE container serialization should not be the semantic owner of
  architecture-specific runtime instruction selection.
- CONFIRMED: a safe migration must preserve a small facade and move one
  verifiable responsibility at a time; a wholesale rewrite would make binary
  regressions difficult to localize.
- HYPOTHESIS: useful boundaries include PE model/layout, imports, relocations,
  unwind, image serialization, shared runtime-stub layout, x86-64 stubs, and
  ARM64 stubs. A PLAN must validate the exact dependency direction before those
  names become normative.
- HYPOTHESIS: representing helper entry points and reserved ranges as data will
  remove duplicated magic offsets and enable overlap/completeness verification.
- NOT_VERIFIED: whether existing byte-vector helpers should become a shared
  backend utility or remain private to PE during the first migration phase.
- NOT_VERIFIED: whether all PE runtime stubs can move to `MCInst` without first
  extending relocation and unwind metadata carried by `EncodedModule`.

## 10. Acceptance Criteria

- [x] A linked, approved PLAN defines module ownership, dependency direction,
  migration phases, compatibility, rollback, and verification gates.
- [x] `vir.compiler.pe` is a narrow facade; PE image serialization, import and
  relocation layout, unwind construction, and runtime stub emission have
  explicit independently reviewable owners.
- [x] No routine combines complete x86-64 and ARM64 runtime-stub implementations
  with PE container serialization.
- [x] Runtime helper entry points, reserved ranges, alignment, and relocation
  targets come from one symbolic layout contract; duplicated numeric offsets in
  PE and MC encoder modules are eliminated or mechanically verified.
- [x] Per-architecture stub modules fail closed on range overlap, unresolved
  branch/call fixups, unsupported helpers, and layout overflow.
- [x] PE imports, `.pdata`/`.xdata`, `.reloc`, headers, and section placement have
  focused fixtures or contract tests independent from native execution.
- [x] Existing Windows fixtures retain verified PE format, import, relocation,
  unwind, ABI, argument, I/O, allocation, and power behavior on x86-64 and
  ARM64; blocked physical runners remain reported as BLOCKED rather than PASS.
  For this modularization criterion, retaining I/O behavior includes preserving
  and reporting the known native file-I/O failure; it does not certify I/O as
  successful under `VIRC-ISS-0071` / `VIRC-ISS-0075`.
- [x] The modularized sources are registered canonically in
  `compiler/module.list`, included without hidden text-order dependencies, and
  synchronized into `compiler/generated/virc.vri`.
- [x] Self-host stage2/stage3 fixed point, `vir-pass-check`, Windows conformance,
  minimum/full regression, paper validation, and registry checks pass.
- [x] A regression guard prevents `pe.vri` or a replacement facade from
  reacquiring architecture-specific runtime and unrelated format ownership.
- [x] An accepted REPORT maps code and verification evidence to every criterion
  and records any deferred MC-convergence work.

## 11. Related Papers

### Issues

- `VIRC-ISS-0009` — Completed architecture/OS/ABI/object-format separation;
  historical prerequisite, not reopened.
- `VIRC-ISS-0071` — Windows ABI, runtime, PE/COFF, and native conformance owner.
- `VIRC-ISS-0073` — Native MC/encoder/object-writer convergence owner.
- `VIRC-ISS-0075` — Native Windows compiler bootstrap and FFI owner.

### Plans

- `VIRC-PLN-0058` — Decompose PE/COFF backend into modular container format, runtime layout manifest, unwind metadata, and architecture stubs.

### Reports

- `VIRC-RPT-0075` — Decompose PE/COFF backend into modular components verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-15 | Opened from an active-source audit of the 2,389-line PE backend and recorded responsibility, offset-layout, and verification coupling. |
| 2026-10-15 | Linked VIRC-ISS-0009 |
| 2026-10-15 | Linked VIRC-ISS-0071 |
| 2026-10-15 | Linked VIRC-ISS-0073 |
| 2026-10-15 | Linked VIRC-ISS-0075 |
| 2026-10-15 | Linked VIRC-PLN-0058 |
| 2026-10-15 | Resolved via VIRC-PLN-0058; verified with fixed-point bootstrap, pass-check, Windows conformance gates 1..6c, full test suite 1344/1344 PASS, and accepted VIRC-RPT-0075. |
| 2026-10-16 | Closed after verifying all 11 acceptance criteria: added fail-closed layout bounds checks with negative fixtures, integrated Gate 5 pass-check architecture regression guard, eliminated magic runtime offsets, verified __vir_pow canonical exponentiation on physical Windows 11, bumped version to 2026.2.10, achieved bit-for-bit self-host fixed point (9a47090e...), verified Windows conformance gates 1..6d, and accepted VIRC-RPT-0075. |
| 2026-10-16 | Post-closure clarification: modularization preserved and exposed the known Windows file-I/O failure; it did not certify that runtime path as successful. Later VIRC-ISS-0071 ABI corrections remain inside the extracted boundaries and pass the structural architecture gates, so the issue remains CLOSED. |
