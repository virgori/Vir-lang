---
id: "VIR-SPC-0018"
type: "SPEC"
domain: "VIR"
title: "Đặc tả Ngôn ngữ Vir v3.11.0"
status: "ACTIVE"
version: "3.11.0"
language: "vi"
spec_class: "SPECIFICATION"
created: "2026-05-12"
updated: "2026-12-13"
owners:
  - "VIR"
components: []
aliases:
  - "docs/vir_language_spec_v2.0_vi.md"
related:
  issues:
    - "VIR-ISS-0012"
    - "VIR-ISS-0015"
    - "VIR-ISS-0016"
    - "VIR-ISS-0021"
    - "VIR-ISS-0022"
    - "VIR-ISS-0003"
    - "VIR-ISS-0004"
    - "VIR-ISS-0005"
    - "VIR-ISS-0006"
    - "VIR-ISS-0007"
    - "VIR-ISS-0008"
    - "VIRC-ISS-0019"
    - "VIR-ISS-0014"
    - "VIR-ISS-0017"
    - "VIR-ISS-0018"
    - "VIR-ISS-0019"
    - "VIR-ISS-0020"
    - "VIRC-ISS-0046"
    - "VIRC-ISS-0065"
    - "VIR-ISS-0023"
    - "VIR-ISS-0024"
    - "VIR-ISS-0025"
    - "VIR-ISS-0027"
  plans:
    - "VIR-PLN-0016"
    - "VIR-PLN-0001"
    - "VIR-PLN-0003"
    - "VIR-PLN-0005"
    - "VIR-PLN-0017"
    - "VIR-PLN-0018"
  reports:
    - "VIR-RPT-0001"
    - "VIR-RPT-0003"
    - "VIR-RPT-0005"
    - "VIR-RPT-0018"
supersedes: null
superseded_by: null
tags:
  - "migrated-from-docs"
---

# VIR-SPC-0018 — Đặc tả Ngôn ngữ Vir v3.11.0

*Phiên bản: 3.11.0 | Ngày: 13 tháng 12, 2026 | Trạng thái: Tài liệu sống*
*Thay thế: v1.2 (Tháng 3, 2026)*

---

## Mục lục

