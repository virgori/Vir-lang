---
id: "VIRC-ISS-0204"
type: "ISSUE"
domain: "VIRC"
title: "MIR optimizer -O2/-O3 breaks arena active state at CFG merge (MEM-DEEP-004 E6001)"
status: "RESOLVED"
severity: "S1"
priority: "P1"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "compiler-team"
components:
  - "compiler/mir-opt"
  - "compiler/mir-verifier"
  - "compiler/pipeline"
related:
  issues: []
  plans:
    - "VIRC-PLN-0181"
  reports:
    - "VIRC-RPT-0213"
supersedes: null
superseded_by: null
tags:
  - "mir-opt"
  - "arena"
  - "cfg-merge"
  - "e6001"
  - "o2"
  - "o3"
  - "memory-contract"
---

# VIRC-ISS-0204 — MIR optimizer -O2/-O3 breaks arena active state at CFG merge (MEM-DEEP-004 E6001)

## 1. Summary

Compiling the memory contract test `MEM-DEEP-004` (`tests/memory_contract/arena_cross_function_nested_escape.vri`) at `-O2` or `-O3` fails inside the post-optimizer MIR memory contract verifier with `E6001: MIR memory contract verification failed; stage=after optimizer; invariant=arena active state disagrees at CFG merge; block=3`. The same file compiles and passes cleanly at `-O0` and `-O1`.

This failure is **pre-existing** from baseline `virc 2026.2.121` and persists identically in `virc 2026.2.122`.

## 2. Context

The Vir memory contract verifier (`compiler/src/ir/mir/opt/verifier.vri`) runs a forward dataflow check over reachable MIR basic blocks (`in_state` per block) to verify that every `MIR_MEM_MARK` / `MIR_MEM_RESET` pair stays balanced along all control-flow paths and that arena active state agrees at every CFG merge point (lines 274–291).

During full optimization-level verification of `tests/memory_contract/manifest.tsv` (152 tests) on `virc 2026.2.122`:
- `-O0`: 152/152 PASS
- `-O1`: 152/152 PASS
- `-O2`: 151/152 PASS (1 FAIL: `MEM-DEEP-004`)
- `-O3`: 151/152 PASS (1 FAIL: `MEM-DEEP-004`)

`MEM-DEEP-004` is the sole failing case across all 152 memory contract tests at `-O2`/`-O3`.

## 3. Expected Behavior

`tests/memory_contract/arena_cross_function_nested_escape.vri` must compile cleanly at `-O0`, `-O1`, `-O2`, and `-O3`, pass post-optimizer MIR memory contract verification, and print `1597` at runtime.

## 4. Actual Behavior

At `-O2` and `-O3`, `virc` aborts compilation after the MIR optimizer stage with:

```text
virc: error [E6001]: MIR memory contract verification failed; stage=
after optimizer
; invariant=
arena active state disagrees at CFG merge
; block=
3
; instruction=
-1
; source_origin=
-1
```

## 5. Reproduction

Minimal reproducer (existing fixture `tests/memory_contract/arena_cross_function_nested_escape.vri`):

```vir
# CONTRACT: MEM-DEEP-004
# EXPECT: 1597
func build() -> [int]:
    arena:
        arena:
            arena:
                var local = [987, 1597]
                out local
            end
        end
    end
end.

func main:
    var result = [0]
    arena:
        arena:
            result = build()
        end
    end
    print result[1]
end.
```

Commands:

```bash
# Passes:
./bin/virc -O0 tests/memory_contract/arena_cross_function_nested_escape.vri -o /tmp/mem_deep_004_o0 && /tmp/mem_deep_004_o0
./bin/virc -O1 tests/memory_contract/arena_cross_function_nested_escape.vri -o /tmp/mem_deep_004_o1 && /tmp/mem_deep_004_o1

# Fails with E6001:
./bin/virc -O2 tests/memory_contract/arena_cross_function_nested_escape.vri -o /tmp/mem_deep_004_o2
./bin/virc -O3 tests/memory_contract/arena_cross_function_nested_escape.vri -o /tmp/mem_deep_004_o3
```

## 6. Evidence

- Repro executed on `virc 2026.2.122 (self-hosted)` (macOS ARM64):
  - `./bin/virc -O2 tests/memory_contract/arena_cross_function_nested_escape.vri -o /tmp/mem_deep_004_o2` -> `E6001` (`stage=after optimizer`, `invariant=arena active state disagrees at CFG merge`, `block=3`).
  - Identical `E6001` failure confirmed on baseline `virc 2026.2.121` prior to `VIRC-ISS-0202` (recorded in `VIRC-RPT-0209`).
