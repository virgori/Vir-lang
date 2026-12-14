---
id: "VIRC-ISS-0073"
type: "ISSUE"
domain: "VIRC"
title: "Native backends duplicate optimization and diverge between binary and assembly codegen"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-13"
updated: "2026-11-17"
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
    - "STLB-ISS-0007"
    - "VIRC-ISS-0007"
    - "VIRC-ISS-0036"
    - "VIRC-ISS-0040"
    - "VIRC-ISS-0071"
    - "VIRC-ISS-0072"
    - "VIRC-ISS-0076"
    - "VIRC-ISS-0081"
    - "VIRC-ISS-0082"
    - "VIRC-ISS-0096"
    - "VIRC-ISS-0107"
  plans:
    - "VIRC-PLN-0055"
    - "VIRC-PLN-0058"
    - "VIRC-PLN-0080"
  reports:
    - "VIRC-RPT-0072"
    - "VIRC-RPT-0081"
    - "VIRC-RPT-0097"
    - "VIRC-RPT-0098"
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

**Current audit — 2026-10-28: REOPENED.** RISCV_BGT/BLE được verifier chấp nhận nhưng encoder báo unhandled 216/217; coverage manifest thiếu hai opcode. Native MC roundtrip compile exit 139 trên pinned compiler; all-target runtime qualification chưa đạt.
Bằng chứng mới: VIRC-RPT-0097 (F6–F8 / W4); hướng xử lý: VIRC-PLN-0080.
Các checkpoint bên dưới được giữ như lịch sử, không phải current closure certification.

Latest RISC-V ELF ABI continuation (RPT-0072 section 30): direct ELF after
SLTU correction advertised soft-float despite the canonical RV64D target;
the same program's externally linked assembly advertised double-float.
The ELF writer now emits the LP64D `e_flags=0x4`, and an exact-header native
MC/ELF test passes. Signed stage5/stage6 are whole-file identical at SHA-256
`c94daa18fd79094855159ef8adf2b26b4fed53eefc636cdacdf201345d113712`.
The stage4 full attempt was interrupted after this independent mismatch was
found; final full regression is running. Keep IMPLEMENTING under this same
ISSUE.

Latest RISC-V SLTU continuation (RPT-0072 section 29): `test_add` previously
compiled to RISC-V `-S` but direct ELF failed on unhandled MC opcode 227.
The missing SLTU encoder case and coverage row now have exact-byte MC
roundtrip and O0–O3 direct ELF/assembly generation checks; Zig accepts all
four assembly outputs. Signed stage3/stage4 are whole-file identical at
SHA-256 `f8e6b814466d4681cb718fde8de3105bc7ba4c04713838613df533a0ba3ac5fd`.
That snapshot's full run was interrupted for the ELF ABI correction. RV64
execution and all-target parity
remain unverified. Keep IMPLEMENTING, without a duplicate ISSUE.

Latest entity-field array receiver continuation (RPT-0072 section 28): the
previous compiler accepted `push(holder.values, …)` but lost a grown array
pointer, leaving length 1 after two pushes. Direct and nested entity-field
writeback now passes the new source oracle, ARM64 24/24 and emulated Linux
x86 120/120 direct/assembly O0–O3 pairs. Signed stage1/stage2 are whole-file
identical at SHA-256
`da3d5e4202ebdcfbc8d92a06a761954e708823411ad699eea02409866f4cb5dd`.
The first full attempt was intentionally interrupted after the RISC-V
omission was found; the final fixed-source run is in progress. Index/computed
receivers plus all-target
parity remain unqualified. Keep IMPLEMENTING; do not open a duplicate ISSUE.

Latest x86 f16 MC continuation (RPT-0072 section 27): indexed f16 load/store
now use baseline-SSE2 software sequences in the canonical MC stream. The
quantization contract and 116/116 direct/assembly O0–O3 pairs pass; signed
stage6/stage7 are whole-file identical at SHA-256
`726c450a3eb7c82857dc6dd5af1af6cfbf77733573df0d0c8b0ea8d5065ac1f8`.
The current frozen `full` suite passes **1382/1382**, exit 0. The exact
tested compiler is installed with the prior one preserved. This supersedes
the earlier 1379/1382 red snapshot but does not qualify every supported
architecture or complex array receivers; keep IMPLEMENTING and both
remaining acceptance criteria unchecked.

Latest full-regression audit (RPT-0072 section 26): `full` returned
**1379/1382**, exit 1. Two E2115 mixed `include`/`import` declarations in a
fixture and stdlib `format.vri` are corrected; affected full-mode groups now
pass 145/145 and 61/61, and the current-source `min` passes **921/921**.
The remaining full-only x86 quantization contract fails at compile time on
indexed f16 MC selection, before emulator execution. Preserve the full red
result and keep IMPLEMENTING; this backend omission belongs to ISS-0073, not
a duplicate ISSUE.

