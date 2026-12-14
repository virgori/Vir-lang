---
id: "VIRC-ISS-0121"
type: "ISSUE"
domain: "VIRC"
title: "Semantic-to-lowering boundary lacks canonical typed IR and relies on string-name type re-inference"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-27"
updated: "2026-12-10"
owners:
  - "compiler"
components:
  - "semantic"
  - "hir"
  - "ast-to-mir"
  - "type-system"
  - "lowering"
related:
  issues:
    - "VIR-ISS-0023"
    - "VIR-ISS-0025"
    - "VIRC-ISS-0033"
    - "VIRC-ISS-0095"
    - "VIRC-ISS-0119"
    - "VIRC-ISS-0122"
    - "VIRC-ISS-0126"
    - "VIRC-ISS-0131"
    - "VIRC-ISS-0133"
    - "VIRC-ISS-0134"
  plans:
    - "VIR-PLN-0016"
    - "VIRC-PLN-0113"
  reports:
    - "VIRC-RPT-0140"
supersedes: null
superseded_by: null
tags:
  - "typed-ir"
  - "type-safety"
  - "lowering"
  - "miscompilation"
  - "architecture"
---

# VIRC-ISS-0121 — Semantic-to-lowering boundary lacks canonical typed IR and relies on string-name type re-inference

## 1. Summary

The active compiler pipeline (`virc 2026.2.38`) does not transmit resolved semantic types across the Semantic Analysis → Lowering boundary via a canonical typed IR (or binding/node-keyed `TypeId` map). Instead, `ast_to_mir` re-infers expression, variable, operator, generic, and quantized-tensor types using ad-hoc string comparisons and name-keyed lookup tables (`infer_expr_type_name`, `g_var_type_hash`, `g_program_var_type_hash`). This architectural gap is the recurring root cause behind silent miscompilations where unrelated identifier names pollute operator lowering (as seen across `VIRC-ISS-0033`, `VIRC-ISS-0095`, and the open regression `VIRC-ISS-0119`).

## 2. Context

- Compiler baseline: `virc 2026.2.38` (`compiler/version.json`, self-hosted macOS ARM64 binary).
- Authoritative architecture specs: `VIR-SPC-0001` / `VIR-SPC-0003` describe the canonical multi-stage compiler pipeline (`AST → Semantic Analysis → HIR/MIR → LIR → Codegen`).
- In the current driver:
  - `compiler/src/main/driver/pipeline/step_semantic.vri` (`virc_step_semantic`) invokes `semantic_run(ast, verbose)` and returns only an error count.
  - `compiler/src/main/driver/pipeline/step_lower.vri` (`virc_step_lower`) passes raw `&AstNode` directly into `compile_pipeline`.
  - `compiler/src/pipeline.vri:59` sets `var g_use_hir_pipeline: int = 0`, bypassing HIR on the default path. Even on the optional HIR path (`compiler/src/lower/ast_to_hir.vri:26-85`), `hir_new(HirKind.*, 0)` leaves `HirNode.type_id` permanently `0`.
- Although `compiler/src/semantic/binding_identity.vri` already assigns per-declaration `binding_id` / `binding_generation` and `compiler/src/lower/ast_to_mir/context.vri:441-460` introduced a partial `g_lower_binding_types` side vector, lowering continues to depend on flat name-keyed type tables and string-based expression inference.

## 3. Expected Behavior

1. Semantic analysis resolves and owns the canonical `TypeId` (and structured type metadata: primitive width/signedness, string/slice/array/entity/enum layout, generic instantiations, tensor dtype/shape/quantization descriptors, callable signatures) for every declaration, binding, expression, and operator in a validated program.
2. The official AST → HIR → MIR → LIR chain remains mandatory. Semantic side-tables keyed by resolved `NodeId` / `BindingId` supply canonical `TypeId` facts to actual normalized per-function Typed HIR before MIR lowering; each stage carries those resolved facts losslessly. Per-function streaming reduces live IR without bypassing HIR.
3. Lowering dispatches operators (`+`, `==`, casts, numeric/float/string/tensor operations), field accesses, calls, and allocations strictly from resolved `TypeId` / `BindingId` facts and **never** re-infers types by looking up bare identifier strings in flat/program-wide hash tables or parsing textual type names.
4. Unrelated entity field names, local variable names in other functions, or cross-module identifiers can never pollute operator or expression lowering in any function (including stdlib/runtime internals).
5. Any missing semantic type fact at the lowering boundary fails closed with an explicit internal compiler diagnostic rather than silently defaulting to integer or string lowering.

