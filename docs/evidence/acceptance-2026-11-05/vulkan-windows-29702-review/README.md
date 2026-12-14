# Independent Windows and Vulkan acceptance recheck

Date: 2026-11-05, Asia/Ho_Chi_Minh. Submitted attachment:
29702d9a-227e-4f72-a885-89423e7f0247. This review uses the configured
vir-windows runner; no new endpoint or credentials were introduced.

## Confirmed progress

Connected to Windows user msi/virtest. A fresh Win32_VideoController query
reports **Intel(R) Iris(R) Xe Graphics**, driver **31.0.101.4314**.
Both current Vulkan fixtures were cross-compiled from the checkout for
windows-x86_64 at O0/O1/O2/O3 and copied to a separate temporary directory,
C:/Users/virtest/AppData/Local/Temp/vir-audit-29702d9a/.

- Vulkan smoke: **4/4 executable runs PASS**, exits 0; the available-device
  branch runs, not merely the unavailable fallback branch.
- Current Vulkan matrix: **4/4 executable runs PASS**, exits 0, seven shapes
  and eight listed invalid-input cases per level. This is the fixture's actual
  numerical tolerance, not a bitwise comparison (see below).
- New positive physical-dispatch control: **4/4 PASS** at O0–O3. It uses real
  allocated/mapped buffers but sets their is_mapped eligibility flags false
  during dispatch, disabling the CPU fallback branch without unmapping real
  memory. A 1×1 GPU result must equal float32 bits 0x3F800000. This establishes
  actual working compute dispatch on this device for the control.
- Canonical tests/windows_conformance/test_windows_conformance_gates.sh:
  static gates complete and **all eight x64 Gate 7 subtests PASS**. The full
  script exits **2**, with x64 PASS / ARM64 BLOCKED because no Windows ARM64
  runner is available. This is partial cross-target acceptance, not all-green.
- A separate native Windows file-I/O compile/run also exits 0 and creates its
  expected file, using the installed compiler identified below.
- Native architecture checker: five gates / zero errors. Maintained compiler
  sync, metadata and version-policy checks pass at 2026.2.31. These maintenance
  scripts have no verified native replacement. Registry check and paper
  validation pass: 555 production / 3 examples. Scoped implementation diffs
  pass git diff --check.

## P1 — Failed queue submission is reported as successful dispatch

At stdlib/vir/gpu/vulkan.vri:1229, the return from vkQueueSubmit is discarded.
The vkQueueWaitIdle result is also discarded at line 1236, and the branch
returns 1 at line 1245. Begin/end recording results likewise require review.
The Vulkan API explicitly returns VkResult for submission and queue waiting;
errors cannot establish completed output or successful execution.

The new probe ../../acceptance-2026-11-04/vulkanDispatchFailureAudit.vri is
registered in the existing acceptance-2026-11-04/module.list.
The probe includes the implementation for a narrow fault-injection seam and
temporarily replaces only fp_vkQueueSubmit with a function that increments a
counter and returns -4 (VK_ERROR_DEVICE_LOST). The pointer is restored before
cleanup. No physical device loss or driver failure is induced.

The positive real GPU control runs first with CPU fallback disabled and passes.
The error case then confirms injection was reached exactly once, output
remains zero, yet dispatch reports nonzero success. At every O0–O3, the probe
build exits 0 and runtime oracle exits **1**. Final retained logs state:

```text
PHYSICAL_CONTROL_PASSED_NO_CPU_FALLBACK
SUBMIT_RETURNED_ERROR_DEVICE_LOST
OUTPUT_REMAINS_ZERO
ERROR_SUBMISSION_REPORTED_SUCCESS
```

Repair: check recording, submission and completion results, propagate failure
explicitly and follow Vulkan resource lifetime rules on each error path.
Do not return success with unchanged/stale output. Add failure injection to
durable tests and distinguish actual GPU success from an explicitly reported
CPU fallback. The observed defect is false success, not demonstrated physical
memory corruption.

