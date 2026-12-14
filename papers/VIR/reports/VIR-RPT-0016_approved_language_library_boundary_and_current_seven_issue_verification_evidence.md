---
id: "VIR-RPT-0016"
type: "REPORT"
domain: "VIR"
title: "Approved language library boundary and current seven issue verification evidence"
status: "REVIEW"
created: "2026-11-21"
updated: "2026-11-28"
owners: []
components: []
related:
  issues:
    - "VIR-ISS-0001"
    - "VIR-ISS-0002"
    - "VIR-ISS-0003"
    - "VIR-ISS-0012"
    - "VIR-ISS-0015"
    - "VIR-ISS-0016"
    - "VIR-ISS-0022"
    - "VIRC-ISS-0118"
  plans:
    - "VIR-PLN-0016"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIR-RPT-0016 — Approved language library boundary and current seven issue verification evidence

## 1. Executive Summary

The user approved the compiler/library/framework boundary on 2026-11-20.
VIR-SPC-0017/0018 v3.9.0 now contain the same ownership matrix and scoped
ECMAScript inventory; VIR-SPC-0028 is ACTIVE. This interim report also records
executed regressions for the six implementation issues. It does not authorize
closing those issues or claim complete canonical typing/graph reclamation.

## 2. Source Issues

- VIR-ISS-0012
- VIR-ISS-0001, VIR-ISS-0002, VIR-ISS-0003, VIR-ISS-0015, VIR-ISS-0016,
  VIR-ISS-0022 remain implementation/verification work under the same plan.

## 3. Source Plans

- VIR-PLN-0016

## 4. Implementation Summary

Approved boundary: native typing/layout/ownership and async suspension remain
compiler responsibilities; executor/scheduler/channel policy is library-owned;
UI and bundle/expose policy belongs to frameworks/tooling. Existing source
forms are retained until an explicit compatibility/migration decision.
Bounded-full send suspends the async task without waiting for capacity by
blocking an OS thread. Concrete provider ABI/API and runtime qualification are
not established by activating a language contract.

## 5. Changes by Component

### Language papers

VIR-SPC-0017/0018: matching nine-row boundary matrix, native type guarantee,
library utility principle, scoped ECMAScript parity, provider binding and
bounded-send wording. VIR-SPC-0028: activated capability/semantics, with explicit
ABI/API and provider gates. VIR-SPC-0007/0008: import availability is separated
from explicit executor binding; the remaining execution-model draft stays DRAFT.

### Compiler and tooling

Declaration-scope default resolution/lowering, deferred contextual selectors,
case-fold ambiguity diagnostics, symbol-keyed type cache, content-based
inference hash, canonical generic text utilities and canonical Saga parsing.
Native Saga migration, source-located legacy warnings and LSP keyword completion
have independent test paths. These changes are still being verified together.

The next incremental identity layer gives declarations dense IDs and analysis
generations, records resolved AST references, and keys ordinary Pass 6 type/
assignment and Pass 8 local ownership state by those declarations. Lowering
now records function-local type facts by binding ID, including substituted
generic parameter types. This is not a complete structural type core: loop/
synthetic binders, inference, compatibility, provenance and MIR still require
work and integrated rebuilt-compiler verification.

### Native regressions

Manifests under tests/language_closure are registered in groups 4, 8, 13, 14 and
27. A shell document-consistency gate is registered in group 3 and focused mode
language-boundary. It checks document agreement and rejects seeded mutations;
it is not an async runtime test.

## 6. Deviations from Plan

Full O0 compiler builds encountered the pre-existing VIRC-ISS-0109 scalability
problem. One process sample recorded a 9.5 GB physical footprint; that stale
build was cancelled. The test compiler was built explicitly at O1; source
regressions still run at their separately selected optimization levels. This
does not fix or close VIRC-ISS-0109.

## 7. Verification

### Tests

- `./run_tests.sh language-boundary`: PASS, including missing-translation and
  inactive-contract mutations.
