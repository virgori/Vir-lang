---
id: "VIRC-ISS-0086"
type: "ISSUE"
domain: "VIRC"
title: "Optimized cast consumer traps on literal-zero Result provider while runtime-zero control succeeds"
status: "CLOSED"
severity: "S1"
priority: "P1"
created: "2026-10-22"
updated: "2026-10-25"
owners:
  - "compiler"
components:
  - "optimization"
  - "payload-enum"
  - "indirect-call"
  - "macos-arm64"
related:
  issues: []
  plans:
    - "VIRC-PLN-0073"
  reports:
    - "VIRC-RPT-0088"
supersedes: null
superseded_by: null
tags:
  - "o2"
  - "o3"
  - "sigtrap"
  - "result-success-zero"
  - "iching-consumer"
---

# VIRC-ISS-0086 — Optimized cast consumer traps on literal-zero Result provider while runtime-zero control succeeds

## 1. Summary

CONFIRMED: test consumer CSPRNG của Iching-vir chạy đúng ở O0/O1 nhưng nhận
SIGTRAP ở O2/O3 khi mock callback trả literal `Result.Success(0)`. Đổi callback
sang trả giá trị 0 lấy từ biến global runtime làm cùng suite chạy đúng ở cả
bốn mức tối ưu. Đây là defect có phạm vi consumer đã tái hiện; chưa chứng minh
mọi callback `Result.Success(0)` đều lỗi và chưa xác định optimizer/backend pass
là root cause.

## 2. Context

- Tái hiện ngày 2026-10-22, target `macos-arm64`.
- Vir checkout: `/Users/gengyang/Vir-3.0`, HEAD
  `37ba196ea26e607b1b6042fd4943f5171d60fc9d`, có nhiều thay đổi chưa commit.
  Không suy ra binary đang chạy chứa toàn bộ thay đổi trong working tree.
- Binary `bin/virc`: `2026.2.19 (self-hosted)`.
- SHA-256 binary:
  `707a4128b0737e3525b210c5e27a95a7a06b87d543396056738453c0a24524db`.
- Consumer checkout: `/Users/gengyang/Desktop/Repo/iching-vir`, HEAD quan sát
  `e5098ff20b40b284fa482523fce654269957d96b`; dùng các file working tree nêu dưới.
- SHA-256 `tests/test_cast_csprng.vri`:
  `05f12ca2335f16d8614b25e12f5e963db8da28a8d8ec52214fdf1b074cf51b7b`.
- SHA-256 `libiching/cast/prng.vri`:
  `332682b3254b4373ebfa78b53a2593ca84691cae7ca8e9de6c87bc7e7cc135f5`.
- Contract: `VIR-SPC-0017` §§8.2–8.4 về payload enum construction/destructuring;
  phần function values và error propagation. Payload số 0 là giá trị Success
  hợp lệ, không phải Failure hoặc null enum.

## 3. Expected Behavior

`Result.Success(0)` qua callback/trampoline được destructure thành `Success`
với payload 0. Consumer không đi vào nhánh Failure, không trap và có cùng
observable behavior ở O0–O3. Dữ liệu CSPRNG có thể bằng 0; không được coi 0 là
lỗi nguồn entropy hoặc dùng sentinel để bỏ qua ca hợp lệ.

## 4. Actual Behavior

Với application fixture tạo theo §5:

- O0: compile 0, run 0, in dòng `PASS: SHA-256 vectors, fresh CSPRNG, ...`.
- O1: compile 0, run 0, in cùng dòng PASS.
- O2: compile 0, run shell exit 133, không in dòng PASS.
- O3: compile 0, run shell exit 133, không in dòng PASS.

Exit 133 là `128 + SIGTRAP(5)`; quan sát bằng subprocess ở phiên fix trước là
return code `-5`. Một diagnostic variant có checkpoints chạy qua các lần gọi
provider đếm 1/2/3 rồi dừng tại assertion gọi zero provider. Chưa có stack/IR
trace chứng minh chính xác instruction hoặc pass gây lỗi.

## 5. Reproduction

Từ consumer checkout có các file/hash tại §2:

```sh
cd /Users/gengyang/Desktop/Repo/iching-vir
sed -e '/^var providerWord = 0$/d' \
    -e 's/out Result.Success(providerWord)/out Result.Success(0)/' \
    tests/test_cast_csprng.vri > /tmp/iching_literal_zero.vri

for opt in 0 1 2 3; do
    /Users/gengyang/Vir-3.0/bin/virc -O$opt /tmp/iching_literal_zero.vri \
        -o /tmp/iching_literal_zero_O$opt
    /tmp/iching_literal_zero_O$opt
    echo "O$opt run exit: $?"
done
```

