# Native image and font capability baseline

Date: 2026-11-05, Asia/Ho_Chi_Minh. Compiler: bin/virc 2026.2.31 on macOS ARM64.
User requirement: image creation, processing and glyph support comparable to
common Python image-library workflows.

## Confirmed current gaps

The active stdlib registry maps image to image/image.vri and image.png to
image/png.vri. Both direct frontend checks were executed:

```sh
./bin/virc stdlib/vir/image/image.vri --check
./bin/virc stdlib/vir/image/png.vri --check
```

Both exit 1. image-check.log contains E2115 at image.vri:14 for mixed
include/selective import of result. png-check.log contains E2102 at png.vri:21
for unresolved include compress. The active registry has individual
compress.* modules but no root compress module. No runtime pixel or codec
correctness is inferred from those failed checks.

Static inspection of image.vri finds unchecked width * height * format,
Vec of int storage for channel bytes, basic transforms and drawing routines,
and legacy snake_case exports. png_decode checks only two magic bytes, skips
CRC validation and reads filter_byte without reconstructing its scanline.
These are source observations, not executed crash/corruption findings.

The scoped inventory found no font/glyph implementation in stdlib/stdlib.vri
or matching font/glyph/raster filenames under stdlib/vir. gui/ARCHITECTURE.md
describes a future glyph cache interface; it does not establish an executable
font library. Registered str.unicode, str.normalize and str.grapheme are the
existing Unicode foundations. No dedicated image/font fixtures or API guide
were found by the scoped inventory; SQLite storage images and multipart PNG
strings are unrelated consumers.

## Work captured

- STLB-ISS-0057, OPEN / S2 / P1: image creation, processing, drawing and a
  documented initial PNG profile, with checked storage and independent tests.
- STLB-ISS-0058, OPEN / S2 / P1: native static TrueType glyphs and a declared
  Unicode text rendering/layout profile, independent from advanced shaping.
- STLB-PLN-0049, REVIEW: phased implementation of those two issues, starting
  with image core/PNG/drawing, then glyph rasterization and text-on-image.

Registry check and VPS validation exit 0: 555 production papers / 3 examples.
The plan and two issues have reciprocal links. No implementation or language
SPEC was changed. Both existing image sources were already dirty; their
pending changes were preserved. Source/binary hashes and exact diagnostics
are retained beside this file. The roadmap is a proposal, not a claim that
image or font implementation is complete.

## External references checked

The capability comparison uses current primary documentation for
[Pillow Image](https://pillow.readthedocs.io/en/stable/reference/Image.html),
[ImageDraw](https://pillow.readthedocs.io/en/stable/reference/ImageDraw.html),
and [ImageFont](https://pillow.readthedocs.io/en/stable/reference/ImageFont.html).
File and font design references are the
[W3C PNG specification](https://www.w3.org/TR/png-3/) and Microsoft OpenType
[font structure](https://learn.microsoft.com/en-us/typography/opentype/spec/otff),
[cmap](https://learn.microsoft.com/en-us/typography/opentype/spec/cmap),
[glyf](https://learn.microsoft.com/en-us/typography/opentype/spec/glyf), and
[GSUB](https://learn.microsoft.com/en-us/typography/opentype/spec/gsub).

These sources inform explicit profiles and independent fixtures. They are not
runtime dependencies or proof that Vir currently implements those formats.
No sample bitmap/font was downloaded or generated in this baseline audit.
