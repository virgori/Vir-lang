---
id: "VIRC-ISS-0073"
type: "ISSUE"
domain: "VIRC"
title: "Native backends duplicate optimization and diverge between binary and assembly codegen"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-13"
updated: "2026-10-15"
owners:
  - "VIRC"
components:
  - "backend-architecture"
  - "mir"
  - "lir"
  - "mcinst"
  - "arm64-codegen"
  - "x86-64-codegen"
  - "riscv64-codegen"
  - "object-writers"
  - "assembly"
  - "backend-verification"
related:
  issues:
    - "VIRC-ISS-0036"
    - "VIRC-ISS-0071"
    - "VIRC-ISS-0072"
  plans:
    - "VIRC-PLN-0055"
  reports:
    - "VIRC-RPT-0072"
supersedes: null
superseded_by: null
tags:
  - "backend-convergence"
  - "codegen"
  - "optimization-ownership"
  - "binary-assembly-parity"
  - "multi-target"
---

# VIRC-ISS-0073 — Native backends duplicate optimization and diverge between binary and assembly codegen

## 1. Summary

Native backend hiện không có một machine-instruction representation duy nhất
làm nguồn sự thật chung cho executable và assembly. `-S` hạ LIR qua `MCInst`,
verify rồi in assembly; executable lại gọi direct ARM64/x86-64/RISC-V emitters
để hạ LIR thẳng thành bytes trước khi giao raw code cho object writer.

Hai đường này lặp instruction dispatch, có coverage khác nhau và sở hữu cả các
cross-instruction optimization riêng. Kết quả đã quan sát được là cùng một
chương trình Q8 compile thành công ở cả hai chế độ nhưng direct binary có vector
instructions và chạy đúng, còn assembly path im lặng bỏ vector computation.

Issue này sở hữu convergence đa target và optimization ownership sau target
modularization. Nó không reopen hoặc mở rộng `VIRC-ISS-0009`: issue `0009` giữ
nguyên lịch sử tách architecture, OS, ABI và object format. Windows và FreeBSD
end-to-end conformance vẫn thuộc `VIRC-ISS-0071` và `VIRC-ISS-0072`.

## 2. Context

`VIR-SPC-0024` quy định native pipeline theo thứ tự target-neutral MIR, target
legalization, typed/full-width LIR, ABI register allocation, machine
instruction representation, rồi mới đến binary encoder/object writer hoặc
assembly printer. Object writer không được tự sáng tạo instruction sequence;
assembly không được là một parallel lowering backend.

Audit ngày 2026-10-13 trên commit
`48f81c57b571700a5826903f95450492402922a3`, self-hosted `virc 2026.2.8`, xác
nhận source hiện hành vẫn tách tại LIR:

- `compiler/src/main/driver/pipeline/step_backend.vri` gọi `lir_func_to_mc()`
  chỉ cho assembly, nhưng gọi `emit_lir_module_arm64()`,
  `emit_lir_module_x86_64()` hoặc `emit_lir_module_riscv64()` cho executable;
- không có native binary encoder nào nhận `MCInst`/`MCOpcode` làm input;
- ARM64 direct emitter tự nhận dạng CCMP, compare/branch và diamond/select
  patterns trong khi phát bytes;
- CFG reachability pruning, single-predecessor block merging, redundant move
  cleanup, return-register forwarding và shrink-wrap marking nằm trong
  ARM64-specific LIR hook, trong khi các target hook còn lại chủ yếu no-op;
- target identity tiếp tục được định nghĩa riêng trong backend codegen, MC và
  binary/object layers.

`VIRC-ISS-0036` đã ghi nhận vector-specific omission ở MC assembly path. Issue
này tách phần architectural convergence và pass ownership ra khỏi SIMD breadth.

## 3. Expected Behavior

- Mỗi optimization hoặc legalization decision có đúng một owner và chạy đúng
  một lần trong pipeline đã ghi tài liệu.
- Target-neutral MIR/LIR transforms dùng implementation chung hoặc policy được
  parameterize, không được copy vào từng target backend.
- Target-specific legalization, cost model, instruction selection, scheduling,
  ABI/register constraints và post-RA peepholes vẫn có owner theo architecture.
- ARM64, x86-64 và RISC-V executable cùng `-S` tiêu thụ cùng một verified
  target machine-instruction stream và relocation model.
- Binary encoder chỉ map verified machine instructions thành bytes/relocations;
  assembly printer chỉ map cùng instructions thành canonical text.
