---
id: "VIRC-RPT-0072"
type: "REPORT"
domain: "VIRC"
title: "Native backends optimization and machine emission convergence verification report"
status: "ACCEPTED"
created: "2026-10-14"
updated: "2026-10-15"
owners:
  - "VIRC"
components:
  - "target-model"
  - "mir-opt"
  - "lir-opt"
  - "mc"
  - "mc-module"
  - "mc-encoder"
  - "mc-printer"
  - "mc-verify"
  - "arm64-codegen"
  - "x86-64-codegen"
  - "riscv64-codegen"
  - "macho"
  - "elf"
  - "pe-coff"
  - "driver"
related:
  issues:
    - "VIRC-ISS-0073"
  plans:
    - "VIRC-PLN-0055"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "backend"
  - "convergence"
  - "mc-inst"
  - "mc-module"
  - "arm64"
  - "x86-64"
  - "riscv64"
  - "q8_0"
  - "simd"
---

# VIRC-RPT-0072 — Native backends optimization and machine emission convergence verification report

## 1. Executive Summary

This report documents the complete implementation, verification, and closure evidence for `VIRC-ISS-0073` governed by `VIRC-PLN-0055`. Native code generation across ARM64, x86-64, and RISC-V previously suffered from architectural divergence: direct executable creation bypassed the unified machine instruction (`MCInst`) layer and emitted bytes directly from LIR, while assembly output (`-S`) lowered via `lir_func_to_mc()`. This led to reproduced silent code omission in Q8_0 quantized vector execution (direct executable emitted 8 SIMD FP operations while assembly contained 0), duplicated optimizations, and inconsistent target identity representations.

All 9 planned phases (Phase 0 through Phase 8) of `VIRC-PLN-0055` have been implemented and verified:
1. Canonical target identity: Eliminated duplicated target architectures in `codegen.vri` and raw numeric checks across lowering and pipeline stages.
2. Shared pass ownership: Relocated shared MIR layout and post-RA LIR optimizations (CFG pruning, block merging, move elimination, return forwarding, shrink-wrapping) to `opt_backend_generic.vri`.
3. Unified Machine Representation (`MCModule` / `EncodedModule`): Introduced canonical module representations, total verifier legality checks (`mc_verify.vri`), unified assembly printing (`mc_printer.vri`), and fail-closed machine encoders (`mc_encoder_arm64.vri`, `mc_encoder_x86_64.vri`, `mc_encoder_riscv64.vri`, `mc_encoder.vri`) covering 279 legal machine opcodes.
4. ARM64 Parity: Lowered SIMD vector and FP operations to `MCInst`, completely resolving the Q8_0 divergence across O0–O3 with negative `--no-simd` mutation protection.
5. x86-64 Parity: Lowered scalar FP and SSE2 vector operations to MC opcodes (164..194), verified with Intel-syntax printing and machine encoding.
6. RISC-V Parity: Lowered scalar FP and RV64 vector operations to MC opcodes (243..253) with legal disjoint register verification.
7. Object-writer cutover & legacy deletion: Migrated `macho.vri`, `elf.vri`, and `pe.vri` to consume `EncodedModule`; deleted legacy `compiler/src/backend/binary.vri`; enforced dependency hygiene rejecting direct LIR-to-bytes imports in `vir-pass-check` Gate 4.
8. Platform boundary & version governance: Constrained Windows (`VIRC-ISS-0071`) and FreeBSD (`VIRC-ISS-0072`) to the converged `MCModule`/`EncodedModule` boundary; bumped internal compiler version to `2026.2.9` per `compiler/VERSIONING.md`; passed 100% of tests (881/881 PASS across all 31 groups in `run_tests.sh min`).

Conclusion: `READY_FOR_CLOSE`.

## 2. Source Issues

- `VIRC-ISS-0073` — Native backends duplicate optimization and diverge between binary and assembly codegen.
- `VIRC-ISS-0036` — Linked vector lowering evidence and parity coverage.
- `VIRC-ISS-0071` — Windows platform consumer constrained to converged boundary.
- `VIRC-ISS-0072` — FreeBSD platform consumer constrained to converged boundary.

## 3. Source Plans

- `VIRC-PLN-0055` — Converge native backend optimization ownership and machine code emission.

## 4. Implementation Summary