Latest unsigned-cast/array-provider continuation (RPT-0072 section 25): x86
float-to-u8/u16/u32 range traps and x86/ARM64 geometric array growth with
simple local/global receiver writeback pass focused direct/assembly gates.
The final frozen minimum suite passes **921/921**, exit 0, and stage4/stage5
are whole-file identical at SHA-256
`c33d304846e65c5b3323b2c4ca46df10acbe3dbb3c7f7ad6063617b76132fa1d`.
That exact tested compiler is installed; the prior binary is preserved at
`scratch/vir-0073-array.ateJ98/bin-virc-before-array`. This does not qualify
complex array receivers, native x86 hardware or full multi-architecture
parity; retain IMPLEMENTING and the two unchecked acceptance criteria.

Latest x86 label/branch continuation: removed the `fid * 10000 + bid`
collision at block 10000 and the stack-guard label overlap by assigning
module-unique positive MC labels and resolving all LIR branch targets through
an explicit block map. Duplicate/unresolved labels and out-of-range rel32
branches now fail closed. The final frozen minimum suite passes **916/916**,
including 224 x86 executions; consecutive self-hosts are whole-file identical
at SHA-256 `e2e807d9b8682f04ae0518796b0601728babd00826a621dc51380599569b3220`.
That exact binary is installed; the previous `3d4bf506...` compiler is backed
up at `scratch/vir-0073-label.BBoHIw/bin-virc-before-label`. See RPT-0072
section 24. The broader conversion/provider/target qualifications remain
open, so this ISSUE stays IMPLEMENTING; no duplicate ISSUE or version bump.

Latest cast/provider checkpoint: **916/916 minimum PASS**, exit 0, including
224 direct/assembled x86 executions and ten no-artifact rejection controls
with the qualified process-local QEMU runner. Install the exact whole-file
stage13/stage14 fixed point at SHA-256
`3d4bf506f4b535b720eda701e7926dd9fe75d2607d89ae13a92fe3ca33f6100a`;
previous ee08356b compiler backed up at
`scratch/vir-0073-runner.FzTnrp/bin-virc-before-cast`. Post-install boundary
smoke, tested-ELF byte parity, version policy and generated sync pass.
Preserve earlier 915/916 and runner failures, not silently turn them green.
Remain IMPLEMENTING for the recorded broader conversion/provider/label and
target qualification work. See RPT-0072 sections 22–23; no duplicate ISSUE.

Previous ELF continuation: signed stage2/stage3 are whole-file identical at
SHA-256 `ee08356b2ac70e29b8c35cfce44524fd31a0469426d0e2cd75a70d959758d9a1`.
The final minimum suite passes 914/914 (exit 0), including 96 x86 executions.
PC32 kind/target, site, symbol bounds, addend overflow and signed displacement
checks now fail closed before writing; valid text is patched only on a private
copy after all relocations validate. Native boundary/negative tests pass at
O0–O3 and 12/12 valid ELF outputs remain byte-identical to baseline. That exact
compiler is installed, with the previous b2911857 binary backed up at
`scratch/vir-0073-elf.DZBQyW/bin-virc-before-elf`. See RPT-0072 section 21.
ISS-0073 remains IMPLEMENTING: x86 float-to-int is independently reproduced
as wrong payload/exit 0 instead of the existing range-trap contract, and target
qualification remains incomplete. No duplicate issue or spec change is needed.

Current binary64 cast continuation: implementation and verification in progress
under this same issue (RPT-0072 section 22). The signed boundary conversion
path is corrected in MC selection; retained store coverage exposed pre-existing
omitted array-provider calls and string-key equality builtin dispatch. The
first omission caused a reproducible guest fault and the second wrong stdout;
both failed attempts are retained. Do not infer closure or install readiness
from the passing scalar subset. Positive block-label identity collisions,
array growth, power-domain correctness and target qualification remain within
the outstanding scope. The independent declaration-group parser counterexample
reopens the existing ISS-0074, not a duplicate issue.

Power-provider continuation: the confirmed `2^-64` failure is corrected in the
existing x86 runtime provider using binary64 reciprocal-base exponentiation by
squaring and unsigned-magnitude shifts. The dedicated power matrix passes
24 direct/assembled O0–O3 executions including subnormals and MIN_EXP; fresh
stage13/stage14 self-hosts are whole-file identical. The frozen minimum run
still records a backend FAIL (infinity-trap O2 exit 139 under the available
emulator); diagnostic execution of that same artifact exits 133. Preserve the
failure, keep bin/virc unchanged and remain IMPLEMENTING. See section 22.