## 4. Actual Behavior

1. Default compilation skips HIR (`g_use_hir_pipeline = 0`) and lowers raw `AstNode` directly via `compiler/src/lower/ast_to_mir/`.
2. `ast_to_mir` re-computes types from scratch during lowering using textual type names and flat identifier tables:
   - `compiler/src/lower/ast_to_mir/context.vri:1075-1078` still executes `set_program_var_type(field_name, field_t)` for entity fields, inserting unqualified field names into `g_program_var_type_hash`, which `reset_var_type_scope()` (`context.vri:419-437`) copies into every function's `g_var_type_hash`.
   - `compiler/src/lower/ast_to_mir/expr_ops.vri:121-124` calls `infer_expr_type_name(left)` and `infer_expr_type_name(right)` and checks string predicates (`is_string_type_name`, `is_float_type_name`, `is_flux_type_str`) to choose integer arithmetic vs string concatenation / float ops.
   - `compiler/src/lower/ast_to_mir/context.vri:47-85` (`quant_meta_from_type(type_name: string)`) re-parses quantized tensor codec, bits, shape, stride, and alignment from textual type strings during lowering.
   - `compiler/src/lower/ast_to_mir/layout/type_infer.vri:14-76` (`generic_substitute_type`) performs lexical word-by-word string substitution on type strings.
3. Point fixes scoped to individual leaks (`VIRC-ISS-0033`, `VIRC-ISS-0095`) do not eliminate the underlying string-name inference mechanism, allowing the same miscompilation class to recur (`VIRC-ISS-0119`).

## 5. Reproduction

Inspect the active lowering boundary and count string-based type re-inference sites in the current checkout:

```sh
python3 -c '
import os, re
root = "compiler/src/lower/ast_to_mir"
for sub in ["", "layout"]:
    d = os.path.join(root, sub)
    for fn in sorted(os.listdir(d)):
        p = os.path.join(d, fn)
        if not os.path.isfile(p): continue
        txt = open(p).read()
        a = len(re.findall(r"\binfer_expr_type_name\b", txt))
        b = len(re.findall(r"\b(get_var_type|set_var_type|set_program_var_type|g_var_type_hash|g_program_var_type_hash)\b", txt))
        c = len(re.findall(r"\b(is_string_type_name|is_float_type_name|is_flux_type_str)\b", txt))
        if a or b or c:
            print(f"{os.path.relpath(p, root):28s} infer={a} var_tbl={b} str_pred={c}")
'
```

For runtime miscompilation reproduction caused directly by this boundary defect, see the 6-line reproducer in `VIRC-ISS-0119` (`entity Foo: raw: string end.` colliding with an integer local `raw` in another function) and the 12-line reproducer in `VIRC-ISS-0095`.

## 6. Evidence

