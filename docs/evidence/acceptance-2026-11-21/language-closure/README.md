# Seven-language-issue verification evidence

These are intermediate observations, not release or issue-closure evidence.
The compiler calendar version remains 2026.2.38. The native LSP version bump
to 1.3.2 is independent; the temporary server's completion checks do not qualify
its complete semantic engine against subsequent compiler changes.

The first O1 compiler preserved the existing type-safety suite at 105/105.
Later intermediate compiler `/private/tmp/vir-seven-bindings-integrated`, SHA256
`b3433e6325d5af1b7f367b2f7b5abde79c1d1fa93713b735795f2c1c25a037c1`,
passes group 13 at 58/58, group 14 at 110/110, and group 15 at 39/39. The latter
uses the corrected independent FFI oracle, documented separately under
`../ffi-oracle/` and VIRC-RPT-0118.

Run those owner groups with:

```sh
VIR_SYSROOT=$PWD VIRC=/private/tmp/vir-seven-bindings-integrated \
  BOOTSTRAP_VIRC=$PWD/bin/virc LSP_BIN=/private/tmp/vir-lsp-saga ./run_tests.sh 13
VIR_SYSROOT=$PWD VIRC=/private/tmp/vir-seven-bindings-integrated \
  BOOTSTRAP_VIRC=$PWD/bin/virc ./run_tests.sh 14
VIR_SYSROOT=$PWD VIRC=/private/tmp/vir-seven-bindings-integrated \
  BOOTSTRAP_VIRC=$PWD/bin/virc ./run_tests.sh 15
```

Its type-safety preservation result is 104/105: a nested generic enum pattern
loses its payload type. The paired positive/negative production semantic unit
now passes after preserving constructor type arguments in declaration facts;
the rebuilt full compiler still needs to confirm this correction. The newer
tuple-destructuring/cast-projection regressions likewise require the next full
compiler build. Old logs are retained with their original outcomes.

`./run_tests.sh semantic-identity` builds current production passes 2-6 with
the baseline native compiler and checks pattern-reference identity, concrete
nested payload types, and positive/negative diagnostic counts. It is not a
typed MIR verifier, end-to-end code generation, or full type-core qualification.

The binding helper checks 64/1,024/16,384 declarations, probe/copy counters and
stale analysis generations. It does not establish total compiler complexity.

Both lifetime tests remain failing reproducers: loop replacement retains
unbounded arena cursor growth and untyped promotion changes a pointer-shaped
integer. Neither stdout values nor these cursor measurements establish RSS,
all-exit reclamation, or cross-target conformance.

See VIR-RPT-0016 and the seven source ISSUE acceptance criteria for remaining
canonical typing, generic migration, MIR mutation, memory, target, version,
generated-source sync and self-host fixed-point obligations.
