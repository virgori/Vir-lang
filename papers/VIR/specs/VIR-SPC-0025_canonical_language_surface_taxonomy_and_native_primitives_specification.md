---
id: "VIR-SPC-0025"
type: "SPEC"
domain: "VIR"
title: "Canonical Language Surface Taxonomy and Native Primitives Specification"
status: "ACTIVE"
version: "1.1.0"
language: "en"
spec_class: "SPECIFICATION"
aliases: []
created: "2026-11-03"
updated: "2026-11-04"
owners:
  - "language"
components:
  - "syntax"
  - "type-system"
  - "native-primitives"
  - "stdlib-boundary"
  - "language-governance"
related:
  issues:
    - "VIR-ISS-0011"
    - "VIR-ISS-0012"
    - "VIR-ISS-0013"
  plans:
    - "VIR-PLN-0007"
  reports:
    - "VIR-RPT-0007"
supersedes: null
superseded_by: null
tags:
  - "keywords"
  - "native-first-class"
  - "language-surface"
  - "simplification"
  - "tensor"
  - "ai"
---

# VIR-SPC-0025 — Canonical Language Surface Taxonomy and Native Primitives Specification

## 1. Purpose & Scope

This specification establishes the canonical taxonomy of source language forms in Vir, provides normative classification criteria for distinguishing compiler-native primitives from library abstractions, and catalogs every active token spelling in the compiler frontend.

The key design principle affirmed by this specification is that high-performance computational primitives—specifically `tensor`, `**`, `><`, `infer`, `train`, and `quantize`—are first-class native language constructs recognized directly by the compiler backend. They MUST NOT be demoted to standard library wrappers or boxed runtime objects to artificially reduce keyword counts. Language surface simplification MUST focus on eliminating redundant compatibility aliases and segregating framework-level policy forms.

The keywords MUST, MUST NOT, REQUIRED, SHALL, SHALL NOT, SHOULD, SHOULD NOT, RECOMMENDED, and MAY in this document are to be interpreted as described in RFC 2119.

## 2. Normative Taxonomy of Source Forms

Every source token recognized by the Vir lexer and parser belongs to exactly one of the following six categories:

### 2.1 Core Structural Keyword

A Core Structural Keyword is an invariant grammatical primitive forming the fundamental syntactic skeleton of Vir programs. It defines lexical scoping, declarations, type boundaries, control flow, error recovery, and compilation units.

- **Characteristics**: Universally reserved across all lexical scopes; recognized directly by recursive descent parser grammar productions; non-contextual.
- **Examples**: `func`, `var`, `let`, `const`, `entity`, `enum`, `method`, `if`, `else`, `eif`, `loop`, `when`, `for`, `break`, `skip`, `out`, `case`, `end`, `do`, `in`, `try`, `ensure`, `revert`, `throw`, `import`, `from`, `module`, `export`, `as`, `include`, `type`, `mut`, `ref`, `packed`, `extern`, `interface`.

### 2.2 Native Domain Primitive

A Native Domain Primitive is a first-class language construct that represents specialized computational, memory, or concurrency semantics with direct compiler representation (AST/HIR/MIR/LIR/backend machine code).

- **Characteristics**: Possesses dedicated type-checking rules, memory layout contracts, hardware instruction emission, or zero-cost static optimization. It CANNOT be implemented as a plain user-space library entity without unacceptable overhead, indirection, or loss of hardware capability mapping.
- **AI / Tensor Primitives**: `tensor`, `**` (matrix multiply), `><` (fused multiply-accumulate), `infer` (forward-only compilation block), `train` (AOT reverse-mode autodiff block), `quantize` (compile-time precision compression).
- **Systems & Memory Primitives**: `lock`, `atomic`, `isolate`, `arena`, `quiet`, `ptr`, `sizeof`.
- **Async & Concurrency Primitives**: `async`, `await`, `task`, `wait`, `cancel`, `timeout`, `flux`.

### 2.3 Contextual Form

A Contextual Form is a word or token whose syntactic meaning is determined by its grammatical position rather than being globally reserved across all identifier positions.