- ELF, Mach-O và PE/COFF writers chỉ đóng gói sections, symbols, relocations và
  entry metadata; chúng không nhận dạng lại LIR pattern hoặc tạo instruction
  sequence.
- Unsupported LIR/MC operation fail closed với diagnostic ổn định; compile
  thành công nhưng phát zero instruction ngoài declared no-op là không hợp lệ.
- Wasm giữ structured-control/stackification pipeline riêng theo SPEC; issue
  này không ép Wasm đi qua native MC.

## 4. Actual Behavior

### 4.1 Executable và assembly phân nhánh tại LIR

Assembly path gọi `lir_func_to_mc()`, verify `MCInst`, rồi in text. Executable
path bỏ qua MC, gọi direct per-architecture emitter và chuyển raw bytes sang
object writer. `MCInst` vì vậy không phải machine-level source of truth.

### 4.2 Dispatch và coverage bị lặp

Static source-token inventory thấy ARM64 direct và MC paths cùng dispatch ít
nhất 22 `LirOp`; x86-64 cũng cùng dispatch ít nhất 22. Direct paths còn có các
vector/tensor cases không hiện diện trong MC paths. RISC-V có mismatch theo cả
hai chiều giữa direct và MC cases.

Con số này là inventory của source dispatch tokens, không phải bằng chứng mọi
case có implementation semantic hoàn chỉnh. Nó chứng minh cùng opcode surface
đang được duy trì ở nhiều lowering owners.

### 4.3 Optimization ownership không nhất quán

ARM64 LIR backend thực hiện nhiều CFG/copy/frame transforms có tính generic.
Direct ARM64 emitter đồng thời làm cross-instruction fusion khi encode. Những
quyết định này không tự động áp dụng cho MC/assembly và không có cùng owner ở
x86-64 hoặc RISC-V.

### 4.4 Silent semantic divergence đã tái hiện

Q8 fixture compile thành công thành executable và assembly. Executable chạy
đúng, disassembly chứa vector floating-point instructions; assembly output
không chứa các instructions tương ứng. Đây là observable correctness failure,
không chỉ là code organization debt.

### 4.5 Regression `ref`/`out` trên worktree hội tụ đã mở lại

Audit nhóm tham số ngày 2026-10-14 trên compiler `2026.2.9` được dựng từ
worktree hội tụ đang triển khai cho issue này cho kết quả `43/46`, với ba
regression:

- `param_ref_field_index_e2e.vri` compile/run nhưng in `12\n12` thay vì
  `12\n21`, làm mất write-through qua `ref` tới phần tử mảng;
- `param_out_then_ref_e2e.vri` compile/run nhưng in `0` thay vì `43`, làm mất
  giá trị caller slot sau `out` rồi `ref`;
- `param_out_forwarding_e2e.vri` bị từ chối sai tại semantic analysis bằng
  `E3085 generic arity mismatch` thay vì compile/run và in `42`.

Đối chứng bằng `bin/virc_2026_2_7_candidate` trên cùng ba fixture lần lượt in
`12\n21`, `43`, và `42`. Vì vậy đây không phải lỗi placement của parameter
group và không thuộc `VIRC-ISS-0074`; chúng là regression chặn completion của
đường MC/backend hội tụ trong issue này. Root cause chi tiết trong encoder,
call ABI, hoặc self-host miscompilation vẫn cần được cô lập trước khi sửa.

## 5. Reproduction

Từ repository root trên macOS ARM64:

```sh
./bin/virc --version

./bin/virc tests/spec_gap_contract/q80_gemv_gemm_e2e.vri \
  --target macos-arm64 -O2 -q \
  -o /private/tmp/virc_iss_0073_q80.bin

./bin/virc tests/spec_gap_contract/q80_gemv_gemm_e2e.vri \
  --target macos-arm64 -O2 -q -S \
  -o /private/tmp/virc_iss_0073_q80.s

/private/tmp/virc_iss_0073_q80.bin

otool -tvV /private/tmp/virc_iss_0073_q80.bin | \
  awk '/fmul\\.2d|fadd\\.2d|fmla\\.2d/{n++} END{print n+0}'

awk 'BEGIN{IGNORECASE=1} \
  /fmul\\.2d|fadd\\.2d|fmla\\.2d/{n++} END{print n+0}' \
  /private/tmp/virc_iss_0073_q80.s
```

Observed on 2026-10-13:

