---
id: "VIRC-PLN-0158"
type: "PLAN"
domain: "VIRC"
title: "Fix MIR multi-block inlining PHI index lookup and add native x86-64 sqrtsd lowering for math.sqrt"
status: "COMPLETED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "ir/mir/opt"
  - "ir/mc"
  - "backend/opt_backend"
  - "backend/codegen_x86"
  - "backend/mc_encoder_x86_64"
  - "lower/lir_to_mc/x86_64"
  - "pipeline"
related:
  issues:
    - "VIRC-ISS-0179"
  plans: []
  reports:
    - "VIRC-RPT-0188"
supersedes: null
superseded_by: null
tags:
  - "x86_64"
  - "windows"
  - "inlining"
  - "phi"
  - "sqrt"
  - "sqrtsd"
---

# VIRC-PLN-0158 — Fix MIR multi-block inlining PHI index lookup and add native x86-64 sqrtsd lowering for math.sqrt

## 1. Objective

Resolve both defects tracked in `VIRC-ISS-0179`:
1. Eliminate the x86-64 `-O3` infinite loop (`jmp .LBB_0_120` / `jmp .LBB_0_142`) on `tail_call_mutual_and_tre_e2e.vri` and `mir_inline_multiblock_and_f64_leaf_e2e.vri` caused by `mir_opt_inline_multi_block_at` dropping PHI back-edges when inlining TRE-reduced functions whose `mir_phi_incoming_blocks` store block-vector indices while `block_id`s are sparse.
2. Add native SSE2 x86-64 `sqrtsd` lowering (`MCOpcode.X86_64_SQRTSD_XX`, `F2 0F 51 /r`) for `MIR_INTR_FSQRT = 122` at all optimization levels `-O0..-O3`, and exempt native-lowered `sqrt(x: f64) -> f64` from the Windows PE `@bind(c)` `E3104` rejection in `pipeline_validate_ffi_target_contract`.

## 2. Source Issues

- `VIRC-ISS-0179` — x86-64 `-O3` infinite loop on mutual TCO and multi-block inlining plus Windows PE `E3104` on `math.sqrt`.

## 3. Scope

### In Scope
- `compiler/src/ir/mir/opt/inlining.vri`: Fix PHI incoming-block resolution in `mir_opt_inline_multi_block_at` to accept valid block-vector indices (`0 <= ob < n_cb`) directly (matching `mir_ssa.vri`, `recursion_reduce.vri`, and `lir_lower.vri`), and match either `orig_bid` or `b_idx` when retargeting caller PHIs.
- `compiler/src/ir/mir/opt/recursion_reduce.vri`: Emit dense block IDs `0, 1, 2, 3` when replacing the full block vector in `mir_opt_recursion_reduce` and `mir_rr_reduce_binary` so `block_id == vector_index` invariant holds across all downstream passes.
- `compiler/src/ir/mc/mc.vri`, `compiler/src/ir/mc/mc_verify.vri`, `compiler/src/ir/mc/mc_printer/inst_x86.vri`: Add and verify/print `MCOpcode.X86_64_SQRTSD_XX = 363`.
- `compiler/src/backend/codegen_x86.vri`, `compiler/src/backend/mc_encoder_x86_64.vri`: Emit `F2 0F 51 /r` (`sqrtsd`) via `x86_emit_sqrtsd_xx`.
- `compiler/src/lower/lir_to_mc/x86_64/intrinsics_core.vri`: Lower `MIR_INTR_FSQRT` (`122`) to `movq xmm0, src; sqrtsd xmm0, xmm0; movq dst, xmm0` (+ stack store if spilled).
- `compiler/src/backend/opt_backend.vri`: Enable `opt_backend_lower_arm64_fsqrt` for both `TargetArch.ARM64` and `TargetArch.X86_64` at all optimization levels (`-O0..-O3`).
- `compiler/src/pipeline.vri`: Exempt 1-arg `sqrt` from the Windows ABI `E3104` FFI rejection since it lowers natively to hardware `sqrtsd`/`fsqrt`.
- `compiler/src/main/driver/config.vri`: Bump compiler version to `2026.2.101`.

### Out of Scope
- Other `libm` transcendental functions (`sin`, `cos`, `exp`, `log`).
- XMM register allocation for x86-64 scalar `f64` values (tracked separately).