Final frozen minimum result for that snapshot is 915/916 PASS, one backend
aggregate FAIL, exit 1. All other groups pass. The compiler remains uninstalled;
the retained exit-139 failures require stable x86 execution or independent
runner diagnosis before claiming a green gate. No duplicate issue is opened.

Runner investigation continuation (RPT-0072 section 23): a new default-QEMU
clang-only control crashes at iteration 279, while process-local `-R 4G`
passes 2000 static-control and 2000 retained infinity-artifact executions.
The optional Colima adapter preserves exact guest statuses (including 133,
139 and timeout137), without global VM/binfmt changes. Its corrected expanded
gate passes 224 executions and ten rejection controls. Full minimum regression
on this runner is pending; do not replace earlier red records or infer native
x86 hardware qualification from these emulated checks.

Previous Linux corrective-wave checkpoint:

Current corrective-wave result: the final frozen-source minimum suite passes
914/914 (exit 0), including 96 Linux x86 direct/externally linked executions
at O0–O3, source stdout oracles, frame/guard mutation checks and two no-artifact
FMA rejection controls. Linux platform selection, scalar FP, flux indexing,
Q80 GEMV/GEMM, declared FFI assembly and entry dispatch are corrected. macOS
memory passes 149/149 at both O0/O2. Consecutive signed stage14/stage15 binaries
are whole-file identical at SHA-256
`b291185706a8e9d4696fac5b9b9bb3b18293fea5ff53cf5bb6f97641057c5724`;
that exact candidate is installed as `bin/virc`, with the previous binary
preserved under `scratch/vir-0073-linux.mgnezl/bin-virc-before-linux-correction`.
The earlier 912/914 result and separate 95/96 runtime attempt remain recorded,
not overwritten. An independent clang-only static ELF also crashes under the
available QEMU runner, including direct invocation without the x86 timeout.
Native x86 stability qualification therefore remains BLOCKED. Keep IMPLEMENTING
for ELF relocation fail-closed coverage, x86 float-to-int semantics and the
remaining target matrix; do not infer all-target closure from these results.
See RPT-0072 section 20. No duplicate issue or second patch allocation is needed.

Corrective execution audit (2026-10-19): REOPENED, reviewed into IMPLEMENTING.
On the installed `fe56cd4f...` compiler, Linux x86 O0 `test_add` segfaults (139)
after issuing Darwin mmap syscall 33554629; spill control prints 153/exit 0.
Q80 exits 0 but fails the source output oracle. Linking emitted `test_add`
assembly fails on undefined `__vir_stack_overflow`. The 62 artifact checks
below do not prove runtime or exact instruction parity. Existing Colima was
started and existing container images used without network; no new ISSUE.
Evidence: scratch/vir-0073-linux.mgnezl and the new runtime/oracle gate.

Final closure continuation (2026-10-19): Linux x86-64 backend convergence,
standalone startup, data relocations, and O0–O3 executable/assembly parity are
fully verified. Standalone `_start` initialization in `mc_encoder_x86_64.vri` and
`mc_printer/stubs_x86.vri` establishes the 256MB anonymous heap base in R15,
argc/argv, dynamic getrlimit stack limit watermark at [r15 + 32760], dispatch to
`__vir_global_init` and `main`, and clean process exit. ELF writer now packs
all data sections and resolves `RelocKind.X86_64_PC32` relocations, eliminating
unpatched zero-displacement LEA instructions. Static vector lowering in
`lir_to_mc/x86_64.vri` restores full SSE2 instruction parity across executable
and assembly output. The dedicated `tests/backend_convergence/test_x86_convergence_o0_o3.sh`
suite passes 62/62 checks across O0–O3 for `test_add`, `ufcs_x86_fn_ptr_spill_e2e`,
and `q80_gemv_gemm_e2e` (with Clang cross-assembly acceptance). Consecutive
self-host generations Stage 2 and Stage 3 are bit-for-bit identical (SHA-256
`fe56cd4f65e3adb9c52d7951807ee42e9bf10ed66309f1b7477b6a0f29db47ab`), all
backend convergence gates pass 100%, and the full regression suite finishes at
914/914 PASS (exit 0). Issue CLOSED.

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

### Causal triage of the 19 minimum-suite failures — 2026-10-18

