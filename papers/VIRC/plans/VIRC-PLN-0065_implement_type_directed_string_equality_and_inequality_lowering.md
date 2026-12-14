---
id: "VIRC-PLN-0065"
type: "PLAN"
domain: "VIRC"
title: "Implement type-directed string equality and inequality lowering"
status: "COMPLETED"
created: "2026-10-23"
updated: "2026-10-24"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "string"
  - "comparison"
  - "backend"
related:
  issues:
    - "VIRC-ISS-0088"
  plans: []
  reports:
    - "VIRC-RPT-0083"
supersedes: null
superseded_by: null
tags:
  - "equality"
  - "string"
  - "mir"
  - "arm64"
  - "x86_64"
  - "riscv64"
---

# VIRC-PLN-0065 — Implement type-directed string equality and inequality lowering

## 1. Objective

Resolve `VIRC-ISS-0088` by implementing type-directed lowering for string equality (`==`) and inequality (`!=`) in `compiler/src/lower/ast_to_mir/expr_ops.vri`. Ensure that two string values with identical UTF-8 contents compare equal (`==` evaluates to 1, `!=` evaluates to 0) regardless of whether they occupy distinct heap or literal allocations, conforming to VIR-SPC-0017 §4.2. Preserve address-comparison semantics for raw pointer casts (`((a as ptr) as int) == ((b as ptr) as int)`). Verify across optimization levels -O0 through -O3 on macOS ARM64 and ensure cross-target runtime stubs (Darwin ARM64, GNU ARM64, x86_64, RISC-V) correctly support `rt_str_eq`.

## 2. Source Issues

- `VIRC-ISS-0088`: String equality compares addresses instead of UTF-8 contents.

## 3. Scope

### In Scope

- Type inference activation in `compiler/src/lower/ast_to_mir/expr_ops.vri` for `OpType.Eq` (`mop_i == 13`) and `OpType.Ne` (`mop_i == 14`).
- Emitting `MIR_INTR_BUILTIN` imm `12` (`rt_str_eq`) when either operand is typed as `string`.
- Boolean inversion via `MirOp.CmpEq` with immediate `0` for inequality (`!=`).
- Runtime stub completeness: adding missing `_rt_str_eq` to Darwin ARM64 assembly stubs in `compiler/src/ir/mc/mc_printer/stubs_arm64.vri`, ensuring pointer equality fast-path and NULL safety across ARM64, x86_64, and RISC-V stubs.
- Adding `bid == 12` handling in `compiler/src/lower/lir_to_mc/riscv64/intrinsics.vri`.
- Comprehensive end-to-end regression tests under `tests/strict_v2/` covering string equality for literals, dynamic allocations, empty strings, distinct allocations, unequal contents, prefix matches, and parameter passing.
- Compiler version bump to `2026.2.20` per `compiler/VERSIONING.md`.

### Out of Scope

- Locale-sensitive Unicode collation or canonical decomposition normalization (VIR-SPC-0017 §4.2 requires byte-by-byte UTF-8 content comparison).
- Changing raw pointer comparison semantics (`ptr == ptr` or `int == int`).
- Non-string aggregate equality.

## 4. Current Architecture

Currently in `compiler/src/lower/ast_to_mir/expr_ops.vri`:
- Type inference is only triggered for operators `4 <= mop_i <= 8` and `mop_i == 19`.
- String concatenation (`mop_i == 4`, `+`) has special-case lowering that invokes `MIR_INTR_BUILTIN` imm `11` (`rt_str_cat`).
- `mop_i == 13` (`MirOp.CmpEq`) and `mop_i == 14` (`MirOp.CmpNe`) are not inspected for operand types. They fall through to generic `mir_instr_new(m_op, mir_opnd_vreg(dst), opnd_l, opnd_r)` which emits a raw register compare (`cmp x0, x1; cset x0, eq`), comparing pointer memory addresses.
- In Darwin ARM64 assembly stubs (`compiler/src/ir/mc/mc_printer/stubs_arm64.vri`), `_rt_str_eq` is missing from `print_mc_stubs_arm64_darwin`.
- In RISC-V intrinsics (`compiler/src/lower/lir_to_mc/riscv64/intrinsics.vri`), `bid == 12` is unhandled under `MIR_INTR_BUILTIN`.

## 5. Proposed Architecture

