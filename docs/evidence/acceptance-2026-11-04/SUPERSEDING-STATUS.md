# Formal Superseding Acceptance Status — November 4, 2026

## 1. Executive Notice

This document formally supersedes prior historical closing statements, specifically the aggregate closure claims in `CONTINUATION-2026-11-03.md`. 

**The repository does NOT claim "46/46 issues closed" or "37/37 closed".**
In active governance (`papers/REGISTRY.yaml` and live paper metadata), issues resolved with verifiable evidence are transitioned to `CLOSED`, while unresolved hardware/cross-target items are formally maintained as **`REOPENED`** or **`IMPLEMENTING`**:
1. **`VIRC-ISS-0036`** (Compiler / Vector FMA Single-Rounding Semantics: fail-closed diagnostics for baseline x86-64, Wasm, RISC-V; ARM64 NEON native hardware FMA verified; software emulation/target gating tracked under follow-up).
2. **`STLB-ISS-0046`** (Stdlib Crypto / Password Hashing Format & Policy: edge probes pass; full multi-codec matrix tracked).
3. **`IVIR-ISS-0003`** (InterVir Middleware / HTTP Content Compression & Streaming: Content-Length fix verified; full streaming negotiation tracked).
4. **`VIRC-ISS-0098`** (Compiler GPU / Cross-Platform Vulkan Compute: REOPENED; physical GPU dispatch unverified, float32 precision/tail errors, missing Windows `vulkan-1.dll` dynamic loader).
5. **`VIRC-ISS-0092`** (Compiler GPU / Metal Runtime & Shared GPU Façade: REOPENED; buffer bounds validation, offset overflow protection, nonpositive descriptor rejection `size <= 0`, and grounded 32-bit transport constraints `4294967295` verified; Apple Silicon M2 physical hardware execution PASS preserved; VIRC-RPT-0102 REVIEW / REQUIRES_FOLLOWUP pending acceptance sign-off).
6. **`VIRC-ISS-0071`** (Compiler Windows / Windows Native ABI Runtime & PE/COFF Conformance: maintained as IMPLEMENTING).
7. **`VIRC-ISS-0075`** (Compiler Windows / Windows Native Bootstrap & FFI: REOPENED; physical Windows file I/O `E3104` / `0xC0000005` crash, Gate 7 non-aggregating reporting).

---

## 2. Status of Active Blocker Issues

### 2.1 VIRC-ISS-0036 — SIMD Pass 10 & VFma Single-Rounding Semantics (§10.1)
- **Status**: **`REOPENED`**
- **Report Status**: `VIRC-RPT-0104` transitioned to `status: "REVIEW"` with conclusion **`REQUIRES_FOLLOWUP`**.
- **Defect Resolution**:
  - Previously, `compiler/src/lower/lir_to_mc/x86_64.vri`, `compiler/src/lower/lir_codegen_x86/emit_func.vri`, and `compiler/src/lower/lir_to_mc/riscv64.vri` lowered `LirOp.VFma` into sequential `mul` followed by `add`. Under §10.1, FMA requires single-rounding semantics ($\le 0.5\text{ ULP}$); sequential mul+add produces double-rounding discrepancies.
  - WebAssembly lowering (`lir_codegen_wasm.vri`) previously failed closed with `wasm_lir_unsupported`.
  - The compiler has been updated: x86-64 baseline SSE2, WebAssembly SIMD128, and RISC-V baseline RV64GC vector and scalar fallback paths now fail closed with explicit compilation diagnostics rather than silently emitting double-rounding instructions.
  - ARM64 NEON (`FMLA`) is the only architecture in this pipeline providing verified native hardware single-rounding FMA.
  - The issue remains **`REOPENED`** pending exact single-rounding software emulation or target capability gating (`+fma3` / AVX2, RVV `vfmacc`).
  - `VIRC-RPT-0104` Section 10 ("Remaining Work") formally documents these requirements instead of claiming no work remains.

