---
id: "STLB-ISS-0076"
type: "ISSUE"
domain: "STLB"
title: "Stdlib Namespace methods omit explicit return type annotations causing silent wrong-offset field lowering"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-12-16"
updated: "2026-12-16"
owners:
  - "stdlib-maintainers"
components:
  - "stdlib/vir/mem"
  - "stdlib/vir/core"
  - "stdlib/vir/str"
  - "stdlib/vir/data"
  - "stdlib/vir/net"
  - "stdlib/vir/http"
  - "stdlib/vir/fs"
  - "stdlib/vir/crypto"
related:
  issues: []
  plans:
    - "STLB-PLN-0065"
  reports:
    - "STLB-RPT-0068"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "namespace"
  - "return-type"
  - "miscompilation"
  - "field-offset"
---

# STLB-ISS-0076 — Stdlib Namespace methods omit explicit return type annotations causing silent wrong-offset field lowering

## 1. Summary

Multiple standard library `*Namespace` entities (26 files, 131 value-returning methods) omit explicit `-> ReturnType` annotations on `method` declarations — most critically constructors and accessors returning `entity` / struct values such as `BufferNamespace.new`, `BufferNamespace.empty`, `BufferNamespace.slice`, `VecNamespace.new`, and `VecNamespace.withCap`. When a caller binds an unannotated local variable to such a method call (for example `var b = buffer.new(1024)`), `virc` does not record the concrete entity type (`Buffer`) on the binding and falls back to untyped global field-name lookup during MIR/codegen lowering, reading the wrong struct field offset (`#32` instead of `#8` for `b.len`) and silently returning out-of-bounds heap garbage at runtime.

## 2. Context

Rebuilding the external `VirAI` native LLM runtime with `virc 2026.2.79` (`HEAD 6904dba1`) reproduced a runtime regression where `VirAI --gemma` tokenized `"Hi\n"` into `[Prefill: 2002 tokens]` instead of `[Prefill: 14 tokens]` at both `-O0` and `-O3` (and both `-j 1` and `-j 4`). Tracing the generated ARM64 assembly (`virc -S`) isolated the cause to `var sysPromptBuf = buffer.new(1024)` and `var normBuf = buffer.new(...)` loading `.len` from offset `#32` instead of `Buffer.len` at offset `#8`.

## 3. Expected Behavior

1. Calling `var b = buffer.new(1024)` (or any other stdlib `*Namespace` method returning a struct/entity or primitive value) without an explicit variable type annotation must preserve the exact return type (`Buffer`, `Vec`, `Slice`, `Result`, `Option`, `Url`, `JsonValue`, `string`, `int`, `bool`, etc.).
2. Accessing `b.len` on `var b = buffer.new(1024)` must load `Buffer.len` at offset `#8` (`0`), and `b.cap` at offset `#16` (`1024`), matching `var b = buffer_new(1024)`.
3. All value-returning methods on stdlib `*Namespace` entities must declare explicit `-> ReturnType` annotations consistent with the underlying stdlib functions they delegate to (matching `SliceNamespace` in `stdlib/vir/mem/slice.vri`).

## 4. Actual Behavior

1. `var b1 = buffer_new(1024)` (where `func buffer_new(cap: int) -> Buffer:` has an explicit return type) lowers `b1.len` to `add x25, x24, #8` and succeeds (`b1.len == 0`, `b1.cap == 1024`).
2. `var b2 = buffer.new(1024)` (where `BufferNamespace.new(cap: int):` omits `-> Buffer`) lowers `b2.len` to `add x25, x21, #32` — reading 8 bytes past the 24-byte `Buffer` struct (`data: ptr` at `#0`, `len: int` at `#8`, `cap: int` at `#16`) and returning uninitialized heap garbage.
3. Explicitly annotating `var b2: Buffer = buffer.new(1024)` or calling `buffer_new(1024)` directly avoids the bug and exits `0`.

## 5. Reproduction

Minimal standalone reproduction on `virc 2026.2.79` (`6904dba1`):

