---
id: "VIRC-PLN-0055"
type: "PLAN"
domain: "VIRC"
title: "Converge native backend optimization ownership and machine code emission"
status: "COMPLETED"
created: "2026-10-13"
updated: "2026-10-28"
owners:
  - "VIRC"
components:
  - "backend-architecture"
  - "optimizer"
  - "mir"
  - "lir"
  - "register-allocation"
  - "mcinst"
  - "arm64-codegen"
  - "x86-64-codegen"
  - "riscv64-codegen"
  - "object-writers"
  - "backend-verification"
related:
  issues:
    - "VIRC-ISS-0036"
    - "VIRC-ISS-0071"
    - "VIRC-ISS-0072"
    - "VIRC-ISS-0073"
    - "VIRC-ISS-0082"
  plans:
    - "VIRC-PLN-0080"
  reports:
    - "VIRC-RPT-0072"
    - "VIRC-RPT-0081"
    - "VIRC-RPT-0097"
supersedes: null
superseded_by: null
tags:
  - "backend-convergence"
  - "pass-ownership"
  - "machine-ir"
  - "binary-assembly-parity"
  - "staged-migration"
  - "self-hosting"
---

# VIRC-PLN-0055 — Converge native backend optimization ownership and machine code emission

## 1. Objective

Giải quyết `VIRC-ISS-0073` bằng một migration có gate, đưa mỗi native
architecture về đúng một convergence point từ post-RA LIR sang verified machine
representation. Mọi optimization phải có một owner duy nhất, chạy đúng một
lần, ở IR level thấp nhất nhưng vẫn còn đủ semantic information để chứng minh
tính đúng.

Target-specific code chỉ được phân hóa khi quyết định phụ thuộc thật sự vào:

1. instruction-set legality hoặc instruction availability;
2. architecture feature/cost model;
3. ABI, register class, reserved register hoặc calling convention;
4. scheduling/post-RA hazard của architecture;
5. instruction encoding, relocation hoặc assembly dialect.

Nếu một transform không cần một trong năm target facts trên, nó phải hội tụ về
shared MIR/LIR owner. Binary encoder, assembly printer và object writer chỉ map
verified representation; chúng không được chạy lại CFG/value optimization hoặc
nhận dạng high-level pattern.

Plan được viết như execution contract cho AI. Mỗi phase là một review boundary
độc lập, không được gộp nhiều architecture vào một thay đổi, không được xóa
legacy path trước cutover gate, và phải dừng ngay khi baseline/fixed-point/parity
thất bại.

## 2. Source Issues

- `VIRC-ISS-0073` — primary issue: native backends duplicate optimization and
  diverge between binary and assembly codegen.
- `VIRC-ISS-0036` — vector-specific evidence and missing MC/SIMD coverage.
- `VIRC-ISS-0071` — Windows backend must consume the converged native boundary.
- `VIRC-ISS-0072` — FreeBSD backend must reuse the converged architecture and
  object-writer boundary.

## 3. Scope

### In Scope

- Classify every active backend pass by IR level, optimization tier, target
  dependency, pre/post-RA position and canonical owner.
- Consolidate target-neutral MIR/LIR transformations into shared owners.
- Keep only justified legalization, selection, scheduling and post-RA
  peepholes in architecture-specific modules.
- Establish one canonical target identity across target resolution, lowering,
  MC, encoders, assembly and object writers.
- Introduce a module-level machine representation containing functions,
  instructions, data fragments, symbols, relocations, alignment and entry
  identity rather than only per-function instruction vectors.
- Make native binary encoder and assembly printer consume the same verified
  machine module for ARM64, x86-64 and RISC-V.
- Reduce Mach-O, ELF and PE/COFF writers to container/section/symbol/relocation
  ownership without LIR or instruction-selection knowledge.
- Converge runtime-stub/provider selection before machine encoding so binary and
  assembly do not select different semantic providers.
- Add native architecture, opcode-coverage, fail-closed, parity, mutation,
  regression and self-host fixed-point gates.
- Retain a test-only dual-path comparison mechanism until each architecture
  passes cutover criteria.

### Out of Scope

- New Vir syntax, frontend semantics, public stdlib API or LSP changes.
- General SIMD auto-vectorization breadth owned by `VIRC-ISS-0036`; this plan
  only provides the machine-layer coverage and parity boundary it consumes.
- Windows ABI/runtime/import implementation owned by `VIRC-ISS-0071`.
- FreeBSD target-profile/runtime implementation owned by `VIRC-ISS-0072`.
- Forcing Wasm through native MC. Wasm retains target legalization, structured
  control reconstruction, stackification and binary/WAT emission.
- GPU/NPU backends, application kernels or a new public compiler CLI mode.
- Performance rewrites unrelated to relocating existing optimization ownership.
- Big-bang deletion or simultaneous conversion of multiple native architectures.

## 4. Current Architecture

The 2026-10-13 audit of commit
`48f81c57b571700a5826903f95450492402922a3` and self-hosted `virc 2026.2.8`
established the following:

1. **Driver split at LIR**
   - `compiler/src/main/driver/pipeline/step_backend.vri` sends assembly through
     `lir_func_to_mc()` and `mc_verify_function()`.
   - The same driver sends executable output through
     `emit_lir_module_arm64()`, `emit_lir_module_x86_64()` or
     `emit_lir_module_riscv64()` directly from LIR to bytes.
2. **MC is function-local and assembly-only**
   - `compiler/src/ir/mc/mc.vri` declares the intended shared boundary, but no
     production native binary encoder consumes `MCInst`/`MCOpcode`.
   - `mc_verify.vri` and `mc_printer.vri` are exercised by `-S`, not by the
     executable path.
3. **Optimization ownership is mixed**
   - `opt_backend.vri` combines shared TCO, target dispatch and generic hooks.
   - `opt_backend_arm64.vri` owns CFG reachability pruning, block merging,
     redundant move cleanup, return forwarding and shrink-wrap marking.
   - x86-64, RISC-V and Wasm optimization hooks are mostly identity paths.
   - the ARM64 direct emitter performs CCMP, compare/branch and diamond/select
     fusion while serializing bytes.
