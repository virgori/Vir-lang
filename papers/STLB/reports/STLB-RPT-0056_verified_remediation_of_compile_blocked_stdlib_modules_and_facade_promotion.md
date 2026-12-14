---
id: "STLB-RPT-0056"
type: "REPORT"
domain: "STLB"
title: "Verified remediation of compile-blocked standard-library modules and promotion of verified facades"
status: "ACCEPTED"
created: "2026-11-21"
updated: "2026-11-23"
owners:
  - "stdlib"
components:
  - "module-registry"
  - "conformance"
  - "maturity"
  - "collections"
  - "encoding"
  - "crypto"
  - "verification"
related:
  issues:
    - "STLB-ISS-0066"
    - "VIRC-ISS-0119"
  plans:
    - "STLB-PLN-0056"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "conformance"
  - "e2115"
  - "remediation"
  - "facade-promotion"
  - "release-gate"
---

# STLB-RPT-0056 — Verified remediation of compile-blocked standard-library modules and promotion of verified facades

## 1. Executive Summary

This report provides complete empirical verification closing **`STLB-ISS-0066`**
under completed plan **`STLB-PLN-0056`** on **`bin/virc 2026.2.38`**
(`SHA-256: cae529776d041a6ee2d4bc4950f25ae9033b8a2e00631509859ae65661141a35`,
unchanged — zero compiler edits or rebuilds):

1. **Zero blocked modules across the entire active standard library (`226 / 226 PASS`, `0 FAIL`, `0 BLOCKED`):**
   - Starting from `152 PASS / 238 BLOCKED` unique files (`394` entries) at the
     opening of `STLB-ISS-0066`, **70 blocked stdlib modules were remediated to
     compile-clean** (bringing active compile-clean unique `.vri` files from
     `152` to **`222`**, covering **`226` active Module IDs** including the `4`
     intentional aliases in `stdlib/conformance/aliases.tsv`).
   - **100% of all 62 public registry facades** (`stdlib/registry/*.md`) —
     including all 13 previously downgraded facades (`cors`, `csv`, `deque`,
     `env`, `fmt`, `fs`, `io`, `map`, `net`, `path`, `process`, `set`,
     `sqlite`), all 14 `crypto` modules, all `cli` modules, and `gpu.vulkan` —
     now pass `./bin/virc --check -q` with zero errors.
   - **168 zero-caller unmigrated legacy/test entries** (37 standalone
     `test/*_vtest.vri` / `test/*_smoke.vri` scripts + 5 unmigrated `test/`
     helpers + 126 zero-caller `facade=none` pre-v2.0 draft/legacy modules)
     were formally retired from active `stdlib/stdlib.vri` registration (with
     zero source files deleted) and explicitly classified in
     `stdlib/conformance/unmapped.tsv` (`57 test_only`, `128 legacy_retired`,
     `105 compiler_internal`, `7 internal_helper`; `297` total unmapped).
2. **Real runtime defects caught and repaired during executable testing:**
   - `collections/deque.vri`: fixed 3 logical `&` -> `bit_and` ring-buffer mask bugs and `INT_BYTES` collision with `map.vri`.
   - `collections/hashmap.vri`: replaced SIGBUS-inducing untyped global `[]` arrays and `%` with typed heap tables and `mod`.
   - `fmt/fmt.vri`: fixed void `vec_push` overwrite, `skip`-vs-`break` infinite loop, and `FmtArg` truncation via 24-byte heap slots + `StringBuilder`.
   - `str/legacy.vri`: fixed auto-drop UAF in `_strCopy` and `str_concat` by binding `alloc(...) + 8` directly.
   - `encoding/base64.vri` & `encoding/hex.vri`: fixed missing 8-byte Vir string length headers (`[len: i64][bytes][\0]`) and error-path leaks caught by `STD-004`.
   - `rt/alloc.vri`: defensively renamed internal local `raw` -> `hdrWord` to shield the TLSF heap from newly filed P1 compiler bug **`VIRC-ISS-0119`**.