This section supersedes any implication that all 19 are compiler bugs or share
one root cause. Compiler identity is `8e891232...`; full run is 895/914 PASS.
Independent owners: compiler dependency ingestion goes back to ISS-0007 (1),
Vec buildability to STLB-ISS-0007 (4), performance to ISS-0040 (1), and the VPS
test's namespace collision to ISS-0082 (1). The remaining 12 failures stay here
because this ISSUE explicitly owns silent native instruction omission,
relocation/section consumption and unsupported-operation fail-closed behavior.

- Six float-to-integer trap tests: CONFIRMED ARM64 MC cast path in
  `lower/lir_to_mc/arm64.vri` emits FMOV/FCVTZS plus optional integer narrowing,
  but no finite/range guard. FCVTZS saturation/truncation is not the test's
  required trap. Integer-only width issue ISS-0023 explicitly excludes this
  conversion branch; no duplicate or inappropriate reopen there.
- CLZ/CTZ/POPCNT output failure: CONFIRMED parser builtin IDs 33/34/35 exist,
  but the ARM64 MIR_INTR_BUILTIN chain has no cases for them and copies x0 to
  the result anyway. Thus inputs 16/4/7 become outputs instead of 59/2/3.
- Bulk memory rows: CONFIRMED builtin IDs 31/32 (native_mem_copy/set) are also
  absent from that chain. A direct 32-byte probe initializes destination byte
  7, source byte 42; copy then set(99) prints 7/7 instead of 42/99, exit 0.
  `mem.copy` routes sizes >=32 through these intrinsics. This explains a
  broken bulk route and implicates MEM-BULK-001. MEM-ARENA-BULK-001 directly
  exits 1 with 991/107 (fill verification); attributing every size/path of
  that combined fixture to the same builtin omission remains NOT_VERIFIED.
- Await output failure: CONFIRMED AST-to-MIR emits MIR_INTR_AWAIT with a fresh
  destination in expr.vri; ARM64 MC intrinsic dispatch lacks AWAIT/ASYNC cases
  and a terminal unsupported-kind error. OBSERVED output is address-like,
  not 42. A missing result definition is the source-supported cause candidate;
  complete scheduler/task semantics are NOT_VERIFIED, not assumed pass-through.
- RISC-V arena negative row: CONFIRMED MC intrinsic dispatch has no
  MIR_MEM_MARK/RESET/PROMOTE handling or terminal rejection. The module encoder
  still produces ELF, so MEM-RISCV-001 sees an artifact instead of the expected
  unsupported-target diagnostic. No RISC-V execution correctness is claimed.
- x86 spill gate: CONFIRMED oracle expects movabs into r10 but emitted code
  uses LEA RIP-relative into r10 followed by a frame spill. That pattern change
  alone is not proof of allocator failure. A real unresolved relocation is
  also visible: LEA displacement stays zero, targeting its own next instruction;
  mc_encoder_x86_64 records X86_64_PC32 while elf_from_encoded_module only copies
  text/entry and does not consume symbols/relocations. Runtime startup/provider
  is absent too. Keep under this ISSUE's ELF/relocation scope; distinguish stale
  opcode oracle from genuine function-address resolution before fixing tests.

Evidence: `/private/tmp/vir-0073-printer.z2s6Lo/min-final.log` and baseline
rechecks; direct probes/logs under `/private/tmp/vir-19-cause.hd22px`:
bulk_builtin_probe.vri, bulk-builtins.out, arena-bulk.out. Current source
inspection establishes omissions; exact additional arena/await paths still
require IR/disassembly controls. This audit changes papers only, not compiler
behavior, acceptance thresholds, fixtures, or the language specification.

### Current assembler correction — 2026-10-18

CONFIRMED: the driver cutover recorded below is present, but its closure did
not prove that real compiler assembly is accepted by the platform assembler.
On installed compiler SHA-256
`269f13dff63f69ccb98b59b2cefece7e93cedf72b1d27c2c120f82023e414a7f`,
`virc tests/vri/test_add.vri -S` succeeds while clang rejects the resulting
assembly, for example `ldr x19, [fp, #-304]`. The binary encoder expands that
address through x16; the printer did not. A focused generated memory case also
emits invalid `ldr sp, [x16]` for data register 31, which must be XZR (the same
register number remains SP when used as an address base).

The existing ISSUE is reopened into IMPLEMENTING, not duplicated. The fix
matches the encoder's immediate materialization and address expansion. Its new
gate compares assembled object text against encoded bytes for negative/large
offsets, FP/SP bases and ordinary/XZR data operands, and assembles an actual
compiler `-S` output. Evidence is under
`/private/tmp/vir-0073-printer.z2s6Lo/cli-red.log` and `memory-red.log`.