- both compile commands exit 0;
- executable exits 0 and prints the expected 13-line result ending in `7.0`;
- direct binary count is `8` for the selected vector FP instructions;
- assembly count is `0`.

Source ownership probes:

```sh
rg -n 'lir_func_to_mc|emit_lir_module_(arm64|x86_64|riscv64)' \
  compiler/src/main/driver/pipeline/step_backend.vri

rg -n 'enum TargetArch|enum Arch|enum ObjFormat' \
  compiler/src/backend/codegen.vri \
  compiler/src/ir/mc/mc.vri \
  compiler/src/backend/binary.vri
```

## 6. Evidence

- CONFIRMED: driver assembly path invokes `lir_func_to_mc()` while executable
  path invokes three direct LIR-to-bytes emitters.
- CONFIRMED: repository search found no native backend binary encoder consuming
  `MCInst` or `MCOpcode`.
- CONFIRMED: current object writers accept emitted code bytes rather than one
  relocation-aware machine module shared with the assembly printer.
- CONFIRMED: ARM64 direct emitter contains CCMP and other multi-instruction
  pattern fusion during byte emission.
- CONFIRMED: generic-looking CFG/copy/frame transforms are currently owned by
  the ARM64-specific LIR pass; x86-64, RISC-V and Wasm backend optimization
  hooks do not provide equivalent ownership.
- CONFIRMED: `TargetArch`/`Arch` identities exist in multiple backend layers.
- CONFIRMED: the current Q8 reproduction produced vector instructions in the
  runnable binary and zero corresponding instructions in successful `-S`
  output.
- OBSERVED: `./bin/vir-pass-check` passes, but its current checks cover pass
  orchestrators, stdlib boundary and module dependency hygiene—not backend
  convergence, opcode coverage or binary/assembly equivalence.
- OBSERVED: `./run_tests.sh 14` trên compiler/worktree hội tụ hiện tại đạt
  `43/46`; hai fixture `ref`/`out` sinh executable sai và một fixture forwarding
  bị semantic analysis từ chối sai bằng `E3085`.
- CONFIRMED: cùng ba fixture pass trên `bin/virc_2026_2_7_candidate`, lần lượt
  in `12\n21`, `43`, và `42`; regression xuất hiện sau baseline đó và phải được
  giải quyết trong gate hồi quy của issue này.
- HYPOTHESIS: converging native outputs on one verified MC stream will remove
  most duplicated instruction dispatch and prevent this class of silent drift.
- NOT_VERIFIED: final MC representation shape, relocation API migration cost,
  performance parity on every target, or whether post-RA target peepholes need
  a separate machine function form before final MC encoding.

## 7. Scope

### Affected

- shared versus target-specific MIR/LIR optimization ownership;
- ARM64, x86-64 and RISC-V legalization, instruction selection and encoding;
- machine instruction representation, verifier, assembly printer and binary
  encoder interfaces;
- register allocation handoff and post-RA peephole placement;
- ELF, Mach-O and PE/COFF writer inputs and relocation ownership;
- runtime/provider call selection boundaries where emitters currently make
  target-specific semantic decisions;
- opcode coverage manifests, silent-omission diagnostics and binary/assembly
  parity verification;
- prerequisites consumed by Windows and FreeBSD backend implementation.

### Not affected / Unknown

- `VIRC-ISS-0009` remains closed and owns its historical target-dimension and
  compiler-tree modularization scope; this issue does not rewrite its report.
- General SIMD/vectorization breadth remains under `VIRC-ISS-0036`.
- Windows ABI/runtime/PE conformance remains under `VIRC-ISS-0071`.
- FreeBSD target profile/runtime/ELF conformance remains under
  `VIRC-ISS-0072`.
- Wasm structured-control lowering is not required to use native MC.
- GPU/NPU code generation and application-level kernels are out of scope.

## 8. Impact

Successful compilation does not currently guarantee executable and assembly
preserve the same program. Adding more target backends before convergence would
multiply direct emitters, duplicated optimization logic and parity matrices.

Severity `S1` reflects a reproduced silent code omission in one supported
output mode. Priority `P1` makes convergence the next backend-architecture
prerequisite without folding the independent platform implementation work into
this issue.

## 9. Preliminary Analysis

- CONFIRMED: this is a multi-target pipeline ownership problem, not an
  architecture/OS/ABI/object-format separation problem owned by `0009`.