```vir
module test.buf2
include buffer
import sys_exit from syscall

func main:
    var b1 = buffer_new(1024)
    if b1.len != 0 do sys_exit(11) end
    if b1.cap != 1024 do sys_exit(12) end
    var b2 = buffer.new(1024)
    if b2.len != 0 do sys_exit(21) end
    if b2.cap != 1024 do sys_exit(22) end
    sys_exit(0)
end.
```

Command:

```sh
./bin/virc /tmp/test_buf2.vri -o /tmp/test_buf2 -O0 -j 1 && /tmp/test_buf2; echo "exit=$?"
```

Observed result: `exit=21` (`b1` passes; `b2.len != 0` fails).

## 6. Evidence

- `CONFIRMED` ARM64 assembly from `./bin/virc /tmp/test_buf2.vri -o /tmp/test_buf2.s -O0 -S -q`:
  - `b1 = buffer_new(1024)` (`LBB_269_3`): `add x25, x24, #8` (`ldr x26, [x25]`) for `b1.len`, `add x25, x24, #16` for `b1.cap`.
  - `b2 = buffer.new(1024)` (`LBB_269_13`): `add x25, x21, #32` (`ldr x26, [x25]`) for `b2.len`, `add x25, x21, #16` for `b2.cap`.
- `CONFIRMED` Adding explicit `var b2: Buffer = buffer.new(1024)` in `/tmp/test_buf3.vri` exits `0`.
- `CONFIRMED` Replacing `buffer.new(...)` with `buffer_new(...)` at 3 sites in `VirAI/src/main.vri` immediately restored `[Prefill: 20 tokens]` and exact Gemma-2 2B-it output (`Hello! 👋`).
- `CONFIRMED` Repository-wide scan of `stdlib/vir/**/*.vri` found **26 files / 131 value-returning `*Namespace` methods** omitting `-> ReturnType`:
  - `stdlib/vir/mem/buffer.vri` (`BufferNamespace`: 8 methods — `new`, `empty`, `isEmpty`, `get`, `u32`, `slice`, `len`, `cap`)
  - `stdlib/vir/core/vec.vri` (`VecNamespace`: 3 methods — `new`, `withCap`, `push`)
  - `stdlib/vir/mem/slice.vri` (`SliceNamespace`: 1 method — `find`)
  - `stdlib/vir/cors/cors.vri` (`CorsNamespace`: 2 methods — `defaults`, `create`)
  - `stdlib/vir/crypto/hash.vri` (`HashNamespace`: 2 methods), `hmac.vri` (`HmacNamespace`: 2 methods), `rng.vri` (`RngNamespace`: 2 methods)
  - `stdlib/vir/data/csv.vri` (2), `ini.vri` (2), `json.vri` (3), `toml.vri` (2), `xml.vri` (2)
  - `stdlib/vir/encode/encode.vri` (`EncodeNamespace`: 2 methods)
  - `stdlib/vir/fs.vri` (`FsNamespace`: 8 methods), `stdlib/vir/fs/fs.vri` (`FsNamespace`: 8 methods)
  - `stdlib/vir/html/html.vri` (`HtmlNamespace`: 3 methods)
  - `stdlib/vir/http/http.vri` (`HttpNamespace`: 5 methods), `http_min.vri` (`HttpNamespace`: 2 methods)
  - `stdlib/vir/net/net.vri` (`NetNamespace`: 7 methods), `url.vri` (`UrlNamespace`: 5 methods)
  - `stdlib/vir/path/path.vri` (`PathNamespace`: 4 methods)
  - `stdlib/vir/str/string.vri` (`StringNamespace`: 24 methods), `legacy.vri` (`LegacyStringNamespace`: 25 methods), `normalize.vri` (`NormalizeNamespace`: 4 methods), `parse.vri` (`ParseNamespace`: 2 methods), `grapheme.vri` (`GraphemeNamespace`: 1 method)

## 7. Scope

### Affected

- All stdlib `*Namespace` entities under `stdlib/vir/` whose value-returning methods omit explicit `-> ReturnType` annotations (26 files, 131 methods listed in §6).

### Not affected / Unknown