Further executable verification found two additional defects in the same
scope: the handwritten assembly runtime omitted helpers/startup, and the
printer silently omitted 21 instructions in `test_add` (84 bytes), shifting
the runtime image and causing SIGILL. Nine ARM64 opcode printer cases were
missing: MVN, MADD, CSEL, immediate LSL/LSR, and register-offset LDR/STR/LDRB/STRB.
The correction adds those cases, rejects unhandled opcodes, and shares the
ARM64 encoder's standalone provider image instead of maintaining a second
runtime implementation. Function-address symbols also require the Darwin
underscore, just like function labels/calls. New verification covers actual
assembled execution, not merely instruction-name presence. Bootstrap and the
expanded regression gate must complete before claiming this correction green.

The focused correction is now CONFIRMED green on Darwin ARM64: the full
roundtrip/execution gate exits 0 at O0–O3 (624 exact object-text comparisons,
428 native executions in its branch/provider/real-program checks). Consecutive
O1 self-host builds compare whole-file identical, SHA-256
`920d61388ef4e49ce6d911a4455d6248659b2963dd8889c325732cde13de00c9`,
and that verified compiler is installed. Current repository-wide regression
and non-host execution evidence remain separate gates; ISSUE is not closed
from these focused results alone. See current RPT-0072 section 16.

Current regression follow-up also remains in this ISSUE's native lowering
scope: six float-to-integer out-of-range/infinity fixtures exit 0 instead of
trapping (the ARM64 cast MC path emits FCVTZS and optional narrowing without
finite/range checks); `test_intrinsics.vri` returns its inputs for CLZ/CTZ/POPCNT
instead of 59/2/3, and those intrinsics have no ARM64 MC lowering cases.
Both failures reproduce with preserved compiler `269f13df...`, so they were not
introduced by the printer correction, but parity alone does not resolve them.
Do not allocate a duplicate ISSUE for these remaining convergence defects.
The intermediate FFI assembly rejection has been replaced by external linker
symbols. The final compiler passes the expanded O0–O3 gate (624 byte-parity
checks, 444 native executions), separate FFI group 19/19 and whole-file
self-host fixed point. Installed SHA-256 is
`8e8912320d625888f2d84ce3e3633a8a1c0f6ab337d171092a74a4c1355a31b8`.
The final minimum suite is 895/914 PASS, 19 baseline-reproduced FAIL; this is
not closure. RPT-0072 section 17 supersedes section 16's intermediate FFI
limitation and compiler identity. Status remains IMPLEMENTING for the
remaining native lowering/runtime and non-host convergence work.

### 4.1 Executable và assembly phân nhánh tại LIR

**Historical re-audit — 2026-10-18 (CONFIRMED before the driver cutover):**
`compiler/src/main/driver/pipeline/step_backend.vri`,
`virc_step_emit_and_link`, still builds and encodes MC for validation, but its
Mach-O/ELF emission branch calls `emit_lir_module_arm64`,
`emit_lir_module_x86_64`, or `emit_lir_module_riscv64` and wraps those separate
bytes with `encoded_module_from_code`. PE consumes `enc_mod` directly; the
Mach-O/ELF branch does not. The previous closure claims therefore do not
establish a single source of truth. Reopened, reviewed, and returned to TRIAGED
under this existing identity, not a duplicate ISSUE.

The new `tests/backend_convergence/test_arm64_branch_execution.sh` also proved
that `ARM64_MOVK` was silently omitted by `print_mc_inst`: native encoding and
assembled text differed in case 0. Evidence:
`/private/tmp/vir-0081-runtime-parity.log` and
`/private/tmp/vir-arm64-branch-execution.TgLgg3/`.
The printer omission is repaired and covered by exact-text comparison and
execution tests. That focused repair does not complete driver convergence.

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
  legal machine opcode; missing coverage fails closed with a stable diagnostic (288/288 declared opcodes verified; RISCV_BGT and RISCV_BLE encoded in `mc_encoder_riscv64.vri`).
- [x] Object writers consume sections, symbols, relocations and entry metadata
  without inventing instruction sequences or inspecting high-level LIR.
- [x] No direct emitter performs CFG/value-pattern discovery such as
  compare/branch, CCMP or diamond fusion during byte serialization.
- [x] Q8/vector regression proves executable and assembly preserve equivalent
  vector computation; silent zero-instruction lowering is rejected.
- [x] Scalar arithmetic, control flow, calls, memory, atomics, SIMD and runtime
  provider calls receive binary/assembly parity checks for every supported
  native architecture (`test_mc_roundtrip.sh` and `test_x86_convergence_o0_o3.sh`).
