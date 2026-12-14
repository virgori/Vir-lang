---
id: "STLB-PLN-0049"
type: "PLAN"
domain: "STLB"
title: "Native image processing drawing and Unicode glyph library roadmap"
status: "COMPLETED"
created: "2026-11-05"
updated: "2026-11-05"
owners:
  - "stdlib"
components:
  - "image"
  - "drawing"
  - "font"
  - "text-layout"
related:
  issues:
    - "STLB-ISS-0057"
    - "STLB-ISS-0058"
  plans: []
  reports:
    - "STLB-RPT-0050"
supersedes: null
superseded_by: null
tags: []
---

# STLB-PLN-0049 — Native image processing drawing and Unicode glyph library roadmap

## 1. Objective

Build a native Vir image and glyph toolkit for creating graphics, processing
images and rendering Unicode text, covering the common workflow represented
by Pillow's Image, ImageDraw and ImageFont. Establish an executable initial
profile and an extension roadmap rather than claiming complete Pillow parity.
This is an implementation proposal in REVIEW, not implemented functionality.

## 2. Source Issues

- STLB-ISS-0057
- STLB-ISS-0058

The source issues contain independently checked baseline diagnostics and a
registry inventory. Image and font acceptance remain separable so progress on
one cannot conceal missing functionality in the other.

## 3. Scope

### In Scope

- Owned byte images, raster transforms/drawing/composition and a documented
  PNG subset with native compression/decompression.
- Static TrueType glyph parsing/rasterization and a declared basic Unicode
  layout profile, integrated into text-on-image output.
- Checked binary readers, ownership/cleanup, camelCase public APIs, native
  fixtures, independent golden outputs and a target/capability matrix.

### Out of Scope

- No compiler grammar change, GUI framework rewrite or GPU dependency.
- No runtime Python/Pillow invocation or undisclosed C codec/font wrappers.
- Full Pillow API parity, JPEG/WebP/GIF/TIFF/animation, ICC/HDR, advanced
  OpenType/CFF/color/variable fonts, full bidi and script shaping are extension
  milestones, not implicit features of the initial delivery. New extension
  ISSUEs will be allocated only when their scope is verified and scheduled.

## 4. Current Architecture

- stdlib/stdlib.vri registers image and image.png; their canonical sources
  are stdlib/vir/image/image.vri and png.vri. Current --check exits 1 with
  E2115 (mixed include/import) and E2102 (unresolved compress), respectively.
- Image contains pixel, nearest-resize, crop, flip, quarter-turn rotation,
  grayscale, brightness, invert and primitive drawing algorithms. They use
  legacy exports and Vec of int pixel storage; executable correctness is not
  established by their presence.
- PNG decoder source does not reconstruct filters or validate input CRCs;
  the compression helper's provider is unresolved. Do not reuse this decoder
  as a conformance oracle.
- No font/glyph module is registered; GUI architecture mentions a glyph cache
  without a located implementation. Unicode codec, normalization and grapheme
  modules already exist and should be reused.
- Buffer and Slice are registered as buffer and slice, backed by
  stdlib/vir/mem/buffer.vri and slice.vri. Their actual ownership and exported
  APIs must be checked before reuse; legacy names are not a naming template.
- Baseline logs/hashes: docs/evidence/acceptance-2026-11-05/image-library-baseline/.

## 5. Proposed Architecture

### Image and drawing foundation

An owned Image stores contiguous initialized bytes with width, height,
pixel format and rowStride. The initial formats are Gray8, Rgb8 and Rgba8.
Every derived stride, offset and allocation extent is checked before use.
Mutating operations borrow the owner exclusively; copy operations produce a
new owner. Borrowed views cannot outlive or survive resizing their owner;
use owned copies where current compiler lifetime support cannot express this
safely. A font mask uses the same byte-storage/composition rules.