1. **Type-Directed Equality Lowering in `expr_ops.vri`**:
   - Query `infer_expr_type_name(left)` and `infer_expr_type_name(right)` when `mop_i == 13 or mop_i == 14`.
   - If `fat_cstr_eq(bin_lt, "string") == 1 or fat_cstr_eq(bin_rt, "string") == 1`:
     - For `mop_i == 13` (`==`): emit args `opnd_l`, `opnd_r`, then `MIR_INTR_BUILTIN` imm `12` into `res_v`. Return `expr_result(b, mir_opnd_vreg(res_v))`.
     - For `mop_i == 14` (`!=`): emit args `opnd_l`, `opnd_r`, then `MIR_INTR_BUILTIN` imm `12` into `eq_v`. Emit `mir_instr_new(MirOp.CmpEq, mir_opnd_vreg(res_v), mir_opnd_vreg(eq_v), mir_opnd_imm(0))` to invert the result. Return `expr_result(b, mir_opnd_vreg(res_v))`.
2. **Runtime Stubs Enhancement**:
   - Add `_rt_str_eq` to Darwin ARM64 stubs (`print_mc_stubs_arm64_darwin`) with fast pointer equality check (`cmp x0, x1; b.eq`), NULL check (`cbz x0; cbz x1`), and byte comparison loop.
   - Enhance GNU ARM64, x86_64, and RISC-V `rt_str_eq` stubs with identical fast-path pointer equality and NULL checks.
   - Add `bid == 12` dispatch to `compiler/src/lower/lir_to_mc/riscv64/intrinsics.vri`.
3. **Bootstrap Verification**:
   - Run `python3 tools/sync_virc.py`.
   - Rebuild Stage 2 with `./bin/virc`.
   - Rebuild Stage 3 with Stage 2, Stage 4 with Stage 3, and confirm bitwise identity `cmp stage3 stage4 == 0`.
   - Install to `./bin/virc`.

## 6. Design Decisions

### Decision 1: Use Existing Builtin Intrinsic `MIR_INTR_BUILTIN` Imm `12`

**Decision:** Lower string `==` to `MIR_INTR_BUILTIN` with immediate 12 (`rt_str_eq`), matching the existing mechanism used in `lower_dict_key_equal`.

**Rationale:** The compiler's code generators and backends already understand builtin ID 12 as `rt_str_eq` across Mach-O, ELF, x86_64, and ARM64. Reusing this intrinsic ensures zero churn in MIR opcodes and preserves backend convergence.

**Alternatives considered:**
- Creating a new dedicated `MirOp` (e.g. `MirOp.StrEq`): would require modifying every optimization and lowering pass.
- Using `MIR_INTR_STR_EQ`: this legacy intrinsic was tailored specifically for pattern match strings with literal pools in SetArg0. `MIR_INTR_BUILTIN` imm 12 is the standard binary function call pattern.

### Decision 2: Invert `!=` with `MirOp.CmpEq` vs Immediate 0

**Decision:** Lower `!=` as `rt_str_eq(a, b) == 0`.

**Rationale:** `rt_str_eq` returns 1 (equal) or 0 (not equal). Comparing the result register against 0 via `MirOp.CmpEq` produces 1 when unequal and 0 when equal. This instruction pattern is already ubiquitous across the compiler.

### Decision 3: Either Operand Being `string` Triggers String Equality

**Decision:** Check `fat_cstr_eq(bin_lt, "string") == 1 or fat_cstr_eq(bin_rt, "string") == 1`.

**Rationale:** If a string variable is compared to a literal (e.g. `s == "test"`), or if one operand is typed while the other is an untyped expression, the operation is fundamentally a string equality comparison. Cast expressions like `(a as ptr) as int` return `"int"`, safely bypassing string comparison.

## 7. Implementation Plan

### Phase 1 — Compiler Lowering and Stubs
- File: `compiler/src/lower/ast_to_mir/expr_ops.vri`
  - Expand type inference condition to include `mop_i == 13 or mop_i == 14`.
  - Add type-directed lowering for `mop_i == 13` and `mop_i == 14` when either operand is `"string"`.
- File: `compiler/src/ir/mc/mc_printer/stubs_arm64.vri`
  - Add `_rt_str_eq` stub to Darwin ARM64 printer.
  - Add pointer equality fast-path to GNU ARM64 printer.