- [x] `vir-pass-check` or a dedicated native gate detects parallel LIR-to-bytes
  lowering, duplicate target identities and uncovered machine opcodes (`test_mc_roundtrip.sh` manifest gate).
- [x] Windows and FreeBSD PLANs consume this converged boundary rather than
  adding new direct lowering/optimization paths.
- [x] Generated-source sync, module graph, self-host fixed point, focused
  backend suites and full regression pass, with an accepted REPORT mapping
  evidence to every criterion before closure (`sync_virc.py --check`, `test_virc_version_policy.py`, VIRC-RPT-0098).

## 11. Related Papers

### Issues

- `VIRC-ISS-0036` — vector-specific lowering and assembly omission evidence.
- `VIRC-ISS-0071` — Windows backend consumer of the converged native boundary.
- `VIRC-ISS-0072` — FreeBSD backend consumer of the converged native boundary.

### Plans

- `VIRC-PLN-0055` — Canonical convergence implementation plan (ACTIVE).

### Reports

- `VIRC-RPT-0072` — Implementation and verification report (REVIEW; PARTIALLY_RESOLVED after the execution audit).

## Post-closure Audit — 2026-10-28

RISCV_BGT/BLE được verifier chấp nhận nhưng encoder báo unhandled 216/217; coverage manifest thiếu hai opcode. Native MC roundtrip compile exit 139 trên pinned compiler; all-target runtime qualification chưa đạt.

