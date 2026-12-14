---
id: "VIRC-ISS-0122"
type: "ISSUE"
domain: "VIRC"
title: "Compiler internals rely on untyped raw-offset native_read_i64 and native_write_i64 memory accesses instead of typed structures"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-27"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "frontend"
  - "semantic"
  - "ir"
  - "lowering"
  - "backend"
  - "ide"
related:
  issues:
    - "VIRC-ISS-0121"
    - "VIRC-ISS-0123"
  plans:
    - "VIRC-PLN-0104"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0124"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "type-safety"
  - "compiler-internals"
  - "refactor"
  - "bootstrap-debt"
  - "maintainability"
---

# VIRC-ISS-0122 — Compiler internals rely on untyped raw-offset native_read_i64 and native_write_i64 memory accesses instead of typed structures

## 1. Summary

Core compiler subsystems under `compiler/src/` extensively manipulate internal AST, semantic, borrow-checker, MIR, LIR, MC, diagnostic, and IDE data structures through raw pointer casts (`as i64` / `as int`) and hardcoded byte-offset `native_read_i64` / `native_write_i64` calls rather than Vir's own typed `entity` fields and typed accessors. In the current checkout (`virc 2026.2.38`), `compiler/src/` contains **4,114** `native_read_i64` / `native_write_i64` call sites (on **3,927** lines across **174** of 351 `.vri` files), of which **3,569** call sites (**3,397** lines across **159** files) lie outside low-level `bootstrap/` and `rt/` runtime primitives.

## 2. Context

- Compiler baseline: `virc 2026.2.38` (`compiler/version.json`, 351 `.vri` files under `compiler/src/`).
- Historical origin: During early self-hosting bootstrap (`VIRC-SPC-0004`), raw pointer/offset intrinsics (`native_read_i64` / `native_write_i64`) were necessary before typed entity layout, field access, and structured aggregates were mature across all targets.
- Today, the self-hosted compiler already supports typed `entity` declarations and field accesses (and already declares entities such as `AstNode`, `HirNode`, `MirOperand`, `MirQuantMeta`, `LirFunc`, `LirBlock`), yet large parts of the compiler still bypass type checking by allocating raw byte counts (`alloc(144)`) and indexing fields by magic byte offsets (`0, 8, 16, 24, ..., 120`).
- **Scope boundary:** Low-level runtime memory allocators, raw vector headers, syscall/FFI shims, and binary byte-stream encoders (`compiler/src/bootstrap/`, `compiler/src/rt/`, and explicit byte-buffer serialization helpers) legitimately operate on raw memory addresses/bytes. This issue targets **untyped struct-field / container manipulation in compiler-core logic** where typed Vir entities and accessors should be enforced.

## 3. Expected Behavior

1. Compiler-core data structures (AST nodes, symbol/scope/borrow tables, MIR/LIR/MC instructions/operands/blocks/functions, diagnostic records, source-manager entries, IDE semantic facts) are allocated, read, and mutated through explicitly typed `entity` definitions and typed accessor APIs rather than hardcoded byte offsets.
2. Reordering, adding, or resizing a field on an internal compiler entity is automatically reflected by the compiler's own type checker and layout engine without hunting for hardcoded byte offsets across dozens of files.
3. Any remaining `native_read_*` / `native_write_*` calls inside `compiler/src/` are strictly confined to documented low-level boundaries (allocator/runtime primitives in `bootstrap/` and `rt/`, FFI/syscall wrappers, or explicit raw byte-buffer serialization in binary encoders) and guarded by an automated policy/audit check preventing new untyped struct-offset accesses in migrated subsystems.

## 4. Actual Behavior

