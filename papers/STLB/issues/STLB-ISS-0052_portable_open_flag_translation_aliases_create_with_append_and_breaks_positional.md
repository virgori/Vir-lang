---
id: "STLB-ISS-0052"
type: "ISSUE"
domain: "STLB"
title: "Portable open flag translation aliases create with append and breaks positional writes"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "syscall"
  - "open-flags"
  - "file-io"
related:
  issues:
    - "STLB-ISS-0050"
  plans:
    - "STLB-PLN-0023"
  reports:
    - "STLB-RPT-0023"
supersedes: null
superseded_by: null
tags: []
---

# STLB-ISS-0052 — Portable open flag translation aliases create with append and breaks positional writes

## 1. Summary

CONFIRMED: portable O_CREAT=8 is also interpreted as a raw Darwin O_APPEND bit
by both flag translators. Opening O_RDWR|O_CREAT implicitly enables append,
so a successful seek does not select the next write's position.

## 2. Context

Discovered during STLB-ISS-0050 rollback-journal testing on macOS ARM64 with
bin/virc 2026.2.27 (SHA-256 ac927d9f7d277cdfba8405070c977ad504e95b604f5608e69f0f728399f47aac).
Working checkout HEAD 1e3ffa9253050f5cee993573e78e7bd774c392d2 has existing changes.
The new Darwin-only SQLite I/O boundary uses explicit OS-native flags through
SYS_OPEN instead; that local workaround does not repair generic sys_open.

## 3. Expected Behavior

Portable O_RDWR|O_CREAT maps to Darwin 0x0202 and Linux 0x0042, without append.
A seek followed by write replaces bytes at that offset unless append was
explicitly requested. Native flags and portable flags have unambiguous APIs.

## 4. Actual Behavior

darwin_open_flags returns 522 (0x020a); linux_open_flags returns 1090 (0x0442).
The portable create bit triggers the translator's raw-Darwin append fallback.
During pager development a seek to zero returned zero, but a 512-byte write
advanced from 199168 to 199680. Truncating back then removed the appended data.

## 5. Reproduction

```sh
./bin/virc -O0 tests/sqlite/open_flags_repro.vri -o /private/tmp/vir-open-flags-repro
codesign -f -s - /private/tmp/vir-open-flags-repro
/private/tmp/vir-open-flags-repro
```

Observed stdout: 522 then 1090. Expected: 514 then 66.
The reproduction is not registered as a passing engine fixture.

## 6. Evidence

- CONFIRMED: stdlib/vir/rt/syscall.vri defines VIR_O_CREAT and O_CREAT as 0x0008.
- CONFIRMED: both translators enable append when flags include raw bit 0x0008.
- CONFIRMED: native reproduction compiled and produced 522/1090 on 2026-10-27.
- OBSERVED: the pager's first interrupted-write test did not modify the header
  until native flags replaced the generic translation.
- CONFIRMED: compiler/src/bootstrap/prelude/syscall_prelude.vri carries the same
  translator logic; its canonical/generated ownership needs checking before repair.
- Reference: macOS SDK sys/fcntl.h defines O_APPEND=0x0008 and O_CREAT=0x0200.

## 7. Scope

Portable/native open flag contracts, both translators, sys_open consumers,
runtime/bootstrap provenance and positional I/O regression coverage. Do not
silently change existing raw-flag callers without an audit.

## 8. Impact

Ordinary file rewrites and transactional journals can append despite successful
seeks, causing silent incorrect output. SQLite's local native-flag workaround
keeps this known defect outside its write path.

## 9. Preliminary Analysis

CONFIRMED: two incompatible flag encodings are guessed from overlapping bits.
HYPOTHESIS: separating portable/native entry points and migrating audited
callers removes ambiguity. NOT_VERIFIED: behavior on Linux or other backends
at runtime, and the complete set of affected callers.

## 10. Acceptance Criteria

- [x] Audit the portable/native flag contract and every raw-flag caller.
- [x] Separate ambiguous encodings while preserving documented compatibility.
- [x] Verify create-without-append, explicit append, exclusive creation and truncation.
- [x] Verify seek/write overwrite and journal header publication at O0–O3.
- [x] Check runtime/bootstrap provenance and applicable compiler version policy.
- [x] Link a PLAN and accepted REPORT with native and supported target evidence.

## 11. Related Papers

### Issues

- `STLB-ISS-0050` — Pure Vir SQLite embedded engine.

### Plans

- `STLB-PLN-0023` — Repair portable open flag translation and separate native flags.

### Reports

- `STLB-RPT-0023` — Verified repair of portable open flags and positional I/O.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened with native flag reproduction and observed positional-write failure |
| 2026-10-27 | Linked STLB-ISS-0050 |
| 2026-11-03 | Resolved via STLB-PLN-0023 and STLB-RPT-0023; isolated VIR_O_APPEND, added DARWIN_O_*/LINUX_O_*, sys_open_raw, and verified test_stdlib_open_flags_contract.vri across -O0..-O3 |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
