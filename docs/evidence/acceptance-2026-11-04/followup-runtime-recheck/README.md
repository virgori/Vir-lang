# Recheck of the FMA / provenance / port follow-up — 2026-11-04

Conclusion: the retained small reproductions now pass their intended oracles,
but two valid allocator cases newly fail at every optimization level. Keep the
four stated ISSUEs REOPENED. This review adds only evidence, two registered
reproductions and their registry entries; it does not edit runtime/compiler
source, SPECs, installed binaries or ISSUE metadata.

Compiler: installed `bin/virc`, CLI 2026.2.30; SHA-256
`769b9c1e56a020dec6afaa0a918b06463a7245d0f08e8f1720166cdccff84f29`.
The hash matches `/tmp/virc-stage2`. This is an installed-stage identity check,
not an independently rebuilt stage2/stage3 fixed point.

## P1 — A million-step guard rejects valid allocations

`../arenaCountLimit.vri` first exercises four small allocations and successfully
migrates the last pointer. It then performs 1,000,001 allocations of 16 payload
bytes and reallocates the last one. At O0/O1/O2/O3 it prints:

```text
ALLOCATION_COUNT
4
ARENA_BYTES_ADVANCED
128
ARENA_COUNT_REALLOC_PASS
ALLOCATION_COUNT
1000001
ARENA_BYTES_ADVANCED
32000032
```

All four executions then exit **134** before the second success marker. The
32,000,032-byte advance demonstrates real retained arena allocations, not a
loop whose allocations were reset on each iteration.

Cause: `stdlib/vir/rt/alloc.vri:190` stops provenance traversal at
`guard < 1000000`; a legitimate later boundary is then classified invalid.
The compiler runtime and bootstrap prelude contain the corresponding logic.
This also introduces O(number of preceding allocations) work for each arena
provenance query. Repeated queries can accumulate quadratic traversal work.
Do not merely raise the guard: use validated allocation metadata/indexing or a
representation that preserves correctness without an arbitrary allocation-count
ceiling, and document the resulting cost model.

## P1 — Promotion breaks subsequent allocation-boundary traversal

`../arenaAfterPromotion.vri` allocates two small native blocks, promotes the
first using the exported runtime operation, then reallocates the second valid
block. O0/O1/O2/O3 all print:

```text
PROMOTION_SUCCEEDED
FIRST_HEADER_FORWARDING_FLAG
-1
```

All four then exit **134** before `REALLOC_AFTER_PROMOTION_PASS`.

The boundary walker at `stdlib/vir/rt/alloc.vri:197` always treats header word
zero as a size. Promotion replaces that word with the forwarding address and
sets flag -1 (`compiler/src/rt/alloc/promote.vri:72–74`; the stdlib version does
the same). Traversal across a forwarded predecessor therefore loses the next
allocation boundary and rejects an unrelated valid block. Account for both
normal and forwarded headers while preserving actual allocation extents.

## P1 — RISC-V fused-vector certification is unsupported by the selector

The x86 MC selector now rejects VFma up front. A real tensor FMA fixture
(`tests/strict_v2/fma_float_rectangular_e2e.vri`) compiled for linux-x86_64
exits 1 with the fused-tensor unsupported diagnostic; Wasm compilation exits 1
with E-WASM-UNSUPPORTED. These tests exercise tensor Fma; the VFma-specific
rejection is additionally confirmed by source inspection, not a generated
vector runtime test.

However `compiler/src/lower/lir_to_mc/riscv64.vri:179–182` still emits
RISCV_FMUL_D followed by RISCV_FADD_D for floating VFma. The raw RISC-V emitter
also uses separate multiply and add. The main RISC-V MC dispatcher routes VFma
to this selector. This contradicts the follow-up's broad claim that RISC-V
VFMACC has already been hardware-verified for the implemented fused-vector
contract. Correct that claim and implement a legal fused selection or an
explicit unsupported-operation result for this path. No RISC-V runtime execution
or hardware validation was performed in this review.

## P2 — A newly exported snake_case API remains in the patch

The working diff adds `rt_is_arena_block` to the stdlib allocator exports
(`stdlib/vir/rt/alloc.vri:1522`); this name is absent from HEAD. VIR-SPC-0020
§§1–3 and 11 prohibit new snake_case public stdlib APIs. Compiler-internal
symbols are excluded, but exporting this helper as a public stdlib API is a
separate decision. Keep a purely internal helper private or design the public
API with a conforming name and update its consumers. No external ABI spelling
requirement was established for this helper. Do not rename unrelated legacy
exports or add an unnecessary wrapper merely to mask the violation.

## Verified improvements and limits

- Forged-header repro: **134 at all O0–O3**, the intended rejection.
- Oversized port repro: **exit 0 at all O0–O3**, send returns false.
- Port lifecycle, close and 100 wraparounds: **12/12 exit 0** across O0–O3.
- 64 MiB realloc and below-boundary control: **8/8 exit 0** across O0–O3.
- Source sync, version metadata and version policy: **exit 0**.
- Native pass checker: **5 gates, zero errors**, exit 0.
- Registry check and VPS validation: **exit 0**, 547 production / 3 examples.
- Four ISSUEs are REOPENED; RPT-0104 is REVIEW / REQUIRES_FOLLOWUP as stated.
  Its Remaining Work section still says "None", which should be corrected.
- A consumer acquire barrier was added to pop/peek. The single-thread port
  results above do not certify SPSC operation on two threads. No producer/consumer
  stress, concurrent lifecycle test or cross-target ordering verification was
  performed here. The submitted status gives no corresponding stress evidence.
- The cited failing 21-row socket contract is `test_stdlib_socket_contract.vri`,
  not `net_socket_address_e2e.vri`. The previous EPERM environmental limitation
  remains distinct from any newly proven socket implementation defect.
- Full memory/borrow manifests and a fresh self-hosting fixed point were not
  re-run. Their earlier green results do not cover these new allocator cases.

## Reproduce

Run from `/Users/gengyang/Vir-3.0`:

```sh
./bin/virc docs/evidence/acceptance-2026-11-04/arenaCountLimit.vri -O0 -o /private/tmp/arena-count-review
/private/tmp/arena-count-review
./bin/virc docs/evidence/acceptance-2026-11-04/arenaAfterPromotion.vri -O0 -o /private/tmp/arena-promotion-review
/private/tmp/arena-promotion-review
```

Repeat with O1/O2/O3. Run logs are retained under `logs/`; original compiler
outputs and build logs are in `/private/tmp/vir-followup-recheck-20261104/`.