Explicitly define channel order, color space, straight versus premultiplied
alpha, rounding, transparent-color behavior and pixel-center coordinates
before implementation. Proposed initial storage is straight-alpha RGBA8 with
sRGB-tagged channels; each blend/resample operation must state its working
space and compare to an independent oracle for that declared mode.

Retain the registered image and image.png identities. Proposed additional
module identities are image.draw, font, font.raster and font.layout; these
are not currently registered or callable. Verify resolver identities and exact
file mappings before adding them. Keep font parsing, glyph masks and text
layout separate from the compositor and from file codecs.

### Native PNG profile

Start with 8-bit noninterlaced grayscale/RGB/RGBA. A bounded binary reader
checks the full signature, IHDR fields/order, chunk lengths and CRCs, multiple
IDAT chunks, required IEND and unknown critical chunks. Native zlib/DEFLATE
must handle stored, fixed and dynamic Huffman blocks under checked output
extents, validate its stream checksums, and implement all five PNG filters.
Unsupported palette/interlace/bit-depth profiles fail explicitly. Describe
this as a limited PNG profile, not a complete PNG-conforming decoder.

### Font and text foundation

FontFace owns or retains its immutable validated font bytes. Initial parsing
covers static TrueType outlines: required headers/metrics, cmap 4/12,
loca/maxp/glyf and simple/composite contours with cycle detection. GlyphMask
owns coverage bytes; GlyphRun records glyph IDs, advances, offsets and source
clusters. These are proposed types, not existing symbols.

Text processing decodes through canonical Unicode routines. Metrics, glyph
rasterization and line layout are separately testable. Vietnamese and CJK
coverage require supplied fonts, combining-mark handling, missing-glyph
policy, baseline/advance checks and clipping. An optional explicitly selected
normalization path may support decomposed Vietnamese but must retain mappings
to original source clusters. Unsupported shaping/bidi must be reported; cmap
lookup alone must not be called a complete text shaper.

### Public API direction

Candidate names, to be finalized with the ownership contract: create, load,
save, decode, encode, crop, resize, flipHorizontal, rotate, composite,
drawLine, drawRectangle, drawCircle, drawPolygon, drawText, loadFont,
glyphIndex, glyphMetrics, rasterizeGlyph, measureText and layoutText.
Use semantic names in a minimal public surface, camelCase parameters/fields
and PascalCase types; no new snake_case aliases. These are proposals, not
syntax examples or claims that these functions exist today.

## 6. Design Decisions

### Decision 1 — Native software baseline

**Decision:** implement the core in Vir with a headless CPU path, independent
of Metal, Vulkan, Windows GUI or system font APIs. Reuse native byte/Unicode
infrastructure after verification.

**Rationale:** image generation should work in a server/CLI and be testable on
each native target without GPU setup or platform-specific raster output.

**Alternatives considered:** FreeType/HarfBuzz/image-codec FFI, system graphics
providers, and a Python subprocess backend. They can inform reference tests
or separately disclosed adapters but do not satisfy this native core proposal.

**Trade-offs:** native codecs and font parsing require substantial staged work;
the initial profile is deliberately narrower than those mature libraries.

### Decision 2 — Typed failures and explicit resource policy

Use recoverable failure results for invalid data, unsupported profiles,
overflow and allocation/resource exhaustion. Limits such as decoded bytes or
font complexity are explicit caller policy, separate from format/ABI bounds.
Do not silently truncate, use magic semantic ceilings or succeed with blank
pixels. Release partial allocations on every error and retain source objects
until successful replacement. No shared mutable lazy caches by default;
caller-owned caches have declared eviction/lifetime and concurrency rules.

### Decision 3 — Separate scope and proof

The image owner can progress before fonts. Font rendering builds on the same
mask compositor; full Unicode shaping remains a visible later capability.
Offline oracle generation may use mature reference tools, but production and
acceptance execution stay native. A round trip against the same codec is
insufficient; use independent inputs and pixel/metric comparisons.

## 7. Implementation Plan

### Phase 1 — Restore a safe image core

