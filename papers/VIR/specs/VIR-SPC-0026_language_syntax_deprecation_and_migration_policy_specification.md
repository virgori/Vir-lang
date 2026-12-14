---
id: "VIR-SPC-0026"
type: "SPEC"
domain: "VIR"
title: "Language Syntax Deprecation and Migration Policy Specification"
status: "ACTIVE"
version: "1.1.0"
language: "en"
spec_class: "SPECIFICATION"
aliases: []
created: "2026-11-03"
updated: "2026-11-04"
owners:
  - "language"
components:
  - "compatibility"
  - "deprecation"
  - "versioning"
  - "migration"
  - "language-governance"
related:
  issues:
    - "VIR-ISS-0011"
    - "VIR-ISS-0012"
    - "VIR-ISS-0013"
  plans:
    - "VIR-PLN-0008"
  reports:
    - "VIR-RPT-0008"
supersedes: null
superseded_by: null
tags:
  - "deprecation"
  - "migration"
  - "language-governance"
  - "lifecycle"
---

# VIR-SPC-0026 — Language Syntax Deprecation and Migration Policy Specification

## 1. Purpose & Scope

This specification establishes the authoritative lifecycle, deprecation rules, versioning coordination, and verification gates for modifying, deprecating, or retiring syntactic forms in the Vir programming language.

The objective of this policy is to balance continuous language surface refinement with source stability and backward compatibility. It guarantees that syntax is never removed abruptly or without machine-assisted migration tooling, and that computational primitives (such as native AI and tensor constructs) remain permanently protected from arbitrary removal.

The keywords MUST, MUST NOT, REQUIRED, SHALL, SHALL NOT, SHOULD, SHOULD NOT, RECOMMENDED, and MAY in this document are to be interpreted as described in RFC 2119.

## 2. Taxonomy of Syntactic Evolution States and Lifecycle Phases

Every syntactic construct in Vir exists in exactly one of the following four evolutionary states:

```
  +-----------+          +---------------------+          +------------+          +---------+
  | Canonical |  ----->  | Compatibility Alias |  ----->  | Deprecated |  ----->  | Retired |
  +-----------+          +---------------------+          +------------+          +---------+
```

1. **Canonical Form**: The primary, officially documented, and recommended syntax specified by the language standard. Fully supported without diagnostics.
2. **Compatibility Alias**: An alternative spelling admitted to facilitate migration or ecosystem interoperation. Parsed directly without deprecation warnings during its initial compatibility period.
3. **Deprecated Form**: A syntax slated for eventual retirement. Compiles successfully but produces a non-fatal, machine-readable compiler warning (`[W10xx]`) containing precise migration guidance.
4. **Retired Form**: A syntax that has completed its deprecation lifecycle. Rejected at compile time with a fatal error (`[E10xx]`), with the compiler suggesting the canonical replacement.

Transitions across these four states are governed by a formal Five-Phase Deprecation & Migration Lifecycle:
- **Phase 1 — Proposal & Specification**: Issue opened, normative decision approved in Language SPEC (`VIR`), and transition path defined.
- **Phase 2 — Dual-Support & Alias Mapping**: Replacement is active; legacy spelling is mapped as a compatibility alias without diagnostics.
- **Phase 3 — Deprecation Warning Window**: Legacy spelling emits non-fatal machine-readable warning (`[W10xx]`) with mandatory metadata and automated LSP QuickFix, active for at least one minor compiler cycle or 90 calendar days.
- **Phase 4 — Migration Evidence Verification**: Minimum evidence gates verified: zero repository usage via grep audit, LSP QuickFix pass, negative diagnostic regression tests, multi-stage bootstrap pass, and all-tier test suite pass.
- **Phase 5 — Declared Removal Boundary & Retirement**: Breaking retirement executed exclusively at an official compiler release boundary (`YYYY.R`, corresponding to official tag `vYYYY.R.0`) or designated major Language Specification release, rejecting the retired syntax with fatal error (`[E10xx]`). Breaking removals in internal patch channels (`YYYY.R.P` where `P > 0`) are strictly forbidden.

## 3. Mandatory Deprecation Metadata

Any proposal, specification revision, or compiler diagnostic deprecating a language form MUST define and record the following seven metadata attributes:

| Field | Description | Example |
|---|---|---|
| `deprecated_form` | Exact source token, keyword, or grammar construct | `continue` |
| `canonical_replacement` | Canonical keyword, operator, or library API | `skip` |
| `since_spec_version` | Vir Language Specification SemVer | `3.3.0` |
| `since_compiler_version`| Compiler release where deprecation warning begins | `2026.2.0` |
| `planned_removal_boundary`| Targeted compiler release for fatal rejection | `2027.1.0` |
| `diagnostic_code` | Unique machine-readable warning code | `[W1042]` |
| `fix_applicability` | Machine transformation rule for LSP / tooling | QuickFix: text replacement |

Proposals lacking any of these attributes SHALL NOT be approved for implementation.

## 4. Versioning Coordination: SPEC SemVer to Compiler Calendar Releases

Vir language governance coordinates specification versions and compiler distributions using the following invariants:

1. **Language Specification SemVer**: The Vir Language Specification (`VIR-SPC-0017` / `VIR-SPC-0018`) uses Semantic Versioning (`MAJOR.MINOR.PATCH`).
   - `MAJOR`: Fundamental paradigm changes or widespread breaking syntax overhauls.
   - `MINOR`: Backward-compatible syntactic additions, new native primitives, or deprecation notices.
   - `PATCH`: Non-normative clarifications, typo corrections, and example enhancements.