- `VIR_SYSROOT=$PWD LSP_BIN=/private/tmp/vir-lsp-saga ./run_tests.sh lsp-completion`:
  PASS; 4 handshake checks and 6 completion checks. CLI and serverInfo are 1.3.2.
  The old server failed exactly the two new canonical keyword assertions.
- `VIRC=/private/tmp/vir-seven-o1 BOOTSTRAP_VIRC=$PWD/bin/virc
  LSP_BIN=/private/tmp/vir-lsp-saga VIR_SYSROOT=$PWD ./run_tests.sh 13`:
  48/48 PASS before the additional legacy-warning/migration rows were registered.
- `VIRC=/private/tmp/vir-seven-o1 VIR_SYSROOT=$PWD bash tests/test_saga_diagnostics.sh`:
  PASS: each legacy transfer warns once with W4010 and source location;
  canonical transfers do not warn with W4010.
- `VIRC=/private/tmp/vir-seven-o1 VIR_SYSROOT=$PWD ./run_tests.sh saga-migration`:
  PASS: golden text, UTF-8 comments/strings, idempotence, malformed/NUL rejection
  without an artifact, and migrated execution at O0–O3.
- Native type-safety manifest with /private/tmp/vir-seven-o1, macos-arm64, O0:
  105/105 PASS. This is a preservation check, not canonical-core closure.
- /private/tmp/vir-seven-next, macos-arm64, O0: defaults 10/10; selectors 9/11
  (qualified/generic enum positives exposed an overly coarse enum kind, now
  corrected in source but awaiting a rebuilt binary); generics 9/10 (nested
  legacy diagnostic still open); type identity 1/4 (hash passes, other metadata
  gates still under implementation/diagnostic-oracle review).
- Follow-up with the same intermediate `/private/tmp/vir-seven-next` at O0:
  generics 10/10 after correcting the nested negative fixture to use a valid
  uninitialized `var` type annotation. Its previous `let` without initializer
  exercised another grammar context, so the earlier 9/10 result was not proof
  of a nested generic diagnostic defect. The E1001/`of` oracle is unchanged.
- Extended type-identity corpus with that intermediate compiler: 4/8 PASS,
  4 FAIL. It predates the current binding and enum fixes. The callable-shadow
  positive independently prints `7`, a numeric address, `9` rather than
  `7`, `inner`, `9`; its string oracle is retained. The current source corrects
  callable-result propagation but still awaits rebuilt integration evidence.
- `/private/tmp/vir-binding-identity-test`: PASS (exit 0, stdout `1`), exercising
  production binding-table growth at 64/1,024/16,384 declarations, probe/copy
  budgets, identity reuse within an analysis and rejection of stale-generation
  references. It was built with the baseline compiler at O1. This tests the
  helper implementation, not every compiler pass or total compiler complexity.
- `./bin/virc compiler/src/entry.vri --check`: 0 errors after binding-keyed
  lowering/callable-result changes. This uses the baseline binary and is a
  source compatibility check, not self-host or executable qualification.
- `./run_tests.sh language-boundary` repeated on the current tree: PASS.

Supporting logs and binary hashes are retained under
`docs/evidence/acceptance-2026-11-21/language-closure/`. Intermediate compiler
results above remain distinct from the pending current source build.

### Subsequent integration checkpoint

The intermediate `/private/tmp/vir-seven-bindings-integrated` (SHA256
`b3433e6325d5af1b7f367b2f7b5abde79c1d1fa93713b735795f2c1c25a037c1`)
passes selectors 11/11, generics 10/10 and Saga 6/6 at O0. Its owning group 13
passes 58/58, group 14 passes 110/110 and group 15 passes 39/39. Group 14 now
registers previously unregistered basic/UFCS/non-trailing/ref default fixtures,
an out-default rejection, and failure-order/ensure behavior at O0-O3. An omitted
default failure must stop later default/body evaluation; explicit arguments
suppress the failing default. The original expected outputs are retained.

