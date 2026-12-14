# Independent GPU and Windows implementation audit

Date: 2026-11-05, Asia/Ho_Chi_Minh.
Installed compiler: bin/virc 2026.2.30, SHA-256
`e4c916b899fe53693b67b54cf24171b57236389483933f281f6e7a52571faf3a`.
The repository has extensive pre-existing changes. This reviewer changed only
two focused probes, their existing module.list mappings, and this evidence
directory. Implementation, installed binaries, SPECs and paper statuses were
not changed.

## Assessment

**Metal has an actual hardware runtime path and passes the retained positive
matrix on this host. Vulkan Q8 GEMV is a CPU implementation with confirmed
numeric defects, not verified hardware compute dispatch. Windows PE emission
and the local structural gates work, while general foreign imports and current
file-I/O/Vulkan consumer compilation remain incomplete.**

GPU work is implemented primarily as stdlib host runtime providers under
`stdlib/vir/gpu/`, rather than a compiler target that emits CUDA/PTX/SPIR-V from
arbitrary Vir code. `kernels.vri` contains MSL strings for several operations;
the executable dispatch surface inspected here is Q8 GEMV. A CUDA enum or a
GEMM shader string does not establish an operational CUDA or GEMM provider.

## Existing owners and closure decisions

- **VIRC-ISS-0092 / PLN-0069 / RPT-0102:** Metal provider, GPU façade,
  numerical validation and inference dispatch. ISSUE is CLOSED and REPORT
  ACCEPTED. Hardware positive tests are confirmed here, but the shared copy
  bounds defect and missing positive-size dispatch bounds checks contradict
  a blanket safe invalid-input certification. Recommend reopening this scope
  or explicitly linking an accepted memory-safety follow-up before closure.
- **VIRC-ISS-0098 / PLN-0085 / RPT-0105:** Vulkan and cross-platform GPU.
  ISSUE is CLOSED, PLAN COMPLETED, REPORT ACCEPTED / READY_FOR_CLOSE. Recommend
  REOPENED and a follow-up report conclusion: GPU execution, numerical parity
  and Windows loader support are not implemented as claimed.
- **VIRC-ISS-0071 / PLN-0056 / RPT-0073:** Windows native ABI/runtime/PE.
  ISSUE IMPLEMENTING, PLAN ACTIVE, REPORT DRAFT / REQUIRES_FOLLOWUP. These
  states correctly reflect incomplete platform verification.
- **VIRC-ISS-0075 / PLN-0057 / RPT-0076:** Windows bootstrap and FFI
  classification. ISSUE is REOPENED; the accepted report is historical.
  Current file-I/O compilation and non-aggregate Gate 7 remain relevant here.
  VIRC-ISS-0080 was REJECTED as a duplicate; do not allocate or use it as a
  second owner for that gate problem.

These are audit recommendations; no lifecycle transitions were performed.

## P1: GPU façade copies ignore logical buffer sizes

`stdlib/vir/gpu/gpu.vri:259–281` checks pointers, then copies exactly `bytes`
without comparing it to `GpuBuffer.size`. It bypasses the Vulkan provider's
own bounded copy helpers.

Retained probe: `../gpuCopyBoundsAudit.vri`. Three physical allocations are
64 bytes, while the declared device buffer is eight bytes. A 16-byte upload
changes the guard at byte 8 from 17 to 42; a 16-byte download changes the host
destination guard from 99 to 42. No physical allocation is overrun by the
probe: extra storage intentionally makes the logical-boundary violation
observable without invoking undefined memory access.

At O0/O1/O2/O3: build exit 0, executable exit **1**, both guard checks fail.
Real eight-byte buffer storage can therefore be accessed beyond its advertised
extent by the same unchecked public loop. Reject negative/oversized lengths
and propagate a clear result; do not silently certify an unsafe transfer.

Source inspection also finds no checks against matrix/activation/output sizes
in `metal_dispatch_q8_gemv_ext:281–285` or the Vulkan GEMV path. Positive sizes
can still request a stride smaller than the Q8 row footprint, a matrix end
beyond allocation, or output capacity below rows*4. The retained Metal
negative gate covers zero dimensions, negative offset and null handles only.
No intentionally out-of-range hardware dispatch was run. Add checked arithmetic
and validate Q8 tail footprints, matrix offset/row stride, activations and
output capacity before submitting commands or touching host memory.