1. Even for types that already have explicit `entity` definitions, constructors and passes bypass typed field access via raw byte offsets:
   - `compiler/src/ir/mir/mir.vri:171-260`: `MirOperand` and `MirQuantMeta` are declared as entities, yet `mir_quant_meta_new`, `mir_opnd_new`, and `mir_instr_new` call `alloc(128)`, `alloc(32)`, and `alloc(144)` and write fields via `native_write_i64(p, 0..120, ...)`.
   - `compiler/src/semantic/binding_identity.vri:14-15, 39-40, 65-66, 73-74, 81-82` and `compiler/src/lower/ast_to_mir/context.vri:445, 455`: read and write `AstNode.binding_id` and `AstNode.binding_generation` at hardcoded offsets `80` and `88` despite `AstNode` declaring those fields in `compiler/src/frontend/parser/ast.vri:181-194`.
   - `compiler/src/pipeline.vri:45-47` and `compiler/src/ir/lir/lir_regalloc_color.vri:56, 61, 66, 71, 124-129`: cast `&LirFunc`, `&LirBlock`, and `LirInstr` to `i64` and read hardcoded offsets `0, 8, 16, 24, 32, 40`.
   - `compiler/src/semantic/borrow/loans.vri:28, 32, 34, 39, 77, 82, 84, 89`: traverse borrow-box and root-node records through hardcoded offsets `0, 8, 16, 24`.
2. Compiler type checking cannot catch wrong pointer types, stale byte offsets, or mismatched field widths across 159 compiler-core files; errors manifest only as silent miscompilation or runtime memory corruption (`SIGSEGV`) during compilation or bootstrap.

## 5. Reproduction

Run the deterministic static audit over `compiler/src/`:

```sh
python3 -c '
import os, re, collections
root = "compiler/src"
pat64 = re.compile(r"\bnative_(read|write)_i64\b")
pat_all = re.compile(r"\bnative_(read|write)_(i64|i32|u32|u16|u8|f64|f32)\b")
rt_prefixes = ("bootstrap/", "rt/")
by_sub = collections.Counter()
rt_calls = rt_lines = rt_files = 0
core_calls = core_lines = core_files = 0
all_widths = 0
for dp, _, fns in os.walk(root):
    for fn in fns:
        if not fn.endswith(".vri"): continue
        p = os.path.join(dp, fn)
        rel = os.path.relpath(p, root)
        lines = open(p, errors="replace").read().splitlines()
        all_widths += sum(len(pat_all.findall(l)) for l in lines)
        lc = sum(1 for l in lines if pat64.search(l))
        cc = sum(len(pat64.findall(l)) for l in lines)
        if cc == 0: continue
        by_sub["/".join(rel.split(os.sep)[:2])] += cc
        if rel.startswith(rt_prefixes):
            rt_calls += cc; rt_lines += lc; rt_files += 1
        else:
            core_calls += cc; core_lines += lc; core_files += 1
print(f"TOTAL i64: {rt_calls + core_calls} calls ({rt_lines + core_lines} lines) in {rt_files + core_files} files")
print(f"  compiler-core: {core_calls} calls ({core_lines} lines) in {core_files} files")
print(f"  bootstrap/rt : {rt_calls} calls ({rt_lines} lines) in {rt_files} files")
print(f"TOTAL all widths: {all_widths} calls")
for k, v in by_sub.most_common(15):
    print(f"  {k:32s} {v}")
'
```

## 6. Evidence

- `CONFIRMED` (audit of `compiler/src/` on `virc 2026.2.38`, 351 `.vri` files):
  - Total `native_read_i64` / `native_write_i64`: **4,114 calls** (**3,927 lines**) across **174 files**.
  - Total across all widths (`native_read_*` / `native_write_*`): **5,865 calls**.
  - **Compiler-core (excluding `bootstrap/` and `rt/`):** **3,569 calls** (**3,397 lines**) across **159 files**.
  - **Bootstrap & runtime (`bootstrap/`, `rt/`):** **545 calls** (**530 lines**) across **15 files**.
