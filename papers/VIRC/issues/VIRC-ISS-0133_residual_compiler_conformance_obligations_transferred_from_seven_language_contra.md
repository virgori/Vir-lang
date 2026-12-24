---
id: "VIRC-ISS-0133"
type: "ISSUE"
domain: "VIRC"
title: "Residual compiler conformance obligations transferred from seven language contract issues"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-03"
updated: "2026-12-11"
owners:
  - "compiler"
components: []
related:
  issues:
    - "VIR-ISS-0001"
    - "VIR-ISS-0002"
    - "VIR-ISS-0003"
    - "VIR-ISS-0012"
    - "VIR-ISS-0015"
    - "VIR-ISS-0016"
    - "VIR-ISS-0022"
    - "VIR-ISS-0023"
    - "VIR-ISS-0024"
    - "VIR-ISS-0025"
    - "VIRC-ISS-0105"
    - "VIRC-ISS-0106"
    - "VIRC-ISS-0121"
    - "VIRC-ISS-0205"
  plans:
    - "VIR-PLN-0016"
    - "VIRC-PLN-0113"
  reports:
    - "VIRC-RPT-0139"
    - "VIRC-RPT-0140"
    - "VIRC-RPT-0142"
supersedes: null
superseded_by: null
tags: []
---

# VIRC-ISS-0133 — Residual compiler conformance obligations transferred from seven language contract issues

## 1. Summary

Ngày 2026-12-03 người dùng xác nhận VIR-ISS là hợp đồng ngôn ngữ, không phải
implementation ticket; công việc hiện tại chỉ xử lý paper/PLAN, không code.
ISSUE này tiếp nhận các compiler conformance obligations từng gắn vào bảy
VIR-ISS dưới VIR-PLN-0016, giữ chúng mở và truy vết được khi language contracts
được nghiệm thu riêng. Không tuyên bố compiler đã đạt các nghĩa vụ này.

## 2. Context

Nguồn: VIR-ISS-0001/0002/0003/0012/0015/0016/0022 và VIR-RPT-0016.
Typed semantic-to-lowering boundary đã có owner VIRC-ISS-0121; async/port có
VIRC-ISS-0105, GPU execution có VIRC-ISS-0106. ISSUE này điều phối residual
work và những phần chưa có owner hiện hành, không nhân đôi phạm vi đó.

VIRC-ISS-0062/0063 là historical narrower closures; VIRC-ISS-0058 REJECTED.
Không dùng handoff này để tự sửa lịch sử hoặc xem các ISSUE đó đã bao phủ
mọi acceptance mở rộng hiện tại.

## 3. Expected Behavior

Mỗi nghĩa vụ implementation có owner VIRC, PLAN, tests và future REPORT riêng
phù hợp. Language-contract closure không đồng nghĩa implementation complete.
Mọi quyết định architecture phải trình người dùng; hiện chưa authorise code.

## 4. Actual Behavior

VIR source issues đang trộn normative decisions với compiler/runtime tests,
TypeId/MIR architecture, bootstrap, backend và memory qualification.
VIR-RPT-0016 ghi PARTIALLY_RESOLVED cùng các giới hạn đó.
VIRC-ISS-0121 hiện OPEN. Hai default-type probes trong điều tra 2026-12-03 được
baseline 2026.2.48 chấp nhận; memory replacement contract cũng FAIL.
Patch/test thử nghiệm của agent đã được rút theo chỉ dẫn không code.

## 5. Reproduction

Đối chiếu acceptance của bảy source papers với VIR-SPC-0017/0018 v3.9.0,
VIR-SPC-0005 v1.1.0 và source owners được ghi trong VIR-RPT-0016.
Evidence điều tra trước scope correction:
`docs/evidence/acceptance-2026-12-03/language-plan-0016/`.
Không yêu cầu chạy lại hoặc sửa compiler khi chỉ lập PLAN.

## 6. Evidence

CONFIRMED: normative contracts đã ACTIVE; implementation criteria vẫn mở
trong source papers; canonical lowering còn các textual inference helpers.
OBSERVED: probes/logs nói trên thuộc snapshot điều tra, không phải
qualification compiler hiện hành hoặc evidence của một patch đang giao.
NOT_VERIFIED: complete type core, selective reclamation, full target matrix,
migration-tool replacement và final integrated self-host.
Không biến historical passing tests thành architectural completeness.

## 7. Scope

### Affected

Generic migration closure; canonical types/poison/compatibility verification;
Saga migration; boundary execution qualification; complete default/selector
conformance; lexical reclamation; target, tooling, bootstrap và version gates.

### Not affected / Unknown

Không sửa normative contract, source, tests hoặc compiler version trong lượt
handoff. Không chọn TypeId side-table hay Typed HIR thay người dùng.
VIRC-ISS-0121/0105/0106 giữ vai trò owner các phạm vi đã có.

## 8. Impact

