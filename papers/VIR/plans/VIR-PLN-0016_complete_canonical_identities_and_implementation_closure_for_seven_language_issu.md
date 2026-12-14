---
id: "VIR-PLN-0016"
type: "PLAN"
domain: "VIR"
title: "Finalize seven language contracts and hand off compiler implementation obligations"
status: "COMPLETED"
created: "2026-11-20"
updated: "2026-12-03"
owners: []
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
    - "VIRC-ISS-0118"
    - "VIRC-ISS-0121"
    - "VIRC-ISS-0133"
    - "VLSP-ISS-0003"
  plans:
    - "VIRC-PLN-0113"
  reports:
    - "VIR-RPT-0016"
    - "VIR-RPT-0017"
    - "VIRC-RPT-0118"
    - "VLSP-RPT-0003"
supersedes: null
superseded_by: null
tags: []
---

# VIR-PLN-0016 — Finalize seven language contracts and hand off compiler implementation obligations

## 1. Objective

Theo chỉ dẫn người dùng ngày 2026-12-03, hoàn tất nghiệm thu hợp đồng ngôn ngữ
của bảy VIR-ISS, giữ quyết định normative hiện hành và bàn giao mọi nghĩa vụ
compiler/runtime/tooling implementation sang VIRC. Không code trong công việc
hiện tại; quyết định architecture cần ý kiến người dùng.

Original objective (2026-11-20), giữ để truy vết scope correction:
"Complete the remaining implementation and verification obligations of seven
open language issues without treating historical narrow tests as broad closure."
Scope cũ trộn language contracts với implementation; VIR-RPT-0017 ghi rõ
correction và handoff thay vì tuyên bố implementation hoàn tất.

## 2. Source Issues
VIR-ISS-0002, VIR-ISS-0001, VIR-ISS-0003, VIR-ISS-0012, VIR-ISS-0015,
VIR-ISS-0016 and VIR-ISS-0022.

## 3. Scope

### In Scope

Rà soát active normative references; phân biệt contract acceptance với compiler
qualification; giữ historical criteria, map owner và lập VIRC PLAN tiếp nhận;
language-contract REPORT và VPS validation.

### Out of Scope

Không sửa code/tests, không implement compiler/runtime, không tự thay language
SPEC hoặc chốt architecture. Compiler implementation closure không thuộc PLAN
VIR sau scope correction này; VIRC-ISS-0133/VIRC-PLN-0113 tiếp nhận, phối hợp
existing VIRC-ISS-0121/0105/0106.

## 4. Current Architecture

Các §4–12 dưới đây giữ nguyên investigation/intended implementation outline
tại thời điểm 2026-11-20 để truy vết. Sau scope correction 2026-12-03,
các phase/compiler architecture này được chuyển sang VIRC-PLN-0113 và không
phải authorization code hoặc điều kiện đóng language contracts. Architecture
chưa được người dùng duyệt vẫn pending tại VIRC, không ngầm chọn ở đây.

The canonical source tree is compiler/src under compiler/module.list. Type
checking still uses coarse TypeKind and name-keyed scoped vectors; generic
helpers scan angle and parenthesis encodings. Defaults lower their original AST
in caller-local maps. Baseline defaultScope prints 99 instead of 7. Selector
folding rejects some collisions but exact-first matching and incomplete callee
resolution remain. Loop mark/reset instrumentation suppresses reset whenever
an outer escape is detected. Current compiler is 2026.2.38.

## 5. Proposed Architecture
Make declaration/binding and structural type metadata authoritative through
semantic analysis and lowering. Apply defaults in their declaration environment,
selectors after callee/signature resolution, and lifetime preservation to live
owned graphs while reclaiming unrelated temporaries. Standardize canonical
representations and typed metadata checks rather than infer identities by name.

## 6. Design Decisions
Preserve locked language decisions in the current active SPECs. Ask for explicit
SPEC authority and any remaining language policy before changing boundaries.
Use growing/indexed metadata and measured/mutated IR controls; stdout alone is
not a memory or architectural oracle. Do not alter expected results to match a
compiler defect. Compiler-changing issues each consume exactly one version bump
when completed, from the remotely verified official baseline.