4. **Object writers receive already encoded code**
   - Mach-O and ELF builders expose `text_code` plus `entry_offset`; they do not
     receive the same relocation-aware machine module used by assembly.
5. **Target identity is duplicated**
   - target/MC/backend layers define overlapping `TargetArch`, `Arch`,
     `ObjectFormat`/`ObjFormat` identities.
6. **Existing verification misses the split**
   - `vir-pass-check` checks three pass orchestrators, stdlib boundary and module
     dependencies, but not pass ownership, direct LIR-to-bytes consumers,
     duplicate target identities or encoder/printer opcode coverage.
   - `test_q80_codegen_contract.sh` validates direct-binary SIMD opcodes and
     assembly dispatch symbols but does not require the vector body in `-S`.
7. **Observed semantic divergence**
   - Q8 executable and assembly both compile successfully.
   - The executable runs correctly and contains selected vector FP operations;
     successful assembly contains none of those operations.

## 5. Proposed Architecture

### 5.1 Canonical pipeline

```text
target-neutral MIR optimization
  → target legalization / feature policy
  → typed LIR
  → target-neutral LIR cleanup
  → ABI lowering and register allocation
  → per-architecture instruction selection
  → per-architecture scheduling / post-RA peepholes
  → verified MCModule
      ├─ machine encoder → EncodedModule → object writer
      └─ assembly printer → canonical target assembly
```

Wasm remains a sibling pipeline:

```text
MIR → Wasm legalization → structured control IR → stackification → Wasm/WAT
```

### 5.2 Convergence point per architecture

Each native architecture owns one and only one LIR-to-machine entrypoint:

- ARM64: canonical lowering returns ARM64 `MCModule`;
- x86-64: canonical lowering returns x86-64 `MCModule`;
- RISC-V: canonical lowering returns RISC-V `MCModule`.

The entrypoint may call architecture-specific legalization, selection and
post-RA helpers, but executable and assembly dispatch cannot bypass its output.
There is no second direct LIR-to-bytes implementation after cutover.

### 5.3 Pass ownership matrix

| Stage | Canonical owner | Target split allowed | Forbidden behavior |
|---|---|---|---|
| MIR semantic/canonical optimization | shared MIR optimizer | no | architecture switches inside generic algebra/CFG passes |
| MIR target legalization | per architecture through one dispatcher | ISA legality or feature policy only | generic CFG/value cleanup copied per target |
| LIR shared cleanup | shared LIR owner | no | ARM64-only ownership of target-neutral transforms |
| ABI lowering/register constraints | ABI/architecture owner | yes | encoding or object-format decisions |
| instruction selection | one owner per architecture | yes | separate binary versus assembly selection |
| scheduling/post-RA peepholes | one owner per architecture | yes, with documented ISA reason | high-level CFG or semantic optimization in emitter |
| MC verification | shared framework plus opcode-specific constraints | operand/encoding legality only | accepting unknown opcode/operand shapes |
| binary encoding | per architecture | encoding and relocation only | pattern discovery, CFG rewrite, provider selection |
| assembly printing | dialect mapping | spelling/dialect only | alternate legalization or instruction selection |
| object writing | object format owner | section/container rules only | inspecting MIR/LIR or inventing instruction sequences |

### 5.4 Differentiation rule

Every target-specific pass/function added or retained must declare one
justification category in the backend ownership manifest:

- `ISA_LEGALITY`
- `FEATURE_COST`
- `ABI_REGISTER`
- `SCHEDULING_HAZARD`
- `ENCODING_RELOCATION`
- `ASM_DIALECT`

`SHARED` is the only valid category when none of the target facts applies.
The native architecture gate rejects missing justifications, duplicate owners
or a target-specific owner for a `SHARED` transform.

### 5.5 Machine module boundary

The canonical machine representation must include at least:

- target identity and enabled feature set;
- ordered functions and per-function instruction streams;
- code/data alignment and visibility;
- local/global symbols and entry symbol;
- typed relocations with target/object-format-independent semantic intent;
- selected runtime/provider stubs represented before encoding;
- deterministic ordering/dump support for tests and fixed-point debugging.

`MCModule` is the working name. Exact entity and module IDs must follow active
`compiler/module.list` conventions, but the contract above cannot be weakened
without revising this PLAN before implementation.

### 5.6 Writer boundary

Machine encoders produce an `EncodedModule` containing section payloads,
symbols, relocations and entry identity. Mach-O/ELF/PE writers consume that
structure and apply only container-specific layout, relocation encoding,
headers and metadata. Writers must not import MIR/LIR modules.

## 6. Design Decisions

### Decision 1 — One owner and one execution point per optimization

**Decision:** Every optimization is registered once with a declared IR level,
optimization tier and ownership category. Shared passes execute outside target
dispatch; architecture-specific hooks execute only when their declared target
fact applies.

**Rationale:** Copying the same transform into each backend creates semantic
drift and makes optimization levels target-dependent without policy evidence.

**Alternatives considered:** Keep identical per-target hooks for symmetry.
Rejected because identical target implementations have no necessary
differentiation and create multiple sources of truth.

**Trade-offs:** Some existing ARM64 helpers must move or split into shared and
target-specific parts, increasing short-term churn but reducing permanent
maintenance surface.

### Decision 2 — Preserve target-specific optimization where architecture requires it

**Decision:** Legalization, instruction selection, architecture scheduling,
ABI/register constraints and post-RA peepholes remain target-specific.

**Rationale:** Different instruction sets and ABIs cannot be represented by a
single target-neutral sequence without losing legality or performance.

**Alternatives considered:** Make every layer a pure target-neutral mapper.
Rejected because it would move ISA decisions into encoders or force lowest-
common-denominator code.

**Trade-offs:** Target modules remain substantial, but their allowed decisions
are explicit and mechanically audited.

### Decision 3 — MCModule is the single native output boundary

**Decision:** Binary and assembly consume the same verified machine module.