2. **Compiler Calendar Versioning**: The Vir compiler (`virc`) uses calendar versioning (`YYYY.R.P`), where `YYYY` is the year, `R` is the release cycle, and `P` is the internal patch count.
3. **Deprecation Window**: A deprecated syntactic form MUST emit non-fatal compiler warnings for at least one minor compiler release cycle (or a minimum of 90 calendar days) before physical removal.
4. **Removal Boundaries**: Breaking syntax removals (transitioning a form from `Deprecated` to `Retired`) SHALL ONLY occur at official compiler release boundaries (`YYYY.R`, corresponding to tag `vYYYY.R.0` per `compiler/VERSIONING.md`) or designated major Language Specification releases. Breaking removals in internal patch channels (`YYYY.R.P` where `P > 0`) are strictly forbidden.

## 5. Governance Gate: Language Issue Precedence

To maintain single-source governance across language design and implementation:

1. **No Unilateral Compiler Changes**: The compiler team (`VIRC`) SHALL NOT open implementation issues, create pull requests, or alter the parser/lexer to deprecate or remove language forms without an approved `VIR` SPEC or resolved `VIR` ISSUE.
2. **Traceability Requirement**: Every compiler warning or error code introducing syntax deprecation MUST reference the governing VPS paper ID in its documentation and test cases.
3. **Computational Primitive Exemption**: Primitives designated as Native Domain Primitives in `VIR-SPC-0025` (`tensor`, `**`, `><`, `infer`, `train`, `quantize`) are excluded from syntax deprecation workflows. They cannot be scheduled for removal or demoted to library wrappers under this policy.

## 6. Minimum Evidence Standard for Syntax Removal

Before any deprecated syntax can be transitioned to `Retired` and removed from the active grammar:

1. **Repository Source Audit**: Direct grep/search verification demonstrating zero active usages of the deprecated form across `compiler/`, `stdlib/`, `tests/`, and documentation.
2. **Machine-Assisted Migration Tooling**: The native Language Server Protocol (LSP) daemon (`vlsp`) or compiler CLI MUST provide an automated quick-fix or source rewriter capable of upgrading legacy code.
3. **Negative Diagnostic Conformance**: Regression test cases confirming that the retired syntax produces a clean, descriptive fatal error identifying the replacement form.
4. **Bootstrap & Self-Host Convergence**: Successful multi-stage bootstrap (`bin/virc`) proving the compiler itself builds cleanly without reliance on the retired form.
5. **Multi-Target Test Suite Pass**: All contract, sysroot, and optimization tier tests (`-O0`, `-O1`, `-O2`, `-O3`) MUST pass cleanly.

## 7. Migration Demonstrations

### 7.1 Demonstration A: Compatibility Alias Lifecycle (`continue` → `skip`)

- **Context**: In traditional C-family languages, `continue` advances loop iteration. In Vir, the canonical keyword is `skip`.
- **Phase 1 (Alias)**: `continue` mapped to `TokType.Skip` in lexer; accepted without warning.
- **Phase 2 (Deprecation)**: Emits compiler warning `[W1042] 'continue' is deprecated; use 'skip'`. LSP surfaces single-click text replacement.
- **Phase 3 (Removal Boundary)**: At next major release boundary, `continue` is rejected with `[E1042] 'continue' has been retired; use 'skip' to advance loop execution`.

### 7.2 Demonstration B: Proposed Library Policy Form Migration (`port` → `vir.sync.port` / `sync.port`)

- **Context**: CSP channel primitive `port` was originally introduced as a language keyword. This demonstration defines the approved model lifecycle for migrating library policy forms. Note: `port` remains an active keyword in the current compiler version (`2026.2`); Phase 3 deprecation diagnostics and automated quick-fixes represent the planned workflow model.
- **Phase 1 (Specification)**: Language SPEC affirms `port` as a library policy candidate rather than a native compiler primitive.
- **Phase 2 (Equivalence)**: Standard library `vir.sync.port` (`stdlib/vir/sync/port.vri`) is implemented providing bounded SPSC ring-buffer channel semantics (`entity Port`, `port_new`, `port_send`, `port_recv`).
- **Phase 3 (Deprecation Model)**: When scheduled by governance, usage of keyword `port` will emit planned warning `[W1050] keyword 'port' is deprecated; import Port from sync.port instead` with automated LSP QuickFix rewriting declarations to `sync.port`.
- **Phase 4 (Evidence Requirement)**: Full migration evidence verified: all internal usage migrated to `sync.port`, zero occurrences remaining in codebase, and negative tests added.
- **Phase 5 (Retirement)**: At an official release boundary (`YYYY.R`), the `port` keyword is retired from the lexer, freeing the identifier for user declarations.

---

## 8. Compatibility

This specification is 100% backward-compatible. It establishes normative governance rules that safeguard users from unexpected breaking changes while defining a clear, orderly process for future language evolution.

---

## 9. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-11-03 | 1.0.0 | Canonical release defining language syntax deprecation lifecycle, metadata schema, version mapping, and governance gates. |
| 2026-11-04 | 1.1.0 | Aligned language syntax deprecation and retirement rules with official compiler release boundaries (compiler/VERSIONING.md). |
