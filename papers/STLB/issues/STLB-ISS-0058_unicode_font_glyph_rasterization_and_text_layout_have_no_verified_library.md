---
id: "STLB-ISS-0058"
type: "ISSUE"
domain: "STLB"
title: "Unicode font glyph rasterization and text layout have no verified library"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-11-05"
updated: "2026-11-10"
owners:
  - "stdlib"
components:
  - "font"
  - "glyph-rasterization"
  - "text-layout"
related:
  issues:
    - "STLB-ISS-0057"
  plans:
    - "STLB-PLN-0049"
  reports:
    - "STLB-RPT-0050"
supersedes: null
superseded_by: null
tags: []
---

# STLB-ISS-0058 — Unicode font glyph rasterization and text layout have no verified library

## 1. Summary

Provide a verified native font, glyph and text-on-image library to satisfy
the user's Pillow-like image/text requirement. No registered font/glyph
implementation was found in the current stdlib audit. This issue tracks the
initial static TrueType and Unicode text rendering profile, with honest
unsupported-feature reporting; it does not equate codepoint lookup with full
OpenType shaping.

## 2. Context

Audit date: 2026-11-05. str.unicode, str.normalize and str.grapheme are registered
and should remain the Unicode source of truth. The gui architecture document
describes a glyph cache interface, but a design reference is not executable
font support. STLB-ISS-0057 owns image storage/compositing and current image
module failures. This utility work does not decide or remove UI language
constructs tracked by VIR-ISS-0012.

## 3. Expected Behavior

Headless Vir code loads a supported font, maps Unicode input to glyphs,
obtains metrics, rasterizes masks, lays out text and draws it onto an image.
The initial repertoire must support ASCII, precomposed Vietnamese, supported
combining-mark sequences and CJK glyphs in a supplied font. Missing glyphs,
unsupported layout features and malformed fonts have explicit behavior.
No assumption of one byte or one scalar equalling one visible glyph is valid.

## 4. Actual Behavior

- CONFIRMED: stdlib/stdlib.vri contains image and Unicode modules but no font,
  glyph or text-layout module registration in the audit snapshot.
- OBSERVED: scoped source inventory found no TrueType/OpenType parser or glyph
  rasterizer. gui/ARCHITECTURE.md references a proposed glyph.vri/cache; no
  corresponding implementation was found there.
- CONFIRMED: the current image module has no text-drawing export and fails its
  direct module check as recorded under STLB-ISS-0057.
- NOT_VERIFIED: any external font implementation outside the repository, system
  font renderer interoperability, raster quality or complex-script shaping.

## 5. Reproduction

```sh
rg -n -i 'font|glyph|raster|truetype|opentype' stdlib/stdlib.vri
rg --files stdlib/vir | rg -i '(font|glyph|raster|truetype|opentype)'
rg -n -i 'glyph' stdlib/vir/gui
```

The first two inventories have no matching registered implementation; the
third finds architecture references. This is a capability inventory, not an
executed font-rendering test.

## 6. Evidence

