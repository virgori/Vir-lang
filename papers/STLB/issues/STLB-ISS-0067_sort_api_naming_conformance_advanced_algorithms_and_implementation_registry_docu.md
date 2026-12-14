---
id: "STLB-ISS-0067"
type: "ISSUE"
domain: "STLB"
title: "Sort API naming conformance advanced algorithms and implementation registry documentation"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-27"
updated: "2026-12-07"
owners:
  - "stdlib"
components:
  - "sort"
  - "public-api"
  - "api-registry"
  - "algorithms"
  - "regression-tests"
related:
  issues:
    - "STLB-ISS-0020"
  plans:
    - "STLB-PLN-0057"
    - "VIRC-PLN-0115"
  reports:
    - "STLB-RPT-0057"
    - "VIRC-RPT-0133"
supersedes: null
superseded_by: null
tags:
  - "naming"
  - "camelCase"
  - "sorting"
  - "selection"
  - "documentation"
---

# STLB-ISS-0067 — Sort API naming conformance advanced algorithms and implementation registry documentation

## 1. Summary

Chuẩn hóa public API của module `sort` theo `VIR-SPC-0020`, bổ sung bộ
thuật toán sắp xếp và chọn phần tử nâng cao với phạm vi nghiệm thu cụ thể,
và mô tả thuật toán cùng cách triển khai thực tế trong `stdlib/registry/sort.md`.

Hiện source còn export tên snake_case và constant UPPER_SNAKE_CASE; registry
đánh dấu một số tên camelCase là `stable` dù source chưa export các tên đó.
Các thuật toán nâng cao và contract về chọn khóa, phạm vi, bản sao, selection
chưa có đầy đủ trên public surface. ISSUE này ghi nhận công việc mới; chưa
thực hiện đổi API hay bổ sung implementation.

## 2. Context

- `stdlib/stdlib.vri:100` đăng ký `sort = sort/sort.vri`.
- `stdlib/vir/sort/sort.vri` triển khai Introsort, stable Merge sort, kiểm tra
  thứ tự, binary search và bisect trên vector generic.
- `papers/VIR/specs/VIR-SPC-0020_vir_api_naming_standard.md` là chuẩn naming
  hiện hành: lowercase/camelCase cho functions, parameters, constants và
  module segments; PascalCase cho types/variants; không thêm snake_case API.
- `stdlib/registry/SCHEMA.md` quy định API reference, stable identity,
  migration map và phân biệt `stable`, `proposed`, `planned`, `incomplete`.
- `STLB-ISS-0020` đã CLOSED với phạm vi tạo API document trước đây. ISSUE mới
  mở rộng năng lực và xử lý độ lệch hiện tại, không thay thế lịch sử đó.

## 3. Expected Behavior

1. Source, exports, consumers, registry và examples thống nhất tên chuẩn;
   không còn public API sort dùng snake_case hoặc UPPER_SNAKE_CASE.
2. Có bộ sắp xếp tổng quát, adaptive/stable, phân phối theo khóa số nguyên,
   selection/partial ordering và tiện ích dùng thực tế được nêu tại §7.
3. Registry mô tả đúng implementation đã giao: cách chọn thuật toán, invariant,
   complexity, stability, bộ nhớ, giới hạn đầu vào và hành vi lỗi.
4. Mọi API được công bố `stable` đều có exported symbol và executable consumer
   test; mọi tính năng chưa giao phải thể hiện đúng trạng thái.

## 4. Actual Behavior

- Source export `sort`, `is_sorted`, `isSorted`, `binary_search`, `bisect_left`,
  `bisect_right`, `stable_sort`, `INSERTION_THRESHOLD` (source:319–320).
- Registry liệt kê `binarySearch`, `bisectLeft`, `bisectRight`, `stableSort`,
  `insertionThreshold` là `stable`, trong khi source vẫn dùng tên cũ.
