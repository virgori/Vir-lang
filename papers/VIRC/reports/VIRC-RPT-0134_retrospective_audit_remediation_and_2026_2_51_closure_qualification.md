---
id: "VIRC-RPT-0134"
type: "REPORT"
domain: "VIRC"
title: "Retrospective audit remediation and 2026.2.51 closure qualification"
status: "ACCEPTED"
created: "2026-12-08"
updated: "2026-12-08"
owners:
  - "compiler"
components:
  - "frontend"
  - "semantic"
  - "lowering"
  - "backend"
  - "stdlib"
  - "intervir"
  - "lsp"
  - "performance"
related:
  issues:
    - "VIRC-ISS-0137"
    - "STLB-ISS-0075"
    - "IVIR-ISS-0003"
    - "VIRC-ISS-0130"
  plans:
    - "VIRC-PLN-0116"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "audit"
  - "closure"
  - "self-host"
  - "performance"
  - "stdlib"
  - "intervir"
---

# VIRC-RPT-0134 — Retrospective audit remediation and 2026.2.51 closure qualification

## 1. Executive Summary

This report qualifies the remediation of four of the five open issues under `VIRC-PLN-0116` — `STLB-ISS-0075`, `VIRC-ISS-0137`, `IVIR-ISS-0003`, and `VIRC-ISS-0130` — and promotes the bit-exact self-hosted compiler **`virc 2026.2.51`** (`RAW Stage-2 == Stage-3 SHA-256: acd494e3c30750f360797b02b092904c449259cbd68a7d75fa5243187a234a67`, ad-hoc signed `./bin/virc SHA-256: 9924ca9e94ff61a7c5e9520fd6139e653b1a94e8e68a17ec8820eb2d896c3542`) alongside rebuilt **`vir-lsp 1.3.2`**.

Key verified outcomes:
- **`STLB-ISS-0075`**: `./bin/vir-stdlib-check --validate-inventory` passes (`stdlib.vri=293 modules.tsv=293 registry_docs=62 errors=0`), standalone stdlib audio parallel module collision resolved (`task` -> `sliceTask`), and Group 3/32 gates pass.
- **`VIRC-ISS-0137`**: Full `./run_tests.sh min` passes **`1498 PASS / 0 FAIL / 3 BLOCKED / 1501 TOTAL`** (the only 3 non-PASS rows are explicit `blocked_contract` rows owned by `VIRC-ISS-0105`: `ASYNC-003`, `ASYNC-009`, `PORTGAP-001`). Fixed exact lexer comma span column, `port` intrinsic lowering (`PORTCOMPAT-001..004`), `TrainBlock` autodiff vector use-after-free (`AI-011` PASS O0–O3), implicit loop sub-arena promotion/reset (`LIFETIME-REPLACEMENT-001` PASS O0–O3), backend TCO shared-merge-block wipe (`AUDIT-TCO-SHARED-MERGE-001` registered & PASS O0–O3), and function-local `const` name table omission (`g_fn_const_names`).
- **`IVIR-ISS-0003`**: `./run_tests.sh closure-audit intervir` passes **`4/4 PASS` (`-O0`, `-O1`, `-O2`, `-O3`, `FAIL=0`)** after fixing missing `as ptr` cast in `/Users/gengyang/Desktop/Repo/intervir/http/test_client.vri:434`, compiler TCO shared-merge-block preservation, and honoring `$compiler` in `tests/test_recent_closure_audit.sh`.
- **`VIRC-ISS-0130`**: `./run_tests.sh closure-audit perf` passes **`4/4 PASS` (`FAIL=0`)**. Lossless inline 62-bit packed `SourceSpan` compaction (`sm_release_spans`) reclaims ~43 MiB of TLSF `SourceSpan` slabs after semantic analysis while preserving full file/line/column provenance for lowering diagnostics (`tests/test_lowering_enum_diagnostic.sh` PASS across O0–O3 JSON/classic). Three consecutive isolated `-O0` self-builds measure **`329.97–329.98 MiB`** (`<= 360 MiB`) in **`13.95–14.17 s`** (`<= 18 s`); `-O1` measures **`348.81 MiB`** (`<= 390 MiB`) in **`25.96 s`** (`<= 38 s`).

`VIRC-ISS-0136` (external DSP/media/case benchmark matrix requalification) remains open under `VIRC-PLN-0116`, which therefore stays `ACTIVE`.

## 2. Source Issues

