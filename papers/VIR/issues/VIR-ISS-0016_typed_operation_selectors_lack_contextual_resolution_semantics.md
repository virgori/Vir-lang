---
id: "VIR-ISS-0016"
type: "ISSUE"
domain: "VIR"
title: "Typed operation selectors lack contextual resolution semantics"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-09"
updated: "2026-12-07"
owners:
  - "language"
  - "compiler"
components:
  - "type-system"
  - "name-resolution"
  - "call-resolution"
  - "modules"
  - "diagnostics"
related:
  issues:
    - "VIR-ISS-0015"
    - "VIRC-ISS-0063"
    - "VIRC-ISS-0133"
  plans:
    - "VIR-PLN-0014"
    - "VIR-PLN-0015"
    - "VIR-PLN-0016"
    - "VIRC-PLN-0115"
  reports:
    - "VIR-RPT-0014"
    - "VIR-RPT-0015"
    - "VIR-RPT-0016"
    - "VIR-RPT-0017"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "typed-selectors"
  - "contextual-resolution"
  - "name-resolution"
  - "language-gap"
---

# VIR-ISS-0016 — Typed operation selectors lack contextual resolution semantics

> Correction 2026-11-12: prior closure withdrawn; CLOSED → REOPENED → TRIAGED
> after review. Original investigation text below is historical. The current
> normative decision/disposition is recorded after Revision History, and the
> acceptance criteria below distinguish completed specification from pending code.
| 2026-11-20 | Began canonical implementation and registered native closure regressions under VIR-PLN-0016; acceptance and closure remain pending current compiler/runtime verification. |

## 1. Summary

Vir chưa implement typed operation selector. Quyết định ngôn ngữ được khóa
trong ISSUE này: một giá trị ngắn như `swap` được resolve từ expected parameter
type tại call site; nó không trở thành keyword toàn cục, implicit global
constant, hoặc overload discriminator.

Ví dụ một API có thể dùng typed selector:

```vir
image.resize(width, height, nearest)
```

Issue này độc lập với trailing default arguments (`VIR-ISS-0015`).
Vec từng là motivating consumer, nhưng canonical Vec API nay dùng method riêng
`swapRemove` và không còn phụ thuộc typed selectors.

## 2. Context

Tên `swap` đã có nghĩa bình thường trong chương trình (ví dụ method đổi hai
phần tử). Biến nó thành keyword toàn cục sẽ tạo collision và mở rộng grammar
không cần thiết. Selector phải có type identity, declaration rules, visibility,
và contextual lookup rõ ràng để cùng một spelling có thể tồn tại an toàn trong
các selector types khác nhau.

Selector value phải được khai báo tường minh trong một typed selector domain.
Compiler không được tự tạo selector chỉ vì gặp một bare identifier ở argument
position.

## 3. Expected Behavior

- `swap` trong vị trí argument được xét như selector candidate khi expected
  parameter type cho phép selector đó.
- `swap` không trở thành reserved/global keyword.
- Callee/function declaration phải được resolve trước để cung cấp expected type
  của parameter; resolver không suy type chỉ từ spelling `swap`.
- Selector có typed identity; spelling giống nhau ở các selector type không tự
  tạo ambiguity khi expected type là duy nhất.
- Ordinary lexical binding cùng spelling giữ ordinary identifier semantics và
  shadow contextual selector lookup; selector lookup chỉ là fallback khi không
  có ordinary binding phù hợp trong lexical scope.
- Khi không có expected type, không có matching selector, hoặc có nhiều type
  hợp lệ, compiler báo diagnostic ổn định thay vì đoán.
- Module visibility/import rules ngăn selector bị rò vào global namespace.
- Sau resolution, selector là typed value/constant bình thường trong IR; backend
  không nhận một magic identifier hoặc Vec-specific flag.

## 4. Actual Behavior

- Active specs chỉ có ordinary identifier/name lookup; không có contextual
  selector lookup từ expected parameter type.
- Compiler chưa có selector declaration/type representation.
- Bare `swap` hiện phải resolve như ordinary name hoặc fail unresolved.
- Không có collision, qualification, import, or ambiguity policy cho selector.