- Quicksort, Heapsort và Insertion sort là helper nội bộ của Introsort;
  Merge sort ổn định có entry point riêng. Chưa có public surface đầy đủ
  cho baseline nâng cao tại §7.
- Registry có mô tả ngắn về complexity/stability nhưng chưa mô tả đầy đủ
  luồng implementation, invariant, allocation và các trường hợp biên.
- Contract test hiện tại dùng vector 5 phần tử cho `sort`, 4 phần tử khác
  khóa cho stable sort; một số kết quả search/bisect được in bằng hằng số.

## 5. Reproduction

Kiểm tra tĩnh tại working tree ngày 2026-11-27, HEAD
`1e3ffa9253050f5cee993573e78e7bd774c392d2` (có thay đổi chưa commit;
trong đó `stdlib/registry/sort.md` đang untracked trước khi mở ISSUE):

```sh
rg -n '^sort =' stdlib/stdlib.vri
rg -n '^func |^export |^const ' stdlib/vir/sort/sort.vri
rg -n 'stable|binarySearch|stableSort|insertionThreshold' stdlib/registry/sort.md
rg -n -i 'tim.?sort|radix.?sort|counting.?sort|bucket.?sort|partial.?sort|nth.?element|quick.?select|sortBy|sort_by|topK' stdlib/vir
sed -n '25,103p' tests/spec_gap_contract/test_stdlib_sort_contract.vri
```

Các lệnh trên xác nhận surface và độ lệch tài liệu; không phải kết quả
chạy runtime hay benchmark.

## 6. Evidence

- CONFIRMED: registration, definitions và exports tồn tại ở các file trên.
- CONFIRMED: `_introsort` (source:132–150) chuyển sang Insertion sort cho
  đoạn nhỏ, Heapsort khi hết depth budget, còn lại partition rồi đệ quy;
  `sort` (source:156–160) đặt budget bằng hai lần log2 lấy phần nguyên.
- CONFIRMED: `_merge_sort` (source:287–298) chia đôi, merge và dùng Insertion
  sort cho đoạn nhỏ; `_merge` tạo vector tạm cho nửa trái.
- CONFIRMED: registry đánh dấu các tên chưa export nêu ở §4 là `stable`.
- CONFIRMED: test:59–77 chỉ kiểm tra search có kết quả hay không và in hằng
  cho index/bisect; test:81–98 không có phần tử cùng khóa để chứng minh
  stability. Các vector nhỏ không đi qua nhánh partition/merge lớn.
- OBSERVED: tìm kiếm tĩnh chỉ thấy QuickSelect trong `math/stats.vri` dưới
  dạng helper `_quickselect`, chưa phải public generic selection API của sort.
- NOT_VERIFIED: runtime correctness, hiệu năng và mức bao phủ của toàn bộ
  các suite khác trên working tree hiện tại; không chạy lại compiler/tests
  khi chỉ mở ISSUE.

## 7. Scope

### Affected

- Naming toàn bộ public sort surface, parameters, constants, exports,
  consumers và examples. Migration đích cho các tên đang tồn tại:
  `is_sorted` → `isSorted`, `binary_search` → `binarySearch`,
  `bisect_left` → `bisectLeft`, `bisect_right` → `bisectRight`,
  `stable_sort` → `stableSort`. Với `INSERTION_THRESHOLD`, quyết định
  `insertionThreshold` hay chuyển thành chi tiết nội bộ và ghi migration.
  Không tự tạo alias snake_case; phải ghi rõ ảnh hưởng breaking change.
- Baseline thuật toán cần triển khai và kiểm chứng: Introsort; Quicksort,
  Heapsort, Insertion sort và Merge sort; adaptive stable TimSort; Radix sort
  và Counting sort cho khóa nguyên; Bucket sort với miền khóa và phân phối
  được định nghĩa. Phân biệt helper/strategy với public entry point để tránh
  wrapper chỉ khác tên; mỗi thuật toán phải có đường thực thi kiểm thử được.
