---
id: "VIRC-ISS-0074"
type: "ISSUE"
domain: "VIRC"
title: "Declaration groups depend on undocumented indentation instead of separators"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-14"
updated: "2026-10-26"
owners:
  - "VIRC"
components:
  - "parser"
  - "language-conformance"
  - "declarations"
  - "diagnostics"
  - "self-hosting"
related:
  issues:
    - "VIR-ISS-0020"
    - "VIRC-ISS-0082"
  plans:
    - "VIRC-PLN-0062"
  reports:
    - "VIRC-RPT-0080"
supersedes: null
superseded_by: null
tags:
  - "declaration-groups"
  - "separator"
  - "indentation"
  - "parser-spec-divergence"
---

# VIRC-ISS-0074 — Declaration groups depend on undocumented indentation instead of separators

## 1. Summary

2026-10-19 corrective audit: REOPENED, then reviewed into TRIAGED. A reduced
standalone function with `in value: int` followed by a body declaration headed
by `let` on its own line fails E1001 at that `let` on installed virc 2026.2.18
(ee08356b identity). The otherwise identical inline `let adjusted = value + 1`
control passes. The current x86 cast candidate reproduces the same failure.
This contradicts the keyword-on-own-line acceptance criterion below and stays
under this existing ISSUE, not a new allocation. Reproducer, passing control
and JSON diagnostics: `scratch/vir-0073-cast.6nZ9OB/let-block-probe.vri`,
`let-inline-control.vri`, `let-block-probe.log` and
`let-block-probe-candidate.log`. No parser/spec fix is claimed in the x86 wave;
historical closure evidence remains preserved below.

Parser hiện dùng cột thụt lề để quyết định một dòng `name = expr` sau
`var`/`let`/`const` có tiếp tục declaration group hay bắt đầu statement mới.
Active language specification chỉ định separator là `;` hoặc newline và không
quy định indentation có ý nghĩa cú pháp. Vì vậy thay đổi whitespace đơn thuần
có thể đổi AST, mutability và kết quả semantic analysis.

Issue này ghi nhận divergence giữa SPEC và parser, đồng thời yêu cầu chốt một
quy tắc biên nhóm không mơ hồ cho cả hai dạng đang được SPEC mô tả:

```vir
var a = 10
b = 20
```

và phép gán lại:

```vir
var x = 5
x = x + 1
```

Khoảng trống normative và semantic contract đề xuất được tách sang
`VIR-ISS-0020`. Issue này chỉ sở hữu compiler implementation, migration và
verification sau khi language rule được phê duyệt.

## 2. Context

`VIR-SPC-0018` §1.0 định nghĩa duy nhất:

```ebnf
separator := ";" | NEWLINE
list      := item (separator item)*
```

Phần này nói nhóm kết thúc khi gặp keyword kế tiếp, `end`/`end.`, hoặc hết ngữ
cảnh khối. §5.3 lặp lại rằng nhóm `var` dùng `;` hoặc newline giữa các phần tử.
Không phần nào trong hai quy tắc này khai báo indentation là token, separator,
hay group boundary.

Tuy nhiên, §5.4 đồng thời dùng `var x = 5` rồi `x = x + 1` ở dòng kế tiếp để
minh họa reassignment. Do `x = expr` và một declaration member không ghi lại
keyword có cùng token shape, SPEC hiện thiếu quy tắc phân giải biên nhóm đủ
chính xác để giữ cả grouped declaration và reassignment mà không dựa vào
indentation ngầm.

`VIR-SPC-0017`/`0018` v3.7.0, được đóng qua `VIR-ISS-0020`, quy định phân loại
theo symbol tại đúng source position: một
`name = expr` trỏ tới binding đang accessible là assignment; nếu không có
binding thì đó là declaration mới kế thừa `var`/`let`/`const` của group.
Assignment không hợp lệ phải báo lỗi, không được fallback thành declaration;
bare assignment tới binding ở outer scope không tạo shadow, còn shadowing cần
keyword khai báo tường minh.