## 5. Reproduction

Target call (hiện chưa có contract):

```vir
image.resize(640, 480, nearest)
```

Compiler phải biết expected operation-selector type từ parameter của `resize`
trước khi resolve `nearest`; ordinary global identifier lookup là không đủ.

## 6. Evidence

- CONFIRMED: `swap` không phải Vir keyword trong active language/compiler keyword
  sets được audit.
- CONFIRMED: không tìm thấy typed/contextual operation-selector mechanism trong
  active specs hoặc current resolver.
- CONFIRMED: ordinary identifiers can share spellings with selector candidates,
  so global-keyword treatment would break normal namespaces.
- DECIDED: selector membership is explicit and typed; no selector is synthesized
  from an identifier spelling.
- NOT VERIFIED: final selector declaration/qualification syntax and physical
  representation.

## 7. Scope

### Affected

- selector declaration and typed identity;
- expected-type-directed name resolution;
- imports, visibility, qualification, and collision rules;
- type checker, HIR/MIR representation, diagnostics, and tooling;
- use in ordinary and default arguments.

### Not affected

- Creating a global `swap` keyword;
- general function overloading;
- default-argument omission/lowering, tracked by `VIR-ISS-0015`;
- the Vec removal API or algorithms.

## 8. Impact

Nếu thiếu typed selectors, APIs muốn dùng selector phải dùng qualified enum
variants, boolean/magic integer, hoặc method names riêng. Nếu selector spelling
bị reserve toàn cục, thay đổi còn ảnh hưởng mọi module và các API/biến hợp lệ
đang dùng spelling đó.

## 9. Preliminary Analysis

- Expected-type lookup keeps selector names local to their operation domain and
  avoids global keyword growth.
- Resolver must not use result-type guessing or silently select among multiple
  selector types.
- A qualified escape form is required for explicit disambiguation or when
  ordinary lexical shadowing applies; exact syntax requires a SPEC decision.
- Selector representation must state equality, storage/ABI, pattern matching,
  serialization, and FFI boundaries—or explicitly exclude them.

## 10. Normative Decision (locked 2026-10-09)

Typed operation selectors follow this resolution contract:

1. Resolve the callee and its parameter list.
2. Obtain the expected selector type for the argument position.
3. Perform ordinary lexical identifier lookup first. An ordinary binding keeps
   its normal meaning and must type-check normally.
4. If no ordinary binding resolves the bare identifier, look for an explicitly
   declared selector member with that spelling in the expected selector type.
5. Succeed only when exactly one visible member matches; otherwise emit an
   unresolved/ambiguous selector diagnostic.
6. Lower the result as a typed value. The spelling is not carried as backend
   magic and does not create a second function identity.

Locked exclusions:

- `swap`, `preserve`, and future selectors are not reserved words.
- A selector is not an automatically imported global constant.
- Compiler does not synthesize selector members from parameter/function names.
- Selector resolution does not add function overloading.
- No library receives a special-case resolver rule.

Issue chuyển `OPEN -> TRIAGED`: semantic direction đã chốt; declaration and
qualification syntax, SPEC revision, compiler implementation, and verification
remain pending work.

## 11. Acceptance Criteria

### Current contract-only acceptance (user scope correction 2026-12-03)

Người dùng xác nhận VIR-ISS là hợp đồng ngôn ngữ; hiện không triển khai code.
Các implementation checklists lịch sử bên dưới được giữ nguyên và chuyển sang
VIRC owners, không còn là điều kiện đóng contract record này. Không đánh dấu
implementation đã xong bằng language closure.

- [x] Có active normative contract hoặc explicit compiler-only handoff:
  VIR-SPC-0017/0018 §14.1.2: expected nominal enum, lexical priority/visibility/ambiguity/qualification; compiler residual tại VIRC-ISS-0133.
- [x] Residual compiler/runtime/tooling obligations được giữ OPEN tại
  VIRC-ISS-0133, phối hợp VIRC-ISS-0121/0105/0106 theo phạm vi, cùng
  VIRC-PLN-0113 DRAFT; không bỏ historical criteria.
