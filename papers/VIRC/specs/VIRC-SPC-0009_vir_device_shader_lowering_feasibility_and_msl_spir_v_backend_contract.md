---
id: "VIRC-SPC-0009"
type: "SPEC"
domain: "VIRC"
title: "Vir device shader lowering to MSL SPIR-V and phased SPIR OpenCL"
status: "DRAFT"
version: "0.1.0"
language: "vi"
spec_class: "ARCHITECTURE"
aliases: []
created: "2026-12-03"
updated: "2026-12-03"
owners:
  - "compiler"
  - "language"
  - "gpu-runtime"
components:
  - "device-codegen"
  - "gpu-lir"
  - "kernel-abi"
related:
  issues:
    - "VIRC-ISS-0134"
    - "VIRC-ISS-0106"
    - "VIRC-ISS-0121"
    - "VIR-ISS-0026"
  plans: []
  reports: []
supersedes: null
superseded_by: null
tags:
  - "gpu"
  - "feasibility"
  - "msl"
  - "spirv"
  - "opencl"
  - "paper-only"
---

# VIRC-SPC-0009 — Vir device shader lowering to MSL SPIR-V and phased SPIR OpenCL

## 1. Purpose

Đánh giá tính khả thi và mở hợp đồng compiler cho Vir device functions xuống
MSL/Metal và SPIR-V/Vulkan, sau đó SPIR/OpenCL. User decisions ngày 2026-12-03:

- Compute kernel trước; vertex/fragment shader ở phase sau.
- Giữ AST → HIR → MIR → LIR; GPU form của LIR có hai emitter MSL và SPIR-V
  riêng, không phụ thuộc SPIRV-Cross trong compiler chính.
- Thêm annotation nguồn riêng chọn kernel. Exact spelling/grammar và ABI sẽ
  được thiết kế, trình duyệt sau; document này không phát minh annotation.
- SPIR/OpenCL là phase riêng, không gọi SPIR và SPIR-V là cùng một format.

DRAFT này ghi các quyết định đã chốt và proposed conformance obligations.
Chưa ACTIVE vì còn source annotation, ABI và device profiles cần duyệt.
Không triển khai code, chạy shader prototype hoặc chứng nhận target support.
VIR-ISS-0026 sở hữu language contract; VIRC-ISS-0134 sở hữu compiler pipeline;
VIRC-ISS-0106 giữ ownership của workgroup/barrier/atomic/subgroup contracts.

## 2. Specification

### 2.1. Kết luận khả thi và ý nghĩa “compile trực tiếp”

INFERENCE từ source audit và external specifications: khả thi cho typed device
subset của Vir; không có cơ sở tuyên bố mọi program Vir chạy nguyên trạng trên
GPU. Đây là compiler backend work thực sự, không chỉ đổi token hoặc stringify AST.

