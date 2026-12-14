---
module: test
title: Test
summary: In-process native unit testing framework, suite runner, and assertion library.
source:
  - name: test
    path: vir/test/test.vri
status: stable
notes: >-
  Provides standard in-process test definitions, suite aggregation, execution,
  and assertion helpers for Vir standard library and user test suites.
---

# Test

In-process native unit testing framework providing test suites, test cases,
execution reporting, and assertion helpers.

```vir
import TestSuite, TestCase, TestReport, TestResult from test
import suite_new, suite_add, suite_run, report_ok from test
import pass, fail, test_skip, expect_true, expect_eq_i64 from test

func test_math() -> TestResult:
    out expect_eq_i64(1 + 1, 2)
end.

func main:
    var s = suite_new("MathSuite")
    suite_add(s, "addition", test_math)
    var rep = suite_run(s)
    if report_ok(rep) do
        out 0
    end
    out 1
end.
```

## Boundary

| In `test` | Not in `test` |
|---|---|
| In-process test case & suite management | CLI process runner → external test harness |
| Assertion helpers (`expect_*`, `pass`, `fail`) | Benchmark timing loops → [`bench`](bench.md) |
| Standard sequential suite runner | Distributed / parallel runner → `test.parallel` |
| Exit / summary reporting | Snapshot diff engine → `test.snapshot` |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `TestResult` | `test.TestResult` | `enum TestResult { Pass = 0, Fail = 1, Skip = 2, Error = 3 }` | `vir/test/test.vri` | keep |
| `TestCase` | `test.TestCase` | `entity TestCase` | `vir/test/test.vri` | keep |
| `TestSuite` | `test.TestSuite` | `entity TestSuite` | `vir/test/test.vri` | keep |
| `TestReport` | `test.TestReport` | `entity TestReport` | `vir/test/test.vri` | keep |
| `suite_new` | `test.allocSuite` | `test.allocSuite(name: string) -> TestSuite` | `vir/test/test.vri` | rename |
| `suite_add` | `test.addSuite` | `test.addSuite(ref s: TestSuite, name: string, run_fn: func() -> TestResult)` | `vir/test/test.vri` | rename |
| `suite_run` | `test.runSuite` | `test.runSuite(ref s: TestSuite) -> TestReport` | `vir/test/test.vri` | rename |
| `report_ok` | `test.isOk` | `test.isOk(ref r: TestReport) -> bool` | `vir/test/test.vri` | rename |
| `run_all_suites` | `test.runAllSuites` | `test.runAllSuites(ref suites: Vec) -> TestReport` | `vir/test/test.vri` | rename |
| `pass` | `test.pass` | `pass() -> TestResult` | `vir/test/test.vri` | keep |
| `fail` | `test.fail` | `fail() -> TestResult` | `vir/test/test.vri` | keep |
| `test_skip` | `test.skip` | `test_skip() -> TestResult` | `vir/test/test.vri` | keep |
| `expect_true` | `test.expectTrue` | `expect_true(cond: bool) -> TestResult` | `vir/test/test.vri` | keep |
| `expect_false` | `test.expectFalse` | `expect_false(cond: bool) -> TestResult` | `vir/test/test.vri` | keep |
| `expect_eq_i64` | `test.expectEqI64` | `expect_eq_i64(a: int, b: int) -> TestResult` | `vir/test/test.vri` | keep |
| `expect_eq_str` | `test.expectEqStr` | `expect_eq_str(a: string, b: string) -> TestResult` | `vir/test/test.vri` | keep |
| `expect_ne_i64` | `test.expectNeI64` | `expect_ne_i64(a: int, b: int) -> TestResult` | `vir/test/test.vri` | keep |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `test.TestResult` | `test.TestResult` | `enum TestResult { Pass = 0, Fail = 1, Skip = 2, Error = 3 }` | stable |
| `test.TestCase` | `test.TestCase` | `entity TestCase` | stable |
| `test.TestSuite` | `test.TestSuite` | `entity TestSuite` | stable |
| `test.TestReport` | `test.TestReport` | `entity TestReport` | stable |
| `test.allocSuite` | `test.allocSuite` | `test.allocSuite(name: string) -> TestSuite` | stable |
| `test.addSuite` | `test.addSuite` | `test.addSuite(ref s: TestSuite, name: string, run_fn: func() -> TestResult)` | stable |
| `test.runSuite` | `test.runSuite` | `test.runSuite(ref s: TestSuite) -> TestReport` | stable |
| `test.isOk` | `test.isOk` | `test.isOk(ref r: TestReport) -> bool` | stable |
| `test.runAllSuites` | `test.runAllSuites` | `test.runAllSuites(ref suites: Vec) -> TestReport` | stable |
| `test.pass` | `test.pass` | `pass() -> TestResult` | stable |
| `test.fail` | `test.fail` | `fail() -> TestResult` | stable |
| `test.testSkip` | `test.testSkip` | `test_skip() -> TestResult` | stable |
| `test.expectTrue` | `test.expectTrue` | `expect_true(cond: bool) -> TestResult` | stable |
| `test.expectFalse` | `test.expectFalse` | `expect_false(cond: bool) -> TestResult` | stable |
| `test.expectEqI64` | `test.expectEqI64` | `expect_eq_i64(a: int, b: int) -> TestResult` | stable |
| `test.expectEqStr` | `test.expectEqStr` | `expect_eq_str(a: string, b: string) -> TestResult` | stable |
| `test.expectNeI64` | `test.expectNeI64` | `expect_ne_i64(a: int, b: int) -> TestResult` | stable |

