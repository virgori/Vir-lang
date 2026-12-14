---
id: "IVIR-RPT-0006"
type: "REPORT"
domain: "IVIR"
title: "InterVir HTTP compression Content-Length re-verification report"
status: "ACCEPTED"
created: "2026-11-28"
updated: "2026-11-28"
owners:
  - "intervir"
components:
  - "http"
  - "compression"
  - "middleware"
related:
  issues:
    - "IVIR-ISS-0003"
  plans:
    - "IVIR-PLN-0004"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "web-framework"
  - "compression"
  - "content-length"
  - "re-verification"
---

# IVIR-RPT-0006 — InterVir HTTP compression Content-Length re-verification report

## 1. Executive Summary

Re-verified `IVIR-ISS-0003` after the 2026-11-04 reopen caused by `Content-Length` header truncation (`Content-Len5`) in `/Users/gengyang/Desktop/Repo/intervir/middleware/compress.vri`. Confirmed the exact header byte lengths (`84`, `60`, `37`) at `compress.vri:435,452,454`, added explicit `Content-Length` header assertions (`230`, `207`, `15`, `140`) to `/Users/gengyang/Desktop/Repo/intervir/tests/unit/test_middleware_compress.vri` across all response pathways (compressed gzip, uncompressed compressible fallback with `Vary`, small payload bypass, and incompressible binary MIME bypass), and verified `100% PASS` (`exit 0`) across `-O0`, `-O1`, `-O2`, and `-O3` using `bin/virc 2026.2.38`.

## 2. Source Issues

- `IVIR-ISS-0003`

## 3. Source Plans

- `IVIR-PLN-0004`

## 4. Implementation Summary

- Audited `/Users/gengyang/Desktop/Repo/intervir/middleware/compress.vri:435,452,454`:
  - Compressed gzip path: `"\r\nContent-Encoding: gzip\r\nVary: Accept-Encoding\r\nConnection: close\r\nContent-Length: "` = exact `84` bytes.
  - Uncompressed compressible fallback: `"\r\nVary: Accept-Encoding\r\nConnection: close\r\nContent-Length: "` = exact `60` bytes.
  - Incompressible fallback: `"\r\nConnection: close\r\nContent-Length: "` = exact `37` bytes.
  - HEAD suppression: `if url_str_eq(ctx.req.req_method, "HEAD") do eligible = false end` and `if body_len > 0 and not url_str_eq(ctx.req.req_method, "HEAD")`.
- Hardened `/Users/gengyang/Desktop/Repo/intervir/tests/unit/test_middleware_compress.vri` with strict `res.header("Content-Length")` equality assertions (`230` for gzip-framed 207-byte JSON, `207` for identity JSON, `15` for small JSON bypass, `140` for binary PNG bypass).

## 5. Changes by Component

- `/Users/gengyang/Desktop/Repo/intervir/tests/unit/test_middleware_compress.vri`: added exact `Content-Length` header regression assertions for Scenarios 4A–4D (`sys_exit(137..140)` on mismatch).

## 6. Deviations from Plan

None; supplements `IVIR-RPT-0004` following the 2026-11-04 reopen.

## 7. Verification

Executed on `macos-arm64` with `/Users/gengyang/Vir-3.0/bin/virc` (`2026.2.38`, `--sysroot /Users/gengyang/Vir-3.0`):

| Optimization Tier | Command | Result |
|---|---|---|
| `-O0` | `virc tests/unit/test_middleware_compress.vri -O0` + execute | `PASS` (`EXIT=0`, all 8 scenarios including exact `Content-Length`) |
| `-O1` | `virc tests/unit/test_middleware_compress.vri -O1` + execute | `PASS` (`EXIT=0`, all 8 scenarios including exact `Content-Length`) |
| `-O2` | `virc tests/unit/test_middleware_compress.vri -O2` + execute | `PASS` (`EXIT=0`, all 8 scenarios including exact `Content-Length`) |
| `-O3` | `virc tests/unit/test_middleware_compress.vri -O3` + execute | `PASS` (`EXIT=0`, all 8 scenarios including exact `Content-Length`) |

## 8. Acceptance Criteria

- [x] Accept-Encoding quality/wildcard/identity parsing, eligibility policy, and `Vary` behavior verified across `-O0..-O3`.
- [x] Advertised gzip codec bitstream verified (`0x1F 0x8B 0x08`, Deflate stored block, CRC-32, ISIZE).
- [x] HEAD suppression, 204/304/1xx exclusion, small-payload bypass, incompressible MIME bypass, and exact `Content-Length` headers verified across `-O0..-O3`.
- [x] Reopen cause (`Content-Len5` truncation) permanently covered by exact `Content-Length` assertions in `test_middleware_compress.vri`.

## 9. Known Limitations

- Deflate encoding uses RFC 1951 stored blocks as noted in `IVIR-RPT-0004`; runtime execution verified on `macos-arm64`.

## 10. Remaining Work

None for `IVIR-ISS-0003`.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `IVIR-ISS-0003`, `IVIR-PLN-0004`, `IVIR-RPT-0004`

## 13. Revision History

| Date | Change |
|---|---|
| 2026-11-28 | Re-verified `Content-Length` header fix and added strict `Content-Length` assertions across `-O0..-O3`; `READY_FOR_CLOSE`. |
