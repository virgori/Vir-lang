---
id: "VIRC-ISS-0177"
type: "ISSUE"
domain: "VIRC"
title: "Linux ARM64 ASLR-dependent preprocess truncation to 2 bytes and non-deterministic semantic failures"
status: "CLOSED"
severity: "S1"
priority: "P0"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler"
components:
  - "rt/alloc"
  - "backend/mc_encoder_arm64"
  - "frontend/preprocess"
related:
  issues: []
  plans:
    - "VIRC-PLN-0156"
  reports:
    - "VIRC-RPT-0186"
supersedes: null
superseded_by: null
tags:
  - "linux-arm64"
  - "aslr"
  - "mmap"
  - "arena"
  - "flaky"
  - "regression"
---

# VIRC-ISS-0177 — Linux ARM64 ASLR-dependent preprocess truncation to 2 bytes and non-deterministic semantic failures

## 1. Summary

On `linux-arm64` (`quizzman`, Debian 13 aarch64, kernel `6.12.118+deb13-arm64`, 48-bit VA with ASLR enabled), self-hosted `virc 2026.2.95` exhibits severe **ASLR-dependent memory/preprocess corruption**:
- On identical invocations of `./bin/virc tests/vri/test_reassign.vri`, **20% of runs (`6/30`)** truncate `expanding includes...` from `68 bytes` down to `2 bytes after preprocess`.
- On identical invocations of `./bin/virc tests/virgex_date.vri` (even with `-j 1`), results fluctuate randomly between `0 error(s)` (PASS), `1 error(s)`, `3 error(s)`, and `9 error(s)` (`[E3007]` at unrelated stdlib lines).
- Disabling ASLR (`setarch aarch64 -R`) makes behavior **100% deterministic** across repeated runs, and `strace` reveals that failing runs occur precisely when Linux places subsequent `mmap(65536)` heap slabs at addresses **above** the 256 MiB bump arena (`0xffffa7411000 > 0xffff97400000 + 0x10000000`), whereas passing runs place them **below** (`0xffff8b9f0000 < 0xffff8ba00000`).

## 2. Context

Discovered during the full 33-group `./run_tests.sh full` run on `quizzman` (`linux-arm64`, `804/1077 PASS`, `273 FAIL`, including `65` occurrences of `2 bytes after preprocess` scattered across nearly every group). This is a **critical `linux-arm64` runtime/allocator defect**, completely unrelated to operator precedence `v3.11.0`.

## 3. Expected Behavior

`virc` on `linux-arm64` must be 100% deterministic under default kernel ASLR regardless of whether subsequent `mmap` heap slabs are mapped at addresses lower or higher than the initial 256 MiB bump-arena reservation (`x28`).

## 4. Actual Behavior

- `6/30` runs of `./bin/virc tests/vri/test_reassign.vri -o /tmp/tr` output `virc: 2 bytes after preprocess` and fail compilation.
- Repeated runs of `./bin/virc -j 1 tests/virgex_date.vri -o /tmp/vd` randomly alternate between `0`, `1`, `3`, and `9` semantic errors.
- Full test suite on `quizzman` suffers `273/1077` failures (`65` direct `2 bytes after preprocess` truncations plus widespread cascading semantic/contract failures).

## 5. Reproduction

On a `linux-arm64` host with ASLR enabled (`quizzman`):
```sh
cd /root/work/Vir-3.0
for i in $(seq 1 30); do
  ./bin/virc tests/vri/test_reassign.vri -o /tmp/tr 2>&1 | grep "after preprocess"
done | sort | uniq -c
# Observed: 6 "2 bytes after preprocess", 24 "68 bytes after preprocess"

for i in 1 2 3 4 5; do
  ./bin/virc -j 1 tests/virgex_date.vri -o /tmp/vd 2>&1 | grep -E "error\(s\)|done!"
done
# Observed: non-deterministic 0 / 1 / 3 / 9 errors; 100% deterministic under `setarch aarch64 -R`.
```