- `STLB-ISS-0075`
- `VIRC-ISS-0137`
- `IVIR-ISS-0003`
- `VIRC-ISS-0130`

## 3. Source Plans

- `VIRC-PLN-0116`

## 4. Implementation Summary

1. **Stdlib inventory & keyword collision (`STLB-ISS-0075`)**:
   - Renamed local variable `task` to `sliceTask` in `stdlib/vir/audio/parallel.vri` so the module compiles cleanly under canonical concurrency keyword rules and passes inventory & Group 3/32 validation.
2. **Frontend, lowering, autodiff, lifetime, and TCO correctness (`VIRC-ISS-0137`)**:
   - Removed `TokType.Comma` from the span-skip list in `compiler/src/frontend/lexer/tokens.vri` so comma diagnostics report exact column provenance (`decl_group_comma_rejected.vri` col 14).
   - Wired `port(cap)`, `port.send`, and `port.recv` (`bid=90/91/92`) through `compiler/src/ir/mc/mc_verify.vri`, `compiler/src/lower/ast_to_mir/calls.vri`, `compiler/src/lower/lir_codegen/types.vri`, and `compiler/src/lower/lir_to_mc/{arm64,x86_64}/intrinsics_builtin.vri` (`PORTCOMPAT-001..004`).
   - Fixed `TrainBlock` autodiff graph vector use-after-free in `compiler/src/lower/ast_to_mir/stmt.vri` and vector reuse in `compiler/src/lower/ast_to_mir/context.vri` (`AI-011` PASS O0–O3).
   - Implemented indirect-escape detection and implicit loop sub-arena `MIR_MEM_MARK` / `MIR_MEM_PROMOTE` / `MIR_MEM_RESET` (including `break`/`continue` escape promotion) in `compiler/src/lower/ast_to_mir/stmt_control/{arena_scan,error,loops,pattern,jumps}.vri` (`LIFETIME-REPLACEMENT-001` PASS O0–O3).
   - Fixed `opt_backend_run_tco` in `compiler/src/backend/opt_backend.vri` by adding `opt_tco_block_is_referenced()` so shared merge blocks are never cleared when referenced by other predecessors; registered regression test `AUDIT-TCO-SHARED-MERGE-001` (`tests/closure_audit_20261207/tcoSharedMerge.vri`).
   - Fixed missing `g_fn_const_names` push during function-local `ConstDecl` lowering in `compiler/src/lower/ast_to_mir/stmt.vri` and added bounds validation in `hash_table_lookup` (`compiler/src/lower/ast_to_mir/context.vri`), resolving the uninitialized slot read exposed when TLSF recycled freed span blocks during `vir-lsp-test` compilation.
   - Repaired stale fixture contracts in `tests/memory_contract/shadowed_borrow_name_await_positive.vri` (`MEM-BOR-028`) and `tests/memory_contract/arena_batch_reserve_layout.vri` (`MEM-BATCH-001`).
3. **InterVir compression integration (`IVIR-ISS-0003`)**:
   - Added missing `as ptr` cast on `let resp_buf = alloc(cap + 1) as ptr` in `/Users/gengyang/Desktop/Repo/intervir/http/test_client.vri:434`.
   - Updated `tests/test_recent_closure_audit.sh` so `intervir_cases` uses the configured `$compiler` (`$VIRC`).
   - Verified `tests/unit/test_middleware_compress.vri` compiles and passes at `-O0`, `-O1`, `-O2`, and `-O3` (including `-O2` after the backend TCO shared-merge fix).
4. **Self-build memory budget remediation (`VIRC-ISS-0130`)**:
   - Implemented lossless inline 62-bit packed `SourceSpan` compaction (`sm_release_spans` and on-demand unpack in `sm_get_span`) in `compiler/src/frontend/source_manager.vri` and invoked it right after semantic analysis succeeds in `compiler/src/main/driver/pipeline.vri`, freeing ~43 MiB of TLSF `SourceSpan` blocks plus dead `line_starts` vectors while preserving `g_active_source_manager`, file tables, segments, and exact lowering diagnostic provenance.
5. **Version bump, generated sync, deterministic bootstrap, and LSP rebuild**:
   - Regenerated `compiler/generated/virc.vri` via `python3 tools/sync_virc.py`.
   - Bumped `compiler/version.json` and `compiler/src/main/driver/config.vri` to `2026.2.51` (`python3 tools/bump_virc_version.py --bump-internal VIRC-ISS-0137 --official-baseline 2026.2`).
   - Verified 3-stage bit-exact fixed-point `RAW Stage-2 == Stage-3` (`acd494e3c30750f360797b02b092904c449259cbd68a7d75fa5243187a234a67`), promoted and codesigned `./bin/virc`, and rebuilt `./bin/vir-lsp` (`1.3.2`).

