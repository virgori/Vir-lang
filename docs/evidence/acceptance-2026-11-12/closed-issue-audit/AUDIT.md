# Audit các ISSUE mới đóng / đóng lại từ phiên 08/11

Ngày kiểm chứng: 12/11/2026. Repository: `/Users/gengyang/Vir-3.0`.

## Phạm vi và cách đọc kết luận

Audit 21 ISSUE hiện CLOSED, có cập nhật đóng, đóng lại hoặc xác nhận đóng từ mốc phiên audit 08/11 đến 11/11. Danh sách chính xác nằm trong [scope.txt](/Users/gengyang/Vir-3.0/docs/evidence/acceptance-2026-11-12/closed-issue-audit/scope.txt). Không audit lại toàn bộ 175 ISSUE lịch sử trong attachment. STLB-ISS-0057 là image/PNG; STLB-ISS-0058 là font, không phải các mô tả Vec/grapheme trong danh sách gửi kèm.

HEAD là `1e3ffa9253050f5cee993573e78e7bd774c392d2`; cây làm việc có nhiều thay đổi chưa commit từ trước. Vì vậy kết luận gắn với source/binary được kiểm trong phiên này, không coi HEAD là toàn bộ implementation. Hash nằm trong `baseline-sha256.txt`, `windows-compiler-sha256.txt`, `source-sha256.txt` và `SHA256SUMS` cạnh báo cáo.

- **CONFIRMED**: có source hoặc repro xác định.
- **OBSERVED**: kết quả trực tiếp của một lần chạy, chưa khái quát thành bảo đảm mọi input/target.
- **NOT_VERIFIED**: chưa có bằng chứng đủ trong lần audit này.
- **REOPEN**: khuyến nghị mở lại vì lỗi, tiêu chí chưa đạt hoặc bằng chứng đóng không đủ. Báo cáo này không tự đổi lifecycle và không sửa production source/spec.
- **PASS PHẠM VI HẸP**: chưa tìm thấy regression của phần sửa được kiểm; không phải chứng nhận release đầy đủ.

Theo [VPS §15](/Users/gengyang/Vir-3.0/papers/STANDARD.md:349), CLOSED đòi hỏi đánh giá mọi acceptance criterion, required tests/regressions đã qua, evidence tái lập được và remaining work có owner. `./paper validate` kiểm cấu trúc hồ sơ; nó không chứng minh các claim kỹ thuật đúng.

## Những kết quả quan trọng nhất

1. **FreeBSD còn dùng runtime Linux**, nhưng gate vẫn tuyên bố toàn bộ PASS khi native execution BLOCKED.
2. **Vulkan che lỗi submit bằng CPU fallback** với descriptor bình thường. Test đóng ISSUE đã tắt fallback nên bỏ lọt lỗi.
3. **Password parser chấp nhận overflow iteration và salt ngoài giới hạn**; kiểm policy nâng cấp cũng thiếu trường.
4. **TLS, session, OAuth2 chưa dùng được trong consumer native tối thiểu**; báo cáo tuyên bố compile sạch trái với repro hiện tại.
5. **Selector mơ hồ được chấp nhận**; một dạng method receiver hợp lệ chỉ chạy khi viết enum qualified.
6. **Runner trả exit 0 khi 100% BLOCKED**, trên cả macOS lẫn Windows.
7. **Compiler Windows mới build không đọc `VIR_SYSROOT` qua CLI adapter**; explicit `--sysroot` chạy được. Bản cài sẵn và binary repo không đại diện cho build hiện tại chỉ vì trùng version.
8. **PNG nhận stream sai cấu trúc**, font còn cap 4096/256/8 trái tiêu chí đóng, API GPU mới còn parameter snake_case.
9. Một số REPORT đã thay bộ tiêu chí gốc bằng danh sách hẹp hơn, sau đó ghi `READY_FOR_CLOSE`; các gate nhỏ đang bị dùng làm bằng chứng cho phạm vi lớn hơn.

## Đánh giá từng ISSUE

### 1. VIR-ISS-0004 — Callable fields: PASS PHẠM VI HẸP; còn gate version/provenance chung

**CONFIRMED:** `scoped_field_is_callable` đã bỏ fallback raw `ptr`; chỉ nhận structural function type. [Source](/Users/gengyang/Vir-3.0/compiler/src/lower/ast_to_mir/layout/enum_names.vri:160) phù hợp quy tắc `ptr` không callable trong hai SPEC. Nhóm UFCS 11 chạy **78 PASS / 0 FAIL**, bao gồm positive/negative callable-field controls.

