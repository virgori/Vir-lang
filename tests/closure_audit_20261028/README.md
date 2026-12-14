# Closure audit — 2026-10-28

Audit of VIRC-ISS-0085, VIRC-ISS-0087, VIRC-ISS-0093 and VIRC-ISS-0073.
Findings and remediation are in VIRC-RPT-0097 and VIRC-PLN-0080.

Pinned compiler: virc 2026.2.27, SHA-256
`74f362f9bb3e7308a18eaab34e6a2dee8f95f1900db9b1cc1448464d8b9421eb`.
Host: Darwin arm64. HEAD: `1e3ffa9253050f5cee993573e78e7bd774c392d2`, dirty tree.
The source manifest identifies inspected files; a fresh compiler bootstrap was
not performed, so binary/source provenance is not inferred from version alone.

Run the native matrix from this repository:

```sh
VIRC=/path/to/pinned-virc-wrapper \
AUDIT_LOG_DIR=/path/to/logs \
bash tests/closure_audit_20261028/run.sh
```

The wrapper supplies `--sysroot /Users/gengyang/Vir-3.0` when the pinned
compiler is copied outside its normal toolchain location. Current result is
**32 PASS / 12 FAIL**, exit 1. Expected behavior remains the oracle:

- `module_owned.vri` and `indirect_move.vri` must reject E5001, but are accepted
  at O0–O3. The selectively imported direct-call control rejects correctly.
- `index_side_effect.vri` must print `1,15,30`, but prints `2,10,15` at O0–O3.
  The simple-assignment control passes.
- Existing method-collision, method-body negative and array-layout fixtures,
  explicit fixed arrays, namespace borrowing and native thread smoke pass.

Additional evidence outside the 44-case matrix:

- Native thread direct/assembled startup smoke passes O0–O3.
- Q8 benchmark runs once at O3 and meets speedup on this host. Its warning-only
  threshold and approximate checksum do not establish all performance/safety ACs.
- `../backend_convergence/closure_audit_riscv_opcodes.vri` executes host encoder
  logic: verifier/legal and encoder result are `1,0,1,0`, with unhandled 216/217.
  This does not execute RISC-V machine code. Compiler fallback registry usage
  matches the existing backend-convergence fixtures.
- Compiling the existing `test_mc_roundtrip.vri` at O0 returns 139 and produces
  no executable. Root cause remains unclassified; no missing executable was
  counted as a passing runtime test.

`evidence/` retains compiler/run logs, stdout diffs, results TSV, opcode set
comparison and compiler/source SHA-256 manifests. Binaries and generated
assembly are temporary artifacts, not checked in. Full repository, fresh
bootstrap, Linux/RISC-V runtime, resource-exhaustion stress, RSS slope and
consumer prefill/decode were not run in this audit.

No compiler/stdlib implementation or language specification was changed.