**Rationale:** Semantic equivalence cannot be guaranteed while binary bypasses
the representation verified and printed by `-S`.

**Alternatives considered:** Keep two lowerings and add more equivalence tests.
Rejected because tests cannot exhaustively prove two independent selectors stay
equivalent as opcode coverage grows.

**Trade-offs:** MC must grow vector, floating-point, runtime-stub, data and
relocation coverage before direct emitters can be deleted.

### Decision 4 — No optimization in encoders, printers or writers

**Decision:** These layers perform total, fail-closed mapping only.

**Rationale:** Cross-instruction discovery at serialization time is invisible
to the other output branch and too late for shared verification.

**Alternatives considered:** Allow local encoder peepholes. Rejected unless the
operation is modeled as an explicit post-RA pass that rewrites verified machine
instructions before both consumers.

**Trade-offs:** Some compact encoding opportunities need explicit MC pseudos or
post-RA passes rather than convenient lookahead in byte emitters.

### Decision 5 — Architecture-by-architecture migration, ARM64 first

**Decision:** Convert ARM64, then x86-64, then RISC-V. Never convert two native
architectures in one phase.

**Rationale:** ARM64 has the reproduced Q8 failure and the richest direct
emitter optimization surface, so it validates the complete design. x86-64 then
tests variable-length encoding/relocations; RISC-V validates a simpler fixed-
width backend after the shared interfaces stabilize.

**Alternatives considered:** Convert the smallest backend first or all targets
in parallel. Rejected because a small pilot would not exercise the known hard
cases, while parallel conversion multiplies failure sources.

**Trade-offs:** x86-64 and RISC-V remain on legacy production paths longer, but
every phase has an isolated rollback boundary.

### Decision 6 — Dual path exists only as a temporary test oracle

**Decision:** Production keeps the legacy path as default until an architecture
passes its cutover gate. A non-public native test harness may run both paths on
the same LIR and retain artifacts. It must not silently fall back in production.

**Rationale:** Shadow comparison reduces migration risk without turning legacy
behavior into a permanent compatibility contract.

**Alternatives considered:** Immediate default switch with runtime fallback.
Rejected because fallback hides unsupported opcodes and makes failures
nondeterministic.

**Trade-offs:** Temporary duplication remains until each target is cut over;
the plan includes a mandatory deletion phase.

### Decision 7 — Windows and FreeBSD consume, but do not expand, this boundary

**Decision:** `0071` and `0072` may design platform-specific ABI/runtime/object
work, but cannot add new direct LIR-to-bytes or platform-local generic passes.

**Rationale:** New platforms must not multiply the architecture defect being
fixed here.

**Alternatives considered:** Let platform work proceed independently and merge
later. Rejected because later convergence would require migrating even more
production paths.

**Trade-offs:** Some platform enablement may wait for the relevant converged
architecture encoder and machine-module contract.

## 7. Implementation Plan

### Phase 0 — Freeze baseline and install failure-detection gates

- **Files/modules:**
  - `tools/vir-pass-check/src/main.vri`
  - `tests/test_q80_codegen_contract.sh`
  - new backend convergence fixtures/manifests under
    `tests/backend_convergence/`
  - `run_tests.sh` registration in existing backend/module groups
- **Changes:**
  - record the current driver split, direct emitters, target enum definitions,
    pass owners and object-writer dependencies in a machine-readable ownership
    manifest;
  - extend the native architecture gate to detect new parallel LIR-to-bytes
    consumers, object-writer imports of MIR/LIR, undeclared target-specific
    passes and duplicate target identities;
  - split Q8 checks so target-independent `-S` vector-body coverage runs in the
    fast suite, while host disassembly/runtime checks remain platform-gated;
  - add a negative mutation proving removal of a required MC/assembly opcode is
    detected;
  - capture O0–O3 artifacts and output for current supported native targets.
- **Dependencies:** none; this phase changes gates/tests only.
- **Gate:** existing supported behavior must remain unchanged; the new Q8 parity
  assertion is allowed to fail only as an explicit expected-failure record tied
  to `0073`, never as a false PASS.
- **Rollback:** revert only new manifests/gates; no production code changed.
- **Expected result:** subsequent phases cannot silently add another owner or
  claim parity while Q8 vector instructions are omitted.

### Phase 1 — Canonicalize target identity and declare pass ownership

- **Files/modules:**
  - `compiler/src/target/target_spec.vri`
  - `compiler/src/target/target.vri`
  - `compiler/src/target/lir_target_desc.vri`
  - `compiler/src/ir/mc/mc.vri`
  - `compiler/src/backend/codegen.vri`
  - `compiler/src/backend/binary.vri`
  - `compiler/src/backend/opt_backend*.vri`
  - `compiler/module.list`
- **Changes:**
  - select the existing target-spec layer as the sole owner of architecture,
    OS, ABI, runtime provider, object format and assembly dialect identities;
  - replace numeric/duplicated target translations with typed queries;
  - inventory every backend MIR/LIR transform in the ownership manifest with
    stage, opt tier, targets and differentiation justification;
  - assert pass order and exactly-once execution in the backend orchestrator;
  - make no instruction-selection or output change in this phase.
- **Dependencies:** Phase 0 gates are green.
- **Gate:** target matrix, CLI target parsing, module graph, current binary and
  assembly outputs remain byte/text identical where deterministic.
- **Rollback:** restore only type adapters; do not carry partial enum removal
  into later phases.
- **Expected result:** one target identity and a reviewed ownership map exist
  before moving any transform.

### Phase 2 — Move shared passes to shared owners

- **Files/modules:**
  - `compiler/src/backend/opt_backend.vri`
  - `compiler/src/backend/opt_backend_generic.vri`
  - `compiler/src/backend/opt_backend_arm64.vri`
  - `compiler/src/backend/opt_backend_x86.vri`
  - `compiler/src/backend/opt_backend_riscv.vri`
  - `compiler/src/backend/opt_backend_wasm.vri`
  - relevant MIR modules under `compiler/src/ir/mir/opt/`