- File: `compiler/src/ir/mc/mc_printer/stubs_x86.vri`
  - Add pointer equality fast-path and NULL safety to x86_64 stub.
- File: `compiler/src/ir/mc/mc_printer/stubs_riscv.vri`
  - Add pointer equality fast-path and NULL safety to RISC-V stub.
- File: `compiler/src/lower/lir_to_mc/riscv64/intrinsics.vri`
  - Add `bid == 12` dispatch to call `rt_str_eq`.

### Phase 2 — Sync, Bootstrap, and Verification
- Sync generated compiler source: `python3 tools/sync_virc.py`.
- Bootstrap: Stage 1 (`bin/virc`) -> Stage 2 -> Stage 3 -> Stage 4 (`cmp stage3 stage4`).
- Update `bin/virc` with the verified Stage 3 compiler.

### Phase 3 — End-to-End Regression Testing
- Create `tests/strict_v2/string_equality_content_e2e.vri` testing:
  - Distinct heap allocations with identical UTF-8 content (`==` true, `!=` false).
  - String literals vs heap strings.
  - Empty strings (`"" == ""`, `"" != ""`, empty dynamic vs empty literal).
  - Distinct contents and prefix matches (`"hello"` vs `"world"`, `"test"` vs `"testing"`).
  - Explicitly typed function parameter passing.
  - Pointer equality preserving address comparison (`((a as ptr) as int) == ((b as ptr) as int)`).
  - Test matrix across `-O0`, `-O1`, `-O2`, `-O3`.

### Phase 4 — Governance and Version Gate
- Run `python3 tools/bump_virc_version.py --bump-internal VIRC-ISS-0088 --official-baseline 2026.2`.
- Resync and verify `bin/virc --version`.
- Create report `VIRC-RPT-*` and close `VIRC-ISS-0088`.
- Validate papers with `./paper validate`.

## 8. Compatibility

- **Source compatibility:** 100% backward compatible; fixes spec violation where string `==` previously compared pointers.
- **ABI / Runtime:** No changes to ABI. Uses existing `rt_str_eq` symbol.
- **Spec alignment:** Fully conforms to VIR-SPC-0017 §4.2 ("Byte-by-byte (`==` compares content, not pointer)").

## 9. Migration

No migration required. Code expecting spec-compliant string comparison will now work as specified.

## 10. Validation Plan

- Reproduction execution: verify output changes from `0, 0, 1, 1, 0, 0` to `0, 1, 0, 1, 0, 0` across `-O0..-O3`.
- New durable test `tests/strict_v2/string_equality_content_e2e.vri` executed across `-O0..-O3`.
- Existing test suites: `./run_tests.sh min`, `tests/backend_convergence/test_backend_convergence_gates.sh`.
- Fixed point 3-stage bootstrap verification (`cmp stage3 stage4 == 0`).

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Pointer comparison cast accidentally treated as string | Low | High | `infer_expr_type_name` on `(x as ptr) as int` returns `"int"`, not `"string"`. Tested explicitly. |
| Performance overhead on identical pointer comparison | Low | Low | Added pointer equality fast-path (`x0 == x1`) to all `rt_str_eq` stubs. |

## 12. Rollback Strategy

Revert changes in `compiler/src/lower/ast_to_mir/expr_ops.vri` and rebuild bootstrap.

## 13. Exit Criteria

- [x] `VIRC-ISS-0088` reproduction yields `0, 1, 0, 1, 0, 0` across `-O0..-O3`.
- [x] Durable test `string_equality_content_e2e.vri` passes on `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Fixed-point bootstrap clean (`cmp stage3 stage4 == 0`).
- [x] Compiler calendar version bumped to `2026.2.20`.
- [x] Accepted implementation REPORT generated.
- [x] `./paper validate` clean.

## 14. Related Papers

- `papers/VIRC/issues/VIRC-ISS-0088_string_equality_compares_addresses_instead_of_utf_8_contents.md`
- `papers/VIR/specs/VIR-SPC-0017_language_specification_english.md`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-23 | Initial approved plan for type-directed string equality lowering. |
| 2026-10-23 | Linked VIRC-RPT-0083 |
| 2026-10-23 | Marked COMPLETED with accepted VIRC-RPT-0083. |
| 2026-10-24 | Expanded scope and completed inferred string return type recovery, 4-stage fixed point bootstrap, and strict_v2 inferred tests. |