- `*Namespace` entities that already annotate all value-returning methods (e.g., `SliceNamespace.new/empty`, `GpuNamespace`, `PasswordNamespace`, `MultipartNamespace`, `OptionNamespace`).
- Compiler-side return-type inference for unannotated `method` declarations and removal/hardening of untyped global field-name fallback in `virc` is out of scope for this `STLB` issue and should be tracked in a separate `VIRC-ISS` if pursued.

## 8. Impact

**High (S1 — silent memory/field-offset miscompilation):** Any user program calling idiomatic stdlib namespace constructors like `var b = buffer.new(1024)` or `var v = vec.withCap(2048)` without redundant type annotations can silently read or write the wrong struct field offset whenever another entity in the translation unit defines a field with the same name (such as `.len`, `.data`, `.cap`) at a different offset. No compile-time error or warning is emitted.

## 9. Preliminary Analysis

- `CONFIRMED`: `BufferNamespace.new`, `BufferNamespace.empty`, `BufferNamespace.slice`, `VecNamespace.new`, `VecNamespace.withCap`, and 126 other value-returning `*Namespace` methods in `stdlib/vir/` omit `-> ReturnType`.
- `CONFIRMED`: Because `BufferNamespace.new` has no `-> Buffer` return type annotation, `virc` fails to associate `var b = buffer.new(...)` with `Buffer` and lowers `b.len` using an untyped global field lookup that resolves to offset `#32` instead of `#8`.
- `OBSERVED`: In older stdlib snapshots, `Buffer.len` happened to win the untyped `.len` lookup at offset `#8`; adding other entities with `.len` at offset `#32` exposed the latent bug.
- `NOT_VERIFIED`: Whether every one of the 131 unannotated `*Namespace` methods can add its exact `-> ReturnType` without triggering any existing compiler generic/monomorphization limitations (e.g., `Result`, `Option`, `Vec of (T)`, or untyped `s` parameters in `csv`/`ini`/`toml`/`xml`). Each module must be verified by compilation and stdlib tests during implementation.

## 10. Acceptance Criteria

- [x] Every value-returning method in `BufferNamespace` (`stdlib/vir/mem/buffer.vri`) and `VecNamespace` (`stdlib/vir/core/vec.vri`) declares its explicit `-> ReturnType` annotation (specifically `-> Buffer`, `-> Slice`, `-> Vec`, `-> bool`, `-> int`).
- [x] All remaining value-returning `*Namespace` methods across the audited `stdlib/vir/` modules (all 26 files listed in §6) declare explicit `-> ReturnType` annotations, or any method blocked by a verified compiler limitation is explicitly documented and linked to a follow-up `VIRC-ISS`.
- [x] Automated regression test(s) registered in `./run_tests.sh` verify that unannotated bindings `var b = buffer.new(1024)`, `var b2 = buffer.empty()`, `var s = buffer.slice(b)`, `var v = vec.new()`, and `var v2 = vec.withCap(16)` preserve exact struct field offsets (`len == 0`, `cap == expected`, `data != null`) in the presence of other entities declaring `.len` at different offsets.
- [x] A static audit check (or test) confirms zero unannotated value-returning `*Namespace` methods remain in `stdlib/vir/` (excluding any explicitly documented exceptions).
- [x] Relevant stdlib test groups via `./run_tests.sh` pass with zero regressions.

## 11. Related Papers

### Issues

- None yet.

### Plans

- None yet.

### Reports

- None yet.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Initial issue created from VirAI rebuild investigation (`virc 2026.2.79`), triaged to `OPEN` with confirmed ARM64 assembly evidence and 26-file stdlib audit. |
| 2026-12-16 | Resolved and closed via `STLB-PLN-0065` and `STLB-RPT-0068`: annotated 27 stdlib files (133 `*Namespace` methods), registered `STD-NS-001` in `tests/stdlib_contract/manifest.tsv` (`12/12 PASS`, `296/296` stdlib modules PASS, `VirAI` verified with `buffer.new`). |
| 2026-12-16 | Linked STLB-PLN-0065 |
| 2026-12-16 | Linked STLB-RPT-0068 |
| 2026-12-16 | Linked STLB-RPT-0069 |
