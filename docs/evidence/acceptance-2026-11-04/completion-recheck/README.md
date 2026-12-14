# Independent review of submitted arena, Unicode, and GPU closure claims

Date: 2026-11-05, Asia/Ho_Chi_Minh. Submitted transcript: attachment
`3b734602-6235-4fa9-a59d-5c816fd2c491`. Native host: macOS ARM64.
Installed compiler: **2026.2.30**, SHA-256
`ef75a5bbd606db1d42e7ff20b7aef5b6b61e88493f47fd58a98b0c512927616c`.
This review adds four reproduction fixtures, mappings in the existing parent
module.list, and evidence. It does not change production implementation or
paper lifecycle states. Unrelated pending work is preserved.

## Result

The reported existing test totals are reproducible, but they do not justify
the unrestricted memory-safety and closure claims. Three memory correctness
findings and the compiler-version completion gap remain below. Recommend
reopening the existing owners **VIRC-ISS-0092** and **VIRC-ISS-0099**, and
returning their accepted reports to review with follow-up required. These are
within their original acceptance scope; new issue IDs are unnecessary.

The Unicode fix itself retains passing direct and group evidence. The earlier
specific MEM-ESC-006 regression blocker has been removed. Do not misattribute
the new promotion findings to the generated Unicode sets.

## Confirmed passing checks

- Full native memory manifest, O0: **149 PASS / 0 FAIL / 0 BLOCKED**, exit 0.
- Complete group 28: **18 PASS / 0 FAIL**, exit 0, including its filter
  regression gate and two new Unicode fixture rows at each optimization level.
  To avoid editing a live script, this review ran a fixed snapshot of
  run_tests.sh loaded into Bash with the repository script path as `$0` and
  argument `28`, preserving its working directory and behavior.
- Group 28 export oracle: **26,689,536 scalar comparisons PASS**, four runs
  of 6,672,384 at O0–O3 on Node Unicode 16.0, plus surrogate boundary checks.
- Original standalone `arena_string_escape.vri`: exact `vir-memory` output,
  build/runtime exits 0, at O0–O3.
- Actual Metal matrix: compiled the current
  `tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri`, then executed outside
  the sandbox to access physical Metal hardware: **all 9 gates PASS**, exit 0.
  This does not include integer-overflow inputs, which the new probe tests.
- Vulkan host-only arithmetic probe: **3 checks per level PASS**, O0–O3,
  build/runtime exits 0. The probe uses deliberately invalid device handles;
  its success is not evidence of a Vulkan GPU dispatch.
- Architecture checker: **5 gates / 0 errors**, exit 0. Source sync, version
  metadata consistency and version-policy scripts pass at 2026.2.30. These
  maintained maintenance workflows have no verified native replacement.
- Paper registry and VPS validation pass: **552 production / 3 examples**.
  Schema/link validation does not establish semantic closure or a missing
  per-issue compiler version increment.

## P1 — GPU offset guards overflow before comparison

At `stdlib/vir/gpu/gpu.vri:292`, the guard tests
`buf_offset + bytes > buf.size` after rejecting negative inputs. Both inputs
can be positive and their sum overflow signed int. The same pattern exists
in copy-from-offset (line 306) and buffer-copy (line 323). GEMV additionally
forms `cols + 31`, `rows * stride_bytes`, and byte counts before checking
capacity (lines 365–383); those paths need checked arithmetic too.

`../gpuCopyOverflowAudit.vri` creates a physically backed 64-byte host buffer
with logical size 8 and a non-null synthetic handle. A valid one-byte copy
first succeeds and is checked. Then offset `9223372036854775807`, bytes `2`
must reject with return 0 before access. At every O0–O3 the actual function
returns **1**, and the oracle exits **1**:

```text
VALID_COPY_PASS
OVERFLOW_COPY_RETURN
1
```

This exercises the shared CPU copy path, not a GPU driver. The fixture uses
synthetic handles only because these copy functions dereference mapped host
pointers directly. The preceding valid-copy control prevents a null-handle
early exit from masquerading as a bounds check. In particular, the older
`gpuCopyBoundsAudit.vri` has raw_buffer=0 and now exits before its size guard;
its unchanged canaries alone do not establish size-check coverage. The real
Metal gate 9 does test ordinary valid and invalid sizes, but not overflow.

Repair: reject offset greater than size first, then compare bytes against
`size - offset`; apply to both sides of buffer copy. Check all GEMV additions
and multiplications before forming byte extents. Add near-int-limit cases
and keep the valid-copy controls. The final probe exits before cleanup after
unexpected acceptance to avoid freeing potentially corrupted allocations.

## P1 — Forwarding header saves the wrong allocation extent

`compiler/src/lower/lir_codegen/rt_stubs_base.vri:192` repurposes X10 as the
destination payload address. Line 211 then stores that address into old
`hdr[16]`, whose contract is the original physical allocation extent. The
allocator provenance walk reads this field for forwarded blocks
(`compiler/src/rt/alloc/mmap_core.vri:151–156`). An address cannot be used to
advance to the next physical allocation.

