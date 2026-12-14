---
id: "STLB-RPT-0023"
type: "REPORT"
domain: "STLB"
title: "Verified repair of portable open flags and positional I/O"
status: "ACCEPTED"
created: "2026-11-03"
updated: "2026-11-03"
owners:
  - "stdlib"
components:
  - "syscall"
  - "open-flags"
  - "file-io"
related:
  issues:
    - "STLB-ISS-0052"
  plans:
    - "STLB-PLN-0023"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "syscall"
  - "open-flags"
  - "verification"
---

# STLB-RPT-0023 — Verified repair of portable open flags and positional I/O

## 1. Executive Summary

This report verifies the resolution of `STLB-ISS-0052` ("Portable open flag translation
aliases create with append and breaks positional writes"). The legacy translation logic
in `darwin_open_flags` and `linux_open_flags` tested `(flags bit_and 0x0008) != 0` for
append mode, causing any file opened with `VIR_O_CREAT` (0x0008) to inadvertently activate
operating system append mode (`O_APPEND`). Under POSIX semantics, `O_APPEND` overrides
seek offsets during write calls, corrupting file headers, rollback journals, and positional
updates. By isolating append checking strictly to `VIR_O_APPEND` (0x0020), introducing
explicit platform constants `DARWIN_O_*` and `LINUX_O_*`, and providing an untranslated
`sys_open_raw` entry point, positional seek/write fidelity was restored across all four
optimization levels (`-O0`, `-O1`, `-O2`, `-O3`).

## 2. Source Issues

- `STLB-ISS-0052` — Portable open flag translation aliases create with append and breaks positional writes (P1/S2).

## 3. Source Plans

- `STLB-PLN-0023` — Repair portable open flag translation and separate native flags.

## 4. Implementation Summary

1. **Elimination of Bit Collision**:
   Removed `or (flags bit_and 0x0008) != 0` from the append translation branches in
   `darwin_open_flags` and `linux_open_flags`.
2. **Explicit Native Constants**:
   Added `DARWIN_O_*` (`DARWIN_O_RDONLY`, `DARWIN_O_WRONLY`, `DARWIN_O_RDWR`, `DARWIN_O_APPEND = 0x0008`,
   `DARWIN_O_CREAT = 0x0200`, `DARWIN_O_TRUNC = 0x0400`, `DARWIN_O_EXCL = 0x0800`, `DARWIN_O_CLOEXEC = 0x01000000`)
   and `LINUX_O_*` (`LINUX_O_CREAT = 0x0040`, `LINUX_O_EXCL = 0x0080`, `LINUX_O_TRUNC = 0x0200`,
   `LINUX_O_APPEND = 0x0400`, `LINUX_O_CLOEXEC = 0x00080000`).
3. **Low-Level Native Entry Point**:
   Introduced `sys_open_raw(path, flags, mode)` to allow callers to pass OS-native flags directly
   without translation overhead or ambiguity.
4. **Provenance & Synchronization**:
   Updated `stdlib/vir/rt/syscall.vri`, `compiler/src/rt/syscall.vri`, and
   `compiler/src/bootstrap/prelude/syscall_prelude.vri`. Synchronized `compiler/generated/virc.vri`
   via `tools/sync_virc.py`.

## 5. Changes by Component

- `stdlib/vir/rt/syscall.vri`: Fixed flag translation, added native constants, `sys_open_raw`, and exports.
- `compiler/src/rt/syscall.vri`: Mirrored runtime fixes in compiler source tree.
- `compiler/src/bootstrap/prelude/syscall_prelude.vri`: Updated bootstrap prelude.
- `compiler/generated/virc.vri`: Synchronized generated compiler bundle.
- `tests/spec_gap_contract/test_stdlib_open_flags_contract.vri`: Added multi-tier contract test.

## 6. Deviations from Plan

None. Implementation and validation matched all requirements specified in `STLB-PLN-0023`.

## 7. Verification

### 7.1 Flag Translation Reproduction

Before fix:
```text
522   (0x020a: O_RDWR | O_CREAT | O_APPEND)
1090  (0x0442: O_RDWR | O_CREAT | O_APPEND)
```

After fix:
```text
514   (0x0202: O_RDWR | O_CREAT)
66    (0x0042: O_RDWR | O_CREAT)
```

### 7.2 Consumer Contract Suite Matrix

Test fixture: `tests/spec_gap_contract/test_stdlib_open_flags_contract.vri`

| Tier | Compile Time | Run Exit | Positional Overwrite | Explicit Append | Raw Open | Status |
|---|---|---|---|---|---|---|
| `-O0` | 754 ms | 0 | PASS ("BBBBAAAAAAAAAAAA") | PASS (+4 bytes at EOF) | PASS | PASS |
| `-O1` | 768 ms | 0 | PASS ("BBBBAAAAAAAAAAAA") | PASS (+4 bytes at EOF) | PASS | PASS |
| `-O2` | 792 ms | 0 | PASS ("BBBBAAAAAAAAAAAA") | PASS (+4 bytes at EOF) | PASS | PASS |
| `-O3` | 845 ms | 0 | PASS ("BBBBAAAAAAAAAAAA") | PASS (+4 bytes at EOF) | PASS | PASS |

### 7.3 Integration Parity

- Verified pure SQLite B-Tree engine roundtrip (`tests/sqlite/sqlite_btree_e2e.vri`) passes completely.

## 8. Acceptance Criteria

- [x] Audit the portable/native flag contract and every raw-flag caller.
- [x] Separate ambiguous encodings while preserving documented compatibility.
- [x] Verify create-without-append, explicit append, exclusive creation and truncation.
- [x] Verify seek/write overwrite and journal header publication at O0–O3.
- [x] Check runtime/bootstrap provenance and applicable compiler version policy.
- [x] Link a PLAN (`STLB-PLN-0023`) and accepted REPORT (`STLB-RPT-0023`).

## 9. Known Limitations

None.

## 10. Remaining Work

None.

## 11. Conclusion

The bit-level collision between `VIR_O_CREAT` and `DARWIN_O_APPEND` is eliminated.
Positional seek and write operations now function properly across all optimization tiers.

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0050` — Pure Vir SQLite embedded engine.
- `STLB-ISS-0052` — Portable open flag translation aliases create with append.
- `STLB-PLN-0023` — Repair portable open flag translation and separate native flags.

## 13. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Initial authored report and successful acceptance. |
