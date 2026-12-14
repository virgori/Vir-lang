---
id: "STLB-ISS-0040"
type: "ISSUE"
domain: "STLB"
title: "Crypto hash SHA-256 consumer fails compilation with E3003 in hash compression loops"
status: "CLOSED"
severity: "S2"
priority: "P1"
created: "2026-10-22"
updated: "2026-10-26"
owners:
  - "stdlib"
components:
  - "crypto.hash"
  - "sha256"
  - "sha512"
  - "declaration-groups"
related:
  issues: []
  plans:
    - "STLB-PLN-0011"
  reports:
    - "STLB-RPT-0011"
supersedes: null
superseded_by: null
tags:
  - "e3003"
  - "compile-failure"
  - "iching-consumer"
---

# STLB-ISS-0040 — Crypto hash SHA-256 consumer fails compilation with E3003 in hash compression loops

## 1. Summary

CONFIRMED: consumer tối thiểu import `sha256` từ module đã đăng ký `crypto.hash`
không biên dịch được bằng binary `virc 2026.2.19` đang cài. Compiler báo bốn lỗi
`E3003` trong compression loops của SHA-256 và SHA-512, trước khi consumer có
thể kiểm tra digest. Phát hiện khi tích hợp băm câu hỏi vào `iching-vir`.

## 2. Context

- Ngày tái hiện: 2026-10-22; target `macos-arm64`.
- Checkout: `/Users/gengyang/Vir-3.0`, HEAD
  `37ba196ea26e607b1b6042fd4943f5171d60fc9d`; có nhiều thay đổi chưa commit.
  Không khẳng định binary được build từ toàn bộ working tree này.
- Binary: `bin/virc`, version `2026.2.19 (self-hosted)`.
- SHA-256 binary:
  `707a4128b0737e3525b210c5e27a95a7a06b87d543396056738453c0a24524db`.
- Registry: `stdlib/stdlib.vri`, `crypto.hash = crypto/hash.vri`.
- SHA-256 của `stdlib/vir/crypto/hash.vri` khi tái hiện:
  `7dcc52f1da34420f25dbe2a4f8789489137b6298ff0d2c8b33e61c5c24d803d0`.
- Contract: `VIR-SPC-0017` về declaration groups và mutability; public exports
  của `crypto/hash.vri`.

## 3. Expected Behavior

Consumer của `sha256([97, 98, 99], 3)` biên dịch được; digest của UTF-8 `abc`
bắt đầu bằng `0xba` và khớp SHA-256 known-answer vector đầy đủ. Mutable loop
bindings trong implementation tuân thủ declaration-group contract.

## 4. Actual Behavior

Lệnh `-O1` trả exit 1 và bốn lỗi:

```text
stdlib/vir/crypto/hash.vri:179:1 E3003 Assignment to immutable variable (declared with 'let')
stdlib/vir/crypto/hash.vri:188:1 E3003 Assignment to immutable variable (declared with 'let')
stdlib/vir/crypto/hash.vri:523:1 E3003 Assignment to immutable variable (declared with 'let')
stdlib/vir/crypto/hash.vri:531:1 E3003 Assignment to immutable variable (declared with 'let')
```

Các vị trí tương ứng assignment `i = i + 1` trong `_sha256_compress` và
`_sha512_compress`. Consumer chỉ yêu cầu SHA-256 nhưng vẫn bị lỗi ở SHA-512.

## 5. Reproduction

Tạo `hash_consumer.vri`:

```vir
import sha256 from crypto.hash

func main:
    let digest = sha256([97, 98, 99], 3)
    if digest[0] != 186 do
        out 1
    end
    out 0
end.
```

Đặt cùng `module.list` với `root = .`, rồi chạy:

```sh
/Users/gengyang/Vir-3.0/bin/virc -O1 hash_consumer.vri -o /tmp/hash_consumer
```

Fixture/log trong phiên: `/private/tmp/vir-iching-issues/hash_consumer.vri` và
`hash_O1.log`. Repro được giữ đầy đủ ở trên, không phụ thuộc vòng đời `/tmp`.

## 6. Evidence

- CONFIRMED: consumer tối thiểu tái hiện cả bốn `E3003`, compile exit 1.
- CONFIRMED: `sha256` được export từ module đã đăng ký `crypto.hash`.
- OBSERVED: compression functions bắt đầu với `let wp = alloc(...)`, sau đó
  dùng bare assignments cho `i`, `word` và các biến vòng lặp.
- OBSERVED: ứng dụng dùng implementation SHA-256 cục bộ với bindings tường
  minh để tiếp tục; 25 context-mask vectors khớp Python `hashlib` ở O1/O3.
  Đây là evidence của workaround ứng dụng, không phải stdlib đã được sửa.

## 7. Scope

### Affected

- Public `crypto.hash` consumer compilation.
- SHA-256/SHA-512 compression-loop declaration bindings.

### Not affected / Unknown

- `crypto.rng` là module khác; lỗi này không chứng minh OS entropy bị hỏng.
- Chưa kiểm tra digest stdlib ở runtime vì compile đã bị chặn.
- Chưa chạy Linux, Windows, target ISA khác hoặc binary compiler mới hơn.

## 8. Impact

Ứng dụng không dùng được public SHA-256 module qua compiler được kiểm tra.
Workaround gây code trùng lặp và chi phí xác minh. Severity S2 phản ánh lỗi
compile có phạm vi và workaround; priority P1 ưu tiên consumer crypto hiện tại.

## 9. Preliminary Analysis

- CONFIRMED: lỗi nằm trong implementation stdlib, không phải assignment ở consumer.
- HYPOTHESIS: bare declarations sau `let wp` kế thừa immutable declaration mode
  khiến loop counter không mutable. Cần xác minh binding identity và governing
  declaration contract trước khi kết luận root cause.
- NOT_VERIFIED: lỗi binding khác sau khi sửa bốn lỗi đầu.
- NOT_VERIFIED: defect chỉ ở stdlib hay có thêm lỗi semantic analysis.

## 10. Acceptance Criteria

- [x] Public SHA-256 và SHA-512 consumers biên dịch được với bindings hợp lệ.
- [x] Known-answer tests kiểm tra toàn bộ digest: empty input, ASCII, UTF-8,
  padding 55/56/63/64 byte và multi-block input.
- [x] Test liên quan chạy O0–O3 trên backend native được hỗ trợ.
- [x] Regression test được đưa vào runner/manifest đang thực thi.
- [x] Không làm yếu immutable-binding diagnostics để chỉ cho module này pass.
- [x] Report sửa lỗi ghi rõ backend/phiên bản chưa xác minh.

## 11. Related Papers

### Issues

Chưa tìm thấy ISSUE trùng chính xác. `STLB-ISS-0035` và `STLB-ISS-0036` là
các audit rộng về coverage/security gates; paper này theo dõi compile repro cụ
thể, chưa tạo quan hệ lifecycle cần liên kết đối ứng.

### Plans

- `STLB-PLN-0011`

### Reports

- `STLB-RPT-0011`

## 12. Revision History

| Date | Change |
|---|---|
| 2026-10-22 | Mở ISSUE từ lỗi gặp khi sửa Iching-vir; ghi repro, provenance và acceptance criteria. |
| 2026-10-26 | Linked STLB-PLN-0011 |
| 2026-10-26 | Approved STLB-PLN-0011 and moved to IMPLEMENTING |
| 2026-10-26 | Linked STLB-RPT-0011 |
| 2026-10-26 | Closed issue after successful verification across all optimization tiers in STLB-RPT-0011 |