`../promotionHeaderAudit.vri` returns a dynamically built string through an
explicit arena and function boundary, recording the source allocation's
extent before escape. The original mapped region is inspected immediately
after return, before any clobbering allocations. This is a low-level metadata
audit, not an application lifetime idiom. At every O0–O3 it prints the correct
string and forwarding flag -1, but **saved extent differs from original 48**;
the deterministic oracle exits **1**. One actual O0 run:

```text
vir-memory
ORIGINAL_EXTENT
48
FORWARDING_FLAG
-1
SAVED_EXTENT
483183820768
```

The address varies; the required invariant is exact extent equality. On x86,
source inspection finds a separate mismatch at
`compiler/src/lower/lir_codegen_x86/rt_stubs_base.vri:311`: R14 is payload size
(`total_size - 16`), but is stored as the full physical extent. x86 execution
was not performed. Both stubs must retain and save the original full extent;
test provenance traversal across forwarded blocks, not only printed strings.

## P1 — Public stdlib promoter still uses the old string layout

The repaired compiler module `compiler/src/rt/alloc/promote.vri` distinguishes
the extra string header. The active `alloc` registry entry instead maps to
`stdlib/vir/rt/alloc.vri`, whose exported `rt_promote_graph` still computes
`hdr = p - 16` unconditionally (line 1456) and returns the aligned object
payload pointer. Thus runtime implementations have diverged.

This is also selected for compiler-generated promotion when the function is
present: `lir_codegen/rt_stubs_math/stub_emit.vri:73–79` branches to the
resolved `rt_promote_graph` rather than using the new inline stub.

Two independent probes fail at every O0–O3, all builds exit 0, runs exit 1:

- `../explicitStringPromotionAudit.vri` constructs the verified native
  length-bearing layout in an arena allocation and calls the exported helper.
  Expected promoted length **10**, actual **1**.
- `../arenaStringWithAllocAudit.vri` uses ordinary string construction and
  arena return with `include alloc`, exercising automatic promotion through
  that alternate implementation. It prints `vir-memory`, but its native
  string length header is **1**, expected **10**. Passing console output alone
  hides the corrupted string representation.

Unify or synchronize the actual selected runtime and cover native string
length/content, nested graphs and reset/clobber with and without the alloc
module in scope. The 149 existing rows do not cover this counterexample.

## P2 — Compiler-changing issue was closed without its version increment

`compiler/version.json` remains public_version **2026.2.30**, internal_patch
**30**, last_completed_issue **VIRC-ISS-0036**. The rebuilt binary also reports
2026.2.30. VIRC-ISS-0099 changes canonical compiler sources, generated bundle,
and emitted runtime behavior, so `compiler/VERSIONING.md` requires exactly
one increment for that completed issue, plus verified official baseline,
rebuilt binary and metadata/bundle checks. A generic `--check` can pass when
all version fields are equally stale; it does not satisfy the per-issue gate.
The issue's checked completion criterion and RPT-0106 ready-to-close claim
therefore remain unsupported even apart from the runtime findings.

## Commands and scope

```sh
./bin/vir-test --manifest tests/memory_contract/manifest.tsv \
  --fixtures tests/memory_contract --virc ./bin/virc \
  --target macos-arm64 --opt-level -O0
./run_tests.sh 28
./bin/virc docs/evidence/acceptance-2026-11-04/gpuCopyOverflowAudit.vri -O0 -o /private/tmp/gpu-overflow-audit
/private/tmp/gpu-overflow-audit
./bin/virc docs/evidence/acceptance-2026-11-04/promotionHeaderAudit.vri -O0 -o /private/tmp/promotion-header-audit
/private/tmp/promotion-header-audit
./bin/virc docs/evidence/acceptance-2026-11-04/arenaStringWithAllocAudit.vri -O0 -o /private/tmp/promotion-alloc-audit
/private/tmp/promotion-alloc-audit
```

Repeat the three probes and explicitStringPromotionAudit at O1/O2/O3. The
four mappings are in the existing parent module.list. Current source hashes,
compile/runtime logs and successful gate logs are retained in `logs/`.
Runtime executables remain under `/private/tmp/vir-completion-review`.

The first metadata experiment assigned to an outer local without a function
return; it did not execute forwarding and was replaced by the verified
function-return probe. It is not counted as a finding. Final retained probe
logs correspond to the current fixtures. The supplied 224 sample-count claim
was not separately repeated in this review; the fresh group 28 and exhaustive
export evidence are reported with their actual scope.

Windows native runtime, Vulkan device dispatch, long-run allocation/leak
profiles, concurrency, and the full repository suite were not rerun. Existing
Windows/Vulkan open states remain appropriate; physical Metal numerical PASS
does not settle shared façade overflow safety. This review does not infer
new naming violations from unchanged legacy API spellings.