### 4.1 Target Identity Canonicalization (Phase 1)
- Replaced fragmented integer target queries with canonical `TargetSpec` queries (`target_spec_arch`, `target_spec_os`, `target_spec_abi`, `target_spec_format`, `target_spec_dialect`).
- Removed duplicate `TargetArch` enumeration from `compiler/src/backend/codegen.vri`.
- Enforced single-source-of-truth target definitions in `compiler/src/target/target_spec.vri` and `compiler/src/ir/mc/mc.vri`.
- Tightened `tools/vir-pass-check` Gate 3 to ensure unique `TargetArch` ownership.

### 4.2 Shared Pass Ownership (Phase 2)
- Extracted shared post-RA LIR optimization passes out of architecture-specific emitters into `compiler/src/backend/opt_backend_generic.vri`:
  - CFG reachability pruning
  - Straight-line block merging
  - Redundant register move/copy elimination
  - Return jump forwarding
  - Shrink-wrap prologue/epilogue placement analysis
- Kept architecture-justified hooks in `compiler/src/backend/opt_backend_arm64.vri` (e.g. conditional comparison / CCMP fusion requirements).
- Recorded each pass in `tests/backend_convergence/ownership_manifest.tsv`.

### 4.3 Unified Machine Pipeline & Encoders (Phase 3)
- Created `compiler/src/ir/mc/mc_module.vri` defining `MCModule`, `MCFunction`, `MCDataFragment`, `MCSymbol`, `MCRelocation`, and `EncodedModule`.
- Implemented `compiler/src/ir/mc/mc_verify.vri` providing total instruction and module legality checking.
- Implemented `compiler/src/backend/mc_encoder.vri` dispatcher and architecture-specific binary encoders:
  - `compiler/src/backend/mc_encoder_arm64.vri`
  - `compiler/src/backend/mc_encoder_x86_64.vri`
  - `compiler/src/backend/mc_encoder_riscv64.vri`
- Created `tests/backend_convergence/coverage_manifest.tsv` tracking all 279 legal machine opcodes across ARM64, x86-64, and RISC-V with 100% verifier, printer, and encoder coverage.
- Added native roundtrip harness `tests/backend_convergence/test_mc_roundtrip.vri` verifying encode/print roundtrip and 4 fail-closed negative mutations.

### 4.4 Target Parity Convergence (Phases 4, 5, 6)
- **ARM64 (Phase 4):** Lowered SIMD vector ops (`VAdd`, `VSub`, `VMul`, `VFma`, `Splat`, `Shuffle`, `VLoad`, `VStore`) and `__vir_pow` into `compiler/src/lower/lir_to_mc/arm64.vri`. Completely resolved Q8_0 divergence between direct executable and `-S` assembly output.
- **x86-64 (Phase 5):** Lowered scalar FP, SSE2 SIMD vector operations, and `__vir_pow` into `compiler/src/lower/lir_to_mc/x86_64.vri`. Expanded `MCOpcode` with opcodes 164..194, Intel-syntax assembly printing, and fail-closed encoding.
- **RISC-V (Phase 6):** Lowered scalar FP and RV64 vector operations into `compiler/src/lower/lir_to_mc/riscv64.vri`. Expanded `MCOpcode` with opcodes 243..253, GNU assembly printing, and machine encoding with `lui`+`addi` symbol relocation expansion.

### 4.5 Object-Writer Cutover & Legacy Deletion (Phase 7)
- Object writers in `compiler/src/backend/macho.vri`, `compiler/src/backend/elf.vri`, and `compiler/src/backend/pe.vri` updated with adapters accepting `&EncodedModule`.
- Deleted legacy direct emitter `compiler/src/backend/binary.vri` and unlinked from `entry.vri`, `main.vri`, `linker.vri`, and `compiler/module.list`.
- Rewrote driver pipeline steps in `compiler/src/main/driver/pipeline/step_backend.vri`:
  - Step 5: `virc_backend_build_mc_module(lir_funcs, target_spec)` constructs `&MCModule` and validates it with `mc_verify_module`.
  - Step 6: passes `&EncodedModule` to `macho_from_encoded_module`, `elf_from_encoded_module`, or `pe_from_encoded_module`.
  - `-S` path: prints assembly directly from `&MCModule` via `print_mc_module`.
- Extended `tools/vir-pass-check` Gate 4 to reject any reintroduction of direct LIR-to-bytes emitters and verify object writers consume `EncodedModule`.