- [x] VIR-RPT-0017 ACCEPTED xác nhận contract-only disposition, document
  consistency và VPS gates; không chứng nhận compiler implementation.

### Historical criteria / implementation handoff inventory

- [x] Chốt expected-parameter-type-directed resolution.
- [x] Chốt selector members phải được khai báo tường minh và có typed identity.
- [x] Loại trừ global keywords, implicit globals, overload resolution và
  Vec-specific compiler handling.
- [x] Chốt ordinary lexical bindings giữ nghĩa bình thường và shadow selector
  fallback lookup.
- [x] Active English/Vietnamese specs define selector declaration, typed
  identity, values, and contextual lookup from an expected type.
- [x] Specs explicitly state selectors are not global keywords and define how
  ordinary identifiers named `swap`/`preserve` continue to resolve.
- [x] Visibility, import, qualification, same-spelling collisions, shadowing,
  and ambiguity diagnostics are deterministic.
- [x] Behavior without an expected type and behavior across generic/type-variable
  parameters are specified.
- [x] Runtime/ABI representation and permitted uses outside call arguments are
  defined or explicitly deferred.
- [ ] Compiler and self-host path implement positive/negative resolution tests,
  including collisions with fields, methods, locals, and imported names.

- [ ] Executed controls cover case-fold collisions (including exact spelling),
  resolved factory/member/chained receivers, generic/indirect signatures, imported
  visibility, payload rejection and stable ambiguity diagnostics across targets.

## 12. Related Papers

### Issues

- `VIR-ISS-0015` — trailing default arguments.
- `VIR-ISS-0011` — classification of keywords and language/library forms.
- `VIRC-ISS-0063` — compiler contextual selector resolution implementation.

### Plans

- `VIR-PLN-0014` — contextual typed operation selector specification plan.

### Reports

- `VIR-RPT-0014` — contextual typed operation selector specification report.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CONTRACT_CLOSED only: current normative text and open compiler handoff checked; no implementation completion claim. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (VIR-ISS-0016). |
| 2026-10-09 | Locked contextual typed-selector resolution and moved OPEN → TRIAGED |
| 2026-10-09 | Opened for contextual `preserve`/`swap` operation selection in Vec |
| 2026-10-09 | Vec dependency withdrawn after choosing separate `remove` and `swapRemove`; issue remains an independent language feature |
| 2026-11-11 | Standardized §14.1.2 in VIR-SPC-0017 and VIR-SPC-0018 via VIR-PLN-0014 and verified in VIR-RPT-0014. Status TRIAGED -> CLOSED. |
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

The corrected contract is VIR-SPC-0017/0018 §14.1.2 (v3.8.0).
Use the resolved callee/signature and concrete nominal expected enum after
ordinary generic substitution; preserve lexical/import binding precedence.
Only visible zero-payload variants are contextual candidates. Count distinct
exact-or-ASCII-fold matches together; more than one is ambiguous, even when
one spelling is exact. Ordinary qualified enum syntax is case-sensitive.

Unresolved generic types cannot be inferred by searching enums. Payloads need
explicit constructors. Outside call arguments, including default declarations,
use ordinary binding or qualification. Enum layout, ownership, equality and
FFI rules remain the existing enum contract, not a new selector representation.

CONFIRMED: selectorAmbiguity compiles and chooses the first member; the factory
receiver probe fails while its qualified control succeeds. Source in
semantic/names/selectors.vri has first-match folding and a same-name method
scan fallback. These violate deterministic callee/type-based resolution.
The normative decision is complete; compiler/import/generic/payload/indirect
and diagnostic coverage remain pending under this issue and the work identified
by VIRC-ISS-0063. Status is TRIAGED.

Evidence: `docs/evidence/acceptance-2026-11-12/vir-contract-correction/`;
prior audit: `docs/evidence/acceptance-2026-11-12/closed-issue-audit/AUDIT.md`.
Current plan/report: VIR-PLN-0015 and VIR-RPT-0015.