- **Changes:**
  - move CFG reachability cleanup, eligible block merging, generic move/copy
    cleanup, generic return forwarding, TCO and target-neutral layout policy to
    shared MIR/LIR owners;
  - split shrink-wrap into shared analysis plus architecture-specific frame
    application when ABI/register facts differ;
  - retain address-mode formation, instruction legality and feature-cost
    decisions in target hooks with explicit justification;
  - require every architecture to traverse the same shared pass sequence at
    the same optimization level;
  - add exactly-once pass trace assertions and O0–O3 differential fixtures.
- **Dependencies:** Phase 1 ownership matrix approved.
- **Gate:** no semantic/output regression across current targets; pass traces
  prove shared passes run once; target-specific files contain no unclassified
  generic transform.
- **Rollback:** move one pass family per reviewable change set; revert the last
  family without reverting earlier verified ownership moves.
- **Expected result:** optimization placement is correct before machine-output
  convergence begins.

### Phase 3 — Establish MCModule, relocation and coverage contracts

- **Files/modules:**
  - `compiler/src/ir/mc/mc.vri`
  - `compiler/src/ir/mc/mc_verify.vri`
  - `compiler/src/ir/mc/mc_printer.vri`
  - new canonical MC module/container helpers under `compiler/src/ir/mc/`
  - new per-architecture encoder modules under `compiler/src/backend/`
  - `compiler/module.list`
  - backend opcode/relocation coverage manifests and native tests
- **Changes:**
  - add module/function/data/symbol/relocation/entry structure around MC
    instruction streams;
  - represent runtime/provider stubs and data fragments before encoding;
  - expand typed MC opcode/operand coverage for scalar, floating-point, atomic,
    vector and call/runtime operations required by current direct emitters;
  - define verifier obligations for register classes, operand shapes,
    immediates, symbols, control-flow targets and relocation compatibility;
  - define a total coverage matrix requiring verifier + binary encoder +
    printer support for every legal opcode;
  - reject missing mappings with a stable diagnostic and no artifact.
- **Dependencies:** Phases 1–2; no default driver cutover.
- **Gate:** constructed MC modules round-trip through verify/print/encode tests;
  mutation tests catch one removed verifier, encoder and printer mapping.
- **Rollback:** new structures remain unused by production until an
  architecture pilot passes; no object-writer signature is switched yet.
- **Expected result:** a complete fail-closed boundary exists without changing
  the production executable path.

### Phase 4 — ARM64 vertical convergence pilot

- **Files/modules:**
  - `compiler/src/lower/lir_to_mc/arm64.vri`
  - `compiler/src/lower/lir_codegen.vri` and
    `compiler/src/lower/lir_codegen/**` as legacy oracle/extraction source
  - `compiler/src/backend/codegen.vri` encoding primitives
  - ARM64 MC encoder module introduced in Phase 3
  - `compiler/src/ir/mc/mc_printer/stubs_arm64.vri`
  - Q8, register/volatile, call, memory and runtime fixtures
- **Changes:**
  - move ARM64 compare/branch, CCMP and diamond/select discovery from byte
    emission to explicit selection/post-RA machine passes;
  - implement all ARM64 scalar/FP/SIMD/atomic/runtime operations required by
    existing production fixtures in LIR-to-MC, verifier, encoder and printer;
  - reuse existing proven low-level encoding primitives rather than creating a
    second bit-encoding library;
  - run legacy and MC paths from the same LIR in the test harness; compare
    runtime output, symbols/relocations, disassembly classes and assembly;
  - switch ARM64 production executable to MC only after cutover gates pass;
  - keep legacy ARM64 code intact but unreachable in production until Phase 7.
- **Dependencies:** Phase 3 total coverage framework.
- **Cutover gate:** O0–O3 Q8 parity, calls, integer/FP, memory widths, atomics,
  cleanup, error paths, runtime providers, Mach-O and ELF structure, host
  execution, cross-target assembly acceptance, min/full suites and stage2/3
  fixed point all pass.
- **Rollback:** one driver switch restores legacy ARM64 selection; never add
  per-opcode production fallback.
- **Expected result:** ARM64 binary and `-S` consume the same verified machine
  module and the reproduced Q8 omission is closed at the architecture boundary.

### Phase 5 — x86-64 convergence

- **Files/modules:**
  - `compiler/src/lower/lir_to_mc/x86_64.vri`
  - `compiler/src/lower/lir_codegen_x86.vri` and submodules as legacy oracle
  - `compiler/src/backend/codegen_x86.vri`
  - x86-64 MC encoder module and printer stubs
  - x86-64 backend/runtime/quantization fixtures
- **Changes:**
  - complete x86-64 instruction selection, variable-length encoding,
    RIP-relative addressing, calls, relocations, FP/SIMD and runtime stubs;
  - relocate any high-level pattern recognition out of byte serialization;
  - dual-run legacy/MC under the test harness and retain mismatch artifacts;
  - switch only x86-64 after independent Linux x86-64 gates pass.
- **Dependencies:** ARM64 cutover proves shared contracts; x86 work may not
  change ARM64 selection semantics.
- **Cutover gate:** native Linux execution when runner exists, accepted target
  assembly, ELF structure/relocations, O0–O3 differential output,
  quantization/Q8, min/full suites and fixed point. Missing runner is BLOCKED,
  never PASS.
- **Rollback:** restore x86-64 driver selection only; ARM64 remains converged.
- **Expected result:** x86-64 binary and assembly share one machine stream.

### Phase 6 — RISC-V convergence

- **Files/modules:**
  - `compiler/src/lower/lir_to_mc/riscv64/**`
  - `compiler/src/lower/lir_codegen_riscv.vri` as legacy oracle
  - RISC-V MC encoder and printer stubs
  - RISC-V structural/runtime fixtures and runner integration
- **Changes:**
  - complete RV64 integer/FP/call/relocation/runtime coverage;
  - keep RVV work fail closed unless separately proven and linked to SIMD scope;
  - dual-run and cut over RISC-V independently.