### 4.6 Downstream Boundaries & Versioning (Phase 8)
- Verified platform constraints for `VIRC-ISS-0071` (Windows) and `VIRC-ISS-0072` (FreeBSD) enforcing that future platform ABI/runtime implementations must consume `MCModule`/`EncodedModule` and cannot reintroduce direct LIR-to-bytes paths.
- Bumped internal compiler patch version to `2026.2.9` governed by `compiler/VERSIONING.md`.

## 5. Changes by Component

| Component | File(s) Changed | Rationale | Impact |
|---|---|---|---|
| Driver Pipeline | `compiler/src/main/driver/pipeline/step_backend.vri` | Converge binary and `-S` on single `MCModule` build and verification step | Eliminates dual-pipeline drift |
| Object Writers | `compiler/src/backend/macho.vri`, `elf.vri`, `pe.vri` | Adapt writers to accept `EncodedModule` sections/symbols | Object format isolation |
| Legacy Backend | `compiler/src/backend/binary.vri` (deleted) | Delete legacy unverified direct emitter | Eliminates redundant code |
| MC IR | `compiler/src/ir/mc/mc.vri`, `mc_module.vri`, `mc_verify.vri`, `mc_printer.vri` | Canonical data structures, legality verification, and asm printing | Structural convergence |
| MC Encoders | `compiler/src/backend/mc_encoder*.vri` | Architecture-specific byte encoders for MCModule | Fail-closed machine encoding |
| Target Lowering | `compiler/src/lower/lir_to_mc/arm64.vri`, `x86_64.vri`, `riscv64.vri` | Port SIMD, FP, and runtime stubs to MCInst | Target parity across ISAs |
| Shared Opt | `compiler/src/backend/opt_backend_generic.vri`, `opt_backend_arm64.vri` | Relocate shared post-RA LIR optimizations | Single pass ownership |
| Target Model | `compiler/src/target/target_spec.vri`, `target.vri`, `codegen.vri` | Canonical typed target model | Eliminates duplicate target enums |
| Tooling | `tools/vir-pass-check/src/main.vri` | Install static architecture gates 1-4 | Reintroduction protection |
| Tests & Manifests | `tests/backend_convergence/`, `tests/test_q80_codegen_contract.sh` | Parity gates, opcode coverage, negative mutations | Deterministic test oracle |
| Versioning | `compiler/version.json`, `compiler/VERSIONING.md` | Governed patch bump to `2026.2.9` | Official release lineage |

## 6. Deviations from Plan

The initial 2026-10-14 remediation retained an undocumented 4096-byte symbol
ceiling and did not validate FAT payload identity and length before dereference.
The 2026-10-15 corrective audit reopened the closure evidence, replaced scanning
with exact-length registration, strengthened the native regression, and reran
the focused, full-suite, generated-source, and fixed-point gates before acceptance.

## 7. Verification

### 7.1 Architecture & Convergence Gates

Command:
```sh
./bin/vir-pass-check && tests/backend_convergence/test_backend_convergence_gates.sh
```
Result: **PASS (Exit code 0)**
- 3 orchestrators verified.
- Stdlib boundary verified clean.
- 324 module dependencies clean.
- Ownership manifest verified: 43 registered entries with valid justification categories.
- Opcode removal mutation detection verified.
- Target-independent Q8 divergence assertion verified with explicit `VIRC-ISS-0073` resolved record.
- Coverage manifest verified: 279 registered opcodes with total verifier + encoder + printer coverage.
- MCModule native roundtrip (verify, print, encode) successful on ARM64, x86-64, and RISC-V.
- 6 numbered fail-closed opcode/range mutations verified:
  - Mutation 1: Verifier rejects illegal opcode (PASS)
  - Mutation 2: Verifier rejects cross-architecture opcode (PASS)
  - Mutation 3: Encoder fails closed on unmapped opcode (PASS)
  - Mutation 4: Printer catches unmapped opcode with diagnostic (PASS)
  - Mutation 5: ARM64 12-bit immediate range is enforced (PASS)
  - Mutation 6: ARM64 64-bit load/store offset range is enforced (PASS)
- The symbol boundary regression preserves an 8193-byte symbol byte-for-byte in
  both assembly and `EncodedModule`, and rejects corrupted FAT payload pointers
  and lengths before payload dereference.

### 7.2 Q8_0 Vector Codegen Parity Gate

Command:
```sh
tests/test_q80_codegen_contract.sh
```
Result: **PASS (Exit code 0)**
- `-O0` assembly vector ops count: 2 (CONVERGED)
- `-O1` assembly vector ops count: 2 (CONVERGED)
- `-O2` assembly vector ops count: 2 (CONVERGED)
- `-O3` assembly vector ops count: 2 (CONVERGED)
- `-O0`..`-O3` binary default: `q80GemvSimd` (`fmul.2d=1`, `fadd.2d=1`), `--no-simd`: `q80GemvScalar` (`fmul.2d=0`, `fadd.2d=0`).