## P1: Vulkan GEMV reports success without GPU compute and writes wrong data

`stdlib/vir/gpu/vulkan.vri:925–983` executes host scalar loops over mapped
pointers. It never calls vkCmdDispatch, vkQueueSubmit or vkQueueWaitIdle.
Those symbols are loaded elsewhere, but are not used by this GEMV function.
There is no hidden SPIR-V dispatch in this call path. A CPU fallback can be a
valid feature, but it must be named, exposed and verified as CPU execution.

The public-buffer probe `../vulkanGemvAudit.vri` supplies valid allocated host
memory and deliberately invalid GPU handles (`device_ptr=1`, `queue_ptr=0`).
It does not call a Vulkan driver. Dispatch nevertheless returns **1** for all
three cases, confirming that this path is entirely host-side. This fabricated
device is an isolated diagnostic technique, not evidence that real GPU
resource creation or validation succeeded.

All weights and activations are 1.0. Expected float32 results and observed raw
output bits:

- 32 columns: expected 32.0 / `0x42000000` (1107296256); observed **32**.
- 33 columns: expected 33.0 / `0x42040000` (1107558400); observed **32**.
- 1 column: expected 1.0 / `0x3F800000` (1065353216); observed **0**.

At each O0/O1/O2/O3: compile succeeds; **3/3 checks fail**, executable exit 1.
The source has two independent defects: `cols / 32` drops the trailing block,
and `_vk_write_u32(out_addr, 0, (total as int))` stores integer conversion,
not the IEEE-754 float32 bit representation. Scales/activations with special
or subnormal values also lack a verified conversion contract; this audit
does not claim an exhaustive floating-point matrix.

RPT-0105 §9 acknowledges a CPU-coherent path, but its summary, ACs and
conclusion certify a verified GPU kernel with identical numerical results and
no remaining work. The direct source and deterministic tests contradict that
certification. The passing Vulkan smoke test exercises only absence/fallback
on this host, not hardware compute or numerical parity.

## P1: Windows consumers still fail before PE emission

Direct cross-compilation at O0, both windows-x86_64 and windows-arm64:

- `win_smoke.vri`: compile exit 0; PE32+ machine types recognized correctly.
- `win_ffi_pos.vri`: compile exit 0. This fixture uses an unused foreign
  declaration and the recognized platform service; it is not proof of
  arbitrary external DLL calls.
- `win_pow_edge_cases.vri`: compile exit 0.
- `win_file_io.vri`: **compile exit 1, E3104**.
- `tests/gpu/test_gpu_vulkan_smoke.vri`: **compile exit 1, E3104**.

The used-foreign-import gate at
`compiler/src/main/driver/pipeline/step_backend.vri:260–263` rejects these
imports for PE. Keep unsupported contracts fail-closed; complete the provider,
symbol mapping and ABI classification rather than merely removing the guard.

Vulkan unconditionally declares POSIX `dlopen/dlsym/dlclose`; trying the string
`vulkan-1.dll` through dlopen is not an implementation of the Win32 loader.
No LoadLibrary/GetProcAddress path exists in this provider. The generic GPU
façade also imports Darwin-specific Metal bindings unconditionally. Platform
provider selection, target dependency closure and loader contracts therefore
need explicit Windows handling before claiming transparent Windows Vulkan.

## P2: Windows native gate can retain PASS after file-I/O failure

`tests/windows_conformance/test_windows_conformance_gates.sh:457` marks x64
passed after smoke. At 493–497, nonzero native file-I/O exit only prints
KNOWN_BLOCKER; it neither fails the suite nor clears the flag. This is the
existing issue-0075 finding, still present in current source. In this snapshot
file-I/O compilation fails earlier, but that does not repair the later
aggregation bug. Require every mandatory native subtest to succeed before
marking that architecture PASS.

This branch was inspected, not executed remotely. No Windows executables were
transferred to or executed on remote machines during this audit.

## Clean code and additional unverified risks

- Vulkan's newly introduced public exports (`vulkan_probe_library`,
  `vulkan_create_compute_pipeline`, `vulkan_dispatch_q8_gemv_ext`, etc.) use
  snake_case and public fields such as `device_ptr`. These are Vir APIs,
  not names imposed by the Vulkan C ABI. RPT-0105's claim of strict
  VIR-SPC-0020 conformance is therefore false. Define a reviewed camelCase
  public surface and migrate callers; preserve actual external vk* symbol
  spellings. This review did not bulk-rename legacy façade APIs.
