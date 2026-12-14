---
id: "VIRC-ISS-0127"
type: "ISSUE"
domain: "VIRC"
title: "Passing a global Vec or entity variable by ref crashes at runtime with SIGBUS"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-29"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "lowering"
  - "codegen"
  - "globals"
related:
  issues: []
  plans:
    - "VIRC-PLN-0110"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0130"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "sigbus"
  - "globals"
  - "ref"
  - "vec"
  - "miscompilation"
---

# VIRC-ISS-0127 — Passing a global Vec or entity variable by ref crashes at runtime with SIGBUS

## 1. Summary

Declaring a module-level global variable of entity type `Vec` (e.g., `var g_tbl: Vec = 0 as Vec`), initializing it with `vec.withCap(...)`, and passing it to a `ref`-parameter function/method such as `vec.push(g_tbl, 42)` compiles with 0 errors and 0 warnings, but crashes at runtime with `SIGBUS` (exit code `138`) on macOS ARM64.

## 2. Context

- Compiler baseline: `virc 2026.2.43 (self-hosted)`, commit `1e3ffa92`, target `macos-arm64`.
- Discovered when migrating `intervir/middleware/compress.vri`'s lazy-initialized global CRC-32 lookup table from raw `alloc(256 * 8)` + `native_read_i64`/`native_write_i64` to `var g_compress_crc32_table: Vec`.

## 3. Expected Behavior

1. Passing a module-level global entity/`Vec` variable to a function taking `ref v: Vec` (such as `vec.push(g_tbl, 42)`) either passes the valid address/storage of the global variable and mutates it safely without crashing, OR (if globals are prohibited from `ref` passing by spec) is rejected cleanly during semantic analysis with an explicit diagnostic.
2. The compiled program must never silently miscompile into a `SIGBUS` crash at runtime.

## 4. Actual Behavior

The compiler accepts the program with 0 diagnostics and emits a native executable that immediately terminates with `SIGBUS` (`EXIT=138`) when `vec.push(g_tbl, 42)` executes.

## 5. Reproduction

Run with `virc 2026.2.43` (`commit 1e3ffa92`):

```vir
include vec
include rt.syscall

var g_tbl: Vec = 0 as Vec

func main:
    g_tbl = vec.withCap(16)
    vec.push(g_tbl, 42)
    let v = vec.get(g_tbl, 0)
    if v == 42 do write_stdout("GVEC_OK\n" as int, 8) end
end.
```

Command and observed output:

```sh
./bin/virc /tmp/vps_repro/r5_gvec.vri -o /tmp/vps_repro/r5 && /tmp/vps_repro/r5; echo "EXIT=$?"
# Output:
EXIT=138
```

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.43`, commit `1e3ffa92`, macOS ARM64): 11-line reproducer above compiles cleanly (`0 errors`) and crashes at runtime with `EXIT=138` (`SIGBUS`).
- `OBSERVED`: Storing the `Vec` pointer in a global `var g_tbl: int = 0`, constructing `var tbl = vec.withCap(16)` locally, calling `vec.push(tbl, 42)` on the local variable, and storing `g_tbl = tbl as int` runs cleanly and produces the expected value `42`.

## 7. Scope

### Affected

- Lowering and codegen of `ref` arguments and global entity/struct storage (`compiler/src/lower/ast_to_mir/`, `compiler/src/backend/`).
- Any module storing a `Vec`, `Buffer`, `Map`, or other entity in a global `var` and passing it to a `ref` method or function.

### Not affected / Unknown

- `OBSERVED`: Local `var tbl = vec.withCap(16); vec.push(tbl, 42)` works cleanly.
- `NOT_VERIFIED`: Whether the same `SIGBUS` occurs on `linux-arm64` / `linux-x86_64`, whether it affects all global entities passed by `ref` vs only heap-pointer entities (`Vec`, `Buffer`), and whether `g_tbl = vec.withCap(16)` itself corrupts the global slot (e.g., struct copy vs pointer store or unaligned/read-only `.data` section address).

## 8. Impact

High (`S1`): Valid-looking Vir code using standard library `Vec` in a module-level cache or global state compiles cleanly without warning and crashes at runtime with `SIGBUS`.

## 9. Preliminary Analysis

- `CONFIRMED`: Compiling and running the reproducer in Section 5 deterministically exits with `138` (`SIGBUS`).
- `OBSERVED`: Switching the global variable from `Vec` to `int` and routing `vec.push` through a local `var tbl: Vec` eliminates the crash completely.
- `HYPOTHESIS`: Either (a) global entity `var` allocation/addressing in MIR/LIR passes the loaded value (or a misaligned/non-writable data address) instead of the global slot's address when passed to a `ref` parameter, or (b) global `Vec` assignment `g_tbl = vec.withCap(16)` stores into an improperly sized/aligned global slot.
- `NOT_VERIFIED`: Exact MIR/LIR instruction sequence emitted for `g_tbl = vec.withCap(16)` and `vec.push(g_tbl, 42)`.

## 10. Acceptance Criteria

- [ ] The reproducer in Section 5 prints `GVEC_OK` and exits `0` (or, if prohibited by a normative spec rule, is rejected at compile time with a documented diagnostic).
- [ ] Mutating a global `Vec` across multiple `vec.push` calls (including growth/reallocation) and reading back via `vec.get` succeeds without crash or corruption.
- [ ] Passing a user-defined multi-field global `entity` by `ref` and mutating its fields persists across calls.
- [ ] Automated regression test is registered in `./run_tests.sh` and passes.

## 11. Related Papers

### Issues

- None linked yet.

### Plans

- None linked yet.

### Reports

- None linked yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0127). |
| 2026-11-29 | Initial issue created with confirmed SIGBUS (`EXIT=138`) reproduction on virc 2026.2.43 (`1e3ffa92`) |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
