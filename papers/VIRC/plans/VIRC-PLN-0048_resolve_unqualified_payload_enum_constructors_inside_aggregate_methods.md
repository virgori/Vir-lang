---
id: "VIRC-PLN-0048"
type: "PLAN"
domain: "VIRC"
title: "Resolve unqualified payload enum constructors inside aggregate methods"
status: "COMPLETED"
created: "2026-10-11"
updated: "2026-10-11"
owners:
  - "compiler"
components:
  - "semantic-name-resolution"
  - "enum"
  - "module-resolution"
  - "ast-to-mir"
related:
  issues:
    - "VIRC-ISS-0069"
  plans: []
  reports:
    - "VIRC-RPT-0065"
supersedes: null
superseded_by: null
tags:
  - "enum-constructor"
  - "aggregate-method"
  - "selective-import"
  - "regression"
---

# VIRC-PLN-0048 — Resolve unqualified payload enum constructors inside aggregate methods

## 1. Objective

Đảm bảo pass name-resolution đi vào body của method thuộc entity, packed
entity, register và class để payload enum constructor không định danh được
rewrite thành `AstType.EnumConstruct` trước lowering. Khóa hành vi bằng fixture
liên mô-đun bao phủ selective import, transitive include, free function, method,
dạng định danh và diagnostic nhập nhằng.

## 2. Source Issues

- VIRC-ISS-0069

Issue đã được tái hiện bằng fixture tối thiểu: `--check` thành công nhưng full
build tạo `MirOp.Call` trong method và linker báo unresolved `Failure`.

## 3. Scope

### In Scope

- Audit đường pass 3 từ aggregate declaration tới nested `FuncDef`.
- Chỉ traverse method bodies; giữ field/type declarations ngoài value-expression
  name resolution.
- Thêm fixture Module ID riêng cho selective import và transitive include.
- So sánh runtime qualified/unqualified constructors và kiểm tra MIR/LIR.
- Khóa `E3038` cho bare variant nhập nhằng trong method.
- Đồng bộ generated compiler, bump internal version đúng một lần và chạy native
  verification.

### Out of Scope

- Thay đổi cú pháp hoặc language specification.
- Sửa `E3021` của qualified constructor trực tiếp trong một số nested method;
  giới hạn này vẫn do `VIRC-ISS-0037` theo dõi.
- Thay đổi enum layout, ABI, module export policy hoặc stdlib public API.

## 4. Current Architecture

`pass3_walk()` dispatch expression và declaration walkers, nhưng sau đó trả về
ngay cho toàn bộ `EntityDef`, `PackedDef`, `RegisterDef` và `ClassDef`. Do đó
`FuncDef` lồng bên trong aggregate không được `pass3_walk_decl()` mở function
scope và không được `pass3_walk_expr()` rewrite variant calls. Free functions
đi qua cùng rewrite và hạ đúng; method giữ `AstType.Call`, tạo `MirOp.Call` rồi
thất bại ở linker.

## 5. Proposed Architecture

Aggregate branch của pass 3 duyệt trực tiếp các member và chỉ gọi lại
`pass3_walk()` cho child `AstType.FuncDef`. Từ đó method dùng đúng pipeline đã
ổn định cho free function: function scope, recursive statement walk, variant
lookup, ambiguity diagnostic và atomic enum rewrite. Các field/member metadata
không bị đưa vào expression walker.

## 6. Design Decisions

### Decision 1 — Traverse methods at the aggregate boundary

**Decision:** Duyệt child `FuncDef` của cả bốn aggregate kinds ngay trước nhánh
skip declarations hiện có.

**Rationale:** Đây là điểm duy nhất làm method khác free function trong pass 3
và trực tiếp giải thích AST/MIR trước sửa.

**Alternatives considered:** Rewrite constructor muộn trong AST-to-MIR bị loại
vì bỏ qua symbol visibility/ambiguity semantics; thêm helper function bị loại vì
chỉ là workaround nguồn.

**Trade-offs:** Pass 3 nay kiểm tra method bodies sớm hơn, nên các lỗi tên hợp lệ
phải xuất hiện ở semantic thay vì backend. Traversal giới hạn ở `FuncDef` để
không thay đổi field handling.

### Decision 2 — One module fixture owns the full matrix