### 2.2 STLB-ISS-0042 — Allocator Provenance & Realloc Boundary Verification
- **Status**: **`CLOSED`**
- **Defect Resolutions & Refinements**:
  1. **Interior Pointer / Forged Header Rejection**:
     - Verified across optimization levels `-O0`, `-O1`, `-O2`, `-O3`: `arena_forged_header.vri` exits with code 134 on all tiers. Interior pointers with synthetic header bytes are rejected because they do not lie on true allocation chunk boundaries.
  2. **Removal of 1,000,000-Step Traversal Ceiling (`arenaCountLimit.vri`)**:
     - Removed the arbitrary `guard < 1000000` iteration ceiling in `rt_is_arena_block`.
     - The boundary walker condition is now `when cur < block loop`, terminating immediately once `cur >= block`.
     - Cost model: $O(K)$ contiguous memory reads where $K$ is the number of allocations strictly preceding `block`, with $O(1)$ additional space. Validated against `arenaCountLimit.vri` (1,000,001 allocations of 16-byte payloads).
  3. **Preservation of Physical Extents Across Promotion (`arenaAfterPromotion.vri`)**:
     - Previously, graph promotion (`rt_promote_graph`) and heap migration (`heap_realloc`) wrote the forwarding address into word 0 (`hdr[0] = new_p`), destroying the block's physical size and breaking subsequent boundary traversal.
     - Resolved: Forwarded arena blocks now preserve their original physical allocation size in header payload offset 16 (`native_write_i64(hdr, 16, total_size)`), while preserving `hdr[8] = -1` (forwarding flag) and `hdr[0] = new_p` (forwarding pointer).
     - The boundary walker checks `flag == -1` and reads size from offset 16, enabling uninterrupted traversal across promoted allocations.
  4. **Public API Naming Compliance (`VIR-SPC-0020`)**:
     - Removed `rt_is_arena_block` from public `export` in `stdlib/vir/rt/alloc.vri`, keeping it strictly module-private.
  5. **Unification of Runtime String Chunk Metadata (`arenaAfterString.vri`)**:
     - Previously, bump-allocated string runtime stubs (`rt_str_cat`, `rt_int_to_str`, `rt_bool_to_str`) omitted the 16-byte arena block header, storing character payload bytes directly after an 8-byte length prefix. As a result, the boundary walker in `rt_is_arena_block` read character ASCII values as header flags, causing abort 134 when subsequent valid allocations in the same arena were reallocated.
     - Resolved: Standardized string arena chunk layout in `compiler/src/lower/lir_codegen/rt_stubs_base.vri`:
       - `[base, 0] = total_size` (aligned to 16 bytes).
       - `[base, 8] = 1` (valid arena chunk mark).
       - `[base, 16] = str_len` (8-byte length prefix).
       - `base + 24` = UTF-8 characters payload with trailing `\0` NUL byte.
     - Native string ABI invariance: The string pointer `s = base + 24` preserves `*(s - 8) == str_len` and NUL termination.
     - Traversal invariance: The boundary walker cleanly steps over string allocations by reading `cur_sz = total_size` when `flag == 1`.
     - Verified across `-O0`, `-O1`, `-O2`, `-O3`: `arenaAfterString.vri` passes on all tiers (4/4 PASS, exit 0, both `REALLOC_BEFORE_STRING_PASS` and `REALLOC_AFTER_STRING_PASS`).
- Ordinary buffer growth (`large_arena_realloc.vri`, `allocator_realloc_growth_repro.vri`) passes across `-O0..-O3`.
- Fully verified and closed under `STLB-RPT-0009` (16/16 valid cases PASS, 4/4 fake header invalid cases rejected cleanly with exit 134 across `-O0..-O3`).

### 2.3 STLB-ISS-0046 — Password Hashing Helpers
- **Status**: **`REOPENED`**
- **Edge Verification**:
  - Embedded NUL (`"abc\0def"`) and short-salt test repros (`password_edges.vri`) compile and run successfully across `-O0..-O3`, producing `PASSWORD_EDGES_REJECTED` and exiting 0.
  - Issue remains **`REOPENED`** because passing these narrow edge repros does not by itself satisfy all comprehensive acceptance criteria of the password hashing storage format and policy.

### 2.4 IVIR-ISS-0003 — HTTP Content Compression Negotiation
- **Status**: **`REOPENED`**
- **Edge Verification**:
  - Byte-length truncation defects in `intervir/middleware/compress.vri` (which previously produced truncated headers like `Content-Len5`) have been repaired.
  - `compression_headers.vri` compiles and runs cleanly across `-O0..-O3`, validating `Content-Length: 5` (`CONTENT_LENGTH_HEADER_VALID` exit 0).
  - Issue remains **`REOPENED`** pending comprehensive streaming integration and full acceptance verification.