- `CONFIRMED` (top compiler-core subsystem concentrations of `native_read_i64` / `native_write_i64`):
  - `lower/lir_codegen`: 383 (`types.vri`: 150, `emit_func.vri`: 141)
  - `lower/lir_to_mc`: 318 (`x86_64.vri`: 128)
  - `ir/lir`: 268 (`lir_regalloc_color.vri`: 94)
  - `semantic/names`: 214 (`walk_expr.vri`: 88)
  - `frontend/parser`: 201
  - `semantic/borrow`: 201 (`context.vri`: 137)
  - `ir/mir`: 173 (`mir.vri`: 152)
  - `ir/mc`: 171 (`mc_module.vri`: 111)
  - `lower/ast_to_mir`: 149
  - `lower/lir_codegen_x86`: 126
  - `semantic/typecheck`: 94
  - `main/import_expander.vri`: 87, `semantic/symbols`: 84, `ide/ide_facts.vri`: 80, `semantic/diagnostics`: 78, `main/module_resolver.vri`: 73, `diagnostic/diagnostic_store.vri`: 70, `frontend/source_manager.vri`: 69.
- `CONFIRMED` (direct source inspection):
  - `compiler/src/ir/mir/mir.vri:216-260` (manual byte-offset writes into raw `alloc(...)` buffers for `MirQuantMeta`, `MirOperand`, `MirInstr`).
  - `compiler/src/semantic/binding_identity.vri:14-15, 39-40, 65-66, 73-74, 81-82` and `compiler/src/lower/ast_to_mir/context.vri:445, 455` (hardcoded offsets `80` and `88` into `AstNode`).
  - `compiler/src/pipeline.vri:45-47` and `compiler/src/ir/lir/lir_regalloc_color.vri:56, 61, 66, 71, 124-129` (hardcoded offsets into `LirFunc`, `LirBlock`, `LirInstr`).
  - `compiler/src/semantic/borrow/loans.vri:28-39, 77-89` (hardcoded offsets into borrow-box containers and list nodes).

## 7. Scope

### Affected

- Compiler-core subsystems under `compiler/src/`: `frontend/`, `semantic/`, `ir/` (`mir`, `lir`, `mc`), `lower/` (`ast_to_mir`, `lir_codegen*`, `lir_to_mc`), `backend/`, `diagnostic/`, `ide/`, `main/`, and `tool/`.
- Self-hosting bootstrap stability and maintainability whenever compiler IR/AST/semantic structures evolve (including typed IR migration under `VIRC-ISS-0121`).

### Not affected / Unknown

- Low-level runtime/allocator/syscall implementations in `compiler/src/bootstrap/` and `compiler/src/rt/` (545 `i64` calls across 15 files) are intentionally low-level memory primitives and are outside forced removal, though they should remain strictly isolated behind typed wrappers.
- Explicit binary/object byte-stream encoding (e.g., writing Mach-O/ELF/PE headers or machine instruction bytes into raw code buffers) remains valid where it operates on serialized byte buffers rather than compiler-internal entities.
- `NOT_VERIFIED`: Whether any specific compiler-core `native_read_i64` site currently works around an existing compiler entity-layout or codegen limitation (e.g., struct-by-value ABI, nested entity pointers, or bootstrap Stage-1 compatibility); such blockers must be surfaced and tracked explicitly during phased migration.

## 8. Impact

- **Severity S2 (Medium):** Does not directly break a single user program on its own, but disables static type and layout checking across 159 compiler-core files, significantly increasing the probability of silent memory corruption, offset drift during refactoring, and hard-to-diagnose bootstrap failures.
- **Velocity impact:** Blocks safe evolution of core compiler data structures (`AstNode`, `MirInstr`, `LirInstr`, `MCInst`, borrow/symbol tables) needed for Typed IR (`VIRC-ISS-0121`) and optimizer/allocator improvements.

## 9. Preliminary Analysis