Không có lỗi chức năng mới xác nhận cho phần sửa này. Tuy nhiên [RPT-0013](/Users/gengyang/Vir-3.0/papers/VIR/reports/VIR-RPT-0013_callable_field_specification_report.md:39) xác nhận có sửa compiler ngày 11/11; cần hoàn tất bằng chứng bump/version theo mục blocker chung bên dưới trước khi xem closure là đầy đủ.

### 2. VIR-ISS-0015 — Default arguments: REOPEN, P2 về specification/acceptance

Nhóm 14 **46/46 PASS**; probe default có kiểu sai bị reject đúng với `E3007` (`defaultType-compile.log`). Không kết luận mọi default argument đều hỏng.

**CONFIRMED:** §14.1.1 hiện có năm invariant nhưng chưa định nghĩa đầy đủ resolution scope, evaluation order/time, ownership/effects/error propagation như ISSUE và RPT-0012 đã tick. [Lowering](/Users/gengyang/Vir-3.0/compiler/src/lower/ast_to_mir/calls.vri:372) lấy AST default rồi gọi `lower_expr` trong context nơi gọi.

Probe [defaultScope.vri](/Users/gengyang/Vir-3.0/docs/evidence/acceptance-2026-11-12/closed-issue-audit/fixtures/defaultScope.vri) cho global `defaultValue=7`, local cùng tên `99`, declaration default là `defaultValue`: kết quả **99**, ở O0–O3 trên macOS và compiler Windows mới build. Đây là behavior xác nhận; giá trị kỳ vọng 7 chỉ trở thành normative sau khi SPEC chốt declaration-scope semantics. Hiện không thể gọi scope đã được đặc tả/kiểm chứng đầy đủ.

Cần chốt scope và thứ tự/effects, thêm controls tránh caller shadowing và kiểm default ở method/callable-field/UFCS. Không sửa SPEC trong phiên audit này.

### 3. VIR-ISS-0016 — Typed selector specification: REOPEN, P2

§14.1.2 đã nêu callee-first, lexical shadowing, nominal enum và yêu cầu đúng một member phù hợp. Nhưng các AC về generic/type-variable parameters, qualification/import/visibility, ambiguity diagnostics và uses ngoài call arguments chưa có contract hoặc explicit deferral đủ tương ứng. RPT-0014 chỉ đánh giá lại một tập nhỏ hơn AC gốc.

AC compiler/self-host positive/negative collision cũng chưa đạt: repro tại VIRC-ISS-0063 bên dưới chấp nhận ambiguity và bỏ lỡ receiver hợp lệ. Cần map lại toàn bộ AC gốc; không thể đóng chỉ bằng prose parity và `paper validate`.

### 4. VIR-ISS-0021 — ARC/arena reconciliation: PASS PHẠM VI HẸP

**CONFIRMED:** §4.8.5 đã thay phần ARC/Bacon–Rajan bằng parent/caller arena / heap promotion trong hai bản SPEC; mục tiêu sửa mâu thuẫn đã có trong text. Paper validation qua. Chưa tìm thấy blocker mới cho đúng phạm vi reconciliation này.

Các số `0 ns`/`1 cycle` trong text không được lần audit này chứng nhận bằng benchmark và không nên được dùng làm bằng chứng hiệu năng.

### 5. VIR-ISS-0022 — Implicit sub-arena lifecycle: REOPEN, P2

**CONFIRMED:** [§4.6.1](/Users/gengyang/Vir-3.0/papers/VIR/specs/VIR-SPC-0017_language_specification_english.md:792) mở bằng bảo đảm bounded O(1) RSS cho long/unbounded loops, mô tả scanner nhận array literals “or allocations”, và reset với `0 ns` latency. Trong khi [scanner thực](/Users/gengyang/Vir-3.0/compiler/src/lower/ast_to_mir/expr.vri:1774) chỉ nhận `AstType.ArrayLiteral` khi duyệt AST; nó không phân tích allocation effects của hàm gọi. Khi thấy escape, reset bị tắt, nên cũng không có bảo đảm bounded RSS vô điều kiện.

Hai fixture MEM-LOOP **2 PASS / 0 FAIL** chỉ kiểm stdout của literal/escape, không đo RSS, không chứng minh mọi allocation form và không đo latency. AC “heuristic coverage clearly noted” chưa đạt độ chính xác cần thiết. Cần mô tả đúng phạm vi heuristic và điều kiện của bảo đảm; bỏ claim `0 ns` chưa có bằng chứng.