- Baseline tiện ích: comparator tùy chỉnh; tăng/giảm; key extractor;
  sắp xếp tại chỗ và trả bản sao; sắp xếp subrange; partial sort;
  chọn phần tử thứ n; lấy k phần tử nhỏ/lớn nhất; kiểm tra thứ tự;
  binary search, lower/upper insertion bounds và khoảng các phần tử bằng nhau.
  Đây là yêu cầu năng lực, chưa xác nhận tên/signature API mới đã tồn tại.
- Contract phải xác định range convention, index origin, quy tắc khóa bằng
  nhau, thứ tự output của selection/top-k, dữ liệu rỗng, k/n ngoài miền,
  khóa âm, overflow, miền khóa quá rộng và allocation failure. Với khóa
  float, xác định xử lý NaN/signed zero nếu hỗ trợ; nếu không, nêu rõ.
- `stdlib/registry/sort.md`: migration map, API entries, hướng dẫn lựa chọn,
  mô tả implementation và dẫn tới source/tests. Nếu tách source hoặc module,
  phải cập nhật registration/conformance theo cấu trúc thực tế.

### Not affected / Unknown

- Không sửa Vir language SPEC hoặc compiler trong công việc mở ISSUE này.
- SIMD/GPU, parallel/distributed/external-memory sorting và Unicode collation
  chuyên biệt không thuộc baseline lần này; không hứa hỗ trợ khi chưa có
  thiết kế, dependency và bằng chứng. Nếu cần, mở ISSUE liên kết riêng.
- Namespace như `numeric.radix`, `collections.heap`, `str.collation` trong
  Boundary của registry phải được kiểm tra tồn tại trước khi tiếp tục dẫn
  như dependency có sẵn; không xem prose là bằng chứng implementation.

## 8. Impact

Người dùng có thể gọi tên được công bố `stable` nhưng không có exported
symbol tương ứng, phải tự viết các thao tác selection hoặc lựa chọn thuật
toán nâng cao, và thiếu căn cứ về chi phí bộ nhớ/hiệu năng. S2 phản ánh độ
lệch public contract có workaround bằng tên hiện có; P2 phản ánh công việc
được ghi nhận để lập kế hoạch, không phải sự cố khẩn cấp.

## 9. Preliminary Analysis

Phân biệt rõ:

- CONFIRMED: naming migration hiện mới thể hiện một phần trong registry;
  các tên source/export vẫn chưa đồng bộ.
- OBSERVED: test contract được kiểm tra có oracle chưa đủ mạnh cho actual
  indices, equal-key stability và các nhánh thuật toán trên dữ liệu lớn.
- HYPOTHESIS: cần phân tách API theo contract người dùng và strategy thuật
  toán để bổ sung baseline mà không sinh nhiều alias/wrapper trùng lặp.
- NOT_VERIFIED: lựa chọn implementation tối ưu, threshold phù hợp, phạm vi
  key types và benchmark; PLAN phải giải quyết các quyết định này trước khi
  implementation. Không dùng ISSUE như thiết kế implementation đã chốt.

## 10. Acceptance Criteria

- [ ] Có PLAN liên kết chốt ma trận năng lực tại §7, public entry/strategy,
  types, comparator/key contracts và compatibility; mọi mục baseline có
  implementation và test, không bỏ mục chỉ bằng cách đánh dấu `planned`.
- [ ] Toàn bộ public sort API tuân `VIR-SPC-0020`; source, exports, callers,
  examples, migration map và registry thống nhất; không còn tên snake_case
  công khai hoặc alias trùng lặp ngoài quyết định compatibility có bằng chứng.
- [ ] Tất cả thuật toán baseline ở §7 có implementation thực, consumer hoặc
  strategy test và kết quả đúng; chứng minh nhánh Introsort fallback, large
  merge, adaptive runs và các thuật toán phân phối thực sự được chạy.
- [ ] Comparator/key, tăng/giảm, bản sao, subrange, partial ordering, nth
  selection, top-k và search bounds có contract rõ ràng và test tương ứng;
  không làm thay đổi dữ liệu ngoài range hay input của API trả bản sao.
