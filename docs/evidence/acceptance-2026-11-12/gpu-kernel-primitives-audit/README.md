# VIRC-ISS-0106 — GPU kernel primitive audit

Evidence thu thập ngày 2026-11-12, lúc rà hiện trạng trước khi mở ISSUE.
`results.tsv` ghi compile/run exit code; không coi command wrapper exit 0 là
test runtime PASS. Các executable không được lưu vào repo.

- Smoke và matrix đều compile thành công bằng `./bin/virc`, `-O0`, native
  macos-arm64. Đường output thực tế và compiler phases nằm trong compile logs.
- Hai executable được codesign ad-hoc và chạy qua Perl alarm 20 giây. Smoke
  exit 1 với GPU Available false; matrix exit 1 với gpu_init failed. Không có
  timeout hoặc hardware conformance PASS. Nguyên nhân GPU không khả dụng chưa
  được xác minh; không tự quy cho sandbox, driver, hardware hoặc compiler.
- Shader Q8 trích từ `stdlib/vir/gpu/vulkan_q8_spv.vri`, 5748 bytes;
  `spirv-dis` exit 0. Binary và assembly đều được giữ ở đây.
- Assembly có `OpCapability Shader`, `LocalSize 64 1 1` và BuiltIn
  WorkgroupSize. Không có Workgroup storage variable, OpControlBarrier,
  OpMemoryBarrier, OpAtomic hoặc OpGroupNonUniform trong shader này. Kết luận
  không mở rộng thành giới hạn phần cứng Vulkan nói chung.

Lệnh compile/run và shader extraction được ghi trong §5 của
[VIRC-ISS-0106](../../../../papers/VIRC/issues/VIRC-ISS-0106_gpu_workgroup_memory_barriers_atomics_and_subgroup_operations_lack_portable_cont.md).

`compiler-version.txt`: compiler tại lúc lưu paper; `revision.txt`: HEAD.
Checkout có thay đổi chưa commit. `inputs.sha256` là snapshot binary/source lúc
lưu evidence, không chứng minh binary build từ working tree hoặc commit sạch.
`artifact-checksums.sha256` xác định các log cùng shader/assembly được lưu.
`spirv-dis-version.txt` ghi phiên bản tool disassembly.

Không sửa source/compiler, không thêm primitive hoặc ghi hardware support claim
trong lần mở ISSUE. Historical Metal/Vulkan evidence được dẫn trong ISSUE chỉ
bao phủ runtime/GEMV tương ứng.