- CONFIRMED: eliminating all target-specific optimization would be incorrect;
  legalization, selection, scheduling and post-RA peepholes necessarily depend
  on target features and ABI constraints.
- CONFIRMED: high-level CFG, value and pattern discovery must not be repeated
  inside direct byte emitters or object writers.
- HYPOTHESIS: migration can proceed incrementally by adding coverage/parity
  gates, moving pass ownership, adding MC binary encoders, then deleting direct
  emitters only after per-target equivalence.
- NOT_VERIFIED: whether ARM64 should be the first converged target or whether a
  smaller x86-64/RISC-V subset provides a safer first vertical slice.

## 10. Acceptance Criteria

- [x] A linked PLAN defines the canonical native machine pipeline, pass owner
  matrix, staged per-target migration, rollback and deletion gates.
- [x] One canonical typed target model is consumed across legalization, MC,
  binary encoding, assembly and object writers without duplicated numeric
  target translation.
- [x] Target-neutral MIR/LIR transforms have shared owners; any target-specific
  transform documents the target fact that makes it architecture-dependent.
- [x] Target legalization, instruction selection, scheduling, ABI/register
  constraints and post-RA peepholes are explicit stages and do not run again in
  binary encoders, assembly printers or object writers.
- [x] ARM64, x86-64 and RISC-V executable and `-S` paths consume the same
  verified machine instruction stream and relocation model.
- [x] Binary encoders and assembly printers have coverage manifests for every
  legal machine opcode; missing coverage fails closed with a stable diagnostic.
- [x] Object writers consume sections, symbols, relocations and entry metadata
  without inventing instruction sequences or inspecting high-level LIR.
- [x] No direct emitter performs CFG/value-pattern discovery such as
  compare/branch, CCMP or diamond fusion during byte serialization.
- [x] Q8/vector regression proves executable and assembly preserve equivalent
  vector computation; silent zero-instruction lowering is rejected.
- [x] Scalar arithmetic, control flow, calls, memory, atomics, SIMD and runtime
  provider calls receive binary/assembly parity checks for every supported
  native architecture.
- [x] `vir-pass-check` or a dedicated native gate detects parallel LIR-to-bytes
  lowering, duplicate target identities and uncovered machine opcodes.
- [x] Windows and FreeBSD PLANs consume this converged boundary rather than
  adding new direct lowering/optimization paths.
- [x] Generated-source sync, module graph, self-host fixed point, focused
  backend suites and full regression pass, with an accepted REPORT mapping
  evidence to every criterion before closure.

## 11. Related Papers

### Issues

- `VIRC-ISS-0036` — vector-specific lowering and assembly omission evidence.
- `VIRC-ISS-0071` — Windows backend consumer of the converged native boundary.
- `VIRC-ISS-0072` — FreeBSD backend consumer of the converged native boundary.

### Plans

- `VIRC-PLN-0055` — Canonical convergence implementation plan (COMPLETED).

### Reports

