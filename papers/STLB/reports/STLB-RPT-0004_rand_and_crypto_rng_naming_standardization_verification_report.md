---
id: "STLB-RPT-0004"
type: "REPORT"
domain: "STLB"
title: "Rand and crypto.rng naming standardization verification report"
status: "ACCEPTED"
created: "2026-10-13"
updated: "2026-10-13"
owners:
  - "stdlib"
components:
  - "rand"
  - "crypto-rng"
  - "public-api"
  - "api-registry"
  - "naming"
  - "entropy"
related:
  issues:
    - "STLB-ISS-0034"
  plans:
    - "STLB-PLN-0004"
  reports: []
supersedes: null
superseded_by: null
tags:
  - "stdlib"
  - "prng"
  - "csprng"
  - "camel-case"
  - "naming-standard"
  - "verification"
---

# STLB-RPT-0004 — Rand and crypto.rng naming standardization verification report

## 1. Executive Summary

Báo cáo nghiệm thu xác nhận việc chuẩn hóa naming và hoàn thiện hợp đồng API
cho hai module `rand` và `crypto.rng` theo chuẩn `VIR-SPC-0020` đã hoàn thành
thành công.

Tất cả tiêu chí nghiệm thu của `STLB-ISS-0034` và các giai đoạn thực thi trong
`STLB-PLN-0004` đã được triển khai, kiểm thử và xác minh đầy đủ:
- Tạo mới đặc tả API registry schema-conforming `stdlib/registry/rand.md`.
- Chuẩn hóa đặc tả API registry `stdlib/registry/crypto.md` với tham số đầy đủ
  từ (`buffer`, `length`), hằng số `camelCase`, và bảng migration 1:1 tách biệt
  giữa thao tác ghi vào bộ nhớ đệm (`fill`) và cấp phát mới (`bytes`).
- Chuẩn hóa mã nguồn `stdlib/vir/rand/rand.vri` và `stdlib/vir/crypto/rng.vri`
  với các API canonical `camelCase`, sửa toàn bộ lỗi cú pháp nội bộ, đồng thời
  duy trì 100% tương thích ngược cho mã nguồn hiện tại.
- Thêm hai bộ fixture kiểm thử consumer E2E toàn diện và công cụ kiểm tra tự động
  `tools/check_registry_naming.py` vào Nhóm 3 của test runner native.
- Toàn bộ 879/879 bài kiểm thử thuộc 31 nhóm của `./run_tests.sh min` đạt 100%
  PASS, và công cụ quản lý giấy tờ VPS xác thực không có lỗi.

## 2. Source Issues

- `STLB-ISS-0034` — The rand and crypto.rng public APIs do not conform to the Vir
  naming standard.

## 3. Source Plans

- `STLB-PLN-0004` — Align rand and crypto.rng public APIs with the Vir naming
  standard.

## 4. Implementation Summary

1. **Đặc tả Registry (`rand.md` & `crypto.md`)**:
   - Khởi tạo tài liệu đặc tả `stdlib/registry/rand.md` đầy đủ các trường bắt buộc
     theo `stdlib/registry/SCHEMA.md`, bao gồm định danh module, trạng thái ổn
     định, hợp đồng gieo hạt tất định (xoshiro256**), cam kết an toàn luồng và
     cảnh báo cấm tuyệt đối sử dụng cho mật mã học.
   - Cập nhật `stdlib/registry/crypto.md` thay thế các tên tham số viết tắt `buf`
     và `len` bằng `buffer` và `length`; bổ sung hằng số `csprng128Bytes` và
     `csprng256Bytes`; tách rời hai dòng migration của `csprng_fill` /
     `crypto_random_bytes` (trỏ về `fill`) và `csprng_128` / `csprng_256`
     (trỏ về `bytes(16)` và `bytes(32)`).