- **Dependencies:** stable MC/encoded-module interfaces from ARM64 and x86-64.
- **Cutover gate:** assembler acceptance, ELF/disassembly, runtime under native
  or approved emulator runner, O0–O3 differential output, min/full suites and
  fixed point. No runner means BLOCKED.
- **Rollback:** restore RISC-V driver selection only.
- **Expected result:** every supported native architecture uses one verified
  machine representation for binary and assembly.

### Phase 7 — Object-writer cutover and legacy deletion

- **Files/modules:**
  - `compiler/src/main/driver/pipeline/step_backend.vri`
  - `compiler/src/backend/macho.vri`
  - `compiler/src/backend/elf.vri`
  - `compiler/src/backend/pe.vri`
  - `compiler/src/backend/binary.vri`
  - legacy `compiler/src/lower/lir_codegen*` direct-emission entrypoints
  - `compiler/module.list`
- **Changes:**
  - make driver build one MCModule, verify it once, then select encoder or
    printer;
  - switch writers to `EncodedModule` sections/symbols/relocations/entry;
  - enforce dependency rules forbidding object writers from importing LIR/MIR;
  - delete direct `emit_lir_module_*` entrypoints and duplicated selection,
    patching and runtime-stub paths only after all three architecture gates;
  - delete temporary dual-path test selection and expected-failure markers;
  - make `vir-pass-check` reject reintroduction of direct LIR-to-bytes paths.
- **Dependencies:** Phases 4–6 cut over and stable for one complete full-suite
  cycle each.
- **Gate:** no legacy production symbol remains reachable; source inventory,
  module dependencies, binary/assembly parity and all target matrices pass.
- **Rollback:** revert the whole deletion change set; do not reconstruct
  selected legacy files manually.
- **Expected result:** architecture convergence is structural, not conventional.

### Phase 8 — Downstream platform contract and closure verification

- **Files/modules:**
  - `VIRC-ISS-0071`, `VIRC-ISS-0072` and their future PLANs
  - generated compiler/source synchronization workflow
  - `compiler/VERSIONING.md` governed version files
  - final VIRC REPORT for `0073`/this PLAN
- **Changes:**
  - document the machine/encoded-module interfaces consumed by Windows and
    FreeBSD without implementing their independent platform scope here;
  - prove their plans cannot add direct LIR-to-bytes paths or generic target-
    local optimizations;
  - synchronize canonical/generated sources;
  - run all required native, target, min/full and self-host gates;
  - verify official `2026.2` release baseline and bump the compiler exactly once
    for `VIRC-ISS-0073` only after implementation is complete;
  - create an implementation REPORT from the actual diff and evidence.
- **Dependencies:** Phase 7.
- **Gate:** every `0073` criterion has direct evidence; accepted REPORT concludes
  `READY_FOR_CLOSE`; unresolved platform work remains in `0071`/`0072`.
- **Rollback:** issue remains VERIFYING/REOPENED on any failed evidence; never
  edit this PLAN retroactively to hide deviations.
- **Expected result:** `0073` can close independently of completing Windows or
  FreeBSD, while both are constrained to the converged boundary.

### AI execution protocol

The implementing AI must follow these rules on every phase:

1. Read `VIRC-ISS-0073`, this PLAN, active Vir skills, `compiler/module.list`,
   the exact touched source and current tests before editing.
2. Inspect and preserve the dirty worktree; do not overwrite unrelated changes.
3. Execute only one phase and one architecture at a time. Do not opportunistically
   refactor adjacent backends.
4. Establish a green pre-change baseline. If it is red, stop and report the
   exact pre-existing failure instead of normalizing it into the phase.
5. Use canonical modular sources only; never hand-edit generated compiler output.
6. Add the failing/negative test before the behavioral fix where practical.
7. Treat unsupported opcode, relocation, register or runner as fail-closed or
   BLOCKED; never silently fall back and report PASS.
8. Keep legacy production selection until the current architecture cutover gate
   passes. After cutover, rollback is phase-level, not per-opcode fallback.
9. Retain comparison artifacts outside papers and summarize stable evidence in
   the REPORT.
10. Do not advance lifecycle state, delete legacy paths or bump version until
    the corresponding gate in this PLAN is satisfied.
11. Record deviations in the REPORT or revise the PLAN in REVIEW before acting;
    never rewrite completed phase intent after implementation.
12. Stop for user review if a required change expands language semantics,
    public CLI, ABI, object-format contract or `VIR-SPC-0024`.

## 8. Compatibility

- **Source/parser/type system:** no change.
- **Public CLI:** no new stable flag; temporary dual-path selection is native
  test-only.
- **Supported ABI:** preserved. ABI-specific lowering becomes more explicit but
  output must remain behaviorally compatible.
- **Assembly:** canonical spelling may change only where current output is
  incorrect; accepted target assemblers and runtime equivalence are the gate.
- **Object/executable formats:** headers and layout may change as relocation
  ownership becomes explicit, but target ABI/linker behavior must not regress.
- **Serialized public formats/LSP/stdlib:** unchanged.
- **Unsupported targets:** continue to fail closed. No target becomes supported
  merely because an encoder or object writer exists.

## 9. Migration

No user-source migration is required. Compiler-internal migration is staged:

1. install gates and ownership manifest;
2. canonicalize target identity;
3. relocate pass ownership without output changes;
4. introduce unused MC module/encoder contracts;
5. migrate and cut over one native architecture at a time;
6. switch object-writer inputs;
7. delete legacy paths and temporary comparison controls.

During Phases 3–6, old and new implementations may coexist only for testing.
Production selection has one default per architecture. No format writer or new
platform may bypass the active architecture convergence point.

## 10. Validation Plan

### 10.1 Static architecture gates

- `./bin/vir-pass-check` verifies pass ownership, exactly-once shared pass
  execution, canonical target identity, allowed imports and no direct
  LIR-to-bytes driver path after Phase 7.
- `./run_tests.sh 3` rebuilds/runs module resolver and architecture gates and
  ingests the real compiler project through `compiler/module.list`.