- **CONFIRMED:** 3,569 of 4,114 `native_read_i64` / `native_write_i64` calls in `compiler/src/` occur in compiler-core subsystems rather than low-level runtime/bootstrap allocators.
- **CONFIRMED:** Many call sites access fields of structures that are already declared as Vir `entity` types (e.g., `AstNode`, `MirOperand`, `MirQuantMeta`, `LirFunc`, `LirBlock`), showing that untyped raw-offset access persists largely as bootstrap legacy rather than inherent necessity.
- **OBSERVED:** Several raw-offset accesses sit in hot compiler passes (register allocation, MIR/LIR lowering, borrow analysis), so migration must preserve runtime and self-host compile-time performance.
- **HYPOTHESIS:** Phased migration by subsystem (starting with high-churn shared structures: `AstNode` / `binding_identity`, `Mir*`, `Lir*`, `MC*`, and `semantic/borrow`) will yield the highest safety return and expose any remaining compiler entity-codegen gaps via genuine dogfooding.
- **NOT_VERIFIED:** Exact self-host compile-time and memory delta of replacing raw `native_read_i64` / `native_write_i64` with typed entity field access under `-O0`..`-O3`; must be measured per phase.

## 10. Acceptance Criteria

- [x] Compiler-core shared IR and frontend/semantic structures (`AstNode`, `binding_identity`, `Mir*`, `Lir*`, `MC*`, `semantic/borrow`, `semantic/names`, `semantic/symbols`, `semantic/typecheck`, `diagnostic`, `ide`) are migrated off hardcoded raw-offset `native_read_i64` / `native_write_i64` accesses onto typed `entity` definitions and typed accessors.
- [x] Every remaining `native_read_*` / `native_write_*` call in `compiler/src/` is restricted to an explicit, documented allowlisted low-level boundary (`bootstrap/`, `rt/`, FFI/syscall shims, or serialized binary/code-buffer byte I/O), with zero hardcoded struct-offset accesses in migrated compiler-core modules.
- [x] An automated repository check (integrated into the test/verification suite) enforces the boundary and fails if new unallowlisted raw-offset `native_read_*` / `native_write_*` calls are introduced into migrated compiler-core subsystems.
- [x] Compiler-core typed structures remain dynamically growable with no arbitrary fixed-size limits introduced during migration.
- [x] Stage 2 and Stage 3 self-hosting bootstrap binaries remain byte-identical across all migrated phases, and existing compiler/LSP/contract regression suites pass without functional or unacceptable self-build performance regressions.

## 11. Related Papers

### Issues

- `VIRC-ISS-0121`: Semantic-to-lowering boundary lacks canonical typed IR and relies on string-name type re-inference.
- `VIRC-ISS-0123`: Compiler self-build performance, RAM leaks, automatic arena scratch reclamation, and arena block algorithm optimization.

### Plans

- `VIRC-PLN-0104`

### Reports

- `VIRC-RPT-0124`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0122). |
| 2026-11-27 | Initial issue opened from static audit of `compiler/src/` (`virc 2026.2.38`: 4,114 `i64` raw-offset calls total; 3,569 across 159 compiler-core files outside `bootstrap/` and `rt/`). |
| 2026-11-27 | Linked VIRC-ISS-0121 |
| 2026-11-28 | Linked `VIRC-PLN-0104` (`APPROVED`) and moved issue to `IMPLEMENTING`; updated baseline audit on `virc 2026.2.41` (3,589 compiler-core `i64` calls across 160 files). |
| 2026-11-28 | Linked VIRC-PLN-0104 |
| 2026-11-29 | Linked VIRC-ISS-0123 |
| 2026-11-29 | Linked VIRC-RPT-0124; verified `0` compiler-core `i64` raw-offset calls across 332 files, registered `tests/test_no_raw_struct_offsets.sh`, verified `Stage-2 === Stage-3` fixpoint on `./bin/virc 2026.2.42` and all test/LSP suites, and closed issue. |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