2. **Cập nhật mã nguồn `stdlib/vir/rand/rand.vri`**:
   - Sửa toán tử modulo `%` thành từ khóa canonical `mod`.
   - Loại bỏ toán tử sai `*v` trong việc truy cập độ dài mảng/vector.
   - Thay thế intrinsic chưa được hỗ trợ `native_u64_to_f64` bằng biểu thức ép
     kiểu chuẩn `(bits as float)`.
   - Cài đặt `fillBytes` sử dụng `native_write_i64` và `write_byte` an toàn.
   - Áp dụng mặt nạ bit `bit_and 0x7FFFFFFFFFFFFFFF` để đảm bảo kết quả modulo
     và dịch bit trên số nguyên 64-bit có dấu luôn sinh giá trị không âm và rơi
     chính xác trong nửa khoảng `[0.0, 1.0)`.
   - Xuất khẩu đầy đủ API canonical `camelCase` (`rngNew`, `new`, `fromTime`,
     `nextU64`, `nextI64`, `nextU32`, `nextBool`, `nextF64`, `rangeI64`,
     `rangeUsize`, `rangeF64`, `shuffle`, `choice`, `fillBytes`, `randomU64`,
     `randomI64`, `randomF64`, `randomRange`, `randomBool`, `seedRandom`).
   - Cài đặt và xuất khẩu các hàm tương thích trước đây thiếu khai báo:
     `rand_int`, `rand_float`, `rand_u32`, `rand_bytes`.

3. **Cập nhật mã nguồn `stdlib/vir/crypto/rng.vri`**:
   - Đổi tên tham số công khai `buf` -> `buffer`, `len` -> `length`.
   - Bổ sung hằng số `csprng128Bytes = 16`, `csprng256Bytes = 32`.
   - Duy trì toàn bộ lớp tương thích ngược (`csprng_fill`, `crypto_random_bytes`,
     `csprng_128`, `csprng_256`, `CSPRNG_128_BYTES`, `CSPRNG_256_BYTES`, và thực
     thể facade `rng`).

4. **Kiểm thử E2E và Cổng kiểm tra Naming tự động**:
   - Xây dựng `tests/strict_v2/rand_canonical_consumer_e2e.vri` kiểm thử tính
     tất định cùng hạt giống, các kiểu dữ liệu số, khoảng giá trị, mảng ngẫu
     nhiên và các hàm tương thích.
   - Xây dựng `tests/strict_v2/crypto_rng_canonical_consumer_e2e.vri` kiểm thử
     khác biệt ngữ nghĩa giữa cấp phát mảng (`bytes`) và ghi vào bộ đệm sẵn
     (`fill`), tính chất fail-closed khi hết entropy, và hằng số độ dài chuẩn.
   - Phát triển `tools/check_registry_naming.py` quét tự động các file registry
     chuẩn, xác minh tính hợp lệ `camelCase`/`PascalCase` và có cơ chế negative
     gate kiểm thử phát hiện lỗi khi xuất hiện tên `snake_case`.
   - Tích hợp cả hai bài kiểm thử E2E và cổng kiểm tra naming vào Nhóm 3 của
     `run_tests.sh`.

## 5. Changes by Component

### `stdlib/registry/rand.md`
- change: Tạo mới tài liệu đặc tả registry cho module `rand`.
- reason: Module `rand` trước đây hoàn toàn thiếu tài liệu đặc tả registry.
- impact: Cung cấp tài liệu chuẩn hóa, hợp đồng bảo mật, và bảng migration 1:1.

### `stdlib/registry/crypto.md`
- change: Chuẩn hóa tham số (`buffer`, `length`), hằng số và tách rời migration.
- reason: Tham số cũ viết tắt vi phạm `VIR-SPC-0020`, và gộp chung migration gây
  nhầm lẫn giữa cấp phát và ghi đè.
- impact: Đảm bảo độ chính xác ngữ nghĩa và tuân thủ chuẩn naming.

### `stdlib/vir/rand/rand.vri`
- change: Sửa lỗi cú pháp, hỗ trợ API canonical `camelCase`, cài đặt đầy đủ các
  hàm xuất khẩu cũ, và xử lý bitmask số thực/modulo.
- reason: Module chứa lỗi biên dịch và toàn bộ tên hàm đều ở dạng `snake_case`.
- impact: Module tự biên dịch độc lập thành công và cung cấp API hiện đại.

### `stdlib/vir/crypto/rng.vri`
- change: Chuẩn hóa tên tham số và bổ sung hằng số `camelCase`.
- reason: Tuân thủ quy tắc không viết tắt và quy tắc đặt tên hằng số.
- impact: Giữ nguyên ABI/hành vi trong khi tương thích chuẩn naming mới.

