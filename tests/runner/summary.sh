echo "=========================================================================="
echo "                    BẢNG TỔNG KẾT KẾT QUẢ TEST THEO NHÓM                 "
echo "=========================================================================="
printf "%-4s | %-52s | %-5s | %-5s | %-5s\n" "Mục" "Tên Nhóm Phân Loại Spec v2.0" "PASS" "FAIL" "TỔNG"
echo "-----+------------------------------------------------------+-------+-------+------"
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "1" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 1 "Tổng quan (§1.0 Separator, §1.1 Mở khối, §1.2 Pip..." ${GP_PASS[1]} ${GP_FAIL[1]} $((GP_PASS[1] + GP_FAIL[1]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "2" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 2 "Chú thích (Comments)" ${GP_PASS[2]} ${GP_FAIL[2]} $((GP_PASS[2] + GP_FAIL[2]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "3" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 3 "Hệ thống Module (include, import, export)" ${GP_PASS[3]} ${GP_FAIL[3]} $((GP_PASS[3] + GP_FAIL[3]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "4" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 4 "Kiểu dữ liệu (Primitives, Casts, Nil-safety)" ${GP_PASS[4]} ${GP_FAIL[4]} $((GP_PASS[4] + GP_FAIL[4]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "5" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 5 "Biến & Hằng số (var, let, const, Scoping)" ${GP_PASS[5]} ${GP_FAIL[5]} $((GP_PASS[5] + GP_FAIL[5]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "6" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 6 "Hàm (Functions, out, Recursion, TCO)" ${GP_PASS[6]} ${GP_FAIL[6]} $((GP_PASS[6] + GP_FAIL[6]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "7" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 7 "Entity & Packed Entity (Structs, Fields, Methods)" ${GP_PASS[7]} ${GP_FAIL[7]} $((GP_PASS[7] + GP_FAIL[7]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "8" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 8 "Enum (Tagged unions, Variants)" ${GP_PASS[8]} ${GP_FAIL[8]} $((GP_PASS[8] + GP_FAIL[8]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "9" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 9 "Luồng điều khiển (if, eif, else, when, for, skip,..." ${GP_PASS[9]} ${GP_FAIL[9]} $((GP_PASS[9] + GP_FAIL[9]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "10" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 10 "Toán tử (Arithmetic, Bitwise, Logic, mod)" ${GP_PASS[10]} ${GP_FAIL[10]} $((GP_PASS[10] + GP_FAIL[10]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "11" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 11 "UFCS (Uniform Function Call Syntax)" ${GP_PASS[11]} ${GP_FAIL[11]} $((GP_PASS[11] + GP_FAIL[11]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "12" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 12 "Nội suy chuỗi & Thao tác chuỗi" ${GP_PASS[12]} ${GP_FAIL[12]} $((GP_PASS[12] + GP_FAIL[12]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "13" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 13 "Xử lý lỗi (throw, try, ensure, revert)" ${GP_PASS[13]} ${GP_FAIL[13]} $((GP_PASS[13] + GP_FAIL[13]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "14" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 14 "Tham số (in, ref, out)" ${GP_PASS[14]} ${GP_FAIL[14]} $((GP_PASS[14] + GP_FAIL[14]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "15" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 15 "FFI & Tương tác Hệ điều hành (@bind, syscall, OS)" ${GP_PASS[15]} ${GP_FAIL[15]} $((GP_PASS[15] + GP_FAIL[15]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "16" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 16 "Register & Mold (Bit structures, pack)" ${GP_PASS[16]} ${GP_FAIL[16]} $((GP_PASS[16] + GP_FAIL[16]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "17" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 17 "Thực thi lúc biên dịch (precomp, const fold)" ${GP_PASS[17]} ${GP_FAIL[17]} $((GP_PASS[17] + GP_FAIL[17]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "18" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 18 "Điểm nhập (@entry, main, CLI args)" ${GP_PASS[18]} ${GP_FAIL[18]} $((GP_PASS[18] + GP_FAIL[18]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "19" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 19 "Mảng (Arrays, Indexing, Slices)" ${GP_PASS[19]} ${GP_FAIL[19]} $((GP_PASS[19] + GP_FAIL[19]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "20" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 20 "Dict & Map (Key-value collections)" ${GP_PASS[20]} ${GP_FAIL[20]} $((GP_PASS[20] + GP_FAIL[20]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "21" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 21 "Biểu thức Case & Pattern Matching" ${GP_PASS[21]} ${GP_FAIL[21]} $((GP_PASS[21] + GP_FAIL[21]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "22" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 22 "Async & Task (Concurrency)" ${GP_PASS[22]} ${GP_FAIL[22]} $((GP_PASS[22] + GP_FAIL[22]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "23" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 23 "Port & Worker Channels (send, recv)" ${GP_PASS[23]} ${GP_FAIL[23]} $((GP_PASS[23] + GP_FAIL[23]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "24" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 24 "GPU, SIMD & Atomic Primitives" ${GP_PASS[24]} ${GP_FAIL[24]} $((GP_PASS[24] + GP_FAIL[24]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "25" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 25 "UI & Reactive Primitives" ${GP_PASS[25]} ${GP_FAIL[25]} $((GP_PASS[25] + GP_FAIL[25]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "26" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 26 "AI & Học máy (Tensor, MatMul **, FMA, Infer, Trai..." ${GP_PASS[26]} ${GP_FAIL[26]} $((GP_PASS[26] + GP_FAIL[26]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "27" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 27 "Intrinsics hệ thống (Memory read/write, low-level)" ${GP_PASS[27]} ${GP_FAIL[27]} $((GP_PASS[27] + GP_FAIL[27]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "28" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 28 "Hỗ trợ đa ngôn ngữ (UTF-8, String encoding)" ${GP_PASS[28]} ${GP_FAIL[28]} $((GP_PASS[28] + GP_FAIL[28]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "29" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 29 "Từ khoá tham chiếu & Diagnostic Tests" ${GP_PASS[29]} ${GP_FAIL[29]} $((GP_PASS[29] + GP_FAIL[29]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "30" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 30 "Bảng ưu tiên toán tử (Operator Precedence)" ${GP_PASS[30]} ${GP_FAIL[30]} $((GP_PASS[30] + GP_FAIL[30]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "31" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 31 "Thay đổi so với v1.2 (Strict v2.0 Conformance)" ${GP_PASS[31]} ${GP_FAIL[31]} $((GP_PASS[31] + GP_FAIL[31]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "32" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 32 "Audio, Resona, Muxera & Flexion (Stdlib DSP & Media)" ${GP_PASS[32]} ${GP_FAIL[32]} $((GP_PASS[32] + GP_FAIL[32]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "33" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 33 "Pictura, Glyphora, Cinera & Muxera MP4 (Multimedia)" ${GP_PASS[33]} ${GP_FAIL[33]} $((GP_PASS[33] + GP_FAIL[33]))
fi
if [ "$MODE" != "single" ] || [ "$TARGET_GROUP" = "34" ]; then
    printf "§%-3d | %-52s | %-5d | %-5d | %-5d\n" 34 "vir.ui Custom-Drawn Desktop UI" ${GP_PASS[34]} ${GP_FAIL[34]} $((GP_PASS[34] + GP_FAIL[34]))
fi
echo "-----+------------------------------------------------------+-------+-------+------"
printf "TỔNG | %-52s | %-5d | %-5d | %-5d\n" "Tất cả các nhóm kiểm thử" "$TOTAL_PASS" "$TOTAL_FAIL" "$((TOTAL_PASS + TOTAL_FAIL))"
echo "=========================================================================="

if [ "$TOTAL_FAIL" -gt 0 ]; then
    echo "KẾT QUẢ: THẤT BẠI ($TOTAL_FAIL lỗi phát hiện)"
    exit 1
else
    echo "KẾT QUẢ: THÀNH CÔNG (100% PASS)"
    exit 0
fi
