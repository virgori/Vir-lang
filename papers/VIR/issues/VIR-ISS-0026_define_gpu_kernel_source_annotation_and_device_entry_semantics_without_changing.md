---
id: "VIR-ISS-0026"
type: "ISSUE"
domain: "VIR"
title: "Define GPU kernel source annotation and device entry semantics without changing host language guarantees"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-03"
updated: "2026-12-22"
owners:
  - "language"
components:
  - "gpu-kernel-annotation"
  - "device-source-contract"
related:
  issues:
    - "VIRC-ISS-0106"
    - "VIRC-ISS-0134"
  plans:
    - "VIRC-PLN-0173"
  reports:
    - "VIRC-RPT-0204"
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "language-contract"
  - "paper-only"
---

# VIR-ISS-0026 — Define GPU kernel source annotation and device entry semantics without changing host language guarantees

## 1. Summary

Người dùng chọn annotation nguồn riêng cho GPU kernel, compute trước, graphics
và SPIR/OpenCL theo phase; exact syntax và ABI phải được thiết kế, duyệt sau.
ACTIVE language SPEC chưa xác định annotation cùng device entry/helper/effect/
address-space contract đó. Mở ISSUE để chốt hợp đồng ngôn ngữ, không triển khai.

VIRC-SPC-0009 v0.1.0 DRAFT ghi compiler feasibility; VIRC-ISS-0134 sở hữu backend
implementation. VIRC-ISS-0106 giữ primitive workgroup/barrier/atomic/subgroup
qualification. Không biến ISSUE VIR này thành checklist compiler emitter.

## 2. Context

VIR-SPC-0017/0018 v3.10.0 §1.2 giữ canonical AST → HIR → MIR → LIR, native types
và language/compiler/library ownership. §24 mô tả flux, swizzle, deck và lock/!!;
không phải kernel entry annotation hoặc portable device execution specification.
VIR-SPC-0005 v1.2.0 giữ memory/borrow/cleanup, SPC-0007 v1.2.0 giữ library policy.

Source GPU runtime nhận MSL text hoặc specialized SPIR-V payload; điều này
không làm một ordinary Vir func tự động thành kernel hay generic shader ABI.
Không sửa historical contract closure của VIR-ISS-0012/0022 vì scope mở rộng này.

## 3. Expected Behavior

Có focused language contract được duyệt cho annotation chọn kernel, declaration
eligibility/identity, device entry và reachable helper semantics, parameters/
results/resources, invocation builtins, type/shape specialization, effects và
unsupported behavior. Kernel body giữ ordinary Vir syntax/typing/ownership khi
được profile hỗ trợ; annotation không cho đổi nghĩa existing forms ngầm.

Không tự cấp spelling như @kernel thành cú pháp canonical. Host @entry/main
không bị dùng lại làm kernel entry. Device capabilities của MSL, SPIR-V/Vulkan
và SPIR/OpenCL có profile riêng, không tuyên bố một annotation hỗ trợ mọi runtime.

## 4. Actual Behavior

- CONFIRMED: user đã chọn source annotation, không chọn manifest-only entry
  selection; exact grammar và ABI explicit deferred.
- OBSERVED: audit ACTIVE language §1.2/§24 và compiler target/entry paths chưa
  tìm contract cho annotation/device ABI đang yêu cầu.
- CONFIRMED: language §24.4 quy định lock/!! mặc định sequential consistency.
  GPU scoped atomics không tự inherit toàn bộ guarantees từ CPU examples.
- OBSERVED: existing deck/shared buffer và GPU runtime không tự định nghĩa
  workgroup-local lifetime, kernel borrow crossing host/device completion hoặc
  source error/cleanup behavior.
- NOT_VERIFIED: annotated Vir source được compiler chấp nhận hoặc chạy trên GPU;
  không có source annotation được viết/thử như cú pháp đã hợp lệ trong lượt này.

## 5. Reproduction

Contract/source inspection ngày 2026-12-03, dirty HEAD
1e3ffa9253050f5cee993573e78e7bd774c392d2:

    rg -n 'Approved ownership boundary|## 24|### 24.4|Memory ordering' papers/VIR/specs/VIR-SPC-0017_language_specification_english.md
    rg -n 'MSL|SPIR|Vulkan|Metal|shader|Shader' compiler/src
    sed -n '171,207p' stdlib/vir/gpu/metal.vri
    sed -n '1,10p' stdlib/vir/gpu/vulkan_q8_spv.vri

Repro là absence/contract audit, không invented-syntax compile test.

## 6. Evidence