## 3. Expected Behavior

- Indentation không được làm thay đổi AST hoặc semantics khi active SPEC chưa
  định nghĩa indentation là cú pháp.
- `var a = 10` rồi newline `b = 20` phải được nhận là một declaration group
  theo separator contract hiện hành, không đòi `b` thụt sâu hơn `var`.
- Dạng đặt keyword trên dòng riêng cũng không được đòi declaration đầu tiên
  thụt lề chỉ vì parser implementation dùng cột để tìm boundary.
- `var`, `let` và `const` phải dùng cùng một quy tắc separator và boundary ở
  module scope, function scope và nested block scope.
- Reassignment hợp lệ như ví dụ §5.4 phải tiếp tục được nhận đúng. SPEC và
  parser phải có một quy tắc phân giải deterministic cho token shape
  `identifier = expression`; implementation không được thay quy tắc đó bằng
  whitespace convention không được chuẩn hóa.
- Parser phải giữ đủ group context để semantic name resolution phân loại các
  candidate theo thứ tự nguồn; AST đi vào type checking/lowering phải chứa node
  declaration hoặc assignment đã được phân giải, không còn phụ thuộc cột.
- Nếu symbol accessible đã tồn tại, candidate là assignment; lỗi mutability
  hoặc symbol kind phải fail terminally, không được reinterpret thành
  declaration mới.
- Nếu chưa có symbol accessible, candidate kế thừa declaration kind đang active.
  Bare use của tên outer-scope là assignment; shadowing cần keyword tường minh.
- Cùng dòng vẫn cần `;` giữa các thành viên theo §1.0.

## 4. Actual Behavior

`parse_var_decl()` nhận `kw_col`, sau đó:

- báo `expected declaration indented after keyword` nếu keyword đứng cuối dòng
  và declaration đầu tiên có `tok.col <= kw_col`;
- sau mỗi newline, kết thúc declaration group nếu token kế tiếp có
  `tok.col <= kw_col`;
- chỉ xét token shape có thể bắt đầu declaration sau khi đã áp dụng boundary
  theo cột.

Vì vậy với một keyword và member đầu tiên trên cùng dòng, member kế tiếp cùng
cột với keyword bị parse thành statement riêng. Thụt member đó thêm whitespace
lại đưa nó vào `VarDeclGroup`.

Case `const` làm khác biệt quan sát được rõ ràng:

```vir
func main:
    const A = 10
    B = 20
    B = 21
    print A + B
end.
```

Compiler hiện compile thành công và chương trình in `31`, nghĩa là `B = 20`
không kế thừa tính bất biến của declaration group. Chỉ cần đổi dòng đó thành
`        B = 20`, lần gán `B = 21` bị semantic checker từ chối với `E3003`.

Semantic pass 3 hiện đã lookup một `Assign` và đăng ký mutable implicit local
khi không tìm thấy symbol. Tuy nhiên parser đã quyết định `Assign` hay
`VarDeclGroup` trước đó, nên pass này không biết active group kind. Ngoài ra,
pass 2 pre-register một số module declarations; lookup dùng cho phân loại mới
phải tôn trọng source-order visibility thay vì chỉ hỏi symbol table có tên hay
không.

## 5. Reproduction

Tạo `/private/tmp/virc_iss_0074_unindented.vri`:

```vir
func main:
    const A = 10
    B = 20
    B = 21
    print A + B
end.
```

Chạy:

```sh
./bin/virc /private/tmp/virc_iss_0074_unindented.vri \
  -q -o /private/tmp/virc_iss_0074_unindented
/private/tmp/virc_iss_0074_unindented
```

Observed ngày 2026-10-14 với self-hosted `virc 2026.2.9`:

```text
31
```

Sau đó chỉ thụt dòng `B = 20` sâu hơn keyword:

```vir
func main:
    const A = 10
        B = 20
    B = 21
    print A + B
end.
```

Chạy:

```sh
./bin/virc --check /private/tmp/virc_iss_0074_indented.vri
```

