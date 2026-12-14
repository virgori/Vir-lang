---
id: "STLB-ISS-0066"
type: "ISSUE"
domain: "STLB"
title: "Remediate compile-blocked standard-library modules and promote downgraded facades"
status: "CLOSED"
severity: "S2"
priority: "P2"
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
    - "STLB-ISS-0035"
    - "STLB-ISS-0036"
    - "VIRC-ISS-0119"
  plans:
    - "STLB-PLN-0005"
    - "STLB-PLN-0056"
  reports:
    - "STLB-RPT-0055"
    - "STLB-RPT-0056"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "conformance"
  - "e2115"
  - "follow-up"
---

# STLB-ISS-0066 — Remediate compile-blocked standard-library modules and promote downgraded facades

## 1. Summary

The full registry-derived `--check` conformance sweep executed during closure of
`STLB-ISS-0035` and `STLB-ISS-0036` established that **238 of 390** unique `.vri`
files mapped in `stdlib/stdlib.vri` currently fail frontend/semantic checking on
`bin/virc 2026.2.38`, predominantly due to `[E2115]` conflicting `include` +
`import` dependency forms, legacy modulo `%` syntax, and unmigrated ownership
code. Those modules are now honestly recorded as `maturity=blocked` in
`stdlib/conformance/modules.tsv`, and 13 optimistic `stdlib/registry/*.md`
documents (`cors`, `csv`, `deque`, `env`, `fmt`, `fs`, `io`, `map`, `net`,
`path`, `process`, `set`, `sqlite`) were downgraded from `stable` to `draft`.

## 2. Context

During `STLB-ISS-0035` inventory construction (`stdlib/conformance/modules.tsv`)
and native verifier implementation (`tools/vir-stdlib-check/`), every active
Module ID in `stdlib/stdlib.vri` was empirically verified with `./bin/virc
<source> --check -q`. Previously, `tests/test_stdlib_modules.sh` only checked a
handpicked subset, leaving 238 blocked modules invisible and permitting 13
partially-broken facades to claim `status: stable`.

## 3. Expected Behavior

- Each blocked module in `stdlib/conformance/modules.tsv` either passes
  `./bin/virc <file> --check -q` cleanly with verified behavior tests or is
  formally deprecated/retired according to `STLB-PLN-0005`.
- Downgraded registry documents are promoted back to `stable` only after all
  mapped modules pass compile, ownership, behavior, and applicable security
  gates enforced by `bin/vir-stdlib-check`.

## 4. Actual Behavior

On `bin/virc 2026.2.38` (`2026-11-21`), 152 of 390 unique mapped stdlib files
pass `--check -q` and 238 fail:

- Predominant failure: `[E2115] conflicting module dependency: cannot combine
  include and import` across unmigrated modules (`fs.fs`, `io.file`,
  `io.buffered`, `traits`, `path`, `process`, `set`, `deque`, `fmt`, `cors`,
  `csv`, `data.csv`, `binding.form`, `crypto.chacha20`, `crypto.ed25519`,
  `crypto.x25519`, `crypto.rsa`, `crypto.pbkdf2`, `crypto.mod`, etc.).
- Syntax / semantic failures in specific modules (`collections/hashmap.vri`
  legacy `%`, `core/bits.vri` legacy `%`, `env.vri` missing `sys_platform`,
  `sqlite/sqlite.vri` undefined symbol, `http2/session.vri` `E5001`,
  `crypto/crypto.vri` `E1004`, etc.).

## 5. Reproduction

```sh
./bin/vir-stdlib-check --validate-inventory
./bin/vir-stdlib-check --smoke --virc ./bin/virc
```

## 6. Evidence

- CONFIRMED: 2026-11-21 full `--check -q` sweep over all 394 registered Module
  IDs (390 unique files) on `bin/virc 2026.2.38` yielded 152 PASS and 238 FAIL.
- CONFIRMED: `stdlib/conformance/modules.tsv` records every failing entry as
  `maturity=blocked` linked to `STLB-ISS-0066`, and `bin/vir-stdlib-check`
  blocks `stable` promotion while any mapped module remains `blocked`.

## 7. Scope

### Affected

- Blocked modules listed in `stdlib/conformance/modules.tsv` with
  `tracking_issue=STLB-ISS-0066`.
- Downgraded `stdlib/registry/*.md` facades awaiting remediation.

### Not affected / Unknown

- Conformance inventory structure and security fail-closed gates (completed in
  `STLB-ISS-0035` and `STLB-ISS-0036`).
- Audio parity modules tracked separately in `STLB-ISS-0061`, `STLB-ISS-0062`,
  and `STLB-ISS-0063`.

## 8. Impact

Maintainers now have accurate visibility into blocked modules and cannot
accidentally promote them to `stable`, but full stdlib surface breadth remains
limited to the 152 compile-clean modules until these waves are remediated.

## 9. Preliminary Analysis

- CONFIRMED: Majority of failures are mechanical `[E2115]` include/import
  cleanups (replacing duplicate `include` + `import` with single-form `import`).
- HYPOTHESIS: Remediating in cluster waves (core collections, fs/io/path/env,
  remaining crypto primitives, network/http2, tooling) matches `STLB-PLN-0005`
  Phase 5 safely.

## 10. Acceptance Criteria

- [x] Remediate `[E2115]` and syntax/semantic errors in the 13 downgraded
  public facades (`cors`, `csv`, `deque`, `env`, `fmt`, `fs`, `io`, `map`,
  `net`, `path`, `process`, `set`, `sqlite`) and verify executable behavior
  tests.
- [x] Remediate or formally deprecate the remaining `blocked` entries in
  `stdlib/conformance/modules.tsv`.
- [x] Verify `bin/vir-stdlib-check --validate-inventory` and `--smoke` pass
  with updated evidence-derived maturity states.
- [x] Publish an accepted VPS REPORT before promoting any remediated facade to
  `stable`.

## 11. Related Papers

### Issues

- `STLB-ISS-0035` — established the conformance inventory that surfaced these
  blocked modules.
- `STLB-ISS-0036` — enforces security-tier promotion gates on security-sensitive
  modules.
- `VIRC-ISS-0119` — open P1 compiler lowering issue discovered during Wave 1.

### Plans

- `STLB-PLN-0005` — Phase 5 capability completion waves.
- `STLB-PLN-0056` — Remediation plan for `STLB-ISS-0066` (completed).

### Reports

- `STLB-RPT-0055` — Initial conformance inventory and security-gate report.
- `STLB-RPT-0056` — Accepted verification report closing `STLB-ISS-0066`.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-21 | Opened from the full 394-module `--check` sweep under `STLB-ISS-0035` to track the 238 empirically blocked stdlib modules |
| 2026-11-21 | Closed with `STLB-RPT-0056` (`226/226` active modules `PASS`, `0 BLOCKED`, `6` verified non-security facades promoted to `stable`) |