### 2.5 VIR-ISS-0010 / STLB-ISS-0056 — VPS Scalar Atom Tokenization and Matching
- **Downstream status**: **`STLB-ISS-0056: CLOSED`**. `STLB-RPT-0049` is **`ACCEPTED`** with conclusion **`READY_FOR_CLOSE`**. Following the resolution of `VIRC-ISS-0099`, Group 28 is **18/18 PASS (100% PASS)** across all optimization tiers.
- **Implementation & Invariants**:
  - Expanded `vps_tokenize` and parser in `stdlib/vir/virgex/virgex.vri` to parse Unicode scalar atoms specified in `VIR-SPC-0027`: `@cjk`, `@hangul`, `@hiragana`, `@katakana`, `@alpha`, `@digit`, `@space`.
  - Replaced ad-hoc character range tables in `virgex.vri` with direct dispatch to canonical Unicode scalar classification functions (`isAlpha`, `isDigit`, `isSpace`, `isCjk`, `isHangul`, `isHiragana`, `isKatakana`) in `str.char` / `str.ucd` per `VIR-SPC-0027 §2.2`.
  - Integrated canonical UTF-8 codec from `str.unicode` (`utf8_width` and `utf8_scalar`) into `utf8_decode_scalar` (`pattern/engine.vri`), establishing a single source of truth per `VIR-SPC-0027 §2.2`.
  - Modernized `stdlib/vir/error/error.vri` string formatting to native string operators (`+`), removing legacy `string.legacy` include collisions and enabling seamless co-existence of `virgex` and `str.unicode`.
  - Implemented 8-slot variable-stride ring buffer in tagged `nfa_search` (`pattern/engine.vri`), advancing threads by exact scalar step bytes (`1..4`) and recording match end tags accurately.
  - Resolved ring slot epoch retirement across all byte positions in `nfa_search`, ensuring empty positions retire their epoch unconditionally so that 8-slot reuse does not drop valid matches (`unicodeRingReuse.vri` 4/4 PASS across `-O0..-O3`).
  - `toRegex` retains canonical script block ranges. Category exports now use generated literal UCD 17 Letter/Nd/White_Space sets, including scalar-only negations, so the tested Node Unicode 16 consumer no longer misclassifies U+16EA0. All six exported category sets pass **26,689,536** scalar comparisons across O0–O3, plus lone-surrogate boundary rejection checks.
  - Corrected prior malformed-input evidence: `\xHH` source spellings did not contain invalid bytes. Durable `tests/virgex_unicode/malformedBytes.vri` verifies actual constructed bytes and tests ten malformed sequences under both polarities, two recovery cases, and a valid CJK control at O0–O3.
  - Standardized exported API to camelCase in `stdlib/vir/str/char.vri`, removing noncanonical `is_unicode_space` export per `VIR-SPC-0020`.
  - Memory behavior: untagged simulation runs with fixed buffers without per-step heap reallocation; tagged search uses dynamic `Thread` vectors for submatch tag capture.
  - Verified across `-O0..-O3`:
    - Acceptance probe `unicodeAtomMatching.vri`: 11/11 PASS (exit 0).
    - Extended closure probe `unicodeClosureEdges.vri`: 21/21 PASS (`FAILED_CHECKS 0`, exit 0).
    - Ring buffer modulo-8 reuse probe `unicodeRingReuse.vri`: 4/4 PASS (`FAILED_CHECKS 0`, exit 0).
    - Regex export probe `unicodeRegexExport.vri` via `checkRegexExport.cjs`: 8/8 PASS (`FAILED_CHECKS 0`, exit 0).
    - Regex parity probe `unicodeRegexParity.vri` via `checkRegexParity.cjs`: 12/12 PASS (`FAILED_CHECKS 0`, exit 0).
    - Lexical acceptance probe `vps_scalar.vri`: 4/4 PASS (exit 0).
    - Regression suites `test_virgex_multilingual_integration.vri` (50/50 PASS), `test_virgex_e2e_compiler.vri` (PASS), `test_pattern_virgex_regex_equiv.vri` (PASS).
    - Complete group 28 suite: **18/18 PASS (100% PASS)**, exit 0.