**Decision:** Dùng registry cục bộ với provider, bridge và consumer; thêm một
fixture âm riêng cho ambiguity trong method.

**Rationale:** Cấu trúc này tái hiện đủ selective import + transitive include và
tách control semantic âm khỏi runtime dương.

**Alternatives considered:** Dựa lại vào `time.vri` bị loại vì source hiện có
workaround và kéo theo stdlib graph lớn.

**Trade-offs:** Fixture thêm một registry nhỏ nhưng cô lập, deterministic và có
thể chạy trực tiếp lẫn qua Group 3.

## 7. Implementation Plan

### Phase 1 — Reproduction and IR evidence

- files/modules: `tests/modules/enum_constructor_import/`.
- changes: provider/bridge/consumer và ambiguity fixture.
- dependencies: project `module.list`, native `virc`.
- expected result: before-fix check succeeds, full build fails with unresolved
  `Failure`, and MIR/LIR method body contains `Call`.

### Phase 2 — Semantic traversal repair

- files/modules: `compiler/src/semantic/names/walk.vri`.
- changes: recurse into aggregate member `FuncDef` nodes only.
- dependencies: existing `pass3_walk_decl`, `pass3_walk_expr` and variant
  rewrite.
- expected result: method constructor becomes `EnumConstruct`; ambiguity emits
  `E3038` before lowering.

### Phase 3 — Regression and lifecycle closure

- files/modules: `run_tests.sh`, generated compiler, version metadata and VPS
  papers.
- changes: register Group 3 fixtures, sync, bump, rebuild, test and report.
- dependencies: native runner, canonical sync/version tooling.
- expected result: check/build agreement, runtime/IR equivalence, passing focused
  and minimum suites, accepted report and closed issue.

## 8. Compatibility

- Source compatible: valid unique bare variants begin working inside methods.
- Invalid ambiguous variants now fail at semantic with the existing `E3038`.
- No parser, ABI, enum layout, serialized format, LSP protocol, public API or
  stdlib behavior change.

## 9. Migration

No migration required. Existing qualified constructors and free-function
workarounds remain valid.

## 10. Validation Plan

- Direct `--check` and full native build of the registered module fixture.
- Runtime oracle `11, 11, 22, 22` for qualified/unqualified equivalence.
- MIR/LIR inspection proving no `Call` in `ResultFactory.make_failure`.
- Negative method ambiguity fixture requiring `E3038`.
- Existing enum tests (Group 8), module tests (Group 3), compiler project
  ingestion/pass checks and `./run_tests.sh min`.
- Generated source sync, version policy and native rebuild/version checks.
- `./paper validate` and registry check after lifecycle closure.

## 11. Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Traversing methods surfaces latent unresolved names | Low | Medium | Run Group 3, Group 8 and minimum suite; keep traversal on `FuncDef` only |
| Method scope differs from free-function scope | Low | High | Reuse `pass3_walk_decl()` and existing nested Block scoping |
| Generated source diverges | Low | High | Run canonical sync and generated-source verification |
| Fixture accidentally depends on stdlib `Result` | Low | Medium | Use an isolated provider enum and local module registry |

## 12. Rollback Strategy

Revert the aggregate-method traversal, the two registered fixtures, generated
bundle and associated version/papers together, then reopen `VIRC-ISS-0069`.
No data migration or persisted-format rollback is required.

## 13. Exit Criteria

- [x] aggregate method bodies participate in pass-3 name resolution;
- [x] positive fixture passes check, full build, link and runtime;
- [x] MIR/LIR contain enum construction and no direct `Success`/`Failure` call;
- [x] ambiguity fixture emits `E3038` at semantic;
- [x] Group 3, Group 8 and minimum native suites pass;
- [x] generated source/version/report gates pass and issue is closed.

## 14. Related Papers

- `VIRC-ISS-0069` — source defect and acceptance criteria.
- `VIRC-ISS-0037` — related qualified-constructor `E3021`, not expanded here.

## 15. Revision History

| Date | Change |
|---|---|
| 2026-10-11 | Plan created and activated after minimal reproduction and IR isolation |
| 2026-10-11 | Linked VIRC-RPT-0065 |
| 2026-10-11 | Completed after VIRC-RPT-0065 was accepted and VIRC-ISS-0069 closure gates passed |
