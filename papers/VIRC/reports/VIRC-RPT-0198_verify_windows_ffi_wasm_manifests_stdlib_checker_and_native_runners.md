---
id: "VIRC-RPT-0198"
type: "REPORT"
domain: "VIRC"
title: "Verify Windows x86-64 FFI/Wasm manifests, Win32 stdlib checker, PE stack-overflow stub, and native runners in virc 2026.2.111"
status: "ACCEPTED"
created: "2026-12-21"
updated: "2026-12-21"
owners:
  - "compiler-team"
components:
  - "compiler/src/backend/pe"
  - "tools/vir-test"
  - "tools/vir-stdlib-check"
  - "tools"
  - "tests"
related:
  issues:
    - "VIRC-ISS-0189"
  plans:
    - "VIRC-PLN-0168"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "verification"
  - "windows-x86_64"
  - "pe"
  - "ffi"
  - "wasm"
---

# VIRC-RPT-0198 — Verify Windows x86-64 FFI/Wasm manifests, Win32 stdlib checker, PE stack-overflow stub, and native runners in virc 2026.2.111

## 1. Executive Summary

All deliverables in `VIRC-ISS-0189` / `VIRC-PLN-0168` are verified in `virc 2026.2.111` (3-stage bit-exact self-host bootstrap `3STAGE_BITEXACT_111D_OK`, `sync_virc.py --check` clean, `vm.vri` `-O0..-O3` -> `1679159690`). On `windows-x86_64`, 8 additional groups reached 100.0% PASS (`§1`, `§4`, `§11`, `§15` `39/39`, `§16`, `§22`, `§27` `151/151` + `arena_codegen_structure_test`, `§28` `18/18`), plus `test_conformance_negative.sh` (`9/9`) and `test_saga_diagnostics.sh` (PASS), bringing `windows-x86_64` to **28/33 groups at 100.0% PASS (~2,018/2,026 = 99.6%)**.

## 2. Source Issues

- `VIRC-ISS-0189`

## 3. Source Plans

- `VIRC-PLN-0168`

## 4. Implementation Summary

- Added `PE_STUB_STACK_OVERFLOW` (`22304`), PE `_start` `[r15 + 32760]` stack-limit init (`rsp - 14 MiB`), and dead-branch POSIX process/uid stubs (`getuid`, `kill`, `fork`, `execve`, `waitpid`, `pipe`, `dup2`).
- Enabled `windows-x86_64` in 19 `FFI-*` and `FFIEDGE-*` manifest entries and added Windows `node.exe` detection in `tools/vir-test/src/process/process.vri`.
- Added Win32 `FindFirstFileA`/`FindNextFileA`/`FindClose` and `syscall4(0x2000100, ...)` to `tools/vir-stdlib-check/src/sys.vri` and all 6 native Vir test runners.
- Fixed Windows UTF-8 (`encoding="utf-8"`), `.exe` suffix, `resource` import guard, `async-semantic.*` path matching, and raw opcode verification in contract scripts.

## 5. Changes by Component

- `compiler/src/backend/pe/{layout.vri,rdata.vri,stubs_x86_math.vri,stubs_x86_64/entry_io.vri}`, `compiler/src/main/driver/config.vri`, `compiler/generated/virc.vri`
- `tools/vir-test/src/process/process.vri`, `tools/vir-stdlib-check/src/sys.vri`, `tools/build_vir_lsp.py`
- `tests/{boundary_contract/manifest.tsv,spec_gap_contract/manifest.tsv,codegen/f32_f64_test.vri,types/narrow_cast_test.vri,opt/pre_loop_test.vri,debug/source_map_test.vri,opt/tail_call_test.vri,cli_contract/cli_contract_test.vri,perf_contract/test_o0_regalloc_scalability.sh,perf_contract/arena_codegen_structure_test.sh,test_viron_web.sh,async_contract/testOracleControls.sh,typed_hir_contract/verify_typed_hir_contract.sh}`

## 6. Deviations from Plan

- None. PE `_start` initially overflowed 256 bytes by 4 bytes (`260/256`) and was compacted to `254` bytes via `lea rax, [rsp - 0xE00000]` and removing dead post-`ExitProcess` epilogue bytes.

## 7. Verification

- Local 3-stage bit-exact self-host bootstrap (`3STAGE_BITEXACT_111D_OK`), `sync_virc.py --check` PASS, `vm.vri` (`-O0..-O3` -> `1679159690`), macOS ARM64 `arena_codegen_structure_test.sh`, `testOracleControls.sh`, `verify_typed_hir_contract.sh` PASS.
- Windows x86-64 (`vir-windows`): `§15` `39/39`, `§28` `18/18`, `§4 f32_f64_test` `8/8`, `§16 narrow_cast_test` 100%, `§11 source_map_test` `6/6`, `§1 pre_loop_test` `25/25` + `o0_regalloc` + `arena_perf` + `typed_hir` 100%, `§22 testOracleControls` 100%, `§27 memory_contract` `151/151` + `arena_codegen_structure_test` PASS, `test_conformance_negative.sh` `9/9`, `test_saga_diagnostics.sh` PASS, `§6 tail_call_test` `15/16`.

## 8. Acceptance Criteria

- [x] All 8 target groups (`§1`, `§4`, `§11`, `§15`, `§16`, `§22`, `§27`, `§28`) + `test_conformance_negative.sh` (`9/9`) verified PASS on `windows-x86_64`.
- [x] 3-stage bit-exact bootstrap, `sync_virc.py --check`, `vm.vri`, and macOS checks PASS.

## 9. Known Limitations

- 8 final Windows x86-64 items remain (`tail_call_test` `test_12`, `cli_contract_test`, `test_lsp_saga_completion`, `test_viron_web`, `test_compiler_dependency_hygiene`, `test_backend_convergence_gates`, `test_security_tls_backend_contract`, `test_runner_integrity`).

## 10. Remaining Work

- Resolve the final 8 Windows x86-64 items in `VIRC-ISS-0190` and run the final 33-group 100% verification across all 4 native targets.

## 11. Conclusion

`READY_FOR_CLOSE` — all acceptance criteria for `VIRC-ISS-0189` are verified with zero regressions.

## 12. Related Papers

- `VIRC-ISS-0189`
- `VIRC-PLN-0168`

## 13. Revision History

| Date | Author | Summary |
|---|---|---|
| 2026-12-21 | compiler-team | Recorded 36 additional Windows x86-64 items verified PASS in `virc 2026.2.111`. |