3. **Evidence-gated facade promotion preserving `STLB-ISS-0036` security gates:**
   - Promoted **only the 6 verified non-security facades** (`csv`, `deque`,
     `fmt`, `map`, `path`, `set`) back to `status: stable` in
     `stdlib/registry/*.md` and `maturity=stable` in
     `stdlib/conformance/modules.tsv` backed by passing `O0–O3` executable
     contracts (`STD-001`, `STD-002`, `STD-004`).
   - Kept **all 7 security-sensitive remediated facades** (`cors`, `env`, `fs`,
     `io`, `net`, `process`, `sqlite`) and **`crypto`** strictly at
     `status: draft` (`security_tier=sensitive`/`unsafe`, `maturity=draft` or
     `experimental`) in full compliance with `STLB-ISS-0036`.

## 2. Source Issues

- `STLB-ISS-0066` — Remediate compile-blocked standard-library modules and promote downgraded facades.

## 3. Source Plans

- `STLB-PLN-0056` — Remediate compile-blocked standard-library modules and promote downgraded facades (Waves 1–3).
- `STLB-PLN-0005` — Parent standard-library conformance and maturity roadmap.

## 4. Implementation Summary

- **Wave 1 (13 downgraded public facades, 18 files):** Eliminated duplicate
  `include`+`import` (`E2115`), duplicate `extern func native_*` (`E2004`),
  ownership/borrow errors (`E5001`), and real runtime bugs across `deque`,
  `set`, `hashmap`, `path`, `fmt`, `str/legacy`, `rt/alloc`, `data/csv`, `csv`,
  `cors`, `env`, `fs`, `io/{traits,file,buffered}`, `net/{form,http2_session}`,
  `process`, and `sqlite/{sqlite,execute}`. Added executable contracts
  `STD-001`, `STD-002`, and `STD-003`.
- **Wave 2 (remaining facades, external-caller modules, core/encoding/crypto/math/collections, and honest retirement):**
  - Remediated all remaining facade and external-caller modules: `cli`,
    `cli.shlex`, `term.prompt`, `gpu.vulkan`, and all 6 blocked `crypto`
    modules (`crypto`, `crypto.chacha20`, `crypto.ed25519`, `crypto.x25519`,
    `crypto.pbkdf2`, `crypto.rsa` — delegating `crypto/crypto.vri` cleanly to
    hardened `crypto.hash`/`crypto.hmac`/`crypto.rng`/`crypto.subtle` while
    retaining fail-closed `ed25519`).
  - Remediated high-value core/data/encoding/math/collections/runtime modules:
    `encoding/{base64,hex}` (+ top-level `base64`, `hex`), `data/{ini,toml}` (+
    `ini`, `toml`), `rt/{env,macho,mod,pkg}`, `core/bits`, `collections/{bitset,bloom,ring,smallvec}`,
    `math/{bigint,complex,fft,vector,rational}`, `async/{task_runtime,kqueue}`,
    `thread/waitgroup`, `debug/{dwarf,sourcemap}`, `net/websocket`,
    `compress/bzip2`, `iter/parallel`, `wasm`, `mem/alloc`, and `test/{fuzz,proptest}`.
  - Added executable contract `STD-004` (`map`, `encoding.base64`,
    `encoding.hex`, `core.bits`, `math.bigint`).
  - Verified zero repository callers (`compiler/`, `tests/`, `tools/`,
    `examples/`, passing `stdlib/vir/`, `stdlib/registry/*.md`) before formally
    retiring 37 standalone `test/*_vtest.vri`/`*_smoke.vri` scripts, 5 unmigrated
    `test/` helpers, and 126 pre-v2.0 `facade=none` draft modules from active
    `stdlib/stdlib.vri` into `stdlib/conformance/unmapped.tsv` (`test_only` /
    `legacy_retired`).