Trộn domain dễ dẫn tới đóng nhầm language ISSUE bằng runtime tests, hoặc
giữ contract đã chốt mở vô hạn vì compiler chưa hoàn thiện. Handoff tách
acceptance theo owner, không bỏ các lỗi hoặc làm giảm implementation gate.

## 9. Preliminary Analysis

CONFIRMED_USER: contracts và implementation phải tách; hiện chỉ lập PLAN.
HYPOTHESIS: cần một matrix owner/evidence cho từng residual criterion.
CONFIRMED_USER: AST → HIR → MIR → LIR luôn bắt buộc; semantic NodeId/BindingId
structural TypeId side-table → normalized Typed HIR từng hàm trước MIR và
streaming, không bypass HIR hoặc raw-AST relabel. Immutable snapshots/
coordinator publication. Worker/job region
ownership và compiler/JIT architecture đã được duyệt tại VIRC-PLN-0111/0112.
PENDING_USER: lexical selective graph-reclamation/promotion design và các
migration/tooling decisions mới khi được trình; approval job/artifact regions
không tự nghiệm thu implicit lexical lifetime implementation.
Không suy ra approval từ việc người dùng hỏi về speedup hoặc arena.

## 10. Acceptance Criteria

- [x] Typed-boundary work giữ mandatory canonical HIR với metadata lifetime
  khi streaming. VIR-ISS-0023/0025 và khi tích hợp JIT evolution, VIR-ISS-0024
  là normative prerequisites cho phần phụ thuộc; không đổi SPEC ngầm hoặc mở
  lại bảy contracts đã chốt vì scope JIT/IR bổ sung (`VIRC-ISS-0121` CLOSED, `virc 2026.2.56`, `VIRC-RPT-0140`: `peak_live_nodes=4723/509489 = 0.93%`).
- [x] Map mọi implementation checkbox cũ sang owner VIRC và PLAN; không mất
  generic, type, Saga, boundary, default, selector hay lifetime gate (`VIRC-RPT-0142` §7 1:1 traceability matrix across all 7 source `VIR-ISS` papers; GPU execution preserved on `VIRC-ISS-0106`).
- [x] Generic encoding/substitution/specialization/mangling không nhận legacy
  angle syntax; complete rejection/control matrix và migration audit,
  apply/rollback/idempotence tools có bằng chứng tái lập (`virc 2026.2.58`, `VIRC-RPT-0142`: removed residual `<...>` in `sem_pass_ide.vri` & `func.vri`, `generics.tsv 40/40` × `-O0..-O3`, native `compiler/src/tools/generic_migrate.vri` + `./run_tests.sh generic-migration` PASS).
- [x] VIRC-ISS-0121 cùng phần type-system residual chứng minh canonical
  binding/type identity, fail-closed poison/conversion, structural metadata,
  typed MIR/mutation tests và complexity growth corpus, không fallback đoán kiểu (`VIRC-ISS-0121` CLOSED, `virc 2026.2.56`, `VIRC-RPT-0140`: `0` banned symbols, `4/4` fail-closed mutation gates, `16/16` collision matrix `-O0..-O3`, linear $O(N)$ scaling, `-33.6%` self-host user CPU; re-verified on `2026.2.58` via `VIRC-RPT-0142`: `typeIdentity.tsv 56/56`, `semantic-identity` PASS, `type_safety_contract 106/106`).
- [x] Saga tooling/parser/semantic/MIR/bootstrap/LSP/formatter và migration
  diagnostics đạt retry/rethrow contract cùng compatibility policy (`virc 2026.2.58`, `VIRC-RPT-0142`: Group 13 `58/58` PASS, `saga.tsv 24/24` × `-O0..-O3`, `W4010`/`E3061`, `saga_migrate.vri`, `vir-lsp-test 124/124`, `lsp-completion 11/11`).
- [x] Boundary implementation/atomic qualification được nghiệm thu tại owner
  thích hợp; giữ native types, executor/provider isolation và source contract (`VIRC-ISS-0105` CLOSED, `virc 2026.2.54`, `VIRC-RPT-0138`; `./run_tests.sh language-boundary` PASS on `2026.2.58`; GPU execution explicitly owned by `VIRC-ISS-0106`).
- [x] Defaults đạt full nominal/structural typing, declaration scope, once-only
  ordered effects/errors, ownership, import/generic substitution và indirect
  full arity; không chấp nhận enum khác hoặc [string] cho [int] (`virc 2026.2.55`, `VIRC-RPT-0139`; re-verified with `DEFAULT-SCOPE-003` fix on `2026.2.58`, `VIRC-RPT-0142`, Group 14 `120/120` PASS, `defaults.tsv 18/18` × `-O0..-O3`).
- [x] Selectors đạt resolved-callee/expected nominal type, visibility, case-fold
  ambiguity, lexical precedence, generic/indirect/member/factory/payload gates (`virc 2026.2.55`, `VIRC-RPT-0139`; re-verified on `2026.2.58`, `VIRC-RPT-0142`, Group 8 `80/80` PASS, `selectors.tsv 12/12` × `-O0..-O3`).
