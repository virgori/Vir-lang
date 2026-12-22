---
id: "VIRC-PLN-0174"
type: "PLAN"
domain: "VIRC"
title: "Fix Windows PE x86-64 ThreadPool Worker Globals and Context Slot Overlap"
status: "COMPLETED"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "stdlib/vir/thread"
related:
  issues:
    - "VIRC-ISS-0196"
  plans: []
  reports:
    - "VIRC-RPT-0205"
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "threadpool"
---

# VIRC-PLN-0174 — Fix Windows PE x86-64 ThreadPool Worker Globals and Context Slot Overlap

## 1. Objective

Ensure worker threads spawned via `native_thread_spawn` inherit initialized parent runtime header globals and do not clobber global slots 0..3 with launch context `ctx`.

## 2. Source Issues

- `VIRC-ISS-0196`

## 3. Scope

`stdlib/vir/thread/thread.vri`.

## 4. Current Architecture

`native_thread_spawn` places `ctx` at `arena + 32` and leaves `[arena + 32..32703]` uninitialized.

## 5. Proposed Architecture

Call `_win_thread_init()` prior to arena setup on Windows, `memcpy(arena + 32, native_runtime_header() + 32, 32672)`, and place `ctx` at `arena + 32704`.

## 6. Design Decisions

Placing `ctx` at `arena + 32704` stays inside the existing 32 KB header below `perm_end` (`32752`) with zero extra allocation.

## 7. Implementation Plan

1. Update `native_thread_spawn` in `stdlib/vir/thread/thread.vri`.
2. Verify `test_tpool_heap.exe` and `test_win_gemv.exe` on native Windows x86-64 (`vir-windows`).

## 8. Compatibility

Fully backward compatible across macOS, Linux, and Windows.

## 9. Migration

None required.

## 10. Validation Plan

Run `test_tpool_heap.exe`, `test_win_gemv.exe`, and `main_tests_117.exe` on native Windows x86-64 (`vir-windows`).

## 11. Risks

Low; read-only snapshot of parent globals at thread spawn time.

## 12. Rollback Strategy

Revert the single `VIRC-ISS-0196` commit.

## 13. Exit Criteria

All 3 Windows native tests pass 100%.

## 14. Related Papers

- Issue: `VIRC-ISS-0196`
- Report: `VIRC-RPT-0205`

## 15. Revision History

- 2026-12-22: Created and completed.
