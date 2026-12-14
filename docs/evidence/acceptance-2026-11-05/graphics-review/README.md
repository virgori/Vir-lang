# Graphics implementation review — 2026-11-05

Decision: the two image demos work, but STLB-ISS-0057/0058 closure and the
complete-verification claim in STLB-RPT-0050 are not supported by this review.
Recommend reopening the existing issues and returning the report to review.
This review does not modify production code or paper lifecycle state.

## Executed positive evidence

- Compiler: repository `bin/virc`, version 2026.2.31, macOS arm64.
- `test_image_core`, `test_image_draw`, `test_image_png`, `test_font_text`:
  each compiled and ran successfully at O0, O1, O2 and O3 (16 executions).
- `showcase_demo.vri`: O0, exit 0; generated 800x500 RGBA8 PNG. SHA-256
  `2b74216f9de76b66e2fcf56ec5562ac3e56c529bc3a83232706a336ee383f212`
  matches the user-supplied showcase artifact exactly.
- `test_4k_gpu_raymarch.vri`: O0, exit 0 on real Metal outside the sandbox;
  generated 3840x2160 RGBA8 PNG. One observed process elapsed time was 1.15s,
  including both file writes. This is one run, not a performance benchmark.
- `sips -s format bmp` successfully decoded both newly generated PNGs through
  the system image decoder. `otool -L` lists only libSystem for the CPU demo;
  no libpng/FreeType dependency was observed there.
- Demo copies in `/tmp/vir-graphics-review` redirect only the artifact output
  paths; relative `bin/` outputs also stay in that temporary working directory.
  No original user artifact was overwritten. The sandboxed Metal run terminated
  with SIGSEGV at device initialization; the unrestricted GPU run succeeded.

## Findings

### P1 — truncated DEFLATE stored block never returns

`stdlib/vir/image/png.vri:431-439`: EOF sets `isLast`, then `skip` resumes the
inner byte loop with unchanged `bi`. The same EOF is read forever. The caller
never receives the promised Failure and cleanup never runs.

`pngTruncatedStoredAudit.vri` creates a 1x1 image, changes stored-block LEN from
5 to 6 with matching NLEN, and recomputes the IDAT CRC. This exercises the
decoder past its outer checksum gate. At every optimization level O0–O3 it
prints `ENTER_DECODE_TRUNCATED_STORED_BLOCK` and fails to return; a three-second
SIGALRM guard terminates it with exit 142. Correct behavior is exit 0 with
`EXPECTED_FAILURE_RETURNED`.

Fix the inner-loop termination and free the inflate output before returning a
Failure. Add this regression to the native codec suite.

### P1 — Vietnamese composite glyphs are replaced by rectangular frames

`stdlib/vir/font/raster.vri:350-361` treats negative contour counts as a frame
and returns Success. In the actual Arial font, `á` (U+00E1), `ế` (U+1EBF), and
`ộ` (U+1ED9) all have contour count -1. `glyphAudit.vri` confirms their rendered
masks contain zero nonzero interior pixels at O0–O3; they are empty frames,
not their outlines. Existing font tests only test these glyphs' lookup/metrics;
the nonempty raster assertion tests ASCII A.

Both demos draw unaccented `Ha Noi - Sai Gon - Da Nang...`; the accented string
claimed in the user's pasted report is absent. Missing fonts also skip the
entire typography branch without preventing a final PNG-save PASS.

Implement component transforms/recursion with cycle checks and explicit
unsupported outcomes, and validate actual precomposed/decomposed Vietnamese
rendering before accepting STLB-ISS-0058.

### P2 — quadratic curves and grayscale antialiasing are not implemented

`raster.vri:280-311` joins consecutive stored coordinates as line segments.
It does not consume the extracted `onCurve` flags or evaluate quadratic
segments/implied on-curve points. At lines 333-341, every filled sample is 255;
the remaining samples stay zero. The probe's ASCII A/S and accented masks all
contain zero samples strictly between 0 and 255.

An 8-bit storage type does not establish grayscale coverage. Implement curve
flattening and coverage sampling; update demo labels/report claims until then.

### P2 — newly exported Metal helper violates the public API naming rule

`stdlib/vir/gpu/metal.vri:364,401` adds/exports `metal_dispatch_kernel_2d`.
VIR-SPC-0020 requires camelCase for new public APIs. Existing snake_case provider
functions do not exempt this new helper. Rename it and its callers without
introducing a new compatibility alias for an unestablished API.

### Additional memory-safety concern found by source inspection

Both fixed/dynamic DEFLATE match loops capture `outBuf.data` before a loop
that calls `buffer_push` (`png.vri:509-516` and `663-670`). Buffer growth
allocates, copies, and frees the old allocation (`mem/buffer.vri:45-50`).
For malformed oversized output that crosses capacity within a match, the
saved read pointer becomes stale before the next iteration; the size limit
is checked only after the match. This path was not executed under an allocator
guard in this review. Check output limits before expansion and reserve the
complete match/reload the current pointer while preserving overlapping-copy
semantics. Do not certify memory safety based solely on self-roundtrip tests.

## Reproduction commands

From the repository root, compile each audit fixture with:

```sh
bin/virc docs/evidence/acceptance-2026-11-05/graphics-review/glyphAudit.vri -O0 -q -o /tmp/glyphAudit
/tmp/glyphAudit
bin/virc docs/evidence/acceptance-2026-11-05/graphics-review/pngTruncatedStoredAudit.vri -O0 -q -o /tmp/pngTruncatedStoredAudit
perl -e 'alarm 3; exec @ARGV' /tmp/pngTruncatedStoredAudit
```

Repeat with O1–O3. Perl only installs a timeout and execs the native fixture;
it does not implement decoding or test assertions. Logs are retained beside
this README. No Windows/Linux execution or complete PNG/font conformance audit
was performed.
