---
id: "VIRC-ISS-0134"
type: "ISSUE"
domain: "VIRC"
title: "Compiler lacks a verified Vir device pipeline for MSL SPIR-V and phased SPIR OpenCL"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-12-03"
updated: "2026-12-22"
owners:
  - "compiler"
  - "gpu-runtime"
components:
  - "device-codegen"
  - "gpu-lir"
  - "kernel-abi"
related:
  issues:
    - "VIR-ISS-0026"
    - "VIRC-ISS-0106"
    - "VIRC-ISS-0121"
  plans:
    - "VIRC-PLN-0173"
  reports:
    - "VIRC-RPT-0204"
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "msl"
  - "spirv"
  - "opencl"
  - "paper-only"
---

# VIRC-ISS-0134 — Compiler lacks a verified Vir device pipeline for MSL SPIR-V and phased SPIR OpenCL

## 1. Summary

virc chưa có verified end-to-end pipeline từ user Vir source qua canonical IR
tới MSL/Metal hoặc SPIR-V/Vulkan. Runtime compile MSL strings và nạp specialized
SPIR-V payload không đáp ứng yêu cầu đó.

User đã chọn compute-first, GPU form of LIR → hai emitters MSL/SPIR-V riêng,
source kernel annotation (exact grammar/ABI duyệt sau), và SPIR/OpenCL ở phase
riêng. VIRC-SPC-0009 v0.1.0 DRAFT ghi feasibility và constraints. ISSUE này là
compiler implementation gap; VIR-ISS-0026 sở hữu language contract, không trộn
VIR-ISS thành backend implementation ticket. Lượt này chỉ mở papers, không code.

## 2. Context

ACTIVE language VIR-SPC-0017/0018 v3.10.0 và architecture v2.3.0 giữ mandatory
AST → HIR → MIR → LIR, structural semantic identities và normalized Typed HIR.
VIRC-ISS-0121 giữ typed-boundary implementation; VIRC-ISS-0106 giữ portable
workgroup/barrier/atomic/subgroup contracts.

VIRC-ISS-0092/0098/0102 CLOSED là historical runtime/GEMV/buffer evidence.
Không reopen các scope đó hoặc gọi handcrafted shader tests là Vir codegen.
New annotation không được lấy @entry/main của host làm device entry ngầm.

## 3. Expected Behavior

Sau khi focused contract/design được duyệt, virc compile eligible Vir kernel
và toàn reachable device helpers qua actual Typed HIR/MIR/GPU LIR, phát MSL
source hoặc SPIR-V binary cùng source maps/resource reflection/profile facts.
Phần cần vendor compiler/driver tiếp theo phải được công bố rõ.

Eligibility, data/address-space ABI, effects, numeric/memory model và unsupported
diagnostics phải kiểm chứng trước artifact publication. Shader thiếu capability
hoặc source không thể bảo toàn semantics phải reject, không fallback CPU ngầm,
no-op hoặc silent precision/ownership change. SPIR/OpenCL là capability/phase
riêng, không đổi nhãn SPIR-V thành SPIR.

## 4. Actual Behavior

- CONFIRMED: compiler/src/main/driver/config.vri và target/target_spec.vri mô
  hình hóa host-native/Wasm targets; step_backend.vri dựng MCModule từ LIR.
- OBSERVED: scoped search compiler/src cho MSL/SPIR/Metal/Vulkan/shader không
  tìm direct device emitter/entry pipeline; matched “Bare Metal” là CPU builtin
  comments, không GPU Metal backend.
- CONFIRMED: metal.vri:171 gọi Metal source-library compile; :207 trả MSL text.
  kernels.vri cũng lưu handwritten MSL. Đây không phải parser/typechecker Vir
  dịch kernel body.
- CONFIRMED: vulkan_q8_spv.vri provenance là GLSL → glslangValidator/spirv-opt.
  vulkan.vri:983 nhận binary words nhưng resource layout ba buffers hiện tại
  chuyên Q8, chưa general reflection/resource ABI.
- OBSERVED: tests/gpu hiện có runtime/GEMV và handwritten shader consumers;
  chưa tìm corpus chứng minh arbitrary eligible Vir source → shader outputs.
- NOT_VERIFIED: real Vir-to-device compilation, cross-target numerical/
  ownership correctness, OpenCL ingestion hoặc speedup. Không chạy GPU tests
  hoặc tạo compiler prototype trong công việc paper-only.

## 5. Reproduction

Audit tĩnh 2026-12-03, dirty HEAD
1e3ffa9253050f5cee993573e78e7bd774c392d2:

    rg -n 'MSL|SPIR|Vulkan|Metal|shader|Shader' compiler/src
    sed -n '1,185p' compiler/src/target/target_spec.vri
    sed -n '1,95p' compiler/src/main/driver/pipeline/step_backend.vri
    sed -n '171,207p' stdlib/vir/gpu/metal.vri
    sed -n '1,10p' stdlib/vir/gpu/vulkan_q8_spv.vri
    sed -n '980,1024p' stdlib/vir/gpu/vulkan.vri
    rg -n 'kernel void|MSL_' stdlib/vir/gpu/kernels.vri

Đây là source/architecture audit, không executed compile-fail reproducer.
Không cấp fake CLI flag hoặc kernel annotation chưa được language SPEC duyệt.

## 6. Evidence

CONFIRMED: source references ở §4/§5 và compiler/module.list ownership.
CONFIRMED_USER: bốn architecture decisions tại Summary; exact annotation/ABI
được user để thiết kế/duyệt sau.
INFERENCE: typed arithmetic/structured-control/buffer subset có đường lowering
khả thi; chi tiết trong VIRC-SPC-0009, không empirical implementation PASS.
External rules và sources được dẫn tại SPC §§2.1/2.3/2.6–2.8; không dựa vào
một library API name để suy native language semantics.