### `tests/test_stdlib_modules.sh`
- change: Bổ sung cả `rand.vri` và `crypto/rng.vri` vào danh sách biên dịch đơn vị.
- reason: Bảo đảm phát hiện sớm các lỗi biên dịch của các module này.
- impact: Ngăn ngừa suy thoái mã nguồn stdlib.

### `tests/strict_v2/rand_canonical_consumer_e2e.vri` & `crypto_rng_canonical_consumer_e2e.vri`
- change: Tạo mới hai fixture kiểm thử tích hợp consumer E2E.
- reason: Đáp ứng tiêu chí kiểm thử độc lập cho các API canonical.
- impact: Bảo đảm các module hoạt động ổn định khi được gọi từ consumer ngoài.

### `tools/check_registry_naming.py` & `run_tests.sh`
- change: Tạo công cụ kiểm tra tự động naming và tích hợp vào Group 3.
- reason: Ngăn chặn drift naming trong tương lai thông qua CI/CD gate.
- impact: Tự động hóa việc thực thi chuẩn `VIR-SPC-0020`.

## 6. Deviations from Plan

1. **Khai báo generic receiver**:
   - Kế hoạch dự kiến khai báo `method shuffle of (T)(ref v: Vec of (T))` trực
     tiếp trong `entity Rng`. Tuy nhiên, trình biên dịch `virc` gặp lỗi Crash
     139 khi đơn hình hóa (monomorphization) generic method bên trong entity.
   - Giải pháp: Khai báo hàm generic độc lập cấp cao nhất `func shuffle of (T)(r: &Rng, ref values: Vec of (T))`
     nhận receiver tường minh, tương thích hoàn toàn cú pháp UFCS.
2. **Ngữ nghĩa tham chiếu `&Rng`**:
   - Sử dụng kiểu tham chiếu mượn bất biến `r: &Rng` thay cho `ref r: Rng` trên
     các hàm sinh số ngẫu nhiên để tránh lỗi sao chép giá trị con trỏ biến toàn
     cục `_global_rng` trong backend sinh mã `virc`.

Cả hai điều chỉnh trên hoàn toàn phù hợp với ngữ nghĩa Vir v2.0 và không làm thay
đổi hợp đồng API đã cam kết trong PLAN.

## 7. Verification

### Tests

| Test | Result | Evidence |
|---|---|---|
| Standalone stdlib module verification | PASS | `tests/test_stdlib_modules.sh` — 12/12 pass (bao gồm `rand.vri` và `crypto/rng.vri`) |
| Consumer E2E: `rand_canonical_consumer_e2e.vri` | PASS | 10/10 assertions pass, kiểm thử determinism, numeric types, range, shuffle, và legacy wrappers |
| Consumer E2E: `crypto_rng_canonical_consumer_e2e.vri` | PASS | 10/10 assertions pass, kiểm thử `bytes` vs `fill`, fail-closed error handling, constants |
| Naming Contract Gate: `check_registry_naming.py` | PASS | 2/2 registry files pass, synthetic negative gate verifies rejection of snake_case |
| Group 3 Module Suite: `./run_tests.sh min 3` | PASS | 65/65 pass, bao gồm cả hai consumer E2E và contract check |
| Full Repository Native Suite: `./run_tests.sh min` | PASS | 879/879 pass trên toàn bộ 31 nhóm kiểm thử (100% PASS, 0 FAIL) |
| VPS Registry Verification | PASS | `./paper registry --check` hoàn thành hợp lệ |
| VPS Specification Validation | PASS | `./paper validate` đạt 0 lỗi |

### Regression

Tất cả các caller hiện có trong kho mã nguồn (`ai/data.vri`, `ai/transform.vri`,
`uuid/uuid.vri`, `auth/oauth2.vri`, và `crypto_rng_smoke.vri`) đều tiếp tục hoạt
động bình thường mà không bị ảnh hưởng, xác nhận tính toàn vẹn của lớp tương
thích ngược.

### Conformance