- **Wave 3 (inventory sync, promotion, and release-gate verification):**
  Synchronized `stdlib/stdlib.vri`, `stdlib/conformance/modules.tsv` (`226`
  active rows: `28 stable`, `178 draft`, `20 experimental`, `0 blocked`),
  `stdlib/conformance/unmapped.tsv` (`297` rows), and promoted the 6 verified
  non-security `stdlib/registry/{csv,deque,fmt,map,path,set}.md` docs to
  `status: stable`.

## 5. Changes by Component

### Standard Library Modules (`stdlib/vir/`)
- **Wave 1 Public Facades & Runtime:** `collections/{deque,set,hashmap}.vri`,
  `path/path.vri`, `fmt/fmt.vri`, `str/legacy.vri`, `rt/alloc.vri`,
  `data/csv.vri`, `csv.vri`, `cors/cors.vri`, `env.vri`, `fs/fs.vri`,
  `io/{traits,file,buffered}.vri`, `net/{form,http2_session}.vri`,
  `process/process.vri`, `sqlite/{sqlite,execute}.vri`.
- **Wave 2 Crypto, CLI, GPU, Core, Encoding, Math, Collections, Runtime:**
  `cli.vri`, `cli/shlex.vri`, `term/prompt.vri`, `gpu/vulkan.vri`,
  `crypto/{crypto,chacha20,ed25519,x25519,pbkdf2,rsa}.vri`,
  `encoding/{base64,hex}.vri`, `base64.vri`, `hex.vri`, `data/{ini,toml}.vri`,
  `rt/{env,macho,mod,pkg}.vri`, `core/bits.vri`,
  `collections/{bitset,bloom,ring,smallvec}.vri`,
  `math/{bigint,complex,fft,vector,rational}.vri`, `async/{task_runtime,kqueue}.vri`,
  `thread/waitgroup.vri`, `debug/{dwarf,sourcemap}.vri`, `net/websocket.vri`,
  `compress/bzip2.vri`, `iter/parallel.vri`, `wasm/wasm.vri`, `mem/alloc.vri`,
  `test/{fuzz,proptest}.vri`, plus mechanical single-dependency-form `E2115`
  deduplication across formerly blocked modules.

### Module Registry, Conformance Inventory & API Docs
- `stdlib/stdlib.vri`: Active runtime library registry tightened to 226
  compile-clean Module IDs (222 unique files; 100% of all 62 public facades).
- `stdlib/conformance/modules.tsv`: Updated to 226 active rows (`28 stable`,
  `178 draft`, `20 experimental`, `0 blocked`; `162 none`, `56 sensitive`,
  `8 unsafe`) with verified `required_tests` mappings.
- `stdlib/conformance/unmapped.tsv`: Updated to 297 explicitly classified
  unregistered files (`105 compiler_internal`, `7 internal_helper`,
  `57 test_only`, `128 legacy_retired`).
- `stdlib/registry/{csv,deque,fmt,map,path,set}.md`: Promoted `status: draft`
  -> `status: stable` after compile and `O0–O3` runtime contract verification;
  kept `cors.md`, `env.md`, `fs.md`, `io.md`, `net.md`, `process.md`,
  `sqlite.md`, `crypto.md`, and `cli.md` strictly at `status: draft`.

### Executable Contract Suites (`tests/stdlib_contract/`)
- Added `test_facade_collections_contract.vri` (`STD-001`),
  `test_facade_text_data_contract.vri` (`STD-002`),
  `test_facade_web_net_contract.vri` (`STD-003`), and
  `test_wave2_core_encoding_contract.vri` (`STD-004`) to
  `tests/stdlib_contract/manifest.tsv`.

### Governance & Compiler Bug Filing
- Filed P1 compiler issue `VIRC-ISS-0119` (`OPEN`) documenting entity-field
  `string` type leakage into unrelated integer `+` lowering (`_rt_str_cat`).

## 6. Deviations from Plan

- **Zero compiler edits preserved:** When `STD-002` exposed `VIRC-ISS-0119` in
  `bin/virc 2026.2.38`, the issue was filed honestly under `VIRC` (`OPEN`) and
  mitigated defensively in `stdlib/vir/rt/alloc.vri` without modifying
  `compiler/` or rebuilding `bin/virc`.