## 4. Current Architecture

- `mir_opt_recursion_reduce` replaces `fact`/`factRec`/`sum_step`/`xor_rec` with 4 blocks `[preheader, header, latch, exit]` whose `block_id`s are `[0, 9, 10, 11]` while `header`'s PHI `incoming_blocks` store vector indices `[0, 2]`.
- On x86-64 `-O3` (whole-program pipeline), `mir_opt_inline_multi_block_at` checks `mir_block_id(callee_blocks[ob]) == ob`, fails on `ob = 2` (`10 != 2`), falls back to `mir_find_block_index(callee_blocks, 2)` -> `-1`, and drops the latch back-edge from the cloned PHI. SCCP then sees a constant 1-entry PHI (`n = 10` or `n = 20`), folds `n <= 1` to `false`, DCE deletes the body, and CFG simplify produces `jmp .LBB_0_120` (self-loop).
- `opt_backend_lower_arm64_fsqrt` only runs for `TargetArch.ARM64` at `level >= 1`, leaving `sqrt(x)` as an external C FFI call on x86-64 and failing Windows PE with `E3104`.

## 5. Proposed Architecture

- `mir_opt_inline_multi_block_at` resolves `oibs[ik]` as a block-vector index whenever `0 <= ob < n_cb`, falling back to `mir_find_block_index` only for out-of-range block IDs; `recursion_reduce.vri` emits dense block IDs `0..3` when rebuilding the full block vector.
- `optBackendRunLirPreLevel` rewrites `sqrt(x)` into `LirOp.Intrinsic(aux=MIR_INTR_FSQRT=122)` on both ARM64 and x86-64 at all `-O0..-O3`; x86-64 MC lowering emits SSE2 `sqrtsd` directly, eliminating the Windows PE `E3104` blocker and C `libm` call overhead on Linux/Windows x86-64.

## 6. Design Decisions

### Decision 1 — Fix both the inliner PHI lookup and `recursion_reduce` dense block IDs
**Decision:** Fix `inlining.vri` to respect MIR's canonical vector-index PHI convention AND emit dense `0..3` IDs in `recursion_reduce.vri`.
**Rationale:** Fixing `inlining.vri` protects against ANY pass that ever produces sparse block IDs; fixing `recursion_reduce.vri` upholds the `block_id == index` invariant expected by other MIR passes.
**Alternatives considered:** Disabling multi-block inlining for functions with loops (rejected: would regress `eqBytes` / Word Count inlining from `VIRC-ISS-0170`).
**Trade-offs:** Minimal, surgical 10-line change with zero compile-time overhead.

### Decision 2 — Lower `sqrt` to hardware `fsqrt`/`sqrtsd` at all optimization levels (`-O0..-O3`)
**Decision:** Move `opt_backend_lower_arm64_fsqrt` above `if level < 1` and enable it for `TargetArch.ARM64 || TargetArch.X86_64`, exempting `sqrt` in `pipeline_validate_ffi_target_contract` for Windows ABIs.
**Rationale:** Ensures `import sqrt from math` works uniformly on Windows PE at `-O0`, `-O1`, `-O2`, and `-O3` (not only `-O1+`), and matches SSE2 baseline availability on all x86-64 CPUs.
**Alternatives considered:** Only lowering at `-O1+` (rejected: `-O0` Windows PE builds using `sqrt` would fail or emit unresolved call).
**Trade-offs:** None; hardware `sqrtsd` / `fsqrt` are IEEE-754 exact and faster than `libm`.

## 7. Implementation Plan

### Phase 1 — Fix MIR multi-block inlining PHI resolution & dense TRE IDs
- files/modules: `compiler/src/ir/mir/opt/inlining.vri`, `compiler/src/ir/mir/opt/recursion_reduce.vri`
- changes: Resolve PHI incoming block vector indices cleanly in `mir_opt_inline_multi_block_at`; emit dense `0..3` IDs in `recursion_reduce.vri`.
- dependencies: None.
- expected result: Both `tail_call_mutual_and_tre_e2e.vri` and `mir_inline_multiblock_and_f64_leaf_e2e.vri` terminate with exact results on x86-64 `-O0..-O3`.

