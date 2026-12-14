---
id: "STLB-PLN-0056"
type: "PLAN"
domain: "STLB"
title: "Remediate compile-blocked standard-library modules and promote downgraded facades"
status: "COMPLETED"
created: "2026-11-21"
updated: "2026-11-21"
owners:
  - "stdlib"
components:
  - "module-registry"
  - "conformance"
  - "maturity"
related:
  issues:
    - "STLB-ISS-0066"
    - "VIRC-ISS-0119"
  plans: []
  reports:
    - "STLB-RPT-0056"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "conformance"
  - "e2115"
  - "remediation"
---

# STLB-PLN-0056 — Remediate compile-blocked standard-library modules and promote downgraded facades

## 1. Objective

Systematically unblock the 238 empirically compile-blocked standard-library
modules tracked in `STLB-ISS-0066` (without touching `compiler/` or rebuilding
`bin/virc 2026.2.38`), verify executable contracts for the 13 downgraded public
facades, and update `stdlib/conformance/modules.tsv` and `stdlib/registry/*.md`
strictly from empirical `--check` and runtime evidence enforced by
`bin/vir-stdlib-check`.

## 2. Source Issues

- `STLB-ISS-0066` — Remediate compile-blocked standard-library modules and
  promote downgraded facades.

## 3. Scope

### In Scope
- Wave 1: All 13 downgraded public facades (`cors`, `csv`, `deque`, `env`,
  `fmt`, `fs`, `io`, `map`, `net`, `path`, `process`, `set`, `sqlite`) plus
  executable contract regressions (`tests/stdlib_contract/`).
- Wave 2: Systematic `[E2115]` single-dependency-form cleanup (eliminating
  redundant same-file `include M` + `import ... from M` pairs) and targeted
  syntax/semantic remediation across remaining `stdlib/vir/**/*.vri` modules.
- Wave 3: Explicit deprecation or retirement of unrecoverable legacy/obsolete
  test modules (e.g., `test/*_vtest.vri` referencing retired `compiler.ir_optimizer`).
- Re-running `bin/vir-stdlib-check --validate-inventory --smoke` and promoting
  only verified non-security facades back to `stable` (never promoting
  `sensitive` or `unsafe` surfaces).

### Out of Scope
- Compiler changes under `compiler/` or rebuilding `bin/virc 2026.2.38`.
- Audio parity issues `STLB-ISS-0061`, `STLB-ISS-0062`, `STLB-ISS-0063`.
- Promoting `sensitive`/`unsafe` security modules to `stable`.

## 4. Current Architecture

`stdlib/conformance/modules.tsv` records 394 active Module IDs (`156 PASS`,
`238 BLOCKED`). Empirical analysis on `bin/virc 2026.2.38` shows:
- **201 / 238** blocked files fail with `[E2115]` (200 have direct same-file
  `include M` + `import ... from M` overlaps left by pre-`E2115` migrations).
- **37 / 238** have non-`E2115` issues: 12 obsolete `test/*_vtest.vri` files
  referencing removed `compiler.ir_optimizer` / `ir_optimizer`, and 25 source
  modules with targeted syntax (`%` -> `mod`, keyword field `lock`, duplicate
  `case`), missing imports (`sys_platform`, `vec_new`), duplicate symbols, or
  move-semantics (`E5001`) bugs.

## 5. Proposed Architecture

No architectural changes to module resolution or `bin/vir-stdlib-check`. Every
module must use single-form dependencies (`import ... from M` or `include M`,
never both for the same module `M`), pass `./bin/virc <file> --check -q` with
0 errors, and satisfy `perl tools/check_noncanonical_vir_syntax.pl`.

## 6. Design Decisions

### Decision 1 — Wave-based remediation prioritizing the 13 public facades
Fix and runtime-verify all 13 public facades first so user-facing contracts
recover immediately before sweeping internal/deferred modules.

### Decision 2 — Strict preservation of security-tier gates
Even after compile-unblocking security-sensitive facades (`cors`, `env`, `fs`,
`io`, `net`, `process`, `sqlite`), keep them at `status: draft` with
`security_tier=sensitive` (`STLB-ISS-0036`); only pure non-security facades
with passing runtime contracts (`csv`, `deque`, `fmt`, `map`, `path`, `set`)
become eligible for `stable` promotion.

### Decision 3 — Honest retirement of dead `ir_optimizer` vtest entries
Legacy `test/*_vtest.vri` entries in `stdlib/stdlib.vri` that reference the
deleted `compiler.ir_optimizer` module will be formally retired/removed from
the active runtime registry (moving to `unmapped.tsv` as `test_only`) rather
than fabricated or stubbed.

## 7. Implementation Plan

