---
id: "STLB-ISS-0051"
type: "ISSUE"
domain: "STLB"
title: "Environment string getters return raw C strings without native string length headers"
status: "CLOSED"
severity: "S1"
priority: "P2"
created: "2026-10-27"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "env"
  - "string"
  - "native-abi"
related:
  issues:
    - "STLB-ISS-0043"
    - "STLB-ISS-0049"
  plans:
    - "STLB-PLN-0026"
  reports:
    - "STLB-RPT-0026"
supersedes: null
superseded_by: null
tags:
  - "verified-reproduction"
---

# STLB-ISS-0051 — Environment string getters return raw C strings without native string length headers

## 1. Summary

CONFIRMED: public environment getters return a raw NUL-terminated allocation
cast to string. The active native string ABI expects a byte-length header at
data-8. Treating the environment value as an owned string can terminate with
exit 134 during str_free. Discovered while testing SQL against PostgreSQL;
the SQL library itself does not depend on env.

## 2. Context

Working checkout HEAD 1e3ffa9253050f5cee993573e78e7bd774c392d2, with existing
local changes. Compiler bin/virc 2026.2.27, macOS ARM64. This is a separate
producer defect from the filesystem/stdin paths repaired under STLB-ISS-0043.
The test-only PostgreSQL oracle uses libc getenv as a borrowed C-string boundary
instead; that workaround does not repair or certify the public env API.

## 3. Expected Behavior

Public env string results satisfy the native length-bearing string ABI, preserve
UTF-8 byte counts, and follow a documented ownership/release policy. A missing
key fallback must have a clearly stated borrowed/static or owned contract.

## 4. Actual Behavior

stdlib/vir/env.vri rt_copy_str allocates len+1 bytes and appends NUL, without a
string length header. rt_clone_str forwards to it. rt_env_get casts the clone
to string. env.unwrapOr/get_or forward that result. In contrast,
stdlib/vir/str/legacy.vri str_byte_len reads data-8 and str_free frees data-8.

## 5. Reproduction

```sh
./bin/virc -O0 tests/strict_v2/env_get_native_header_repro.vri -o /private/tmp/vir-env-get-header
codesign -f -s - /private/tmp/vir-env-get-header
/private/tmp/vir-env-get-header
```

The fixture requires an ordinary nonempty PATH, compares the actual C-string
length against str_byte_len, then invokes str_free on the returned value.
Observed exit: 134. It is intentionally not added as a passing SQL test.

## 6. Evidence

- CONFIRMED: env.vri:120-134 builds raw C-string copies without headers.
- CONFIRMED: env.vri:256-264 returns Option.Some(cloned as string).
- CONFIRMED: str_byte_len and str_free require the length-bearing representation.
- CONFIRMED: the checked-in fixture compiled at O0 and exited 134 on 2026-10-27.
- OBSERVED: the initial PostgreSQL test reached PQconnectdb and then exited 134
  while freeing the env result; logs are in /private/tmp/vir-sql-pg-trace.*.
- NOT_VERIFIED: all env producers, backends, fallback ownership and UTF-8 behavior.

## 7. Scope

Public env string producers, header conversion, fallback/ownership contracts and
positive/negative ABI tests. Internal raw C-string tables can remain raw if the
boundary is explicit. No SQL processing change or language SPEC change is needed.

## 8. Impact

Ordinary length queries can read allocator metadata as a string length; releasing
a returned value can terminate the process. Consumers cannot safely compose env
results with canonical strings while this mismatch remains.

## 9. Preliminary Analysis

CONFIRMED: raw producer and length-bearing consumer disagree. HYPOTHESIS:
convert at every public producer boundary while retaining explicitly raw internal
tables. NOT_VERIFIED: whether other env outputs share the defect; audit before
repairing only the demonstrated path.

## 10. Acceptance Criteria

- [x] Inventory public env string producers and classify owned, borrowed and fallback results.
- [x] Convert public results to the active native string ABI and document release behavior.
- [x] Replace the failure reproduction with positive length/content/free tests at O0–O3.
- [x] Exercise Unicode, missing keys, fallback lifetimes, repeated get/free and supported targets.
- [x] Link a PLAN and accepted REPORT before closure; do not treat the SQL test workaround as resolution.

## 11. Related Papers

### Issues

See reciprocal metadata. STLB-ISS-0043 records the analogous filesystem/stdin
producer work; STLB-ISS-0049 is the SQL investigation that found this defect.

### Plans

- STLB-PLN-0026: Repair environment string getters native ABI and memory lifecycle.

### Reports

- STLB-RPT-0026: Verified Environment String Native ABI and Memory Lifecycle.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Opened with source evidence and native O0 exit-134 reproduction during SQL prepared-execution testing |
| 2026-10-27 | Linked STLB-ISS-0043 |
| 2026-10-27 | Linked STLB-ISS-0049 |
| 2026-11-03 | Resolved via STLB-PLN-0026 and STLB-RPT-0026 with full O0-O3 test coverage |
| 2026-11-03 | Formally closed after satisfying acceptance audit gates and multi-tier test verification |