- **Characteristics**: Only parsed as a specific construct within dedicated parent productions; may be used as an ordinary identifier in variable, parameter, or field positions outside those productions.
- **Examples**: `has` (entity field declarations), `get` (module symbol imports), `share` (concurrency isolation), `pass` (await pass directive), `precomp` (compile-time evaluation directive), `emit` (event emission), `erx` (structured exception dispatch), postfix swizzle `~`.

### 2.4 Library Policy Form

A Library Policy Form is a language construct that expresses high-level orchestration, coordination, or domain-specific framework behavior that does not require direct compiler instruction generation.

- **Characteristics**: Candidates for evolution into standard-library APIs (`stdlib/vir/...`) or official framework packages once canonical generic interfaces or macros exist, provided that zero-cost execution and JavaScript/Web capability parity are preserved.
- **Examples**: `port`, `send`, `recv`, `select` (CSP channel policy); `mold`, `morph`, `deck`, `reactive` (UI reactive framework policy); `bundle`, `expose`, `embed` (resource packaging policy).

### 2.5 Compatibility Alias

A Compatibility Alias is an alternate token spelling admitted by the lexer solely to preserve backward compatibility with legacy source files or developers transitioning from C/Rust/Python syntax.

- **Characteristics**: Maps directly to a canonical token during lexical analysis without creating any independent AST node or semantic branch. Aliases do not increase expressive power.
- **Canonical Mapping**:
  - `continue` → `skip` (TokType.Skip)
  - `then` → `do` (TokType.Then / Do)
  - `struct` → `entity` (TokType.Entity)
  - `record` → `entity` (TokType.Entity)
  - `comptime` → `precomp` (TokType.PrecompKw)
  - `bit_shl` → `shl` (TokType.BitShl)
  - `bit_shr` → `shr` (TokType.BitShr)
  - `bit_and` → `and` (TokType.And)
  - `bit_or` → `or` (TokType.Or)
  - `bit_xor` → `xor` (TokType.BitXor)

### 2.6 Retired Spelling & Reserved Token

A Retired Spelling is a previously supported form that has completed its deprecation lifecycle and is rejected at compile time with a deterministic diagnostic pointing to the canonical alternative. A Reserved Token is a symbol reserved for future language evolution.

- **Examples**: `del` (reserved token, rejected with descriptive diagnostic), `implement` (reserved token mapped to identifier / interface implementation).

---

## 3. First-Class Native Tensor & AI Invariants

Vir explicitly rejects the pattern of demoting machine-learning and high-performance computing constructs to opaque foreign-function interfaces (FFI) or heavy object-oriented library wrappers. The following invariants are normatively binding on the compiler and standard library:

### 3.1 First-Class `tensor[T; S...]` Type

1. `tensor` is a native parameterised type whose rank and dimensions are known to the type system and memory layout planner.
2. The memory backing a `tensor` MUST be 64-byte aligned (cache-line aligned) with row-major layout, supporting unaligned/aligned SIMD vector loads without indirection.
3. Shape checks for operations MUST occur at compile time during semantic analysis. Rank or dimension mismatches MUST produce compile-time errors, never runtime crashes.
4. `tensor` uses move semantics for ownership transfer; individual scalar elements are `Copy`. It does not require garbage collection or reference counting.

### 3.2 Native Tensor Operators: `**` and `><`

1. `**` is the canonical matrix multiplication operator (`[M, K] ** [K, N] → [M, N]`). It has first-class compiler representation in AST, HIR, MIR, and LIR (`MatMul` / `VMatMul`), lowering directly to vector or matrix computational operations without intermediate heap allocations or boxing; on targets supporting hardware matrix or vector dot-product acceleration (e.g. SIMD dot-product/matrix instructions), backends target native SIMD intrinsics or optimized vectorized routines.
2. `><` is the native fused multiply-accumulate (FMA) operator (`a >< b + c`). It has first-class compiler representation (`Fma` / `VFma`), lowering directly to hardware fused multiply-accumulate instructions computing with a single rounding step on supported architectures (e.g. ARM64 `fmla`/`fmadd`, x86-64 FMA3 `VFMADD213PD`/`VFMADD231PD`, RISC-V `fmadd.d`). Targets lacking hardware single-rounding FMA instructions MUST reject lowering or implement certified single-rounding emulation pursuant to `VIRC-ISS-0036`; decomposed multiply-add sequences that perform two roundings do not satisfy the FMA contract.
3. Both `**` and `><` operate at operator precedence level 22 (strictly higher than multiplicative operators `*` and `/` at level 20).