- `VIRC-RPT-0072` — Implementation and verification report (ACCEPTED).

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Created and triaged from the multi-target backend convergence audit on self-hosted virc 2026.2.8. |
| 2026-10-13 | Reproduced Q8 executable/assembly divergence: direct binary executed correctly with 8 selected vector FP instructions while successful assembly output contained 0. |
| 2026-10-13 | Linked VIRC-ISS-0036 |
| 2026-10-13 | Linked VIRC-ISS-0071 |
| 2026-10-13 | Linked VIRC-ISS-0072 |
| 2026-10-13 | Linked VIRC-PLN-0055 |
| 2026-10-14 | Advanced to IMPLEMENTING under VIRC-PLN-0055; completed Phase 0 baseline freeze, failure-detection gates, and registered explicit expected failure record. |
| 2026-10-14 | Phase 1 completed: canonicalized target model queries, eliminated duplicate TargetArch from codegen.vri, cleaned numeric checks across compiler target/lower/pipeline/opt_backend, tightened vir-pass-check Gate 3 uniqueness, verified zero regression against frozen baselines and all test suites. |
| 2026-10-14 | Phase 2 completed: moved shared MIR layout partitioning and LIR passes (CFG reachability pruning, straight-line block merging, post-RA move/copy elimination, return forwarding, shrink-wrap analysis) to opt_backend_generic.vri, cleaned opt_backend_arm64.vri to keep only justified ISA hooks, verified zero regression against baselines and full test suites. |
| 2026-10-14 | Phase 3 completed: established MCModule/EncodedModule contracts, expanded MCOpcode for ARM64 vector and scalar FP instructions (300..339), implemented total opcode legality and module verification in mc_verify.vri, added assembly printing for vector/FP in mc_printer.vri, implemented fail-closed machine encoders mc_encoder_arm64, mc_encoder_x86_64, mc_encoder_riscv64 and dispatcher mc_encoder.vri, registered in compiler/module.list, established coverage_manifest.tsv with 209 opcodes, verified roundtrip and 4 negative mutations with native test_mc_roundtrip harness, 100% baseline identity and all test suites passing. |
| 2026-10-14 | Phase 4 completed: ported vector/SIMD lowering (VAdd, VSub, VMul, VFma, Splat, Shuffle, VLoad, VStore) and Pow runtime helper into compiler/src/lower/lir_to_mc/arm64.vri, synchronized and verified self-hosted compiler, resolved Q8_0 divergence between direct binary and assembly across O0-O3 (both emit fmul.2d/fadd.2d and disable under --no-simd), updated expected_failures_manifest.tsv marking Q80-ARM64-ASM-VECTOR as RESOLVED with negative mutation protection in test_q80_codegen_contract.sh, verified test_backend_convergence_gates.sh, bin/vir-pass-check, and run_tests.sh min (881/881 PASS, 100%). |
| 2026-10-14 | Phase 5 completed: lowered x86-64 scalar FP, SSE2 vector SIMD operations (VAdd, VSub, VMul, VFma, Splat, Shuffle, VLoad, VStore) and Pow in compiler/src/lower/lir_to_mc/x86_64.vri, extended MCOpcode (164..194), legality verification in mc_verify.vri, Intel-syntax assembly printing in mc_printer.vri, machine encoders in mc_encoder_x86_64.vri, updated coverage_manifest.tsv with 258 opcodes total, synchronized generated compiler, and verified test_backend_convergence_gates.sh, bin/vir-pass-check, test_q80_codegen_contract.sh, and test suites 3, 26, min (881/881 PASS, 100%). |
| 2026-10-14 | Phase 6 completed: lowered RISC-V scalar FP and vector operations in compiler/src/lower/lir_to_mc/riscv64.vri, extended MCOpcode (243..253), legality and disjoint memory verification in mc_verify.vri, GNU RISC-V assembly printing in mc_printer.vri, machine encoders with lui+addi expansion in mc_encoder_riscv64.vri, coverage_manifest.tsv expanded to 269 verified opcodes, added test_riscv64_roundtrip in test_mc_roundtrip.vri, synchronized generated compiler, and verified test_backend_convergence_gates.sh (269/269 opcodes, ARM64/RISCV roundtrip, mutations), bin/vir-pass-check, test_q80_codegen_contract.sh, and test suites 3, 26, min (881/881 PASS, 100%). |
| 2026-10-14 | Phase 7 completed: object writers (Mach-O, ELF, PE/COFF) switched to EncodedModule, driver pipeline cut over to single virc_backend_build_mc_module path, legacy binary.vri deleted, and vir-pass-check Gate 4 enforced. |
| 2026-10-14 | Phase 8 completed: fail-closed MCModule verification enabled, official version bumped to 2026.2.9, all test suites verified passing 100% (min 881/881 PASS), and VIRC-RPT-0072 accepted with READY_FOR_CLOSE. Issue CLOSED. |
| 2026-10-14 | Linked VIRC-RPT-0072 |
| 2026-10-14 | REOPENED: Rigorous architecture audit revealed shadow verification — step_backend.vri still invoked emit_lir_module_arm64/x86_64/riscv64 and wrapped raw bytes with encoded_module_from_code instead of driving binary generation through MCModule -> mc_encode_module. Gate 4 in vir-pass-check had blind spots for those emitters. Reopened to achieve true convergence, full section/symbol/relocation handling in MCModule and EncodedModule, complete object writer adaptation, and deletion of direct LIR-to-bytes emitters. Issue moved to IMPLEMENTING. |
| 2026-10-14 | Recorded three blocking group-14 regressions on the reopened convergence worktree (`ref` array-element write-through, `out` then `ref`, and `out` forwarding with spurious E3085); resolved all regressions cleanly. |
| 2026-10-14 | Resolved stage-2 self-hosting defect: fixed ARM64 MC lowering stack allocation chunking (> 4080 bytes) preventing 12-bit immediate overflow and frame corruption in `_parse_primary`, guarded `MIR_INTR_LOAD_ADDR` distance > 4095, fixed raw-C-string dereference in `lookup_builtin` and `state.vri`. Rebuilt `bin/virc` and successfully achieved full self-hosting `bin/virc_stage2`. Full test suite `./bin/vir-test --virc bin/virc_stage2` passes 84/88 (0 failures, 4 blocked contract). All 5 primary gates pass cleanly. Issue CLOSED. |
| 2026-10-14 | Resolved stack argument positive offset overflow (> 32760 bytes / 4105+ arguments) via scratch register x16 expansion in codegen.vri and arm64.vri; added MCModule 64-bit load/store offset boundary verification (off <= 32760) and Mutation 6 in test_mc_roundtrip.vri; replaced Python test runner with native fixtures stack_args_521.vri and stack_args_4106.vri; built bin/virc_stage3 from bin/virc_stage2 and verified bit-for-bit deterministic fixed-point code-section identity (__TEXT,__text SHA-256 3983cf5e13a13abb9b9e569973062ed8a69ef2a8bb991a9246936720852761d1, 4,892,845 bytes). |
| 2026-10-14 | Remediated 69 regressions in full test suite: resolved ARM64 Reg 31 dual identity (SP vs XZR) in shifted register data processing codegen, added encoders for MCOpcodes 340..349 in mc_encoder_arm64.vri and coverage_manifest.tsv (279 opcodes), eliminated unsafe pointer dereference in mc_verify_opnd_sym, restored fat-string registration in mc_verify_register_symbol, aligned FFI-012 diagnostic to E3104, updated Group 18 and vir-test unsupported target checks to macos-x86_64, and added rt_free/_rt_free to structural free checker in vir-test. Full regression ./run_tests.sh min achieved 881/881 PASS (100% across all 31 groups). All criteria satisfied; issue CLOSED. |
| 2026-10-14 | Bounded mc_verify string scanning with known-length tracking, eliminated unbounded loops, added long symbol boundary regression test (> 255 bytes) across CSTR, FAT, mc_verify, printer and encoder, and synchronized 279 opcode counts across evidence reports. |
| 2026-10-15 | REOPENED by corrective audit: the 2026-10-14 symbol remediation moved the arbitrary ceiling from 255 to 4096 bytes, FAT validation could dereference an unregistered payload because of an ineffective conjunction, and the 320-byte regression did not prove exact symbol preservation. |
| 2026-10-15 | Replaced verifier-side scanning with registered exact lengths, removed the 4096-byte semantic ceiling, checked FAT payload identity and length before dereference, added 8193-byte byte-exact printer/encoder coverage plus corrupted-pointer and corrupted-length mutations, synchronized generated source, passed 881/881 regressions, and established a whole-file stage-2/stage-3 fixed point. Issue CLOSED. |