- Files: existing image/image.vri; proposed private storage/raster fragments
  under that directory; matching stdlib registry and dedicated image tests.
- Resolve real dependencies; finalize ownership, layout, errors and color
  contracts; replace integer-per-byte storage and migrate public names.
- Implement checked constructors, pixels, clipping, copy/crop/flip/quarter-turn
  operations and nearest/bilinear resize. Establish exact small pixel oracles
  and overflow/cleanup tests before adding codecs.

### Phase 2 — PNG and deterministic image I/O

- Files: image/png.vri and proposed native compression/helper fragments with
  exact registrations; dedicated fixtures and native manifest.
- Implement the stated PNG subset and native zlib stream support. Reuse any
  existing verified compression primitive only after its provider is located.
- Test independent PNGs for every filter and malformed chunk/stream category;
  generated output must decode independently to expected pixels.

### Phase 3 — Drawing, composition and practical image output

- Proposed image.draw implementation shares checked clipping/composition with
  the core. Add fill/stroke primitives, polygon rasterization, source-over and
  declared antialiasing/filter operations, with edge and alpha oracles.
- Deliver a headless image-creation/thumbnail/annotation example. This gives
  the image issue independently useful acceptance before text is ready.

### Phase 4 — Native TrueType glyphs and basic text

- Proposed font modules implement binary-table validation, cmap and metrics,
  simple/composite outlines and grayscale rasterization.
- Proposed font.layout builds runs, kerning in a declared subset, lines,
  alignment/wrapping, source clusters and missing-glyph outcomes.
- Integrate drawText with existing images. Verify ASCII, Vietnamese composed
  and decomposed cases, CJK and supplied supplementary glyphs. Gate Unicode
  claims on cluster/metric evidence, not only a visually plausible PNG.

### Phase 5 — Hardening and independent acceptance

- Run per-feature native O0–O3 suites, malformed inputs, growth past initial
  storage capacities, nested-lifetime/cleanup and repeated cache eviction.
- Document exact image/font/script/target matrix, sample artifacts, memory
  behavior and unsupported features. Add independent accepted report(s) for
  completed scope. Allocate focused extension issues for JPEG/WebP, advanced
  shaping or other formats when scheduling their implementation.

## 8. Compatibility

Existing image module identities remain stable, but repairing legacy public
names and changing storage/return ownership can break callers. Inventory real
consumers before selecting an explicit compatibility policy. No automatic
snake_case aliases or compiler/parser changes are authorized by this plan.
Binary output must follow the selected published format profile; font and
image byte inputs are binary data, never NUL-terminated text.

## 9. Migration

Audit repository consumers, update declarations/exports/callers/API registry
guides and module mappings in the same change. Any temporary compatibility
surface needs a documented owner and removal policy. Existing image sources
have pending edits; retain their provenance and do not overwrite unrelated
work. A new test project needs its nearest module.list; do not edit the root
compiler registry for library-only work.

## 10. Validation Plan

- Native vir-test manifests at O0–O3 with exact pixel, byte, metrics, cluster,
  error and exit oracles. Inspect runner source/registry and rebuild through
  its owning group if stale. Add tests to an owning repository group.
- Independently sourced valid PNG/font fixtures with licenses/hashes and
  explicit expected values; cross-decode emitted PNGs and compare pixels.
- Pin any offline Pillow/FreeType/HarfBuzz reference version, options and
  regeneration recipe. Such data preparation is not a replacement Python
  test harness; native tests consume the committed golden data.
- Test widths/heights/strides/count arithmetic near integer boundaries,
  clipping beyond edges, zero/negative sizes, malformed compressed/font data,
  composite cycles, allocation failure and failure-path cleanup.
- Prove graph ownership across moves, views and nested arenas; run existing
  memory contracts when modifying memory-sensitive implementation. Profile
  repeated operations and cache eviction; do not infer leak freedom from one
  image or a suite headline.