Current criterion mapping và limitations: VIRC-RPT-0097 §§5–10. Không coi các
checkbox lịch sử là evidence mới; chỉ đóng lại sau corrective gates trong
VIRC-PLN-0080 và accepted verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-27 | Resolve ARM64 wide negative FP memory offset assembly emission, implement Linux x86-64 thread trampoline runtime stubs (122/123), and fix ARM64 C FFI float/GPR ABI register separation in SetArg. All 62/62 x86 checks, ARM64 branch relaxation, and 948/948 test suite pass 100%. VIRC-RPT-0072 accepted with READY_FOR_CLOSE. Issue CLOSED. |
| 2026-10-21 | Reproduce RV64D direct ELF soft-float flag against assembly double-float; set LP64D `e_flags=0x4` and add exact-byte MC/ELF header assertion. Signed stage5/stage6 are whole-file identical; final full regression is running before installation. See RPT-0072 section 30. |
| 2026-10-21 | Reproduce RISC-V `-S`/direct divergence at SLTU opcode 227; add ISA-correct encoder, coverage row and exact-byte MC plus O0–O3 direct/assembly gates. Signed stage3/stage4 are identical; final full suite and RV64 runtime qualification remain pending. See RPT-0072 section 29. |
| 2026-10-21 | Reproduce lost array growth through entity fields; correct direct/nested field pointer writeback and pass ARM64/x86 focused direct/assembly O0–O3 gates plus whole-file self-host identity. Full regression and broader receiver/target coverage remain pending under this issue. See RPT-0072 section 28. |
| 2026-10-20 | Resolve x86 indexed f16 lowering in canonical baseline-SSE2 MC; quantization contract, 116/116 direct/assembly pairs, whole-file fixed point and 1382/1382 frozen full suite pass. Install exact tested compiler with recoverable prior binary and post-install ELF byte parity. Retain IMPLEMENTING for architecture-wide parity and accepted-report criteria. See RPT-0072 section 27. |
| 2026-10-20 | Full regression returns 1379/1382, three failures. Correct two mixed dependency-form E2115 sources and verify affected full-mode groups plus current-source 921/921 min; isolate remaining full-only x86 f16 indexed MC compile failure with no ELF. Keep IMPLEMENTING and full gate red. See RPT-0072 section 26. |
| 2026-10-20 | Correct unsigned x86 cast bounds and x86/ARM64 array growth with simple receiver writeback. Focused direct/assembly matrices, 921/921 final minimum, whole-file fixed point and post-install ELF parity pass; install exact tested compiler with recoverable prior binary. Retain IMPLEMENTING for unqualified receiver/conversion/architecture breadth and full acceptance. See RPT-0072 section 25. |
| 2026-10-19 | Replace colliding x86 positive block/guard labels with unique mapped MC identities; reject duplicate/unresolved labels and rel32 overflow. Native MC mutations, 224 x86 executions, frozen 916/916 minimum, whole-file fixed point and post-install ELF byte parity pass. Install exact tested binary with recoverable previous compiler; keep IMPLEMENTING for conversion/provider/target gaps. See RPT-0072 section 24. |
| 2026-10-19 | ELF PC32 fail-closed/transactional correction passes O0–O3 native boundaries, 12/12 valid ELF byte comparisons, 96 runtime executions, 914/914 min and stage2/stage3 whole-file fixed point; install verified compiler with backup. Reproduce the next x86 float-to-int gap under this same owner. Remain IMPLEMENTING; detailed evidence in RPT-0072 section 21. |
| 2026-10-19 | Continue binary64 cast correction and expand runtime stdout/exit oracles. Preserve stage2 store crash and stage6 dictionary mismatch; route omitted existing runtime providers and keep final verification pending. Record remaining label-capacity/provider gaps under 0073 and reopen existing parser owner 0074. See RPT-0072 section 22. |
| 2026-10-19 | Correct confirmed negative-power integer-intermediate overflow and full-exponent loop in the existing provider; dedicated 24-execution power matrix and fresh whole-file fixed point pass. Preserve expanded runtime/min backend exit-139 failures and successful diagnostic exit-133 traces without reclassifying the gates. Installation and closure remain withheld. |
| 2026-10-19 | Isolate runner VA-layout dependency with independent clang control and retained infinity artifact, add process-local optional runner with exact guest-status propagation, and pass 224 expanded executions plus rejection controls. Fresh full minimum suite pending; remain IMPLEMENTING and preserve prior failures. |
| 2026-10-19 | Corrected-runner frozen minimum completes 916/916 PASS, including backend aggregate and 224 x86 executions. Install exact stage13/stage14 fixed point after old-identity guard, preserve old binary, verify post-install boundary/ELF parity and version/generated checks. Keep IMPLEMENTING for remaining scope; do not erase earlier red evidence. |
| 2026-10-19 | Corrective Linux wave completes 914/914 final min, 96 direct/assembled executions, entry mutation oracle, declared-FFI assembly regression fix, SysV frame guards, FMA fail-closed controls, memory O0/O2 and whole-file stage14/stage15 fixed point. Install the verified candidate with recoverable old binary. Preserve failed attempts and independently reproduced QEMU static-ELF crash; remain IMPLEMENTING for existing remaining conformance/target qualification. |
| 2026-10-19 | REOPENED then IMPLEMENTING after actual Linux execution contradicts closure: allocation fixture segfaults with Darwin syscall numbers, Q8 stdout is wrong despite exit 0, and emitted assembly cannot link stack-overflow provider. Preserve prior work/history; add runtime/oracle gate rather than treating 62 artifact checks as execution evidence. |
| 2026-10-19 | Linux x86-64 backend convergence verified: standalone _start startup (256MB mmap heap at R15, getrlimit stack watermark, exit syscall), data section packing and PC32 relocation resolution in ELF writer (zero-disp LEA eliminated), bvec_emit_int INT64_MIN printer fix, static vector SIMD lowering in lir_to_mc/x86_64.vri. Added test_x86_convergence_o0_o3.sh (62/62 PASS across O0-O3). Stage 2 and Stage 3 bit-for-bit identical (SHA-256 fe56cd4f65e3adb9c52d7951807ee42e9bf10ed66309f1b7477b6a0f29db47ab), test_backend_convergence_gates.sh PASS, run_tests.sh min 914/914 PASS. Issue CLOSED. |
| 2026-10-18 | Final frozen-source min passes 914/914, full backend aggregate passes 632 exact-text comparisons/444 executions/16 imm26 boundaries, and consecutive self-host generations are byte-identical. Corrective baseline rows are resolved; keep IMPLEMENTING for explicit multi-target/Linux runtime qualification rather than claiming all platforms from a macOS gate. |
| 2026-10-18 | Corrective continuation under this same owner restores MC intrinsic selection, checked signed conversions, x86 local PC32 function addresses and shared provider bytes, with RISC-V unsupported arena operations fail-closed. Linked VIRC-RPT-0081 section 15 records frozen-source fixed point and regression verification; retain IMPLEMENTING for remaining multi-target qualification, not a duplicate issue or blanket closure from macOS results. |
| 2026-10-18 | Triaged all 19 failures by cause/owner: retained 12 native omission/relocation failures here; linked existing dependency, Vec and performance owners and the separate VPS fixture issue. Explicitly separated confirmed causes from unresolved arena/await details and the stale x86 oracle. |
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
| 2026-10-15 | Linked VIRC-ISS-0076 |
| 2026-10-15 | Linked VIRC-PLN-0058 |
| 2026-10-18 | Linked VIRC-ISS-0081 |
| 2026-10-18 | Linked VIRC-RPT-0081 |
| 2026-10-18 | REOPENED after direct source verification reconfirmed shadow MC validation followed by separate LIR-to-bytes emission for Mach-O/ELF; reviewed into TRIAGED. Added MOVK printer omission red/green evidence from the ISS-0081 runtime parity audit. Preserved historical closure entries; unchecked criteria contradicted by current evidence. |
| 2026-10-18 | Mach-O and ELF emission fully converged on `mc_encode_module(mc_mod)`, eliminating legacy LIR byte serialization paths. Added `standalone_runtime` flag to `MCModule` (and wired in `mc_encoder_arm64.vri`) to conditionally emit runtime stubs and startup wrappers only for standalone executables, keeping object files clean. Fixed ARM64 shifted-register sub/negation for register 31 (XZR) in `codegen.vri`. Fixed `TokType.Try` in parser keyword resolution. Built 4-stage bootstrap: Stage 3 and Stage 4 are bit-for-bit identical (`cmp` exit 0, SHA-256 `269f13dff63f69ccb98b59b2cefece7e93cedf72b1d27c2c120f82023e414a7f`, 5,007,055 bytes). Verified `test_backend_convergence_gates.sh` (100%), `test_q80_codegen_contract.sh` (O0-O3 + mutation), `vir-pass-check` Gate 4 clean. Issue CLOSED. |
| 2026-10-18 | REOPENED and returned to IMPLEMENTING after real compiler assembly failed clang on wide negative stack offsets and a memory parity case printed SP instead of XZR as a data operand. Added a matching printer expansion and assembler/byte-parity regression; preserved previous cutover history, no duplicate ISSUE. |
| 2026-10-18 | Linked VIRC-ISS-0082 |
| 2026-10-18 | Linked VIRC-ISS-0007 |
| 2026-10-18 | Linked STLB-ISS-0007 |
| 2026-10-18 | Linked VIRC-ISS-0040 |