- [ ] Tests so sánh kết quả thực với oracle độc lập; kiểm tra sortedness và
  bảo toàn multiset, actual search indices, duplicate-key stability bằng
  record có định danh gốc, selection partition và top-k membership/order.
- [ ] Tests bao phủ empty/singleton, sorted/reversed, all-equal, nhiều khóa
  trùng, dữ liệu lớn hơn ngưỡng, miền số cực trị, key range quá rộng, k/n
  biên và lỗi theo contract; có kiểm thử generic records/key extraction.
- [ ] Registry tuân `SCHEMA.md`: stable IDs/anchors, signatures, semantics,
  parameters, returns, errors, examples; chỉ gắn `stable` cho tên đã export
  và hành vi đã được kiểm chứng. Các dependency trong Boundary đều xác minh.
- [ ] Registry mô tả kỹ thuật từng thuật toán: invariant, partition/pivot,
  merge và xử lý bằng khóa, run detection/merge policy của TimSort,
  digit/key mapping của Radix, histogram/range của Counting, bucket mapping;
  mô tả đúng cái đã implement thay vì sao chép đặc tính thuật toán lý thuyết.
- [ ] Registry có best/average/worst complexity thích hợp, stability,
  auxiliary memory/stack, allocation/cleanup, fallback/threshold, miền hỗ
  trợ, trade-offs và hướng dẫn chọn thuật toán; dẫn trực tiếp source và test.
- [ ] Có benchmark tái lập cho nhiều kích thước/phân phối, với compiler,
  target, optimization, thời gian/bộ nhớ và giới hạn ghi rõ; mọi tuyên bố
  hiệu năng có bằng chứng, không đặt threshold tùy ý thành giới hạn dữ liệu.
- [ ] Regression tests đăng ký qua `./run_tests.sh` hoặc suite/manifest mà
  runner thực sự gọi; REPORT ghi group/mode, lệnh, kết quả, coverage của
  từng tiêu chí và các optimization/target đã kiểm chứng.
- [ ] Có PLAN và REPORT theo VPS; chỉ đóng khi REPORT ACCEPTED và
  `READY_FOR_CLOSE`, đủ bằng chứng tiêu chí, `./paper registry --check` và
  `./paper validate` đều sạch.

## 11. Related Papers

### Issues

- `STLB-ISS-0020`: lịch sử tạo API specification ban đầu; liên kết follow-up,
  giữ nguyên trạng thái CLOSED và kết luận của phạm vi cũ.

### Plans

- `STLB-PLN-0057` (`COMPLETED`)

### Reports

- `STLB-RPT-0057` (`ACCEPTED` / `READY_FOR_CLOSE`)

## 12. Revision History

| Date | Change |
|---|---|
| 2026-12-07 | Retrospective audit via VIRC-RPT-0133: CONFIRMED_CLOSED at the recorded original regression scope/target; no whole-repository or unexecuted-target certification. Exact test registration, evidence and limits: docs/evidence/acceptance-2026-12-07/closure-audit/dispositions.tsv (STLB-ISS-0067). |
| 2026-11-27 | OPEN: ghi nhận ba yêu cầu của người dùng; xác minh source/registry/test, định nghĩa baseline nâng cao, naming migration và tiêu chí tài liệu/kiểm chứng; chưa thay implementation. |
| 2026-11-27 | Linked STLB-ISS-0020 |
| 2026-11-28 | Linked STLB-PLN-0057 |
| 2026-11-28 | Linked STLB-RPT-0057; CLOSED after verifying VIR-SPC-0020 naming, complete algorithm baseline across -O0..-O3, SCHEMA.md registry, Group 3 contracts, and -O3 benchmarks. |
| 2026-11-28 | Linked STLB-RPT-0057 |
| 2026-12-07 | Linked VIRC-PLN-0115 |
| 2026-12-07 | Linked VIRC-RPT-0133 |
