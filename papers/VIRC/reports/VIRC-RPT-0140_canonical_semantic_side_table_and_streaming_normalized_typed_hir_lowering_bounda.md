---
id: "VIRC-RPT-0140"
type: "REPORT"
domain: "VIRC"
title: "Canonical Semantic Side-Table and Streaming Normalized Typed HIR Lowering Boundary Verification"
status: "ACCEPTED"
created: "2026-12-10"
updated: "2026-12-10"
owners:
  - "compiler"
components:
  - "semantic"
  - "hir"
  - "ast-to-mir"
  - "type-system"
  - "lowering"
  - "lsp"
related:
  issues:
    - "VIRC-ISS-0121"
    - "VIRC-ISS-0133"
  plans:
    - "VIRC-PLN-0113"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "typed-ir"
  - "type-safety"
  - "lowering"
  - "verification"
  - "fixed-point"
---

# VIRC-RPT-0140 — Canonical Semantic Side-Table and Streaming Normalized Typed HIR Lowering Boundary Verification

## 1. Executive Summary

Implemented and verified the canonical semantic-to-lowering typed boundary required by `VIRC-ISS-0121` and `VIRC-PLN-0113`, promoted as **`virc 2026.2.56`** (with rebuilt sibling tools `./bin/vir-lsp 1.3.2` and `./bin/viron 2.1.0`):

1. **Mandatory Canonical Pipeline (`AST → Semantic Side-Table → Normalized Per-Function Typed HIR → MIR → LIR → MC`)**: Removed the `g_use_hir_pipeline` bypass so every function and global initializer is normalized into verified per-function Typed HIR before MIR lowering and immediately reclaimed after MIR emission (streaming).
2. **Growable Canonical `SemTypeTable` & `NodeId`/`BindingId` Side-Tables**: Semantic Pass 6 populates session-owned growable Structure-of-Arrays (SoA) tables with `SemTypeId`, structural tensor/quantized/flux/callable descriptors, recursive structural generic substitution, binding provenance generations, and fail-closed verification diagnostics (`[E6101]`, `[E6102]`, `[E6103]`).
3. **Complete Elimination of Legacy String-Name Type Re-Inference**: Removed all 17 banned legacy inference helpers and flat/program-wide variable-name type tables (`infer_expr_type_name`, `g_var_type_hash`, `g_program_var_type_hash`, `set_program_var_type`, `get_var_type`, `set_var_type`, `is_string_type_name`, `is_float_type_name`, `quant_meta_from_type`, `generic_substitute_type`, etc.) across the entire `compiler/src/lower/` tree (**0 occurrences**).
4. **Streaming Memory & CPU Efficiency**: Self-hosting `compiler/generated/virc.vri` (5.74 MB / 3,725 functions) peaks at **4,723 live HIR nodes out of 509,489 total** (**0.93%** peak live HIR footprint), scales strictly linearly $O(N)$ (`x1.90` on doubling `200 → 400` functions), and reduces self-host user CPU by **33.6%** (`99.66s → 66.20s`) and retired instructions by **46.5%** (`1.096T → 586.4B`) versus `virc 2026.2.55`.
5. **Bit-Exact Self-Host Fixed Point & Full Suite Closure**: Stage-2 and Stage-3 raw binaries are bit-exact (`sha256: bea3cd08d196b5af5b70a357c404508ec37ed1fd2f4a4fb525f6aca0fdfa70d1`). New collision, fail-closed mutation, and streaming tests are registered in `./run_tests.sh` Group 1 (`16/16` matrix + `4/4` fail-closed mutation gates), alongside full contract suites, native compiler checks, and `vir-lsp-test` (`124/124`).

## 2. Source Issues