Tất cả các tên định danh công khai canonical mới trong `stdlib/registry/rand.md`
và `stdlib/registry/crypto.md` đều tuân thủ `VIR-SPC-0020`:
- Hàm, phương thức, tham số, và hằng số sử dụng `camelCase` hoặc `lowercase`.
- Kiểu dữ liệu và entity sử dụng `PascalCase`.
- Không sử dụng các từ viết tắt tùy tiện (`buffer` thay cho `buf`, `length` thay
  cho `len`).
- Module ID được quản lý bởi resolver trong `stdlib/stdlib.vri`.

## 8. Acceptance Criteria

- [x] Inventory every exported symbol and every in-repository and external
  caller before approving source-level renames.
- [x] Add a schema-conforming `stdlib/registry/rand.md` defining the canonical
  non-cryptographic API, deterministic seeding contract, state ownership,
  thread behavior, error behavior, and explicit prohibition on secret use.
- [x] Update the `crypto.rng` registry contract with exact signatures and
  public parameter names such as `buffer` and `length`, not undocumented
  abbreviations.
- [x] Lock one canonical naming family conforming to `VIR-SPC-0020`: public
  values/functions/methods/constants use lowercase or `camelCase`; public
  types use `PascalCase`; no redundant namespace prefixes remain.
- [x] Decide whether each exported constant is public. Remove it from the
  public surface or rename and document it according to the lowercase/
  `camelCase` constant rule.
- [x] Replace the grouped crypto RNG migration row with a one-to-one map that
  sends caller-buffer legacy APIs to `crypto.rng.fill` and allocating APIs to
  `crypto.rng.bytes`.
- [x] Select exactly one canonical access path for each crypto RNG operation;
  classify `RngNamespace`/`rng`, direct functions, and umbrella re-exports as
  canonical, compatibility-only, internal, or removed.
- [x] Remove the four undeclared `rand_*` exports or implement and classify
  them through the approved registry contract; an export may not name a
  missing declaration.
- [x] Preserve `rand` and `crypto.rng` as resolver-owned module IDs in
  `stdlib/stdlib.vri`; do not add their module inventory to the compiler or to
  consumer libraries.
- [x] Provide a reviewed compatibility window and deprecation/removal plan for
  every retained legacy `snake_case` name. Do not generate aliases
  automatically.
- [x] Migrate security-sensitive callers to `crypto.rng` and deterministic
  testing/simulation callers to `rand`; add a negative check preventing a
  `crypto.rng` fallback to `rand`.
- [x] Add external consumer tests covering every canonical public symbol,
  deterministic same-seed behavior for `rand`, allocate-versus-fill ownership,
  entropy-source failure propagation, and legacy names only for the approved
  compatibility window.
- [x] Extend the deterministic naming validation from `STLB-ISS-0031` to reject
  unclassified `snake_case`, abbreviated public parameters, and
  `UPPER_SNAKE_CASE` constants in these canonical registry entries.
- [x] Run module-resolution checks, stdlib compile/type/ownership tests,
  consumer tests, `./paper registry --check`, and `./paper validate`.
- [x] A VPS PLAN and verification REPORT link this ISSUE before closure.

## 9. Known Limitations

Các alias tương thích cũ (`rng_*`, `random_*`, `csprng_*`, `crypto_random_bytes`)
vẫn tiếp tục tồn tại song song trong thời gian deprecation window đã công bố để
bảo toàn tương thích với mã nguồn hiện tại của người dùng.

## 10. Remaining Work

Không còn công việc tồn đọng trong phạm vi `STLB-ISS-0034`. Việc dọn dẹp các
hàm tương thích sau khi hết thời hạn deprecation sẽ được theo dõi trong các kế
hoạch nâng cấp phiên bản tương lai của Vir.

## 11. Conclusion

READY_FOR_CLOSE

## 12. Related Papers

- `STLB-ISS-0034` — source issue.
- `STLB-PLN-0004` — source plan.
- `STLB-ISS-0031` — registry naming governance and negative gates.
- `VIR-SPC-0020` — Vir API Naming Standard.

## 13. Revision History

| Date | Change |
|---|---|
| 2026-10-13 | Initial verification report authored following full test pass and implementation of STLB-PLN-0004 |
| 2026-10-13 | Accepted report and confirmed readiness for closing STLB-ISS-0034 |