### 6. VIRC-ISS-0036 — SIMD/MC coverage: REOPEN, P1 về acceptance coverage

Gate FMA hiện chạy qua, nhưng [fixture của gate](/Users/gengyang/Vir-3.0/tests/strict_v2/fma_float_rectangular_e2e.vri:1) chỉ dùng các số nguyên biểu diễn chính xác và kiểm 58/64/139/154. Multiply rồi add không fused cũng cho các kết quả đó; gate không phân biệt được one-rounding. Nó còn dùng tensor evidence để đóng general-vector issue trong khi AC cuối của ISSUE yêu cầu tách hai phạm vi.

**CONFIRMED:** [SLP](/Users/gengyang/Vir-3.0/compiler/src/ir/mir/opt/slp.vri:68) vẫn gán `(2 shl 8) or 1` cố định; không lấy dtype/lane metadata từ cặp scalar instructions. Đây là phần hardcode mà AC yêu cầu loại bỏ/đặc tả legality rõ. RISC-V path hiện emit các scalar `FLD/FADD_D/FSD` và loop từng lane; không phải bằng chứng đã có RVV configuration/opcode families như REPORT khẳng định. Không tìm thấy các family RVV tương ứng trong MC enum hiện tại.

Việc reject FMA trên baseline thiếu support là sửa đúng hướng. Nó chưa thay được matrix kiểm opcode/dtype/feature/register-spill/tail/no-simd và mutation tests đã tick hết trong AC. Cần hoàn thiện hoặc sửa phạm vi bằng quyết định có traceability, không đánh dấu toàn bộ đã verified từ hai narrow gates.

### 7. VIRC-ISS-0063 — Selector resolution: REOPEN, P1

**CONFIRMED, hai repro độc lập:**

- [selectorAmbiguity.vri](/Users/gengyang/Vir-3.0/docs/evidence/acceptance-2026-11-12/closed-issue-audit/fixtures/selectorAmbiguity.vri): enum có `North` và `NORTH`, call bằng `north`. Compiler chấp nhận và trả variant đầu `0`; đúng ra không có unique match theo §14.1.2. Tái hiện O0–O3 trên macOS và Windows build mới.
- [selectorReceiver.vri](/Users/gengyang/Vir-3.0/docs/evidence/acceptance-2026-11-12/closed-issue-audit/fixtures/selectorReceiver.vri): `makeRobot().turn(north)` lỗi `E2001` khi có một entity khác cũng có method `turn`. Control cùng receiver với `Direction.North` biên dịch/chạy, in **10**. O0 macOS.

[Resolver](/Users/gengyang/Vir-3.0/compiler/src/semantic/names/selectors.vri:66) trả ngay candidate đầu trong vòng case-insensitive thay vì đếm ambiguity. Receiver discovery chỉ xử lý identifier, sau đó fallback scan mọi method trùng tên trong symbol table. Việc thêm entity không liên quan vì vậy làm thay đổi kết quả resolution. Cần dùng resolved callee/type, giữ visibility/provenance, reject ambiguity và thêm factory/member/chained receivers vào tests.

### 8. VIRC-ISS-0071 — Windows backend conformance: REOPEN / BLOCKED CLOSE, P1

ISSUE hiện CLOSED nhưng AC native execution cho **cả x64 lẫn ARM64** và AC final regression vẫn để `[ ]`. ARM64 native runner chưa có. RPT-0073 vừa giữ dòng Gate 7 BLOCKED cho artifact cuối, vừa ghi 917/917 physical Windows PASS và `READY_FOR_CLOSE`; evidence không thống nhất.

**OBSERVED:** Windows x64 mới build chạy file I/O O0–O3 thành công trong audit này. Điều đó không thay được Windows ARM64 execution, ABI/varargs/aggregate/unwind breadth và full regression. Native FreeBSD/Windows ARM runners là blocker phần cứng riêng, không phải lỗi cú pháp và không được chuyển thành PASS.

### 9. VIRC-ISS-0072 — FreeBSD: REOPEN, P1

**CONFIRMED:** [x86 encoder](/Users/gengyang/Vir-3.0/compiler/src/backend/mc_encoder_x86_64.vri:473) đưa FreeBSD vào cùng Linux branch và gọi cùng runtime stub emitter; [ARM64 encoder](/Users/gengyang/Vir-3.0/compiler/src/backend/mc_encoder_arm64.vri:1240) đặt `is_linux=1` cho FreeBSD. Đổi ELF OSABI byte không đổi syscall ABI.