- `VIRC-ISS-0121` — Semantic-to-lowering boundary lacks canonical typed IR and relies on string-name type re-inference (**CLOSED** by this report).
- `VIRC-ISS-0133` — Residual compiler conformance obligations transferred from seven language contract issues (satisfies Typed-boundary mandatory canonical HIR AC #1 and `VIRC-ISS-0121` canonical identity/fail-closed/mutation/complexity AC #4; remains `IMPLEMENTING` for residual migration tooling and cross-target matrix).

## 3. Source Plans

- `VIRC-PLN-0113` — Plan residual compiler conformance after language contract handoff.

## 4. Implementation Summary

- Added a session-owned canonical semantic type registry and `NodeId`/`BindingId` side-tables in `compiler/src/semantic/` with zeroed hash buckets, provenance generation stamping (`bindingGeneration()`), structural generic substitution, and dense tensor/quantized metadata pre-resolution.
- Wired Semantic Pass 6 (`compiler/src/semantic/typecheck/`) to record canonical `SemTypeId`, auxiliary operand/target `TypeId`, `BindingId`, and binary operator dispatch modes (`SEM_OP_*`) for every declaration, binding, pattern, statement, and expression node without altering user-facing diagnostic behavior.
- Added explicit `sem_facts_begin()` / `sem_facts_reset()` lifecycle hooks around Passes 6–8 in `compiler/src/ide/ide_session.vri` so `vir-lsp` shares the exact same semantic fact infrastructure safely across incremental sessions.
- Built mandatory per-function normalized Typed HIR (`compiler/src/ir/hir/hir.vri`, `compiler/src/lower/hir_build.vri`) with a per-function arena (`avec_new_zeroed_rt(256)`), zero-allocation leaf nodes, fail-closed verification (`hir_verify_func` emitting `[E6101]`/`[E6102]`/`[E6103]`), CLI diagnostics/instrumentation (`--dump-hir-stats`, `--mutate-hir={missing_type,poison_type,stale_provenance,missing_op_mode}`), and immediate arena teardown upon MIR completion.
- Migrated all MIR lowering modules (`compiler/src/lower/ast_to_mir.vri`, `hir_to_mir.vri`, and every file under `compiler/src/lower/ast_to_mir/**`) to read types, operator modes, layouts, and tensor descriptors exclusively from active verified HIR / canonical `SemTypeTable` APIs.
- Added automated collision, fail-closed mutation, streaming, and banned-symbol tests under `tests/typed_hir_contract/` and registered them in `./run_tests.sh` Group 1.

## 5. Changes by Component

### `compiler/src/semantic/binding_identity.vri`, `sem_facts.vri`, `sem_types_intern.vri`, `semantic.vri`

- **change**: Exported `bindingGeneration() -> int`; implemented growable SoA `SemTypeTable` (`SEM_TID_*`, `SEM_OP_*`), `NodeId` open-addressing hash map, dense `BindingId` table, `sem_build_quant_desc`, recursive structural `sem_type_substitute`, `sem_resolve_binop_mode`, and session lifecycle (`sem_facts_begin`, `sem_facts_reset`).
- **reason**: Establish a single canonical, growable, session-owned source of truth for semantic types and structural metadata without arbitrary fixed capacities or string re-parsing.
- **impact**: All downstream stages query O(1) structural `SemTypeId` predicates and pre-resolved descriptors with deterministic session cleanup.

### `compiler/src/semantic/typecheck/` (`record_facts.vri`, `walk_decl.vri`, `walk_entity.vri`, `walk_field.vri`, `walk_stmt.vri`, `walk_case.vri`, `walk_other.vri`, `concurrency.vri`) & `sem_pass6_typecheck.vri`

- **change**: Populated canonical `NodeId`/`BindingId` facts across all AST expression, declaration, pattern, and control-flow walkers, including post-order `pass6_record_subtree_facts`, O(1) index/field/method fast paths, dense float tensor element widening (`SEM_TID_F64`), and polymorphic `SEM_TID_VOID` for unannotated generic returns.
- **reason**: Guarantee complete semantic fact coverage at the lowering boundary without introducing spurious diagnostic regressions on valid code.
- **impact**: Every valid expression, binding, and operator reaches HIR construction with verified `TypeId` and provenance generation.

### `compiler/src/ir/hir/hir.vri`, `compiler/src/lower/hir_build.vri`, `compiler/src/pipeline.vri`, `compiler/src/main/driver/`

- **change**: Extended `HirNode` and `HirFunc` with `type_id`, `aux_type_id`, `binding_id`, `op_mode`, `tdesc`, `quant_meta`, `origin_ast`, `provenance_gen`, and per-function arena hash map; implemented `hir_build_func_from_ast`, `hir_build_global_init_from_ast`, fail-closed `hir_verify_func`, streaming teardown, `--dump-hir-stats`, and `--mutate-hir=*`; removed `g_use_hir_pipeline` bypass.
- **reason**: Enforce mandatory normalized per-function Typed HIR before MIR and fail closed on missing, poisoned, or stale facts.
- **impact**: Zero bypass paths remain; peak live HIR stays below 1% of total nodes on 5.74 MB self-host compilation.

### `compiler/src/lower/ast_to_mir.vri`, `hir_to_mir.vri`, `compiler/src/lower/ast_to_mir/**`

- **change**: Replaced all `infer_expr_type_name`, `get_var_type`/`set_var_type`, `g_var_type_hash`/`g_program_var_type_hash`, string predicates, textual `quant_meta_from_type`, and word-level `generic_substitute_type` calls with `hir_expr_tid`, `hir_expr_aux_tid`, `hir_expr_op_mode`, and `sem_type_*` structural queries.
- **reason**: Eliminate cross-scope, cross-function, and entity-field name-pollution miscompilations at the root architectural cause.
- **impact**: **0** banned legacy type-inference or name-table symbols remain anywhere in `compiler/src/lower/`.

### `compiler/src/ide/ide_session.vri`

- **change**: Added `sem_facts_begin()` before Pass 6 and `sem_facts_reset()` after Pass 8 in `ide_session.vri`.
- **reason**: `vir-lsp` invokes Pass 6 directly without going through `semantic_run()`, so semantic fact vectors must be explicitly initialized and released per LSP analysis pass.
- **impact**: Full `vir-lsp-test` suite passes (**124/124** checks) with zero leaks or null-vector panics.

### `tests/typed_hir_contract/` & `run_tests.sh`

- **change**: Added collision tests (`name_collision_entity_field.vri`, `name_collision_cross_func.vri`, `name_collision_block_shadow.vri`, `generic_structural_subst.vri`), `manifest.tsv`, and `verify_typed_hir_contract.sh`; registered in `run_tests.sh` Group 1.
- **reason**: Provide automated, repeatable regression coverage for name collisions, `-O0..-O3`, fail-closed mutation gates, HIR streaming stats, and banned-symbol enforcement.
- **impact**: Any regression in typed boundary enforcement or legacy symbol reintroduction fails CI Group 1 immediately.

## 6. Deviations from Plan

No material deviations from the user-approved architecture in `VIRC-ISS-0121` and `VIRC-PLN-0113`.

- Implementation note: `SemTypeTable` and `NodeId`/`BindingId` side-tables are allocated on the session heap (`vec_new_rt` / `vec_new_zeroed_rt`) and released in `sem_facts_reset()`, while each function's normalized `HirFunc` lives in a dedicated per-function arena freed immediately upon MIR emission. Metadata needed past HIR teardown (such as canonical `SemTypeId`s and entity layouts) remains owned by the session-scoped `SemTypeTable` / MIR module.

## 7. Verification

### Toolchain & Bit-Exact 3-Stage Fixed Point (`virc 2026.2.56`)

| Artifact / Stage | Result | Evidence |
|---|---|---|
| `compiler/generated/virc.vri` sync | PASS | `python3 tools/sync_virc.py --check` -> identical (`5.74 MB`, `3,725` functions) |
| Stage-2 raw binary (`virc_s2`) | PASS | `sha256: bea3cd08d196b5af5b70a357c404508ec37ed1fd2f4a4fb525f6aca0fdfa70d1` |
| Stage-3 raw binary (`virc_s3`) | PASS | `sha256: bea3cd08d196b5af5b70a357c404508ec37ed1fd2f4a4fb525f6aca0fdfa70d1` (`RAW_S2 == RAW_S3`) |
| Promoted `./bin/virc 2026.2.56` | PASS | `sha256: eedd78bd10b1e2d807bbb4ffec700a385338f99b494b5434d93abae8ea26f929` (code size `6,331,836` bytes) |
| Rebuilt `./bin/vir-lsp 1.3.2` | PASS | `sha256: 8d3985ac21b34a21c50c0c92c150f09e2a006babf410533bef3abb89a33fb3ed` |
| Rebuilt `./bin/viron 2.1.0` | PASS | `sha256: 579517661768e753595f18db628ab479f12c703ea571f9049f87952d3e5f302e` |

### Streaming HIR, Memory & Compile-Time Scaling Evidence

| Metric | Result | Evidence |
|---|---|---|
| Self-host `HIR_STATS` (`virc.vri`) | PASS | `funcs=3725 peak_live_nodes=4723 total_nodes=509489 sem_types=411 sem_nodes=448489` (**0.93%** peak live HIR nodes) |
| Self-host Max RSS / Peak Footprint | PASS | Max RSS `443,580,416` bytes (~423.0 MiB); peak memory footprint `439,255,808` bytes (~418.9 MiB) |
| Self-host CPU & Instructions vs `2026.2.55` | PASS | User CPU `99.66s → 66.20s` (**-33.6%**); retired instructions `1,096,033,206,446 → 586,407,097,923` (**-46.5%**) |
| Empirical Complexity Scaling (`N=50..400` funcs) | PASS | Strictly linear $O(N)$ (`x1.90` on doubling `200 → 400` functions) |

### Tests & Suites

| Test | Result | Evidence |
|---|---|---|
| `tests/typed_hir_contract/verify_typed_hir_contract.sh ./bin/virc` | PASS | `16/16` collision/generic matrix (`-O0..-O3`), `4/4` fail-closed mutation gates (`missing_type`→`E6101`, `poison_type`→`E6102`, `stale_provenance`→`E6101`, `missing_op_mode`→`E6103`, exit `1` + no artifact), `HIR_STATS` verified, `0` banned symbols |
| `tests/spec_gap_contract/manifest.tsv` (`-O1`) | PASS | `120/120` PASS, `0` FAIL (`2` pre-existing UI contracts BLOCKED) |
| `tests/language_closure/*.tsv` (`-O0..-O3`) | PASS | `252/252` PASS, `0` FAIL |
| `tests/memory_contract/manifest.tsv` (`-O0`, `-O1`) | PASS | `150/150` PASS at `-O0` and `-O1` (see Section 9 for pre-existing `-O2` note) |
| `tests/async_contract/manifest.tsv` (`-O0..-O3`) | PASS | `128/128` PASS, `0` FAIL |
| `./bin/vir-stdlib-check` | PASS | `296/296` (`registry_docs=62, errors=0`) |
| `./bin/vir-pass-check` | PASS | `0` errors across `5` compiler pass gates |
| `./bin/perf-scaling-test` | PASS | `ALL PERFORMANCE CONTRACTS PASSED` |
| `./run_tests.sh` Groups 1, 5, 14, 22, 23, 31 | PASS | Group 1 `65/65` (includes registered `VIRC-ISS-0121` contract), Group 5 `60/60`, Group 14 `120/120`, Group 22 `27/27`, Group 23 `16/16`, Group 31 `16/16` — `0` FAIL |
| `vir-lsp-test` | PASS | `ALL LSP SUITES PASSED` (`124/124` checks) |

### Regression

- All historical name-pollution failure classes (`VIRC-ISS-0033` cross-function parameter/local leakage, `VIRC-ISS-0095`/`VIRC-ISS-0119` entity field vs local variable collision, block shadowing, and nested generic structural substitution) pass across `-O0`, `-O1`, `-O2`, and `-O3`.
- Static source scan over `compiler/src/lower/**` confirms **0** occurrences of all 17 banned legacy type-inference and name-table symbols.

### Conformance

- Mandatory `AST → Semantic Side-Table → Normalized Per-Function Typed HIR → MIR → LIR → MC` chain verified against `VIR-SPC-0001`/`VIR-SPC-0003` v2.3.0, `VIRC-ISS-0121`, and `VIRC-PLN-0113`.
- VPS registry and paper validation (`./paper registry --write && ./paper registry --check && ./paper validate`) verified with `0` errors.

## 8. Acceptance Criteria

1:1 mapping with `VIRC-ISS-0121`:

- [x] **AC 1 (Authoritative canonical typed boundary with growable storage):** `SemTypeTable` and `NodeId`/`BindingId` side-tables in `compiler/src/semantic/sem_facts.vri` and `sem_types_intern.vri` use growable heap SoA storage with no fixed capacity ceilings and supply canonical `SemTypeId` + `BindingId` + structural metadata to lowering.
- [x] **AC 2 (Mandatory AST → Normalized Per-Function Typed HIR → MIR → LIR with streaming & metadata lifetime):** `g_use_hir_pipeline` bypass removed; every function and global initializer builds and verifies normalized `HirFunc` before MIR and frees its per-function HIR arena immediately after MIR emission while session-owned semantic metadata persists (`peak_live_nodes=4723 / total_nodes=509489 = 0.93%`, Max RSS ~423 MiB).
- [x] **AC 3 (Removal of all ad-hoc string-name type re-inference and flat name tables):** Verified **0** occurrences of `infer_expr_type_name`, `g_var_type_hash`, `g_program_var_type_hash`, `set_program_var_type`, `get_var_type`, `set_var_type`, `is_string_type_name`, `is_float_type_name`, `quant_meta_from_type`, `generic_substitute_type`, and sibling legacy helpers in `compiler/src/lower/**`.
- [x] **AC 4 (Fail-closed diagnostics on missing/poisoned/stale facts):** `hir_verify_func` deterministically fails compilation with `[E6101]`, `[E6102]`, or `[E6103]` and emits no output artifact; verified by all 4 `--mutate-hir=*` gates in `verify_typed_hir_contract.sh`.
- [x] **AC 5 (Automated regression tests registered in `./run_tests.sh` across `-O0..-O3`):** `tests/typed_hir_contract/` covers entity-field vs local, cross-function, block-shadow, and generic substitution cases across `-O0..-O3` (`16/16`), registered and passing in `./run_tests.sh` Group 1 (`65/65`).
- [x] **AC 6 (Byte-identical Stage-2/Stage-3 self-host fixed point with no regression beyond bounds):** `RAW_S2 == RAW_S3` (`bea3cd08d196b5af5b70a357c404508ec37ed1fd2f4a4fb525f6aca0fdfa70d1`), with **33.6% faster user CPU** and **46.5% fewer instructions** than `virc 2026.2.55`, and strictly linear $O(N)$ scaling.

## 9. Known Limitations

- **Pre-existing `-O2` inliner behavior on `MEM-ARENA-BULK-001`**: `tests/memory_contract/manifest.tsv` passes `150/150` at `-O0` and `-O1`; at `-O2`/`-O3`, the pre-existing `tests/memory_contract/arena_bulk_fast_path.vri` test (`arena_reset(ref a)`) fails due to an unrelated MIR inliner/reference-parameter interaction present prior to this change (not introduced by Typed HIR).
- **Host-only execution**: All native test suites, self-host fixed-point builds, and benchmarks were executed on macOS ARM64 (`darwin/arm64`). Runtime execution on Linux (`arm64`, `x86_64`), Windows, WebAssembly, and RISC-V targets was not executed in this local verification pass.

## 10. Remaining Work

- **`VIRC-ISS-0133`** remains `IMPLEMENTING` for residual obligations outside `VIRC-ISS-0121` (generic/Saga migration tooling closure and cross-target verification matrix).
- Subsequent compiler epics building on this canonical typed boundary proceed separately under their existing owners: `VIRC-ISS-0131` (deterministic multithreaded compilation), `VIRC-ISS-0132` (JIT hotpatch lifecycle & safepoint OSR), and the GPU trilogy (`VIR-ISS-0026`, `VIRC-ISS-0106`, `VIRC-ISS-0134`).

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-ISS-0121` — Semantic-to-lowering boundary lacks canonical typed IR and relies on string-name type re-inference (`CLOSED`)
- `VIRC-ISS-0133` — Residual compiler conformance obligations transferred from seven language contract issues (`IMPLEMENTING`)
- `VIRC-PLN-0113` — Plan residual compiler conformance after language contract handoff (`APPROVED`)
- `VIRC-RPT-0139` — Implicit Loop Auto-Arena Reclamation and Default/Selector Conformance Verification (`ACCEPTED`)

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-10 | Linked VIRC-ISS-0133 |
| 2026-12-10 | ACCEPTED (`virc 2026.2.56`): populated full implementation details, bit-exact 3-stage fixed-point hashes, streaming HIR/CPU/memory/scaling benchmarks, full test/LSP verification evidence, 1:1 Acceptance Criteria closure for `VIRC-ISS-0121`, and Known Limitations. |