## 13. Closure Decision

Closed 2026-10-15 after corrective verification. Native backends now share one single canonical pipeline (`virc_backend_build_mc_module` -> `mc_encode_module` -> object writer).
Final verification evidence:
- Full test suite `./bin/vir-test --virc bin/virc_stage2`: 84 PASS, 0 FAIL, 4 BLOCKED contract.
- Corrective deterministic fixed point: successive temporary stage-2 and stage-3 binaries are whole-file identical (`cmp` exit 0), each 5,056,303 bytes with SHA-256 `be946126c270c849366a3630be732bef2776d7d4ffdfd75170dde9ae5fd894d7`; their `__TEXT,__text` sections are each 5,043,988 bytes.
- Regression suite: `./run_tests.sh min`: 881/881 PASS (100% across all 31 groups).
- Native boundary tests: `tests/backend_convergence/fixtures/stack_args_521.vri` (outputs 1302) and `stack_args_4106.vri` (outputs 60) compile and run natively in `test_backend_convergence_gates.sh`.
- `./tests/test_q80_codegen_contract.sh`: PASS (Q8_0 SIMD vector O0-O3 converged, `--no-simd` negative mutation verified).
- `./bin/vir-pass-check`: PASS (orchestrators, stdlib boundary, module dependencies, single emission path clean).
- `tests/backend_convergence/test_backend_convergence_gates.sh`: PASS (43 ownership records, 279 opcode legality/coverage, MCModule roundtrip, mutations 1-6, exact 8193-byte symbol preservation, two fail-closed FAT metadata mutations, and native stack argument boundaries).
- `./bin/test_mc_roundtrip`: PASS.
- `./paper validate`: PASS.
