---
id: "STLB-PLN-0023"
type: "PLAN"
domain: "STLB"
title: "Repair portable open flag translation and separate native flags"
status: "COMPLETED"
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
  plans: []
  reports:
    - "STLB-RPT-0023"
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "syscall"
  - "open-flags"
  - "file-io"
  - "vps"
---

# STLB-PLN-0023 — Repair portable open flag translation and separate native flags

## 1. Objective

Resolve `STLB-ISS-0052` by eliminating the collision between the portable create flag
(`VIR_O_CREAT` = 0x0008) and native Darwin append flag (`DARWIN_O_APPEND` = 0x0008) in
`darwin_open_flags` and `linux_open_flags`, providing an explicit `sys_open_raw`
entry point for OS-native flags, defining explicit `DARWIN_O_*` and `LINUX_O_*` constants,
and verifying positional seek/overwrite and explicit append behavior across all four
optimization tiers (`-O0`, `-O1`, `-O2`, `-O3`).

## 2. Source Issues

- `STLB-ISS-0052` — Portable open flag translation aliases create with append and breaks positional writes (P1/S2).

## 3. Scope

### In Scope

- audit flag bit overlap between `VIR_O_CREAT` (0x0008) and Darwin `O_APPEND` (0x0008);
- modify `darwin_open_flags` and `linux_open_flags` in `stdlib/vir/rt/syscall.vri`,
  `compiler/src/rt/syscall.vri`, and `compiler/src/bootstrap/prelude/syscall_prelude.vri`
  to test only `VIR_O_APPEND` (0x0020) for append mode;
- introduce native constants `DARWIN_O_*` and `LINUX_O_*` to eliminate ambiguity;
- implement `sys_open_raw` for direct, untranslated invocation of OS kernel open syscalls;
- route `sys_open` through platform-specific translators to `sys_open_raw`;
- synchronize `compiler/generated/virc.vri` via `tools/sync_virc.py`;
- author consumer contract fixture `tests/spec_gap_contract/test_stdlib_open_flags_contract.vri`;
- verify compiler code generation and execution across `-O0..-O3`.

### Out of Scope

- redesigning the underlying kernel POSIX syscall wrappers (`syscall3`, `syscall4`).

## 4. Current Architecture

In the legacy design, `darwin_open_flags` and `linux_open_flags` attempted to support both
portable flags and raw Darwin flags within the same bitmask check:
```vir
if (flags bit_and VIR_O_APPEND) != 0 or (flags bit_and 0x0008) != 0 do
    df = df bit_or 0x0008
end
```
Because `VIR_O_CREAT` is assigned value `0x0008`, any call requesting file creation
(`VIR_O_CREAT`) inadvertently satisfied `(flags bit_and 0x0008) != 0`. Consequently,
opening a file with `VIR_O_RDWR | VIR_O_CREAT` unconditionally activated `O_APPEND` on both
Darwin (`0x0008`) and Linux (`0x0400`). Under POSIX semantics, `O_APPEND` causes every write
operation to append to the end of the file regardless of explicit `lseek` offsets, breaking
positional rewrites, headers, and database rollback journals.

## 5. Proposed Architecture

1. **Unambiguous Portable Translation**:
   `darwin_open_flags` and `linux_open_flags` recognize only `VIR_O_APPEND` (0x0020) for
   append semantics. Bit `0x0008` is exclusively mapped to `VIR_O_CREAT`.
2. **Explicit Native Constants**:
   Define `DARWIN_O_*` (`DARWIN_O_APPEND = 0x0008`, `DARWIN_O_CREAT = 0x0200`) and
   `LINUX_O_*` (`LINUX_O_APPEND = 0x0400`, `LINUX_O_CREAT = 0x0040`).
3. **Decoupled Low-Level Syscall**:
   Introduce `sys_open_raw(path: int, flags: int, mode: int) -> int` for callers needing
   direct OS-native flag dispatch.
   Implement `sys_open` as a composition of `darwin_open_flags`/`linux_open_flags` and `sys_open_raw`.

## 6. Design Decisions

- **Preserve Non-Colliding Raw Flags in Translators**:
  Raw Darwin bits `0x0200` (`O_CREAT`), `0x0400` (`O_TRUNC`), `0x0800` (`O_EXCL`), and
  `0x01000000` (`O_CLOEXEC`) do not collide with any `VIR_O_*` bits (which occupy 0x01,
  0x02, 0x08, 0x10, 0x20, 0x40, 0x80) and remain supported for backward compatibility.
- **Strict Separation of Append**:
  Darwin `O_APPEND` is strictly separated from `VIR_O_CREAT` by removing `(flags bit_and 0x0008)`
  from the append translation rule.

## 7. Implementation Plan

1. Update `stdlib/vir/rt/syscall.vri`, `compiler/src/rt/syscall.vri`, and
   `compiler/src/bootstrap/prelude/syscall_prelude.vri`.
2. Run `tools/sync_virc.py` to synchronize `compiler/generated/virc.vri`.
3. Create `tests/spec_gap_contract/test_stdlib_open_flags_contract.vri`.
4. Validate execution under `-O0`, `-O1`, `-O2`, and `-O3`.

## 8. Compatibility

Backward compatibility is fully maintained for all existing portable flag users. Existing
code that passed `VIR_O_CREAT` now correctly creates files without unwanted append mode,
enabling positional seek/write operations.

## 9. Migration

No consumer migration is necessary for portable code using `VIR_O_*` or `O_*` aliases.
Callers intending to use raw Darwin/Linux bitmasks should migrate from `sys_open` to
`sys_open_raw`.

## 10. Validation Plan

- Execute reproduction script `tests/sqlite/open_flags_repro.vri` and assert stdout equals
  `514` (0x0202) then `66` (0x0042).
- Run `tests/spec_gap_contract/test_stdlib_open_flags_contract.vri` across `-O0..-O3` verifying:
  - `FLAG_TRANSLATE_OK: 1`
  - `POSITIONAL_SEEK_OVERWRITE_OK: 1`
  - `EXPLICIT_APPEND_OK: 1`
  - `SYS_OPEN_RAW_OK: 1`
  - `OPEN_FLAGS_CONTRACT_OK`
- Run SQLite regression suite (`tests/test_sqlite.sh`).

## 11. Risks

- *Risk*: Code relying on accidental append behavior when creating files.
  - *Mitigation*: Standard POSIX creation does not imply append; callers needing append must specify `VIR_O_APPEND`.

## 12. Rollback Strategy

If regressions occur, revert modifications in `syscall.vri` and resync `virc.vri`.

## 13. Exit Criteria

- Flag translations return exact expected values (514 and 66).
- Positional overwrite and explicit append pass contract suite across all 4 optimization tiers.
- Verification report `STLB-RPT-0023` accepted with `READY_FOR_CLOSE`.

## 14. Related Papers

- `STLB-ISS-0050` — Pure Vir SQLite embedded engine.
- `STLB-ISS-0052` — Portable open flag translation aliases create with append.
- `STLB-RPT-0023` — Verified repair of portable open flags and positional I/O.

## 15. Revision History

| Date | Author | Description |
|---|---|---|
| 2026-11-03 | Stdlib Team | Initial authored plan and completed implementation. |