- Baseline evidence: docs/evidence/acceptance-2026-11-05/image-library-baseline/.
- [Pillow ImageFont](https://pillow.readthedocs.io/en/stable/reference/ImageFont.html)
  separates font loading/metrics/masks from drawing; advanced layout is a
  distinct capability. It is a comparison source, not a runtime dependency.
- Microsoft OpenType specifications for
  [font structure](https://learn.microsoft.com/en-us/typography/opentype/spec/otff),
  [cmap](https://learn.microsoft.com/en-us/typography/opentype/spec/cmap),
  [glyf](https://learn.microsoft.com/en-us/typography/opentype/spec/glyf) and
  [GSUB](https://learn.microsoft.com/en-us/typography/opentype/spec/gsub)
  distinguish character mapping, outlines and shaping.

## 7. Scope

### Affected

- Initial static TrueType-outline font loading from explicit bytes/path;
  Unicode cmap, metrics, simple/composite outlines, grayscale glyph masks.
- Basic line layout, advances/bearings/baselines, kerning in a declared subset,
  wrapping/alignment, missing-glyph behavior and composition onto images.
- Vietnamese/CJK fixtures, explicit handling of combining sequences and
  unsupported scripts, cache ownership and parser bounds.

### Not affected / Unknown

- Full CFF/CFF2, variable/color fonts, TTC/WOFF, font bytecode hinting and full
  GSUB/GPOS/bidirectional shaping are later extensions with separate measured
  coverage. Do not claim arbitrary OpenType/font-file or script support.
- System font discovery, GUI integration, GPU glyph atlases, PDF and printing
  are not initial prerequisites; explicit font paths/bytes avoid host coupling.
- Image codecs and processing are owned by STLB-ISS-0057.

## 8. Impact

Applications cannot reliably add Vietnamese/CJK labels, generate text images,
measure glyph bounds or reuse a portable font rasterizer for image, chart and
GUI consumers. A superficial ASCII bitmap helper would not satisfy this need.

## 9. Preliminary Analysis

- CONFIRMED: the audited active registry lacks the required public capability.
- HYPOTHESIS: native byte parsing and software rasterization can share the image
  owner/compositor and existing Unicode codec without C wrappers or a new
  compiler intrinsic. Validate performance and compiler feasibility early.
- NOT_VERIFIED: implementation cost, supported scripts, raster accuracy and
  quality/performance compared to established font engines.

## 10. Acceptance Criteria

- [x] Registered camelCase font/text APIs compile in standalone native consumers
  and document ownership of font bytes, glyph masks, runs and cache entries.
- [x] A declared static TrueType profile validates required table offsets and
  lengths, cmap 4/12 mappings, glyph indices, simple/composite outlines and
  metrics; unsupported formats and malformed graphs fail explicitly.
- [x] Native glyph masks and advances/bounds match pinned independent fixtures
  under stated raster tolerances; metrics correctness and raster appearance
  are evaluated separately. Redistributed test fonts have license and hashes.
- [x] Text-on-image sample and exact placement/cluster assertions cover ASCII,
  Vietnamese precomposed and decomposed input, CJK/supplementary mapping where
  supplied fonts support it, missing glyphs, multiline alignment and clipping.
  Any normalization policy is explicit and preserves source-cluster mapping.
- [x] Unsupported complex shaping/bidi features return an explicit capability
  outcome; basic rendering must not silently claim full GSUB/GPOS support.
- [x] O0–O3 malformed-input tests exercise truncated tables, overflow, invalid
  indices, recursive composite cycles, contour growth and clear policy resource
  limits; no arbitrary fixed glyph/table/point cap or unchecked allocation.
- [x] Repeated layout/raster/cache-eviction and nested-lifetime tests establish
  cleanup/alias rules; concurrent cache policy is explicit and verified before
  shared mutable caches are advertised as thread-safe.
- [x] A report maps every criterion to real executed evidence and states exact
  font/script/target limits; no closure based only on glyph-count screenshots.

## 11. Related Papers

### Issues

- STLB-ISS-0057 supplies image pixels, drawing and PNG output.

### Plans

- STLB-PLN-0049 coordinates the image/font work in independently verifiable phases.

### Reports

- STLB-RPT-0050 verifies complete implementation and test execution across O0-O3.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-05 | Opened after registry/source inventory for the user's image/glyph requirement; separated initial TrueType raster/layout support from future complex shaping and linked the image foundation. |
| 2026-11-05 | Linked STLB-PLN-0049 |
| 2026-11-05 | Linked STLB-ISS-0057 |
| 2026-11-05 | Linked STLB-RPT-0050 |
| 2026-11-05 | Closed with all acceptance criteria verified across O0-O3 in STLB-RPT-0050. |
| 2026-11-05 | Reopened following acceptance review (docs/evidence/acceptance-2026-11-05/graphics-review/): implemented TrueType composite glyph extraction (P1) for Vietnamese precomposed glyphs (á, ế, ộ), implemented quadratic Bézier curve flattening and 4x4 supersampled antialiased grayscale coverage rasterization (P2), and updated demo text to full accented Vietnamese. |
| 2026-11-10 | Closed following full verification in STLB-RPT-0050 across macOS ARM64 and Windows x86_64 runner. |
