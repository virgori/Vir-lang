# Arena and ownership patterns

## 1. Natural Lexical Scopes as Arena Boundaries (Ranh giới Arena)

In Vir 3.0, **ordinary lexical scopes already establish implicit arena and lifetime boundaries** (`VIR-SPC-0005 §2.3`). Lập trình viên **không cần** bọc code trong khối `arena:` thủ công để có được tính năng tự động dọn dẹp bộ nhớ.

Every function body (`func ... end.`), condition block (`if ... do ... end`), and loop construct (`when ... loop`, `loop`, `for`) acts as a natural arena boundary:

```vir
func processData(input: string) -> [int]:
    # Scope function bắt đầu: watermark được ghi nhận tự động
    var tempBuffer = [1, 2, 3, 4]
    var result = [0, 0]

    if input == "fast" do
        # Scope if bắt đầu: ranh giới sub-arena ngầm
        let scratch = [10, 20, 30]
        result[0] = scratch[0]
        # Hết scope if: scratch tự động thu hồi
    end

    # result thoát ra ngoài qua 'out': tự động graph promotion
    out result
end. # Hết scope func: tempBuffer tự động thu hồi 100%, không cần free thủ công
```

---

## 2. Arena Boundary Mechanics (Cơ chế hoạt động của ranh giới Arena)

An arena boundary enforces five deterministic invariants:

1. **Boundary Entry (Mark)**:
   - Khi luồng thực thi tiến vào một boundary (bắt đầu hàm, block, hoặc mỗi lượt lặp), runtime/compiler ghi nhận watermark hiện tại.
2. **Local Allocations (Cách ly bộ nhớ)**:
   - Toàn bộ các cấp phát bộ nhớ động bên trong boundary được cấp phát trên watermark hiện tại.
3. **Boundary Exit (Deterministic $O(1)$ Reset)**:
   - Khi thoát khỏi scope (thoát tự nhiên, `out`, `break`, `skip`, hoặc lỗi unwind), watermark được khôi phục về mốc ban đầu trong thời gian $O(1)$.
   - Toàn bộ các cấp phát cục bộ không thoát (*non-escaping*) bị hủy ngay lập tức mà không cần bất kỳ hàm `free()` nào và không gây ra GC pause.
4. **Loop Sub-Arena per-iteration reset (`VIR-SPC-0005 §3.5`)**:
   - Vòng lặp (`when ... loop`, `loop`, `for`) tự động lưu và reset watermark trên từng lượt lặp:
     ```vir
     var total = 0
     var i = 0
     when i < 1000 loop
         let frameBuffer = [i, i * 2, i * 3]
         total = total + frameBuffer[1]
         i = i + 1
         # Kết thúc mỗi vòng: frameBuffer tự động giải phóng ngay lập tức, RSS phẳng O(1)
     end
     ```
   - Nếu một giá trị được gán cho biến tích luỹ ở ngoài vòng lặp (*loop-carried accumulator*), compiler nhận diện escape và bảo toàn giá trị đó.
5. **Boundary Escape & Deep Graph Promotion**:
   - Khi một giá trị được trả về bằng `out` hoặc di chuyển (*move*) sang một biến thuộc scope cha, compiler tự động nâng (*promote*) toàn bộ đồ thị bộ nhớ của đối tượng đó sang arena của scope đích.
6. **Borrow Barrier (Rào chắn tham chiếu mượn)**:
   - Tham chiếu mượn (`&` hoặc `&mut`) tuyệt đối **không được sống lâu hơn ranh giới arena sinh ra nó** và không được vượt qua một lần reset watermark. Borrow Checker bắt lỗi này tại thời điểm biên dịch:
     ```vir
     # LỖI: Borrow thoát ra ngoài ranh giới
     func invalidBorrow:
         var outerRef: &[int]
         if true do
             let localArr = [1, 2, 3]
             outerRef = &localArr # [E5001] compile error: borrow outlives owner
         end
     end.
     ```

---

## 3. When Explicit `arena:` Blocks are Actually Used

Khối `arena:` tường minh là công cụ chuyên biệt, **chỉ dùng trong 2 trường hợp cụ thể**:

### Trường hợp 1: Giới hạn dung lượng cứng (`capacity: N`)
Khi cần bảo đảm một tác vụ không được phép tiêu tốn quá `N` byte RAM; nếu vượt quá sẽ trap an toàn với exit code 99 (`VIR-SPC-0005 §3.6`):

```vir
arena(capacity: 65536):
    # Nếu tác vụ này cấp phát quá 64 KB, chương trình trap ngay lập tức
    handleUntrustedPayload(data)
end
```

### Trường hợp 2: Bọc một vùng scratchpad cực hẹp trong một hàm rất dài
Khi một hàm đơn lẻ thực hiện nhiều giai đoạn nặng nề liên tiếp và bạn muốn dọn sạch bộ nhớ của giai đoạn trước ngay lập tức mà không muốn tách ra thành hàm con:

```vir
func heavyWorker:
    # Giai đoạn 1: Parse scratch
    arena:
        let hugeTemp = parseHugeXml(file)
        extractKeyFacts(hugeTemp)
    end # hugeTemp được giải phóng ngay lập tức tại đây

    # Giai đoạn 2: Tiếp tục xử lý tiếp với RAM đã sạch
    doNextStep()
end.
```

Trong tất cả các trường hợp lập trình thông thường khác: **hãy viết hàm và scope tự nhiên**, Vir sẽ tự động quản lý toàn bộ vòng đời và ranh giới arena.

---

## 4. External Resources & the `ensure` Block

Cần phân biệt rõ giữa **bộ nhớ RAM** và **tài nguyên hệ điều hành**:
- **Bộ nhớ RAM**: Tự động giải phóng qua ranh giới arena / lexical scope.
- **Tài nguyên ngoại vi (File descriptors, socket, database connections)**: Ranh giới arena chỉ dọn RAM, không tự động đóng file descriptor. Do đó, phải dùng khối `ensure` để giải phóng tài nguyên ngoại vi:

```vir
func processFile(path: string):
    let fd = openFile(path)
    # Xử lý file bình thường, biến tạm RAM tự giải phóng
    readAndProcess(fd)
ensure
    # Luôn được thực thi khi hàm thoát để đóng tài nguyên ngoại vi
    closeFile(fd)
end.
```