Type-safety preservation with that compiler is 104/105: nested enum pattern
payload typing still fails. Current source corrects declaration facts that
previously retained only the bare enum name. The registered focused mode
`./run_tests.sh semantic-identity` builds production passes 2-6 and passes the
paired positive/negative cases, asserting exact `Event of (int/string)` payload
types and reference-to-pattern declaration identity. This unit evidence does
not replace the pending rebuilt full compiler and 105-case preservation gate.

The full compiler self-check exposed additional legacy raw-handle signatures,
missing nominal annotations and tuple facts. Runtime string/vector slots now
state their ABI-word types; typed token/AST casts and enum-return signatures
replace spelling exemptions. Tuple destructuring now derives each binding's
type from the initializer's structural tuple, rather than copying an outer
same-named symbol's type. Full compiler verification remains in progress.

VIRC-ISS-0118 independently fixes the FFI-008 oracle's false rejection of
register-forwarded constants. Its accepted VIRC-RPT-0118 records 29 mutation
controls, FFI-008 O0-O3, group-15 39/39 and clean VPS validation. It is CLOSED,
test-only, and consumes no compiler version bump. The temporary import-closure
regression in FFI-019/022 was corrected by extracting selected foreign
declarations while retaining Vir implementation dependencies; the intermediate
compiler's complete group-15 run passes.

### 2026-11-28 self-host fixpoint checkpoint (`virc 2026.2.40`)

Resolved the remaining Stage-2 semantic self-host blockers on the active
`VIR-PLN-0016` semantic pass tree (entity-literal generic type strings,
enum-constructor/field inference in local expressions, tuple projection bounds,
nested field-assign receiver resolution preserving `&T` mutability rejection,
`Func` ABI compatibility, multi-arg generic type matching, FFI method-name
unwrapping, selective foreign-import provenance/body caching, and strict typing
across stdlib/tools). Achieved a bit-exact `Stage-2 === Stage-3` Mach-O `__TEXT`
self-host fixpoint (`-O1`, SHA-256
`2052317ddf8605053444a1e7506eebe4cd427f4a33da7a19d24064df03665a12`) and promoted
`./bin/virc 2026.2.40 (self-hosted)` together with rebuilt `./bin/vir-lsp 1.3.2`.

Verified on `macos-arm64` with promoted `./bin/virc 2026.2.40` (and bit-exact
`2026.2.40` Stage-2):
- `./run_tests.sh 4`: **244/244 PASS** (`semantic-identity`, `generics.tsv` 10/10
  `-O0..-O3`, `typeIdentity.tsv` 14/14 `-O0..-O3`, `type_safety_contract` 106/106).
- `./run_tests.sh 8`: **76/76 PASS** (selectors).
- `./run_tests.sh 9`: **91/91 PASS** (control flow including `CONTROL-EDGE-018, 026..028`).
- `./run_tests.sh 13`: **58/58 PASS** (Saga migration, `W4010` diagnostics,
  `VLSP-ISS-0003` completion, `saga.tsv` 6/6 `-O0..-O3`).
- `./run_tests.sh 14`: **110/110 PASS** (default arguments).
- `./run_tests.sh 15`: **39/39 PASS** (FFI).
- `tests/test_stdlib_modules.sh`: **226/226 PASS** (`0 FAIL`, `0 BLOCKED`).
- `./bin/vir-lsp-test` against rebuilt `./bin/vir-lsp 1.3.2`: **121/121 PASS**.
- Group 3 contracts: Viron web `56/56` (`-O0` & `-O3`) + package `3/3` +
  POSIX/process, `backend_convergence`, `native compiler project ingestion`,
  `test_conformance_negative.sh` (`9/9`), `test_security_tls_backend_contract.sh`,
  and `language-boundary` PASS.

