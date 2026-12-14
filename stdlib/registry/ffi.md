---
module: ffi
title: Foreign Function Interface
summary: Dynamic C shared library loading, symbol resolution, typed invocation framing, and C string conversion.
source:
  - name: ffi
    path: vir/ffi/ffi.vri
status: draft
notes: >-
  Provides portable dynamic library binding (dlopen, dlsym, dlclose), type-erased C ABI calling
  conventions with arity dispatch, and manual memory C-string bridges for native library interoperability.
---

# Foreign Function Interface

The `ffi` module provides runtime bindings for loading native shared objects (`.so`, `.dylib`),
resolving exported symbols, constructing type-safe argument frames, and executing native foreign
functions from Vir.

```vir
import DynLib, lib_open, lib_symbol, lib_close from ffi
import CType, CFuncType, cfunc_type from ffi
import ffi_call, cval_i64, cval_str from ffi
import Result, isSuccess, unwrap from result

func main:
    var res = lib_open("libc.dylib")
    if isSuccess(res) do
        var lib = unwrap(res) as DynLib
        let sym_res = lib_symbol(lib, "puts")
        lib_close(lib)
    end
    out 0
end.
```

## Boundary

| In `ffi` | Not in `ffi` |
|---|---|
| Dynamic library loading (`dlopen`, `dlsym`, `dlclose`) | Direct static compiler linking → compiler linker backend |
| Type-erased native argument marshalling and arity dispatch | Automatic C header parsing / bindgen generator → tooling |
| C-string null-terminated memory allocation and conversion | High-level string formatting and manipulation → [`string`](string.md) |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `DynLib` | `ffi.Library` | `entity Library: handle: ptr, path: string` | `vir/ffi/ffi.vri` | rename |
| `CType` | `ffi.Type` | `enum Type: Void, I8, I16, I32, I64, U8, U16, U32, U64, F32, F64, Ptr, Str, Bool` | `vir/ffi/ffi.vri` | rename |
| `CFuncType` | `ffi.FunctionType` | `entity FunctionType: args: Vec, ret: Type` | `vir/ffi/ffi.vri` | rename |
| `CValue` | `ffi.Value` | `entity Value: tag: Type, integerValue: int, floatValue: float, pointerValue: ptr` | `vir/ffi/ffi.vri` | rename |
| `lib_open` | `ffi.open` | `ffi.open(path: string) -> Result of (Library)` | `vir/ffi/ffi.vri` | rename |
| `lib_close` | `ffi.close` | `ffi.close(ref library: Library) -> int` | `vir/ffi/ffi.vri` | rename |
| `lib_symbol` | `ffi.symbol` | `ffi.symbol(ref library: Library, name: string) -> Result of (ptr)` | `vir/ffi/ffi.vri` | rename |
| `cfunc_type` | `ffi.functionType` | `ffi.functionType(args: Vec, returnType: Type) -> FunctionType` | `vir/ffi/ffi.vri` | rename |
| `cval_i64` | `ffi.valueInteger` | `ffi.valueInteger(value: int) -> Value` | `vir/ffi/ffi.vri` | rename |
| `cval_f64` | `ffi.valueFloat` | `ffi.valueFloat(value: float) -> Value` | `vir/ffi/ffi.vri` | rename |
| `cval_ptr` | `ffi.valuePointer` | `ffi.valuePointer(pointer: ptr) -> Value` | `vir/ffi/ffi.vri` | rename |
| `cval_str` | `ffi.valueString` | `ffi.valueString(text: string) -> Value` | `vir/ffi/ffi.vri` | rename |
| `ffi_call` | `ffi.call` | `ffi.call(targetFunction: ptr, ref signature: FunctionType, ref arguments: Vec) -> Result of (Value)` | `vir/ffi/ffi.vri` | rename |
| `cstr_len` | `ffi.cStringLength` | `ffi.cStringLength(pointer: ptr) -> int` | `vir/ffi/ffi.vri` | rename |
| `cstr_to_string` | `ffi.cStringToString` | `ffi.cStringToString(pointer: ptr) -> string` | `vir/ffi/ffi.vri` | rename |
| `string_to_cstr` | `ffi.stringToCString` | `ffi.stringToCString(ref text: string) -> ptr` | `vir/ffi/ffi.vri` | rename |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `ffi.Library` | `ffi.Library` | `entity Library` | stable |
| `ffi.Type` | `ffi.Type` | `enum Type` | stable |
| `ffi.FunctionType` | `ffi.FunctionType` | `entity FunctionType` | stable |
| `ffi.Value` | `ffi.Value` | `entity Value` | stable |
| `ffi.open` | `ffi.open` | `ffi.open(path: string) -> Result of (Library)` | stable |
| `ffi.close` | `ffi.close` | `ffi.close(ref library: Library) -> int` | stable |
| `ffi.symbol` | `ffi.symbol` | `ffi.symbol(ref library: Library, name: string) -> Result of (ptr)` | stable |
| `ffi.functionType` | `ffi.functionType` | `ffi.functionType(args: Vec, returnType: Type) -> FunctionType` | stable |
| `ffi.valueInteger` | `ffi.valueInteger` | `ffi.valueInteger(value: int) -> Value` | stable |
| `ffi.valueFloat` | `ffi.valueFloat` | `ffi.valueFloat(value: float) -> Value` | stable |
| `ffi.valuePointer` | `ffi.valuePointer` | `ffi.valuePointer(pointer: ptr) -> Value` | stable |
| `ffi.valueString` | `ffi.valueString` | `ffi.valueString(text: string) -> Value` | stable |
| `ffi.call` | `ffi.call` | `ffi.call(targetFunction: ptr, ref signature: FunctionType, ref arguments: Vec) -> Result of (Value)` | stable |
| `ffi.cStringLength` | `ffi.cStringLength` | `ffi.cStringLength(pointer: ptr) -> int` | stable |
| `ffi.cStringToString` | `ffi.cStringToString` | `ffi.cStringToString(pointer: ptr) -> string` | stable |
| `ffi.stringToCString` | `ffi.stringToCString` | `ffi.stringToCString(ref text: string) -> ptr` | stable |

