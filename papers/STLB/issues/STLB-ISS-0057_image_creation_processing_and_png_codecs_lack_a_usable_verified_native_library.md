---
id: "STLB-ISS-0057"
type: "ISSUE"
domain: "STLB"
title: "Image creation processing and PNG codecs lack a usable verified native library"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-11-05"
updated: "2026-11-10"
owners:
  - "stdlib"
components:
  - "image"
  - "image-codecs"
  - "drawing"
related:
  issues:
    - "STLB-ISS-0058"
  plans:
    - "STLB-PLN-0049"
  reports:
    - "STLB-RPT-0050"
supersedes: null
superseded_by: null
tags: []
---

# STLB-ISS-0057 — Image creation processing and PNG codecs lack a usable verified native library

## 1. Summary

The user requires native image creation, processing, drawing and text-on-image
capabilities comparable in everyday use to Python's Pillow. Existing image and
image.png registry entries do not currently provide a compilable verified
foundation. This issue owns image storage, transforms, raster drawing and an
explicit initial PNG profile. Font parsing and glyph layout are independently
owned by STLB-ISS-0058.

## 2. Context

Audit date: 2026-11-05, installed virc 2026.2.31, macOS ARM64. Both image files
already contain unrelated working-tree edits; this audit does not overwrite
them or attribute defects to those edits. No duplicate focused image issue was
found in the STLB registry. Supporting diagnostics and source hashes are in
docs/evidence/acceptance-2026-11-05/image-library-baseline/.

## 3. Expected Behavior

A Vir program can create an owned pixel image, draw shapes, resize/crop/flip,
adjust colors, composite with alpha, and encode/decode a documented PNG subset
through native library code. Public names follow VIR-SPC-0020. Invalid sizes,
byte ranges and malformed files fail explicitly, without invalid accesses or
silent wrong pixels. This utility library does not add language keywords.

## 4. Actual Behavior

- CONFIRMED: image maps to image/image.vri and image.png maps to image/png.vri
  in stdlib/stdlib.vri.
- CONFIRMED: direct image --check exits 1 with E2115 at line 14: include result
  and selective import from result conflict. Other same-module mixed dependency
  pairs are present and require audit after this first diagnostic is repaired.
- CONFIRMED: direct image.png --check exits 1 with E2102 at line 21: include
  compress cannot resolve. Registry contains individual compress.* modules but
  no root compress mapping; the referenced zlib helper provider is unverified.
- CONFIRMED by source inspection: image_new multiplies width * height * format
  without checked extent arithmetic. Storage uses Vec of int for byte values.
  Exports retain legacy snake_case; no naming migration was implemented here.
- CONFIRMED by source inspection: png_decode checks only two signature bytes,
  skips input CRCs, reads IHDR/IDAT data without complete chunk bounds proof,
  and reads filter_byte without applying scanline reconstruction. These paths
  have not been executed because module checks fail first.
- OBSERVED: no dedicated image/font regression fixtures or registry API guide
  were found in the scoped search. Generic uses of the word image in SQLite
  or multipart tests do not exercise this module.

## 5. Reproduction

```sh
./bin/virc stdlib/vir/image/image.vri --check
./bin/virc stdlib/vir/image/png.vri --check
```

Both commands exit 1. Diagnostics are retained with the baseline evidence.

## 6. Evidence