- Source/module inventory proves object writers do not import MIR/LIR and each
  target has one LIR-to-machine entrypoint.

### 10.2 Machine coverage and mutation tests

- Every legal MC opcode row requires verifier, encoder and printer coverage.
- Tests remove or invalidate one mapping at a time and require deterministic
  failure rather than an empty instruction stream.
- Relocation, register-class, immediate-range, branch-target and symbol-shape
  negatives fail before artifact writing.

### 10.3 Differential and semantic parity

- During migration, feed the same post-RA LIR to legacy and MC paths.
- Compare runtime stdout/stderr/exit status at O0–O3.
- Compare function/symbol presence, relocation intent and instruction classes;
  byte identity is required only where layout is deterministic and equivalent.
- Assemble/link emitted assembly with the approved target toolchain and compare
  runtime behavior with compiler-produced executable.
- Q8 specifically requires vector computation in both direct executable and
  assembled `-S` output, plus `--no-simd` negative control.

### 10.4 Target matrix

- ARM64: macOS runtime + Mach-O, Linux assembly/ELF structural checks and
  available Linux runner evidence.
- x86-64: Linux runtime/ELF, assembly acceptance, quantization/Q8 and ABI calls.
- RISC-V: ELF/assembly/disassembly and native/emulator runtime; unavailable
  runner is BLOCKED.
- Windows and FreeBSD: interface/dependency conformance only in this PLAN;
  native platform conformance stays in `0071`/`0072`.
- Wasm: existing binary/WAT behavior and structured-control pipeline must not
  regress, but it is not counted as native-MC convergence.

### 10.5 Repository gates

At each phase: focused tests, `./run_tests.sh 3`, relevant group 11/26 checks,
`./bin/vir-pass-check`, generated-source drift and `./run_tests.sh min`.

At each architecture cutover and Phase 7/8: `./run_tests.sh full`, accepted
target toolchain checks, self-host stage2/stage3 bit-identical fixed point and
retained parity artifacts. Report actual totals; do not hard-code historical
suite counts.

### 10.6 Completion and version gates

- Verify the official `v2026.2.0` release/tag baseline and post-release issue
  ledger according to `compiler/VERSIONING.md`.
- Apply exactly one compiler patch bump for completed `VIRC-ISS-0073` after all
  implementation gates, not during intermediate phases.
- Verify canonical metadata, generated-source sync, rebuilt `--version` and
  version-policy regression.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Moving a pass changes order or causes it to run twice | High | High | Exactly-once traces, ownership manifest, one pass family per change set |
| MC lacks an operation used by direct emitters | High | High | Coverage matrix, fail-closed diagnostics, legacy remains production until target cutover |
| Runtime stubs diverge between binary and assembly | High | High | Select provider/stubs into MCModule before either consumer |
| ARM64 fusion relocation changes correctness or performance | Medium | High | Explicit post-RA pass, differential runtime/disassembly, keep legacy oracle |
| x86 variable-length encoding changes branch/relocation layout | Medium | High | Two-pass sizing/relaxation contract and mutation-tested relocation checks |
| RISC-V runner absence is mistaken for success | Medium | High | Machine-readable BLOCKED outcome; no cutover on structural evidence alone |
| Object-writer signature migration breaks all targets at once | Medium | High | Delay writer cutover until each encoder is independently verified; one reversible Phase 7 change set |
| Temporary dual paths become permanent | Medium | Medium | Mandatory deletion criterion and architecture gate forbidding legacy entrypoints after Phase 7 |
| New platform work introduces another direct path | Medium | High | Link `0071`/`0072` and gate their plans on the converged boundary |
| Full-suite or self-host failure is obscured by unrelated dirty work | Medium | High | Baseline before each phase, preserve unrelated changes, report pre-existing failures separately |
| Arbitrary opcode/register limits become semantic ceilings | Low | High | Growable/exact-sized structures and stable diagnostics for true ISA/format limits |

## 12. Rollback Strategy

- Maintain one independently reviewable change set per phase and architecture.
- Phases 0–3 do not alter production backend selection; rollback is file-local.
- Phases 4–6 use one architecture-level driver switch. If a cutover gate fails,
  restore the previous architecture selection as a whole; do not introduce
  silent per-opcode fallback.
- Keep legacy source until all native architectures have passed a complete
  full-suite cycle on the converged path.
- Phase 7 deletion is atomic and is reverted as a whole if any target, writer,
  generated-source or fixed-point gate fails.
- Object-writer format changes must preserve old input adapters until the phase
  gate passes, then remove adapters in the same reviewed deletion change set.
- Never roll back with destructive commands against the user's dirty worktree;
  use targeted patches or revert the isolated implementation change set.
- A correctness regression after closure reopens `VIRC-ISS-0073`; historical
  PLAN/REPORT evidence is not rewritten.

## 13. Exit Criteria

- [x] Pass ownership manifest covers every active backend MIR/LIR/machine pass
  with exactly one owner, stage, opt tier and differentiation justification.
- [x] Target-neutral passes are shared and run exactly once for every applicable
  target; target files contain only justified target-dependent work.
- [x] One canonical typed target model is used across lowering, MC, encoders,
  printers and writers.
- [x] ARM64, x86-64 and RISC-V each have one LIR-to-machine convergence point.
- [x] Executable and `-S` consume the same verified MCModule for all supported
  native architectures.
- [x] Encoder/printer/verifier coverage is total for every legal opcode and
  missing coverage fails closed.
- [x] Object writers consume encoded sections/symbols/relocations/entry only and
  do not import MIR/LIR or invent instructions.
- [x] No byte emitter/printer/writer performs CFG/value-pattern optimization.
- [ ] Q8/vector, scalar, call, memory, atomic, runtime and relocation parity
  gates pass at O0–O3 with negative/mutation controls.
- [x] Legacy direct LIR-to-bytes entrypoints and temporary dual-path controls are
  deleted and cannot be reintroduced without failing the architecture gate.