This checkpoint unblocks strict self-host fixpoint bootstrap on `macos-arm64`,
but does **not** close `VIR-ISS-0001..0003, 0012, 0015, 0016, 0022`: the
canonical structural type core, `VIR-ISS-0022` selective owned-graph reclamation,
`VIRC-ISS-0109` `-O0` scalability, and non-`macos-arm64` target gates remain open.

### Regression

Original binary 2026.2.38 reproduced caller-shadowed defaults (99 instead of 7)
and exact-spelling selector ambiguity accepted incorrectly. The initial nested
legacy generic diagnostic claim came from the invalid fixture context corrected
above, and is not retained as a confirmed compiler defect. New baseline memory
rows both fail: replacement arena
growth is not bounded and promotion changes a pointer-shaped scalar integer
(`false`, `7`, `8` rather than `true`, `7`, `8`). No memory fix is claimed yet.

### Conformance

Native execution evidence here is macos-arm64. Other backends, typed MIR
mutation gates, complete identity propagation, full O0 compiler scalability and
strict self-host fixed point have not been established. The first group-3 run
hit sandbox EPERM when its Viron OAuth tests opened a localhost server; it is
not recorded as a passing group-3 run.

## 8. Acceptance Criteria

VIR-ISS-0012: the approved principles, bilingual revision, ownership matrix,
native async/library policy, UI/tooling boundary, desk exclusion and scoped
parity inventory are documented. Compatibility/removal remains governed by
VIR-ISS-0013. Atomic source-form/codegen qualification and implementation
follow-up mapping still require completion before final closure review.

The other six issues retain their own uncompleted acceptance criteria. Passing
a narrow fixture does not discharge canonical typing, migration, all-exit
cleanup, scaling, backend, version or fixed-point obligations.

## 9. Known Limitations

The canonical type core and selective owned-graph reclamation are unfinished.
The first symbol-keyed/default-depth changes are incremental adapters, not proof
that all inference/assignment/borrow/MIR state has canonical identities.
Provider imports and callable signatures have further regressions in progress.

## 10. Remaining Work

Remaining work stays with the seven source issues and VIR-PLN-0016.
VLSP-ISS-0003 tracks the verified native completion change and independent
version bump. VIRC-ISS-0105/0106 retain concurrency/GPU implementation gates;
VIRC-ISS-0109 retains the O0 self-build scalability problem. Historical rejected
VIRC-ISS-0056/0057 are not silently reopened or reclassified by this report.

## 11. Conclusion

PARTIALLY_RESOLVED

## 12. Related Papers

- VIR-PLN-0016; VIR-SPC-0017/0018/0028; VLSP-ISS-0003.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-21 | Recorded approved boundary, executed native results and explicit remaining closure gates; no implementation issue closed. |
| 2026-11-21 | Linked VIR-ISS-0002 |
| 2026-11-21 | Linked VIR-ISS-0001 |
| 2026-11-21 | Linked VIR-ISS-0003 |
| 2026-11-21 | Linked VIR-ISS-0015 |
| 2026-11-21 | Linked VIR-ISS-0016 |
| 2026-11-21 | Linked VIR-ISS-0022 |
| 2026-11-21 | Recorded canonical binding foundation, native growth oracle, corrected generic test context, callable-shadow failure and current source check; retained PARTIALLY_RESOLVED. |
| 2026-11-21 | Recorded integrated owner groups 13/14/15, nested-payload semantic unit, tuple metadata work and separately closed test-only VIRC-ISS-0118; full compiler/type-core and memory gates remain open. |
| 2026-11-21 | Linked VIRC-ISS-0118 |
| 2026-11-28 | Recorded `virc 2026.2.40` bit-exact `Stage-2 === Stage-3` self-host fixpoint, stdlib `226/226`, `vir-lsp-test` `121/121`, and Groups 4/8/9/13/14/15 + Group 3 contract passes; retained `PARTIALLY_RESOLVED` while canonical type-core, `VIR-ISS-0022` memory reclamation, and multi-target gates remain open. |