## 7. Scope

### Affected

Device-profile target model; source entry metadata theo approved annotation;
transitive eligibility/type/effect checking; GPU LIR, CFG legality, two emitters;
resource/host-device ABI, source maps, artifacts, diagnostics và native qualification.
Compute trước; graphics và legacy SPIR/OpenCL có capability gates riêng.

### Not affected / Unknown

Không đổi ACTIVE language semantics, không tự đặt public annotation/API/module/
CLI spelling, không sửa compiler/stdlib/tests/generated shaders hoặc version.
Device primitive contract giữ ở VIRC-ISS-0106; annotation semantics ở VIR-ISS-0026.
Không đòi mọi host Vir program phải device-eligible hoặc chứng nhận full graphics.

## 8. Impact

User phải viết backend shader bằng tay hoặc dùng external source toolchain;
typed Vir program không có đường device artifact được chứng minh. S2/P2 cho
missing backend capability với manual-shader workaround; không báo một runtime
crash hay correctness regression mới.

## 9. Preliminary Analysis

- CONFIRMED_USER: không bypass HIR; hai emitters từ GPU form of LIR, không
  SPIRV-Cross dependency trong compiler chính; compute-first; source annotation;
  SPIR/OpenCL phase riêng.
- INFERENCE: khó khăn chính là semantic/device legality và ABI, không phải
  khả năng đổi các control-flow tokens sang MSL.
- CONFIRMED source: float là f64 trong language; Metal Q8 f64-storage source
  tính bằng float/f32 sau conversion. Không được generalize thành faithful
  float/f64 device lowering.
- HYPOTHESIS: common typed GPU LIR giảm semantic divergence giữa emitters;
  compile cost/maintainability/performance cần prototype và measurements sau.
- PENDING_USER: concrete annotation/ABI, GPU LIR representation, numeric/error
  policy, profiles/versions, packaging và legacy SPIR bitcode dependency route.
  Scope choices đã duyệt không authorise chọn mọi thuật toán chi tiết.

## 10. Acceptance Criteria

- [ ] VIRC-SPC-0009 và VIR-ISS-0026 có reviewed/approved contract cho source
  kernel annotation, entry/helpers/effects, resource ABI và profile scope;
  không tự invent grammar hoặc đổi existing host semantics.
- [ ] Actual Vir-source kernels đi qua normalized Typed HIR → MIR → GPU LIR,
  dùng semantic TypeId/binding facts, fail closed missing/stale/poison metadata;
  source/IR provenance chứng minh không bypass canonical stages.
- [ ] Hai emitters riêng phát valid MSL và SPIR-V từ GPU LIR; không cần user
  handwritten MSL/GLSL hoặc hard-coded payload để chứng minh success.
  Vendor compilation/driver dependencies và exact emitted artifact được ghi rõ.
- [ ] Device eligibility kiểm transitive callees/generics, scalar/vector widths,
  effects/capabilities và structured CFG; unsupported feature có source-located
  deterministic diagnostic trước artifact, không silent narrowing/no-op/fallback.
- [ ] Reflection/profile facts khớp actual resource bindings, layout/alignment/
  strides/bounds/access; host/device wrappers giữ approved parameter/result ABI,
  ownership/lifetime tới completion, cancel/error cleanup và alias rules.
- [ ] GPU synchronization/numerics giữ contract; lock/!! không bị weaken;
  VIRC-ISS-0106 prerequisites được qualification theo advertised capability.
- [ ] Tests sinh artifact từ Vir source, independent vendor/target validation,
  hardware execution và CPU reference, layout/negative/mutation coverage O0–O3.
  GPU unavailable không trở thành PASS; validator/text-only output không đủ.
- [ ] Compute qualification riêng; vertex/fragment và SPIR/OpenCL có approved
  phases/profile requirements, không lấy compute/MSL/SPIR-V PASS bao phủ chúng.
- [ ] Không arbitrary compiler ceilings; deterministic outputs/source maps;
  current buffer/GEMV paths không regression. Performance tách compile/vendor
  compile/upload/dispatch/device/readback thay vì hứa tốc độ chưa đo.
- [ ] Registered owning-runner regressions, accepted implementation REPORT,
  generated sync/self-host và compiler VERSIONING gates trước compiler closure.
  Mở paper không bump version hoặc đánh dấu implementation complete.

## 11. Related Papers

### Issues

VIR-ISS-0026: source contract; VIRC-ISS-0106: device primitives;
VIRC-ISS-0121: typed HIR foundation. Historical runtime issues 0092/0098/0102
giữ scope CLOSED; không bị thay thế bởi ISSUE mới.

### Plans

Chưa tạo PLAN triển khai. VIRC-SPC-0009 v0.1.0 DRAFT là proposed architecture
và feasibility, không giả làm approved implementation PLAN.

### Reports

Chưa có REPORT qualification Vir→device pipeline. Source audit không tái sử
dụng historical runtime reports thành evidence của compiler codegen mới.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-03 | OPEN từ compiler/runtime source audit; linked DRAFT VIRC-SPC-0009 and explicit user choices for compute-first, two GPU-LIR emitters, source annotation with later grammar/ABI review and phased legacy SPIR/OpenCL; paper-only, no implementation. |
| 2026-12-03 | Linked VIR-ISS-0026 |
| 2026-12-03 | Linked VIRC-ISS-0106 |
| 2026-12-03 | Linked VIRC-ISS-0121 |