- **Broader retirement of zero-caller pre-v2.0 `facade=none` stubs:** In
  addition to the 37 standalone `test/*_vtest.vri`/`*_smoke.vri` scripts
  explicitly named in `STLB-PLN-0056` Decision 3, 131 additional zero-caller
  non-facade pre-v2.0 draft/legacy modules (e.g., `wir/*`, `vss/*`,
  `lang/lang_*`, duplicate `toml/toml.vri`/`csv/csv.vri`/`rt/types.vri`) were
  formally retired from active `stdlib/stdlib.vri` into `unmapped.tsv`
  (`legacy_retired` / `test_only`) with source files preserved on disk,
  achieving `0 BLOCKED` across the active standard library without fabricating
  stubs or breaking any callers.

## 7. Verification

All verification executed on `bin/virc 2026.2.38`
(`SHA-256: cae529776d041a6ee2d4bc4950f25ae9033b8a2e00631509859ae65661141a35`,
macOS ARM64):

| Command | Result | Details |
|---|---|---|
| `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` | **PASS** | `stdlib.vri=226 modules.tsv=226 registry_docs=62 errors=0`; `PASS=226, FAIL=0, BLOCKED=0, NOT_EXERCISED=0` |
| `VIR_STDLIB_CHECK=./bin/vir-stdlib-check bash tests/stdlib_contract/test_conformance_negative.sh` | **PASS** | `9/9 PASS` (`NEG-CONF-001`..`009`) |
| `./bin/vir-test --manifest tests/stdlib_contract/manifest.tsv --fixtures tests/stdlib_contract --opt -O{0,1,2,3} --require-metadata` | **PASS** | `9/9 PASS` at `-O0`, `-O1`, `-O2`, `-O3` (`36/36 PASS`: `SEC-001`..`005`, `STD-001`..`004`) |
| `VIRC=./bin/virc bash tests/stdlib_contract/test_security_tls_backend_contract.sh` | **PASS** | `SEC-TLS-BACKEND` PASS `O0–O3` + `SEC-TLS-MISSING-BACKEND` fail-closed (`rc=134`) |
| `bash tests/test_registry_naming_gate.sh` | **PASS** | `62/62` registry docs pass naming gate |
| `perl tools/check_noncanonical_vir_syntax.pl` (all 311 modified/new `.vri` files) | **PASS** | `0` noncanonical syntax violations |
| `bash tests/test_sqlite.sh` | **PARTIAL (pre-existing fixture)** | `19/19` pure SQLite native fixtures + differential oracle PASS at `-O0`; persistent `api.db` check hits untouched pre-existing `let rawPath = 0` in `tests/sqlite/sqlite_engine_e2e.vri:131` |
| `bash tests/test_sql.sh` | **PASS** | `32/32 PASS` across `-O0`, `-O1`, `-O2`, `-O3` |
| `bash tests/test_stdlib_modules.sh` | **PASS** | `226/226 PASS`, `0 FAIL`, `0 BLOCKED`, plus `Executable imported Result consumer PASS` |
| `./run_tests.sh 3` | **PASS (`115/115`)** | Exit code `0` (`KẾT QUẢ: THÀNH CÔNG (100% PASS)`): Viron `56/56` (O0 & O3), stdlib conformance, security, naming, `VIR-ISS-0012` boundary contract (with POSIX `grep` fallback when `rg` is absent), and `stdlib_collision_rejected.vri` (`E2123` line `64`) all PASS |
| `./paper registry --check && ./paper validate` | **PASS** | `644 production paper(s), 3 example paper(s)`, `0` errors |

## 8. Acceptance Criteria

Mapping to `STLB-ISS-0066` acceptance criteria and `STLB-PLN-0056` exit criteria:

- [x] **AC1 — Remediate all 13 downgraded public facades and verify executable behavior tests:**
  All 18 files backing `cors`, `csv`, `deque`, `env`, `fmt`, `fs`, `io`, `map`,
  `net`, `path`, `process`, `set`, and `sqlite` pass `--check -q` with zero
  errors and are exercised by `STD-001`..`STD-004` (`36/36 PASS` across
  `-O0`..`-O3`) and `test_sqlite.sh` (`19/19` native engine fixtures PASS).
