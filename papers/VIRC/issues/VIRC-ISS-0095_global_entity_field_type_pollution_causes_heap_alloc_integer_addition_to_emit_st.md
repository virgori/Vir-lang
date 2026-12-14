---
id: "VIRC-ISS-0095"
type: "ISSUE"
domain: "VIRC"
title: "Global entity field type pollution causes heap alloc integer addition to emit string concatenation and segfault"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-25"
updated: "2026-11-27"
owners:
  - "compiler"
components:
  - "ast-to-mir"
  - "type-infer"
  - "allocator"
  - "runtime"
related:
  issues:
    - "VIRC-ISS-0121"
  plans:
    - "VIRC-PLN-0071"
  reports:
    - "VIRC-RPT-0086"
supersedes: null
superseded_by: null
tags:
  - "type-pollution"
  - "segfault"
  - "heap-alloc"
  - "arm64"
  - "macos-arm64"
  - "2026.2.21"
---

# VIRC-ISS-0095 — Global entity field type pollution causes heap alloc integer addition to emit string concatenation and segfault

## 1. Summary

CONFIRMED on native macOS ARM64 compiler `virc 2026.2.21`: Declaring an entity with a field named `raw: string` in any user module leaks the identifier `raw` into the compiler's global variable type inference table (`g_program_var_type_hash` in `compiler/src/lower/ast_to_mir/context.vri`). During AST-to-MIR lowering of `heap_alloc` in `vir/rt/alloc.vri`, the local variable `let raw = native_read_i64(block, 0)` is mistakenly inferred as `string`. Subsequent dataflow propagates `string` type to `block_size` and `remainder`, causing the integer pointer arithmetic `let next_block = rem_block + remainder` to lower into a string concatenation call `_rt_str_cat` (`bl _rt_str_cat`). At runtime, `_rt_str_cat` dereferences raw pointer `0x3fffa0 - 8` (`0x3fff98`) expecting a length header, immediately aborting the process with `EXC_BAD_ACCESS` (SIGSEGV, code 139).

## 2. Context

- Compiler: `virc 2026.2.21` (self-hosted native compiler on macOS arm64).
- Target: `macos-arm64`, optimization levels `-O0` through `-O3`.
- Source Files:
  - `compiler/src/lower/ast_to_mir/context.vri` (lines 420–430, 469–481, 1038–1041).
  - `compiler/src/lower/ast_to_mir/expr_ops.vri` (lines 107–117).
  - `vir/rt/alloc.vri` (lines 744–755, `heap_alloc`).
- Trigger: An entity in user code declaring `raw: string` (e.g. `entity ParsedFormula: raw: string ...`).

## 3. Expected Behavior

Entity field declarations must remain strictly scoped to their declaring entity (`EntityName.fieldName`). Local variable type inference in functions—especially in standard library runtime internals like `heap_alloc`—must be strictly lexically scoped to the enclosing function body and must never inherit types from unrelated entity field names across the compilation unit. In `vir/rt/alloc.vri`:
```vir
let raw = native_read_i64(block, 0)
let block_size = raw bit_and bnot(FLAG_MASK)
let remainder = block_size - needed
let next_block = rem_block + remainder
```
Both `rem_block` and `remainder` are `int` addresses/offsets. The binary operator `+` MUST emit the native 64-bit integer addition instruction `add x20, x21, x22`.

## 4. Actual Behavior

When any entity with field `raw: string` is parsed, `context.vri:1040` executes:
```vir
field_t = ast_node_name2(field)
if field_t != 0 and fat_str_len(field_t) > 0 do
    set_program_var_type(field_name, field_t)
end
```
This inserts `("raw", "string")` into `g_program_var_type_hash`. For every subsequent function lowering, `reset_var_type_scope()` copies all `g_program_var_type_names` into `g_var_type_hash`.

When lowering `heap_alloc`:
1. `let raw = native_read_i64(...)` has identifier `raw`.
2. `infer_expr_type_name("raw")` consults `get_var_type("raw")`, which returns `"string"`.
3. `let block_size = raw bit_and bnot(FLAG_MASK)` inherits `"string"`.
4. `let remainder = block_size - needed` inherits `"string"`.
5. At `let next_block = rem_block + remainder`, `expr_ops.vri:111` checks:
   `if mop_i == 4 and (is_string_type_name(bin_lt) or is_string_type_name(bin_rt))`
   Since `bin_rt` (`remainder`) is inferred as `"string"`, the compiler lowers `+` to `MIR_INTR_BUILTIN` 11 (`_rt_str_cat`).
6. At runtime on macOS ARM64:
   ```text
   * thread #1, stop reason = EXC_BAD_ACCESS (code=1, address=0x3fff98)
       frame #0: 0x00000001000d49e4 fanqie`
   ->  0x1000d49e4: ldr    x3, [x3]
       0x1000d49e8: add    x4, x2, x3
   ```
   `x1` holds `0x3fffa0` (the 4MB initial heap usable size integer `4194208`). `_rt_str_cat` executes `sub x3, x1, #8` (`0x3fff98`) and attempts `ldr x3, [0x3fff98]`, crashing with segmentation fault.

## 5. Reproduction

Compile the following minimal standalone 12-line Vir program:

```vir
##
 # Reproduction: VIRC-ISS-0095
 ##
include stdio
include cli

entity MaliciousType:
    raw: string
end.

func main():
    io.print("Prompt: ")
    let line = cli.ask("test> ")
    io.println("Read: " + line)
end.
```

### Execution:
```bash
/Users/gengyang/Vir-3.0/bin/virc -q repro_iss_0095.vri -o /tmp/repro_iss_0095
printf "hello\n" | /tmp/repro_iss_0095
```