---

<a id="ffi.Library"></a>
## `ffi.Library`

<!--
id: ffi.Library
api: ffi.Library
previous: DynLib
-->

```vir
entity Library:
    handle: ptr
    path: string
```

Encapsulates an open native dynamic shared library handle.

---

<a id="ffi.Type"></a>
## `ffi.Type`

<!--
id: ffi.Type
api: ffi.Type
previous: CType
-->

```vir
enum Type:
    Void
    I8
    I16
    I32
    I64
    U8
    U16
    U32
    U64
    F32
    F64
    Ptr
    Str
    Bool
```

Foreign C ABI primitive data types.

---

<a id="ffi.FunctionType"></a>
## `ffi.FunctionType`

<!--
id: ffi.FunctionType
api: ffi.FunctionType
previous: CFuncType
-->

```vir
entity FunctionType:
    args: Vec
    ret: Type
```

Descriptor of foreign function signature containing formal parameter types and return type.

---

<a id="ffi.Value"></a>
## `ffi.Value`

<!--
id: ffi.Value
api: ffi.Value
previous: CValue
-->

```vir
entity Value:
    tag: Type
    integerValue: int
    floatValue: float
    pointerValue: ptr
```

Tagged union representation of an argument or return value across the foreign function boundary.

---

<a id="ffi.open"></a>
## `ffi.open`

<!--
id: ffi.open
api: ffi.open
previous: lib_open
-->

```vir
ffi.open(path: string) -> Result of (Library)
```

Loads a dynamic shared library into the current process address space. If `path` is empty, opens the main executable process image.

### Parameters

#### `path: string`

Filesystem path to shared object (`.so` or `.dylib`), or empty string for self.

### Returns

`Result.Success(Library)` on successful load, or `Result.Failure(message)` with dynamic linker diagnostic.

### Errors

Returns `Failure` if file is missing, architecture mismatches, or dependencies are unresolved.

### Example

```vir
let lib = ffi.open("libm.dylib")
```

---

<a id="ffi.close"></a>
## `ffi.close`

<!--
id: ffi.close
api: ffi.close
previous: lib_close
-->

```vir
ffi.close(ref library: Library) -> int
```

Decrements library reference count and unloads dynamic image if count reaches zero.

---

<a id="ffi.symbol"></a>
## `ffi.symbol`

<!--
id: ffi.symbol
api: ffi.symbol
previous: lib_symbol
-->

```vir
ffi.symbol(ref library: Library, name: string) -> Result of (ptr)
```