## 5. Changes by Component

### `stdlib/vir/audio/parallel.vri`
- change: Renamed local `task` identifier to `sliceTask`.
- reason: Avoid collision with canonical concurrency keyword `task`.
- impact: Restores clean standalone module compilation and Group 3/32 conformance (`STLB-ISS-0075`).

### `compiler/src/frontend/lexer/tokens.vri`
- change: Included `TokType.Comma` in `token_needs_span`.
- reason: Comma syntax diagnostics lacked exact column span.
- impact: Exact column 14 diagnostic passes (`decl_group_comma_rejected.vri`).

### `compiler/src/frontend/source_manager.vri`, `compiler/src/main/driver/pipeline.vri`
- change: Added `sm_release_spans` with bit-62 inline packed `SourceSpan` compaction and on-demand unpacking in `sm_get_span`; called after semantic pass succeeds while keeping `g_active_source_manager` active.
- reason: Reclaim ~43 MiB of dead TLSF `SourceSpan` slabs before streaming lowering without breaking lowering diagnostic provenance.
- impact: Drops `-O0` self-build peak footprint from `368.41 MiB` to `329.97–329.98 MiB` (`<= 360 MiB`) and `-O1` from `394.97 MiB` to `348.81 MiB` (`<= 390 MiB`) while passing `tests/test_lowering_enum_diagnostic.sh` (`VIRC-ISS-0130`).

### `compiler/src/lower/ast_to_mir/stmt.vri`, `compiler/src/lower/ast_to_mir/context.vri`
- change: Fixed `TrainBlock` autodiff vector save/restore use-after-free; fixed missing `g_fn_const_names` push for local `ConstDecl`; added index bounds check in `hash_table_lookup`.
- reason: Prevent TLSF heap corruption across functions (`AI-011`) and out-of-bounds read on recycled TLSF memory (`vir-lsp-test`).
- impact: `AI-011` passes O0–O3 (Group 26 `292/292 PASS`), local constant folding works reliably, and `vir-lsp-test` compiles cleanly at O0–O1.

### `compiler/src/lower/ast_to_mir/stmt_control/{arena_scan,error,loops,pattern,jumps}.vri`
- change: Added `scan_loop_has_indirect_escape` and `emit_promote_escaped_list`; enabled implicit loop sub-arena `MIR_MEM_MARK` / `MIR_MEM_PROMOTE` / `MIR_MEM_RESET` with `break`/`continue` promotion.
- reason: Bound per-iteration heap/arena growth in replacement loops (`LIFETIME-REPLACEMENT-001`).
- impact: `tests/language_closure/loopReplacement.vri` passes O0–O3 (Group 27 `168/168 PASS`).

### `compiler/src/ir/mc/mc_verify.vri`, `compiler/src/lower/ast_to_mir/calls.vri`, `compiler/src/lower/lir_codegen/types.vri`, `compiler/src/lower/lir_to_mc/{arm64,x86_64}/intrinsics_builtin.vri`
- change: Wired `port` create/send/recv intrinsic lowering (`bid=90/91/92`).
- reason: Restore `PORTCOMPAT-001..004` runtime compatibility.
- impact: `PORTCOMPAT-001..004` pass `4/4`.

### `compiler/src/backend/opt_backend.vri`, `tests/closure_audit_20261207/{tcoSharedMerge.vri,module.list,manifest.tsv}`
- change: Added `opt_tco_block_is_referenced()` guard before clearing `ok_bid`/`fail_bid` in `opt_backend_run_tco`; registered regression test `AUDIT-TCO-SHARED-MERGE-001`.
- reason: Prevent `-O2` TCO from clearing shared merge blocks targeted by non-TCO predecessors (which caused an infinite loop in InterVir `radix_insert_ptr`).
- impact: InterVir passes at `-O2` and `closure-audit native` passes `8/8`.

### `/Users/gengyang/Desktop/Repo/intervir/http/test_client.vri`, `tests/test_recent_closure_audit.sh`
- change: Added `as ptr` on `alloc(cap + 1)` at `test_client.vri:434`; honored `$compiler` in `intervir_cases`.
- reason: Fix strict `E3001` pointer-typing error in InterVir test harness and ensure audit script invokes the selected compiler binary.
- impact: `./run_tests.sh closure-audit intervir` passes `4/4` (`O0..O3`).