### 3.3 Execution Modes: `infer`, `train`, and `quantize`

1. `infer` blocks activate forward-only optimization: compiler passes MUST omit gradient tape allocations, reverse graph construction, and backward execution paths.
2. `train` blocks activate native ahead-of-time (AOT) reverse-mode automatic differentiation:
   - Differentiable operations within `train` blocks are decomposed into paired forward and reverse CFGs.
   - `.backward()` executes pre-compiled reverse instructions without dynamic tape interpretation or runtime graph tracing.
3. `quantize(model, bits: N)` performs compile-time numerical precision reduction (`bits: 4`, `8`, `16`, `32`), packing weights into hardware-accelerated integer or half-precision representations.

---

## 4. Lexer Inventory & Classification Table

The following table provides the exhaustive normative classification of all 107 active keyword token spellings registered in `compiler/src/frontend/lexer/tokens.vri` (reconciling the previous 108 count which included the `func kw_entry` definition line alongside the 107 keyword registrations; with `extern` incorporated, both §4.1 and §4.2 contain 107 entries):

| Spelling | TokType Enum | Category | Canonical Target / Semantic Role |
|---|---|---|---|
| `func` | `Func` (10) | Core Structural | Function definition |
| `var` | `Var` (11) | Core Structural | Mutable variable declaration |
| `let` | `Let` (165) | Core Structural | Immutable variable binding |
| `const` | `Const` (12) | Core Structural | Compile-time constant declaration |
| `entity` | `Entity` (13) | Core Structural | Value/reference composite aggregate definition |
| `enum` | `Enum` (14) | Core Structural | Enumeration definition |
| `method` | `Method` (15) | Core Structural | Entity-bound method definition |
| `class` | `Class` (16) | Core Structural | Reference object class definition |
| `has` | `Has` (17) | Contextual | Entity field / capability declaration |
| `share` | `Share` (18) | Contextual | Concurrency memory sharing declaration |
| `async` | `Async` (19) | Native Domain | Asynchronous routine modifier |
| `task` | `Task` (20) | Native Domain | Concurrency task handle primitive |
| `wait` | `Wait` (21) | Native Domain | Task synchronization primitive |
| `type` | `TypeKw` (22) | Core Structural | Type alias and signature declaration |
| `ptr` | `PtrKw` (227) | Native Domain | Low-level raw pointer type |
| `mut` | `MutKw` (228) | Core Structural | Mutable pointer/borrow qualifier |
| `await` | `AwaitKw` (219) | Native Domain | Suspension point primitive |
| `cancel` | `CancelKw` (220) | Native Domain | Async task cancellation primitive |
| `quiet` | `QuietKw` (221) | Native Domain | Exception-suppressed execution primitive |
| `arena` | `ArenaKw` (222) | Native Domain | Region-based memory allocation block |
| `pass` | `PassKw` (223) | Contextual | Non-blocking await continuation |
| `timeout` | `TimeoutKw` (224) | Native Domain | Timed async execution primitive |
| `dict` | `DictKw` (225) | Native Domain | Native hash-table associative container |
| `arr_compact` | `ArrCompactKw` (226) | Native Domain | Compact vector memory representation |
| `if` | `If` (30) | Core Structural | Conditional branch |
| `else` | `Else` (31) | Core Structural | Alternate conditional branch |
| `eif` | `Eif` (32) | Core Structural | Chained conditional branch |
| `loop` | `Loop` (33) | Core Structural | Unconditional / condition-checked loop |
| `when` | `When` (35) | Core Structural | Guarded loop condition |
| `for` | `For` (36) | Core Structural | Iterator / range loop |
| `break` | `Break` (37) | Core Structural | Loop termination |
| `skip` | `Skip` (38) | Core Structural | Loop cycle skip (canonical) |
| `continue` | `Skip` (38) | Compatibility Alias | Maps to `skip` |
| `out` | `Out` (39) | Core Structural | Function return / yield |
| `case` | `Case` (40) | Core Structural | Pattern matching branch |
| `end` | `End` (41) | Core Structural | Block delimiter |
| `do` | `Do` (164) | Core Structural | Block opener (canonical) |
| `then` | `Then` (229) | Compatibility Alias | Maps to `do` |
| `in` | `In` (42) | Core Structural | Function input parameter block / for-in |
| `print` | `Print` (120) | Core Structural | Compiler-intrinsic stdout print |
| `input` | `Input` (121) | Core Structural | Compiler-intrinsic stdin read |
| `check_cpu` | `CheckCpu` (122) | Native Domain | Hardware CPU feature introspection |
| `patch` | `Patch` (123) | Core Structural | Binary/compiler patching directive |
| `true` | `True` (140) | Core Structural | Boolean literal true |
| `false` | `False` (141) | Core Structural | Boolean literal false |
| `none` | `NoneLit` (142) | Core Structural | Nullary unit literal none |
| `ensure` | `EnsureKw` (154) | Core Structural | Deferred cleanup block (always executes) |
| `revert` | `RevertKw` (158) | Core Structural | Saga / transaction error compensation |
| `throw` | `ThrowKw` (162) | Core Structural | Exception propagation |
| `extern` | `ExternKw` (163) | Core Structural | External function foreign-function interface declaration |
| `register` | `RegisterKw` (157) | Native Domain | Hardware register binding |
| `lock` | `Lock` (182) | Native Domain | Mutual exclusion synchronization |
| `packed` | `PackedKw` (155) | Native Domain | Struct packing byte-alignment attribute |
| `ref` | `RefKw` (156) | Core Structural | Reference borrowing parameter qualifier |
| `this` | `ThisKw` (159) | Core Structural | Current entity instance receiver |
| `sizeof` | `SizeofKw` (232) | Native Domain | Compile-time type memory footprint |
| `and` | `And` (70) | Core Structural | Logical conjunction |
| `or` | `Or` (71) | Core Structural | Logical disjunction |
| `not` | `Not` (72) | Core Structural | Logical negation |
| `xor` | `BitXor` (75) | Native Domain | Bitwise exclusive-or (canonical) |
| `shl` | `BitShl` (76) | Native Domain | Bitwise shift-left (canonical) |
| `shr` | `BitShr` (77) | Native Domain | Bitwise shift-right (canonical) |
| `bit_shl` | `BitShl` (76) | Compatibility Alias | Maps to `shl` |
| `bit_shr` | `BitShr` (77) | Compatibility Alias | Maps to `shr` |
| `bit_and` | `And` (70) | Compatibility Alias | Maps to `and` |
| `bit_or` | `Or` (71) | Compatibility Alias | Maps to `or` |
| `bit_xor` | `BitXor` (75) | Compatibility Alias | Maps to `xor` |
| `mod` | `Mod` (56) | Core Structural | Integer remainder operator |
| `import` | `Import` (130) | Core Structural | Module symbol import |
| `from` | `From` (131) | Core Structural | Module origin locator |
| `module` | `Module` (132) | Core Structural | Compilation unit namespace declaration |
| `export` | `Export` (133) | Core Structural | Public symbol export |
| `as` | `As` (134) | Core Structural | Type cast and import alias |
| `include` | `Include` (135) | Core Structural | Textual/ast module composition |
| `get` | `Get` (136) | Contextual | Module symbol retrieval |
| `try` | `Try` (150) | Core Structural | Exception handling try block |
| `map` | `MapKw` (152) | Native Domain | Associative map container |
| `struct` | `Entity` (13) | Compatibility Alias | Maps to `entity` |
| `record` | `Entity` (13) | Compatibility Alias | Maps to `entity` |
| `interface` | `InterfaceKw` (231) | Core Structural | Abstract interface declaration |
| `atomic` | `AtomicKw` (193) | Native Domain | Atomic memory ordering qualifier |
| `isolate` | `IsolateKw` (194) | Native Domain | Memory isolation boundary |
| `resume` | `ResumeKw` (195) | Core Structural | Coroutine / saga resumption |
| `retry` | `RetryKw` (196) | Core Structural | Saga transaction retry |
| `emit` | `EmitKw` (197) | Contextual | Event emission |
| `erx` | `ErxKw` (198) | Contextual | Structured error dispatch |
| `precomp` | `PrecompKw` (199) | Contextual | Compile-time evaluation directive (canonical) |
| `comptime` | `PrecompKw` (199) | Compatibility Alias | Maps to `precomp` |
| `port` | `PortKw` (200) | Library Policy | CSP message passing channel |
| `send` | `SendKw` (201) | Library Policy | Channel send operation |
| `recv` | `RecvKw` (202) | Library Policy | Channel receive operation |
| `select` | `SelectKw` (203) | Library Policy | Multi-channel multiplexing |
| `lazy` | `LazyKw` (205) | Contextual | Deferred expression evaluation |
| `tensor` | `TensorKw` (206) | Native Domain | Native N-dimensional aligned tensor |
| `infer` | `InferKw` (207) | Native Domain | Forward-only inference block |
| `train` | `TrainKw` (208) | Native Domain | Native AOT autodiff training block |
| `quantize` | `QuantizeKw` (209) | Native Domain | Numerical precision compression |
| `flux` | `FluxKw` (210) | Native Domain | Streaming reactive pipeline primitive |
| `deck` | `DeckKw` (211) | Library Policy | UI container layout form |
| `mold` | `MoldKw` (212) | Library Policy | UI template schema form |
| `reactive` | `ReactiveKw` (213) | Library Policy | UI reactive signal binding |
| `morph` | `MorphKw` (214) | Library Policy | UI state transformation form |
| `bundle` | `BundleKw` (215) | Library Policy | Asset bundle packaging form |
| `embed` | `EmbedKw` (230) | Library Policy | Binary resource embedding |
| `expose` | `ExposeKw` (216) | Library Policy | Interface export binding |
| `implement` | `Ident` (5) | Retired Spelling | Reserved, not a statement keyword |
| `del` | `Del` (166) | Retired Spelling | Reserved deletion keyword |