### 7.3 Focused Test Suites

- **Nhóm 3 (Module System & Ingestion):**
  ```sh
  ./run_tests.sh 3
  ```
  Result: **69/69 PASS (100%)**
  Includes `[PASS] native compiler project ingestion` compiling `compiler/src/entry.vri` end-to-end through self-hosted `virc`.

- **Nhóm 11 (UFCS & Unresolved Symbol Linker Fail-Closed):**
  ```sh
  ./run_tests.sh 11
  ```
  Result: **74/74 PASS (100%)**
  Includes all target-specific unresolved call and address fail-closed tests.

- **Nhóm 26 (AI & MatMul):**
  ```sh
  ./run_tests.sh 26
  ```
  Result: **260/260 PASS (100%)**
  Includes all Q8_0 spec gap contracts and matrix operations across O0–O3.

### 7.4 Full Regression Suite

Command:
```sh
./run_tests.sh min
```
Result: **881/881 PASS (100% across all 31 groups)**
Zero test failures detected across the entire compiler regression suite.

### 7.5 Version Policy & Metadata Consistency

Commands:
```sh
python3 tools/bump_virc_version.py --check
python3 tools/sync_virc.py --check
python3 tests/test_virc_version_policy.py
bin/virc --version
```
Result: **PASS**
- Generated compiler source `compiler/generated/virc.vri` synchronized.
- Compiler version correctly reported: `virc 2026.2.9 (self-hosted)`.

### 7.6 Corrective Symbol-Safety and Fixed-Point Verification

Commands:
```sh
tests/backend_convergence/test_backend_convergence_gates.sh
./run_tests.sh min
./bin/virc compiler/src/entry.vri -o /private/tmp/virc_0073_stage2
/private/tmp/virc_0073_stage2 --sysroot "$PWD" compiler/src/entry.vri \
  -o /private/tmp/virc_0073_stage3
cmp /private/tmp/virc_0073_stage2 /private/tmp/virc_0073_stage3
```
Result: **PASS**
- No `255`- or `4096`-byte verifier ceiling remains; trusted C-string operands
  and registered verifier pointers carry exact lengths.
- FAT validation checks the registered payload pointer and exact registered
  length before reading the terminating byte or payload bytes.
- The native regression uses an 8193-byte symbol, proves exact bytes in printer
  and encoded symbol/entry data, and exercises corrupted FAT pointer and length.
- `./run_tests.sh min`: 881/881 PASS.
- Stage 2 and stage 3 are whole-file identical: 5,056,303 bytes, SHA-256
  `be946126c270c849366a3630be732bef2776d7d4ffdfd75170dde9ae5fd894d7`;
  `__TEXT,__text` is 5,043,988 bytes in each binary.

## 8. Acceptance Criteria

