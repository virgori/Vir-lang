// Target: Darwin ARM64 (Apple clang/Mach-O)
.section __TEXT,__text,regular,pure_instructions
.p2align 12
.space 0

.globl ___vir_global_init
.p2align 2
___vir_global_init:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_0_9999
    bl ___vir_stack_overflow
LBB_0_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_0_0:
    movz x10, #65535
    movk x10, #65535, lsl #16
    movk x10, #65535, lsl #32
    movk x10, #65535, lsl #48
    str x10, [x28, #32]
    movz x0, #48
    cmp x0, #0
    b.eq LBB_0_2
    b.lt LBB_0_1
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_0_1
    ldr x20, [x28]
    add x17, x20, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_0_1
    movz x11, #1
    stp x10, x11, [x20, #0]
    str x17, [x28]
    add x20, x20, #16
    b LBB_0_3
LBB_0_1:
    bl _rt_alloc
    mov x20, x0
    b LBB_0_3
LBB_0_2:
    ldr x20, [x28]
LBB_0_3:
    mov x0, x20
    mov x20, x0
    mov x0, x20
    movz x1, #0
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #8
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #16
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #24
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #32
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    str x20, [x28, #40]
    movz x10, #0
    str x10, [x28, #48]
    movz x10, #0
    str x10, [x28, #56]
    movz x10, #0
    str x10, [x28, #64]
    movz x10, #0
    str x10, [x28, #72]
    movz x10, #0
    str x10, [x28, #80]
    movz x10, #0
    str x10, [x28, #88]
    movz x10, #0
    movk x10, #1024, lsl #16
    str x10, [x28, #96]
    movz x10, #0
    str x10, [x28, #104]
    movz x10, #0
    str x10, [x28, #112]
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _to_i8
.p2align 2
_to_i8:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_2_9999
    bl ___vir_stack_overflow
LBB_2_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_2_0:
    mov x20, x0
    movz x10, #65408
    movk x10, #65535, lsl #16
    movk x10, #65535, lsl #32
    movk x10, #65535, lsl #48
    cmp x20, x10
    cset x22, lt
    movz x10, #127
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_2_3
    b LBB_2_4
LBB_2_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_2_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_2_3:
    adrp x23, vir_str_1_1@PAGE
    add x23, x23, vir_str_1_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_2_4
    b LBB_2_6
LBB_2_4:
    mov x21, x20
    b LBB_2_1
LBB_2_5:
LBB_2_6:
    mov x22, x23
    b LBB_2_2
LBB_2_7:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _to_i16
.p2align 2
_to_i16:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_3_9999
    bl ___vir_stack_overflow
LBB_3_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_3_0:
    mov x20, x0
    movz x10, #32768
    movk x10, #65535, lsl #16
    movk x10, #65535, lsl #32
    movk x10, #65535, lsl #48
    cmp x20, x10
    cset x22, lt
    movz x10, #32767
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_3_3
    b LBB_3_4
LBB_3_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_3_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_3_3:
    adrp x23, vir_str_2_1@PAGE
    add x23, x23, vir_str_2_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_3_4
    b LBB_3_6
LBB_3_4:
    mov x21, x20
    b LBB_3_1
LBB_3_5:
LBB_3_6:
    mov x22, x23
    b LBB_3_2
LBB_3_7:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _to_i32
.p2align 2
_to_i32:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_4_9999
    bl ___vir_stack_overflow
LBB_4_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_4_0:
    mov x20, x0
    movz x10, #0
    movk x10, #32768, lsl #16
    movk x10, #65535, lsl #32
    movk x10, #65535, lsl #48
    cmp x20, x10
    cset x22, lt
    movz x10, #65535
    movk x10, #32767, lsl #16
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_4_3
    b LBB_4_4
LBB_4_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_4_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_4_3:
    adrp x23, vir_str_3_1@PAGE
    add x23, x23, vir_str_3_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_4_4
    b LBB_4_6
LBB_4_4:
    mov x21, x20
    b LBB_4_1
LBB_4_5:
LBB_4_6:
    mov x22, x23
    b LBB_4_2
LBB_4_7:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _to_u8
.p2align 2
_to_u8:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_5_9999
    bl ___vir_stack_overflow
LBB_5_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_5_0:
    mov x20, x0
    movz x10, #0
    cmp x20, x10
    cset x22, lt
    movz x10, #255
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_5_3
    b LBB_5_4
LBB_5_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_5_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_5_3:
    adrp x23, vir_str_4_1@PAGE
    add x23, x23, vir_str_4_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_5_4
    b LBB_5_6
LBB_5_4:
    mov x21, x20
    b LBB_5_1
LBB_5_5:
LBB_5_6:
    mov x22, x23
    b LBB_5_2
LBB_5_7:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _to_u16
.p2align 2
_to_u16:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_6_9999
    bl ___vir_stack_overflow
LBB_6_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_6_0:
    mov x20, x0
    movz x10, #0
    cmp x20, x10
    cset x22, lt
    movz x10, #65535
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_6_3
    b LBB_6_4
LBB_6_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_6_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_6_3:
    adrp x23, vir_str_5_1@PAGE
    add x23, x23, vir_str_5_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_6_4
    b LBB_6_6
LBB_6_4:
    mov x21, x20
    b LBB_6_1
LBB_6_5:
LBB_6_6:
    mov x22, x23
    b LBB_6_2
LBB_6_7:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _to_u32
.p2align 2
_to_u32:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_7_9999
    bl ___vir_stack_overflow
LBB_7_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_7_0:
    mov x20, x0
    movz x10, #0
    cmp x20, x10
    cset x22, lt
    movz x10, #65535
    movk x10, #65535, lsl #16
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_7_3
    b LBB_7_4
LBB_7_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_7_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_7_3:
    adrp x23, vir_str_6_1@PAGE
    add x23, x23, vir_str_6_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_7_4
    b LBB_7_6
LBB_7_4:
    mov x21, x20
    b LBB_7_1
LBB_7_5:
LBB_7_6:
    mov x22, x23
    b LBB_7_2
LBB_7_7:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _to_u64
.p2align 2
_to_u64:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_8_9999
    bl ___vir_stack_overflow
LBB_8_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_8_0:
    mov x23, x0
    movz x10, #0
    cmp x23, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_8_3
    b LBB_8_4
LBB_8_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_8_2:
    mov x19, x21
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_8_3:
    adrp x22, vir_str_7_1@PAGE
    add x22, x22, vir_str_7_1@PAGEOFF
    movz x19, #0
    mov x0, x22
    bl _panic
    mov x22, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_8_4
    b LBB_8_6
LBB_8_4:
    mov x20, x23
    b LBB_8_1
LBB_8_5:
LBB_8_6:
    mov x21, x22
    b LBB_8_2
LBB_8_7:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _to_f32
.p2align 2
_to_f32:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_9_9999
    bl ___vir_stack_overflow
LBB_9_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_9_0:
    mov x20, x0
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_9_1:
LBB_9_2:
LBB_9_3:

.globl _to_f64
.p2align 2
_to_f64:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_10_9999
    bl ___vir_stack_overflow
LBB_10_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_10_0:
    mov x20, x0
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_10_1:
LBB_10_2:
LBB_10_3:

.globl _to_bool
.p2align 2
_to_bool:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_11_9999
    bl ___vir_stack_overflow
LBB_11_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_11_0:
    mov x20, x0
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_11_1:
LBB_11_2:
LBB_11_3:

.globl _parse_int
.p2align 2
_parse_int:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_12_9999
    bl ___vir_stack_overflow
LBB_12_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_12_0:
    mov x20, x0
    str x20, [fp, #-112]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_12_3
    b LBB_12_4
LBB_12_1:
    movz x19, #0
    mov x0, x27
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_12_2:
LBB_12_3:
    movz x27, #0
    b LBB_12_1
LBB_12_4:
    movz x26, #0
    b LBB_12_6
LBB_12_5:
LBB_12_6:
    ldr x0, [fp, #-112]
    mov x1, x26
    add x9, x0, x1
    ldrb w0, [x9]
    mov x20, x0
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.eq LBB_12_8
    b LBB_12_7
LBB_12_7:
    add x26, x26, #1
    b LBB_12_6
LBB_12_8:
    movz x10, #0
    cmp x26, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_12_9
    b LBB_12_10
LBB_12_9:
    movz x27, #0
    b LBB_12_1
LBB_12_10:
    ldr x0, [fp, #-112]
    movz x1, #0
    add x9, x0, x1
    ldrb w0, [x9]
    mov x20, x0
    mov x21, x20
    movz x10, #45
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_12_12
    b LBB_12_13
LBB_12_11:
LBB_12_12:
    movz x20, #1
    movz x25, #1
    b LBB_12_14
LBB_12_13:
    movz x10, #43
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_12_15
    movz x20, #0
    b LBB_12_16
LBB_12_14:
    cmp x20, x26
    cset x21, ge
    cmp x21, #0
    b.ne LBB_12_17
    b LBB_12_18
LBB_12_15:
    movz x20, #1
    b LBB_12_16
LBB_12_16:
    movz x25, #0
    b LBB_12_14
LBB_12_17:
    movz x27, #0
    b LBB_12_1
LBB_12_18:
    mov x24, x20
    movz x23, #0
    movz x9, #0
    str x9, [fp, #-88]
    b LBB_12_20
LBB_12_19:
LBB_12_20:
    cmp x24, x26
    cset x20, lt
    cmp x20, #0
    b.eq LBB_12_22
    b LBB_12_21
LBB_12_21:
    ldr x0, [fp, #-112]
    mov x1, x24
    add x9, x0, x1
    ldrb w0, [x9]
    mov x20, x0
    mov x22, x20
    movz x10, #48
    cmp x20, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_12_52
    b LBB_12_23
LBB_12_22:
    ldr x9, [fp, #-88]
    movz x10, #0
    cmp x9, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_12_45
    b LBB_12_46
LBB_12_23:
    movz x10, #57
    cmp x22, x10
    cset x20, gt
    str x20, [fp, #-120]
    b LBB_12_24
LBB_12_24:
    ldr x9, [fp, #-120]
    cmp x9, #0
    b.ne LBB_12_25
    b LBB_12_26
LBB_12_25:
    movz x27, #0
    b LBB_12_1
LBB_12_26:
    sub x21, x22, #48
    movz x10, #52428
    movk x10, #52428, lsl #16
    movk x10, #52428, lsl #32
    movk x10, #3276, lsl #48
    cmp x23, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_12_28
    b LBB_12_29
LBB_12_27:
LBB_12_28:
    movz x27, #0
    b LBB_12_1
LBB_12_29:
    movz x10, #52428
    movk x10, #52428, lsl #16
    movk x10, #52428, lsl #32
    movk x10, #3276, lsl #48
    cmp x23, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_12_31
    b LBB_12_32
LBB_12_30:
LBB_12_31:
    movz x10, #1
    cmp x25, x10
    cset x9, eq
    str x9, [fp, #-104]
    movz x10, #8
    cmp x21, x10
    cset x20, eq
    ldr x9, [fp, #-104]
    and x20, x9, x20
    cmp x20, #0
    b.ne LBB_12_33
    b LBB_12_34
LBB_12_32:
    movz x10, #10
    mul x20, x23, x10
    add x23, x20, x21
    add x24, x24, #1
    movz x9, #1
    str x9, [fp, #-88]
    b LBB_12_20
LBB_12_33:
    add x20, x24, #1
    cmp x20, x26
    cset x20, ne
    cmp x20, #0
    b.ne LBB_12_35
    b LBB_12_36
LBB_12_34:
    movz x10, #0
    cmp x25, x10
    cset x9, eq
    str x9, [fp, #-96]
    movz x10, #7
    cmp x21, x10
    cset x20, gt
    ldr x9, [fp, #-96]
    and x20, x9, x20
    cmp x20, #0
    b.ne LBB_12_39
    b LBB_12_40
LBB_12_35:
    movz x27, #0
    b LBB_12_1
LBB_12_36:
    movz x27, #0
    movk x27, #0, lsl #16
    movk x27, #0, lsl #32
    movk x27, #32768, lsl #48
    b LBB_12_1
LBB_12_37:
LBB_12_38:
LBB_12_39:
    movz x27, #0
    b LBB_12_1
LBB_12_40:
    movz x10, #8
    cmp x21, x10
    cset x20, gt
    ldr x9, [fp, #-104]
    and x20, x9, x20
    cmp x20, #0
    b.ne LBB_12_42
    b LBB_12_32
LBB_12_41:
LBB_12_42:
    movz x27, #0
    b LBB_12_1
LBB_12_43:
LBB_12_44:
LBB_12_45:
    movz x27, #0
    b LBB_12_1
LBB_12_46:
    movz x10, #1
    cmp x25, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_12_48
    b LBB_12_49
LBB_12_47:
LBB_12_48:
    movz x9, #0
    sub x27, x9, x23
    b LBB_12_1
LBB_12_49:
    mov x27, x23
    b LBB_12_1
LBB_12_50:
LBB_12_51:
LBB_12_52:
    movz x9, #1
    str x9, [fp, #-120]
    b LBB_12_24
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _parse_float
.p2align 2
_parse_float:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_13_9999
    bl ___vir_stack_overflow
LBB_13_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_13_0:
    mov x20, x0
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_13_1:
LBB_13_2:
LBB_13_3:

.globl _digit_value
.p2align 2
_digit_value:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_14_9999
    bl ___vir_stack_overflow
LBB_14_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_14_0:
    mov x20, x0
    movz x10, #48
    cmp x20, x10
    cset x22, ge
    movz x10, #57
    cmp x20, x10
    cset x21, le
    and x21, x22, x21
    cmp x21, #0
    b.ne LBB_14_3
    b LBB_14_4
LBB_14_1:
    movz x19, #0
    mov x0, x23
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_14_2:
LBB_14_3:
    sub x23, x20, #48
    b LBB_14_1
LBB_14_4:
    movz x10, #65
    cmp x20, x10
    cset x22, ge
    movz x10, #70
    cmp x20, x10
    cset x21, le
    and x21, x22, x21
    cmp x21, #0
    b.ne LBB_14_6
    b LBB_14_7
LBB_14_5:
LBB_14_6:
    sub x21, x20, #65
    add x23, x21, #10
    b LBB_14_1
LBB_14_7:
    movz x10, #97
    cmp x20, x10
    cset x22, ge
    movz x10, #102
    cmp x20, x10
    cset x21, le
    and x21, x22, x21
    cmp x21, #0
    b.ne LBB_14_9
    b LBB_14_10
LBB_14_8:
LBB_14_9:
    sub x20, x20, #97
    add x23, x20, #10
    b LBB_14_1
LBB_14_10:
    movz x23, #65535
    movk x23, #65535, lsl #16
    movk x23, #65535, lsl #32
    movk x23, #65535, lsl #48
    b LBB_14_1
LBB_14_11:
LBB_14_12:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _panic
.p2align 2
_panic:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_15_9999
    bl ___vir_stack_overflow
LBB_15_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_15_0:
    mov x20, x0
    mov x0, x20
    bl _rt_print_str
    mov x20, x0
    movz x0, #1
    bl _rt_exit
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_15_1:
LBB_15_2:

.globl _set_platform_override
.p2align 2
_set_platform_override:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_16_9999
    bl ___vir_stack_overflow
LBB_16_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_16_0:
    mov x20, x0
    str x20, [x28, #32]
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_16_1:
LBB_16_2:

.globl _sys_platform
.p2align 2
_sys_platform:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_17_9999
    bl ___vir_stack_overflow
LBB_17_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_17_0:
    ldr x20, [x28, #32]
    movz x10, #0
    cmp x20, x10
    cset x20, ge
    cmp x20, #0
    b.ne LBB_17_3
    b LBB_17_4
LBB_17_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_17_2:
LBB_17_3:
    ldr x20, [x28, #32]
    mov x21, x20
    b LBB_17_1
LBB_17_4:
    movz x0, #0
    mov x20, x0
    mov x21, x20
    b LBB_17_1
LBB_17_5:
LBB_17_6:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _darwin_open_flags
.p2align 2
_darwin_open_flags:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_18_9999
    bl ___vir_stack_overflow
LBB_18_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_18_0:
    mov x21, x0
    movz x10, #3
    and x22, x21, x10
    movz x10, #1
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_18_3
    b LBB_18_4
LBB_18_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_18_2:
LBB_18_3:
    movz x24, #1
    b LBB_18_5
LBB_18_4:
    movz x10, #2
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_18_6
    movz x24, #0
    b LBB_18_7
LBB_18_5:
    movz x10, #8
    and x22, x21, x10
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    movz x10, #512
    and x23, x21, x10
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    orr x23, x22, x23
    cmp x23, #0
    b.ne LBB_18_8
    mov x25, x24
    b LBB_18_9
LBB_18_6:
    movz x24, #2
    b LBB_18_7
LBB_18_7:
    b LBB_18_5
LBB_18_8:
    movz x10, #512
    orr x25, x24, x10
    b LBB_18_9
LBB_18_9:
    movz x10, #16
    and x23, x21, x10
    movz x10, #0
    cmp x23, x10
    cset x24, ne
    movz x10, #1024
    and x23, x21, x10
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    orr x23, x24, x23
    cmp x23, #0
    b.ne LBB_18_10
    mov x24, x25
    b LBB_18_11
LBB_18_10:
    movz x10, #1024
    orr x24, x25, x10
    b LBB_18_11
LBB_18_11:
    movz x10, #32
    and x23, x21, x10
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    orr x22, x23, x22
    cmp x22, #0
    b.ne LBB_18_12
    mov x23, x24
    b LBB_18_13
LBB_18_12:
    movz x10, #8
    orr x23, x24, x10
    b LBB_18_13
LBB_18_13:
    movz x10, #64
    and x22, x21, x10
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    movz x10, #2048
    and x21, x21, x10
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_18_14
    mov x21, x23
    b LBB_18_15
LBB_18_14:
    movz x10, #2048
    orr x21, x23, x10
    b LBB_18_15
LBB_18_15:
    mov x20, x21
    b LBB_18_1
LBB_18_16:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _linux_open_flags
.p2align 2
_linux_open_flags:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_19_9999
    bl ___vir_stack_overflow
LBB_19_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_19_0:
    mov x21, x0
    movz x10, #3
    and x22, x21, x10
    movz x10, #1
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_19_3
    b LBB_19_4
LBB_19_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_19_2:
LBB_19_3:
    movz x24, #1
    b LBB_19_5
LBB_19_4:
    movz x10, #2
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_19_6
    movz x24, #0
    b LBB_19_7
LBB_19_5:
    movz x10, #8
    and x22, x21, x10
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    movz x10, #512
    and x23, x21, x10
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    orr x23, x22, x23
    cmp x23, #0
    b.ne LBB_19_8
    mov x25, x24
    b LBB_19_9
LBB_19_6:
    movz x24, #2
    b LBB_19_7
LBB_19_7:
    b LBB_19_5
LBB_19_8:
    movz x10, #64
    orr x25, x24, x10
    b LBB_19_9
LBB_19_9:
    movz x10, #16
    and x23, x21, x10
    movz x10, #0
    cmp x23, x10
    cset x24, ne
    movz x10, #1024
    and x23, x21, x10
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    orr x23, x24, x23
    cmp x23, #0
    b.ne LBB_19_10
    mov x24, x25
    b LBB_19_11
LBB_19_10:
    movz x10, #512
    orr x24, x25, x10
    b LBB_19_11
LBB_19_11:
    movz x10, #32
    and x23, x21, x10
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    orr x22, x23, x22
    cmp x22, #0
    b.ne LBB_19_12
    mov x23, x24
    b LBB_19_13
LBB_19_12:
    movz x10, #1024
    orr x23, x24, x10
    b LBB_19_13
LBB_19_13:
    movz x10, #64
    and x22, x21, x10
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    movz x10, #2048
    and x21, x21, x10
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_19_14
    mov x21, x23
    b LBB_19_15
LBB_19_14:
    movz x10, #128
    orr x21, x23, x10
    b LBB_19_15
LBB_19_15:
    mov x20, x21
    b LBB_19_1
LBB_19_16:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_exit
.p2align 2
_sys_exit:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_20_9999
    bl ___vir_stack_overflow
LBB_20_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_20_0:
    mov x20, x0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_20_3
    b LBB_20_4
LBB_20_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_20_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_20_3:
    mov x21, x23
    movz x10, #2
    cmp x23, x10
    cset x24, eq
    movz x10, #4
    cmp x23, x10
    cset x23, eq
    orr x23, x24, x23
    cmp x23, #0
    b.ne LBB_20_5
    b LBB_20_6
LBB_20_4:
    mov x22, x25
    b LBB_20_2
LBB_20_5:
    movz x0, #93
    mov x1, x20
    bl _rt_syscall
    mov x22, x0
    b LBB_20_1
LBB_20_6:
    movz x10, #3
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_20_8
    b LBB_20_9
LBB_20_7:
LBB_20_8:
    movz x0, #60
    mov x1, x20
    bl _rt_syscall
    mov x21, x0
    b LBB_20_1
LBB_20_9:
    movz x0, #1
    movk x0, #512, lsl #16
    mov x1, x20
    bl _rt_syscall
    mov x20, x0
    b LBB_20_1
LBB_20_10:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_getpid
.p2align 2
_sys_getpid:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_21_9999
    bl ___vir_stack_overflow
LBB_21_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_21_0:
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_21_3
    b LBB_21_4
LBB_21_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_21_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_21_3:
    mov x21, x23
    movz x10, #2
    cmp x23, x10
    cset x24, eq
    movz x10, #4
    cmp x23, x10
    cset x23, eq
    orr x23, x24, x23
    cmp x23, #0
    b.ne LBB_21_5
    b LBB_21_6
LBB_21_4:
    mov x22, x25
    b LBB_21_2
LBB_21_5:
    movz x0, #172
    bl _rt_syscall
    mov x22, x0
    mov x20, x22
    b LBB_21_1
LBB_21_6:
    movz x10, #3
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_21_9
    b LBB_21_10
LBB_21_7:
LBB_21_8:
LBB_21_9:
    movz x0, #39
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_21_1
LBB_21_10:
    movz x0, #20
    movk x0, #512, lsl #16
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_21_1
LBB_21_11:
LBB_21_12:
LBB_21_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_fork
.p2align 2
_sys_fork:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_22_9999
    bl ___vir_stack_overflow
LBB_22_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_22_0:
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_22_3
    b LBB_22_4
LBB_22_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_22_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_22_3:
    mov x21, x23
    movz x10, #2
    cmp x23, x10
    cset x24, eq
    movz x10, #4
    cmp x23, x10
    cset x23, eq
    orr x23, x24, x23
    cmp x23, #0
    b.ne LBB_22_5
    b LBB_22_6
LBB_22_4:
    mov x22, x25
    b LBB_22_2
LBB_22_5:
    movz x0, #220
    movz x1, #17
    movz x2, #0
    movz x3, #0
    movz x4, #0
    movz x5, #0
    bl _rt_syscall
    mov x22, x0
    mov x20, x22
    b LBB_22_1
LBB_22_6:
    movz x10, #3
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_22_9
    b LBB_22_10
LBB_22_7:
LBB_22_8:
LBB_22_9:
    movz x0, #57
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_22_1
LBB_22_10:
    movz x0, #2
    movk x0, #512, lsl #16
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_22_1
LBB_22_11:
LBB_22_12:
LBB_22_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_kill
.p2align 2
_sys_kill:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_23_9999
    bl ___vir_stack_overflow
LBB_23_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_23_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_23_3
    b LBB_23_4
LBB_23_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_23_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_23_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_23_5
    b LBB_23_6
LBB_23_4:
    mov x24, x25
    b LBB_23_2
LBB_23_5:
    movz x0, #129
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_23_1
LBB_23_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_23_9
    b LBB_23_10
LBB_23_7:
LBB_23_8:
LBB_23_9:
    movz x0, #62
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_23_1
LBB_23_10:
    movz x0, #37
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_23_1
LBB_23_11:
LBB_23_12:
LBB_23_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_wait4
.p2align 2
_sys_wait4:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_24_9999
    bl ___vir_stack_overflow
LBB_24_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_24_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_24_3
    b LBB_24_4
LBB_24_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_24_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_24_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_24_5
    b LBB_24_6
LBB_24_4:
    ldr x22, [fp, #-88]
    b LBB_24_2
LBB_24_5:
    movz x0, #260
    mov x1, x26
    mov x2, x25
    mov x3, x24
    movz x4, #0
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_24_1
LBB_24_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_24_9
    b LBB_24_10
LBB_24_7:
LBB_24_8:
LBB_24_9:
    movz x0, #61
    mov x1, x26
    mov x2, x25
    mov x3, x24
    movz x4, #0
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_24_1
LBB_24_10:
    movz x0, #7
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    movz x4, #0
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_24_1
LBB_24_11:
LBB_24_12:
LBB_24_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_execve
.p2align 2
_sys_execve:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_25_9999
    bl ___vir_stack_overflow
LBB_25_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_25_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_25_3
    b LBB_25_4
LBB_25_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_25_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_25_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_25_5
    b LBB_25_6
LBB_25_4:
    ldr x22, [fp, #-88]
    b LBB_25_2
LBB_25_5:
    movz x0, #221
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_25_1
LBB_25_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_25_9
    b LBB_25_10
LBB_25_7:
LBB_25_8:
LBB_25_9:
    movz x0, #59
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_25_1
LBB_25_10:
    movz x0, #59
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_25_1
LBB_25_11:
LBB_25_12:
LBB_25_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_read
.p2align 2
_sys_read:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_26_9999
    bl ___vir_stack_overflow
LBB_26_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_26_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_26_3
    b LBB_26_4
LBB_26_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_26_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_26_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_26_5
    b LBB_26_6
LBB_26_4:
    ldr x22, [fp, #-88]
    b LBB_26_2
LBB_26_5:
    movz x0, #63
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_26_1
LBB_26_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_26_9
    b LBB_26_10
LBB_26_7:
LBB_26_8:
LBB_26_9:
    movz x0, #0
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_26_1
LBB_26_10:
    movz x0, #3
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_26_1
LBB_26_11:
LBB_26_12:
LBB_26_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_write
.p2align 2
_sys_write:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_27_9999
    bl ___vir_stack_overflow
LBB_27_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_27_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_27_3
    b LBB_27_4
LBB_27_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_27_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_27_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_27_5
    b LBB_27_6
LBB_27_4:
    ldr x22, [fp, #-88]
    b LBB_27_2
LBB_27_5:
    movz x0, #64
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_27_1
LBB_27_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_27_9
    b LBB_27_10
LBB_27_7:
LBB_27_8:
LBB_27_9:
    movz x0, #1
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_27_1
LBB_27_10:
    movz x0, #4
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_27_1
LBB_27_11:
LBB_27_12:
LBB_27_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_open
.p2align 2
_sys_open:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_28_9999
    bl ___vir_stack_overflow
LBB_28_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_28_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_28_3
    b LBB_28_4
LBB_28_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_28_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_28_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_28_5
    b LBB_28_6
LBB_28_4:
    ldr x22, [fp, #-88]
    b LBB_28_2
LBB_28_5:
    movz x19, #0
    mov x0, x25
    bl _linux_open_flags
    mov x27, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_28_8
    b LBB_28_9
LBB_28_6:
    movz x10, #3
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_28_11
    b LBB_28_12
LBB_28_7:
LBB_28_8:
    movz x0, #56
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x26
    mov x3, x27
    mov x4, x24
    bl _rt_syscall
    mov x21, x0
    mov x23, x21
    b LBB_28_1
LBB_28_9:
    mov x22, x20
    b LBB_28_2
LBB_28_10:
LBB_28_11:
    movz x19, #0
    mov x0, x25
    bl _linux_open_flags
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_28_14
    b LBB_28_15
LBB_28_12:
    movz x19, #0
    mov x0, x25
    bl _darwin_open_flags
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_28_17
    b LBB_28_18
LBB_28_13:
LBB_28_14:
    movz x0, #257
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x26
    mov x3, x21
    mov x4, x24
    bl _rt_syscall
    mov x21, x0
    mov x23, x21
    b LBB_28_1
LBB_28_15:
    mov x22, x20
    b LBB_28_2
LBB_28_16:
LBB_28_17:
    movz x0, #5
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x27
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_28_1
LBB_28_18:
    mov x22, x25
    b LBB_28_2
LBB_28_19:
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_close
.p2align 2
_sys_close:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_29_9999
    bl ___vir_stack_overflow
LBB_29_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_29_0:
    mov x21, x0
    movz x19, #0
    bl _sys_platform
    mov x25, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_29_3
    b LBB_29_4
LBB_29_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_29_2:
    mov x19, x23
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_29_3:
    mov x22, x25
    movz x10, #2
    cmp x25, x10
    cset x26, eq
    movz x10, #4
    cmp x25, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_29_5
    b LBB_29_6
LBB_29_4:
    mov x23, x24
    b LBB_29_2
LBB_29_5:
    movz x0, #57
    mov x1, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_29_1
LBB_29_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_29_9
    b LBB_29_10
LBB_29_7:
LBB_29_8:
LBB_29_9:
    movz x0, #3
    mov x1, x21
    bl _rt_syscall
    mov x22, x0
    mov x20, x22
    b LBB_29_1
LBB_29_10:
    movz x0, #6
    movk x0, #512, lsl #16
    mov x1, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_29_1
LBB_29_11:
LBB_29_12:
LBB_29_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_lseek
.p2align 2
_sys_lseek:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_30_9999
    bl ___vir_stack_overflow
LBB_30_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_30_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_30_3
    b LBB_30_4
LBB_30_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_30_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_30_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_30_5
    b LBB_30_6
LBB_30_4:
    ldr x22, [fp, #-88]
    b LBB_30_2
LBB_30_5:
    movz x0, #62
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_30_1
LBB_30_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_30_9
    b LBB_30_10
LBB_30_7:
LBB_30_8:
LBB_30_9:
    movz x0, #8
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_30_1
LBB_30_10:
    movz x0, #199
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_30_1
LBB_30_11:
LBB_30_12:
LBB_30_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_fstat
.p2align 2
_sys_fstat:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_31_9999
    bl ___vir_stack_overflow
LBB_31_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_31_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_31_3
    b LBB_31_4
LBB_31_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_31_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_31_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_31_5
    b LBB_31_6
LBB_31_4:
    mov x24, x25
    b LBB_31_2
LBB_31_5:
    movz x0, #80
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_31_1
LBB_31_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_31_9
    b LBB_31_10
LBB_31_7:
LBB_31_8:
LBB_31_9:
    movz x0, #5
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_31_1
LBB_31_10:
    movz x0, #339
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_31_1
LBB_31_11:
LBB_31_12:
LBB_31_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_ftruncate
.p2align 2
_sys_ftruncate:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_32_9999
    bl ___vir_stack_overflow
LBB_32_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_32_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_32_3
    b LBB_32_4
LBB_32_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_32_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_32_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_32_5
    b LBB_32_6
LBB_32_4:
    mov x24, x25
    b LBB_32_2
LBB_32_5:
    movz x0, #46
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_32_1
LBB_32_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_32_9
    b LBB_32_10
LBB_32_7:
LBB_32_8:
LBB_32_9:
    movz x0, #77
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_32_1
LBB_32_10:
    movz x0, #201
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_32_1
LBB_32_11:
LBB_32_12:
LBB_32_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_unlink
.p2align 2
_sys_unlink:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_33_9999
    bl ___vir_stack_overflow
LBB_33_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_33_0:
    mov x21, x0
    movz x19, #0
    bl _sys_platform
    mov x25, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_33_3
    b LBB_33_4
LBB_33_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_33_2:
    mov x19, x23
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_33_3:
    mov x22, x25
    movz x10, #2
    cmp x25, x10
    cset x26, eq
    movz x10, #4
    cmp x25, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_33_5
    b LBB_33_6
LBB_33_4:
    mov x23, x24
    b LBB_33_2
LBB_33_5:
    movz x0, #35
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x21
    movz x3, #0
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_33_1
LBB_33_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_33_9
    b LBB_33_10
LBB_33_7:
LBB_33_8:
LBB_33_9:
    movz x0, #87
    mov x1, x21
    bl _rt_syscall
    mov x22, x0
    mov x20, x22
    b LBB_33_1
LBB_33_10:
    movz x0, #10
    movk x0, #512, lsl #16
    mov x1, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_33_1
LBB_33_11:
LBB_33_12:
LBB_33_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_rename
.p2align 2
_sys_rename:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_34_9999
    bl ___vir_stack_overflow
LBB_34_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_34_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_34_3
    b LBB_34_4
LBB_34_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_34_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_34_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_34_5
    b LBB_34_6
LBB_34_4:
    mov x24, x25
    b LBB_34_2
LBB_34_5:
    movz x0, #38
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x22
    movz x3, #65436
    movk x3, #65535, lsl #16
    movk x3, #65535, lsl #32
    movk x3, #65535, lsl #48
    mov x4, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_34_1
LBB_34_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_34_9
    b LBB_34_10
LBB_34_7:
LBB_34_8:
LBB_34_9:
    movz x0, #82
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_34_1
LBB_34_10:
    movz x0, #128
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_34_1
LBB_34_11:
LBB_34_12:
LBB_34_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_mkdir
.p2align 2
_sys_mkdir:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_35_9999
    bl ___vir_stack_overflow
LBB_35_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_35_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_35_3
    b LBB_35_4
LBB_35_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_35_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_35_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_35_5
    b LBB_35_6
LBB_35_4:
    mov x24, x25
    b LBB_35_2
LBB_35_5:
    movz x0, #34
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x22
    mov x3, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_35_1
LBB_35_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_35_9
    b LBB_35_10
LBB_35_7:
LBB_35_8:
LBB_35_9:
    movz x0, #83
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_35_1
LBB_35_10:
    movz x0, #136
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_35_1
LBB_35_11:
LBB_35_12:
LBB_35_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_rmdir
.p2align 2
_sys_rmdir:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_36_9999
    bl ___vir_stack_overflow
LBB_36_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_36_0:
    mov x21, x0
    movz x19, #0
    bl _sys_platform
    mov x25, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_36_3
    b LBB_36_4
LBB_36_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_36_2:
    mov x19, x23
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_36_3:
    mov x22, x25
    movz x10, #2
    cmp x25, x10
    cset x26, eq
    movz x10, #4
    cmp x25, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_36_5
    b LBB_36_6
LBB_36_4:
    mov x23, x24
    b LBB_36_2
LBB_36_5:
    movz x0, #35
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x21
    movz x3, #512
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_36_1
LBB_36_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_36_9
    b LBB_36_10
LBB_36_7:
LBB_36_8:
LBB_36_9:
    movz x0, #84
    mov x1, x21
    bl _rt_syscall
    mov x22, x0
    mov x20, x22
    b LBB_36_1
LBB_36_10:
    movz x0, #137
    movk x0, #512, lsl #16
    mov x1, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_36_1
LBB_36_11:
LBB_36_12:
LBB_36_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_getcwd
.p2align 2
_sys_getcwd:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_37_9999
    bl ___vir_stack_overflow
LBB_37_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_37_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_37_3
    b LBB_37_4
LBB_37_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_37_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_37_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_37_5
    b LBB_37_6
LBB_37_4:
    mov x24, x25
    b LBB_37_2
LBB_37_5:
    movz x0, #17
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_37_1
LBB_37_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_37_9
    b LBB_37_10
LBB_37_7:
LBB_37_8:
LBB_37_9:
    movz x0, #79
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_37_1
LBB_37_10:
    movz x0, #296
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_37_1
LBB_37_11:
LBB_37_12:
LBB_37_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_chmod
.p2align 2
_sys_chmod:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_38_9999
    bl ___vir_stack_overflow
LBB_38_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_38_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_38_3
    b LBB_38_4
LBB_38_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_38_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_38_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_38_5
    b LBB_38_6
LBB_38_4:
    mov x24, x25
    b LBB_38_2
LBB_38_5:
    movz x0, #53
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x22
    mov x3, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_38_1
LBB_38_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_38_9
    b LBB_38_10
LBB_38_7:
LBB_38_8:
LBB_38_9:
    movz x0, #90
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_38_1
LBB_38_10:
    movz x0, #15
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_38_1
LBB_38_11:
LBB_38_12:
LBB_38_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_mmap
.p2align 2
_sys_mmap:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_39_9999
    bl ___vir_stack_overflow
LBB_39_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_39_0:
    str x0, [fp, #-88]
    mov x27, x1
    mov x26, x2
    mov x25, x3
    mov x24, x4
    mov x23, x5
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-112]
    ldr x9, [fp, #-112]
    cmp x9, #0
    b.eq LBB_39_3
    b LBB_39_4
LBB_39_1:
    movz x19, #0
    mov x0, x21
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_39_2:
    ldr x19, [fp, #-104]
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_39_3:
    mov x20, x22
    movz x10, #2
    cmp x22, x10
    cset x9, eq
    str x9, [fp, #-96]
    movz x10, #4
    cmp x22, x10
    cset x22, eq
    ldr x9, [fp, #-96]
    orr x22, x9, x22
    cmp x22, #0
    b.ne LBB_39_5
    b LBB_39_6
LBB_39_4:
    ldr x9, [fp, #-112]
    str x9, [fp, #-104]
    b LBB_39_2
LBB_39_5:
    movz x0, #222
    ldr x1, [fp, #-88]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    bl _rt_syscall
    mov x22, x0
    mov x21, x22
    b LBB_39_1
LBB_39_6:
    movz x10, #3
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_39_9
    b LBB_39_10
LBB_39_7:
LBB_39_8:
LBB_39_9:
    movz x0, #9
    ldr x1, [fp, #-88]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    bl _rt_syscall
    mov x20, x0
    mov x21, x20
    b LBB_39_1
LBB_39_10:
    movz x0, #197
    movk x0, #512, lsl #16
    ldr x1, [fp, #-88]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    bl _rt_syscall
    mov x20, x0
    mov x21, x20
    b LBB_39_1
LBB_39_11:
LBB_39_12:
LBB_39_13:
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_munmap
.p2align 2
_sys_munmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_40_9999
    bl ___vir_stack_overflow
LBB_40_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_40_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_40_3
    b LBB_40_4
LBB_40_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_40_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_40_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_40_5
    b LBB_40_6
LBB_40_4:
    mov x24, x25
    b LBB_40_2
LBB_40_5:
    movz x0, #215
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_40_1
LBB_40_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_40_9
    b LBB_40_10
LBB_40_7:
LBB_40_8:
LBB_40_9:
    movz x0, #11
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_40_1
LBB_40_10:
    movz x0, #73
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_40_1
LBB_40_11:
LBB_40_12:
LBB_40_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_mprotect
.p2align 2
_sys_mprotect:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_41_9999
    bl ___vir_stack_overflow
LBB_41_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_41_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_41_3
    b LBB_41_4
LBB_41_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_41_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_41_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_41_5
    b LBB_41_6
LBB_41_4:
    ldr x22, [fp, #-88]
    b LBB_41_2
LBB_41_5:
    movz x0, #226
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_41_1
LBB_41_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_41_9
    b LBB_41_10
LBB_41_7:
LBB_41_8:
LBB_41_9:
    movz x0, #10
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_41_1
LBB_41_10:
    movz x0, #74
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_41_1
LBB_41_11:
LBB_41_12:
LBB_41_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_pipe
.p2align 2
_sys_pipe:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_42_9999
    bl ___vir_stack_overflow
LBB_42_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_42_0:
    mov x21, x0
    movz x19, #0
    bl _sys_platform
    mov x25, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_42_3
    b LBB_42_4
LBB_42_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_42_2:
    mov x19, x23
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_42_3:
    mov x22, x25
    movz x10, #2
    cmp x25, x10
    cset x26, eq
    movz x10, #4
    cmp x25, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_42_5
    b LBB_42_6
LBB_42_4:
    mov x23, x24
    b LBB_42_2
LBB_42_5:
    movz x0, #59
    mov x1, x21
    movz x2, #0
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_42_1
LBB_42_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_42_9
    b LBB_42_10
LBB_42_7:
LBB_42_8:
LBB_42_9:
    movz x0, #293
    mov x1, x21
    movz x2, #0
    bl _rt_syscall
    mov x22, x0
    mov x20, x22
    b LBB_42_1
LBB_42_10:
    movz x0, #42
    movk x0, #512, lsl #16
    mov x1, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_42_1
LBB_42_11:
LBB_42_12:
LBB_42_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_dup
.p2align 2
_sys_dup:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_43_9999
    bl ___vir_stack_overflow
LBB_43_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_43_0:
    mov x21, x0
    movz x19, #0
    bl _sys_platform
    mov x25, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_43_3
    b LBB_43_4
LBB_43_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_43_2:
    mov x19, x23
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_43_3:
    mov x22, x25
    movz x10, #2
    cmp x25, x10
    cset x26, eq
    movz x10, #4
    cmp x25, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_43_5
    b LBB_43_6
LBB_43_4:
    mov x23, x24
    b LBB_43_2
LBB_43_5:
    movz x0, #23
    mov x1, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_43_1
LBB_43_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_43_9
    b LBB_43_10
LBB_43_7:
LBB_43_8:
LBB_43_9:
    movz x0, #32
    mov x1, x21
    bl _rt_syscall
    mov x22, x0
    mov x20, x22
    b LBB_43_1
LBB_43_10:
    movz x0, #41
    movk x0, #512, lsl #16
    mov x1, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_43_1
LBB_43_11:
LBB_43_12:
LBB_43_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_socket
.p2align 2
_sys_socket:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_44_9999
    bl ___vir_stack_overflow
LBB_44_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_44_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_44_3
    b LBB_44_4
LBB_44_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_44_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_44_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_44_5
    b LBB_44_6
LBB_44_4:
    ldr x22, [fp, #-88]
    b LBB_44_2
LBB_44_5:
    movz x0, #198
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_44_1
LBB_44_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_44_9
    b LBB_44_10
LBB_44_7:
LBB_44_8:
LBB_44_9:
    movz x0, #41
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_44_1
LBB_44_10:
    movz x0, #97
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_44_1
LBB_44_11:
LBB_44_12:
LBB_44_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_connect
.p2align 2
_sys_connect:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_45_9999
    bl ___vir_stack_overflow
LBB_45_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_45_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_45_3
    b LBB_45_4
LBB_45_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_45_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_45_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_45_5
    b LBB_45_6
LBB_45_4:
    ldr x22, [fp, #-88]
    b LBB_45_2
LBB_45_5:
    movz x0, #203
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_45_1
LBB_45_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_45_9
    b LBB_45_10
LBB_45_7:
LBB_45_8:
LBB_45_9:
    movz x0, #42
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_45_1
LBB_45_10:
    movz x0, #98
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_45_1
LBB_45_11:
LBB_45_12:
LBB_45_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_bind
.p2align 2
_sys_bind:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_46_9999
    bl ___vir_stack_overflow
LBB_46_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_46_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_46_3
    b LBB_46_4
LBB_46_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_46_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_46_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_46_5
    b LBB_46_6
LBB_46_4:
    ldr x22, [fp, #-88]
    b LBB_46_2
LBB_46_5:
    movz x0, #200
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_46_1
LBB_46_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_46_9
    b LBB_46_10
LBB_46_7:
LBB_46_8:
LBB_46_9:
    movz x0, #49
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_46_1
LBB_46_10:
    movz x0, #104
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_46_1
LBB_46_11:
LBB_46_12:
LBB_46_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_listen
.p2align 2
_sys_listen:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_47_9999
    bl ___vir_stack_overflow
LBB_47_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_47_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_47_3
    b LBB_47_4
LBB_47_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_47_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_47_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_47_5
    b LBB_47_6
LBB_47_4:
    mov x24, x25
    b LBB_47_2
LBB_47_5:
    movz x0, #201
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_47_1
LBB_47_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_47_9
    b LBB_47_10
LBB_47_7:
LBB_47_8:
LBB_47_9:
    movz x0, #50
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_47_1
LBB_47_10:
    movz x0, #106
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_47_1
LBB_47_11:
LBB_47_12:
LBB_47_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_accept
.p2align 2
_sys_accept:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_48_9999
    bl ___vir_stack_overflow
LBB_48_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_48_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_48_3
    b LBB_48_4
LBB_48_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_48_2:
    mov x19, x22
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_48_3:
    mov x21, x27
    movz x10, #2
    cmp x27, x10
    cset x20, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_48_5
    b LBB_48_6
LBB_48_4:
    ldr x22, [fp, #-88]
    b LBB_48_2
LBB_48_5:
    movz x0, #202
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_48_1
LBB_48_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_48_9
    b LBB_48_10
LBB_48_7:
LBB_48_8:
LBB_48_9:
    movz x0, #43
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_48_1
LBB_48_10:
    movz x0, #30
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    bl _rt_syscall
    mov x20, x0
    mov x23, x20
    b LBB_48_1
LBB_48_11:
LBB_48_12:
LBB_48_13:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_sendto
.p2align 2
_sys_sendto:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_49_9999
    bl ___vir_stack_overflow
LBB_49_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_49_0:
    str x0, [fp, #-88]
    mov x27, x1
    mov x26, x2
    mov x25, x3
    mov x24, x4
    mov x23, x5
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-112]
    ldr x9, [fp, #-112]
    cmp x9, #0
    b.eq LBB_49_3
    b LBB_49_4
LBB_49_1:
    movz x19, #0
    mov x0, x21
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_49_2:
    ldr x19, [fp, #-104]
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_49_3:
    mov x20, x22
    movz x10, #2
    cmp x22, x10
    cset x9, eq
    str x9, [fp, #-96]
    movz x10, #4
    cmp x22, x10
    cset x22, eq
    ldr x9, [fp, #-96]
    orr x22, x9, x22
    cmp x22, #0
    b.ne LBB_49_5
    b LBB_49_6
LBB_49_4:
    ldr x9, [fp, #-112]
    str x9, [fp, #-104]
    b LBB_49_2
LBB_49_5:
    movz x0, #206
    ldr x1, [fp, #-88]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    bl _rt_syscall
    mov x22, x0
    mov x21, x22
    b LBB_49_1
LBB_49_6:
    movz x10, #3
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_49_9
    b LBB_49_10
LBB_49_7:
LBB_49_8:
LBB_49_9:
    movz x0, #44
    ldr x1, [fp, #-88]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    bl _rt_syscall
    mov x20, x0
    mov x21, x20
    b LBB_49_1
LBB_49_10:
    movz x0, #133
    movk x0, #512, lsl #16
    ldr x1, [fp, #-88]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    bl _rt_syscall
    mov x20, x0
    mov x21, x20
    b LBB_49_1
LBB_49_11:
LBB_49_12:
LBB_49_13:
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_recvfrom
.p2align 2
_sys_recvfrom:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_50_9999
    bl ___vir_stack_overflow
LBB_50_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_50_0:
    str x0, [fp, #-88]
    mov x27, x1
    mov x26, x2
    mov x25, x3
    mov x24, x4
    mov x23, x5
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-112]
    ldr x9, [fp, #-112]
    cmp x9, #0
    b.eq LBB_50_3
    b LBB_50_4
LBB_50_1:
    movz x19, #0
    mov x0, x21
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_50_2:
    ldr x19, [fp, #-104]
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_50_3:
    mov x20, x22
    movz x10, #2
    cmp x22, x10
    cset x9, eq
    str x9, [fp, #-96]
    movz x10, #4
    cmp x22, x10
    cset x22, eq
    ldr x9, [fp, #-96]
    orr x22, x9, x22
    cmp x22, #0
    b.ne LBB_50_5
    b LBB_50_6
LBB_50_4:
    ldr x9, [fp, #-112]
    str x9, [fp, #-104]
    b LBB_50_2
LBB_50_5:
    movz x0, #207
    ldr x1, [fp, #-88]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    bl _rt_syscall
    mov x22, x0
    mov x21, x22
    b LBB_50_1
LBB_50_6:
    movz x10, #3
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_50_9
    b LBB_50_10
LBB_50_7:
LBB_50_8:
LBB_50_9:
    movz x0, #45
    ldr x1, [fp, #-88]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    bl _rt_syscall
    mov x20, x0
    mov x21, x20
    b LBB_50_1
LBB_50_10:
    movz x0, #29
    movk x0, #512, lsl #16
    ldr x1, [fp, #-88]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    bl _rt_syscall
    mov x20, x0
    mov x21, x20
    b LBB_50_1
LBB_50_11:
LBB_50_12:
LBB_50_13:
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_kqueue
.p2align 2
_sys_kqueue:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_51_9999
    bl ___vir_stack_overflow
LBB_51_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_51_0:
    movz x0, #362
    movk x0, #512, lsl #16
    bl _rt_syscall
    mov x20, x0
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_51_1:
LBB_51_2:
LBB_51_3:

.globl _sys_kevent
.p2align 2
_sys_kevent:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_52_9999
    bl ___vir_stack_overflow
LBB_52_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_52_0:
    mov x25, x0
    mov x24, x1
    mov x23, x2
    mov x22, x3
    mov x21, x4
    mov x20, x5
    movz x0, #363
    movk x0, #512, lsl #16
    mov x1, x25
    mov x2, x24
    mov x3, x23
    mov x4, x22
    mov x5, x21
    mov x6, x20
    bl _rt_syscall
    mov x20, x0
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_52_1:
LBB_52_2:
LBB_52_3:

.globl _sys_clock_gettime
.p2align 2
_sys_clock_gettime:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_53_9999
    bl ___vir_stack_overflow
LBB_53_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_53_0:
    mov x23, x0
    mov x22, x1
    movz x0, #0
    mov x20, x0
    mov x24, x20
    movz x10, #2
    cmp x20, x10
    cset x21, eq
    movz x10, #4
    cmp x20, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_53_3
    b LBB_53_4
LBB_53_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_53_2:
LBB_53_3:
    movz x0, #113
    mov x1, x23
    mov x2, x22
    bl _rt_syscall
    mov x20, x0
    mov x21, x20
    b LBB_53_1
LBB_53_4:
    movz x10, #3
    cmp x24, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_53_7
    b LBB_53_8
LBB_53_5:
LBB_53_6:
LBB_53_7:
    movz x0, #228
    mov x1, x23
    mov x2, x22
    bl _rt_syscall
    mov x25, x0
    mov x21, x25
    b LBB_53_1
LBB_53_8:
    movz x10, #0
    cmp x24, x10
    cset x25, eq
    movz x10, #1
    cmp x24, x10
    cset x24, eq
    orr x24, x25, x24
    cmp x24, #0
    b.ne LBB_53_11
    b LBB_53_12
LBB_53_9:
LBB_53_10:
LBB_53_11:
    movz x10, #0
    cmp x22, x10
    cset x24, eq
    cmp x24, #0
    b.ne LBB_53_14
    b LBB_53_15
LBB_53_12:
    movz x21, #65535
    movk x21, #65535, lsl #16
    movk x21, #65535, lsl #32
    movk x21, #65535, lsl #48
    b LBB_53_1
LBB_53_13:
LBB_53_14:
    movz x21, #65535
    movk x21, #65535, lsl #16
    movk x21, #65535, lsl #32
    movk x21, #65535, lsl #48
    b LBB_53_1
LBB_53_15:
    movz x10, #0
    cmp x23, x10
    cset x24, eq
    cmp x24, #0
    b.ne LBB_53_17
    b LBB_53_18
LBB_53_16:
LBB_53_17:
    movz x19, #0
    mov x0, x22
    movz x1, #0
    bl _gettimeofday
    mov x25, x0
    mov x24, x25
    movz x10, #0
    cmp x25, x10
    cset x25, ne
    cmp x25, #0
    b.ne LBB_53_19
    b LBB_53_20
LBB_53_18:
    movz x10, #1
    cmp x23, x10
    cset x26, ne
    movz x10, #6
    cmp x23, x10
    cset x25, ne
    and x25, x26, x25
    cmp x25, #0
    b.ne LBB_53_23
    b LBB_53_24
LBB_53_19:
    mov x21, x24
    b LBB_53_1
LBB_53_20:
    mov x0, x22
    movz x1, #8
    add x9, x0, x1
    ldr x0, [x9]
    mov x24, x0
    movz x10, #65535
    movk x10, #65535, lsl #16
    and x24, x24, x10
    movz x10, #1000
    mul x24, x24, x10
    mov x0, x22
    movz x1, #8
    mov x2, x24
    add x9, x0, x1
    str x2, [x9]
    movz x21, #0
    b LBB_53_1
LBB_53_21:
LBB_53_22:
LBB_53_23:
    movz x21, #65535
    movk x21, #65535, lsl #16
    movk x21, #65535, lsl #32
    movk x21, #65535, lsl #48
    b LBB_53_1
LBB_53_24:
    movz x19, #0
    mov x0, x22
    bl _mach_timebase_info
    mov x23, x0
    mov x24, x23
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    cmp x23, #0
    b.ne LBB_53_26
    b LBB_53_27
LBB_53_25:
LBB_53_26:
    mov x21, x24
    b LBB_53_1
LBB_53_27:
    mov x0, x22
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x23, x0
    movz x10, #65535
    movk x10, #65535, lsl #16
    and x24, x23, x10
    movz x10, #32
    lsr x23, x23, x10
    movz x10, #65535
    movk x10, #65535, lsl #16
    and x25, x23, x10
    mov x23, x25
    movz x10, #0
    cmp x25, x10
    cset x25, eq
    cmp x25, #0
    b.ne LBB_53_29
    b LBB_53_30
LBB_53_28:
LBB_53_29:
    movz x21, #65535
    movk x21, #65535, lsl #16
    movk x21, #65535, lsl #32
    movk x21, #65535, lsl #48
    b LBB_53_1
LBB_53_30:
    movz x19, #0
    bl _mach_absolute_time
    mov x26, x0
    sdiv x25, x26, x23
    mul x25, x25, x24
    sdiv x16, x26, x23
    msub x26, x16, x23, x26
    mul x26, x26, x24
    sdiv x26, x26, x23
    add x26, x25, x26
    movz x10, #51712
    movk x10, #15258, lsl #16
    sdiv x25, x26, x10
    mov x0, x22
    movz x1, #0
    mov x2, x25
    add x9, x0, x1
    str x2, [x9]
    movz x10, #51712
    movk x10, #15258, lsl #16
    sdiv x16, x26, x10
    msub x25, x16, x10, x26
    mov x0, x22
    movz x1, #8
    mov x2, x25
    add x9, x0, x1
    str x2, [x9]
    movz x21, #0
    b LBB_53_1
LBB_53_31:
LBB_53_32:
LBB_53_33:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sys_getrusage
.p2align 2
_sys_getrusage:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_54_9999
    bl ___vir_stack_overflow
LBB_54_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_54_0:
    mov x22, x0
    mov x21, x1
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_54_3
    b LBB_54_4
LBB_54_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_54_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_54_3:
    mov x23, x27
    movz x10, #2
    cmp x27, x10
    cset x26, eq
    movz x10, #4
    cmp x27, x10
    cset x27, eq
    orr x26, x26, x27
    cmp x26, #0
    b.ne LBB_54_5
    b LBB_54_6
LBB_54_4:
    mov x24, x25
    b LBB_54_2
LBB_54_5:
    movz x0, #165
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x24, x0
    mov x20, x24
    b LBB_54_1
LBB_54_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_54_9
    b LBB_54_10
LBB_54_7:
LBB_54_8:
LBB_54_9:
    movz x0, #98
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x23, x0
    mov x20, x23
    b LBB_54_1
LBB_54_10:
    movz x0, #117
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    bl _rt_syscall
    mov x21, x0
    mov x20, x21
    b LBB_54_1
LBB_54_11:
LBB_54_12:
LBB_54_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _write_stdout
.p2align 2
_write_stdout:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_55_9999
    bl ___vir_stack_overflow
LBB_55_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_55_0:
    mov x21, x0
    mov x20, x1
    movz x19, #0
    movz x0, #1
    mov x1, x21
    mov x2, x20
    bl _sys_write
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_55_1
    b LBB_55_4
LBB_55_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_55_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_55_3:
LBB_55_4:
    mov x20, x21
    b LBB_55_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _write_stderr
.p2align 2
_write_stderr:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_56_9999
    bl ___vir_stack_overflow
LBB_56_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_56_0:
    mov x21, x0
    mov x20, x1
    movz x19, #0
    movz x0, #2
    mov x1, x21
    mov x2, x20
    bl _sys_write
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_56_1
    b LBB_56_4
LBB_56_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_56_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_56_3:
LBB_56_4:
    mov x20, x21
    b LBB_56_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _read_file_raw
.p2align 2
_read_file_raw:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_57_9999
    bl ___vir_stack_overflow
LBB_57_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_57_0:
    mov x20, x0
    movz x19, #0
    mov x0, x20
    movz x1, #0
    movz x2, #0
    bl _sys_open
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_57_3
    b LBB_57_4
LBB_57_1:
    movz x19, #0
    mov x0, x26
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_57_2:
    mov x19, x25
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_57_3:
    mov x24, x20
    movz x10, #0
    cmp x20, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_57_5
    b LBB_57_6
LBB_57_4:
    mov x25, x21
    b LBB_57_2
LBB_57_5:
    movz x26, #0
    b LBB_57_1
LBB_57_6:
    movz x19, #0
    mov x0, x24
    movz x1, #0
    movz x2, #2
    bl _sys_lseek
    mov x23, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_57_8
    b LBB_57_9
LBB_57_7:
LBB_57_8:
    movz x19, #0
    mov x0, x24
    movz x1, #0
    movz x2, #0
    bl _sys_lseek
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_57_10
    b LBB_57_11
LBB_57_9:
    mov x25, x21
    b LBB_57_2
LBB_57_10:
    movz x19, #0
    bl _sys_platform
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_57_12
    b LBB_57_13
LBB_57_11:
    mov x25, x22
    b LBB_57_2
LBB_57_12:
    movz x10, #2
    cmp x21, x10
    cset x27, eq
    movz x10, #3
    cmp x21, x10
    cset x22, eq
    orr x22, x27, x22
    movz x10, #4
    cmp x21, x10
    cset x21, eq
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_57_14
    movz x22, #4096
    b LBB_57_15
LBB_57_13:
    mov x25, x20
    b LBB_57_2
LBB_57_14:
    movz x22, #32
    b LBB_57_15
LBB_57_15:
    add x21, x23, #1
    movz x9, #2
    orr x20, x9, x22
    movz x19, #0
    movz x0, #0
    mov x1, x21
    movz x2, #3
    mov x3, x20
    movz x4, #65535
    movk x4, #65535, lsl #16
    movk x4, #65535, lsl #32
    movk x4, #65535, lsl #48
    movz x5, #0
    bl _sys_mmap
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_57_16
    b LBB_57_17
LBB_57_16:
    mov x22, x20
    movz x10, #0
    cmp x20, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_57_18
    b LBB_57_19
LBB_57_17:
    mov x25, x21
    b LBB_57_2
LBB_57_18:
    movz x19, #0
    mov x0, x24
    bl _sys_close
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_57_20
    b LBB_57_21
LBB_57_19:
    movz x21, #0
    b LBB_57_23
LBB_57_20:
    movz x26, #0
    b LBB_57_1
LBB_57_21:
    mov x25, x20
    b LBB_57_2
LBB_57_22:
LBB_57_23:
    cmp x21, x23
    cset x20, lt
    cmp x20, #0
    b.eq LBB_57_25
    b LBB_57_24
LBB_57_24:
    add x27, x22, x21
    sub x20, x23, x21
    movz x19, #0
    mov x0, x24
    mov x1, x27
    mov x2, x20
    bl _sys_read
    mov x27, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_57_26
    b LBB_57_27
LBB_57_25:
    mov x0, x22
    mov x1, x23
    movz x2, #0
    add x9, x0, x1
    strb w2, [x9]
    movz x19, #0
    mov x0, x24
    bl _sys_close
    str x0, [fp, #-104]
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_57_30
    b LBB_57_31
LBB_57_26:
    str x27, [fp, #-96]
    movz x10, #0
    cmp x27, x10
    cset x27, le
    cmp x27, #0
    b.ne LBB_57_25
    b LBB_57_29
LBB_57_27:
    mov x25, x20
    b LBB_57_2
LBB_57_28:
LBB_57_29:
    ldr x10, [fp, #-96]
    add x21, x21, x10
    b LBB_57_23
LBB_57_30:
    mov x26, x22
    b LBB_57_1
LBB_57_31:
    ldr x25, [fp, #-88]
    b LBB_57_2
LBB_57_32:
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _write_file_raw
.p2align 2
_write_file_raw:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_58_9999
    bl ___vir_stack_overflow
LBB_58_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_58_0:
    mov x21, x0
    mov x26, x1
    mov x25, x2
    mov x20, x3
    movz x19, #0
    mov x0, x21
    movz x1, #25
    mov x2, x20
    bl _sys_open
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_58_3
    b LBB_58_4
LBB_58_1:
    movz x19, #0
    mov x0, x24
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_58_2:
    mov x19, x23
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_58_3:
    mov x22, x20
    movz x10, #0
    cmp x20, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_58_5
    b LBB_58_6
LBB_58_4:
    mov x23, x21
    b LBB_58_2
LBB_58_5:
    movz x24, #65535
    movk x24, #65535, lsl #16
    movk x24, #65535, lsl #32
    movk x24, #65535, lsl #48
    b LBB_58_1
LBB_58_6:
    movz x21, #0
    b LBB_58_8
LBB_58_7:
LBB_58_8:
    cmp x21, x25
    cset x20, lt
    cmp x20, #0
    b.eq LBB_58_10
    b LBB_58_9
LBB_58_9:
    add x27, x26, x21
    sub x20, x25, x21
    movz x19, #0
    mov x0, x22
    mov x1, x27
    mov x2, x20
    bl _sys_write
    mov x27, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_58_11
    b LBB_58_12
LBB_58_10:
    movz x19, #0
    mov x0, x22
    bl _sys_close
    str x0, [fp, #-104]
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_58_15
    b LBB_58_16
LBB_58_11:
    str x27, [fp, #-96]
    movz x10, #0
    cmp x27, x10
    cset x27, le
    cmp x27, #0
    b.ne LBB_58_10
    b LBB_58_14
LBB_58_12:
    mov x23, x20
    b LBB_58_2
LBB_58_13:
LBB_58_14:
    ldr x10, [fp, #-96]
    add x21, x21, x10
    b LBB_58_8
LBB_58_15:
    movz x24, #0
    b LBB_58_1
LBB_58_16:
    ldr x23, [fp, #-88]
    b LBB_58_2
LBB_58_17:
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _vm_alloc
.p2align 2
_vm_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_59_9999
    bl ___vir_stack_overflow
LBB_59_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_59_0:
    mov x23, x0
    mov x22, x1
    movz x19, #0
    bl _sys_platform
    mov x25, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_59_3
    b LBB_59_4
LBB_59_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_59_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_59_3:
    movz x10, #2
    cmp x25, x10
    cset x27, eq
    movz x10, #3
    cmp x25, x10
    cset x26, eq
    orr x26, x27, x26
    movz x10, #4
    cmp x25, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_59_5
    movz x25, #4096
    b LBB_59_6
LBB_59_4:
    mov x20, x24
    b LBB_59_2
LBB_59_5:
    movz x25, #32
    b LBB_59_6
LBB_59_6:
    movz x9, #2
    orr x24, x9, x25
    movz x19, #0
    movz x0, #0
    mov x1, x23
    mov x2, x22
    mov x3, x24
    movz x4, #65535
    movk x4, #65535, lsl #16
    movk x4, #65535, lsl #32
    movk x4, #65535, lsl #48
    movz x5, #0
    bl _sys_mmap
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_59_7
    b LBB_59_8
LBB_59_7:
    mov x21, x23
    b LBB_59_1
LBB_59_8:
    mov x20, x22
    b LBB_59_2
LBB_59_9:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _vm_free
.p2align 2
_vm_free:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_60_9999
    bl ___vir_stack_overflow
LBB_60_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_60_0:
    mov x21, x0
    mov x20, x1
    movz x19, #0
    mov x0, x21
    mov x1, x20
    bl _sys_munmap
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_60_3
    b LBB_60_4
LBB_60_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_60_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_60_3:
    mov x21, x23
    b LBB_60_1
LBB_60_4:
    mov x20, x22
    b LBB_60_2
LBB_60_5:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _rt_page_size
.p2align 2
_rt_page_size:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_61_9999
    bl ___vir_stack_overflow
LBB_61_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_61_0:
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_61_3
    b LBB_61_4
LBB_61_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_61_2:
    mov x19, x21
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_61_3:
    mov x23, x22
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_61_5
    b LBB_61_6
LBB_61_4:
    mov x21, x24
    b LBB_61_2
LBB_61_5:
    movz x20, #4096
    b LBB_61_1
LBB_61_6:
    movz x10, #2
    cmp x23, x10
    cset x22, eq
    movz x10, #4
    cmp x23, x10
    cset x21, eq
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_61_9
    b LBB_61_10
LBB_61_7:
LBB_61_8:
LBB_61_9:
    movz x20, #0
    movk x20, #1, lsl #16
    b LBB_61_1
LBB_61_10:
    movz x20, #16384
    b LBB_61_1
LBB_61_11:
LBB_61_12:
LBB_61_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _page_alloc
.p2align 2
_page_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_62_9999
    bl ___vir_stack_overflow
LBB_62_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_62_0:
    mov x23, x0
    movz x19, #0
    bl _rt_page_size
    mov x24, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_62_3
    b LBB_62_4
LBB_62_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_62_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_62_3:
    add x23, x23, x24
    sub x23, x23, #1
    sdiv x23, x23, x24
    mul x23, x23, x24
    movz x19, #0
    mov x0, x23
    movz x1, #3
    bl _vm_alloc
    mov x25, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_62_5
    b LBB_62_6
LBB_62_4:
    mov x20, x22
    b LBB_62_2
LBB_62_5:
    mov x23, x25
    movz x10, #0
    cmp x25, x10
    cset x22, lt
    cmp x22, #0
    b.ne LBB_62_7
    b LBB_62_8
LBB_62_6:
    mov x20, x24
    b LBB_62_2
LBB_62_7:
    movz x21, #0
    b LBB_62_1
LBB_62_8:
    mov x21, x23
    b LBB_62_1
LBB_62_9:
LBB_62_10:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _page_free
.p2align 2
_page_free:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_63_9999
    bl ___vir_stack_overflow
LBB_63_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_63_0:
    mov x22, x0
    mov x23, x1
    movz x19, #0
    bl _rt_page_size
    mov x24, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_63_3
    b LBB_63_4
LBB_63_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_63_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_63_3:
    add x23, x23, x24
    sub x23, x23, #1
    sdiv x23, x23, x24
    mul x23, x23, x24
    movz x19, #0
    mov x0, x22
    mov x1, x23
    bl _vm_free
    mov x22, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_63_1
    b LBB_63_6
LBB_63_4:
    mov x20, x21
    b LBB_63_2
LBB_63_5:
LBB_63_6:
    mov x20, x22
    b LBB_63_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _arena_new
.p2align 2
_arena_new:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_64_9999
    bl ___vir_stack_overflow
LBB_64_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_64_0:
    mov x22, x0
    movz x10, #0
    movk x10, #16, lsl #16
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_64_3
    b LBB_64_4
LBB_64_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_64_2:
    mov x19, x23
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_64_3:
    movz x22, #0
    movk x22, #16, lsl #16
    b LBB_64_4
LBB_64_4:
    movz x19, #0
    mov x0, x22
    bl _page_alloc
    mov x24, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_64_5
    b LBB_64_6
LBB_64_5:
    mov x20, x24
    movz x10, #0
    cmp x24, x10
    cset x24, eq
    cmp x24, #0
    b.ne LBB_64_7
    b LBB_64_8
LBB_64_6:
    mov x23, x25
    b LBB_64_2
LBB_64_7:
    movz x0, #32
    cmp x0, #0
    b.eq LBB_64_12
    b.lt LBB_64_11
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_64_11
    ldr x23, [x28]
    add x17, x23, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_64_11
    movz x11, #1
    stp x10, x11, [x23, #0]
    str x17, [x28]
    add x23, x23, #16
    b LBB_64_13
LBB_64_11:
    bl _rt_alloc
    mov x23, x0
    b LBB_64_13
LBB_64_12:
    ldr x23, [x28]
LBB_64_13:
    mov x0, x23
    mov x23, x0
    mov x0, x23
    movz x1, #0
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x23
    movz x1, #8
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x23
    movz x1, #16
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x21, x23
    b LBB_64_1
LBB_64_8:
    movz x0, #32
    cmp x0, #0
    b.eq LBB_64_15
    b.lt LBB_64_14
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_64_14
    ldr x23, [x28]
    add x17, x23, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_64_14
    movz x11, #1
    stp x10, x11, [x23, #0]
    str x17, [x28]
    add x23, x23, #16
    b LBB_64_16
LBB_64_14:
    bl _rt_alloc
    mov x23, x0
    b LBB_64_16
LBB_64_15:
    ldr x23, [x28]
LBB_64_16:
    mov x0, x23
    mov x23, x0
    mov x0, x23
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    mov x0, x23
    movz x1, #8
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    mov x0, x23
    movz x1, #16
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x21, x23
    b LBB_64_1
LBB_64_9:
LBB_64_10:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _arena_alloc
.p2align 2
_arena_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_65_9999
    bl ___vir_stack_overflow
LBB_65_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_65_0:
    mov x26, x0
    mov x25, x1
    movz x10, #0
    cmp x25, x10
    cset x21, le
    add x24, x26, #16
    ldr x20, [x24]
    movz x10, #0
    cmp x20, x10
    cset x20, lt
    orr x21, x21, x20
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x25, x10
    cset x20, gt
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_65_3
    b LBB_65_4
LBB_65_1:
    movz x19, #0
    mov x0, x23
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_65_2:
LBB_65_3:
    movz x23, #0
    b LBB_65_1
LBB_65_4:
    add x20, x25, #16
    sub x21, x20, #1
    movz x0, #15
    mvn x0, x0
    mov x20, x0
    and x22, x21, x20
    str x22, [fp, #-88]
    cmp x22, x25
    cset x21, lt
    ldr x20, [x24]
    movz x9, #65535
    movk x9, #65535, lsl #16
    movk x9, #65535, lsl #32
    movk x9, #32767, lsl #48
    sub x27, x9, x22
    cmp x20, x27
    cset x27, gt
    orr x21, x21, x27
    add x20, x20, x22
    add x22, x26, #8
    ldr x22, [x22]
    cmp x20, x22
    cset x20, gt
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_65_6
    b LBB_65_7
LBB_65_5:
LBB_65_6:
    movz x23, #0
    b LBB_65_1
LBB_65_7:
    ldr x21, [x26]
    ldr x20, [x24]
    add x23, x21, x20
    ldr x10, [fp, #-88]
    add x20, x20, x10
    str x20, [x24]
    b LBB_65_1
LBB_65_8:
LBB_65_9:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _arena_reset
.p2align 2
_arena_reset:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_66_9999
    bl ___vir_stack_overflow
LBB_66_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_66_0:
    mov x21, x0
    add x20, x21, #16
    movz x9, #0
    str x9, [x20]
    mov x0, x21
    movz x19, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_66_1:
LBB_66_2:
LBB_66_3:

.globl _arena_destroy
.p2align 2
_arena_destroy:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_67_9999
    bl ___vir_stack_overflow
LBB_67_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_67_0:
    mov x21, x0
    ldr x20, [x21]
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_67_3
    b LBB_67_1
LBB_67_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_67_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_67_3:
    ldr x22, [x21]
    add x21, x21, #8
    ldr x21, [x21]
    movz x19, #0
    mov x0, x22
    mov x1, x21
    bl _page_free
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_67_1
    b LBB_67_6
LBB_67_4:
LBB_67_5:
LBB_67_6:
    mov x20, x21
    b LBB_67_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _heap_is_thread_safe
.p2align 2
_heap_is_thread_safe:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_68_9999
    bl ___vir_stack_overflow
LBB_68_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_68_0:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_68_1:
LBB_68_2:
LBB_68_3:

.globl _heap_get_inspect_count
.p2align 2
_heap_get_inspect_count:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_69_9999
    bl ___vir_stack_overflow
LBB_69_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_69_0:
    ldr x20, [x28, #72]
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_69_1:
LBB_69_2:
LBB_69_3:

.globl _heap_reset_inspect_count
.p2align 2
_heap_reset_inspect_count:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_70_9999
    bl ___vir_stack_overflow
LBB_70_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_70_0:
    movz x10, #0
    str x10, [x28, #72]
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_70_1:
LBB_70_2:

.globl _get_fl_bitmap
.p2align 2
_get_fl_bitmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_71_9999
    bl ___vir_stack_overflow
LBB_71_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_71_0:
    ldr x20, [x28, #48]
    mov x0, x20
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_71_1:
LBB_71_2:
LBB_71_3:

.globl _set_fl_bitmap
.p2align 2
_set_fl_bitmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_72_9999
    bl ___vir_stack_overflow
LBB_72_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_72_0:
    mov x21, x0
    ldr x20, [x28, #48]
    mov x0, x20
    movz x1, #0
    mov x2, x21
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_72_1:
LBB_72_2:

.globl _get_sl_bitmap
.p2align 2
_get_sl_bitmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_73_9999
    bl ___vir_stack_overflow
LBB_73_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_73_0:
    mov x20, x0
    ldr x21, [x28, #48]
    movz x10, #3
    lsl x20, x20, x10
    movz x9, #8
    add x20, x9, x20
    mov x0, x21
    mov x1, x20
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_73_1:
LBB_73_2:
LBB_73_3:

.globl _set_sl_bitmap
.p2align 2
_set_sl_bitmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_74_9999
    bl ___vir_stack_overflow
LBB_74_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_74_0:
    mov x20, x0
    mov x22, x1
    ldr x21, [x28, #48]
    movz x10, #3
    lsl x20, x20, x10
    movz x9, #8
    add x20, x9, x20
    mov x0, x21
    mov x1, x20
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_74_1:
LBB_74_2:

.globl _get_bin_head
.p2align 2
_get_bin_head:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_75_9999
    bl ___vir_stack_overflow
LBB_75_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_75_0:
    mov x20, x0
    ldr x21, [x28, #48]
    movz x10, #3
    lsl x20, x20, x10
    movz x9, #256
    add x20, x9, x20
    mov x0, x21
    mov x1, x20
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_75_1:
LBB_75_2:
LBB_75_3:

.globl _set_bin_head
.p2align 2
_set_bin_head:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_76_9999
    bl ___vir_stack_overflow
LBB_76_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_76_0:
    mov x20, x0
    mov x22, x1
    ldr x21, [x28, #48]
    movz x10, #3
    lsl x20, x20, x10
    movz x9, #256
    add x20, x9, x20
    mov x0, x21
    mov x1, x20
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_76_1:
LBB_76_2:

.globl _tlsf_seg_count
.p2align 2
_tlsf_seg_count:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_77_9999
    bl ___vir_stack_overflow
LBB_77_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_77_0:
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_77_3
    b LBB_77_4
LBB_77_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_77_2:
LBB_77_3:
    movz x21, #0
    b LBB_77_1
LBB_77_4:
    ldr x20, [x28, #48]
    mov x0, x20
    movz x1, #3840
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    mov x21, x20
    b LBB_77_1
LBB_77_5:
LBB_77_6:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_seg_add
.p2align 2
_tlsf_seg_add:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_78_9999
    bl ___vir_stack_overflow
LBB_78_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_78_0:
    str x0, [fp, #-88]
    str x1, [fp, #-96]
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_78_1
    b LBB_78_4
LBB_78_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_78_2:
    mov x19, x25
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_78_3:
LBB_78_4:
    movz x19, #0
    bl _tlsf_seg_count
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_78_6
    b LBB_78_7
LBB_78_5:
LBB_78_6:
    mov x24, x22
    ldr x20, [x28, #64]
    cmp x22, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_78_8
    b LBB_78_9
LBB_78_7:
    mov x25, x21
    b LBB_78_2
LBB_78_8:
    ldr x20, [x28, #64]
    movz x10, #1
    lsl x23, x20, x10
    movz x10, #2048
    cmp x23, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_78_10
    b LBB_78_11
LBB_78_9:
    mov x22, x24
    b LBB_78_25
LBB_78_10:
    movz x23, #2048
    b LBB_78_11
LBB_78_11:
    movz x10, #4
    lsl x20, x23, x10
    movz x19, #0
    mov x0, x20
    bl _page_alloc
    mov x26, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_78_12
    b LBB_78_13
LBB_78_12:
    mov x21, x26
    movz x10, #0
    cmp x26, x10
    cset x26, eq
    cmp x26, #0
    b.ne LBB_78_14
    b LBB_78_15
LBB_78_13:
    mov x25, x20
    b LBB_78_2
LBB_78_14:
    movz x19, #0
    movz x0, #137
    bl _sys_exit
    mov x20, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_78_15
    b LBB_78_17
LBB_78_15:
    movz x20, #0
    b LBB_78_18
LBB_78_16:
LBB_78_17:
    mov x25, x26
    b LBB_78_2
LBB_78_18:
    cmp x20, x24
    cset x26, lt
    cmp x26, #0
    b.eq LBB_78_20
    b LBB_78_19
LBB_78_19:
    movz x10, #4
    lsl x26, x20, x10
    ldr x27, [x28, #56]
    mov x0, x27
    mov x1, x26
    add x9, x0, x1
    ldr x0, [x9]
    mov x27, x0
    mov x0, x21
    mov x1, x26
    mov x2, x27
    add x9, x0, x1
    str x2, [x9]
    add x26, x26, #8
    ldr x27, [x28, #56]
    mov x0, x27
    mov x1, x26
    add x9, x0, x1
    ldr x0, [x9]
    mov x27, x0
    mov x0, x21
    mov x1, x26
    mov x2, x27
    add x9, x0, x1
    str x2, [x9]
    add x20, x20, #1
    b LBB_78_18
LBB_78_20:
    ldr x20, [x28, #56]
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_78_21
    b LBB_78_22
LBB_78_21:
    ldr x20, [x28, #56]
    ldr x26, [x28, #64]
    movz x10, #4
    lsl x26, x26, x10
    movz x19, #0
    mov x0, x20
    mov x1, x26
    bl _page_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_78_22
    b LBB_78_24
LBB_78_22:
    str x21, [x28, #56]
    str x23, [x28, #64]
    b LBB_78_9
LBB_78_23:
LBB_78_24:
    mov x25, x20
    b LBB_78_2
LBB_78_25:
    movz x10, #0
    cmp x22, x10
    cset x20, gt
    cmp x20, #0
    b.eq LBB_78_27
    b LBB_78_26
LBB_78_26:
    sub x23, x22, #1
    movz x10, #4
    lsl x25, x23, x10
    mov x21, x25
    ldr x20, [x28, #56]
    mov x0, x20
    mov x1, x25
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    ldr x10, [fp, #-88]
    cmp x20, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_78_27
    b LBB_78_29
LBB_78_27:
    ldr x20, [x28, #56]
    movz x10, #4
    lsl x25, x22, x10
    mov x0, x20
    mov x1, x25
    ldr x2, [fp, #-88]
    add x9, x0, x1
    str x2, [x9]
    ldr x20, [x28, #56]
    add x25, x25, #8
    mov x0, x20
    mov x1, x25
    ldr x2, [fp, #-96]
    add x9, x0, x1
    str x2, [x9]
    ldr x25, [x28, #48]
    add x20, x24, #1
    mov x0, x25
    movz x1, #3840
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    b LBB_78_1
LBB_78_28:
LBB_78_29:
    ldr x26, [x28, #56]
    movz x10, #4
    lsl x20, x22, x10
    ldr x25, [x28, #56]
    mov x0, x25
    mov x1, x21
    add x9, x0, x1
    ldr x0, [x9]
    mov x25, x0
    mov x0, x26
    mov x1, x20
    mov x2, x25
    add x9, x0, x1
    str x2, [x9]
    ldr x26, [x28, #56]
    add x25, x20, #8
    ldr x20, [x28, #56]
    add x21, x21, #8
    mov x0, x20
    mov x1, x21
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    mov x0, x26
    mov x1, x25
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    mov x22, x23
    b LBB_78_25
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_seg_find
.p2align 2
_tlsf_seg_find:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_79_9999
    bl ___vir_stack_overflow
LBB_79_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_79_0:
    mov x27, x0
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_79_3
    b LBB_79_4
LBB_79_1:
    movz x19, #0
    mov x0, x26
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_79_2:
    mov x19, x25
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_79_3:
    movz x26, #65535
    movk x26, #65535, lsl #16
    movk x26, #65535, lsl #32
    movk x26, #65535, lsl #48
    b LBB_79_1
LBB_79_4:
    movz x19, #0
    bl _tlsf_seg_count
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_79_6
    b LBB_79_7
LBB_79_5:
LBB_79_6:
    movz x24, #0
    b LBB_79_8
LBB_79_7:
    mov x25, x20
    b LBB_79_2
LBB_79_8:
    cmp x24, x23
    cset x20, lt
    cmp x20, #0
    b.eq LBB_79_10
    b LBB_79_9
LBB_79_9:
    sub x20, x23, x24
    movz x10, #2
    sdiv x20, x20, x10
    add x20, x24, x20
    mov x22, x20
    movz x19, #0
    mov x0, x20
    bl _tlsf_seg_base
    mov x21, x0
    str x19, [fp, #-96]
    ldr x9, [fp, #-96]
    cmp x9, #0
    b.eq LBB_79_11
    b LBB_79_12
LBB_79_10:
    sub x20, x24, #1
    str x20, [fp, #-88]
    movz x10, #0
    cmp x20, x10
    cset x20, ge
    cmp x20, #0
    b.ne LBB_79_16
    b LBB_79_17
LBB_79_11:
    cmp x27, x21
    cset x20, lt
    cmp x20, #0
    b.ne LBB_79_13
    b LBB_79_14
LBB_79_12:
    ldr x25, [fp, #-96]
    b LBB_79_2
LBB_79_13:
    mov x20, x24
    mov x21, x22
    b LBB_79_15
LBB_79_14:
    add x20, x22, #1
    mov x21, x23
    b LBB_79_15
LBB_79_15:
    mov x24, x20
    mov x23, x21
    b LBB_79_8
LBB_79_16:
    movz x19, #0
    ldr x0, [fp, #-88]
    bl _tlsf_seg_base
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_79_18
    b LBB_79_19
LBB_79_17:
    movz x26, #65535
    movk x26, #65535, lsl #16
    movk x26, #65535, lsl #32
    movk x26, #65535, lsl #48
    b LBB_79_1
LBB_79_18:
    movz x19, #0
    ldr x0, [fp, #-88]
    bl _tlsf_seg_size
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_79_20
    b LBB_79_21
LBB_79_19:
    mov x25, x20
    b LBB_79_2
LBB_79_20:
    cmp x27, x23
    cset x20, ge
    add x24, x27, #32
    add x22, x23, x22
    cmp x24, x22
    cset x22, le
    and x20, x20, x22
    cmp x20, #0
    b.ne LBB_79_22
    b LBB_79_17
LBB_79_21:
    mov x25, x21
    b LBB_79_2
LBB_79_22:
    ldr x26, [fp, #-88]
    b LBB_79_1
LBB_79_23:
LBB_79_24:
LBB_79_25:
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_seg_base
.p2align 2
_tlsf_seg_base:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_80_9999
    bl ___vir_stack_overflow
LBB_80_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_80_0:
    mov x23, x0
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_80_3
    b LBB_80_4
LBB_80_1:
    movz x19, #0
    mov x0, x22
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_80_2:
LBB_80_3:
    movz x22, #0
    b LBB_80_1
LBB_80_4:
    ldr x21, [x28, #56]
    movz x10, #4
    lsl x20, x23, x10
    mov x0, x21
    mov x1, x20
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    mov x22, x20
    b LBB_80_1
LBB_80_5:
LBB_80_6:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_seg_size
.p2align 2
_tlsf_seg_size:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_81_9999
    bl ___vir_stack_overflow
LBB_81_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_81_0:
    mov x20, x0
    ldr x21, [x28, #48]
    movz x10, #0
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_81_3
    b LBB_81_4
LBB_81_1:
    movz x19, #0
    mov x0, x23
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_81_2:
LBB_81_3:
    movz x23, #0
    b LBB_81_1
LBB_81_4:
    ldr x22, [x28, #56]
    movz x10, #4
    lsl x21, x20, x10
    add x21, x21, #8
    mov x0, x22
    mov x1, x21
    add x9, x0, x1
    ldr x0, [x9]
    mov x21, x0
    mov x23, x21
    b LBB_81_1
LBB_81_5:
LBB_81_6:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_count
.p2align 2
_tlsf_direct_count:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_82_9999
    bl ___vir_stack_overflow
LBB_82_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_82_0:
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_82_3
    b LBB_82_4
LBB_82_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_82_2:
LBB_82_3:
    movz x21, #0
    b LBB_82_1
LBB_82_4:
    ldr x20, [x28, #48]
    mov x0, x20
    movz x1, #36616
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    mov x21, x20
    b LBB_82_1
LBB_82_5:
LBB_82_6:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_dm_hash_slot
.p2align 2
_tlsf_dm_hash_slot:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_83_9999
    bl ___vir_stack_overflow
LBB_83_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_83_0:
    mov x20, x0
    movz x10, #20
    lsr x20, x20, x10
    movz x10, #511
    and x0, x20, x10
    movz x19, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_83_1:
LBB_83_2:
LBB_83_3:

.globl _tlsf_direct_hash_find
.p2align 2
_tlsf_direct_hash_find:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_84_9999
    bl ___vir_stack_overflow
LBB_84_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_84_0:
    mov x23, x0
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_84_3
    b LBB_84_4
LBB_84_1:
    movz x19, #0
    mov x0, x22
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_84_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_84_3:
    movz x22, #65535
    movk x22, #65535, lsl #16
    movk x22, #65535, lsl #32
    movk x22, #65535, lsl #48
    b LBB_84_1
LBB_84_4:
    movz x19, #0
    mov x0, x23
    bl _tlsf_dm_hash_slot
    mov x21, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_84_6
    b LBB_84_7
LBB_84_5:
LBB_84_6:
    movz x20, #0
    b LBB_84_8
LBB_84_7:
    mov x24, x25
    b LBB_84_2
LBB_84_8:
    movz x10, #512
    cmp x20, x10
    cset x24, lt
    cmp x24, #0
    b.eq LBB_84_10
    b LBB_84_9
LBB_84_9:
    movz x10, #4
    lsl x24, x21, x10
    movz x9, #44816
    add x26, x9, x24
    mov x24, x26
    ldr x25, [x28, #48]
    mov x0, x25
    mov x1, x26
    add x9, x0, x1
    ldr x0, [x9]
    mov x26, x0
    mov x25, x26
    movz x10, #0
    cmp x26, x10
    cset x26, eq
    cmp x26, #0
    b.ne LBB_84_11
    b LBB_84_12
LBB_84_10:
    movz x22, #65535
    movk x22, #65535, lsl #16
    movk x22, #65535, lsl #32
    movk x22, #65535, lsl #48
    b LBB_84_1
LBB_84_11:
    movz x22, #65535
    movk x22, #65535, lsl #16
    movk x22, #65535, lsl #32
    movk x22, #65535, lsl #48
    b LBB_84_1
LBB_84_12:
    cmp x25, x23
    cset x26, eq
    cmp x26, #0
    b.ne LBB_84_14
    b LBB_84_15
LBB_84_13:
LBB_84_14:
    ldr x25, [x28, #48]
    add x24, x24, #8
    mov x0, x25
    mov x1, x24
    add x9, x0, x1
    ldr x0, [x9]
    mov x24, x0
    mov x22, x24
    b LBB_84_1
LBB_84_15:
    add x24, x21, #1
    movz x10, #511
    and x21, x24, x10
    add x20, x20, #1
    b LBB_84_8
LBB_84_16:
LBB_84_17:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_hash_insert
.p2align 2
_tlsf_direct_hash_insert:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_85_9999
    bl ___vir_stack_overflow
LBB_85_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_85_0:
    mov x23, x0
    mov x22, x1
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_85_1
    b LBB_85_4
LBB_85_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_85_2:
    mov x19, x24
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_85_3:
LBB_85_4:
    movz x19, #0
    mov x0, x23
    bl _tlsf_dm_hash_slot
    mov x21, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_85_6
    b LBB_85_7
LBB_85_5:
LBB_85_6:
    movz x20, #0
    b LBB_85_8
LBB_85_7:
    mov x24, x25
    b LBB_85_2
LBB_85_8:
    movz x10, #512
    cmp x20, x10
    cset x24, lt
    cmp x24, #0
    b.eq LBB_85_1
    b LBB_85_9
LBB_85_9:
    movz x10, #4
    lsl x24, x21, x10
    movz x9, #44816
    add x26, x9, x24
    mov x24, x26
    ldr x25, [x28, #48]
    mov x0, x25
    mov x1, x26
    add x9, x0, x1
    ldr x0, [x9]
    mov x25, x0
    movz x10, #0
    cmp x25, x10
    cset x26, eq
    cmp x25, x23
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_85_11
    b LBB_85_12
LBB_85_10:
LBB_85_11:
    ldr x25, [x28, #48]
    mov x0, x25
    mov x1, x24
    mov x2, x23
    add x9, x0, x1
    str x2, [x9]
    ldr x25, [x28, #48]
    add x24, x24, #8
    mov x0, x25
    mov x1, x24
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    b LBB_85_1
LBB_85_12:
    add x24, x21, #1
    movz x10, #511
    and x21, x24, x10
    add x20, x20, #1
    b LBB_85_8
LBB_85_13:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_hash_remove
.p2align 2
_tlsf_direct_hash_remove:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_86_9999
    bl ___vir_stack_overflow
LBB_86_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_86_0:
    mov x26, x0
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_86_1
    b LBB_86_4
LBB_86_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_86_2:
    ldr x19, [fp, #-104]
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_86_3:
LBB_86_4:
    movz x19, #0
    mov x0, x26
    bl _tlsf_dm_hash_slot
    mov x25, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_86_6
    b LBB_86_7
LBB_86_5:
LBB_86_6:
    movz x24, #0
    b LBB_86_8
LBB_86_7:
    str x20, [fp, #-104]
    b LBB_86_2
LBB_86_8:
    movz x10, #512
    cmp x24, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_86_1
    b LBB_86_9
LBB_86_9:
    movz x10, #4
    lsl x20, x25, x10
    movz x9, #44816
    add x22, x9, x20
    mov x20, x22
    ldr x21, [x28, #48]
    mov x0, x21
    mov x1, x22
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    mov x21, x22
    movz x10, #0
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_86_1
    b LBB_86_12
LBB_86_10:
LBB_86_11:
LBB_86_12:
    cmp x21, x26
    cset x22, eq
    cmp x22, #0
    b.ne LBB_86_14
    b LBB_86_15
LBB_86_13:
LBB_86_14:
    ldr x21, [x28, #48]
    mov x0, x21
    mov x1, x20
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    ldr x21, [x28, #48]
    add x20, x20, #8
    mov x0, x21
    mov x1, x20
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    add x20, x25, #1
    movz x10, #511
    and x23, x20, x10
    movz x22, #0
    b LBB_86_16
LBB_86_15:
    add x20, x25, #1
    movz x10, #511
    and x25, x20, x10
    add x24, x24, #1
    b LBB_86_8
LBB_86_16:
    movz x10, #511
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_86_1
    b LBB_86_17
LBB_86_17:
    movz x10, #4
    lsl x20, x23, x10
    movz x9, #44816
    add x27, x9, x20
    mov x21, x27
    ldr x20, [x28, #48]
    mov x0, x20
    mov x1, x27
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    str x20, [fp, #-96]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_86_1
    b LBB_86_20
LBB_86_18:
LBB_86_19:
LBB_86_20:
    ldr x27, [x28, #48]
    add x20, x21, #8
    mov x0, x27
    mov x1, x20
    add x9, x0, x1
    ldr x0, [x9]
    str x0, [fp, #-88]
    ldr x27, [x28, #48]
    mov x0, x27
    mov x1, x21
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    ldr x27, [x28, #48]
    mov x0, x27
    mov x1, x20
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    ldr x0, [fp, #-96]
    ldr x1, [fp, #-88]
    bl _tlsf_direct_hash_insert
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_86_22
    b LBB_86_23
LBB_86_21:
LBB_86_22:
    add x21, x23, #1
    movz x10, #511
    and x23, x21, x10
    add x22, x22, #1
    b LBB_86_16
LBB_86_23:
    str x20, [fp, #-104]
    b LBB_86_2
LBB_86_24:
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_add
.p2align 2
_tlsf_direct_add:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_87_9999
    bl ___vir_stack_overflow
LBB_87_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_87_0:
    mov x22, x0
    mov x23, x1
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_87_1
    b LBB_87_4
LBB_87_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_87_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_87_3:
LBB_87_4:
    ldr x21, [x28, #48]
    mov x0, x21
    movz x1, #36616
    add x9, x0, x1
    ldr x0, [x9]
    mov x24, x0
    mov x21, x24
    movz x10, #512
    cmp x24, x10
    cset x24, lt
    cmp x24, #0
    b.ne LBB_87_6
    b LBB_87_7
LBB_87_5:
LBB_87_6:
    movz x10, #4
    lsl x24, x21, x10
    movz x9, #36624
    add x26, x9, x24
    ldr x24, [x28, #48]
    mov x0, x24
    mov x1, x26
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    ldr x25, [x28, #48]
    add x24, x26, #8
    mov x0, x25
    mov x1, x24
    mov x2, x23
    add x9, x0, x1
    str x2, [x9]
    ldr x24, [x28, #48]
    add x23, x21, #1
    mov x0, x24
    movz x1, #36616
    mov x2, x23
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x22
    mov x1, x21
    bl _tlsf_direct_hash_insert
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_87_1
    b LBB_87_10
LBB_87_7:
    movz x19, #0
    movz x0, #134
    bl _sys_exit
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_87_1
    b LBB_87_12
LBB_87_8:
LBB_87_9:
LBB_87_10:
    mov x20, x22
    b LBB_87_2
LBB_87_11:
LBB_87_12:
    mov x20, x21
    b LBB_87_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_find
.p2align 2
_tlsf_direct_find:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_88_9999
    bl ___vir_stack_overflow
LBB_88_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_88_0:
    mov x20, x0
    movz x19, #0
    mov x0, x20
    bl _tlsf_direct_hash_find
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_88_3
    b LBB_88_4
LBB_88_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_88_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_88_3:
    mov x21, x23
    b LBB_88_1
LBB_88_4:
    mov x20, x22
    b LBB_88_2
LBB_88_5:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_remove
.p2align 2
_tlsf_direct_remove:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_89_9999
    bl ___vir_stack_overflow
LBB_89_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_89_0:
    str x0, [fp, #-96]
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_89_1
    b LBB_89_4
LBB_89_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_89_2:
    mov x19, x26
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_89_3:
LBB_89_4:
    movz x19, #0
    ldr x0, [fp, #-96]
    bl _tlsf_direct_find
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_89_6
    b LBB_89_7
LBB_89_5:
LBB_89_6:
    mov x25, x20
    movz x10, #0
    cmp x20, x10
    cset x20, ge
    cmp x20, #0
    b.ne LBB_89_8
    b LBB_89_9
LBB_89_7:
    mov x26, x21
    b LBB_89_2
LBB_89_8:
    ldr x20, [x28, #48]
    mov x0, x20
    movz x1, #36616
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    sub x20, x20, #1
    mov x24, x20
    cmp x25, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_89_10
    b LBB_89_11
LBB_89_9:
    movz x19, #0
    ldr x0, [fp, #-96]
    bl _tlsf_direct_hash_remove
    mov x20, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_89_1
    b LBB_89_15
LBB_89_10:
    movz x10, #4
    lsl x20, x24, x10
    movz x9, #36624
    add x27, x9, x20
    movz x10, #4
    lsl x20, x25, x10
    movz x9, #36624
    add x20, x9, x20
    ldr x21, [x28, #48]
    mov x0, x21
    mov x1, x27
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    ldr x21, [x28, #48]
    mov x0, x21
    mov x1, x20
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    ldr x10, [x28, #48]
    str x10, [fp, #-88]
    add x21, x20, #8
    ldr x20, [x28, #48]
    add x27, x27, #8
    mov x0, x20
    mov x1, x27
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    ldr x0, [fp, #-88]
    mov x1, x21
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x22
    mov x1, x25
    bl _tlsf_direct_hash_insert
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_89_11
    b LBB_89_13
LBB_89_11:
    ldr x20, [x28, #48]
    mov x0, x20
    movz x1, #36616
    mov x2, x24
    add x9, x0, x1
    str x2, [x9]
    b LBB_89_9
LBB_89_12:
LBB_89_13:
    mov x26, x21
    b LBB_89_2
LBB_89_14:
LBB_89_15:
    mov x26, x23
    b LBB_89_2
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_fls
.p2align 2
_tlsf_fls:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_90_9999
    bl ___vir_stack_overflow
LBB_90_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_90_0:
    mov x25, x0
    movz x10, #0
    cmp x25, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_90_3
    b LBB_90_4
LBB_90_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_90_2:
LBB_90_3:
    movz x20, #65535
    movk x20, #65535, lsl #16
    movk x20, #65535, lsl #32
    movk x20, #65535, lsl #48
    b LBB_90_1
LBB_90_4:
    mov x22, x25
    movz x10, #32
    lsr x21, x25, x10
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_90_6
    movz x23, #0
    mov x24, x25
    b LBB_90_7
LBB_90_5:
LBB_90_6:
    movz x10, #32
    lsr x24, x22, x10
    movz x23, #32
    b LBB_90_7
LBB_90_7:
    movz x10, #16
    lsr x22, x24, x10
    movz x10, #0
    cmp x22, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_90_8
    mov x25, x23
    b LBB_90_9
LBB_90_8:
    add x25, x23, #16
    mov x24, x22
    b LBB_90_9
LBB_90_9:
    movz x10, #8
    lsr x22, x24, x10
    movz x10, #0
    cmp x22, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_90_10
    mov x23, x25
    b LBB_90_11
LBB_90_10:
    add x23, x25, #8
    mov x24, x22
    b LBB_90_11
LBB_90_11:
    movz x10, #4
    lsr x22, x24, x10
    movz x10, #0
    cmp x22, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_90_12
    mov x25, x23
    b LBB_90_13
LBB_90_12:
    add x25, x23, #4
    mov x24, x22
    b LBB_90_13
LBB_90_13:
    movz x10, #2
    lsr x23, x24, x10
    movz x10, #0
    cmp x23, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_90_14
    mov x22, x25
    mov x21, x24
    b LBB_90_15
LBB_90_14:
    add x22, x25, #2
    mov x21, x23
    b LBB_90_15
LBB_90_15:
    movz x10, #1
    lsr x21, x21, x10
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_90_16
    mov x20, x22
    b LBB_90_17
LBB_90_16:
    add x20, x22, #1
    b LBB_90_17
LBB_90_17:
    b LBB_90_1
LBB_90_18:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_ffs
.p2align 2
_tlsf_ffs:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_91_9999
    bl ___vir_stack_overflow
LBB_91_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_91_0:
    mov x24, x0
    movz x10, #0
    cmp x24, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_91_3
    b LBB_91_4
LBB_91_1:
    movz x19, #0
    mov x0, x23
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_91_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_91_3:
    movz x23, #65535
    movk x23, #65535, lsl #16
    movk x23, #65535, lsl #32
    movk x23, #65535, lsl #48
    b LBB_91_1
LBB_91_4:
    movz x9, #0
    sub x21, x9, x24
    and x21, x24, x21
    movz x19, #0
    mov x0, x21
    bl _tlsf_fls
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_91_6
    b LBB_91_7
LBB_91_5:
LBB_91_6:
    mov x23, x22
    b LBB_91_1
LBB_91_7:
    mov x20, x21
    b LBB_91_2
LBB_91_8:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_mapping_bin
.p2align 2
_tlsf_mapping_bin:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_92_9999
    bl ___vir_stack_overflow
LBB_92_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_92_0:
    mov x21, x0
    movz x10, #32
    cmp x21, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_92_3
    b LBB_92_4
LBB_92_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_92_2:
    mov x19, x22
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_92_3:
    movz x21, #32
    b LBB_92_4
LBB_92_4:
    movz x19, #0
    mov x0, x21
    bl _tlsf_fls
    mov x25, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_92_5
    b LBB_92_6
LBB_92_5:
    movz x10, #5
    cmp x25, x10
    cset x23, lt
    cmp x23, #0
    b.ne LBB_92_7
    mov x23, x25
    b LBB_92_8
LBB_92_6:
    mov x22, x24
    b LBB_92_2
LBB_92_7:
    movz x23, #5
    b LBB_92_8
LBB_92_8:
    movz x10, #32
    cmp x23, x10
    cset x22, gt
    cmp x22, #0
    b.ne LBB_92_9
    mov x22, x23
    b LBB_92_10
LBB_92_9:
    movz x22, #32
    b LBB_92_10
LBB_92_10:
    sub x23, x22, #5
    sub x22, x22, #4
    lsr x21, x21, x22
    movz x10, #15
    and x22, x21, x10
    movz x10, #4
    lsl x21, x23, x10
    add x21, x21, x22
    mov x20, x21
    b LBB_92_1
LBB_92_11:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_search_suitable_bin
.p2align 2
_tlsf_search_suitable_bin:
    ldr x9, [x28, #32760]
    add x9, x9, #272
    cmp sp, x9
    b.hi LBB_93_9999
    bl ___vir_stack_overflow
LBB_93_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #192
LBB_93_0:
    mov x27, x0
    movz x10, #32
    cmp x27, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_93_3
    b LBB_93_4
LBB_93_1:
    movz x19, #0
    mov x0, x26
    add sp, sp, #192
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_93_2:
    mov x19, x25
    movz x0, #0
    add sp, sp, #192
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_93_3:
    movz x27, #32
    b LBB_93_4
LBB_93_4:
    movz x19, #0
    mov x0, x27
    bl _tlsf_fls
    mov x24, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_93_5
    b LBB_93_6
LBB_93_5:
    movz x10, #5
    cmp x24, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_93_7
    b LBB_93_8
LBB_93_6:
    mov x25, x21
    b LBB_93_2
LBB_93_7:
    movz x24, #5
    b LBB_93_8
LBB_93_8:
    sub x23, x24, #4
    movz x9, #1
    lsl x20, x9, x23
    sub x20, x20, #1
    add x20, x27, x20
    str x20, [fp, #-160]
    movz x19, #0
    mov x0, x20
    bl _tlsf_fls
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_93_9
    b LBB_93_10
LBB_93_9:
    movz x10, #5
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_93_11
    b LBB_93_12
LBB_93_10:
    mov x25, x21
    b LBB_93_2
LBB_93_11:
    movz x22, #5
    b LBB_93_12
LBB_93_12:
    movz x10, #32
    cmp x22, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_93_13
    mov x21, x22
    b LBB_93_14
LBB_93_13:
    movz x21, #32
    b LBB_93_14
LBB_93_14:
    sub x20, x21, #5
    mov x22, x20
    sub x21, x21, #4
    ldr x9, [fp, #-160]
    lsr x21, x9, x21
    movz x10, #15
    and x21, x21, x10
    str x21, [fp, #-136]
    ldr x21, [x28, #72]
    add x21, x21, #1
    str x21, [x28, #72]
    movz x19, #0
    mov x0, x20
    bl _get_sl_bitmap
    str x0, [fp, #-104]
    mov x21, x19
    cmp x21, #0
    b.eq LBB_93_15
    b LBB_93_16
LBB_93_15:
    movz x9, #65535
    movk x9, #65535, lsl #16
    movk x9, #65535, lsl #32
    movk x9, #65535, lsl #48
    ldr x10, [fp, #-136]
    lsl x20, x9, x10
    ldr x9, [fp, #-104]
    and x20, x9, x20
    str x20, [fp, #-120]
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_93_17
    b LBB_93_18
LBB_93_16:
    mov x25, x21
    b LBB_93_2
LBB_93_17:
    movz x19, #0
    ldr x0, [fp, #-120]
    bl _tlsf_ffs
    str x0, [fp, #-152]
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_93_19
    b LBB_93_20
LBB_93_18:
    ldr x20, [x28, #72]
    add x20, x20, #1
    str x20, [x28, #72]
    add x21, x22, #1
    movz x10, #28
    cmp x21, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_93_22
    b LBB_93_23
LBB_93_19:
    movz x10, #4
    lsl x20, x22, x10
    ldr x10, [fp, #-152]
    add x26, x20, x10
    b LBB_93_1
LBB_93_20:
    ldr x25, [fp, #-88]
    b LBB_93_2
LBB_93_21:
LBB_93_22:
    movz x19, #0
    bl _get_fl_bitmap
    str x0, [fp, #-176]
    str x19, [fp, #-128]
    ldr x9, [fp, #-128]
    cmp x9, #0
    b.eq LBB_93_24
    b LBB_93_25
LBB_93_23:
    sub x22, x24, #5
    lsr x20, x27, x23
    movz x10, #15
    and x20, x20, x10
    movz x10, #4
    lsl x22, x22, x10
    add x20, x22, x20
    str x20, [fp, #-184]
    movz x19, #0
    mov x0, x20
    bl _get_bin_head
    mov x20, x0
    str x19, [fp, #-168]
    ldr x9, [fp, #-168]
    cmp x9, #0
    b.eq LBB_93_35
    b LBB_93_36
LBB_93_24:
    movz x9, #65535
    movk x9, #65535, lsl #16
    movk x9, #65535, lsl #32
    movk x9, #65535, lsl #48
    lsl x21, x9, x21
    ldr x9, [fp, #-176]
    and x22, x9, x21
    mov x21, x22
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    cmp x22, #0
    b.ne LBB_93_26
    b LBB_93_23
LBB_93_25:
    ldr x25, [fp, #-128]
    b LBB_93_2
LBB_93_26:
    movz x19, #0
    mov x0, x21
    bl _tlsf_ffs
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_93_28
    b LBB_93_29
LBB_93_27:
LBB_93_28:
    str x21, [fp, #-144]
    movz x19, #0
    mov x0, x21
    bl _get_sl_bitmap
    str x0, [fp, #-96]
    mov x21, x19
    cmp x21, #0
    b.eq LBB_93_30
    b LBB_93_31
LBB_93_29:
    mov x25, x22
    b LBB_93_2
LBB_93_30:
    movz x19, #0
    ldr x0, [fp, #-96]
    bl _tlsf_ffs
    str x0, [fp, #-112]
    mov x22, x19
    cmp x22, #0
    b.eq LBB_93_32
    b LBB_93_33
LBB_93_31:
    mov x25, x21
    b LBB_93_2
LBB_93_32:
    ldr x9, [fp, #-144]
    movz x10, #4
    lsl x21, x9, x10
    ldr x10, [fp, #-112]
    add x26, x21, x10
    b LBB_93_1
LBB_93_33:
    mov x25, x22
    b LBB_93_2
LBB_93_34:
LBB_93_35:
    mov x21, x20
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_93_37
    b LBB_93_38
LBB_93_36:
    ldr x25, [fp, #-168]
    b LBB_93_2
LBB_93_37:
    mov x0, x21
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x21, x0
    movz x0, #15
    mvn x0, x0
    mov x20, x0
    and x20, x21, x20
    cmp x20, x27
    cset x20, ge
    cmp x20, #0
    b.ne LBB_93_39
    b LBB_93_38
LBB_93_38:
    movz x26, #65535
    movk x26, #65535, lsl #16
    movk x26, #65535, lsl #32
    movk x26, #65535, lsl #48
    b LBB_93_1
LBB_93_39:
    ldr x26, [fp, #-184]
    b LBB_93_1
LBB_93_40:
LBB_93_41:
LBB_93_42:
    movz x0, #0
    add sp, sp, #192
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_insert_block
.p2align 2
_tlsf_insert_block:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_94_9999
    bl ___vir_stack_overflow
LBB_94_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_94_0:
    mov x26, x0
    mov x0, x26
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x21, x0
    movz x0, #15
    mvn x0, x0
    mov x20, x0
    and x20, x21, x20
    movz x19, #0
    mov x0, x20
    bl _tlsf_mapping_bin
    mov x23, x0
    mov x27, x19
    cmp x27, #0
    b.eq LBB_94_3
    b LBB_94_4
LBB_94_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_94_2:
    mov x19, x21
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_94_3:
    mov x25, x23
    movz x10, #16
    sdiv x20, x23, x10
    movz x10, #15
    and x22, x23, x10
    movz x19, #0
    mov x0, x23
    bl _get_bin_head
    mov x24, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_94_5
    b LBB_94_6
LBB_94_4:
    mov x21, x27
    b LBB_94_2
LBB_94_5:
    mov x27, x24
    mov x0, x26
    movz x1, #16
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x26
    movz x1, #24
    mov x2, x24
    add x9, x0, x1
    str x2, [x9]
    movz x10, #0
    cmp x24, x10
    cset x24, ne
    cmp x24, #0
    b.ne LBB_94_7
    b LBB_94_8
LBB_94_6:
    mov x21, x23
    b LBB_94_2
LBB_94_7:
    mov x0, x27
    movz x1, #16
    mov x2, x26
    add x9, x0, x1
    str x2, [x9]
    b LBB_94_8
LBB_94_8:
    movz x19, #0
    mov x0, x25
    mov x1, x26
    bl _set_bin_head
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_94_9
    b LBB_94_10
LBB_94_9:
    movz x19, #0
    mov x0, x20
    bl _get_sl_bitmap
    mov x24, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_94_11
    b LBB_94_12
LBB_94_10:
    mov x21, x25
    b LBB_94_2
LBB_94_11:
    movz x9, #1
    lsl x22, x9, x22
    orr x22, x24, x22
    movz x19, #0
    mov x0, x20
    mov x1, x22
    bl _set_sl_bitmap
    mov x22, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_94_13
    b LBB_94_14
LBB_94_12:
    mov x21, x23
    b LBB_94_2
LBB_94_13:
    movz x19, #0
    bl _get_fl_bitmap
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_94_15
    b LBB_94_16
LBB_94_14:
    mov x21, x24
    b LBB_94_2
LBB_94_15:
    movz x9, #1
    lsl x20, x9, x20
    orr x20, x23, x20
    movz x19, #0
    mov x0, x20
    bl _set_fl_bitmap
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_94_1
    b LBB_94_18
LBB_94_16:
    mov x21, x22
    b LBB_94_2
LBB_94_17:
LBB_94_18:
    mov x21, x20
    b LBB_94_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_remove_block
.p2align 2
_tlsf_remove_block:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_95_9999
    bl ___vir_stack_overflow
LBB_95_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_95_0:
    mov x27, x0
    mov x0, x27
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x21, x0
    movz x0, #15
    mvn x0, x0
    mov x20, x0
    and x20, x21, x20
    movz x19, #0
    mov x0, x20
    bl _tlsf_mapping_bin
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_95_3
    b LBB_95_4
LBB_95_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_95_2:
    mov x19, x26
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_95_3:
    mov x25, x20
    movz x10, #16
    sdiv x24, x20, x10
    movz x10, #15
    and x20, x20, x10
    str x20, [fp, #-88]
    mov x0, x27
    movz x1, #16
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    mov x23, x20
    mov x0, x27
    movz x1, #24
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_95_5
    b LBB_95_6
LBB_95_4:
    mov x26, x21
    b LBB_95_2
LBB_95_5:
    mov x0, x23
    movz x1, #24
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    b LBB_95_7
LBB_95_6:
    movz x19, #0
    mov x0, x25
    mov x1, x22
    bl _set_bin_head
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_95_7
    b LBB_95_9
LBB_95_7:
    movz x10, #0
    cmp x22, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_95_10
    b LBB_95_11
LBB_95_8:
LBB_95_9:
    mov x26, x21
    b LBB_95_2
LBB_95_10:
    mov x0, x22
    movz x1, #16
    mov x2, x23
    add x9, x0, x1
    str x2, [x9]
    b LBB_95_11
LBB_95_11:
    mov x0, x27
    movz x1, #16
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x27
    movz x1, #24
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x25
    bl _get_bin_head
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_95_12
    b LBB_95_13
LBB_95_12:
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_95_14
    b LBB_95_1
LBB_95_13:
    mov x26, x21
    b LBB_95_2
LBB_95_14:
    movz x19, #0
    mov x0, x24
    bl _get_sl_bitmap
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_95_16
    b LBB_95_17
LBB_95_15:
LBB_95_16:
    movz x9, #1
    ldr x10, [fp, #-88]
    lsl x21, x9, x10
    mov x0, x21
    mvn x0, x0
    mov x21, x0
    and x21, x22, x21
    mov x22, x21
    movz x19, #0
    mov x0, x24
    mov x1, x21
    bl _set_sl_bitmap
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_95_18
    b LBB_95_19
LBB_95_17:
    mov x26, x20
    b LBB_95_2
LBB_95_18:
    movz x10, #0
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_95_20
    b LBB_95_1
LBB_95_19:
    mov x26, x21
    b LBB_95_2
LBB_95_20:
    movz x19, #0
    bl _get_fl_bitmap
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_95_22
    b LBB_95_23
LBB_95_21:
LBB_95_22:
    movz x9, #1
    lsl x21, x9, x24
    mov x0, x21
    mvn x0, x0
    mov x21, x0
    and x21, x22, x21
    movz x19, #0
    mov x0, x21
    bl _set_fl_bitmap
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_95_1
    b LBB_95_25
LBB_95_23:
    mov x26, x20
    b LBB_95_2
LBB_95_24:
LBB_95_25:
    mov x26, x21
    b LBB_95_2
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _heap_init
.p2align 2
_heap_init:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_96_9999
    bl ___vir_stack_overflow
LBB_96_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_96_0:
    mov x22, x0
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_96_3
    b LBB_96_4
LBB_96_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_96_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_96_3:
    movz x19, #0
    movz x0, #0
    movk x0, #1, lsl #16
    bl _page_alloc
    mov x24, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_96_5
    b LBB_96_6
LBB_96_4:
    movz x23, #0
    b LBB_96_10
LBB_96_5:
    str x24, [x28, #48]
    ldr x24, [x28, #48]
    movz x10, #0
    cmp x24, x10
    cset x24, eq
    cmp x24, #0
    b.ne LBB_96_7
    b LBB_96_4
LBB_96_6:
    mov x20, x25
    b LBB_96_2
LBB_96_7:
    movz x21, #0
    b LBB_96_1
LBB_96_8:
LBB_96_9:
LBB_96_10:
    movz x10, #8456
    cmp x23, x10
    cset x24, lt
    cmp x24, #0
    b.eq LBB_96_12
    b LBB_96_11
LBB_96_11:
    ldr x24, [x28, #48]
    mov x0, x24
    mov x1, x23
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    add x23, x23, #8
    b LBB_96_10
LBB_96_12:
    ldr x23, [x28, #48]
    mov x0, x23
    movz x1, #36616
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    movz x10, #0
    movk x10, #16, lsl #16
    cmp x22, x10
    cset x23, lt
    cmp x23, #0
    b.ne LBB_96_13
    b LBB_96_14
LBB_96_13:
    movz x22, #0
    movk x22, #16, lsl #16
    b LBB_96_14
LBB_96_14:
    movz x19, #0
    bl _rt_page_size
    mov x24, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_96_15
    b LBB_96_16
LBB_96_15:
    add x22, x22, x24
    sub x22, x22, #1
    sdiv x22, x22, x24
    mul x24, x22, x24
    mov x22, x24
    movz x19, #0
    mov x0, x24
    bl _page_alloc
    mov x24, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_96_17
    b LBB_96_18
LBB_96_16:
    mov x20, x23
    b LBB_96_2
LBB_96_17:
    mov x23, x24
    movz x10, #0
    cmp x24, x10
    cset x24, eq
    cmp x24, #0
    b.ne LBB_96_19
    b LBB_96_20
LBB_96_18:
    mov x20, x25
    b LBB_96_2
LBB_96_19:
    movz x21, #0
    b LBB_96_1
LBB_96_20:
    sub x26, x22, #16
    add x25, x23, x26
    movz x10, #1
    orr x24, x26, x10
    mov x0, x23
    movz x1, #0
    mov x2, x24
    add x9, x0, x1
    str x2, [x9]
    mov x0, x23
    movz x1, #8
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x25
    movz x1, #0
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    mov x0, x25
    movz x1, #8
    mov x2, x26
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x23
    bl _tlsf_insert_block
    mov x24, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_96_22
    b LBB_96_23
LBB_96_21:
LBB_96_22:
    movz x19, #0
    mov x0, x23
    mov x1, x22
    bl _tlsf_seg_add
    mov x24, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_96_24
    b LBB_96_25
LBB_96_23:
    mov x20, x26
    b LBB_96_2
LBB_96_24:
    movz x0, #48
    cmp x0, #0
    b.eq LBB_96_28
    b.lt LBB_96_27
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_96_27
    ldr x24, [x28]
    add x17, x24, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_96_27
    movz x11, #1
    stp x10, x11, [x24, #0]
    str x17, [x28]
    add x24, x24, #16
    b LBB_96_29
LBB_96_27:
    bl _rt_alloc
    mov x24, x0
    b LBB_96_29
LBB_96_28:
    ldr x24, [x28]
LBB_96_29:
    mov x0, x24
    mov x24, x0
    mov x0, x24
    movz x1, #0
    mov x2, x23
    add x9, x0, x1
    str x2, [x9]
    mov x0, x24
    movz x1, #8
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    mov x0, x24
    movz x1, #16
    mov x2, x23
    add x9, x0, x1
    str x2, [x9]
    mov x0, x24
    movz x1, #24
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x24
    movz x1, #32
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    str x24, [x28, #40]
    movz x21, #1
    b LBB_96_1
LBB_96_25:
    mov x20, x25
    b LBB_96_2
LBB_96_26:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _heap_alloc
.p2align 2
_heap_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #224
    cmp sp, x9
    b.hi LBB_97_9999
    bl ___vir_stack_overflow
LBB_97_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #144
LBB_97_0:
    mov x23, x0
    movz x10, #0
    cmp x23, x10
    cset x21, le
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x23, x10
    cset x20, gt
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_97_3
    b LBB_97_4
LBB_97_1:
    movz x19, #0
    mov x0, x27
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_97_2:
    mov x19, x26
    movz x0, #0
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_97_3:
    movz x27, #0
    b LBB_97_1
LBB_97_4:
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_97_6
    b LBB_97_7
LBB_97_5:
LBB_97_6:
    movz x19, #0
    movz x0, #0
    movk x0, #64, lsl #16
    bl _heap_init
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_97_7
    b LBB_97_9
LBB_97_7:
    movz x10, #0
    movk x10, #128, lsl #16
    cmp x23, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_97_10
    b LBB_97_11
LBB_97_8:
LBB_97_9:
    mov x26, x21
    b LBB_97_2
LBB_97_10:
    movz x19, #0
    bl _rt_page_size
    mov x20, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_97_12
    b LBB_97_13
LBB_97_11:
    add x21, x23, #16
    add x21, x21, #16
    sub x22, x21, #1
    movz x0, #15
    mvn x0, x0
    mov x21, x0
    and x25, x22, x21
    movz x10, #32
    cmp x25, x10
    cset x21, lt
    cmp x21, #0
    b.ne LBB_97_24
    b LBB_97_25
LBB_97_12:
    add x21, x23, #16
    add x21, x21, x20
    sub x21, x21, #1
    sdiv x21, x21, x20
    mul x20, x21, x20
    mov x22, x20
    movz x19, #0
    mov x0, x20
    movz x1, #3
    bl _vm_alloc
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_97_14
    b LBB_97_15
LBB_97_13:
    mov x26, x24
    b LBB_97_2
LBB_97_14:
    mov x24, x21
    movz x10, #0
    cmp x21, x10
    cset x21, le
    cmp x21, #0
    b.ne LBB_97_16
    b LBB_97_17
LBB_97_15:
    mov x26, x20
    b LBB_97_2
LBB_97_16:
    movz x27, #0
    b LBB_97_1
LBB_97_17:
    movz x10, #4
    orr x20, x22, x10
    mov x0, x24
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    mov x0, x24
    movz x1, #8
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x24
    mov x1, x22
    bl _tlsf_direct_add
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_97_19
    b LBB_97_20
LBB_97_18:
LBB_97_19:
    ldr x21, [x28, #40]
    add x21, x21, #24
    ldr x21, [x21]
    add x21, x21, x22
    ldr x22, [x28, #40]
    add x22, x22, #24
    str x21, [x22]
    ldr x21, [x28, #40]
    add x21, x21, #24
    ldr x21, [x21]
    ldr x22, [x28, #40]
    add x22, x22, #32
    ldr x22, [x22]
    cmp x21, x22
    cset x21, gt
    cmp x21, #0
    b.ne LBB_97_21
    b LBB_97_22
LBB_97_20:
    mov x26, x20
    b LBB_97_2
LBB_97_21:
    ldr x20, [x28, #40]
    add x20, x20, #24
    ldr x21, [x20]
    ldr x20, [x28, #40]
    add x20, x20, #32
    str x21, [x20]
    b LBB_97_22
LBB_97_22:
    add x27, x24, #16
    b LBB_97_1
LBB_97_23:
LBB_97_24:
    movz x25, #32
    b LBB_97_25
LBB_97_25:
    movz x10, #0
    cmp x25, x10
    cset x21, le
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x25, x10
    cset x20, gt
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_97_26
    b LBB_97_27
LBB_97_26:
    movz x27, #0
    b LBB_97_1
LBB_97_27:
    movz x19, #0
    mov x0, x25
    bl _tlsf_search_suitable_bin
    mov x24, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_97_29
    b LBB_97_30
LBB_97_28:
LBB_97_29:
    movz x10, #0
    cmp x24, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_97_31
    b LBB_97_32
LBB_97_30:
    mov x26, x21
    b LBB_97_2
LBB_97_31:
    movz x10, #0
    movk x10, #16, lsl #16
    add x21, x25, x10
    movz x19, #0
    bl _rt_page_size
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_97_33
    b LBB_97_34
LBB_97_32:
    movz x19, #0
    mov x0, x24
    bl _get_bin_head
    str x0, [fp, #-120]
    str x19, [fp, #-136]
    ldr x9, [fp, #-136]
    cmp x9, #0
    b.eq LBB_97_49
    b LBB_97_50
LBB_97_33:
    add x21, x21, x20
    sub x21, x21, #1
    sdiv x21, x21, x20
    mul x20, x21, x20
    mov x23, x20
    movz x19, #0
    mov x0, x20
    bl _page_alloc
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_97_35
    b LBB_97_36
LBB_97_34:
    mov x26, x22
    b LBB_97_2
LBB_97_35:
    mov x22, x21
    movz x10, #0
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_97_37
    b LBB_97_38
LBB_97_36:
    mov x26, x20
    b LBB_97_2
LBB_97_37:
    movz x27, #0
    b LBB_97_1
LBB_97_38:
    sub x21, x23, #16
    add x20, x22, x21
    movz x10, #1
    orr x9, x21, x10
    str x9, [fp, #-112]
    mov x0, x22
    movz x1, #0
    ldr x2, [fp, #-112]
    add x9, x0, x1
    str x2, [x9]
    mov x0, x22
    movz x1, #8
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #0
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #8
    mov x2, x21
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x22
    bl _tlsf_insert_block
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_97_40
    b LBB_97_41
LBB_97_39:
LBB_97_40:
    movz x19, #0
    mov x0, x22
    mov x1, x23
    bl _tlsf_seg_add
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_97_42
    b LBB_97_43
LBB_97_41:
    mov x26, x20
    b LBB_97_2
LBB_97_42:
    ldr x20, [x28, #40]
    add x20, x20, #8
    ldr x20, [x20]
    add x20, x20, x23
    ldr x22, [x28, #40]
    add x22, x22, #8
    str x20, [x22]
    movz x19, #0
    mov x0, x25
    bl _tlsf_search_suitable_bin
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_97_44
    b LBB_97_45
LBB_97_43:
    mov x26, x21
    b LBB_97_2
LBB_97_44:
    mov x21, x22
    movz x10, #0
    cmp x22, x10
    cset x22, lt
    cmp x22, #0
    b.ne LBB_97_46
    b LBB_97_47
LBB_97_45:
    mov x26, x20
    b LBB_97_2
LBB_97_46:
    movz x27, #0
    b LBB_97_1
LBB_97_47:
    mov x24, x21
    b LBB_97_32
LBB_97_48:
LBB_97_49:
    ldr x24, [fp, #-120]
    movz x19, #0
    ldr x0, [fp, #-120]
    bl _tlsf_remove_block
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_97_51
    b LBB_97_52
LBB_97_50:
    ldr x26, [fp, #-136]
    b LBB_97_2
LBB_97_51:
    mov x0, x24
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    movz x0, #15
    mvn x0, x0
    mov x21, x0
    and x21, x22, x21
    mov x23, x21
    movz x10, #2
    and x22, x22, x10
    str x22, [fp, #-128]
    sub x21, x21, x25
    mov x22, x21
    movz x10, #32
    cmp x21, x10
    cset x21, ge
    cmp x21, #0
    b.ne LBB_97_53
    b LBB_97_54
LBB_97_52:
    mov x26, x20
    b LBB_97_2
LBB_97_53:
    ldr x10, [fp, #-128]
    orr x20, x25, x10
    mov x0, x24
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    add x21, x24, x25
    movz x10, #1
    orr x20, x22, x10
    mov x0, x21
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    mov x0, x21
    movz x1, #8
    mov x2, x25
    add x9, x0, x1
    str x2, [x9]
    add x20, x21, x22
    mov x0, x20
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    str x0, [fp, #-104]
    ldr x9, [fp, #-104]
    movz x10, #2
    orr x9, x9, x10
    str x9, [fp, #-96]
    mov x0, x20
    movz x1, #0
    ldr x2, [fp, #-96]
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #8
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x21
    bl _tlsf_insert_block
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_97_56
    b LBB_97_57
LBB_97_54:
    ldr x10, [fp, #-128]
    orr x20, x23, x10
    mov x0, x24
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    add x21, x24, x23
    mov x0, x21
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    str x0, [fp, #-88]
    movz x0, #2
    mvn x0, x0
    mov x20, x0
    ldr x9, [fp, #-88]
    and x20, x9, x20
    mov x0, x21
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    mov x0, x21
    movz x1, #8
    mov x2, x23
    add x9, x0, x1
    str x2, [x9]
    b LBB_97_55
LBB_97_55:
    ldr x20, [x28, #40]
    add x20, x20, #24
    ldr x20, [x20]
    add x20, x20, x23
    ldr x21, [x28, #40]
    add x21, x21, #24
    str x20, [x21]
    ldr x20, [x28, #40]
    add x20, x20, #24
    ldr x20, [x20]
    ldr x21, [x28, #40]
    add x21, x21, #32
    ldr x21, [x21]
    cmp x20, x21
    cset x20, gt
    cmp x20, #0
    b.ne LBB_97_58
    b LBB_97_59
LBB_97_56:
    mov x23, x25
    b LBB_97_55
LBB_97_57:
    mov x26, x22
    b LBB_97_2
LBB_97_58:
    ldr x20, [x28, #40]
    add x20, x20, #24
    ldr x21, [x20]
    ldr x20, [x28, #40]
    add x20, x20, #32
    str x21, [x20]
    b LBB_97_59
LBB_97_59:
    add x27, x24, #16
    b LBB_97_1
LBB_97_60:
    movz x0, #0
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _heap_free
.p2align 2
_heap_free:
    ldr x9, [x28, #32760]
    add x9, x9, #224
    cmp sp, x9
    b.hi LBB_98_9999
    bl ___vir_stack_overflow
LBB_98_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #144
LBB_98_0:
    mov x22, x0
    movz x10, #0
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_98_1
    b LBB_98_4
LBB_98_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_98_2:
    mov x19, x27
    movz x0, #0
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_98_3:
LBB_98_4:
    sub x21, x22, #8
    mov x0, x21
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    movz x10, #1
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_98_6
    b LBB_98_7
LBB_98_5:
LBB_98_6:
    sub x20, x22, #16
    mov x0, x20
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    movz x10, #32
    cmp x20, x10
    cset x23, ge
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x20, x10
    cset x20, le
    and x20, x23, x20
    cmp x20, #0
    b.ne LBB_98_8
    b LBB_98_7
LBB_98_7:
    movz x10, #15
    and x20, x22, x10
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_98_11
    b LBB_98_12
LBB_98_8:
    mov x0, x21
    movz x1, #0
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    b LBB_98_1
LBB_98_9:
LBB_98_10:
LBB_98_11:
    movz x19, #0
    movz x0, #134
    bl _sys_exit
    mov x20, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_98_1
    b LBB_98_14
LBB_98_12:
    sub x25, x22, #16
    mov x26, x25
    movz x19, #0
    mov x0, x25
    bl _tlsf_seg_find
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_98_16
    b LBB_98_17
LBB_98_13:
LBB_98_14:
    mov x27, x24
    b LBB_98_2
LBB_98_15:
LBB_98_16:
    movz x10, #0
    cmp x23, x10
    cset x22, ge
    cmp x22, #0
    b.ne LBB_98_18
    b LBB_98_19
LBB_98_17:
    mov x27, x20
    b LBB_98_2
LBB_98_18:
    movz x24, #1
    movz x20, #0
    b LBB_98_20
LBB_98_19:
    movz x19, #0
    mov x0, x26
    bl _tlsf_direct_find
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_98_21
    b LBB_98_22
LBB_98_20:
    movz x10, #0
    cmp x24, x10
    cset x9, eq
    str x9, [fp, #-96]
    ldr x9, [fp, #-96]
    cmp x9, #0
    b.ne LBB_98_25
    b LBB_98_26
LBB_98_21:
    movz x10, #0
    cmp x23, x10
    cset x23, ge
    cmp x23, #0
    b.ne LBB_98_23
    movz x24, #0
    movz x20, #0
    b LBB_98_24
LBB_98_22:
    mov x27, x22
    b LBB_98_2
LBB_98_23:
    movz x24, #1
    movz x20, #1
    b LBB_98_24
LBB_98_24:
    b LBB_98_20
LBB_98_25:
    mov x0, x21
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x23, x0
    mov x0, x25
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    movz x10, #1
    cmp x23, x10
    cset x24, eq
    movz x10, #0
    cmp x23, x10
    cset x23, eq
    orr x24, x24, x23
    movz x10, #32
    cmp x22, x10
    cset x23, ge
    and x23, x24, x23
    movz x10, #15
    and x22, x22, x10
    movz x10, #0
    cmp x22, x10
    cset x22, eq
    and x22, x23, x22
    cmp x22, #0
    b.ne LBB_98_27
    b LBB_98_28
LBB_98_26:
    mov x0, x26
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x23, x0
    mov x25, x23
    movz x10, #1
    cmp x20, x10
    cset x22, eq
    movz x10, #4
    and x23, x23, x10
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    orr x22, x22, x23
    cmp x22, #0
    b.ne LBB_98_33
    b LBB_98_34
LBB_98_27:
    mov x0, x21
    movz x1, #0
    movz x2, #0
    add x9, x0, x1
    str x2, [x9]
    b LBB_98_1
LBB_98_28:
    movz x19, #0
    movz x0, #134
    bl _sys_exit
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_98_1
    b LBB_98_31
LBB_98_29:
LBB_98_30:
LBB_98_31:
    mov x27, x21
    b LBB_98_2
LBB_98_32:
LBB_98_33:
    movz x0, #15
    mvn x0, x0
    mov x20, x0
    and x21, x25, x20
    mov x20, x21
    movz x10, #0
    cmp x21, x10
    cset x22, le
    movz x10, #1
    and x21, x25, x10
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_98_35
    b LBB_98_36
LBB_98_34:
    movz x10, #1
    and x21, x25, x10
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_98_47
    b LBB_98_48
LBB_98_35:
    movz x19, #0
    movz x0, #134
    bl _sys_exit
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_98_1
    b LBB_98_38
LBB_98_36:
    movz x10, #1
    orr x21, x20, x10
    mov x0, x26
    movz x1, #0
    mov x2, x21
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x26
    bl _tlsf_direct_remove
    mov x21, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_98_40
    b LBB_98_41
LBB_98_37:
LBB_98_38:
    mov x27, x22
    b LBB_98_2
LBB_98_39:
LBB_98_40:
    movz x19, #0
    bl _rt_page_size
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_98_42
    b LBB_98_43
LBB_98_41:
    mov x27, x23
    b LBB_98_2
LBB_98_42:
    add x23, x20, x21
    sub x23, x23, #1
    sdiv x23, x23, x21
    mul x21, x23, x21
    movz x19, #0
    mov x0, x26
    mov x1, x21
    bl _vm_free
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_98_44
    b LBB_98_45
LBB_98_43:
    mov x27, x22
    b LBB_98_2
LBB_98_44:
    ldr x22, [x28, #40]
    add x22, x22, #24
    ldr x22, [x22]
    sub x22, x22, x20
    ldr x20, [x28, #40]
    add x20, x20, #24
    str x22, [x20]
    b LBB_98_1
LBB_98_45:
    mov x27, x21
    b LBB_98_2
LBB_98_46:
LBB_98_47:
    movz x19, #0
    movz x0, #134
    bl _sys_exit
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_98_1
    b LBB_98_50
LBB_98_48:
    movz x0, #15
    mvn x0, x0
    mov x21, x0
    and x22, x25, x21
    mov x24, x22
    movz x10, #32
    cmp x22, x10
    cset x23, lt
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x22, x10
    cset x21, gt
    orr x21, x23, x21
    movz x10, #15
    and x22, x22, x10
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    orr x21, x21, x22
    cmp x21, #0
    b.ne LBB_98_52
    b LBB_98_53
LBB_98_49:
LBB_98_50:
    mov x27, x20
    b LBB_98_2
LBB_98_51:
LBB_98_52:
    movz x19, #0
    movz x0, #134
    bl _sys_exit
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_98_1
    b LBB_98_55
LBB_98_53:
    add x23, x26, x24
    mov x0, x23
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    mov x0, x23
    movz x1, #8
    add x9, x0, x1
    ldr x0, [x9]
    mov x21, x0
    cmp x21, x24
    cset x21, ne
    movz x10, #2
    and x22, x22, x10
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    orr x21, x21, x22
    cmp x21, #0
    b.ne LBB_98_57
    b LBB_98_58
LBB_98_54:
LBB_98_55:
    mov x27, x20
    b LBB_98_2
LBB_98_56:
LBB_98_57:
    movz x19, #0
    movz x0, #134
    bl _sys_exit
    mov x20, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_98_1
    b LBB_98_60
LBB_98_58:
    mov x22, x24
    movz x10, #2
    and x20, x25, x10
    movz x10, #0
    cmp x20, x10
    cset x21, ne
    ldr x20, [x28, #72]
    add x20, x20, #1
    str x20, [x28, #72]
    cmp x21, #0
    b.ne LBB_98_62
    mov x21, x24
    mov x20, x26
    b LBB_98_63
LBB_98_59:
LBB_98_60:
    ldr x27, [fp, #-88]
    b LBB_98_2
LBB_98_61:
LBB_98_62:
    mov x0, x26
    movz x1, #8
    add x9, x0, x1
    ldr x0, [x9]
    mov x25, x0
    str x25, [fp, #-136]
    sub x25, x26, x25
    str x25, [fp, #-128]
    movz x19, #0
    mov x0, x25
    bl _tlsf_remove_block
    mov x25, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_98_64
    b LBB_98_65
LBB_98_63:
    ldr x25, [x28, #72]
    add x25, x25, #1
    str x25, [x28, #72]
    str x23, [fp, #-120]
    mov x0, x23
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x25, x0
    str x25, [fp, #-112]
    movz x10, #1
    and x25, x25, x10
    movz x10, #0
    cmp x25, x10
    cset x25, ne
    cmp x25, #0
    b.ne LBB_98_66
    mov x25, x21
    b LBB_98_67
LBB_98_64:
    ldr x10, [fp, #-136]
    add x21, x22, x10
    ldr x20, [fp, #-128]
    b LBB_98_63
LBB_98_65:
    mov x27, x26
    b LBB_98_2
LBB_98_66:
    movz x0, #15
    mvn x0, x0
    mov x22, x0
    ldr x9, [fp, #-112]
    and x22, x9, x22
    str x22, [fp, #-104]
    movz x19, #0
    ldr x0, [fp, #-120]
    bl _tlsf_remove_block
    mov x22, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_98_68
    b LBB_98_69
LBB_98_67:
    mov x0, x20
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    movz x10, #2
    and x26, x22, x10
    movz x10, #1
    orr x22, x25, x10
    orr x22, x22, x26
    mov x0, x20
    movz x1, #0
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    add x22, x20, x25
    mov x0, x22
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x26, x0
    movz x10, #2
    orr x26, x26, x10
    mov x0, x22
    movz x1, #0
    mov x2, x26
    add x9, x0, x1
    str x2, [x9]
    mov x0, x22
    movz x1, #8
    mov x2, x25
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x20
    bl _tlsf_insert_block
    mov x22, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_98_70
    b LBB_98_71
LBB_98_68:
    ldr x10, [fp, #-104]
    add x25, x21, x10
    b LBB_98_67
LBB_98_69:
    mov x27, x23
    b LBB_98_2
LBB_98_70:
    ldr x20, [x28, #40]
    add x20, x20, #24
    ldr x20, [x20]
    sub x21, x20, x24
    ldr x20, [x28, #40]
    add x20, x20, #24
    str x21, [x20]
    b LBB_98_1
LBB_98_71:
    mov x27, x22
    b LBB_98_2
LBB_98_72:
    movz x0, #0
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _heap_realloc_arena
.p2align 2
_heap_realloc_arena:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_99_9999
    bl ___vir_stack_overflow
LBB_99_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_99_0:
    mov x27, x0
    mov x26, x1
    movz x10, #15
    and x20, x27, x10
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_99_3
    b LBB_99_4
LBB_99_1:
    movz x19, #0
    mov x0, x25
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_99_2:
    mov x19, x24
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_99_3:
    movz x19, #0
    movz x0, #134
    bl _sys_exit
    mov x20, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_99_5
    b LBB_99_6
LBB_99_4:
    mov x0, x27
    movz x1, #65520
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    mov x21, x22
    mov x0, x27
    movz x1, #65528
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    movz x10, #1
    cmp x20, x10
    cset x9, ne
    str x9, [fp, #-88]
    movz x10, #32
    cmp x22, x10
    cset x20, lt
    ldr x9, [fp, #-88]
    orr x20, x9, x20
    movz x10, #15
    and x22, x22, x10
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    orr x20, x20, x22
    cmp x20, #0
    b.ne LBB_99_8
    b LBB_99_9
LBB_99_5:
    movz x25, #0
    b LBB_99_1
LBB_99_6:
    mov x24, x23
    b LBB_99_2
LBB_99_7:
LBB_99_8:
    movz x19, #0
    movz x0, #134
    bl _sys_exit
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_99_10
    b LBB_99_11
LBB_99_9:
    movz x19, #0
    mov x0, x26
    bl _heap_alloc
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_99_13
    b LBB_99_14
LBB_99_10:
    movz x25, #0
    b LBB_99_1
LBB_99_11:
    mov x24, x20
    b LBB_99_2
LBB_99_12:
LBB_99_13:
    mov x20, x23
    movz x10, #0
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_99_15
    b LBB_99_16
LBB_99_14:
    mov x24, x22
    b LBB_99_2
LBB_99_15:
    movz x25, #0
    b LBB_99_1
LBB_99_16:
    sub x23, x21, #16
    cmp x26, x23
    cset x22, lt
    cmp x22, #0
    b.ne LBB_99_18
    mov x22, x23
    b LBB_99_19
LBB_99_17:
LBB_99_18:
    mov x22, x26
    b LBB_99_19
LBB_99_19:
    movz x10, #32
    cmp x22, x10
    cset x21, ge
    cmp x21, #0
    b.ne LBB_99_20
    b LBB_99_21
LBB_99_20:
    mov x0, x20
    mov x1, x27
    mov x2, x22
    mov x9, x0
    mov x10, x1
    mov x11, x2
LBB_99_27:
    movz x14, #8
    cmp x11, x14
    b.lt LBB_99_28
    ldr x12, [x10]
    add x10, x10, #8
    str x12, [x9]
    add x9, x9, #8
    sub x11, x11, #8
    b LBB_99_27
LBB_99_28:
    cmp x11, #0
    b.le LBB_99_29
    ldrb w12, [x10]
    add x10, x10, #1
    strb w12, [x9]
    add x9, x9, #1
    sub x11, x11, #1
    b LBB_99_28
LBB_99_29:
    mov x21, x0
    b LBB_99_22
LBB_99_21:
    movz x23, #0
    b LBB_99_23
LBB_99_22:
    mov x0, x27
    bl _rt_free
    mov x21, x0
    mov x25, x20
    b LBB_99_1
LBB_99_23:
    cmp x23, x22
    cset x21, lt
    cmp x21, #0
    b.eq LBB_99_22
    b LBB_99_24
LBB_99_24:
    mov x0, x27
    mov x1, x23
    add x9, x0, x1
    ldrb w0, [x9]
    mov x21, x0
    mov x0, x20
    mov x1, x23
    mov x2, x21
    add x9, x0, x1
    strb w2, [x9]
    add x23, x23, #1
    b LBB_99_23
LBB_99_25:
LBB_99_26:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _heap_realloc
.p2align 2
_heap_realloc:
    ldr x9, [x28, #32760]
    add x9, x9, #368
    cmp sp, x9
    b.hi LBB_100_9999
    bl ___vir_stack_overflow
LBB_100_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #288
LBB_100_0:
    mov x25, x0
    mov x24, x1
    movz x10, #0
    cmp x25, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_100_3
    b LBB_100_4
LBB_100_1:
    movz x19, #0
    ldr x0, [fp, #-216]
    add sp, sp, #288
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_100_2:
    ldr x19, [fp, #-104]
    movz x0, #0
    add sp, sp, #288
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_100_3:
    movz x19, #0
    mov x0, x24
    bl _heap_alloc
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_100_5
    b LBB_100_6
LBB_100_4:
    movz x10, #0
    cmp x24, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_100_8
    b LBB_100_9
LBB_100_5:
    str x22, [fp, #-216]
    b LBB_100_1
LBB_100_6:
    str x21, [fp, #-104]
    b LBB_100_2
LBB_100_7:
LBB_100_8:
    movz x19, #0
    mov x0, x25
    bl _heap_free
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_100_10
    b LBB_100_11
LBB_100_9:
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x24, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_100_13
    b LBB_100_14
LBB_100_10:
    movz x9, #0
    str x9, [fp, #-216]
    b LBB_100_1
LBB_100_11:
    str x21, [fp, #-104]
    b LBB_100_2
LBB_100_12:
LBB_100_13:
    movz x9, #0
    str x9, [fp, #-216]
    b LBB_100_1
LBB_100_14:
    sub x20, x25, #16
    mov x23, x20
    movz x19, #0
    mov x0, x20
    bl _tlsf_seg_find
    mov x20, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_100_16
    b LBB_100_17
LBB_100_15:
LBB_100_16:
    movz x10, #0
    cmp x20, x10
    cset x22, ge
    movz x19, #0
    mov x0, x23
    bl _tlsf_direct_find
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_100_18
    b LBB_100_19
LBB_100_17:
    str x26, [fp, #-104]
    b LBB_100_2
LBB_100_18:
    movz x10, #0
    cmp x21, x10
    cset x21, ge
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_100_20
    movz x21, #0
    b LBB_100_21
LBB_100_19:
    str x20, [fp, #-104]
    b LBB_100_2
LBB_100_20:
    movz x21, #1
    b LBB_100_21
LBB_100_21:
    movz x10, #0
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_100_22
    b LBB_100_23
LBB_100_22:
    movz x19, #0
    mov x0, x25
    mov x1, x24
    bl _heap_realloc_arena
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_100_24
    b LBB_100_25
LBB_100_23:
    mov x0, x23
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    sub x16, fp, #272
    str x22, [x16]
    movz x10, #4
    and x22, x22, x10
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    cmp x22, #0
    b.ne LBB_100_27
    b LBB_100_28
LBB_100_24:
    str x21, [fp, #-216]
    b LBB_100_1
LBB_100_25:
    str x20, [fp, #-104]
    b LBB_100_2
LBB_100_26:
LBB_100_27:
    movz x0, #15
    mvn x0, x0
    mov x20, x0
    sub x16, fp, #272
    ldr x9, [x16]
    and x20, x9, x20
    sub x20, x20, #16
    movz x19, #0
    mov x0, x24
    bl _heap_alloc
    mov x26, x0
    str x19, [fp, #-184]
    ldr x9, [fp, #-184]
    cmp x9, #0
    b.eq LBB_100_29
    b LBB_100_30
LBB_100_28:
    movz x0, #15
    mvn x0, x0
    mov x21, x0
    sub x16, fp, #272
    ldr x9, [x16]
    and x21, x9, x21
    mov x22, x21
    sub x21, x21, #16
    str x21, [fp, #-248]
    add x21, x24, #16
    add x21, x21, #16
    sub x21, x21, #1
    movz x0, #15
    mvn x0, x0
    mov x27, x0
    and x21, x21, x27
    movz x10, #32
    cmp x21, x10
    cset x27, lt
    cmp x27, #0
    b.ne LBB_100_45
    b LBB_100_46
LBB_100_29:
    str x26, [fp, #-120]
    movz x10, #0
    cmp x26, x10
    cset x26, eq
    cmp x26, #0
    b.ne LBB_100_31
    b LBB_100_32
LBB_100_30:
    ldr x9, [fp, #-184]
    str x9, [fp, #-104]
    b LBB_100_2
LBB_100_31:
    movz x9, #0
    str x9, [fp, #-216]
    b LBB_100_1
LBB_100_32:
    cmp x24, x20
    cset x26, lt
    cmp x26, #0
    b.ne LBB_100_34
    mov x27, x20
    b LBB_100_35
LBB_100_33:
LBB_100_34:
    mov x27, x24
    b LBB_100_35
LBB_100_35:
    movz x26, #0
    b LBB_100_36
LBB_100_36:
    add x20, x26, #8
    cmp x20, x27
    cset x9, le
    str x9, [fp, #-168]
    ldr x9, [fp, #-168]
    cmp x9, #0
    b.eq LBB_100_38
    b LBB_100_37
LBB_100_37:
    mov x0, x25
    mov x1, x26
    add x9, x0, x1
    ldr x0, [x9]
    str x0, [fp, #-160]
    ldr x0, [fp, #-120]
    mov x1, x26
    ldr x2, [fp, #-160]
    add x9, x0, x1
    str x2, [x9]
    mov x26, x20
    b LBB_100_36
LBB_100_38:
    b LBB_100_39
LBB_100_39:
    cmp x26, x27
    cset x20, lt
    cmp x20, #0
    b.eq LBB_100_41
    b LBB_100_40
LBB_100_40:
    mov x0, x25
    mov x1, x26
    add x9, x0, x1
    ldrb w0, [x9]
    mov x20, x0
    ldr x0, [fp, #-120]
    mov x1, x26
    mov x2, x20
    add x9, x0, x1
    strb w2, [x9]
    add x26, x26, #1
    b LBB_100_39
LBB_100_41:
    movz x19, #0
    mov x0, x25
    bl _heap_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_100_42
    b LBB_100_43
LBB_100_42:
    ldr x9, [fp, #-120]
    str x9, [fp, #-216]
    b LBB_100_1
LBB_100_43:
    str x20, [fp, #-104]
    b LBB_100_2
LBB_100_44:
LBB_100_45:
    movz x21, #32
    b LBB_100_46
LBB_100_46:
    cmp x21, x22
    cset x20, lt
    cmp x20, #0
    b.ne LBB_100_47
    b LBB_100_48
LBB_100_47:
    sub x26, x22, x21
    mov x20, x26
    movz x10, #32
    cmp x26, x10
    cset x26, ge
    cmp x26, #0
    b.ne LBB_100_49
    b LBB_100_50
LBB_100_48:
    cmp x21, x22
    cset x26, eq
    cmp x26, #0
    b.ne LBB_100_61
    b LBB_100_62
LBB_100_49:
    sub x16, fp, #272
    ldr x9, [x16]
    movz x10, #2
    and x26, x9, x10
    orr x26, x21, x26
    mov x0, x23
    movz x1, #0
    mov x2, x26
    add x9, x0, x1
    str x2, [x9]
    add x26, x23, x21
    str x26, [fp, #-88]
    movz x10, #1
    orr x27, x20, x10
    mov x0, x26
    movz x1, #0
    mov x2, x27
    add x9, x0, x1
    str x2, [x9]
    mov x0, x26
    movz x1, #8
    mov x2, x21
    add x9, x0, x1
    str x2, [x9]
    add x26, x26, x20
    mov x27, x26
    mov x0, x26
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x26, x0
    str x26, [fp, #-128]
    movz x10, #1
    and x26, x26, x10
    movz x10, #0
    cmp x26, x10
    cset x26, ne
    cmp x26, #0
    b.ne LBB_100_51
    b LBB_100_52
LBB_100_50:
    str x25, [fp, #-216]
    b LBB_100_1
LBB_100_51:
    movz x0, #15
    mvn x0, x0
    mov x26, x0
    ldr x9, [fp, #-128]
    and x26, x9, x26
    str x26, [fp, #-256]
    movz x19, #0
    mov x0, x27
    bl _tlsf_remove_block
    mov x26, x0
    str x19, [fp, #-232]
    ldr x9, [fp, #-232]
    cmp x9, #0
    b.eq LBB_100_54
    b LBB_100_55
LBB_100_52:
    ldr x9, [fp, #-128]
    movz x10, #2
    orr x26, x9, x10
    mov x0, x27
    movz x1, #0
    mov x2, x26
    add x9, x0, x1
    str x2, [x9]
    mov x0, x27
    movz x1, #8
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    ldr x0, [fp, #-88]
    bl _tlsf_insert_block
    mov x26, x0
    str x19, [fp, #-208]
    ldr x9, [fp, #-208]
    cmp x9, #0
    b.eq LBB_100_53
    b LBB_100_59
LBB_100_53:
    ldr x26, [x28, #40]
    add x26, x26, #24
    ldr x26, [x26]
    sub x26, x26, x20
    ldr x27, [x28, #40]
    add x27, x27, #24
    str x26, [x27]
    b LBB_100_50
LBB_100_54:
    ldr x10, [fp, #-256]
    add x27, x20, x10
    movz x10, #1
    orr x26, x27, x10
    ldr x0, [fp, #-88]
    movz x1, #0
    mov x2, x26
    add x9, x0, x1
    str x2, [x9]
    ldr x9, [fp, #-88]
    add x26, x9, x27
    mov x0, x26
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    str x0, [fp, #-152]
    ldr x9, [fp, #-152]
    movz x10, #2
    orr x9, x9, x10
    str x9, [fp, #-144]
    mov x0, x26
    movz x1, #0
    ldr x2, [fp, #-144]
    add x9, x0, x1
    str x2, [x9]
    mov x0, x26
    movz x1, #8
    mov x2, x27
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    ldr x0, [fp, #-88]
    bl _tlsf_insert_block
    mov x26, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_100_53
    b LBB_100_57
LBB_100_55:
    ldr x9, [fp, #-232]
    str x9, [fp, #-104]
    b LBB_100_2
LBB_100_56:
LBB_100_57:
    str x26, [fp, #-104]
    b LBB_100_2
LBB_100_58:
LBB_100_59:
    ldr x9, [fp, #-208]
    str x9, [fp, #-104]
    b LBB_100_2
LBB_100_60:
LBB_100_61:
    str x25, [fp, #-216]
    b LBB_100_1
LBB_100_62:
    add x20, x23, x22
    str x20, [fp, #-240]
    mov x0, x20
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x26, x0
    mov x20, x26
    movz x10, #1
    and x26, x26, x10
    movz x10, #0
    cmp x26, x10
    cset x26, ne
    cmp x26, #0
    b.ne LBB_100_64
    b LBB_100_65
LBB_100_63:
LBB_100_64:
    movz x0, #15
    mvn x0, x0
    mov x26, x0
    and x20, x20, x26
    add x20, x22, x20
    mov x27, x20
    cmp x20, x21
    cset x20, ge
    cmp x20, #0
    b.ne LBB_100_66
    b LBB_100_65
LBB_100_65:
    movz x19, #0
    mov x0, x24
    bl _heap_alloc
    str x0, [fp, #-96]
    sub x16, fp, #264
    str x19, [x16]
    sub x16, fp, #264
    ldr x9, [x16]
    cmp x9, #0
    b.eq LBB_100_76
    b LBB_100_77
LBB_100_66:
    movz x19, #0
    ldr x0, [fp, #-240]
    bl _tlsf_remove_block
    mov x20, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_100_68
    b LBB_100_69
LBB_100_67:
LBB_100_68:
    sub x20, x27, x21
    str x20, [fp, #-112]
    sub x16, fp, #272
    ldr x9, [x16]
    movz x10, #2
    and x9, x9, x10
    str x9, [fp, #-176]
    ldr x9, [fp, #-176]
    str x9, [fp, #-136]
    movz x10, #32
    cmp x20, x10
    cset x20, ge
    cmp x20, #0
    b.ne LBB_100_70
    b LBB_100_71
LBB_100_69:
    str x26, [fp, #-104]
    b LBB_100_2
LBB_100_70:
    ldr x10, [fp, #-136]
    orr x20, x21, x10
    mov x0, x23
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    add x26, x23, x21
    ldr x9, [fp, #-112]
    movz x10, #1
    orr x20, x9, x10
    mov x0, x26
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    mov x0, x26
    movz x1, #8
    mov x2, x21
    add x9, x0, x1
    str x2, [x9]
    ldr x10, [fp, #-112]
    add x20, x26, x10
    mov x0, x20
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    str x0, [fp, #-200]
    ldr x9, [fp, #-200]
    movz x10, #2
    orr x9, x9, x10
    str x9, [fp, #-192]
    mov x0, x20
    movz x1, #0
    ldr x2, [fp, #-192]
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #8
    ldr x2, [fp, #-112]
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x26
    bl _tlsf_insert_block
    mov x20, x0
    str x19, [fp, #-224]
    ldr x9, [fp, #-224]
    cmp x9, #0
    b.eq LBB_100_73
    b LBB_100_74
LBB_100_71:
    ldr x10, [fp, #-136]
    orr x20, x27, x10
    mov x0, x23
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    add x20, x23, x27
    mov x0, x20
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x26, x0
    movz x0, #2
    mvn x0, x0
    mov x23, x0
    and x23, x26, x23
    mov x0, x20
    movz x1, #0
    mov x2, x23
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #8
    mov x2, x27
    add x9, x0, x1
    str x2, [x9]
    ldr x20, [x28, #40]
    add x20, x20, #24
    ldr x20, [x20]
    sub x23, x27, x22
    add x20, x20, x23
    ldr x23, [x28, #40]
    add x23, x23, #24
    str x20, [x23]
    b LBB_100_72
LBB_100_72:
    str x25, [fp, #-216]
    b LBB_100_1
LBB_100_73:
    ldr x20, [x28, #40]
    add x20, x20, #24
    ldr x20, [x20]
    sub x21, x21, x22
    add x20, x20, x21
    ldr x21, [x28, #40]
    add x21, x21, #24
    str x20, [x21]
    b LBB_100_72
LBB_100_74:
    ldr x9, [fp, #-224]
    str x9, [fp, #-104]
    b LBB_100_2
LBB_100_75:
LBB_100_76:
    ldr x20, [fp, #-96]
    ldr x9, [fp, #-96]
    movz x10, #0
    cmp x9, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_100_78
    b LBB_100_79
LBB_100_77:
    sub x16, fp, #264
    ldr x9, [x16]
    str x9, [fp, #-104]
    b LBB_100_2
LBB_100_78:
    movz x9, #0
    str x9, [fp, #-216]
    b LBB_100_1
LBB_100_79:
    ldr x10, [fp, #-248]
    cmp x24, x10
    cset x21, lt
    cmp x21, #0
    b.ne LBB_100_81
    ldr x21, [fp, #-248]
    b LBB_100_82
LBB_100_80:
LBB_100_81:
    mov x21, x24
    b LBB_100_82
LBB_100_82:
    movz x23, #0
    b LBB_100_83
LBB_100_83:
    add x22, x23, #8
    cmp x22, x21
    cset x24, le
    cmp x24, #0
    b.eq LBB_100_85
    b LBB_100_84
LBB_100_84:
    mov x0, x25
    mov x1, x23
    add x9, x0, x1
    ldr x0, [x9]
    mov x24, x0
    mov x0, x20
    mov x1, x23
    mov x2, x24
    add x9, x0, x1
    str x2, [x9]
    mov x23, x22
    b LBB_100_83
LBB_100_85:
    b LBB_100_86
LBB_100_86:
    cmp x23, x21
    cset x22, lt
    cmp x22, #0
    b.eq LBB_100_88
    b LBB_100_87
LBB_100_87:
    mov x0, x25
    mov x1, x23
    add x9, x0, x1
    ldrb w0, [x9]
    mov x22, x0
    mov x0, x20
    mov x1, x23
    mov x2, x22
    add x9, x0, x1
    strb w2, [x9]
    add x23, x23, #1
    b LBB_100_86
LBB_100_88:
    movz x19, #0
    mov x0, x25
    bl _heap_free
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_100_89
    b LBB_100_90
LBB_100_89:
    str x20, [fp, #-216]
    b LBB_100_1
LBB_100_90:
    str x21, [fp, #-104]
    b LBB_100_2
LBB_100_91:
    movz x0, #0
    add sp, sp, #288
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _heap_verify
.p2align 2
_heap_verify:
    ldr x9, [x28, #32760]
    add x9, x9, #544
    cmp sp, x9
    b.hi LBB_101_9999
    bl ___vir_stack_overflow
LBB_101_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #464
LBB_101_0:
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_101_3
    b LBB_101_4
LBB_101_1:
    movz x19, #0
    mov x0, x27
    add sp, sp, #464
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_101_2:
    sub x16, fp, #360
    ldr x19, [x16]
    movz x0, #0
    add sp, sp, #464
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_101_3:
    movz x27, #1
    b LBB_101_1
LBB_101_4:
    movz x19, #0
    bl _get_fl_bitmap
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_101_6
    b LBB_101_7
LBB_101_5:
LBB_101_6:
    sub x16, fp, #424
    str x23, [x16]
    movz x25, #0
    sub x16, fp, #328
    str x22, [x16]
    sub x16, fp, #272
    str x21, [x16]
    b LBB_101_8
LBB_101_7:
    sub x16, fp, #360
    str x20, [x16]
    b LBB_101_2
LBB_101_8:
    movz x10, #28
    cmp x25, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_101_10
    b LBB_101_9
LBB_101_9:
    movz x19, #0
    mov x0, x25
    bl _get_sl_bitmap
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_101_11
    b LBB_101_12
LBB_101_10:
    movz x19, #0
    bl _tlsf_seg_count
    str x0, [fp, #-120]
    sub x16, fp, #416
    str x19, [x16]
    sub x16, fp, #416
    ldr x9, [x16]
    cmp x9, #0
    b.eq LBB_101_50
    b LBB_101_51
LBB_101_11:
    mov x24, x23
    movz x9, #1
    lsl x20, x9, x25
    sub x16, fp, #424
    ldr x9, [x16]
    and x20, x9, x20
    movz x10, #0
    cmp x20, x10
    cset x21, ne
    mov x20, x21
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    movz x10, #0
    cmp x21, x10
    cset x21, eq
    and x21, x23, x21
    cmp x21, #0
    b.ne LBB_101_13
    b LBB_101_14
LBB_101_12:
    sub x16, fp, #360
    str x22, [x16]
    b LBB_101_2
LBB_101_13:
    movz x27, #0
    b LBB_101_1
LBB_101_14:
    movz x10, #0
    cmp x24, x10
    cset x22, eq
    movz x10, #1
    cmp x20, x10
    cset x21, eq
    and x21, x22, x21
    cmp x21, #0
    b.ne LBB_101_16
    b LBB_101_17
LBB_101_15:
LBB_101_16:
    movz x27, #0
    b LBB_101_1
LBB_101_17:
    movz x23, #0
    sub x16, fp, #328
    ldr x9, [x16]
    sub x16, fp, #384
    str x9, [x16]
    sub x16, fp, #272
    ldr x9, [x16]
    sub x16, fp, #376
    str x9, [x16]
    sub x16, fp, #368
    str x26, [x16]
    b LBB_101_19
LBB_101_18:
LBB_101_19:
    movz x10, #16
    cmp x23, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_101_21
    b LBB_101_20
LBB_101_20:
    movz x10, #4
    lsl x20, x25, x10
    add x20, x20, x23
    str x20, [fp, #-128]
    movz x19, #0
    mov x0, x20
    bl _get_bin_head
    mov x22, x0
    str x19, [fp, #-200]
    ldr x9, [fp, #-200]
    cmp x9, #0
    b.eq LBB_101_22
    b LBB_101_23
LBB_101_21:
    add x25, x25, #1
    sub x16, fp, #384
    ldr x9, [x16]
    sub x16, fp, #328
    str x9, [x16]
    sub x16, fp, #376
    ldr x9, [x16]
    sub x16, fp, #272
    str x9, [x16]
    sub x16, fp, #368
    ldr x26, [x16]
    b LBB_101_8
LBB_101_22:
    mov x26, x22
    movz x9, #1
    lsl x20, x9, x23
    and x20, x24, x20
    movz x10, #0
    cmp x20, x10
    cset x21, ne
    mov x20, x21
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    movz x10, #0
    cmp x21, x10
    cset x21, eq
    and x21, x22, x21
    cmp x21, #0
    b.ne LBB_101_24
    b LBB_101_25
LBB_101_23:
    ldr x9, [fp, #-200]
    sub x16, fp, #360
    str x9, [x16]
    b LBB_101_2
LBB_101_24:
    movz x27, #0
    b LBB_101_1
LBB_101_25:
    movz x10, #0
    cmp x26, x10
    cset x22, eq
    movz x10, #1
    cmp x20, x10
    cset x21, eq
    and x21, x22, x21
    cmp x21, #0
    b.ne LBB_101_27
    b LBB_101_28
LBB_101_26:
LBB_101_27:
    movz x27, #0
    b LBB_101_1
LBB_101_28:
    mov x22, x26
    movz x21, #0
    movz x20, #0
    b LBB_101_30
LBB_101_29:
LBB_101_30:
    movz x10, #0
    cmp x22, x10
    cset x26, ne
    cmp x26, #0
    b.eq LBB_101_32
    b LBB_101_31
LBB_101_31:
    mov x0, x22
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x26, x0
    sub x16, fp, #392
    str x26, [x16]
    movz x10, #1
    and x26, x26, x10
    movz x10, #0
    cmp x26, x10
    cset x26, eq
    cmp x26, #0
    b.ne LBB_101_33
    b LBB_101_34
LBB_101_32:
    add x23, x23, #1
    sub x16, fp, #384
    str x22, [x16]
    sub x16, fp, #376
    str x21, [x16]
    sub x16, fp, #368
    str x20, [x16]
    b LBB_101_19
LBB_101_33:
    movz x27, #0
    b LBB_101_1
LBB_101_34:
    mov x0, x22
    movz x1, #16
    add x9, x0, x1
    ldr x0, [x9]
    mov x26, x0
    cmp x26, x21
    cset x26, ne
    cmp x26, #0
    b.ne LBB_101_36
    b LBB_101_37
LBB_101_35:
LBB_101_36:
    movz x27, #0
    b LBB_101_1
LBB_101_37:
    movz x0, #15
    mvn x0, x0
    mov x26, x0
    sub x16, fp, #392
    ldr x9, [x16]
    and x26, x9, x26
    sub x16, fp, #312
    str x26, [x16]
    movz x10, #32
    cmp x26, x10
    cset x9, lt
    str x9, [fp, #-248]
    movz x10, #15
    and x26, x26, x10
    movz x10, #0
    cmp x26, x10
    cset x26, ne
    ldr x9, [fp, #-248]
    orr x26, x9, x26
    cmp x26, #0
    b.ne LBB_101_39
    b LBB_101_40
LBB_101_38:
LBB_101_39:
    movz x27, #0
    b LBB_101_1
LBB_101_40:
    movz x19, #0
    sub x16, fp, #312
    ldr x0, [x16]
    bl _tlsf_mapping_bin
    mov x26, x0
    str x19, [fp, #-144]
    ldr x9, [fp, #-144]
    cmp x9, #0
    b.eq LBB_101_42
    b LBB_101_43
LBB_101_41:
LBB_101_42:
    ldr x10, [fp, #-128]
    cmp x26, x10
    cset x26, ne
    cmp x26, #0
    b.ne LBB_101_44
    b LBB_101_45
LBB_101_43:
    ldr x9, [fp, #-144]
    sub x16, fp, #360
    str x9, [x16]
    b LBB_101_2
LBB_101_44:
    movz x27, #0
    b LBB_101_1
LBB_101_45:
    sub x16, fp, #296
    str x22, [x16]
    mov x0, x22
    movz x1, #24
    add x9, x0, x1
    ldr x0, [x9]
    mov x26, x0
    str x26, [fp, #-240]
    add x26, x20, #1
    str x26, [fp, #-216]
    movz x10, #41248
    movk x10, #7, lsl #16
    cmp x26, x10
    cset x26, gt
    cmp x26, #0
    b.ne LBB_101_47
    b LBB_101_48
LBB_101_46:
LBB_101_47:
    movz x27, #0
    b LBB_101_1
LBB_101_48:
    ldr x22, [fp, #-240]
    sub x16, fp, #296
    ldr x21, [x16]
    ldr x20, [fp, #-216]
    b LBB_101_30
LBB_101_49:
LBB_101_50:
    ldr x9, [fp, #-120]
    str x9, [fp, #-112]
    ldr x9, [fp, #-120]
    movz x10, #0
    cmp x9, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_101_52
    b LBB_101_53
LBB_101_51:
    sub x16, fp, #416
    ldr x9, [x16]
    sub x16, fp, #360
    str x9, [x16]
    b LBB_101_2
LBB_101_52:
    movz x26, #0
    sub x16, fp, #432
    ldr x9, [x16]
    sub x16, fp, #264
    str x9, [x16]
    sub x16, fp, #440
    ldr x9, [x16]
    str x9, [fp, #-224]
    sub x16, fp, #448
    ldr x9, [x16]
    str x9, [fp, #-192]
    sub x16, fp, #456
    ldr x20, [x16]
    b LBB_101_55
LBB_101_53:
    ldr x21, [x28, #40]
    ldr x21, [x21]
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_101_87
    b LBB_101_54
LBB_101_54:
    movz x27, #1
    b LBB_101_1
LBB_101_55:
    ldr x10, [fp, #-112]
    cmp x26, x10
    cset x21, lt
    cmp x21, #0
    b.eq LBB_101_54
    b LBB_101_56
LBB_101_56:
    movz x19, #0
    mov x0, x26
    bl _tlsf_seg_base
    mov x24, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_101_58
    b LBB_101_59
LBB_101_57:
LBB_101_58:
    movz x19, #0
    mov x0, x26
    bl _tlsf_seg_size
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_101_60
    b LBB_101_61
LBB_101_59:
    sub x16, fp, #360
    str x21, [x16]
    b LBB_101_2
LBB_101_60:
    mov x25, x23
    movz x10, #0
    cmp x24, x10
    cset x21, ne
    movz x10, #0
    cmp x23, x10
    cset x23, gt
    and x21, x21, x23
    cmp x21, #0
    b.ne LBB_101_62
    sub x16, fp, #264
    ldr x9, [x16]
    sub x16, fp, #352
    str x9, [x16]
    ldr x9, [fp, #-224]
    sub x16, fp, #344
    str x9, [x16]
    ldr x9, [fp, #-192]
    sub x16, fp, #336
    str x9, [x16]
    sub x16, fp, #320
    str x20, [x16]
    b LBB_101_63
LBB_101_61:
    sub x16, fp, #360
    str x22, [x16]
    b LBB_101_2
LBB_101_62:
    add x25, x24, x25
    movz x23, #0
    movz x9, #0
    str x9, [fp, #-104]
    movz x22, #0
    b LBB_101_64
LBB_101_63:
    add x26, x26, #1
    sub x16, fp, #352
    ldr x9, [x16]
    sub x16, fp, #264
    str x9, [x16]
    sub x16, fp, #344
    ldr x9, [x16]
    str x9, [fp, #-224]
    sub x16, fp, #336
    ldr x9, [x16]
    str x9, [fp, #-192]
    sub x16, fp, #320
    ldr x20, [x16]
    b LBB_101_55
LBB_101_64:
    cmp x24, x25
    cset x20, lt
    cmp x20, #0
    b.eq LBB_101_66
    b LBB_101_65
LBB_101_65:
    mov x0, x24
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    sub x16, fp, #408
    str x20, [x16]
    movz x0, #15
    mvn x0, x0
    mov x21, x0
    and x21, x20, x21
    movz x10, #2
    and x20, x20, x10
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    str x20, [fp, #-96]
    movz x10, #0
    cmp x23, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_101_67
    b LBB_101_68
LBB_101_66:
    sub x16, fp, #352
    str x24, [x16]
    sub x16, fp, #344
    str x23, [x16]
    ldr x9, [fp, #-104]
    sub x16, fp, #336
    str x9, [x16]
    sub x16, fp, #320
    str x22, [x16]
    b LBB_101_63
LBB_101_67:
    ldr x9, [fp, #-104]
    movz x10, #0
    cmp x9, x10
    cset x20, ne
    ldr x9, [fp, #-96]
    cmp x9, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_101_69
    b LBB_101_70
LBB_101_68:
    movz x10, #0
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_101_75
    b LBB_101_76
LBB_101_69:
    movz x27, #0
    b LBB_101_1
LBB_101_70:
    mov x0, x24
    movz x1, #8
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    cmp x20, x23
    cset x20, ne
    cmp x20, #0
    b.ne LBB_101_72
    b LBB_101_68
LBB_101_71:
LBB_101_72:
    movz x27, #0
    b LBB_101_1
LBB_101_73:
LBB_101_74:
LBB_101_75:
    str x25, [fp, #-184]
    str x23, [fp, #-176]
    ldr x9, [fp, #-104]
    str x9, [fp, #-168]
    b LBB_101_77
LBB_101_76:
    movz x10, #32
    cmp x21, x10
    cset x9, lt
    sub x16, fp, #288
    str x9, [x16]
    movz x10, #15
    and x20, x21, x10
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    sub x16, fp, #288
    ldr x9, [x16]
    orr x20, x9, x20
    cmp x20, #0
    b.ne LBB_101_78
    b LBB_101_79
LBB_101_77:
    add x20, x22, #1
    sub x16, fp, #304
    str x20, [x16]
    movz x10, #41248
    movk x10, #7, lsl #16
    cmp x20, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_101_84
    b LBB_101_85
LBB_101_78:
    movz x27, #0
    b LBB_101_1
LBB_101_79:
    add x20, x24, x21
    cmp x20, x25
    cset x9, gt
    str x9, [fp, #-256]
    ldr x9, [fp, #-256]
    cmp x9, #0
    b.ne LBB_101_81
    b LBB_101_82
LBB_101_80:
LBB_101_81:
    movz x27, #0
    b LBB_101_1
LBB_101_82:
    sub x16, fp, #408
    ldr x9, [x16]
    movz x10, #1
    and x9, x9, x10
    str x9, [fp, #-168]
    str x20, [fp, #-184]
    str x21, [fp, #-176]
    b LBB_101_77
LBB_101_83:
LBB_101_84:
    movz x27, #0
    b LBB_101_1
LBB_101_85:
    ldr x24, [fp, #-184]
    ldr x23, [fp, #-176]
    ldr x9, [fp, #-168]
    str x9, [fp, #-104]
    sub x16, fp, #304
    ldr x22, [x16]
    b LBB_101_64
LBB_101_86:
LBB_101_87:
    ldr x20, [x28, #40]
    ldr x25, [x20]
    ldr x20, [x28, #40]
    ldr x21, [x20]
    ldr x20, [x28, #40]
    add x20, x20, #8
    ldr x20, [x20]
    add x26, x21, x20
    movz x24, #0
    movz x23, #0
    movz x22, #0
    b LBB_101_89
LBB_101_88:
LBB_101_89:
    cmp x25, x26
    cset x20, lt
    cmp x20, #0
    b.eq LBB_101_54
    b LBB_101_90
LBB_101_90:
    mov x0, x25
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    sub x16, fp, #400
    str x20, [x16]
    movz x0, #15
    mvn x0, x0
    mov x21, x0
    and x21, x20, x21
    movz x10, #2
    and x20, x20, x10
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    str x20, [fp, #-88]
    movz x10, #0
    cmp x24, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_101_92
    b LBB_101_93
LBB_101_91:
LBB_101_92:
    movz x10, #0
    cmp x23, x10
    cset x20, ne
    ldr x9, [fp, #-88]
    cmp x9, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_101_94
    b LBB_101_95
LBB_101_93:
    movz x10, #0
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_101_100
    b LBB_101_101
LBB_101_94:
    movz x27, #0
    b LBB_101_1
LBB_101_95:
    mov x0, x25
    movz x1, #8
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    cmp x20, x24
    cset x20, ne
    cmp x20, #0
    b.ne LBB_101_97
    b LBB_101_93
LBB_101_96:
LBB_101_97:
    movz x27, #0
    b LBB_101_1
LBB_101_98:
LBB_101_99:
LBB_101_100:
    str x26, [fp, #-160]
    str x24, [fp, #-152]
    str x23, [fp, #-136]
    b LBB_101_102
LBB_101_101:
    movz x10, #32
    cmp x21, x10
    cset x9, lt
    str x9, [fp, #-232]
    movz x10, #15
    and x20, x21, x10
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    ldr x9, [fp, #-232]
    orr x20, x9, x20
    cmp x20, #0
    b.ne LBB_101_103
    b LBB_101_104
LBB_101_102:
    add x20, x22, #1
    sub x16, fp, #280
    str x20, [x16]
    movz x10, #41248
    movk x10, #7, lsl #16
    cmp x20, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_101_109
    b LBB_101_110
LBB_101_103:
    movz x27, #0
    b LBB_101_1
LBB_101_104:
    add x20, x25, x21
    cmp x20, x26
    cset x9, gt
    str x9, [fp, #-208]
    ldr x9, [fp, #-208]
    cmp x9, #0
    b.ne LBB_101_106
    b LBB_101_107
LBB_101_105:
LBB_101_106:
    movz x27, #0
    b LBB_101_1
LBB_101_107:
    sub x16, fp, #400
    ldr x9, [x16]
    movz x10, #1
    and x9, x9, x10
    str x9, [fp, #-136]
    str x20, [fp, #-160]
    str x21, [fp, #-152]
    b LBB_101_102
LBB_101_108:
LBB_101_109:
    movz x27, #0
    b LBB_101_1
LBB_101_110:
    ldr x25, [fp, #-160]
    ldr x24, [fp, #-152]
    ldr x23, [fp, #-136]
    sub x16, fp, #280
    ldr x22, [x16]
    b LBB_101_89
LBB_101_111:
LBB_101_112:
    movz x0, #0
    add sp, sp, #464
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _heap_destroy
.p2align 2
_heap_destroy:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_102_9999
    bl ___vir_stack_overflow
LBB_102_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_102_0:
    ldr x20, [x28, #48]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_102_3
    b LBB_102_4
LBB_102_1:
    movz x19, #0
    mov x0, x27
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_102_2:
    mov x19, x26
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_102_3:
    movz x27, #0
    b LBB_102_1
LBB_102_4:
    movz x19, #0
    bl _tlsf_seg_count
    mov x25, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_102_6
    b LBB_102_7
LBB_102_5:
LBB_102_6:
    movz x24, #0
    b LBB_102_8
LBB_102_7:
    mov x26, x20
    b LBB_102_2
LBB_102_8:
    cmp x24, x25
    cset x20, lt
    cmp x20, #0
    b.eq LBB_102_10
    b LBB_102_9
LBB_102_9:
    movz x19, #0
    mov x0, x24
    bl _tlsf_seg_base
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_102_11
    b LBB_102_12
LBB_102_10:
    movz x19, #0
    bl _tlsf_direct_count
    str x0, [fp, #-112]
    mov x23, x19
    cmp x23, #0
    b.eq LBB_102_19
    b LBB_102_20
LBB_102_11:
    movz x19, #0
    mov x0, x24
    bl _tlsf_seg_size
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_102_13
    b LBB_102_14
LBB_102_12:
    ldr x26, [fp, #-88]
    b LBB_102_2
LBB_102_13:
    str x21, [fp, #-104]
    movz x10, #0
    cmp x22, x10
    cset x9, ne
    str x9, [fp, #-96]
    movz x10, #0
    cmp x21, x10
    cset x21, gt
    ldr x9, [fp, #-96]
    and x21, x9, x21
    cmp x21, #0
    b.ne LBB_102_15
    b LBB_102_16
LBB_102_14:
    mov x26, x20
    b LBB_102_2
LBB_102_15:
    movz x19, #0
    mov x0, x22
    ldr x1, [fp, #-104]
    bl _page_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_102_16
    b LBB_102_18
LBB_102_16:
    add x24, x24, #1
    b LBB_102_8
LBB_102_17:
LBB_102_18:
    mov x26, x20
    b LBB_102_2
LBB_102_19:
    ldr x21, [fp, #-112]
    movz x20, #0
    b LBB_102_21
LBB_102_20:
    mov x26, x23
    b LBB_102_2
LBB_102_21:
    cmp x20, x21
    cset x22, lt
    cmp x22, #0
    b.eq LBB_102_23
    b LBB_102_22
LBB_102_22:
    movz x10, #4
    lsl x22, x20, x10
    movz x9, #36624
    add x23, x9, x22
    ldr x22, [x28, #48]
    mov x0, x22
    mov x1, x23
    add x9, x0, x1
    ldr x0, [x9]
    mov x25, x0
    mov x24, x25
    ldr x22, [x28, #48]
    add x23, x23, #8
    mov x0, x22
    mov x1, x23
    add x9, x0, x1
    ldr x0, [x9]
    mov x23, x0
    mov x22, x23
    movz x10, #0
    cmp x25, x10
    cset x25, ne
    movz x10, #0
    cmp x23, x10
    cset x23, gt
    and x23, x25, x23
    cmp x23, #0
    b.ne LBB_102_24
    b LBB_102_25
LBB_102_23:
    ldr x23, [x28, #56]
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    cmp x23, #0
    b.ne LBB_102_28
    b LBB_102_29
LBB_102_24:
    movz x19, #0
    mov x0, x24
    mov x1, x22
    bl _vm_free
    mov x22, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_102_25
    b LBB_102_27
LBB_102_25:
    add x20, x20, #1
    b LBB_102_21
LBB_102_26:
LBB_102_27:
    mov x26, x22
    b LBB_102_2
LBB_102_28:
    ldr x21, [x28, #56]
    ldr x20, [x28, #64]
    movz x10, #4
    lsl x20, x20, x10
    movz x19, #0
    mov x0, x21
    mov x1, x20
    bl _page_free
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_102_29
    b LBB_102_31
LBB_102_29:
    movz x10, #0
    str x10, [x28, #56]
    movz x10, #0
    str x10, [x28, #64]
    ldr x20, [x28, #48]
    movz x19, #0
    mov x0, x20
    movz x1, #0
    movk x1, #1, lsl #16
    bl _page_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_102_32
    b LBB_102_33
LBB_102_30:
LBB_102_31:
    mov x26, x21
    b LBB_102_2
LBB_102_32:
    movz x10, #0
    str x10, [x28, #48]
    ldr x21, [x28, #40]
    movz x9, #0
    str x9, [x21]
    ldr x21, [x28, #40]
    add x21, x21, #8
    movz x9, #0
    str x9, [x21]
    ldr x21, [x28, #40]
    add x21, x21, #24
    movz x9, #0
    str x9, [x21]
    ldr x21, [x28, #40]
    add x21, x21, #32
    movz x9, #0
    str x9, [x21]
    movz x10, #0
    str x10, [x28, #80]
    movz x27, #1
    b LBB_102_1
LBB_102_33:
    mov x26, x20
    b LBB_102_2
LBB_102_34:
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _req_arena_alloc
.p2align 2
_req_arena_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_103_9999
    bl ___vir_stack_overflow
LBB_103_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_103_0:
    mov x22, x0
    movz x10, #0
    cmp x22, x10
    cset x21, le
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x22, x10
    cset x20, gt
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_103_3
    b LBB_103_4
LBB_103_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_103_2:
LBB_103_3:
    movz x21, #0
    b LBB_103_1
LBB_103_4:
    add x20, x22, #16
    add x23, x20, #15
    movz x0, #15
    mvn x0, x0
    mov x20, x0
    and x24, x23, x20
    mov x20, x24
    ldr x23, [x28, #104]
    add x24, x23, x24
    ldr x23, [x28, #96]
    cmp x24, x23
    cset x23, gt
    cmp x23, #0
    b.ne LBB_103_6
    b LBB_103_7
LBB_103_5:
LBB_103_6:
    movz x21, #0
    b LBB_103_1
LBB_103_7:
    ldr x24, [x28, #88]
    ldr x23, [x28, #104]
    add x24, x24, x23
    ldr x23, [x28, #104]
    add x23, x23, x20
    str x23, [x28, #104]
    mov x0, x24
    movz x1, #0
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    mov x0, x24
    movz x1, #8
    movz x2, #1
    add x9, x0, x1
    str x2, [x9]
    add x21, x24, #16
    b LBB_103_1
LBB_103_8:
LBB_103_9:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _rt_request_begin
.p2align 2
_rt_request_begin:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_104_9999
    bl ___vir_stack_overflow
LBB_104_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_104_0:
    ldr x20, [x28, #88]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_104_3
    b LBB_104_4
LBB_104_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_104_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_104_3:
    ldr x21, [x28, #96]
    movz x19, #0
    mov x0, x21
    bl _page_alloc
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_104_5
    b LBB_104_6
LBB_104_4:
    movz x10, #0
    str x10, [x28, #104]
    movz x10, #1
    str x10, [x28, #112]
    b LBB_104_1
LBB_104_5:
    str x22, [x28, #88]
    b LBB_104_4
LBB_104_6:
    mov x20, x21
    b LBB_104_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _rt_request_end
.p2align 2
_rt_request_end:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_105_9999
    bl ___vir_stack_overflow
LBB_105_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_105_0:
    movz x10, #0
    str x10, [x28, #112]
    movz x10, #0
    str x10, [x28, #104]
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_105_1:
LBB_105_2:

.globl _vir_alloc
.p2align 2
_vir_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_106_9999
    bl ___vir_stack_overflow
LBB_106_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_106_0:
    mov x22, x0
    ldr x20, [x28, #112]
    movz x10, #1
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_106_3
    b LBB_106_4
LBB_106_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_106_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_106_3:
    ldr x23, [x28, #88]
    movz x10, #0
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_106_5
    b LBB_106_6
LBB_106_4:
    ldr x23, [x28, #80]
    movz x10, #0
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_106_14
    b LBB_106_15
LBB_106_5:
    ldr x23, [x28, #96]
    movz x19, #0
    mov x0, x23
    bl _page_alloc
    mov x26, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_106_7
    b LBB_106_8
LBB_106_6:
    movz x19, #0
    mov x0, x22
    bl _req_arena_alloc
    mov x24, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_106_9
    b LBB_106_10
LBB_106_7:
    str x26, [x28, #88]
    b LBB_106_6
LBB_106_8:
    mov x20, x25
    b LBB_106_2
LBB_106_9:
    mov x25, x24
    movz x10, #0
    cmp x24, x10
    cset x24, ne
    cmp x24, #0
    b.ne LBB_106_11
    b LBB_106_4
LBB_106_10:
    mov x20, x23
    b LBB_106_2
LBB_106_11:
    mov x21, x25
    b LBB_106_1
LBB_106_12:
LBB_106_13:
LBB_106_14:
    movz x19, #0
    movz x0, #0
    movk x0, #64, lsl #16
    bl _heap_init
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_106_16
    b LBB_106_17
LBB_106_15:
    movz x19, #0
    mov x0, x22
    bl _heap_alloc
    mov x24, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_106_18
    b LBB_106_19
LBB_106_16:
    movz x10, #1
    str x10, [x28, #80]
    b LBB_106_15
LBB_106_17:
    mov x20, x25
    b LBB_106_2
LBB_106_18:
    mov x21, x24
    b LBB_106_1
LBB_106_19:
    mov x20, x23
    b LBB_106_2
LBB_106_20:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _vir_free
.p2align 2
_vir_free:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_107_9999
    bl ___vir_stack_overflow
LBB_107_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_107_0:
    mov x21, x0
    movz x10, #0
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_107_1
    b LBB_107_4
LBB_107_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_107_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_107_3:
LBB_107_4:
    ldr x22, [x28, #88]
    movz x10, #0
    cmp x22, x10
    cset x23, ne
    ldr x22, [x28, #88]
    cmp x21, x22
    cset x22, ge
    and x24, x23, x22
    ldr x23, [x28, #88]
    ldr x22, [x28, #96]
    add x22, x23, x22
    cmp x21, x22
    cset x22, lt
    and x22, x24, x22
    cmp x22, #0
    b.ne LBB_107_1
    b LBB_107_7
LBB_107_5:
LBB_107_6:
LBB_107_7:
    movz x19, #0
    mov x0, x21
    bl _heap_free
    mov x22, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_107_1
    b LBB_107_10
LBB_107_8:
LBB_107_9:
LBB_107_10:
    mov x20, x22
    b LBB_107_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _vir_realloc
.p2align 2
_vir_realloc:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_108_9999
    bl ___vir_stack_overflow
LBB_108_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_108_0:
    mov x27, x0
    mov x26, x1
    movz x10, #0
    cmp x27, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_108_3
    b LBB_108_4
LBB_108_1:
    movz x19, #0
    mov x0, x25
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_108_2:
    mov x19, x24
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_108_3:
    movz x19, #0
    mov x0, x26
    bl _vir_alloc
    str x0, [fp, #-96]
    mov x23, x19
    cmp x23, #0
    b.eq LBB_108_5
    b LBB_108_6
LBB_108_4:
    ldr x20, [x28, #88]
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    ldr x21, [x28, #88]
    cmp x27, x21
    cset x21, ge
    and x22, x20, x21
    ldr x21, [x28, #88]
    ldr x20, [x28, #96]
    add x20, x21, x20
    cmp x27, x20
    cset x20, lt
    and x20, x22, x20
    cmp x20, #0
    b.ne LBB_108_8
    b LBB_108_9
LBB_108_5:
    ldr x25, [fp, #-96]
    b LBB_108_1
LBB_108_6:
    mov x24, x23
    b LBB_108_2
LBB_108_7:
LBB_108_8:
    sub x20, x27, #16
    mov x0, x20
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x23, x0
    movz x19, #0
    mov x0, x26
    bl _req_arena_alloc
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_108_10
    b LBB_108_11
LBB_108_9:
    ldr x22, [x28, #80]
    movz x10, #0
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_108_25
    b LBB_108_26
LBB_108_10:
    str x21, [fp, #-88]
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_108_12
    b LBB_108_13
LBB_108_11:
    mov x24, x20
    b LBB_108_2
LBB_108_12:
    cmp x23, x26
    cset x20, gt
    cmp x20, #0
    b.ne LBB_108_14
    mov x22, x23
    b LBB_108_15
LBB_108_13:
    movz x19, #0
    mov x0, x26
    bl _heap_alloc
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_108_17
    b LBB_108_18
LBB_108_14:
    mov x22, x26
    b LBB_108_15
LBB_108_15:
    ldr x0, [fp, #-88]
    mov x1, x27
    mov x2, x22
    mov x9, x0
    mov x10, x1
    mov x11, x2
LBB_108_32:
    movz x14, #8
    cmp x11, x14
    b.lt LBB_108_33
    ldr x12, [x10]
    add x10, x10, #8
    str x12, [x9]
    add x9, x9, #8
    sub x11, x11, #8
    b LBB_108_32
LBB_108_33:
    cmp x11, #0
    b.le LBB_108_34
    ldrb w12, [x10]
    add x10, x10, #1
    strb w12, [x9]
    add x9, x9, #1
    sub x11, x11, #1
    b LBB_108_33
LBB_108_34:
    mov x22, x0
    ldr x25, [fp, #-88]
    b LBB_108_1
LBB_108_16:
LBB_108_17:
    mov x22, x21
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_108_19
    b LBB_108_20
LBB_108_18:
    mov x24, x20
    b LBB_108_2
LBB_108_19:
    cmp x23, x26
    cset x20, gt
    cmp x20, #0
    b.ne LBB_108_21
    b LBB_108_22
LBB_108_20:
    movz x25, #0
    b LBB_108_1
LBB_108_21:
    mov x23, x26
    b LBB_108_22
LBB_108_22:
    mov x0, x22
    mov x1, x27
    mov x2, x23
    mov x9, x0
    mov x10, x1
    mov x11, x2
LBB_108_35:
    movz x14, #8
    cmp x11, x14
    b.lt LBB_108_36
    ldr x12, [x10]
    add x10, x10, #8
    str x12, [x9]
    add x9, x9, #8
    sub x11, x11, #8
    b LBB_108_35
LBB_108_36:
    cmp x11, #0
    b.le LBB_108_37
    ldrb w12, [x10]
    add x10, x10, #1
    strb w12, [x9]
    add x9, x9, #1
    sub x11, x11, #1
    b LBB_108_36
LBB_108_37:
    mov x20, x0
    mov x25, x22
    b LBB_108_1
LBB_108_23:
LBB_108_24:
LBB_108_25:
    movz x19, #0
    movz x0, #0
    movk x0, #64, lsl #16
    bl _heap_init
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_108_27
    b LBB_108_28
LBB_108_26:
    movz x19, #0
    mov x0, x27
    mov x1, x26
    bl _heap_realloc
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_108_29
    b LBB_108_30
LBB_108_27:
    movz x10, #1
    str x10, [x28, #80]
    b LBB_108_26
LBB_108_28:
    mov x24, x22
    b LBB_108_2
LBB_108_29:
    mov x25, x21
    b LBB_108_1
LBB_108_30:
    mov x24, x20
    b LBB_108_2
LBB_108_31:
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _alloc
.p2align 2
_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_109_9999
    bl ___vir_stack_overflow
LBB_109_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_109_0:
    mov x20, x0
    movz x19, #0
    mov x0, x20
    bl _vir_alloc
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_109_3
    b LBB_109_4
LBB_109_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_109_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_109_3:
    mov x21, x23
    b LBB_109_1
LBB_109_4:
    mov x20, x22
    b LBB_109_2
LBB_109_5:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _free
.p2align 2
_free:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_110_9999
    bl ___vir_stack_overflow
LBB_110_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_110_0:
    mov x20, x0
    movz x19, #0
    mov x0, x20
    bl _vir_free
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_110_1
    b LBB_110_4
LBB_110_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_110_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_110_3:
LBB_110_4:
    mov x20, x21
    b LBB_110_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _realloc
.p2align 2
_realloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_111_9999
    bl ___vir_stack_overflow
LBB_111_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_111_0:
    mov x21, x0
    mov x20, x1
    movz x19, #0
    mov x0, x21
    mov x1, x20
    bl _vir_realloc
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_111_3
    b LBB_111_4
LBB_111_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_111_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_111_3:
    mov x21, x23
    b LBB_111_1
LBB_111_4:
    mov x20, x22
    b LBB_111_2
LBB_111_5:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _alloc_zeroed
.p2align 2
_alloc_zeroed:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_112_9999
    bl ___vir_stack_overflow
LBB_112_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_112_0:
    mov x22, x0
    movz x19, #0
    mov x0, x22
    bl _vir_alloc
    mov x24, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_112_3
    b LBB_112_4
LBB_112_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_112_2:
    mov x19, x23
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_112_3:
    mov x20, x24
    movz x10, #0
    cmp x24, x10
    cset x24, ne
    cmp x24, #0
    b.ne LBB_112_5
    b LBB_112_6
LBB_112_4:
    mov x23, x25
    b LBB_112_2
LBB_112_5:
    movz x24, #0
    b LBB_112_7
LBB_112_6:
    mov x21, x20
    b LBB_112_1
LBB_112_7:
    cmp x24, x22
    cset x23, lt
    cmp x23, #0
    b.eq LBB_112_6
    b LBB_112_8
LBB_112_8:
    mov x0, x20
    mov x1, x24
    movz x2, #0
    add x9, x0, x1
    strb w2, [x9]
    add x24, x24, #1
    b LBB_112_7
LBB_112_9:
LBB_112_10:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _rt_promote_graph
.p2align 2
_rt_promote_graph:
    ldr x9, [x28, #32760]
    add x9, x9, #224
    cmp sp, x9
    b.hi LBB_113_9999
    bl ___vir_stack_overflow
LBB_113_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #144
LBB_113_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x10, #0
    movk x10, #1, lsl #16
    cmp x27, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_113_3
    b LBB_113_4
LBB_113_1:
    movz x19, #0
    mov x0, x24
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_113_2:
    ldr x19, [fp, #-128]
    movz x0, #0
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_113_3:
    mov x24, x27
    b LBB_113_1
LBB_113_4:
    movz x10, #0
    cmp x26, x10
    cset x21, le
    cmp x25, x26
    cset x20, le
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_113_6
    b LBB_113_7
LBB_113_5:
LBB_113_6:
    mov x24, x27
    b LBB_113_1
LBB_113_7:
    cmp x27, x26
    cset x21, lt
    cmp x27, x25
    cset x20, ge
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_113_9
    b LBB_113_10
LBB_113_8:
LBB_113_9:
    mov x24, x27
    b LBB_113_1
LBB_113_10:
    sub x20, x27, #16
    str x20, [fp, #-88]
    mov x0, x20
    movz x1, #8
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    movz x10, #65535
    movk x10, #65535, lsl #16
    movk x10, #65535, lsl #32
    movk x10, #65535, lsl #48
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_113_12
    b LBB_113_13
LBB_113_11:
LBB_113_12:
    ldr x0, [fp, #-88]
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    mov x24, x20
    b LBB_113_1
LBB_113_13:
    ldr x0, [fp, #-88]
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    mov x21, x22
    movz x10, #16
    cmp x22, x10
    cset x23, ge
    movz x10, #0
    movk x10, #1024, lsl #16
    cmp x22, x10
    cset x20, le
    and x20, x23, x20
    movz x10, #15
    and x22, x22, x10
    movz x10, #0
    cmp x22, x10
    cset x22, eq
    and x20, x20, x22
    cmp x20, #0
    b.ne LBB_113_15
    b LBB_113_16
LBB_113_14:
LBB_113_15:
    sub x23, x21, #16
    b LBB_113_17
LBB_113_16:
    mov x0, x27
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x21, x0
    mov x22, x21
    movz x10, #0
    cmp x21, x10
    cset x20, ge
    movz x10, #0
    movk x10, #128, lsl #16
    cmp x21, x10
    cset x21, lt
    and x20, x20, x21
    cmp x20, #0
    b.ne LBB_113_18
    b LBB_113_19
LBB_113_17:
    mov x0, x26
    movz x1, #80
    add x9, x0, x1
    ldr x0, [x9]
    mov x21, x0
    movz x10, #0
    cmp x21, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_113_21
    b LBB_113_22
LBB_113_18:
    movz x10, #3
    lsl x20, x22, x10
    movz x9, #16
    add x20, x9, x20
    add x20, x20, #15
    movz x10, #65520
    movk x10, #65535, lsl #16
    movk x10, #65535, lsl #32
    movk x10, #65535, lsl #48
    and x23, x20, x10
    b LBB_113_20
LBB_113_19:
    movz x23, #32
    b LBB_113_20
LBB_113_20:
    b LBB_113_17
LBB_113_21:
    mov x0, x26
    movz x1, #24
    add x9, x0, x1
    ldr x0, [x9]
    mov x20, x0
    mov x21, x20
    b LBB_113_22
LBB_113_22:
    add x20, x23, #16
    sub x21, x21, x20
    movz x10, #65520
    movk x10, #65535, lsl #16
    movk x10, #65535, lsl #32
    movk x10, #65535, lsl #48
    and x21, x21, x10
    mov x0, x26
    movz x1, #80
    mov x2, x21
    add x9, x0, x1
    str x2, [x9]
    mov x0, x21
    movz x1, #0
    mov x2, x20
    add x9, x0, x1
    str x2, [x9]
    mov x0, x21
    movz x1, #8
    movz x2, #1
    add x9, x0, x1
    str x2, [x9]
    add x22, x21, #16
    movz x10, #32
    cmp x23, x10
    cset x20, ge
    cmp x20, #0
    b.ne LBB_113_23
    b LBB_113_24
LBB_113_23:
    mov x0, x22
    mov x1, x27
    mov x2, x23
    mov x9, x0
    mov x10, x1
    mov x11, x2
LBB_113_37:
    movz x14, #8
    cmp x11, x14
    b.lt LBB_113_38
    ldr x12, [x10]
    add x10, x10, #8
    str x12, [x9]
    add x9, x9, #8
    sub x11, x11, #8
    b LBB_113_37
LBB_113_38:
    cmp x11, #0
    b.le LBB_113_39
    ldrb w12, [x10]
    add x10, x10, #1
    strb w12, [x9]
    add x9, x9, #1
    sub x11, x11, #1
    b LBB_113_38
LBB_113_39:
    mov x20, x0
    b LBB_113_25
LBB_113_24:
    movz x21, #0
    b LBB_113_26
LBB_113_25:
    ldr x0, [fp, #-88]
    movz x1, #8
    movz x2, #65535
    movk x2, #65535, lsl #16
    movk x2, #65535, lsl #32
    movk x2, #65535, lsl #48
    add x9, x0, x1
    str x2, [x9]
    ldr x0, [fp, #-88]
    movz x1, #0
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    movz x20, #0
    b LBB_113_29
LBB_113_26:
    cmp x21, x23
    cset x9, lt
    str x9, [fp, #-112]
    ldr x9, [fp, #-112]
    cmp x9, #0
    b.eq LBB_113_25
    b LBB_113_27
LBB_113_27:
    mov x0, x27
    mov x1, x21
    add x9, x0, x1
    ldr x0, [x9]
    str x0, [fp, #-104]
    mov x0, x22
    mov x1, x21
    ldr x2, [fp, #-104]
    add x9, x0, x1
    str x2, [x9]
    add x21, x21, #8
    b LBB_113_26
LBB_113_28:
LBB_113_29:
    cmp x20, x23
    cset x21, lt
    cmp x21, #0
    b.eq LBB_113_31
    b LBB_113_30
LBB_113_30:
    mov x0, x22
    mov x1, x20
    add x9, x0, x1
    ldr x0, [x9]
    mov x27, x0
    str x27, [fp, #-120]
    movz x10, #0
    movk x10, #1, lsl #16
    cmp x27, x10
    cset x9, ge
    str x9, [fp, #-96]
    cmp x27, x26
    cset x21, ge
    ldr x9, [fp, #-96]
    and x21, x9, x21
    cmp x27, x25
    cset x27, lt
    and x21, x21, x27
    cmp x21, #0
    b.ne LBB_113_32
    b LBB_113_33
LBB_113_31:
    mov x24, x22
    b LBB_113_1
LBB_113_32:
    movz x19, #0
    ldr x0, [fp, #-120]
    mov x1, x26
    mov x2, x25
    bl _rt_promote_graph
    mov x27, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_113_34
    b LBB_113_35
LBB_113_33:
    add x20, x20, #8
    b LBB_113_29
LBB_113_34:
    mov x0, x22
    mov x1, x20
    mov x2, x27
    add x9, x0, x1
    str x2, [x9]
    b LBB_113_33
LBB_113_35:
    str x21, [fp, #-128]
    b LBB_113_2
LBB_113_36:
    movz x0, #0
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _rt_heap_used
.p2align 2
_rt_heap_used:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_114_9999
    bl ___vir_stack_overflow
LBB_114_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_114_0:
    ldr x20, [x28, #40]
    add x20, x20, #24
    ldr x0, [x20]
    movz x19, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_114_1:
LBB_114_2:
LBB_114_3:

.globl _q80RequiredRowBytes
.p2align 2
_q80RequiredRowBytes:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_115_9999
    bl ___vir_stack_overflow
LBB_115_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_115_0:
    mov x24, x0
    movz x10, #0
    cmp x24, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_115_12
    b LBB_115_3
LBB_115_1:
    movz x19, #0
    mov x0, x22
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_115_2:
LBB_115_3:
    movz x10, #31
    and x20, x24, x10
    movz x10, #0
    cmp x20, x10
    cset x23, ne
    b LBB_115_4
LBB_115_4:
    cmp x23, #0
    b.ne LBB_115_5
    b LBB_115_6
LBB_115_5:
    movz x22, #0
    b LBB_115_1
LBB_115_6:
    movz x10, #32
    sdiv x20, x24, x10
    mov x21, x20
    movz x10, #13107
    movk x10, #13107, lsl #16
    movk x10, #13107, lsl #32
    movk x10, #819, lsl #48
    cmp x20, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_115_8
    b LBB_115_9
LBB_115_7:
LBB_115_8:
    movz x22, #0
    b LBB_115_1
LBB_115_9:
    movz x10, #40
    mul x22, x21, x10
    b LBB_115_1
LBB_115_10:
LBB_115_11:
LBB_115_12:
    movz x23, #1
    b LBB_115_4
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _q80ValidateView
.p2align 2
_q80ValidateView:
    ldr x9, [x28, #32760]
    add x9, x9, #304
    cmp sp, x9
    b.hi LBB_116_9999
    bl ___vir_stack_overflow
LBB_116_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #224
LBB_116_0:
    mov x27, x0
    ldr x20, [x27]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_116_3
    b LBB_116_4
LBB_116_1:
    movz x19, #0
    ldr x0, [fp, #-128]
    add sp, sp, #224
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_116_2:
    ldr x19, [fp, #-216]
    movz x0, #0
    add sp, sp, #224
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_116_3:
    movz x9, #1
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_4:
    add x20, x27, #96
    ldr x21, [x20]
    movz x10, #0
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_116_6
    b LBB_116_7
LBB_116_5:
LBB_116_6:
    movz x9, #2
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_7:
    ldr x21, [x20]
    mov x0, x21
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    add x21, x27, #104
    ldr x21, [x21]
    cmp x22, x21
    cset x21, ne
    cmp x21, #0
    b.ne LBB_116_9
    b LBB_116_10
LBB_116_8:
LBB_116_9:
    movz x9, #3
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_10:
    add x20, x27, #32
    ldr x20, [x20]
    movz x10, #80
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_116_12
    b LBB_116_13
LBB_116_11:
LBB_116_12:
    movz x9, #4
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_13:
    add x20, x27, #80
    ldr x20, [x20]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_116_15
    b LBB_116_16
LBB_116_14:
LBB_116_15:
    movz x9, #5
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_16:
    add x20, x27, #88
    ldr x20, [x20]
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_116_18
    b LBB_116_19
LBB_116_17:
LBB_116_18:
    movz x9, #17
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_19:
    add x20, x27, #40
    ldr x20, [x20]
    movz x10, #2
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_116_21
    b LBB_116_22
LBB_116_20:
LBB_116_21:
    movz x9, #6
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_22:
    add x26, x27, #48
    ldr x20, [x26]
    movz x10, #0
    cmp x20, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_116_79
    b LBB_116_24
LBB_116_23:
LBB_116_24:
    add x20, x27, #56
    ldr x20, [x20]
    movz x10, #0
    cmp x20, x10
    cset x20, le
    str x20, [fp, #-208]
    b LBB_116_25
LBB_116_25:
    ldr x9, [fp, #-208]
    cmp x9, #0
    b.ne LBB_116_80
    b LBB_116_26
LBB_116_26:
    add x20, x27, #56
    ldr x20, [x20]
    movz x10, #31
    and x20, x20, x10
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    str x20, [fp, #-192]
    b LBB_116_27
LBB_116_27:
    ldr x9, [fp, #-192]
    cmp x9, #0
    b.ne LBB_116_28
    b LBB_116_29
LBB_116_28:
    movz x9, #7
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_29:
    add x25, x27, #8
    ldr x20, [x25]
    movz x10, #0
    cmp x20, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_116_81
    b LBB_116_31
LBB_116_30:
LBB_116_31:
    add x20, x27, #24
    ldr x20, [x20]
    movz x10, #0
    cmp x20, x10
    cset x20, le
    str x20, [fp, #-184]
    b LBB_116_32
LBB_116_32:
    ldr x9, [fp, #-184]
    cmp x9, #0
    b.ne LBB_116_33
    b LBB_116_34
LBB_116_33:
    movz x9, #9
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_34:
    add x24, x27, #16
    ldr x20, [x24]
    movz x10, #0
    cmp x20, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_116_82
    b LBB_116_36
LBB_116_35:
LBB_116_36:
    ldr x21, [x24]
    ldr x20, [x25]
    cmp x21, x20
    cset x20, gt
    str x20, [fp, #-176]
    b LBB_116_37
LBB_116_37:
    ldr x9, [fp, #-176]
    cmp x9, #0
    b.ne LBB_116_38
    b LBB_116_39
LBB_116_38:
    movz x9, #8
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_39:
    add x23, x27, #24
    ldr x21, [x23]
    ldr x20, [x25]
    ldr x22, [x24]
    sub x20, x20, x22
    cmp x21, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_116_41
    b LBB_116_42
LBB_116_40:
LBB_116_41:
    movz x9, #9
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_42:
    add x22, x27, #72
    ldr x20, [x22]
    movz x10, #8
    cmp x20, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_116_83
    b LBB_116_44
LBB_116_43:
LBB_116_44:
    ldr x21, [x22]
    sub x20, x21, #1
    and x20, x21, x20
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    str x20, [fp, #-168]
    b LBB_116_45
LBB_116_45:
    ldr x9, [fp, #-168]
    cmp x9, #0
    b.ne LBB_116_46
    b LBB_116_47
LBB_116_46:
    movz x9, #11
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_47:
    ldr x20, [x27]
    str x20, [fp, #-104]
    movz x10, #0
    cmp x20, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_116_84
    b LBB_116_49
LBB_116_48:
LBB_116_49:
    ldr x21, [x24]
    movz x9, #65535
    movk x9, #65535, lsl #16
    movk x9, #65535, lsl #32
    movk x9, #32767, lsl #48
    ldr x10, [fp, #-104]
    sub x20, x9, x10
    cmp x21, x20
    cset x20, gt
    str x20, [fp, #-200]
    b LBB_116_50
LBB_116_50:
    ldr x9, [fp, #-200]
    cmp x9, #0
    b.ne LBB_116_51
    b LBB_116_52
LBB_116_51:
    movz x9, #12
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_52:
    ldr x20, [x24]
    ldr x9, [fp, #-104]
    add x20, x9, x20
    ldr x21, [x23]
    movz x9, #65535
    movk x9, #65535, lsl #16
    movk x9, #65535, lsl #32
    movk x9, #32767, lsl #48
    sub x20, x9, x20
    cmp x21, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_116_54
    b LBB_116_55
LBB_116_53:
LBB_116_54:
    movz x9, #12
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_55:
    ldr x21, [x22]
    ldr x9, [fp, #-104]
    sdiv x16, x9, x21
    msub x20, x16, x21, x9
    ldr x10, [x24]
    str x10, [fp, #-144]
    ldr x9, [fp, #-144]
    sdiv x16, x9, x21
    msub x9, x16, x21, x9
    str x9, [fp, #-136]
    ldr x10, [fp, #-136]
    add x20, x20, x10
    sdiv x16, x20, x21
    msub x20, x16, x21, x20
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_116_57
    b LBB_116_58
LBB_116_56:
LBB_116_57:
    movz x9, #11
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_58:
    add x20, x27, #56
    ldr x20, [x20]
    movz x19, #0
    mov x0, x20
    bl _q80RequiredRowBytes
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_116_60
    b LBB_116_61
LBB_116_59:
LBB_116_60:
    str x20, [fp, #-112]
    movz x10, #0
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_116_62
    b LBB_116_63
LBB_116_61:
    str x21, [fp, #-216]
    b LBB_116_2
LBB_116_62:
    movz x9, #12
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_63:
    add x21, x27, #64
    ldr x20, [x21]
    ldr x10, [fp, #-112]
    cmp x20, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_116_85
    b LBB_116_65
LBB_116_64:
LBB_116_65:
    ldr x20, [x21]
    movz x10, #40
    sdiv x16, x20, x10
    msub x20, x16, x10, x20
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    str x20, [fp, #-160]
    b LBB_116_66
LBB_116_66:
    ldr x9, [fp, #-160]
    cmp x9, #0
    b.ne LBB_116_67
    b LBB_116_68
LBB_116_67:
    movz x9, #10
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_68:
    ldr x20, [x23]
    ldr x9, [fp, #-112]
    cmp x9, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_116_70
    b LBB_116_71
LBB_116_69:
LBB_116_70:
    movz x9, #9
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_71:
    ldr x20, [x26]
    movz x10, #1
    cmp x20, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_116_73
    b LBB_116_74
LBB_116_72:
LBB_116_73:
    ldr x20, [x26]
    sub x20, x20, #1
    ldr x10, [x23]
    str x10, [fp, #-96]
    ldr x9, [fp, #-96]
    ldr x10, [fp, #-112]
    sub x9, x9, x10
    str x9, [fp, #-88]
    ldr x10, [x21]
    str x10, [fp, #-152]
    ldr x9, [fp, #-88]
    ldr x10, [fp, #-152]
    sdiv x9, x9, x10
    str x9, [fp, #-120]
    ldr x10, [fp, #-120]
    cmp x20, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_116_75
    b LBB_116_74
LBB_116_74:
    movz x9, #0
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_75:
    movz x9, #9
    str x9, [fp, #-128]
    b LBB_116_1
LBB_116_76:
LBB_116_77:
LBB_116_78:
LBB_116_79:
    movz x9, #1
    str x9, [fp, #-208]
    b LBB_116_25
LBB_116_80:
    movz x9, #1
    str x9, [fp, #-192]
    b LBB_116_27
LBB_116_81:
    movz x9, #1
    str x9, [fp, #-184]
    b LBB_116_32
LBB_116_82:
    movz x9, #1
    str x9, [fp, #-176]
    b LBB_116_37
LBB_116_83:
    movz x9, #1
    str x9, [fp, #-168]
    b LBB_116_45
LBB_116_84:
    movz x9, #1
    str x9, [fp, #-200]
    b LBB_116_50
LBB_116_85:
    movz x9, #1
    str x9, [fp, #-160]
    b LBB_116_66
    movz x0, #0
    add sp, sp, #224
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _q80CreateView
.p2align 2
_q80CreateView:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_117_9999
    bl ___vir_stack_overflow
LBB_117_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_117_0:
    str x0, [fp, #-120]
    str x1, [fp, #-112]
    str x2, [fp, #-104]
    str x3, [fp, #-96]
    str x4, [fp, #-88]
    mov x27, x5
    mov x26, x6
    mov x25, x7
    ldr x24, [fp, #16]
    ldr x23, [fp, #24]
    ldr x22, [fp, #32]
    ldr x21, [fp, #40]
    movz x0, #112
    cmp x0, #0
    b.eq LBB_117_10
    b.lt LBB_117_9
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_117_9
    ldr x20, [x28]
    add x17, x20, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_117_9
    movz x11, #1
    stp x10, x11, [x20, #0]
    str x17, [x28]
    add x20, x20, #16
    b LBB_117_11
LBB_117_9:
    bl _rt_alloc
    mov x20, x0
    b LBB_117_11
LBB_117_10:
    ldr x20, [x28]
LBB_117_11:
    mov x0, x20
    mov x20, x0
    mov x0, x20
    movz x1, #0
    ldr x2, [fp, #-120]
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #8
    ldr x2, [fp, #-112]
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #16
    ldr x2, [fp, #-104]
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #24
    ldr x2, [fp, #-96]
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #32
    movz x2, #80
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #40
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #48
    ldr x2, [fp, #-88]
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #56
    mov x2, x27
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #64
    mov x2, x26
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #72
    mov x2, x25
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #80
    mov x2, x24
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #88
    mov x2, x23
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #96
    mov x2, x22
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #104
    mov x2, x21
    add x9, x0, x1
    str x2, [x9]
    mov x25, x20
    movz x19, #0
    mov x0, x20
    bl _q80ValidateView
    mov x21, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_117_3
    b LBB_117_4
LBB_117_1:
    movz x19, #0
    mov x0, x20
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_117_2:
    mov x19, x23
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_117_3:
    mov x22, x21
    movz x10, #0
    cmp x21, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_117_5
    b LBB_117_6
LBB_117_4:
    mov x23, x24
    b LBB_117_2
LBB_117_5:
    mov x0, x22
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    mov x23, x22
    b LBB_117_2
LBB_117_6:
    mov x20, x25
    b LBB_117_1
LBB_117_7:
LBB_117_8:
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _q80BlockAddress
.p2align 2
_q80BlockAddress:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_118_9999
    bl ___vir_stack_overflow
LBB_118_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_118_0:
    mov x24, x0
    mov x23, x1
    mov x22, x2
    ldr x20, [x24]
    mov x21, x20
    add x20, x24, #16
    ldr x20, [x20]
    add x21, x21, x20
    add x20, x24, #64
    ldr x20, [x20]
    mul x20, x23, x20
    add x21, x21, x20
    movz x10, #40
    mul x20, x22, x10
    add x20, x21, x20
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_118_1:
LBB_118_2:
LBB_118_3:

.globl _q80SignedByte
.p2align 2
_q80SignedByte:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_119_9999
    bl ___vir_stack_overflow
LBB_119_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_119_0:
    mov x21, x0
    mov x20, x1
    movz x9, #8
    add x20, x9, x20
    mov x0, x21
    mov x1, x20
    add x9, x0, x1
    ldrb w0, [x9]
    mov x21, x0
    mov x22, x21
    movz x10, #127
    cmp x21, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_119_3
    b LBB_119_4
LBB_119_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_119_2:
LBB_119_3:
    sub x21, x22, #256
    b LBB_119_4
LBB_119_4:
    mov x20, x21
    b LBB_119_1
LBB_119_5:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _q80ValidateKernelBuffers
.p2align 2
_q80ValidateKernelBuffers:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_120_9999
    bl ___vir_stack_overflow
LBB_120_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_120_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    mov x23, x3
    mov x22, x4
    movz x19, #0
    mov x0, x26
    bl _q80ValidateView
    mov x27, x0
    str x19, [fp, #-96]
    ldr x9, [fp, #-96]
    cmp x9, #0
    b.eq LBB_120_3
    b LBB_120_4
LBB_120_1:
    movz x19, #0
    mov x0, x21
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_120_2:
    mov x19, x20
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_120_3:
    str x27, [fp, #-88]
    movz x10, #0
    cmp x27, x10
    cset x27, ne
    cmp x27, #0
    b.ne LBB_120_5
    b LBB_120_6
LBB_120_4:
    ldr x20, [fp, #-96]
    b LBB_120_2
LBB_120_5:
    ldr x21, [fp, #-88]
    b LBB_120_1
LBB_120_6:
    movz x10, #0
    cmp x25, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_120_8
    b LBB_120_9
LBB_120_7:
LBB_120_8:
    movz x21, #13
    b LBB_120_1
LBB_120_9:
    movz x10, #0
    cmp x23, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_120_11
    b LBB_120_12
LBB_120_10:
LBB_120_11:
    movz x21, #14
    b LBB_120_1
LBB_120_12:
    add x20, x26, #56
    ldr x20, [x20]
    cmp x24, x20
    cset x20, lt
    cmp x20, #0
    b.ne LBB_120_14
    b LBB_120_15
LBB_120_13:
LBB_120_14:
    movz x21, #15
    b LBB_120_1
LBB_120_15:
    add x20, x26, #48
    ldr x20, [x20]
    cmp x22, x20
    cset x20, lt
    cmp x20, #0
    b.ne LBB_120_17
    b LBB_120_18
LBB_120_16:
LBB_120_17:
    movz x21, #16
    b LBB_120_1
LBB_120_18:
    movz x21, #0
    b LBB_120_1
LBB_120_19:
LBB_120_20:
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _q80GemvScalar
.p2align 2
_q80GemvScalar:
    ldr x9, [x28, #32760]
    add x9, x9, #336
    cmp sp, x9
    b.hi LBB_121_9999
    bl ___vir_stack_overflow
LBB_121_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #256
LBB_121_0:
    mov x27, x0
    str x1, [fp, #-184]
    mov x22, x2
    mov x26, x3
    mov x21, x4
    movz x19, #0
    mov x0, x27
    ldr x1, [fp, #-184]
    mov x2, x22
    mov x3, x26
    mov x4, x21
    bl _q80ValidateKernelBuffers
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_121_3
    b LBB_121_4
LBB_121_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #256
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_121_2:
    ldr x19, [fp, #-128]
    movz x0, #0
    add sp, sp, #256
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_121_3:
    mov x21, x23
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    cmp x23, #0
    b.ne LBB_121_5
    b LBB_121_6
LBB_121_4:
    str x22, [fp, #-128]
    b LBB_121_2
LBB_121_5:
    mov x0, x21
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    str x21, [fp, #-128]
    b LBB_121_2
LBB_121_6:
    add x21, x27, #56
    ldr x21, [x21]
    movz x10, #32
    sdiv x25, x21, x10
    movz x24, #0
    ldr x9, [fp, #-208]
    str x9, [fp, #-120]
    str x20, [fp, #-104]
    b LBB_121_8
LBB_121_7:
LBB_121_8:
    add x20, x27, #48
    ldr x20, [x20]
    cmp x24, x20
    cset x20, lt
    cmp x20, #0
    b.eq LBB_121_1
    b LBB_121_9
LBB_121_9:
    movz x23, #0
    movz x22, #0
    ldr x9, [fp, #-120]
    str x9, [fp, #-176]
    ldr x9, [fp, #-104]
    str x9, [fp, #-168]
    b LBB_121_11
LBB_121_10:
LBB_121_11:
    cmp x22, x25
    cset x20, lt
    cmp x20, #0
    b.eq LBB_121_13
    b LBB_121_12
LBB_121_12:
    movz x19, #0
    mov x0, x27
    mov x1, x24
    mov x2, x22
    bl _q80BlockAddress
    mov x21, x0
    str x19, [fp, #-152]
    ldr x9, [fp, #-152]
    cmp x9, #0
    b.eq LBB_121_14
    b LBB_121_15
LBB_121_13:
    movz x10, #3
    lsl x20, x24, x10
    add x20, x26, x20
    str x23, [x20]
    add x24, x24, #1
    ldr x9, [fp, #-176]
    str x9, [fp, #-120]
    ldr x9, [fp, #-168]
    str x9, [fp, #-104]
    b LBB_121_8
LBB_121_14:
    str x21, [fp, #-200]
    ldr x20, [x21]
    str x20, [fp, #-192]
    movz x10, #5
    lsl x20, x22, x10
    str x20, [fp, #-96]
    movz x21, #0
    movz x20, #0
    b LBB_121_16
LBB_121_15:
    ldr x9, [fp, #-152]
    str x9, [fp, #-128]
    b LBB_121_2
LBB_121_16:
    movz x10, #32
    cmp x21, x10
    cset x9, lt
    str x9, [fp, #-144]
    ldr x9, [fp, #-144]
    cmp x9, #0
    b.eq LBB_121_18
    b LBB_121_17
LBB_121_17:
    movz x19, #0
    ldr x0, [fp, #-200]
    mov x1, x21
    bl _q80SignedByte
    str x0, [fp, #-216]
    str x19, [fp, #-160]
    ldr x9, [fp, #-160]
    cmp x9, #0
    b.eq LBB_121_19
    b LBB_121_20
LBB_121_18:
    ldr x10, [fp, #-192]
    fmov d0, x20
    fmov d1, x10
    fmul d0, d0, d1
    fmov x9, d0
    str x9, [fp, #-136]
    ldr x10, [fp, #-136]
    fmov d0, x23
    fmov d1, x10
    fadd d0, d0, d1
    fmov x23, d0
    add x22, x22, #1
    str x21, [fp, #-176]
    str x20, [fp, #-168]
    b LBB_121_11
LBB_121_19:
    ldr x9, [fp, #-96]
    add x9, x9, x21
    str x9, [fp, #-112]
    ldr x9, [fp, #-112]
    movz x10, #3
    lsl x9, x9, x10
    str x9, [fp, #-240]
    ldr x9, [fp, #-184]
    ldr x10, [fp, #-240]
    add x9, x9, x10
    str x9, [fp, #-88]
    ldr x9, [fp, #-88]
    ldr x10, [x9]
    str x10, [fp, #-248]
    ldr x9, [fp, #-216]
    scvtf d0, x9
    fmov x9, d0
    str x9, [fp, #-232]
    ldr x9, [fp, #-232]
    ldr x10, [fp, #-248]
    fmov d0, x9
    fmov d1, x10
    fmul d0, d0, d1
    fmov x9, d0
    str x9, [fp, #-224]
    ldr x10, [fp, #-224]
    fmov d0, x20
    fmov d1, x10
    fadd d0, d0, d1
    fmov x20, d0
    add x21, x21, #1
    b LBB_121_16
LBB_121_20:
    ldr x9, [fp, #-160]
    str x9, [fp, #-128]
    b LBB_121_2
    movz x0, #0
    add sp, sp, #256
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _q80GemvSimd
.p2align 2
_q80GemvSimd:
    ldr x9, [x28, #32760]
    add x9, x9, #368
    cmp sp, x9
    b.hi LBB_122_9999
    bl ___vir_stack_overflow
LBB_122_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #288
LBB_122_0:
    mov x27, x0
    str x1, [fp, #-96]
    mov x22, x2
    mov x26, x3
    mov x21, x4
    movz x19, #0
    mov x0, x27
    ldr x1, [fp, #-96]
    mov x2, x22
    mov x3, x26
    mov x4, x21
    bl _q80ValidateKernelBuffers
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_122_3
    b LBB_122_4
LBB_122_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #288
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_122_2:
    ldr x19, [fp, #-160]
    movz x0, #0
    add sp, sp, #288
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_122_3:
    mov x21, x23
    movz x10, #0
    cmp x23, x10
    cset x23, ne
    cmp x23, #0
    b.ne LBB_122_5
    b LBB_122_6
LBB_122_4:
    str x22, [fp, #-160]
    b LBB_122_2
LBB_122_5:
    mov x0, x21
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    str x21, [fp, #-160]
    b LBB_122_2
LBB_122_6:
    add x21, x27, #56
    ldr x21, [x21]
    movz x10, #32
    sdiv x25, x21, x10
    movz x24, #0
    ldr x9, [fp, #-208]
    str x9, [fp, #-112]
    str x20, [fp, #-104]
    b LBB_122_8
LBB_122_7:
LBB_122_8:
    add x20, x27, #48
    ldr x20, [x20]
    cmp x24, x20
    cset x20, lt
    cmp x20, #0
    b.eq LBB_122_1
    b LBB_122_9
LBB_122_9:
    movz x23, #0
    movz x22, #0
    ldr x9, [fp, #-112]
    str x9, [fp, #-192]
    ldr x9, [fp, #-104]
    str x9, [fp, #-184]
    b LBB_122_11
LBB_122_10:
LBB_122_11:
    cmp x22, x25
    cset x20, lt
    cmp x20, #0
    b.eq LBB_122_13
    b LBB_122_12
LBB_122_12:
    movz x19, #0
    mov x0, x27
    mov x1, x24
    mov x2, x22
    bl _q80BlockAddress
    mov x21, x0
    str x19, [fp, #-144]
    ldr x9, [fp, #-144]
    cmp x9, #0
    b.eq LBB_122_14
    b LBB_122_15
LBB_122_13:
    movz x10, #3
    lsl x20, x24, x10
    add x20, x26, x20
    str x23, [x20]
    add x24, x24, #1
    ldr x9, [fp, #-192]
    str x9, [fp, #-112]
    ldr x9, [fp, #-184]
    str x9, [fp, #-104]
    b LBB_122_8
LBB_122_14:
    str x21, [fp, #-200]
    ldr x20, [x21]
    str x20, [fp, #-216]
    movz x10, #5
    lsl x20, x22, x10
    str x20, [fp, #-128]
    movz x0, #32
    cmp x0, #0
    b.eq LBB_122_24
    b.lt LBB_122_23
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_122_23
    ldr x20, [x28]
    add x17, x20, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_122_23
    movz x11, #1
    stp x10, x11, [x20, #0]
    str x17, [x28]
    add x20, x20, #16
    b LBB_122_25
LBB_122_23:
    bl _rt_alloc
    mov x20, x0
    b LBB_122_25
LBB_122_24:
    ldr x20, [x28]
LBB_122_25:
    mov x0, x20
    mov x20, x0
    mov x0, x20
    movz x1, #0
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #8
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    movz x0, #0
    movz x1, #0
    movz x9, #0
    movz x10, #0
    add x12, x20, #16
    str x10, [x12, x9, lsl #3]
    movz x0, #1
    movz x1, #0
    movz x9, #1
    movz x10, #0
    add x12, x20, #16
    str x10, [x12, x9, lsl #3]
    movz x21, #0
    str x20, [fp, #-120]
    b LBB_122_16
LBB_122_15:
    ldr x9, [fp, #-144]
    str x9, [fp, #-160]
    b LBB_122_2
LBB_122_16:
    movz x10, #32
    cmp x21, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_122_18
    b LBB_122_17
LBB_122_17:
    movz x19, #0
    ldr x0, [fp, #-200]
    mov x1, x21
    bl _q80SignedByte
    str x0, [fp, #-176]
    str x19, [fp, #-136]
    ldr x9, [fp, #-136]
    cmp x9, #0
    b.eq LBB_122_19
    b LBB_122_20
LBB_122_18:
    movz x0, #0
    movz x9, #0
    ldr x10, [fp, #-120]
    add x11, x10, #16
    ldr x20, [x11, x9, lsl #3]
    movz x0, #1
    movz x9, #1
    ldr x10, [fp, #-120]
    add x11, x10, #16
    ldr x9, [x11, x9, lsl #3]
    str x9, [fp, #-152]
    ldr x10, [fp, #-152]
    fmov d0, x20
    fmov d1, x10
    fadd d0, d0, d1
    fmov x20, d0
    ldr x10, [fp, #-216]
    fmov d0, x20
    fmov d1, x10
    fmul d0, d0, d1
    fmov x20, d0
    fmov d0, x23
    fmov d1, x20
    fadd d0, d0, d1
    fmov x23, d0
    add x22, x22, #1
    str x21, [fp, #-192]
    ldr x9, [fp, #-120]
    str x9, [fp, #-184]
    b LBB_122_11
LBB_122_19:
    ldr x20, [fp, #-176]
    scvtf d0, x20
    fmov x20, d0
    str x20, [fp, #-224]
    add x20, x21, #1
    movz x19, #0
    ldr x0, [fp, #-200]
    mov x1, x20
    bl _q80SignedByte
    mov x20, x0
    str x19, [fp, #-168]
    ldr x9, [fp, #-168]
    cmp x9, #0
    b.eq LBB_122_21
    b LBB_122_22
LBB_122_20:
    ldr x9, [fp, #-136]
    str x9, [fp, #-160]
    b LBB_122_2
LBB_122_21:
    scvtf d0, x20
    fmov x9, d0
    sub x16, fp, #272
    str x9, [x16]
    ldr x9, [fp, #-128]
    add x20, x9, x21
    movz x10, #3
    lsl x9, x20, x10
    str x9, [fp, #-248]
    ldr x9, [fp, #-96]
    ldr x10, [fp, #-248]
    add x9, x9, x10
    str x9, [fp, #-88]
    ldr x9, [fp, #-88]
    ldr x10, [x9]
    sub x16, fp, #264
    str x10, [x16]
    add x20, x20, #1
    movz x10, #3
    lsl x20, x20, x10
    ldr x9, [fp, #-96]
    add x20, x9, x20
    ldr x10, [x20]
    str x10, [fp, #-256]
    movz x0, #32
    cmp x0, #0
    b.eq LBB_122_27
    b.lt LBB_122_26
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_122_26
    ldr x12, [x28]
    add x17, x12, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_122_26
    movz x11, #1
    stp x10, x11, [x12, #0]
    str x17, [x28]
    add x12, x12, #16
    b LBB_122_28
LBB_122_26:
    bl _rt_alloc
    mov x12, x0
    b LBB_122_28
LBB_122_27:
    ldr x12, [x28]
LBB_122_28:
    mov x0, x12
    str x0, [fp, #-232]
    ldr x0, [fp, #-232]
    movz x1, #0
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    ldr x0, [fp, #-232]
    movz x1, #8
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    movz x0, #0
    ldr x1, [fp, #-224]
    movz x9, #0
    ldr x10, [fp, #-224]
    ldr x11, [fp, #-232]
    add x12, x11, #16
    str x10, [x12, x9, lsl #3]
    movz x0, #1
    sub x16, fp, #272
    ldr x1, [x16]
    movz x9, #1
    sub x16, fp, #272
    ldr x10, [x16]
    ldr x11, [fp, #-232]
    add x12, x11, #16
    str x10, [x12, x9, lsl #3]
    movz x0, #32
    cmp x0, #0
    b.eq LBB_122_30
    b.lt LBB_122_29
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_122_29
    ldr x20, [x28]
    add x17, x20, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_122_29
    movz x11, #1
    stp x10, x11, [x20, #0]
    str x17, [x28]
    add x20, x20, #16
    b LBB_122_31
LBB_122_29:
    bl _rt_alloc
    mov x20, x0
    b LBB_122_31
LBB_122_30:
    ldr x20, [x28]
LBB_122_31:
    mov x0, x20
    mov x20, x0
    mov x0, x20
    movz x1, #0
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #8
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    movz x0, #0
    sub x16, fp, #264
    ldr x1, [x16]
    movz x9, #0
    sub x16, fp, #264
    ldr x10, [x16]
    add x12, x20, #16
    str x10, [x12, x9, lsl #3]
    movz x0, #1
    ldr x1, [fp, #-256]
    movz x9, #1
    ldr x10, [fp, #-256]
    add x12, x20, #16
    str x10, [x12, x9, lsl #3]
    movz x0, #32
    cmp x0, #0
    b.eq LBB_122_33
    b.lt LBB_122_32
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_122_32
    ldr x12, [x28]
    add x17, x12, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_122_32
    movz x11, #1
    stp x10, x11, [x12, #0]
    str x17, [x28]
    add x12, x12, #16
    b LBB_122_34
LBB_122_32:
    bl _rt_alloc
    mov x12, x0
    b LBB_122_34
LBB_122_33:
    ldr x12, [x28]
LBB_122_34:
    mov x0, x12
    str x0, [fp, #-240]
    ldr x0, [fp, #-240]
    movz x1, #0
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    ldr x0, [fp, #-240]
    movz x1, #8
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    ldr x9, [fp, #-232]
    ldr x12, [fp, #-240]
    ldr q2, [x9, #16]
    ldr q3, [x20, #16]
    fmul v4.2d, v2.2d, v3.2d
    str q4, [x12, #16]
    movz x0, #32
    cmp x0, #0
    b.eq LBB_122_36
    b.lt LBB_122_35
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_122_35
    ldr x20, [x28]
    add x17, x20, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_122_35
    movz x11, #1
    stp x10, x11, [x20, #0]
    str x17, [x28]
    add x20, x20, #16
    b LBB_122_37
LBB_122_35:
    bl _rt_alloc
    mov x20, x0
    b LBB_122_37
LBB_122_36:
    ldr x20, [x28]
LBB_122_37:
    mov x0, x20
    mov x20, x0
    mov x0, x20
    movz x1, #0
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    mov x0, x20
    movz x1, #8
    movz x2, #2
    add x9, x0, x1
    str x2, [x9]
    ldr x9, [fp, #-120]
    ldr x10, [fp, #-240]
    ldr q2, [x9, #16]
    ldr q3, [x10, #16]
    fadd v4.2d, v2.2d, v3.2d
    str q4, [x20, #16]
    str x20, [fp, #-120]
    add x21, x21, #2
    b LBB_122_16
LBB_122_22:
    ldr x9, [fp, #-168]
    str x9, [fp, #-160]
    b LBB_122_2
    movz x0, #0
    add sp, sp, #288
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _q80GemvNeon
.p2align 2
_q80GemvNeon:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_123_9999
    bl ___vir_stack_overflow
LBB_123_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_123_0:
    mov x24, x0
    mov x23, x1
    mov x22, x2
    mov x21, x3
    mov x20, x4
    movz x19, #0
    mov x0, x24
    mov x1, x23
    mov x2, x22
    mov x3, x21
    mov x4, x20
    bl _q80GemvSimd
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_123_1
    b LBB_123_4
LBB_123_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_123_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_123_3:
LBB_123_4:
    mov x20, x21
    b LBB_123_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _q80Gemv
.p2align 2
_q80Gemv:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_124_9999
    bl ___vir_stack_overflow
LBB_124_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_124_0:
    mov x24, x0
    mov x23, x1
    mov x22, x2
    mov x21, x3
    mov x20, x4
    movz x19, #0
    mov x0, x24
    mov x1, x23
    mov x2, x22
    mov x3, x21
    mov x4, x20
    bl _q80GemvSimd
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_124_1
    b LBB_124_4
LBB_124_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_124_2:
    mov x19, x20
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_124_3:
LBB_124_4:
    mov x20, x21
    b LBB_124_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _q80Gemm
.p2align 2
_q80Gemm:
    ldr x9, [x28, #32760]
    add x9, x9, #240
    cmp sp, x9
    b.hi LBB_125_9999
    bl ___vir_stack_overflow
LBB_125_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #160
LBB_125_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    mov x23, x3
    mov x22, x4
    mov x21, x5
    movz x19, #0
    mov x0, x26
    bl _q80ValidateView
    mov x20, x0
    str x19, [fp, #-136]
    ldr x9, [fp, #-136]
    cmp x9, #0
    b.eq LBB_125_3
    b LBB_125_4
LBB_125_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #160
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_125_2:
    ldr x19, [fp, #-88]
    movz x0, #0
    add sp, sp, #160
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_125_3:
    mov x27, x20
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_125_5
    b LBB_125_6
LBB_125_4:
    ldr x9, [fp, #-136]
    str x9, [fp, #-88]
    b LBB_125_2
LBB_125_5:
    mov x0, x27
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    str x27, [fp, #-88]
    b LBB_125_2
LBB_125_6:
    movz x10, #0
    cmp x25, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_125_8
    b LBB_125_9
LBB_125_7:
LBB_125_8:
    movz x0, #13
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    movz x9, #13
    str x9, [fp, #-88]
    b LBB_125_2
LBB_125_9:
    movz x10, #0
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_125_11
    b LBB_125_12
LBB_125_10:
LBB_125_11:
    movz x0, #14
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    movz x9, #14
    str x9, [fp, #-88]
    b LBB_125_2
LBB_125_12:
    movz x10, #0
    cmp x24, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_125_27
    b LBB_125_14
LBB_125_13:
LBB_125_14:
    add x20, x26, #56
    ldr x20, [x20]
    cmp x23, x20
    cset x20, lt
    str x20, [fp, #-144]
    b LBB_125_15
LBB_125_15:
    ldr x9, [fp, #-144]
    cmp x9, #0
    b.ne LBB_125_16
    b LBB_125_17
LBB_125_16:
    movz x0, #15
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    movz x9, #15
    str x9, [fp, #-88]
    b LBB_125_2
LBB_125_17:
    add x20, x26, #48
    ldr x20, [x20]
    cmp x21, x20
    cset x20, lt
    cmp x20, #0
    b.ne LBB_125_19
    b LBB_125_20
LBB_125_18:
LBB_125_19:
    movz x0, #16
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    movz x9, #16
    str x9, [fp, #-88]
    b LBB_125_2
LBB_125_20:
    movz x20, #0
    b LBB_125_22
LBB_125_21:
LBB_125_22:
    cmp x20, x24
    cset x27, lt
    cmp x27, #0
    b.eq LBB_125_1
    b LBB_125_23
LBB_125_23:
    mov x27, x25
    mul x9, x20, x23
    str x9, [fp, #-120]
    ldr x9, [fp, #-120]
    movz x10, #3
    lsl x9, x9, x10
    str x9, [fp, #-112]
    ldr x10, [fp, #-112]
    add x27, x27, x10
    mov x9, x27
    str x9, [fp, #-128]
    mov x27, x22
    mul x9, x20, x21
    str x9, [fp, #-104]
    ldr x9, [fp, #-104]
    movz x10, #3
    lsl x9, x9, x10
    str x9, [fp, #-96]
    ldr x10, [fp, #-96]
    add x27, x27, x10
    movz x19, #0
    mov x0, x26
    ldr x1, [fp, #-128]
    mov x2, x23
    mov x3, x27
    mov x4, x21
    bl _q80Gemv
    mov x27, x0
    mov x27, x19
    cmp x27, #0
    b.eq LBB_125_25
    b LBB_125_26
LBB_125_24:
LBB_125_25:
    add x20, x20, #1
    b LBB_125_22
LBB_125_26:
    str x27, [fp, #-88]
    b LBB_125_2
LBB_125_27:
    movz x9, #1
    str x9, [fp, #-144]
    b LBB_125_15
    movz x0, #0
    add sp, sp, #160
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _now_ns
.p2align 2
_now_ns:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_126_9999
    bl ___vir_stack_overflow
LBB_126_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_126_0:
    movz x0, #32
    cmp x0, #0
    b.eq LBB_126_18
    b.lt LBB_126_17
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_126_17
    ldr x21, [x28]
    add x17, x21, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_126_17
    movz x11, #1
    stp x10, x11, [x21, #0]
    str x17, [x28]
    add x21, x21, #16
    b LBB_126_19
LBB_126_17:
    bl _rt_alloc
    mov x21, x0
    b LBB_126_19
LBB_126_18:
    ldr x21, [x28]
LBB_126_19:
    mov x0, x21
    mov x21, x0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_126_3
    b LBB_126_4
LBB_126_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_126_2:
    mov x19, x23
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_126_3:
    movz x10, #0
    cmp x22, x10
    cset x24, eq
    movz x10, #1
    cmp x22, x10
    cset x22, eq
    orr x22, x24, x22
    cmp x22, #0
    b.ne LBB_126_5
    b LBB_126_6
LBB_126_4:
    mov x23, x25
    b LBB_126_2
LBB_126_5:
    movz x0, #116
    movk x0, #512, lsl #16
    mov x1, x21
    movz x2, #0
    movz x3, #0
    bl _rt_syscall
    mov x22, x0
    movz x10, #0
    cmp x22, x10
    cset x22, ne
    cmp x22, #0
    b.ne LBB_126_7
    b LBB_126_8
LBB_126_6:
    movz x19, #0
    movz x0, #1
    mov x1, x21
    bl _sys_clock_gettime
    mov x24, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_126_11
    b LBB_126_12
LBB_126_7:
    movz x20, #0
    b LBB_126_1
LBB_126_8:
    mov x0, x21
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x26, x0
    mov x0, x21
    movz x1, #8
    add x9, x0, x1
    ldr x0, [x9]
    mov x25, x0
    movz x10, #65535
    movk x10, #65535, lsl #16
    and x25, x25, x10
    movz x10, #51712
    movk x10, #15258, lsl #16
    mul x26, x26, x10
    movz x10, #1000
    mul x25, x25, x10
    add x20, x26, x25
    b LBB_126_1
LBB_126_9:
LBB_126_10:
LBB_126_11:
    movz x10, #0
    cmp x24, x10
    cset x24, ne
    cmp x24, #0
    b.ne LBB_126_13
    b LBB_126_14
LBB_126_12:
    mov x23, x22
    b LBB_126_2
LBB_126_13:
    movz x20, #0
    b LBB_126_1
LBB_126_14:
    mov x0, x21
    movz x1, #0
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    mov x0, x21
    movz x1, #8
    add x9, x0, x1
    ldr x0, [x9]
    mov x23, x0
    movz x10, #51712
    movk x10, #15258, lsl #16
    mul x22, x22, x10
    add x20, x22, x23
    b LBB_126_1
LBB_126_15:
LBB_126_16:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _sort_samples
.p2align 2
_sort_samples:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_127_9999
    bl ___vir_stack_overflow
LBB_127_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_127_0:
    mov x23, x0
    mov x22, x1
    movz x21, #1
    b LBB_127_3
LBB_127_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_127_2:
LBB_127_3:
    cmp x21, x22
    cset x20, lt
    cmp x20, #0
    b.eq LBB_127_1
    b LBB_127_4
LBB_127_4:
    movz x10, #3
    lsl x20, x21, x10
    add x20, x23, x20
    ldr x20, [x20]
    sub x24, x21, #1
    b LBB_127_6
LBB_127_5:
LBB_127_6:
    movz x10, #0
    cmp x24, x10
    cset x27, ge
    movz x10, #3
    lsl x25, x24, x10
    add x26, x23, x25
    ldr x25, [x26]
    cmp x25, x20
    cset x25, gt
    and x25, x27, x25
    cmp x25, #0
    b.eq LBB_127_8
    b LBB_127_7
LBB_127_7:
    add x25, x24, #1
    ldr x26, [x26]
    movz x10, #3
    lsl x25, x25, x10
    add x25, x23, x25
    str x26, [x25]
    sub x24, x24, #1
    b LBB_127_6
LBB_127_8:
    add x24, x24, #1
    movz x10, #3
    lsl x24, x24, x10
    add x24, x23, x24
    str x20, [x24]
    add x21, x21, #1
    b LBB_127_3
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _setup_weights
.p2align 2
_setup_weights:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_128_9999
    bl ___vir_stack_overflow
LBB_128_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_128_0:
    str x0, [fp, #-112]
    mov x27, x1
    mov x20, x2
    movz x10, #32
    sdiv x26, x20, x10
    movz x25, #0
    mov x20, x21
    b LBB_128_3
LBB_128_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_128_2:
LBB_128_3:
    cmp x25, x27
    cset x21, lt
    cmp x21, #0
    b.eq LBB_128_1
    b LBB_128_4
LBB_128_4:
    mul x21, x25, x26
    movz x10, #40
    mul x21, x21, x10
    str x21, [fp, #-104]
    movz x24, #0
    mov x23, x20
    b LBB_128_6
LBB_128_5:
LBB_128_6:
    cmp x24, x26
    cset x21, lt
    cmp x21, #0
    b.eq LBB_128_8
    b LBB_128_7
LBB_128_7:
    ldr x21, [fp, #-112]
    ldr x10, [fp, #-104]
    add x22, x21, x10
    movz x10, #40
    mul x21, x24, x10
    add x21, x22, x21
    str x21, [fp, #-96]
    movz x9, #0
    movk x9, #0, lsl #16
    movk x9, #0, lsl #32
    movk x9, #16320, lsl #48
    str x9, [x21]
    movz x22, #0
    b LBB_128_9
LBB_128_8:
    add x25, x25, #1
    mov x20, x23
    b LBB_128_3
LBB_128_9:
    movz x10, #32
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_128_11
    b LBB_128_10
LBB_128_10:
    movz x10, #7
    mul x21, x25, x10
    movz x10, #3
    mul x20, x24, x10
    add x20, x21, x20
    add x20, x20, x22
    movz x10, #31
    sdiv x16, x20, x10
    msub x20, x16, x10, x20
    sub x20, x20, #15
    movz x10, #255
    and x9, x20, x10
    str x9, [fp, #-88]
    ldr x21, [fp, #-96]
    movz x9, #8
    add x20, x9, x22
    mov x0, x21
    mov x1, x20
    ldr x2, [fp, #-88]
    add x9, x0, x1
    strb w2, [x9]
    add x22, x22, #1
    b LBB_128_9
LBB_128_11:
    add x24, x24, #1
    mov x23, x22
    b LBB_128_6
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _setup_activations
.p2align 2
_setup_activations:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_129_9999
    bl ___vir_stack_overflow
LBB_129_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_129_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    b LBB_129_3
LBB_129_1:
    movz x19, #0
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_129_2:
LBB_129_3:
    cmp x20, x21
    cset x23, lt
    cmp x23, #0
    b.eq LBB_129_1
    b LBB_129_4
LBB_129_4:
    movz x10, #17
    mul x23, x20, x10
    add x23, x23, #5
    movz x10, #29
    sdiv x16, x23, x10
    msub x23, x16, x10, x23
    sub x23, x23, #14
    scvtf d0, x23
    fmov x23, d0
    movz x10, #39322
    movk x10, #39321, lsl #16
    movk x10, #39321, lsl #32
    movk x10, #16313, lsl #48
    fmov d0, x23
    fmov d1, x10
    fmul d0, d0, d1
    fmov x24, d0
    movz x10, #3
    lsl x23, x20, x10
    add x23, x22, x23
    str x24, [x23]
    add x20, x20, #1
    b LBB_129_3
LBB_129_5:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _compute_checksum
.p2align 2
_compute_checksum:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_130_9999
    bl ___vir_stack_overflow
LBB_130_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_130_0:
    mov x24, x0
    mov x23, x1
    movz x22, #0
    movz x21, #0
    b LBB_130_3
LBB_130_1:
    movz x19, #0
    mov x0, x20
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_130_2:
LBB_130_3:
    cmp x21, x23
    cset x25, lt
    cmp x25, #0
    b.eq LBB_130_5
    b LBB_130_4
LBB_130_4:
    movz x10, #3
    lsl x25, x21, x10
    add x25, x24, x25
    ldr x25, [x25]
    movz x10, #0
    movk x10, #0, lsl #16
    movk x10, #0, lsl #32
    movk x10, #16473, lsl #48
    fmov d0, x25
    fmov d1, x10
    fmul d0, d0, d1
    fmov x25, d0
    fmov d0, x25
    movz x11, #0
    movk x11, #0, lsl #16
    movk x11, #0, lsl #32
    movk x11, #50144, lsl #48
    fmov d1, x11
    fcmp d0, d1
    b.lt LBB_130_7
    b.vs LBB_130_7
    movz x11, #0
    movk x11, #0, lsl #16
    movk x11, #0, lsl #32
    movk x11, #17376, lsl #48
    fmov d1, x11
    fcmp d0, d1
    b.ge LBB_130_7
    b.vs LBB_130_7
    fcvtzs x26, d0
    b LBB_130_8
LBB_130_7:
    brk #2
LBB_130_8:
    movz x10, #31
    mul x25, x22, x10
    add x25, x25, x26
    movz x10, #65535
    movk x10, #32767, lsl #16
    and x22, x25, x10
    add x21, x21, #1
    b LBB_130_3
LBB_130_5:
    mov x20, x22
    b LBB_130_1
LBB_130_6:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _main
.p2align 2
_main:
    ldr x9, [x28, #32760]
    add x9, x9, #224
    cmp sp, x9
    b.hi LBB_131_9999
    bl ___vir_stack_overflow
LBB_131_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #144
LBB_131_0:
    movz x0, #0
    movk x0, #5, lsl #16
    cmp x0, #0
    b.eq LBB_131_26
    b.lt LBB_131_25
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_131_25
    ldr x20, [x28]
    add x17, x20, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_131_25
    movz x11, #1
    stp x10, x11, [x20, #0]
    str x17, [x28]
    add x20, x20, #16
    b LBB_131_27
LBB_131_25:
    bl _rt_alloc
    mov x20, x0
    b LBB_131_27
LBB_131_26:
    ldr x20, [x28]
LBB_131_27:
    mov x0, x20
    mov x20, x0
    str x20, [fp, #-128]
    movz x0, #16384
    cmp x0, #0
    b.eq LBB_131_29
    b.lt LBB_131_28
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_131_28
    ldr x25, [x28]
    add x17, x25, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_131_28
    movz x11, #1
    stp x10, x11, [x25, #0]
    str x17, [x28]
    add x25, x25, #16
    b LBB_131_30
LBB_131_28:
    bl _rt_alloc
    mov x25, x0
    b LBB_131_30
LBB_131_29:
    ldr x25, [x28]
LBB_131_30:
    mov x0, x25
    mov x25, x0
    movz x0, #1024
    cmp x0, #0
    b.eq LBB_131_32
    b.lt LBB_131_31
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_131_31
    ldr x24, [x28]
    add x17, x24, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_131_31
    movz x11, #1
    stp x10, x11, [x24, #0]
    str x17, [x28]
    add x24, x24, #16
    b LBB_131_33
LBB_131_31:
    bl _rt_alloc
    mov x24, x0
    b LBB_131_33
LBB_131_32:
    ldr x24, [x28]
LBB_131_33:
    mov x0, x24
    mov x24, x0
    movz x0, #16
    cmp x0, #0
    b.eq LBB_131_35
    b.lt LBB_131_34
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_131_34
    ldr x21, [x28]
    add x17, x21, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_131_34
    movz x11, #1
    stp x10, x11, [x21, #0]
    str x17, [x28]
    add x21, x21, #16
    b LBB_131_36
LBB_131_34:
    bl _rt_alloc
    mov x21, x0
    b LBB_131_36
LBB_131_35:
    ldr x21, [x28]
LBB_131_36:
    mov x0, x21
    mov x21, x0
    str x21, [fp, #-120]
    movz x0, #96
    cmp x0, #0
    b.eq LBB_131_38
    b.lt LBB_131_37
    add x10, x0, #31
    lsr x10, x10, #4
    lsl x10, x10, #4
    cmp x10, #0
    b.le LBB_131_37
    ldr x22, [x28]
    add x17, x22, x10
    ldr x13, [x28, #24]
    cmp x17, x13
    b.gt LBB_131_37
    movz x11, #1
    stp x10, x11, [x22, #0]
    str x17, [x28]
    add x22, x22, #16
    b LBB_131_39
LBB_131_37:
    bl _rt_alloc
    mov x22, x0
    b LBB_131_39
LBB_131_38:
    ldr x22, [x28]
LBB_131_39:
    mov x0, x22
    mov x22, x0
    mov x23, x22
    mov x0, x21
    movz x1, #0
    movz x2, #1
    add x9, x0, x1
    str x2, [x9]
    movz x19, #0
    mov x0, x20
    movz x1, #128
    movz x2, #2048
    bl _setup_weights
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_131_3
    b LBB_131_4
LBB_131_1:
    movz x19, #0
    movz x0, #0
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_131_2:
    mov x19, x22
    brk #1
LBB_131_3:
    mov x20, x25
    movz x19, #0
    mov x0, x20
    movz x1, #2048
    bl _setup_activations
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_131_5
    b LBB_131_6
LBB_131_4:
    mov x22, x21
    b LBB_131_2
LBB_131_5:
    ldr x26, [fp, #-128]
    ldr x21, [fp, #-120]
    movz x19, #0
    mov x0, x26
    movz x1, #0
    movk x1, #5, lsl #16
    movz x2, #0
    movz x3, #0
    movk x3, #5, lsl #16
    movz x4, #128
    movz x5, #2048
    movz x6, #2560
    movz x7, #8
    sub sp, sp, #32
    movz x9, #1
    str x9, [sp]
    movz x9, #0
    str x9, [sp, #8]
    str x21, [sp, #16]
    movz x9, #1
    str x9, [sp, #24]
    bl _q80CreateView
    add sp, sp, #32
    mov x27, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_131_7
    b LBB_131_8
LBB_131_6:
    mov x22, x20
    b LBB_131_2
LBB_131_7:
    str x27, [fp, #-104]
    mov x21, x25
    mov x20, x24
    movz x19, #0
    mov x0, x27
    mov x1, x21
    movz x2, #2048
    mov x3, x20
    movz x4, #128
    bl _q80GemvScalar
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_131_9
    b LBB_131_10
LBB_131_8:
    mov x22, x26
    b LBB_131_2
LBB_131_9:
    mov x20, x24
    movz x19, #0
    mov x0, x20
    movz x1, #128
    bl _compute_checksum
    mov x26, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_131_11
    b LBB_131_12
LBB_131_10:
    mov x22, x21
    b LBB_131_2
LBB_131_11:
    str x26, [fp, #-112]
    movz x21, #0
    b LBB_131_13
LBB_131_12:
    mov x22, x20
    b LBB_131_2
LBB_131_13:
    movz x10, #11
    cmp x21, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_131_15
    b LBB_131_14
LBB_131_14:
    movz x19, #0
    bl _now_ns
    mov x20, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_131_16
    b LBB_131_17
LBB_131_15:
    movz x19, #0
    mov x0, x23
    movz x1, #11
    bl _sort_samples
    mov x27, x0
    str x19, [fp, #-96]
    ldr x9, [fp, #-96]
    cmp x9, #0
    b.eq LBB_131_22
    b LBB_131_23
LBB_131_16:
    str x20, [fp, #-88]
    mov x27, x25
    mov x20, x24
    movz x19, #0
    ldr x0, [fp, #-104]
    mov x1, x27
    movz x2, #2048
    mov x3, x20
    movz x4, #128
    bl _q80GemvScalar
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_131_18
    b LBB_131_19
LBB_131_17:
    mov x22, x26
    b LBB_131_2
LBB_131_18:
    movz x19, #0
    bl _now_ns
    mov x27, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_131_20
    b LBB_131_21
LBB_131_19:
    mov x22, x20
    b LBB_131_2
LBB_131_20:
    ldr x10, [fp, #-88]
    sub x20, x27, x10
    movz x10, #3
    lsl x27, x21, x10
    add x27, x23, x27
    str x20, [x27]
    add x21, x21, #1
    b LBB_131_13
LBB_131_21:
    mov x22, x26
    b LBB_131_2
LBB_131_22:
    add x20, x23, #40
    ldr x20, [x20]
    adrp x21, vir_str_130_7@PAGE
    add x21, x21, vir_str_130_7@PAGEOFF
    mov x0, x21
    bl _rt_print_str
    adrp x26, vir_str_130_8@PAGE
    add x26, x26, vir_str_130_8@PAGEOFF
    movz x0, #128
    bl _rt_int_to_str
    mov x21, x0
    mov x0, x26
    mov x1, x21
    bl _rt_str_cat
    mov x21, x0
    mov x0, x21
    bl _rt_print_str
    adrp x26, vir_str_130_9@PAGE
    add x26, x26, vir_str_130_9@PAGEOFF
    movz x0, #2048
    bl _rt_int_to_str
    mov x21, x0
    mov x0, x26
    mov x1, x21
    bl _rt_str_cat
    mov x21, x0
    mov x0, x21
    bl _rt_print_str
    adrp x21, vir_str_130_10@PAGE
    add x21, x21, vir_str_130_10@PAGEOFF
    ldr x0, [fp, #-112]
    bl _rt_int_to_str
    mov x26, x0
    mov x0, x21
    mov x1, x26
    bl _rt_str_cat
    mov x21, x0
    mov x0, x21
    bl _rt_print_str
    adrp x26, vir_str_130_11@PAGE
    add x26, x26, vir_str_130_11@PAGEOFF
    movz x0, #11
    bl _rt_int_to_str
    mov x21, x0
    mov x0, x26
    mov x1, x21
    bl _rt_str_cat
    mov x21, x0
    mov x0, x21
    bl _rt_print_str
    adrp x21, vir_str_130_12@PAGE
    add x21, x21, vir_str_130_12@PAGEOFF
    mov x0, x20
    bl _rt_int_to_str
    mov x20, x0
    mov x0, x21
    mov x1, x20
    bl _rt_str_cat
    mov x20, x0
    mov x0, x20
    bl _rt_print_str
    b LBB_131_1
LBB_131_23:
    ldr x22, [fp, #-96]
    b LBB_131_2
LBB_131_24:
    movz x0, #0
    add sp, sp, #144
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

// virc-entry: ___vir_asm_start
    .byte 32, 0, 32, 212, 192, 3, 95, 214, 255, 3, 2, 209, 225, 3, 0, 249
    .byte 226, 7, 0, 249, 227, 11, 0, 249, 228, 15, 0, 249, 229, 19, 0, 249
    .byte 230, 23, 0, 249, 240, 27, 0, 249, 254, 31, 0, 249, 66, 1, 128, 210
    .byte 67, 1, 128, 210, 226, 255, 1, 57, 31, 0, 0, 241, 225, 0, 0, 84
    .byte 2, 6, 128, 210, 226, 251, 1, 57, 32, 0, 128, 210, 225, 251, 1, 145
    .byte 66, 0, 128, 210, 26, 0, 0, 20, 225, 255, 1, 145, 31, 0, 0, 241
    .byte 228, 167, 159, 154, 159, 0, 0, 241, 64, 0, 0, 84, 224, 3, 0, 203
    .byte 5, 8, 195, 154, 166, 128, 3, 155, 198, 192, 0, 145, 33, 4, 0, 209
    .byte 38, 0, 0, 57, 224, 3, 5, 170, 31, 0, 0, 241, 33, 255, 255, 84
    .byte 159, 0, 0, 241, 128, 0, 0, 84, 166, 5, 128, 210, 33, 4, 0, 209
    .byte 38, 0, 0, 57, 226, 3, 1, 170, 229, 3, 2, 145, 163, 0, 1, 203
    .byte 32, 0, 128, 210, 225, 3, 2, 170, 226, 3, 3, 170, 144, 0, 128, 210
    .byte 16, 64, 160, 242, 1, 16, 0, 212, 225, 3, 64, 249, 226, 7, 64, 249
    .byte 227, 11, 64, 249, 228, 15, 64, 249, 229, 19, 64, 249, 230, 23, 64, 249
    .byte 240, 27, 64, 249, 254, 31, 64, 249, 255, 3, 2, 145, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214, 192, 3, 95, 214
    .byte 192, 3, 95, 214, 192, 3, 95, 214, 0, 104, 97, 56, 192, 3, 95, 214
    .byte 2, 104, 33, 56, 192, 3, 95, 214, 0, 104, 97, 248, 192, 3, 95, 214
    .byte 2, 104, 33, 248, 192, 3, 95, 214, 63, 0, 0, 241, 42, 3, 0, 84
    .byte 225, 3, 1, 203, 226, 3, 0, 170, 65, 0, 98, 158, 3, 0, 128, 210
    .byte 3, 0, 160, 242, 3, 0, 192, 242, 3, 254, 231, 242, 96, 0, 103, 158
    .byte 36, 0, 128, 210, 36, 0, 4, 138, 159, 0, 0, 241, 64, 0, 0, 84
    .byte 0, 8, 97, 30, 33, 8, 97, 30, 33, 252, 65, 211, 33, 255, 255, 181
    .byte 3, 0, 128, 210, 3, 0, 160, 242, 3, 0, 192, 242, 3, 254, 231, 242
    .byte 97, 0, 103, 158, 32, 24, 96, 30, 0, 0, 102, 158, 192, 3, 95, 214
    .byte 226, 3, 0, 170, 32, 0, 128, 210, 129, 0, 0, 180, 0, 124, 2, 155
    .byte 33, 4, 0, 209, 253, 255, 255, 23, 192, 3, 95, 214, 241, 3, 5, 170
    .byte 69, 124, 4, 155, 63, 2, 0, 241, 97, 0, 0, 84, 175, 240, 125, 211
    .byte 2, 0, 0, 20, 175, 244, 126, 211, 239, 125, 0, 145, 239, 253, 68, 211
    .byte 239, 237, 124, 211, 142, 3, 64, 249, 206, 61, 1, 145, 206, 253, 70, 211
    .byte 206, 229, 122, 211, 206, 65, 0, 209, 208, 1, 15, 139, 144, 3, 0, 249
    .byte 197, 1, 0, 249, 197, 5, 0, 249, 0, 64, 0, 145, 33, 64, 0, 145
    .byte 197, 65, 0, 145, 6, 0, 128, 210, 223, 0, 2, 235, 42, 4, 0, 84
    .byte 7, 0, 128, 210, 255, 0, 4, 235, 138, 3, 0, 84, 9, 0, 128, 210
    .byte 8, 0, 128, 210, 31, 1, 3, 235, 234, 1, 0, 84, 202, 124, 3, 155
    .byte 74, 1, 8, 139, 12, 125, 4, 155, 140, 1, 7, 139, 63, 2, 0, 241
    .byte 129, 0, 0, 84, 11, 120, 106, 248, 45, 120, 108, 248, 3, 0, 0, 20
    .byte 11, 120, 106, 184, 45, 120, 108, 184, 105, 37, 13, 155, 8, 5, 0, 145
    .byte 241, 255, 255, 23, 202, 124, 4, 155, 74, 1, 7, 139, 63, 2, 0, 241
    .byte 97, 0, 0, 84, 169, 120, 42, 248, 2, 0, 0, 20, 169, 120, 42, 184
    .byte 231, 4, 0, 145, 228, 255, 255, 23, 198, 4, 0, 145, 223, 255, 255, 23
    .byte 224, 3, 14, 170, 192, 3, 95, 214, 241, 3, 5, 170, 69, 124, 4, 155
    .byte 63, 2, 0, 241, 97, 0, 0, 84, 175, 240, 125, 211, 2, 0, 0, 20
    .byte 175, 244, 126, 211, 239, 125, 0, 145, 239, 253, 68, 211, 239, 237, 124, 211
    .byte 142, 3, 64, 249, 206, 61, 1, 145, 206, 253, 70, 211, 206, 229, 122, 211
    .byte 206, 65, 0, 209, 208, 1, 15, 139, 144, 3, 0, 249, 197, 1, 0, 249
    .byte 197, 5, 0, 249, 0, 64, 0, 145, 33, 64, 0, 145, 197, 65, 0, 145
    .byte 6, 0, 128, 210, 223, 0, 2, 235, 42, 4, 0, 84, 7, 0, 128, 210
    .byte 255, 0, 4, 235, 138, 3, 0, 84, 9, 0, 128, 210, 8, 0, 128, 210
    .byte 31, 1, 3, 235, 234, 1, 0, 84, 202, 124, 3, 155, 74, 1, 8, 139
    .byte 12, 125, 4, 155, 140, 1, 7, 139, 63, 2, 0, 241, 129, 0, 0, 84
    .byte 11, 120, 106, 248, 45, 120, 108, 248, 3, 0, 0, 20, 11, 120, 106, 184
    .byte 45, 120, 108, 184, 105, 37, 13, 155, 8, 5, 0, 145, 241, 255, 255, 23
    .byte 202, 124, 4, 155, 74, 1, 7, 139, 63, 2, 0, 241, 97, 0, 0, 84
    .byte 169, 120, 42, 248, 2, 0, 0, 20, 169, 120, 42, 184, 231, 4, 0, 145
    .byte 228, 255, 255, 23, 198, 4, 0, 145, 223, 255, 255, 23, 224, 3, 14, 170
    .byte 192, 3, 95, 214
.globl _rt_alloc
_rt_alloc:
    .byte 129, 3, 64, 249, 226, 3, 1, 170, 31, 0, 0, 241, 224, 3, 0, 84
    .byte 7, 124, 0, 145, 231, 252, 68, 211, 231, 236, 124, 211, 35, 0, 7, 139
    .byte 132, 15, 64, 249, 127, 0, 4, 235, 109, 2, 0, 84, 6, 0, 128, 210
    .byte 6, 16, 160, 242, 255, 0, 6, 235, 77, 0, 0, 84, 230, 3, 7, 170
    .byte 0, 0, 128, 210, 225, 3, 6, 170, 98, 0, 128, 210, 67, 0, 130, 210
    .byte 4, 0, 128, 146, 5, 0, 128, 210, 176, 24, 128, 210, 16, 64, 160, 242
    .byte 1, 16, 0, 212, 226, 3, 0, 170, 67, 0, 7, 139, 68, 0, 6, 139
    .byte 132, 15, 0, 249, 37, 0, 128, 210, 71, 20, 0, 169, 131, 3, 0, 249
    .byte 64, 64, 0, 145, 2, 0, 0, 20, 224, 3, 1, 170, 192, 3, 95, 214
    .byte 192, 3, 95, 214
.globl _rt_print_str
_rt_print_str:
    .byte 255, 131, 0, 209, 243, 3, 0, 249, 244, 7, 0, 249, 254, 11, 0, 249
    .byte 243, 3, 0, 170, 244, 3, 0, 170, 128, 2, 64, 57, 31, 0, 0, 241
    .byte 96, 0, 0, 84, 148, 6, 0, 145, 252, 255, 255, 23, 130, 2, 19, 203
    .byte 95, 0, 0, 241, 192, 0, 0, 84, 32, 0, 128, 210, 225, 3, 19, 170
    .byte 144, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212, 64, 1, 128, 210
    .byte 224, 99, 0, 57, 32, 0, 128, 210, 225, 99, 0, 145, 34, 0, 128, 210
    .byte 144, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212, 243, 3, 64, 249
    .byte 244, 7, 64, 249, 254, 11, 64, 249, 255, 131, 0, 145, 192, 3, 95, 214
    .byte 129, 7, 64, 249, 31, 0, 1, 235, 170, 0, 0, 84, 130, 11, 64, 249
    .byte 3, 240, 125, 211, 64, 104, 99, 248, 192, 3, 95, 214, 0, 0, 128, 210
    .byte 192, 3, 95, 214, 128, 7, 64, 249, 192, 3, 95, 214, 191, 57, 3, 213
    .byte 0, 0, 64, 249, 191, 57, 3, 213, 192, 3, 95, 214, 191, 58, 3, 213
    .byte 1, 0, 0, 249, 191, 58, 3, 213, 192, 3, 95, 214, 191, 57, 3, 213
    .byte 0, 0, 64, 57, 191, 57, 3, 213, 192, 3, 95, 214, 191, 58, 3, 213
    .byte 1, 0, 0, 57, 191, 58, 3, 213, 192, 3, 95, 214, 191, 63, 3, 213
    .byte 192, 3, 95, 214, 159, 63, 3, 213, 192, 3, 95, 214, 223, 63, 3, 213
    .byte 192, 3, 95, 214, 127, 32, 3, 213, 192, 3, 95, 214, 95, 32, 3, 213
    .byte 192, 3, 95, 214, 159, 32, 3, 213, 192, 3, 95, 214, 31, 32, 3, 213
    .byte 192, 3, 95, 214, 0, 252, 223, 136, 192, 3, 95, 214, 1, 252, 159, 136
    .byte 192, 3, 95, 214, 2, 124, 95, 136, 67, 0, 1, 11, 3, 124, 4, 136
    .byte 164, 255, 255, 53, 224, 3, 2, 42, 192, 3, 95, 214, 2, 124, 95, 136
    .byte 67, 0, 1, 75, 3, 124, 4, 136, 164, 255, 255, 53, 224, 3, 2, 42
    .byte 192, 3, 95, 214, 3, 124, 95, 136, 127, 0, 1, 107, 161, 0, 0, 84
    .byte 2, 124, 4, 136, 132, 255, 255, 53, 32, 0, 128, 210, 192, 3, 95, 214
    .byte 95, 63, 3, 213, 0, 0, 128, 210, 192, 3, 95, 214, 2, 124, 95, 136
    .byte 1, 124, 4, 136, 196, 255, 255, 53, 224, 3, 2, 42, 192, 3, 95, 214
    .byte 0, 252, 223, 200, 192, 3, 95, 214, 1, 252, 159, 200, 192, 3, 95, 214
    .byte 2, 124, 95, 200, 67, 0, 1, 139, 3, 124, 4, 200, 164, 255, 255, 53
    .byte 224, 3, 2, 170, 192, 3, 95, 214, 2, 124, 95, 200, 67, 0, 1, 203
    .byte 3, 124, 4, 200, 164, 255, 255, 53, 224, 3, 2, 170, 192, 3, 95, 214
    .byte 3, 124, 95, 200, 127, 0, 1, 235, 161, 0, 0, 84, 2, 124, 4, 200
    .byte 132, 255, 255, 53, 32, 0, 128, 210, 192, 3, 95, 214, 95, 63, 3, 213
    .byte 0, 0, 128, 210, 192, 3, 95, 214, 2, 124, 95, 200, 1, 124, 4, 200
    .byte 196, 255, 255, 53, 224, 3, 2, 170, 192, 3, 95, 214, 31, 0, 0, 241
    .byte 97, 0, 0, 84, 0, 0, 128, 210, 192, 3, 95, 214, 0, 32, 0, 209
    .byte 0, 0, 64, 249, 192, 3, 95, 214
.globl _rt_str_cat
_rt_str_cat:
    .byte 31, 0, 0, 241, 97, 0, 0, 84, 2, 0, 128, 210, 3, 0, 0, 20
    .byte 2, 32, 0, 209, 66, 0, 64, 249, 63, 0, 0, 241, 97, 0, 0, 84
    .byte 3, 0, 128, 210, 3, 0, 0, 20, 35, 32, 0, 209, 99, 0, 64, 249
    .byte 68, 0, 3, 139, 132, 36, 0, 145, 132, 60, 0, 145, 143, 0, 128, 210
    .byte 132, 36, 207, 154, 132, 236, 124, 211, 142, 3, 64, 249, 235, 3, 14, 170
    .byte 206, 1, 4, 139, 142, 3, 0, 249, 69, 0, 3, 139, 101, 1, 0, 249
    .byte 108, 33, 0, 145, 233, 3, 0, 170, 95, 0, 0, 241, 0, 1, 0, 84
    .byte 45, 1, 64, 57, 141, 1, 0, 57, 41, 5, 0, 145, 140, 5, 0, 145
    .byte 66, 4, 0, 209, 95, 0, 0, 241, 65, 255, 255, 84, 234, 3, 1, 170
    .byte 127, 0, 0, 241, 0, 1, 0, 84, 77, 1, 64, 57, 141, 1, 0, 57
    .byte 74, 5, 0, 145, 140, 5, 0, 145, 99, 4, 0, 209, 127, 0, 0, 241
    .byte 65, 255, 255, 84, 13, 0, 128, 210, 141, 1, 0, 57, 96, 33, 0, 145
    .byte 192, 3, 95, 214, 31, 0, 1, 235, 97, 0, 0, 84, 32, 0, 128, 210
    .byte 192, 3, 95, 214, 31, 0, 0, 241, 96, 0, 0, 84, 63, 0, 0, 241
    .byte 97, 0, 0, 84, 0, 0, 128, 210, 192, 3, 95, 214, 2, 32, 0, 209
    .byte 66, 0, 64, 249, 35, 32, 0, 209, 99, 0, 64, 249, 95, 0, 3, 235
    .byte 96, 0, 0, 84, 0, 0, 128, 210, 192, 3, 95, 214, 95, 0, 0, 241
    .byte 97, 0, 0, 84, 32, 0, 128, 210, 192, 3, 95, 214, 9, 0, 64, 57
    .byte 42, 0, 64, 57, 63, 1, 10, 235, 96, 0, 0, 84, 0, 0, 128, 210
    .byte 192, 3, 95, 214, 0, 4, 0, 145, 33, 4, 0, 145, 66, 4, 0, 209
    .byte 95, 0, 0, 241, 193, 254, 255, 84, 32, 0, 128, 210, 192, 3, 95, 214
    .byte 253, 123, 191, 169, 253, 3, 0, 145, 233, 3, 1, 170, 234, 3, 2, 170
    .byte 236, 3, 0, 170, 141, 1, 64, 57, 238, 5, 128, 210, 191, 1, 14, 235
    .byte 33, 7, 0, 84, 141, 5, 64, 57, 142, 12, 128, 210, 191, 1, 14, 235
    .byte 161, 6, 0, 84, 141, 9, 64, 57, 174, 12, 128, 210, 191, 1, 14, 235
    .byte 33, 6, 0, 84, 141, 13, 64, 57, 206, 14, 128, 210, 191, 1, 14, 235
    .byte 161, 5, 0, 84, 141, 17, 64, 57, 238, 5, 128, 210, 191, 1, 14, 235
    .byte 33, 5, 0, 84, 141, 21, 64, 57, 110, 14, 128, 210, 191, 1, 14, 235
    .byte 161, 4, 0, 84, 141, 25, 64, 57, 142, 14, 128, 210, 191, 1, 14, 235
    .byte 33, 4, 0, 84, 141, 29, 64, 57, 142, 12, 128, 210, 191, 1, 14, 235
    .byte 161, 3, 0, 84, 141, 33, 64, 57, 238, 13, 128, 210, 191, 1, 14, 235
    .byte 33, 3, 0, 84, 141, 37, 64, 57, 174, 14, 128, 210, 191, 1, 14, 235
    .byte 161, 2, 0, 84, 141, 41, 64, 57, 142, 14, 128, 210, 191, 1, 14, 235
    .byte 33, 2, 0, 84, 141, 45, 64, 57, 14, 0, 128, 210, 191, 1, 14, 235
    .byte 161, 1, 0, 84, 43, 0, 128, 210, 224, 3, 11, 170, 225, 3, 9, 170
    .byte 226, 3, 10, 170, 144, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212
    .byte 67, 0, 0, 84, 224, 3, 0, 203, 32, 0, 128, 210, 253, 123, 193, 168
    .byte 192, 3, 95, 214, 224, 3, 12, 170, 33, 192, 128, 210, 130, 52, 128, 210
    .byte 176, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212, 67, 0, 0, 84
    .byte 224, 3, 0, 203, 235, 3, 0, 170, 224, 3, 11, 170, 225, 3, 9, 170
    .byte 226, 3, 10, 170, 144, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212
    .byte 67, 0, 0, 84, 224, 3, 0, 203, 224, 3, 11, 170, 208, 0, 128, 210
    .byte 16, 64, 160, 242, 1, 16, 0, 212, 67, 0, 0, 84, 224, 3, 0, 203
    .byte 32, 0, 128, 210, 253, 123, 193, 168, 192, 3, 95, 214, 253, 123, 191, 169
    .byte 253, 3, 0, 145, 236, 3, 0, 170, 224, 3, 12, 170, 1, 0, 128, 210
    .byte 2, 0, 128, 210, 176, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212
    .byte 67, 0, 0, 84, 224, 3, 0, 203, 233, 3, 0, 170, 224, 3, 9, 170
    .byte 1, 0, 128, 210, 66, 0, 128, 210, 240, 24, 128, 210, 16, 64, 160, 242
    .byte 1, 16, 0, 212, 67, 0, 0, 84, 224, 3, 0, 203, 234, 3, 0, 170
    .byte 224, 3, 9, 170, 208, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212
    .byte 67, 0, 0, 84, 224, 3, 0, 203, 224, 3, 10, 170, 253, 123, 193, 168
    .byte 192, 3, 95, 214, 253, 123, 191, 169, 253, 3, 0, 145, 233, 3, 1, 170
    .byte 234, 3, 2, 170, 236, 3, 0, 170, 224, 3, 12, 170, 1, 0, 128, 210
    .byte 2, 0, 128, 210, 176, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212
    .byte 67, 0, 0, 84, 224, 3, 0, 203, 235, 3, 0, 170, 224, 3, 11, 170
    .byte 225, 3, 9, 170, 226, 3, 10, 170, 112, 0, 128, 210, 16, 64, 160, 242
    .byte 1, 16, 0, 212, 67, 0, 0, 84, 224, 3, 0, 203, 224, 3, 11, 170
    .byte 208, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212, 67, 0, 0, 84
    .byte 224, 3, 0, 203, 32, 0, 128, 210, 253, 123, 193, 168, 192, 3, 95, 214
.globl _rt_int_to_str
_rt_int_to_str:
    .byte 142, 3, 64, 249, 235, 3, 14, 170, 206, 193, 0, 145, 142, 3, 0, 249
    .byte 106, 189, 0, 145, 15, 0, 128, 210, 79, 1, 0, 57, 233, 3, 0, 170
    .byte 12, 0, 128, 210, 63, 1, 0, 241, 238, 167, 159, 154, 223, 1, 0, 241
    .byte 128, 0, 0, 84, 44, 0, 128, 210, 15, 0, 128, 210, 233, 1, 9, 203
    .byte 79, 1, 128, 210, 45, 9, 207, 154, 174, 165, 15, 155, 206, 193, 0, 145
    .byte 74, 5, 0, 209, 78, 1, 0, 57, 233, 3, 13, 170, 63, 1, 0, 241
    .byte 1, 255, 255, 84, 159, 1, 0, 241, 128, 0, 0, 84, 74, 5, 0, 209
    .byte 175, 5, 128, 210, 79, 1, 0, 57, 98, 189, 0, 145, 66, 0, 10, 203
    .byte 98, 1, 0, 249, 109, 33, 0, 145, 78, 4, 0, 145, 79, 1, 64, 57
    .byte 175, 1, 0, 57, 74, 5, 0, 145, 173, 5, 0, 145, 206, 5, 0, 209
    .byte 223, 1, 0, 241, 65, 255, 255, 84, 96, 33, 0, 145, 192, 3, 95, 214
.globl _rt_syscall
_rt_syscall:
    .byte 240, 3, 0, 170, 16, 64, 160, 242, 224, 3, 1, 170, 225, 3, 2, 170
    .byte 226, 3, 3, 170, 227, 3, 4, 170, 228, 3, 5, 170, 229, 3, 6, 170
    .byte 1, 16, 0, 212, 67, 0, 0, 84, 224, 3, 0, 203, 192, 3, 95, 214
    .byte 129, 3, 64, 249, 34, 192, 0, 145, 130, 3, 0, 249, 32, 0, 0, 249
    .byte 3, 0, 128, 210, 35, 4, 0, 249, 35, 8, 0, 249, 35, 12, 0, 249
    .byte 100, 0, 128, 210, 4, 32, 196, 154, 132, 60, 0, 145, 133, 0, 128, 210
    .byte 132, 36, 197, 154, 132, 236, 124, 211, 131, 3, 64, 249, 98, 0, 4, 139
    .byte 130, 3, 0, 249, 35, 16, 0, 249, 224, 3, 1, 170, 192, 3, 95, 214
    .byte 2, 0, 64, 249, 3, 4, 64, 249, 4, 12, 64, 249, 5, 16, 64, 249
    .byte 102, 0, 128, 210, 134, 32, 198, 154, 161, 104, 38, 248, 132, 4, 0, 145
    .byte 135, 12, 194, 154, 228, 144, 2, 155, 4, 12, 0, 249, 99, 4, 0, 145
    .byte 3, 4, 0, 249, 32, 0, 128, 210, 192, 3, 95, 214, 3, 4, 64, 249
    .byte 127, 0, 0, 241, 97, 0, 0, 84, 0, 0, 128, 210, 192, 3, 95, 214
    .byte 2, 0, 64, 249, 4, 8, 64, 249, 5, 16, 64, 249, 102, 0, 128, 210
    .byte 134, 32, 198, 154, 161, 104, 102, 248, 132, 4, 0, 145, 135, 12, 194, 154
    .byte 228, 144, 2, 155, 4, 8, 0, 249, 99, 4, 0, 209, 3, 4, 0, 249
    .byte 224, 3, 1, 170, 192, 3, 95, 214, 31, 0, 0, 241, 171, 3, 0, 84
    .byte 133, 255, 159, 210, 229, 255, 191, 242, 229, 255, 223, 242, 229, 255, 225, 242
    .byte 31, 0, 5, 235, 232, 2, 0, 84, 2, 240, 125, 211, 66, 124, 0, 145
    .byte 66, 252, 68, 211, 66, 236, 124, 211, 129, 3, 64, 249, 35, 0, 2, 139
    .byte 63, 0, 3, 235, 232, 1, 0, 84, 134, 251, 127, 249, 223, 0, 0, 241
    .byte 65, 0, 0, 84, 134, 15, 64, 249, 223, 0, 0, 241, 32, 1, 0, 84
    .byte 127, 0, 6, 235, 232, 0, 0, 84, 131, 3, 0, 249, 4, 0, 128, 210
    .byte 36, 0, 0, 249, 32, 4, 0, 249, 224, 3, 1, 170, 192, 3, 95, 214
    .byte 160, 16, 128, 210, 48, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212
    .byte 192, 3, 95, 214, 32, 0, 32, 212, 31, 0, 0, 241, 0, 7, 0, 84
    .byte 229, 3, 0, 170, 230, 3, 1, 170, 162, 0, 64, 249, 163, 4, 64, 249
    .byte 95, 0, 0, 241, 75, 6, 0, 84, 127, 0, 0, 241, 11, 6, 0, 84
    .byte 95, 0, 3, 235, 204, 5, 0, 84, 11, 5, 0, 84, 199, 255, 159, 210
    .byte 231, 255, 191, 242, 231, 255, 223, 242, 231, 255, 224, 242, 127, 0, 7, 235
    .byte 232, 4, 0, 84, 99, 248, 127, 211, 127, 0, 0, 241, 65, 0, 0, 84
    .byte 35, 0, 128, 210, 100, 240, 125, 211, 132, 124, 0, 145, 132, 252, 68, 211
    .byte 132, 236, 124, 211, 135, 3, 64, 249, 232, 0, 4, 139, 255, 0, 8, 235
    .byte 104, 3, 0, 84, 137, 251, 127, 249, 63, 1, 0, 241, 65, 0, 0, 84
    .byte 137, 15, 64, 249, 63, 1, 0, 241, 160, 2, 0, 84, 31, 1, 9, 235
    .byte 104, 2, 0, 84, 136, 3, 0, 249, 224, 3, 7, 170, 2, 0, 0, 249
    .byte 3, 4, 0, 249, 170, 64, 0, 145, 11, 64, 0, 145, 12, 0, 128, 210
    .byte 159, 1, 2, 235, 170, 0, 0, 84, 77, 121, 108, 248, 109, 121, 44, 248
    .byte 140, 5, 0, 145, 251, 255, 255, 23, 10, 64, 0, 145, 70, 121, 34, 248
    .byte 66, 4, 0, 145, 2, 0, 0, 249, 192, 3, 95, 214, 160, 16, 128, 210
    .byte 48, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212, 192, 3, 95, 214
    .byte 32, 0, 32, 212, 31, 0, 0, 241, 97, 0, 0, 84, 0, 0, 128, 210
    .byte 192, 3, 95, 214, 0, 0, 64, 249, 192, 3, 95, 214, 0, 0, 128, 210
    .byte 192, 3, 95, 214
.globl _rt_exit
_rt_exit:
    .byte 48, 0, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212, 192, 3, 95, 214
    .byte 241, 3, 2, 170, 137, 0, 128, 210, 63, 2, 9, 235, 160, 0, 0, 84
    .byte 73, 0, 128, 210, 63, 2, 9, 235, 64, 0, 0, 84, 17, 1, 128, 210
    .byte 2, 0, 64, 249, 95, 0, 0, 241, 109, 37, 0, 84, 227, 15, 128, 210
    .byte 137, 0, 128, 210, 63, 0, 9, 235, 65, 0, 0, 84, 227, 0, 128, 210
    .byte 9, 2, 128, 210, 63, 0, 9, 235, 65, 0, 0, 84, 227, 255, 143, 210
    .byte 9, 4, 128, 210, 63, 0, 9, 235, 97, 0, 0, 84, 227, 255, 159, 210
    .byte 227, 255, 175, 242, 4, 0, 128, 210, 5, 0, 128, 210, 9, 2, 128, 210
    .byte 63, 0, 9, 235, 96, 7, 0, 84, 9, 4, 128, 210, 63, 0, 9, 235
    .byte 0, 7, 0, 84, 191, 0, 2, 235, 202, 6, 0, 84, 6, 64, 0, 145
    .byte 137, 0, 128, 210, 63, 2, 9, 235, 161, 1, 0, 84, 202, 120, 101, 184
    .byte 235, 255, 159, 210, 235, 255, 175, 242, 74, 1, 11, 138, 11, 0, 128, 210
    .byte 11, 224, 171, 242, 95, 1, 11, 235, 42, 4, 0, 84, 192, 120, 101, 188
    .byte 0, 192, 34, 30, 8, 0, 120, 158, 30, 0, 0, 20, 73, 0, 128, 210
    .byte 63, 2, 9, 235, 97, 1, 0, 84, 202, 120, 101, 120, 235, 255, 143, 210
    .byte 74, 1, 11, 138, 11, 128, 143, 210, 95, 1, 11, 235, 138, 2, 0, 84
    .byte 192, 120, 101, 124, 0, 192, 226, 30, 8, 0, 120, 158, 17, 0, 0, 20
    .byte 202, 120, 101, 248, 235, 255, 159, 210, 235, 255, 191, 242, 235, 255, 223, 242
    .byte 235, 255, 239, 242, 74, 1, 11, 138, 11, 0, 128, 210, 11, 0, 160, 242
    .byte 11, 0, 192, 242, 11, 124, 232, 242, 95, 1, 11, 235, 138, 0, 0, 84
    .byte 192, 120, 101, 252, 8, 0, 120, 158, 2, 0, 0, 20, 64, 0, 32, 212
    .byte 31, 1, 0, 241, 74, 0, 0, 84, 232, 3, 8, 203, 31, 1, 4, 235
    .byte 77, 0, 0, 84, 228, 3, 8, 170, 165, 4, 0, 145, 202, 255, 255, 23
    .byte 37, 0, 128, 210, 9, 2, 128, 210, 63, 0, 9, 235, 32, 1, 0, 84
    .byte 9, 4, 128, 210, 63, 0, 9, 235, 192, 0, 0, 84, 159, 0, 3, 235
    .byte 141, 0, 0, 84, 134, 0, 3, 139, 198, 4, 0, 209, 197, 8, 195, 154
    .byte 230, 3, 2, 170, 137, 0, 128, 210, 63, 0, 9, 235, 97, 0, 0, 84
    .byte 70, 4, 0, 145, 198, 252, 65, 211, 9, 2, 128, 210, 63, 0, 9, 235
    .byte 65, 0, 0, 84, 70, 248, 127, 211, 9, 4, 128, 210, 63, 0, 9, 235
    .byte 65, 0, 0, 84, 70, 244, 126, 211, 199, 188, 0, 145, 231, 252, 68, 211
    .byte 231, 236, 124, 211, 142, 3, 64, 249, 208, 1, 7, 139, 144, 3, 0, 249
    .byte 194, 1, 0, 249, 193, 5, 0, 249, 197, 9, 0, 249, 9, 0, 128, 210
    .byte 201, 13, 0, 249, 207, 129, 0, 145, 8, 0, 128, 210, 137, 0, 128, 210
    .byte 63, 0, 9, 235, 96, 8, 0, 84, 9, 2, 128, 210, 63, 0, 9, 235
    .byte 0, 17, 0, 84, 9, 4, 128, 210, 63, 0, 9, 235, 32, 19, 0, 84
    .byte 31, 1, 2, 235, 74, 7, 0, 84, 6, 64, 0, 145, 137, 0, 128, 210
    .byte 63, 2, 9, 235, 161, 1, 0, 84, 202, 120, 104, 184, 235, 255, 159, 210
    .byte 235, 255, 175, 242, 74, 1, 11, 138, 11, 0, 128, 210, 11, 224, 171, 242
    .byte 95, 1, 11, 235, 42, 4, 0, 84, 192, 120, 104, 188, 0, 192, 34, 30
    .byte 9, 0, 120, 158, 30, 0, 0, 20, 73, 0, 128, 210, 63, 2, 9, 235
    .byte 97, 1, 0, 84, 202, 120, 104, 120, 235, 255, 143, 210, 74, 1, 11, 138
    .byte 11, 128, 143, 210, 95, 1, 11, 235, 138, 2, 0, 84, 192, 120, 104, 124
    .byte 0, 192, 226, 30, 9, 0, 120, 158, 17, 0, 0, 20, 202, 120, 104, 248
    .byte 235, 255, 159, 210, 235, 255, 191, 242, 235, 255, 223, 242, 235, 255, 239, 242
    .byte 74, 1, 11, 138, 11, 0, 128, 210, 11, 0, 160, 242, 11, 0, 192, 242
    .byte 11, 124, 232, 242, 95, 1, 11, 235, 138, 0, 0, 84, 192, 120, 104, 252
    .byte 9, 0, 120, 158, 2, 0, 0, 20, 64, 0, 32, 212, 41, 13, 197, 154
    .byte 234, 15, 128, 210, 236, 3, 10, 203, 63, 1, 10, 235, 77, 0, 0, 84
    .byte 233, 3, 10, 170, 63, 1, 12, 235, 74, 0, 0, 84, 233, 3, 12, 170
    .byte 233, 105, 40, 56, 8, 5, 0, 145, 198, 255, 255, 23, 112, 0, 0, 20
    .byte 31, 1, 2, 235, 202, 8, 0, 84, 6, 64, 0, 145, 137, 0, 128, 210
    .byte 63, 2, 9, 235, 161, 1, 0, 84, 202, 120, 104, 184, 235, 255, 159, 210
    .byte 235, 255, 175, 242, 74, 1, 11, 138, 11, 0, 128, 210, 11, 224, 171, 242
    .byte 95, 1, 11, 235, 42, 4, 0, 84, 192, 120, 104, 188, 0, 192, 34, 30
    .byte 9, 0, 120, 158, 30, 0, 0, 20, 73, 0, 128, 210, 63, 2, 9, 235
    .byte 97, 1, 0, 84, 202, 120, 104, 120, 235, 255, 143, 210, 74, 1, 11, 138
    .byte 11, 128, 143, 210, 95, 1, 11, 235, 138, 2, 0, 84, 192, 120, 104, 124
    .byte 0, 192, 226, 30, 9, 0, 120, 158, 17, 0, 0, 20, 202, 120, 104, 248
    .byte 235, 255, 159, 210, 235, 255, 191, 242, 235, 255, 223, 242, 235, 255, 239, 242
    .byte 74, 1, 11, 138, 11, 0, 128, 210, 11, 0, 160, 242, 11, 0, 192, 242
    .byte 11, 124, 232, 242, 95, 1, 11, 235, 138, 0, 0, 84, 192, 120, 104, 252
    .byte 9, 0, 120, 158, 2, 0, 0, 20, 64, 0, 32, 212, 41, 13, 197, 154
    .byte 234, 0, 128, 210, 237, 3, 10, 203, 63, 1, 10, 235, 77, 0, 0, 84
    .byte 233, 3, 10, 170, 63, 1, 13, 235, 74, 0, 0, 84, 233, 3, 13, 170
    .byte 234, 1, 128, 210, 41, 1, 10, 138, 12, 253, 65, 211, 42, 0, 128, 210
    .byte 10, 1, 10, 138, 95, 1, 0, 241, 97, 0, 0, 84, 233, 105, 44, 56
    .byte 5, 0, 0, 20, 237, 105, 108, 56, 41, 237, 124, 211, 173, 1, 9, 170
    .byte 237, 105, 44, 56, 8, 5, 0, 145, 186, 255, 255, 23, 40, 0, 0, 20
    .byte 31, 1, 2, 235, 74, 2, 0, 84, 6, 64, 0, 145, 137, 0, 128, 210
    .byte 63, 2, 9, 235, 129, 0, 0, 84, 192, 120, 104, 188, 0, 192, 35, 30
    .byte 8, 0, 0, 20, 73, 0, 128, 210, 63, 2, 9, 235, 97, 0, 0, 84
    .byte 192, 120, 104, 124, 3, 0, 0, 20, 192, 120, 104, 252, 0, 192, 99, 30
    .byte 224, 121, 40, 124, 8, 5, 0, 145, 238, 255, 255, 23, 20, 0, 0, 20
    .byte 31, 1, 2, 235, 74, 2, 0, 84, 6, 64, 0, 145, 137, 0, 128, 210
    .byte 63, 2, 9, 235, 97, 0, 0, 84, 192, 120, 104, 188, 9, 0, 0, 20
    .byte 73, 0, 128, 210, 63, 2, 9, 235, 129, 0, 0, 84, 192, 120, 104, 124
    .byte 0, 64, 226, 30, 3, 0, 0, 20, 192, 120, 104, 252, 0, 64, 98, 30
    .byte 224, 121, 40, 188, 8, 5, 0, 145, 238, 255, 255, 23, 224, 3, 14, 170
    .byte 192, 3, 95, 214, 0, 0, 128, 210, 192, 3, 95, 214, 238, 3, 0, 170
    .byte 239, 3, 1, 170, 240, 3, 2, 170, 241, 3, 3, 170, 133, 188, 96, 211
    .byte 134, 124, 80, 211, 135, 60, 64, 211, 136, 192, 112, 211, 31, 1, 0, 241
    .byte 160, 18, 0, 84, 136, 196, 113, 211, 31, 1, 0, 241, 64, 18, 0, 84
    .byte 136, 216, 118, 211, 31, 1, 0, 241, 160, 3, 0, 84, 171, 124, 7, 155
    .byte 224, 3, 11, 170, 0, 244, 126, 211, 0, 124, 0, 145, 0, 252, 68, 211
    .byte 0, 236, 124, 211, 129, 3, 64, 249, 33, 60, 1, 145, 33, 252, 70, 211
    .byte 33, 228, 122, 211, 33, 64, 0, 209, 44, 0, 0, 139, 140, 3, 0, 249
    .byte 241, 3, 1, 170, 43, 2, 0, 249, 43, 6, 0, 249, 41, 66, 0, 145
    .byte 10, 0, 128, 210, 10, 0, 128, 210, 10, 240, 167, 242, 8, 0, 128, 210
    .byte 31, 1, 11, 235, 138, 0, 0, 84, 42, 121, 40, 184, 8, 5, 0, 145
    .byte 252, 255, 255, 23, 224, 3, 17, 170, 192, 3, 95, 214, 31, 2, 0, 241
    .byte 129, 0, 0, 84, 136, 208, 116, 211, 31, 1, 0, 241, 128, 13, 0, 84
    .byte 132, 212, 117, 211, 63, 2, 0, 241, 161, 3, 0, 84, 159, 0, 0, 241
    .byte 97, 0, 0, 84, 171, 124, 6, 155, 2, 0, 0, 20, 203, 124, 7, 155
    .byte 224, 3, 11, 170, 0, 244, 126, 211, 0, 124, 0, 145, 0, 252, 68, 211
    .byte 0, 236, 124, 211, 129, 3, 64, 249, 33, 60, 1, 145, 33, 252, 70, 211
    .byte 33, 228, 122, 211, 33, 64, 0, 209, 44, 0, 0, 139, 140, 3, 0, 249
    .byte 241, 3, 1, 170, 43, 2, 0, 249, 43, 6, 0, 249, 41, 66, 0, 145
    .byte 10, 0, 128, 210, 8, 0, 128, 210, 31, 1, 11, 235, 138, 0, 0, 84
    .byte 42, 121, 40, 184, 8, 5, 0, 145, 252, 255, 255, 23, 192, 65, 0, 145
    .byte 225, 65, 0, 145, 2, 66, 0, 145, 35, 66, 0, 145, 159, 0, 0, 241
    .byte 161, 4, 0, 84, 8, 0, 128, 210, 31, 1, 5, 235, 10, 4, 0, 84
    .byte 9, 0, 128, 210, 63, 1, 6, 235, 106, 3, 0, 84, 11, 125, 6, 155
    .byte 107, 1, 9, 139, 96, 120, 107, 188, 10, 0, 128, 210, 95, 1, 7, 235
    .byte 10, 2, 0, 84, 31, 2, 0, 241, 160, 0, 0, 84, 11, 125, 7, 155
    .byte 107, 1, 10, 139, 65, 120, 107, 188, 4, 0, 0, 20, 12, 0, 128, 210
    .byte 12, 240, 167, 242, 129, 1, 103, 158, 44, 125, 7, 155, 140, 1, 10, 139
    .byte 34, 120, 108, 188, 32, 0, 2, 31, 74, 5, 0, 145, 240, 255, 255, 23
    .byte 11, 125, 6, 155, 107, 1, 9, 139, 96, 120, 43, 188, 41, 5, 0, 145
    .byte 229, 255, 255, 23, 8, 5, 0, 145, 224, 255, 255, 23, 224, 3, 17, 170
    .byte 192, 3, 95, 214, 8, 0, 128, 210, 31, 1, 6, 235, 10, 4, 0, 84
    .byte 9, 0, 128, 210, 63, 1, 7, 235, 106, 3, 0, 84, 11, 125, 7, 155
    .byte 107, 1, 9, 139, 96, 120, 107, 188, 10, 0, 128, 210, 95, 1, 5, 235
    .byte 10, 2, 0, 84, 75, 125, 6, 155, 107, 1, 8, 139, 1, 120, 107, 188
    .byte 31, 2, 0, 241, 160, 0, 0, 84, 76, 125, 7, 155, 140, 1, 9, 139
    .byte 66, 120, 108, 188, 4, 0, 0, 20, 12, 0, 128, 210, 12, 240, 167, 242
    .byte 130, 1, 103, 158, 32, 0, 2, 31, 74, 5, 0, 145, 240, 255, 255, 23
    .byte 11, 125, 7, 155, 107, 1, 9, 139, 96, 120, 43, 188, 41, 5, 0, 145
    .byte 229, 255, 255, 23, 8, 5, 0, 145, 224, 255, 255, 23, 224, 3, 17, 170
    .byte 192, 3, 95, 214, 64, 0, 32, 212, 192, 3, 95, 214, 241, 3, 5, 170
    .byte 69, 124, 4, 155, 63, 2, 0, 241, 97, 0, 0, 84, 175, 240, 125, 211
    .byte 7, 0, 0, 20, 48, 0, 128, 210, 63, 2, 16, 235, 97, 0, 0, 84
    .byte 175, 244, 126, 211, 2, 0, 0, 20, 175, 248, 127, 211, 239, 125, 0, 145
    .byte 239, 253, 68, 211, 239, 237, 124, 211, 142, 3, 64, 249, 206, 61, 1, 145
    .byte 206, 253, 70, 211, 206, 229, 122, 211, 206, 65, 0, 209, 208, 1, 15, 139
    .byte 144, 3, 0, 249, 197, 1, 0, 249, 197, 5, 0, 249, 0, 64, 0, 145
    .byte 33, 64, 0, 145, 197, 65, 0, 145, 63, 2, 0, 241, 193, 13, 0, 84
    .byte 6, 0, 128, 210, 223, 0, 2, 235, 138, 9, 0, 84, 7, 0, 128, 210
    .byte 240, 12, 0, 145, 31, 2, 4, 235, 138, 3, 0, 84, 41, 29, 41, 110
    .byte 140, 29, 44, 110, 8, 0, 128, 210, 31, 1, 3, 235, 234, 1, 0, 84
    .byte 202, 124, 3, 155, 74, 1, 8, 139, 11, 120, 106, 248, 106, 13, 8, 78
    .byte 16, 125, 4, 155, 16, 2, 7, 139, 16, 242, 125, 211, 43, 104, 240, 60
    .byte 16, 66, 0, 145, 45, 104, 240, 60, 73, 205, 107, 78, 76, 205, 109, 78
    .byte 8, 5, 0, 145, 241, 255, 255, 23, 202, 124, 4, 155, 74, 1, 7, 139
    .byte 74, 241, 125, 211, 169, 104, 170, 60, 74, 65, 0, 145, 172, 104, 170, 60
    .byte 231, 16, 0, 145, 227, 255, 255, 23, 240, 4, 0, 145, 31, 2, 4, 235
    .byte 202, 2, 0, 84, 41, 29, 41, 110, 8, 0, 128, 210, 31, 1, 3, 235
    .byte 138, 1, 0, 84, 202, 124, 3, 155, 74, 1, 8, 139, 11, 120, 106, 248
    .byte 106, 13, 8, 78, 12, 125, 4, 155, 140, 1, 7, 139, 140, 241, 125, 211
    .byte 43, 104, 236, 60, 73, 205, 107, 78, 8, 5, 0, 145, 244, 255, 255, 23
    .byte 202, 124, 4, 155, 74, 1, 7, 139, 74, 241, 125, 211, 169, 104, 170, 60
    .byte 231, 8, 0, 145, 233, 255, 255, 23, 255, 0, 4, 235, 42, 2, 0, 84
    .byte 41, 29, 41, 110, 8, 0, 128, 210, 31, 1, 3, 235, 74, 1, 0, 84
    .byte 202, 124, 3, 155, 74, 1, 8, 139, 10, 120, 106, 252, 11, 125, 4, 155
    .byte 107, 1, 7, 139, 43, 120, 107, 252, 73, 37, 75, 31, 8, 5, 0, 145
    .byte 246, 255, 255, 23, 202, 124, 4, 155, 74, 1, 7, 139, 169, 120, 42, 252
    .byte 198, 4, 0, 145, 180, 255, 255, 23, 224, 3, 14, 170, 192, 3, 95, 214
    .byte 6, 0, 128, 210, 223, 0, 2, 235, 42, 3, 0, 84, 7, 0, 128, 210
    .byte 255, 0, 4, 235, 138, 2, 0, 84, 9, 0, 128, 210, 41, 1, 98, 158
    .byte 8, 0, 128, 210, 31, 1, 3, 235, 74, 1, 0, 84, 202, 124, 3, 155
    .byte 74, 1, 8, 139, 10, 120, 106, 252, 11, 125, 4, 155, 107, 1, 7, 139
    .byte 43, 120, 107, 252, 73, 37, 75, 31, 8, 5, 0, 145, 246, 255, 255, 23
    .byte 202, 124, 4, 155, 74, 1, 7, 139, 169, 120, 42, 252, 231, 4, 0, 145
    .byte 236, 255, 255, 23, 198, 4, 0, 145, 231, 255, 255, 23, 224, 3, 14, 170
    .byte 192, 3, 95, 214, 48, 0, 128, 210, 63, 2, 16, 235, 161, 3, 0, 84
    .byte 6, 0, 128, 210, 223, 0, 2, 235, 10, 3, 0, 84, 7, 0, 128, 210
    .byte 255, 0, 4, 235, 106, 2, 0, 84, 233, 3, 39, 30, 8, 0, 128, 210
    .byte 31, 1, 3, 235, 74, 1, 0, 84, 202, 124, 3, 155, 74, 1, 8, 139
    .byte 10, 120, 106, 188, 11, 125, 4, 155, 107, 1, 7, 139, 43, 120, 107, 188
    .byte 73, 37, 11, 31, 8, 5, 0, 145, 246, 255, 255, 23, 202, 124, 4, 155
    .byte 74, 1, 7, 139, 169, 120, 42, 188, 231, 4, 0, 145, 237, 255, 255, 23
    .byte 198, 4, 0, 145, 232, 255, 255, 23, 224, 3, 14, 170, 192, 3, 95, 214
    .byte 6, 0, 128, 210, 223, 0, 2, 235, 106, 3, 0, 84, 7, 0, 128, 210
    .byte 255, 0, 4, 235, 202, 2, 0, 84, 233, 3, 39, 30, 8, 0, 128, 210
    .byte 31, 1, 3, 235, 138, 1, 0, 84, 202, 124, 3, 155, 74, 1, 8, 139
    .byte 10, 120, 106, 124, 74, 65, 226, 30, 11, 125, 4, 155, 107, 1, 7, 139
    .byte 43, 120, 107, 124, 107, 65, 226, 30, 73, 37, 11, 31, 8, 5, 0, 145
    .byte 244, 255, 255, 23, 41, 193, 35, 30, 202, 124, 4, 155, 74, 1, 7, 139
    .byte 169, 120, 42, 124, 231, 4, 0, 145, 234, 255, 255, 23, 198, 4, 0, 145
    .byte 229, 255, 255, 23, 224, 3, 14, 170, 192, 3, 95, 214, 241, 3, 5, 170
    .byte 69, 124, 4, 155, 63, 2, 0, 241, 97, 0, 0, 84, 175, 240, 125, 211
    .byte 7, 0, 0, 20, 48, 0, 128, 210, 63, 2, 16, 235, 97, 0, 0, 84
    .byte 175, 244, 126, 211, 2, 0, 0, 20, 175, 248, 127, 211, 239, 125, 0, 145
    .byte 239, 253, 68, 211, 239, 237, 124, 211, 142, 3, 64, 249, 206, 61, 1, 145
    .byte 206, 253, 70, 211, 206, 229, 122, 211, 206, 65, 0, 209, 208, 1, 15, 139
    .byte 144, 3, 0, 249, 197, 1, 0, 249, 197, 5, 0, 249, 0, 64, 0, 145
    .byte 33, 64, 0, 145, 197, 65, 0, 145, 63, 2, 0, 241, 193, 13, 0, 84
    .byte 6, 0, 128, 210, 223, 0, 2, 235, 138, 9, 0, 84, 7, 0, 128, 210
    .byte 240, 12, 0, 145, 31, 2, 4, 235, 138, 3, 0, 84, 41, 29, 41, 110
    .byte 140, 29, 44, 110, 8, 0, 128, 210, 31, 1, 3, 235, 234, 1, 0, 84
    .byte 202, 124, 3, 155, 74, 1, 8, 139, 11, 120, 106, 248, 106, 13, 8, 78
    .byte 16, 125, 4, 155, 16, 2, 7, 139, 16, 242, 125, 211, 43, 104, 240, 60
    .byte 16, 66, 0, 145, 45, 104, 240, 60, 73, 205, 107, 78, 76, 205, 109, 78
    .byte 8, 5, 0, 145, 241, 255, 255, 23, 202, 124, 4, 155, 74, 1, 7, 139
    .byte 74, 241, 125, 211, 169, 104, 170, 60, 74, 65, 0, 145, 172, 104, 170, 60
    .byte 231, 16, 0, 145, 227, 255, 255, 23, 240, 4, 0, 145, 31, 2, 4, 235
    .byte 202, 2, 0, 84, 41, 29, 41, 110, 8, 0, 128, 210, 31, 1, 3, 235
    .byte 138, 1, 0, 84, 202, 124, 3, 155, 74, 1, 8, 139, 11, 120, 106, 248
    .byte 106, 13, 8, 78, 12, 125, 4, 155, 140, 1, 7, 139, 140, 241, 125, 211
    .byte 43, 104, 236, 60, 73, 205, 107, 78, 8, 5, 0, 145, 244, 255, 255, 23
    .byte 202, 124, 4, 155, 74, 1, 7, 139, 74, 241, 125, 211, 169, 104, 170, 60
    .byte 231, 8, 0, 145, 233, 255, 255, 23, 255, 0, 4, 235, 42, 2, 0, 84
    .byte 41, 29, 41, 110, 8, 0, 128, 210, 31, 1, 3, 235, 74, 1, 0, 84
    .byte 202, 124, 3, 155, 74, 1, 8, 139, 10, 120, 106, 252, 11, 125, 4, 155
    .byte 107, 1, 7, 139, 43, 120, 107, 252, 73, 37, 75, 31, 8, 5, 0, 145
    .byte 246, 255, 255, 23, 202, 124, 4, 155, 74, 1, 7, 139, 169, 120, 42, 252
    .byte 198, 4, 0, 145, 180, 255, 255, 23, 224, 3, 14, 170, 192, 3, 95, 214
    .byte 6, 0, 128, 210, 223, 0, 2, 235, 42, 3, 0, 84, 7, 0, 128, 210
    .byte 255, 0, 4, 235, 138, 2, 0, 84, 9, 0, 128, 210, 41, 1, 98, 158
    .byte 8, 0, 128, 210, 31, 1, 3, 235, 74, 1, 0, 84, 202, 124, 3, 155
    .byte 74, 1, 8, 139, 10, 120, 106, 252, 11, 125, 4, 155, 107, 1, 7, 139
    .byte 43, 120, 107, 252, 73, 37, 75, 31, 8, 5, 0, 145, 246, 255, 255, 23
    .byte 202, 124, 4, 155, 74, 1, 7, 139, 169, 120, 42, 252, 231, 4, 0, 145
    .byte 236, 255, 255, 23, 198, 4, 0, 145, 231, 255, 255, 23, 224, 3, 14, 170
    .byte 192, 3, 95, 214, 48, 0, 128, 210, 63, 2, 16, 235, 161, 3, 0, 84
    .byte 6, 0, 128, 210, 223, 0, 2, 235, 10, 3, 0, 84, 7, 0, 128, 210
    .byte 255, 0, 4, 235, 106, 2, 0, 84, 233, 3, 39, 30, 8, 0, 128, 210
    .byte 31, 1, 3, 235, 74, 1, 0, 84, 202, 124, 3, 155, 74, 1, 8, 139
    .byte 10, 120, 106, 188, 11, 125, 4, 155, 107, 1, 7, 139, 43, 120, 107, 188
    .byte 73, 37, 11, 31, 8, 5, 0, 145, 246, 255, 255, 23, 202, 124, 4, 155
    .byte 74, 1, 7, 139, 169, 120, 42, 188, 231, 4, 0, 145, 237, 255, 255, 23
    .byte 198, 4, 0, 145, 232, 255, 255, 23, 224, 3, 14, 170, 192, 3, 95, 214
    .byte 6, 0, 128, 210, 223, 0, 2, 235, 106, 3, 0, 84, 7, 0, 128, 210
    .byte 255, 0, 4, 235, 202, 2, 0, 84, 233, 3, 39, 30, 8, 0, 128, 210
    .byte 31, 1, 3, 235, 138, 1, 0, 84, 202, 124, 3, 155, 74, 1, 8, 139
    .byte 10, 120, 106, 124, 74, 65, 226, 30, 11, 125, 4, 155, 107, 1, 7, 139
    .byte 43, 120, 107, 124, 107, 65, 226, 30, 73, 37, 11, 31, 8, 5, 0, 145
    .byte 244, 255, 255, 23, 41, 193, 35, 30, 202, 124, 4, 155, 74, 1, 7, 139
    .byte 169, 120, 42, 124, 231, 4, 0, 145, 234, 255, 255, 23, 198, 4, 0, 145
    .byte 229, 255, 255, 23, 224, 3, 14, 170, 192, 3, 95, 214, 139, 3, 64, 249
    .byte 110, 65, 0, 145, 142, 3, 0, 249, 31, 0, 0, 241, 0, 1, 0, 84
    .byte 143, 0, 128, 210, 111, 1, 0, 249, 143, 78, 142, 210, 175, 174, 172, 242
    .byte 111, 5, 0, 249, 96, 33, 0, 145, 192, 3, 95, 214, 175, 0, 128, 210
    .byte 111, 1, 0, 249, 207, 44, 140, 210, 143, 109, 174, 242, 175, 12, 192, 242
    .byte 111, 5, 0, 249, 96, 33, 0, 145, 192, 3, 95, 214, 255, 3, 2, 209
    .byte 254, 3, 0, 249, 234, 195, 0, 145, 31, 0, 0, 241, 202, 0, 0, 84
    .byte 166, 5, 128, 210, 70, 1, 0, 57, 74, 5, 0, 145, 0, 248, 127, 211
    .byte 0, 252, 65, 211, 0, 0, 103, 158, 1, 0, 120, 158, 33, 0, 98, 158
    .byte 0, 56, 97, 30, 63, 0, 0, 241, 161, 0, 0, 84, 6, 6, 128, 210
    .byte 70, 1, 0, 57, 74, 5, 0, 145, 18, 0, 0, 20, 67, 1, 128, 210
    .byte 228, 195, 0, 145, 37, 8, 195, 154, 166, 132, 3, 155, 198, 192, 0, 145
    .byte 132, 4, 0, 209, 134, 0, 0, 57, 225, 3, 5, 170, 63, 0, 0, 241
    .byte 33, 255, 255, 84, 229, 195, 0, 145, 134, 0, 64, 57, 70, 1, 0, 57
    .byte 132, 4, 0, 145, 74, 5, 0, 145, 159, 0, 5, 235, 97, 255, 255, 84
    .byte 198, 5, 128, 210, 70, 1, 0, 57, 74, 5, 0, 145, 70, 1, 128, 210
    .byte 194, 0, 98, 158, 6, 0, 128, 210, 195, 0, 98, 158, 7, 0, 128, 210
    .byte 0, 8, 98, 30, 6, 0, 120, 158, 193, 0, 98, 158, 0, 56, 97, 30
    .byte 198, 192, 0, 145, 70, 1, 0, 57, 74, 5, 0, 145, 231, 4, 0, 145
    .byte 0, 32, 99, 30, 96, 0, 0, 84, 255, 36, 0, 241, 171, 254, 255, 84
    .byte 70, 1, 128, 210, 70, 1, 0, 57, 74, 5, 0, 145, 225, 195, 0, 145
    .byte 66, 1, 1, 203, 32, 0, 128, 210, 144, 0, 128, 210, 16, 64, 160, 242
    .byte 1, 16, 0, 212, 254, 3, 64, 249, 255, 3, 2, 145, 192, 3, 95, 214
    .byte 255, 131, 0, 209, 243, 3, 0, 249, 254, 7, 0, 249, 31, 0, 0, 241
    .byte 225, 0, 0, 84, 193, 44, 140, 210, 129, 109, 174, 242, 161, 76, 193, 242
    .byte 225, 11, 0, 249, 194, 0, 128, 210, 6, 0, 0, 20, 129, 78, 142, 210
    .byte 161, 174, 172, 242, 65, 1, 192, 242, 225, 11, 0, 249, 162, 0, 128, 210
    .byte 32, 0, 128, 210, 225, 67, 0, 145, 144, 0, 128, 210, 16, 64, 160, 242
    .byte 1, 16, 0, 212, 243, 3, 64, 249, 254, 7, 64, 249, 255, 131, 0, 145
    .byte 192, 3, 95, 214
.globl _rt_free
_rt_free:
    .byte 31, 0, 0, 241, 160, 1, 0, 84, 1, 64, 0, 209, 37, 4, 64, 249
    .byte 191, 4, 0, 241, 65, 1, 0, 84, 34, 0, 64, 249, 5, 0, 128, 210
    .byte 37, 4, 0, 249, 131, 3, 64, 249, 36, 0, 2, 139, 159, 0, 3, 235
    .byte 65, 0, 0, 84, 129, 3, 0, 249, 192, 3, 95, 214, 248, 234, 255, 23
    .byte 248, 236, 255, 23, 17, 4, 64, 249, 16, 8, 64, 249, 255, 67, 0, 209
    .byte 229, 3, 0, 249, 69, 124, 4, 155, 175, 240, 125, 211, 239, 125, 0, 145
    .byte 239, 253, 68, 211, 239, 237, 124, 211, 142, 3, 64, 249, 206, 61, 1, 145
    .byte 206, 253, 70, 211, 206, 229, 122, 211, 206, 65, 0, 209, 205, 1, 15, 139
    .byte 141, 3, 0, 249, 197, 1, 0, 249, 197, 5, 0, 249, 0, 128, 0, 145
    .byte 33, 64, 0, 145, 197, 65, 0, 145, 6, 0, 128, 210, 223, 0, 2, 235
    .byte 106, 9, 0, 84, 7, 0, 128, 210, 255, 0, 4, 235, 202, 8, 0, 84
    .byte 9, 0, 128, 210, 41, 1, 98, 158, 8, 0, 128, 210, 31, 1, 3, 235
    .byte 74, 7, 0, 84, 202, 124, 3, 155, 74, 1, 8, 139, 143, 0, 128, 210
    .byte 63, 2, 15, 235, 1, 2, 0, 84, 75, 253, 65, 211, 12, 104, 107, 56
    .byte 47, 0, 128, 210, 79, 1, 15, 138, 255, 1, 0, 241, 64, 0, 0, 84
    .byte 140, 253, 68, 211, 239, 1, 128, 210, 139, 1, 15, 138, 15, 1, 128, 210
    .byte 127, 1, 15, 235, 75, 0, 0, 84, 107, 65, 0, 209, 107, 1, 98, 158
    .byte 19, 0, 0, 20, 15, 2, 128, 210, 63, 2, 15, 235, 129, 0, 0, 84
    .byte 11, 120, 106, 124, 107, 193, 226, 30, 13, 0, 0, 20, 15, 4, 128, 210
    .byte 63, 2, 15, 235, 129, 0, 0, 84, 11, 120, 106, 188, 107, 193, 34, 30
    .byte 7, 0, 0, 20, 11, 104, 106, 56, 15, 16, 128, 210, 127, 1, 15, 235
    .byte 75, 0, 0, 84, 107, 1, 4, 209, 107, 1, 98, 158, 12, 125, 4, 155
    .byte 140, 1, 7, 139, 237, 3, 64, 249, 47, 0, 128, 210, 191, 1, 15, 235
    .byte 129, 0, 0, 84, 42, 120, 108, 188, 74, 193, 34, 30, 8, 0, 0, 20
    .byte 79, 0, 128, 210, 191, 1, 15, 235, 129, 0, 0, 84, 42, 120, 108, 124
    .byte 74, 193, 226, 30, 2, 0, 0, 20, 42, 120, 108, 252, 105, 37, 74, 31
    .byte 8, 5, 0, 145, 198, 255, 255, 23, 16, 2, 98, 158, 41, 9, 112, 30
    .byte 202, 124, 4, 155, 74, 1, 7, 139, 169, 120, 42, 252, 231, 4, 0, 145
    .byte 186, 255, 255, 23, 198, 4, 0, 145, 181, 255, 255, 23, 255, 67, 0, 145
    .byte 224, 3, 14, 170, 192, 3, 95, 214, 191, 57, 3, 213, 0, 0, 64, 121
    .byte 191, 57, 3, 213, 192, 3, 95, 214, 191, 58, 3, 213, 1, 0, 0, 121
    .byte 191, 58, 3, 213, 192, 3, 95, 214, 191, 57, 3, 213, 0, 0, 64, 185
    .byte 191, 57, 3, 213, 192, 3, 95, 214, 191, 58, 3, 213, 1, 0, 0, 185
    .byte 191, 58, 3, 213, 192, 3, 95, 214
.globl ___vir_stack_overflow
___vir_stack_overflow:
    .byte 65, 1, 0, 16, 64, 0, 128, 210, 130, 7, 128, 210, 144, 0, 128, 210
    .byte 16, 64, 160, 242, 1, 16, 0, 212, 32, 0, 128, 210, 48, 0, 128, 210
    .byte 16, 64, 160, 242, 1, 16, 0, 212, 118, 105, 114, 99, 58, 32, 114, 117
    .byte 110, 116, 105, 109, 101, 32, 101, 114, 114, 111, 114, 58, 32, 99, 97, 108
    .byte 108, 45, 115, 116, 97, 99, 107, 32, 101, 120, 104, 97, 117, 115, 116, 105
    .byte 111, 110, 32, 40, 115, 116, 97, 99, 107, 32, 111, 118, 101, 114, 102, 108
    .byte 111, 119, 41, 10
.globl ___vir_asm_start
___vir_asm_start:
    .byte 243, 3, 0, 170, 244, 3, 1, 170, 253, 123, 191, 169, 253, 3, 0, 145
    .byte 0, 0, 128, 210, 1, 0, 128, 210, 1, 0, 160, 242, 65, 0, 192, 242
    .byte 98, 0, 128, 210, 67, 0, 130, 210, 4, 0, 128, 146, 5, 0, 128, 210
    .byte 176, 24, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212, 252, 3, 0, 170
    .byte 10, 0, 144, 210, 129, 3, 10, 139, 129, 3, 0, 249, 11, 0, 128, 210
    .byte 11, 0, 176, 242, 139, 3, 11, 139, 139, 15, 0, 249, 139, 251, 63, 249
    .byte 147, 7, 0, 249, 148, 11, 0, 249, 255, 67, 0, 209, 225, 3, 0, 145
    .byte 96, 0, 128, 210, 80, 24, 128, 210, 16, 64, 160, 242, 1, 16, 0, 212
    .byte 233, 3, 64, 249, 255, 67, 0, 145, 10, 0, 152, 210, 234, 15, 160, 242
    .byte 31, 0, 0, 241, 1, 1, 0, 84, 63, 1, 0, 241, 205, 0, 0, 84
    .byte 11, 0, 128, 210, 11, 0, 162, 242, 63, 1, 11, 235, 72, 0, 0, 84
    .byte 2, 0, 0, 20, 233, 3, 10, 170, 11, 0, 128, 210, 11, 1, 160, 242
    .byte 63, 1, 11, 235, 104, 0, 0, 84, 42, 253, 66, 211, 3, 0, 0, 20
    .byte 10, 0, 128, 210, 138, 0, 160, 242, 41, 1, 10, 203, 169, 3, 9, 203
    .byte 137, 255, 63, 249, 58, 190, 255, 151, 73, 246, 255, 151, 48, 0, 128, 210
    .byte 16, 64, 160, 242, 1, 16, 0, 212, 253, 123, 193, 168, 192, 3, 95, 214
    .byte 16, 0, 0, 144, 16, 2, 64, 249, 0, 2, 31, 214, 16, 0, 0, 144
    .byte 16, 2, 64, 249, 0, 2, 31, 214, 16, 0, 0, 144, 16, 2, 64, 249
    .byte 0, 2, 31, 214, 5, 0, 0, 0, 0, 0, 0, 0
vir_str_1_0:
    .byte 112, 97, 110, 105, 99, 0, 0, 0, 19, 0, 0, 0, 0, 0, 0, 0
vir_str_1_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62
    .byte 32, 105, 56, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
vir_str_2_0:
    .byte 112, 97, 110, 105, 99, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0
vir_str_2_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62
    .byte 32, 105, 49, 54, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
vir_str_3_0:
    .byte 112, 97, 110, 105, 99, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0
vir_str_3_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62
    .byte 32, 105, 51, 50, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
vir_str_4_0:
    .byte 112, 97, 110, 105, 99, 0, 0, 0, 19, 0, 0, 0, 0, 0, 0, 0
vir_str_4_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62
    .byte 32, 117, 56, 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
vir_str_5_0:
    .byte 112, 97, 110, 105, 99, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0
vir_str_5_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62
    .byte 32, 117, 49, 54, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
vir_str_6_0:
    .byte 112, 97, 110, 105, 99, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0
vir_str_6_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62
    .byte 32, 117, 51, 50, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0
vir_str_7_0:
    .byte 112, 97, 110, 105, 99, 0, 0, 0, 31, 0, 0, 0, 0, 0, 0, 0
vir_str_7_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62
    .byte 32, 117, 54, 52, 32, 40, 110, 101, 103, 97, 116, 105, 118, 101, 41, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_19_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_20_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_21_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_22_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_23_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_24_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_25_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_26_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_27_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 16, 0, 0, 0, 0, 0, 0, 0
vir_str_27_1:
    .byte 108, 105, 110, 117, 120, 95, 111, 112, 101, 110, 95, 102, 108, 97, 103, 115
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
vir_str_27_2:
    .byte 100, 97, 114, 119, 105, 110, 95, 111, 112, 101, 110, 95, 102, 108, 97, 103
    .byte 115, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
vir_str_28_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_29_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_30_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_31_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_32_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_33_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_34_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_35_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_36_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_37_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_38_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_39_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_40_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_41_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_42_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_43_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_44_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_45_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_46_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_47_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_48_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_49_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_52_0:
    .byte 103, 101, 116, 116, 105, 109, 101, 111, 102, 100, 97, 121, 0, 0, 0, 0
    .byte 18, 0, 0, 0, 0, 0, 0, 0
vir_str_52_1:
    .byte 109, 97, 99, 104, 95, 116, 105, 109, 101, 98, 97, 115, 101, 95, 105, 110
    .byte 102, 111, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0
vir_str_52_2:
    .byte 109, 97, 99, 104, 95, 97, 98, 115, 111, 108, 117, 116, 101, 95, 116, 105
    .byte 109, 101, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
vir_str_53_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_54_0:
    .byte 115, 121, 115, 95, 119, 114, 105, 116, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_55_0:
    .byte 115, 121, 115, 95, 119, 114, 105, 116, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_56_0:
    .byte 115, 121, 115, 95, 111, 112, 101, 110, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_56_1:
    .byte 115, 121, 115, 95, 108, 115, 101, 101, 107, 0, 0, 0, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_56_2:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_56_3:
    .byte 115, 121, 115, 95, 109, 109, 97, 112, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_56_4:
    .byte 115, 121, 115, 95, 99, 108, 111, 115, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_56_5:
    .byte 115, 121, 115, 95, 114, 101, 97, 100, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_57_0:
    .byte 115, 121, 115, 95, 111, 112, 101, 110, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_57_1:
    .byte 115, 121, 115, 95, 119, 114, 105, 116, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_57_2:
    .byte 115, 121, 115, 95, 99, 108, 111, 115, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_58_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_58_1:
    .byte 115, 121, 115, 95, 109, 109, 97, 112, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_59_0:
    .byte 115, 121, 115, 95, 109, 117, 110, 109, 97, 112, 0, 0, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_60_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_61_0:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_61_1:
    .byte 118, 109, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_62_0:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0, 0, 0, 0
    .byte 7, 0, 0, 0, 0, 0, 0, 0
vir_str_62_1:
    .byte 118, 109, 95, 102, 114, 101, 101, 0, 10, 0, 0, 0, 0, 0, 0, 0
vir_str_63_0:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_66_0:
    .byte 112, 97, 103, 101, 95, 102, 114, 101, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 14, 0, 0, 0, 0, 0, 0, 0
vir_str_77_0:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 99, 111, 117, 110, 116, 0, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_77_1:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_77_2:
    .byte 115, 121, 115, 95, 101, 120, 105, 116, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_77_3:
    .byte 112, 97, 103, 101, 95, 102, 114, 101, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 14, 0, 0, 0, 0, 0, 0, 0
vir_str_78_0:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 99, 111, 117, 110, 116, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_78_1:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 98, 97, 115, 101, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_78_2:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 115, 105, 122, 101, 0, 0, 0
    .byte 17, 0, 0, 0, 0, 0, 0, 0
vir_str_83_0:
    .byte 116, 108, 115, 102, 95, 100, 109, 95, 104, 97, 115, 104, 95, 115, 108, 111
    .byte 116, 0, 0, 0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
vir_str_84_0:
    .byte 116, 108, 115, 102, 95, 100, 109, 95, 104, 97, 115, 104, 95, 115, 108, 111
    .byte 116, 0, 0, 0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
vir_str_85_0:
    .byte 116, 108, 115, 102, 95, 100, 109, 95, 104, 97, 115, 104, 95, 115, 108, 111
    .byte 116, 0, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0
vir_str_85_1:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104
    .byte 95, 105, 110, 115, 101, 114, 116, 0, 23, 0, 0, 0, 0, 0, 0, 0
vir_str_86_0:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104
    .byte 95, 105, 110, 115, 101, 114, 116, 0, 8, 0, 0, 0, 0, 0, 0, 0
vir_str_86_1:
    .byte 115, 121, 115, 95, 101, 120, 105, 116, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 21, 0, 0, 0, 0, 0, 0, 0
vir_str_87_0:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104
    .byte 95, 102, 105, 110, 100, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0
vir_str_88_0:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 102, 105, 110, 100
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0
vir_str_88_1:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104
    .byte 95, 105, 110, 115, 101, 114, 116, 0, 23, 0, 0, 0, 0, 0, 0, 0
vir_str_88_2:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104
    .byte 95, 114, 101, 109, 111, 118, 101, 0, 8, 0, 0, 0, 0, 0, 0, 0
vir_str_90_0:
    .byte 116, 108, 115, 102, 95, 102, 108, 115, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_91_0:
    .byte 116, 108, 115, 102, 95, 102, 108, 115, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_92_0:
    .byte 116, 108, 115, 102, 95, 102, 108, 115, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_92_1:
    .byte 103, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_92_2:
    .byte 116, 108, 115, 102, 95, 102, 102, 115, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_92_3:
    .byte 103, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_92_4:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0, 0, 0, 0
    .byte 16, 0, 0, 0, 0, 0, 0, 0
vir_str_93_0:
    .byte 116, 108, 115, 102, 95, 109, 97, 112, 112, 105, 110, 103, 95, 98, 105, 110
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
vir_str_93_1:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_93_2:
    .byte 115, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_93_3:
    .byte 103, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_93_4:
    .byte 115, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_93_5:
    .byte 103, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_93_6:
    .byte 115, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 16, 0, 0, 0, 0, 0, 0, 0
vir_str_94_0:
    .byte 116, 108, 115, 102, 95, 109, 97, 112, 112, 105, 110, 103, 95, 98, 105, 110
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
vir_str_94_1:
    .byte 115, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_94_2:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_94_3:
    .byte 103, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_94_4:
    .byte 115, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_94_5:
    .byte 103, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_94_6:
    .byte 115, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_95_0:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_95_1:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0, 0, 0, 0
    .byte 17, 0, 0, 0, 0, 0, 0, 0
vir_str_95_2:
    .byte 116, 108, 115, 102, 95, 105, 110, 115, 101, 114, 116, 95, 98, 108, 111, 99
    .byte 107, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
vir_str_95_3:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 97, 100, 100, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_96_0:
    .byte 104, 101, 97, 112, 95, 105, 110, 105, 116, 0, 0, 0, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_96_1:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_96_2:
    .byte 118, 109, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 15, 0, 0, 0, 0, 0, 0, 0
vir_str_96_3:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 97, 100, 100, 0
    .byte 24, 0, 0, 0, 0, 0, 0, 0
vir_str_96_4:
    .byte 116, 108, 115, 102, 95, 115, 101, 97, 114, 99, 104, 95, 115, 117, 105, 116
    .byte 97, 98, 108, 101, 95, 98, 105, 110, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_96_5:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 17, 0, 0, 0, 0, 0, 0, 0
vir_str_96_6:
    .byte 116, 108, 115, 102, 95, 105, 110, 115, 101, 114, 116, 95, 98, 108, 111, 99
    .byte 107, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
vir_str_96_7:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 97, 100, 100, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_96_8:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0, 0, 0, 0
    .byte 17, 0, 0, 0, 0, 0, 0, 0
vir_str_96_9:
    .byte 116, 108, 115, 102, 95, 114, 101, 109, 111, 118, 101, 95, 98, 108, 111, 99
    .byte 107, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
vir_str_97_0:
    .byte 115, 121, 115, 95, 101, 120, 105, 116, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_97_1:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 102, 105, 110, 100, 0, 0, 0
    .byte 16, 0, 0, 0, 0, 0, 0, 0
vir_str_97_2:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 102, 105, 110, 100
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0
vir_str_97_3:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 114, 101, 109, 111
    .byte 118, 101, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
vir_str_97_4:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0, 0, 0, 0
    .byte 7, 0, 0, 0, 0, 0, 0, 0
vir_str_97_5:
    .byte 118, 109, 95, 102, 114, 101, 101, 0, 17, 0, 0, 0, 0, 0, 0, 0
vir_str_97_6:
    .byte 116, 108, 115, 102, 95, 114, 101, 109, 111, 118, 101, 95, 98, 108, 111, 99
    .byte 107, 0, 0, 0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
vir_str_97_7:
    .byte 116, 108, 115, 102, 95, 105, 110, 115, 101, 114, 116, 95, 98, 108, 111, 99
    .byte 107, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
vir_str_98_0:
    .byte 115, 121, 115, 95, 101, 120, 105, 116, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_98_1:
    .byte 104, 101, 97, 112, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_99_0:
    .byte 104, 101, 97, 112, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_99_1:
    .byte 104, 101, 97, 112, 95, 102, 114, 101, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_99_2:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 102, 105, 110, 100, 0, 0, 0
    .byte 16, 0, 0, 0, 0, 0, 0, 0
vir_str_99_3:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 102, 105, 110, 100
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0
vir_str_99_4:
    .byte 104, 101, 97, 112, 95, 114, 101, 97, 108, 108, 111, 99, 95, 97, 114, 101
    .byte 110, 97, 0, 0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
vir_str_99_5:
    .byte 116, 108, 115, 102, 95, 114, 101, 109, 111, 118, 101, 95, 98, 108, 111, 99
    .byte 107, 0, 0, 0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0
vir_str_99_6:
    .byte 116, 108, 115, 102, 95, 105, 110, 115, 101, 114, 116, 95, 98, 108, 111, 99
    .byte 107, 0, 0, 0, 0, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
vir_str_100_0:
    .byte 103, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_100_1:
    .byte 103, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_100_2:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0, 0, 0, 0
    .byte 16, 0, 0, 0, 0, 0, 0, 0
vir_str_100_3:
    .byte 116, 108, 115, 102, 95, 109, 97, 112, 112, 105, 110, 103, 95, 98, 105, 110
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 14, 0, 0, 0, 0, 0, 0, 0
vir_str_100_4:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 99, 111, 117, 110, 116, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_100_5:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 98, 97, 115, 101, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_100_6:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 115, 105, 122, 101, 0, 0, 0
    .byte 14, 0, 0, 0, 0, 0, 0, 0
vir_str_101_0:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 99, 111, 117, 110, 116, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_101_1:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 98, 97, 115, 101, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_101_2:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 115, 105, 122, 101, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_101_3:
    .byte 112, 97, 103, 101, 95, 102, 114, 101, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 17, 0, 0, 0, 0, 0, 0, 0
vir_str_101_4:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 99, 111, 117, 110
    .byte 116, 0, 0, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0
vir_str_101_5:
    .byte 118, 109, 95, 102, 114, 101, 101, 0, 10, 0, 0, 0, 0, 0, 0, 0
vir_str_103_0:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_105_0:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 15, 0, 0, 0, 0, 0, 0, 0
vir_str_105_1:
    .byte 114, 101, 113, 95, 97, 114, 101, 110, 97, 95, 97, 108, 108, 111, 99, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_105_2:
    .byte 104, 101, 97, 112, 95, 105, 110, 105, 116, 0, 0, 0, 0, 0, 0, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_105_3:
    .byte 104, 101, 97, 112, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_106_0:
    .byte 104, 101, 97, 112, 95, 102, 114, 101, 101, 0, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_107_0:
    .byte 118, 105, 114, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0, 0
    .byte 15, 0, 0, 0, 0, 0, 0, 0
vir_str_107_1:
    .byte 114, 101, 113, 95, 97, 114, 101, 110, 97, 95, 97, 108, 108, 111, 99, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_107_2:
    .byte 104, 101, 97, 112, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_107_3:
    .byte 104, 101, 97, 112, 95, 105, 110, 105, 116, 0, 0, 0, 0, 0, 0, 0
    .byte 12, 0, 0, 0, 0, 0, 0, 0
vir_str_107_4:
    .byte 104, 101, 97, 112, 95, 114, 101, 97, 108, 108, 111, 99, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_108_0:
    .byte 118, 105, 114, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_109_0:
    .byte 118, 105, 114, 95, 102, 114, 101, 101, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 11, 0, 0, 0, 0, 0, 0, 0
vir_str_110_0:
    .byte 118, 105, 114, 95, 114, 101, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_111_0:
    .byte 118, 105, 114, 95, 97, 108, 108, 111, 99, 0, 0, 0, 0, 0, 0, 0
    .byte 16, 0, 0, 0, 0, 0, 0, 0
vir_str_112_0:
    .byte 114, 116, 95, 112, 114, 111, 109, 111, 116, 101, 95, 103, 114, 97, 112, 104
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 19, 0, 0, 0, 0, 0, 0, 0
vir_str_115_0:
    .byte 113, 56, 48, 82, 101, 113, 117, 105, 114, 101, 100, 82, 111, 119, 66, 121
    .byte 116, 101, 115, 0, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0
vir_str_116_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 86, 105, 101, 119, 0
    .byte 15, 0, 0, 0, 0, 0, 0, 0
vir_str_119_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 86, 105, 101, 119, 0
    .byte 24, 0, 0, 0, 0, 0, 0, 0
vir_str_120_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 75, 101, 114, 110, 101
    .byte 108, 66, 117, 102, 102, 101, 114, 115, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 15, 0, 0, 0, 0, 0, 0, 0
vir_str_120_1:
    .byte 113, 56, 48, 66, 108, 111, 99, 107, 65, 100, 100, 114, 101, 115, 115, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_120_2:
    .byte 113, 56, 48, 83, 105, 103, 110, 101, 100, 66, 121, 116, 101, 0, 0, 0
    .byte 24, 0, 0, 0, 0, 0, 0, 0
vir_str_121_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 75, 101, 114, 110, 101
    .byte 108, 66, 117, 102, 102, 101, 114, 115, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 15, 0, 0, 0, 0, 0, 0, 0
vir_str_121_1:
    .byte 113, 56, 48, 66, 108, 111, 99, 107, 65, 100, 100, 114, 101, 115, 115, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_121_2:
    .byte 113, 56, 48, 83, 105, 103, 110, 101, 100, 66, 121, 116, 101, 0, 0, 0
    .byte 11, 0, 0, 0, 0, 0, 0, 0
vir_str_122_0:
    .byte 113, 56, 48, 71, 101, 109, 118, 83, 105, 109, 100, 0, 0, 0, 0, 0
    .byte 11, 0, 0, 0, 0, 0, 0, 0
vir_str_123_0:
    .byte 113, 56, 48, 71, 101, 109, 118, 83, 105, 109, 100, 0, 0, 0, 0, 0
    .byte 15, 0, 0, 0, 0, 0, 0, 0
vir_str_124_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 86, 105, 101, 119, 0
    .byte 7, 0, 0, 0, 0, 0, 0, 0
vir_str_124_1:
    .byte 113, 56, 48, 71, 101, 109, 118, 0, 12, 0, 0, 0, 0, 0, 0, 0
vir_str_125_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0, 0, 0, 0
    .byte 17, 0, 0, 0, 0, 0, 0, 0
vir_str_125_1:
    .byte 115, 121, 115, 95, 99, 108, 111, 99, 107, 95, 103, 101, 116, 116, 105, 109
    .byte 101, 0, 0, 0, 0, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
vir_str_130_0:
    .byte 115, 101, 116, 117, 112, 95, 119, 101, 105, 103, 104, 116, 115, 0, 0, 0
    .byte 17, 0, 0, 0, 0, 0, 0, 0
vir_str_130_1:
    .byte 115, 101, 116, 117, 112, 95, 97, 99, 116, 105, 118, 97, 116, 105, 111, 110
    .byte 115, 0, 0, 0, 0, 0, 0, 0, 13, 0, 0, 0, 0, 0, 0, 0
vir_str_130_2:
    .byte 113, 56, 48, 67, 114, 101, 97, 116, 101, 86, 105, 101, 119, 0, 0, 0
    .byte 13, 0, 0, 0, 0, 0, 0, 0
vir_str_130_3:
    .byte 113, 56, 48, 71, 101, 109, 118, 83, 99, 97, 108, 97, 114, 0, 0, 0
    .byte 16, 0, 0, 0, 0, 0, 0, 0
vir_str_130_4:
    .byte 99, 111, 109, 112, 117, 116, 101, 95, 99, 104, 101, 99, 107, 115, 117, 109
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0
vir_str_130_5:
    .byte 110, 111, 119, 95, 110, 115, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0
vir_str_130_6:
    .byte 115, 111, 114, 116, 95, 115, 97, 109, 112, 108, 101, 115, 0, 0, 0, 0
    .byte 25, 0, 0, 0, 0, 0, 0, 0
vir_str_130_7:
    .byte 98, 101, 110, 99, 104, 109, 97, 114, 107, 61, 113, 56, 48, 95, 115, 99
    .byte 97, 108, 97, 114, 95, 103, 101, 109, 118, 0, 0, 0, 0, 0, 0, 0
    .byte 5, 0, 0, 0, 0, 0, 0, 0
vir_str_130_8:
    .byte 114, 111, 119, 115, 61, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0
vir_str_130_9:
    .byte 99, 111, 108, 117, 109, 110, 115, 61, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 9, 0, 0, 0, 0, 0, 0, 0
vir_str_130_10:
    .byte 99, 104, 101, 99, 107, 115, 117, 109, 61, 0, 0, 0, 0, 0, 0, 0
    .byte 8, 0, 0, 0, 0, 0, 0, 0
vir_str_130_11:
    .byte 115, 97, 109, 112, 108, 101, 115, 61, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 10, 0, 0, 0, 0, 0, 0, 0
vir_str_130_12:
    .byte 109, 101, 100, 105, 97, 110, 95, 110, 115, 61, 0, 0
