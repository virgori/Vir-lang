---
id: "STLB-PLN-0065"
type: "PLAN"
domain: "STLB"
title: "Annotate all stdlib Namespace method return types and add field-offset regression tests"
status: "COMPLETED"
created: "2026-12-16"
updated: "2026-12-16"
owners: ["stdlib-maintainers"]
components: ["stdlib/vir/mem", "stdlib/vir/core", "stdlib/vir/str", "stdlib/vir/data", "stdlib/vir/net", "stdlib/vir/http", "stdlib/vir/fs", "stdlib/vir/crypto", "stdlib/vir/env"]
related:
  issues:
    - "STLB-ISS-0076"
  plans: []
  reports:
    - "STLB-RPT-0068"
supersedes: null
superseded_by: null
tags: ["stdlib", "namespace", "return-type", "field-offset"]
---

# STLB-PLN-0065 — Annotate all stdlib Namespace method return types and add field-offset regression tests

## 1. Objective

Eliminate silent wrong-offset field lowering on unannotated variables initialized from stdlib `*Namespace` method calls (such as `var b = buffer.new(1024)`) by adding explicit `-> ReturnType` annotations to all value-returning `*Namespace` methods across `stdlib/vir/`, and lock in automated regression coverage in `./run_tests.sh`.

## 2. Source Issues

- `STLB-ISS-0076`

## 3. Scope

### In Scope
- Adding explicit `-> ReturnType` annotations to all audited `stdlib/vir/**/*.vri` `*Namespace` entities (27 files, 133 value-returning methods).
- Registering automated runtime regression test `STD-NS-001` in `tests/stdlib_contract/manifest.tsv` (invoked by `./run_tests.sh 3`).
- Verifying `tests/test_stdlib_modules.sh` (296 modules), `tests/stdlib_contract/manifest.tsv` (12 contracts), `O0-O3`, and external `VirAI` with `buffer.new(...)` restored.

### Non-Goals
- Changing `virc` compiler method return-type inference or untyped field-offset fallback (separate `VIRC` domain scope).
- Changing public method names, parameter lists, or runtime semantics.

## 4. Current Architecture

Stdlib facades expose singleton `*Namespace` entities (`buffer`, `vec`, `slice`, `string`, `fs`, `http`, `net`, `url`, `json`, `csv`, `ini`, `toml`, `xml`, `cors`, `encode`, `crypto`, `path`, `html`, `env`). Several facades (`SliceNamespace.new/empty`, `GpuNamespace`, `PasswordNamespace`) declare explicit `-> ReturnType`, while 27 modules omitted `-> ReturnType` on 133 value-returning methods, causing `virc` to lose concrete struct types on unannotated caller bindings.

## 5. Proposed Architecture

Every value-returning method on every `*Namespace` entity under `stdlib/vir/` declares its exact `-> ReturnType` matching the underlying stdlib implementation function (`Buffer`, `Slice`, `Vec`, `CorsConfig`, `Option`, `Option of (...)`, `Result`, `string`, `int`, `bool`, `[int]`, `Vec of (string)`).

## 6. Design Decisions

- Match each method's return type directly to its delegated implementation function (`base64Decode -> Vec`, `hexDecode -> Result`, `BufferNamespace.new -> Buffer`, `VecNamespace.new/withCap/filled/push -> Vec`, etc.).
- Add a decoy entity (`DecoyCollision`) with `.len` at offset `#32` inside `STD-NS-001` so any regression to untyped global field-name fallback fails deterministically.

## 7. Implementation Plan

- **Phase 1:** Core memory & collections (`buffer.vri`, `vec.vri`, `slice.vri`, `cors.vri`, `env.vri`).
- **Phase 2:** String, path, encode, crypto (`str/{string,legacy,grapheme,normalize,parse}.vri`, `path/path.vri`, `encode/encode.vri`, `crypto/{hash,hmac,rng}.vri`).
- **Phase 3:** Data, FS, HTTP, Net, HTML (`data/{csv,ini,json,toml,xml}.vri`, `fs.vri`, `fs/fs.vri`, `http/{http,http_min}.vri`, `net/{net,url}.vri`, `html/html.vri`).
- **Phase 4:** Register `STD-NS-001` in `tests/stdlib_contract/manifest.tsv` and run verification gates.

## 8. Compatibility

100% source- and ABI-compatible for valid callers. Callers that previously relied on accidental untyped Move suppression on `Buffer` now get accurate Move/borrow diagnostics matching `buffer_new(...)`.

## 9. Migration

No user migration required; existing callers using `var b = buffer.new(1024)` automatically gain correct `Buffer` field offsets.

## 10. Validation Plan

- Block-depth static audit confirming `0` remaining unannotated value-returning `*Namespace` methods in `stdlib/vir/`.
- `./bin/vir-test --manifest tests/stdlib_contract/manifest.tsv --fixtures tests/stdlib_contract --virc ./bin/virc --target macos-arm64` (`12/12 PASS`).
- `VIRC=./bin/virc bash tests/test_stdlib_modules.sh` (`296/296 PASS`).
- `STD-NS-001` across `O0`, `O1`, `O2`, `O3`.
- Live `VirAI --gemma` verification with `buffer.new(...)` restored.

## 11. Risks

- Annotating a method with the wrong return type (e.g., `Result` vs `Vec` on `base64Decode`) breaks compilation of dependent modules; mitigated by sweeping all 296 stdlib modules via `tests/test_stdlib_modules.sh`.

## 12. Rollback Strategy

Revert the single `STLB-ISS-0076` commit cleanly via `git revert`; no binary or schema migration is involved.

## 13. Exit Criteria

- All acceptance criteria in `STLB-ISS-0076` satisfied with direct automated test evidence.
- `./paper registry --check` and `./paper validate` pass cleanly.
- `STLB-RPT-0068` accepted with `READY_FOR_CLOSE`.

## 14. Related Papers

- `STLB-ISS-0076`
- `STLB-RPT-0068`

## 15. Revision History

| Date | Change |
|---|---|
| 2026-12-16 | Plan approved and executed across all 27 stdlib modules (133 methods) plus `STD-NS-001` regression contract. |