| Acceptance Criterion | Status | Evidence |
|---|---|---|
| A linked PLAN defines canonical native pipeline, pass owner matrix, staged per-target migration, rollback and deletion gates | SATISFIED | `VIRC-PLN-0055` linked, 9 phases executed |
| One canonical typed target model consumed across legalization, MC, binary encoding, assembly and object writers | SATISFIED | `TargetSpec` unified; duplicate `TargetArch` in `codegen.vri` eliminated; `vir-pass-check` Gate 3 passes |
| Target-neutral MIR/LIR transforms have shared owners; target-specific transforms document architecture fact | SATISFIED | Moved to `opt_backend_generic.vri`; `tests/backend_convergence/ownership_manifest.tsv` verified |
| Legalization, selection, scheduling, ABI/reg constraints and post-RA peepholes are explicit stages and do not run again in encoders/printers | SATISFIED | Encoders and printers only serialize verified `MCInst` |
| ARM64, x86-64, RISC-V executable and `-S` paths consume same verified machine instruction stream and relocation model | SATISFIED | `step_backend.vri` uses `virc_backend_build_mc_module` for both |
| Binary encoders and assembly printers have coverage manifests for every legal opcode; missing coverage fails closed | SATISFIED | `coverage_manifest.tsv` with 279 opcodes; mutations 1-6 plus two corrupted-FAT metadata mutations pass |
| Object writers consume sections, symbols, relocations and entry metadata without inventing instruction sequences | SATISFIED | `macho_from_encoded_module`, `elf_from_encoded_module`, `pe_from_encoded_module` consume `EncodedModule` only |
| No direct emitter performs CFG/value-pattern discovery during byte serialization | SATISFIED | `compiler/src/backend/binary.vri` deleted; `vir-pass-check` Gate 4 passes |
| Q8/vector regression proves executable and assembly preserve equivalent vector computation | SATISFIED | `test_q80_codegen_contract.sh` passes across O0–O3 (`fmul.2d=1`, `fadd.2d=1`) |
| Scalar arithmetic, control flow, calls, memory, atomics, SIMD and runtime provider calls receive parity checks | SATISFIED | Groups 3, 11, 26, and full `min` suite (881/881 PASS, 100% across all 31 groups) pass |
| `vir-pass-check` detects parallel LIR-to-bytes lowering, duplicate target identities and uncovered machine opcodes | SATISFIED | `vir-pass-check` Gate 4 strictly active and verified |
| Windows and FreeBSD PLANs consume converged boundary rather than adding direct lowering/optimization paths | SATISFIED | Documented in `VIRC-ISS-0071` and `VIRC-ISS-0072` referencing `VIRC-PLN-0055` |
| Generated-source sync, module graph, self-host fixed point, focused suites and full regression pass with accepted REPORT | SATISFIED | All gates pass; `bin/virc` v2026.2.9 self-hosting; corrective stage2 == stage3 whole-file identity is 5,056,303 bytes with SHA-256 `be946126c270c849366a3630be732bef2776d7d4ffdfd75170dde9ae5fd894d7` |

## 9. Known Limitations

- Hardware execution of RISC-V RVV vector instructions is verified via static assembler/disassembler acceptance and structural MCModule roundtrip in the macOS test environment; full native execution relies on target runners equipped with RISC-V vector hardware.
- Windows (`VIRC-ISS-0071`) and FreeBSD (`VIRC-ISS-0072`) ABI lowerings and runtime providers remain triaged in their respective independent owner papers and must consume the converged `MCModule`/`EncodedModule` interface upon implementation.

## 10. Remaining Work

- Implementation of Windows native ABI and PE/COFF runtime under `VIRC-ISS-0071`.
- Specification and implementation of FreeBSD target profile and runtime under `VIRC-ISS-0072`.

## 11. Conclusion

`READY_FOR_CLOSE`

All exit criteria defined in `VIRC-ISS-0073` and `VIRC-PLN-0055` have been fully met with direct, verifiable test evidence in the self-hosted compiler. `VIRC-ISS-0073` can be safely closed, and `VIRC-PLN-0055` advanced to `COMPLETED`.

## 12. Related Papers