## 7. Implementation Plan
1. Establish current reproducers and exact remaining acceptance gaps.
2. Introduce canonical semantic identities and poison-aware checks, then remove
   legacy generic parsing and add scaling/typed metadata mutation tests.
3. Implement declaration-scope defaults and fully resolved contextual selectors,
   with ordinary/method/UFCS/import/generic/indirect and negative coverage.
4. Implement canonical retry/rethrow with explicit compatibility diagnostics and
   tooling migration; preserve compensation/ensure semantics.
5. Correct selective loop reclamation, helper effects and early-exit cleanup;
   verify nested graphs, retention, IR and measured live memory independently.
6. With user authority, finish the language/library boundary SPEC matrix and
   trace any implementation work separately.
7. Register and execute native gates, sync/rebuild, prove self-host convergence,
   record independent version bumps and accepted per-issue evidence.

## 8. Compatibility
Named defaults retain one full ABI; indirect calls retain full arity. Selector
qualification stays case-sensitive and normal bindings win. Preserve native
flux/tensor/ownership guarantees and the explicit executor choice. Migration
must follow the locked compatibility window, without silent removals.

## 9. Migration
Use approved source rewrites and diagnostics for legacy forms. Keep original
failure evidence and unrelated user work. No forced rewrite of external projects.

## 10. Validation Plan
Registered native manifests and owning groups at O0-O3; semantic negatives with
no artifacts; cross-target structural/capability checks; canonical identity,
scaling and metadata mutation oracles; measured memory; generated-source sync;
compiler version policy; repeated self-host builds and final compiler tests.

## 11. Risks
Several source issues are broad architectural obligations. Keep each remaining
criterion visible and do not close an issue based solely on a narrow patch or
specification revision. Existing test/compiler failures must remain attributed.

## 12. Rollback Strategy
Retain baseline binary and scoped source evidence. Roll back only this work's
hunks through canonical files and the verified generation workflow; never reset
the dirty workspace or replace unrelated compiler changes wholesale.

## 13. Exit Criteria

- [x] Mỗi VIR source issue có current contract-only acceptance, active normative
  references hoặc explicit transfer của compiler-only architecture.
- [x] Historical implementation obligations giữ nguyên, có open VIRC owner
  VIRC-ISS-0133 / existing VIRC-ISS-0121/0105/0106 và DRAFT VIRC-PLN-0113.
- [x] VIR-RPT-0017 ACCEPTED nghiệm thu đúng contract/handoff scope; các source
  VIR issues đóng theo scope đó, không đóng VIRC implementation records.
- [x] Existing document consistency gate, registry check và VPS validation sạch.

Original exit intent yêu cầu implementation regressions, version/sync/self-host
và target evidence; các gate đó vẫn bắt buộc tại VIRC owners, không được xem là
đã pass bởi completion của PLAN VIR này.

## 14. Related Papers
All seven source issues; VIR-PLN-0015/VIR-RPT-0015 record earlier specification
corrections and do not establish implementation completeness.

## 15. Revision History
| Date | Change |
|---|---|
| 2026-11-20 | Recorded current source audit, default-scope reproduction and phased implementation/verification plan; SPEC authority for boundary work requested separately. |
| 2026-11-20 | Linked VLSP-ISS-0003 |
| 2026-11-21 | Linked VIR-RPT-0016 |
| 2026-11-21 | Linked VIRC-ISS-0118 |
| 2026-11-21 | Linked VIRC-RPT-0118 |
| 2026-11-28 | Linked VLSP-RPT-0003 |
| 2026-12-03 | Linked VIRC-ISS-0121 |
| 2026-12-03 | Linked VIR-RPT-0017 |
| 2026-12-03 | Linked VIRC-ISS-0133 |
| 2026-12-03 | Linked VIRC-PLN-0113 |
| 2026-12-03 | User-directed scope correction: contract-only acceptance and explicit implementation handoff to VIRC-ISS-0133 / VIRC-PLN-0113; preserve original objective and implementation outline; no code or architecture selection. |
| 2026-12-03 | COMPLETED contract-only scope per explicit user correction: seven VIR records closed with accepted VIR-RPT-0017; implementation handed off to open VIRC owners/DRAFT VIRC-PLN-0113; document/VPS gates passed, no code or compiler completion claimed. |