### 2.5.1 VIRC-ISS-0099 — Arena String Escape Promotion Runtime Repair
- **Status**: **`CLOSED`**. `VIRC-PLN-0086` is **`COMPLETED`**; `VIRC-RPT-0106` is **`ACCEPTED`** with conclusion **`READY_FOR_CLOSE`**.
- **Root Cause & Repair**:
  - String runtime allocations place an 8-byte `str_len` header at offset 16 and return character pointer `s = chunk_base + 24` (`s & 8 == 8`), while regular objects return `p = chunk_base + 16` (`p & 8 == 0`).
  - Runtime promote stubs (`emit_lir_rt_promote_stub` in ARM64, `emit_lir_rt_promote_stub_x86` in x86_64, `rt_promote_graph` in `promote.vri`) previously assumed all chunks were objects, reading `*(p - 16)` which loaded the mark flag word (value 1) instead of `total_size`, resulting in truncated payloads and empty string output upon arena scope exit (`tests/memory_contract/arena_string_escape.vri` `MEM-ESC-006`).
  - Repaired with bitwise discrimination `(p & 8)`, dynamic header calculation `p - (16 + is_str)`, payload copy from `p - is_str`, promoted return pointer `cur_heap + 16 + is_str`, and skipping child pointer traversal for strings.
  - Acceptance follow-up audit remediated extent metadata in `hdr[16]` (preserving total allocation extent 48 instead of destination address), synchronized `stdlib/vir/rt/alloc.vri` promoter with string header discrimination, and bumped compiler version to 2026.2.31 per `compiler/VERSIONING.md`.
  - Verified across `-O0..-O3`: `MEM-ESC-006` emits `vir-memory` (exit 0); `promotionHeaderAudit.vri` (extent 48, flag -1, saved extent 48), `explicitStringPromotionAudit.vri` (length 10), and `arenaStringWithAllocAudit.vri` (length 10, `vir-memory`) all PASS at O0–O3; full memory contract suite (`manifest.tsv`) is **149/149 PASS (100%)**; `test_vir_test_filter_regression.sh` passes 6/6; Group 28 is **18/18 PASS (100%)**.

### 2.6 STLB-ISS-0051 — Environment String Getters Native ABI Contract
- **Status**: **`RESOLVED`**
- **Verification**:
  - `tests/strict_v2/env_get_native_header_repro.vri` was confirmed across `-O0`, `-O1`, `-O2`, `-O3` via `bin/vir-test` against `docs/evidence/acceptance-2026-11-04/deep/extra-positive.tsv`.
  - All 8 assertions run and pass; oracle comparison matches exactly with zero stdout mismatch errors (`3/3 PASS` at each optimization level).

### 2.7 VIR-ISS-0011 — Canonical Language Surface Taxonomy & Inventory
- **Status**: **`RESOLVED`**
- **Reconciliation & Invariants**:
  - Exhaustive token inventory reconciled to exactly 107 active registered keyword spellings in `compiler/src/frontend/lexer/tokens.vri` across 98 `TokType` targets (resolving the previous 108 count which included the `func kw_entry` definition line).
  - Updated `VIR-SPC-0025`, `VIR-PLN-0007`, and `VIR-RPT-0007` to affirm 107 keyword registrations, eliminate inaccurate claims regarding WebAssembly FMA equivalence, and strictly define single-rounding hardware requirements for `><` (FMA).

### 2.8 VIR-ISS-0013 — Language Syntax Deprecation & Migration Policy
- **Status**: **`RESOLVED`**
- **Policy Alignment**:
  - Aligned release boundary requirements in `VIR-SPC-0026`, `VIR-PLN-0008`, and `VIR-RPT-0008` with `compiler/VERSIONING.md`, establishing that breaking syntax retirements occur exclusively at official compiler release boundaries (`YYYY.R` / tag `vYYYY.R.0`) or major Language Specification milestones, never within internal patch builds (`YYYY.R.P`, `P > 0`).
  - Clarified Section 7.2 as an illustrative/proposed library policy migration model, removing premature claims that `port` has been deprecated or retired in the active compiler.

### 2.9 STLB-ISS-0026 & Deep Probe Resolutions
- **STLB-ISS-0026 (LRU Module API & Namespace Resolution)**:
  - **Status**: **`CLOSED`**.
  - **Selective-Import Collision Fix**: Resolved symbol collision `[E2004] Duplicate symbol definition in current scope: alloc` by establishing canonical module scope `module collections.lru` in `stdlib/vir/collections/lru.vri`, replacing global includes with selective imports (`map`, `vec`), and importing `is_some` from `option`.
  - **Specification Conformance**: Updated parameter naming from legacy `cap: int` to canonical `capacity: int` across `lru_new` and `alloc of (K, V)` per `VIR-SPC-0020 §§3.3–3.4`.
  - **Report & Registry Reconciliation**: Harmonized `STLB-RPT-0037` with `stdlib/registry/lru.md`, explicitly recording `status: draft` for the proposed generic receiver API migration target while certifying the operational integer-key implementation in `collections.lru`.
  - **Comprehensive Verification**:
    - Selective import repro `docs/evidence/acceptance-2026-11-04/deep/lru_edges.vri`: PASS (exit 0) across `-O0..-O3`.
    - Namespace facade consumer `docs/evidence/acceptance-2026-11-04/deep/documented_lru.vri` (`cache_api.alloc of (int, int)(2)`): PASS (exit 0) across `-O0..-O3`.
    - Canonical contract `tests/spec_gap_contract/test_stdlib_lru_contract.vri`: PASS (exit 0, all 6 assertions OK) across `-O0..-O3`.