Observed: exit `1`, diagnostic `E3003`,
`Assignment to immutable variable (declared with 'let')` tại dòng `B = 21`.

Source probes:

```sh
rg -n 'tok.col <= kw_col|expected declaration indented' \
  compiler/src/frontend/parser/stmt_control.vri

rg -n 'separator :=|Nhóm `var` dùng separator|### 5.4 Gán lại' \
  papers/VIR/specs/VIR-SPC-0018_language_specification_vietnamese.md
```

## 6. Evidence

- CONFIRMED: `VIR-SPC-0018` lines 113–121 defines newline and `;` as the
  separators and describes keyword/end/context boundaries without an
  indentation condition.
- CONFIRMED: `VIR-SPC-0018` lines 1043–1060 states that grouped `var` members
  use newline or `;` and demonstrates both multiline and same-line forms.
- CONFIRMED: `parse_var_decl()` lines 265–269 rejects a newline-form first
  member when it is not indented beyond `kw_col`.
- CONFIRMED: `parse_var_decl()` lines 332–340 ends a declaration group based on
  `tok.col <= kw_col` before testing whether the token can start a declaration.
- OBSERVED: the unindented `const` reproduction compiled, ran and printed
  `31`; indenting only the second declaration changed the result to semantic
  error `E3003`.
- OBSERVED: current positive grouped-declaration fixtures use deeper indentation
  for newline members, so they do not guard the no-indentation form.
- CONFIRMED: `VIR-SPC-0018` lines 1063–1069 also presents a same-column
  `identifier = expression` as reassignment, leaving the exact group boundary
  ambiguous if indentation is removed without a replacement rule.
- CONFIRMED: `compiler/src/semantic/names/walk.vri` already performs lexical
  lookup for ordinary `Assign` and registers an unresolved name as a mutable
  implicit local, but it has no inherited declaration-group kind.
- CONFIRMED: module-level pass 2 pre-registers declarations, so a naïve global
  symbol-table existence check would not prove source-position visibility.
- CONFIRMED: parameter groups `in`/`ref`/`out` do not reuse the declaration
  parser's `kw_col`/`tok.col` boundary rule. `parse_func_def_mode()` consumes
  the group keyword, skips any following newlines, and classifies members from
  tokens; the lexer emits newline separators but no indent/dedent token.
- CONFIRMED: current strict-v2 coverage exercises both keyword/member layouts:
  `param_groups_in_ref_out_e2e.vri` puts the first member after a newline and
  `param_group_semicolon_e2e.vri` puts it on the keyword line. Both passed in
  `./run_tests.sh 14` on 2026-10-14.
- OBSERVED: the full group-14 run completed 43/46. The three failures were
  `param_ref_field_index_e2e.vri`, `param_out_then_ref_e2e.vri`, and
  `param_out_forwarding_e2e.vri`; none failed while parsing a parameter-group
  keyword/member line break, so they do not establish this indentation defect.
- HYPOTHESIS: parser-level ambiguity can be represented as a neutral binding
  candidate and resolved during source-order name resolution before type
  checking and lowering.
- NOT_VERIFIED: whether LSP parsing, formatter behavior or syntax highlighting
  independently encode the same indentation assumption.

## 7. Scope

### Affected

- parsing and AST construction for grouped `var`, `let` and `const`;
- declaration-group boundary and reassignment disambiguation;
- unresolved binding-candidate representation and semantic AST normalization;
- source-order lexical visibility despite module symbol pre-registration;
- module, function and nested-block declaration scopes;
- mutability/constness propagated from grouped declarations;
- parser and semantic diagnostics tied to the resulting AST;
- self-hosted generated compiler synchronization;
- positive, negative and structural parser conformance tests.

### Not affected / separately tracked

- parameter groups `in`/`ref`/`out`: audited on 2026-10-14 and confirmed not to
  reuse this issue's column-based declaration-group boundary rule; their
  keyword may share a line with the first member or precede it by one or more
  newlines, and indentation is not tokenized;
- comma rejection and same-line `;` separator behavior already covered by
  strict-v2 tests;
