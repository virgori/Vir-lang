---
id: "VIRC-ISS-0196"
type: "ISSUE"
domain: "VIRC"
title: "Windows PE x86-64 worker threads fail in ThreadPool due to ctx overlap and uninitialized Win32 function pointer globals"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-22"
updated: "2026-12-22"
owners:
  - "@antigravity"
components:
  - "stdlib/vir/thread"
related:
  issues:
    - "VIRC-ISS-0199"
  plans:
    - "VIRC-PLN-0174"
  reports:
    - "VIRC-RPT-0205"
supersedes: null
superseded_by: null
tags:
  - "windows"
  - "pe"
  - "x86_64"
  - "threadpool"
  - "concurrency"
---

# VIRC-ISS-0196 — Windows PE x86-64 worker threads fail in ThreadPool due to ctx overlap and uninitialized Win32 function pointer globals

## 1. Summary

`native_thread_spawn` in `stdlib/vir/thread/thread.vri` placed the worker launch context `ctx` at `arena + 32` (clobbering module global slots 0..3) and did not copy the parent runtime header globals (`[32..32703]`) into the worker arena. On Windows PE x86-64, where `stdlib/vir/thread/thread.vri` stores dynamically resolved `KERNEL32.dll` SRWLock/ConditionVariable function pointers in module globals, worker threads saw corrupted `g_win_th_loaded` and NULL/garbage function pointers, causing `ThreadPool` workers to fail immediately.

## 2. Context

Discovered when running `ThreadPool` (`test_tpool.exe` printed `0` instead of `100`) and multi-threaded `VirAI` on native Windows x86-64 (`vir-windows`).

## 3. Expected Behavior

`ThreadPool` workers on Windows PE x86-64 execute submitted tasks and synchronize via Win32 SRWLock/ConditionVariable identically to macOS and Linux.

## 4. Actual Behavior

`test_tpool.exe` printed `0` instead of `100` on Windows PE x86-64.

## 5. Reproduction

Compile a 4-worker `ThreadPool` test with `--target windows-x86_64 -O3` and run on native Windows x86-64.

## 6. Evidence

`test_tpool.exe` returned `0` before fix; `test_tpool_heap.exe` returned `100` and `test_win_gemv.exe` returned `64 / 64 / 64 / 64` (1T and 4T parity) after fix.

## 7. Scope

`stdlib/vir/thread/thread.vri` (`native_thread_spawn`).

## 8. Impact

Unblocks multi-threaded `ThreadPool` and parallel Q8_0 GEMV on native Windows x86-64.

## 9. Preliminary Analysis

`r15` holds the per-thread runtime header (`[0..31]` bump allocator metadata, `[32..32703]` module global slots, `[32752..32767]` limits). Calling `_win_thread_init()` before spawn, copying `[parent_hdr + 32 .. 32703]` into `arena + 32`, and placing `ctx` at `arena + 32704` eliminates both the overlap and the uninitialized Win32 function pointer table.

## 10. Acceptance Criteria

- [x] `test_tpool_heap.exe` prints `100` on native Windows x86-64.
- [x] `test_win_gemv.exe` (1T vs 4T Q8_0 GEMV) prints exact `64 / 64 / 64 / 64` on native Windows x86-64.

## 11. Related Papers

- Plan: `VIRC-PLN-0174`
- Report: `VIRC-RPT-0205`

## 12. Revision History

- 2026-12-22: Opened and closed upon verification in `VIRC-RPT-0205`.