---

### 4.2 English-to-Vietnamese Keyword Parity Mapping Table

To guarantee canonical surface parity between the English specification and the Vietnamese language specification (`VIR-SPC-0018`), the following mapping establishes normative Vietnamese terminology across all six source categories:

| English Keyword / Symbol | Thuật Ngữ / Khái Niệm Tiếng Việt | Category | Vai Trò Ngữ Nghĩa / Chuẩn Normative |
|---|---|---|---|
| `func` | hàm | Core Structural | Khai báo hàm thực thi |
| `var` | biến khả biến | Core Structural | Biến có thể gán lại giá trị |
| `let` | ràng buộc bất biến | Core Structural | Biến bất biến (read-only) |
| `const` | hằng số | Core Structural | Hằng số tại thời điểm biên dịch |
| `entity` | thực thể | Core Structural | Kiểu dữ liệu phức hợp giá trị/tham chiếu |
| `enum` | kiểu liệt kê | Core Structural | Kiểu liệt kê các trường hợp rời rạc |
| `method` | phương thức | Core Structural | Hàm gắn liền với thực thể/đối tượng |
| `class` | lớp đối tượng | Core Structural | Lớp tham chiếu quản lý vòng đời |
| `if` | nếu | Core Structural | Rẽ nhánh điều kiện |
| `else` | ngược lại | Core Structural | Rẽ nhánh điều kiện ngược |
| `eif` | hoặc nếu | Core Structural | Rẽ nhánh kết hợp else-if |
| `loop` | lặp | Core Structural | Vòng lặp cơ sở (vô hạn hoặc có điều kiện) |
| `when` | khi | Core Structural | Điều kiện bảo vệ vòng lặp |
| `for` | duyệt | Core Structural | Vòng lặp duyệt qua dải hoặc tập hợp |
| `break` | ngắt | Core Structural | Thoát khỏi vòng lặp ngay lập tức |
| `skip` | bỏ qua | Core Structural | Chuyển qua bước lặp kế tiếp (canonical) |
| `out` | trả về | Core Structural | Trả giá trị ra khỏi hàm |
| `case` | trường hợp | Core Structural | Nhánh so khớp mẫu |
| `end` | kết thúc | Core Structural | Ký hiệu đóng khối lệnh |
| `do` | thực hiện | Core Structural | Ký hiệu mở khối thực thi (canonical) |
| `in` | vào / trong | Core Structural | Khối tham số hàm vào / duyệt for-in |
| `print` | in chuẩn | Core Structural | Hàm nội tại xuất dữ liệu ra stdout |
| `input` | nhập chuẩn | Core Structural | Hàm nội tại đọc chuỗi từ stdin |
| `patch` | vá nhị phân | Core Structural | Chỉ thị vá trực tiếp mã máy |
| `true` | đúng | Core Structural | Chân trị boolean đúng |
| `false` | sai | Core Structural | Chân trị boolean sai |
| `none` | rỗng (unit) | Core Structural | Đơn vị rỗng unit / null |
| `ensure` | đảm bảo | Core Structural | Khối dọn dẹp tài nguyên luôn chạy |
| `revert` | bồi hoàn | Core Structural | Hoàn tác lỗi transaction / saga |
| `throw` | ném lỗi | Core Structural | Phát sinh ngoại lệ / lỗi thực thi |
| `ref` | tham chiếu | Core Structural | Định phẩm mượn tham chiếu |
| `this` | bản thân | Core Structural | Con trỏ/tham chiếu đối tượng hiện hành |
| `type` | định nghĩa kiểu | Core Structural | Bí danh hoặc định nghĩa kiểu dữ liệu |
| `mut` | khả biến | Core Structural | Định phẩm mượn khả biến `&mut` |
| `extern` | ngoại vi | Core Structural | Khai báo hàm liên kết từ bên ngoài (FFI) |
| `interface` | giao diện | Core Structural | Khai báo tập phương thức giao diện trừu tượng |
| `try` | thử nghiệm | Core Structural | Khối thử nghiệm bắt ngoại lệ |
| `resume` | tiếp tục | Core Structural | Tiếp tục saga hoặc coroutine bị dừng |
| `retry` | thử lại | Core Structural | Thử lại giao dịch saga thất bại |
| `and` | và | Core Structural | Toán tử logic AND |
| `or` | hoặc | Core Structural | Toán tử logic OR |
| `not` | phủ định | Core Structural | Toán tử logic NOT |
| `mod` | chia dư | Core Structural | Toán tử chia lấy số dư |
| `import` | nhập khẩu | Core Structural | Nhập biểu tượng từ module khác |
| `from` | từ | Core Structural | Xác định đường dẫn/module nguồn |
| `module` | đơn vị module | Core Structural | Khai báo không gian tên module |
| `export` | xuất khẩu | Core Structural | Công khai biểu tượng ra ngoài module |
| `as` | như là | Core Structural | Ép kiểu an toàn hoặc đổi tên import |
| `include` | ghép mã | Core Structural | Ghép mã nguồn mức AST/văn bản |
| `tensor` | mảng đa chiều ten-sơ | Native Domain | Kiểu tensor native căn chỉnh 64-byte |
| `**` | nhân ma trận | Native Domain | Toán tử nhân ma trận native hạ thẳng SIMD/IR |
| `><` | nhân tích lũy hợp nhất | Native Domain | Toán tử FMA native hạ thẳng phần cứng |
| `infer` | suy luận | Native Domain | Khối thực thi xuôi tối ưu không đạo hàm |
| `train` | huấn luyện | Native Domain | Khối tự động vi phân AOT ngược chiều |
| `quantize` | lượng tử hóa | Native Domain | Nén độ chính xác trọng số mô hình |
| `flux` | dòng phản ứng | Native Domain | Nguyên thủy pipeline luồng dữ liệu stream |
| `async` | bất đồng bộ | Native Domain | Định phẩm hàm/khối bất đồng bộ |
| `task` | tác vụ | Native Domain | Tay cầm tác vụ đồng thời |
| `wait` | chờ đồng bộ | Native Domain | Điểm đồng bộ hóa tác vụ |
| `await` | đợi | Native Domain | Điểm ngắt nhường quyền thực thi coroutine |
| `cancel` | hủy bỏ | Native Domain | Hủy bỏ tác vụ bất đồng bộ |
| `timeout` | giới hạn thời gian | Native Domain | Giới hạn thời gian tác vụ |
| `quiet` | triệt tiêu lỗi | Native Domain | Thực thi triệt tiêu ngoại lệ |
| `arena` | vùng bộ nhớ | Native Domain | Khối quản lý vùng bộ nhớ sub-arena |
| `lock` | khóa | Native Domain | Khóa đồng bộ loại trừ lẫn nhau |
| `atomic` | nguyên tử | Native Domain | Định phẩm sắp xếp thao tác bộ nhớ atomic |
| `isolate` | cô lập | Native Domain | Phân định ranh giới bộ nhớ cô lập |
| `ptr` | con trỏ thô | Native Domain | Kiểu con trỏ bộ nhớ trực tiếp không an toàn |
| `packed` | đóng gói byte | Native Domain | Thuộc tính căn chỉnh struct chặt chẽ |
| `register` | thanh ghi | Native Domain | Ràng buộc trực tiếp thanh ghi phần cứng |
| `sizeof` | kích thước bộ nhớ | Native Domain | Toán tử lấy kích thước kiểu lúc biên dịch |
| `xor` | bitwise xor | Native Domain | Toán tử bit XOR canonical |
| `shl` | dịch trái | Native Domain | Toán tử dịch bit sang trái canonical |
| `shr` | dịch phải | Native Domain | Toán tử dịch bit sang phải canonical |
| `dict` | từ điển | Native Domain | Bảng băm liên kết native |
| `arr_compact` | mảng nén | Native Domain | Kiểu vector nén bộ nhớ |
| `check_cpu` | kiểm tra CPU | Native Domain | Nội soi tập lệnh tính năng CPU |
| `map` | cấu trúc ánh xạ | Native Domain | Kiểu dữ liệu ánh xạ key-value |
| `has` | có trường | Contextual | Khai báo trường/khả năng của entity |
| `get` | lấy ký hiệu | Contextual | Truy xuất symbol trong module |
| `share` | chia sẻ | Contextual | Khai báo chia sẻ tài nguyên đồng thời |
| `pass` | chuyển tiếp | Contextual | Chỉ thị chuyển tiếp sau await |
| `precomp` | tiền biên dịch | Contextual | Chỉ thị đánh giá biểu thức lúc biên dịch |
| `emit` | phát sự kiện | Contextual | Kích hoạt phát sự kiện hệ thống |
| `erx` | điều phối biệt lệ | Contextual | Điều phối lỗi có cấu trúc |
| `lazy` | lười / trì hoãn | Contextual | Trì hoãn đánh giá giá trị đến khi cần |
| `port` | cổng giao tiếp | Library Policy | Kênh truyền thông điệp CSP giữa workers |
| `send` | gửi qua kênh | Library Policy | Gửi thông điệp vào kênh CSP |
| `recv` | nhận từ kênh | Library Policy | Nhận thông điệp từ kênh CSP |
| `select` | chọn kênh | Library Policy | Ghép kênh đa chiều nhiều cổng CSP |
| `deck` | khung bố cục | Library Policy | Bố cục container giao diện đồ họa UI |
| `mold` | khuôn mẫu | Library Policy | Khuôn định dạng mẫu thành phần UI |
| `reactive` | phản ứng | Library Policy | Ràng buộc tín hiệu phản ứng reactive |
| `morph` | biến hình | Library Policy | Chuyển đổi trạng thái giao diện UI |
| `bundle` | gói tài nguyên | Library Policy | Đóng gói tài nguyên tĩnh |
| `embed` | nhúng nhị phân | Library Policy | Nhúng trực tiếp tài nguyên nhị phân |
| `expose` | xuất giao diện | Library Policy | Phơi bày giao diện thành phần UI |
| `continue` | tiếp tục bước lặp | Compatibility Alias | Bí danh kế thừa của `skip` |
| `then` | thì | Compatibility Alias | Bí danh kế thừa của `do` |
| `struct` | cấu trúc dữ liệu | Compatibility Alias | Bí danh kế thừa của `entity` |
| `record` | bản ghi dữ liệu | Compatibility Alias | Bí danh kế thừa của `entity` |
| `comptime` | thời gian biên dịch | Compatibility Alias | Bí danh kế thừa của `precomp` |
| `bit_shl` | dịch trái bit | Compatibility Alias | Bí danh kế thừa của `shl` |
| `bit_shr` | dịch phải bit | Compatibility Alias | Bí danh kế thừa của `shr` |
| `bit_and` | và bit | Compatibility Alias | Bí danh kế thừa của `and` |
| `bit_or` | hoặc bit | Compatibility Alias | Bí danh kế thừa của `or` |
| `bit_xor` | xor bit | Compatibility Alias | Bí danh kế thừa của `xor` |
| `del` | xóa | Retired Spelling | Từ khóa xóa kế thừa (đã nghỉ hưu) |
| `implement` | hiện thực | Retired Spelling | Từ khóa dự lưu cho định danh/giao diện |