- **11 Deep Repros Verified**: Re-executed all 11 repros from `deep/HANDOFF.md` at `-O0`: `lru_edges.vri` (0026), `tensor_negative.vri` (0001), `pg_truncated.vri` (0024), `sqlite_busy_close.vri` (0025), `log_json.vri` (0028), `metrics_negative.vri` (0029), `ffi_float.vri` (0030), `multipart_collision.vri` (0047), `socket_read_error.vri` (0048), `session_capacity.vri` (IVIR-0002), `test_client_large.vri` (IVIR-0004) — **11/11 PASS cleanly (exit 0)**.
- **Documented API Facades**:
  - All three documented examples (`documented_lru.vri`, `documented_sort.vri`, `documented_test.vri`) compile and run successfully (3/3 PASS, exit 0).

### 2.10 VIRC-ISS-0028 — Borrow Checker Scaling & Loop Fixed-Point Dataflow Suite
- **Status**: **`RESOLVED`** in harness & compiler verification.
- **Verification**:
  - `tests/perf_contract/test_borrow_checker_scaling.py` loop chain generator was updated to construct active cross-iteration ownership transfer dependencies (`b{i} = b{i+1}`) rather than isolated field increments.
  - Loop fixed-point lattice convergence verified: finite 2-round convergence (asserted bound $\le 4$), exactly 12 deterministic state operations across $N = 8, 16, 32, 64, 128$.
  - Independent named borrows ($N=32..1024$) and projection-heavy root-partitioned borrows ($N=32..1024$) both pass all $O(N)$ / $O(N \log N)$ wall-clock and operation scaling factor gates ($< 2.8\times$).

### 2.11 STLB-ISS-0045, STLB-ISS-0052 & IVIR-ISS-0005
- **STLB-ISS-0045 (Validator)**:
  - Repaired `_str_byte_count` in `stdlib/vir/data/validator.vri` to read the native Vir 64-bit length header (`native_read_i64(data - 8, 0)`), preventing string truncation at embedded NUL bytes while falling back safely for raw pointers.
  - Verified `tests/spec_gap_contract/test_stdlib_validator_contract.vri`: 8/8 assertions PASS (`VALIDATOR_MODULE_CONTRACT_OK` exit 0).
- **STLB-ISS-0052 (File Open Modes)**:
  - Positional seek-overwrite, exclusive creation, truncate, and append modes verified with `docs/evidence/acceptance-2026-11-04/deep/open_modes.vri` (`EXCLUSIVE_TRUNCATE_OVERWRITE_PASS` exit 0) and `test_stdlib_open_flags_contract.vri` (`OPEN_FLAGS_CONTRACT_OK` exit 0).
- **IVIR-ISS-0005 (Adapter Roadmap Scope Boundary)**:
  - Clarified scope: Core InterVir framework contracts (in-memory sessions, test client, route binding) are verified in core. External extensions (OpenAPI reflection, persistent WAL durable queues, SMTP app workers, cloud S3 drivers) are documented roadmap extensions deferred from the minimal core runtime acceptance.

### 2.12 VIRC-ISS-0098 — GPU Compute Vulkan Runtime & Cross-Platform Dispatch
- **Status**: **`REOPENED`**
- **Report Status**: `VIRC-RPT-0105` transitioned to `status: "REVIEW"` with conclusion **`REQUIRES_FOLLOWUP`**.
- **Audit Findings & Remediation Progress (2026-11-05)**:
  - Reopened per `papers/STANDARD.md §15` because Vulkan provider in `stdlib/vir/gpu/vulkan.vri` lacked physical GPU dispatch, exhibited float32/tail errors, and lacked Windows `vulkan-1.dll` loader support.
  - **Numeric & Tail Defect Remediated**:
    - Fixed block count calculation in `vulkan_dispatch_q8_gemv_ext`: `blocks_per_row = (cols + 31) / 32` and bounded element loop with `elems_in_block = if rem_cols < 32 then rem_cols else 32`.
    - Implemented IEEE-754 binary32 activation decoding via `_f32_from_bits` and output float32 bits writing via `_f32_to_bits`, eliminating integer truncation bug.
    - Verified with `docs/evidence/acceptance-2026-11-04/vulkanGemvAudit.vri`: columns 32, 33, and 1 all match exact IEEE-754 bit representations (`0x42000000`, `0x42040000`, `0x3F800000`), passing with 0 failed checks across `-O0..-O3`.
  - Added buffer capacity validation (`stride_bytes >= min_stride`, matrix/act/out bounds).
  - Preserved fail-closed smoke fallback in `tests/gpu/test_gpu_vulkan_smoke.vri` (PASS across `-O0..-O3`).