CONFIRMED_USER: source kernel annotation; compute-first; compiler GPU LIR với
hai emitter riêng; SPIR/OpenCL phase riêng. Các lựa chọn này không cần hỏi lại.
Authoritative language/memory/ownership references tại §2–§4.
VIRC-SPC-0009 §§2.1–2.8 ghi external MSL/SPIR-V/SPIR constraints và qualified
feasibility inference. Đánh giá khả thi không là runtime support claim.

## 7. Scope

### Affected

Language annotation semantics/placement, selected function identity, device
entry/helper reachability, type/effect/ownership boundaries, invocation inputs
và resource/result contract; compatibility và normative source-feature profiles.

### Not affected / Unknown

Không chọn exact annotation spelling, mới keyword hoặc public library API.
Không implement parser/lowering/emitter/resource runtime, đổi compiler version,
hoặc sửa ACTIVE SPEC ngay khi mở ISSUE. Actual emitter algorithm/CLI/
reflection serialization và execution qualification thuộc VIRC.

## 8. Impact

Thiếu contract khiến backend có thể tự diễn giải annotation, thu precision,
đổi atomic semantics hoặc làm borrow/cleanup sai theo target. S2/P2 cho contract
gap có manual shader workaround; không phải language implementation đã tái hiện lỗi.

## 9. Preliminary Analysis

CONFIRMED: token translation không đủ; cần xác định device-eligible semantic
subset và reachable effects. Không cần thiết kế lại toàn syntax Vir để có
device codegen; annotation chỉ chọn entry và profile phải bảo toàn ngữ nghĩa.

PENDING_USER khi có concrete design: grammar/placement, host/device dual-use
callability và function values, kernel parameter/result/borrow/resource mapping,
invocation builtins, type/capability/numeric policies, errors/cleanup và
device-scoped synchronization surface. Không tự suy các lựa chọn đó từ việc
user chọn source annotation.

Nếu target không bảo toàn guarantee hiện hành, source phải bị reject hoặc có
extension/emulation được duyệt; không sửa host semantics để dễ emit shader.
Không chọn CPU fallback ngầm hoặc coercion mọi raw ptr thành device pointer.

## 10. Acceptance Criteria

- [ ] Approved focused language revision định nghĩa annotation grammar/
  placement/eligible declarations, identity/visibility/generic specialization,
  source compatibility và diagnostics; không tái dùng host @entry ngầm.
- [ ] Chốt device-entry/helper/host-call/dual-use/function-value rules và
  parameter/result/resource mapping; giữ ordinary in/ref/out semantics trong
  supported profile, không tự broadcast return value hoặc leak CPU call ABI.
- [ ] Chốt source-feature/effect/capability profiles cho compute trước,
  graphics và SPIR/OpenCL phase riêng; unsupported transitive calls/effects
  bị reject, không silently accept host heap/FFI/task/OS behavior trong kernel.
- [ ] Numeric width/precision, vector/aggregate/bool layout và address-space
  conversions giữ native type guarantee; không đổi float=f64 sang f32 hoặc
  vector components sang subgroup lanes vì tiện backend.
- [ ] Host/device resource ownership, borrow/alias rules và lifetime tới
  completion/failure/cancel được chốt; shared memory không ngầm là workgroup
  storage hoặc zero-copy visibility guarantee.
- [ ] Error/bounds/cleanup contract và device-scoped barrier/atomic/subgroup
  relationship rõ; không weaken default lock/!! semantics hoặc dùng host wait
  thay kernel barrier. Đồng bộ với owner VIRC-ISS-0106 mà không duplicate ticket.
- [ ] Giữ actual normalized HIR trong AST → HIR → MIR → LIR và library/compiler
  boundary; compiler architecture/specs truy vết sang language contract duyệt.
- [ ] Version/history và bilingual/source consistency review có evidence;
  acceptance/negative contract checks và accepted REPORT trước language closure.
  Compiler/runtime qualification giữ tại VIRC, không là implementation trong VIR ISSUE.

## 11. Related Papers

### Issues

VIRC-ISS-0134: device compiler pipeline; VIRC-ISS-0106: primitive contracts;
VIR-ISS-0012/0022 chỉ là historical boundary/lifetime context.

### Plans

Chưa tạo PLAN cho grammar/ABI vì user để concrete design duyệt sau.

### Reports

Chưa có REPORT nghiệm thu source annotation mới. VIRC-SPC-0009 vẫn DRAFT và
không là accepted language revision.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | OPEN: user selected a distinct source kernel annotation with grammar/ABI deferred; captured source/ownership/numerics/device-contract obligations separately from VIRC compiler implementation, no code or ACTIVE-spec changes. |
| 2026-12-03 | Linked VIRC-ISS-0134 |
| 2026-12-03 | Linked VIRC-ISS-0106 |