---

<a id="test.types"></a>
## Test Types

### `TestResult`

Scalar enum defining the execution outcome of a test case:

```vir
enum TestResult:
    Pass    = 0
    Fail    = 1
    Skip    = 2
    Error   = 3
end.
```

### `TestCase`

Represents an individual unit test with an associated executable function:

```vir
entity TestCase:
    name:    string,
    run_fn:  func() -> TestResult,
    result:  TestResult,
    message: string,
    time_ms: float
end.
```

### `TestSuite`

Container aggregating related test cases:

```vir
entity TestSuite:
    name:  string,
    tests: Vec
end.
```

### `TestReport`

Execution summary containing outcome counters and duration:

```vir
entity TestReport:
    total:   int,
    passed:  int,
    failed:  int,
    skipped: int,
    errors:  int,
    time_ms: float
end.
```

---

<a id="test.allocSuite"></a>
## `test.allocSuite`

<!--
id: test.allocSuite
api: test.allocSuite
previous: suite_new
-->

```vir
test.allocSuite(name: string) -> TestSuite
```

Allocates and initializes an empty test suite with the given name.

### Parameters

- `name`: Human-readable identifier for the suite.

### Returns

A new `TestSuite` ready for test case registration.

---

<a id="test.addSuite"></a>
## `test.addSuite`

<!--
id: test.addSuite
api: test.addSuite
previous: suite_add
-->

```vir
test.addSuite(ref s: TestSuite, name: string, run_fn: func() -> TestResult) -> void
```

Appends a new test case to the given suite.

### Parameters

- `s`: Target `TestSuite` passed by mutable reference.
- `name`: Name describing the specific test.
- `run_fn`: Zero-argument function returning a `TestResult`.

---

<a id="test.runSuite"></a>
## `test.runSuite`

<!--
id: test.runSuite
api: test.runSuite
previous: suite_run
-->

```vir
test.runSuite(ref s: TestSuite) -> TestReport
```

Sequentially executes each test registered in the suite, records elapsed
wall-clock time and outcomes, prints progress to standard output, and returns
the aggregated `TestReport`.

### Parameters

- `s`: Target `TestSuite` passed by reference.

### Returns

`TestReport` containing totals for passed, failed, skipped, and error outcomes.

---

<a id="test.isOk"></a>
## `test.isOk`

<!--
id: test.isOk
api: test.isOk
previous: report_ok
-->

```vir
test.isOk(ref r: TestReport) -> bool
```

Checks whether the report indicates total success (0 failures and 0 errors).

---

<a id="test.helpers"></a>
## Assertion Helpers

### `pass`

```vir
pass() -> TestResult
```

Returns `TestResult.Pass`.

### `fail`

```vir
fail() -> TestResult
```

Returns `TestResult.Fail`.

### `test_skip`

```vir
test_skip() -> TestResult
```

Returns `TestResult.Skip`. Named `test_skip` to avoid collision with the
Vir loop control keyword `skip`.

### `expect_true`

```vir
expect_true(cond: bool) -> TestResult
```

Returns `TestResult.Pass` if `cond` is true, otherwise `TestResult.Fail`.

### `expect_false`

```vir
expect_false(cond: bool) -> TestResult
```

Returns `TestResult.Pass` if `cond` is false, otherwise `TestResult.Fail`.

### `expect_eq_i64`

```vir
expect_eq_i64(a: int, b: int) -> TestResult
```

Verifies `a == b`. On failure, emits diagnostic details to stderr and returns
`TestResult.Fail`.

### `expect_eq_str`

```vir
expect_eq_str(a: string, b: string) -> TestResult
```

Verifies `a == b` for native strings. On failure, emits diagnostic details to
stderr and returns `TestResult.Fail`.

### `expect_ne_i64`

```vir
expect_ne_i64(a: int, b: int) -> TestResult
```

Verifies `a != b`. Returns `TestResult.Pass` if not equal, otherwise
`TestResult.Fail`.

---

<a id="test.runAllSuites"></a>
## `test.runAllSuites`

<!--
id: test.runAllSuites
api: test.runAllSuites
previous: run_all_suites
-->

```vir
test.runAllSuites(ref suites: Vec) -> TestReport
```

Executes a list of `TestSuite` entities sequentially, printing overall summary
statistics and returning the combined `TestReport`.

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_test_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Independent tests: Fail/skip/error aggregation, `report_ok` negative path, pass rate reporting.
- Semantic validation: `./bin/virc stdlib/vir/test/test.vri --check --json` passes with zero diagnostics.