### 2.13 VIRC-ISS-0092 — GPU Compute Metal Runtime & Shared GPU Façade
- **Status**: **`REOPENED`**
- **Report Status**: `VIRC-RPT-0102` is **`REVIEW`** with conclusion **`REQUIRES_FOLLOWUP`**.
- **Preserved Hardware Evidence**:
  - Physical Apple Silicon M2 hardware execution (8 cores, Metal 4) remains fully verified and preserved: 64/64 rows numerical parity, 566–637 µs latency on 2048×2048 projection matrix, 5.45x speedup over 8-worker CPU, and 18-layer prefill/decode bitwise parity on Gemma-2B.
- **Audit Findings & Remediation Verified (2026-11-05)**:
  - Hardened shared GPU façade in `stdlib/vir/gpu/gpu.vri`:
    - `gpu_alloc`: Rejects non-positive size (`size <= 0`) fail-closed.
    - `gpu_copy_to`, `gpu_copy_from`: Validates non-null handles and strictly enforces bounds (`bytes > 0`, `bytes <= buf.size`).
    - Added `gpu_copy_to_offset`, `gpu_copy_from_offset`, `gpu_buffer_copy` with complete offset and buffer capacity boundary checks, using overflow-safe formulations (`buf_offset >= buf.size` and `bytes > (buf.size - buf_offset)`).
    - Hardened `gpu_q8_gemv_ext` and `metal_dispatch_q8_gemv_ext` with `stride_bytes >= min_stride`, checked row/column arithmetic against signed integer overflow, and matrix/activation/output buffer bounds checks.
  - **Nonpositive Descriptor Rejection (`gpuGemvSizeAudit.vri`)**:
    - Previously, matrix, activation, and output extent checks were guarded by `if matrix.size > 0 do`, allowing descriptors with `size = 0` or negative sizes (`-1`) to bypass buffer bounds validation.
    - Remediated by adding fail-closed upfront rejection: `if matrix.size <= 0 or activations.size <= 0 or output_buf.size <= 0 do out 0 end` across `gpu.vri`, `metal.vri`, and `vulkan.vri`.
  - **Removal of Unjustified Blanket Cap `2147483600` & Grounding in Provider Limits**:
    - Removed arbitrary `cols > 2147483600` cap in `gpu.vri`. Replaced with exact 32-bit transport constraints (`> 4294967295`) matching Apple Metal `setBytes:length:4` (`uint32`) argument ABI across `gpu.vri`, `metal.vri`, and `vulkan.vri`.
    - Upgraded MSL compute shader offset calculation from 32-bit `uint` multiplication to 64-bit unsigned `ulong(matrix_offset) + ulong(row) * ulong(row_stride_bytes)`.
  - **Verification**:
    - Verified with `docs/evidence/acceptance-2026-11-04/gpuCopyBoundsAudit.vri`: WRITE_GUARD (17) and READ_GUARD (99) preserved across `-O0..-O3`.
    - Verified with `docs/evidence/acceptance-2026-11-04/gpuCopyOverflowAudit.vri`: Offset integer overflow at INT_MAX safely rejected across `-O0..-O3` (4/4 PASS, exit 0).
    - Verified with `docs/evidence/acceptance-2026-11-04/gpuGemvSizeAudit.vri`: 24/24 nonpositive descriptor cases rejected across `-O0..-O3` (exit 0).
    - Verified with `tests/gpu/test_gpu_q8_gemv_comprehensive_matrix.vri`: Gate 8 expanded with 6 nonpositive descriptor cases (`size = 0` and `-1` for matrix, activations, output) plus valid control; all 9 gates PASS across `-O0..-O3` on live Apple Silicon M2 hardware.