- Device metadata in gpu.vri is hardcoded (memory sizes/core counts), not
  queried capability evidence.
- Global Metal/Vulkan initialization, pipeline cache and shutdown have no
  demonstrated concurrent-lifetime contract in this review. Thread safety,
  use-after-free resistance under concurrent shutdown, host/device barriers,
  all allocation-failure branches and floating-point edge conversions remain
  NOT_VERIFIED. No data-race or use-after-free repro is asserted here.

## Verified positive paths and environment limits

1. Local sandbox: Vulkan loader absent; retained Vulkan smoke **exit 0** on
   the explicitly unavailable/fail-closed path. This is fallback acceptance.
2. Local sandbox: Metal discovery false; Metal smoke and matrix exit 1 before
   dispatch. These are environment capability results, not proven Metal bugs.
3. Authorized host execution outside sandbox, using the same built binaries:
   **Metal runtime smoke exit 0**, 256 transfer bytes match, lifecycle cleanup
   completes. **Metal comprehensive matrix exit 0**, all eight gates pass:
   seven aligned/tail/offset numerical cases and the narrow invalid-input gate.
   These were O0 builds; hardware O1–O3 and inference/performance were not run.
4. Maintained Windows Gates **1–6d PASS**, local harness exit 0: x64/ARM64 PE
   format, sections, directories/imports/IAT, sampled ABI disassembly,
   unwind/epilogues/relocations, FFI rejection, positive intrinsic fixture,
   power opcodes and both negative slot-bounds contracts. Assertions printed
   by these scripts are structural/sample checks, not a proof that all ABI
   programs or native Windows execution work.
5. The local gates were run from temporary copies with only repo/output paths
   redirected and execution stopped before Gate 7. No bin/ artifacts were
   overwritten. The exact adapted scripts are retained under harness/. The
   original native scripts remain unchanged.
6. Neither wine nor wine64 is installed in this environment. Fresh physical
   Windows x64/ARM64 execution was **NOT_VERIFIED**, not PASS. Historical
   remote evidence in reports is not a fresh run of this compiler/artifact.
7. Native architecture checker: five gates, zero errors. Source sync, paper
   registry check and paper validation exit 0; **549 production / 3 examples**.
   Formatting/architecture gates do not detect the runtime defects above.

## Evidence and reproduction

From repository root, repeat each probe at O0/O1/O2/O3:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/vulkanGemvAudit.vri -O0 -o /private/tmp/vulkan-gemv-audit
/private/tmp/vulkan-gemv-audit
./bin/virc docs/evidence/acceptance-2026-11-04/gpuCopyBoundsAudit.vri -O0 -o /private/tmp/gpu-copy-bounds-audit
/private/tmp/gpu-copy-bounds-audit
./bin/virc tests/windows_conformance/fixtures/win_file_io.vri --target windows-x86_64 -O0 -o /private/tmp/win-file-io-audit.exe
./bin/virc tests/gpu/test_gpu_vulkan_smoke.vri --target windows-arm64 -O0 -o /private/tmp/win-vulkan-audit.exe
```

Runtime logs, failing build logs and structural gate output are in logs/.
Other build logs/binaries are under `/private/tmp/vir-backend-review/`.
Hardware Metal logs are distinguished with `.host.run.log` from the sandbox
capability checks. No full compiler rebuild, full repository regression,
inference model run, benchmark claim, Vulkan hardware test, arbitrary Windows
FFI execution or physical Windows verification was performed.

Source snapshot hashes:

- gpu.vri: `02e12f1cb09eb45d694e13f623c54b3a398095e6cf912cf49963d48643c4be39`
- vulkan.vri: `1702db58f915518a8eaf23f1cdf4a3f85b311d88b93feb2b1c444f117e739213`
- metal.vri: `e1ff8c3cad2ef62a2ec31888d54c4bdd0e17c109e5f98c1d19a8a469b6579ca4`
- Windows gate: `0f3a8b2b78846623f2a6b7acb40e3ba7e632938e6b327a7da55c4917ee053389`
- Bounds gate: `a504f176eb69d9748c88e248616b397cba6247a23bbb4d74b276b95d230fdfd4`