Primary references:
[vkQueueSubmit](https://docs.vulkan.org/refpages/latest/refpages/source/vkQueueSubmit.html),
[vkQueueWaitIdle](https://docs.vulkan.org/refpages/latest/refpages/source/vkQueueWaitIdle.html).

## P2 — The matrix does not establish bit-exact float32 parity

The submitted transcript claims bit-exact output. The checked fixture stores
CPU reference values as integer(cpu_total * 1000), converts GPU values to
integer thousandths and accepts abs_diff <= 2 at lines 165–170. It uses only
activation 1.0 and scales 0.5, 0.25 and 0.125. This is a scoped tolerance oracle,
not a raw float32 bit comparison or general IEEE-754 conformance test.

Retain the passing numerical results with their actual scope. Either correct
the claim to the executed tolerance or add a raw-bit/declared-ULP oracle with
independent nontrivial float values and an explicit policy for exceptional
values. Do not infer complete float behavior from the current simple matrix.

## Windows bootstrap identity and closure limits

Gate 7 subtest 8 invokes a fixed installed path,
C:/Users/virtest/.vir/bin/virc.exe (script line 535). A direct --version query
reports **2026.2.11**, SHA-256
6BE01BC6B486BF0A7B739C0CFFC744B3565362F760FF6EC78FF16DBC62A01E25.
The current local compiler reports **2026.2.31**. Therefore the successful
native file-I/O compile/run verifies that installed seed, not a freshly built
Windows compiler corresponding to the current checkout. Gate 7 does not verify
the installed compiler's version/hash against the current cross-built artifact.

To satisfy the current-compiler bootstrap criterion, cross-build the current
compiler to an isolated artifact, record hashes, execute that same artifact
with the matching sysroot on Windows, and run the fixture from outside the repo.
Do not overwrite the runner's installed compiler merely to perform this audit.
VIRC-ISS-0075 is still REOPENED in the actual papers, with broad closure gates
unchecked; the submitted heading claiming completed acceptance of that issue
overstates its present lifecycle and evidence. Preserve the genuine eight
successful x64 subtests and explicit ARM64 limitation.

## Disposition

Recommend reopening VIRC-ISS-0098 and returning RPT-0105 to review for the
confirmed submission-error false success, while preserving the newly verified
real GPU execution. Keep VIRC-ISS-0075 open for its remaining current-artifact
and broad acceptance gates. New issue IDs are unnecessary for these findings.
This audit does not change production implementation or paper lifecycle states.

Report wording also needs to distinguish Apple Metal regression success from
Vulkan compute on macOS: the current listed macOS tests are Metal tests, and
this audit does not verify MoltenVK hardware execution. Linux and ARM64 Vulkan
hardware, concurrency, long-run allocation profiles and full repository tests
were not executed here. The shader bytecode disassembly is retained for source
traceability, not claimed as a large-buffer runtime test.

## Reproduction and artifacts

Build tests/gpu/test_gpu_vulkan_smoke.vri,
tests/gpu/test_gpu_vulkan_gemv_comprehensive_matrix.vri, and
docs/evidence/acceptance-2026-11-04/vulkanDispatchFailureAudit.vri with
bin/virc --target windows-x86_64 at each O0–O3. Run on a Vulkan-capable Windows
host. The two standard fixtures should exit 0; the failure-injection fixture
currently exits 1 after its positive GPU control passes.

The complete canonical Windows script was executed without weakening its
ARM64 exit policy. Windows PowerShell scripts and raw UTF-16 logs are retained
in logs/, with decoded UTF-8 versions for the final error probe and native
compiler checks. The initial probe printed integer primitives that the Windows
console path did not render usefully; it was rerun with fixed literal markers.
Only final marker logs are used for the error-path conclusion.

All current source hashes and exact test outputs are retained in logs/.
Local binaries remain under /private/tmp/vir-vulkan-29702-review. Remote test
files stay in the isolated audit directory; no installed binary was changed.