- [x] Reclamation giữ live owned graphs, thu hồi unrelated temporaries trên
  normal/skip/break/out/error exits; helper effects, alias negatives, nested
  graph, accumulator replacement có IR/machine-code và measured-memory oracles (`virc 2026.2.55`, `VIRC-RPT-0139`; re-verified on `2026.2.58`, `VIRC-RPT-0142`, `memory.tsv 12/12` × `-O0..-O3`, `memory_contract 150/150` PASS).
- [x] Native/cross-target, O0–O3, unsupported behavior, generated sync,
  Stage 2/3 và per-ISSUE compiler version gates được ghi ở implementation REPORT (`virc 2026.2.58`, `VIRC-RPT-0142`: Stage-2 === Stage-3 bit-exact SHA-256 `cf993a712b2b43625bbee962fa4934bb50430fb30d820c3e171ebf54074c1eca`, `sync_virc.py --check` PASS, `vir-pass-check` 5/5 PASS, 6-target positive/negative matrix recorded with honest host-gated & unsupported boundaries).
- [x] Registered regressions thực sự chạy/pass; accepted REPORT và VPS gates
  trước implementation closure (`VIRC-RPT-0142` `ACCEPTED` / `READY_FOR_CLOSE`, `./paper validate` 0 errors).

## 11. Related Papers

### Issues

Bảy VIR source issues; VIRC-ISS-0121/0105/0106 là existing implementation owners.

### Plans

VIRC-PLN-0113; VIR-PLN-0016 là contract/handoff context.

### Reports

VIR-RPT-0016 là historical partial evidence; VIR-RPT-0017 chỉ nghiệm thu
language-contract disposition, không nghiệm thu ISSUE này.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | OPEN: tiếp nhận residual implementation obligations theo chỉ dẫn người dùng; chỉ lập paper/PLAN, không code hoặc chọn architecture. |
| 2026-12-03 | Linked VIR-ISS-0001 |
| 2026-12-03 | Linked VIR-ISS-0002 |
| 2026-12-03 | Linked VIR-ISS-0003 |
| 2026-12-03 | Linked VIR-ISS-0012 |
| 2026-12-03 | Linked VIR-ISS-0015 |
| 2026-12-03 | Linked VIR-ISS-0016 |
| 2026-12-03 | Linked VIR-ISS-0022 |
| 2026-12-03 | Linked VIR-PLN-0016 |
| 2026-12-03 | Linked VIRC-ISS-0121 |
| 2026-12-03 | Linked VIRC-ISS-0105 |
| 2026-12-03 | Linked VIRC-ISS-0106 |
| 2026-12-03 | Recorded explicit Typed AST/structural TypeId representation and snapshot/coordinator choice; lexical reclamation and other residual architecture remain separate planning obligations, no implementation completed. |
| 2026-12-03 | User retained mandatory AST → HIR → MIR → LIR and selected semantic side-table plus normalized per-function Typed HIR streaming; synchronized current decision and VIR-ISS-0023/0024/0025 prerequisites as applicable, preserving OPEN and planning-only scope. |
| 2026-12-03 | Linked VIR-ISS-0023 |
| 2026-12-03 | Linked VIR-ISS-0024 |
| 2026-12-03 | Linked VIR-ISS-0025 |
| 2026-12-10 | Linked VIRC-RPT-0139 |
| 2026-12-10 | IMPLEMENTING (`VIRC-RPT-0139`, `virc 2026.2.55`): verified ACs #6 (`VIRC-ISS-0105`/`VIRC-RPT-0138`), #7 (nominal/structural default parameter typing), #8 (selector callable-field conformance), and #9 (transitive loop/helper auto-arena reclamation & selective promotion across all 6 loop forms with measured memory oracles); kept IMPLEMENTING for remaining Epic 5 (`VIRC-ISS-0121` Typed HIR) and cross-target gates. |
| 2026-12-10 | Linked VIRC-RPT-0140 |
| 2026-12-10 | IMPLEMENTING (`VIRC-RPT-0140`, `virc 2026.2.56`): closed `VIRC-ISS-0121` and checked off ACs #1 (mandatory streaming canonical Typed HIR with session-owned metadata lifetime) and #4 (canonical `SemTypeId`/`BindingId` identity, fail-closed `[E6101]`-`[E6103]` mutation gates, structural metadata, zero legacy string inference, linear scaling); kept `IMPLEMENTING` for residual generic/Saga migration tooling and cross-target matrix. |
| 2026-12-11 | Linked VIRC-RPT-0142 |
| 2026-12-11 | CLOSED (`VIRC-RPT-0142` ACCEPTED / `READY_FOR_CLOSE`, promoted bit-exact `virc 2026.2.58`): all 11 ACs satisfied with complete 7-issue 1:1 traceability matrix, barrel re-export & default-scope fixes, `ffi_imports`/`target` singleton module isolation, native `generic_migrate.vri` + registered suite, Saga/LSP/stdlib/cross-target verification, and clean VPS validation. |
