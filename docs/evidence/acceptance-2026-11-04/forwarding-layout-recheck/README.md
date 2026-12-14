# Recheck after removing the traversal ceiling and preserving forwarding size

Date: 2026-11-04. This review adds a registered reproduction and evidence only;
runtime, compiler, SPECs and ISSUE status are unchanged by the reviewer.

Installed compiler: 2026.2.30, SHA-256
`8c5024be16a03bd11a0fb0f6f601e4b8b10de94edf801010e21c385d4e526cea`.

## Confirmed P1: string interpolation breaks later arena realloc

Reproduction: `../arenaAfterString.vri`. It uses canonical string interpolation
(`out "$left$right"`, VIR-SPC-0018 §12), then reallocates two valid native
buffers: one allocated before interpolation and another allocated after it.
The program does not write allocator headers, forge pointers or reset arenas.

Across O0/O1/O2/O3 the final fixture prints:

```text
leftright
REALLOC_BEFORE_STRING_PASS
```

It then exits **134**, before `REALLOC_AFTER_STRING_PASS`. Both buffers were
allocated with `alloc(16)` and passed to `heap_realloc(pointer, 32)` with intact
data. The buffer preceding the string passes and preserves 42; the later buffer
is rejected as invalid solely because a string allocation precedes it.

Cause confirmed by source inspection:

- `stdlib/vir/rt/alloc.vri:191–205` walks every preceding bump allocation as a
  16-byte arena header with flag 1 or -1 and a physical size at offset 0 or 16.
- `compiler/src/lower/lir_codegen/rt_stubs_base.vri:614–625` advances the same
  bump pointer for StrCat, but writes the string length at the allocation base
  and starts character data at offset 8. It does not emit that arena block
  header. The walker interprets string payload bytes as the arena flag and
  rejects the later, otherwise valid allocation.

The removed million-step limit and forwarded-size field fix their individual
reproductions; they do not establish a uniform layout for all producers sharing
the bump region. Allocation provenance must account for strings/interpolation
and other runtime producers as well as raw native allocations. Use consistent
allocation metadata or an independent boundary index, and preserve the native
string ABI. Do not weaken provenance checks to accept header-shaped payloads.
Add this mixed-allocation regression to the durable allocator suite.

## Repairs independently confirmed

Five retained fixtures were rebuilt and executed at each O0/O1/O2/O3:

- `arenaCountLimit`: **4/4 exit 0**, both success markers present.
- `arenaAfterPromotion`: **4/4 exit 0**, final success marker present.
- `arena_forged_header`: **4/4 exit 134**, intended invalid-pointer rejection.
- `port_overflow`: **4/4 exit 0**, oversized send returns false.
- `large_arena_realloc`: **4/4 exit 0**, data preserved.

Source inspection also confirms:

- The artificial million-step guard is removed and the O(K) traversal cost is
  documented; this review does not continue to report that removed limit.
- Vir runtime promotion and realloc preserve the old physical extent at
  hdr+16 for their forwarded blocks.
- Floating VFma in the RISC-V MC selector now returns failure with a diagnostic;
  its caller propagates failure, while successful arithmetic returns 1. The
  raw RISC-V emitter has the corresponding rejection. This is source-level
  verification, not RISC-V hardware execution or a direct VFma MC test.
- `rt_is_arena_block` is absent from stdlib allocator exports. The previously
  identified new public snake_case helper is now private.
- RPT-0104 is REVIEW / REQUIRES_FOLLOWUP and lists remaining work; all four
  stated ISSUEs remain REOPENED.

## Gates and verification limits

Source sync, version metadata and version policy all exit 0 (2026.2.30).
`./bin/vir-pass-check` passes all five gates with zero errors. Paper registry
check and validation exit 0: 547 production papers and three examples.

The full memory/borrow manifests, all backends, compiler fixed point and actual
two-thread SPSC stress were not re-run. Passing retained cases and structural
gates do not certify complete allocator or concurrency safety.

## Reproduce

From `/Users/gengyang/Vir-3.0`:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/arenaAfterString.vri -O0 -o /private/tmp/arena-string-review
/private/tmp/arena-string-review
```

Repeat with O1/O2/O3. Run logs and compiler/source hashes are under `logs/`;
build logs and native artifacts are in `/private/tmp/vir-forwarding-layout-recheck/`.