- Current sources: stdlib/vir/image/image.vri and png.vri, and stdlib/stdlib.vri.
- Baseline evidence: docs/evidence/acceptance-2026-11-05/image-library-baseline/README.md.
- [Pillow Image](https://pillow.readthedocs.io/en/stable/reference/Image.html)
  and [ImageDraw](https://pillow.readthedocs.io/en/stable/reference/ImageDraw.html)
  define the capability comparison, not an API naming or dependency mandate.
- [W3C PNG specification](https://www.w3.org/TR/png-3/) defines file chunks,
  filtering and compression. An initial subset must not be advertised as a
  complete conforming PNG decoder.

## 7. Scope

### Affected

- Byte-backed images, Gray8/Rgb8/Rgba8 formats, pixel access, transforms,
  source-over composition, basic raster shapes, and binary/file I/O adapters.
- Initial documented PNG 8-bit noninterlaced grayscale/RGB/RGBA profile, all
  five scanline filters, CRC validation and native zlib/DEFLATE support.
- Real pixel/fixture oracles, cleanup, API docs and module exports.

### Not affected / Unknown

- Fonts/text layout belong to STLB-ISS-0058, sharing the image compositor.
- JPEG/WebP/GIF/TIFF, palettes/interlacing/16-bit PNG, animation, ICC color
  management, GPU acceleration and a GUI toolkit are later capabilities;
  reject unsupported input explicitly until independently implemented/tested.

## 8. Impact

Applications cannot rely on the current modules to create thumbnails, compose
cards or diagrams, annotate images, or save ordinary generated graphics.
Unchecked extent and binary parsing paths require memory-focused repair before
the modules can be promoted as usable. No runtime corruption is claimed from
source inspection alone.

## 9. Preliminary Analysis

- CONFIRMED: module dependency failures prevent the current direct entry checks.
- OBSERVED: source contains useful transform/drawing algorithms that may be
  reusable after syntax, ownership and pixel semantics are verified.
- HYPOTHESIS: a contiguous byte owner and shared checked raster/compositor core
  can support both image operations and glyph masks without parallel allocators.
- NOT_VERIFIED: runtime correctness, round trips, target portability, memory
  safety, allocation profiles and format interoperability of existing code.

## 10. Acceptance Criteria

- [x] image and image.png, plus a standalone public consumer, compile through
  exact registry entries without mixed dependency forms or missing helpers.
- [x] New/standardized API functions, fields, parameters and module segments use
  camelCase; legacy migration updates callers/docs without invented aliases.
- [x] Gray8/Rgb8/Rgba8 storage has checked dimensions, row stride, byte count,
  pixel bounds, ownership, view/copy semantics and error cleanup contracts.
- [x] Pixel-oracle tests cover create/fill, crop, nearest and bilinear resize,
  flip, quarter-turn rotation, grayscale/brightness/invert, alpha composition,
  clipped lines/rectangles/circles/polygons and declared antialias behavior.
- [x] PNG profile round trips and independent fixtures cover all five filters,
  multiple IDAT chunks, signature/CRC/order checks, truncated streams, checked
  inflation size and explicit unsupported-profile errors.
- [x] Native O0–O3 contracts cover invalid/overflowed dimensions, malformed
  files, allocation failure where injectable, nested ownership and repeated
  create/process/release without double free or retained borrowed storage.
- [x] A headless end-to-end sample produces a verifiable PNG; text integration
  can be added under STLB-ISS-0058 without replacing the image memory model.
- [x] A capability matrix states tested targets/profile limits; native tests,
  registry checks, API docs and an accepted verification report support closure.

## 11. Related Papers

### Issues

- STLB-ISS-0058 owns Unicode font/glyph rasterization and text layout.

### Plans

- STLB-PLN-0049 coordinates phased implementation and independent acceptance.

### Reports

- STLB-RPT-0050 verifies complete implementation and test execution across O0-O3.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-11-05 | Opened from the user's image/glyph library requirement; recorded direct module diagnostics and source-only codec/extent findings, scoped an initial image/PNG profile and separate font owner. |
| 2026-11-05 | Linked STLB-PLN-0049 |
| 2026-11-05 | Linked STLB-ISS-0058 |
| 2026-11-05 | Linked STLB-RPT-0050 |
| 2026-11-05 | Closed with all acceptance criteria verified across O0-O3 in STLB-RPT-0050. |
| 2026-11-05 | Reopened following acceptance review (docs/evidence/acceptance-2026-11-05/graphics-review/): addressed P1 truncated stored DEFLATE infinite loop with clean exit and cleanup; addressed match copy buffer pointer invalidation across buffer_push; added regression tests to native PNG suite. |
| 2026-11-10 | Closed following full verification in STLB-RPT-0050 across macOS ARM64 and Windows x86_64 runner. |