---

## 5. Compatibility Aliases and Rationale

Compatibility aliases are permitted solely to facilitate gradual source migration:

1. **`continue` → `skip`**: `skip` is the canonical Vir keyword for bypassing the remainder of the current loop iteration. `continue` is retained as a zero-cost lexical alias.
2. **`then` → `do`**: `do` is the canonical block opener for control statements (`if condition do ... end`). `then` is accepted as an alias.
3. **`struct` / `record` → `entity`**: `entity` is the single canonical composite data structure declaration keyword in Vir. `struct` and `record` are legacy aliases.
4. **`bit_*` → standard operators**: `bit_shl`, `bit_shr`, `bit_and`, `bit_or`, `bit_xor` are legacy C-style aliases for canonical Vir operators `shl`, `shr`, `and`, `or`, `xor`.
5. **`comptime` → `precomp`**: `precomp` is the canonical directive for compile-time execution; `comptime` is retained for developer convenience.

Any future removal of compatibility aliases MUST follow the deprecation lifecycle specified in `VIR-SPC-0026`.

---

## 6. Language Governance Gate

To protect the architectural integrity of the Vir language surface:

1. **VIR Authority**: The Language Specification (`VIR`) is the sole authoritative owner of keyword syntax, operator semantics, and language boundaries.
2. **Pre-requisite Approval Gate**: No `VIRC` (compiler implementation) issue or PR proposing to remove, alias, or alter language keywords or operators SHALL be opened or executed until an approved `VIR` SPEC or resolved `VIR` ISSUE establishes the normative contract.
3. **Zero Demotion of Computational Primitives**: Primitives classified as Native Domain Primitives (including `tensor`, `**`, `><`, `infer`, `train`, `quantize`) SHALL NOT be reclassified as library policy or demoted to external wrappers without formal VPS supersession of this specification.

---

## 7. Compatibility

This specification is 100% backward-compatible with active Vir compiler codebases. It codifies the existing token table of `compiler/src/frontend/lexer/tokens.vri` into an auditable, normative standard, preventing uncoordinated removals or accidental regressions.

---

## 8. Revision History

| Date | Version | Change |
|---|---|---|
| 2026-11-03 | 1.0.0 | Canonical release defining language surface taxonomy, full 108-token inventory, native AI/tensor invariants, and governance gate. |
| 2026-11-04 | 1.1.0 | Reconciled keyword inventory to 107 registrations, affirmed hardware single-rounding FMA invariants, aligned release boundaries with compiler/VERSIONING.md. |