- the three non-layout failures observed in the group-14 suite; baseline
  comparison assigns them as blocking regressions of the reopened backend/MC
  convergence work under `VIRC-ISS-0073`, not evidence for this issue's cause;
- type inference, ownership and lowering behavior after a correct AST exists;
- normative semantics are owned by linked `VIR-ISS-0020`; a compiler PLAN must
  consume the approved language contract rather than inventing a local rule;
- no normative SPEC edit is made by opening this issue.

## 8. Impact

Whitespace that is non-semantic according to the active SPEC currently changes
declaration membership, mutability and diagnostics. Users must discover an
undocumented indentation convention to obtain the intended AST, and formatters
or mechanical reindentation can silently change program meaning.

Severity `S2` reflects scoped incorrect language behavior with workarounds
(indent continuation members or use same-line `;`). Priority `P1` reflects that
the ambiguity is in core declaration syntax and should be resolved before more
parser, formatter or LSP behavior is built on the current assumption.

## 9. Preliminary Analysis

- CONFIRMED: the current behavior is intentional code in the parser, not an
  accidental lexer column calculation.
- CONFIRMED: the indentation condition is not part of the active separator
  contract cited by the parser comments themselves.
- CONFIRMED: deleting only the `tok.col <= kw_col` checks is insufficient,
  because §5.4 reassignment and an unprefixed declaration member have the same
  immediate token shape.
- CONFIRMED: the ACTIVE v3.7.0 contract closed through `VIR-ISS-0020` selects source-order
  symbol resolution, inherited declaration kind for unresolved candidates,
  terminal assignment errors, and explicit-keyword shadowing.
- CONFIRMED: parser produces `AstType.VarDeclGroup` terminated strictly on linguistic
  boundaries; Pass 2 and Pass 3 normalize bare continuation candidates to `AstType.Assign`
  using translation-unit source-order line and column comparison (`sym_line > child.line`
  or `sym_line == child.line and sym_col > child_col`), while Pass 7 (`cfa/out_params.vri`)
  walks `AstType.VarDeclGroup` children for `out` parameter definite-assignment checks.

## 10. Acceptance Criteria

- [x] `VIR-ISS-0020` is resolved through an approved language PLAN and active
  English/Vietnamese SPEC revisions before compiler closure.
- [x] A linked compiler PLAN consumes the normative source-order,
  symbol-directed boundary/disambiguation rule without inventing a divergent
  implementation-only contract.
- [x] The canonical SPEC explicitly distinguishes newline-separated declaration
  candidates from reassignment without relying on undocumented indentation.
- [x] `var a = 10` followed by same-column `b = 20` is parsed as one declaration
  group, matching the separator contract asserted by this issue.
- [x] Keyword-on-own-line declarations are accepted without requiring members
  to be indented relative to the keyword.
- [x] Reindenting otherwise identical declaration source does not change AST,
  symbol kind, mutability, runtime result or diagnostic outcome.
- [x] Equivalent coverage exists for `var`, `let` and `const` at module,
  function and nested-block scope.
- [x] The §5.4 reassignment form remains valid and has a structural regression
  test proving it is not absorbed into the preceding declaration group.
- [x] Unknown candidates inherit `var`/`let`/`const`; accessible symbols select
  assignment; invalid assignment fails without declaration fallback.
- [x] Outer-scope bindings receive bare assignment, while an explicit keyword
  provides the intentional shadowing form.
- [x] Module-scope tests prove later pre-registered declarations do not alter
  classification at an earlier source position contrary to the approved rule.
- [x] Same-line grouped declarations continue to require `;`; newline and
  redundant trailing `;` behavior remain conformant with §1.0.
- [x] Negative tests cover malformed/ambiguous declaration boundaries with
  stable diagnostics and no silent semantic reinterpretation.
- [x] Parser source and generated self-hosted compiler are synchronized; focused
  strict-v2 tests, native verification gates and the minimum regression suite
  pass before resolution.