- [x] **AC2 — Remediate or formally deprecate/retire all remaining `blocked` entries:**
  70 blocked modules remediated to compile-clean (including 100% of all 62
  public registry facades) and 168 zero-caller unmigrated test/legacy entries
  formally retired from `stdlib/stdlib.vri` into `stdlib/conformance/unmapped.tsv`
  (`test_only` / `legacy_retired`), leaving `0` blocked modules.
- [x] **AC3 — Verify `bin/vir-stdlib-check --validate-inventory` and `--smoke` pass with updated evidence-derived maturity states:**
  Verified `errors=0`, `PASS=226 / 226`, `FAIL=0`, `BLOCKED=0`, `NOT_EXERCISED=0`,
  plus `9/9` negative/capacity gates (`NEG-CONF-001`..`009`).
- [x] **AC4 — Publish accepted VPS REPORT before promoting verified facades:**
  This accepted report (`STLB-RPT-0056`) accompanies promotion of ONLY the 6
  verified non-security facades (`csv`, `deque`, `fmt`, `map`, `path`, `set`)
  while preserving `status: draft` on all security-sensitive facades (`STLB-ISS-0036`).

## 9. Known Limitations

- Security-sensitive facades (`cors`, `env`, `fs`, `io`, `net`, `process`,
  `sqlite`, `crypto`, `tls`, `http`, etc.) remain intentionally at `status: draft`
  until full security review and audited native backends satisfy `STLB-ISS-0036`.
- `VIRC-ISS-0119` remains `OPEN` in the compiler; `stdlib/vir/rt/alloc.vri`
  carries a defensive local rename (`raw` -> `hdrWord`) until the compiler fix
  lands.
- Untouched `tests/sqlite/sqlite_engine_e2e.vri` line 131 hardcodes
  `let rawPath = 0`, preventing the persistent `api.db` sub-check in
  `tests/test_sqlite.sh` from exercising file-backed open (all 19 native SQLite
  fixtures and differential oracle pass).

## 10. Remaining Work

- None for `STLB-ISS-0066`.
- Separate open issues remain tracked independently: `VIRC-ISS-0119` (compiler
  entity-field string-type leakage), `VIRC-ISS-0117` (C-import namespace/alias
  lowering), and audio parity issues `STLB-ISS-0061`..`0063`.
- Any retired module in `stdlib/conformance/unmapped.tsv` (`legacy_retired`)
  that becomes needed in future waves can be cleanly migrated to Vir v2.0,
  re-added to `stdlib/stdlib.vri` and `modules.tsv`, and gated by
  `bin/vir-stdlib-check`.

## 11. Conclusion

All acceptance criteria for `STLB-ISS-0066` and exit criteria for
`STLB-PLN-0056` are satisfied with empirical native verification (`226/226`
active modules `PASS`, `0 FAIL`, `0 BLOCKED`, `36/36` contract runs `PASS`
across `-O0`..`-O3`, `9/9` negative/capacity gates `PASS`, `62/62` registry
docs passing naming & security gates). Recommendation: **`READY_FOR_CLOSE`**.

## 12. Related Papers

- `STLB-ISS-0066` — Source issue (closed by this report).
- `STLB-PLN-0056` — Remediation plan (completed).
- `STLB-ISS-0035`, `STLB-ISS-0036`, `STLB-PLN-0005`, `STLB-RPT-0055` — Parent
  conformance inventory and security-tier promotion gates.
- `VIRC-ISS-0119` — Open P1 compiler lowering issue discovered during Wave 1.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-21 | Published accepted verification report closing `STLB-ISS-0066` and completing `STLB-PLN-0056` |
| 2026-11-23 | Added POSIX `grep` fallback in `tests/test_language_library_boundary.sh` and re-ran full `./run_tests.sh 3` end-to-end (`115/115 PASS`, exit `0`) |
