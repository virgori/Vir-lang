---
id: "VIR-ISS-0015"
type: "ISSUE"
domain: "VIR"
title: "Trailing default arguments are not specified or implemented"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-09"
updated: "2026-12-07"
owners:
  - "language"
  - "compiler"
components:
  - "functions"
  - "parser"
  - "type-checker"
  - "call-resolution"
  - "lowering"
related:
  issues:
    - "VIR-ISS-0016"
    - "VIRC-ISS-0062"
    - "VIRC-ISS-0133"
  plans:
    - "VIR-PLN-0012"
    - "VIR-PLN-0015"
    - "VIR-PLN-0016"
    - "VIRC-PLN-0115"
  reports:
    - "VIR-RPT-0012"
    - "VIR-RPT-0015"
    - "VIR-RPT-0016"
    - "VIR-RPT-0017"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "default-arguments"
  - "functions"
  - "ufcs"
  - "language-gap"
---

# VIR-ISS-0015 — Trailing default arguments are not specified or implemented

> Correction 2026-11-12: prior closure withdrawn; CLOSED → REOPENED → TRIAGED
> after review. Original investigation text below is historical. The current
> normative decision/disposition is recorded after Revision History, and the
> acceptance criteria below distinguish completed specification from pending code.
| 2026-11-20 | Began canonical implementation and registered native closure regressions under VIR-PLN-0016; acceptance and closure remain pending current compiler/runtime verification. |

## 1. Summary

Vir chưa có compiler support cho tham số cuối có default argument. Quyết định
ngôn ngữ được khóa trong ISSUE này: một parameter có default argument **nếu và
chỉ nếu** declaration của nó chứa explicit default expression `= expression`.
Compiler không được suy ra default argument từ type của parameter.

Ví dụ tổng quát:

```vir
func connect(host: string, port: int = 8080):
    # ...
end.

connect("localhost")
```

Đây là default argument, không phải default value của type và không phải
function overloading. Compiler phải điền đối số bị lược bỏ từ declaration đã
resolve trước khi hạ call.

## 2. Context

Compiler hiện lưu một function entry/parameter count theo tên và không có
grammar, typing hay lowering rule cho default value. Vec từng là motivating
consumer, nhưng canonical Vec API nay tách `remove` và `swapRemove`, nên không
còn phụ thuộc feature này.

Hai khái niệm độc lập:

- **Default argument:** expression do người lập trình ghi trong function
  declaration, ví dụ `port: int = 8080`.
- **Default value của type:** giá trị mà ngôn ngữ tự tạo khi thiếu initializer.

ISSUE này chỉ chấp nhận khái niệm thứ nhất. Nó không định nghĩa `int -> 0`,
`bool -> false`, `string -> ""`, pointer -> null/`none`, zero-filled entity,
hoặc bất kỳ implicit type default nào.

## 3. Expected Behavior

- Chỉ các tham số cuối liên tiếp mới được phép có default argument.
- Parameter không có explicit `= expression` luôn là bắt buộc, bất kể type.
- Một function vẫn có duy nhất một identity và một full parameter list.
- Compiler resolve declaration trước, đọc default expression đã lưu cùng
  parameter, kiểm tra expression tương thích với parameter type, rồi hạ call
  thiếu trailing arguments thành full call.
- Explicit argument tại call site luôn thay thế default expression tương ứng.
- Thiếu một required argument là compile-time error; compiler không được tổng
  hợp giá trị từ type để làm call hợp lệ.
- Ordinary calls và UFCS calls dùng cùng quy tắc; receiver không làm thay đổi vị
  trí các default parameter khai báo.
- Tính năng này không kích hoạt overload sets hoặc overload resolution.

Ví dụ lowering mục tiêu:

```vir
func example(a: int, b: int = 10):
    # ...
end.

example(5)      # equivalent full call: example(5, 10)
example(5, 20)  # explicit b overrides the declared default
example()       # error: required argument a is missing
```

## 4. Actual Behavior

- Active language specs không định nghĩa declaration syntax hoặc call semantics
  cho default arguments.
- Parser/type checker không ghi nhận default expression trên parameter.
- Arity checking yêu cầu số argument cố định của function đã resolve.
- Khai báo hai function cùng tên nhưng khác arity không cung cấp overload hợp
  lệ; một declaration che/lấn declaration còn lại trong current symbol model.

## 5. Reproduction

Target syntax (hiện chưa hợp lệ):