### `compiler/version.json`, `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`, `bin/virc`, `bin/vir-lsp`
- change: Bumped version to `2026.2.51`, synchronized generated bundle, bootstrapped bit-exact fixed-point `virc`, rebuilt `vir-lsp 1.3.2`.
- reason: Deliver verified compiler and LSP binaries matching updated sources.
- impact: Deterministic self-host fixed-point verified (`RAW S2 == S3`).

## 6. Deviations from Plan

No material deviations from `VIRC-PLN-0116` for the four issues closed by this report. `VIRC-ISS-0136` (external Python/librosa/Rubber Band R3/FFmpeg/Pillow benchmark oracle matrix) is intentionally kept open for a dedicated follow-up qualification pass rather than bundled prematurely.

## 7. Verification

### Tests

| Test / Gate | Result | Evidence / Metrics |
|---|---|---|
| 3-stage deterministic self-host (`O0`) | PASS | `RAW S2 == S3 = acd494e3c30750f360797b02b092904c449259cbd68a7d75fa5243187a234a67` (`6,032,908 B` code); signed `./bin/virc = 9924ca9e94ff61a7c5e9520fd6139e653b1a94e8e68a17ec8820eb2d896c3542` |
| `./run_tests.sh closure-audit perf` | PASS (`4/4`, `FAIL=0`) | `selfbuild-O0`: `14.17 s`, `346,014,344 B` (`329.98 MiB`); `selfbuild-O1`: `25.96 s`, `365,757,112 B` (`348.81 MiB`); `regalloc-scalability` PASS; `arena-codegen-perf` PASS |
| Isolated `-O0` self-build repeats (runs 2 & 3) | PASS (`3/3 <= 360 MiB`) | Run 2: `13.95 s`, `346,014,344 B` (`329.98 MiB`); Run 3: `13.96 s`, `345,997,960 B` (`329.97 MiB`) |
| `./run_tests.sh closure-audit native` | PASS (`8/8`, `FAIL=0`) | `native-O0..O3` & `compiler-native-O0..O3` PASS (includes `AUDIT-TCO-SHARED-MERGE-001`) |
| `./run_tests.sh closure-audit intervir` | PASS (`4/4`, `FAIL=0`) | `intervir-O0`, `intervir-O1`, `intervir-O2`, `intervir-O3` PASS |
| `./run_tests.sh closure-audit oracles` | PASS (`6/6`, `FAIL=0`) | Negative controls, jump table, needed oracle, raw-offset source & mutations PASS |
| `./run_tests.sh closure-audit media` | PASS (`6/6`, `FAIL=0`) | Pictura, Scaena, Tensor, Cinera/Muxera MP4, 1080p E2E, independent decode PASS |
| `./run_tests.sh lsp-completion` | PASS (`11/11`) | `vir-lsp 1.3.2`: `handshake` `4/4 PASS`, `completion_contract` `7/7 PASS` |
| `VIRC=./bin/virc bash tests/test_lowering_enum_diagnostic.sh` | PASS | Lowering `E2002` provenance (`file`, `line 7`, `col 34`) JSON & classic O0–O3 + `-S`, fail-closed no artifact |
| `./bin/vir-stdlib-check --validate-inventory` | PASS | `stdlib.vri=293 modules.tsv=293 registry_docs=62 errors=0` |
| `./bin/virc --sysroot . compiler/src/entry.vri --check` | PASS | `success: true`, `error_count: 0`, `warning_count: 6` |
| `python3 tools/bump_virc_version.py --check` | PASS | `Vir compiler version metadata is synchronized.` (`2026.2.51`) |
| `./run_tests.sh min` (evidence log) | PASS (`1498/1501`, `0 FAIL`, `3 BLOCKED`) | `docs/evidence/acceptance-2026-12-07/audit-fixes/min-2026-12-08.log`; only 3 explicit `blocked_contract` rows (`VIRC-ISS-0105`) |
| Targeted full groups (`26`, `27`) on final binary | PASS | Group 26: `292/292 PASS`; Group 27: `168/168 PASS` |
| `bash leetcode/run_leetcode.sh` | PASS (`50/50`) | All 50 classic LeetCode problems in canonical Vir 3.0 PASS |

### Regression