## 6. Evidence

- `CONFIRMED` (`quizzman`, `virc 2026.2.95` `linux-arm64`):
  - `strace` of **passing** run (`68 bytes after preprocess`):
    - Bump arena `mmap(268435456) = 0xffff8ba00000`
    - Subsequent slab `mmap(65536) = 0xffff8b9f0000` (`< 0xffff8ba00000`)
  - `strace` of **failing** run (`2 bytes after preprocess`):
    - Bump arena `mmap(268435456) = 0xffff97400000` (end `0xffffa7400000`)
    - Subsequent slab `mmap(65536) = 0xffffa7411000` (`> 0xffffa7400000`)
    - Subsequent slab `mmap(65536) = 0xffffa7401000` (`> 0xffffa7400000`)
- `CONFIRMED`: Disabling ASLR via `setarch aarch64 -R` removes all run-to-run nondeterminism (`5/5` identical results).
- `OBSERVED`: `./run_tests.sh full` on `quizzman` hit `65` instances of `2 bytes after preprocess` across 33 groups (`804/1077 PASS`, `273 FAIL`).

## 7. Scope

### Affected
- `compiler/src/rt/alloc/` (`mmap_core.vri`, `promote.vri`, `rt_bump_*`, or `vir_alloc` / `fat_str` / `hash_table` pointer-range checks).
- `compiler/src/backend/mc_encoder_arm64/finalize.vri` (Linux ARM64 `x28` bump-arena header initialization and `rt_promote_graph` bounds).
- `linux-arm64` target (and potentially `linux-x86_64` / `linux-riscv64` if the same pointer-bound comparison is shared).

### Not affected
- `macos-arm64` (where `mmap` allocates monotonically from low addresses in a narrower VA region and did not reproduce the `2 bytes after preprocess` flake).

## 8. Impact

Renders `virc` on `linux-arm64` unreliable under standard Linux ASLR, blocking clean full-suite verification and benchmarking on Linux ARM64 servers (`quizzman`).

## 9. Preliminary Analysis

- `HYPOTHESIS`: Because failure correlates 100% with subsequent `mmap(65536)` slabs landing **above** `arena_base + 256 MiB`, some allocator/promotion/string-buffer/reclaim routine compares `ptr >= arena_base` or `ptr >= mark` without upper-bounding against `arena_end` (or `arena_top` in `rt_promote_graph` / `rt_bump_reclaim_os_pages` / `fat_str` / `sb_append` corrupts or reclaims a heap slab located above `arena_base`), OR `linux-arm64` `mmap` flag / `madvise(MADV_DONTNEED)` / `rt_hdr[24]` permanent-heap watermark overlaps a kernel-assigned slab right above `0xffffa7400000`.

## 10. Acceptance Criteria

- [x] Root cause of the ASLR-dependent `mmap > arena_base + 256 MiB` corruption is identified and fixed in the runtime/allocator/backend.
- [x] `30/30` runs of `./bin/virc tests/vri/test_reassign.vri` report `68 bytes after preprocess` and `10/10` runs of `./bin/virc tests/virgex_date.vri` compile cleanly with `0` errors under default Linux ASLR on `quizzman`.
- [x] `linux-arm64` self-host bootstrap (`Stage 2 == Stage 3`) succeeds bit-exact natively on `quizzman` and `./run_tests.sh full` exhibits zero ASLR flakes.

## 11. Related Papers

### Issues
- None linked yet.

### Plans
- `VIRC-PLN-0156` — Implementation plan (`COMPLETED`).

### Reports
- `VIRC-RPT-0186` — Verification report (`ACCEPTED`, `READY_FOR_CLOSE`).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-21 | Opened `VIRC-ISS-0177` from `quizzman` (`linux-arm64`) full test sweep with `strace` and `setarch -R` ASLR proof on `virc 2026.2.95`. |
| 2026-12-21 | Linked VIRC-PLN-0156 |
| 2026-12-21 | Linked VIRC-RPT-0186 |