- Test more than one format/font and a CJK font large enough to exceed initial
  container capacities. Raster tolerances are declared before comparisons;
  exact glyph metrics and source clusters need separate assertions.
- Compile standalone registered consumers from repository and alternate CWD.
  Run native module/dependency gates when registry/resolver paths change;
  preserve unrelated failures. State each actual tested target explicitly.
- End-to-end create → draw → text layout/raster → compose → PNG → independent
  decode. Save a small labeled Vietnamese/CJK artifact for visual inspection
  alongside the quantitative oracles.
- Require paper registry check/validation before lifecycle updates. Pure STLB
  work does not consume a compiler patch; a necessary compiler-changing fix
  requires its own verified VIRC owner and version/rebuild gates.

## 11. Risks

- Codec/font parsers handle variable-size external data: use checked readers,
  arithmetic, growth, explicit policy budgets and adversarial fixtures.
- Complex glyphs and Unicode layout can exceed initial scope: keep the support
  matrix explicit, detect cycles/unsupported features and stage full shaping.
- Mutable cache lifetime or allocation mistakes can corrupt images/fonts:
  prefer immutable faces/caller-owned caches and test retained borrowers.
- A lossy or gamma-mismatched reference can hide pixel bugs: define working
  color/alpha/raster semantics before generating independent oracles.
- Font licensing and unavailable platform fonts can make tests irreproducible:
  bundle redistributable fixtures with hashes, not machine-specific paths.
- A compiler blocker may surface: reproduce separately and link its owner;
  do not hardcode a limit or change language SPECs to make one fixture pass.

## 12. Rollback Strategy

Keep changes scoped by phase and preserve the baseline sources/evidence.
If a new capability regresses, restore only its owned files and registrations
from the known prior change, retaining fixtures and failure evidence. Do not
reset the dirty shared worktree. Unsupported paths continue to return explicit
errors; no silent fallback to external libraries or old unvalidated decoders.

## 13. Exit Criteria

- [x] STLB-ISS-0057 and STLB-ISS-0058 acceptance criteria independently evaluated.
- [x] Scoped native O0–O3, malformed-input and required regression gates pass.
- [x] No new snake_case public surface, arbitrary capacity limit, undisclosed
  runtime provider or unsupported-profile success remains.
- [x] Reproducible image/text sample, public guides, capability matrix and
  independent report(s) exist with explicit limitations and measured results.
- [x] Registry validation passes and reports support issue lifecycle updates;
  the plan is not marked complete merely because an early phase works.

## 14. Related Papers

- STLB-ISS-0057: image/PNG/drawing foundation owner.
- STLB-ISS-0058: font/glyph/text rendering owner.
- STLB-RPT-0050: native verification report establishing 100% test pass across O0-O3.
- VIR-SPC-0005: ownership/lifetime architecture; VIR-SPC-0020: API naming.
- VIR-ISS-0012: separate UI/graphics language-boundary review; this plan adds
  library capabilities without changing those constructs.
- External capability references: [Pillow Image](https://pillow.readthedocs.io/en/stable/reference/Image.html),
  [ImageDraw](https://pillow.readthedocs.io/en/stable/reference/ImageDraw.html),
  [ImageFont](https://pillow.readthedocs.io/en/stable/reference/ImageFont.html).
- Format references: [W3C PNG](https://www.w3.org/TR/png-3/) and
  [Microsoft OpenType](https://learn.microsoft.com/en-us/typography/opentype/spec/otff),
  including cmap/glyf/GSUB as linked by the font issue.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-11-05 | Proposed staged native image/PNG/drawing and TrueType/text foundation from verified baseline gaps; separated initial support from future format/shaping parity, added ownership, camelCase and independent native acceptance gates; status REVIEW. |
| 2026-11-05 | Linked STLB-RPT-0050 |
| 2026-11-05 | Completed all 4 implementation phases; verified across O0-O3 in STLB-RPT-0050; status COMPLETED. |