- [x] An accepted REPORT maps concrete evidence to every acceptance criterion
  before the issue enters CLOSED.

## 11. Related Papers

### Specifications

- `VIR-SPC-0018` — active Vietnamese language specification, especially §1.0,
  §5.3 and §5.4.

### Issues

- `VIR-ISS-0020` — normative source-order, symbol-directed resolution of
  declaration candidates versus assignment and explicit shadowing; CLOSED via
  ACTIVE `VIR-SPC-0017`/`0018` v3.7.0 and accepted `VIR-RPT-0005`.

### Plans

- `VIRC-PLN-0062` — implement symbol-directed declaration group resolution and indentation independence.

### Reports

- `VIRC-RPT-0080` — declaration groups indentation independence and symbol-directed resolution verification report.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-19 | REOPENED and TRIAGED after a reduced parameter-block function rejects a newline-headed body let with E1001 while its inline-head control passes; baseline and x86 candidate agree. Preserve historical results, reopen affected acceptance criteria, and reuse this ISSUE without new spec or ID. Evidence under scratch/vir-0073-cast.6nZ9OB. |
| 2026-10-14 | Opened from parser/SPEC conformance audit; reproduced indentation-dependent `const` semantics on self-hosted virc 2026.2.9. |
| 2026-10-14 | Linked VIR-ISS-0020 |
| 2026-10-14 | Recorded the proposed symbol-directed contract, terminal no-fallback assignment behavior, explicit-keyword shadowing, and module source-order implementation constraint. |
| 2026-10-14 | Normative dependency satisfied: VIR-ISS-0020 CLOSED with ACTIVE bilingual v3.7.0 specs and accepted VIR-RPT-0005; compiler implementation remains OPEN. |
| 2026-10-14 | Audited `in`/`ref`/`out`: parser and lexer do not use indentation for parameter-group membership; same-line and next-line fixtures passed, while three unrelated group-14 failures remain outside this issue. |
| 2026-10-14 | Baseline comparison assigned the three non-layout group-14 failures to reopened VIRC-ISS-0073 as convergence regressions; VIRC-ISS-0074 remains limited to declaration-group indentation and symbol-directed classification. |
| 2026-10-17 | Verified implementation under VIRC-PLN-0062, confirmed Stage 2 == Stage 3 fixed point, verified Group 5 49/49 PASS, published VIRC-RPT-0080, and CLOSED issue. |
| 2026-10-18 | Completed full source-order candidate disambiguation (§5.1.1 Rule 8) across all declaration kinds (multiline and same-line), top-level `VarDeclGroup` continuation disambiguation, terminal `[E3003]` enforcement on immutable/non-variable outer bindings, `SymbolKind.Module` suffix-lookup exclusion, and `VarDeclGroup` traversal in `cfa/out_params.vri` (restoring Group 14 to 46/46 PASS). Verified Group 5 51/51 PASS, `./run_tests.sh min` 877 PASS / 37 pre-existing failures, and Stage 2 == Stage 3 fixed-point parity (4,624,360 bytes machine code). |
| 2026-10-18 | Linked VIRC-ISS-0082 |
| 2026-10-26 | Fixed parameter-block newline continuation defect in `func_def.vri` and `type_expr.vri` where a keyword on its own line (`let\n`, `var\n`, `const\n`, `loop\n`, `out\n`) following parameter blocks (`in`/`ref`/`out`) was misidentified as an untyped parameter member due to unhandled newline continuation in `is_name_token`. Guarded parameter group continuation with `not is_reserved_keyword()`, filtered reserved keywords in `tok_cur`, `is_end_of_group`, `is_orphan_param`, and `is_param_group_out`. Added `tests/strict_v2/decl_group_param_block_e2e.vri`. Verified Stage 2 == Stage 3 100% byte-for-byte binary convergence (5,557,204 bytes machine code), passed Group 5 (51/51 PASS), Group 14 (46/46 PASS), Group 6 (36/36 PASS), and minimal regression suite (946/946 PASS, 100% green). Accepted VIRC-RPT-0080 and CLOSED. |