```vir
func connect(host: string, port: int = 8080):
    # ...
end.

connect("localhost")
```

## 6. Evidence

- CONFIRMED: không tìm thấy normative default-argument rule trong active Vir
  language specs.
- CONFIRMED: current compiler rejects the one-argument call when two same-name
  declarations with different arity are used as a substitute.
- CONFIRMED: Vec no longer depends on this feature; its canonical API has
  separate `remove` and `swapRemove` methods.
- DECIDED: no implicit default value is synthesized from a parameter type and
  no `Default` trait is introduced by this feature.
- NOT VERIFIED: default-expression lexical scope/evaluation details and final
  ABI representation in the implementation.

## 7. Scope

### Affected

- function/method parameter grammar and AST representation;
- declaration and call type checking;
- UFCS argument normalization;
- HIR/MIR lowering and diagnostics;
- ownership/effect rules for default expressions;
- function values and public ABI metadata where arity is observable.

### Not affected

- General function overloading;
- typed operation-selector lookup, tracked separately by `VIR-ISS-0016`;
- Vec removal API or algorithms.

## 8. Impact

Không có contract này, callers phải lặp lại các giá trị mặc định ở mọi call
site hoặc thư viện phải tạo wrapper riêng. Thêm overload để né vấn đề sẽ mở
rộng đáng kể ambiguity/type-resolution scope mà feature không yêu cầu.

## 9. Preliminary Analysis

- Restrict defaults to trailing parameters keeps arity normalization local and
  diagnostics deterministic.
- Default expressions need an explicit evaluation-time, name-resolution,
  ownership, side-effect, and error-flow contract in the normative SPEC. Những
  chi tiết đó không được dùng để mở lại quyết định “explicit expression only”.
- Lowering should produce a full call before backend ABI selection so omitted
  arguments do not create a second symbol.

## 10. Normative Decision (locked 2026-10-09)

```text
A parameter has a default argument if and only if its declaration contains an
explicit default expression.

The compiler must not synthesize default arguments from the parameter's type.
```

Hệ quả bắt buộc:

- `= expression` thuộc declaration và được lưu trên parameter AST/HIR.
- Expression phải type-check với declared parameter type.
- Omitted arguments được materialize từ resolved declaration.
- Không có `= expression` thì parameter là required.
- Không có implicit initialization policy cho primitive, pointer, string,
  entity, collection, hoặc generic type phát sinh từ feature này.
- Không yêu cầu hay ngầm tạo cơ chế `Default` trait.
- General function overloading nằm ngoài phạm vi.

Issue chuyển `OPEN -> TRIAGED`: semantic direction đã chốt; SPEC revision,
compiler implementation và verification vẫn là work chưa hoàn thành.

## 11. Acceptance Criteria

### Current contract-only acceptance (user scope correction 2026-12-03)

Người dùng xác nhận VIR-ISS là hợp đồng ngôn ngữ; hiện không triển khai code.
Các implementation checklists lịch sử bên dưới được giữ nguyên và chuyển sang
VIRC owners, không còn là điều kiện đóng contract record này. Không đánh dấu
implementation đã xong bằng language closure.

- [x] Có active normative contract hoặc explicit compiler-only handoff:
  VIR-SPC-0017/0018 §14.1.1: explicit trailing defaults, scope/evaluation/ownership/effects/generic/import/indirect ABI; compiler residual tại VIRC-ISS-0133.
- [x] Residual compiler/runtime/tooling obligations được giữ OPEN tại
  VIRC-ISS-0133, phối hợp VIRC-ISS-0121/0105/0106 theo phạm vi, cùng
  VIRC-PLN-0113 DRAFT; không bỏ historical criteria.
- [x] VIR-RPT-0017 ACCEPTED xác nhận contract-only disposition, document
  consistency và VPS gates; không chứng nhận compiler implementation.

### Historical criteria / implementation handoff inventory

- [x] Chốt explicit declaration expression là nguồn duy nhất của default
  argument.
- [x] Loại trừ type-derived defaults, implicit zero/null initialization và
  `Default` trait khỏi feature này.
- [x] Chốt trailing-only parameters và một callable identity, không overload.
- [x] Active English/Vietnamese specs define declaration grammar for trailing
  default parameters and reject a required parameter after a defaulted one.
- [x] Specs define resolution scope, type checking, evaluation order/time,
  ownership, side effects, and error propagation for default expressions.
- [x] Named ordinary calls, entity methods and free-function UFCS share one
  declaration-default rule; structural function values/callable fields require
  full arity because their types carry no default metadata (2026-11-12 decision).