- `CONFIRMED` (`compiler/src/pipeline.vri:59, 348-354`): `g_use_hir_pipeline` defaults to `0`, and the default path lowers directly through `ast_to_mir`.
- `CONFIRMED` (`compiler/src/lower/ast_to_hir.vri:26-85`): Every `HirNode` allocated in `ast_to_hir_expr` passes `type_id = 0` to `hir_new`.
- `CONFIRMED` (`compiler/src/lower/ast_to_mir/context.vri:419-437, 1075-1078`): `set_program_var_type(field_name, field_t)` populates `g_program_var_type_hash` with unqualified entity field names, and `reset_var_type_scope()` seeds every function's `g_var_type_hash` from `g_program_var_type_names`.
- `CONFIRMED` (direct scan of `compiler/src/lower/ast_to_mir/` on `virc 2026.2.38`):
  - `infer_expr_type_name`: **59** references across 8 files (`stmt.vri`: 19, `layout/type_infer.vri`: 17, `calls.vri`: 9, `expr_ops.vri`: 6, `expr.vri`: 5, `builder.vri`: 1, `context.vri`: 1, `layout/field_layout.vri`: 1).
  - Flat/name-indexed variable type tables (`get_var_type`, `set_var_type`, `set_program_var_type`, `g_var_type_hash`, `g_program_var_type_hash`): **67** references across 10 files (`stmt.vri`: 23, `context.vri`: 22, `calls.vri`: 6, `expr.vri`: 4, `layout/type_infer.vri`: 4, `builder.vri`: 3, `layout/field_layout.vri`: 2, `expr_ops.vri`: 1, `func.vri`: 1, `layout/enum_names.vri`: 1).
  - String-based type predicates (`is_string_type_name`, `is_float_type_name`, `is_flux_type_str`): **70** references across 6 files (`expr_ops.vri`: 32, `stmt.vri`: 18, `layout/type_infer.vri`: 10, `calls.vri`: 6, `expr.vri`: 3, `builder.vri`: 1).
- `CONFIRMED` (`compiler/src/lower/ast_to_mir/context.vri:47-85` and `layout/type_infer.vri:14-76`): Quantized tensor metadata parsing and generic type substitution in lowering still operate on string representations.
- `CONFIRMED` (`VIRC-ISS-0033`, `VIRC-ISS-0095`, `VIRC-ISS-0119`): Three separate S1 miscompilation issues stem from name-based type state leaking across scopes during lowering.

## 7. Scope

### Affected

- Semantic analysis output contract (`compiler/src/semantic/types/`, `infer/`, `typecheck/`, `binding_identity.vri`).
- Intermediate representation boundary (`compiler/src/ir/hir/`, `compiler/src/lower/ast_to_hir.vri`, `compiler/src/lower/hir_to_mir.vri`, `compiler/src/pipeline.vri`).
- MIR lowering (`compiler/src/lower/ast_to_mir/**`), including operator dispatch, call/method/UFCS lowering, generic specialization, field access, and tensor/quantized lowering.
- All targets (`macos-arm64`, `linux-arm64`, `linux-x86_64`, `windows-*`, `wasm`, `riscv64`) that consume MIR produced by this lowering front boundary.

### Not affected / Unknown

- Lexer and surface parser syntax (`compiler/src/frontend/lexer/`, `parser/`) are unaffected unless AST/HIR node metadata slots are extended.
- Machine-code encoders (`mc_encoder_*.vri`) and binary emitters (`macho.vri`, `elf.vri`, `pe.vri`) are downstream of MIR/LIR and unaffected except where typed lowering corrects wrong intrinsic selection.
- `NOT_VERIFIED`: Whether `vir-lsp` (`compiler/src/ide/ide_semantic.vri`) can directly share the same canonical typed table without separate semantic queries; evaluate during planning.

## 8. Impact

- **Severity S1 (High):** Architectural correctness defect class capable of turning valid Vir programs (including stdlib/runtime internals) into silently miscompiled executables that segfault or compute wrong results whenever unrelated symbols share a spelling.
- **Maintenance drag:** Every new type construct (quantized tensors, packed entities, enums, generics, methods, UFCS) must duplicate type-parsing logic in both Semantic Analysis and `ast_to_mir`, multiplying divergence bugs.

## 9. Preliminary Analysis