### Result:
```text
Prompt: test> [1]    91422 segmentation fault  printf "hello\n" | /tmp/repro_iss_0095
Exit code: 139
```

When `raw: string` is renamed to `rawInput: string`, the exact same program compiles to native integer addition and exits cleanly with code `0`.

## 6. Evidence

### 6.1 Compiler Source Code Analysis

In `compiler/src/lower/ast_to_mir/context.vri`:
```vir
# Line 1038-1041:
field_t = ast_node_name2(field)
if field_t != 0 and fat_str_len(field_t) > 0 do
    set_program_var_type(field_name, field_t) # <-- DEFECT: Unqualified field name added to global variable table
end

# Line 420-430:
func reset_var_type_scope():
    ...
    if g_program_var_type_names != 0 do
        var i = 0
        when i < vec_len_rt(g_program_var_type_names) loop
            set_var_type(
                vec_get_rt(g_program_var_type_names, i) as string,
                vec_get_rt(g_program_var_type_values, i) as string
            )
            i = i + 1
        end
    end
end.
```

### 6.2 Disassembly of Corrupted `_heap_alloc` (ARM64)

Compiled with `raw: string`:
```asm
LBB_241_53:
    ldr x10, [fp, #-128]
    orr x20, x25, x10
    mov x0, x24
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    add x21, x24, x25
    movz x10, #1
    orr x20, x22, x10
    mov x0, x21
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    mov x0, x21
    movz x1, #8
    mov x2, x25
    add x9, x0, x1
    str x2, [x9]
    mov x0, x21
    mov x1, x22
    bl _rt_str_cat        ; <-- DEFECT: Calling string concatenation on heap block offsets!
```

Compiled with `rawInput: string`:
```asm
    mov x0, x21
    movz x1, #8
    mov x2, x25
    add x9, x0, x1
    str x2, [x9]
    add x20, x21, x22     ; <-- CORRECT: Native 64-bit integer addition
    mov x0, x20
```

### 6.3 Register Dump at Crash Point

```text
General Purpose Registers:
        x0 = 0x00000001002a0050  (rem_block heap address)
        x1 = 0x00000000003fffa0  (remainder: 4194208 bytes, NOT a string!)
        x2 = 0x0000000000000000
        x3 = 0x00000000003fff98  (x1 - 8: out-of-bounds pointer)
        lr = 0x0000000100018f58  (_heap_alloc + offset)
        pc = 0x00000001000d49e4  (_rt_str_cat + offset)
```

## 7. Scope

### Affected
- Any Vir program defining an entity whose field name matches a local variable name in the runtime or standard library where the types differ.
- Specifically catastrophic when an entity field has type `string` and the matching runtime local variable is used in integer arithmetic (`+` or `==` or `!=`).

### Not Affected / Workaround
- Entities whose field names do not collide with runtime variable names.
- Workaround: Avoid generic local variable names (`raw`, `data`, `len`, `ptr`, `base`) as top-level entity field names; use prefixed identifiers like `formulaRaw`, `inputData`.

## 8. Impact

Severity: **S1** (Critical compiler correctness defect leading to silent memory corruption and immediate SIGSEGV crashes at runtime).
Priority: **P1** (Must be fixed in compiler frontend/lowering).

Any ordinary user-space data model can silently break the compiler's own memory allocator without any compilation error or warning.

## 9. Preliminary Analysis

- **CONFIRMED**: Entity fields registered via `set_program_var_type` in `context.vri:1040` enter `g_program_var_type_hash` with unqualified names.
- **CONFIRMED**: `reset_var_type_scope()` re-injects all program-wide field names into the local variable type table for every single function compiled.
- **CONFIRMED**: `_heap_alloc` emits `bl _rt_str_cat` for `rem_block + remainder` solely due to this type pollution.
- **PROPOSED FIX**:
  1. Remove `set_program_var_type(field_name, field_t)` from entity field processing in `context.vri:1040`. Entity fields must only be recorded in `g_scoped_field_hash` with qualified keys (`EntityName.fieldName`).
  2. Ensure `g_program_var_type_hash` only records true file-level global variables (`var` / `let` at top level), never member fields of entities.

## 10. Acceptance Criteria

- [x] `compiler/src/lower/ast_to_mir/context.vri` does not populate `g_program_var_type_hash` with unqualified entity field names.
- [x] Reproduction probe `repro_iss_0095.vri` compiles and runs with exit code `0` across `-O0`, `-O1`, `-O2`, `-O3`.
- [x] Assembly output for `vir/rt/alloc.vri` (`_heap_alloc`) emits `add` for `rem_block + remainder` regardless of user entity field names.
- [x] Regression test added to compiler test suite `tests/strict_v2/entity_field_name_collision_e2e.vri` verifying entity field name collisions with runtime locals do not pollute inference.
- [x] Self-hosting multi-stage compiler bootstrap passes cleanly.

## 11. Related Papers

### Issues
- `VIRC-ISS-0088`: String equality compares addresses instead of UTF-8 contents.
- `STLB-ISS-0042`: Registered allocator realloc aborts during ordinary buffer growth.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-25 | Initial issue created following independent LLDB disassembly analysis and minimal 12-line reproduction. |
| 2026-10-25 | Linked VIRC-PLN-0071 |
| 2026-10-25 | Linked VIRC-RPT-0086 |
| 2026-10-25 | Resolved and verified under VIRC-PLN-0071 and VIRC-RPT-0086. Status moved to CLOSED. |
| 2026-11-27 | Linked VIRC-ISS-0121 |
