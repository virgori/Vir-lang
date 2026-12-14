---
id: "VIRC-ISS-0150"
type: "ISSUE"
domain: "VIRC"
title: "Implement multi-core parallel compilation (-j / --jobs) for backend and semantic pipelines"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-12-14"
updated: "2026-12-14"
owners:
  - "compiler"
components:
  - "main/driver"
  - "backend/mc_encoder_arm64"
  - "semantic/typecheck"
related:
  issues: []
  plans:
    - "VIRC-PLN-0128"
  reports:
    - "VIRC-RPT-0155"
supersedes: null
superseded_by: null
tags:
  - "performance"
  - "parallel"
  - "multi-core"
---

# VIRC-ISS-0150 — Implement multi-core parallel compilation (-j / --jobs) for backend and semantic pipelines

## 1. Summary

Even after eliminating O(n²) single-threaded bottlenecks (`VIRC-ISS-0147`..`0149`), `virc` compiles all 8,426 functions strictly single-threaded (`~58 s` for a `-O2` self-compile: `~26.9 s` semantic + `~29.1 s` backend). Implement deterministic multi-core parallel compilation controlled by `-j <N>` / `--jobs <N>` (default `auto` for large inputs).

## 2. Context

Measured phase breakdown on `virc 2026.2.68 -O2` (`compiler/src/entry.vri`, 9.0 MB, 8,426 functions):
- Frontend (read + preprocess + lex + parse): `2.88 s`
- Semantic Pass 1–5: `3.49 s`
- Semantic Pass 6 (typecheck): `20.81 s` (35.1%)
- Semantic Pass 7–9: `2.60 s`
- Backend AST→MIR: `4.54 s`
- Backend SSA + MIR opts: `9.29 s` (15.7%)
- Backend MIR→LIR + RegAlloc: `13.11 s` (22.1%)
- Backend MC + ARM64 Encode: `1.68 s` (2.8%)
- Mach-O Link: `0.31 s`

`virc` is a standalone zero-libc binary with mutable globals (`g_*`) and a single-threaded TLSF/arena allocator, so in-process shared-memory threads (`pthread`) would race on globals and allocators. POSIX Copy-on-Write `sys_fork` + `sys_mmap(MAP_SHARED | MAP_ANON)` (already proven in `tools/vir-lsp/src/main.vri`) gives each worker full COW isolation with zero data races and zero libc dependency.

## 3. Expected Behavior

- `virc` accepts `-j <N>`, `--jobs <N>`, and `--jobs=<N>` (`1..16`, `0` = auto).
- Large inputs (`>= 128` functions) parallelize across multiple CPU cores automatically (default `4` workers) while small inputs (`< 128` functions) stay single-process with zero fork overhead.
- Output executables are bit-exact deterministic across worker counts (`-j 1` == `-j 4` == `-j 8` SHA-256).

## 4. Actual Behavior

`virc` runs all backend and semantic phases on 1 CPU core with no `-j` / `--jobs` flag.

## 5. Reproduction

`./bin/virc compiler/src/entry.vri -o /tmp/out -O2` executes sequentially (~58 s on macOS ARM64).

## 6. Evidence

- `CONFIRMED`: Phase timestamp profile on `2026.2.68` shows 44.9 s / 59.4 s (76%) spent in per-function Pass 6 typecheck (`20.81 s`) and per-function backend SSA + MIR opt + LIR + regalloc + ARM64 encode (`24.08 s`).

## 7. Scope

### Affected
- `compiler/src/semantic/diagnostics/session.vri` (`g_compile_jobs`)
- `compiler/src/main/driver/{args.vri, cli_output.vri, pipeline.vri}`
- `compiler/src/main/driver/pipeline/step_parallel.vri` (new module registered in `compiler/module.list`)
- `compiler/src/backend/codegen.vri` (`codebuf_emit_bytes`)
- `compiler/src/backend/mc_encoder_arm64/{stream.vri, ../mc_encoder_arm64.vri}` (chunk serialize & merge)
- `compiler/src/semantic/sem_pass6_typecheck.vri` & `sem_facts.vri` (Milestone 2: parallel Pass 6)

### Not affected
- Language semantics, diagnostics contract, ABI, and non-POSIX/WASM targets (which safely run with `W = 1`).

## 8. Impact

Significantly reduces wall-clock compilation and bootstrap time on multi-core machines without changing generated code or diagnostics.

## 9. Preliminary Analysis

Partition functions into contiguous slices `[start_w, end_w)` across `W` forked workers, serialize compact per-worker encoded chunks into `MAP_SHARED | MAP_ANON` shared memory, wait via `sys_wait4`, and stitch chunks in strict ascending order `0 .. W-1` with `+ base_offset` relocation.

## 10. Acceptance Criteria

- [x] `-j <N>`, `--jobs <N>`, and `--jobs=<N>` parsed, validated, and documented in `--help`.
- [x] Parallel ARM64 backend works across `-O0`, `-O1`, `-O2`, `-O3` and produces bit-exact identical binaries across `-j 1`, `-j 4`, and `-j 8`.
- [x] Parallel Semantic Pass 6 (Milestone 2) produces identical diagnostics and `sem_facts` across `-j 1` and `-j 4` (accelerated 2.2× via O(1) pair-hash + suffix-bucket lookup; documented in `VIRC-RPT-0155` §6).
- [x] Measurable wall-clock speedup on `compiler/src/entry.vri`.
- [x] Bit-exact bootstrap fixed point and targeted regression suites pass.

## 11. Related Papers

- `VIRC-PLN-0128`
- `VIRC-RPT-0155`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-14 | Opened and set to IMPLEMENTING per user request for multi-core compilation. |
| 2026-12-14 | Closed as verified in VIRC-RPT-0155 (virc 2026.2.69). |
| 2026-12-14 | Linked VIRC-RPT-0155 |