Disassembly artifact FreeBSD x64 có `rax=0x3c; syscall` ở exit và `rax=1; syscall` ở write; runtime source dùng Linux `EXIT=60`, `WRITE=1`, `MMAP=9`. FreeBSD syscall master định nghĩa exit 1, write 4, mmap 477. [Nguồn FreeBSD chính thức](https://cgit.freebsd.org/src/tree/sys/kern/syscalls.master). Đây là sai provider xác nhận bằng source/artifact, không cần chờ runner mới phát hiện.

[Gate hiện tại](/Users/gengyang/Vir-3.0/tests/freebsd_conformance/test_freebsd_conformance_gates.sh:95) in native execution **BLOCKED**, ngay sau đó in **PASS**, kết luận “All ... PASSED”, exit **0** trên Darwin. RPT-0111 dùng kết quả này để tick AC native execution và runtime/ABI đầy đủ. Chưa có native FreeBSD execution cho hai architecture; chưa có evidence tương xứng cho assembly, FFI, TLS/unwind, memory/cleanup/O0–O3.

Cần provider FreeBSD thật hoặc fail closed capability trước artifact emission, gate nonzero khi required runner bị chặn, rồi thực thi native trên từng architecture.

### 10. VIRC-ISS-0075 — Windows compiler bootstrap: REOPEN, P1

**CONFIRMED phần đã làm được:** source hiện tại cross-build ra PE x64; SHA-256 **43ffec107404fe965659abf5dc1b93e22c337ea67f98266d0adb084993dd7bc4**. Đã truyền vào thư mục audit tạm, đối chiếu remote hash, chạy version và native compile/run file I/O O0–O3 với explicit `--sysroot`: tất cả exit **0**.

**CONFIRMED phần chưa đạt:** đặt `VIR_SYSROOT=C:/Users/virtest/.vir`, bỏ `--sysroot`, cùng fresh compiler ngoài repository: `smoke.vri` lỗi **E2120**, exit **1**. [CLI environment adapter](/Users/gengyang/Vir-3.0/compiler/src/cli/cli_environment.vri:126) chỉ có Darwin/Linux branches; platform khác trả `0` tại dòng 185. Do đó Windows không nhận environment override mà sysroot resolver quảng bá.

Native runner dùng fresh compiler nhận **0 PASS / 2 FAIL**; verbose xác định E2120, không phải bằng chứng CreateProcess/capture bị hỏng. Control dùng installed compiler, cùng runner, đạt **2 PASS / 0 FAIL**. Không gán lỗi root cause cho process provider.

RPT-0076 còn ghi 917/917 full Windows regression nhưng chưa tìm thấy log/hash/command tương ứng. Evidence 08/11 thực tế là compiler **2026.2.31**, **327 PASS / 195 FAIL / 522**, exit **1**; không được biến kết quả cũ đó thành thất bại đã chứng minh trên fresh 2026.2.32, cũng không được gọi nó là 917/917.

### 11. VIRC-ISS-0092 — Metal compute: PASS PHẠM VI HẸP; lỗi conversion chung theo 0102

**OBSERVED:** matrix f32 hiện có chạy trên Metal thật, **9 comprehensive shape/tail/bounds/copy gates PASS**, exit **0**; binary64/UFCS controls cũng chạy được. Các sửa bounds/descriptor trước đây không còn thất bại trong controls được chạy.

Không chạy lại paired performance trials hoặc toàn bộ Gemma decode/prefill trong lần audit này; các claim speedup/end-to-end vẫn dựa trên evidence cũ. Lỗi NaN conversion chung được ghi ở 0102, không coi finite matrix PASS là chứng minh mọi IEEE-754 input.

### 12. VIRC-ISS-0098 — Vulkan fail-closed: REOPEN, P1

**CONFIRMED trên GPU Windows thật:** physical control trước injection thành công. Sau khi inject `VK_ERROR_DEVICE_LOST` vào `vkQueueSubmit`, API vẫn báo success với buffer descriptor bình thường; probe in `ERROR_SUBMISSION_REPORTED_SUCCESS`, exit **1**.

[Source](/Users/gengyang/Vir-3.0/stdlib/vir/gpu/vulkan.vri:1246) kiểm submit/wait status nhưng sau nhánh lỗi lại rơi xuống CPU fallback khi buffers mapped. [Test dùng cho closure](/Users/gengyang/Vir-3.0/docs/evidence/acceptance-2026-11-04/vulkanDispatchFailureAudit.vri:29) đã đặt cả ba `is_mapped=false`, vô hiệu nhánh che lỗi. Probe mới chỉ bỏ việc sửa ba flag đó, giữ mappings do public allocator trả về.

Cần phân biệt “provider unavailable trước dispatch” với “GPU operation đã thất bại”; propagate recording/submit/wait failures, kiểm error cleanup, test descriptor bình thường. Không chỉ sửa expected output của test hiện tại.

### 13. VIRC-ISS-0100 — Windows default runner/profile: REOPEN, P1

**CONFIRMED:** build lại native `vir-test` từ source hiện tại, manifest có đúng một `blocked_contract`. macOS và physical Windows đều cho **0 PASS / 0 FAIL / 1 BLOCKED**, **exit 0**. [Exit policy](/Users/gengyang/Vir-3.0/tools/vir-test/src/main.vri:814) chỉ xét `fail_cnt`, bỏ `blocked_cnt`; nhánh check-baseline cũng có thể exit 0 trước đó. Trái AC yêu cầu unsupported required checks non-passing/nonzero.

Windows process positive controls có chạy được: cùng fresh runner với installed compiler đạt **2/2 PASS**. Fresh compiler bị E2120 như 0075. Không tái gán các lỗi fork/VirtualFree cũ đã sửa là lỗi hiện tại.

Chưa rerun toàn bộ 31-group suite trên artifact vừa build trong phiên này; chưa thực thi đủ timeout/kill/stderr/cleanup negative controls Windows. RPT-0107 ghi 25 PASS / 64 BLOCKED exit 0 không chứng minh required profile đã qua. Cần định nghĩa required/optional capabilities có machine-readable policy và rerun đúng main suite với hash/sysroot rõ ràng.

### 14. VIRC-ISS-0101 — Switch/case fixture: PASS PHẠM VI HẸP

Hai bản `test_adv_022_switch_case.vri` dùng canonical `case`, không còn eif chain ở phần được sửa. Nhóm 21 **29 PASS / 0 FAIL**, exit **0**. Chưa có finding mới buộc reopen mục test-only này.

### 15. VIRC-ISS-0102 — Binary64 GPU ABI/lifecycle: REOPEN, P1/P2

**OBSERVED phần đạt:** suite binary64 hiện có chạy trên Metal thật: shape/offset/exact-integer parity, zero-copy actual GEMV, alignment rejection, bounds và shutdown đều qua ở O0. UFCS suite cả sáu gate qua.

**CONFIRMED lỗi ngoài integer-only test distribution:** input quiet NaN binary64 `0x7ff8000000000000`, một weight bằng 1, dispatch được chấp nhận **1** nhưng output **0x7ff0000000000000** (positive Infinity). [Probe](/Users/gengyang/Vir-3.0/docs/evidence/acceptance-2026-11-12/closed-issue-audit/fixtures/gpuNan.vri), hardware log `gpuNan-run.log`. [Conversion](/Users/gengyang/Vir-3.0/stdlib/vir/gpu/metal.vri:204) gộp mọi exponent >127 thành Infinity, mất phân biệt NaN.

RPT-0109 §9 đã thừa nhận binary32 subnormal results widened sai nhưng vẫn ghi “Remaining Work: None”, chưa có linked follow-up owner. Binary64 storage ABI với binary32 arithmetic là limitation đã công bố; không coi việc không có FP64 ALU là bug mới. Bug là conversion sai/không reject input và acceptance chưa có non-exact/NaN/subnormal controls. Cần chốt precision/non-finite contract và sửa hoặc fail closed; không đổi test về zero/nonzero.

### 16. STLB-ISS-0035 — Stdlib inventory/maturity: REOPEN, P1 về coverage

AC gốc vẫn toàn `[ ]`, yêu cầu inventory cho mọi Module ID, mapping canonical source/role/maturity/compatibility/security/contracts/tests, registry-derived coverage và seeded missing/stale/unclassified negatives. RPT-0051 thay bằng việc sửa token status và naming gate.

Current registry có **394 mappings / 390 source paths khác nhau**; `tests/test_stdlib_modules.sh` vẫn là sample hardcode **20 files**, chưa phải complete inventory-derived gate. `stdlib/registry/report/INVENTORY.md` là danh sách prose, không phải validated per-Module-ID conformance manifest.

**CONFIRMED blind spot:** naming gate báo **62 files PASS**; cùng checker nhận document `status: inventedInvalidStatus` và vẫn exit **0**. Checker kiểm naming, không validate maturity schema; gọi nó là maturity gate là sai phạm vi. Existing naming checker là workflow Python duy trì sẵn, chưa có native equivalent cho phép kiểm schema này; audit không thay native contract runner bằng Python.

Nhóm 3 **102/102 PASS** là kết quả tốt cho các gate nó thực sự chứa, không đủ đóng inventory/security maturity của toàn stdlib.

### 17. STLB-ISS-0036 — Security fail-closed: REOPEN, P1

**CONFIRMED:** consumer tối thiểu dùng module registry thật, compiler hiện tại:

- `auth` / PKCE: **28 semantic errors**, trong đó import `base64_url_encode` không có implementation tương ứng ở module `encode`; entity initializer vẫn dùng `=` thay canonical `:`; thiếu helper và ownership/type errors.
- `web.session`: **18 semantic errors**, gồm `str_substr` chưa resolve, moved/uninitialized values và type mismatch.
- `tls`: **22 semantic errors**, gồm entity initializer/symbol/type/ownership errors.

Fixtures và diagnostics nằm cạnh báo cáo; do lỗi thuộc module, không thể kiểm chứng runtime RFC vectors, entropy-failure propagation hay TLS handshake từ các consumer này. Không có bằng chứng trong source được tìm thấy về implementation/link provider cho `native_tls_*` ngoài declarations.

[TLS config](/Users/gengyang/Vir-3.0/stdlib/vir/tls/tls.vri:42) gọi `native_tls_ctx_set_verify` nhưng bỏ return code và không kiểm context null; thêm một call không chứng minh peer/hostname verification fail closed. Original AC còn yêu cầu bad-chain/wrong-host/expired/missing-backend controls, X.509 gating, unsafe-crypto isolation, secret lifetime/concurrency và target-specific negatives. Các mục đó chưa được RPT-0051 đánh giá đủ. Registry TLS tự ghi compile BLOCKED, trái claim REPORT compile sạch.

Không kết luận đã chứng minh exploit TLS thực tế; kết luận là chưa compile/link/run được và security closure thiếu bằng chứng.

### 18. STLB-ISS-0046 — Password storage: REOPEN, P1/P2

Existing eight password controls đều PASS. Edge probe thêm bốn trường hợp **tất cả chưa reject/upgrade đúng** ở O0–O3:

1. `_parse_int_bytes` nhân/cộng không kiểm overflow. Chuỗi iteration **18446744073709552616 = 2^64 + 1000** wrap thành 1000; encoded record ngoài policy không bị reject và xác thực thành công với digest PBKDF2-1000 đúng. Digest đối chứng được tạo độc lập bằng Node `crypto.pbkdf2Sync`, không phải round-trip cùng implementation.
2. Verify nhận salt **66 bytes**, trong khi hash-policy khai báo tối đa **64**; verify chỉ kiểm minimum và even-length.
3. `passwordNeedsRehash` trả **false** cho salt 8 bytes với strict policy đòi 32, nếu iterations đủ. Nó chỉ xét iterations/algorithm.
4. `PasswordPolicy.keyLength=1` vẫn được nhận, silently derive 32 bytes. Đây là validation/API contract gap, không phải bằng chứng key thực bị hạ xuống 1 byte.

[Parsing/limits](/Users/gengyang/Vir-3.0/stdlib/vir/crypto/password.vri:138), [verify](/Users/gengyang/Vir-3.0/stdlib/vir/crypto/password.vri:432), [rehash](/Users/gengyang/Vir-3.0/stdlib/vir/crypto/password.vri:483). Ngoài ra sensitive scratch buffers được `free` nhưng không zeroize; RNG-failure injection và một bộ known-answer vectors chưa có trong test dùng đóng. Cần checked decimal parsing, bounds trước allocation/KDF, validate đầy đủ policy/record và upgrade semantics.

### 19. STLB-ISS-0057 — Image/PNG: REOPEN, P2

Existing image core/draw/PNG suites đều PASS. Nhưng [pngEdges.vri](/Users/gengyang/Vir-3.0/docs/evidence/acceptance-2026-11-12/closed-issue-audit/fixtures/pngEdges.vri) tạo PNG 1x1 hợp lệ rồi sửa, tính lại CRC đúng:

- `IEND` có payload một byte vẫn được nhận.
- Unknown ancillary chunk trước `IHDR` vẫn được nhận.

Hai trường hợp đều `isFailure=false` ở O0–O3. [Parser](/Users/gengyang/Vir-3.0/stdlib/vir/image/png.vri:1004) chỉ đặt `hasIend=true`, không kiểm zero length; không bắt buộc IHDR là chunk đầu. Các yêu cầu này có trong [PNG §11.2](https://www.w3.org/TR/png-3/#11Critical-chunks). Vì AC gốc yêu cầu order checks/malformed-input fail-closed, hiện chưa thể giữ CLOSED chỉ nhờ round-trip controls.

Đường inflate còn nhận output allowance `expectedScanlines + 1024` và chỉ reject khi shorter, chưa enforce exact decompressed length. Đây là source gap cần negative fixture tiếp; chưa gọi là memory corruption đã tái hiện.

### 20. STLB-ISS-0058 — Font: REOPEN, P2; ghi nhận bốn lỗi cũ đã sửa

**OBSERVED:** `test_font_text` PASS; chạy lại white-box `fontEdgeAudit.vri` cũ cho **0 failures**: truncated glyph rejection, composite point attachment, affine off-diagonals và implied vertex của all-off-curve contour hiện đều qua. Không lặp lại các lỗi cũ như thể vẫn tồn tại.

**CONFIRMED remaining hardcode:** [raster.vri](/Users/gengyang/Vir-3.0/stdlib/vir/font/raster.vri:112) reject >4096 points; composite dùng `maxCap=4096`, `maxContours=256`, depth >8. Không có resource-policy input/profile gắn với các cap này; AC đã tick rõ “no arbitrary fixed glyph/table/point cap”. Dynamic growth/checked allocation hoặc một policy limit được chuẩn hóa và kiểm chứng vẫn thiếu.

Tests còn dựa vào font hệ thống macOS. Pinned independent raster/metrics fixtures với license/hash, source-cluster mapping, unsupported shaping/bidi outcome, cache/lifetime/concurrency matrix chưa có evidence tương xứng trong RPT-0050. Không coi screenshot/text đọc được là thay thế những AC đó.

### 21. STLB-ISS-0059 — GPU public naming/UFCS: REOPEN, P2

**OBSERVED:** sáu UFCS hardware gates PASS. Không có bằng chứng wrapper runtime bị hỏng trong phạm vi finite tested inputs.

**CONFIRMED convention gap:** API method mới vẫn có public parameters `host_data`, `dst_offset`, `src_offset`, `output_buf`, `stride_bytes` trong [GpuBuffer](/Users/gengyang/Vir-3.0/stdlib/vir/gpu/gpu.vri:59). `VIR-SPC-0020` áp dụng camelCase cho public parameters, không chỉ tên method. Không thể gọi source mới “100% naming compliance” bằng registry-only naming check.

Các legacy procedural symbols được ISSUE cho phép giữ compatibility, nên không coi toàn bộ tên cũ là bug mới. Cần sửa canonical new parameters/fields phù hợp phạm vi, cập nhật docs/registry và chạy source-aware naming plus parity gates. Downstream Gemma integration/outputs không chạy lại trong audit này.

## Blocker chung và ranh giới các hằng số

- **Version/provenance:** `compiler/version.json` và binary vẫn `2026.2.32`, `last_completed_issue=VIRC-ISS-0100`; các REPORT 11/11 của 0063/0072/0004 xác nhận sửa compiler nhưng chưa kèm completion bump evidence theo [VERSIONING.md](/Users/gengyang/Vir-3.0/compiler/VERSIONING.md:17). Sync/version consistency checks PASS chỉ chứng minh metadata nhất quán nội bộ. Chưa xác minh newest official tag trong audit này; không tự suy ra số patch cần bump và không thay metadata.
- **Stale artifact gate:** Windows gate dùng `bin/virc.exe` nếu file đã tồn tại và hardcode expected version 2026.2.32. Hash local file đó **4c370100…**, installed Windows **8b319812…**, fresh build **43ffec10…**. Khác hash không tự chứng minh corruption; nó chứng minh version string và file existence không xác định source provenance. Gate có thể kiểm một stale artifact rất chính xác thay vì kiểm source hiện tại.
- **Required runner availability:** chưa có native FreeBSD x64/ARM64 và Windows ARM64. Báo BLOCKED và giữ closure gate không thành công; không đổi label runner absence thành PASS.
- **Coverage:** naming ≠ maturity ≠ API behavior ≠ security. `paper validate` ≠ executed acceptance. Tensor integer example ≠ fused-rounding/general SIMD matrix. Binary64 storage test trên integer-valued inputs ≠ arbitrary IEEE-754 conversion.
- **Hardcode thực sự chưa đạt:** font 4096/256/8 không có policy; SLP two-lane integer aux không derive metadata; gate version/artifact baseline cố định. **Không gộp nhầm** các constant có căn cứ vào lỗi: Q8 block 40 bytes, uint32 transport bound 4294967295 và F2Dot14 denominator 16384 là format/ABI constants; host-page 16384 là profile Apple Silicon đã công bố, cần scope đúng target.

## Các kiểm chứng đã thực thi

- `./run_tests.sh 3`: **102 PASS / 0 FAIL**, exit **0**. Bao gồm module/dependency hygiene, backend convergence, native compiler ingestion và những stdlib controls trong script.
- `./run_tests.sh 11`: **78/0**, exit **0**.
- `./run_tests.sh 14`: **46/0**, exit **0**.
- `./run_tests.sh 21`: **29/0**, exit **0**.
- `bash tests/test_fma_single_rounding_gate.sh`: exit **0**, nhưng oracle không phân biệt fused với unfused; xem mục 0036.
- `bash tests/freebsd_conformance/test_freebsd_conformance_gates.sh`: exit **0** với native BLOCKED — kết quả false-green được giữ nguyên làm evidence.
- `bash tests/test_registry_naming_gate.sh`: 62 files + seeded naming checks PASS; invalid-maturity seed cũng exit **0**, chứng minh thiếu schema gate.
- Native `vir-test` mới build: MEM-LOOP **2/0/0**, blocked-only **0/0/1 exit 0** trên macOS và Windows. Windows positive controls với installed compiler **2/0/0**; với fresh compiler không explicit sysroot **0/2/0**, E2120.
- Password baseline eight controls PASS; selector/default-scope/password/PNG edge probes O0–O3 như mô tả. Rejection control `defaultType` trả **E3007** đúng.
- Image core, drawing, PNG, font suites O0 PASS; font edge audit cũ **0 failures**.
- Hardware Metal: f32 nine-gate matrix, binary64 shape/zero-copy/bounds/lifecycle suite, UFCS six-gate suite O0 PASS. Hardware NaN probe xác nhận lỗi conversion.
- Hardware Vulkan Windows: physical control PASS, injected submission với normal mappings báo success sai, probe exit **1**.
- Fresh Windows compiler build thành công, version/hash xác nhận, native file I/O compile/run O0–O3 **0/0**. Selector ambiguity và default-scope behavior tái hiện cả O0–O3.
- `python3 tools/sync_virc.py --check`: exit **0**, canonical/generated identical.
- `python3 tools/bump_virc_version.py --check`: exit **0**, metadata synchronized; đây không phải issue-completion ledger audit.
- `./paper registry --check`: exit **0**. `./paper validate`: **585 production / 3 example papers**, exit **0**.

Các Python commands trên là existing maintenance/registry workflows chưa có native equivalent cho đúng chức năng đó. Contract execution, memory filters và helper builds dùng native verification stack.

## Tái lập và giới hạn

Mọi repro mới là `.vri` có registry riêng tại `fixtures/module.list`. Ví dụ:

```sh
cd /Users/gengyang/Vir-3.0
./bin/virc docs/evidence/acceptance-2026-11-12/closed-issue-audit/fixtures/selectorAmbiguity.vri -O0 -o /tmp/selector-audit
codesign -s - -f /tmp/selector-audit
/tmp/selector-audit
```

Negative selector hiện compile exit 0/in 0 là defect, không phải test PASS. Những edge probes in kết quả `..._REJECTED=false`/`..._NEEDS_REHASH=false`; process exit 0 của probe là hoàn tất quan sát, không được đổi thành acceptance success. Các suite có kết luận PASS/FAIL riêng đã được giữ nguyên exit/totals.

Windows script tái lập nằm ở `verify-windows.ps1` và `diagnose-windows.ps1`; current isolated remote root là `C:/Users/virtest/AppData/Local/Temp/vir-closed-audit-20261112`. Không thay installed compiler. Remote logs đã thu về `logs/`.

Không chạy lại toàn bộ `run_tests.sh min/full` trên fresh Windows build, không có native FreeBSD/Windows ARM64 execution, chưa lặp toàn bộ GPU suites ở mọi optimization level, chưa chạy Gemma inference/paired performance hoặc fuzz campaign. Vì vậy báo cáo không tuyên bố toàn compiler/stdlb hay 917 Windows tests đã đạt. Từng kết luận ở trên phân biệt lỗi đã xác nhận, source gap và scope chưa verified.

Thứ tự xử lý đề xuất: (1) fail-closed Vulkan, password/security modules, FreeBSD capability; (2) selector và Windows sysroot/runner accounting/provenance; (3) PNG/font limits và IEEE-754 GPU conversion; (4) complete inventories/SIMD/spec/naming evidence, rồi đánh giá lại từng AC gốc trước khi đóng.