- **Wave 1 (13 public facades):** Remediate all 17 blocked files backing
  `cors`, `csv`, `deque`, `env`, `fmt`, `fs`, `io`, `map`, `net`, `path`,
  `process`, `set`, `sqlite`; add executable contract tests in
  `tests/stdlib_contract/manifest.tsv` covering `deque`, `set`, `hashmap`,
  `path`, `fmt`, `csv`, `cors`, `env`, `process`, `io`, `fs`, `http2`, `sqlite`.
- **Wave 2 (Bulk `E2115` + remaining source modules):** Clean same-file
  `include`+`import` duplicates across the remaining ~185 `E2115` modules,
  resolve exposed secondary semantic/syntax issues, and remediate the remaining
  non-`E2115` source modules (`core/bits`, `base64`, `hex`, `encoding/*`,
  `cli`, `async/task_runtime`, `crypto/*`, `thread/*`, `wasm`, `rt/*`, `gpu/vulkan`,
  `gui/*`, `hw/*`).
- **Wave 3 (Inventory sync & verification):** Re-measure all active Module IDs
  with `bin/vir-stdlib-check --validate-inventory --smoke`, update
  `stdlib/conformance/modules.tsv` and eligible `stdlib/registry/*.md` docs,
  run `./run_tests.sh 3`, `vir-test` O0–O3, and publish an accepted REPORT.

## 8. Compatibility

- Preserve exported public symbols and behavior; do not remove existing public
  APIs during `E2115`/compile fixes.
- Existing tests (`run_tests.sh 3`, `tests/test_sqlite.sh`, `tests/test_sql.sh`,
  `tests/stdlib_contract/`) must remain 100% passing.

## 9. Migration

1. Remediate Wave 1 facades and verify runtime tests across `-O0`..`-O3`.
2. Remediate Wave 2 modules in clusters and re-check with `bin/virc --check`.
3. Update `stdlib/conformance/modules.tsv`, `unmapped.tsv`, and eligible
   `stdlib/registry/*.md` docs; verify with `bin/vir-stdlib-check`.

## 10. Validation Plan

- `perl tools/check_noncanonical_vir_syntax.pl` on all touched files.
- `./bin/vir-stdlib-check --validate-inventory --smoke --virc ./bin/virc` -> 0 FAIL, dramatic drop in BLOCKED (targeting 0 BLOCKED across active registry!).
- `bin/vir-test` on `tests/stdlib_contract/manifest.tsv` across `-O0`..`-O3`.
- `bash tests/test_registry_naming_gate.sh`, `tests/stdlib_contract/test_conformance_negative.sh`, `tests/test_sqlite.sh`, `./run_tests.sh 3`.
- `./paper registry --check && ./paper validate`.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Removing `include M` hides a symbol not listed in `import ... from M` | High | Medium | Run `--check -q` on every edited file and add missing symbols explicitly |
| Transitive `E2115` across sibling modules | Medium | Medium | Standardize shared dependencies to `import ... from M` consistently |
| Unintended regression in existing consumers (e.g. `sqlite`, `net`, `map`) | Medium | High | Run existing consumer suites (`test_sqlite.sh`, Group 3, `spec_gap_contract`) |

## 12. Rollback Strategy

Each wave is localized to `stdlib/vir/` and `stdlib/conformance/`; any file
that introduces regressions can be reverted individually and kept honestly
marked `maturity=blocked` in `modules.tsv`.

## 13. Exit Criteria

- [x] All 13 downgraded public facades pass `--check -q` cleanly and have
  passing executable contract tests.
- [x] All remaining `blocked` modules in `stdlib/conformance/modules.tsv` are
  either remediated to compile-clean or formally retired/deprecated with zero
  undocumented failures.
- [x] `bin/vir-stdlib-check --validate-inventory --smoke` passes with updated
  evidence-derived maturity states.
- [x] `perl tools/check_noncanonical_vir_syntax.pl`, `tests/stdlib_contract/`,
  `tests/test_registry_naming_gate.sh`, and `./paper validate` pass cleanly.
- [x] Accepted VPS REPORT maps verification evidence to every criterion.

## 14. Related Papers

- `STLB-ISS-0066` — source issue (closed).
- `STLB-ISS-0035` — conformance inventory gate.
- `STLB-ISS-0036` — security-tier promotion gate.
- `STLB-PLN-0005` — parent standardization roadmap.
- `STLB-RPT-0056` — accepted verification report.
- `VIRC-ISS-0119` — open P1 compiler issue discovered during Wave 1.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-21 | Created and approved remediation plan for `STLB-ISS-0066` |
| 2026-11-21 | Completed Waves 1–3 and verified with accepted report `STLB-RPT-0056` |
