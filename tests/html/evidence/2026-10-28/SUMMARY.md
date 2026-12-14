# HTML long-file verification — 2026-10-28

CONFIRMED on Darwin arm64: 40/40 native cases at O0–O3 (seven stdlib HTML
fixtures and three InterVir template fixtures). `matrix.log` records each case;
compiler/run logs and `source.sha256` preserve the evidence.

Compiler: virc 2026.2.27, SHA-256
`74f362f9bb3e7308a18eaab34e6a2dee8f95f1900db9b1cc1448464d8b9421eb`.
The compiler was pinned and invoked with an explicit Vir sysroot.

New fixture `tests/strict_v2/html_large_file_e2e.vri` verifies byte-exact
parse/serialize and file write/read for a 1,310,763-byte UTF-8 HTML document,
including its tail marker. It also verifies serialization of 10,000 sibling
elements (20,001 total nodes). All four optimization levels pass.

The reported fixed-size data loss was confirmed in InterVir's static-file
transport, where callers read once at 32/64 KiB and CLI allocated only 8 KiB
for a 32 KiB read. The implementation and 24-case native socket matrix are
tracked separately by INV-ISS-0003 / INV-PLN-0003 / INV-RPT-0003 in InterVir.
The subsequent INV-PLN-0004 / INV-RPT-0004 phase also repairs the reverse proxy's
single-read path (INV-ISS-0005), bringing the native HTTP matrix to 56 cases
across O0–O3: 24 direct-file cases and 32 proxy cases. Complete CLI compilation
remains blocked by INV-ISS-0004. These focused passes do not
certify the full framework or SQLite implementation.

Command (wrapper supplies `--sysroot /Users/gengyang/Vir-3.0`):

```sh
VIRC=/private/tmp/vir-html-compiler-wrapper \
HTML_TEST_LOG_DIR=/private/tmp/vir-html-matrix-final \
INTERVIR_ROOT=/private/tmp/intervir-html-large-2026-10-28 \
bash tests/test_html.sh
```