SHA-256 fixture sinh ra trong phiên:
`42393ac94dadcce61d1377043debe204bd179f8501ce968b84eef9fd52d72ae1`.
Bản trong phiên ở `/private/tmp/vir-iching-issues/application_zero.vri`;
compile/run logs ở `app_zero_O0` đến `app_zero_O3` trong cùng thư mục.
Recipe và hashes ở trên là evidence có thể tái tạo khi các artifact `/tmp`
không còn. Fixture này còn phụ thuộc application modules; chưa phải repro
standalone tối thiểu.

Đối chứng giữ nguyên file hiện tại:

```sh
/Users/gengyang/Vir-3.0/bin/virc -O2 tests/test_cast_csprng.vri -o /tmp/runtime_zero_O2
/tmp/runtime_zero_O2
/Users/gengyang/Vir-3.0/bin/virc -O3 tests/test_cast_csprng.vri -o /tmp/runtime_zero_O3
/tmp/runtime_zero_O3
```

Callback đối chứng có global `var providerWord = 0` và trả
`Result.Success(providerWord)`. Assertion vẫn yêu cầu kết quả đúng bằng 0;
workaround không bỏ test zero, không đổi zero thành sentinel hoặc nonzero.

## 6. Evidence

- CONFIRMED: application recipe literal-zero tái hiện O0/O1 pass, O2/O3 trap.
- CONFIRMED: runtime-zero control của cùng suite pass O0–O3 trong phiên fix;
  O2/O3 được kiểm tra lại khi mở paper.
- OBSERVED: diagnostic variant dừng tại lời gọi zero-provider assertion sau
  khi các callback payload nonzero đã qua.
- CONFIRMED: một standalone control chỉ import `Result`, truyền zero provider
  qua trampoline, rồi destructure payload, pass ở cả O0–O3.
- CONFIRMED: standalone control thêm context entity, XOR, callbacks đếm và
  assertion helper cũng pass ở O0–O3. Vì vậy không được tổng quát hóa lỗi thành
  mọi Result-zero return hoặc mọi higher-order callback.

## 7. Scope

### Affected

- Optimized native compilation của consumer reproduction ở §5.
- Tổ hợp payload enum, callback invocation, surrounding application/module graph.

### Not affected / Unknown

- Controls standalone nhỏ hơn chưa tái hiện.
- OS CSPRNG không được chứng minh có lỗi; lỗi xuất hiện với injected provider.
- Chưa kiểm tra target khác, binary mới hơn hoặc rebuild từ canonical sources.
- Chưa phân biệt nguyên nhân ở optimization, enum lowering, indirect-call ABI,
  module identity, register allocation hoặc native emission.

## 8. Impact

Valid successful payload có thể làm optimized application trap dù O0/O1 pass.
Điều này ngăn dùng O2/O3 đáng tin cậy cho consumer bị ảnh hưởng. Runtime-zero
workaround giúp suite tiếp tục nhưng không thay thế compiler fix. Severity S1
phản ánh runtime correctness failure; priority P1 là ưu tiên điều tra tiếp.

## 9. Preliminary Analysis

- CONFIRMED: cùng binary và module tree có khác biệt hành vi theo mức tối ưu.
- OBSERVED: thay literal zero bằng runtime-valued zero làm failure biến mất.
- HYPOTHESIS: constant handling tương tác với callback/enum lowering hoặc
  surrounding graph/code generation. Chưa có bằng chứng quy trách nhiệm cho
  một pass cụ thể hoặc khẳng định zero bị decode thành Failure.
- NOT_VERIFIED: reduced standalone reproducer hoặc root-cause fix.
- NOT_VERIFIED: tồn tại lỗi tương tự với enum khác, Failure payload hoặc nonzero.

## 10. Acceptance Criteria

- [ ] Rút gọn ca lỗi, giữ một regression fixture bền vững trong repo Vir.
- [ ] Fixture literal-zero và runtime-zero đều chạy đúng ở O0–O3.
- [ ] Success payload 0, nonzero và Failure giữ đúng variant/payload qua
  direct call, callback và trampoline; error-path negative controls vẫn đúng.
- [ ] Xác minh và ghi nhận pass/instruction chịu trách nhiệm bằng IR hoặc trace.
- [ ] Đưa fixture vào native runner/manifest đang được thực thi.
- [ ] Không bỏ zero input hoặc giảm mức tối ưu để tuyên bố compiler đã được sửa.
- [ ] Report sửa lỗi phân biệt backend/phiên bản đã và chưa kiểm tra, thực hiện
  compiler version gate nếu có thay đổi implementation compiler.

## 11. Related Papers

### Issues

Chưa tìm thấy ISSUE trùng chính xác. Các ISSUE về Result enum lowering hoặc
ownership không được coi là cùng root cause khi chưa có trace chứng minh.

### Plans

Chưa có PLAN; ISSUE vẫn OPEN.

### Reports

Chưa có REPORT sửa lỗi compiler.

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-22 | Mở ISSUE với application repro O0–O3, runtime-zero workaround và standalone controls không tái hiện; root cause chưa xác định. |