1. [Tổng quan](#1-tổng-quan) — gồm [§1.0 Separator](#10-separator----hoặc-xuống-dòng), [§1.1 Mở khối](#11-mở-khối--do--loop--), [§1.2 Phân tầng Language / Compiler / Library](#12-phân-tầng-language--compiler--library) (gồm [pipeline IR](#pipeline-ir-của-compiler-hir--mir--lir))
2. [Chú thích (Comments)](#2-chú-thích-comments)
3. [Hệ thống Module](#3-hệ-thống-module)
4. [Kiểu dữ liệu](#4-kiểu-dữ-liệu)
5. [Biến & Hằng số](#5-biến--hằng-số)
6. [Hàm (Functions)](#6-hàm-functions)
7. [Entity & Packed Entity](#7-entity--packed-entity)
8. [Enum](#8-enum)
9. [Luồng điều khiển](#9-luồng-điều-khiển)
10. [Toán tử](#10-toán-tử)
11. [UFCS — Cú pháp gọi hàm đồng nhất](#11-ufcs--cú-pháp-gọi-hàm-đồng-nhất)
12. [Nội suy chuỗi](#12-nội-suy-chuỗi)
13. [Xử lý lỗi — throw / ensure / revert](#13-xử-lý-lỗi--throw--ensure--revert)
14. [Tham số — in / ref / out](#14-tham-số--in--ref--out)
15. [FFI — @bind](#15-ffi--bind)
16. [Register & Mold — Cấu trúc bit](#16-register--mold--cấu-trúc-bit)
17. [Thực thi lúc biên dịch — precomp](#17-thực-thi-lúc-biên-dịch--precomp)
18. [Điểm nhập — @entry](#18-điểm-nhập--entry)
19. [Mảng (Arrays)](#19-mảng-arrays)
20. [Dict & Map](#20-dict--map)
21. [Biểu thức Case](#21-biểu-thức-case)
22. [Async / Task](#22-async--task)
23. [Port — Điều phối tín hiệu giữa các Worker](#23-port--điều-phối-tín-hiệu-giữa-các-worker)
24. [GPU, SIMD & Atomic Primitives](#24-gpu-simd--atomic-primitives)
25. [UI / Reactive](#25-ui--reactive)
26. [AI / Học máy](#26-ai--học-máy)
27. [Intrinsics hệ thống](#27-intrinsics-hệ-thống)
28. [Cú pháp chuẩn duy nhất](#28-cú-pháp-chuẩn-duy-nhất)
29. [Từ khoá tham chiếu](#29-từ-khoá-tham-chiếu)
30. [Bảng ưu tiên toán tử](#30-bảng-ưu-tiên-toán-tử)
31. [Thay đổi so với v1.2](#31-thay-đổi-so-với-v12)

---

## 1. Tổng quan

Vir là một ngôn ngữ lập trình hệ thống biên dịch trực tiếp, có cấu trúc khối (block-scoped). Nó biên dịch sang ARM64 (Mach-O), x86-64 (ELF) và WebAssembly — không phụ thuộc bất kỳ thư viện nào (không libc, không linker).

**Nguyên tắc cốt lõi:**
- **Đóng khối — luật duy nhất:**
  - **Định nghĩa / khai báo top-level** (`func`, `async func`, `entity`, `enum`, `register`, `mold`, stub `@bind`, …) → đóng bằng **`end.`**
  - **Member lồng, luồng điều khiển / khối câu lệnh** (`method` trong entity, `if` / `eif` / `else`, `when`, `for`, `loop`, `case`, `try`, `arena`, `map`, `select`, `isolate`, …) → đóng bằng **`end`**
- **Separator — một khái niệm duy nhất** (xem §1.0): mọi danh sách (statement, khai báo nhóm, named-arg, nhánh `case`, …) tách bằng **`;` hoặc xuống dòng (`NEWLINE`)**. Nhiều phần tử **cùng một dòng** → bắt buộc `;`
- **Mở khối — hai nguyên tắc** (xem §1.1): (1) chỉ block độc lập mới có opener; continuation (`else`, `ensure`, `revert`, …) không `:` — (2) có `<expr>` trước thân → `do`/`loop`; không → `:`
- Dấu hai chấm `:` cũng dùng cho khai báo kiểu và ánh xạ key-value (dict, case, map)
- `out` mang **một** nghĩa: đưa kết quả ra ngoài (thay `return`); đích đến khác nhau theo ngữ cảnh — xem §6.1
- `eif` thay `elif`, `skip` thay `continue`
- `when ... loop` thay `while`

```vir
func main:
    var name = "Vir"
    print("Hello from $name!")
end.
```

### 1.0 Separator — `;` hoặc xuống dòng

Vir **không** có nhiều “vai trò `;`” khác nhau. Chỉ có **một** khái niệm separator cho mọi dạng danh sách:

```ebnf
separator := ";" | NEWLINE
list      := item (separator item)*
```

**Luật nhớ:**
1. Separator = `;` **hoặc** xuống dòng.
2. Nhiều phần tử trên **cùng một dòng** → bắt buộc `;` giữa chúng.
3. Ranh giới kết thúc danh sách/nhóm do grammar của construct sở hữu quyết định,
   tuyệt đối không dựa vào indentation hay “thiếu `;`”. Ranh giới nhóm khai
   báo và candidate phân giải theo symbol được định nghĩa tại §5.1.1.
4. **`;` trước xuống dòng vẫn chấp nhận** (thừa nhưng hợp lệ). Ví dụ `var` nhiều dòng có `;` cuối mỗi dòng vẫn đúng — không bắt buộc, không lỗi:

```vir
var
    x: int;
    y: int;
    z: int
```

tương đương không `;`:

```vir
var
    x: int
    y: int
    z: int
```

**Tương đương:**

```vir
print("A")
print("B")
```

```vir
print("A");
print("B")
```

```vir
print("A"); print("B")    # cùng dòng → phải có ;
```

Cùng luật cho nhóm `var` / `in` / `ref` / `out`, named-arg, và nhánh `case` (§5.3, §6.4, §14, §21).

> **Lưu ý:** `,` vẫn dùng cho **danh sách phẳng khác** (tham số positional một dòng `f(a, b)`, phần tử list/mold, v.v.) — đó không phải separator khối/nhóm ở trên.

### 1.1 Mở khối — `do` / `loop` / `:`

#### Nguyên tắc 1 — block độc lập vs continuation

**Chỉ construct nào tự mở một block độc lập và tự đóng bằng `end` / `end.` mới cần ký hiệu mở block (`:` hoặc `do` / `loop`). Continuation clause không mở block mới — không dùng `:`.**

**Mở block độc lập** (có `end` / `end.` tương ứng):

```vir
try:
    ...
end

isolate:
    ...
end

func foo:
    ...
end.
```

```vir
if cond do
    ...
end

when cond loop
    ...
end

map x in xs:
    out x
end
```

Những construct này tạo một statement/block mới và kết thúc bằng `end` (hoặc `end.` với định nghĩa).

**Continuation — không mở block mới:**

```vir
if cond do
    ...
else
    ...
end
```

`else` / `eif` không có `end` riêng, không phải statement độc lập — chỉ chuyển nhánh trong cùng một `if`.

```vir
try:
    ...
ensure
    ...
revert
    ...
end.
```

(`ensure` / `revert` cấp hàm đóng bằng `end.` của hàm; `ensure` / `revert` cục bộ trong `try` đóng bằng `end` của `try`.)

`ensure` và `revert` không tồn tại ngoài `try` / hàm bao — chúng là clause, không phải construct mở block độc lập.

```text
IfStatement
├── if-clause
├── eif-clause* (optional)
├── else-clause (optional)
└── end

TryStatement  /  MapStatement  /  FuncDef
└── độc lập, tự đóng bằng end / end.
```

Người đọc suy ra được từ khóa mới trong tương lai: **mở block độc lập → cần opener; continuation → không `:`.** Không cần nhớ danh sách ngoại lệ.

#### Nguyên tắc 2 — chọn `do` / `loop` hay `:`

Trong các construct **đã** mở block độc lập, chọn opener theo biểu thức đứng trước thân:

| Tình huống | Opener | Lý do |
|------------|--------|--------|
| **Có biểu thức phức tạp trước thân** | Keyword riêng: `do`, `loop` | Kết thúc expression rõ ràng; biểu thức chứa bao nhiêu `:` cũng không nhập nhằng với opener |
| **Không có biểu thức trước thân** | `:` | Ngắn; `:` không cạnh tranh với expression |

**Có expression trước — dùng `do` / `loop`:**

```vir
if expr do
    ...
end

when expr loop
    ...
end

for i in 0..10 do
    ...
end
```

Nếu dùng `if expr:` / `when expr:` thì parser phải phân biệt `:` thuộc expression (type annotation, pattern, label, …) với `:` mở block. Token `do` / `loop` tách ranh giới expression khỏi thân khối.

**Không có expression trước — dùng `:`:**

```text
try ":" block
isolate ":" block
arena ":" block
map … ":" block
func name ":" … end.
```

Hai nguyên tắc bổ sung nhau: (1) chỉ block độc lập mới có opener; (2) opener là `do`/`loop` hay `:` tùy có `<expr>` trước thân hay không — không tùy hứng.

### 1.2 Phân tầng Language / Compiler / Library

Vir **không** gắn ngôn ngữ vào một runtime thực thi duy nhất (khác Go, Erlang, …). Mục tiêu là thay được mô hình concurrency / allocator mà **không đổi ngôn ngữ**, và chương trình không dùng thì **không mang** chi phí đó trong binary.

**Ranh giới cứng:**

| Thành phần | Trách nhiệm |
|------------|-------------|
| **Language** | Cú pháp, type system, ownership, lifetime, memory model |
| **Compiler** | Phân tích, tối ưu, codegen |
| **Library** | Thread, async executor, scheduler, actor, work stealing, ArenaPool |

#### Pipeline IR của compiler (HIR → MIR → LIR)

Compiler Vir dùng **một** chuỗi IR chính thức. Nguồn sự thật là các module soft: `hir.vri`, `mir.vri`, `lir.vri` (và lowerer/codegen tương ứng). Spec không quy định opcode từng tầng; chỉ cố định thứ tự và vai trò:

```text
AST
 ↓
HIR   — ngữ nghĩa gần nguồn (sau parse / trước SSA đầy đủ)
 ↓
MIR   — CFG / SSA, tối ưu trung gian
 ↓
LIR   — gần máy: thanh ghi ảo / vật lý, stack, stub RT
 ↓
Optimizer passes (trên tầng phù hợp)
 ↓
Codegen → mã máy (ARM64, …)
```

Borrow check và các phân tích ownership chạy trên pipeline này (thường sau khi đã có dạng IR có CFG — xem §4.8). Tên lịch sử **Q-IR** / **QIR-H/M/L** không còn là kiến trúc chính thức.

Chuỗi **AST → HIR → MIR → LIR** bắt buộc với mọi hàm. Semantic tạo canonical
structural TypeId facts trong side-table theo NodeId/BindingId. Trước MIR,
compiler PHẢI tạo và xác thực Typed HIR chuẩn hóa thực sự, chứa operation/call/
conversion đã resolve, identity generic instantiation, source provenance và
nghĩa vụ control/ownership/cleanup. Không suy lại required types từ chuỗi hoặc
gọi raw AST là HIR. Facts thiếu, stale, unresolved hoặc poison phải fail closed.

Kiến trúc đã chọn tạo HIR chuẩn hóa từng hàm rồi chuyển cuốn chiếu sang MIR để
giảm live IR. Không bắt giữ HIR toàn chương trình; vẫn phải thỏa dependencies và
semantic barriers. Ghép vật lý các stage PHẢI giữ actual HIR representation/
validation và invariants từng tầng, không cho bypass AST→MIR. Metadata còn cần
cho optimization/debug/JIT PHẢI chuyển sang owner đủ lifetime trước khi thu hồi
HIR/scratch. Parallel jobs theo module/dependency và hàm giữ thứ tự trên theo
dependency; compiler-host work-stealing không ngầm chọn executor cho chương trình.
Xem VIR-SPC-0001/0002/0003 §3 và VIR-SPC-0007 §2.1.

#### 1.2.1 Hệ Thống Tối Ưu Hóa Trình Biên Dịch Vir (26 Thuật Toán Compiler Passes Chuẩn Tuyệt Đối)

Trình biên dịch Vir hiện thực hóa toàn diện 26 thuật toán tối ưu hóa chuẩn công nghiệp được tổ chức thành 6 tầng (Tiers) liên tục trên chuỗi IR SSA / MIR / LIR:

```
[ AST ] 
   │
   ▼
[ MIR SSA Lowering ]
   │
   ├── Tier-1: Tối Ưu Hóa Cục Bộ & Số Học
   │   1. Constant Folding & Propagation (Đại số & Hằng đẳng thức)
   │   2. Peephole Strength Reduction (x * 2^k → x shl k, x / 2^k → x shr k)
   │   3. Common Subexpression Elimination (CSE cục bộ)
   │   4. Dead Code Elimination (DCE / Liveness analysis)
   │
   ├── Tier-2: Tối Ưu Hóa Vòng Lặp & Ma Trận
   │   5. Loop Invariant Code Motion (LICM - Dời tính toán bất biến)
   │   6. Induction Variable Strength Reduction (IVSR - Biến quy nạp)
   │   7. Loop Unrolling Engine (Duỗi vòng lặp 2-way / 4-way)
   │   8. Symbolic Loop Collapse (Gauss Closed-Form O(N) → O(1))
   │   9. Polyhedral Loop Tiling & Cache Blocking (Ma trận L1/L2)
   │
   ├── Tier-3: Tối Ưu Hóa Bộ Nhớ, Vector & Thanh Ghi
   │   10. SIMD Auto-Vectorization (NEON 128-bit / AVX2 256-bit)
   │   11. Tail-Call Optimization (TCO - Khử đệ quy đuôi thành B / JMP)
   │   12. George–Appel Iterated Register Coalescing (IRC Coalescing)
   │   13. Bounds Check Elimination (BCE - Loại bỏ kiểm tra biên mảng)
   │   14. Escape Analysis & Stack/Arena Promotion (Thoát con trỏ)
   │   15. Reset Watermark Vùng Nhớ Phụ (Sub-Arena) & Thăng Cấp Stack/Caller
   │   16. Multi-Pass Pipeline Orchestrator (O1, O2, O3 lặp hội tụ)
   │
   ├── Tier-4: Tối Ưu Hóa Bậc Cao Liên Khối & Liên Hàm (Advanced IPA/SSA)
   │   17. Inter-procedural Function Inlining (IPA Inliner cho hàm lá ≤ 6 lệnh)
   │   18. Global Value Numbering (GVN trên Dominator Tree / Giao hoán)
   │   19. Partial Redundancy Elimination (PRE / Lazy Code Motion - Knoop et al.)
   │   20. Superword-Level Parallelism (SLP Auto-Vectorization gom biến vô hướng)
   │
   ├── Tier-5: Tối Ưu Hóa Siêu Cấp Backend & Cấu Trúc Dữ Liệu (Hyper-Optimizations)
   │   21. Shrink-Wrapping (Dời STP/LDP callee-saved vào nhánh nặng, tối ưu Fast-path)
   │   22. CFG Simplification & Jump Threading (Rút gọn chuỗi lệnh nhảy, hợp nhất block)
   │   23. Scalar Replacement of Aggregates (SROA - Phân rã struct/tuple thành VReg)
   │
   └── Tier-6: Tối Ưu Hóa Toàn Cục & Liên Tục Toàn Chương Trình (Whole-Program / LTO)
       24. Sparse Conditional Constant Propagation (SCCP - Wegman & Zadeck lattice)
       25. Dead Argument Elimination & Arg Promotion (DAE - Tinh giản ABI tham số)
       26. Devirtualization (Chuyển đổi lời gọi gián tiếp/vtable thành direct branch & inline)
```

#### 1.2.2 JIT generation transitions khi được chọn

VIR-SPC-0001/0002/0003 §8 tách fixed-ABI publication, ABI/layout evolution và
supported-safepoint OSR thành các capabilities riêng. Code đã publish bất biến;
batch/call/frame/callback users giữ generation/dependency leases hợp lệ.
Đổi ABI/layout build/xác thực toàn affected group rồi dùng cooperative session
safepoint pause để commit code/data/frame changes trong một observable
transaction. Không ngầm áp ABI mới không tương thích lên old callers hoặc
typed function values.

Chỉ tự migration khi chứng minh tương thích; trường/kiểu mới cần explicit
initialization/migration. OSR cần đủ final code/state/ownership maps; FFI/frame
chưa hỗ trợ hoặc untracked roots phải hoãn/từ chối. Lỗi trước commit giữ old
state hợp lệ; rollback sau commit cần verified compatibility/reverse migration
và không tự undo external side effects. Giữ callable typing, full-arity defaults
(§11.4, §14.1.1), lexical lifetime và cleanup đúng một lần. §4.6.2 và
VIR-SPC-0005 §2.4 quy định native reference relocation/pinning.
Đây là source/host safety contracts, không chứng minh mọi backend đã hỗ trợ.

#### Nguyên tắc: Compiler không được biết scheduler tồn tại

Cấu trúc song song cấp ngôn ngữ (ví dụ `parallel for`, nếu có) chỉ hạ xuống IR trung gian hoặc intrinsic — **không** sinh sẵn Worker, Scheduler, hay ArenaPool.

```text
parallel_begin
parallel_chunk
parallel_end
```

Backend / thư viện được chọn mới quyết định ánh xạ:

| Backend / lib | `parallel_*` thành |
|---------------|-------------------|
| A | `pthread` |
| B | work-stealing |
| C | OpenMP |
| D | tuần tự (serial) — zero overhead khi không song song |

Cùng một chương trình nguồn có thể chạy trên các implementation khác nhau:

```text
vir/thread/pthread     # Linux / POSIX
vir/thread/win32       # Windows
vir/thread/spin        # kernel / bare-metal
vir/thread/none        # embedded — serial hoá mọi parallel
```

Import provider chỉ làm provider khả dụng. Chọn executor phải tường minh theo
VIR-SPC-0028; import/link order MUST NOT chọn provider hoặc đổi affiliation
của task. Các đường dẫn trên minh họa kiến trúc, không khai báo API đã đăng ký.

Ngôn ngữ không đổi. Compiler không đổi. Chỉ thay implementation.

#### Arena vs ArenaPool

Compiler **chỉ** biết **Arena** (bump, watermark, `arena:`, vùng Static/Stack — §4.5–4.6).

**ArenaPool**, chiến lược `mmap` / `malloc` / custom allocator, và việc Worker cho task mượn arena rồi `reset` — thuộc **Library**. Compiler không giả định pool tồn tại.

#### Zero-cost = không dùng thì không tồn tại trong binary

Zero-cost không chỉ nghĩa là “không chậm”, mà còn:

> **Không dùng thì không có trong binary.**

```vir
@entry
func main:
    print("Hello")
end.
```

Binary hợp lệ gần như C thuần:

```text
_start → main → syscall
```

Nếu binary tối giản vẫn chứa thread scheduler, work stealing, async executor, hay mailbox — đó là **vi phạm** nguyên tắc này.

#### Bản sắc kiến trúc

- **Ngôn ngữ** không áp đặt mô hình thực thi.
- **Compiler** không phụ thuộc một runtime cố định.
- **Thư viện** cung cấp các mô hình concurrency **cạnh tranh** với nhau.

Khi xuất hiện scheduler tốt hơn (Rayon, Tokio, TBB, …), Vir chỉ cần thêm một thư viện mới — không sửa ngôn ngữ, không sửa compiler, không bắt mọi chương trình trả phí cho mô hình cũ. Đặc tả đầy đủ: [`VIR_EXECUTION_MODEL.md`](VIR-SPC-0008_execution_model.md). Tóm tắt EN: [`RUNTIME_SEPARATION.md`](VIR-SPC-0007_runtime_separation.md).

---

#### Ranh giới trách nhiệm đã duyệt (VIR-ISS-0012)

Hợp đồng này quy định bên sở hữu các form ở §§22–25 và ưu tiên hơn câu chữ
có thể bị hiểu là bắt buộc một scheduler, UI framework hoặc GPU provider.
Đây không phải tuyên bố compiler hiện đã triển khai mọi form. Ba nguyên tắc:

1. **Native Type Guarantee.** Mọi kiểu được SPEC công nhận giữ type checking,
   representation, ownership và native lowering ở compiler. Chuyển policy
   sang thư viện MUST NOT boxing hoặc xoá metadata vector, `flux`, tensor hay
   kiểu native khác chỉ để giảm grammar.
2. **Library Utility Principle.** Policy/utility thuộc thư viện nếu vẫn bảo
   toàn kiểu, lifetime, observable semantics và khả năng tối ưu. Có thể dùng
   intrinsic mỏng để native lowering; provider không dùng MUST vắng khỏi binary.
3. **ECMAScript capability parity.** Parity dựa trên ECMAScript language và
   built-ins của chuẩn, gồm async function, `await` và Promise capability.
   Native capability không bắt buộc keyword riêng. Browser/Node API và framework
   không tự tạo language requirement. Task/port/cancellation của Vir theo SPEC
   riêng, không mặc định tương đương Web API.

| Forms | Trách nhiệm language/compiler | Trách nhiệm library/framework/tooling |
|---|---|---|
| `async`, `await`, `await pass` | Typed suspension, lifetime frame, ownership/borrow barrier, completion và cleanup | Poll driving, ready queue, reactor và fairness |
| `task`, `wait`, `cancel`, `quiet`, timeout | Chuyển task/result có kiểu, cancel cooperative, một kết quả terminal, cleanup; quiet không lan truyền lỗi | Bind executor tường minh, scheduling, supervision, shutdown và quan sát lỗi |
| `select` | Typed suspension; commit một arm sẵn sàng; không tự cancel losers | Đăng ký readiness, giao wake và công bố tie-breaking |
| `port`, `send`, `recv` | Endpoint có kiểu, chuyển complete owned graph, kết quả suspend/close | Queue allocation/capacity policy, synchronization và executor/thread capabilities |
| `flux`, swizzle `~` | Native SIMD type/layout và vector operations có kiểu | API tiện ích tùy chọn; không thay bằng opaque wrapper |
| `lock`, postfix `!!` | Giữ native atomic memory semantics và target lowering; revision này không bỏ spelling nào | Mutex/resource protocol nhiều thao tác và provider policy |
| `deck` | Giữ native type/layout và ownership guarantee đã định nghĩa tại typed boundary | GPU mapping, resource allocation, synchronization và chọn backend |
| `reactive`, `morph`, block `isolate` (§25.5) | Kiểm tra kiểu/ownership thông thường cho giá trị qua framework boundary | Reactive graph, UI mapping và sandbox policy; không bắt buộc UI runtime |
| `bundle`, `expose` | Kiểm tra source Vir được sinh và FFI boundary đã khai báo | Resource packaging, sinh endpoint, xác thực web, deployment và host integration |

Parity inventory cho phạm vi review này:

| Capability | Phân loại bên ngoài | Quyết định Vir |
|---|---|---|
| Async function và `await` | ECMAScript language syntax/semantics ([ECMA-262](https://tc39.es/ecma262/multipage/ecmascript-language-functions-and-classes.html#sec-async-function-definitions)) | Native suspension capability |
| Deferred result, Promise/Job capability | ECMAScript built-ins ([Promise Objects](https://tc39.es/ecma262/multipage/control-abstraction-objects.html#sec-promise-objects)) | Native typed task/result capability; không tuyên bố scheduling, cancellation hay ownership của Vir task giống JavaScript Promise |
| AbortController và MessagePort | Host Web APIs ([DOM](https://dom.spec.whatwg.org/#interface-abortcontroller), [HTML](https://html.spec.whatwg.org/multipage/web-messaging.html#message-ports)) | Không tự suy ra parity; cancel/port/select của Vir theo contract riêng đã duyệt |
| Reactive hooks, UI mapping, resource bundling và web endpoint | Framework/build/host capabilities | Framework/tooling sở hữu; không bắt buộc native framework |

`tensor`, `**`, `><`, `infer`, `train`, `quantize` giữ native theo focused
contracts. `desk` không phải language feature. Block `isolate` ở §25.5 không
định nghĩa lại clause Saga native `try(isolate: ...)`.

Các source form §§22–25 vẫn là compatibility surface; phân loại không tự bỏ
hay âm thầm đổi nghĩa form hiện hữu. Capability độc lập provider yêu cầu task
có executor affiliation tường minh, cross-executor operation tương thích,
không bind theo import order, exclusive frame polling và late wake an toàn,
theo [VIR-SPC-0028](VIR-SPC-0028_extensible_concurrency_executor_and_port_policy_contract.md).
Concrete protocol ABI/API và qualification provider là việc triển khai;
capability chưa hỗ trợ MUST có diagnostic rõ, không fallback đồng bộ hoặc chạy
không an toàn. Replacement API và migration tool phải có trước deprecation/
removal theo VIR-ISS-0013. Ví dụ trong matrix không khai báo API đã khả dụng.

## 2. Chú thích (Comments)

```vir
# chú thích dòng đơn

#*#
  chú thích khối
  trải nhiều dòng
#*#
```

Delimiter cũ `## ... ##` vẫn được chấp nhận để tương thích ngược.

---

## 3. Hệ thống Module

Vir phân giải public Module ID qua registry. `VIR-SPC-0006` là contract chi tiết
chuẩn cho registry discovery, identity, resolution, dedup và diagnostic. Cấu
trúc thư mục tự nó không công bố một module.

### 3.1 Thứ tự khai báo

Module tuân thủ thứ tự nghiêm ngặt:

```
include → import → const → var → entity → func → export → share
```

### 3.2 Include — Ghép implementation

`include` ghép một hoặc nhiều implementation fragment vào logical module hiện
tại. Declarations của fragment tham gia unqualified scope và giữ source
provenance, nhưng include không tạo module namespace hay export boundary riêng.
Chỉ explicit export của module đã ghép mới là public.

```vir
include math;
include internal.logging;
include math, io.file, internal.logging;
```

`include M as A` không hợp lệ vì include không có namespace để đổi tên.
Multi-include tương đương các composition directive riêng. Duplicate
declaration giữa các fragment hoặc giữa fragment và consumer là lỗi
compile-time độc lập thứ tự; fragment đứng sau không ghi đè fragment trước.

Dấu chấm `.` là separator duy nhất bên trong Module ID. `A::B` không phải cú
pháp Vir hợp lệ và compiler phải từ chối ở mọi ngữ cảnh. Direct filesystem path
là compatibility target riêng và dùng `/`:

```vir
include "provider.vri";
include provider.vri;
include "helpers/provider.vri";
```

Registered dotted Module ID vẫn là form ưu tiên cho project/stdlib. Direct path
không công bố Module ID. Nếu normalized physical path trùng một registry entry,
resolution dùng registered canonical identity đó; nếu không thì dùng
path-derived identity. Một unregistered dotted spelling có thể fallback bằng
cách đổi dot thành slash để tương thích mã cũ, nhưng project mới nên khai báo ID
trong `module.list`.

Hợp đồng đầy đủ về composition, namespace, visibility, identity và migration
được quy định chuẩn tắc trong `VIR-SPC-0021`.

### 3.3 Import — Symbol đã export và namespace

`import` **không yêu cầu phải include trước**. Nó chỉ lấy các symbol đã `export` từ file/module đích vào phạm vi hiện tại.

**Cú pháp chuẩn Vir v3.7:**

```vir
import add, sub from math;           # selective import
import MAX_RETRY from net.config;    # hằng dùng cùng một form
import get from net.http as fetch;   # `get` là tên export bình thường
import answer from "provider.vri";   # provider dùng direct-path compatibility
import net.http;                     # namespace của cả module
import net.http as web;              # namespace của cả module
```

Import không cần `include` trước. Selective import áp dụng thống nhất cho
function, type, constant và variable đã export. `from` chỉ hợp lệ sau một danh
sách selective symbol không rỗng. `import module` tạo namespace chuẩn của cả
module; `import module as alias` bind namespace đó dưới tên local tường minh.
Cả hai form đều không inject toàn bộ export thành unqualified names. `import
from module` là cú pháp không hợp lệ.

### 3.4 Export / Share / Port

```vir
export add, subtract;            # xuất hàm cho module khác
share counter, mode;             # chia sẻ biến module-level (dữ liệu thô, cùng tiến trình)
port signals, commands;          # kênh tín hiệu có tên (phối hợp giữa worker)
```

**`share`/`ref` so với `port`:**

| | `share` / `ref` | `port` |
|---|---|---|
| Mục đích | Truyền dữ liệu thô giữa module trong cùng tiến trình | Phối hợp tín hiệu giữa các worker / task |
| Mô hình truy cập | Đọc/ghi bộ nhớ trực tiếp | Gửi/nhận thông điệp (hàng đợi) |
| Sở hữu | Borrow (`&`) hoặc move | Copy thông điệp — bên gửi không giữ handle |
| Điển hình | Framebuffer, âm thanh, bảng tra cứu | Gateway ↔ Satellite node, producer ↔ consumer |
| Chặn | Không | `recv` chặn đến khi có tin (hoặc timeout) |

### 3.5 Sử dụng

```vir
func main:
    var resp = http.get("/api")     # gọi có tiền tố namespace
    var resp2 = fetch("/api")       # gọi qua alias import
    print MAX_RETRY                 # hằng số đã import
end.
```

### 3.6 Registry và đồ thị phụ thuộc

Project registry là `module.list`. Thư mục chứa file là base ban đầu; `root`
không bắt buộc và nếu có sẽ đổi base cho các mapping theo sau. Vì vậy registry
không bắt buộc nằm ở repository root. Standard-library registry thuộc active
Vir toolchain và không được copy vào project.

Các stdlib Module ID đang active được reserve khỏi exact project-ID collision.
Validation xảy ra khi load registry, kể cả khi source không reference ID bị
trùng. Prefix-only relationship vẫn hợp lệ: stdlib `http` không reserve project
`http.app`.

Dependency được dedup và cycle-check theo canonical Module ID. Cycle là lỗi
compile-time; Vir 3.0 không có ngoại lệ nạp trì hoãn chỉ dành cho type.

---

## 4. Kiểu dữ liệu

### 4.1 Kiểu nguyên thuỷ

| Nhóm | Kiểu | Kích thước | Mô tả |
|------|------|-----------|--------|
| **Số nguyên có dấu** | `i8`, `i16`, `i32`, `i64` | 1, 2, 4, 8 byte | Bù hai (2's complement) |
| **Số nguyên không dấu** | `u8`, `u16`, `u32`, `u64` | 1, 2, 4, 8 byte | Thanh ghi, bộ đếm, dữ liệu thô |
| **Số nguyên linh hoạt** | `int`, `uint` | Theo CPU | 8 byte trên hệ 64-bit |
| **Số thực** | `float` | 8 byte | Chấm động IEEE 754 |
| **Logic** | `bool` | 1 byte | `true` hoặc `false` |
| **Chuỗi** | `string` | Con trỏ + độ dài | Bất biến, Arena-allocated |
| **Con trỏ** | `ptr` | Theo CPU | Con trỏ thô, tương thích FFI |

#### 4.1.1 Mô hình bộ nhớ chuỗi

Chuỗi (`string`) trong Vir là **dãy byte bất biến có tiền tố độ dài (length-prefixed)**, được cấp phát trên arena allocator.

```
┌──────────┬──────────────────────────┐
│ len (u64)│  UTF-8 bytes (no NUL)    │
└──────────┴──────────────────────────┘
      ↑
   biến string trỏ tại đây
```

**Thuộc tính chính:**

| Thuộc tính | Chi tiết |
|------------|----------|
| **Mã hoá** | UTF-8 |
| **Tính bất biến** | Bất biến — nối chuỗi / nội suy tạo chuỗi mới |
| **Cấp phát** | Arena-allocated (bump allocator, thu hồi khi thoát phạm vi hoặc kết thúc chương trình) |
| **Ký tự kết thúc** | Không có NUL terminator (dùng tiền tố độ dài). Hàm FFI dùng `ptr` + độ dài tường minh |
| **So sánh** | Theo từng byte (`==` so sánh nội dung, không so sánh con trỏ) |
| **Nội suy** | `"$var"` / `"$(expr)"` tạo chuỗi mới qua chuỗi `StrCat` (§12) |

**Thao tác chuỗi:**

```vir
var s = "Hello"
var t = "$s World"           # nội suy → chuỗi mới "Hello World"
print len(s)                 # → 5  (độ dài byte)
print s[0]                   # → 72 (ASCII 'H', trả về u8)
```

### 4.2 Kiểu phức hợp

| Kiểu | Mô tả | Ngữ nghĩa |
|------|--------|----------|
| `entity` | Bản ghi có tên (struct) | **Move** |
| `packed entity` | Bố trí liên tiếp, không padding (FFI/mmap) | **Move** |
| `enum` | Hằng số nguyên có tên | **Copy** |
| `register` | Ánh xạ bit thanh ghi phần cứng | **Copy** |
| `mold` | Bit-field đa dụng (đóng gói dữ liệu) | **Copy** |
| `array` | Mảng động co giãn | **Move** |
| `dict` | Từ điển khoá-giá trị | **Move** |
| `map` | Biểu thức biến đổi (transformation) | biểu thức |
| `flux of (T, N)` | Vector SIMD kích thước cố định — N phần tử kiểu T | **Copy** |
| `deck` | Buffer chia sẻ CPU-GPU (có kiểu, cố định) | **Move** (handle) |

#### 4.2.1 Cú pháp generic — `of (...)`

Vir dùng duy nhất cú pháp **`of (...)`** cho tham số generic. `of` là từ khoá theo ngữ cảnh: nó chỉ mở danh sách tham số generic sau tên khai báo, tên kiểu hoặc callee có hỗ trợ generic.

```text
generic-declaration := name "of" "(" generic-parameter ("," generic-parameter)* ")"
generic-application := name "of" "(" generic-argument  ("," generic-argument)*  ")"
```

```vir
entity Vec of (T):
    data: ptr
    len: int
    cap: int
end.

enum Result of (T, E):
    Ok(value: T)
    Err(error: E)
end.

func identity of (T)(value: T) -> T:
    out value
end.

var names: Vec of (string)
var index: dict of (string, Vec of (int))
var answer = identity of (int)(42)
var lanes: flux of (f32, 4)
var weights: tensor[f32; 784, 128]
```

Quy tắc:

- Dấu `(...)` ngay sau `of` chứa **tham số/đối số generic**; dấu `(...)` tiếp theo vẫn là danh sách đối số runtime hoặc constructor.
- `of (...)` chỉ áp dụng cho generic thông thường. `tensor` là kiểu chuyên biệt có shape và dùng production riêng `tensor[T; S...]`; `tensor of (T)[S...]` không phải cú pháp chuẩn.
- `[T]` vẫn là kiểu mảng động. Trong `tensor[T; S...]`, dấu `;` phân cách kiểu phần tử `T` với shape tĩnh `S...`.
- Generic lồng nhau lặp lại `of (...)`, ví dụ `dict of (string, Vec of (User))`.
- Cú pháp kiểu Rust/C++ `Name<T>` **không còn là cú pháp chuẩn**. Compiler có thể tạm chấp nhận nó ở chế độ tương thích với cảnh báo deprecation, nhưng code và tài liệu mới phải dùng `Name of (T)`.
- Thay đổi cú pháp này không thay đổi type identity, ownership, ABI hoặc cách suy luận kiểu.

### 4.3 Giá trị trực tiếp (Literals)

```vir
42                        # int
3.14                      # float
"hello"                   # chuỗi
"Hello $name"             # chuỗi nội suy
true / false              # boolean
none                      # null
[1, 2, 3]                 # mảng (list)
["a": 1, "b": 2]          # dict (có : là dict)
```

**Quy tắc phân biệt List và Dict:** Cùng dùng `[]`. Nếu phần tử có `:` thì là Dict, không có thì là List.

### 4.4 Chú thích kiểu (Type Annotations)

Chú thích kiểu là tuỳ chọn cho biến cục bộ (tự suy luận), nhưng **bắt buộc** cho FFI và field của packed entity.

```vir
var x = 42               # suy luận là int
var y: i32 = 42           # chỉ định i32
func add(a: i32, b: i32) -> i32:
    out a + b
end.
```

### 4.5 Kiến trúc bộ nhớ

Vir sử dụng ba vùng nhớ, không có garbage collector:

| Vùng | Cấp phát | Thu hồi | Dùng cho |
|------|----------|---------|----------|
| **Stack** | Tự động (push/pop) | Khi hàm kết thúc | Biến cục bộ, tham số, giá trị tạm |
| **Arena** | Bump allocator | Toàn bộ arena khi scope kết thúc | Entity, string động, array, dict |
| **Static** | Compile-time | Không bao giờ | `const`, string literal, `precomp` |

**Arena allocator:**
- Cấp phát bằng bump pointer — O(1), không phân mảnh
- Không giải phóng từng đối tượng — giải phóng toàn bộ arena cùng lúc
- Mỗi hàm `main` (hoặc scope lớn) tạo một arena mặc định
- Không cần GC, không cần reference counting
- **ArenaPool / chiến lược cấp phát nền (mmap, malloc, …)** thuộc thư viện — compiler chỉ thấy Arena (§1.2)

**String:**
- Immutable — mọi thao tác nối/nội suy tạo string mới
- Nội bộ: `{ ptr: *u8, len: u64 }`
- String literal → vùng Static (zero-cost, không cấp phát runtime)
- Nội suy / nối chuỗi → cấp phát trong Arena

**Arena + borrow (bổ sung nhau, không loại trừ):**
- **Runtime:** arena-scoped lifetime — bump allocate, thu hồi theo scope/`arena:`/reset; không GC, không RC (§4.6–4.7; kiến trúc: `MUST_READ_CONTEXT/PLAN/07_Arena_Borrow_Checker.md`)
- **Compile-time:** borrow checker (§4.8) theo dõi ownership, `&` / `&mut`, move, và chèn drop — an toàn bộ nhớ **không** dựa RC runtime
- Cho FFI hoặc bare-metal cần quản lý thủ công: `ptr` + `malloc`/`free` qua `@bind(c)`

### 4.6 Khối Sub-arena — `arena:`

Scope lexical thông thường và từng iteration đã là ranh giới lifetime;
chương trình bình thường không cần bọc `arena:` để có quản lý bộ nhớ tự động.
`arena:` tường minh là tùy chọn khi cần pha scratch ngắn hơn hoặc ngân sách
dung lượng riêng. Nó dùng cùng quy tắc ownership/escape như scope thông thường.
Ví dụ sau chủ động tách một pha scratch, không phải pattern bắt buộc cho mọi
server loop.

```vir
func serve_forever:
    loop
        var conn = accept()

        arena:
            # Mọi cấp phát ở đây (string, entity, array)
            # sống trong sub-arena mới
            var req = parse_request(conn)
            var resp = build_response(req)
            send(conn, resp)
        end
        # Sub-arena giải phóng ở đây — thu hồi toàn bộ bộ nhớ request
    end
end.
```

**Ngữ nghĩa:**

| Thuộc tính | Hành vi |
|----------|----------|
| Phạm vi | Block-scoped — khi gặp `end`, chỉ các cấp phát không escape mới bị thu hồi |
| Lồng nhau | `arena:` có thể lồng; mỗi khối có bump pointer riêng |
| Dung lượng mặc định | Compiler chọn (vd. 64KB); tuỳ chỉnh qua `arena(capacity: 256KB):` |
| Tương tác với `try` | `arena:` trong `try:` được giải phóng trước khi `revert` cục bộ chạy |
| Biến stack | Không ảnh hưởng — chỉ đối tượng heap (entity, string, array, dict) dùng sub-arena |
| Escape owned value | Move/assignment/`out` tự động promote tới arena cha hoặc vùng sống đủ lâu |
| Escape borrow | Cấm — `&`/`&mut` không được sống lâu hơn owner hoặc arena nguồn |

**Với dung lượng tường minh:**

```vir
arena(capacity: 1MB):
    var big_buf = arr_new(100000)
    process(big_buf)
end
```

**Quy tắc escape thống nhất:** `arena:` dùng cùng luật ownership/lifetime như
`when`, `loop`, `if` và các scope thông thường. Không có keyword `escape` riêng.

- Owned value được phép thoát bằng move vào owner có lifetime dài hơn hoặc bằng
  `out`. Source binding trở nên không hợp lệ ngay sau move.
- Compiler phải đặt allocation trực tiếp vào arena gần nhất sống đủ lâu. Nếu
  không thể quyết định placement trực tiếp, promotion phải bao phủ toàn bộ
  owned object graph; không được shallow-copy header rồi reset backing storage.
- Borrow `&`/`&mut` tới dữ liệu của sub-arena không được escape. Raw pointer
  không kéo dài lifetime và giữ raw pointer sau khi arena nguồn reset là không
  hợp lệ.
- Khi gặp `end`, compiler chỉ reset/reclaim các allocation không escape. Với
  arena lồng nhau, value được promote tới arena tổ tiên gần nhất thỏa lifetime;
  nếu tiếp tục thoát function thì áp dụng promotion tiếp theo theo §4.8.5.

```vir
func buildResult() -> [int]:
    var result = [0]

    arena:
        let temporary = [1, 2, 3]
        result = temporary          # move; allocation thuộc arena của function
    end                             # sub-arena reset; result vẫn hợp lệ

    out result                      # ownership chuyển cho caller
end.
```

Escape không biến toàn bộ sub-arena thành sống lâu: chỉ owned graph reachable
từ value đã move được promote; các allocation tạm còn lại vẫn được thu hồi hàng
loạt tại `end`.

#### 4.6.1 Lifetime Ngầm Định Và Thu Hồi Bộ Nhớ Trong Vòng Lặp

Các yêu cầu sau áp dụng cho `when ... loop`, `loop` và `for ... do`, làm rõ
`VIR-SPC-0005` §§2.3, 3.2 và 3.5:

Các yêu cầu này nói về owned storage do compiler quản lý. Raw allocations cấp
thấp và arena handles tường minh vẫn chịu nghĩa vụ ownership/release của
allocator API tương ứng; thoát iteration không tự tạo ownership hoặc tự `free`
một raw pointer không có owner.

1. **Lifetime theo từng iteration.** Mỗi lượt lặp là một ranh giới lifetime
   lexical. Allocation tạm không escape PHẢI được thu hồi hoặc tái sử dụng sau
   lần dùng cuối trên mọi đường thoát: kết thúc bình thường, `skip`, `break`,
   `out` và truyền lỗi. Công việc `ensure`/`revert` bắt buộc PHẢI chạy khi dữ
   liệu nó dùng còn sống. Implementation CÓ THỂ bỏ mark/reset vật lý nếu chứng
   minh được không có allocation hoặc lifetime effect quan sát được cần nó.
2. **Escape của owned graph còn sống.** Giá trị owned được move tới binding
   bên ngoài hoặc trả bằng `out` PHẢI hợp lệ theo lifetime của owner đích. Ưu
   tiên đặt trực tiếp vào vùng gần nhất sống đủ lâu; nếu không, phải bảo toàn
   toàn bộ reachable owned graph trước khi reset vùng con. Một graph escape
   KHÔNG ĐƯỢC làm mọi temporary không liên quan sống tới cuối function. Borrow
   và raw pointer không kéo dài lifetime nguồn.
3. **Giới hạn bộ nhớ.** Khi lượng công việc tạm mỗi lượt và live set chương
   trình giữ lại đều bị chặn, bộ nhớ arena tạm KHÔNG ĐƯỢC tăng chỉ vì số lượt
   đã hoàn thành tăng. Việc giữ thêm một kết quả ở mỗi lượt có thể làm live set
   tăng hợp lệ. Đây không phải cam kết RSS O(1) vô điều kiện: retained pages,
   mappings, fragmentation, stack và tài nguyên ngoài cần đo/policy riêng.
4. **Chi phí và tài nguyên.** Reset watermark của arena một segment có
   bookkeeping O(1), không có nghĩa thời gian bằng không. Promotion có thể tốn
   thời gian/bộ nhớ theo kích thước graph; thao tác OS và cleanup có chi phí
   riêng. Reset arena không đóng file, socket hay lock. Dùng cleanup tài nguyên
   thông thường, gồm `ensure`, độc lập với thu hồi RAM.
5. **Arena tường minh.** `arena:` CÓ THỂ tách một pha scratch nhỏ hơn;
   `arena(capacity: N):` CÓ THỂ đặt ngân sách byte. Hai form này không phải điều
   kiện để có lifetime vòng lặp thông thường, không bỏ qua ownership và không
   cho borrow tồn tại sau khi referent bị vô hiệu.

**Trạng thái implementation, không phải semantics ngôn ngữ (2026-11-12).**
`scan_has_local_arena_alloc` hiện duyệt đệ quy để nhận `AstType.ArrayLiteral`;
nó chưa chứng minh allocation effects của helper calls, string, entity hoặc
allocator API tường minh. `stmt_control/loops.vri` tắt reset theo iteration khi
escape scan nhận loop-carried value. Đây là cơ chế bảo toàn bảo thủ, không phải
bằng chứng thu hồi chọn lọc theo graph hoặc retained memory bị chặn. Các hạn
chế này còn là conformance work của `VIR-ISS-0021` / `VIR-ISS-0022`, KHÔNG ĐƯỢC
định nghĩa lại source contract. Trường hợp lifetime/escape chưa hỗ trợ PHẢI
báo diagnostic tường minh, thay vì shallow-copy, reset sai hoặc nhận đã hỗ trợ
hoàn chỉnh.

Verification PHẢI bao phủ allocation qua helper, graph lồng, thay thế outer
accumulator, alias/borrow negatives, mọi đường thoát, O0–O3 và từng backend được
quảng bá. Kiểm tra memory IR/mã máy và đo live memory hoặc OS RSS độc lập.
Test chỉ kiểm stdout không chứng minh việc thu hồi bộ nhớ.

#### 4.6.2 JIT relocation, pinning và OSR

JIT generation transitions khi được chọn tuân VIR-SPC-0001/0002/0003 §8 và
focused memory contract VIR-SPC-0005 §2.4, không tạo ngoại lệ cho §4.6.1:

- Worker/job scratch, artifact storage, code/metadata leases, application-owned
  graphs và suspended task frames có owner/lifetime riêng. Handoff PHẢI xong
  trước reset; giữ code không đồng nghĩa sở hữu user data.
- Relocation native pointers dùng complete verified root/reference maps tại
  cooperative safepoints, giữ legal aliases/cycles/provenance và shared/
  exclusive loans. Không rewrite scalar có bits giống pointer thành root.
  Maps thiếu/stale phải hoãn/từ chối, không đoán theo khoảng địa chỉ.
- Pin chỉ ngăn di chuyển trong ownership/borrow/FFI lifetime hợp lệ sẵn có.
  Raw pointer hoặc pin không tạo owner, kéo dài lexical lifetime, cho dùng sau
  reset hay giữ cả unrelated arena. Untracked raw/FFI references cần legal pin
  hoặc hoãn/từ chối; pin không tương thích layout mới chặn affected transaction.
- Migration giữ complete owned graph và Move/initialization state. Trường/
  kiểu mới cần initialization/migration tường minh; không suy zero/null theo
  type và không tạo hai semantic owners của cùng resource.
- OSR chỉ tại supported safepoints với final code-location, locals/register/
  stack, ownership/borrow/arena và continuation/cleanup maps. Không resurrect
  moved values, chạy lại observable work, mất cleanup hoặc chạy ensure/revert/
  cancel hai lần. FFI/frame chưa hỗ trợ phải hoãn/từ chối; suspended frames và
  pending task payload/results vẫn sống.
- Native unboxed/flat representation (§4.8.10) được giữ. Optional out-of-band
  maps không bắt object headers, boxing, handles hoặc GC/ARC cho mọi value.
  Chi phí scope bookkeeping không chặn trên migration cost, pause hoặc RSS.
- Thread-private scratch/arena không đồng bộ shared heap. Provider allocator
  thực tế PHẢI hỗ trợ concurrency và release-owner protocol cần dùng; native
  stdlib TLSF theo STLB-SPC-0002 không có bảo đảm thread-safe chung.

### 4.7 Allocator API

```vir
# Arena mặc định — tự động tạo bởi compiler cho `main`
var buf = arena_alloc(1024)           # cấp phát 1024 byte từ arena hiện tại
arena_reset()                          # giải phóng toàn bộ cấp phát arena cùng lúc

# Arena tuỳ chỉnh cho các hệ thống con
var scratch = arena_new(64 * 1024)     # arena 64KB
var ptr = arena_alloc_from(scratch, 512)
arena_free(scratch)                    # giải phóng toàn bộ
```

### 4.8 Ownership, Borrow Checker và Move Semantics

Vir có một **borrow checker thời biên dịch** đảm bảo an toàn bộ nhớ mà không cần garbage collector hay reference counting. Borrow checker chạy như một compiler pass trên pipeline IR (sau HIR/MIR lowering phù hợp), trước codegen.

#### Quy tắc Ownership

```
Quy tắc 1:  Mỗi value có ĐÚNG MỘT owner tại mọi thời điểm.
Quy tắc 2:  Khi owner thoát khỏi scope → value bị DROP tự động.
Quy tắc 3:  Value có thể được BORROW:
                &     = shared borrow    (chỉ đọc, nhiều đồng thời)
                &mut  = exclusive borrow (đọc-ghi, một tại một thời điểm)
Quy tắc 4:  Shared borrow (&) và mutable borrow (&mut) KHÔNG đồng thời tồn tại.
Quy tắc 5:  Borrow KHÔNG sống lâu hơn owner.
Quy tắc 6:  MOVE chuyển ownership — owner cũ trở nên không hợp lệ.
```

**Phân loại kiểu:**

| Loại | Kiểu | Ngữ nghĩa |
|------|------|-----------|
| **Copy** | `int`, `i8`–`i64`, `u8`–`u64`, `float`, `bool` | Copy ngầm — không cần borrow |
| **Static** | String literal | Lifetime tĩnh — không cần borrow/move |
| **Move** | `string`, `array`, `entity`, `dict` | Move khi gán; borrow bằng `&`/`&mut` |

#### Cú pháp Ownership

```vir
# Tham số owned — caller move value vào
func process(data: [i32]) -> [i32]:
    out data                        # ownership chuyển cho caller
end.

# Shared borrow — chỉ đọc, không tiêu thụ
func tong_tat_ca(data: &[i32]) -> int:
    var total = 0
    for x in data do
        total = total + x
    end
    out total
end.

# Mutable borrow — quyền ghi độc quyền
func xoa_phan_tu_dau(data: &mut [i32]):
    data[0] = 0
end.
```

#### Move semantics

```vir
# Kiểu Copy — gán là copy, bản gốc vẫn hợp lệ
let x = 10
let y = x           # COPY — x vẫn hợp lệ
print(x + y)        # OK

# Kiểu Move — gán chuyển ownership
let arr = [1, 2, 3]
let arr2 = arr      # MOVE — arr không còn hợp lệ
# print(arr[0])     # LỖI BIÊN DỊCH: dùng giá trị đã move 'arr'

# Để giữ bản gốc, dùng borrow
let s = tong_tat_ca(&arr2)   # shared borrow — arr2 vẫn hợp lệ sau đó
```

#### Xung đột borrow

```vir
let arr = [1, 2, 3]

# OK — nhiều shared borrow
let s1 = tong_tat_ca(&arr)
let s2 = tong_tat_ca(&arr)   # &arr + &arr → OK

# LỖI — shared + mutable borrow chồng chéo
let r = &arr                    # shared borrow bắt đầu
xoa_phan_tu_dau(&mut arr)       # LỖI BIÊN DỊCH: không thể borrow &mut
                                # trong khi shared borrow còn sống
print(r[0])                     # r vẫn trong scope → xung đột
```

#### Auto-drop và phạm vi arena

Đối tượng cấp phát trong arena (`array`, `entity`, `string`, `dict`) được drop tự động khi owner thoát khỏi scope. Borrow checker chèn điểm drop tại đúng vị trí — không cần gọi `free()`.

```vir
func vi_du:
    let arr = [1, 2, 3]     # cấp phát trong function arena
    if dieu_kien do
        let tmp = [4, 5]    # cấp phát trong scope arena (watermark)
        xu_ly(tmp)
    end                      # tmp bị drop ở đây (watermark restore)
    print(arr[0])            # arr vẫn còn sống
end.                          # arr bị drop ở đây (function arena reset)
```

Đối tượng thoát qua `out` hoặc move thuộc owner đích. Compiler phải chọn vùng
sống lâu hơn mọi lần sử dụng theo `VIR-SPC-0005` §2.3. Escape không mặc nhiên
chọn general heap làm allocator.

#### 4.8.5 Động Cơ Phân Tích Thoát & Thăng Cấp Vùng Nhớ 3 Tầng (3-Tier Escape Analysis & Arena Promotion)

Các phân loại sau mô tả cơ hội placement và yêu cầu ownership, không bảo đảm
optimization hoặc số lệnh/chu kỳ độc lập target. Phân tích compile-time chọn
nơi cấp phát/thu hồi; allocation, promotion và cleanup cần thiết vẫn chạy ở
runtime.

- **`NoEscape`:** giá trị đủ điều kiện có thể scalarize, đặt vào register hoặc
  stack. Address-taking, alias, representation và backend có thể vẫn đòi storage
  được cấp phát. Không có bảo đảm zero-instruction.
- **`ScopeEscape`:** giá trị vượt scope con nhưng không vượt lifetime của owner
  đích có thể dùng arena bao ngoài. Chỉ reachable owned graph được bảo toàn;
  allocation con không liên quan được thu hồi theo §4.6.1.
- **`GlobalEscape`:** tên phân loại compiler này có nghĩa value cần vùng sống
  vượt function/scope tạo ra nó, không mặc nhiên là static lifetime. Dùng arena
  của caller/tổ tiên khi đủ; nếu không, dùng heap allocation có ownership và
  release policy rõ ràng. Lifetime task/shared còn phải thỏa contract ownership
  và synchronization tương ứng.

Mô hình này không có ARC ngầm, cycle collector hoặc runtime reference counting.
Heap là cơ chế allocator/lifetime, không chứng minh có GC/RC. Placement/promotion
phải giữ toàn bộ owned graph, quan hệ alias và lifetime đích; raw address không
tạo ownership. Reset/drop không được vô hiệu value còn sống. Xem `VIR-SPC-0005`
về chi phí allocator và §4.6.1 về ranh giới implementation hiện tại.

```vir
func computePipeline(data: [int]) -> [int]:
    var total = 0
    for item in data do
        let scratch = [item, item + 1]
        total = total + scratch[0]
    end                 # scratch không escape iteration của nó
    out [total]         # caller sở hữu kết quả; compiler quyết định placement
end.
```

#### 4.8.6 Tối Ưu Hóa Liên Thủ Tục & Inlining Đa Tầng (IPO & Zero-Cost Abstraction Engine)

Nhằm đảm bảo các lớp trừu tượng nhỏ (getters, math helpers, wrappers, closures) không tạo ra bất kỳ chi phí thực thi nào tại runtime, Compiler tích hợp **Động cơ Inlining & IPO Cascade**:

1. **Inlining Heuristics:**
   - **Leaf Functions ($\le 32$ LIR instructions):** Tự động inline 100%.
   - **Hot Call Sites trong vòng lặp (`loop`, `when`):** Tăng ngân sách inlining lên gấp $3\times$.
   - **Single Call-Site (Hàm chỉ được gọi ở 1 nơi):** Luôn luôn inline để vừa thu nhỏ nhị phân vừa triệt tiêu chi phí gọi hàm.
2. **Hiệu Ứng Thác Tối Ưu Hóa (Optimization Cascade):**
   - Sau khi inlining hoàn tất, compiler tự động kích hoạt chuỗi liên hoàn: **Inlining $\to$ SCCP $\to$ SROA $\to$ DAE $\to$ Constant Folding**.
   - Các biểu thức lồng nhau, kiểm tra biên `clamp`, khởi tạo struct cục bộ biến thành các hằng số hoặc thanh ghi CPU trực tiếp, biến chi phí abstraction thành **0 ns**.

```vir
# Ví dụ: Abstraction đa tầng biến mất hoàn toàn sau khi qua IPO Inlining Cascade:
func ipo_clamp(val: i64, min_v: i64, max_v: i64) -> i64:
    if val < min_v do out min_v end
    if val > max_v do out max_v end
    out val
end.

func vec2_add_and_scale(x1, y1, x2, y2, scale):
    let rx = (x1 + x2) * scale
    let ry = (y1 + y2) * scale
    out ipo_clamp(rx + ry, 0, 100)
end.

# Gọi hàm với hằng số:
# Compiler biến toàn bộ thành đúng 1 lệnh duy nhất: MOV X0, #80
let val = vec2_add_and_scale(10, 20, 5, 5, 2) # -> 80 (0 ns call overhead!)
```

#### 4.8.7 Tối Ưu Hóa Vòng Lặp Đa Diện (Polyhedral Loop Tiling, Fusion & Interchange)

Nhằm tối ưu hóa hiệu suất truy cập bộ nhớ cache L1/L2 của CPU và vượt qua "Bức Tường Bộ Nhớ" (Memory Wall), Compiler tích hợp **Polyhedral Loop Optimization Engine**:

1. **Loop Tiling (Chia khối theo dung lượng L1 Cache 32KB/64KB):**
   - Tự động chia các vòng lặp ma trận hoặc mảng dữ liệu lớn thành các khối (Tile) $B \times B$ vừa khít bộ đệm L1, đảm bảo toàn bộ dữ liệu trong tile được tính toán và tái sử dụng 100% trên L1 Cache trước khi nạp tile tiếp theo.
2. **Loop Fusion (Gộp vòng lặp đồng bộ nhớ):**
   - Hai vòng lặp liền kề duyệt trên cùng một mảng được gộp làm một, giảm số lần nạp dữ liệu từ RAM vào Cache từ 2 lần xuống còn đúng 1 lần duy nhất.
3. **Loop Interchange (Hoán đổi thứ tự chỉ số vòng lặp):**
   - Chuyển đổi bước nhảy bộ nhớ từ `Stride-N` (nhảy cách quãng gây cache miss) sang `Stride-1` (duyệt tuần tự liên tục theo hàng), tăng tốc độ duyệt bộ nhớ lên gấp 5x – 10x.

#### 4.8.8 Phân Vùng Trường Nóng/Lạnh & Đồng Cấp Phát Không Gian (Hot/Cold Splitting & Spatial Co-location)

Nhờ hiểu rõ đồ thị Ownership, Lifetime và Isolate khép kín, Vir sở hữu lợi thế độc quyền trong việc bố trí dữ liệu:

1. **Hot/Cold Field Partitioning:**
   - Tách struct thành 2 phần: **Hot Partition** (các trường được tính toán liên tục trong vòng lặp) được nén chặt vào cùng Cache Line (3 Users / 64B cache line), và **Cold Partition** (metadata, chuỗi, payload) đặt ở vùng nhớ phụ, không làm ô nhiễm L1 D-Cache.
2. **Spatial Co-location (Đồng cấp phát không gian):**
   - Các đối tượng có quan hệ sở hữu và cùng chu kỳ sống (ví dụ `Order` và `OrderItem`) được tự động gom vào **cùng 1 Cache Line 64-byte** trên Arena `X28`. Một lần nạp từ RAM đem theo toàn bộ dữ liệu liên quan, triệt tiêu 100% cache miss thứ hai.
3. **Tự Động Chuyển Đổi AoS $\to$ SoA:**
   - Mảng các struct `[Point(x, y, z)]` được tự động chuyển thành các mảng phẳng `[x...]`, `[y...]`, `[z...]` cho phép lệnh **ARM64 NEON / AVX** nạp trực tiếp vào thanh ghi vector 128-bit.

#### 4.8.9 Tối Ưu Hóa Hạ Mã ARM64, Triệt Tiêu Load/Store & Vector Hóa NEON

Nhằm khai thác tối đa năng lực phần cứng của các vi xử lý hiện đại (Apple Silicon M-Series, ARM Neoverse), Compiler tích hợp tầng tối ưu hóa mã máy ARM64 chuyên sâu:

1. **Instruction Selection & Immediate Folding:**
   - Thay thế chuỗi 6-8 lệnh trung gian (`MOV #imm + STR + LDR + OP`) bằng 1 lệnh ARM64 trực tiếp dạng tức thời: `AND/ADD/SUB/EOR Xd, Xn, #imm` (tiết kiệm 85% số lệnh trong vòng lặp tính toán).
2. **Redundant Load/Store Elimination:**
   - Tự động nhận diện và xóa bỏ các cặp lệnh `STR Xr, [sp, #off]` theo sau bởi `LDR Xr, [sp, #off]`, chuyển tiếp trực tiếp giá trị trên thanh ghi mà không chạm vào bộ nhớ stack.
3. **Register Pressure Tuning & Temp Allocation:**
   - Tận dụng 8 thanh ghi tạm `X8..X15` cho các biểu thức trung gian thay vì cấp phát ô nhớ stack `[x29, #offset]`.
4. **Instruction Scheduling (Load-to-Use Latency Hiding):**
   - Tái sắp xếp các lệnh độc lập xen vào giữa lệnh `LDR` và lệnh tiêu thụ đầu tiên, che giấu hoàn toàn độ trễ 3–4 chu kỳ CPU (Load-use pipeline stall).
5. **ARM64 NEON 128-bit SIMD Vector Lowering:**
   - Tự động hạ mã các vòng lặp tính toán song song thành các lệnh vector 128-bit trên thanh ghi `V0..V31` (`ADD/SUB V0.2D, V1.2D, V2.2D` hoặc `EOR V0.16B, V1.16B, V2.16B`), tăng thông lượng tính toán lên gấp 2x – 4x.

#### 4.8.10 Thiết Kế ABI Không Chi Phí & Ngữ Nghĩa Nguyên Thủy (Zero-Cost ABI & Semantics)

Nhằm đảm bảo runtime không âm thầm tạo ra "Thuế Vô Hình" (Invisible Tax):

1. **Raw Unboxed Primitives:** Mọi kiểu `int, i64, u64, float` là số nguyên thô 64-bit trực tiếp trên thanh ghi CPU, không bao giờ bị đóng hộp (boxing) hay type-tagging.
2. **Zero-Stack Tuple Returns:** Các hàm trả về tuple `(a, b)` hoặc `Result` trả thẳng giá trị trên cặp thanh ghi `X0, X1`, triệt tiêu 100% chi phí cấp phát bộ nhớ.
3. **Leaf Function Frame Stripping:** Các hàm lá không lưu `X29/X30` hay thay đổi `SP`, thực thi thuần trên thanh ghi và `RET` trong 1 chu kỳ.
4. **Flat POD Struct Layout:** Struct chỉ gồm các trường phẳng liên tiếp trong bộ nhớ, **0 byte metadata header**, không tốn chi phí vtable hay GC tags.

#### 4.8.11 Inline Bump Arena Fast-Path & Chế Độ Địa Chỉ Hóa ARM64

1. **Inline Bump Arena Fast-Path trên Pinned Register `X28`:**
   - Trong các vòng lặp cấp phát, lệnh gọi `arena_alloc` được tự động inline thành đúng 2 lệnh máy trần trụi (`MOV Xd, X28; ADD X28, X28, #sz`), triệt tiêu 50 lệnh call overhead và stack frame thrashing.
2. **ARM64 Post-Index & Register-Offset Addressing Modes:**
   - Tự động hạ các thao tác mảng/byte thành `LDRB Wt, [Xn, Xm]` / `LDRB Wt, [Xn], #1` và `STRB Wt, [Xn, Xm]`.
3. **Register-Resident Loop Induction Variables:**
   - Khóa chặt toàn bộ biến lặp (`hash`, `i`, `mult`, `p`, `count`) trong các thanh ghi `X19..X26` trong suốt vòng lặp, nghiêm cấm sinh lệnh `STR/LDR` ra stack trong thân loop.

#### Vị trí borrow checker trong pipeline

```
AST → HIR → MIR → ★ Borrow Check ★ → LIR → Optimizer → Codegen
                        │
                        ├── Suy luận ownership
                        ├── Kiểm tra xung đột borrow
                        ├── Phân tích lifetime
                        └── Chèn điểm drop
```

(Chi tiết opcode/pass: xem module compiler và [`ARCHITECTURE.md`](VIR-SPC-0001_vir_architecture.md); không còn pipeline “Q-IR” phẳng làm chuẩn.)

**Chi phí biên dịch:** +5–10% thời gian biên dịch cho borrow check pass. Không có runtime overhead — tất cả kiểm tra được giải quyết tại thời điểm biên dịch.

---

## 5. Biến & Hằng số

### 5.1 Khai báo biến

```vir
var counter = 0           # có thể thay đổi, kiểu tự suy luận
var name: string = "Vir"  # có thể thay đổi, kiểu tường minh
let result = compute()    # không thể thay đổi sau khi gán
```

- `var` — biến có thể thay đổi (mutable)
- `let` — ràng buộc bất biến (immutable)

#### 5.1.1 Candidate của nhóm khai báo và phân giải phép gán

`var`, `let` hoặc `const` mở một **declaration mode đang active**. Binding có
keyword là khai báo tường minh, bất kể nằm cùng dòng với keyword hay sau một
hoặc nhiều newline.

Sau binding đầu tiên, các form sau là **binding candidate**:

```ebnf
bare-binding-candidate    := IDENT "=" expression
typed-binding-candidate   := IDENT ":" type ["=" expression]
pattern-binding-candidate := binding-pattern "=" expression
```

Các candidate tách bằng separator thống nhất (§1.0). Vì vậy nhiều candidate
trên cùng dòng bắt buộc có `;`. Dòng trống và comment không làm đổi declaration
mode. **Indentation chỉ để trình bày:** đổi cột thụt lề MUST NOT làm đổi thành
viên nhóm, loại symbol, mutability, diagnostic hoặc hành vi runtime.

Phân loại theo thứ tự trái sang phải và mang tính normative:

1. Binding có keyword luôn là declaration trong scope hiện tại. Nó có thể
   shadow một binding ở scope ngoài một cách tường minh.
2. Candidate có type annotation hoặc destructuring chỉ có thể là declaration
   và kế thừa loại `var`, `let` hoặc `const` đang active. Quy tắc
   duplicate/shadowing thông thường vẫn áp dụng; không diễn giải các form này
   thành assignment.
3. Với bare `name = expression`, resolve `name` trong lexical environment nhìn
   thấy tại đúng vị trí source đó.
4. Nếu tìm thấy symbol accessible, candidate là assignment. Các quy tắc về
   mutability, symbol kind có thể gán, ownership và type áp dụng bình thường.
5. Nếu không tìm thấy symbol accessible, candidate là declaration mới kế thừa
   loại `var`, `let` hoặc `const` đang active.
6. Sau khi lookup chọn assignment, mọi lỗi assignment đều terminal. Compiler
   MUST NOT thử lại candidate như một declaration.
7. Candidate được phân loại là assignment không kết thúc declaration mode;
   candidate chưa resolve về sau vẫn kế thừa loại đang active.
8. Resolve initializer của declaration mới trước khi đưa binding mới vào scope,
   rồi mới cho các candidate sau nhìn thấy nó. Declaration xuất hiện muộn hơn
   trong source MUST NOT làm đổi phân loại của candidate trước đó chỉ vì
   implementation pre-register symbol.

Declaration mode đang active kết thúc trước:

- keyword `var`, `let` hoặc `const` khác, keyword đó mở mode mới;
- logical statement không phải binding candidate;
- `end`, `end.`, hết ngữ cảnh block/module hiện tại hoặc hết file.

Compound assignment (`+=`, `-=` và các form tương tự), field assignment, index
assignment và swizzle assignment là assignment statement, không phải binding
candidate. Chúng kết thúc declaration mode trước khi được parse và không bao
giờ tạo binding theo quy tắc này.

Ngoài declaration mode đang active, bare `name = expression` dùng cùng lookup
theo vị trí source: nếu có symbol accessible thì đó là assignment; nếu không,
Vir khai báo một `var` mutable ngầm định trong lexical scope hiện tại. Form
ngầm định này không bao giờ kế thừa keyword khai báo trước đó. Structured hoặc
compound assignment có base chưa resolve là lỗi, không phải implicit
declaration.

Do đó bare reference tới binding accessible ở scope ngoài là assignment, không
phải shadowing. Muốn tạo binding mới cùng tên phải dùng declaration syntax
tường minh: keyword khai báo mới, hoặc typed/pattern declaration không nhập
nhằng tại nơi form đó được phép.

Hai layout sau có semantics giống hệt nhau:

```vir
var a = 10
    b = 20
    a = 30
    c = 40
```

```vir
var a = 10
b = 20
a = 30
c = 40
```

Cả hai đều khai báo mutable `a`, `b`, `c`; `a = 30` gán lại binding đầu tiên.
Cùng phép phân loại áp dụng cho `let` và `const`: candidate chưa resolve kế
thừa immutable/compile-time constness, còn assignment tới binding immutable
phải lỗi mà không fallback thành declaration.

Assignment tới scope ngoài và shadowing tường minh là hai thao tác khác nhau:

```vir
func example:
    var outer = 1
    if true do
        let first = 2
        outer = 3       # gán vào outer var accessible; let mode vẫn active
        second = 4      # binding immutable mới kế thừa từ let
        var outer = 6   # nhóm var tường minh mới; shadow outer trong block này
    end
end.
```

Assignment tới candidate immutable là lỗi terminal:

```vir
let first = 1
first = 2           # lỗi: assignment vào first; không bao giờ là declaration mới
```

Candidate có type và destructuring chỉ là declaration; nhóm cùng dòng dùng
`;`:

```vir
var
    count: int = 2
    (left, right) = split()

const MIN = 1; MAX = 10
```

### 5.2 Hằng số

```vir
const PI = 3.14159
const MAX_SIZE = 1024
const BANNER = "Hello Vir"
```

Hằng số dùng `=` để gán giá trị (giống biến). Được tính tại thời điểm biên dịch, không thể gán lại.

### 5.3 Biến cấp module

```vir
var
    counter: int;
    mode: string
```

Biến cấp module có thể truy cập từ mọi hàm trong module. Dùng `share` để mở cho module khác.

**Nhóm `var` dùng separator thống nhất (§1.0):** `;` hoặc xuống dòng giữa các
phần tử. Xuống dòng mà vẫn có `;` cuối dòng → **vẫn chấp nhận**. Candidate,
ranh giới nhóm, phân loại assignment và tính độc lập với indentation tuân theo
§5.1.1.

```vir
var
    x: int
    y: int
    z: int
```

```vir
var
    x: int;
    y: int;
    z: int
```

```vir
var x: int; y: int; z: int    # cùng dòng → bắt buộc ;
```

### 5.4 Gán lại

```vir
var x = 5
x = x + 1         # gán lại
x = compute(x)    # gán lại từ kết quả hàm
```

Bare reassignment dùng lookup theo vị trí source tại §5.1.1. Nếu có binding
visible thì gán vào binding đó; target immutable hoặc không thể gán tạo lỗi
terminal. Nếu không có binding visible và không có declaration mode active,
bare form đơn giản tạo một `var` mutable ngầm định trong lexical scope hiện tại.

---

## 6. Hàm (Functions)

### 6.1 Hàm cơ bản

```vir
func add(a, b):
    out a + b
end.
```

- `func <tên>(<tham số>):` — định nghĩa hàm
- `out` — **một nghĩa duy nhất: đưa kết quả ra ngoài.** Khác nhau chỉ ở **đích đến**, không đổi nghĩa từ khoá:
  - `out <biểu_thức>` trong thân hàm → giá trị trả về (thay `return`)
  - nhóm tham số `out` (§14) → ghi kết quả vào slot đầu ra cho bên gọi
  - `out <biểu_thức>` trong `map` (§20) → phần tử đưa vào chuỗi/mảng kết quả
- `end.` — đóng thân hàm (khối định nghĩa)

Đây là **keyword reuse với ngữ nghĩa thống nhất**, không phải ba nghĩa `out` tách rời.

### 6.2 Tham số có kiểu — hai dạng (chỉ hai)

Cả **dạng ngoặc `()`** và **dạng khối `in` / `ref` / `out`** đều hợp lệ — dev chọn theo ngữ cảnh. Ngôn ngữ **không** bắt buộc một trong hai.

**Quy ước mã nguồn Vir** (`virc_*.vri`, stdlib khi đồng bộ): trình bày rõ — **1–2 tham số** ưu tiên `()`; **≥ 3 tham số** dùng khối `in` (hoặc `ref` / `out` khi cần). Đây là style nội bộ, không phải lỗi biên dịch nếu user viết ngược lại.

**Sai** — không đặt từ khoá nhóm `in` bên trong `()` (`in` là mặc định; không ai khai báo `in` trong ngoặc):

```vir
# SAI
func add(
    in
        a: Int;
        b: Int
):
    out a + b
end.
```

**Đúng — dạng 1: ngoặc `()`** — danh sách trong ngoặc; tách bằng `;` (nhiều dòng) hoặc `,` (một dòng). Được dùng **`ref`** trước tên tham số (tham chiếu). Không dùng `in` trong `()`.

```vir
func add(
        a: Int;
        b: Int
) -> Int:
    out a + b
end.

func increment(ref x: Int):
    x = x + 1
end.

func swap(ref a: Int, ref b: Int):
    var tmp = a
    a = b
    b = tmp
end.
```

Dạng rút gọn (mặc định theo giá trị — không cần viết `in`):

```vir
func add(a, b):
    out a + b
end.

func add(a: Int, b: Int) -> Int:
    out a + b
end.
```

**Đúng — dạng 2: khối `in` / `ref` / `out`** — `func tên:` rồi nhóm tham số **ngoài** ngoặc (chi tiết §14). Ở đây `in` mới có ích (nhóm nhiều tham số / tách `ref`/`out`):

```vir
func add:
    in
        a: Int;
        b: Int

    out a + b
end.
```

### 6.3 Nhiều tham số

Ba tham số trở lên — trong mã nguồn Vir dùng khối `in` (user code vẫn được viết `func clamp(value, lo, hi):` nếu muốn):

```vir
func clamp:
    in
        value
        lo
        hi
    if value < lo do
        out lo
    end
    if value > hi do
        out hi
    end
    out value
end.
```

### 6.4 Đối số có tên

Separator thống nhất (§1.0): `;` hoặc xuống dòng giữa các named-arg. Cùng dòng → bắt buộc `;`.

**Khuyến nghị:** vài arg ngắn → **một dòng** với `;`. Chỉ xuống dòng khi danh sách dài / cần chú thích từng arg — khi đó ghi `;` sau mỗi arg (trừ cuối); chỉ newline không `;` vẫn hợp lệ nhưng khó đọc.

```vir
sum(a = 5; b = 10)

# dài / cần chú thích từng dòng
sum(
    timeout = 30;
    retry = true;
    path = "/tmp/out"
)
```

**Không nhầm với khởi tạo field entity.** Hai grammar khác nhau — có chủ đích:

| | Entity / literal | Lời gọi hàm (named-arg) |
|--|------------------|-------------------------|
| Ngữ nghĩa | Khởi tạo **field** | Bind **argument → parameter** |
| Cú pháp | `IDENT : expr` | `IDENT = expr` |
| Danh sách | field list → `,` (hoặc xuống dòng trong ngoặc, theo list phẳng) | argument list → separator §1.0 (`;` \| `NEWLINE`) |
| Ví dụ | `User(name: "A", age: 30)` | `f(a = 1; b = 2)` |

```text
field_initializer := IDENT ":" expr     # association tên → giá trị field
named_argument    := IDENT "=" expr     # truyền giá trị cho parameter
```

`:` mang nghĩa association (cùng họ `x: Int`, `name: "Alice"`).  
`=` mang nghĩa gán/truyền giá trị cho tham số (`timeout = 10`).  
Không gộp hai khái niệm này thành một “gán theo tên” rồi kết luận bất nhất.

### 6.5 Thứ tự khai báo

Function definition trong một source unit được thu thập không phụ thuộc thứ tự
source. Một lời gọi có thể tham chiếu function được định nghĩa phía sau mà không
cần declaration riêng. Foreign declaration không có body phải dùng form có đầy
đủ kiểu `extern func`, `extern from ... func` hoặc binding đã quy định tại §15.

### 6.6 Hàm bậc cao (Higher-Order Functions)

Hàm có thể được truyền như giá trị:

```vir
func double(x):
    out x * 2
end.

func apply(f, value):
    out f(value)
end.

func main:
    var f = double        # giá trị hàm có kiểu
    print f(5)            # → 10
    print apply(double, 7) # → 14
end.
```

### 6.7 Đệ quy

```vir
func factorial(n):
    if n <= 1 do
        out 1
    end
    out n * factorial(n - 1)
end.
```

### 6.8 Bảo vệ phạm vi (ensure / revert)

Xem [§13 Xử lý lỗi](#13-xử-lý-lỗi--throw--ensure--revert).

---

## 7. Entity & Packed Entity

### 7.1 Entity (cấu trúc)

```vir
entity User:
    name: string
    age: int
end.
```

**Tạo thực thể:**

```vir
var u = User(name: "Alice", age: 30)
print(u.name)          # truy cập field
u.age = 31             # gán field
```

Đây là **field initializer** (`name: expr`), không phải named-arg. Xem phân biệt với `f(a = 1)` ở §6.4.

**Bố trí nội bộ:** Arena-allocated, field được đánh địa chỉ theo chỉ mục slot.

### 7.2 Phương thức (Method)

Vir hỗ trợ phương thức được khai báo trực tiếp bên trong `entity`. Phương thức tự động nhận `this` là tham số ngầm định.

```vir
entity Account:
    balance: int

    method deposit(amount: int):
        this.balance = this.balance + amount
    end

    method withdraw(amount: int):
        if amount > this.balance do
            throw 1
        end
        this.balance = this.balance - amount
    end

    method get_balance: int
        out this.balance
    end
end.

func main:
    var acc = Account(balance: 1000)
    acc.deposit(500)
    acc.withdraw(200)
    print(acc.get_balance())     # → 1300
end.
```

`method` là khai báo member thuộc `entity`, không phải khai báo ở cấp
module. Method đóng bằng `end`; entity sở hữu đóng bằng `end.`. Phần mở
rộng ở cấp module dùng `func` với tham số receiver đầu tiên tường minh
và có thể gọi qua UFCS. `method` ở cấp module là không hợp lệ.

Hợp đồng khai báo tập trung, bao gồm ownership, `this` ngầm định và dấu
kết thúc khối, được quy định chuẩn tắc trong `VIR-SPC-0022`.

Ngoài ra, UFCS vẫn hoạt động — bất kỳ hàm nào có tham số đầu tiên tên `this` đều gọi được bằng cú pháp dấu chấm:

```vir
func display(this: User):
    print("User: $this.name, tuổi: $this.age")
end.

var u = User(name: "Alice", age: 30)
u.display()              # tương đương display(u)
```

Xem [§11 UFCS](#11-ufcs--cú-pháp-gọi-hàm-đồng-nhất) để biết chi tiết.

### 7.3 Packed Entity (cấu trúc gọn)

`packed entity` đảm bảo bố trí bộ nhớ liên tiếp, không padding — phục vụ FFI, memory-mapped I/O và giao thức nhị phân.

```vir
packed entity Vec2:
    x: int
    y: int
end.

packed entity TCPHeader:
    src_port: u16
    dst_port: u16
    seq_num: u32
    ack_num: u32
    flags: u16
end.
```

| Thuộc tính | `entity` | `packed entity` |
|-----------|----------|-----------------|
| Bố trí bộ nhớ | Arena slots | Liên tiếp, không padding |
| Truy cập field | Chỉ mục slot | Offset byte |
| Canh chỉnh | Phụ thuộc nền tảng | Canh 1 byte |
| Dùng cho | Mục đích chung | FFI, mmap, phần cứng |
| `sizeof` | Runtime | Compile-time (`Σ kích_thước_field`) |

**Sử dụng giống entity thường:**

```vir
var v = Vec2(x: 3, y: 4)
print(v.x)                 # → 3
```

---

## 8. Enum & Tagged Union

Vir hỗ trợ hai dạng Enum: **Fieldless Enum** (enum không mang payload, unboxed integer) và **Tagged Union** (enum mang payload, arena-allocated struct).

### 8.1 Fieldless Enum (Immediate Integer)

Fieldless enum là tập hợp các hằng số nguyên bắt đầu từ `0` (hoặc tag tùy biến). Giá trị được lưu trực tiếp dưới dạng số nguyên 64-bit unboxed (`Copy` semantics), hoàn toàn không tốn chi phí cấp phát bộ nhớ heap.

```vir
enum Color:
    Red
    Green
    Blue
end.

enum Priority:
    Low
    Medium
    High
end.
```

**Truy cập và so sánh:**

```vir
var c = Color.Red
if c == Color.Green do
    print("Đi!")
end
```

### 8.2 Tagged Union / Payload Enum

Khi một enum có ít nhất một biến thể (variant) mang tham số (payload), enum đó trở thành **Tagged Union**. Biến thể có thể chứa một hoặc nhiều trường dữ liệu, đồng thời hỗ trợ tham số kiểu tổng quát (Generics).

```vir
enum Option of (T):
    Some(value: T)
    None
end.

enum Result of (T, E):
    Ok(value: T)
    Err(error: E)
end.

entity Point:
    x: int
    y: int
end.

enum Event:
    Click(x: int, y: int)
    Message(content: string)
    Located(pos: Point)
    Idle
end.
```

### 8.3 Cú pháp khởi tạo (Constructor)

Có thể khởi tạo variant thông qua 2 hình thức:
1. **Dấu chấm (`Enum.Variant`)**: `Option.Some(42)`
2. **Không định danh tiền tố (`Variant`)**: `Some(42)` (chỉ hợp lệ khi tên variant là duy nhất trong phạm vi chương trình).

`Enum::Variant` **không phải cú pháp Vir hợp lệ**. Token `::` không tồn tại trong ngôn ngữ; compiler phải từ chối nó ở mọi ngữ cảnh cú pháp.

```vir
let a = Option.Some(10)
let b = Some(20)
let c = Option.None
```

### 8.4 Khớp mẫu `case` (Pattern Matching)

Để giải nén dữ liệu từ Tagged Union, sử dụng cấu trúc điều khiển `case` (grammar đầy đủ: §21):

```vir
case a
    Option.Some(val):
        print(val)
    Option.None:
        print(0)
    else print(-1)
end
```

- Các biến binder (`val`) tự động suy diễn kiểu dữ liệu theo khai báo của variant (`string`, `Point`, `int`, v.v.).
- Nhánh mặc định: `else …` — **continuation**, **không** có dấu hai chấm (`else:`, xem §21).
- **Cấm so sánh trực tiếp**: Không cho phép dùng toán tử `==` hoặc `!=` trực tiếp trên hai biểu thức Tagged Union mang payload (báo lỗi `E3043`), bắt buộc phải sử dụng `case`.
- Ranh giới arm theo **case-pattern grammar** (`pattern ":"`), không phải arbitrary `expr:` — tránh nhầm statement trong thân arm với arm mới (§21.1).

### 8.5 Bố cục bộ nhớ & ABI (ABI Memory Layout)

Mọi instance của Tagged Union được cấp phát thông qua bump allocator `rt_alloc`:

| Offset (Byte) | Kích thước | Trường | Ý nghĩa |
|---|---|---|---|
| `0` | 4 byte | `tag` (`u32`) | Chỉ số variant (0, 1, 2, ...), giới hạn trong phạm vi `u32`. |
| `4` | 4 byte | `padding` | Đệm 4 byte để đảm bảo căn chỉnh 8-byte cho payload. |
| `8 + i * 8` | 8 byte | `slot[i]` | Từ 64-bit lưu trữ tham số thứ `i` (nguyên, thực, con trỏ chuỗi hoặc entity). |

- Biến thể không mang payload trong Tagged Union (ví dụ `Option.None`) cũng được cấp phát ô nhớ 8-byte với `tag = 1` và 0 payload slot để đảm bảo an toàn con trỏ.
- Dung lượng cấp phát cho mọi biến thể của cùng một enum bằng `8 + max_variant_payload_slots * 8`.

### 8.6 Danh mục Mã Lỗi Semantic (Diagnostics)

Trình biên dịch Vir kiểm tra chặt chẽ các quy tắc sau ở giai đoạn Semantic Analysis:

| Mã lỗi | Mô tả |
|---|---|
| `E3031` | Sai số lượng tham số trong lệnh gọi constructor của enum. |
| `E3032` | Khớp mẫu `case` không vét cạn (non-exhaustive) thiếu biến thể và không có nhánh `else`. |
| `E3033` | Biến thể không tồn tại trong enum (`Unknown variant`). |
| `E3034` | Tiền tố enum không khớp với kiểu của biểu thức `case` (`Wrong enum qualifier`). |
| `E3035` | Trùng lặp nhánh kiểm tra biến thể trong `case` (`Duplicate arm`). |
| `E3036` | Nhánh `case` không thể chạm tới vì nằm sau nhánh `else` (`Unreachable arm`). |
| `E3037` | Sai số lượng biến binder hứng payload trong mẫu `case`. |
| `E3038` | Tên biến thể không định danh bị nhập nhằng giữa nhiều enum (`Ambiguous unqualified variant`). |
| `E3039` | Trùng lặp tag số nguyên khi định nghĩa enum. |
| `E3040` | Tag enum vượt quá giới hạn biểu diễn của `u32` (`Invalid tag range`). |
| `E3041` | Trùng lặp tên biến binder trong cùng một mẫu `case`. |
| `E3042` | Xung đột tham số kiểu generic giữa enum và giá trị truyền vào (`Generic type mismatch`). |
| `E3043` | Dùng toán tử so sánh bằng/khác trên Tagged Union mang payload thay vì dùng `case`. |

---

## 9. Luồng điều khiển

### 9.1 If / Eif / Else

```vir
if x > 10 do
    print(x)
eif x > 5 do
    print("trung bình")
else
    print("nhỏ")
end
```

- `eif` thay thế `elif`/`else if`
- `else` không có dấu hai chấm
- `end` đóng toàn bộ chuỗi `if` / `eif` / `else` (khối điều khiển — không dùng `end.`)

### 9.2 Vòng When (while)

```vir
when x > 0 loop
    x = x - 1
end
```

### 9.3 Vòng For phạm vi

```vir
for i in 0..10 do
    print i         # in từ 0 đến 9
end
```

`in` ở đây là thành phần cú pháp `for` (“duyệt trong”), **không** phải section keyword nhóm tham số. Phân biệt với `in` §14: xem ghi chú đầu §14.

### 9.4 Vòng Loop (vô hạn)

```vir
loop
    if done do
        break
    end
end
```

### 9.5 Loop N (đếm)

```vir
loop 5:
    print 7         # in 7 năm lần
end
```

**`loop` — một nghĩa, nhiều production liên quan vòng lặp (không phải overload):**

Ở mọi dạng, `loop` chỉ nói: **phần sau sẽ được lặp.** Khác nhau nằm ở **điều kiện / số lần**, không đổi nghĩa từ khoá.

| Dạng | Ý nghĩa |
|------|---------|
| `loop … end` | Lặp vô điều kiện (đến `break`) — như `for (;;)` / Rust `loop` |
| `when cond loop … end` | Lặp khi điều kiện còn đúng — `when` cung cấp điều kiện; `loop` mở thân |
| `loop N: … end` | Lặp đúng N lần |

Không coi `loop` là keyword đa nghĩa gây nhầm — cùng keyword trong các quy tắc ngữ pháp vòng lặp có liên quan.

### 9.6 Break / Skip

```vir
break        # thoát vòng lặp gần nhất
skip         # nhảy sang vòng tiếp theo (thay thế 'continue')
```

---

## 10. Toán tử

### 10.1 Số học

| Toán tử | Mô tả | Ưu tiên |
|---------|-------|---------|
| `^` | Luỹ thừa | 30 |
| `*` | Nhân | 20 |
| `/` | Chia | 20 |
| `%` | Phần trăm (ví dụ `10%` = 0.1) — **không** phải chia dư | 18 |
| `mod` | Phần dư / modulo (ví dụ `7 mod 3` = 1) | 18 |
| `+` | Cộng | 16 |
| `-` | Trừ | 16 |

> **Lưu ý:** Dùng `mod` cho số dư. `%` là toán tử phần trăm, không thay cho modulo.

**Quy tắc luỹ thừa vô hướng `^`:**

- `^` kết hợp phải: `2^3^2` được hiểu là `2^(3^2)` và cho kết quả `512`.
- Với cơ số và số mũ nguyên, số mũ không âm cho kết quả nguyên. `x^0` bằng
  `1`, kể cả `0^0`. Tràn số tuân theo chính sách wrapping của kiểu nguyên đích.
- Số mũ âm là hợp lệ và cho kết quả `float` binary64, tương đương
  `1.0 / (x^abs(n))`. Phần trị được tính trong miền số thực để phép luỹ thừa
  nguyên trung gian bị tràn không làm sai kết quả.
- `^` (ưu tiên 30) gắn chặt hơn các toán tử tiền tố một ngôi (`-`, `!`, `&`, `&mut` ở mức 28): `-x^2` có nghĩa `-(x^2)` và `!x^2` có nghĩa `!(x^2)`. Số mũ một ngôi ở vế phải (`2^-3`) vẫn hợp lệ vì `^` kết hợp phải và phân tích toán hạng mũ một ngôi.
- Có thể viết trực tiếp (`2^-3`), có ngoặc (`2^(-3)`), dùng hằng số hoặc biểu
  thức hằng. Cơ số âm giữ dấu theo tính chẵn/lẻ của số mũ:
  `(-2)^-3 == -0.125`, `(-2)^-2 == 0.25`.
- `0` với số mũ âm tạo dương vô cực theo quy tắc chia cho 0 của IEEE-754.
  Compiler phải xử lý toàn bộ miền số mũ nguyên có dấu, kể cả giá trị nhỏ
  nhất, mà không bị tràn khi lấy độ lớn.
- Dạng thiếu toán hạng như `2^`, `^2`, `2^^3` hoặc `2^-` là lỗi cú pháp;
  chúng không được nhầm với một số mũ âm hợp lệ.

### 10.2 So sánh

| Toán tử | Mô tả | Ưu tiên |
|---------|-------|---------|
| `==` | Bằng | 5 |
| `!=` | Khác | 5 |
| `?=` | Bằng an toàn (nil-safe) | 5 |
| `?=/=` | Khác an toàn | 5 |
| `>` | Lớn hơn | 6 |
| `<` | Nhỏ hơn | 6 |
| `>=` | Lớn hơn hoặc bằng | 6 |
| `<=` | Nhỏ hơn hoặc bằng | 6 |

### 10.3 Logic

| Toán tử | Mô tả | Ưu tiên |
|---------|-------|---------|
| `&` | AND logic (ngắn mạch) | 3 |
| <code>&#124;&#124;</code> | OR logic (ngắn mạch) | 2 |
| `!` | NOT logic (unary) | 28 |

> **Đa nghĩa theo ngữ cảnh của `&`:** `&` được phân giải rành mạch theo ngữ cảnh cú pháp — tiền tố `&expr` / `&mut expr` (mượn tham chiếu, mức 28), chú thích kiểu `&T` (§4.8), và toán tử nhị phân `a & b` (AND logic, mức 3; kèm nhánh tương thích số nguyên được ghi nhận theo quy tắc migration).

### 10.4 Thao tác bit

| Từ khoá | Mô tả | Ưu tiên |
|---------|-------|---------|
| `shl` | Dịch trái | 14 |
| `shr` | Dịch phải | 14 |
| `and` | AND bit | 12 |
| `xor` | XOR bit | 11 |
| `or` | OR bit | 10 |
| `bnot(x)` | NOT bit (một ngôi, dạng gọi tiền tố) | — |
| `__not(x)` | NOT bit — bí danh của `bnot`, giữ cho tương thích trình biên dịch | — |

### 10.5 Đặc biệt

| Toán tử | Mô tả | Ưu tiên |
|---------|-------|---------|
| `.` | Truy cập thành viên / gọi UFCS | 40 |
| `?.` | Truy cập thành viên an toàn | 40 |
| `?` | Kiểm tra tồn tại | — |
| `:~` | So khớp mẫu | 8 |
| `>>` | Ép kiểu | 26 |
| `as` | Chuyển đổi kiểu | 26 |

### 10.6 Phép gán

```vir
x = 10               # gán đơn giản
x = x + 1            # gán từ biểu thức
x += 1               # compound assignment (tương đương x = x + 1)
x -= 1
```

Compound (`+=`, `-=`, …) hợp lệ. Đặc biệt dùng trong RMW nguyên tử: `lock x += 1`, `x!! += 1` (§24.4).

---

## 11. UFCS — Cú pháp gọi hàm đồng nhất

Bất kỳ hàm nào cũng có thể gọi bằng cú pháp dấu chấm trên đối số đầu tiên. Điều này cho phép gọi như phương thức mà không cần hệ thống class.

### 11.1 UFCS cơ bản

```vir
func double(val):
    out val * 2
end.

func add_n(val, n):
    out val + n
end.

var x = 10
var a = x.double()           # → double(10) → 20
var b = x.add_n(5)           # → add_n(10, 5) → 15
```

### 11.2 Từ khoá `this`

Khi tham số đầu tiên của hàm được đặt tên `this`, nó báo hiệu hàm được thiết kế cho UFCS:

```vir
func scale(this, n):
    out this * n
end.

func clamp(this, lo, hi):
    if this < lo do out lo end
    if this > hi do out hi end
    out this
end.

var x = 7
print x.scale(3)             # → 21
print x.clamp(0, 10)         # → 7
print 15.clamp(0, 10)        # → 10 (hoạt động trên literal)
```

### 11.3 Chuỗi UFCS (Chaining)

```vir
var result = x.double().add_n(3).clamp(0, 100)
# tương đương: clamp(add_n(double(x), 3), 0, 100)
```

### 11.4 UFCS trên Entity

```vir
entity User:
    name: string
    age: int
end.

func display(this: User):
    print("User: $this.name, tuổi: $this.age")
end.

var u = User(name: "Alice", age: 30)
u.display()                  # → display(u)
```

**Quy tắc giải quyết:**

| Cú pháp | Ý nghĩa |
|---------|---------|
| `x.foo` | Luôn là **truy cập field** — không bao giờ gọi hàm |
| `x.foo()` | Gọi hàm — xét theo thứ tự bên dưới |
| `x.foo(a, b)` | Gọi hàm có đối số — giải quyết như trên |

Khi compiler gặp `x.foo(args)`:
1. Nếu `foo` là `method` của entity type → gọi method (implicit `this`)
2. Nếu `foo` là **callable field** (field có kiểu hàm cấu trúc) → gọi gián tiếp qua giá trị field
3. Nếu tồn tại hàm `foo(x, args)` → gọi UFCS
4. Nếu không → lỗi biên dịch

Việc chọn method hoặc callable field là terminal theo tên: lỗi arity hay type
sau khi chọn phải là lỗi biên dịch và KHÔNG ĐƯỢC fallback sang ứng viên có độ
ưu tiên thấp hơn. Field cùng tên nhưng không callable không phải ứng viên gọi
và KHÔNG ĐƯỢC ngăn bước 3. Xem `VIR-SPC-0023`.

Bước 2 cho phép pattern hướng sự kiện (event-driven) — entity field lưu callback:

```vir
entity Button:
    label: string
    on_click: func()        # field giá trị hàm có kiểu
end.

func handle_click:
    print("đã nhấn!")
end.

var btn = Button(label: "OK", on_click: handle_click)
btn.on_click()              # bước 2 → gọi gián tiếp qua giá trị field
```

> **Lưu ý:** `btn.on_click` (không có ngoặc) vẫn là truy cập field — đọc giá trị hàm có kiểu. `btn.on_click()` (có ngoặc) **gọi** giá trị đó và chỉ truyền các đối số được viết trong cặp ngoặc. Gọi callable field không tự chèn `btn` làm receiver ngầm định.

Chỉ field được khai báo bằng kiểu hàm cấu trúc, `func(P...) -> R` hoặc dạng không trả kết quả `func(P...)`, mới có thể được gọi. Kiểu `ptr` thô là một địa chỉ opaque, không bao giờ tự động callable và không được chuyển đổi ngầm định thành kiểu hàm. Vir 2.1 chưa định nghĩa phép chuyển địa chỉ thô thành callable. Một cơ chế FFI tương lai cho phép chuyển đổi này phải dùng cú pháp unsafe tường minh và khai báo đầy đủ chữ ký hàm, ABI/quy ước gọi, provenance và ràng buộc lifetime.

### 11.5 Field và Hàm — Không mờ hồ

Dấu ngoặc tròn là **ký hiệu phân biệt duy nhất** giữa truy cập field và gọi hàm:

```vir
entity User:
    name: string
end.

func name(this: User) -> string:
    out "hiển thị: $this.name"
end.

var u = User(name: "Alice")
print u.name               # → "Alice"              (truy cập field — không có ngoặc)
print u.name()             # → "hiển thị: Alice"    (gọi UFCS — có ngoặc)
```

Field và hàm có thể dùng cùng tên mà không xung đột. Compiler **không bao giờ đoán** — `x.foo` luôn là field, `x.foo()` luôn là gọi hàm.

**Phân giải UFCS và callable shadowing.** Với
`receiver.member(args)`, compiler PHẢI lần lượt xét method của entity,
structural callable field, rồi free function hữu hình đủ điều kiện. Field
không callable KHÔNG ĐƯỢC ngăn bước free UFCS. Sau khi method hoặc callable
field đã được chọn theo tên, mọi lỗi về số đối số, type, ownership hay yêu cầu
gọi khác PHẢI được báo; compiler KHÔNG ĐƯỢC fallback sang ứng viên ưu tiên
thấp hơn.

Việc thêm entity method hoặc callable field CÓ THỂ chuyển hướng một lời gọi
free UFCS hiện có. Việc đổi field cùng tên từ kiểu dữ liệu sang structural
function type CÓ THỂ gây hiệu ứng tương tự. Đây là các thay đổi API có khả
năng phá vỡ tương thích nguồn. Để chọn free function một cách tường minh,
caller NÊN dùng `member(receiver, args)`, kèm qualification theo module khi
cần. Hợp đồng chuẩn tắc đầy đủ nằm trong `VIR-SPC-0023`; khai báo entity method
được quy định trong `VIR-SPC-0022`.

---

## 12. Nội suy chuỗi

Vir hỗ trợ nội suy chuỗi bằng tiền tố `$` bên trong chuỗi ngoặc kép.

### 12.1 Nội suy biến

```vir
var name = "World"
print("Hello $name")         # → Hello World
```

### 12.2 Nội suy thuộc tính

```vir
var user = User(name: "Alice", age: 30)
print("Tên: $user.name")     # → Tên: Alice
```

### 12.3 Nội suy biểu thức

```vir
var price = 100
print("VAT: $(price * 10 / 100)")   # → VAT: 10
```

### 12.4 Thoát ký hiệu Dollar

```vir
print("Giá: $$100")          # → Giá: $100
```

### 12.5 Tóm tắt

| Loại | Cú pháp | Ví dụ | Kết quả |
|------|---------|-------|---------|
| Biến đơn | `$var` | `"Hello $name"` | `Hello World` |
| Thuộc tính | `$obj.prop` | `"User: $user.id"` | `User: 42` |
| Biểu thức | `$(expr)` | `"Tổng: $(a + b)"` | `Tổng: 15` |
| Thoát | `$$` | `"Giá: $$100"` | `Giá: $100` |

**Cơ chế nội bộ:** Lexer tách chuỗi nội suy thành token `InterpStart`/`InterpEnd` bao quanh token biến/biểu thức. IR hạ thành chuỗi `StrCat`, tự động wrap giá trị int bằng `i_to_str()`.

### 12.6 Quy tắc biên lexer

Nội suy `$` **không phải greedy**. Lexer chỉ tiêu thụ những gì ngữ pháp định nghĩa:

| Mẫu | Lexer tiêu thụ | Ví dụ | Kết quả |
|-----|--------------|-------|--------|
| `$ident` | Một định danh (chữ, số, `_`) | `"giá: $x"` | Giá trị `x` |
| `$ident.ident` | Định danh + `.` + định danh (một chuỗi dot) | `"tên: $user.name"` | Truy cập field |
| `$ident.ident.ident` | Tối đa N chuỗi dot | `"$a.b.c"` | Field lồng nhau |
| `$(expr)` | Mọi thứ trong `()` như một biểu thức | `"$(list[0])"` | Truy cập phần tử |
| `$ident[...]` | **Không tiêu thụ** — `[` dừng lexer | `"giá: $list[0]"` | ❌ in giá trị list + `"[0]"` literal |

**Quy tắc:** Dạng rút gọn `$` dừng tại **ký tự đầu tiên không phải định danh, không phải dấu chấm**. Dấu ngoặc vuông `[`, toán tử và khoảng trắng **không** được tiêu thụ. Với truy cập mảng/dict hoặc biểu thức phức tạp, dùng dạng `$(...)` :

```vir
var list = [10, 20, 30]
print("Sai:  $list[0]")          # → in giá trị list + literal "[0]"
print("Đúng: $(list[0])")        # → in "10"

var m = ["a": 1]
print("Sai:  $m[a]")             # → in giá trị m + literal "[a]"
print("Đúng: $(m[\"a\"])")        # → in "1"
```

**Tóm tắt:** `$ident` và `$ident.prop` là phím tắt tiện lợi. Với **mọi thứ phức tạp hơn** (truy cập chỉ mục, số học, gọi method), dùng `$(expr)`.

---

## 13. Xử lý lỗi — throw / ensure / revert

Vir sử dụng mô hình lỗi cục bộ hàm với ba từ khoá:

| Từ khoá | Vai trò | Tương đương |
|---------|---------|------------|
| `throw` | Ném lỗi, dừng luồng bình thường | `throw` (Java), `panic!` (Rust) |
| `ensure` | Code **luôn** chạy khi thoát hàm | `defer` (Go), `scope(exit)` (D) |
| `revert` | Code chạy **chỉ khi** có `throw` | `catch` (Java), `scope(failure)` (D) |

### 13.1 throw

```vir
func safe_div(a, b):
    if b == 0 do
        throw 1               # mã lỗi 1 = chia cho 0
    end
    out a / b
end.
```

Nếu hàm không có `revert`/`ensure`, `throw` sẽ dừng chương trình (emit ARM64 `BRK #1`).

### 13.2 ensure — Luôn thực thi khi thoát

`ensure` là từ khoá định hướng — không có dấu hai chấm, không tạo hàm mới. Nó đánh dấu phần code luôn chạy khi thoát hàm.

```vir
func process_file(path):
    var fd = open(path)
    # ... làm việc với file ...
    print(42)
ensure
    close(fd)                  # luôn chạy, kể cả khi throw
end.
```

**Output:** `42` rồi `close(fd)` thực thi.

`ensure` là khối cuối trước `end.` của hàm. Nó chạy ở cả thoát bình thường lẫn khi lỗi.

### 13.3 revert — Thực thi chỉ khi có lỗi

`revert` cũng là từ khoá định hướng, không có dấu hai chấm.

```vir
func transfer(from, to, amount):
    withdraw(from, amount)
    deposit(to, amount)
ensure
    log("giao dịch hoàn tất hoặc đã rollback")
revert
    refund(from, amount)       # chỉ chạy nếu throw xảy ra
end.
```

### 13.4 Luồng kết hợp

```vir
func example:
    # code thân hàm chạy ở đây
    if bad_condition do
        throw 42
    end
    print("thành công")
ensure
    print("dọn dẹp")           # luôn chạy
revert
    print("xử lý lỗi")        # chỉ chạy khi throw
end.
```

**Thứ tự thực thi:**

| Kịch bản | Luồng |
|----------|-------|
| Thoát bình thường (không throw) | thân hàm → ensure → return |
| Thoát do throw | thân hàm → throw → revert → ensure → return |

### 13.5 Giá trị lỗi — `erx`

Giá trị được throw lưu trong thanh ghi lỗi `erx`. Khối `revert` có thể đọc nó:

```vir
func compute(x):
    if x < 0 do
        throw 1        # đầu vào âm
    end
    if x > 1000 do
        throw 2        # tràn
    end
    out x * x
revert
    # erx chứa 1 hoặc 2
    print("Đã xảy ra lỗi: $erx")
end.
```

### 13.6 Kiểu lỗi

Giá trị `throw` là số nguyên (`int`). Vir không có exception object — lỗi được biểu diễn bằng mã số:

| Dải mã | Ý nghĩa (quy ước) |
|--------|-------------------|
| 0 | Không lỗi |
| 1–99 | Lỗi logic ứng dụng |
| 100–199 | Lỗi I/O |
| 200–255 | Lỗi hệ thống |

Để mang thêm ngữ cảnh, kết hợp entity với mã lỗi:

```vir
entity Error:
    code: int
    message: string
end.

var last_error: Error

func safe_div(a, b):
    if b == 0 do
        last_error = Error(code: 1, message: "chia cho 0")
        throw 1
    end
    out a / b
end.
```

**Tại sao chỉ `int`?** — Giữ `throw`/`revert` đơn giản, zero-cost trên bare-metal. Mã lỗi lưu trong một thanh ghi duy nhất (ARM64: X19, x86-64: r12). Thông tin bổ sung truyền qua biến module-level hoặc `out` parameter.

### 13.7 try / revert — Xử lý lỗi cục bộ với bồi hoàn

`try:` tạo **ranh giới bắt lỗi cục bộ** bên trong thân hàm. Mỗi khối `try` có phần `revert` riêng để bồi hoàn cục bộ. Tính năng bổ sung: **timeout**, **isolate**, **retry**, **rethrow**, và **emit** cho ghi sự kiện có cấu trúc.

**Cấu trúc cơ bản:**

```vir
try:
    # thao tác rủi ro
revert
    # bồi hoàn / phục hồi cục bộ
end
```

Các câu lệnh kết thúc chuẩn trong `revert` cục bộ được mô tả bởi:

```text
local_revert_transfer := retry | rethrow
```

Cả hai câu lệnh chỉ hợp lệ bên trong `revert` cục bộ của một `try` bao ngoài và kết thúc nhánh luồng điều khiển hiện tại. `retry` khởi động lại chính khối `try` đó sau bước khôi phục `isolate` đã đặc tả. `rethrow` giữ nguyên giá trị `erx` hiện tại và lan truyền nó đến ranh giới bồi hoàn bao ngoài tiếp theo, hoặc đến `revert` cấp hàm nếu không còn ranh giới cục bộ. Mã nằm sau một trong hai câu lệnh trên cùng nhánh là không thể đạt tới.

Để tương thích mã nguồn trong toàn bộ Vir 2.x, implementation có thể chấp nhận hai cách viết cũ `resume retry` và `resume revert`. Khi chấp nhận, implementation phải phát diagnostic deprecation ổn định, phải diễn giải chúng hoàn toàn tương đương `retry` và `rethrow`, còn formatter và generator chỉ được phát dạng chuẩn. Chỉ được loại bỏ các cách viết cũ từ Vir 3.0 trở đi.

**Có `timeout` — tự động huỷ sau thời hạn:**

```vir
try(timeout: 5s):
    download_large_file()
revert
    emit LOG_ERROR("Tải xuống hết hạn hoặc lỗi: $erx")
    rethrow
end
```

Tham số `timeout` là tuỳ chọn. Nếu thao tác vượt thời gian quy định, khối try bị huỷ và `revert` cục bộ chạy với mã lỗi timeout trong `erx`.

**`retry` — khởi động lại khối try hiện tại:**

Nếu `revert` cục bộ xác định lỗi có thể phục hồi, `retry` khởi động lại khối `try` từ đầu. Dùng biến đếm để tránh vòng lặp vô hạn.

**⚠ Cảnh báo trạng thái bẩn:** Vir không có transactional memory. Biến bị sửa đổi trước khi `throw` bên trong `try:` **giữ nguyên giá trị đã bị sửa** khi `retry` khởi động lại khối. Developer **phải** reset mọi trạng thái bẩn bên trong `revert` cục bộ trước khi gọi `retry`. Nếu không, retry chạy trên dữ liệu rác/hỏng.

```vir
var retry_limit = 3

try(timeout: 5s):
    connect_to_server()
revert
    retry_limit -= 1
    if retry_limit > 0 do
        retry           # khởi động lại khối try này
    end
    rethrow              # bỏ cuộc — lan truyền đến revert hàm
end
```

**Thực hành tốt — dọn dẹp trước retry:**

```vir
var retry_limit = 3;
    partial_result = 0

try:
    partial_result = buoc_mot()   # sửa partial_result
    buoc_hai(partial_result)      # có thể throw
revert
    partial_result = 0            # ← BẮT BUỘC reset trạng thái bẩn trước retry
    retry_limit -= 1
    if retry_limit > 0 do
        retry
    end
    rethrow
end
```

Compiler phát **cảnh báo** nếu `retry` được dùng mà khối `revert` không gán lại bất kỳ biến nào đã bị sửa trong thân `try`. Đây là heuristic nỗ lực tốt nhất — luồng điều khiển phức tạp có thể cần kiểm tra thủ công.

**`isolate` — snapshot & khôi phục tự động:**

**Isolation** = tạo một **execution context độc lập** với context hiện tại.

Hai dạng `isolate` cùng gốc Isolation, khác **chính sách** gắn kèm:

| Dạng | Cú pháp | Execution context + |
|------|---------|---------------------|
| Block `isolate` | `isolate: … end` | **sandbox policy** (§25.5) |
| `try(isolate:)` | `try(isolate: […]):` | **snapshot / retry policy** (mục này) |

Dạng `try(isolate:)`: tham số của `try` khai báo danh sách biến bên ngoài mà Compiler tự động **snapshot lên Stack** khi vào `try` và **khôi phục** trước mỗi `retry`. Điều này loại bỏ nhu cầu reset thủ công trạng thái bẩn trong `revert`.

```vir
try(isolate: [retry_limit, partial_result]):
    partial_result = buoc_mot()
    buoc_hai(partial_result)
revert
    retry_limit -= 1
    if retry_limit > 0 do
        retry       # partial_result tự động khôi phục về giá trị trước try
    end
    rethrow
end
```

Có thể kết hợp với `timeout`:

```vir
try(timeout: 5s, isolate: [retry_limit]):
    ket_noi_may_chu()
revert
    retry_limit -= 1
    if retry_limit > 0 do
        retry
    end
    rethrow
end
```

**Ngữ nghĩa:**
- **Khi vào `try`:** giá trị snapshot của các biến trong danh sách `isolate` được đẩy lên stack frame bao ngoài (copy semantics; với Move type chỉ copy header/con trỏ — nội dung heap *không* được hoàn tác).
- **Khi `retry`:** các biến được **khôi phục** từ snapshot trước khi thân `try` khởi lại. Snapshot được giữ cho các lần retry tiếp theo.
- **Khi thoát bình thường hoặc `rethrow`:** snapshot bị huỷ.
- Biến **không** nằm trong danh sách `isolate` không bị ảnh hưởng — mutation của chúng vẫn còn hiệu lực.

**Phát hiện trạng thái bẩn lúc biên dịch (W302):**

Nếu Compiler phát hiện một biến:
1. Được khai báo **bên ngoài** khối `try`
2. Bị **đột biến** bên trong thân `try` (gán, `+=`, `-=`, v.v.)
3. Trong khối có dùng `retry`
4. **Không** được liệt kê trong `isolate`
5. Và **không** được gán lại trong khối `revert`

→ Compiler phát **cảnh báo W302**:

```
Warning W302: Biến 'retry_limit' bị thay đổi trước khi retry.
  Trạng thái có thể bị bẩn. Dùng isolate: [retry_limit] hoặc reset thủ công trong revert.
```

**Biến `atomic` — cho phép mutation xuyên retry mà không khôi phục:**

Trong một số trường hợp, biến bên ngoài `isolate` *cần* giữ giá trị mới qua các lần retry — ví dụ bộ đếm tổng số lần thử, accumulator log. Khai báo chúng với bổ ngữ `atomic` để tắt W302:

```vir
atomic var total_attempts: i32 = 0

try(isolate: [connection]):
    total_attempts += 1           # OK — atomic, không W302, không khôi phục
    connection = open_link()
revert
    if total_attempts < 5 do
        retry
    end
    rethrow
end
```

**Quy tắc `atomic`:**

| Thuộc tính | Hành vi |
|------------|--------|
| W302 | Tắt — không cảnh báo khi mutate bên trong `try` có `retry` |
| Snapshot | Không — biến `atomic` **không** bị khôi phục khi retry |
| Phạm vi | Cấp hàm hoặc cấp module; không cho phép trong `isolate` list |
| Kiểu | Chỉ kiểu Copy (`i8`–`i64`, `u8`–`u64`, `int`, `bool`, `float`) |
| Ngữ nghĩa | Mutation vẫn tuân thủ borrow checker; `atomic` chỉ ảnh hưởng đến heuristic W302 |

> **Lưu ý:** `atomic` ở đây là thuộc tính biến cho retry logic, không phải atomic bộ nhớ (`lock`/`!!`). Hai cơ chế hoàn toàn độc lập.

**`rethrow` — lan truyền đến revert cấp hàm:**

`rethrow` bên trong khối `revert` cục bộ đẩy lỗi lên `revert` cấp hàm. Đây là **mẫu bồi hoàn Saga** — mỗi cấp dọn dẹp cục bộ, rồi lan truyền lên trên.

**`emit` — ghi sự kiện có cấu trúc:**

`emit` gửi một sự kiện/log có cấu trúc. Đối số là hàm tạo sự kiện với chuỗi thông điệp. Sự kiện được kiểm tra kiểu lúc biên dịch; runtime quyết định định tuyến (console, file, telemetry).

```vir
emit LOG_INFO("thông điệp")
emit LOG_ERROR("lỗi: $erx")
emit LOG_CRITICAL("sự cố hệ thống")
```

**Ví dụ toàn diện — khối try phân cấp (mẫu Saga):**

```vir
func sync_satellite_data:
    var retry_limit = 3;
        connection = none;
        data_buffer = none

    # Cấp 1: Kết nối
    try(timeout: 5s):
        emit LOG_INFO("Đang kết nối vệ tinh...")
        connection = open_satellite_link()
    revert
        emit LOG_ERROR("Kết nối thất bại (lỗi $erx)")
        retry_limit -= 1
        if retry_limit > 0 do
            retry
        end
        rethrow
    end

    # Cấp 2: Lấy dữ liệu
    try(timeout: 10s):
        emit LOG_INFO("Đang lấy dữ liệu telemetry...")
        data_buffer = fetch_telemetry(connection)
    revert
        emit LOG_ERROR("Lấy dữ liệu thất bại (lỗi $erx)")
        close_satellite_link(connection)
        rethrow
    end

    # Cấp 3: Ghi vào bộ nhớ
    try:
        emit LOG_INFO("Đang ghi dữ liệu vào bộ nhớ...")
        write_storage(data_buffer)
    revert
        emit LOG_ERROR("Ghi thất bại (lỗi $erx)")
        rethrow
    end

    emit LOG_INFO("Đồng bộ hoàn tất.")

revert
    emit LOG_CRITICAL("sync_satellite_data thất bại, đang hoàn tác...")
    rollback_all_changes()

ensure
    if connection != none do
        close_satellite_link(connection)
    end
    if data_buffer != none do
        free_buffer(data_buffer)
    end
    emit LOG_INFO("Tài nguyên đã giải phóng.")
end.
```

**`erx` — Thanh ghi lỗi:**

Từ khoá `erx` đọc mã lỗi hiện tại (giá trị truyền cho `throw`). Có sẵn bên trong `revert` và `ensure` (cả cục bộ và cấp hàm).

**Tóm tắt ngữ nghĩa:**

| Cấu trúc | Vị trí | Hành vi |
|-----------|--------|---------|
| `try: ... revert ... end` | Trong thân hàm | Ranh giới lỗi với bồi hoàn cục bộ |
| `try(timeout: T): ...` | Trong thân hàm | Ranh giới lỗi với hết hạn tự động |
| `try(isolate: [x, y]): ...` | Trong thân hàm | Snapshot biến khi vào; khôi phục khi `retry` |
| `retry` | Trong `revert` cục bộ | Khởi động lại khối try hiện tại |
| `rethrow` | Trong `revert` cục bộ | Lan truyền lỗi đến revert cấp hàm |
| `revert` | Cuối hàm | Chạy khi lỗi lan truyền qua `rethrow` hoặc `throw` |
| `ensure` | Cuối hàm | Luôn chạy khi thoát hàm |
| `emit` | Bất kỳ đâu | Ghi sự kiện/log có cấu trúc |
| `erx` | revert / ensure | Đọc mã lỗi đã throw |

**Luồng thực thi:**

| Kịch bản | Luồng |
|----------|-------|
| try thành công | thân try → code sau try end → ensure → return |
| try throw + retry | thân try → throw → revert cục bộ → retry → thân try (khởi lại) |
| try throw + retry (isolate) | thân try → throw → revert cục bộ → retry → **khôi phục snapshot** → thân try (khởi lại) |
| try throw + rethrow | thân try → throw → revert cục bộ → rethrow → revert hàm → ensure → return |
| try hết hạn | timeout kích hoạt → revert cục bộ (erx = mã timeout) |
| throw ngoài try | thân hàm → throw → revert hàm → ensure → return |

---

## 14. Tham số — in / ref / out

Vir có **đúng hai** cách khai báo tham số — **tự do chọn**, không bắt buộc.

| Dạng | Chữ ký | Trong `()` / khối |
|------|--------|-------------------|
| **1. Ngoặc** | `func tên(…):` | Được **`ref tên`**; **không** viết `in` (mặc định theo giá trị). `out` dùng dạng khối nhóm. |
| **2. Khối nhóm** | `func tên:` | `in` / `ref` / `out` trước thân hàm |

**Style mã nguồn Vir:** ≥ 3 tham số → dạng 2 (`in`); 1–2 tham số → dạng 1 thường gọn hơn. Chi tiết §6.2.

Mặc định truyền **theo giá trị**. `ref` = tham chiếu (được phép cả trong `()` lẫn khối nhóm).

**`in` không phải overload gây nhầm:** cùng token xuất hiện ở **hai production khác nhau**, parser và người đọc phân biệt bằng ngữ cảnh trước:

| Vai trò | Ví dụ | Loại |
|---------|--------|------|
| **Section keyword** | `func add:` rồi `in` / `a: Int` | Mở nhóm tham số đầu vào |
| **Thành phần `for`** | `for x in range do` | “duyệt trong” collection/range (§9.3) |

```text
func … → in …     # section
for  … → in …     # for grammar
```

Không có production nào bắt parser đoán giữa hai nghĩa. Giống nhiều ngôn ngữ dùng lại từ khóa ở production khác nhau (`import` / `in` trong Python, `IN` trong SQL, …). **Không coi đây là bất nhất cú pháp.**

### 14.1 Dạng 1 — ngoặc `()`

```vir
func add(
        a: Int;
        b: Int
) -> Int:
    out a + b
end.

func add(a: Int, b: Int) -> Int:
    out a + b
end.

# ref trong () — hợp lệ
func increment(ref x: Int):
    x = x + 1
end.

func swap(ref a: Int, ref b: Int):
    var tmp = a
    a = b
    b = tmp
end.
```

### 14.1.1 Tham Số Cuối Có Biểu Thức Mặc Định (Trailing Default Arguments)

Khai báo hàm có tên và method của entity có thể đặt biểu thức mặc định
`= expression` cho các tham số by-value cuối danh sách. Quy tắc này cũng áp
dụng khi hàm tự do có tên được chọn qua UFCS. Default thuộc declaration đã
resolve, không thuộc type của parameter.

```vir
func connect(host: string, port: int = 8080):
    # ...
end.

connect("localhost")          # cung cấp default 8080 từ declaration
connect("localhost", 9000)    # không đánh giá biểu thức default
```

#### Ràng Buộc & Quy Tắc Ngữ Nghĩa

1. **Declaration và arity.** Parameter chỉ optional khi có `= expression`
   tường minh. Các parameter có default PHẢI tạo thành suffix liên tiếp;
   parameter bắt buộc phía sau bị reject (`E3053`). `ref` và `out` KHÔNG ĐƯỢC
   có default (`E3055`). Thiếu argument bắt buộc là lỗi. Không tự sinh default
   zero/null/theo type và không có `Default` trait ngầm định.
2. **Binding theo scope khai báo.** Resolve mọi tên trong default tại môi
   trường lexical/module của declaration, theo visibility thông thường. Giữ
   symbol identity qua import, specialization và lowering; không resolve lại
   text tại caller. Shadowing ở caller KHÔNG ĐƯỢC đổi nghĩa default. Formal
   value parameters, gồm cả parameter phía trước, và implicit `this` không
   thuộc scope default trong revision này; tham chiếu chúng là declaration
   error. Generic type parameters nhìn thấy tại declaration vẫn chịu các
   generic constraints thông thường.
3. **Thời điểm và thứ tự đánh giá.** Đánh giá callee/receiver một lần theo
   ordinary call rules, rồi explicit argument expressions theo source order,
   rồi defaults bị lược bỏ theo parameter order. Mỗi default cần thiết được
   đánh giá đúng một lần cho mỗi call, trước khi vào body. Explicit argument
   loại hoàn toàn việc đánh giá default tương ứng. Default không được đánh giá
   một lần lúc khai báo, cache giữa các call hoặc tự biến thành `precomp`.
4. **Typing, effects và failure.** Type-check default tại declaration theo
   generic constraints và kiểm type argument sau instantiation. Dùng luật
   Copy/move/borrow/lifetime thông thường. Omission KHÔNG ĐƯỢC thêm clone hoặc
   kéo dài lifetime ngoài ordinary argument-passing semantics, hay cho phép move
   lặp cùng owner. Side effects và errors theo expression/call rules
   bình thường. Nếu argument/default evaluation thất bại, không đánh giá các
   default sau hoặc vào body; cleanup temporaries đã tạo và truyền lỗi bình
   thường. Evaluation order không miễn trừ ownership.
5. **Generics và chọn call.** Chọn callee theo quy tắc thường trước khi điền
   default. Infer generic arguments từ explicit type arguments, receiver và
   explicit value arguments theo generic contract hiện hành. Default bị lược
   bỏ KHÔNG ĐƯỢC đoán type parameter còn chưa resolve hoặc thêm overload ranking.
   Type bắt buộc còn chưa resolve phải báo diagnostic. Default không được cứu
   một higher-priority method call vốn không hợp lệ.
6. **Named calls, methods và UFCS.** Khi ordinary call grammar hỗ trợ named
   arguments, map explicit arguments tới parameters trước khi xác định default
   còn thiếu; vẫn dùng cùng evaluation order. Với method, implicit `this` cung
   cấp receiver; với free UFCS, receiver là argument zero. Receiver không được
   bỏ hoặc lấy từ default. Normalize written arguments/defaults về full
   signature của declaration đã chọn.
7. **Function values và ABI.** Chỉ có một callable identity và full-arity ABI
   signature. Default không thuộc structural type `func(P...) -> R`, không đi
   theo function value, biến alias hoặc callable field. Lời gọi indirect/function
   value PHẢI cung cấp đủ arguments dù target hiện tại bắt nguồn từ declaration
   có default. Named imported declarations chỉ dùng default khi có resolved
   declaration/default metadata; thiếu metadata phải báo lỗi omission, không
   đoán default hoặc lookup tại caller. Revision này không thêm partial-
   application wrapper, overload hoặc FFI entry point rút gọn tự động.

Ví dụ, `defaultValue` nhìn thấy ở declaration luôn bind vào symbol đó, dù
caller khai báo `defaultValue` khác. Nếu symbol ở declaration là mutable, đọc
value tại thời điểm call cần default, không capture nó như constant. Default
enum dùng qualified syntax thông thường, ví dụ `OperationMode.Preserve`;
declaration defaults không phải contextual call-argument positions của §14.1.2.

**Ranh giới conformance (2026-11-12).** Các literal-default tests hiện có kiểm
basic arity normalization, không chứng minh toàn bộ contract trên. Cách điền
AST trong caller context tại `ast_to_mir/calls.vri` hiện cho phép caller
shadowing đổi default. Đây là conformance work còn thiếu, không phải semantics
declaration-scope. `VIR-ISS-0015` còn mở cho scope/effect/ownership/import/
indirect-call và target verification; evidence lịch sử của `VIRC-ISS-0062` hẹp hơn.

### 14.1.2 Contextual Typed Operation Selectors (Bộ Chọn Thao Tác Định Kiểu Ngữ Cảnh)

Contextual selector là cách viết ngắn của nominal enum value đã có, không
phải type riêng, global constant facility hoặc cơ chế overload. Tại vị trí
call argument có expected enum type duy nhất đã biết, bare identifier chưa
resolve bình thường có thể chỉ visible zero-payload variant của type đó.
Áp dụng cho ordinary, method, free-UFCS và structural function-value calls khi
parameter signature đã biết.

```vir
enum OperationMode:
    Swap
    Preserve
end.

func readMode(operation: OperationMode) -> int:
    out operation as int
end.

readMode(swap)       # OperationMode.Swap nếu không có lexical swap
readMode(OperationMode.Preserve)    # qualification thông thường
```

#### Ràng Buộc & Hợp Đồng Phân Giải

1. **Resolve call trước.** Dùng priority method/callable-field/free-UFCS và
   terminal failure theo `VIR-SPC-0023`, hoặc xác định structural call signature.
   Lấy parameter type sau receiver normalization và generic substitution mà
   ordinary inference hỗ trợ. Factory result, member access và chained receiver
   dùng type đã resolve của chúng. Scan mọi method không liên quan cùng tên
   không phải callee resolution.
2. **Ordinary binding ưu tiên.** Lookup identifier theo lexical/module rules
   bình thường trước, gồm imports. Variable, constant, parameter hoặc binding
   thường đã resolve giữ nguyên nghĩa. Nếu value đó sai type, báo lỗi; không
   thử lại nó như selector. Tên `swap` vẫn dùng được cho variable, field,
   method và function.
3. **Một nominal expected type.** Chỉ fallback khi có concrete enum type
   được xác định duy nhất, gồm nominal generic enum instantiation đã resolve.
   Không tìm mọi enum để suy unresolved generic parameter hoặc chọn overload
   từ spelling selector. Không có expected type dùng được thì phải có ordinary
   binding hoặc qualification tường minh.
4. **Visible zero-payload members.** Chỉ xét variants của expected enum nhìn
   thấy theo existing module/enum export rules. Import expected type không cần
   chèn tên variant vào ordinary scope. Không cấp quyền tới declaration vốn
   bị ẩn. Payload-bearing variant phải dùng explicit constructor và payload
   expressions thông thường; bare selector KHÔNG ĐƯỢC tạo zero/uninitialized
   payload ngầm định.
5. **Matching và ambiguity xác định.** So bare spelling với từng visible
   zero-payload variant bằng exact equality hoặc ASCII case-folded equality
   (chỉ `A`–`Z` đổi thành `a`–`z`; byte khác giữ nguyên). Mỗi member khớp được
   đếm một lần. Đúng một match thì thành công; không có là unknown selector,
   nhiều hơn một là ambiguous. Exact spelling không phá case-fold collision:
   enum có `North` và `NORTH` làm cả bare `north`, `North`, `NORTH` ambiguous.
   Không chọn declaration đầu tiên.
6. **Qualification và context khác.** Qualified syntax `EnumType.Variant`
   thường phân biệt hoa/thường, chọn đúng member đã khai báo mà không contextual
   case folding; nó cũng tránh lexical shadowing. Payload constructor giữ enum
   syntax hiện hành. Ngoài call-argument positions, gồm default declarations,
   initializers và `out`, revision này không thêm bare-selector fallback. Dùng
   ordinary binding hoặc qualified enum values tại đó. Qualified values có thể
   lưu, trả về hoặc pattern-match theo enum contract thường.
7. **Representation và diagnostics.** Lower selector thành ordinary typed
   enum construction, giữ nominal identity, tag, layout và ABI (gồm tagged-union
   layout khi áp dụng). Không tạo string protocol, serialization format hay
   implicit FFI integer conversion mới. Diagnostic PHẢI có source location,
   phân biệt missing expected type, unknown member, ambiguity và required
   payload; ambiguity nên nêu competing qualified members. Thiếu support không
   được chọn magic tag.

**Ranh giới conformance (2026-11-12).** Resolver hiện trả case-insensitive match
đầu tiên và chưa suy đầy đủ receiver type, nên chưa đạt ambiguity/receiver
contract trên. Bốn basic fixtures không chứng minh imported/generic/indirect/
payload coverage. `VIR-ISS-0016` và compiler work được nhận diện bởi
`VIRC-ISS-0063` cần verification tiếp.

**Sai** — `in` trong `()` (thừa và không phải cú pháp ngoặc):

```vir
# SAI
func add(
    in
        a: Int;
        b: Int
):
    out a + b
end.
```

### 14.2 Dạng 2 — khối `in` / `ref` / `out`

`func tên:` (không danh sách trong `()`). Mỗi từ khoá mở một nhóm. Phần tử trong nhóm tách bằng separator thống nhất (§1.0): `;` hoặc xuống dòng. **Hết nhóm** = gặp từ khoá nhóm tiếp (`ref` / `out` / …) hoặc thân hàm — không phải “dòng không có `;`”.

```vir
func process_data:
    in
        path: String
        timeout: Int
        retry: Bool
    ref buffer: Array
    out
        status: Bool
        error: String

    # --- Logic ---
    var fd = open(path)
end.
```

```vir
func process_data:
    in  path: String;
        timeout: Int;
        retry: Bool
    ref buffer: Array
    out status: Bool;
        error: String

    var fd = open(path)
end.
```

```vir
func increment:
    ref x: Int

    x = x + 1
end.

func swap:
    ref a: Int;
        b: Int

    var tmp = a
    a = b
    b = tmp
end.
```

**An toàn compiler — phát hiện lệch nhóm** (dạng 2): Hết nhóm theo keyword; nếu sau một phần tử xuất hiện dòng định danh “trần” không thuộc keyword/`end`/thân lệnh hợp lệ, compiler báo orphan (thường do thụt lề / nhầm chỗ). Kiểm tra:

| Kiểm tra | Điều kiện | Thông báo |
|---------|-----------|----------|
| **Tham số mồ côi** | Dòng định danh đơn không thuộc nhóm đang mở và không có `in`/`ref`/`out` | **Lỗi:** "tham số `X` không có nhóm" |
| **Nhóm rỗng** | `in`/`ref`/`out` không có tham số trước nhóm tiếp hoặc thân hàm | **Lỗi:** "nhóm tham số `ref` rỗng" |
| **Gợi ý không khớp kiểu** | Tham số dùng như `ref` nhưng khai báo `in` | **Cảnh báo:** "tham số `X` truyền theo giá trị nhưng bị sửa — cân nhắc dùng `ref`" |
| **Hướng dẫn thụt lề** | Phần tử tiếp trong nhóm nên thụt lề dưới từ khoá nhóm | **Cảnh báo:** "dòng tiếp nối nên thụt lề dưới từ khoá nhóm của nó" |

Quy tắc separator nhóm cũng áp dụng cho `var` (§5.3, §1.0):

```vir
var
    x: int
    y: int
    z: int
```

### 14.3 Sử dụng

```vir
func main:
    var n = 10
    increment(n)
    print(n)              # → 11 (bản gốc đã bị sửa)

    var x = 1
    var y = 2
    swap(x, y)
    print(x)              # → 2
    print(y)              # → 1
end.
```

### 14.4 Ngữ nghĩa

| Nhóm | Bên gọi truyền | Bên nhận thấy | Ghi lại ảnh hưởng gốc? |
|------|----------------|--------------|----------------------|
| `in` (mặc định) | Bản sao giá trị | Bản sao cục bộ | Không |
| `ref` | Địa chỉ biến | Bản gốc (deref) | **Có** |
| `out` | Slot chưa khởi tạo | Bên nhận gán giá trị | **Có** (sau khi hàm trả về) |

**Nội bộ:** Tham số `ref` emit `LoadAddr` (địa chỉ stack slot) ở vị trí gọi, `DerefLoad`/`DerefStore` ở hàm nhận.

---

## 15. FFI — @bind

Thuộc tính `@bind(target)` cho phép Vir giao tiếp với mã ngoại qua FFI (Foreign Function Interface). Hỗ trợ ba mục tiêu: `c`, `asm`, `wasm`.

### 15.1 @bind(c) — Hàm C ngoại

Khai báo hàm C ngoại để liên kết động.

```vir
@bind(c)
func puts(s: ptr) -> int
end.

@bind(c)
func malloc(size: u64) -> ptr
end.

@bind(c)
func free(p: ptr)
end.
```

- Hàm `@bind(c)` **không có thân** — là ký hiệu ngoại
- Chú thích kiểu **bắt buộc** (ABI của C cần biết kích thước tham số)
- Kiểu trả về dùng `-> type` sau danh sách tham số
- Kết thúc bằng `end.` (stub `@bind` là khối định nghĩa)

### 15.1.1 Khai báo import trực tiếp

Backend native cũng chấp nhận khai báo gọn, không có thân hàm:

```vir
extern from os func getpid() -> int
extern from "/usr/lib/libSystem.B.dylib" func getuid() -> int
```

- `from os` là provider C chuẩn của target (`libSystem.B.dylib` trên macOS,
  `libc.so.6` khi backend ELF được chọn).
- Chuỗi là đường dẫn/tên dylib tường minh và được giữ nguyên làm dependency.
- `extern func name(...)` tương đương `extern from os func name(...)`, để mã
  cũ vẫn hợp lệ.
- Extern là declaration-only; không phát sinh thân `ret` trong MIR/LIR.

**Sử dụng:**

```vir
func main:
    var msg = "Hello from Vir via FFI!\n"
    puts(msg)

    var buf = malloc(1024)
    # ... dùng buf ...
    free(buf)
end.
```

### 15.2 @bind(asm) — Hàm hợp ngữ nội tuyến

Khai báo hàm chứa mã hợp ngữ (assembly) theo kiến trúc đích.

```vir
@bind(asm)
func halt:
    # thân hàm chứa chỉ dẫn hợp ngữ hoặc logic Vir
    # biên dịch trực tiếp thành mã máy
    print 0
end.
```

- Hàm `@bind(asm)` **có thân** — chứa logic sẽ biên dịch thành mã máy
- Dùng cho hot path, trap handler, hoặc lệnh CPU đặc thù
- Trình biên dịch **không** tối ưu hoá thân hàm `@bind(asm)` — emit nguyên trạng

### 15.3 @bind(wasm) — Hàm WebAssembly ngoại

Khai báo hàm nhập từ môi trường WebAssembly host.

```vir
@bind(wasm)
func console_log(msg: ptr)
end.

@bind(wasm)
func wasm_alloc(size: u32) -> ptr
end.
```

- Hàm `@bind(wasm)` **không có thân** — là ký hiệu nhập từ host
- Tương tự `@bind(c)` nhưng liên kết qua bảng import WASM
- Kiểu tham số ánh xạ sang WASM value types (`i32`, `i64`, `f32`, `f64`)

### 15.4 Quy ước gọi hàm

| Kiến trúc | Thanh ghi tham số | Thanh ghi trả về |
|-----------|------------------|-----------------|
| ARM64 (AAPCS64) | X0–X7 | X0 |
| x86-64 (SysV) | rdi, rsi, rdx, rcx, r8, r9 | rax |
| WASM | Stack machine (không có thanh ghi) | Stack top |

### 15.5 Liên kết

- **Mach-O (macOS):** Tạo `__stubs` + `__la_symbol_ptr`, liên kết `/usr/lib/libSystem.B.dylib`
- **ELF (Linux):** Tạo `.plt` + `.got`, liên kết qua `DT_NEEDED`
- **WASM:** Tạo bảng `import` section, host cung cấp hàm lúc khởi tạo
- `@bind(c)` và `@bind(wasm)` kích hoạt chế độ liên kết động; chương trình Vir thuần vẫn hoàn toàn static
- `@bind(asm)` không thay đổi chế độ liên kết — mã được nhúng trực tiếp

---

## 16. Register — Cấu trúc bit phần cứng

Từ khoá `register` định nghĩa cấu trúc ánh xạ bit thanh ghi phần cứng, phục vụ lập trình hệ thống và nhúng.

### 16.1 Field đơn bit

```vir
register UART_SR: u32
    PE:     0          # bit 0 — Parity Error
    FE:     1          # bit 1 — Framing Error
    NF:     2          # bit 2 — Noise Flag
    ORE:    3          # bit 3 — Overrun Error
    IDLE:   4          # bit 4 — IDLE line detected
    RXNE:   5          # bit 5 — Read Data Register Not Empty
    TC:     6          # bit 6 — Transmission Complete
    TXE:    7          # bit 7 — Transmit Data Register Empty
end.
```

### 16.2 Field nhiều bit

```vir
register GPIO_MODER: u32
    MODE0:  0..1       # bit 0-1 (2 bit)
    MODE1:  2..3       # bit 2-3
    MODE2:  4..5       # bit 4-5
end.
```

### 16.3 Sử dụng

```vir
func uart_init:
    var sr = volatile_read(0x40011000) as UART_SR

    if sr.RXNE do # đọc bit 5
        var data = volatile_read(0x40011004)
    end

    sr.TXE = 1                            # đặt bit 7
    volatile_write(0x40011000, sr as u32)  # ghi lại
end.
```

### 16.4 Cơ chế nội bộ

| Thao tác | Code sinh ra |
|----------|-------------|
| **Đọc 1 bit** `reg.FIELD` | `(value shr bit_pos) and 1` |
| **Ghi 1 bit** `reg.FIELD = v` | `(value and bnot(1 shl bit_pos)) or (v shl bit_pos)` |
| **Đọc nhiều bit** `reg.FIELD` | `(value shr lo) and ((1 shl (hi-lo+1)) - 1)` |
| **Ghi nhiều bit** `reg.FIELD = v` | `(value and bnot(mask shl lo)) or ((v and mask) shl lo)` |

Trên ARM64, compiler emit lệnh `UBFX` (trích) và `BFI` (chèn) native.

### 16.5 Volatile Intrinsics

```vir
volatile_read(addr: ptr): int    # đọc với memory barrier
volatile_write(addr: ptr, val)   # ghi với memory barrier
```

Ngăn compiler sắp xếp lại hoặc bỏ qua truy cập memory đến thanh ghi phần cứng.

### 16.6 Mold — Bit-field đa dụng

Trong khi `register` dùng cho ánh xạ thanh ghi phần cứng (volatile, memory-mapped I/O), `mold` định nghĩa **bit-field đa dụng** để đóng gói dữ liệu — format pixel, header giao thức, cờ compact, v.v.

```vir
mold Pixel: u16
    r: 5, g: 6, b: 5
end.

mold TCPFlags: u8
    FIN: 1, SYN: 1, RST: 1, PSH: 1, ACK: 1, URG: 1
end.
```

**Cú pháp:** `mold Tên: <kiểu_nền>` theo sau bởi các cặp `field: độ_rộng` phân cách bằng dấu phẩy, đóng bằng `end.`

**Sử dụng:**

```vir
var p = Pixel(r: 31, g: 0, b: 0)    # đỏ thuần
print p.r                             # 31
p.g = 63                              # đặt xanh lá tối đa
var raw = p as u16                    # đóng gói thành u16
```

**Khác biệt với `register`:**

| Khía cạnh | `register` | `mold` |
|-----------|-----------|--------|
| Mục đích | I/O thanh ghi phần cứng | Đóng gói dữ liệu / giao thức bit |
| Truy cập | Qua `volatile_read`/`volatile_write` | Biến bình thường |
| Volatile | Có — compiler giữ mọi truy cập | Không — compiler có thể tối ưu |
| Trường hợp | UART, GPIO, DMA | Pixel, network header, cờ |
| Ngữ nghĩa | **Copy** | **Copy** |

**Cơ chế nội bộ:** Cùng cơ chế trích/chèn bit như `register` (§16.4) — `UBFX`/`BFI` trên ARM64, shift-and-mask trên kiến trúc khác.

---

## 17. Thực thi lúc biên dịch — precomp

Từ khoá `precomp` (và bí danh `comptime`) là một **bổ ngữ (modifier)** đặt trực tiếp trước biểu thức/khai báo cần được tính toán lúc biên dịch. Không dùng khối `{ }`. Kết quả được inline vào binary dưới dạng hằng số.

**Quy tắc ưu tiên:** `precomp`/`comptime` có độ ưu tiên **thấp nhất** — chúng "nuốt" toàn bộ biểu thức đứng sau cho đến khi gặp kết thúc dòng, dấu ngăn cách, hoặc từ khoá kế tiếp. Dùng ngoặc đơn `( ... )` để gom nhóm biểu thức phức hợp.

### 17.1 Hằng compile-time (bổ ngữ prefix)

```vir
const TABLE_SIZE = precomp 1 shl 16            # → 65536
const MASK       = precomp 0xFF and 0x0F       # → 0x0F
var   a          = precomp 2 + 3 * 5           # → precomp(2 + 3*5) = 17
var   b          = comptime (get_cfg() or 1)   # dùng ngoặc để gom gọi hàm
```

### 17.2 Hàm compile-time

```vir
precomp func factorial(n):
    if n <= 1 do
        out 1
    end
    out n * factorial(n - 1)
end.

const FACT_10 = precomp factorial(10)          # → 3628800

func main:
    print(FACT_10)             # in 3628800 (đã tính lúc biên dịch)
end.
```

### 17.3 Kiểm tra compile-time

```vir
precomp if TABLE_SIZE > 1000000 do
    throw "TABLE_SIZE quá lớn!"                # lỗi biên dịch, không phải runtime
end
```

### 17.4 Giới hạn

| Hỗ trợ trong precomp | Không hỗ trợ |
|-----------------------|-------------|
| Số học số nguyên | I/O (`print`) |
| `if`/`eif`/`else` | Mảng, entity |
| Gọi hàm, đệ quy | Thao tác chuỗi |
| `throw` (thành lỗi biên dịch) | System calls |
| Toán tử so sánh | Cấp phát bộ nhớ |

---

## 18. Điểm nhập — @entry

Mặc định, compiler tìm `func main` làm điểm nhập. Trong môi trường bare-metal/kernel, dùng `@entry` để chỉ định tuỳ chọn.

```vir
@entry
func kmain:
    # Khởi tạo kernel — không libc, không allocator
    # Chỉ truy cập phần cứng trực tiếp
end.
```

Hàm `@entry` được export thành `_start` (hoặc tên tuỳ chỉnh qua linker script).

---

## 19. Mảng (Arrays)

### 19.1 Mảng literal

```vir
var nums = [10, 20, 30, 40, 50]
print nums[0]            # → 10
print len(nums)          # → 5
```

### 19.2 Mảng động

```vir
var list = arr_new(64)   # tạo với dung lượng ban đầu
push(list, 42)           # thêm phần tử
push(list, 99)
print list[0]            # → 42
print len(list)          # → 2
list[0] = 100            # gán theo chỉ mục
```

### 19.3 Mảng trong vòng lặp

```vir
var sum = 0
for i in 0..len(nums) do
    sum = sum + nums[i]
end
print sum                # → 150
```

### 19.4 Resize và Dead Space Arena

Khi mảng động vượt dung lượng, nó cấp phát một khối mới lớn hơn (tăng gấp 2) và copy dữ liệu sang. Vì Vir dùng bump allocator, **khối cũ trở thành dead space không thể thu hồi** cho đến khi toàn bộ arena được giải phóng.

**Tác động:** Mảng resize nhiều lần (ví dụ: trong vòng lặp push hàng triệu phần tử) có thể tiêu tốn bộ nhớ arena nhanh hơn nhiều so với kích thước dữ liệu thực tế.

**Chiến lược giảm thiểu:**

| Chiến lược | Khi nào dùng |
|-----------|-------------|
| Khai báo trước với `arr_new(N)` | Khi biết hoặc ước tính được kích thước tối đa |
| Dùng khối `arena:` (§4.6) | Khi mảng thuộc phạm vi vòng lặp — dead space được thu hồi mỗi lần lặp |
| Dùng `arr_compact(list)` | Thu hồi dead space tường minh bằng cách cấp phát lại vừa khít |

```vir
# Khai báo trước để tránh resize
var data = arr_new(10000)

# Hoặc compact sau khi push số lượng lớn
for i in 0..10000 do
    push(data, tinh_toan(i))
end
arr_compact(data)          # cấp phát lại vừa khít, khối cũ thành dead space (một lần)
```

| Hàm | Mô tả |
|-----|-------|
| `arr_new(capacity)` | Tạo mảng với dung lượng đặt trước |
| `arr_compact(arr)` | Cấp phát lại vừa khít (giảm lãng phí arena) |
| `len(arr)` | Số phần tử hiện tại |
| `cap(arr)` | Dung lượng đã cấp phát hiện tại |

---

## 20. Dict & Map

### 20.1 Dict — Dữ liệu khoá-giá trị

Dict là cấu trúc khoá-giá trị (hash table). Dùng cùng cú pháp `[]` như mảng — nếu phần tử có `:` thì là dict.

#### 20.1.1 Khai báo

```vir
var ages = ["Alice": 30, "Bob": 25]
```

Khai báo với kiểu tường minh:

```vir
var ages: dict of (string, int) = ["Alice": 30, "Bob": 25]
```

- `[key: value, ...]` — dict literal, compiler suy luận kiểu từ phần tử đầu tiên
- Chú thích kiểu `dict of (K, V)` tuỳ chọn
- Kiểu khoá `K` phải thỏa **`Hashable`** (xem §20.1.4): nguyên thuỷ có sẵn; entity tự định nghĩa
- Khoá trùng được xác định bằng **so sánh bằng** (`equals` / `operator ==`), không chỉ bằng hash

#### 20.1.2 Thao tác

```vir
var m: dict of (string, int) = []  # dict rỗng (chú thích kiểu bắt buộc cho dict rỗng)

m["Alice"] = 30                    # gán
print m["Alice"]                   # đọc → 30

var exists = m ? "Alice"           # kiểm tra tồn tại → true
del m["Bob"]                       # xoá
print len(m)                       # số phần tử
```

#### 20.1.3 Duyệt (Iteration)

```vir
for k, v in ages do
    print("$k: $v")
end

for k in keys(ages) do
    print k
end

for v in values(ages) do
    print v
end
```

Thứ tự duyệt **không đảm bảo** (hash table không giữ thứ tự chèn).

#### 20.1.4 Hashable — Hash & Equality

`dict of (K, V)` chỉ chấp nhận `K: Hashable`. Hash chọn bucket; **khóa trùng** chỉ khi so sánh bằng trả về true (hai khóa cùng hash chưa chắc cùng khóa).

##### Contract

```vir
interface Hashable:
    method hash -> u64
    method equals(other: Self) -> bool
end.
```

| Quy tắc | Chi tiết |
|---------|----------|
| Kiểu trả về của `hash` | Luôn **`u64`** — không dùng `int` (tránh hash âm; không phụ thuộc `int` 32/64-bit; khớp FNV / SipHash / xxHash) |
| `equals` | Bắt buộc cho khóa entity (cùng kiểu `Self`) |
| `operator ==` | Nếu kiểu định nghĩa `operator ==(a: T, b: T) -> bool`, `dict` được dùng `==` thay cho `equals` (cùng semantics) |
| Ràng buộc compile-time | `dict of (K, V)` lỗi kiểu nếu `K` không phải `Hashable` |

Nguyên thuỷ được coi là đã triển khai `Hashable` sẵn (không cần khai báo `interface`).

##### Bảng hash mặc định

| Kiểu khoá | Hash (`-> u64`) |
|-----------|-----------------|
| Integer (`int`, `i32`, `i64`, `u32`, `u64`, …) | Identity (zero-extend / bit-cast sang `u64`, rồi mod bucket count) |
| `bool` | `0` / `1` |
| `string` | FNV-1a (kết quả `u64`) |
| Entity / kiểu triển khai `Hashable` | `hash() -> u64` do người dùng định nghĩa |

So sánh bằng mặc định cho nguyên thuỷ: so giá trị. Entity: **chỉ** qua `equals` hoặc `operator ==` — không suy diễn âm thầm theo từng trường.

##### Ví dụ entity khóa

```vir
entity Point:
    x: int
    y: int

    method hash -> u64
        out (this.x as u64) * 31 + (this.y as u64)
    end

    method equals(other: Point) -> bool
        out this.x == other.x and this.y == other.y
    end
end.

var grid: dict of (Point, string) = [Point(x: 0, y: 0): "origin"]
```

Tương đương equality bằng toán tử (nếu dùng `==` thay `equals`):

```vir
operator ==(a: Point, b: Point) -> bool
    out a.x == b.x and a.y == b.y
end.
```

> **Lưu ý triển khai:** `hash` kém phân tán chỉ ảnh hưởng hiệu năng (nhiều probe), không được phép làm sai semantics — sai `equals`/`==` mới làm sai lookup.

#### 20.1.5 Nội bộ

| Thuộc tính | Chi tiết |
|----------|--------|
| **Va chạm** | Open addressing, linear probing |
| **Load factor** | Resize khi 75% |
| **Cấp phát** | Bucket array trong Arena |
| **Lookup** | Bucket ← `hash(key) mod capacity` |
| **So sánh** | Nguyên thuỷ: so giá trị. Entity / `Hashable`: `equals` hoặc `operator ==` sau khi hash khớp |

### 20.2 Map — Biểu thức biến đổi

`map` biến đổi từng phần tử của một iterable, tạo ra mảng mới.

```vir
var doubled = map x in numbers:
    out x * 2
end

var names = map u in users:
    out u.name
end
```

**Cú pháp:**

```
map <biến> in <iterable>:
    out <biểu_thức>
end
```

- `<biến>` — biến lặp gắn với từng phần tử
- `<iterable>` — bất kỳ iterable nào (array, range, keys/values của dict)
- `out <biểu_thức>` — đưa phần tử ra mảng kết quả (cùng nghĩa `out` §6.1: kết quả ra ngoài; đích = chuỗi map)
- Kiểu kết quả là `array`, kiểu phần tử suy luận từ `<biểu_thức>`

**Với chỉ số (index):**

```vir
var labeled = map i, v in items:
    out "$i: $v"
end
```

**Kết hợp với lọc (filter):**

```vir
var evens = map x in numbers:
    if x mod 2 == 0 do
        out x
    end
end
```

**Map lồng nhau:**

```vir
var flat = map row in matrix:
    out map col in row:
        out col * 2
    end
end
```

---

## 21. Biểu thức Case

`case` là khối **điều khiển** — đóng bằng `end` (không dùng `end.`).

`:` chỉ đánh dấu **đầu arm** (sau `pattern`). Thân arm là `statement-list` bình thường của Vir: separator `;` hoặc `NEWLINE` (§1.0). Không cần `do`, `=>`, hay `{}`.

`else` là **continuation / default arm**, không phải pattern — **không** có dấu hai chấm (cùng luật `else` trong `if`, §1.1).

### 21.1 Grammar

```text
case-expression :=
    "case" expression
    case-arm+
    ["else" statement-list]
    "end"

case-arm :=
    pattern ":" statement-list

statement-list :=
    statement (separator statement)*

separator :=
    NEWLINE | ";"
```

**Rule phân nhánh (quan trọng):** parser **không** coi mọi `expr:` tùy ý là arm mới. Arm mới chỉ bắt đầu khi token sequence ở đầu một logical statement khớp **case-pattern grammar** (`pattern ":"`) hoặc keyword `else`. `Pattern` là tập cú pháp pattern được phép của `case`, **không** phải arbitrary expression — tránh ambiguity với statement kiểu `something: value` bên trong thân arm (typed construct / map / label sau này).

Trong `case`, `pattern :` ở đầu một logical statement bắt đầu arm mới; `else` kết thúc arm hiện tại và bắt đầu default arm.

### 21.2 Pattern được phép

Ở Spec v2.0, `pattern` trong `case-arm` gồm (không mở rộng thành arbitrary expression):

| Dạng | Ví dụ |
|---|---|
| Literal số / chuỗi / bool | `0`, `1`, `"red"`, `true`, `false` |
| Enum / tagged-union variant (có hoặc không binder) | `Option.None`, `Option.Some(val)`, `Some(x)` |
| Wildcard (nếu ngôn ngữ cho phép trong pattern) | `_` |

Chi tiết khớp mẫu tagged union: §8.4. Exhaustiveness / diagnostics: `E3032`–`E3043` (§8.6).

### 21.3 Dạng chuẩn

```vir
case x
    1: print("one")
    2: print("two")
    else print("other")
end
```

```vir
case v.virgex_fullmatch(pattern, p)
    true: print("✅ $p")
    false: print("❌ $p")
end
```

Nhiều statement trong một arm — cùng dòng (`;`) hoặc nhiều dòng:

```vir
case x
    1: foo(); bar()
    2: baz()
end
```

```vir
case x
    1:
        print("one")
        out 1
    2:
        print("two")
end
```

**Newline ngay sau `:` được phép** (chỉ separator / formatting). Indentation **không** mang ngữ nghĩa.

Cùng dòng nhiều arm → bắt buộc `;` giữa các arm:

```vir
case x
    1: print("one"); 2: print("two")
end
```

```vir
case color
    "red": log("stop", 1); out 1
    "green": log("go", 2); out 2
    else log("unknown", 0); out 0
end
```

### 21.4 Quy tắc bắt buộc

1. `case <biểu_thức>` rồi ít nhất một `case-arm`; tùy chọn một `else` statement-list; đóng bằng `end`.
2. Separator giữa statement trong arm và giữa các arm: `;` hoặc `NEWLINE` (§1.0).
3. Default arm: `else …` — **không** viết `else:`.
4. **Branch rỗng không hợp lệ** — sau `pattern:` phải có ít nhất một statement trước arm tiếp theo / `else` / `end`. Ví dụ sau là **syntax error** (không được hiểu `2:` thuộc body của `1`):

```vir
case x
    1:
    2: foo()
end
```

5. Không dựa vào indentation để chia arm; ranh giới arm chỉ theo grammar `pattern ":"` / `else` ở đầu logical statement.

---

## 22. Async / Task

Vir hỗ trợ lập trình bất đồng bộ qua mô hình **stackless coroutine** — mỗi hàm `async` được compiler biến đổi thành state machine.

### 22.1 Hàm async

```vir
async func fetch_data(url: string):
    var conn = await connect(url)
    var data = await read(conn)
    out data
end.
```

- `async func` khai báo hàm bất đồng bộ
- `await` tạm dừng hàm, nhường quyền cho scheduler
- Compiler sinh state machine — mỗi `await` là một điểm tạm dừng (suspension point)

### 22.2 Task — Tạo tác vụ

```vir
var t = task fetch_data("https://api.example.com")
# t là handle, fetch_data chưa chạy xong
```

`task` tạo một tác vụ async và đưa vào hàng đợi scheduler. Trả về task handle.

### 22.3 Wait — Chờ kết quả

```vir
var result = wait t               # block cho đến khi t hoàn thành
```

### 22.4 Nhiều task

```vir
var t1 = task fetch_data("/api/a")
var t2 = task fetch_data("/api/b")

var r1 = wait t1
var r2 = wait t2
```

Task chạy đồng thời (concurrent) — không song song (parallel) trừ khi chương trình `include` một thư viện thread pool / work-stealing (xem §1.2).

### 22.5 Mô hình Scheduler

| Thuộc tính | Giá trị |
|-----------|---------|
| Loại | Cooperative (stackless coroutine) — semantics ngôn ngữ |
| Chuyển ngữ cảnh | Tại mỗi `await` hoặc `await pass` |
| Event loop | Do **thư viện** cung cấp khi được include — không nhúng sẵn vào mọi binary |
| Thread pool / work-steal | Tuỳ chọn qua `include` (POSIX, win32, spin, none, …) |
| Overhead khi không dùng | **Không** — binary tối giản không chứa scheduler (§1.2) |

Compiler hạ `async`/`await`/`task` xuống state machine và điểm tạm dừng. **Compiler không biết** Scheduler / Worker / ArenaPool tồn tại — ai chạy các điểm đó do thư viện quyết định (polling đơn luồng, thread pool, work-stealing, hoặc serial trên embedded). Xem [`VIR_EXECUTION_MODEL.md`](VIR-SPC-0008_execution_model.md) §7.

### 22.6 Nhường quyền chủ động — `await pass`

Trong mô hình đa nhiệm hợp tác, vòng lặp đồng bộ chạy lâu bên trong `async func` sẽ chặn scheduler. `await pass` chèn một **điểm nhường quyền tường minh** — tác vụ hiện tại tạm dừng một nhịp scheduler, cho phép các tác vụ sẵn sàng khác chạy.

```vir
async func xu_ly_danh_sach_lon(items: array):
    var i = 0
    loop:
        if i >= items.len do
            stop
        end
        xu_ly_nang(items[i])
        i += 1
        if i mod 100 == 0 do
            await pass           # nhường quyền mỗi 100 lần lặp
        end
    end
end.
```

- `await pass` chỉ hợp lệ bên trong `async func`
- Chi phí: một vòng scheduler (không I/O, chỉ nhường rồi xếp lại hàng đợi)
- Dùng trong vòng lặp tốn CPU để ngăn chặn tình trạng đói tác vụ (task starvation)

### 22.7 Huỷ tác vụ — `cancel`

`cancel` yêu cầu kết thúc nhẹ nhàng một tác vụ đang chạy. Tại `await` tiếp theo (bao gồm `await pass`), tác vụ bị huỷ nhận lỗi nội bộ được chuyển đến khối `revert`.

```vir
var t = task cong_viec_dai()

# ... sau đó, nếu điều kiện thay đổi:
cancel t

# khối revert của tác vụ (nếu có) chạy để dọn dẹp
```

**Ngữ nghĩa:**

| Khía cạnh | Hành vi |
|-----------|---------|
| Tức thì? | Không — huỷ là **hợp tác**. Được gửi tại `await` tiếp theo |
| Tác vụ đang `await` | Được đánh thức ngay với mã lỗi cancel |
| Tác vụ đang chạy (không await) | Cờ cancel được đặt; gửi tại `await` hoặc `await pass` tiếp theo |
| `revert` của tác vụ bị huỷ | Chạy bình thường — `erx` chứa mã lỗi cancel |
| Cancel tác vụ đã xong | Không có tác dụng |
| Cancel từ hàm không async | Cho phép — `cancel` không yêu cầu `async func` |

### 22.8 Đa nhiệm hoá sự kiện — `select`

`select` chờ **nhiều task handle** đồng thời và trả về khi **tác vụ đầu tiên** hoàn thành. Kết quả cho biết tác vụ nào đã hoàn thành.

```vir
async func chay_dua_fetch:
    var t1 = task fetch_data("/api/primary")
    var t2 = task fetch_data("/api/mirror")

    select:
        on t1 as ket_qua:
            print "Primary phản hồi: $ket_qua"
        end
        on t2 as ket_qua:
            print "Mirror phản hồi: $ket_qua"
            cancel t1
        end
    end
end.
```

**Có timeout:**

```vir
select(timeout: 10s):
    on t1 as ket_qua:
        xu_ly(ket_qua)
    end
    on timeout:
        cancel t1
        emit LOG_ERROR("Tất cả tác vụ hết hạn")
    end
end
```

**Quy tắc:**
- `select` chỉ hợp lệ bên trong `async func`
- Mỗi nhánh `on <handle> as <binding>:` chạy khi tác vụ đó hoàn thành trước
- Chỉ **một** nhánh được thực thi — tác vụ hoàn thành đầu tiên thắng
- Các tác vụ còn lại **không** tự động bị huỷ — dùng `cancel` tường minh nếu cần
- `on timeout:` là nhánh dự phòng nếu không tác vụ nào hoàn thành trong thời hạn
- Cho phép `select` lồng nhau

### 22.9 Tác vụ ly khai — `quiet`

`quiet` tạo tác vụ **bắn-và-quên** (fire-and-forget), ly khai khỏi hàm gọi. Hàm gọi không nhận handle — tác vụ chạy độc lập đến khi hoàn thành hoặc lỗi. Khối `revert`/`ensure` của nó chạy bình thường; lỗi được ghi qua `emit` nhưng không lan truyền.

```vir
quiet gui_analytics(event_data)
quiet xoa_cache()
```

**Ngữ nghĩa:**

| Khía cạnh | Hành vi |
|-----------|---------|
| Giá trị trả về | Không — `quiet` bỏ kết quả |
| Handle | Không — không thể `wait`, `cancel`, hay `select` tác vụ quiet |
| Xử lý lỗi | `revert`/`ensure` của tác vụ chạy; lỗi ghi qua `emit`, không lan truyền |
| Thời gian sống | Đến khi tác vụ hoàn thành hoặc scheduler tắt |
| Trường hợp sử dụng | Telemetry, logging, làm nóng cache, dọn nền |

**⚠ Cảnh báo:** Vì tác vụ `quiet` ly khai, rò rỉ tài nguyên là có thể nếu tác vụ mở tài nguyên mà không có `ensure`. Luôn dùng `ensure` để dọn dẹp trong tác vụ quiet.

### 22.10 Giới hạn

- `await` / `await pass` / `select` chỉ hợp lệ bên trong `async func`
- `cancel` là hợp tác — tác vụ đang kẹt trong C FFI không thể bị huỷ cho đến khi quyền điều khiển trả về Vir
- Để chia sẻ buffer dữ liệu thô giữa module mà không cần thông điệp, dùng `share` hoặc `ref` parameter thay vì `port`

### 22.11 Port — Điều phối tín hiệu giữa Worker

Xem **§23 Port** để biết đặc tả đầy đủ.

---

## 23. Port — Điều phối tín hiệu giữa các Worker

`port` là nguyên bản của Vir dành cho **phối hợp dựa trên thông điệp giữa các worker async**. Khác với `share`/`ref` cấp quyền truy cập trực tiếp vào bộ nhớ dữ liệu thô (ví dụ Framebuffer), `port` mang **tín hiệu có kiểu** qua hàng đợi; send/recv có thể cooperative-suspend tác vụ theo §23.6, không block OS thread để đợi queue capacity.

**Khi nào dùng `port` vs `share`/`ref`:**

| Tình huống | Dùng |
|----------|---------|
| Framebuffer, buffer âm thanh, bảng tra cứu | `share` hoặc `deck` — bộ nhớ trực tiếp, không sao chép |
| Gateway nhận telemetry từ các Satellite node | `port` — tín hiệu có kiểu, hàng đợi an toàn qua task |
| Truyền mảng lớn vào hàm để xử lý in-place | `ref` parameter |
| Gửi lệnh hoặc sự kiện từ producer đến consumer | `port` |

### 23.1 Khai báo

```vir
port signals: SatSignal          # port tín hiệu có kiểu (MPSC — nhiều producer, một consumer)
port commands: GatewayCmd        # một port khác trên cùng module
```

Port được khai báo cấp module với `port tên: KiểuThôngĐiệp`. Module khai báo **sở hữu** port (phía consumer). Mọi module import port có thể gửi vào đó.

### 23.2 Gửi tín hiệu

```vir
send signals <- SatSignal(id: 7, lat: 21.03, lon: 105.8)
send commands <- GatewayCmd.Ping
```

`send <port> <- <giá_trị>` đưa thông điệp vào hàng đợi mà không block OS thread để chờ capacity. Khi bounded port đầy, tác vụ async cooperative-suspend; code đồng bộ dùng API không chờ `trySend` (§23.6, VIR-SPC-0028).

### 23.3 Nhận tín hiệu

```vir
async func gateway_loop:
    loop:
        var msg = recv signals        # tạm dừng cho đến khi có thông điệp
        xu_ly(msg)
    end
end.
```

`recv <port>` tạm dừng `async func` hiện tại cho đến khi có thông điệp, rồi trả về giá trị. Đây là điểm tạm dừng (như `await`).

**Có timeout:**

```vir
async func gateway_loop:
    loop:
        var msg = recv(signals, timeout: 500ms)
        case msg:
            SatSignal as s: xu_ly_tin_hieu(s)
            timeout:        emit LOG_WARN("Không có tín hiệu trong 500 ms")
        end
    end
end.
```

### 23.4 Port với `select`

Nhiều port có thể đa hóa bằng `select`:

```vir
async func gateway_loop:
    loop:
        select:
            on recv(signals) as s:
                xu_ly_tin_hieu(s)
            end
            on recv(commands) as cmd:
                xu_ly_lenh(cmd)
            end
            on timeout(1s):
                emit LOG_WARN("Không tín hiệu trong 1s")
            end
        end
    end
end.
```

### 23.5 Xuất Port

Module công khai port bằng khai báo `port` ở cấp module:

```vir
# gateway.vri
port signals: SatSignal          # sở hữu phía consumer
port commands: GatewayCmd
```

Module satellite gửi vào đó:

```vir
# satellite.vri
include gateway;

func bao_cao_vi_tri(lat: f32, lon: f32):
    send gateway.signals <- SatSignal(id: NODE_ID, lat: lat, lon: lon)
end.
```

### 23.6 Ngữ nghĩa

| Thuộc tính | Hành vi |
|----------|-----------|
| Mô hình hàng đợi | MPSC — nhiều producer, một consumer |
| Sở hữu thông điệp | **Copy** khi gửi (kiểu Move bị move vào hàng đợi; rlàng buộc cũ vô hiệu) |
| Chặn | `send` không block OS thread để đợi capacity; bounded-full send cooperative-suspend tác vụ async. `recv` tạm dừng đến khi có tin, close hoặc timeout |
| Dung lượng hàng đợi | Không giới hạn mặc định; giới hạn: `port(cap: N) ten: T` |
| Hàng đợi đầy (có giới hạn) | Operation giữ ownership payload đang pending; suspend đến khi có capacity/close/cancel/timeout và enqueue tối đa một lần. Code đồng bộ dùng `trySend`, phân biệt success/full/closed |
| An toàn kiểu | Thời biên dịch — sử dụng sai kiểu là lỗi kiểu |
| An toàn luồng | Provider phải công bố capability same-executor/cross-executor/cross-thread; một source `lock` không tự chứng minh thread safety của toàn queue/frame |

### 23.7 So sánh với `share` và `deck`

```vir
# Đường dữ liệu thô — không sao chép, trực tiếp bộ nhớ
share framebuf: Pixel[SCREEN_W * SCREEN_H]   # các module đọc/ghi trực tiếp

# Buffer chia sẻ GPU — vùng mapped
deck render_target: Pixel[1920 * 1080]        # CPU-GPU mapped, lock để ghi nguyên tử

# Phối hợp tín hiệu — hàng đợi có kiểu
port frame_done: FrameEvent                  # renderer thông báo compositor
port user_input: InputEvent                  # module input thông báo UI
```

---

## 24. GPU, SIMD & Atomic Primitives

Vir cung cấp từ khoá hạng nhất cho vector SIMD, buffer chia sẻ GPU, thao tác swizzle, và truy cập bộ nhớ nguyên tử — cho phép đồ hoạ và tính toán hiệu năng cao mà không cần thư viện ngoài.

### 24.1 Vector SIMD — `flux`

`flux of (T, N)` khai báo vector SIMD có độ rộng cố định gồm `N` phần tử kiểu `T`. Compiler ánh xạ các phép toán sang lệnh SIMD native (ARM NEON, x86 SSE/AVX, WASM SIMD).

```vir
var pos: flux of (f32, 4) = flux(1.0, 2.0, 3.0, 1.0)
var vel: flux of (f32, 4) = flux(0.1, 0.0, -0.5, 0.0)

var next_pos = pos + vel          # cộng từng phần tử — một lệnh SIMD
```

**Kiểu phần tử hỗ trợ:** `f32`, `f64`, `i8`–`i64`, `u8`–`u64`
**Độ rộng phổ biến:** 2, 4, 8, 16 (phải là luỹ thừa 2)

| Thao tác | Cú pháp | Sinh ra |
|----------|---------|---------|
| Số học từng phần tử | `a + b`, `a * b`, `a - b` | SIMD `FADD`/`FMUL`/`FSUB` |
| Broadcast scalar | `flux(s, s, s, s)` hoặc `flux.splat(s)` | `DUP` / broadcast |
| Tích vô hướng | `flux.dot(a, b)` | chuỗi fused multiply-add |
| Độ dài / chuẩn hoá | `flux.len(v)`, `flux.norm(v)` | `SQRT` + nghịch đảo |
| Nạp từ bộ nhớ | `flux.load(ptr)` | SIMD load căn chỉnh |
| Lưu vào bộ nhớ | `flux.store(ptr, v)` | SIMD store căn chỉnh |

**Ngữ nghĩa:** `flux` là kiểu **Copy** (kích thước cố định, vừa thanh ghi). Không cấp phát heap.

### 24.2 Swizzle — `~`

Toán tử swizzle `~` xáo trộn hoặc nhân bản các kênh vector theo tên. Tên kênh theo quy ước `xyzw` (vị trí) hoặc `rgba` (màu sắc).

```vir
var v: flux of (f32, 4) = flux(1.0, 2.0, 3.0, 4.0)

var xyz  = v~xyz              # flux of (f32, 3) — bỏ w
var zyx  = v~zyx              # flux of (f32, 3) — đảo xyz
var xxxx = v~xxxx             # flux of (f32, 4) — broadcast x
var rg   = v~rg               # flux of (f32, 2) — đồng nghĩa với xy
```

**Quy tắc:**
- Ký tự kênh: `x`=0, `y`=1, `z`=2, `w`=3 (tương đương `r`, `g`, `b`, `a`)
- Độ rộng kết quả = số ký tự: `v~xy` → `flux of (T, 2)`
- Kênh có thể lặp: `v~xxyy` → `flux of (T, 4)`
- Swizzle là compile-time — không chi phí runtime (ánh xạ sang lệnh shuffle hoặc được gập)

**Write-masking — ghi chọn lọc qua swizzle:**

Swizzle bên **vế trái** phép gán giới hạn kênh được ghi, các kênh không nêu giữ nguyên giá trị cũ:

```vir
var v: flux of (f32, 4) = flux(1.0, 2.0, 3.0, 4.0)

v~xy = flux(10.0, 20.0)          # v = flux(10.0, 20.0, 3.0, 4.0) — z, w giữ nguyên
v~z  = flux(99.0)                 # v = flux(10.0, 20.0, 99.0, 4.0) — chỉ ghi z
v~rb = flux(0.5, 0.8)            # viết qua tên màu — r=x, b=z
```

**Quy tắc write-mask:**
- Tên kênh ở vế trái **không được lặp**: `v~xx = ...` là lỗi biên dịch
- Số kênh vế trái phải bằng độ rộng vế phải: `v~xyz = flux(1.0, 2.0)` → lỗi
- Kênh không nêu giữ nguyên — compiler sinh lệnh `INS` / blend mask (ARM NEON) hoặc `BLENDPS` (x86 SSE)
- Write-mask kết hợp với pipeline: `v~xy = src~zw` (copy z→x, w→y)

**Tích hợp pipeline:**

```vir
v~xyz |> project |> draw      # swizzle, rồi pipe qua các hàm
```

### 24.3 Buffer chia sẻ — `deck`

`deck` khai báo **buffer dữ liệu chia sẻ** cho giao tiếp CPU-GPU hoặc pipeline render nhiều giai đoạn. Deck là vùng nhớ có kiểu, kích thước cố định, có thể được ánh xạ đọc/ghi bởi cả CPU và GPU.

```vir
deck screen: Pixel[1920 * 1080]

func clear_screen:
    for i in 0..screen.len do
        screen[i] = Pixel(r: 0, g: 0, b: 0)
    end
end.
```

**Khai báo:** `deck tên: Kiểu[kích_thước]`

| Thuộc tính | Mô tả |
|-----------|--------|
| Kiểu | Bất kỳ kiểu Copy (`mold`, số nguyên có kích thước, `flux`) |
| Truy cập | Đánh chỉ mục như mảng: `deck[i]` |
| Bộ nhớ | Cấp phát trong vùng shared/mapped (tuỳ platform) |
| Thời gian sống | Cấp module — sống suốt chương trình |
| Ngữ nghĩa | **Move** (handle buffer); phần tử là **Copy** |
| Trường hợp | Framebuffer, vertex buffer, vùng staging compute |

**Ghi nguyên tử vào deck — xem §24.4.**

### 24.4 Nguyên tử — `lock` / `!!`

`lock` cung cấp truy cập **đọc-sửa-ghi nguyên tử** đến một vị trí bộ nhớ. Ngăn chặn data race khi nhiều tác vụ hoặc đơn vị phần cứng truy cập cùng địa chỉ.

**Dạng tiền tố — `lock`:**

```vir
lock screen[coord] = p           # ghi nguyên tử
lock counter += 1                 # tăng nguyên tử
var val = lock shared_flag        # đọc nguyên tử
```

**Dạng hậu tố — `!!`:**

```vir
screen[coord]!! = p              # ghi nguyên tử
counter!! += 1                    # tăng nguyên tử
var val = shared_flag!!           # đọc nguyên tử
```

Hai dạng tương đương. `lock` đọc trái-sang-phải ("khoá cái này, rồi thao tác"). `!!` đọc phải-sang-trái như hậu tố cảnh báo ("đây là vùng nhạy cảm!").

**Ngữ nghĩa:**

| Thao tác | Dạng `lock` | Dạng `!!` | Sinh ra |
|----------|------------|-----------|---------|
| Ghi nguyên tử | `lock x = v` | `x!! = v` | `STLR` (ARM64) / `XCHG` (x86) |
| Đọc nguyên tử | `var v = lock x` | `var v = x!!` | `LDAR` (ARM64) / `MOV` + fence (x86) |
| RMW nguyên tử | `lock x += 1` | `x!! += 1` | `LDAXR`/`STLXR` loop (ARM64) / `LOCK ADD` (x86) |
| Compare-and-swap | `lock.cas(x, old, new)` | — | `CAS` / `CMPXCHG` |

**Thứ tự bộ nhớ:** Mọi thao tác `lock`/`!!` dùng **sequentially consistent** mặc định. Cho relaxed ordering trong đường dẫn hiệu năng, dùng intrinsics `__atomic_load_relaxed` / `__atomic_store_relaxed`.

**⚠ Cảnh báo:** `lock`/`!!` bảo vệ **một thao tác đơn**. Cho critical section nhiều bước, kết hợp với `try`/`revert` hoặc giao thức mutex.

### 24.5 Ví dụ tổng hợp

```vir
mold Pixel: u16
    r: 5, g: 6, b: 5
end.

deck screen: Pixel[1920 * 1080]

func render:
    var p = Pixel(r: 31, g: 0, b: 0)
    var v: flux of (f32, 4) = get_pos()

    # Swizzle + pipeline
    v~xyz |> project |> draw

    # Ghi nguyên tử vào buffer chia sẻ
    lock screen[coord] = p
end.
```

---

## 25. UI / Reactive

Vir cung cấp các nguyên bản cấp ngôn ngữ cho lập trình UI phản ứng và đóng gói tài nguyên — không phụ thuộc runtime framework ngoài.

### 25.1 Biến trạng thái — `reactive`

```vir
reactive var count: i32 = 0
reactive var username: string = ""
```

`reactive` khai báo biến trạng thái. Khi giá trị thay đổi, compiler tự động phát sinh lệnh cập nhật mọi view/component phụ thuộc — không cần gọi refresh thủ công, không cần observable wrapper.

**Quy tắc:**
- `reactive` chỉ hợp lệ ở cấp module hoặc cấp `entity`
- Gán thông thường (`count = count + 1`) kích hoạt propagation
- Đọc `reactive` từ `infer`/`train` block không kích hoạt propagation

### 25.2 Ánh xạ Struct sang UI — `morph`

```vir
entity UserCard:
    name: string
    score: i32
end.

morph UserCard -> Panel:
    Label(text: name)
    ProgressBar(value: score, max: 100)
end
```

`morph` khai báo ánh xạ tĩnh từ entity/struct sang component UI. Compiler sinh binding tại thời biên dịch — không runtime reflection, không heap allocation ẩn. Khi trường entity thay đổi, chỉ component tương ứng re-render.

**Ngữ nghĩa:**

| Thuộc tính | Mô tả |
|-----------|--------|
| Thời điểm | Compile-time binding generation |
| Cập nhật | Granular — chỉ component bị ảnh hưởng bởi field thay đổi |
| DOM/layout | Tuỳ platform backend (native widget, WebAssembly DOM, GPU canvas) |

### 25.3 Nhúng tài nguyên — `bundle`

```vir
bundle icon_png:   u8[]   = embed "assets/icon.png"
bundle shader_src: string = embed "shaders/main.vert"
bundle config:     u8[]   = embed "config/default.toml"
```

`bundle` nhúng file tài nguyên vào binary lúc biên dịch. Kết quả là hằng số slice (`u8[]` hoặc `string`) — truy cập zero-overhead, không I/O runtime, không cần file system.

**Quy tắc:**
- Đường dẫn tương đối so với file `.vri` chứa khai báo
- Kiểu `u8[]` cho dữ liệu nhị phân; `string` cho UTF-8 text
- Kích thước file được kiểm tra tại biên dịch

### 25.4 Xuất API — `expose`

```vir
expose func get_user(id: u64) -> UserInfo:
    out db.lookup(id)
end.

expose func update_score(id: u64, delta: i32):
    db.users[id].score += delta
end.
```

`expose` chú thích hàm để compiler sinh glue code cho ABI endpoint. Target endpoint xác định qua build flag: REST (HTTP handler), gRPC (stub), IPC (message handler), hoặc WASM export.

**Ràng buộc kiểu:**
- Tham số và kiểu trả về phải là serializable: entity, số nguyên có kích thước, `string`, `bool`
- Không cho phép: `ptr`, `&mut`, raw `deck`, `flux` (non-serializable)
- `expose async func` phát sinh async endpoint (streaming / SSE)

### 25.5 Sandbox bảo mật — `isolate` (block)

**Isolation** = tạo một **execution context độc lập** với context hiện tại.

Hai dạng `isolate` cùng gốc Isolation, khác **chính sách** gắn kèm:

| Dạng | Cú pháp | Execution context + |
|------|---------|---------------------|
| Block `isolate` | `isolate: … end` | **sandbox policy** (mục này) |
| `try(isolate:)` | `try(isolate: […]):` | **snapshot / retry policy** (§13.7) |

```vir
isolate:
    var result = untrusted_plugin.run(input)
    out result
end
```

Block `isolate` chạy code trong sandbox với tập quyền hạn chế: không truy cập bộ nhớ ngoài block trừ tham số được truyền vào, không I/O trực tiếp, không gọi hàm trừ khi được `expose` vào sandbox.

Không phải hai nghĩa `isolate` tách rời — cùng Isolation, hai production / hai policy.

---

## 26. AI / Học máy

Vir tích hợp các nguyên bản AI/ML cấp ngôn ngữ: tensor aligned, matmul native, autodiff, và quantization — không phụ thuộc thư viện ngoài.

### 26.1 Kiểu Tensor — `tensor[T; S...]`

```vir
var weights: tensor[f32; 784, 128]
var input:   tensor[f32; 1, 784]
var output:  tensor[f32; 1, 128]
```

```text
tensor-type := "tensor" "[" element-type ";" dimension ("," dimension)* "]"
```

`tensor[T; S...]` khai báo mảng N chiều với alignment phù hợp cho NPU/GPU. Cú pháp này mở rộng quy ước kiểu mảng `[T]`: `T` vẫn là kiểu phần tử, còn phần sau dấu `;` là shape tĩnh. `tensor` là kiểu chuyên biệt mang cả kiểu phần tử và shape, không phải một generic thông thường; vì vậy không dùng `of`. Cả `tensor of (T)[S...]` và `tensor(T)[S...]` đều không hợp lệ. Bộ nhớ tự động căn chỉnh (aligned allocation), layout row-major. Compiler sinh lệnh load/store SIMD aligned.

**Kiểu phần tử T hỗ trợ:** `f32`, `f16`, `f64`, `i8`, `u8` (quantized), `i32` (accumulator)
**Chiều:** Bất kỳ số chiều D ≥ 1; kích thước kiểm tra tại biên dịch

Một kiểu tensor đã phân tích phải mang thông tin kiểu có cấu trúc:

```text
tensor[i32; 3, 2]
    element_type = i32
    rank         = 2
    shape        = [3, 2]
```

Kiểm tra kiểu và lowering phải phân nhánh theo `element_type` đã được phân tích (`f32`/`f64` là floating-point, `i32` là integer), không được dò ký tự trong toàn bộ chuỗi tên kiểu.

| Thuộc tính | Mô tả |
|-----------|--------|
| Bộ nhớ | Heap-allocated, aligned 64-byte (cache line) |
| Ngữ nghĩa | Move (handle tensor); phần tử là Copy |
| Thời gian sống | Quản lý qua ownership — không GC |
| Truy cập | `weights[i, j]` (multi-index) |

### 26.2 Nhân ma trận — `**` và `><`

```vir
var output = weights ** input          # matmul chuẩn: [M,K] ** [K,N] → [M,N]
var fused  = a >< b                    # fused multiply-accumulate (FMA)
```

`**` ánh xạ sang lệnh Tensor-core/SIMD native tương ứng platform: **ARM NEON FMMLA**, **x86 AVX-512 DPBF16**, **WASM simd128 dot product**.

`><` là toán tử **fused multiply-accumulate** — nhân rồi cộng tích lũy trong một lệnh hardware, tránh round-off trung gian, dùng trong dot product loop tối ưu.

**Kiểm tra kiểu matmul:**

```
tensor[T; M, K]  **  tensor[T; K, N]  →  tensor[T; M, N]
```

Kích thước không khớp là **lỗi kiểu tại biên dịch** — không runtime panic.

**Ưu tiên toán tử:** `**` và `><` ở mức 22 (cao hơn `*`/`/` ở mức 20).

### 26.3 Inference không gradient — `infer`

```vir
infer:
    var pred = model.forward(input)
    out pred
end
```

`infer` là block chỉ chạy forward. Compiler không sinh derivative code,
gradient buffer hay activation/execution-state chỉ phục vụ backward cho các giá
trị có toàn bộ lifetime trong block. Đặc tả không cam kết một tỷ lệ tiết kiệm
bộ nhớ cố định.

**Ngữ nghĩa:**
- Mọi phép toán `tensor` / `**` bên trong đều được tối ưu hoá cho forward-only
- Không thể gọi `.backward()` bên trong hoặc trên giá trị sinh từ `infer` block
- `infer` và `train` không thể lồng nhau

### 26.4 Training với Autodiff native — `train`

```vir
train:
    var pred = model.forward(input)
    var loss = cross_entropy(pred, label)
    loss.backward()
    optimizer.step(model)
end
```

`train` kích hoạt **reverse-mode autodiff native theo mô hình ahead-of-time**.
Sau phân tích kiểu, shape, effect và ownership, compiler chuyển operation graph
ở typed HIR/MIR/SSA thành forward program và reverse program liên kết với nhau.
`.backward()` gọi reverse code đã sinh tĩnh; runtime không tạo hay duyệt operator
node, parent link hoặc dispatch tape ngầm.

Derivative program có thể giữ activation tensor và execution state gọn (ví dụ
nhánh đã đi hoặc số vòng lặp) khi đạo hàm cần chúng. Đây là native storage do
compiler lập kế hoạch, không phải dynamic computation graph. Compiler không
được âm thầm fallback sang runtime graph tracing.

**Biên differentiability và compile-time:**

- Dtype, rank, shape, derivative của operator và target capability phải được
  giải quyết trước artifact emission. Tensor static-shape native chỉ hợp lệ khi
  target đang chọn có đủ forward và reverse kernel cần thiết.
- Phép toán scalar/tensor, lời gọi hàm, nhánh và vòng lặp chỉ differentiable khi
  mọi đường phụ thuộc dữ liệu có derivative đã định kiểu và compiler dựng được
  reverse CFG. Compiler/target chưa có capability phải báo diagnostic ổn định;
  dynamic control flow không cho phép runtime tracing.
- Rank hoặc shape tensor phụ thuộc dữ liệu nằm ngoài static tensor contract và
  phải bị reject. Recursion, indirect/extern call, custom operator hoặc call có
  side effect cần derivative contract được phê duyệt; nếu không phải fail closed.
- Mutation và alias chỉ hợp lệ khi ownership/borrow analysis nhận diện đúng
  version của giá trị và giữ mọi activation cần cho reverse. Reverse program
  không replay I/O hay external effect quan sát được.
- Custom-gradient, stop-gradient, higher-order derivative và opt-in runtime
  graph API là non-goal của v3.2.0; compiler không được suy diễn ngầm các cơ chế
  này và phải reject cho đến khi SPEC sau định nghĩa contract.

**Contract gradient:**

- `.backward()` trên tensor root seed gradient bằng tensor toàn số một có cùng
  static shape và dtype; gradient giữ shape và differentiable accumulation dtype
  của primal.
- Các contribution từ fan-out được cộng trong reverse program. Mỗi lần gọi
  `.backward()` thay thế reachable gradient set; accumulation chỉ diễn ra trong
  lần gọi đó, nên gọi lặp là deterministic và không tự cộng với lần trước.
- `value.grad` là public tensor projection sau backward thành công cho train
  value reachable. Đọc trước backward, ngoài `train`, hoặc trên giá trị
  unreachable/unsupported là lỗi compile-time.

**Storage và cleanup:**

- Activation, execution-state và gradient storage tuân ownership, borrow,
  arena, promotion và alignment thông thường. Compiler lập lifetime và cleanup
  trên normal, early-return và error exit.
- Buffer reuse và checkpoint/recompute chỉ là optimization nếu giữ nguyên giá
  trị/effect quan sát được. SPEC không cam kết hệ số RAM hay tốc độ cố định giữa
  `infer` và `train`.

**So sánh `infer` vs `train`:**

| | `infer` | `train` |
|---|---|---|
| Gradient tracking | Tắt | Bật |
| Storage cho backward | Không | Activation, execution state và gradient do compiler lập kế hoạch |
| Reverse execution | Không | Reverse program sinh tĩnh |
| `.backward()` | Không cho phép | Có |
| Mục đích | Deployment / serving | Huấn luyện mô hình |

### 26.5 Nén độ chính xác — `quantize`

```vir
var model_q8 = quantize(model, bits: 8)    # INT8 — 75% giảm RAM
var model_q4 = quantize(model, bits: 4)    # INT4 — 87.5% giảm RAM (yêu cầu NPU native)
```

`quantize` chuyển đổi tensor `f32`/`f16` sang dạng compact để tăng tốc inference và giảm RAM. Compiler sinh lệnh dequantize tại điểm `infer` tương ứng — trong suốt với code logic.

| Mức | Kiểu lưu trữ | Giảm RAM | Ghi chú |
|-----|-------------|---------|---------|
| `bits: 32` | `f32` | 0% | Chuẩn — độ chính xác đầy đủ |
| `bits: 16` | `f16` | 50% | Mất mát nhỏ — phù hợp hầu hết mô hình |
| `bits: 8`  | `i8`  | 75% | Đủ cho inference production |
| `bits: 4`  | INT4  | 87.5% | Yêu cầu NPU với hỗ trợ INT4 native |

#### 26.5.1 Hợp đồng số học và layout

Đầu vào của `quantize` phải là dense tensor có phần tử `f16`, `f32`, hoặc
`f64`; `bits` phải là literal thời gian biên dịch thuộc `{4, 8, 16, 32}`.
Compiler phải từ chối mọi lời gọi không thỏa điều kiện này trước khi sinh
artifact.

Giá trị runtime do `quantize` tạo có header nội bộ gồm bốn trường 64-bit theo
thứ tự `numel`, `bits`, `scale`, `zero_point`, tiếp theo là payload tại byte
offset 32. Header là chi tiết ABI nội bộ, không phải một record công khai có
thể được tạo hoặc sửa bằng safe Vir. Mọi codec trong mục này dùng
`zero_point = 0`.

Với `bits: 8` và `bits: 4`, đặt `Qmax` lần lượt là 127 và 7. Mỗi phần tử đầu
vào phải hữu hạn và có trị tuyệt đối nhỏ hơn `2^63`; vi phạm điều kiện này làm
chương trình kết thúc bất thường với trạng thái runtime 133 trước khi trả về
tensor lượng tử. Đặt:

```text
t_i   = trunc_toward_zero(x_i)
m     = max_i(abs(t_i))
scale = max(1, ceil(m / Qmax))
q_i   = clamp(trunc_toward_zero(t_i / scale), -Qmax, Qmax)
```

`bits: 8` lưu từng `q_i` dưới dạng bù hai `i8`. `bits: 4` lưu bù hai 4-bit,
phần tử chỉ số chẵn ở nibble thấp và phần tử chỉ số lẻ kế tiếp ở nibble cao.
Nếu `numel` lẻ, nibble cao không dùng của byte cuối bắt buộc bằng 0. `-0.0`
được chuẩn hóa thành integer 0. Khi dùng trong `infer`, giá trị logic được
khôi phục bằng `q_i * scale`.

Với `bits: 16`, payload là IEEE-754 binary16; với `bits: 32`, payload là
IEEE-754 binary32. Chuyển đổi giảm độ chính xác dùng round-to-nearest,
ties-to-even; `scale = 1` và `zero_point = 0`. Dấu của zero và phân loại IEEE
của `+Infinity`, `-Infinity`, và NaN phải được bảo toàn. Payload và dấu cụ thể
của NaN không được bảo đảm giữa các target, nhưng kết quả phải vẫn là NaN.

Giá trị `QuantizedTensor` chỉ hợp lệ khi được tạo bởi compiler/runtime theo
hợp đồng trên và metadata tĩnh của nó khớp với phép toán tiêu thụ. Việc giả
mạo hoặc sửa header/payload qua raw pointer, FFI, hay intrinsic ghi bộ nhớ là
unsafe behavior nằm ngoài hợp đồng ngôn ngữ; runtime không có nghĩa vụ chấp
nhận hay chẩn đoán payload đó.

---

## 27. Intrinsics hệ thống

Vir cung cấp các hàm nội tại cấp thấp cho lập trình hệ thống (không cần `@bind(c)`):

| Intrinsic | Mô tả |
|-----------|--------|
| `__syscall(num, a0, a1, a2)` | Gọi hệ thống thô |
| `__memcpy(dst, src, n)` | Sao chép bộ nhớ |
| `__memset(dst, val, n)` | Điền bộ nhớ |
| `__clz(x)` | Đếm bit 0 đầu (leading zeros) |
| `__ctz(x)` | Đếm bit 0 cuối (trailing zeros) |
| `__popcnt(x)` | Đếm bit 1 (population count) |
| `__bswap(x)` | Đảo byte |
| `__neg(x)` | Phủ định |
| `__not(x)` | NOT bit |
| `__fence()` | Hàng rào bộ nhớ (memory barrier) |
| `__trap()` | Kích hoạt hardware trap |
| `volatile_read(addr)` | Đọc volatile + barrier |
| `volatile_write(addr, val)` | Ghi volatile + barrier |

---

## 28. Cú pháp chuẩn duy nhất

Vir chỉ có **một** cú pháp nguồn chuẩn dùng từ khoá tiếng Anh, được quy định bởi §29 (Từ khoá tham chiếu) và ngữ pháp trong đặc tả này. Trình biên dịch (`virc`) chỉ nhận đúng bộ từ khoá đó.

Các bộ từ khoá bản địa hoá (tiếng Việt, Trung, Nhật, Hàn), hệ thống adapter ngôn ngữ tự nhiên SubLib và lớp ánh xạ cụm từ KeywordRegistry **không thuộc ngôn ngữ** và không được trình biên dịch hỗ trợ. Mã nguồn là UTF-8: chuỗi ký tự và chú thích có thể chứa bất kỳ văn bản Unicode nào; việc khớp Unicode scalar / CJK do Virgex đảm nhiệm (xem VIR-SPC-0019 và VIR-SPC-0027), không phải bằng từ khoá ngôn ngữ thay thế.

Số mục §28 được giữ lại để các tham chiếu tới §29–§31 trong các paper khác không bị lệch.

---

## 29. Từ khoá tham chiếu

### Lõi

| Từ khoá | Mục đích |
|---------|---------|
| `func` | Định nghĩa hàm |
| `end.` | Đóng khối định nghĩa / khai báo top-level (`func`, `entity`, `enum`, `register`, `mold`, stub `@bind`, …); `method` trong entity là khối lồng và đóng bằng `end` — xem §1 và §7.2 |
| `end` | Đóng khối điều khiển / câu lệnh (`if`, `when`, `for`, `loop`, `case`, `try`, `arena`, `map`, `select`, …) — xem §1 |
| `out` | Đưa kết quả ra ngoài — return / tham số `out` / phần tử `map` (một nghĩa; đích khác nhau — §6.1) |
| `var` | Khai báo biến có thể thay đổi |
| `let` | Ràng buộc biến bất biến |
| `const` | Hằng số biên dịch |

### Luồng điều khiển

| Từ khoá | Mục đích |
|---------|---------|
| `if` | Nhánh điều kiện |
| `eif` | Nhánh else-if |
| `else` | Nhánh mặc định |
| `when ... loop` | Vòng while |
| `for ... in` | Vòng for phạm vi |
| `loop` | Phần sau được lặp — vô điều kiện / sau `when` / `loop N` (§9.2–9.5); một nghĩa |
| `break` | Thoát vòng lặp |
| `skip` | Nhảy vòng tiếp |
| `case` | Biểu thức switch/match |

### Kiểu dữ liệu

| Từ khoá | Mục đích |
|---------|---------|
| `entity` | Định nghĩa kiểu struct |
| `packed` | Bổ sung cho entity — bố trí liên tiếp |
| `enum` | Định nghĩa hằng số nguyên có tên |
| `register` | Định nghĩa ánh xạ bit thanh ghi phần cứng |
| `mold` | Định nghĩa bit-field đa dụng (đóng gói dữ liệu) |
| `method` | Định nghĩa hàm gắn với entity |
| `dict` | Kiểu từ điển key-value; literal dùng `[k: v, ...]` |
| `map` | Biểu thức biến đổi (functional map) |

### Phần cứng & SIMD

| Từ khoá / Toán tử | Mục đích |
|-------------------|--------|
| `mold` | Khai báo bit-field đa dụng — đóng gói dữ liệu, không phải hardware-volatile (§16.6) |
| `flux of (T, N)` | Kiểu vector SIMD — N phần tử kiểu T; ánh xạ sang ARM NEON / x86 SSE-AVX / WASM SIMD (§23.1) |
| `deck` | Buffer chia sẻ — vùng nhớ có kiểu, cố định cho CPU-GPU hoặc pipeline nhiều giai đoạn (§23.3) |
| `~` | Hậu tố swizzle — xáo trộn/nhân bản kênh `flux`: `v~xyz`, `v~rgba`; hỗ trợ write-masking: `v~xy = flux(a, b)` (§24.2) |
| `lock` | Tiền tố nguyên tử — đọc-sửa-ghi sequentially consistent (§23.4) |
| `!!` | Hậu tố nguyên tử — tương đương `lock`; đánh dấu vị trí nhạy cảm (§23.4) |

### Hệ thống Module

| Từ khoá | Mục đích |
|---------|---------|
| `include` | Ghép implementation fragment vào logical module hiện tại; không tạo namespace |
| `import` | Đưa declarations đã export vào local scope hoặc bind namespace module |
| `from` | Chỉ định module nguồn |
| `as` | Đổi tên whole-module/selective import hoặc ép kiểu; không hợp lệ với include |
| `export` | Xuất hàm cho module khác |
| `share` | Chia sẻ biến cấp module |

### Ownership & Borrow

| Từ khoá / Cú pháp | Mục đích |
|---------|----------|
| `&expr` | Shared borrow — tham chiếu chỉ đọc, không tiêu thụ |
| `&mut expr` | Mutable borrow — tham chiếu ghi độc quyền |
| `let` | Ràng buộc bất biến; move semantics cho kiểu non-copy |
| `var` | Ràng buộc có thể thay đổi; move semantics cho kiểu non-copy |

> Kiểu Copy (`int`, `float`, `bool`, số nguyên có kích thước) được copy ngầm khi gán. Kiểu Move (`string`, `array`, `entity`, `dict`) chuyển ownership — dùng `&` để borrow thay vì move.

### Xử lý lỗi

| Từ khoá | Mục đích |
|---------|---------|
| `throw` | Ném lỗi (dừng luồng bình thường) |
| `ensure` | Bảo vệ phạm vi — luôn chạy khi thoát hàm |
| `revert` | Bảo vệ phạm vi — chỉ chạy khi lỗi/throw (cấp hàm và cấp try cục bộ) |
| `try` | Mở khối ranh giới bắt lỗi cục bộ |
| `erx` | Đọc mã lỗi đã throw (thanh ghi lỗi) |
| `emit` | Ghi sự kiện/log có cấu trúc |
| `timeout` | Tham số cho `try` — tự động huỷ sau thời hạn |
| `isolate` | Isolation: execution context độc lập — `try(isolate:)` = snapshot/retry (§13.7); block = sandbox (§25.5) |
| `atomic` (var) | Bổ ngữ biến — cho phép mutation xuyên retry mà không khôi phục, tắt W302 (§13.7) |
| `retry` | Trong `revert` cục bộ — khởi lại khối try hiện tại |
| `rethrow` | Trong `revert` cục bộ — lan truyền đến revert cấp hàm |

### Tham số

| Từ khoá | Mục đích |
|---------|---------|
| `in` | (1) Section nhóm tham số đầu vào §14 — (2) thành phần `for … in` §9.3; hai production, không cạnh tranh |
| `ref` | Nhóm tham số tham chiếu (đọc-ghi, ảnh hưởng bên gọi) |
| `out` | Nhóm tham số đầu ra — đích `out` là slot cho bên gọi (§6.1, §14) |
| `this` | Tham số ngầm trong method; quy ước tham số đầu cho UFCS |

### FFI & Hệ thống

| Từ khoá | Mục đích |
|---------|---------|
| `@bind(c)` | Khai báo hàm C ngoại |
| `@bind(asm)` | Hàm hợp ngữ nội tuyến |
| `@bind(wasm)` | Khai báo hàm WASM ngoại |
| `@entry` | Đánh dấu điểm nhập kernel/bare-metal |
| `ptr` | Kiểu con trỏ thô |
| `precomp` | Khối/hàm thực thi thời gian biên dịch |
| `arena` | Khối sub-arena — vùng nhớ có phạm vi (§4.6) |
| `arr_compact` | Thu hồi dead space resize mảng (§19.4) |

### Bất đồng bộ

| Từ khoá | Mục đích |
|---------|---------|
| `async` | Khai báo hàm bất đồng bộ |
| `await` | Tạm dừng hàm và chờ thao tác async hoàn thành |
| `await pass` | Nhường quyền tường minh — tạm dừng một nhịp scheduler, chống chiếm CPU (§22.6) |
| `task` | Tạo tác vụ async; trả về task handle |
| `wait` | Chờ tác vụ hoàn thành — block bên gọi đến khi xong |
| `cancel` | Yêu cầu huỷ hợp tác tác vụ đang chạy (§22.7) |
| `select` | Đa nhiệm hoá sự kiện — chờ tác vụ đầu tiên hoàn thành trong nhiều task (§22.8) |
| `quiet` | Tạo tác vụ ly khai bắn-và-quên — không handle, không lan truyền lỗi (§22.9) |
| `port` | Khai báo cổng tín hiệu cấp module có kiểu — MPSC, hàng đợi, an toàn qua task (§23) |
| `send` | Đưa thông điệp vào port: `send port <- giá_trị`; bounded-full cooperative-suspend, không block OS thread để đợi capacity (§23.2) |
| `recv` | Nhận thông điệp từ port: `recv port` — điểm tạm dừng async (§23.3) |

### UI / Reactive

| Từ khoá | Mục đích |
|---------|----------|
| `reactive` | Biến trạng thái tự động cập nhật UI khi thay đổi — không cần gọi refresh thủ công (§25.1) |
| `morph` | Ánh xạ tĩnh từ entity/struct sang component UI tại thời biên dịch (§25.2) |
| `bundle` | Nhúng file tài nguyên vào binary lúc biên dịch; trả về slice hằng — không I/O runtime (§25.3) |
| `expose` | Chú thích hàm để compiler sinh API endpoint (REST, IPC, WASM export) (§25.4) |
| `isolate` (block) | Isolation + sandbox policy — giới hạn bộ nhớ/I/O; cùng gốc với `try(isolate:)` (§13.7) (§25.5) |

### AI / Học máy

| Từ khoá / Toán tử | Mục đích |
|---------|----------|
| `tensor[T; S...]` | Mảng N chiều NPU/GPU-aligned — layout row-major, aligned 64-byte (§26.1) |
| `**` | Matmul — ánh xạ sang SIMD/Tensor-core (NEON FMMLA, AVX-512, WASM simd128) (§26.2) |
| `><` | Fused multiply-accumulate (FMA) — nhân + cộng tích lũy một lệnh, không round-off trung gian (§26.2) |
| `infer` | Block inference không gradient — tắt autodiff, thấp RAM (§26.3) |
| `train` | Block training với autodiff native — `.backward()` tính gradient tự động (§26.4) |
| `quantize` | Nén độ chính xác tensor (INT8/INT4) để tăng tốc inference, giảm RAM (§26.5) |

### Khác

| Từ khoá | Mục đích |
|---------|---------|
| `none` | Giá trị null |
| `true` / `false` | Giá trị boolean |
| `mod` | Toán tử modulo |
| `xor` / `shl` / `shr` | Toán tử bit |
| `and` / `or` | AND / OR bit |

---

## 30. Bảng ưu tiên toán tử

Từ cao đến thấp:

| Ưu tiên | Toán tử | Kết hợp |
|---------|---------|---------|
| 40 | `.` `?.` | Trái |
| 39 | `~` (postfix swizzle) | Trái |
| 38 | `!!` (postfix nguyên tử) | Trái |
| 30 | `^` (luỹ thừa) | Phải |
| 28 | `!` `-` `&` `&mut` (tiền tố một ngôi / unary) | Phải |
| 26 | `as` `>>` (chuyển đổi / ép kiểu) | Trái |
| 22 | `**` `><` | Trái |
| 20 | `*` `/` | Trái |
| 18 | `%` `mod` | Trái |
| 16 | `+` `-` | Trái |
| 14 | `shl` `shr` (dịch bit) | Trái |
| 12 | `and` (AND bit) | Trái |
| 11 | `xor` (XOR bit) | Trái |
| 10 | `or` (OR bit) | Trái |
| 8 | `:~` (so khớp mẫu) | Trái |
| 6 | `>` `<` `>=` `<=` | Trái |
| 5 | `==` `!=` `?=` `?=/=` | Trái |
| 3 | `&` (AND logic, ngắn mạch) | Trái |
| 2 | <code>&#124;&#124;</code> (OR logic, ngắn mạch) | Trái |
| 1 | `=` `+=` `-=` `*=` `/=` `%=` `&=` <code>&#124;=</code> `^=` | Phải |

> **Ghi chú (v3.11.0 — `VIR-ISS-0027`, `VIR-PLN-0018`):**
> - Ép kiểu (`as`, `>>` ở mức 26) yếu hơn tiền tố một ngôi (`-1 as ptr` ≡ `(-1) as ptr`, `&x as ptr` ≡ `(&x) as ptr`) và mạnh hơn phép nhân/chia/cộng/trừ (`a * b as i32` ≡ `a * (b as i32)`).
> - Toán tử bit (`shl`/`shr` 14 > `and` 12 > `xor` 11 > `or` 10) mạnh hơn phép so sánh (`flags and MASK == 0` ≡ `(flags and MASK) == 0`), còn toán tử logic `&` (3) và `||` (2) yếu hơn phép so sánh.
> - `&` được phân giải rành mạch theo ngữ cảnh cú pháp: mượn tham chiếu (`&arr`), kiểu tham chiếu (`&T`), và AND logic (`a & b`).
> - Luỹ thừa `^` (30) mạnh hơn mọi toán tử tiền tố một ngôi (28): `-x^2` ≡ `-(x^2)` và `!x^2` ≡ `!(x^2)`, trong khi số mũ một ngôi trực tiếp (`2^-3`) vẫn hợp lệ theo §10.1. Việc triển khai trong trình biên dịch và migration corpus được theo dõi tại `VIRC-ISS-0146`.

---

## 31. Thay đổi so với v1.2

| Tính năng | v1.2 | v2.0 |
|-----------|------|------|
| Luỹ thừa mũ âm | Không có contract chuẩn | `x^-n` hợp lệ và trả về `float` binary64 theo nghịch đảo |
| UFCS | — | `x.func()` ≡ `func(x)` với từ khoá `this` |
| Entity method | — | Từ khoá `method` bên trong entity cho hàm gắn kết |
| Packed entity | — | `packed entity` bố trí liên tiếp |
| Nội suy chuỗi | — | `"Hello $name"`, `"$(expr)"`, `"$$"` |
| throw | — | `throw <expr>` với mã lỗi |
| ensure | — | `ensure` bảo vệ phạm vi (luôn chạy) |
| revert | — | `revert` bảo vệ phạm vi (chỉ khi lỗi) |
| ref params | — | Khối tham số `in`/`ref`/`out` theo nhóm |
| FFI | — | `@bind(c)` giao tiếp C, `@bind(asm)` hợp ngữ, `@bind(wasm)` WASM |
| Register | — | `register Name: u32 ... end.` ánh xạ bit |
| precomp | — | `precomp` bổ ngữ từ khoá cho tính toán thời biên dịch |
| @entry | — | Điểm nhập bare-metal tuỳ chọn |
| try / revert | — | `try: ... revert ... end` ranh giới lỗi cục bộ với bồi hoàn Saga |
| emit | — | `emit LOG_INFO(...)` ghi sự kiện/log có cấu trúc |
| timeout | — | `try(timeout: 5s):` tự động huỷ sau thời hạn |
| retry / rethrow | — | Điều khiển kết thúc trong `revert` cục bộ; `resume retry` / `resume revert` cũ bị deprecated trong 2.x |
| isolate | — | Isolation = execution context độc lập; `try(isolate:)` = snapshot/retry; block = sandbox (§13.7, §25.5) |
| retry an toàn | — | Compiler phát W302 nếu biến bị đột biến trong try, khối có `retry`, và biến không trong `isolate` hoặc chưa reset trong `revert` (§13.7) |
| `await pass` | — | Điểm nhường quyền tường minh — chống chiếm CPU trong vòng lặp async hợp tác (§22.6) |
| `cancel` | — | Huỷ tác vụ hợp tác — gửi tại `await` tiếp theo (§22.7) |
| `select` | — | Đa nhiệm hoá sự kiện — `select: on t1 as r: ... end` chạy đua nhiều tác vụ (§22.8) |
| `quiet` | — | Tác vụ ly khai bắn-và-quên — không handle, lỗi ghi log không lan truyền (§22.9) |
| `port` | — | Cổng tín hiệu cấp module có kiểu — MPSC, hàng đợi, an toàn qua async task (§23) |
| `send` / `recv` | — | Gửi/nhận thông điệp port — bounded-full `send` và `recv` có thể suspend tác vụ (§23.2–23.3) |
| `mold` | `register` (dùng đóng gói) | `mold Tên: u16 r:5, g:6, b:5 end.` — bit-field đa dụng (§16.6) |
| `flux` | — | `flux of (T, N)` — kiểu vector SIMD, ánh xạ sang NEON/SSE-AVX/WASM SIMD (§24.1) |
| Swizzle `~` | — | `v~xyz` — hậu tố xáo trộn/nhân bản kênh `flux`; write-masking: `v~xy = flux(a, b)` (§24.2) |
| `deck` | — | `deck tên: Kiểu[kích_thước]` — buffer chia sẻ CPU-GPU (§24.3) |
| `lock` / `!!` | — | Đọc-sửa-ghi nguyên tử: `lock x += 1` hoặc `x!! += 1` (§24.4) |
| `atomic` (var) | — | Bổ ngữ biến cho retry logic — cho phép mutation xuyên `retry` mà không bị khôi phục, tắt W302 (§13.7) |
| Swizzle write-mask | — | `v~xy = flux(a, b)` — ghi chọn lọc kênh, kênh không nêu giữ nguyên; sinh `INS`/`BLENDPS` (§24.2) |
| `reactive` | — | Biến trạng thái tự động cập nhật UI — propagation tại biên dịch, không runtime refresh (§25.1) |
| `morph` | — | Ánh xạ tĩnh entity/struct → component UI — binding sinh tại biên dịch, không reflection (§25.2) |
| `bundle` | — | Nhúng tài nguyên vào binary lúc biên dịch — slice hằng, zero-overhead, không I/O (§25.3) |
| `expose` | — | Chú thích hàm thành API endpoint — compiler sinh REST/IPC/WASM glue code (§25.4) |
| `isolate` (block) | `try(isolate:)` (snapshot/retry) | Cùng Isolation: block = sandbox policy; try = snapshot/retry policy (§13.7, §25.5) |
| `tensor[T; S...]` | — | Mảng N chiều NPU/GPU-aligned — row-major, aligned 64-byte, kiểm tra kích thước tại biên dịch (§26.1) |
| `**` | — | Matmul — `[M,K]**[K,N]→[M,N]`; ánh xạ NEON FMMLA / AVX-512 / WASM simd128 (§26.2) |
| `><` | — | Fused multiply-accumulate (FMA) — nhân + cộng tích lũy một lệnh, tránh round-off (§26.2) |
| `infer` | — | Block forward-only không gradient; không derivative program/backward state (§26.3) |
| `train` | — | Block training autodiff native — `.backward()` tính gradient ngược tự động (§26.4) |
| `quantize` | — | Nén độ chính xác tensor INT8/INT4 — tăng tốc inference, giảm RAM (§26.5) |
| erx | — | Thanh ghi lỗi — đọc mã lỗi đã throw |
| Borrow checker | — | An toàn ownership/borrow/move thời biên dịch — không runtime overhead (§4.8) |
| `&` / `&mut` | — | Cú pháp shared / mutable borrow — kiểm tra bởi borrow checker (§4.8) |
| Move semantics | — | Kiểu non-copy move khi gán; ràng buộc cũ bị vô hiệu hoá (§4.8) |
| arena block | — | `arena: ... end` sub-arena có phạm vi cho thu hồi bộ nhớ vòng lặp (§4.6) |
| Phân tầng runtime | — | Language / Compiler / Library tách cứng; compiler không biết scheduler; zero-cost = không dùng thì không có trong binary (§1.2, `VIR_EXECUTION_MODEL.md`) |
| callable field | — | Bước UFCS 2: `x.callback()` gọi field giá trị hàm có kiểu và chỉ truyền đối số tường minh (§11) |
| Quy tắc biên lexer nội suy | — | `$ident` dừng tại `[`, toán tử; dùng `$(expr)` cho biểu thức phức tạp (§12.6) |
| arr_compact | — | `arr_compact(arr)` — thu hồi dead space resize mảng (§19.4) |
| Kiểu mũi tên trả về | `func f(): int` | `func f() -> int:` |
| dict (thay map) | `map[K,V]` | Kiểu `dict of (K, V)` + literal `[key: value, ...]` — cùng cú pháp `[]`, có `:` là dict |
| `Hashable` / dict key | `method hash -> int`; entity so field-by-field | `interface Hashable`: `hash -> u64` + `equals` (hoặc `operator ==`); `dict of (K, V)` yêu cầu `K: Hashable` (§20.1.4) |
| Map biểu thức | — | `map x in list: out expr end` — biến đổi |
| Kiểu có kích thước | `int`, `float`, `string`, `bool` | + `i8`–`i64`, `u8`–`u64`, `ptr` |
| Include đường dẫn | `include math;` | + `include net.http;` (ánh xạ thư mục) |
| Include composition | — | `include internal;` thêm declarations cùng module, không tạo namespace hay tự export |
| Import alias | — | `import get from net.http as fetch;` |

---

*Đặc tả Ngôn ngữ Vir v3.7 — Ngôn ngữ lập trình hệ thống biên dịch native không phụ thuộc.*
*Mục tiêu: ARM64 (Mach-O), x86-64 (ELF), WebAssembly.*
*Trình biên dịch tự lưu trữ: virc.vri (viết hoàn toàn bằng Vir).*

## 99. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-11-20 | 3.9.0 | Duyệt ranh giới native type/ECMAScript/library và matrix §§22–25 theo VIR-ISS-0012; kích hoạt concurrency contract độc lập provider, sửa bounded-full suspension và giữ compatibility đến khi có migration tường minh. |
| 2026-10-14 | 3.7.0 | Định nghĩa candidate nhóm khai báo phân giải theo symbol và source-order, kế thừa var/let/const, lỗi assignment terminal, shadowing tường minh, ranh giới không phụ thuộc indentation và implicit var ngoài group theo VIR-ISS-0020 |
| 2026-10-10 | 3.6.0 | Kích hoạt VIR-SPC-0021: include là same-module implementation composition không alias, chỉ whole-module import bind namespace giới hạn bởi export, còn compiler conformance tiếp tục thuộc VIRC-ISS-0065 |
| 2026-10-10 | 3.5.0 | Thêm tham chiếu tập trung cho entity/method và UFCS, chuẩn hoá callable-only shadowing cùng terminal no-fallback, giữ non-callable-field UFCS fallthrough, đồng thời ghi rõ direct-call pinning và rủi ro tương thích API theo VIR-ISS-0019 |
| 2026-10-10 | 3.4.0 | Quy định method trong entity là khối lồng đóng bằng `end`, dành `end.` cho entity sở hữu, loại `method` cấp module và giữ free-function UFCS là cơ chế mở rộng độc lập theo VIR-ISS-0018 |
| 2026-10-10 | 3.3.0 | Chọn `import module` làm form whole-module chuẩn, giới hạn `from` cho selective import có danh sách symbol không rỗng, loại `import from module` và ghi decision record tại VIR-ISS-0017 |
| 2026-10-08 | 3.2.0 | Định nghĩa AOT-first reverse-mode autodiff, fail-closed differentiation/target rules, lifetime activation do compiler lập kế hoạch, semantics gradient/repeated backward công khai và bỏ cam kết tracing/RAM cố định |
| 2026-10-08 | 3.1.2 | Chuẩn hóa layout, scale/zero-point, truncation, saturation, INT4 odd nibble, signed zero, NaN/Infinity, miền số nguyên và malformed-input policy cho `quantize` |
| 2026-10-06 | 3.1.1 | Sửa toàn bộ ví dụ dịch bit Vir sang `shl`/`shr` và giữ `>>` riêng cho phép cast |
| 2026-10-06 | 3.1.0 | Mô tả registered dotted Module ID, direct `.vri` path compatibility, legacy dot-to-path fallback và canonical convergence giữa các spelling tương đương |
| 2026-10-06 | 3.0.0 | Chuẩn hóa module contract dựa trên registry, multi-include và namespace/umbrella import; thống nhất selective import cho mọi declaration kind; loại form forward/deferred cũ; reserve exact stdlib Module ID |
| 2026-10-04 | 2.1.0 | Chuẩn hóa chuyển luồng bồi hoàn cục bộ thành `retry`/`rethrow` và tách callable field có kiểu khỏi `ptr` thô |
| 2026-10-02 | 2.0.0 | Migrated from `docs/vir_language_spec_v2.0_vi.md` and assigned stable ID `VIR-SPC-0018` |
| 2026-11-12 | 3.8.0 | Đồng bộ default theo declaration, selector ambiguity, lexical escape/reclamation và ranh giới cost/evidence theo VIR-ISS-0015/0016/0021/0022, VIR-PLN-0015 |
| 2026-12-03 | 3.10.0 | VIR-ISS-0023/0024/0025: mandatory normalized per-function Typed HIR with semantic side-tables/streaming; opt-in generation/ABI/layout/OSR and precise relocation/pinning/cleanup boundaries; preserved ordinary ownership/native representation and separate implementation qualification. |
| 2026-12-12 | 3.10.1 | Gỡ bỏ mục §28 "Hỗ trợ đa ngôn ngữ" đã lỗi thời (bảng từ khoá Việt/Trung/Nhật/Hàn, SubLib, KeywordRegistry); §28 nay nêu rõ cú pháp chuẩn duy nhất bằng tiếng Anh, khớp với trình biên dịch và các paper kiến trúc (VIR-SPC-0001/0003). Không đổi bộ từ khoá ở §29. |
| 2026-12-13 | 3.11.0 | VIR-ISS-0027 / VIR-PLN-0018: nâng ép kiểu (`as`, `>>`) lên mức ưu tiên 26 (dưới unary 28, trên `**`/`*`/`/`/`+`/`-`); tách toán tử bit (`shl`/`shr` 14, `and` 12, `xor` 11, `or` 10) lên trên phép so sánh và giữ toán tử logic (`&` 3, `||` 2) dưới phép so sánh, đồng thời khẳng định giữ nguyên đa nghĩa theo ngữ cảnh của `&`; sửa thứ tự bảng §30 (`^` 30 trên unary `!`/`-`/`&`/`&mut` 28) và mã hoá `||` bền trên mọi trình xem Markdown; đồng bộ `#### 4.1.1 Mô hình bộ nhớ chuỗi` (dùng nội suy `"$s World"` thay `s :~ " World"`) và `bnot(x)`/`__not(x)` ở §10.4. Triển khai trình biên dịch & migration corpus chuyển sang `VIRC-ISS-0146`. |