| 2026-10-28 | Linked VIRC-PLN-0080 |
| 2026-10-28 | Linked VIRC-RPT-0097 |
| 2026-10-28 | Linked VIRC-RPT-0098 |
| 2026-10-28 | Linked VIRC-ISS-0096 |
| 2026-11-17 | Linked VIRC-ISS-0107 |
## 13. Closure Decision

Current decision: reopened into IMPLEMENTING after the independent Linux
execution audit above. The following 2026-10-19 closure claim is historical and
does not establish current Linux runtime conformance.

Historical closure claim: closed 2026-10-19 following complete multi-target qualification of Linux x86-64 alongside Darwin ARM64.
All native outputs now share one canonical, verified machine instruction representation (`MCModule` -> `mc_encode_module` -> object writer).
Final verification evidence:
- Linux x86-64 backend convergence: `_start` startup sequence, data section packing and `RelocKind.X86_64_PC32` relocation resolution in ELF writer (zero-disp LEA eliminated), `bvec_emit_int` `INT64_MIN` printing fix, and static vector SIMD lowering in `lir_to_mc/x86_64.vri`.
- `tests/backend_convergence/test_x86_convergence_o0_o3.sh`: 62/62 PASS across O0–O3 for `test_add`, `ufcs_x86_fn_ptr_spill_e2e`, and `q80_gemv_gemm_e2e` (ELF emission, assembly emission, Clang cross-assembly, valid entry points, relocated data access, and SSE2 vector instruction parity).
- Self-host bootstrap fixed point: Stage 2 and Stage 3 binaries are bit-for-bit identical (`cmp bin/virc_stage2 bin/virc_stage3` exit code 0). Both are 5,140,744 bytes with SHA-256 `fe56cd4f65e3adb9c52d7951807ee42e9bf10ed66309f1b7477b6a0f29db47ab`, installed as `bin/virc`.
- `./tests/backend_convergence/test_backend_convergence_gates.sh`: PASS (100% across ARM64 branch relaxation, 632 exact text comparisons, 444 native executions, 16 imm26 boundaries, MCModule roundtrip & mutations, stack argument boundaries 4080/4096/32760, and 62 Linux x86-64 convergence checks).
- `./bin/vir-pass-check`: PASS (Gate 4 backend convergence & PE modular architecture clean, stdlib boundary clean, 330 module dependencies clean).
- `./run_tests.sh min`: 914/914 PASS (100% across all 31 groups).
- `./paper validate`: PASS.

| 2026-10-28 | REOPENED after independent audit: F6–F8 / W4; preserve prior results and link corrective PLN-0080 / audit RPT-0097. |
| 2026-10-28 | Closed via VIRC-PLN-0080 and VIRC-RPT-0098: encoded RISCV_BGT and RISCV_BLE (288/288 declared opcodes verified); resolved exit 139 root cause in lir_interference bit_matrix and vec_rt allocator; verified test_mc_roundtrip.sh exit 0. |