- Full memory contract suite (`tests/memory_contract/manifest.tsv`, 152 tests) on `virc 2026.2.122`:
  - `-O0`: 152/152 PASS
  - `-O1`: 152/152 PASS
  - `-O2`: 151/152 PASS (`MEM-DEEP-004` FAIL)
  - `-O3`: 151/152 PASS (`MEM-DEEP-004` FAIL)
- Verifier failure site: `compiler/src/ir/mir/opt/verifier.vri` lines 284–286 (`if prev_st != curr_st do out mir_verify_fail("arena active state disagrees at CFG merge", succ_b, -1, -1) end`).
- `-O2`+ inline pool activation site: `compiler/src/main/driver/pipeline/step_parallel.vri` lines 564–568 (`if opt_level >= 2 & vec_len_rt(inline_mir_funcs) > 0 do vircParallelPrepareInlinePool(inline_mir_funcs)`).

## 7. Scope

### Affected

- `-O2` and `-O3` MIR optimization pipeline for functions involving cross-function calls returning heap/array values out of deeply nested `arena:` blocks (`MEM-DEEP-004`).
- Post-optimizer MIR memory contract verification (`E6001`).

### Not affected / Unknown

- `-O0` and `-O1` compilation (152/152 memory contract tests pass).
- The other 151 memory contract tests at `-O2` and `-O3` (all pass).
- Root-cause isolation between `-O2`+ MIR inlining (`compiler/src/ir/mir/opt/inlining.vri`) and CFG/DCE/SCCP/GVN passes (`compiler/src/ir/mir/opt/{cfg,dce,sccp,gvn}.vri`) is not yet isolated by per-pass dump.

## 8. Impact

- Blocks clean `-O2` and `-O3` release builds for valid Vir programs that return promoted values across nested `arena:` blocks and cross-function boundaries.
- Prevents `tests/memory_contract/manifest.tsv` from reaching 100% pass rate across all optimization levels (`-O0`..`-O3`).

## 9. Preliminary Analysis

- **CONFIRMED:** `MEM-DEEP-004` passes `-O0` and `-O1` and fails at `-O2` and `-O3` with `E6001` (`stage=after optimizer`, `invariant=arena active state disagrees at CFG merge`, `block=3`) on both `virc 2026.2.121` and `virc 2026.2.122`.
- **CONFIRMED:** The failure is emitted by `compiler/src/ir/mir/opt/verifier.vri:285` after the MIR optimizer runs, meaning pre-optimizer MIR lowering passed verification and an `-O2`+ transformation altered CFG reachability or `MIR_MEM_MARK`/`MIR_MEM_RESET` balance.
- **OBSERVED:** `vircParallelPrepareInlinePool` in `compiler/src/main/driver/pipeline/step_parallel.vri:564` is enabled specifically at `opt_level >= 2`, and `MEM-DEEP-004` contains a tiny callee `build()` called inside nested `arena:` blocks in `main`.
- **HYPOTHESIS:** MIR inlining (`compiler/src/ir/mir/opt/inlining.vri`) of `build()` into `main()` (which has nested `arena:` marks/resets and an early `out local` return) splices blocks or rewires exit edges in a way that creates mismatched `arena` active state at merge block `3`, or a subsequent `-O2` CFG/DCE/SCCP/GVN pass (`cfg.vri`, `dce.vri`, `sccp.vri`, `gvn.vri`) simplifies a branch around `MIR_MEM_MARK`/`MIR_MEM_RESET` without preserving arena-state invariants.
- **NOT_VERIFIED:** Exact offending MIR pass and exact before/after MIR dump of `main()` and `build()` at `-O2`.

## 10. Acceptance Criteria

- [x] Isolate the exact `-O2`+ MIR pass responsible for the CFG merge arena-state mismatch in `MEM-DEEP-004` with before/after MIR dumps.
- [x] Fix the offending pass (preserving `VIR-SPC-0005` arena mark/reset balance across inlining and CFG transforms) without weakening `compiler/src/ir/mir/opt/verifier.vri`.
- [x] `tests/memory_contract/arena_cross_function_nested_escape.vri` (`MEM-DEEP-004`) compiles and prints `1597` at `-O0`, `-O1`, `-O2`, and `-O3`.
- [x] Full `tests/memory_contract/manifest.tsv` (162/162) passes at `-O0`, `-O1`, `-O2`, and `-O3` with Stage-3 bit-exact self-hosted `virc 2026.2.125`.

## 11. Related Papers

### Specs

- `VIR-SPC-0005`

### Issues

- `VIRC-ISS-0202`

### Plans

- None

### Reports

- `VIRC-RPT-0209`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-22 | Initial issue opened from `-O0`..`-O3` memory contract audit on `virc 2026.2.121` / `2026.2.122` |
| 2026-12-22 | Linked VIRC-PLN-0181 |
| 2026-12-22 | Linked VIRC-RPT-0213 |