### Phase 2 — Native x86-64 `sqrtsd` lowering & Windows PE exemption
- files/modules: `compiler/src/ir/mc/mc.vri`, `compiler/src/ir/mc/mc_verify.vri`, `compiler/src/ir/mc/mc_printer/inst_x86.vri`, `compiler/src/backend/codegen_x86.vri`, `compiler/src/backend/mc_encoder_x86_64.vri`, `compiler/src/lower/lir_to_mc/x86_64/intrinsics_core.vri`, `compiler/src/backend/opt_backend.vri`, `compiler/src/pipeline.vri`, `compiler/src/main/driver/config.vri`
- changes: Plumb `MCOpcode.X86_64_SQRTSD_XX`, emit `F2 0F 51 /r`, lower `MIR_INTR_FSQRT` on x86-64 at all `-O0..-O3`, exempt `sqrt` from Windows `E3104`, bump to `2026.2.101`.
- dependencies: Phase 1.
- expected result: `entity_sroa`, `raytrace.vri`, and `nbody.vri` emit `sqrtsd` and run bit-exact on both `windows-x86_64` and `linux-x86_64`.

## 8. Compatibility

- Source compatibility: Unchanged (expands working `math.sqrt` support to Windows PE).
- ABI / ISA: SSE2 `sqrtsd` is mandatory in the x86-64 baseline ISA.
- IEEE-754 semantics: Hardware `sqrtsd` is exact to 0.5 ULP per IEEE-754.

## 9. Migration

No migration required.

## 10. Validation Plan

- 3-stage bit-exact self-host bootstrap on macOS ARM64 (`cmp -s ./bin/virc_s2 ./bin/virc_s3`).
- Regression gate: `benchmarks/suite/vm/vm.vri` `-O0..-O3` -> `1679159690`.
- Assembly check: `--target linux-x86_64 -O3 -S` on `nbody.vri` emits `sqrtsd xmm0, xmm0` and zero `call sqrt`.
- Live execution on `vir-windows` (BOTH WSL2 Debian `linux-x86_64` AND native `windows-x86_64`):
  - `tail_call_mutual_and_tre_e2e.vri` at `-O0`, `-O1`, `-O2`, `-O3` -> `PASS tail_call_mutual_and_tre_e2e`
  - `mir_inline_multiblock_and_f64_leaf_e2e.vri` at `-O0`, `-O1`, `-O2`, `-O3` -> exact output matching macOS ARM64
  - `arm64_entity_sroa_bump_fold_imm_addr_e2e.vri`, `benchmarks/suite/raytrace/raytrace.vri`, `benchmarks/suite/nbody/nbody.vri` at `-O0` and `-O3` on both Windows PE and Linux ELF -> bit-exact outputs.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| `mc_verify.vri` rejects new `X86_64_SQRTSD_XX` opcode | Low | Medium | Explicitly allow `MCOpcode.X86_64_SQRTSD_XX` in `mc_verify.vri`. |
| `sqrt` call inside `@no_opt` function on Windows PE | Low | Low | None of stdlib/tests mark `sqrt` callers `@no_opt`; lowering runs at `-O0..-O3`. |

## 12. Rollback Strategy

Revert the dedicated commit for `VIRC-ISS-0179` and rebuild `./bin/virc` from `097f4eba`.

## 13. Exit Criteria

- [x] implementation completed;
- [x] 3-stage bit-exact self-host bootstrap passes on macOS ARM64;
- [x] `tail_call_mutual_and_tre_e2e.vri` and `mir_inline_multiblock_and_f64_leaf_e2e.vri` pass across `-O0..-O3` on live WSL2 `linux-x86_64` and native `windows-x86_64`;
- [x] `entity_sroa`, `raytrace.vri`, and `nbody.vri` emit native `sqrtsd` and pass bit-exact on both `windows-x86_64` and `linux-x86_64`;
- [x] verification report `VIRC-RPT-0188` created and accepted;
- [x] `VIRC-ISS-0179` closed and committed in 1 dedicated local git commit.

## 14. Related Papers

- `VIRC-ISS-0179` — Source issue.
- `VIRC-ISS-0178` — Preceding x86-64 self-host issue (closed).

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Initial approved plan for `VIRC-ISS-0179`. |
| 2026-12-21 | Marked `COMPLETED` following `VIRC-RPT-0188`. |
| 2026-12-21 | Linked VIRC-RPT-0188 |