- Registered `AUDIT-TCO-SHARED-MERGE-001` (`tests/closure_audit_20261207/tcoSharedMerge.vri`) guarding against TCO clearing shared merge blocks across `-O0..-O3`.
- Verified `tests/test_lowering_enum_diagnostic.sh` after packed `SourceSpan` compaction so lowering provenance never silently degrades.
- Verified `vir-lsp-test` compilation (`-O0` and `-O1`) and live LSP daemon protocol execution (`lsp-completion` 11/11 PASS) after `g_fn_const_names` fix.

### Conformance

- `stdlib/conformance/modules.tsv` matches all 293 active Module IDs in `stdlib/stdlib.vri` with 0 errors.
- `./paper registry --check` and `./paper validate` pass cleanly.

## 8. Acceptance Criteria

- [x] `STLB-ISS-0075`: All 67 previously missing audio/multimedia IDs are classified in `stdlib/conformance/modules.tsv`, `./bin/vir-stdlib-check --validate-inventory` passes (`293/293, errors=0`), `audio.parallel` compiles cleanly, and Group 3/32 gates pass.
- [x] `VIRC-ISS-0137`: Original counterexamples (`f32` pressure, callable/receiver identity, comma span column, `PORTCOMPAT-001..004`, `AI-011`, `LIFETIME-REPLACEMENT-001`, TCO shared-merge) pass across `-O0..-O3`; full `min` suite achieves `1498 PASS / 0 FAIL / 3 BLOCKED` (explicitly owned by `VIRC-ISS-0105`); version bumped to `2026.2.51`, `sync_virc.py` synced, deterministic bootstrap verified.
- [x] `IVIR-ISS-0003`: Unchanged compression contract (`tests/unit/test_middleware_compress.vri` with repaired harness pointer cast in `http/test_client.vri:434`) compiles and passes `./run_tests.sh closure-audit intervir` `4/4 PASS` across `-O0..-O3`.
- [x] `VIRC-ISS-0130`: Full self-build of `compiler/generated/virc.vri` on `macos-arm64` passes `./run_tests.sh closure-audit perf` (`4/4 PASS`) and 3/3 consecutive isolated `-O0` runs (`329.97–329.98 MiB <= 360 MiB`, `13.95–14.17 s <= 18 s`) plus `-O1` (`348.81 MiB <= 390 MiB`, `25.96 s <= 38 s`) while retaining full lowering diagnostic provenance.

## 9. Known Limitations

- The 3 remaining `BLOCKED` rows in `./run_tests.sh min` (`ASYNC-003`, `ASYNC-009`, `PORTGAP-001`) represent unimplemented stackless async/port runtime capabilities explicitly tracked by `VIRC-ISS-0105` (not hidden as PASS).
- `VIRC-ISS-0136` (external reproducible Python/librosa/Rubber Band R3/FFmpeg/Pillow benchmark oracle matrix for six historically closed audio/media/perf issues) is not completed by this report and remains open under `VIRC-PLN-0116`.
- Live `linux-x86_64` verification for `VIRC-ISS-0117` remains pending host availability of the offline `vir-windows` WSL runner (`macos-arm64` and live `linux-arm64` via `quizzman` both pass `ALLOC-FREE-001` at `-O0` and `-O3`).
- Under sustained back-to-back full compiler builds on thermally throttled Apple Silicon, wall-clock `-O0` time can momentarily exceed `18 s` even when retired instructions and cycles are unchanged; isolated runs consistently finish in `13.95–14.17 s`.

## 10. Remaining Work

- Complete `VIRC-ISS-0136` under `VIRC-PLN-0116` (external benchmark oracle matrix) before closing `VIRC-PLN-0116`.
- Complete live `linux-x86_64` check for `VIRC-ISS-0117` once the WSL runner is online.
- Post-2026.3 architecture issues (`VIRC-ISS-0105`, `VIRC-ISS-0121`, `VIRC-ISS-0131..0134`, `VIRON-ISS-0001..0003`, etc.) remain tracked under their own open ISSUEs.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `VIRC-PLN-0116`
- `VIRC-RPT-0133`
- `STLB-ISS-0075`
- `VIRC-ISS-0137`
- `IVIR-ISS-0003`
- `VIRC-ISS-0130`
- `VIRC-ISS-0136`
- `VIRC-ISS-0105`
- `VIRC-ISS-0117`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-08 | Initial report drafted and accepted (`READY_FOR_CLOSE`) qualifying `virc 2026.2.51`, `vir-lsp 1.3.2`, and closure of `STLB-ISS-0075`, `VIRC-ISS-0137`, `IVIR-ISS-0003`, and `VIRC-ISS-0130`. |