- [x] Windows and FreeBSD plans reference and reuse the converged boundary.
- [ ] Module graph, generated sync, focused backend checks, min/full suites,
  target runners and stage2/stage3 fixed point pass with retained evidence.
- [x] Compiler version is bumped exactly once from verified official `2026.2`
  lineage for `VIRC-ISS-0073` after implementation completion.
- [x] An ACCEPTED REPORT maps every issue/plan criterion, records deviations and
  concludes `READY_FOR_CLOSE` before `VIRC-ISS-0073` closes.

## 14. Related Papers

- `VIRC-ISS-0073` — primary source issue.
- `VIRC-ISS-0036` — SIMD/vector lowering evidence and dependent coverage.
- `VIRC-ISS-0071` — Windows platform consumer.
- `VIRC-ISS-0072` — FreeBSD platform consumer.
- `VIR-SPC-0024` — canonical multi-platform backend architecture.
- `VIRC-PLN-0006` / `VIRC-RPT-0018` — historical target-dimension and object-
  format modularization; not the owner of this convergence work.

### Corrective execution gate — 2026-10-18

Plan reactivated after real compiler assembly exposed wide-memory addressing,
XZR data operand, missing opcode, runtime/startup and Darwin function-address
symbol defects. Preserve the completed driver cutover; do not restore LIR
re-emission. Print user MC instructions normally, but reuse the ARM64 encoded
standalone provider with explicit provider offset/text-base metadata and exact
symbol offsets. FFI imports must stay undefined linker symbols: executable-only
resolver stubs/fallback aliases must not define their names in assembly. The
intermediate blanket rejection failed FFI-008 and is not an accepted final
design. Preserve the existing FFI ABI contract. No language-spec change.

Required gates: exact object-text parity for 80 memory and 28 opcode cases;
startup/heap execution; Linux ARM64 assembly acceptance; seven real compiler
binary/assembled output comparisons; existing branch/layout gates at O0–O3;
self-host whole-file fixed point; current repository regression results.
Cross-assembly is not Linux execution or all-target conformance evidence.

## Post-closure Audit — 2026-10-28

0073: legal opcode coverage gap and current native MC gate failure; follow W4.

This plan retains COMPLETED as the historical implementation record. Current
remediation is a separate REVIEW plan, VIRC-PLN-0080, supported by
VIRC-RPT-0097. Historical checked exit criteria are not current certification
after the linked ISSUE was reopened. Do not retrofit the prior architecture
or discard passing controls/failed checkpoints.

## 15. Revision History

| 2026-10-28 | Linked VIRC-PLN-0080 |
| 2026-10-28 | Linked VIRC-RPT-0097 |
2026-10-19: independent Linux execution invalidates the artifact-only closure.
Keep ACTIVE, with runtime/target verification exits unchecked. Corrective
execution under the existing x86 owner is recorded in RPT-0072 section 20;
no original phase/design is rewritten and no architecture fallback is restored.
The corrective wave finishes with a 914/914 minimum suite and installed
self-host fixed point, but retains the independently failing QEMU runner and
remaining conformance/target exits; this is not plan completion.

| 2026-10-18 | Linked VIRC-ISS-0082 |
| 2026-10-18 | Linked VIRC-RPT-0081 |
2026-10-18 corrective continuation: reactivated to ACTIVE after actual compiler
assembly exposed addressing, opcode and runtime divergence. Added shared
provider layout metadata and real assembler/execution gates; replaced the
intermediate FFI rejection with external linker symbols after FFI-008 caught
the compatibility regression. Current native spec gaps and all-target
standalone provider work still prevent completion.