“Trực tiếp” là user viết Vir và virc phát device artifact từ validated IR,
không cần tác giả tự viết MSL/GLSL. Hai output chính là MSL source và SPIR-V
binary; cả hai vẫn cần GPU vendor compiler/driver để tạo mã thiết bị thực thi.
MSL text emission không đồng nghĩa virc tự tạo metallib/AIR hay Apple GPU ISA.
SPIR-V emission không đồng nghĩa virc tạo native GPU ISA. Runtime Metal hiện có
nhận source qua [Apple makeLibrary](https://developer.apple.com/documentation/metal/mtldevice/makelibrary(source:options:)).
Vendor build steps phải được công bố, không quảng cáo zero GPU-driver dependency.

SPIR cũ là LLVM-based OpenCL interchange format, khác SPIR-V. Phase OpenCL
cần chọn version/dialect, serialized bitcode, builtins/metadata, runtime loading
và capability tương ứng; không giả định LLVM IR mới bất kỳ là SPIR hợp lệ.
[Khronos SPIR FAQ](https://www.khronos.org/faq/spir) và
[SPIR Registry](https://registry.khronos.org/SPIR/) là sources.
Chưa chọn kéo LLVM hoặc translator ngoài vào production compiler.

### 2.2. Current implementation evidence

Audit ngày 2026-12-03, dirty HEAD
1e3ffa9253050f5cee993573e78e7bd774c392d2:

- CONFIRMED: compiler driver/TargetSpec và backend emit native/Wasm paths;
  search compiler/src không tìm emitter MSL/SPIR-V hay device entry pipeline.
  Đây là scoped source observation, không suy từ việc GPU hardware không hỗ trợ.
- CONFIRMED: stdlib/vir/gpu/metal.vri:171 nhận MSL source; :207 trả chuỗi
  handwritten Q8 kernels. kernels.vri có MSL strings cho vector/GEMM/softmax.
- CONFIRMED: vulkan_q8_spv.vri ghi provenance GLSL → glslangValidator → spirv-opt;
  đây là checked-in binary payload, không Vir-source lowering.
- CONFIRMED: vulkan.vri:983 nhận SPIR-V words nhưng pipeline layout hiện có
  ba storage-buffer bindings cố định cho Q8; không đủ làm general kernel ABI.
- CONFIRMED: Metal f64-storage path trong source chuyển bit-pattern sang f32
  để tính; không dùng tên f64-storage làm bằng chứng native f64 arithmetic.
- NOT_VERIFIED: end-to-end Vir shader compilation, vendor validation, hardware
  correctness/performance hoặc OpenCL runtime/provider support.

Source ownership: compiler/module.list; stdlib registry có gpu, gpu.kernels,
gpu.vulkan. GPU runtime implementation file không tự là registered public
Module ID; document này không thêm API/module/CLI spelling.

### 2.3. Canonical IR và two-emitter architecture

Chuỗi duy nhất:

    Vir source → AST → normalized Typed HIR → MIR → GPU form of LIR
                                                   ├→ MSL source
                                                   └→ SPIR-V binary

SPIR/OpenCL emitter được bổ sung sau, vẫn tiêu thụ LIR theo profile đã duyệt.
GPU form là specialization của LIR, không thêm một official IR stage thay
HIR/MIR/LIR và không đi thẳng AST/HIR/MIR → shader emission.

Semantic side-table theo NodeId/BindingId và structural TypeId cấp facts cho
actual normalized Typed HIR. Reachable device call graph phải resolved đầy đủ:
types, generics, overload/member/UFCS, conversions, ownership, effects, source
provenance và target requirements. Missing/stale/poison facts fail closed.
VIRC-ISS-0121 là implementation dependency; legacy ast_to_mir filename không
là ngoại lệ canonical chain.

MIR optimizations phải giữ structured-control provenance, address-space facts
và convergence/effects; CPU assumptions về pointers, syscalls, stack, traps,
floating point hoặc CPU atomics không được nhập ngầm. Trước GPU emission phải
legalize CFG về cấu trúc target hợp lệ và verify transformations. Phi resolution
và MSL re-structuring không được thay evaluation order, skipped effects hoặc
loop exits. Xem [SPIR-V §2.16.2](https://registry.khronos.org/SPIR-V/specs/unified1/SPIRV.html#_validation_rules_for_shader_capabilities).

GPU LIR cần typed logical values, resources, address spaces, builtin invocation
inputs, explicit control/effect/synchronization facts và source maps. Nó không
bắt CPU physical-register allocation, native syscall stubs hoặc host stack ABI
trước khi emit shader. Exact representation/extensions chưa được thiết kế;
phải review trước implementation, giữ deterministic IDs và per-function streaming
khi dependency/fact lifetimes cho phép.

### 2.4. Candidate source subset và limits

Các mục sau là feasibility classification, chưa là support claim/profile đã duyệt:

- Có đường mapping rõ: exact-width scalar arithmetic/comparison/bit operations,
  locals và declaration groups, structured if/eif/else, when/loop/for,
  skip/break/out và resolved case; finite value aggregates, fixed arrays,
  eligible vector/swizzle operations và direct device helper calls.
- Generics of có thể specialize khi mọi type/shape/effect đã resolve. Entity
  methods/UFCS chỉ dùng selected semantic callee, không textually replace tên.
  Vectors là giá trị nhiều thành phần trong một invocation; không tự biến flux
  thành subgroup lanes hoặc giả định độ rộng source bằng subgroup size.
- Dynamic loop bounds không tự bị cấm; phải có legal CFG, target resource
  validation và convergence đúng khi có barrier. Không đặt magic ceiling cho
  AST nodes, functions, specialization hoặc loop iterations.
- Exact numeric semantics là gate: float của Vir là f64, bool có source layout
  riêng, int/ptr phụ thuộc profile. Không map float sang MSL float/f32 hoặc
  thu int64 xuống int32 ngầm. Type/operation không có faithful lowering phải
  reject; emulation và relaxed-math policy cần duyệt riêng.
- Chưa thể mang nguyên trạng host heap strings/dicts/dynamic allocation, OS/FFI,
  arbitrary pointers, host callbacks, task/port/scheduler hoặc JIT hotpatch vào
  device closure. Phải reject reachable unsupported effects, không chỉ kiểm
  function entry hoặc bỏ qua chúng. Dead/compile-time-eliminated host code
  cần được chứng minh không reachable trước qualification.
- Dynamic dispatch, recursion, resource cleanup/error propagation, tensor ops
  và autodiff cần profile-specific semantics/implementation; không suy rằng
  có helper/GEMV runtime là mọi source form đã hỗ trợ. Không đồng nhất
  backend-specific extension với portable baseline.

Eligibility phải kiểm transitive call graph và instantiated generics; manifest
resource declaration hoặc annotation một mình không chứng minh kernel an toàn.

### 2.5. Source annotation và host/device boundary

User chọn annotation nguồn mới cho kernel. VIR-ISS-0026 phải chốt placement,
grammar, declaration eligibility, generic/overload identity, parameter/result
contract, builtin invocation coordinates và device-call restrictions.
Không tự dùng @entry, không tự giới thiệu @kernel hay một keyword như syntax
đã hợp lệ. Không emit kernel launch từ một lời gọi host bình thường ngầm định.

Host entry main/@entry và device kernel entry là hai ABI khác nhau. Internal
device helper return/ref/out có thể lower nếu approved profile bảo toàn semantics;
kernel results cần explicit approved mapping tới output resources. Không tự
broadcast return value hoặc đổi out thành host-visible scalar result.

Library/provider sở hữu device selection, allocation/upload/mapping, queue,
dispatch, synchronization và readback; compiler sở hữu typing, device eligibility,
resource/interface metadata và native lowering. Unused GPU code không kéo GPU
runtime vào ordinary CPU binary. Auto CPU fallback/implicit offload chưa được duyệt.

### 2.6. Address spaces, resource ABI và ownership

Proposed contract phải phân host storage với device/global, read-only/constant,
workgroup-local và invocation-private storage, giữ read/write access/provenance.
MSL pointer address spaces là explicit language constraints; không cast mọi Vir
ptr thành device pointer. Xem [Apple MSL §4](https://developer.apple.com/metal/Metal-Shading-Language-Specification.pdf).

Exact descriptor/buffer slots, layout/packing/alignment/strides, scalar widths,
bool representation, aggregate/vector padding, lengths/bounds, access modes,
aliasing và pointer/reference conversions cần manifest/reflection contract.
Không serialize host structs bằng giả định CPU ABI trùng shader ABI.
Pipeline Q8 hiện có không đủ vì binding/argument layout chuyên biệt.

Host owner/buffer lease phải sống tới device use completion, kể cả failure/
cancel path; reset compiler scratch hoặc host arena không được để GPU dùng
dangling pointer. Unified/shared allocation không tự chứng minh zero-copy,
visibility hoặc synchronous completion. Kernel local lifetime và workgroup
lifetime không là CPU arena register hoặc one-global-heap semantics.
Không shallow-copy owned graph hoặc kéo borrow qua completion boundary trái luật.
Unsupported memory/effect case phải fail closed theo ACTIVE memory contract.

### 2.7. GPU memory model và numerics

VIRC-ISS-0106 giữ contract cho workgroup memory/barriers/scoped atomics/subgroups.
Source lock/!! default sequential consistency trong language §24.4 không được
âm thầm yếu đi. Vulkan environment cấm SequentiallyConsistent memory-semantics
operand; simple spelling-to-OpAtomic mapping không bảo toàn source contract.
Nếu chưa có faithful approved lowering thì reject hoặc dùng scoped primitive
được SPEC riêng, không đổi ACTIVE semantics. Xem
[Vulkan SPIR-V environment](https://docs.vulkan.org/spec/latest/appendices/spirvenv.html).

Proposed verifier phải tính execution/memory scope riêng, uniform participation,
divergence/early exits, active lanes và capability-dependent widths. Host queue
wait không thay workgroup barrier. Không hard-code subgroup=32/sharedMem=48KiB.

NaN/Inf/subnormals, integer overflow/division/shifts, contraction/FMA/reassociation,
precision và out-of-bounds/error behavior phải có policy giữ source guarantees.
Không tự bật fast math hoặc thay trap/error bằng no-op. Khi chưa có approved
device error channel, reject cases không chứng minh an toàn; không hứa mọi
source try/revert/ensure/cancel có native device equivalent.

### 2.8. Artifacts, profiles và validation

Mỗi build phải chọn explicit language/format version, client environment,
required capabilities/extensions, workgroup policy và resource ABI identity.
Host CPU target, GPU device profile, artifact kind và emit mode là các chiều
khác nhau; không gán SPIR-V thành Linux ELF architecture hay MSL thành ARM64 ISA.

Vulkan profile phải tuân shader environment, không dùng OpenCL Kernel environment
như thể tương đương. Vulkan call graph không cho static recursion; entrypoint
interface cần wrapper/resource mapping thay CPU calling ABI. MSL path dùng vendor
source compiler. Exact baseline versions và hardware matrix còn chờ duyệt.

Outputs cần deterministic content, reflection và source-to-generated mapping.
Failure không publish partial artifact hoặc CPU binary gắn nhãn shader.
Không giả định mọi shader text hợp lệ đã bind đúng buffers. Cross-host emission
cần tách khỏi khả năng chạy vendor compiler và hardware execution tại build host.

SPIR-V gates đề xuất dùng Khronos validator với đúng target environment,
disassembly inspection và runtime/device tests độc lập. Validator PASS không
chứng minh full semantics hoặc hardware execution; xem
[SPIRV-Tools](https://github.com/KhronosGroup/SPIRV-Tools).
Vendor validators là qualification tooling; chưa chọn production runtime dependency.

### 2.9. Phased feasibility gates

1. Chốt source annotation/profile/ABI; lập exact source-feature matrix, preserve
   canonical HIR và thiết kế GPU LIR contracts. Chưa authorise code.
2. Compute baseline MSL + SPIR-V với typed arithmetic/control/helpers/buffers
   thuộc profile duyệt; positive và unsupported fail-closed corpus.
3. Mở rộng workgroup/barrier/atomic/subgroup/tensor theo VIR/VIRC contract gates,
   real communication/race/numeric tests. Không dùng Q8-only để certify general kernels.
4. Vertex/fragment ở phase riêng với stage I/O/interpolation, resources, graphics
   builtins và pipeline ABI; không suy compute PASS đủ cho graphics.
5. SPIR/OpenCL phase riêng: chọn legacy format/runtime/version và bitcode route;
   đánh giá cost/dependencies, validate driver support rồi mới implementation.
   Thứ tự tương đối phase graphics/OpenCL chưa được chốt.

Mỗi phase cần generated artifacts từ actual Vir source, source diagnostics,
ABI/layout/alias tests, vendor validation, O0–O3 correctness và hardware evidence
cho từng supported profile. Missing hardware là NOT_VERIFIED, không PASS.
Performance phải tính compile/vendor compile, upload/readback, queue/dispatch,
execution và allocations riêng; không hứa speedup hoặc zero-copy chưa đo.

### 2.10. Quyết định còn mở và phân công

PENDING_USER khi có concrete design: annotation spelling/grammar; parameter/
result/address-space ABI và reflection schema; device builtin surface; GPU LIR
representation/CFG legalization; numeric/error policies; exact version/capability/
hardware baselines; packaging/CLI và production external-tool policy của legacy SPIR.

Không hỏi lại compute-first, two-emitter, source-annotation hoặc OpenCL-phase
choices đã được user trả lời. Không tự coi DRAFT này là approval cho các mục mở.
VIR-ISS-0026 chốt source contract; VIRC-ISS-0134 chốt implementation conformance;
VIRC-ISS-0106 không bị đóng hoặc superseded bởi việc mở paper mới.

## 3. Compatibility

Giữ ACTIVE VIR-SPC-0017/0018 v3.10.0, architecture SPC-0001/0002/0003 v2.3.0,
memory SPC-0005 v1.2.0 và runtime separation SPC-0007 v1.2.0.
VIR-SPC-0024 multi-platform architecture còn DRAFT, không override ACTIVE chain.
Không sửa existing ACTIVE SPC trong lượt mở draft này.

Source annotation phải có approved language revision trước khi được gọi canonical.
Unsupported device feature không làm language feature biến mất khỏi host target.
Không thay registry/API, không sửa generated shader payload, không bump compiler.
Historical GPU runtime issues 0092/0098/0102 giữ CLOSED theo scope cũ; runtime
buffer/GEMV evidence không là end-to-end Vir device compiler qualification.

## 4. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-12-03 | 0.1.0 | DRAFT feasibility/source audit; user chose compute-first, separate MSL/SPIR-V emitters from GPU LIR, source kernel annotation with grammar/ABI deferred, and separate SPIR/OpenCL phase; no implementation or ACTIVE-spec change. |
