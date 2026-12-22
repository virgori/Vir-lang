---
id: "VIRC-RPT-0205"
type: "REPORT"
domain: "VIRC"
title: "Verification of Windows PE x86-64 ThreadPool Worker Globals Fix"
status: "ACCEPTED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "stdlib/vir/thread"
related:
  issues:
    - "VIRC-ISS-0196"
  plans:
    - "VIRC-PLN-0174"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "threadpool"
  - "verification"
---

# VIRC-RPT-0205 — Verification of Windows PE x86-64 ThreadPool Worker Globals Fix

## 1. Executive Summary

Fixed `native_thread_spawn` in `stdlib/vir/thread/thread.vri` so worker threads inherit parent runtime header globals (including Win32 `KERNEL32.dll` SRWLock/ConditionVariable pointers) and place `ctx` at `arena + 32704`. Verified on native Windows x86-64 (`vir-windows`).

## 2. Source Issues

- `VIRC-ISS-0196`

## 3. Source Plans

- `VIRC-PLN-0174`

## 4. Implementation Summary

Updated `native_thread_spawn` in `stdlib/vir/thread/thread.vri` to initialize Win32 thread pointers before spawning, copy `[parent_hdr + 32 .. 32703]` into `arena + 32`, and relocate `ctx` to `arena + 32704`.

## 5. Changes by Component

- `stdlib/vir/thread/thread.vri`

## 6. Deviations from Plan

None.

## 7. Verification

On native Windows x86-64 (`vir-windows`, Intel Core i5-1235U, `virc 2026.2.117`):
- `test_tpool_heap.exe` (4-worker `ThreadPool` + `Mutex` sum): **`100`** (PASS).
- `test_win_gemv.exe` (1T vs 4T Q8_0 SDOT GEMV): **`64 / 64 / 64 / 64`** (PASS).
- `main_tests_117.exe` (VirAI unit test suite): **`[Success] All Gemma-Vir unit tests passed!`** (PASS).

## 8. Acceptance Criteria

- [x] `test_tpool_heap.exe` prints `100` on native Windows x86-64.
- [x] `test_win_gemv.exe` prints `64 / 64 / 64 / 64` on native Windows x86-64.

## 9. Known Limitations

Module globals remain per-thread snapshots; cross-thread shared mutable state should use heap allocations or atomics.

## 10. Remaining Work

None.

## 11. Conclusion

`READY_FOR_CLOSE`

## 12. Related Papers

- Issue: `VIRC-ISS-0196`
- Plan: `VIRC-PLN-0174`

## 13. Revision History

- 2026-12-22: Created and accepted.