- **CONFIRMED:** Semantic analysis and lowering currently maintain disconnected type representations; lowering reconstructs types via identifier-name tables and string matching rather than consuming resolved semantic `TypeId`s.
- **CONFIRMED:** `AstNode` already carries `binding_id` / `binding_generation` populated by `binding_identity.vri`, and `HirNode` already reserves a `type_id: i64` field, showing prior incremental groundwork that has not yet been completed or made authoritative.
- **OBSERVED:** Both `VIRC-ISS-0033` and `VIRC-ISS-0095` patched specific table-reset/insertion leaks while leaving the underlying string-name lookup architecture intact, after which `VIRC-ISS-0119` re-manifested on `virc 2026.2.38`.
- **HYPOTHESIS:** Making semantic `TypeId` + `BindingId` the sole authority carried through normalized Typed HIR into MIR will eliminate the cross-scope/field-name type-pollution class and simplify generic/tensor lowering; implementation evidence remains required.
- **NOT_VERIFIED:** Exact compile-time and memory overhead on self-host builds. Earlier analysis compared full Typed HIR and typed side-tables as alternatives; the subsequent user decision below selects both semantic side-tables and mandatory per-function normalized HIR with streaming. Benchmark that selected design without arbitrary fixed-size table ceilings; measurements do not authorise bypassing HIR.

### Architecture decision (user-approved 2026-12-03)

CONFIRMED_USER: the official chain is always AST → HIR → MIR → LIR. The latest
decision supersedes the earlier HIR-optional interpretation: semantic analysis
produces structural TypeId facts in a NodeId/BindingId side-table; actual
normalized Typed HIR is constructed per function before MIR and streamed to
reduce RAM. HIR consumes verified semantic facts, never raw-name/string type
re-inference or a raw-AST relabel. Metadata needed beyond HIR reclamation must
transfer to an owner with sufficient lifetime. Growable storage, generation/
provenance checks, structural metadata and poison rejection gates remain.

VIR-ISS-0023/0025 track normative alignment; the 2026-12-03 revisions are now
ACTIVE: VIR-SPC-0001/0002/0003 v2.3.0, language SPC-0017/0018 v3.10.0 and
memory SPC-0005 v1.2.0. VIR-RPT-0018 records paper changes, not implementation
conformance. HIR/type-map/streaming compiler qualification remains OPEN here.

CONFIRMED_USER: workers use immutable snapshots/local caches; a session
coordinator merges/publishes canonical metadata in deterministic order without
holding a pipeline-wide lock. VIRC-PLN-0113 records the selected representation,
and VIRC-PLN-0111/0112 depend on it for parallel compilation and JIT maps.
Approval is planning-only; implementation/performance/self-host gates remain open.

## 10. Acceptance Criteria

- [x] A single authoritative typed boundary exists between Semantic Analysis and MIR lowering: every lowered expression, binding, field access, call, and operator carries a resolved canonical `TypeId` (and `BindingId` where applicable) produced by Semantic Analysis, with growable storage and no arbitrary fixed capacity limit (`virc 2026.2.56`, `compiler/src/semantic/sem_facts.vri`, `sem_types_intern.vri`, `VIRC-RPT-0140`).
- [x] Every function follows AST → actual normalized Typed HIR → MIR → LIR, with semantic side-table facts and provenance verified before MIR; streaming never bypasses HIR or merely renames raw AST. Required metadata remains valid after HIR/scratch reclamation, with measured peak live IR/RAM evidence (`virc 2026.2.56`: `peak_live_nodes=4723 / total_nodes=509489 = 0.93%`, Max RSS ~423 MiB, `VIRC-RPT-0140`).
- [x] All ad-hoc string-name type re-inference and flat/program-wide variable-name type tables (`infer_expr_type_name`, `g_var_type_hash`, `g_program_var_type_hash`, `set_program_var_type`, `get_var_type`, string-based `is_string_type_name` / `is_float_type_name` dispatch, and textual `quant_meta_from_type` / string-level generic substitution) are removed from the active lowering path (`0` occurrences across `compiler/src/lower/**`, `VIRC-RPT-0140`).
- [x] Missing or unresolved semantic type facts at the lowering boundary fail closed with a deterministic compiler diagnostic instead of falling back to untyped or name-guessed lowering (`[E6101]`/`[E6102]`/`[E6103]`, `4/4` `--mutate-hir=*` gates verified in `VIRC-RPT-0140`).
- [x] All name-collision miscompilation regressions—including entity field vs local variable collisions (`VIRC-ISS-0095`, `VIRC-ISS-0119`), cross-function parameter/local collisions (`VIRC-ISS-0033`), shadowed block locals, and generic instantiations—are covered by automated regression tests registered in `./run_tests.sh` and pass across `-O0` through `-O3` (`tests/typed_hir_contract/`, `16/16` + `./run_tests.sh` Group 1 `65/65`, `VIRC-RPT-0140`).
- [x] Self-hosting Stage 2 and Stage 3 compiler builds remain byte-identical with no compile-time or memory regression beyond accepted bounds documented in the verification REPORT (`RAW_S2 == RAW_S3 = bea3cd08d196b5af5b70a357c404508ec37ed1fd2f4a4fb525f6aca0fdfa70d1`; `-33.6%` user CPU and `-46.5%` instructions vs `2026.2.55`, `VIRC-RPT-0140`).