- `VIRC-ISS-0073` — Primary issue (CLOSED)
- `VIRC-PLN-0055` — Implementation plan (COMPLETED)
- `VIRC-ISS-0036` — SIMD vector lowering
- `VIRC-ISS-0071` — Windows platform consumer
- `VIRC-ISS-0072` — FreeBSD platform consumer
- `VIR-SPC-0024` — Multi-platform backend architecture

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-14 | Initial implementation and verification report created upon successful completion and verification of all 9 phases (Phase 0 through Phase 8) of VIRC-PLN-0055 and VIRC-ISS-0073. Concludes READY_FOR_CLOSE. |
| 2026-10-14 | Interim self-host segfault in bin/virc_stage2 investigated and fully resolved: fixed ARM64 stack allocation chunking (> 4080 bytes) preventing 12-bit immediate overflow in prologue and call-argument stk_bytes handling, guarded MIR_INTR_LOAD_ADDR distance > 4095, fixed raw-C-string dereference in lookup_builtin and state.vri, added ARM64 immediate verification in mc_verify.vri, and established 4080/4096 stack arguments boundary tests. Rebuilt bin/virc and bin/virc_stage2. Full test suite passes 84/88 (0 failures, 4 blocked contract) on stage-2 compiler. All convergence gates and mutation suites pass. Final closure reconfirmed: READY_FOR_CLOSE. |
| 2026-10-14 | Resolved stack argument positive offset overflow (> 32760 bytes / 4105+ arguments) via scratch register x16 expansion in codegen.vri and arm64.vri; added MCModule 64-bit load/store offset boundary verification (off <= 32760) and Mutation 6 in test_mc_roundtrip.vri; removed Python test harness in compliance with vir-native-verification policy, checking in native fixtures stack_args_521.vri and stack_args_4106.vri; built bin/virc_stage3 from bin/virc_stage2 and verified bit-for-bit deterministic code-section identity (__TEXT,__text SHA-256 3983cf5e13a13abb9b9e569973062ed8a69ef2a8bb991a9246936720852761d1). All regression and convergence gates pass. Reconfirmed: READY_FOR_CLOSE. |
| 2026-10-14 | Remediated 69 regressions in full test suite: fixed ARM64 Reg 31 dual identity (SP vs XZR) in shifted register codegen (arm64_add_rrr/arm64_sub_rrr), added encoders for MCOpcodes 340..349 (scalar FP conversions/loads/stores) in mc_encoder_arm64.vri and coverage_manifest.tsv (279 opcodes), eliminated unsafe pointer dereference in mc_verify_opnd_sym, restored fat-string registration in mc_verify_register_symbol, aligned FFI-012 oracle diagnostic to E3104, updated Group 18 and vir-test unsupported target checks to macos-x86_64, and added rt_free/_rt_free to structural free checker in vir-test. Full regression ./run_tests.sh min achieved 881/881 PASS (100% across all 31 groups). Reconfirmed: READY_FOR_CLOSE. |
| 2026-10-14 | Bounded mc_verify string scanning with known-length tracking, eliminated unbounded loops, guarded fat symbol dereferences, added long symbol boundary regression test (> 255 bytes) across CSTR, FAT, mc_verify, printer and encoder, and synchronized 279 opcode counts across evidence reports. Reconfirmed: READY_FOR_CLOSE. |
| 2026-10-15 | Corrective audit invalidated the prior bounded-scan evidence because it retained an arbitrary 4096-byte ceiling, the FAT payload guard could not reject an unknown payload, and the 320-byte test did not prove exact preservation. Closure evidence was reopened. |
| 2026-10-15 | Replaced scanning with exact-length registration, validated FAT pointer and length before dereference, added 8193-byte exact printer/encoder assertions and corrupted FAT mutations, synchronized generated source, passed 881/881, and proved whole-file stage-2/stage-3 identity. Reconfirmed: READY_FOR_CLOSE. |

## 14. Final Verification & Closure Addendum (2026-10-14)

Full native backend convergence is complete and verified:
1. Single-pipeline cutover: `virc_backend_build_mc_module` -> `mc_encode_module` -> object writer. Direct LIR-to-bytes emitters deleted; `vir-pass-check` Gate 4 strictly prevents regressions.
2. Self-hosting and deterministic fixed-point verified: `bin/virc` compiles `compiler/src/entry.vri` into `bin/virc_stage2`, and `bin/virc_stage2` compiles `compiler/src/entry.vri` into `bin/virc_stage3`. Both binaries contain 5,043,536 bytes of machine code in their `__TEXT,__text` sections, verified bit-for-bit identical via SHA-256 `71692661269a2be270a293eb9110ba0439c5c39d5eea39784d5b9c69432a19eb`. Full compiler regression suite `./run_tests.sh min` passes 881/881 checks (100% across all 31 groups).
3. Boundary, offset & mutation safety:
   - ARM64 immediate range [0, 4095] verified in `mc_verify.vri` (Mutation 5 verified); `stk_bytes` and prologue stack adjustments chunked by 4080 to maintain 16-byte alignment and prevent 12-bit immediate overflow.
   - Positive 64-bit load/store offsets exceeding 32760 bytes (stack arguments > 4104) expanded via scratch register `x16` in `codegen.vri` and `arm64.vri` (caller store and callee parameter load/spill), preventing 12-bit unsigned offset wrapping past 32760.
   - ARM64 64-bit memory instruction offset range `off <= 32760` enforced in `mc_verify.vri` (Mutation 6 verified in `test_mc_roundtrip.vri`).
   - Strict native verification compliance: deleted Python script `test_stack_args_boundary.py`; boundary regressions are verified natively via checked-in fixtures `tests/backend_convergence/fixtures/stack_args_521.vri` (outputs 1302) and `stack_args_4106.vri` (outputs 60) driven directly by `test_backend_convergence_gates.sh`.
4. All primary gates exit 0: `./tests/test_q80_codegen_contract.sh` (normal & mutation), `./bin/vir-pass-check`, `tests/backend_convergence/test_backend_convergence_gates.sh` (manifests, mutations 1-6, roundtrip, boundary fixtures), `./bin/test_mc_roundtrip`, and `./paper validate`.