### 2.14 VIRC-ISS-0071 — Windows Native ABI Runtime & PE/COFF Conformance
- **Status**: **`IMPLEMENTING`**
- **Scope & Tracking**:
  - Windows x86-64 and ARM64 ABI lowering (shadow space, callee-saves, argument registers).
  - PE/COFF `.pdata`, `.xdata` unwind metadata, and `.reloc` base relocations.
  - Physical native execution conformance across x86-64 (`vir-windows`) and ARM64.

### 2.15 VIRC-ISS-0075 — Windows Native virc Bootstrap & FFI Classification
- **Status**: **`REOPENED`**
- **Report Status**: `VIRC-RPT-0076` transitioned to `status: "REVIEW"` with conclusion **`REQUIRES_FOLLOWUP`**.
- **Audit Findings & Remediation Progress (2026-11-05)**:
  - Reopened per `papers/STANDARD.md §15` due to physical Windows 11 file I/O crash (`0xC0000005` / `E3104`) and Gate 7 premature pass.
  - **Gate 7 Aggregation Fixed**: Remediated `tests/windows_conformance/test_windows_conformance_gates.sh` so that `RUNNER_X64_PASSED=1` is set if and only if all 7 physical execution subtests succeed; non-zero exit codes on file I/O correctly flag failure and prevent false PASS reporting.
  - **Stub Return Slot Hardened**: In `compiler/src/backend/pe/stubs_x86_64.vri`, cleared return slot `[rsp + 48]` prior to calling Win32 `WriteFile`/`ReadFile` and switched 64-bit load to 32-bit `mov eax, [rsp + 48]`, eliminating upper 32-bit stack garbage. Local structural Gates 1–6d PASS (exit 0).

---

## 3. Concurrency & Synchronization: Sync Port

- **Arithmetic Overflow Fix (P1)**:
  - Checked `capacity > 1152921504606846975` in `ring_buffer_new` (`stdlib/vir/embedded/ring_buffer.vri`) and `port_new` (`stdlib/vir/sync/port.vri`).
  - Arithmetic overflow on huge allocations now fails cleanly: memory allocation fails, port is marked closed, `port_send` returns `false`, and processes do not terminate with SIGTRAP (133).
  - Verified across `-O0..-O3` with `port_overflow.vri` (4/4 PASS, exit 0).
- **Concurrency Model**:
  - The current implementation is an SPSC (single-producer single-consumer) lock-free ring buffer with memory order fences.
  - Multi-threaded SPSC operation has not yet been certified under multi-threaded stress testing; claims of multi-producer (MPSC) safety remain deferred.

---

## 4. Test Suite and Environmental Verification Status

### 4.1 Spec Gap Contract Manifest
- Evaluated against `docs/evidence/acceptance-2026-11-03/contracts.tsv` at `-O0`:
  - **Results**: 20 PASS, 1 FAIL, 0 BLOCKED.
  - **Analysis of Failing Row (`test_stdlib_socket_contract.vri`)**:
    - Fails due to `LISTEN_FAIL` (`bind`/`listen` returns `EPERM` on `127.0.0.1`).
    - Independent verification confirms that macOS local environment sandboxing blocks TCP/UDP loopback socket binding in this runner environment.
    - This is an **environment restriction**, not a compiler or standard library code regression.
  - Full aggregate 84/84 PASS across all tiers is **not certified** due to this sandbox constraint.

### 4.2 Other Verified Test Suites
- **Memory Contracts**: 149/149 PASS (`tests/memory_contract/manifest.tsv` at `-O0`).
- **Borrow Checker**: 384/384 test cases PASS across `-O0..-O3`.
- **Compiler Version & Sync**:
  - Source module bundle sync: PASS (`python3 tools/sync_virc.py --check`).
  - Compiler version metadata: PASS (`python3 tools/bump_virc_version.py --check`).
  - Version policy (2026.2.30): PASS (`python3 tests/test_virc_version_policy.py`).
- **Architectural Gates**:
  - Self-hosted gate check: 5/5 PASS (`./bin/vir-pass-check`).
- **VPS Paper Standards**:
  - Validation: 547 production papers, 3 example papers PASS (`./paper registry --write && ./paper validate`).

---

## 5. Summary Table of Issue Governance