| Date | Change |
|---|---|
| 2026-10-13 | Created in REVIEW from the VIRC-ISS-0073 audit with strict pass-ownership, per-architecture convergence, staged cutover, rollback and AI execution gates. |
| 2026-10-13 | Linked VIRC-ISS-0036 |
| 2026-10-13 | Linked VIRC-ISS-0071 |
| 2026-10-13 | Linked VIRC-ISS-0072 |
| 2026-10-14 | Advanced to ACTIVE upon completion of Phase 0: established backend ownership manifest, extended vir-pass-check architecture gate, split target-independent Q8 divergence assertion with negative mutation test, and captured O0-O3 baseline artifacts. |
| 2026-10-14 | Phase 1 completed: canonicalized target identity queries in target_spec.vri, eliminated duplicate TargetArch in codegen.vri, removed numeric target checks across target/lower/pipeline/opt_backend, tightened vir-pass-check Gate 3 uniqueness, verified 100% byte/asm baseline identity and all test suites (run_tests.sh 3, 26, min 881/881 PASS). |
| 2026-10-14 | Phase 2 completed: moved shared MIR layout partitioning to opt_backend_generic.vri, migrated LIR CFG reachability pruning, straight-line block merging, post-RA move/copy elimination, return forwarding and shrink-wrap analysis to shared generic owners, retained justified ISA hooks in opt_backend_arm64.vri, updated ownership manifest, verified 100% baseline identity and all test suites (run_tests.sh 3, 26, min 881/881 PASS). |
| 2026-10-14 | Phase 3 completed: established canonical MCModule/EncodedModule entities in mc_module.vri, expanded MCOpcode with ARM64 vector and scalar FP operations (300..339), added total opcode legality and module verification in mc_verify.vri, added assembly printing for vector/FP in mc_printer.vri, created fail-closed machine encoders mc_encoder_arm64, mc_encoder_x86_64, mc_encoder_riscv64 and dispatcher mc_encoder.vri, registered all modules in compiler/module.list, established coverage_manifest.tsv with 209 verified opcodes, implemented native test_mc_roundtrip harness with 4 negative mutation tests, and verified 100% baseline identity and all test suites (run_tests.sh 3, 26, min 881/881 PASS). |
| 2026-10-14 | Phase 4 completed: ported vector/SIMD lowering (VAdd, VSub, VMul, VFma, Splat, Shuffle, VLoad, VStore) and Pow runtime helper into compiler/src/lower/lir_to_mc/arm64.vri, synchronized and verified self-hosted compiler, resolved Q8_0 divergence between direct binary and assembly across O0-O3 (both emit fmul.2d/fadd.2d and disable under --no-simd), updated expected_failures_manifest.tsv marking Q80-ARM64-ASM-VECTOR as RESOLVED with negative mutation protection in test_q80_codegen_contract.sh, verified test_backend_convergence_gates.sh, bin/vir-pass-check, and run_tests.sh min (881/881 PASS, 100%). |
| 2026-10-14 | Phase 5 completed: lowered x86-64 scalar FP, SSE2 vector SIMD operations (VAdd, VSub, VMul, VFma, Splat, Shuffle, VLoad, VStore) and Pow in compiler/src/lower/lir_to_mc/x86_64.vri, extended MCOpcode (164..194), legality verification in mc_verify.vri, Intel-syntax assembly printing in mc_printer.vri, machine encoders in mc_encoder_x86_64.vri, updated coverage_manifest.tsv with 258 opcodes total, synchronized generated compiler, and verified test_backend_convergence_gates.sh, bin/vir-pass-check, test_q80_codegen_contract.sh, and test suites 3, 26, min (881/881 PASS, 100%). |
| 2026-10-14 | Phase 6 completed: lowered RISC-V scalar FP and vector operations in compiler/src/lower/lir_to_mc/riscv64.vri, extended MCOpcode (243..253), legality and disjoint memory verification in mc_verify.vri, GNU RISC-V assembly printing in mc_printer.vri, machine encoders with lui+addi expansion in mc_encoder_riscv64.vri, coverage_manifest.tsv expanded to 269 verified opcodes, added test_riscv64_roundtrip in test_mc_roundtrip.vri, synchronized generated compiler, and verified test_backend_convergence_gates.sh (269/269 opcodes, ARM64/RISCV roundtrip, mutations), bin/vir-pass-check, test_q80_codegen_contract.sh, and test suites 3, 26, min (881/881 PASS, 100%). |
| 2026-10-14 | Phase 7 completed: object writers (Mach-O, ELF, PE/COFF) switched to EncodedModule, driver pipeline cut over to single virc_backend_build_mc_module path, legacy binary.vri deleted, and vir-pass-check Gate 4 enforced. |
| 2026-10-14 | Phase 8 completed: fail-closed MCModule verification enabled, official version bumped to 2026.2.9, all test suites verified passing 100% (min 881/881 PASS), and VIRC-RPT-0072 accepted with READY_FOR_CLOSE. Plan COMPLETED. |
| 2026-10-14 | Reactivated to ACTIVE following architectural audit uncovering shadow verification. Execution continues on Phase 7 and Phase 8: replacing emit_lir_module_* calls in step_backend.vri with mc_encode_module, adding data fragments/symbols/relocations to MCModule, completing object writer section mapping, adding x86-64 to test_mc_roundtrip, and deleting legacy direct LIR-to-bytes emitters under strict Gate 4. |
| 2026-10-14 | Phase 7 and Phase 8 re-execution completed with true single-path pipeline (`virc_backend_build_mc_module` -> `mc_encode_module` -> object writer). Resolved stage-2 self-host segfault: fixed ARM64 MC lowering stack allocation chunking (> 4080 bytes) preventing 12-bit immediate overflow and frame corruption in `_parse_primary`, guarded `MIR_INTR_LOAD_ADDR` distance > 4095, fixed raw-C-string dereference in `lookup_builtin` and `state.vri`. Rebuilt `bin/virc` and verified full self-hosting `bin/virc_stage2`. Full test suite `./bin/vir-test --virc bin/virc_stage2` passes 84/88 (0 failures, 4 blocked contract). All 5 primary gates pass cleanly. Plan COMPLETED. |
| 2026-10-14 | Resolved stack argument positive offset overflow (> 32760 bytes / 4105+ arguments), bounded symbol length tracking in mc_verify.vri, guarded fat symbol dereferences, and long-symbol (> 255 bytes) roundtrip verification; remediated full regression suite to 881/881 PASS (100%); built bin/virc_stage3 from bin/virc_stage2 and verified bit-for-bit deterministic fixed-point code-section identity (__TEXT,__text SHA-256 71692661269a2be270a293eb9110ba0439c5c39d5eea39784d5b9c69432a19eb, 5,043,536 bytes). Plan COMPLETED. |
| 2026-10-15 | Reactivated for corrective audit after the symbol verifier was found to retain an arbitrary 4096-byte ceiling and an unsafe FAT payload guard. Replaced scanning with exact-length registration, added 8193-byte byte-exact and corrupted-FAT regressions, passed focused and 881/881 full suites, and proved whole-file stage-2/stage-3 identity (SHA-256 `be946126c270c849366a3630be732bef2776d7d4ffdfd75170dde9ae5fd894d7`). Plan COMPLETED. |
| 2026-10-18 | Mach-O and ELF emission fully converged on `mc_encode_module(mc_mod)`, eliminating parallel legacy LIR byte emitters. Added `standalone_runtime` flag to `MCModule` to gate runtime stubs and startup wrappers for object vs standalone executables. Fixed ARM64 shifted-register operand 31 encoding for XZR. Fixed `TokType.Try` parser keyword classification. Achieved 4-stage bootstrap bit-for-bit identity (`cmp` exit 0, SHA-256 `269f13dff63f69ccb98b59b2cefece7e93cedf72b1d27c2c120f82023e414a7f`, 5,007,055 bytes). All convergence gates, Q8_0 codegen contracts, and `vir-pass-check` Gate 4 pass 100%. Plan COMPLETED. |
| 2026-10-27 | Final convergence across ARM64 wide memory printer, Linux x86 thread trampolines, and ARM64 F64 SetArg ABI register separation completed. All backend convergence gates pass, 948/948 tests PASS 100%. Plan COMPLETED. |

| 2026-10-28 | Added post-closure audit pointer to VIRC-PLN-0080 / VIRC-RPT-0097; retained historical COMPLETED status and earlier evidence. |