- [x] Function identity, function values, ABI arity, and diagnostics are defined
  without introducing general overload resolution.
- [ ] Parser, AST/HIR/MIR, self-hosted compiler, and bootstrap path implement the
  approved contract.
- [ ] Positive/negative tests cover zero, one, and multiple trailing defaults;
  illegal non-trailing defaults; type mismatch; ownership/effect failures; and
  UFCS receiver handling.

- [ ] Declaration-scope shadowing, ordered once-only effects/errors, forbidden
  formal-parameter defaults, imported metadata, indirect full arity and generic
  substitution have executed positive/negative and O0–O3 target coverage.

## 12. Related Papers

### Issues

- `VIR-ISS-0016` — contextual typed operation selectors.
- `VIRC-ISS-0062` — compiler trailing default argument implementation.

### Plans

- `VIR-PLN-0012` — trailing default argument specification plan.
- `VIRC-PLN-0076` — trailing default argument compiler plan.

### Reports

- `VIR-RPT-0012` — trailing default argument specification report.
- `VIRC-RPT-0091` — trailing default argument compiler verification report.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CONTRACT_CLOSED only: current normative text and open compiler handoff checked; no implementation completion claim. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIR-ISS-0015). |
| 2026-11-11 | Formalized §14.1.1 in English and Vietnamese specifications and closed VIR-ISS-0015 |
| 2026-10-09 | Locked explicit-declaration-only defaults; rejected type-derived defaults and moved OPEN → TRIAGED |
| 2026-10-09 | Opened for Vec `remove(index, operation = preserve)` without overloads |
| 2026-10-09 | Vec dependency withdrawn after choosing separate `remove` and `swapRemove`; issue remains as an independent language feature |
| 2026-11-12 | Linked VIR-PLN-0015 |
| 2026-11-12 | Linked VIR-RPT-0015 |
| 2026-11-12 | Withdrew prior closure after independent audit; REOPENED → TRIAGED; adopted corrected normative contract and reset unsupported implementation/evidence criteria under VIR-PLN-0015 |

| 2026-11-20 | Linked VIR-PLN-0016 |
| 2026-11-21 | Linked VIR-RPT-0016 |
| 2026-12-03 | Linked VIR-RPT-0017 |
| 2026-12-03 | Linked VIRC-ISS-0133 |
| 2026-12-03 | User-directed scope correction: VERIFYING contract-only disposition; preserve historical implementation checklists and hand off to open VIRC-ISS-0133 / existing owners under VIRC-PLN-0113; no code or implementation closure claimed. |

| 2026-12-03 | RESOLVED: accepted VIR-RPT-0017 verifies current normative contract or compiler-only handoff; document/VPS gates pass; historical implementation criteria remain open under VIRC owners. |

| 2026-12-03 | RESOLVED → CLOSED for the language-contract record only; VIRC-ISS-0133/0121/0105/0106 and their implementation obligations are not closed or certified by this disposition. |

| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
## 14. Current Correction and Disposition (2026-11-12)

The corrected contract is VIR-SPC-0017/0018 §14.1.1 (v3.8.0).
Names bind at the declaration; needed defaults evaluate once per call after
explicit arguments, in parameter order, with normal ownership/effects/errors.
Formal value parameters and implicit this are excluded from default scope in
this revision. Generic defaults do not infer otherwise unresolved parameters.

Named functions/methods/free-UFCS calls use declaration metadata. Structural
function values and callable fields require full arity: defaults are not in
their structural type or ABI. The earlier acceptance wording that required
callable fields to inherit declaration defaults is explicitly corrected for
this representation reason, not to make a failing test pass.

CONFIRMED: the declaration-scope probe in the 2026-11-12 audit prints 99 instead
of the declaration-bound 7 on the audited compiler. Literal/default-arity
success is retained as narrow evidence. Implementation, ownership/effect,
imported metadata, indirect arity and O0–O3/target conformance remain pending.
Historical VIRC-ISS-0062 does not establish those broader requirements.
The specification correction is complete; the combined language/compiler
acceptance is not, so the issue is TRIAGED rather than CLOSED.

Evidence: `docs/evidence/acceptance-2026-11-12/vir-contract-correction/`;
prior audit: `docs/evidence/acceptance-2026-11-12/closed-issue-audit/AUDIT.md`.
Current plan/report: VIR-PLN-0015 and VIR-RPT-0015.