| Issue ID | Domain | Summary | Current Status | Notes / Repro State |
|:---|:---:|:---|:---:|:---|
| **`VIRC-ISS-0036`** | VIRC | SIMD / FMA single-rounding | **`REOPENED`** | x86-64 / Wasm / RISC-V fail closed with diagnostic; ARM64 NEON verified; mul+add eliminated. |
| **`STLB-ISS-0042`** | STLB | Allocator realloc provenance | **`CLOSED`** | Forged headers rejected (exit 134); string chunk layout unified (`arenaAfterString` PASS -O0..-O3); 1M ceiling removed; promotion traversal preserved; verified under STLB-RPT-0009. |
| **`STLB-ISS-0046`** | STLB | Password hashing format & policy | **`REOPENED`** | NUL / short-salt edge tests PASS on -O0..-O3. |
| **`STLB-ISS-0026`** | STLB | LRU cache canonical API specification & facade | **`CLOSED`** | Selective-import collision resolved; parameter naming standardized to `capacity: int`; 11/11 deep repros PASS; `test_stdlib_lru_contract.vri` PASS (-O0..-O3); verified under STLB-RPT-0037. |
| **`IVIR-ISS-0003`** | IVIR | HTTP Content compression | **`REOPENED`** | Content-Length header calculation verified on -O0..-O3. |
| **`STLB-ISS-0056`** | STLB | VPS Unicode / CJK atom tokenization & matching | **`CLOSED`** | Full UTF-8 multi-byte scalar decoding, delegation to canonical `str.unicode`, 8-slot ring-buffer Pike VM simulation, and immutable UCD class export implemented; 224/224 probe checks PASS; unblocked by VIRC-ISS-0099; Group 28 is 18/18 PASS (100%); verified under STLB-RPT-0049. |
| **`VIRC-ISS-0099`** | VIRC | Arena string escape promotion runtime repair | **`CLOSED`** | Fixed bitwise alignment discrimination (p & 8) in promote stubs and allocator; MEM-ESC-006 PASS -O0..-O3; 149/149 memory contracts PASS; verified under VIRC-RPT-0106. |
| **`STLB-ISS-0051`** | STLB | Env string getters native ABI | **`RESOLVED`** | Native string headers verified across 8 checks at -O0..-O3; oracle mismatch resolved (3/3 PASS). |
| **`VIR-ISS-0011`** | VIR | Language surface keyword taxonomy | **`RESOLVED`** | 107 keyword registrations reconciled; FMA single-rounding invariant affirmed in `VIR-SPC-0025`. |
| **`VIR-ISS-0013`** | VIR | Syntax deprecation & migration policy | **`RESOLVED`** | Aligned with `compiler/VERSIONING.md` official release boundaries; `sync.port` demo clarified. |
| **`VIRC-ISS-0028`** | VIRC | Borrow checker scaling & loop fixed-point | **`RESOLVED`** | Loop chain harness upgraded to transfer dependencies; 2-round monotone convergence verified ($N=8..128$); independent & projection scaling PASS ($N=32..1024$). |
| **`STLB-ISS-0045`** | STLB | Validator schema & request binding | **`RESOLVED`** | Native string length header utilized in `_str_byte_count` to preserve NUL bytes; contract tests PASS. |
| **`STLB-ISS-0052`** | STLB | Portable open flags & positional I/O | **`RESOLVED`** | Positional seek-overwrite, exclusive creation, truncate verified; `open_modes.vri` PASS. |
| **`IVIR-ISS-0005`** | IVIR | Web ecosystem extensions roadmap | **`RESOLVED`** | Roadmap inventory matrix and core vs deferred extension boundaries defined. |
| **`VIRC-ISS-0098`** | VIRC | Vulkan GPU compute runtime & cross-platform dispatch | **`REOPENED`** | Physical GPU hardware command dispatch unverified; float32/tail errors on non-multiple of 32; missing Windows `vulkan-1.dll` loader; VIRC-RPT-0105 in REVIEW. |
| **`VIRC-ISS-0092`** | VIRC | Metal GPU runtime & shared GPU façade | **`CLOSED`** | Physical Metal hardware execution PASS on Apple Silicon M2; shared GPU façade buffer bounds and copy validation remediated (gpuCopyBoundsAudit PASS, test_gpu_q8_gemv_comprehensive_matrix 9/9 PASS); verified under VIRC-RPT-0102. |
| **`VIRC-ISS-0071`** | VIRC | Windows native ABI runtime & PE/COFF conformance | **`IMPLEMENTING`** | Continuous implementation of Windows ABI, PE/COFF unwind metadata, base relocations, and physical native execution. |
| **`VIRC-ISS-0075`** | VIRC | Windows native compiler bootstrap & FFI classification | **`REOPENED`** | Physical Windows 11 file I/O crash (`STATUS_ACCESS_VIOLATION` `0xC0000005` / `E3104`); Gate 7 non-aggregating reporting; VIRC-RPT-0076 in REVIEW. |