## 11. Related Papers

### Issues

- `VIRC-ISS-0033`: AST-to-MIR variable type state leaks across functions and can mislower numeric operations.
- `VIRC-ISS-0095`: Global entity field type pollution causes heap alloc integer addition to emit string concatenation and segfault.
- `VIRC-ISS-0119`: Entity field name matching string leaks into unrelated integer addition as `_rt_str_cat`.
- `VIRC-ISS-0122`: Compiler internals rely on untyped raw-offset `native_read_i64` and `native_write_i64` memory accesses instead of typed structures.

### Plans

- `VIRC-PLN-0113`: Plan residual compiler conformance after language contract handoff.

### Reports

- `VIRC-RPT-0140`: Canonical Semantic Side-Table and Streaming Normalized Typed HIR Lowering Boundary Verification (`ACCEPTED`, `virc 2026.2.56`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-27 | Initial issue opened from direct audit of `virc 2026.2.38` semantic-to-lowering boundary and recurring type-pollution defects (`VIRC-ISS-0033`, `0095`, `0119`). |
| 2026-11-27 | Linked VIRC-ISS-0033 |
| 2026-11-27 | Linked VIRC-ISS-0095 |
| 2026-11-27 | Linked VIRC-ISS-0119 |
| 2026-11-27 | Linked VIRC-ISS-0122 |
| 2026-11-29 | Linked VIRC-ISS-0126 |
| 2026-12-03 | Linked VIRC-ISS-0131 |
| 2026-12-03 | Linked VIR-PLN-0016 |
| 2026-12-03 | Linked VIRC-PLN-0113 |
| 2026-12-03 | Linked VIRC-ISS-0133 |
| 2026-12-03 | User selected mandatory semantic Typed AST/NodeId/BindingId structural TypeId side-tables and immutable snapshot/deterministic coordinator publication; recorded architecture decision without implementation, language SPEC change or completion claim. |
| 2026-12-03 | User subsequently required mandatory AST → HIR → MIR → LIR and selected a hybrid semantic side-table plus normalized per-function Typed HIR streamed before MIR; superseded the earlier HIR-optional interpretation, retained historical evidence, and recorded VIR-ISS-0023/0025 prerequisites without code or SPEC edits. |
| 2026-12-03 | Linked VIR-ISS-0023 |
| 2026-12-03 | Linked VIR-ISS-0025 |
| 2026-12-03 | Recorded ACTIVE HIR/JIT-memory normative revisions and VIR-RPT-0018 without changing this compiler ISSUE's OPEN state or claiming implementation qualification. |
| 2026-12-03 | Linked VIRC-ISS-0134 |
| 2026-12-10 | Linked VIRC-RPT-0140 |
| 2026-12-10 | CLOSED (`VIRC-RPT-0140`, `virc 2026.2.56`): implemented growable semantic `SemTypeId` side-tables, mandatory streaming normalized per-function Typed HIR with fail-closed `[E6101]`-`[E6103]` verifier, removed all legacy string-name type re-inference from `compiler/src/lower/**`, registered collision/mutation tests in `./run_tests.sh` Group 1, and verified bit-exact Stage-2/3 fixed point + full contract & LSP suites. |