Resolves symbol address of exported function or global variable by name.

### Parameters

#### `library: Library`

Loaded dynamic library handle.

#### `name: string`

Exported C symbol identifier.

### Returns

`Result.Success(ptr)` containing memory address of symbol, or `Result.Failure(message)`.

### Errors

Returns `Failure` if symbol is not exported by library.

---

<a id="ffi.functionType"></a>
## `ffi.functionType`

<!--
id: ffi.functionType
api: ffi.functionType
previous: cfunc_type
-->

```vir
ffi.functionType(args: Vec, returnType: Type) -> FunctionType
```

Constructs a foreign function signature descriptor.

---

<a id="ffi.valueInteger"></a>
## `ffi.valueInteger`

<!--
id: ffi.valueInteger
api: ffi.valueInteger
previous: cval_i64
-->

```vir
ffi.valueInteger(value: int) -> Value
```

Boxes an integer as a foreign `Type.I64` argument value.

---

<a id="ffi.valueFloat"></a>
## `ffi.valueFloat`

<!--
id: ffi.valueFloat
api: ffi.valueFloat
previous: cval_f64
-->

```vir
ffi.valueFloat(value: float) -> Value
```

Boxes a floating-point number as a foreign `Type.F64` argument value.

---

<a id="ffi.valuePointer"></a>
## `ffi.valuePointer`

<!--
id: ffi.valuePointer
api: ffi.valuePointer
previous: cval_ptr
-->

```vir
ffi.valuePointer(pointer: ptr) -> Value
```

Boxes a memory address pointer as a foreign `Type.Ptr` argument value.

---

<a id="ffi.valueString"></a>
## `ffi.valueString`

<!--
id: ffi.valueString
api: ffi.valueString
previous: cval_str
-->

```vir
ffi.valueString(text: string) -> Value
```

Boxes a Vir string pointer as a foreign `Type.Str` argument value.

---

<a id="ffi.call"></a>
## `ffi.call`

<!--
id: ffi.call
api: ffi.call
previous: ffi_call
-->

```vir
ffi.call(targetFunction: ptr, ref signature: FunctionType, ref arguments: Vec) -> Result of (Value)
```

Invokes target foreign function pointer with type-erased argument vector according to native C calling convention. Supports up to 4 arguments in current phase.

### Parameters

#### `targetFunction: ptr`

Resolved function address.

#### `signature: FunctionType`

Formal parameter and return type metadata.

#### `arguments: Vec`

Supplied argument values (`Vec of (Value)`).

### Returns

`Result.Success(Value)` holding invocation return value.

### Errors

Returns `Failure` on arity mismatch, null target pointer, or unsupported argument count (> 4).

---

<a id="ffi.cStringLength"></a>
## `ffi.cStringLength`

<!--
id: ffi.cStringLength
api: ffi.cStringLength
previous: cstr_len
-->

```vir
ffi.cStringLength(pointer: ptr) -> int
```

Calculates length of null-terminated C string in bytes (equivalent to standard `strlen`).

---

<a id="ffi.cStringToString"></a>
## `ffi.cStringToString`

<!--
id: ffi.cStringToString
api: ffi.cStringToString
previous: cstr_to_string
-->

```vir
ffi.cStringToString(pointer: ptr) -> string
```

Copies bytes from a null-terminated C string pointer into a managed Vir `string`.

---

<a id="ffi.stringToCString"></a>
## `ffi.stringToCString`

<!--
id: ffi.stringToCString
api: ffi.stringToCString
previous: string_to_cstr
-->

```vir
ffi.stringToCString(ref text: string) -> ptr
```

Allocates heap memory and copies Vir `string` characters appending a null terminator byte. The caller is responsible for freeing the allocated pointer via `alloc.free`.

## Notes

- Memory ownership: pointers returned by `ffi.stringToCString` must be explicitly deallocated using `alloc.free`.
- Platform support: relies on POSIX dynamic linker interfaces (`dlopen`, `dlsym`, `dlclose`, `dlerror`).

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_ffi_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Dynamic FFI tests: `dlopen`/`dlsym`/`dlclose` lifecycle, C-string bidirectional bridge, typed C argument marshalling, and function call dispatch.
- Semantic validation: `./bin/virc stdlib/vir/ffi/ffi.vri --check --json` passes with zero diagnostics.

