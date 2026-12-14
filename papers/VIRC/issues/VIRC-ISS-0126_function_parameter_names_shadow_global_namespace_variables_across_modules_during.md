---
id: "VIRC-ISS-0126"
type: "ISSUE"
domain: "VIRC"
title: "Function parameter names shadow global namespace variables across modules during semantic analysis"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-11-29"
updated: "2026-12-07"
owners:
  - "compiler"
components:
  - "semantic"
  - "symbol-table"
  - "type-checking"
  - "ufcs"
related:
  issues:
    - "VIRC-ISS-0121"
  plans:
    - "VIRC-PLN-0110"
    - "VIRC-PLN-0115"
  reports:
    - "VIRC-RPT-0130"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "shadowing"
  - "scope"
  - "semantic"
  - "namespace"
  - "e3021"
  - "e3022"
---

# VIRC-ISS-0126 — Function parameter names shadow global namespace variables across modules during semantic analysis

## 1. Summary

Declaring a function parameter (or local binding) in one function/module with the same name as a global namespace variable (such as `buffer`, `slice`, `exp`, or `count`) corrupts the resolved type of that global variable in completely unrelated functions and modules during semantic analysis. Downstream callers attempting dot-namespace method calls (e.g., `buffer.new(...)`, `slice.get(...)`) then fail semantic analysis with `[E3021]` (`Unresolved UFCS member`) and `[E3022]` (`Wrong argument count in UFCS invocation`).

## 2. Context

- Compiler baseline: `virc 2026.2.43 (self-hosted)`, commit `1e3ffa92`.
- Related to `VIRC-ISS-0121` (which tracks string-name type leakage across the Semantic → Lowering `ast_to_mir` boundary), but this defect manifests **inside Semantic Analysis itself** before lowering runs.
- Observed repeatedly in production codebases:
  - `stdlib/vir/gpu/vulkan.vri` declaring `func vulkanFreeBuffer(..., ref buffer: VulkanBuffer)` broke every `buffer.new` / `buffer.push` / `buffer.free` call in `VirAI/src/main.vri` with `[E3021]`/`[E3022]`.
  - `stdlib/vir/protocol/http1_parser.vri:72` declaring `func parse_slice(ref this: Http1Parser, slice: BufferSlice)` broke every `slice.new` / `slice.get` / `slice.set` call in `intervir/network/socket.vri` when compiled via `intervir/tests/unit/test_app_test_client.vri`.
  - `intervir/http/context.vri` and `VirAI/src/session/kv_cache.vri` declaring a parameter or local named `buffer` caused the exact same `[E3021]`/`[E3022]` failure on `buffer.*` in unrelated modules.

## 3. Expected Behavior

1. Function parameters and local variables are strictly lexically scoped to their declaring function body and MUST NOT overwrite or pollute the type of any global variable, namespace binding (`var buffer: BufferNamespace`, `var slice: SliceNamespace`), or symbol in another function or module.
2. Defining `func helper(ref buffer: MyBuf)` in module A MUST NOT affect `buffer.new(...)` in module B or in `main`.

## 4. Actual Behavior

Defining a parameter `ref buffer: MyBuf` in an unrelated function `helper` causes semantic analysis of `main` to resolve the global `buffer` receiver to `MyBuf` instead of `BufferNamespace`, emitting `[E3021]` and `[E3022]` on `buffer.new`, `buffer.push`, and `buffer.free`.

## 5. Reproduction

Run with `virc 2026.2.43` (`commit 1e3ffa92`):

```vir
include buffer

entity MyBuf:
    x: int
end.

func helper(ref buffer: MyBuf) -> int:
    out buffer.x
end.

func main:
    var b = buffer.new(16)
    buffer.push(b, 65)
    buffer.free(b)
end.
```

Command:

```sh
./bin/virc /tmp/vps_repro/r3_shadow.vri -o /tmp/vps_repro/r3
```

Observed output:

```text
[/tmp/vps_repro/r3_shadow.vri:9:20] [E3021] Unresolved UFCS member: no entity method, callable field, or free function
[/tmp/vps_repro/r3_shadow.vri:10:1] [E3022] Wrong argument count in UFCS invocation
[/tmp/vps_repro/r3_shadow.vri:11:1] [E3022] Wrong argument count in UFCS invocation
virc: 3 error(s), 0 warning(s)
virc: semantic analysis found 3 error(s)
virc: compilation aborted — 3 semantic error(s)
```

## 6. Evidence

- `CONFIRMED` (`virc 2026.2.43`, commit `1e3ffa92`): 12-line reproducer above fails semantic analysis with 3 errors (`[E3021]`, 2× `[E3022]`) purely because an uncalled sibling function `helper` has a parameter named `buffer`.
- `CONFIRMED` (real stdlib collision): `stdlib/vir/protocol/http1_parser.vri:72` (`func parse_slice(ref this: Http1Parser, slice: BufferSlice)`) triggers `[E3021]` on `slice.new`/`slice.get`/`slice.set` in `intervir/network/socket.vri` whenever `http1.parser` is transitively imported (e.g. `intervir/tests/unit/test_app_test_client.vri`).
- `OBSERVED`: Renaming `ref buffer: VulkanBuffer` → `ref vkBuf: VulkanBuffer` in `stdlib/vir/gpu/vulkan.vri` immediately resolved all 10 `[E3021]`/`[E3022]` errors in `VirAI/src/main.vri`.

## 7. Scope

### Affected

- Semantic symbol registration, scope isolation, and type-inference / UFCS member resolution passes (`compiler/src/semantic/`).
- Every project combining multiple stdlib/user modules that use dot-namespace globals (`buffer`, `slice`, `vec`, `string`, `time`, `json`, etc.) alongside ordinary parameter names.

### Not affected / Unknown

- `NOT_VERIFIED`: Whether the exact flat table leak occurs in Pass 2 (symbol registration), Pass 3 (name resolution), Pass 5 (type inference), or Pass 6 (type checking / UFCS dispatch), and whether non-`ref` parameters and local `var`/`let` declarations leak through the exact same table.

## 8. Impact

High (`S1`): Any stdlib or third-party module using common parameter names (`buffer`, `slice`, `string`, `time`, `count`, `exp`) silently breaks compilation of unrelated modules using canonical dot-namespace APIs, making modular composition fragile in large projects.

## 9. Preliminary Analysis

- `CONFIRMED`: Parameter type information from `helper(ref buffer: MyBuf)` leaks across function boundaries into `main` during semantic analysis (prior to MIR lowering).
- `OBSERVED`: The failure symptom (`[E3021]`/`[E3022]`) occurs even when `helper` is never called and even when `helper` lives in a different imported stdlib module (`http1_parser.vri`, `vulkan.vri`).
- `HYPOTHESIS`: Semantic type inference / UFCS receiver type lookup queries a flat name-keyed symbol/type map that retains or overwrites global variable entries with function parameter types instead of resolving strictly through lexical scope frames / `binding_id`.
- `NOT_VERIFIED`: Whether fixing `VIRC-ISS-0121` alone resolves this defect — `VIRC-ISS-0121` targets the Semantic → Lowering boundary, so semantic scope isolation must be verified independently.

## 10. Acceptance Criteria

- [ ] The minimal reproducer in Section 5 compiles with 0 errors and executes cleanly.
- [ ] Importing `stdlib/vir/protocol/http1_parser.vri` alongside `include slice` allows `slice.new`, `slice.get`, and `slice.set` to compile cleanly without renaming `parse_slice`'s parameter.
- [ ] Parameter and local variable names (`buffer`, `slice`, `vec`, `time`, `exp`, `count`) inside any function/module never alter the resolved type of globals or bindings in any other function/module.
- [ ] Automated cross-module regression test is registered in `./run_tests.sh` and passes.

## 11. Related Papers

### Issues

- `VIRC-ISS-0121` (tracks downstream Semantic → Lowering string-name type table leakage)

### Plans

- None linked yet.

### Reports

- None linked yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIRC-ISS-0126). |
| 2026-11-29 | Initial issue created with confirmed reproduction on virc 2026.2.43 (`1e3ffa92`) and linked to `VIRC-ISS-0121` |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
