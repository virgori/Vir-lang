// Target: Darwin ARM64 (Apple clang/Mach-O)
.section __TEXT,__text,regular,pure_instructions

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
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    movz x10, #65535
    movk x10, #65535, lsl #16
    movk x10, #65535, lsl #32
    movk x10, #65535, lsl #48
    str x10, [x9]
    movz x0, #40
    bl _rt_alloc
    mov x21, x0
    movz x20, #0
    mov x0, x21
    movz x1, #0
    mov x2, x20
    movz x20, #0
    mov x0, x21
    movz x1, #8
    mov x2, x20
    movz x20, #0
    mov x0, x21
    movz x1, #16
    mov x2, x20
    movz x20, #0
    mov x0, x21
    movz x1, #24
    mov x2, x20
    movz x20, #0
    mov x0, x21
    movz x1, #32
    mov x2, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    str x21, [x9]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    movz x10, #0
    str x10, [x9]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    movz x10, #0
    str x10, [x9]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #32
    movz x10, #0
    str x10, [x9]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    movz x10, #0
    str x10, [x9]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #48
    movz x10, #0
    str x10, [x9]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_i8
.p2align 2
_to_i8:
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
    mov x20, x0
    movz x21, #0
    movz x21, #0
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
    b.ne LBB_36_3
    b LBB_36_4
LBB_36_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_36_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_36_3:
    adrp x23, vir_str_35_1@PAGE
    add x23, x23, vir_str_35_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_36_5
    b LBB_36_6
LBB_36_4:
    mov x21, x20
    b LBB_36_1
LBB_36_5:
    b LBB_36_4
LBB_36_6:
    mov x22, x23
    b LBB_36_2
LBB_36_7:
    b LBB_36_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_i16
.p2align 2
_to_i16:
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
    mov x20, x0
    movz x21, #0
    movz x21, #0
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
    b.ne LBB_37_3
    b LBB_37_4
LBB_37_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_37_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_37_3:
    adrp x23, vir_str_36_1@PAGE
    add x23, x23, vir_str_36_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_37_5
    b LBB_37_6
LBB_37_4:
    mov x21, x20
    b LBB_37_1
LBB_37_5:
    b LBB_37_4
LBB_37_6:
    mov x22, x23
    b LBB_37_2
LBB_37_7:
    b LBB_37_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_i32
.p2align 2
_to_i32:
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
    mov x20, x0
    movz x21, #0
    movz x21, #0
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
    b.ne LBB_38_3
    b LBB_38_4
LBB_38_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_38_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_38_3:
    adrp x23, vir_str_37_1@PAGE
    add x23, x23, vir_str_37_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_38_5
    b LBB_38_6
LBB_38_4:
    mov x21, x20
    b LBB_38_1
LBB_38_5:
    b LBB_38_4
LBB_38_6:
    mov x22, x23
    b LBB_38_2
LBB_38_7:
    b LBB_38_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_u8
.p2align 2
_to_u8:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_39_0:
    mov x20, x0
    movz x21, #0
    movz x21, #0
    movz x21, #0
    cmp x20, x21
    cset x22, lt
    movz x10, #255
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_39_3
    b LBB_39_4
LBB_39_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_39_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_39_3:
    adrp x23, vir_str_38_1@PAGE
    add x23, x23, vir_str_38_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_39_5
    b LBB_39_6
LBB_39_4:
    mov x21, x20
    b LBB_39_1
LBB_39_5:
    b LBB_39_4
LBB_39_6:
    mov x22, x23
    b LBB_39_2
LBB_39_7:
    b LBB_39_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_u16
.p2align 2
_to_u16:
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
    mov x20, x0
    movz x21, #0
    movz x21, #0
    movz x21, #0
    cmp x20, x21
    cset x22, lt
    movz x10, #65535
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_40_3
    b LBB_40_4
LBB_40_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_40_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_40_3:
    adrp x23, vir_str_39_1@PAGE
    add x23, x23, vir_str_39_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_40_5
    b LBB_40_6
LBB_40_4:
    mov x21, x20
    b LBB_40_1
LBB_40_5:
    b LBB_40_4
LBB_40_6:
    mov x22, x23
    b LBB_40_2
LBB_40_7:
    b LBB_40_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_u32
.p2align 2
_to_u32:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_41_0:
    mov x20, x0
    movz x21, #0
    movz x21, #0
    movz x21, #0
    cmp x20, x21
    cset x22, lt
    movz x10, #65535
    movk x10, #65535, lsl #16
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_41_3
    b LBB_41_4
LBB_41_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_41_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_41_3:
    adrp x23, vir_str_40_1@PAGE
    add x23, x23, vir_str_40_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_41_5
    b LBB_41_6
LBB_41_4:
    mov x21, x20
    b LBB_41_1
LBB_41_5:
    b LBB_41_4
LBB_41_6:
    mov x22, x23
    b LBB_41_2
LBB_41_7:
    b LBB_41_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_u64
.p2align 2
_to_u64:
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
    mov x20, x0
    movz x21, #0
    movz x21, #0
    movz x21, #0
    cmp x20, x21
    cset x21, lt
    cmp x21, #0
    b.ne LBB_42_3
    b LBB_42_4
LBB_42_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_42_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_42_3:
    adrp x23, vir_str_41_1@PAGE
    add x23, x23, vir_str_41_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_42_5
    b LBB_42_6
LBB_42_4:
    mov x21, x20
    b LBB_42_1
LBB_42_5:
    b LBB_42_4
LBB_42_6:
    mov x22, x23
    b LBB_42_2
LBB_42_7:
    b LBB_42_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_f32
.p2align 2
_to_f32:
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
    movz x20, #0
    movz x20, #0
    mov x20, x21
    b LBB_43_1
LBB_43_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_43_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_43_3:
    b LBB_43_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_f64
.p2align 2
_to_f64:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_44_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    mov x20, x21
    b LBB_44_1
LBB_44_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_44_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_44_3:
    b LBB_44_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_bool
.p2align 2
_to_bool:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_45_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    b LBB_45_1
LBB_45_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_45_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_45_3:
    b LBB_45_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _parse_int
.p2align 2
_parse_int:
    ldr x9, [x28, #32760]
    add x9, x9, #320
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
    sub sp, sp, #240
LBB_46_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    mov x20, x21
    str x20, [fp, #-192]
    movz x20, #0
    ldr x9, [fp, #-192]
    cmp x9, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_46_3
    b LBB_46_4
LBB_46_1:
    movz x19, #0
    mov x0, x16
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_46_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_46_3:
    movz x20, #0
    mov x16, x20
    ldr x9, [fp, #-224]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-96]
    ldr x9, [fp, #-200]
    str x9, [fp, #-88]
    ldr x13, [fp, #-184]
    ldr x8, [fp, #-176]
    ldr x27, [fp, #-168]
    b LBB_46_1
LBB_46_4:
    movz x26, #0
    b LBB_46_6
LBB_46_5:
    b LBB_46_4
LBB_46_6:
    ldr x0, [fp, #-192]
    mov x1, x26
    mov x21, x0
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.eq LBB_46_8
    b LBB_46_7
LBB_46_7:
    movz x20, #1
    add x20, x26, x20
    mov x26, x20
    b LBB_46_6
LBB_46_8:
    movz x20, #0
    cmp x26, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_46_9
    b LBB_46_10
LBB_46_9:
    movz x20, #0
    mov x16, x20
    str x26, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-96]
    ldr x9, [fp, #-200]
    str x9, [fp, #-88]
    ldr x13, [fp, #-184]
    ldr x8, [fp, #-176]
    ldr x27, [fp, #-168]
    b LBB_46_1
LBB_46_10:
    movz x24, #0
    movz x23, #0
    movz x20, #0
    ldr x0, [fp, #-192]
    mov x1, x20
    mov x22, x0
    movz x20, #45
    cmp x22, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_46_12
    b LBB_46_13
LBB_46_11:
    b LBB_46_10
LBB_46_12:
    movz x25, #1
    movz x20, #1
    b LBB_46_14
LBB_46_13:
    movz x21, #43
    cmp x22, x21
    cset x21, eq
    cmp x21, #0
    b.ne LBB_46_15
    mov x20, x24
    b LBB_46_16
LBB_46_14:
    cmp x20, x26
    cset x21, ge
    cmp x21, #0
    b.ne LBB_46_17
    b LBB_46_18
LBB_46_15:
    movz x21, #1
    mov x20, x21
    b LBB_46_16
LBB_46_16:
    mov x25, x23
    b LBB_46_14
LBB_46_17:
    movz x21, #0
    mov x16, x21
    str x26, [fp, #-104]
    str x20, [fp, #-96]
    str x25, [fp, #-88]
    ldr x13, [fp, #-184]
    ldr x8, [fp, #-176]
    ldr x27, [fp, #-168]
    b LBB_46_1
LBB_46_18:
    movz x24, #0
    movz x23, #0
    mov x22, x20
    ldr x9, [fp, #-168]
    str x9, [fp, #-160]
    b LBB_46_20
LBB_46_19:
    b LBB_46_18
LBB_46_20:
    cmp x22, x26
    cset x20, lt
    cmp x20, #0
    b.eq LBB_46_22
    b LBB_46_21
LBB_46_21:
    ldr x0, [fp, #-192]
    mov x1, x22
    mov x21, x0
    movz x20, #48
    cmp x21, x20
    cset x20, lt
    movz x9, #1
    str x9, [fp, #-216]
    cmp x20, #0
    b.ne LBB_46_52
    b LBB_46_23
LBB_46_22:
    movz x20, #0
    cmp x23, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_46_45
    b LBB_46_46
LBB_46_23:
    movz x20, #57
    cmp x21, x20
    cset x20, gt
    str x20, [fp, #-112]
    b LBB_46_24
LBB_46_24:
    ldr x9, [fp, #-112]
    cmp x9, #0
    b.ne LBB_46_25
    b LBB_46_26
LBB_46_25:
    movz x20, #0
    mov x16, x20
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_46_1
LBB_46_26:
    movz x20, #48
    sub x20, x21, x20
    movz x17, #52428
    movk x17, #52428, lsl #16
    movk x17, #52428, lsl #32
    movk x17, #3276, lsl #48
    cmp x24, x17
    cset x17, gt
    cmp x17, #0
    b.ne LBB_46_28
    b LBB_46_29
LBB_46_27:
    b LBB_46_26
LBB_46_28:
    movz x17, #0
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_46_1
LBB_46_29:
    movz x17, #52428
    movk x17, #52428, lsl #16
    movk x17, #52428, lsl #32
    movk x17, #3276, lsl #48
    cmp x24, x17
    cset x17, eq
    cmp x17, #0
    b.ne LBB_46_31
    b LBB_46_32
LBB_46_30:
    b LBB_46_29
LBB_46_31:
    movz x17, #1
    cmp x25, x17
    cset x9, eq
    str x9, [fp, #-152]
    movz x17, #8
    cmp x20, x17
    cset x17, eq
    ldr x9, [fp, #-152]
    and x17, x9, x17
    cmp x17, #0
    b.ne LBB_46_33
    b LBB_46_34
LBB_46_32:
    movz x17, #10
    mul x17, x24, x17
    add x17, x17, x20
    mov x24, x17
    movz x17, #1
    mov x23, x17
    movz x17, #1
    add x17, x22, x17
    mov x22, x17
    ldr x9, [fp, #-112]
    str x9, [fp, #-160]
    b LBB_46_20
LBB_46_33:
    movz x17, #1
    add x17, x22, x17
    cmp x17, x26
    cset x17, ne
    cmp x17, #0
    b.ne LBB_46_35
    b LBB_46_36
LBB_46_34:
    movz x17, #0
    cmp x25, x17
    cset x9, eq
    str x9, [fp, #-144]
    movz x17, #7
    cmp x20, x17
    cset x17, gt
    ldr x9, [fp, #-144]
    and x17, x9, x17
    cmp x17, #0
    b.ne LBB_46_39
    b LBB_46_40
LBB_46_35:
    movz x17, #0
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_46_1
LBB_46_36:
    movz x17, #0
    movz x9, #65535
    movk x9, #65535, lsl #16
    movk x9, #65535, lsl #32
    movk x9, #32767, lsl #48
    str x9, [fp, #-128]
    ldr x10, [fp, #-128]
    sub x17, x17, x10
    movz x9, #1
    str x9, [fp, #-120]
    ldr x10, [fp, #-120]
    sub x17, x17, x10
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_46_1
LBB_46_37:
    b LBB_46_36
LBB_46_38:
    b LBB_46_34
LBB_46_39:
    movz x17, #0
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_46_1
LBB_46_40:
    movz x17, #1
    cmp x25, x17
    cset x9, eq
    str x9, [fp, #-136]
    movz x17, #8
    cmp x20, x17
    cset x17, gt
    ldr x9, [fp, #-136]
    and x17, x9, x17
    cmp x17, #0
    b.ne LBB_46_42
    b LBB_46_43
LBB_46_41:
    b LBB_46_40
LBB_46_42:
    movz x17, #0
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_46_1
LBB_46_43:
    b LBB_46_32
LBB_46_44:
    b LBB_46_43
LBB_46_45:
    movz x20, #0
    mov x16, x20
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-160]
    b LBB_46_1
LBB_46_46:
    movz x20, #1
    cmp x25, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_46_48
    b LBB_46_49
LBB_46_47:
    b LBB_46_46
LBB_46_48:
    movz x20, #0
    sub x20, x20, x24
    mov x16, x20
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-160]
    b LBB_46_1
LBB_46_49:
    mov x16, x24
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-160]
    b LBB_46_1
LBB_46_50:
    b LBB_46_49
LBB_46_51:
    mov x16, x20
    ldr x9, [fp, #-224]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-96]
    ldr x9, [fp, #-200]
    str x9, [fp, #-88]
    ldr x13, [fp, #-184]
    ldr x8, [fp, #-176]
    ldr x27, [fp, #-168]
    b LBB_46_1
LBB_46_52:
    ldr x9, [fp, #-216]
    str x9, [fp, #-112]
    b LBB_46_24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _parse_float
.p2align 2
_parse_float:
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
    mov x20, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    b LBB_47_1
LBB_47_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_47_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_47_3:
    b LBB_47_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _digit_value
.p2align 2
_digit_value:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_48_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x20, #48
    cmp x21, x20
    cset x22, ge
    movz x20, #57
    cmp x21, x20
    cset x20, le
    and x20, x22, x20
    cmp x20, #0
    b.ne LBB_48_3
    b LBB_48_4
LBB_48_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_48_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_48_3:
    movz x22, #48
    sub x22, x21, x22
    mov x20, x22
    b LBB_48_1
LBB_48_4:
    movz x22, #65
    cmp x21, x22
    cset x23, ge
    movz x22, #70
    cmp x21, x22
    cset x22, le
    and x22, x23, x22
    cmp x22, #0
    b.ne LBB_48_6
    b LBB_48_7
LBB_48_5:
    b LBB_48_4
LBB_48_6:
    movz x22, #65
    sub x23, x21, x22
    movz x22, #10
    add x22, x23, x22
    mov x20, x22
    b LBB_48_1
LBB_48_7:
    movz x22, #97
    cmp x21, x22
    cset x23, ge
    movz x22, #102
    cmp x21, x22
    cset x22, le
    and x22, x23, x22
    cmp x22, #0
    b.ne LBB_48_9
    b LBB_48_10
LBB_48_8:
    b LBB_48_7
LBB_48_9:
    movz x22, #97
    sub x22, x21, x22
    movz x21, #10
    add x21, x22, x21
    mov x20, x21
    b LBB_48_1
LBB_48_10:
    movz x21, #65535
    movk x21, #65535, lsl #16
    movk x21, #65535, lsl #32
    movk x21, #65535, lsl #48
    mov x20, x21
    b LBB_48_1
LBB_48_11:
    b LBB_48_10
LBB_48_12:
    mov x20, x21
    b LBB_48_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _panic
.p2align 2
_panic:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_49_0:
    mov x22, x0
    movz x21, #0
    movz x20, #0
    mov x0, x22
    mov x20, x0
    movz x20, #1
    mov x0, x20
    b LBB_49_1
LBB_49_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_49_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_i8
.p2align 2
_to_i8:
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
    mov x20, x0
    movz x21, #0
    movz x21, #0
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
    b.ne LBB_85_3
    b LBB_85_4
LBB_85_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_85_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_85_3:
    adrp x23, vir_str_84_1@PAGE
    add x23, x23, vir_str_84_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_85_5
    b LBB_85_6
LBB_85_4:
    mov x21, x20
    b LBB_85_1
LBB_85_5:
    b LBB_85_4
LBB_85_6:
    mov x22, x23
    b LBB_85_2
LBB_85_7:
    b LBB_85_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_i16
.p2align 2
_to_i16:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_86_0:
    mov x20, x0
    movz x21, #0
    movz x21, #0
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
    b.ne LBB_86_3
    b LBB_86_4
LBB_86_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_86_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_86_3:
    adrp x23, vir_str_85_1@PAGE
    add x23, x23, vir_str_85_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_86_5
    b LBB_86_6
LBB_86_4:
    mov x21, x20
    b LBB_86_1
LBB_86_5:
    b LBB_86_4
LBB_86_6:
    mov x22, x23
    b LBB_86_2
LBB_86_7:
    b LBB_86_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_i32
.p2align 2
_to_i32:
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
    mov x20, x0
    movz x21, #0
    movz x21, #0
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
    b.ne LBB_87_3
    b LBB_87_4
LBB_87_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_87_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_87_3:
    adrp x23, vir_str_86_1@PAGE
    add x23, x23, vir_str_86_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_87_5
    b LBB_87_6
LBB_87_4:
    mov x21, x20
    b LBB_87_1
LBB_87_5:
    b LBB_87_4
LBB_87_6:
    mov x22, x23
    b LBB_87_2
LBB_87_7:
    b LBB_87_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_u8
.p2align 2
_to_u8:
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
    movz x21, #0
    movz x21, #0
    movz x21, #0
    cmp x20, x21
    cset x22, lt
    movz x10, #255
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_88_3
    b LBB_88_4
LBB_88_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_88_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_88_3:
    adrp x23, vir_str_87_1@PAGE
    add x23, x23, vir_str_87_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_88_5
    b LBB_88_6
LBB_88_4:
    mov x21, x20
    b LBB_88_1
LBB_88_5:
    b LBB_88_4
LBB_88_6:
    mov x22, x23
    b LBB_88_2
LBB_88_7:
    b LBB_88_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_u16
.p2align 2
_to_u16:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_89_0:
    mov x20, x0
    movz x21, #0
    movz x21, #0
    movz x21, #0
    cmp x20, x21
    cset x22, lt
    movz x10, #65535
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_89_3
    b LBB_89_4
LBB_89_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_89_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_89_3:
    adrp x23, vir_str_88_1@PAGE
    add x23, x23, vir_str_88_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_89_5
    b LBB_89_6
LBB_89_4:
    mov x21, x20
    b LBB_89_1
LBB_89_5:
    b LBB_89_4
LBB_89_6:
    mov x22, x23
    b LBB_89_2
LBB_89_7:
    b LBB_89_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_u32
.p2align 2
_to_u32:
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
    mov x20, x0
    movz x21, #0
    movz x21, #0
    movz x21, #0
    cmp x20, x21
    cset x22, lt
    movz x10, #65535
    movk x10, #65535, lsl #16
    cmp x20, x10
    cset x21, gt
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_90_3
    b LBB_90_4
LBB_90_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_90_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_90_3:
    adrp x23, vir_str_89_1@PAGE
    add x23, x23, vir_str_89_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_90_5
    b LBB_90_6
LBB_90_4:
    mov x21, x20
    b LBB_90_1
LBB_90_5:
    b LBB_90_4
LBB_90_6:
    mov x22, x23
    b LBB_90_2
LBB_90_7:
    b LBB_90_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_u64
.p2align 2
_to_u64:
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
    mov x20, x0
    movz x21, #0
    movz x21, #0
    movz x21, #0
    cmp x20, x21
    cset x21, lt
    cmp x21, #0
    b.ne LBB_91_3
    b LBB_91_4
LBB_91_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_91_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_91_3:
    adrp x23, vir_str_90_1@PAGE
    add x23, x23, vir_str_90_1@PAGEOFF
    movz x19, #0
    mov x0, x23
    bl _panic
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_91_5
    b LBB_91_6
LBB_91_4:
    mov x21, x20
    b LBB_91_1
LBB_91_5:
    b LBB_91_4
LBB_91_6:
    mov x22, x23
    b LBB_91_2
LBB_91_7:
    b LBB_91_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_f32
.p2align 2
_to_f32:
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
    movz x20, #0
    movz x20, #0
    mov x20, x21
    b LBB_92_1
LBB_92_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_92_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_92_3:
    b LBB_92_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_f64
.p2align 2
_to_f64:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_93_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    mov x20, x21
    b LBB_93_1
LBB_93_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_93_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_93_3:
    b LBB_93_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _to_bool
.p2align 2
_to_bool:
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
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    b LBB_94_1
LBB_94_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_94_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_94_3:
    b LBB_94_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _parse_int
.p2align 2
_parse_int:
    ldr x9, [x28, #32760]
    add x9, x9, #320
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
    sub sp, sp, #240
LBB_95_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    mov x20, x21
    str x20, [fp, #-192]
    movz x20, #0
    ldr x9, [fp, #-192]
    cmp x9, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_95_3
    b LBB_95_4
LBB_95_1:
    movz x19, #0
    mov x0, x16
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_95_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_95_3:
    movz x20, #0
    mov x16, x20
    ldr x9, [fp, #-224]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-96]
    ldr x9, [fp, #-200]
    str x9, [fp, #-88]
    ldr x13, [fp, #-184]
    ldr x8, [fp, #-176]
    ldr x27, [fp, #-168]
    b LBB_95_1
LBB_95_4:
    movz x26, #0
    b LBB_95_6
LBB_95_5:
    b LBB_95_4
LBB_95_6:
    ldr x0, [fp, #-192]
    mov x1, x26
    mov x21, x0
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.eq LBB_95_8
    b LBB_95_7
LBB_95_7:
    movz x20, #1
    add x20, x26, x20
    mov x26, x20
    b LBB_95_6
LBB_95_8:
    movz x20, #0
    cmp x26, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_95_9
    b LBB_95_10
LBB_95_9:
    movz x20, #0
    mov x16, x20
    str x26, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-96]
    ldr x9, [fp, #-200]
    str x9, [fp, #-88]
    ldr x13, [fp, #-184]
    ldr x8, [fp, #-176]
    ldr x27, [fp, #-168]
    b LBB_95_1
LBB_95_10:
    movz x24, #0
    movz x23, #0
    movz x20, #0
    ldr x0, [fp, #-192]
    mov x1, x20
    mov x22, x0
    movz x20, #45
    cmp x22, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_95_12
    b LBB_95_13
LBB_95_11:
    b LBB_95_10
LBB_95_12:
    movz x25, #1
    movz x20, #1
    b LBB_95_14
LBB_95_13:
    movz x21, #43
    cmp x22, x21
    cset x21, eq
    cmp x21, #0
    b.ne LBB_95_15
    mov x20, x24
    b LBB_95_16
LBB_95_14:
    cmp x20, x26
    cset x21, ge
    cmp x21, #0
    b.ne LBB_95_17
    b LBB_95_18
LBB_95_15:
    movz x21, #1
    mov x20, x21
    b LBB_95_16
LBB_95_16:
    mov x25, x23
    b LBB_95_14
LBB_95_17:
    movz x21, #0
    mov x16, x21
    str x26, [fp, #-104]
    str x20, [fp, #-96]
    str x25, [fp, #-88]
    ldr x13, [fp, #-184]
    ldr x8, [fp, #-176]
    ldr x27, [fp, #-168]
    b LBB_95_1
LBB_95_18:
    movz x24, #0
    movz x23, #0
    mov x22, x20
    ldr x9, [fp, #-168]
    str x9, [fp, #-160]
    b LBB_95_20
LBB_95_19:
    b LBB_95_18
LBB_95_20:
    cmp x22, x26
    cset x20, lt
    cmp x20, #0
    b.eq LBB_95_22
    b LBB_95_21
LBB_95_21:
    ldr x0, [fp, #-192]
    mov x1, x22
    mov x21, x0
    movz x20, #48
    cmp x21, x20
    cset x20, lt
    movz x9, #1
    str x9, [fp, #-216]
    cmp x20, #0
    b.ne LBB_95_52
    b LBB_95_23
LBB_95_22:
    movz x20, #0
    cmp x23, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_95_45
    b LBB_95_46
LBB_95_23:
    movz x20, #57
    cmp x21, x20
    cset x20, gt
    str x20, [fp, #-112]
    b LBB_95_24
LBB_95_24:
    ldr x9, [fp, #-112]
    cmp x9, #0
    b.ne LBB_95_25
    b LBB_95_26
LBB_95_25:
    movz x20, #0
    mov x16, x20
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_95_1
LBB_95_26:
    movz x20, #48
    sub x20, x21, x20
    movz x17, #52428
    movk x17, #52428, lsl #16
    movk x17, #52428, lsl #32
    movk x17, #3276, lsl #48
    cmp x24, x17
    cset x17, gt
    cmp x17, #0
    b.ne LBB_95_28
    b LBB_95_29
LBB_95_27:
    b LBB_95_26
LBB_95_28:
    movz x17, #0
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_95_1
LBB_95_29:
    movz x17, #52428
    movk x17, #52428, lsl #16
    movk x17, #52428, lsl #32
    movk x17, #3276, lsl #48
    cmp x24, x17
    cset x17, eq
    cmp x17, #0
    b.ne LBB_95_31
    b LBB_95_32
LBB_95_30:
    b LBB_95_29
LBB_95_31:
    movz x17, #1
    cmp x25, x17
    cset x9, eq
    str x9, [fp, #-152]
    movz x17, #8
    cmp x20, x17
    cset x17, eq
    ldr x9, [fp, #-152]
    and x17, x9, x17
    cmp x17, #0
    b.ne LBB_95_33
    b LBB_95_34
LBB_95_32:
    movz x17, #10
    mul x17, x24, x17
    add x17, x17, x20
    mov x24, x17
    movz x17, #1
    mov x23, x17
    movz x17, #1
    add x17, x22, x17
    mov x22, x17
    ldr x9, [fp, #-112]
    str x9, [fp, #-160]
    b LBB_95_20
LBB_95_33:
    movz x17, #1
    add x17, x22, x17
    cmp x17, x26
    cset x17, ne
    cmp x17, #0
    b.ne LBB_95_35
    b LBB_95_36
LBB_95_34:
    movz x17, #0
    cmp x25, x17
    cset x9, eq
    str x9, [fp, #-144]
    movz x17, #7
    cmp x20, x17
    cset x17, gt
    ldr x9, [fp, #-144]
    and x17, x9, x17
    cmp x17, #0
    b.ne LBB_95_39
    b LBB_95_40
LBB_95_35:
    movz x17, #0
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_95_1
LBB_95_36:
    movz x17, #0
    movz x9, #65535
    movk x9, #65535, lsl #16
    movk x9, #65535, lsl #32
    movk x9, #32767, lsl #48
    str x9, [fp, #-128]
    ldr x10, [fp, #-128]
    sub x17, x17, x10
    movz x9, #1
    str x9, [fp, #-120]
    ldr x10, [fp, #-120]
    sub x17, x17, x10
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_95_1
LBB_95_37:
    b LBB_95_36
LBB_95_38:
    b LBB_95_34
LBB_95_39:
    movz x17, #0
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_95_1
LBB_95_40:
    movz x17, #1
    cmp x25, x17
    cset x9, eq
    str x9, [fp, #-136]
    movz x17, #8
    cmp x20, x17
    cset x17, gt
    ldr x9, [fp, #-136]
    and x17, x9, x17
    cmp x17, #0
    b.ne LBB_95_42
    b LBB_95_43
LBB_95_41:
    b LBB_95_40
LBB_95_42:
    movz x17, #0
    mov x16, x17
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-112]
    b LBB_95_1
LBB_95_43:
    b LBB_95_32
LBB_95_44:
    b LBB_95_43
LBB_95_45:
    movz x20, #0
    mov x16, x20
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-160]
    b LBB_95_1
LBB_95_46:
    movz x20, #1
    cmp x25, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_95_48
    b LBB_95_49
LBB_95_47:
    b LBB_95_46
LBB_95_48:
    movz x20, #0
    sub x20, x20, x24
    mov x16, x20
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-160]
    b LBB_95_1
LBB_95_49:
    mov x16, x24
    str x26, [fp, #-104]
    str x22, [fp, #-96]
    str x25, [fp, #-88]
    mov x13, x24
    mov x8, x23
    ldr x27, [fp, #-160]
    b LBB_95_1
LBB_95_50:
    b LBB_95_49
LBB_95_51:
    mov x16, x20
    ldr x9, [fp, #-224]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-96]
    ldr x9, [fp, #-200]
    str x9, [fp, #-88]
    ldr x13, [fp, #-184]
    ldr x8, [fp, #-176]
    ldr x27, [fp, #-168]
    b LBB_95_1
LBB_95_52:
    ldr x9, [fp, #-216]
    str x9, [fp, #-112]
    b LBB_95_24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _parse_float
.p2align 2
_parse_float:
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
    mov x20, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    b LBB_96_1
LBB_96_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_96_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_96_3:
    b LBB_96_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _digit_value
.p2align 2
_digit_value:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_97_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x20, #48
    cmp x21, x20
    cset x22, ge
    movz x20, #57
    cmp x21, x20
    cset x20, le
    and x20, x22, x20
    cmp x20, #0
    b.ne LBB_97_3
    b LBB_97_4
LBB_97_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_97_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_97_3:
    movz x22, #48
    sub x22, x21, x22
    mov x20, x22
    b LBB_97_1
LBB_97_4:
    movz x22, #65
    cmp x21, x22
    cset x23, ge
    movz x22, #70
    cmp x21, x22
    cset x22, le
    and x22, x23, x22
    cmp x22, #0
    b.ne LBB_97_6
    b LBB_97_7
LBB_97_5:
    b LBB_97_4
LBB_97_6:
    movz x22, #65
    sub x23, x21, x22
    movz x22, #10
    add x22, x23, x22
    mov x20, x22
    b LBB_97_1
LBB_97_7:
    movz x22, #97
    cmp x21, x22
    cset x23, ge
    movz x22, #102
    cmp x21, x22
    cset x22, le
    and x22, x23, x22
    cmp x22, #0
    b.ne LBB_97_9
    b LBB_97_10
LBB_97_8:
    b LBB_97_7
LBB_97_9:
    movz x22, #97
    sub x22, x21, x22
    movz x21, #10
    add x21, x22, x21
    mov x20, x21
    b LBB_97_1
LBB_97_10:
    movz x21, #65535
    movk x21, #65535, lsl #16
    movk x21, #65535, lsl #32
    movk x21, #65535, lsl #48
    mov x20, x21
    b LBB_97_1
LBB_97_11:
    b LBB_97_10
LBB_97_12:
    mov x20, x21
    b LBB_97_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _panic
.p2align 2
_panic:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_98_0:
    mov x22, x0
    movz x21, #0
    movz x20, #0
    mov x0, x22
    mov x20, x0
    movz x20, #1
    mov x0, x20
    b LBB_98_1
LBB_98_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_98_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _set_platform_override
.p2align 2
_set_platform_override:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_102_0:
    mov x22, x0
    movz x21, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    str x22, [x9]
    b LBB_102_1
LBB_102_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_102_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_platform
.p2align 2
_sys_platform:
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
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, ge
    cmp x20, #0
    b.ne LBB_104_3
    b LBB_104_4
LBB_104_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_104_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_104_3:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    ldr x20, [x9]
    mov x21, x20
    b LBB_104_1
LBB_104_4:
    mov x20, x0
    mov x21, x20
    b LBB_104_1
LBB_104_5:
    b LBB_104_4
LBB_104_6:
    mov x21, x20
    b LBB_104_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _darwin_open_flags
.p2align 2
_darwin_open_flags:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_197_9999
    bl ___vir_stack_overflow
LBB_197_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_197_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    movz x24, #0
    movz x20, #3
    and x20, x22, x20
    movz x10, #1
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_197_3
    b LBB_197_4
LBB_197_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_197_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_197_3:
    movz x21, #1
    orr x23, x24, x21
    b LBB_197_5
LBB_197_4:
    movz x21, #3
    and x21, x22, x21
    movz x10, #2
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_197_6
    mov x23, x24
    b LBB_197_7
LBB_197_5:
    movz x10, #8
    and x25, x22, x10
    movz x21, #0
    cmp x25, x21
    cset x26, ne
    movz x21, #512
    and x25, x22, x21
    movz x21, #0
    cmp x25, x21
    cset x21, ne
    orr x21, x26, x21
    cmp x21, #0
    b.ne LBB_197_8
    mov x21, x23
    b LBB_197_9
LBB_197_6:
    movz x25, #2
    orr x24, x24, x25
    mov x23, x24
    b LBB_197_7
LBB_197_7:
    b LBB_197_5
LBB_197_8:
    movz x24, #512
    orr x23, x23, x24
    mov x21, x23
    b LBB_197_9
LBB_197_9:
    movz x10, #16
    and x24, x22, x10
    movz x23, #0
    cmp x24, x23
    cset x25, ne
    movz x23, #1024
    and x24, x22, x23
    movz x23, #0
    cmp x24, x23
    cset x23, ne
    orr x23, x25, x23
    cmp x23, #0
    b.ne LBB_197_10
    mov x23, x21
    b LBB_197_11
LBB_197_10:
    movz x24, #1024
    orr x21, x21, x24
    mov x23, x21
    b LBB_197_11
LBB_197_11:
    movz x10, #32
    and x24, x22, x10
    movz x21, #0
    cmp x24, x21
    cset x25, ne
    movz x21, #8
    and x24, x22, x21
    movz x21, #0
    cmp x24, x21
    cset x21, ne
    orr x21, x25, x21
    cmp x21, #0
    b.ne LBB_197_12
    mov x21, x23
    b LBB_197_13
LBB_197_12:
    movz x24, #8
    orr x23, x23, x24
    mov x21, x23
    b LBB_197_13
LBB_197_13:
    movz x10, #64
    and x24, x22, x10
    movz x23, #0
    cmp x24, x23
    cset x24, ne
    movz x23, #2048
    and x23, x22, x23
    movz x22, #0
    cmp x23, x22
    cset x22, ne
    orr x22, x24, x22
    cmp x22, #0
    b.ne LBB_197_14
    mov x22, x21
    b LBB_197_15
LBB_197_14:
    movz x23, #2048
    orr x21, x21, x23
    mov x22, x21
    b LBB_197_15
LBB_197_15:
    mov x20, x22
    b LBB_197_1
LBB_197_16:
    b LBB_197_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _linux_open_flags
.p2align 2
_linux_open_flags:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_198_9999
    bl ___vir_stack_overflow
LBB_198_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_198_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    movz x24, #0
    movz x20, #3
    and x20, x22, x20
    movz x10, #1
    cmp x20, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_198_3
    b LBB_198_4
LBB_198_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_198_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_198_3:
    movz x21, #1
    orr x23, x24, x21
    b LBB_198_5
LBB_198_4:
    movz x21, #3
    and x21, x22, x21
    movz x10, #2
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_198_6
    mov x23, x24
    b LBB_198_7
LBB_198_5:
    movz x10, #8
    and x25, x22, x10
    movz x21, #0
    cmp x25, x21
    cset x26, ne
    movz x21, #512
    and x25, x22, x21
    movz x21, #0
    cmp x25, x21
    cset x21, ne
    orr x21, x26, x21
    cmp x21, #0
    b.ne LBB_198_8
    mov x21, x23
    b LBB_198_9
LBB_198_6:
    movz x25, #2
    orr x24, x24, x25
    mov x23, x24
    b LBB_198_7
LBB_198_7:
    b LBB_198_5
LBB_198_8:
    movz x24, #64
    orr x23, x23, x24
    mov x21, x23
    b LBB_198_9
LBB_198_9:
    movz x10, #16
    and x24, x22, x10
    movz x23, #0
    cmp x24, x23
    cset x25, ne
    movz x23, #1024
    and x24, x22, x23
    movz x23, #0
    cmp x24, x23
    cset x23, ne
    orr x23, x25, x23
    cmp x23, #0
    b.ne LBB_198_10
    mov x23, x21
    b LBB_198_11
LBB_198_10:
    movz x24, #512
    orr x21, x21, x24
    mov x23, x21
    b LBB_198_11
LBB_198_11:
    movz x10, #32
    and x24, x22, x10
    movz x21, #0
    cmp x24, x21
    cset x25, ne
    movz x21, #8
    and x24, x22, x21
    movz x21, #0
    cmp x24, x21
    cset x21, ne
    orr x21, x25, x21
    cmp x21, #0
    b.ne LBB_198_12
    mov x21, x23
    b LBB_198_13
LBB_198_12:
    movz x24, #1024
    orr x23, x23, x24
    mov x21, x23
    b LBB_198_13
LBB_198_13:
    movz x10, #64
    and x24, x22, x10
    movz x23, #0
    cmp x24, x23
    cset x24, ne
    movz x23, #2048
    and x23, x22, x23
    movz x22, #0
    cmp x23, x22
    cset x22, ne
    orr x22, x24, x22
    cmp x22, #0
    b.ne LBB_198_14
    mov x22, x21
    b LBB_198_15
LBB_198_14:
    movz x23, #128
    orr x21, x21, x23
    mov x22, x21
    b LBB_198_15
LBB_198_15:
    mov x20, x22
    b LBB_198_1
LBB_198_16:
    b LBB_198_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_exit
.p2align 2
_sys_exit:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_217_9999
    bl ___vir_stack_overflow
LBB_217_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_217_0:
    mov x21, x0
    movz x20, #0
    movz x22, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_217_3
    b LBB_217_4
LBB_217_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_217_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_217_3:
    movz x10, #2
    cmp x22, x10
    cset x26, eq
    movz x10, #4
    cmp x22, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_217_5
    b LBB_217_6
LBB_217_4:
    mov x23, x24
    b LBB_217_2
LBB_217_5:
    movz x23, #93
    mov x0, x23
    mov x1, x21
    mov x23, x0
    b LBB_217_7
LBB_217_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_217_8
    b LBB_217_9
LBB_217_7:
    b LBB_217_1
LBB_217_8:
    movz x22, #60
    mov x0, x22
    mov x1, x21
    mov x22, x0
    b LBB_217_10
LBB_217_9:
    movz x0, #1
    movk x0, #512, lsl #16
    mov x1, x21
    mov x21, x0
    b LBB_217_10
LBB_217_10:
    b LBB_217_7
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_getpid
.p2align 2
_sys_getpid:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_218_9999
    bl ___vir_stack_overflow
LBB_218_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_218_0:
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x21, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_218_3
    b LBB_218_4
LBB_218_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_218_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_218_3:
    movz x10, #2
    cmp x21, x10
    cset x24, eq
    movz x10, #4
    cmp x21, x10
    cset x23, eq
    orr x23, x24, x23
    cmp x23, #0
    b.ne LBB_218_5
    b LBB_218_6
LBB_218_4:
    mov x22, x25
    b LBB_218_2
LBB_218_5:
    movz x22, #172
    mov x0, x22
    mov x22, x0
    mov x20, x22
    b LBB_218_1
LBB_218_6:
    movz x10, #3
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_218_9
    b LBB_218_10
LBB_218_7:
    mov x20, x22
    b LBB_218_1
LBB_218_8:
    b LBB_218_7
LBB_218_9:
    movz x21, #39
    mov x0, x21
    mov x21, x0
    mov x20, x21
    b LBB_218_1
LBB_218_10:
    movz x0, #20
    movk x0, #512, lsl #16
    mov x21, x0
    mov x20, x21
    b LBB_218_1
LBB_218_11:
    b LBB_218_7
LBB_218_12:
    b LBB_218_11
LBB_218_13:
    b LBB_218_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_fork
.p2align 2
_sys_fork:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_219_9999
    bl ___vir_stack_overflow
LBB_219_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_219_0:
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x21, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_219_3
    b LBB_219_4
LBB_219_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_219_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_219_3:
    movz x10, #2
    cmp x21, x10
    cset x24, eq
    movz x10, #4
    cmp x21, x10
    cset x23, eq
    orr x23, x24, x23
    cmp x23, #0
    b.ne LBB_219_5
    b LBB_219_6
LBB_219_4:
    mov x22, x25
    b LBB_219_2
LBB_219_5:
    movz x27, #220
    movz x26, #17
    movz x25, #0
    movz x24, #0
    movz x23, #0
    movz x22, #0
    mov x0, x27
    mov x1, x26
    mov x2, x25
    mov x3, x24
    mov x4, x23
    mov x5, x22
    mov x22, x0
    mov x20, x22
    b LBB_219_1
LBB_219_6:
    movz x10, #3
    cmp x21, x10
    cset x21, eq
    cmp x21, #0
    b.ne LBB_219_9
    b LBB_219_10
LBB_219_7:
    mov x20, x22
    b LBB_219_1
LBB_219_8:
    b LBB_219_7
LBB_219_9:
    movz x21, #57
    mov x0, x21
    mov x21, x0
    mov x20, x21
    b LBB_219_1
LBB_219_10:
    movz x0, #2
    movk x0, #512, lsl #16
    mov x21, x0
    mov x20, x21
    b LBB_219_1
LBB_219_11:
    b LBB_219_7
LBB_219_12:
    b LBB_219_11
LBB_219_13:
    b LBB_219_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_kill
.p2align 2
_sys_kill:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_220_9999
    bl ___vir_stack_overflow
LBB_220_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_220_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_220_3
    b LBB_220_4
LBB_220_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_220_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_220_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_220_5
    b LBB_220_6
LBB_220_4:
    mov x24, x25
    b LBB_220_2
LBB_220_5:
    movz x24, #129
    mov x0, x24
    mov x1, x22
    mov x2, x21
    mov x24, x0
    mov x20, x24
    b LBB_220_1
LBB_220_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_220_9
    b LBB_220_10
LBB_220_7:
    mov x20, x24
    b LBB_220_1
LBB_220_8:
    b LBB_220_7
LBB_220_9:
    movz x23, #62
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_220_1
LBB_220_10:
    movz x0, #37
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_220_1
LBB_220_11:
    b LBB_220_7
LBB_220_12:
    b LBB_220_11
LBB_220_13:
    b LBB_220_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_wait4
.p2align 2
_sys_wait4:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_221_9999
    bl ___vir_stack_overflow
LBB_221_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_221_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_221_3
    b LBB_221_4
LBB_221_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_221_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_221_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_221_5
    b LBB_221_6
LBB_221_4:
    ldr x23, [fp, #-88]
    b LBB_221_2
LBB_221_5:
    movz x21, #260
    movz x20, #0
    mov x0, x21
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x4, x20
    mov x20, x0
    mov x24, x20
    b LBB_221_1
LBB_221_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_221_9
    b LBB_221_10
LBB_221_7:
    mov x24, x20
    b LBB_221_1
LBB_221_8:
    b LBB_221_7
LBB_221_9:
    movz x22, #61
    movz x21, #0
    mov x0, x22
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x4, x21
    mov x21, x0
    mov x24, x21
    b LBB_221_1
LBB_221_10:
    movz x21, #0
    movz x0, #7
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x4, x21
    mov x21, x0
    mov x24, x21
    b LBB_221_1
LBB_221_11:
    b LBB_221_7
LBB_221_12:
    b LBB_221_11
LBB_221_13:
    b LBB_221_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_execve
.p2align 2
_sys_execve:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_222_9999
    bl ___vir_stack_overflow
LBB_222_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_222_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_222_3
    b LBB_222_4
LBB_222_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_222_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_222_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_222_5
    b LBB_222_6
LBB_222_4:
    ldr x23, [fp, #-88]
    b LBB_222_2
LBB_222_5:
    movz x20, #221
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_222_1
LBB_222_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_222_9
    b LBB_222_10
LBB_222_7:
    mov x24, x21
    b LBB_222_1
LBB_222_8:
    b LBB_222_7
LBB_222_9:
    movz x20, #59
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_222_1
LBB_222_10:
    movz x0, #59
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_222_1
LBB_222_11:
    b LBB_222_7
LBB_222_12:
    b LBB_222_11
LBB_222_13:
    b LBB_222_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_read
.p2align 2
_sys_read:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_223_9999
    bl ___vir_stack_overflow
LBB_223_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_223_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_223_3
    b LBB_223_4
LBB_223_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_223_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_223_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_223_5
    b LBB_223_6
LBB_223_4:
    ldr x23, [fp, #-88]
    b LBB_223_2
LBB_223_5:
    movz x20, #63
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_223_1
LBB_223_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_223_9
    b LBB_223_10
LBB_223_7:
    mov x24, x21
    b LBB_223_1
LBB_223_8:
    b LBB_223_7
LBB_223_9:
    movz x20, #0
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_223_1
LBB_223_10:
    movz x0, #3
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_223_1
LBB_223_11:
    b LBB_223_7
LBB_223_12:
    b LBB_223_11
LBB_223_13:
    b LBB_223_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_write
.p2align 2
_sys_write:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_224_9999
    bl ___vir_stack_overflow
LBB_224_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_224_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_224_3
    b LBB_224_4
LBB_224_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_224_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_224_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_224_5
    b LBB_224_6
LBB_224_4:
    ldr x23, [fp, #-88]
    b LBB_224_2
LBB_224_5:
    movz x20, #64
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_224_1
LBB_224_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_224_9
    b LBB_224_10
LBB_224_7:
    mov x24, x21
    b LBB_224_1
LBB_224_8:
    b LBB_224_7
LBB_224_9:
    movz x20, #1
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_224_1
LBB_224_10:
    movz x0, #4
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_224_1
LBB_224_11:
    b LBB_224_7
LBB_224_12:
    b LBB_224_11
LBB_224_13:
    b LBB_224_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_open
.p2align 2
_sys_open:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_225_9999
    bl ___vir_stack_overflow
LBB_225_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_225_0:
    mov x27, x0
    mov x21, x1
    mov x26, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    str x19, [fp, #-96]
    ldr x9, [fp, #-96]
    cmp x9, #0
    b.eq LBB_225_3
    b LBB_225_4
LBB_225_1:
    movz x19, #0
    mov x0, x25
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_225_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_225_3:
    movz x10, #2
    cmp x23, x10
    cset x22, eq
    movz x10, #4
    cmp x23, x10
    cset x20, eq
    orr x20, x22, x20
    cmp x20, #0
    b.ne LBB_225_5
    b LBB_225_6
LBB_225_4:
    ldr x24, [fp, #-96]
    b LBB_225_2
LBB_225_5:
    movz x19, #0
    mov x0, x21
    bl _linux_open_flags
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_225_8
    b LBB_225_9
LBB_225_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_225_11
    b LBB_225_12
LBB_225_7:
    ldr x25, [fp, #-104]
    b LBB_225_1
LBB_225_8:
    mov x23, x22
    movz x22, #56
    mov x0, x22
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x27
    mov x3, x23
    mov x4, x26
    mov x22, x0
    mov x25, x22
    b LBB_225_1
LBB_225_9:
    mov x24, x20
    b LBB_225_2
LBB_225_10:
    b LBB_225_7
LBB_225_11:
    movz x19, #0
    mov x0, x21
    bl _linux_open_flags
    mov x20, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_225_14
    b LBB_225_15
LBB_225_12:
    movz x19, #0
    mov x0, x21
    bl _darwin_open_flags
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_225_17
    b LBB_225_18
LBB_225_13:
    b LBB_225_7
LBB_225_14:
    str x20, [fp, #-88]
    movz x20, #257
    mov x0, x20
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x27
    ldr x3, [fp, #-88]
    mov x4, x26
    mov x20, x0
    mov x25, x20
    b LBB_225_1
LBB_225_15:
    mov x24, x23
    b LBB_225_2
LBB_225_16:
    b LBB_225_13
LBB_225_17:
    movz x0, #5
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x22
    mov x3, x26
    mov x20, x0
    mov x25, x20
    b LBB_225_1
LBB_225_18:
    mov x24, x21
    b LBB_225_2
LBB_225_19:
    b LBB_225_13
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_close
.p2align 2
_sys_close:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_226_9999
    bl ___vir_stack_overflow
LBB_226_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_226_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_226_3
    b LBB_226_4
LBB_226_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_226_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_226_3:
    movz x10, #2
    cmp x22, x10
    cset x26, eq
    movz x10, #4
    cmp x22, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_226_5
    b LBB_226_6
LBB_226_4:
    mov x23, x24
    b LBB_226_2
LBB_226_5:
    movz x23, #57
    mov x0, x23
    mov x1, x21
    mov x23, x0
    mov x20, x23
    b LBB_226_1
LBB_226_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_226_9
    b LBB_226_10
LBB_226_7:
    mov x20, x23
    b LBB_226_1
LBB_226_8:
    b LBB_226_7
LBB_226_9:
    movz x22, #3
    mov x0, x22
    mov x1, x21
    mov x22, x0
    mov x20, x22
    b LBB_226_1
LBB_226_10:
    movz x0, #6
    movk x0, #512, lsl #16
    mov x1, x21
    mov x21, x0
    mov x20, x21
    b LBB_226_1
LBB_226_11:
    b LBB_226_7
LBB_226_12:
    b LBB_226_11
LBB_226_13:
    b LBB_226_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_lseek
.p2align 2
_sys_lseek:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_227_9999
    bl ___vir_stack_overflow
LBB_227_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_227_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_227_3
    b LBB_227_4
LBB_227_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_227_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_227_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_227_5
    b LBB_227_6
LBB_227_4:
    ldr x23, [fp, #-88]
    b LBB_227_2
LBB_227_5:
    movz x20, #62
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_227_1
LBB_227_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_227_9
    b LBB_227_10
LBB_227_7:
    mov x24, x21
    b LBB_227_1
LBB_227_8:
    b LBB_227_7
LBB_227_9:
    movz x20, #8
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_227_1
LBB_227_10:
    movz x0, #199
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_227_1
LBB_227_11:
    b LBB_227_7
LBB_227_12:
    b LBB_227_11
LBB_227_13:
    b LBB_227_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_fstat
.p2align 2
_sys_fstat:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_228_9999
    bl ___vir_stack_overflow
LBB_228_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_228_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_228_3
    b LBB_228_4
LBB_228_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_228_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_228_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_228_5
    b LBB_228_6
LBB_228_4:
    mov x24, x25
    b LBB_228_2
LBB_228_5:
    movz x24, #80
    mov x0, x24
    mov x1, x22
    mov x2, x21
    mov x24, x0
    mov x20, x24
    b LBB_228_1
LBB_228_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_228_9
    b LBB_228_10
LBB_228_7:
    mov x20, x24
    b LBB_228_1
LBB_228_8:
    b LBB_228_7
LBB_228_9:
    movz x23, #5
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_228_1
LBB_228_10:
    movz x0, #339
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_228_1
LBB_228_11:
    b LBB_228_7
LBB_228_12:
    b LBB_228_11
LBB_228_13:
    b LBB_228_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_ftruncate
.p2align 2
_sys_ftruncate:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_229_9999
    bl ___vir_stack_overflow
LBB_229_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_229_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_229_3
    b LBB_229_4
LBB_229_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_229_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_229_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_229_5
    b LBB_229_6
LBB_229_4:
    mov x24, x25
    b LBB_229_2
LBB_229_5:
    movz x24, #46
    mov x0, x24
    mov x1, x22
    mov x2, x21
    mov x24, x0
    mov x20, x24
    b LBB_229_1
LBB_229_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_229_9
    b LBB_229_10
LBB_229_7:
    mov x20, x24
    b LBB_229_1
LBB_229_8:
    b LBB_229_7
LBB_229_9:
    movz x23, #77
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_229_1
LBB_229_10:
    movz x0, #201
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_229_1
LBB_229_11:
    b LBB_229_7
LBB_229_12:
    b LBB_229_11
LBB_229_13:
    b LBB_229_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_unlink
.p2align 2
_sys_unlink:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_230_9999
    bl ___vir_stack_overflow
LBB_230_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_230_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_230_3
    b LBB_230_4
LBB_230_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_230_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_230_3:
    movz x10, #2
    cmp x22, x10
    cset x26, eq
    movz x10, #4
    cmp x22, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_230_5
    b LBB_230_6
LBB_230_4:
    mov x23, x24
    b LBB_230_2
LBB_230_5:
    movz x24, #35
    movz x23, #0
    mov x0, x24
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x21
    mov x3, x23
    mov x23, x0
    mov x20, x23
    b LBB_230_1
LBB_230_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_230_9
    b LBB_230_10
LBB_230_7:
    mov x20, x23
    b LBB_230_1
LBB_230_8:
    b LBB_230_7
LBB_230_9:
    movz x22, #87
    mov x0, x22
    mov x1, x21
    mov x22, x0
    mov x20, x22
    b LBB_230_1
LBB_230_10:
    movz x0, #10
    movk x0, #512, lsl #16
    mov x1, x21
    mov x21, x0
    mov x20, x21
    b LBB_230_1
LBB_230_11:
    b LBB_230_7
LBB_230_12:
    b LBB_230_11
LBB_230_13:
    b LBB_230_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_rename
.p2align 2
_sys_rename:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_231_9999
    bl ___vir_stack_overflow
LBB_231_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_231_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_231_3
    b LBB_231_4
LBB_231_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_231_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_231_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_231_5
    b LBB_231_6
LBB_231_4:
    mov x24, x25
    b LBB_231_2
LBB_231_5:
    movz x24, #38
    mov x0, x24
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
    mov x24, x0
    mov x20, x24
    b LBB_231_1
LBB_231_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_231_9
    b LBB_231_10
LBB_231_7:
    mov x20, x24
    b LBB_231_1
LBB_231_8:
    b LBB_231_7
LBB_231_9:
    movz x23, #82
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_231_1
LBB_231_10:
    movz x0, #128
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_231_1
LBB_231_11:
    b LBB_231_7
LBB_231_12:
    b LBB_231_11
LBB_231_13:
    b LBB_231_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_mkdir
.p2align 2
_sys_mkdir:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_232_9999
    bl ___vir_stack_overflow
LBB_232_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_232_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_232_3
    b LBB_232_4
LBB_232_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_232_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_232_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_232_5
    b LBB_232_6
LBB_232_4:
    mov x24, x25
    b LBB_232_2
LBB_232_5:
    movz x24, #34
    mov x0, x24
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x22
    mov x3, x21
    mov x24, x0
    mov x20, x24
    b LBB_232_1
LBB_232_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_232_9
    b LBB_232_10
LBB_232_7:
    mov x20, x24
    b LBB_232_1
LBB_232_8:
    b LBB_232_7
LBB_232_9:
    movz x23, #83
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_232_1
LBB_232_10:
    movz x0, #136
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_232_1
LBB_232_11:
    b LBB_232_7
LBB_232_12:
    b LBB_232_11
LBB_232_13:
    b LBB_232_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_rmdir
.p2align 2
_sys_rmdir:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_233_9999
    bl ___vir_stack_overflow
LBB_233_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_233_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_233_3
    b LBB_233_4
LBB_233_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_233_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_233_3:
    movz x10, #2
    cmp x22, x10
    cset x26, eq
    movz x10, #4
    cmp x22, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_233_5
    b LBB_233_6
LBB_233_4:
    mov x23, x24
    b LBB_233_2
LBB_233_5:
    movz x24, #35
    movz x23, #512
    mov x0, x24
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x21
    mov x3, x23
    mov x23, x0
    mov x20, x23
    b LBB_233_1
LBB_233_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_233_9
    b LBB_233_10
LBB_233_7:
    mov x20, x23
    b LBB_233_1
LBB_233_8:
    b LBB_233_7
LBB_233_9:
    movz x22, #84
    mov x0, x22
    mov x1, x21
    mov x22, x0
    mov x20, x22
    b LBB_233_1
LBB_233_10:
    movz x0, #137
    movk x0, #512, lsl #16
    mov x1, x21
    mov x21, x0
    mov x20, x21
    b LBB_233_1
LBB_233_11:
    b LBB_233_7
LBB_233_12:
    b LBB_233_11
LBB_233_13:
    b LBB_233_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_getcwd
.p2align 2
_sys_getcwd:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_234_9999
    bl ___vir_stack_overflow
LBB_234_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_234_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_234_3
    b LBB_234_4
LBB_234_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_234_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_234_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_234_5
    b LBB_234_6
LBB_234_4:
    mov x24, x25
    b LBB_234_2
LBB_234_5:
    movz x24, #17
    mov x0, x24
    mov x1, x22
    mov x2, x21
    mov x24, x0
    mov x20, x24
    b LBB_234_1
LBB_234_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_234_9
    b LBB_234_10
LBB_234_7:
    mov x20, x24
    b LBB_234_1
LBB_234_8:
    b LBB_234_7
LBB_234_9:
    movz x23, #79
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_234_1
LBB_234_10:
    movz x0, #296
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_234_1
LBB_234_11:
    b LBB_234_7
LBB_234_12:
    b LBB_234_11
LBB_234_13:
    b LBB_234_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_chmod
.p2align 2
_sys_chmod:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_235_9999
    bl ___vir_stack_overflow
LBB_235_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_235_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_235_3
    b LBB_235_4
LBB_235_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_235_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_235_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_235_5
    b LBB_235_6
LBB_235_4:
    mov x24, x25
    b LBB_235_2
LBB_235_5:
    movz x24, #53
    mov x0, x24
    movz x1, #65436
    movk x1, #65535, lsl #16
    movk x1, #65535, lsl #32
    movk x1, #65535, lsl #48
    mov x2, x22
    mov x3, x21
    mov x24, x0
    mov x20, x24
    b LBB_235_1
LBB_235_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_235_9
    b LBB_235_10
LBB_235_7:
    mov x20, x24
    b LBB_235_1
LBB_235_8:
    b LBB_235_7
LBB_235_9:
    movz x23, #90
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_235_1
LBB_235_10:
    movz x0, #15
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_235_1
LBB_235_11:
    b LBB_235_7
LBB_235_12:
    b LBB_235_11
LBB_235_13:
    b LBB_235_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_mmap
.p2align 2
_sys_mmap:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_236_9999
    bl ___vir_stack_overflow
LBB_236_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_236_0:
    str x0, [fp, #-104]
    mov x27, x1
    mov x26, x2
    mov x25, x3
    mov x24, x4
    mov x23, x5
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x21, x0
    str x19, [fp, #-112]
    ldr x9, [fp, #-112]
    cmp x9, #0
    b.eq LBB_236_3
    b LBB_236_4
LBB_236_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_236_2:
    ldr x19, [fp, #-96]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_236_3:
    movz x10, #2
    cmp x21, x10
    cset x9, eq
    str x9, [fp, #-88]
    movz x10, #4
    cmp x21, x10
    cset x20, eq
    ldr x9, [fp, #-88]
    orr x20, x9, x20
    cmp x20, #0
    b.ne LBB_236_5
    b LBB_236_6
LBB_236_4:
    ldr x9, [fp, #-112]
    str x9, [fp, #-96]
    b LBB_236_2
LBB_236_5:
    movz x20, #222
    mov x0, x20
    ldr x1, [fp, #-104]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    mov x20, x0
    mov x22, x20
    b LBB_236_1
LBB_236_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_236_9
    b LBB_236_10
LBB_236_7:
    mov x22, x21
    b LBB_236_1
LBB_236_8:
    b LBB_236_7
LBB_236_9:
    movz x20, #9
    mov x0, x20
    ldr x1, [fp, #-104]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    mov x20, x0
    mov x22, x20
    b LBB_236_1
LBB_236_10:
    movz x0, #197
    movk x0, #512, lsl #16
    ldr x1, [fp, #-104]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    mov x20, x0
    mov x22, x20
    b LBB_236_1
LBB_236_11:
    b LBB_236_7
LBB_236_12:
    b LBB_236_11
LBB_236_13:
    b LBB_236_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_munmap
.p2align 2
_sys_munmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_237_9999
    bl ___vir_stack_overflow
LBB_237_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_237_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_237_3
    b LBB_237_4
LBB_237_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_237_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_237_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_237_5
    b LBB_237_6
LBB_237_4:
    mov x24, x25
    b LBB_237_2
LBB_237_5:
    movz x24, #215
    mov x0, x24
    mov x1, x22
    mov x2, x21
    mov x24, x0
    mov x20, x24
    b LBB_237_1
LBB_237_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_237_9
    b LBB_237_10
LBB_237_7:
    mov x20, x24
    b LBB_237_1
LBB_237_8:
    b LBB_237_7
LBB_237_9:
    movz x23, #11
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_237_1
LBB_237_10:
    movz x0, #73
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_237_1
LBB_237_11:
    b LBB_237_7
LBB_237_12:
    b LBB_237_11
LBB_237_13:
    b LBB_237_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_mprotect
.p2align 2
_sys_mprotect:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_238_9999
    bl ___vir_stack_overflow
LBB_238_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_238_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_238_3
    b LBB_238_4
LBB_238_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_238_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_238_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_238_5
    b LBB_238_6
LBB_238_4:
    ldr x23, [fp, #-88]
    b LBB_238_2
LBB_238_5:
    movz x20, #226
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_238_1
LBB_238_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_238_9
    b LBB_238_10
LBB_238_7:
    mov x24, x21
    b LBB_238_1
LBB_238_8:
    b LBB_238_7
LBB_238_9:
    movz x20, #10
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_238_1
LBB_238_10:
    movz x0, #74
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_238_1
LBB_238_11:
    b LBB_238_7
LBB_238_12:
    b LBB_238_11
LBB_238_13:
    b LBB_238_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_pipe
.p2align 2
_sys_pipe:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_239_9999
    bl ___vir_stack_overflow
LBB_239_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_239_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_239_3
    b LBB_239_4
LBB_239_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_239_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_239_3:
    movz x10, #2
    cmp x22, x10
    cset x26, eq
    movz x10, #4
    cmp x22, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_239_5
    b LBB_239_6
LBB_239_4:
    mov x23, x24
    b LBB_239_2
LBB_239_5:
    movz x24, #59
    movz x23, #0
    mov x0, x24
    mov x1, x21
    mov x2, x23
    mov x23, x0
    mov x20, x23
    b LBB_239_1
LBB_239_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_239_9
    b LBB_239_10
LBB_239_7:
    mov x20, x24
    b LBB_239_1
LBB_239_8:
    b LBB_239_7
LBB_239_9:
    movz x23, #293
    movz x22, #0
    mov x0, x23
    mov x1, x21
    mov x2, x22
    mov x22, x0
    mov x20, x22
    b LBB_239_1
LBB_239_10:
    movz x0, #42
    movk x0, #512, lsl #16
    mov x1, x21
    mov x21, x0
    mov x20, x21
    b LBB_239_1
LBB_239_11:
    b LBB_239_7
LBB_239_12:
    b LBB_239_11
LBB_239_13:
    b LBB_239_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_dup
.p2align 2
_sys_dup:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_240_9999
    bl ___vir_stack_overflow
LBB_240_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_240_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_240_3
    b LBB_240_4
LBB_240_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_240_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_240_3:
    movz x10, #2
    cmp x22, x10
    cset x26, eq
    movz x10, #4
    cmp x22, x10
    cset x25, eq
    orr x25, x26, x25
    cmp x25, #0
    b.ne LBB_240_5
    b LBB_240_6
LBB_240_4:
    mov x23, x24
    b LBB_240_2
LBB_240_5:
    movz x23, #23
    mov x0, x23
    mov x1, x21
    mov x23, x0
    mov x20, x23
    b LBB_240_1
LBB_240_6:
    movz x10, #3
    cmp x22, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_240_9
    b LBB_240_10
LBB_240_7:
    mov x20, x23
    b LBB_240_1
LBB_240_8:
    b LBB_240_7
LBB_240_9:
    movz x22, #32
    mov x0, x22
    mov x1, x21
    mov x22, x0
    mov x20, x22
    b LBB_240_1
LBB_240_10:
    movz x0, #41
    movk x0, #512, lsl #16
    mov x1, x21
    mov x21, x0
    mov x20, x21
    b LBB_240_1
LBB_240_11:
    b LBB_240_7
LBB_240_12:
    b LBB_240_11
LBB_240_13:
    b LBB_240_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_socket
.p2align 2
_sys_socket:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_241_9999
    bl ___vir_stack_overflow
LBB_241_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_241_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_241_3
    b LBB_241_4
LBB_241_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_241_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_241_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_241_5
    b LBB_241_6
LBB_241_4:
    ldr x23, [fp, #-88]
    b LBB_241_2
LBB_241_5:
    movz x0, #198
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_241_1
LBB_241_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_241_9
    b LBB_241_10
LBB_241_7:
    mov x24, x21
    b LBB_241_1
LBB_241_8:
    b LBB_241_7
LBB_241_9:
    movz x20, #41
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_241_1
LBB_241_10:
    movz x0, #97
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_241_1
LBB_241_11:
    b LBB_241_7
LBB_241_12:
    b LBB_241_11
LBB_241_13:
    b LBB_241_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_connect
.p2align 2
_sys_connect:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_242_9999
    bl ___vir_stack_overflow
LBB_242_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_242_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_242_3
    b LBB_242_4
LBB_242_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_242_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_242_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_242_5
    b LBB_242_6
LBB_242_4:
    ldr x23, [fp, #-88]
    b LBB_242_2
LBB_242_5:
    movz x0, #203
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_242_1
LBB_242_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_242_9
    b LBB_242_10
LBB_242_7:
    mov x24, x21
    b LBB_242_1
LBB_242_8:
    b LBB_242_7
LBB_242_9:
    movz x20, #42
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_242_1
LBB_242_10:
    movz x0, #98
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_242_1
LBB_242_11:
    b LBB_242_7
LBB_242_12:
    b LBB_242_11
LBB_242_13:
    b LBB_242_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_bind
.p2align 2
_sys_bind:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_243_9999
    bl ___vir_stack_overflow
LBB_243_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_243_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_243_3
    b LBB_243_4
LBB_243_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_243_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_243_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_243_5
    b LBB_243_6
LBB_243_4:
    ldr x23, [fp, #-88]
    b LBB_243_2
LBB_243_5:
    movz x0, #200
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_243_1
LBB_243_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_243_9
    b LBB_243_10
LBB_243_7:
    mov x24, x21
    b LBB_243_1
LBB_243_8:
    b LBB_243_7
LBB_243_9:
    movz x20, #49
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_243_1
LBB_243_10:
    movz x0, #104
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_243_1
LBB_243_11:
    b LBB_243_7
LBB_243_12:
    b LBB_243_11
LBB_243_13:
    b LBB_243_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_listen
.p2align 2
_sys_listen:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_244_9999
    bl ___vir_stack_overflow
LBB_244_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_244_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_244_3
    b LBB_244_4
LBB_244_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_244_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_244_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_244_5
    b LBB_244_6
LBB_244_4:
    mov x24, x25
    b LBB_244_2
LBB_244_5:
    movz x0, #201
    mov x1, x22
    mov x2, x21
    mov x24, x0
    mov x20, x24
    b LBB_244_1
LBB_244_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_244_9
    b LBB_244_10
LBB_244_7:
    mov x20, x24
    b LBB_244_1
LBB_244_8:
    b LBB_244_7
LBB_244_9:
    movz x23, #50
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_244_1
LBB_244_10:
    movz x0, #106
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_244_1
LBB_244_11:
    b LBB_244_7
LBB_244_12:
    b LBB_244_11
LBB_244_13:
    b LBB_244_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_accept
.p2align 2
_sys_accept:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_245_9999
    bl ___vir_stack_overflow
LBB_245_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_245_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_245_3
    b LBB_245_4
LBB_245_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_245_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_245_3:
    movz x10, #2
    cmp x22, x10
    cset x21, eq
    movz x10, #4
    cmp x22, x10
    cset x20, eq
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_245_5
    b LBB_245_6
LBB_245_4:
    ldr x23, [fp, #-88]
    b LBB_245_2
LBB_245_5:
    movz x0, #202
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_245_1
LBB_245_6:
    movz x10, #3
    cmp x22, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_245_9
    b LBB_245_10
LBB_245_7:
    mov x24, x21
    b LBB_245_1
LBB_245_8:
    b LBB_245_7
LBB_245_9:
    movz x20, #43
    mov x0, x20
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_245_1
LBB_245_10:
    movz x0, #30
    movk x0, #512, lsl #16
    mov x1, x27
    mov x2, x26
    mov x3, x25
    mov x20, x0
    mov x24, x20
    b LBB_245_1
LBB_245_11:
    b LBB_245_7
LBB_245_12:
    b LBB_245_11
LBB_245_13:
    b LBB_245_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_sendto
.p2align 2
_sys_sendto:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_246_9999
    bl ___vir_stack_overflow
LBB_246_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_246_0:
    str x0, [fp, #-104]
    mov x27, x1
    mov x26, x2
    mov x25, x3
    mov x24, x4
    mov x23, x5
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x21, x0
    str x19, [fp, #-112]
    ldr x9, [fp, #-112]
    cmp x9, #0
    b.eq LBB_246_3
    b LBB_246_4
LBB_246_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_246_2:
    ldr x19, [fp, #-96]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_246_3:
    movz x10, #2
    cmp x21, x10
    cset x9, eq
    str x9, [fp, #-88]
    movz x10, #4
    cmp x21, x10
    cset x20, eq
    ldr x9, [fp, #-88]
    orr x20, x9, x20
    cmp x20, #0
    b.ne LBB_246_5
    b LBB_246_6
LBB_246_4:
    ldr x9, [fp, #-112]
    str x9, [fp, #-96]
    b LBB_246_2
LBB_246_5:
    movz x20, #206
    mov x0, x20
    ldr x1, [fp, #-104]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    mov x20, x0
    mov x22, x20
    b LBB_246_1
LBB_246_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_246_9
    b LBB_246_10
LBB_246_7:
    mov x22, x21
    b LBB_246_1
LBB_246_8:
    b LBB_246_7
LBB_246_9:
    movz x20, #44
    mov x0, x20
    ldr x1, [fp, #-104]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    mov x20, x0
    mov x22, x20
    b LBB_246_1
LBB_246_10:
    movz x0, #133
    movk x0, #512, lsl #16
    ldr x1, [fp, #-104]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    mov x20, x0
    mov x22, x20
    b LBB_246_1
LBB_246_11:
    b LBB_246_7
LBB_246_12:
    b LBB_246_11
LBB_246_13:
    b LBB_246_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_recvfrom
.p2align 2
_sys_recvfrom:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_247_9999
    bl ___vir_stack_overflow
LBB_247_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_247_0:
    str x0, [fp, #-104]
    mov x27, x1
    mov x26, x2
    mov x25, x3
    mov x24, x4
    mov x23, x5
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x21, x0
    str x19, [fp, #-112]
    ldr x9, [fp, #-112]
    cmp x9, #0
    b.eq LBB_247_3
    b LBB_247_4
LBB_247_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_247_2:
    ldr x19, [fp, #-96]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_247_3:
    movz x10, #2
    cmp x21, x10
    cset x9, eq
    str x9, [fp, #-88]
    movz x10, #4
    cmp x21, x10
    cset x20, eq
    ldr x9, [fp, #-88]
    orr x20, x9, x20
    cmp x20, #0
    b.ne LBB_247_5
    b LBB_247_6
LBB_247_4:
    ldr x9, [fp, #-112]
    str x9, [fp, #-96]
    b LBB_247_2
LBB_247_5:
    movz x20, #207
    mov x0, x20
    ldr x1, [fp, #-104]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    mov x20, x0
    mov x22, x20
    b LBB_247_1
LBB_247_6:
    movz x10, #3
    cmp x21, x10
    cset x20, eq
    cmp x20, #0
    b.ne LBB_247_9
    b LBB_247_10
LBB_247_7:
    mov x22, x21
    b LBB_247_1
LBB_247_8:
    b LBB_247_7
LBB_247_9:
    movz x20, #45
    mov x0, x20
    ldr x1, [fp, #-104]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    mov x20, x0
    mov x22, x20
    b LBB_247_1
LBB_247_10:
    movz x0, #29
    movk x0, #512, lsl #16
    ldr x1, [fp, #-104]
    mov x2, x27
    mov x3, x26
    mov x4, x25
    mov x5, x24
    mov x6, x23
    mov x20, x0
    mov x22, x20
    b LBB_247_1
LBB_247_11:
    b LBB_247_7
LBB_247_12:
    b LBB_247_11
LBB_247_13:
    b LBB_247_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_kqueue
.p2align 2
_sys_kqueue:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_248_9999
    bl ___vir_stack_overflow
LBB_248_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_248_0:
    movz x20, #0
    movz x20, #0
    movz x0, #362
    movk x0, #512, lsl #16
    mov x20, x0
    b LBB_248_1
LBB_248_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_248_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_248_3:
    b LBB_248_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_kevent
.p2align 2
_sys_kevent:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_249_9999
    bl ___vir_stack_overflow
LBB_249_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_249_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    mov x23, x3
    mov x22, x4
    mov x21, x5
    movz x20, #0
    movz x20, #0
    movz x0, #363
    movk x0, #512, lsl #16
    mov x1, x26
    mov x2, x25
    mov x3, x24
    mov x4, x23
    mov x5, x22
    mov x6, x21
    mov x20, x0
    b LBB_249_1
LBB_249_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_249_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_249_3:
    b LBB_249_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_clock_gettime
.p2align 2
_sys_clock_gettime:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_250_9999
    bl ___vir_stack_overflow
LBB_250_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_250_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_250_3
    b LBB_250_4
LBB_250_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_250_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_250_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_250_5
    b LBB_250_6
LBB_250_4:
    mov x24, x25
    b LBB_250_2
LBB_250_5:
    movz x24, #113
    mov x0, x24
    mov x1, x22
    mov x2, x21
    mov x24, x0
    mov x20, x24
    b LBB_250_1
LBB_250_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_250_9
    b LBB_250_10
LBB_250_7:
    mov x20, x24
    b LBB_250_1
LBB_250_8:
    b LBB_250_7
LBB_250_9:
    movz x23, #228
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_250_1
LBB_250_10:
    movz x0, #416
    movk x0, #512, lsl #16
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_250_1
LBB_250_11:
    b LBB_250_7
LBB_250_12:
    b LBB_250_11
LBB_250_13:
    b LBB_250_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _sys_getrusage
.p2align 2
_sys_getrusage:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_251_9999
    bl ___vir_stack_overflow
LBB_251_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_251_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_251_3
    b LBB_251_4
LBB_251_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_251_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_251_3:
    movz x10, #2
    cmp x23, x10
    cset x27, eq
    movz x10, #4
    cmp x23, x10
    cset x26, eq
    orr x26, x27, x26
    cmp x26, #0
    b.ne LBB_251_5
    b LBB_251_6
LBB_251_4:
    mov x24, x25
    b LBB_251_2
LBB_251_5:
    movz x24, #165
    mov x0, x24
    mov x1, x22
    mov x2, x21
    mov x24, x0
    mov x20, x24
    b LBB_251_1
LBB_251_6:
    movz x10, #3
    cmp x23, x10
    cset x23, eq
    cmp x23, #0
    b.ne LBB_251_9
    b LBB_251_10
LBB_251_7:
    mov x20, x24
    b LBB_251_1
LBB_251_8:
    b LBB_251_7
LBB_251_9:
    movz x23, #98
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x23, x0
    mov x20, x23
    b LBB_251_1
LBB_251_10:
    movz x23, #117
    movk x23, #512, lsl #16
    mov x0, x23
    mov x1, x22
    mov x2, x21
    mov x21, x0
    mov x20, x21
    b LBB_251_1
LBB_251_11:
    b LBB_251_7
LBB_251_12:
    b LBB_251_11
LBB_251_13:
    b LBB_251_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _write_stdout
.p2align 2
_write_stdout:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_252_9999
    bl ___vir_stack_overflow
LBB_252_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_252_0:
    mov x23, x0
    mov x21, x1
    movz x22, #0
    movz x20, #0
    movz x19, #0
    movz x0, #1
    mov x1, x23
    mov x2, x21
    bl _sys_write
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_252_3
    b LBB_252_4
LBB_252_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_252_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_252_3:
    b LBB_252_1
LBB_252_4:
    mov x20, x21
    b LBB_252_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _write_stderr
.p2align 2
_write_stderr:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_253_9999
    bl ___vir_stack_overflow
LBB_253_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_253_0:
    mov x23, x0
    mov x21, x1
    movz x22, #0
    movz x20, #0
    movz x19, #0
    movz x0, #2
    mov x1, x23
    mov x2, x21
    bl _sys_write
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_253_3
    b LBB_253_4
LBB_253_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_253_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_253_3:
    b LBB_253_1
LBB_253_4:
    mov x20, x21
    b LBB_253_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _read_file_raw
.p2align 2
_read_file_raw:
    ldr x9, [x28, #32760]
    add x9, x9, #256
    cmp sp, x9
    b.hi LBB_254_9999
    bl ___vir_stack_overflow
LBB_254_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #176
LBB_254_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    mov x0, x21
    movz x1, #0
    mov x2, x20
    bl _sys_open
    mov x24, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_254_3
    b LBB_254_4
LBB_254_1:
    movz x19, #0
    ldr x0, [fp, #-152]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_254_2:
    mov x19, x25
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_254_3:
    movz x21, #0
    cmp x24, x21
    cset x21, lt
    cmp x21, #0
    b.ne LBB_254_5
    b LBB_254_6
LBB_254_4:
    mov x25, x20
    ldr x9, [fp, #-144]
    str x9, [fp, #-120]
    ldr x9, [fp, #-88]
    str x9, [fp, #-96]
    b LBB_254_2
LBB_254_5:
    movz x20, #0
    str x20, [fp, #-152]
    ldr x9, [fp, #-144]
    str x9, [fp, #-168]
    ldr x9, [fp, #-88]
    str x9, [fp, #-160]
    b LBB_254_1
LBB_254_6:
    movz x21, #0
    movz x20, #2
    movz x19, #0
    mov x0, x24
    mov x1, x21
    mov x2, x20
    bl _sys_lseek
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_254_8
    b LBB_254_9
LBB_254_7:
    b LBB_254_6
LBB_254_8:
    movz x22, #0
    movz x21, #0
    movz x19, #0
    mov x0, x24
    mov x1, x22
    mov x2, x21
    bl _sys_lseek
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_254_10
    b LBB_254_11
LBB_254_9:
    mov x25, x20
    ldr x9, [fp, #-144]
    str x9, [fp, #-120]
    ldr x9, [fp, #-88]
    str x9, [fp, #-96]
    b LBB_254_2
LBB_254_10:
    movz x19, #0
    bl _sys_platform
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_254_12
    b LBB_254_13
LBB_254_11:
    mov x25, x21
    ldr x9, [fp, #-144]
    str x9, [fp, #-120]
    ldr x9, [fp, #-88]
    str x9, [fp, #-96]
    b LBB_254_2
LBB_254_12:
    movz x21, #4096
    mov x27, x21
    movz x10, #2
    cmp x22, x10
    cset x26, eq
    movz x10, #3
    cmp x22, x10
    cset x21, eq
    orr x21, x26, x21
    movz x10, #4
    cmp x22, x10
    cset x22, eq
    orr x21, x21, x22
    cmp x21, #0
    b.ne LBB_254_14
    mov x22, x27
    b LBB_254_15
LBB_254_13:
    mov x25, x20
    ldr x9, [fp, #-144]
    str x9, [fp, #-120]
    ldr x9, [fp, #-88]
    str x9, [fp, #-96]
    b LBB_254_2
LBB_254_14:
    movz x20, #32
    mov x22, x20
    b LBB_254_15
LBB_254_15:
    movz x9, #0
    str x9, [fp, #-128]
    movz x20, #1
    add x21, x23, x20
    movz x9, #1
    movz x10, #2
    orr x9, x9, x10
    str x9, [fp, #-112]
    movz x9, #2
    orr x27, x9, x22
    movz x26, #65535
    movk x26, #65535, lsl #16
    movk x26, #65535, lsl #32
    movk x26, #65535, lsl #48
    movz x20, #0
    movz x19, #0
    ldr x0, [fp, #-128]
    mov x1, x21
    ldr x2, [fp, #-112]
    mov x3, x27
    mov x4, x26
    mov x5, x20
    bl _sys_mmap
    mov x21, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_254_16
    b LBB_254_17
LBB_254_16:
    movz x20, #0
    cmp x21, x20
    cset x20, lt
    cmp x20, #0
    b.ne LBB_254_18
    b LBB_254_19
LBB_254_17:
    mov x25, x26
    str x22, [fp, #-120]
    ldr x9, [fp, #-88]
    str x9, [fp, #-96]
    b LBB_254_2
LBB_254_18:
    movz x19, #0
    mov x0, x24
    bl _sys_close
    mov x20, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_254_20
    b LBB_254_21
LBB_254_19:
    movz x20, #0
    b LBB_254_23
LBB_254_20:
    movz x27, #0
    str x27, [fp, #-152]
    str x22, [fp, #-168]
    ldr x9, [fp, #-88]
    str x9, [fp, #-160]
    b LBB_254_1
LBB_254_21:
    mov x25, x26
    str x22, [fp, #-120]
    ldr x9, [fp, #-88]
    str x9, [fp, #-96]
    b LBB_254_2
LBB_254_22:
    b LBB_254_19
LBB_254_23:
    cmp x20, x23
    cset x26, lt
    cmp x26, #0
    b.eq LBB_254_25
    b LBB_254_24
LBB_254_24:
    add x27, x21, x20
    sub x26, x23, x20
    movz x19, #0
    mov x0, x24
    mov x1, x27
    mov x2, x26
    bl _sys_read
    mov x27, x0
    str x19, [fp, #-104]
    ldr x9, [fp, #-104]
    cmp x9, #0
    b.eq LBB_254_26
    b LBB_254_27
LBB_254_25:
    movz x26, #0
    mov x0, x21
    mov x1, x23
    mov x2, x26
    movz x19, #0
    mov x0, x24
    bl _sys_close
    mov x26, x0
    str x19, [fp, #-136]
    ldr x9, [fp, #-136]
    cmp x9, #0
    b.eq LBB_254_30
    b LBB_254_31
LBB_254_26:
    movz x26, #0
    cmp x27, x26
    cset x26, le
    cmp x26, #0
    b.ne LBB_254_28
    b LBB_254_29
LBB_254_27:
    ldr x25, [fp, #-104]
    str x22, [fp, #-120]
    str x20, [fp, #-96]
    b LBB_254_2
LBB_254_28:
    b LBB_254_25
LBB_254_29:
    add x26, x20, x27
    mov x20, x26
    b LBB_254_23
LBB_254_30:
    str x21, [fp, #-152]
    str x22, [fp, #-168]
    str x20, [fp, #-160]
    b LBB_254_1
LBB_254_31:
    ldr x25, [fp, #-136]
    str x22, [fp, #-120]
    str x20, [fp, #-96]
    b LBB_254_2
LBB_254_32:
    str x20, [fp, #-152]
    ldr x9, [fp, #-144]
    str x9, [fp, #-168]
    ldr x9, [fp, #-88]
    str x9, [fp, #-160]
    b LBB_254_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _write_file_raw
.p2align 2
_write_file_raw:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_255_9999
    bl ___vir_stack_overflow
LBB_255_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_255_0:
    mov x21, x0
    mov x27, x1
    mov x26, x2
    mov x20, x3
    movz x22, #0
    movz x22, #0
    movz x9, #1
    movz x10, #8
    orr x22, x9, x10
    movz x10, #16
    orr x22, x22, x10
    movz x19, #0
    mov x0, x21
    mov x1, x22
    mov x2, x20
    bl _sys_open
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_255_3
    b LBB_255_4
LBB_255_1:
    movz x19, #0
    mov x0, x25
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_255_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_255_3:
    movz x21, #0
    cmp x23, x21
    cset x21, lt
    cmp x21, #0
    b.ne LBB_255_5
    b LBB_255_6
LBB_255_4:
    mov x24, x20
    ldr x9, [fp, #-120]
    str x9, [fp, #-104]
    b LBB_255_2
LBB_255_5:
    movz x20, #65535
    movk x20, #65535, lsl #16
    movk x20, #65535, lsl #32
    movk x20, #65535, lsl #48
    mov x25, x20
    ldr x9, [fp, #-120]
    str x9, [fp, #-112]
    b LBB_255_1
LBB_255_6:
    movz x22, #0
    b LBB_255_8
LBB_255_7:
    b LBB_255_6
LBB_255_8:
    cmp x22, x26
    cset x20, lt
    cmp x20, #0
    b.eq LBB_255_10
    b LBB_255_9
LBB_255_9:
    add x21, x27, x22
    sub x20, x26, x22
    movz x19, #0
    mov x0, x23
    mov x1, x21
    mov x2, x20
    bl _sys_write
    mov x21, x0
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_255_11
    b LBB_255_12
LBB_255_10:
    movz x19, #0
    mov x0, x23
    bl _sys_close
    mov x20, x0
    str x19, [fp, #-96]
    ldr x9, [fp, #-96]
    cmp x9, #0
    b.eq LBB_255_15
    b LBB_255_16
LBB_255_11:
    movz x20, #0
    cmp x21, x20
    cset x20, le
    cmp x20, #0
    b.ne LBB_255_13
    b LBB_255_14
LBB_255_12:
    ldr x24, [fp, #-88]
    str x22, [fp, #-104]
    b LBB_255_2
LBB_255_13:
    b LBB_255_10
LBB_255_14:
    add x20, x22, x21
    mov x22, x20
    b LBB_255_8
LBB_255_15:
    movz x20, #0
    mov x25, x20
    str x22, [fp, #-112]
    b LBB_255_1
LBB_255_16:
    ldr x24, [fp, #-96]
    str x22, [fp, #-104]
    b LBB_255_2
LBB_255_17:
    mov x25, x20
    ldr x9, [fp, #-120]
    str x9, [fp, #-112]
    b LBB_255_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _vm_alloc
.p2align 2
_vm_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_299_9999
    bl ___vir_stack_overflow
LBB_299_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_299_0:
    str x0, [fp, #-96]
    str x1, [fp, #-88]
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x27, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_299_3
    b LBB_299_4
LBB_299_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_299_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_299_3:
    movz x26, #4096
    movz x10, #2
    cmp x27, x10
    cset x25, eq
    movz x10, #3
    cmp x27, x10
    cset x20, eq
    orr x20, x25, x20
    movz x10, #4
    cmp x27, x10
    cset x25, eq
    orr x20, x20, x25
    cmp x20, #0
    b.ne LBB_299_5
    mov x20, x26
    b LBB_299_6
LBB_299_4:
    mov x21, x23
    mov x27, x24
    b LBB_299_2
LBB_299_5:
    movz x23, #32
    mov x20, x23
    b LBB_299_6
LBB_299_6:
    movz x26, #0
    movz x23, #2
    orr x25, x23, x20
    movz x24, #65535
    movk x24, #65535, lsl #16
    movk x24, #65535, lsl #32
    movk x24, #65535, lsl #48
    movz x23, #0
    movz x19, #0
    mov x0, x26
    ldr x1, [fp, #-96]
    ldr x2, [fp, #-88]
    mov x3, x25
    mov x4, x24
    mov x5, x23
    bl _sys_mmap
    mov x24, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_299_7
    b LBB_299_8
LBB_299_7:
    mov x22, x24
    b LBB_299_1
LBB_299_8:
    mov x21, x23
    mov x27, x20
    b LBB_299_2
LBB_299_9:
    b LBB_299_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _vm_free
.p2align 2
_vm_free:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_300_9999
    bl ___vir_stack_overflow
LBB_300_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_300_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    mov x0, x22
    mov x1, x21
    bl _sys_munmap
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_300_3
    b LBB_300_4
LBB_300_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_300_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_300_3:
    mov x21, x23
    b LBB_300_1
LBB_300_4:
    mov x20, x22
    b LBB_300_2
LBB_300_5:
    b LBB_300_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _rt_page_size
.p2align 2
_rt_page_size:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_301_9999
    bl ___vir_stack_overflow
LBB_301_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_301_0:
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _sys_platform
    mov x23, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_301_3
    b LBB_301_4
LBB_301_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_301_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_301_3:
    movz x10, #3
    cmp x23, x10
    cset x22, eq
    cmp x22, #0
    b.ne LBB_301_5
    b LBB_301_6
LBB_301_4:
    mov x21, x24
    b LBB_301_2
LBB_301_5:
    movz x21, #4096
    mov x20, x21
    b LBB_301_1
LBB_301_6:
    movz x10, #2
    cmp x23, x10
    cset x22, eq
    movz x10, #4
    cmp x23, x10
    cset x21, eq
    orr x21, x22, x21
    cmp x21, #0
    b.ne LBB_301_9
    b LBB_301_10
LBB_301_7:
    mov x20, x22
    b LBB_301_1
LBB_301_8:
    b LBB_301_7
LBB_301_9:
    movz x21, #0
    movk x21, #1, lsl #16
    mov x20, x21
    b LBB_301_1
LBB_301_10:
    movz x21, #16384
    mov x20, x21
    b LBB_301_1
LBB_301_11:
    b LBB_301_7
LBB_301_12:
    b LBB_301_11
LBB_301_13:
    b LBB_301_11
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _page_alloc
.p2align 2
_page_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_302_9999
    bl ___vir_stack_overflow
LBB_302_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_302_0:
    mov x24, x0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    bl _rt_page_size
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_302_3
    b LBB_302_4
LBB_302_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_302_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_302_3:
    add x25, x24, x23
    movz x24, #1
    sub x24, x25, x24
    sdiv x24, x24, x23
    mul x24, x24, x23
    movz x9, #1
    movz x10, #2
    orr x23, x9, x10
    movz x19, #0
    mov x0, x24
    mov x1, x23
    bl _vm_alloc
    mov x23, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_302_5
    b LBB_302_6
LBB_302_4:
    mov x21, x22
    b LBB_302_2
LBB_302_5:
    movz x22, #0
    cmp x23, x22
    cset x22, lt
    cmp x22, #0
    b.ne LBB_302_7
    b LBB_302_8
LBB_302_6:
    mov x21, x24
    b LBB_302_2
LBB_302_7:
    movz x21, #0
    mov x20, x21
    b LBB_302_1
LBB_302_8:
    mov x20, x23
    b LBB_302_1
LBB_302_9:
    b LBB_302_8
LBB_302_10:
    mov x20, x21
    b LBB_302_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _page_free
.p2align 2
_page_free:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_303_9999
    bl ___vir_stack_overflow
LBB_303_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_303_0:
    mov x23, x0
    mov x25, x1
    movz x22, #0
    movz x20, #0
    movz x19, #0
    bl _rt_page_size
    mov x24, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_303_3
    b LBB_303_4
LBB_303_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_303_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_303_3:
    add x26, x25, x24
    movz x25, #1
    sub x25, x26, x25
    sdiv x25, x25, x24
    mul x24, x25, x24
    movz x19, #0
    mov x0, x23
    mov x1, x24
    bl _vm_free
    mov x23, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_303_5
    b LBB_303_6
LBB_303_4:
    mov x20, x21
    b LBB_303_2
LBB_303_5:
    b LBB_303_1
LBB_303_6:
    mov x20, x23
    b LBB_303_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _arena_new
.p2align 2
_arena_new:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_305_9999
    bl ___vir_stack_overflow
LBB_305_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_305_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    movz x10, #0
    movk x10, #16, lsl #16
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_305_3
    b LBB_305_4
LBB_305_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_305_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_305_3:
    movz x22, #0
    movk x22, #16, lsl #16
    b LBB_305_4
LBB_305_4:
    movz x19, #0
    mov x0, x22
    bl _page_alloc
    mov x20, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_305_5
    b LBB_305_6
LBB_305_5:
    movz x24, #0
    cmp x20, x24
    cset x24, eq
    cmp x24, #0
    b.ne LBB_305_7
    b LBB_305_8
LBB_305_6:
    mov x23, x25
    b LBB_305_2
LBB_305_7:
    movz x0, #24
    bl _rt_alloc
    mov x24, x0
    movz x23, #0
    mov x0, x24
    movz x1, #0
    mov x2, x23
    movz x23, #0
    mov x0, x24
    movz x1, #8
    mov x2, x23
    movz x23, #0
    mov x0, x24
    movz x1, #16
    mov x2, x23
    mov x21, x24
    b LBB_305_1
LBB_305_8:
    movz x0, #24
    bl _rt_alloc
    mov x24, x0
    mov x0, x24
    movz x1, #0
    mov x2, x20
    mov x0, x24
    movz x1, #8
    mov x2, x22
    movz x23, #0
    mov x0, x24
    movz x1, #16
    mov x2, x23
    mov x21, x24
    b LBB_305_1
LBB_305_9:
    b LBB_305_8
LBB_305_10:
    mov x21, x20
    b LBB_305_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _arena_alloc
.p2align 2
_arena_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_306_9999
    bl ___vir_stack_overflow
LBB_306_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_306_0:
    mov x22, x0
    mov x23, x1
    movz x20, #0
    movz x20, #0
    movz x20, #0
    cmp x23, x20
    cset x24, le
    add x20, x22, #16
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, lt
    orr x21, x24, x20
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x23, x10
    cset x20, gt
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_306_3
    b LBB_306_4
LBB_306_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_306_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_306_3:
    movz x20, #0
    mov x21, x20
    b LBB_306_1
LBB_306_4:
    add x24, x23, #16
    movz x20, #1
    sub x24, x24, x20
    movz x20, #1
    movz x9, #16
    sub x20, x9, x20
    mov x0, x20
    mov x20, x0
    and x20, x24, x20
    cmp x20, x23
    cset x24, lt
    add x25, x22, #16
    ldr x26, [x25]
    movz x25, #65535
    movk x25, #65535, lsl #16
    movk x25, #65535, lsl #32
    movk x25, #32767, lsl #48
    sub x25, x25, x20
    cmp x26, x25
    cset x25, gt
    orr x24, x24, x25
    add x25, x22, #16
    ldr x25, [x25]
    add x26, x25, x20
    add x25, x22, #8
    ldr x25, [x25]
    cmp x26, x25
    cset x25, gt
    orr x24, x24, x25
    cmp x24, #0
    b.ne LBB_306_6
    b LBB_306_7
LBB_306_5:
    b LBB_306_4
LBB_306_6:
    movz x23, #0
    mov x21, x23
    b LBB_306_1
LBB_306_7:
    add x23, x22, #0
    ldr x24, [x23]
    add x23, x22, #16
    ldr x23, [x23]
    add x25, x24, x23
    add x23, x22, #16
    ldr x23, [x23]
    add x24, x23, x20
    add x23, x22, #16
    str x24, [x23]
    mov x21, x25
    b LBB_306_1
LBB_306_8:
    b LBB_306_7
LBB_306_9:
    mov x21, x20
    b LBB_306_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _arena_reset
.p2align 2
_arena_reset:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_307_9999
    bl ___vir_stack_overflow
LBB_307_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_307_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    movz x21, #0
    add x20, x22, #16
    str x21, [x20]
    mov x20, x22
    b LBB_307_1
LBB_307_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_307_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_307_3:
    b LBB_307_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _arena_destroy
.p2align 2
_arena_destroy:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_308_9999
    bl ___vir_stack_overflow
LBB_308_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_308_0:
    mov x22, x0
    movz x21, #0
    movz x20, #0
    add x20, x22, #0
    ldr x23, [x20]
    movz x20, #0
    cmp x23, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_308_3
    b LBB_308_4
LBB_308_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_308_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_308_3:
    add x23, x22, #0
    ldr x23, [x23]
    add x22, x22, #8
    ldr x22, [x22]
    movz x19, #0
    mov x0, x23
    mov x1, x22
    bl _page_free
    mov x22, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_308_5
    b LBB_308_6
LBB_308_4:
    b LBB_308_1
LBB_308_5:
    b LBB_308_4
LBB_308_6:
    mov x20, x22
    b LBB_308_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _heap_is_thread_safe
.p2align 2
_heap_is_thread_safe:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_316_9999
    bl ___vir_stack_overflow
LBB_316_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_316_0:
    movz x20, #0
    movz x20, #0
    movz x20, #0
    b LBB_316_1
LBB_316_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_316_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_316_3:
    b LBB_316_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _heap_get_inspect_count
.p2align 2
_heap_get_inspect_count:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_317_9999
    bl ___vir_stack_overflow
LBB_317_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_317_0:
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    ldr x20, [x9]
    b LBB_317_1
LBB_317_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_317_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_317_3:
    b LBB_317_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _heap_reset_inspect_count
.p2align 2
_heap_reset_inspect_count:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_318_9999
    bl ___vir_stack_overflow
LBB_318_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_318_0:
    movz x21, #0
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    str x20, [x9]
    b LBB_318_1
LBB_318_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_318_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _get_fl_bitmap
.p2align 2
_get_fl_bitmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_319_9999
    bl ___vir_stack_overflow
LBB_319_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_319_0:
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    mov x0, x21
    mov x1, x20
    mov x20, x0
    b LBB_319_1
LBB_319_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_319_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_319_3:
    b LBB_319_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _set_fl_bitmap
.p2align 2
_set_fl_bitmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_320_9999
    bl ___vir_stack_overflow
LBB_320_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_320_0:
    mov x23, x0
    movz x22, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    mov x0, x21
    mov x1, x20
    mov x2, x23
    b LBB_320_1
LBB_320_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_320_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _get_sl_bitmap
.p2align 2
_get_sl_bitmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_321_9999
    bl ___vir_stack_overflow
LBB_321_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_321_0:
    mov x23, x0
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x21, #8
    movz x20, #8
    mul x20, x23, x20
    add x20, x21, x20
    mov x0, x22
    mov x1, x20
    mov x20, x0
    b LBB_321_1
LBB_321_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_321_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_321_3:
    b LBB_321_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _set_sl_bitmap
.p2align 2
_set_sl_bitmap:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_322_9999
    bl ___vir_stack_overflow
LBB_322_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_322_0:
    mov x25, x0
    mov x24, x1
    movz x23, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x21, #8
    movz x20, #8
    mul x20, x25, x20
    add x20, x21, x20
    mov x0, x22
    mov x1, x20
    mov x2, x24
    b LBB_322_1
LBB_322_1:
    movz x19, #0
    mov x0, x23
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_322_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _get_bin_head
.p2align 2
_get_bin_head:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_323_9999
    bl ___vir_stack_overflow
LBB_323_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_323_0:
    mov x23, x0
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x21, #256
    movz x20, #8
    mul x20, x23, x20
    add x20, x21, x20
    mov x0, x22
    mov x1, x20
    mov x20, x0
    b LBB_323_1
LBB_323_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_323_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_323_3:
    b LBB_323_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _set_bin_head
.p2align 2
_set_bin_head:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_324_9999
    bl ___vir_stack_overflow
LBB_324_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_324_0:
    mov x25, x0
    mov x24, x1
    movz x23, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x21, #256
    movz x20, #8
    mul x20, x25, x20
    add x20, x21, x20
    mov x0, x22
    mov x1, x20
    mov x2, x24
    b LBB_324_1
LBB_324_1:
    movz x19, #0
    mov x0, x23
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_324_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_seg_count
.p2align 2
_tlsf_seg_count:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_325_9999
    bl ___vir_stack_overflow
LBB_325_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_325_0:
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_325_3
    b LBB_325_4
LBB_325_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_325_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_325_3:
    movz x20, #0
    mov x22, x20
    b LBB_325_1
LBB_325_4:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #3840
    mov x0, x21
    mov x1, x20
    mov x20, x0
    mov x22, x20
    b LBB_325_1
LBB_325_5:
    b LBB_325_4
LBB_325_6:
    mov x22, x20
    b LBB_325_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_seg_add
.p2align 2
_tlsf_seg_add:
    ldr x9, [x28, #32760]
    add x9, x9, #288
    cmp sp, x9
    b.hi LBB_326_9999
    bl ___vir_stack_overflow
LBB_326_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #208
LBB_326_0:
    str x0, [fp, #-184]
    str x1, [fp, #-200]
    movz x9, #0
    str x9, [fp, #-192]
    movz x23, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x24, [x9]
    movz x23, #0
    cmp x24, x23
    cset x23, eq
    cmp x23, #0
    b.ne LBB_326_3
    b LBB_326_4
LBB_326_1:
    movz x19, #0
    ldr x0, [fp, #-152]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_326_2:
    mov x19, x27
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_326_3:
    movz x23, #0
    str x23, [fp, #-152]
    str x22, [fp, #-176]
    str x21, [fp, #-168]
    str x20, [fp, #-160]
    b LBB_326_1
LBB_326_4:
    movz x19, #0
    bl _tlsf_seg_count
    mov x26, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_326_6
    b LBB_326_7
LBB_326_5:
    b LBB_326_4
LBB_326_6:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #32
    ldr x23, [x9]
    cmp x26, x23
    cset x23, eq
    cmp x23, #0
    b.ne LBB_326_8
    str x22, [fp, #-144]
    str x20, [fp, #-136]
    b LBB_326_9
LBB_326_7:
    mov x27, x21
    str x22, [fp, #-128]
    str x20, [fp, #-120]
    b LBB_326_2
LBB_326_8:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #32
    ldr x22, [x9]
    movz x21, #2
    mul x25, x22, x21
    movz x21, #2048
    cmp x25, x21
    cset x21, lt
    cmp x21, #0
    b.ne LBB_326_10
    b LBB_326_11
LBB_326_9:
    mov x24, x26
    b LBB_326_25
LBB_326_10:
    movz x21, #2048
    mov x25, x21
    b LBB_326_11
LBB_326_11:
    movz x21, #16
    mul x21, x25, x21
    movz x19, #0
    mov x0, x21
    bl _page_alloc
    mov x23, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_326_12
    b LBB_326_13
LBB_326_12:
    movz x22, #0
    cmp x23, x22
    cset x22, eq
    cmp x22, #0
    b.ne LBB_326_14
    b LBB_326_15
LBB_326_13:
    mov x27, x21
    str x25, [fp, #-128]
    str x20, [fp, #-120]
    b LBB_326_2
LBB_326_14:
    movz x21, #137
    movz x19, #0
    mov x0, x21
    bl _sys_exit
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_326_16
    b LBB_326_17
LBB_326_15:
    movz x22, #0
    b LBB_326_18
LBB_326_16:
    b LBB_326_15
LBB_326_17:
    mov x27, x21
    str x25, [fp, #-128]
    str x20, [fp, #-120]
    b LBB_326_2
LBB_326_18:
    cmp x22, x26
    cset x20, lt
    cmp x20, #0
    b.eq LBB_326_20
    b LBB_326_19
LBB_326_19:
    movz x20, #16
    mul x9, x22, x20
    str x9, [fp, #-104]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x20, [x9]
    movz x21, #16
    mul x21, x22, x21
    mov x0, x20
    mov x1, x21
    mov x20, x0
    mov x0, x23
    ldr x1, [fp, #-104]
    mov x2, x20
    movz x20, #16
    mul x21, x22, x20
    movz x20, #8
    add x21, x21, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x10, [x9]
    str x10, [fp, #-112]
    movz x20, #16
    mul x20, x22, x20
    movz x9, #8
    str x9, [fp, #-96]
    ldr x10, [fp, #-96]
    add x20, x20, x10
    ldr x0, [fp, #-112]
    mov x1, x20
    mov x20, x0
    mov x0, x23
    mov x1, x21
    mov x2, x20
    movz x20, #1
    add x20, x22, x20
    mov x22, x20
    b LBB_326_18
LBB_326_20:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_326_21
    b LBB_326_22
LBB_326_21:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x10, [x9]
    str x10, [fp, #-88]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #32
    ldr x21, [x9]
    movz x20, #16
    mul x20, x21, x20
    movz x19, #0
    ldr x0, [fp, #-88]
    mov x1, x20
    bl _page_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_326_23
    b LBB_326_24
LBB_326_22:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    str x23, [x9]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #32
    str x25, [x9]
    str x25, [fp, #-144]
    str x22, [fp, #-136]
    b LBB_326_9
LBB_326_23:
    b LBB_326_22
LBB_326_24:
    mov x27, x20
    str x25, [fp, #-128]
    str x22, [fp, #-120]
    b LBB_326_2
LBB_326_25:
    movz x20, #0
    cmp x24, x20
    cset x20, gt
    cmp x20, #0
    b.eq LBB_326_27
    b LBB_326_26
LBB_326_26:
    movz x20, #1
    sub x20, x24, x20
    movz x21, #16
    mul x23, x20, x21
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x20, [x9]
    mov x0, x20
    mov x1, x23
    mov x20, x0
    ldr x10, [fp, #-184]
    cmp x20, x10
    cset x20, le
    cmp x20, #0
    b.ne LBB_326_28
    b LBB_326_29
LBB_326_27:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x20, [x9]
    movz x21, #16
    mul x21, x24, x21
    mov x0, x20
    mov x1, x21
    ldr x2, [fp, #-184]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x22, [x9]
    movz x20, #16
    mul x21, x24, x20
    movz x20, #8
    add x20, x21, x20
    mov x0, x22
    mov x1, x20
    ldr x2, [fp, #-200]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #3840
    movz x22, #1
    add x22, x26, x22
    mov x0, x21
    mov x1, x20
    mov x2, x22
    ldr x9, [fp, #-192]
    str x9, [fp, #-152]
    ldr x9, [fp, #-144]
    str x9, [fp, #-176]
    str x24, [fp, #-168]
    ldr x9, [fp, #-136]
    str x9, [fp, #-160]
    b LBB_326_1
LBB_326_28:
    b LBB_326_27
LBB_326_29:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x22, [x9]
    movz x20, #16
    mul x21, x24, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x20, [x9]
    mov x0, x20
    mov x1, x23
    mov x20, x0
    mov x0, x22
    mov x1, x21
    mov x2, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x25, [x9]
    movz x20, #16
    mul x20, x24, x20
    movz x21, #8
    add x20, x20, x21
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x22, [x9]
    movz x21, #8
    add x21, x23, x21
    mov x0, x22
    mov x1, x21
    mov x21, x0
    mov x0, x25
    mov x1, x20
    mov x2, x21
    movz x20, #1
    sub x20, x24, x20
    mov x24, x20
    b LBB_326_25
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_seg_find
.p2align 2
_tlsf_seg_find:
    ldr x9, [x28, #32760]
    add x9, x9, #272
    cmp sp, x9
    b.hi LBB_327_9999
    bl ___vir_stack_overflow
LBB_327_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #192
LBB_327_0:
    mov x27, x0
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_327_3
    b LBB_327_4
LBB_327_1:
    movz x19, #0
    ldr x0, [fp, #-128]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_327_2:
    mov x19, x26
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_327_3:
    movz x21, #0
    movz x20, #1
    sub x20, x21, x20
    str x20, [fp, #-128]
    ldr x9, [fp, #-176]
    str x9, [fp, #-160]
    ldr x9, [fp, #-168]
    str x9, [fp, #-152]
    b LBB_327_1
LBB_327_4:
    movz x21, #0
    movz x19, #0
    bl _tlsf_seg_count
    mov x25, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_327_6
    b LBB_327_7
LBB_327_5:
    b LBB_327_4
LBB_327_6:
    mov x24, x21
    b LBB_327_8
LBB_327_7:
    mov x26, x20
    str x21, [fp, #-144]
    ldr x9, [fp, #-168]
    str x9, [fp, #-136]
    b LBB_327_2
LBB_327_8:
    cmp x24, x25
    cset x20, lt
    cmp x20, #0
    b.eq LBB_327_10
    b LBB_327_9
LBB_327_9:
    sub x21, x25, x24
    movz x20, #2
    sdiv x20, x21, x20
    add x22, x24, x20
    movz x19, #0
    mov x0, x22
    bl _tlsf_seg_base
    str x0, [fp, #-120]
    mov x20, x19
    cmp x20, #0
    b.eq LBB_327_11
    b LBB_327_12
LBB_327_10:
    movz x21, #1
    sub x23, x24, x21
    movz x21, #0
    cmp x23, x21
    cset x21, ge
    cmp x21, #0
    b.ne LBB_327_16
    b LBB_327_17
LBB_327_11:
    ldr x21, [fp, #-120]
    cmp x27, x21
    cset x21, lt
    cmp x21, #0
    b.ne LBB_327_13
    b LBB_327_14
LBB_327_12:
    mov x26, x20
    str x24, [fp, #-144]
    str x25, [fp, #-136]
    b LBB_327_2
LBB_327_13:
    mov x21, x22
    mov x20, x24
    b LBB_327_15
LBB_327_14:
    movz x9, #1
    str x9, [fp, #-104]
    ldr x10, [fp, #-104]
    add x22, x22, x10
    mov x20, x22
    mov x21, x25
    b LBB_327_15
LBB_327_15:
    mov x24, x20
    mov x25, x21
    b LBB_327_8
LBB_327_16:
    movz x19, #0
    mov x0, x23
    bl _tlsf_seg_base
    str x0, [fp, #-96]
    mov x22, x19
    cmp x22, #0
    b.eq LBB_327_18
    b LBB_327_19
LBB_327_17:
    movz x21, #0
    movz x20, #1
    sub x20, x21, x20
    str x20, [fp, #-128]
    str x24, [fp, #-160]
    str x25, [fp, #-152]
    b LBB_327_1
LBB_327_18:
    ldr x21, [fp, #-96]
    movz x19, #0
    mov x0, x23
    bl _tlsf_seg_size
    str x0, [fp, #-88]
    mov x20, x19
    cmp x20, #0
    b.eq LBB_327_20
    b LBB_327_21
LBB_327_19:
    mov x26, x22
    str x24, [fp, #-144]
    str x25, [fp, #-136]
    b LBB_327_2
LBB_327_20:
    ldr x9, [fp, #-88]
    str x9, [fp, #-112]
    cmp x27, x21
    cset x22, ge
    add x27, x27, #32
    ldr x10, [fp, #-112]
    add x21, x21, x10
    cmp x27, x21
    cset x21, le
    and x21, x22, x21
    cmp x21, #0
    b.ne LBB_327_22
    b LBB_327_23
LBB_327_21:
    mov x26, x20
    str x24, [fp, #-144]
    str x25, [fp, #-136]
    b LBB_327_2
LBB_327_22:
    str x23, [fp, #-128]
    str x24, [fp, #-160]
    str x25, [fp, #-152]
    b LBB_327_1
LBB_327_23:
    b LBB_327_17
LBB_327_24:
    b LBB_327_23
LBB_327_25:
    str x20, [fp, #-128]
    ldr x9, [fp, #-176]
    str x9, [fp, #-160]
    ldr x9, [fp, #-168]
    str x9, [fp, #-152]
    b LBB_327_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_seg_base
.p2align 2
_tlsf_seg_base:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_328_9999
    bl ___vir_stack_overflow
LBB_328_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_328_0:
    mov x20, x0
    movz x21, #0
    movz x21, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x21, #0
    cmp x22, x21
    cset x21, eq
    cmp x21, #0
    b.ne LBB_328_3
    b LBB_328_4
LBB_328_1:
    movz x19, #0
    mov x0, x23
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_328_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_328_3:
    movz x21, #0
    mov x23, x21
    b LBB_328_1
LBB_328_4:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x22, [x9]
    movz x21, #16
    mul x21, x20, x21
    mov x0, x22
    mov x1, x21
    mov x21, x0
    mov x23, x21
    b LBB_328_1
LBB_328_5:
    b LBB_328_4
LBB_328_6:
    mov x23, x20
    b LBB_328_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_seg_size
.p2align 2
_tlsf_seg_size:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_329_9999
    bl ___vir_stack_overflow
LBB_329_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_329_0:
    mov x20, x0
    movz x21, #0
    movz x21, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x21, #0
    cmp x22, x21
    cset x21, eq
    cmp x21, #0
    b.ne LBB_329_3
    b LBB_329_4
LBB_329_1:
    movz x19, #0
    mov x0, x24
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_329_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_329_3:
    movz x21, #0
    mov x24, x21
    b LBB_329_1
LBB_329_4:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x23, [x9]
    movz x21, #16
    mul x22, x20, x21
    movz x21, #8
    add x21, x22, x21
    mov x0, x23
    mov x1, x21
    mov x21, x0
    mov x24, x21
    b LBB_329_1
LBB_329_5:
    b LBB_329_4
LBB_329_6:
    mov x24, x20
    b LBB_329_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_count
.p2align 2
_tlsf_direct_count:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_330_9999
    bl ___vir_stack_overflow
LBB_330_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_330_0:
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_330_3
    b LBB_330_4
LBB_330_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_330_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_330_3:
    movz x20, #0
    mov x22, x20
    b LBB_330_1
LBB_330_4:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #36616
    mov x0, x21
    mov x1, x20
    mov x20, x0
    mov x22, x20
    b LBB_330_1
LBB_330_5:
    b LBB_330_4
LBB_330_6:
    mov x22, x20
    b LBB_330_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_dm_hash_slot
.p2align 2
_tlsf_dm_hash_slot:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_333_9999
    bl ___vir_stack_overflow
LBB_333_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_333_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x20, #20
    lsr x21, x21, x20
    movz x20, #1
    movz x9, #512
    sub x20, x9, x20
    and x20, x21, x20
    b LBB_333_1
LBB_333_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_333_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_333_3:
    b LBB_333_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_hash_find
.p2align 2
_tlsf_direct_hash_find:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_334_9999
    bl ___vir_stack_overflow
LBB_334_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_334_0:
    mov x26, x0
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_334_3
    b LBB_334_4
LBB_334_1:
    movz x19, #0
    mov x0, x25
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_334_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_334_3:
    movz x22, #0
    movz x20, #1
    sub x20, x22, x20
    mov x25, x20
    ldr x9, [fp, #-120]
    str x9, [fp, #-88]
    ldr x24, [fp, #-112]
    b LBB_334_1
LBB_334_4:
    movz x19, #0
    mov x0, x26
    bl _tlsf_dm_hash_slot
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_334_6
    b LBB_334_7
LBB_334_5:
    b LBB_334_4
LBB_334_6:
    movz x22, #0
    b LBB_334_8
LBB_334_7:
    mov x21, x20
    b LBB_334_2
LBB_334_8:
    movz x10, #512
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_334_10
    b LBB_334_9
LBB_334_9:
    movz x20, #16
    mul x20, x23, x20
    movz x9, #44816
    add x21, x9, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x20, [x9]
    mov x0, x20
    mov x1, x21
    mov x20, x0
    movz x27, #0
    cmp x20, x27
    cset x27, eq
    cmp x27, #0
    b.ne LBB_334_11
    b LBB_334_12
LBB_334_10:
    movz x27, #0
    movz x9, #1
    str x9, [fp, #-96]
    ldr x10, [fp, #-96]
    sub x27, x27, x10
    mov x25, x27
    str x23, [fp, #-88]
    mov x24, x22
    b LBB_334_1
LBB_334_11:
    movz x27, #0
    movz x9, #1
    str x9, [fp, #-104]
    ldr x10, [fp, #-104]
    sub x27, x27, x10
    mov x25, x27
    str x23, [fp, #-88]
    mov x24, x22
    b LBB_334_1
LBB_334_12:
    cmp x20, x26
    cset x27, eq
    cmp x27, #0
    b.ne LBB_334_14
    b LBB_334_15
LBB_334_13:
    b LBB_334_12
LBB_334_14:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x27, [x9]
    movz x20, #8
    add x20, x21, x20
    mov x0, x27
    mov x1, x20
    mov x20, x0
    mov x25, x20
    str x23, [fp, #-88]
    mov x24, x22
    b LBB_334_1
LBB_334_15:
    movz x20, #1
    add x20, x23, x20
    movz x21, #1
    movz x9, #512
    sub x21, x9, x21
    and x20, x20, x21
    mov x23, x20
    movz x20, #1
    add x20, x22, x20
    mov x22, x20
    b LBB_334_8
LBB_334_16:
    b LBB_334_15
LBB_334_17:
    mov x25, x20
    ldr x9, [fp, #-120]
    str x9, [fp, #-88]
    ldr x24, [fp, #-112]
    b LBB_334_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_hash_insert
.p2align 2
_tlsf_direct_hash_insert:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_335_9999
    bl ___vir_stack_overflow
LBB_335_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_335_0:
    mov x26, x0
    str x1, [fp, #-104]
    movz x9, #0
    str x9, [fp, #-96]
    movz x21, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x21, #0
    cmp x22, x21
    cset x21, eq
    cmp x21, #0
    b.ne LBB_335_3
    b LBB_335_4
LBB_335_1:
    movz x19, #0
    mov x0, x25
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_335_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_335_3:
    movz x22, #0
    mov x25, x22
    str x20, [fp, #-88]
    b LBB_335_1
LBB_335_4:
    movz x19, #0
    mov x0, x26
    bl _tlsf_dm_hash_slot
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_335_6
    b LBB_335_7
LBB_335_5:
    b LBB_335_4
LBB_335_6:
    movz x22, #0
    b LBB_335_8
LBB_335_7:
    mov x21, x20
    b LBB_335_2
LBB_335_8:
    movz x10, #512
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_335_10
    b LBB_335_9
LBB_335_9:
    movz x20, #16
    mul x20, x23, x20
    movz x9, #44816
    add x21, x9, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x20, [x9]
    mov x0, x20
    mov x1, x21
    mov x27, x0
    movz x20, #0
    cmp x27, x20
    cset x20, eq
    cmp x27, x26
    cset x27, eq
    orr x20, x20, x27
    cmp x20, #0
    b.ne LBB_335_11
    b LBB_335_12
LBB_335_10:
    ldr x25, [fp, #-96]
    str x23, [fp, #-88]
    mov x24, x22
    b LBB_335_1
LBB_335_11:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x20, [x9]
    mov x0, x20
    mov x1, x21
    mov x2, x26
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x27, [x9]
    movz x20, #8
    add x20, x21, x20
    mov x0, x27
    mov x1, x20
    ldr x2, [fp, #-104]
    movz x20, #0
    mov x25, x20
    str x23, [fp, #-88]
    mov x24, x22
    b LBB_335_1
LBB_335_12:
    movz x20, #1
    add x21, x23, x20
    movz x20, #1
    movz x9, #512
    sub x20, x9, x20
    and x20, x21, x20
    mov x23, x20
    movz x20, #1
    add x20, x22, x20
    mov x22, x20
    b LBB_335_8
LBB_335_13:
    b LBB_335_12
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_hash_remove
.p2align 2
_tlsf_direct_hash_remove:
    ldr x9, [x28, #32760]
    add x9, x9, #320
    cmp sp, x9
    b.hi LBB_336_9999
    bl ___vir_stack_overflow
LBB_336_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #240
LBB_336_0:
    mov x27, x0
    movz x9, #0
    str x9, [fp, #-224]
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x23, [x9]
    movz x20, #0
    cmp x23, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_336_3
    b LBB_336_4
LBB_336_1:
    movz x19, #0
    ldr x0, [fp, #-88]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_336_2:
    ldr x19, [fp, #-184]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_336_3:
    movz x20, #0
    str x20, [fp, #-88]
    str x21, [fp, #-160]
    str x22, [fp, #-152]
    ldr x9, [fp, #-176]
    str x9, [fp, #-144]
    ldr x9, [fp, #-168]
    str x9, [fp, #-96]
    b LBB_336_1
LBB_336_4:
    movz x19, #0
    mov x0, x27
    bl _tlsf_dm_hash_slot
    mov x26, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_336_6
    b LBB_336_7
LBB_336_5:
    b LBB_336_4
LBB_336_6:
    movz x25, #0
    b LBB_336_8
LBB_336_7:
    str x20, [fp, #-184]
    str x21, [fp, #-216]
    str x22, [fp, #-208]
    ldr x9, [fp, #-176]
    str x9, [fp, #-200]
    ldr x9, [fp, #-168]
    str x9, [fp, #-192]
    b LBB_336_2
LBB_336_8:
    movz x10, #512
    cmp x25, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_336_10
    b LBB_336_9
LBB_336_9:
    movz x20, #16
    mul x20, x26, x20
    movz x9, #44816
    add x21, x9, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x20, [x9]
    mov x0, x20
    mov x1, x21
    mov x20, x0
    movz x22, #0
    cmp x20, x22
    cset x22, eq
    cmp x22, #0
    b.ne LBB_336_11
    b LBB_336_12
LBB_336_10:
    ldr x9, [fp, #-224]
    str x9, [fp, #-88]
    str x26, [fp, #-160]
    str x25, [fp, #-152]
    ldr x9, [fp, #-176]
    str x9, [fp, #-144]
    ldr x9, [fp, #-168]
    str x9, [fp, #-96]
    b LBB_336_1
LBB_336_11:
    movz x22, #0
    str x22, [fp, #-88]
    str x26, [fp, #-160]
    str x25, [fp, #-152]
    ldr x9, [fp, #-176]
    str x9, [fp, #-144]
    ldr x9, [fp, #-168]
    str x9, [fp, #-96]
    b LBB_336_1
LBB_336_12:
    cmp x20, x27
    cset x22, eq
    cmp x22, #0
    b.ne LBB_336_14
    b LBB_336_15
LBB_336_13:
    b LBB_336_12
LBB_336_14:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x20, #0
    mov x0, x22
    mov x1, x21
    mov x2, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x20, [x9]
    movz x22, #8
    add x22, x21, x22
    movz x21, #0
    mov x0, x20
    mov x1, x22
    mov x2, x21
    movz x20, #1
    add x20, x26, x20
    movz x21, #1
    movz x9, #512
    sub x21, x9, x21
    and x24, x20, x21
    movz x23, #0
    b LBB_336_16
LBB_336_15:
    movz x20, #1
    add x21, x26, x20
    movz x20, #1
    movz x9, #512
    sub x20, x9, x20
    and x20, x21, x20
    mov x26, x20
    movz x20, #1
    add x20, x25, x20
    mov x25, x20
    b LBB_336_8
LBB_336_16:
    movz x20, #1
    movz x9, #512
    sub x20, x9, x20
    cmp x23, x20
    cset x20, lt
    cmp x20, #0
    b.eq LBB_336_18
    b LBB_336_17
LBB_336_17:
    movz x20, #16
    mul x20, x24, x20
    movz x9, #44816
    add x22, x9, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x20, [x9]
    mov x0, x20
    mov x1, x22
    mov x21, x0
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_336_19
    b LBB_336_20
LBB_336_18:
    movz x20, #0
    str x20, [fp, #-88]
    str x26, [fp, #-160]
    str x25, [fp, #-152]
    str x24, [fp, #-144]
    str x23, [fp, #-96]
    b LBB_336_1
LBB_336_19:
    movz x20, #0
    str x20, [fp, #-88]
    str x26, [fp, #-160]
    str x25, [fp, #-152]
    str x24, [fp, #-144]
    str x23, [fp, #-96]
    b LBB_336_1
LBB_336_20:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x10, [x9]
    str x10, [fp, #-120]
    movz x20, #8
    add x20, x22, x20
    ldr x0, [fp, #-120]
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-136]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x10, [x9]
    str x10, [fp, #-112]
    movz x20, #0
    ldr x0, [fp, #-112]
    mov x1, x22
    mov x2, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x10, [x9]
    str x10, [fp, #-128]
    movz x20, #8
    add x20, x22, x20
    movz x9, #0
    str x9, [fp, #-104]
    ldr x0, [fp, #-128]
    mov x1, x20
    ldr x2, [fp, #-104]
    movz x19, #0
    mov x0, x21
    ldr x1, [fp, #-136]
    bl _tlsf_direct_hash_insert
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_336_22
    b LBB_336_23
LBB_336_21:
    b LBB_336_20
LBB_336_22:
    movz x21, #1
    add x21, x24, x21
    movz x22, #1
    movz x9, #512
    sub x22, x9, x22
    and x21, x21, x22
    mov x24, x21
    movz x21, #1
    add x21, x23, x21
    mov x23, x21
    b LBB_336_16
LBB_336_23:
    str x20, [fp, #-184]
    str x26, [fp, #-216]
    str x25, [fp, #-208]
    str x24, [fp, #-200]
    str x23, [fp, #-192]
    b LBB_336_2
LBB_336_24:
    b LBB_336_15
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_add
.p2align 2
_tlsf_direct_add:
    ldr x9, [x28, #32760]
    add x9, x9, #176
    cmp sp, x9
    b.hi LBB_337_9999
    bl ___vir_stack_overflow
LBB_337_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #96
LBB_337_0:
    mov x27, x0
    str x1, [fp, #-88]
    movz x26, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_337_3
    b LBB_337_4
LBB_337_1:
    movz x19, #0
    mov x0, x25
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_337_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_337_3:
    movz x20, #0
    mov x25, x20
    b LBB_337_1
LBB_337_4:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #36616
    mov x0, x21
    mov x1, x20
    mov x23, x0
    movz x20, #512
    cmp x23, x20
    cset x20, lt
    cmp x20, #0
    b.ne LBB_337_6
    b LBB_337_7
LBB_337_5:
    b LBB_337_4
LBB_337_6:
    movz x20, #36624
    movz x21, #16
    mul x21, x23, x21
    add x22, x20, x21
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x20, [x9]
    mov x0, x20
    mov x1, x22
    mov x2, x27
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #8
    add x20, x22, x20
    mov x0, x21
    mov x1, x20
    ldr x2, [fp, #-88]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #36616
    movz x22, #1
    add x22, x23, x22
    mov x0, x21
    mov x1, x20
    mov x2, x22
    movz x19, #0
    mov x0, x27
    mov x1, x23
    bl _tlsf_direct_hash_insert
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_337_9
    b LBB_337_10
LBB_337_7:
    movz x20, #134
    movz x19, #0
    mov x0, x20
    bl _sys_exit
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_337_11
    b LBB_337_12
LBB_337_8:
    mov x25, x26
    b LBB_337_1
LBB_337_9:
    b LBB_337_8
LBB_337_10:
    mov x24, x21
    b LBB_337_2
LBB_337_11:
    b LBB_337_8
LBB_337_12:
    mov x24, x20
    b LBB_337_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_find
.p2align 2
_tlsf_direct_find:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_338_9999
    bl ___vir_stack_overflow
LBB_338_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_338_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    mov x0, x21
    bl _tlsf_direct_hash_find
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_338_3
    b LBB_338_4
LBB_338_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_338_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_338_3:
    mov x21, x23
    b LBB_338_1
LBB_338_4:
    mov x20, x22
    b LBB_338_2
LBB_338_5:
    b LBB_338_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_direct_remove
.p2align 2
_tlsf_direct_remove:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_339_9999
    bl ___vir_stack_overflow
LBB_339_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_339_0:
    str x0, [fp, #-104]
    movz x9, #0
    str x9, [fp, #-120]
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_339_3
    b LBB_339_4
LBB_339_1:
    movz x19, #0
    ldr x0, [fp, #-112]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_339_2:
    mov x19, x27
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_339_3:
    movz x20, #0
    str x20, [fp, #-112]
    b LBB_339_1
LBB_339_4:
    movz x19, #0
    ldr x0, [fp, #-104]
    bl _tlsf_direct_find
    mov x26, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_339_6
    b LBB_339_7
LBB_339_5:
    b LBB_339_4
LBB_339_6:
    movz x21, #0
    cmp x26, x21
    cset x21, ge
    cmp x21, #0
    b.ne LBB_339_8
    b LBB_339_9
LBB_339_7:
    mov x27, x20
    b LBB_339_2
LBB_339_8:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #36616
    mov x0, x21
    mov x1, x20
    mov x21, x0
    movz x20, #1
    sub x25, x21, x20
    cmp x26, x25
    cset x20, ne
    cmp x20, #0
    b.ne LBB_339_10
    b LBB_339_11
LBB_339_9:
    movz x19, #0
    ldr x0, [fp, #-104]
    bl _tlsf_direct_hash_remove
    mov x20, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_339_14
    b LBB_339_15
LBB_339_10:
    movz x20, #36624
    movz x21, #16
    mul x21, x25, x21
    add x23, x20, x21
    movz x20, #36624
    movz x21, #16
    mul x21, x26, x21
    add x21, x20, x21
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x20, [x9]
    mov x0, x20
    mov x1, x23
    mov x22, x0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x20, [x9]
    mov x0, x20
    mov x1, x21
    mov x2, x22
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x10, [x9]
    str x10, [fp, #-96]
    movz x20, #8
    add x21, x21, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x10, [x9]
    str x10, [fp, #-88]
    movz x20, #8
    add x20, x23, x20
    ldr x0, [fp, #-88]
    mov x1, x20
    mov x20, x0
    ldr x0, [fp, #-96]
    mov x1, x21
    mov x2, x20
    movz x19, #0
    mov x0, x22
    mov x1, x26
    bl _tlsf_direct_hash_insert
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_339_12
    b LBB_339_13
LBB_339_11:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #36616
    mov x0, x21
    mov x1, x20
    mov x2, x25
    b LBB_339_9
LBB_339_12:
    b LBB_339_11
LBB_339_13:
    mov x27, x22
    b LBB_339_2
LBB_339_14:
    ldr x9, [fp, #-120]
    str x9, [fp, #-112]
    b LBB_339_1
LBB_339_15:
    mov x27, x24
    b LBB_339_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_fls
.p2align 2
_tlsf_fls:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_340_9999
    bl ___vir_stack_overflow
LBB_340_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_340_0:
    mov x13, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    cmp x13, x20
    cset x20, le
    cmp x20, #0
    b.ne LBB_340_3
    b LBB_340_4
LBB_340_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_340_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_340_3:
    movz x20, #65535
    movk x20, #65535, lsl #16
    movk x20, #65535, lsl #32
    movk x20, #65535, lsl #48
    mov x22, x20
    mov x21, x24
    mov x20, x23
    b LBB_340_1
LBB_340_4:
    movz x8, #0
    mov x27, x13
    movz x25, #32
    lsr x26, x27, x25
    movz x25, #0
    cmp x26, x25
    cset x25, ne
    cmp x25, #0
    b.ne LBB_340_6
    mov x26, x8
    mov x25, x27
    b LBB_340_7
LBB_340_5:
    b LBB_340_4
LBB_340_6:
    movz x13, #32
    add x8, x8, x13
    mov x26, x8
    movz x8, #32
    lsr x27, x27, x8
    mov x25, x27
    b LBB_340_7
LBB_340_7:
    movz x27, #16
    lsr x8, x25, x27
    movz x27, #0
    cmp x8, x27
    cset x27, ne
    cmp x27, #0
    b.ne LBB_340_8
    mov x8, x26
    mov x27, x25
    b LBB_340_9
LBB_340_8:
    movz x13, #16
    add x26, x26, x13
    mov x8, x26
    movz x26, #16
    lsr x25, x25, x26
    mov x27, x25
    b LBB_340_9
LBB_340_9:
    movz x25, #8
    lsr x26, x27, x25
    movz x25, #0
    cmp x26, x25
    cset x25, ne
    cmp x25, #0
    b.ne LBB_340_10
    mov x26, x8
    mov x25, x27
    b LBB_340_11
LBB_340_10:
    movz x13, #8
    add x8, x8, x13
    mov x26, x8
    movz x8, #8
    lsr x27, x27, x8
    mov x25, x27
    b LBB_340_11
LBB_340_11:
    movz x27, #4
    lsr x8, x25, x27
    movz x27, #0
    cmp x8, x27
    cset x27, ne
    cmp x27, #0
    b.ne LBB_340_12
    mov x8, x26
    mov x27, x25
    b LBB_340_13
LBB_340_12:
    movz x13, #4
    add x26, x26, x13
    mov x8, x26
    movz x26, #4
    lsr x25, x25, x26
    mov x27, x25
    b LBB_340_13
LBB_340_13:
    movz x25, #2
    lsr x26, x27, x25
    movz x25, #0
    cmp x26, x25
    cset x25, ne
    cmp x25, #0
    b.ne LBB_340_14
    mov x26, x8
    mov x25, x27
    b LBB_340_15
LBB_340_14:
    movz x13, #2
    add x8, x8, x13
    mov x26, x8
    movz x8, #2
    lsr x27, x27, x8
    mov x25, x27
    b LBB_340_15
LBB_340_15:
    movz x27, #1
    lsr x8, x25, x27
    movz x27, #0
    cmp x8, x27
    cset x27, ne
    cmp x27, #0
    b.ne LBB_340_16
    mov x27, x26
    b LBB_340_17
LBB_340_16:
    movz x8, #1
    add x26, x26, x8
    mov x27, x26
    b LBB_340_17
LBB_340_17:
    mov x22, x27
    mov x21, x27
    mov x20, x25
    b LBB_340_1
LBB_340_18:
    mov x22, x25
    mov x21, x24
    mov x20, x23
    b LBB_340_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_ffs
.p2align 2
_tlsf_ffs:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_341_9999
    bl ___vir_stack_overflow
LBB_341_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_341_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    cmp x22, x20
    cset x20, le
    cmp x20, #0
    b.ne LBB_341_3
    b LBB_341_4
LBB_341_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_341_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_341_3:
    movz x23, #65535
    movk x23, #65535, lsl #16
    movk x23, #65535, lsl #32
    movk x23, #65535, lsl #48
    mov x21, x23
    b LBB_341_1
LBB_341_4:
    movz x23, #0
    sub x23, x23, x22
    and x23, x22, x23
    movz x19, #0
    mov x0, x23
    bl _tlsf_fls
    mov x24, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_341_6
    b LBB_341_7
LBB_341_5:
    b LBB_341_4
LBB_341_6:
    mov x21, x24
    b LBB_341_1
LBB_341_7:
    mov x20, x23
    b LBB_341_2
LBB_341_8:
    mov x21, x20
    b LBB_341_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_mapping_bin
.p2align 2
_tlsf_mapping_bin:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_342_9999
    bl ___vir_stack_overflow
LBB_342_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_342_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    movz x10, #32
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_342_3
    b LBB_342_4
LBB_342_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_342_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_342_3:
    movz x22, #32
    b LBB_342_4
LBB_342_4:
    movz x19, #0
    mov x0, x22
    bl _tlsf_fls
    mov x25, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_342_5
    b LBB_342_6
LBB_342_5:
    movz x24, #5
    cmp x25, x24
    cset x24, lt
    cmp x24, #0
    b.ne LBB_342_7
    mov x24, x25
    b LBB_342_8
LBB_342_6:
    mov x23, x21
    b LBB_342_2
LBB_342_7:
    movz x21, #5
    mov x24, x21
    b LBB_342_8
LBB_342_8:
    movz x21, #32
    cmp x24, x21
    cset x21, gt
    cmp x21, #0
    b.ne LBB_342_9
    b LBB_342_10
LBB_342_9:
    movz x21, #32
    mov x24, x21
    b LBB_342_10
LBB_342_10:
    movz x21, #5
    sub x21, x24, x21
    movz x23, #4
    sub x23, x24, x23
    lsr x23, x22, x23
    movz x22, #15
    and x23, x23, x22
    movz x22, #16
    mul x21, x21, x22
    add x21, x21, x23
    mov x20, x21
    b LBB_342_1
LBB_342_11:
    b LBB_342_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_search_suitable_bin
.p2align 2
_tlsf_search_suitable_bin:
    ldr x9, [x28, #32760]
    add x9, x9, #320
    cmp sp, x9
    b.hi LBB_343_9999
    bl ___vir_stack_overflow
LBB_343_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #240
LBB_343_0:
    mov x27, x0
    movz x20, #0
    movz x20, #0
    movz x10, #32
    cmp x27, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_343_3
    b LBB_343_4
LBB_343_1:
    movz x19, #0
    ldr x0, [fp, #-224]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_343_2:
    mov x19, x26
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_343_3:
    movz x27, #32
    b LBB_343_4
LBB_343_4:
    movz x19, #0
    mov x0, x27
    bl _tlsf_fls
    mov x25, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_343_5
    b LBB_343_6
LBB_343_5:
    movz x22, #5
    cmp x25, x22
    cset x22, lt
    cmp x22, #0
    b.ne LBB_343_7
    b LBB_343_8
LBB_343_6:
    mov x26, x20
    str x21, [fp, #-152]
    ldr x24, [fp, #-136]
    b LBB_343_2
LBB_343_7:
    movz x20, #5
    mov x25, x20
    b LBB_343_8
LBB_343_8:
    movz x20, #1
    movz x21, #4
    sub x21, x25, x21
    lsl x21, x20, x21
    movz x20, #1
    sub x20, x21, x20
    add x20, x27, x20
    movz x19, #0
    mov x0, x20
    bl _tlsf_fls
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_343_9
    b LBB_343_10
LBB_343_9:
    movz x23, #5
    cmp x21, x23
    cset x23, lt
    cmp x23, #0
    b.ne LBB_343_11
    b LBB_343_12
LBB_343_10:
    mov x26, x22
    str x25, [fp, #-152]
    ldr x24, [fp, #-136]
    b LBB_343_2
LBB_343_11:
    movz x22, #5
    mov x21, x22
    b LBB_343_12
LBB_343_12:
    movz x22, #32
    cmp x21, x22
    cset x22, gt
    cmp x22, #0
    b.ne LBB_343_13
    mov x23, x21
    b LBB_343_14
LBB_343_13:
    movz x21, #32
    mov x23, x21
    b LBB_343_14
LBB_343_14:
    movz x21, #5
    sub x22, x23, x21
    movz x21, #4
    sub x21, x23, x21
    lsr x21, x20, x21
    movz x20, #15
    and x20, x21, x20
    str x20, [fp, #-176]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    ldr x21, [x9]
    movz x20, #1
    add x20, x21, x20
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    str x20, [x9]
    movz x19, #0
    mov x0, x22
    bl _get_sl_bitmap
    str x0, [fp, #-144]
    str x19, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.eq LBB_343_15
    b LBB_343_16
LBB_343_15:
    movz x20, #0
    movz x21, #1
    sub x20, x20, x21
    ldr x10, [fp, #-176]
    lsl x20, x20, x10
    ldr x9, [fp, #-144]
    and x21, x9, x20
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_343_17
    b LBB_343_18
LBB_343_16:
    ldr x26, [fp, #-88]
    str x25, [fp, #-152]
    mov x24, x23
    b LBB_343_2
LBB_343_17:
    movz x19, #0
    mov x0, x21
    bl _tlsf_ffs
    str x0, [fp, #-168]
    mov x21, x19
    cmp x21, #0
    b.eq LBB_343_19
    b LBB_343_20
LBB_343_18:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    ldr x20, [x9]
    movz x9, #1
    str x9, [fp, #-120]
    ldr x10, [fp, #-120]
    add x20, x20, x10
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    str x20, [x9]
    movz x20, #1
    add x20, x22, x20
    movz x10, #28
    cmp x20, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_343_22
    b LBB_343_23
LBB_343_19:
    ldr x9, [fp, #-168]
    str x9, [fp, #-128]
    movz x20, #16
    mul x20, x22, x20
    ldr x10, [fp, #-128]
    add x20, x20, x10
    str x20, [fp, #-224]
    b LBB_343_1
LBB_343_20:
    mov x26, x21
    str x25, [fp, #-152]
    mov x24, x23
    b LBB_343_2
LBB_343_21:
    b LBB_343_18
LBB_343_22:
    movz x19, #0
    bl _get_fl_bitmap
    str x0, [fp, #-208]
    str x19, [fp, #-184]
    ldr x9, [fp, #-184]
    cmp x9, #0
    b.eq LBB_343_24
    b LBB_343_25
LBB_343_23:
    movz x20, #5
    sub x20, x25, x20
    str x20, [fp, #-160]
    movz x20, #4
    sub x20, x25, x20
    lsr x21, x27, x20
    movz x20, #15
    and x20, x21, x20
    movz x21, #16
    ldr x9, [fp, #-160]
    mul x21, x9, x21
    add x20, x21, x20
    str x20, [fp, #-200]
    movz x19, #0
    ldr x0, [fp, #-200]
    bl _get_bin_head
    str x0, [fp, #-216]
    str x19, [fp, #-192]
    ldr x9, [fp, #-192]
    cmp x9, #0
    b.eq LBB_343_35
    b LBB_343_36
LBB_343_24:
    movz x21, #0
    movz x20, #1
    sub x21, x21, x20
    movz x20, #1
    add x20, x22, x20
    lsl x20, x21, x20
    ldr x9, [fp, #-208]
    and x20, x9, x20
    movz x21, #0
    cmp x20, x21
    cset x21, ne
    cmp x21, #0
    b.ne LBB_343_26
    b LBB_343_27
LBB_343_25:
    ldr x26, [fp, #-184]
    str x25, [fp, #-152]
    mov x24, x23
    b LBB_343_2
LBB_343_26:
    movz x19, #0
    mov x0, x20
    bl _tlsf_ffs
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_343_28
    b LBB_343_29
LBB_343_27:
    b LBB_343_23
LBB_343_28:
    movz x19, #0
    mov x0, x22
    bl _get_sl_bitmap
    str x0, [fp, #-112]
    mov x20, x19
    cmp x20, #0
    b.eq LBB_343_30
    b LBB_343_31
LBB_343_29:
    mov x26, x21
    str x25, [fp, #-152]
    mov x24, x23
    b LBB_343_2
LBB_343_30:
    movz x19, #0
    ldr x0, [fp, #-112]
    bl _tlsf_ffs
    str x0, [fp, #-104]
    mov x21, x19
    cmp x21, #0
    b.eq LBB_343_32
    b LBB_343_33
LBB_343_31:
    mov x26, x20
    str x25, [fp, #-152]
    mov x24, x23
    b LBB_343_2
LBB_343_32:
    ldr x9, [fp, #-104]
    str x9, [fp, #-96]
    movz x20, #16
    mul x20, x22, x20
    ldr x10, [fp, #-96]
    add x20, x20, x10
    str x20, [fp, #-224]
    b LBB_343_1
LBB_343_33:
    mov x26, x21
    str x25, [fp, #-152]
    mov x24, x23
    b LBB_343_2
LBB_343_34:
    b LBB_343_27
LBB_343_35:
    ldr x20, [fp, #-216]
    movz x21, #0
    cmp x20, x21
    cset x21, ne
    cmp x21, #0
    b.ne LBB_343_37
    b LBB_343_38
LBB_343_36:
    ldr x26, [fp, #-192]
    str x25, [fp, #-152]
    mov x24, x23
    b LBB_343_2
LBB_343_37:
    movz x21, #0
    mov x0, x20
    mov x1, x21
    mov x21, x0
    movz x0, #15
    mov x20, x0
    and x20, x21, x20
    cmp x20, x27
    cset x20, ge
    cmp x20, #0
    b.ne LBB_343_39
    b LBB_343_40
LBB_343_38:
    movz x20, #65535
    movk x20, #65535, lsl #16
    movk x20, #65535, lsl #32
    movk x20, #65535, lsl #48
    str x20, [fp, #-224]
    b LBB_343_1
LBB_343_39:
    ldr x9, [fp, #-200]
    str x9, [fp, #-224]
    b LBB_343_1
LBB_343_40:
    b LBB_343_38
LBB_343_41:
    b LBB_343_40
LBB_343_42:
    str x20, [fp, #-224]
    b LBB_343_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_insert_block
.p2align 2
_tlsf_insert_block:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_344_9999
    bl ___vir_stack_overflow
LBB_344_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_344_0:
    mov x27, x0
    movz x9, #0
    str x9, [fp, #-96]
    movz x20, #0
    movz x20, #0
    mov x0, x27
    mov x1, x20
    mov x21, x0
    movz x0, #15
    mov x20, x0
    and x20, x21, x20
    movz x19, #0
    mov x0, x20
    bl _tlsf_mapping_bin
    mov x25, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_344_3
    b LBB_344_4
LBB_344_1:
    movz x19, #0
    ldr x0, [fp, #-96]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_344_2:
    mov x19, x26
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_344_3:
    movz x21, #16
    sdiv x24, x25, x21
    movz x21, #15
    and x21, x25, x21
    str x21, [fp, #-88]
    movz x19, #0
    mov x0, x25
    bl _get_bin_head
    mov x22, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_344_5
    b LBB_344_6
LBB_344_4:
    mov x26, x20
    b LBB_344_2
LBB_344_5:
    movz x21, #16
    movz x20, #0
    mov x0, x27
    mov x1, x21
    mov x2, x20
    movz x20, #24
    mov x0, x27
    mov x1, x20
    mov x2, x22
    movz x20, #0
    cmp x22, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_344_7
    b LBB_344_8
LBB_344_6:
    mov x26, x23
    b LBB_344_2
LBB_344_7:
    movz x20, #16
    mov x0, x22
    mov x1, x20
    mov x2, x27
    b LBB_344_8
LBB_344_8:
    movz x19, #0
    mov x0, x25
    mov x1, x27
    bl _set_bin_head
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_344_9
    b LBB_344_10
LBB_344_9:
    movz x19, #0
    mov x0, x24
    bl _get_sl_bitmap
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_344_11
    b LBB_344_12
LBB_344_10:
    mov x26, x22
    b LBB_344_2
LBB_344_11:
    movz x22, #1
    ldr x10, [fp, #-88]
    lsl x22, x22, x10
    orr x21, x21, x22
    movz x19, #0
    mov x0, x24
    mov x1, x21
    bl _set_sl_bitmap
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_344_13
    b LBB_344_14
LBB_344_12:
    mov x26, x20
    b LBB_344_2
LBB_344_13:
    movz x19, #0
    bl _get_fl_bitmap
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_344_15
    b LBB_344_16
LBB_344_14:
    mov x26, x21
    b LBB_344_2
LBB_344_15:
    movz x21, #1
    lsl x21, x21, x24
    orr x21, x22, x21
    movz x19, #0
    mov x0, x21
    bl _set_fl_bitmap
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_344_17
    b LBB_344_18
LBB_344_16:
    mov x26, x20
    b LBB_344_2
LBB_344_17:
    b LBB_344_1
LBB_344_18:
    mov x26, x21
    b LBB_344_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _tlsf_remove_block
.p2align 2
_tlsf_remove_block:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_345_9999
    bl ___vir_stack_overflow
LBB_345_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_345_0:
    mov x26, x0
    movz x9, #0
    str x9, [fp, #-96]
    movz x20, #0
    movz x20, #0
    mov x0, x26
    mov x1, x20
    mov x21, x0
    movz x0, #15
    mov x20, x0
    and x20, x21, x20
    movz x19, #0
    mov x0, x20
    bl _tlsf_mapping_bin
    mov x24, x0
    mov x27, x19
    cmp x27, #0
    b.eq LBB_345_3
    b LBB_345_4
LBB_345_1:
    movz x19, #0
    ldr x0, [fp, #-96]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_345_2:
    mov x19, x25
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_345_3:
    movz x20, #16
    sdiv x23, x24, x20
    movz x20, #15
    and x20, x24, x20
    str x20, [fp, #-88]
    movz x20, #16
    mov x0, x26
    mov x1, x20
    mov x22, x0
    movz x20, #24
    mov x0, x26
    mov x1, x20
    mov x21, x0
    movz x20, #0
    cmp x22, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_345_5
    b LBB_345_6
LBB_345_4:
    mov x25, x27
    b LBB_345_2
LBB_345_5:
    movz x20, #24
    mov x0, x22
    mov x1, x20
    mov x2, x21
    b LBB_345_7
LBB_345_6:
    movz x19, #0
    mov x0, x24
    mov x1, x21
    bl _set_bin_head
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_345_8
    b LBB_345_9
LBB_345_7:
    movz x27, #0
    cmp x21, x27
    cset x27, ne
    cmp x27, #0
    b.ne LBB_345_10
    b LBB_345_11
LBB_345_8:
    b LBB_345_7
LBB_345_9:
    mov x25, x20
    b LBB_345_2
LBB_345_10:
    movz x20, #16
    mov x0, x21
    mov x1, x20
    mov x2, x22
    b LBB_345_11
LBB_345_11:
    movz x21, #16
    movz x20, #0
    mov x0, x26
    mov x1, x21
    mov x2, x20
    movz x21, #24
    movz x20, #0
    mov x0, x26
    mov x1, x21
    mov x2, x20
    movz x19, #0
    mov x0, x24
    bl _get_bin_head
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_345_12
    b LBB_345_13
LBB_345_12:
    movz x20, #0
    cmp x22, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_345_14
    b LBB_345_15
LBB_345_13:
    mov x25, x21
    b LBB_345_2
LBB_345_14:
    movz x19, #0
    mov x0, x23
    bl _get_sl_bitmap
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_345_16
    b LBB_345_17
LBB_345_15:
    b LBB_345_1
LBB_345_16:
    movz x22, #1
    ldr x10, [fp, #-88]
    lsl x22, x22, x10
    mov x0, x22
    mov x22, x0
    and x22, x21, x22
    movz x19, #0
    mov x0, x23
    mov x1, x22
    bl _set_sl_bitmap
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_345_18
    b LBB_345_19
LBB_345_17:
    mov x25, x20
    b LBB_345_2
LBB_345_18:
    movz x20, #0
    cmp x22, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_345_20
    b LBB_345_21
LBB_345_19:
    mov x25, x21
    b LBB_345_2
LBB_345_20:
    movz x19, #0
    bl _get_fl_bitmap
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_345_22
    b LBB_345_23
LBB_345_21:
    b LBB_345_15
LBB_345_22:
    movz x21, #1
    lsl x21, x21, x23
    mov x0, x21
    mov x21, x0
    and x21, x22, x21
    movz x19, #0
    mov x0, x21
    bl _set_fl_bitmap
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_345_24
    b LBB_345_25
LBB_345_23:
    mov x25, x20
    b LBB_345_2
LBB_345_24:
    b LBB_345_21
LBB_345_25:
    mov x25, x21
    b LBB_345_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _heap_init
.p2align 2
_heap_init:
    ldr x9, [x28, #32760]
    add x9, x9, #240
    cmp sp, x9
    b.hi LBB_346_9999
    bl ___vir_stack_overflow
LBB_346_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #160
LBB_346_0:
    mov x23, x0
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_346_3
    b LBB_346_4
LBB_346_1:
    movz x19, #0
    ldr x0, [fp, #-112]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_346_2:
    mov x19, x27
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_346_3:
    movz x20, #0
    movk x20, #1, lsl #16
    movz x19, #0
    mov x0, x20
    bl _page_alloc
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_346_5
    b LBB_346_6
LBB_346_4:
    movz x26, #0
    b LBB_346_10
LBB_346_5:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    str x20, [x9]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_346_7
    b LBB_346_8
LBB_346_6:
    mov x27, x22
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x25, [fp, #-136]
    b LBB_346_2
LBB_346_7:
    movz x20, #0
    str x20, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-128]
    ldr x9, [fp, #-136]
    str x9, [fp, #-120]
    b LBB_346_1
LBB_346_8:
    b LBB_346_4
LBB_346_9:
    b LBB_346_8
LBB_346_10:
    movz x20, #8456
    cmp x26, x20
    cset x20, lt
    cmp x20, #0
    b.eq LBB_346_12
    b LBB_346_11
LBB_346_11:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    mov x0, x21
    mov x1, x26
    mov x2, x20
    movz x20, #8
    add x20, x26, x20
    mov x26, x20
    b LBB_346_10
LBB_346_12:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x21, #36616
    movz x20, #0
    mov x0, x22
    mov x1, x21
    mov x2, x20
    movz x10, #0
    movk x10, #16, lsl #16
    cmp x23, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_346_13
    mov x22, x23
    b LBB_346_14
LBB_346_13:
    movz x22, #0
    movk x22, #16, lsl #16
    b LBB_346_14
LBB_346_14:
    movz x19, #0
    bl _rt_page_size
    mov x24, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_346_15
    b LBB_346_16
LBB_346_15:
    add x23, x22, x24
    movz x20, #1
    sub x20, x23, x20
    sdiv x20, x20, x24
    mul x24, x20, x24
    movz x19, #0
    mov x0, x24
    bl _page_alloc
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_346_17
    b LBB_346_18
LBB_346_16:
    mov x27, x21
    str x26, [fp, #-104]
    mov x25, x22
    b LBB_346_2
LBB_346_17:
    movz x21, #0
    cmp x23, x21
    cset x21, eq
    cmp x21, #0
    b.ne LBB_346_19
    b LBB_346_20
LBB_346_18:
    mov x27, x20
    str x26, [fp, #-104]
    mov x25, x24
    b LBB_346_2
LBB_346_19:
    movz x20, #0
    str x20, [fp, #-112]
    str x26, [fp, #-128]
    str x24, [fp, #-120]
    b LBB_346_1
LBB_346_20:
    sub x22, x24, #16
    add x21, x23, x22
    movz x9, #0
    str x9, [fp, #-96]
    movz x10, #1
    orr x20, x22, x10
    mov x0, x23
    ldr x1, [fp, #-96]
    mov x2, x20
    movz x9, #8
    str x9, [fp, #-88]
    movz x20, #0
    mov x0, x23
    ldr x1, [fp, #-88]
    mov x2, x20
    movz x20, #0
    mov x0, x21
    mov x1, x20
    movz x2, #2
    movz x20, #8
    mov x0, x21
    mov x1, x20
    mov x2, x22
    movz x19, #0
    mov x0, x23
    bl _tlsf_insert_block
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_346_22
    b LBB_346_23
LBB_346_21:
    b LBB_346_20
LBB_346_22:
    movz x19, #0
    mov x0, x23
    mov x1, x24
    bl _tlsf_seg_add
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_346_24
    b LBB_346_25
LBB_346_23:
    mov x27, x21
    str x26, [fp, #-104]
    mov x25, x24
    b LBB_346_2
LBB_346_24:
    movz x0, #40
    bl _rt_alloc
    mov x21, x0
    mov x0, x21
    movz x1, #0
    mov x2, x23
    mov x0, x21
    movz x1, #8
    mov x2, x24
    mov x0, x21
    movz x1, #16
    mov x2, x23
    movz x22, #0
    mov x0, x21
    movz x1, #24
    mov x2, x22
    movz x22, #0
    mov x0, x21
    movz x1, #32
    mov x2, x22
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    str x21, [x9]
    movz x21, #1
    str x21, [fp, #-112]
    str x26, [fp, #-128]
    str x24, [fp, #-120]
    b LBB_346_1
LBB_346_25:
    mov x27, x20
    str x26, [fp, #-104]
    mov x25, x24
    b LBB_346_2
LBB_346_26:
    str x20, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-128]
    ldr x9, [fp, #-136]
    str x9, [fp, #-120]
    b LBB_346_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _heap_alloc
.p2align 2
_heap_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #416
    cmp sp, x9
    b.hi LBB_347_9999
    bl ___vir_stack_overflow
LBB_347_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #336
LBB_347_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    cmp x22, x20
    cset x21, le
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x22, x10
    cset x20, gt
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_347_3
    b LBB_347_4
LBB_347_1:
    movz x19, #0
    ldr x0, [fp, #-288]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_347_2:
    mov x19, x27
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_347_3:
    movz x20, #0
    str x20, [fp, #-288]
    ldr x9, [fp, #-296]
    str x9, [fp, #-328]
    ldr x9, [fp, #-272]
    str x9, [fp, #-320]
    ldr x9, [fp, #-248]
    str x9, [fp, #-312]
    b LBB_347_1
LBB_347_4:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_347_6
    b LBB_347_7
LBB_347_5:
    b LBB_347_4
LBB_347_6:
    movz x20, #4
    movz x9, #0
    movk x9, #16, lsl #16
    mul x20, x9, x20
    movz x19, #0
    mov x0, x20
    bl _heap_init
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_347_8
    b LBB_347_9
LBB_347_7:
    movz x10, #0
    movk x10, #128, lsl #16
    cmp x22, x10
    cset x20, gt
    cmp x20, #0
    b.ne LBB_347_10
    b LBB_347_11
LBB_347_8:
    b LBB_347_7
LBB_347_9:
    mov x27, x21
    ldr x9, [fp, #-296]
    str x9, [fp, #-240]
    ldr x9, [fp, #-272]
    str x9, [fp, #-216]
    ldr x26, [fp, #-248]
    b LBB_347_2
LBB_347_10:
    movz x19, #0
    bl _rt_page_size
    mov x24, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_347_12
    b LBB_347_13
LBB_347_11:
    add x20, x22, #16
    add x23, x20, #16
    movz x20, #1
    sub x20, x23, x20
    movz x23, #1
    movz x9, #16
    sub x23, x9, x23
    mov x0, x23
    mov x23, x0
    and x25, x20, x23
    movz x10, #32
    cmp x25, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_347_24
    b LBB_347_25
LBB_347_12:
    add x20, x22, #16
    add x23, x20, x24
    movz x20, #1
    sub x20, x23, x20
    sdiv x20, x20, x24
    mul x23, x20, x24
    movz x9, #1
    movz x10, #2
    orr x20, x9, x10
    movz x19, #0
    mov x0, x23
    mov x1, x20
    bl _vm_alloc
    mov x24, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_347_14
    b LBB_347_15
LBB_347_13:
    mov x27, x21
    ldr x9, [fp, #-296]
    str x9, [fp, #-240]
    ldr x9, [fp, #-272]
    str x9, [fp, #-216]
    ldr x26, [fp, #-248]
    b LBB_347_2
LBB_347_14:
    mov x21, x24
    movz x24, #0
    cmp x21, x24
    cset x24, le
    cmp x24, #0
    b.ne LBB_347_16
    b LBB_347_17
LBB_347_15:
    mov x27, x20
    ldr x9, [fp, #-296]
    str x9, [fp, #-240]
    ldr x9, [fp, #-272]
    str x9, [fp, #-216]
    ldr x26, [fp, #-248]
    b LBB_347_2
LBB_347_16:
    movz x20, #0
    str x20, [fp, #-288]
    ldr x9, [fp, #-296]
    str x9, [fp, #-328]
    ldr x9, [fp, #-272]
    str x9, [fp, #-320]
    ldr x9, [fp, #-248]
    str x9, [fp, #-312]
    b LBB_347_1
LBB_347_17:
    movz x24, #0
    movz x10, #4
    orr x20, x23, x10
    mov x0, x21
    mov x1, x24
    mov x2, x20
    movz x20, #8
    mov x0, x21
    mov x1, x20
    mov x2, x23
    movz x19, #0
    mov x0, x21
    mov x1, x23
    bl _tlsf_direct_add
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_347_19
    b LBB_347_20
LBB_347_18:
    b LBB_347_17
LBB_347_19:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x24, [x9]
    add x24, x24, #24
    ldr x24, [x24]
    add x23, x24, x23
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x24, [x9]
    add x24, x24, #24
    str x23, [x24]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x23, [x9]
    add x23, x23, #24
    ldr x23, [x23]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x24, [x9]
    add x24, x24, #32
    ldr x24, [x24]
    cmp x23, x24
    cset x23, gt
    cmp x23, #0
    b.ne LBB_347_21
    b LBB_347_22
LBB_347_20:
    mov x27, x20
    ldr x9, [fp, #-296]
    str x9, [fp, #-240]
    ldr x9, [fp, #-272]
    str x9, [fp, #-216]
    ldr x26, [fp, #-248]
    b LBB_347_2
LBB_347_21:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #24
    ldr x20, [x20]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x23, [x9]
    add x23, x23, #32
    str x20, [x23]
    b LBB_347_22
LBB_347_22:
    add x20, x21, #16
    str x20, [fp, #-288]
    ldr x9, [fp, #-296]
    str x9, [fp, #-328]
    ldr x9, [fp, #-272]
    str x9, [fp, #-320]
    ldr x9, [fp, #-248]
    str x9, [fp, #-312]
    b LBB_347_1
LBB_347_23:
    b LBB_347_11
LBB_347_24:
    movz x25, #32
    b LBB_347_25
LBB_347_25:
    movz x20, #0
    cmp x25, x20
    cset x21, le
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x25, x10
    cset x20, gt
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_347_26
    b LBB_347_27
LBB_347_26:
    movz x20, #0
    str x20, [fp, #-288]
    str x25, [fp, #-328]
    ldr x9, [fp, #-272]
    str x9, [fp, #-320]
    ldr x9, [fp, #-248]
    str x9, [fp, #-312]
    b LBB_347_1
LBB_347_27:
    movz x19, #0
    mov x0, x25
    bl _tlsf_search_suitable_bin
    mov x24, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_347_29
    b LBB_347_30
LBB_347_28:
    b LBB_347_27
LBB_347_29:
    movz x21, #0
    cmp x24, x21
    cset x21, lt
    cmp x21, #0
    b.ne LBB_347_31
    str x24, [fp, #-256]
    ldr x9, [fp, #-248]
    str x9, [fp, #-280]
    b LBB_347_32
LBB_347_30:
    mov x27, x20
    str x25, [fp, #-240]
    ldr x9, [fp, #-272]
    str x9, [fp, #-216]
    ldr x26, [fp, #-248]
    b LBB_347_2
LBB_347_31:
    movz x10, #0
    movk x10, #16, lsl #16
    add x22, x25, x10
    movz x19, #0
    bl _rt_page_size
    mov x23, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_347_33
    b LBB_347_34
LBB_347_32:
    movz x19, #0
    ldr x0, [fp, #-256]
    bl _get_bin_head
    str x0, [fp, #-304]
    str x19, [fp, #-264]
    ldr x9, [fp, #-264]
    cmp x9, #0
    b.eq LBB_347_49
    b LBB_347_50
LBB_347_33:
    add x20, x22, x23
    movz x9, #1
    str x9, [fp, #-184]
    ldr x10, [fp, #-184]
    sub x20, x20, x10
    sdiv x20, x20, x23
    mul x23, x20, x23
    movz x19, #0
    mov x0, x23
    bl _page_alloc
    str x0, [fp, #-176]
    mov x20, x19
    cmp x20, #0
    b.eq LBB_347_35
    b LBB_347_36
LBB_347_34:
    mov x27, x21
    str x25, [fp, #-240]
    str x24, [fp, #-216]
    mov x26, x22
    b LBB_347_2
LBB_347_35:
    ldr x22, [fp, #-176]
    movz x21, #0
    cmp x22, x21
    cset x21, eq
    cmp x21, #0
    b.ne LBB_347_37
    b LBB_347_38
LBB_347_36:
    mov x27, x20
    str x25, [fp, #-240]
    str x24, [fp, #-216]
    mov x26, x23
    b LBB_347_2
LBB_347_37:
    movz x20, #0
    str x20, [fp, #-288]
    str x25, [fp, #-328]
    str x24, [fp, #-320]
    str x23, [fp, #-312]
    b LBB_347_1
LBB_347_38:
    sub x21, x23, #16
    add x20, x22, x21
    movz x9, #0
    str x9, [fp, #-200]
    movz x10, #1
    orr x9, x21, x10
    str x9, [fp, #-168]
    mov x0, x22
    ldr x1, [fp, #-200]
    ldr x2, [fp, #-168]
    movz x9, #8
    str x9, [fp, #-192]
    movz x9, #0
    str x9, [fp, #-160]
    mov x0, x22
    ldr x1, [fp, #-192]
    ldr x2, [fp, #-160]
    movz x9, #0
    str x9, [fp, #-152]
    mov x0, x20
    ldr x1, [fp, #-152]
    movz x2, #2
    movz x9, #8
    str x9, [fp, #-144]
    mov x0, x20
    ldr x1, [fp, #-144]
    mov x2, x21
    movz x19, #0
    mov x0, x22
    bl _tlsf_insert_block
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_347_40
    b LBB_347_41
LBB_347_39:
    b LBB_347_38
LBB_347_40:
    movz x19, #0
    mov x0, x22
    mov x1, x23
    bl _tlsf_seg_add
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_347_42
    b LBB_347_43
LBB_347_41:
    mov x27, x20
    str x25, [fp, #-240]
    str x24, [fp, #-216]
    mov x26, x23
    b LBB_347_2
LBB_347_42:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #8
    ldr x20, [x20]
    add x20, x20, x23
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x22, [x9]
    add x22, x22, #8
    str x20, [x22]
    movz x19, #0
    mov x0, x25
    bl _tlsf_search_suitable_bin
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_347_44
    b LBB_347_45
LBB_347_43:
    mov x27, x21
    str x25, [fp, #-240]
    str x24, [fp, #-216]
    mov x26, x23
    b LBB_347_2
LBB_347_44:
    mov x21, x22
    movz x22, #0
    cmp x21, x22
    cset x22, lt
    cmp x22, #0
    b.ne LBB_347_46
    b LBB_347_47
LBB_347_45:
    mov x27, x20
    str x25, [fp, #-240]
    str x24, [fp, #-216]
    mov x26, x23
    b LBB_347_2
LBB_347_46:
    movz x20, #0
    str x20, [fp, #-288]
    str x25, [fp, #-328]
    str x21, [fp, #-320]
    str x23, [fp, #-312]
    b LBB_347_1
LBB_347_47:
    str x21, [fp, #-256]
    str x23, [fp, #-280]
    b LBB_347_32
LBB_347_48:
    b LBB_347_47
LBB_347_49:
    ldr x24, [fp, #-304]
    movz x19, #0
    mov x0, x24
    bl _tlsf_remove_block
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_347_51
    b LBB_347_52
LBB_347_50:
    ldr x27, [fp, #-264]
    str x25, [fp, #-240]
    ldr x9, [fp, #-256]
    str x9, [fp, #-216]
    ldr x26, [fp, #-280]
    b LBB_347_2
LBB_347_51:
    movz x20, #0
    mov x0, x24
    mov x1, x20
    mov x20, x0
    movz x0, #15
    mov x22, x0
    and x23, x20, x22
    movz x10, #2
    and x20, x20, x10
    str x20, [fp, #-232]
    sub x22, x23, x25
    movz x10, #32
    cmp x22, x10
    cset x20, ge
    cmp x20, #0
    b.ne LBB_347_53
    b LBB_347_54
LBB_347_52:
    mov x27, x21
    str x25, [fp, #-240]
    ldr x9, [fp, #-256]
    str x9, [fp, #-216]
    ldr x26, [fp, #-280]
    b LBB_347_2
LBB_347_53:
    movz x21, #0
    ldr x10, [fp, #-232]
    orr x20, x25, x10
    mov x0, x24
    mov x1, x21
    mov x2, x20
    add x21, x24, x25
    movz x9, #0
    str x9, [fp, #-136]
    movz x10, #1
    orr x20, x22, x10
    mov x0, x21
    ldr x1, [fp, #-136]
    mov x2, x20
    movz x20, #8
    mov x0, x21
    mov x1, x20
    mov x2, x25
    add x20, x21, x22
    movz x9, #0
    str x9, [fp, #-128]
    mov x0, x20
    ldr x1, [fp, #-128]
    str x0, [fp, #-120]
    ldr x9, [fp, #-120]
    str x9, [fp, #-112]
    movz x9, #0
    str x9, [fp, #-208]
    ldr x9, [fp, #-112]
    movz x10, #2
    orr x9, x9, x10
    str x9, [fp, #-104]
    mov x0, x20
    ldr x1, [fp, #-208]
    ldr x2, [fp, #-104]
    movz x9, #8
    str x9, [fp, #-96]
    mov x0, x20
    ldr x1, [fp, #-96]
    mov x2, x22
    movz x19, #0
    mov x0, x21
    bl _tlsf_insert_block
    mov x20, x0
    str x19, [fp, #-224]
    ldr x9, [fp, #-224]
    cmp x9, #0
    b.eq LBB_347_56
    b LBB_347_57
LBB_347_54:
    movz x21, #0
    ldr x10, [fp, #-232]
    orr x20, x23, x10
    mov x0, x24
    mov x1, x21
    mov x2, x20
    add x22, x24, x23
    movz x20, #0
    mov x0, x22
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-88]
    movz x21, #0
    movz x0, #2
    mov x20, x0
    ldr x9, [fp, #-88]
    and x20, x9, x20
    mov x0, x22
    mov x1, x21
    mov x2, x20
    movz x20, #8
    mov x0, x22
    mov x1, x20
    mov x2, x23
    b LBB_347_55
LBB_347_55:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #24
    ldr x20, [x20]
    add x20, x20, x23
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x21, [x9]
    add x21, x21, #24
    str x20, [x21]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #24
    ldr x20, [x20]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x21, [x9]
    add x21, x21, #32
    ldr x21, [x21]
    cmp x20, x21
    cset x20, gt
    cmp x20, #0
    b.ne LBB_347_58
    b LBB_347_59
LBB_347_56:
    mov x23, x25
    b LBB_347_55
LBB_347_57:
    ldr x27, [fp, #-224]
    str x25, [fp, #-240]
    ldr x9, [fp, #-256]
    str x9, [fp, #-216]
    ldr x26, [fp, #-280]
    b LBB_347_2
LBB_347_58:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #24
    ldr x20, [x20]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x21, [x9]
    add x21, x21, #32
    str x20, [x21]
    b LBB_347_59
LBB_347_59:
    add x20, x24, #16
    str x20, [fp, #-288]
    str x23, [fp, #-328]
    ldr x9, [fp, #-256]
    str x9, [fp, #-320]
    ldr x9, [fp, #-280]
    str x9, [fp, #-312]
    b LBB_347_1
LBB_347_60:
    str x20, [fp, #-288]
    ldr x9, [fp, #-296]
    str x9, [fp, #-328]
    ldr x9, [fp, #-272]
    str x9, [fp, #-320]
    ldr x9, [fp, #-248]
    str x9, [fp, #-312]
    b LBB_347_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _heap_free
.p2align 2
_heap_free:
    ldr x9, [x28, #32760]
    add x9, x9, #400
    cmp sp, x9
    b.hi LBB_348_9999
    bl ___vir_stack_overflow
LBB_348_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #320
LBB_348_0:
    mov x24, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    cmp x24, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_348_3
    b LBB_348_4
LBB_348_1:
    movz x19, #0
    ldr x0, [fp, #-248]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_348_2:
    ldr x19, [fp, #-192]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_348_3:
    movz x20, #0
    str x20, [fp, #-248]
    ldr x9, [fp, #-304]
    str x9, [fp, #-288]
    ldr x9, [fp, #-296]
    str x9, [fp, #-280]
    ldr x9, [fp, #-96]
    str x9, [fp, #-272]
    ldr x9, [fp, #-88]
    str x9, [fp, #-264]
    b LBB_348_1
LBB_348_4:
    movz x20, #1
    movz x9, #16
    sub x20, x9, x20
    and x21, x24, x20
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_348_6
    b LBB_348_7
LBB_348_5:
    b LBB_348_4
LBB_348_6:
    movz x20, #134
    movz x19, #0
    mov x0, x20
    bl _sys_exit
    mov x20, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_348_8
    b LBB_348_9
LBB_348_7:
    sub x26, x24, #16
    movz x27, #0
    movz x21, #0
    movz x19, #0
    mov x0, x26
    bl _tlsf_seg_find
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_348_11
    b LBB_348_12
LBB_348_8:
    movz x25, #0
    str x25, [fp, #-248]
    ldr x9, [fp, #-304]
    str x9, [fp, #-288]
    ldr x9, [fp, #-296]
    str x9, [fp, #-280]
    ldr x9, [fp, #-96]
    str x9, [fp, #-272]
    ldr x9, [fp, #-88]
    str x9, [fp, #-264]
    b LBB_348_1
LBB_348_9:
    str x23, [fp, #-192]
    ldr x9, [fp, #-304]
    str x9, [fp, #-224]
    ldr x9, [fp, #-296]
    str x9, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_10:
    b LBB_348_7
LBB_348_11:
    movz x23, #0
    cmp x22, x23
    cset x22, ge
    cmp x22, #0
    b.ne LBB_348_13
    b LBB_348_14
LBB_348_12:
    str x20, [fp, #-192]
    str x27, [fp, #-224]
    str x21, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_13:
    movz x25, #1
    mov x24, x21
    b LBB_348_15
LBB_348_14:
    movz x19, #0
    mov x0, x26
    bl _tlsf_direct_find
    mov x20, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_348_16
    b LBB_348_17
LBB_348_15:
    movz x22, #0
    cmp x25, x22
    cset x22, eq
    cmp x22, #0
    b.ne LBB_348_20
    b LBB_348_21
LBB_348_16:
    movz x22, #0
    cmp x20, x22
    cset x20, ge
    cmp x20, #0
    b.ne LBB_348_18
    mov x25, x27
    mov x24, x21
    b LBB_348_19
LBB_348_17:
    str x23, [fp, #-192]
    str x27, [fp, #-224]
    str x21, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_18:
    movz x20, #1
    mov x25, x20
    movz x20, #1
    mov x24, x20
    b LBB_348_19
LBB_348_19:
    b LBB_348_15
LBB_348_20:
    movz x20, #134
    movz x19, #0
    mov x0, x20
    bl _sys_exit
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_348_22
    b LBB_348_23
LBB_348_21:
    movz x20, #0
    mov x0, x26
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-240]
    movz x20, #1
    cmp x24, x20
    cset x23, eq
    ldr x9, [fp, #-240]
    movz x10, #4
    and x21, x9, x10
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    orr x20, x23, x20
    cmp x20, #0
    b.ne LBB_348_25
    b LBB_348_26
LBB_348_22:
    movz x20, #0
    str x20, [fp, #-248]
    str x25, [fp, #-288]
    str x24, [fp, #-280]
    ldr x9, [fp, #-96]
    str x9, [fp, #-272]
    ldr x9, [fp, #-88]
    str x9, [fp, #-264]
    b LBB_348_1
LBB_348_23:
    str x22, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_24:
    b LBB_348_21
LBB_348_25:
    movz x0, #15
    mov x20, x0
    ldr x9, [fp, #-240]
    and x22, x9, x20
    movz x20, #0
    cmp x22, x20
    cset x23, le
    ldr x9, [fp, #-240]
    movz x10, #1
    and x21, x9, x10
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    orr x20, x23, x20
    cmp x20, #0
    b.ne LBB_348_27
    b LBB_348_28
LBB_348_26:
    ldr x9, [fp, #-240]
    movz x10, #1
    and x21, x9, x10
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_348_39
    b LBB_348_40
LBB_348_27:
    movz x20, #134
    movz x19, #0
    mov x0, x20
    bl _sys_exit
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_348_29
    b LBB_348_30
LBB_348_28:
    movz x23, #0
    movz x10, #1
    orr x20, x22, x10
    mov x0, x26
    mov x1, x23
    mov x2, x20
    movz x19, #0
    mov x0, x26
    bl _tlsf_direct_remove
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_348_32
    b LBB_348_33
LBB_348_29:
    movz x23, #0
    str x23, [fp, #-248]
    str x25, [fp, #-288]
    str x24, [fp, #-280]
    ldr x9, [fp, #-96]
    str x9, [fp, #-272]
    ldr x9, [fp, #-88]
    str x9, [fp, #-264]
    b LBB_348_1
LBB_348_30:
    str x21, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_31:
    b LBB_348_28
LBB_348_32:
    movz x19, #0
    bl _rt_page_size
    mov x21, x0
    mov x27, x19
    cmp x27, #0
    b.eq LBB_348_34
    b LBB_348_35
LBB_348_33:
    str x20, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_34:
    add x20, x22, x21
    movz x23, #1
    sub x20, x20, x23
    sdiv x20, x20, x21
    mul x20, x20, x21
    movz x19, #0
    mov x0, x26
    mov x1, x20
    bl _vm_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_348_36
    b LBB_348_37
LBB_348_35:
    str x27, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_36:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x21, [x9]
    add x21, x21, #24
    ldr x21, [x21]
    sub x21, x21, x22
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x22, [x9]
    add x22, x22, #24
    str x21, [x22]
    movz x21, #0
    str x21, [fp, #-248]
    str x25, [fp, #-288]
    str x24, [fp, #-280]
    ldr x9, [fp, #-96]
    str x9, [fp, #-272]
    ldr x9, [fp, #-88]
    str x9, [fp, #-264]
    b LBB_348_1
LBB_348_37:
    str x20, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_38:
    b LBB_348_26
LBB_348_39:
    movz x20, #134
    movz x19, #0
    mov x0, x20
    bl _sys_exit
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_348_41
    b LBB_348_42
LBB_348_40:
    movz x0, #15
    mov x20, x0
    ldr x9, [fp, #-240]
    and x23, x9, x20
    movz x10, #32
    cmp x23, x10
    cset x21, lt
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x23, x10
    cset x20, gt
    orr x27, x21, x20
    movz x20, #1
    movz x9, #16
    sub x20, x9, x20
    and x21, x23, x20
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    orr x20, x27, x20
    cmp x20, #0
    b.ne LBB_348_44
    b LBB_348_45
LBB_348_41:
    movz x20, #0
    str x20, [fp, #-248]
    str x25, [fp, #-288]
    str x24, [fp, #-280]
    ldr x9, [fp, #-96]
    str x9, [fp, #-272]
    ldr x9, [fp, #-88]
    str x9, [fp, #-264]
    b LBB_348_1
LBB_348_42:
    str x22, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_43:
    b LBB_348_40
LBB_348_44:
    movz x20, #134
    movz x19, #0
    mov x0, x20
    bl _sys_exit
    mov x20, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_348_46
    b LBB_348_47
LBB_348_45:
    add x20, x26, x23
    movz x21, #0
    mov x0, x20
    mov x1, x21
    mov x21, x0
    str x21, [fp, #-144]
    movz x21, #8
    mov x0, x20
    mov x1, x21
    mov x20, x0
    cmp x20, x23
    cset x27, ne
    ldr x9, [fp, #-144]
    movz x10, #2
    and x21, x9, x10
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    orr x20, x27, x20
    cmp x20, #0
    b.ne LBB_348_49
    b LBB_348_50
LBB_348_46:
    movz x20, #0
    str x20, [fp, #-248]
    str x25, [fp, #-288]
    str x24, [fp, #-280]
    ldr x9, [fp, #-96]
    str x9, [fp, #-272]
    ldr x9, [fp, #-88]
    str x9, [fp, #-264]
    b LBB_348_1
LBB_348_47:
    str x22, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_48:
    b LBB_348_45
LBB_348_49:
    movz x20, #134
    movz x19, #0
    mov x0, x20
    bl _sys_exit
    mov x20, x0
    str x19, [fp, #-136]
    ldr x9, [fp, #-136]
    cmp x9, #0
    b.eq LBB_348_51
    b LBB_348_52
LBB_348_50:
    mov x22, x23
    ldr x9, [fp, #-240]
    movz x10, #2
    and x21, x9, x10
    movz x20, #0
    cmp x21, x20
    cset x27, ne
    str x26, [fp, #-232]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    ldr x20, [x9]
    movz x21, #1
    add x20, x20, x21
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    str x20, [x9]
    cmp x27, #0
    b.ne LBB_348_54
    mov x21, x22
    ldr x20, [fp, #-232]
    b LBB_348_55
LBB_348_51:
    movz x27, #0
    str x27, [fp, #-248]
    str x25, [fp, #-288]
    str x24, [fp, #-280]
    ldr x9, [fp, #-96]
    str x9, [fp, #-272]
    ldr x9, [fp, #-88]
    str x9, [fp, #-264]
    b LBB_348_1
LBB_348_52:
    ldr x9, [fp, #-136]
    str x9, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    ldr x9, [fp, #-88]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_53:
    b LBB_348_50
LBB_348_54:
    movz x27, #8
    mov x0, x26
    mov x1, x27
    mov x27, x0
    str x27, [fp, #-176]
    ldr x10, [fp, #-176]
    sub x27, x26, x10
    str x27, [fp, #-168]
    movz x19, #0
    ldr x0, [fp, #-168]
    bl _tlsf_remove_block
    mov x27, x0
    str x19, [fp, #-160]
    ldr x9, [fp, #-160]
    cmp x9, #0
    b.eq LBB_348_56
    b LBB_348_57
LBB_348_55:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    ldr x27, [x9]
    movz x9, #1
    str x9, [fp, #-128]
    ldr x10, [fp, #-128]
    add x27, x27, x10
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #40
    str x27, [x9]
    add x27, x26, x23
    str x27, [fp, #-152]
    movz x27, #0
    ldr x0, [fp, #-152]
    mov x1, x27
    mov x27, x0
    str x27, [fp, #-120]
    ldr x9, [fp, #-120]
    movz x10, #1
    and x9, x9, x10
    str x9, [fp, #-104]
    movz x27, #0
    ldr x9, [fp, #-104]
    cmp x9, x27
    cset x27, ne
    cmp x27, #0
    b.ne LBB_348_58
    str x21, [fp, #-112]
    b LBB_348_59
LBB_348_56:
    ldr x10, [fp, #-176]
    add x27, x22, x10
    mov x21, x27
    ldr x20, [fp, #-168]
    b LBB_348_55
LBB_348_57:
    ldr x9, [fp, #-160]
    str x9, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    str x22, [fp, #-208]
    ldr x9, [fp, #-232]
    str x9, [fp, #-200]
    b LBB_348_2
LBB_348_58:
    movz x0, #15
    mov x22, x0
    ldr x9, [fp, #-120]
    and x22, x9, x22
    str x22, [fp, #-256]
    movz x19, #0
    ldr x0, [fp, #-152]
    bl _tlsf_remove_block
    mov x22, x0
    str x19, [fp, #-184]
    ldr x9, [fp, #-184]
    cmp x9, #0
    b.eq LBB_348_60
    b LBB_348_61
LBB_348_59:
    movz x22, #0
    mov x0, x20
    mov x1, x22
    mov x22, x0
    movz x10, #2
    and x22, x22, x10
    mov x26, x22
    movz x27, #0
    ldr x9, [fp, #-112]
    movz x10, #1
    orr x22, x9, x10
    orr x22, x22, x26
    mov x0, x20
    mov x1, x27
    mov x2, x22
    ldr x10, [fp, #-112]
    add x22, x20, x10
    movz x26, #0
    mov x0, x22
    mov x1, x26
    mov x26, x0
    movz x27, #0
    movz x10, #2
    orr x26, x26, x10
    mov x0, x22
    mov x1, x27
    mov x2, x26
    movz x26, #8
    mov x0, x22
    mov x1, x26
    ldr x2, [fp, #-112]
    movz x19, #0
    mov x0, x20
    bl _tlsf_insert_block
    mov x22, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_348_62
    b LBB_348_63
LBB_348_60:
    ldr x10, [fp, #-256]
    add x22, x21, x10
    str x22, [fp, #-112]
    b LBB_348_59
LBB_348_61:
    ldr x9, [fp, #-184]
    str x9, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    str x21, [fp, #-208]
    str x20, [fp, #-200]
    b LBB_348_2
LBB_348_62:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x21, [x9]
    add x21, x21, #24
    ldr x21, [x21]
    sub x21, x21, x23
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x22, [x9]
    add x22, x22, #24
    str x21, [x22]
    movz x21, #0
    str x21, [fp, #-248]
    str x25, [fp, #-288]
    str x24, [fp, #-280]
    ldr x9, [fp, #-112]
    str x9, [fp, #-272]
    str x20, [fp, #-264]
    b LBB_348_1
LBB_348_63:
    str x26, [fp, #-192]
    str x25, [fp, #-224]
    str x24, [fp, #-216]
    ldr x9, [fp, #-112]
    str x9, [fp, #-208]
    str x20, [fp, #-200]
    b LBB_348_2
LBB_348_64:
    str x20, [fp, #-248]
    ldr x9, [fp, #-304]
    str x9, [fp, #-288]
    ldr x9, [fp, #-296]
    str x9, [fp, #-280]
    ldr x9, [fp, #-96]
    str x9, [fp, #-272]
    ldr x9, [fp, #-88]
    str x9, [fp, #-264]
    b LBB_348_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _heap_realloc
.p2align 2
_heap_realloc:
    ldr x9, [x28, #32760]
    add x9, x9, #608
    cmp sp, x9
    b.hi LBB_349_9999
    bl ___vir_stack_overflow
LBB_349_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #528
LBB_349_0:
    mov x27, x0
    mov x26, x1
    movz x20, #0
    movz x20, #0
    movz x20, #0
    cmp x27, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_349_3
    b LBB_349_4
LBB_349_1:
    movz x19, #0
    ldr x0, [fp, #-384]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_349_2:
    ldr x19, [fp, #-376]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_349_3:
    movz x19, #0
    mov x0, x26
    bl _heap_alloc
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_349_5
    b LBB_349_6
LBB_349_4:
    movz x22, #0
    cmp x26, x22
    cset x22, le
    cmp x22, #0
    b.ne LBB_349_8
    b LBB_349_9
LBB_349_5:
    str x21, [fp, #-384]
    ldr x9, [fp, #-488]
    str x9, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
LBB_349_6:
    str x20, [fp, #-376]
    ldr x9, [fp, #-488]
    str x9, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_7:
    b LBB_349_4
LBB_349_8:
    movz x19, #0
    mov x0, x27
    bl _heap_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_349_10
    b LBB_349_11
LBB_349_9:
    movz x10, #0
    movk x10, #16384, lsl #16
    cmp x26, x10
    cset x21, gt
    cmp x21, #0
    b.ne LBB_349_13
    b LBB_349_14
LBB_349_10:
    movz x21, #0
    str x21, [fp, #-384]
    ldr x9, [fp, #-488]
    str x9, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
LBB_349_11:
    str x20, [fp, #-376]
    ldr x9, [fp, #-488]
    str x9, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_12:
    b LBB_349_9
LBB_349_13:
    movz x20, #0
    str x20, [fp, #-384]
    ldr x9, [fp, #-488]
    str x9, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
LBB_349_14:
    sub x25, x27, #16
    movz x20, #0
    mov x0, x25
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-472]
    ldr x9, [fp, #-472]
    movz x10, #4
    and x21, x9, x10
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_349_16
    b LBB_349_17
LBB_349_15:
    b LBB_349_14
LBB_349_16:
    movz x0, #15
    mov x20, x0
    ldr x9, [fp, #-472]
    and x20, x9, x20
    sub x20, x20, #16
    str x20, [fp, #-480]
    movz x19, #0
    mov x0, x26
    bl _heap_alloc
    str x0, [fp, #-360]
    mov x22, x19
    cmp x22, #0
    b.eq LBB_349_18
    b LBB_349_19
LBB_349_17:
    movz x0, #15
    mov x20, x0
    ldr x9, [fp, #-472]
    and x24, x9, x20
    sub x20, x24, #16
    str x20, [fp, #-512]
    add x20, x26, #16
    add x21, x20, #16
    movz x20, #1
    sub x20, x21, x20
    movz x21, #1
    movz x9, #16
    sub x21, x9, x21
    mov x0, x21
    mov x21, x0
    and x23, x20, x21
    movz x10, #32
    cmp x23, x10
    cset x20, lt
    cmp x20, #0
    b.ne LBB_349_34
    b LBB_349_35
LBB_349_18:
    ldr x9, [fp, #-360]
    str x9, [fp, #-120]
    movz x20, #0
    ldr x9, [fp, #-120]
    cmp x9, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_349_20
    b LBB_349_21
LBB_349_19:
    str x22, [fp, #-376]
    ldr x9, [fp, #-488]
    str x9, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_20:
    movz x20, #0
    str x20, [fp, #-384]
    ldr x9, [fp, #-488]
    str x9, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
LBB_349_21:
    ldr x20, [fp, #-480]
    cmp x26, x20
    cset x21, lt
    cmp x21, #0
    b.ne LBB_349_23
    b LBB_349_24
LBB_349_22:
    b LBB_349_21
LBB_349_23:
    mov x20, x26
    b LBB_349_24
LBB_349_24:
    movz x21, #0
    b LBB_349_25
LBB_349_25:
    movz x22, #8
    add x22, x21, x22
    cmp x22, x20
    cset x22, le
    cmp x22, #0
    b.eq LBB_349_27
    b LBB_349_26
LBB_349_26:
    mov x0, x27
    mov x1, x21
    mov x22, x0
    ldr x0, [fp, #-120]
    mov x1, x21
    mov x2, x22
    movz x22, #8
    add x22, x21, x22
    mov x21, x22
    b LBB_349_25
LBB_349_27:
    mov x22, x21
    b LBB_349_28
LBB_349_28:
    cmp x22, x20
    cset x21, lt
    cmp x21, #0
    b.eq LBB_349_30
    b LBB_349_29
LBB_349_29:
    mov x0, x27
    mov x1, x22
    mov x21, x0
    ldr x0, [fp, #-120]
    mov x1, x22
    mov x2, x21
    movz x21, #1
    add x21, x22, x21
    mov x22, x21
    b LBB_349_28
LBB_349_30:
    movz x19, #0
    mov x0, x27
    bl _heap_free
    mov x21, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_349_31
    b LBB_349_32
LBB_349_31:
    ldr x9, [fp, #-120]
    str x9, [fp, #-384]
    ldr x9, [fp, #-488]
    str x9, [fp, #-464]
    str x20, [fp, #-456]
    str x22, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
LBB_349_32:
    str x21, [fp, #-376]
    ldr x9, [fp, #-488]
    str x9, [fp, #-424]
    str x20, [fp, #-416]
    str x22, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_33:
    b LBB_349_17
LBB_349_34:
    movz x23, #32
    b LBB_349_35
LBB_349_35:
    cmp x23, x24
    cset x20, lt
    cmp x20, #0
    b.ne LBB_349_36
    b LBB_349_37
LBB_349_36:
    sub x22, x24, x23
    movz x10, #32
    cmp x22, x10
    cset x20, ge
    cmp x20, #0
    b.ne LBB_349_38
    b LBB_349_39
LBB_349_37:
    cmp x23, x24
    cset x20, eq
    cmp x20, #0
    b.ne LBB_349_50
    b LBB_349_51
LBB_349_38:
    ldr x9, [fp, #-472]
    movz x10, #2
    and x20, x9, x10
    movz x21, #0
    orr x20, x23, x20
    mov x0, x25
    mov x1, x21
    mov x2, x20
    add x21, x25, x23
    movz x9, #0
    str x9, [fp, #-168]
    movz x10, #1
    orr x20, x22, x10
    mov x0, x21
    ldr x1, [fp, #-168]
    mov x2, x20
    movz x20, #8
    mov x0, x21
    mov x1, x20
    mov x2, x23
    add x20, x21, x22
    str x20, [fp, #-144]
    movz x20, #0
    ldr x0, [fp, #-144]
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-160]
    ldr x9, [fp, #-160]
    movz x10, #1
    and x9, x9, x10
    str x9, [fp, #-112]
    movz x20, #0
    ldr x9, [fp, #-112]
    cmp x9, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_349_40
    b LBB_349_41
LBB_349_39:
    str x27, [fp, #-384]
    str x23, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
LBB_349_40:
    movz x0, #15
    mov x20, x0
    ldr x9, [fp, #-160]
    and x20, x9, x20
    str x20, [fp, #-344]
    movz x19, #0
    ldr x0, [fp, #-144]
    bl _tlsf_remove_block
    mov x20, x0
    str x19, [fp, #-368]
    ldr x9, [fp, #-368]
    cmp x9, #0
    b.eq LBB_349_43
    b LBB_349_44
LBB_349_41:
    movz x9, #0
    str x9, [fp, #-280]
    ldr x9, [fp, #-160]
    movz x10, #2
    orr x20, x9, x10
    ldr x0, [fp, #-144]
    ldr x1, [fp, #-280]
    mov x2, x20
    movz x20, #8
    ldr x0, [fp, #-144]
    mov x1, x20
    mov x2, x22
    movz x19, #0
    mov x0, x21
    bl _tlsf_insert_block
    mov x20, x0
    str x19, [fp, #-336]
    ldr x9, [fp, #-336]
    cmp x9, #0
    b.eq LBB_349_47
    b LBB_349_48
LBB_349_42:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #24
    ldr x20, [x20]
    sub x20, x20, x22
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x10, [x9]
    str x10, [fp, #-96]
    ldr x9, [fp, #-96]
    add x9, x9, #24
    str x9, [fp, #-88]
    ldr x10, [fp, #-88]
    str x20, [x10]
    b LBB_349_39
LBB_349_43:
    ldr x10, [fp, #-344]
    add x20, x22, x10
    str x20, [fp, #-152]
    movz x9, #0
    str x9, [fp, #-272]
    ldr x9, [fp, #-152]
    movz x10, #1
    orr x20, x9, x10
    mov x0, x21
    ldr x1, [fp, #-272]
    mov x2, x20
    ldr x10, [fp, #-152]
    add x20, x21, x10
    movz x9, #0
    str x9, [fp, #-264]
    mov x0, x20
    ldr x1, [fp, #-264]
    str x0, [fp, #-256]
    ldr x9, [fp, #-256]
    str x9, [fp, #-248]
    movz x9, #0
    str x9, [fp, #-304]
    ldr x9, [fp, #-248]
    movz x10, #2
    orr x9, x9, x10
    str x9, [fp, #-240]
    mov x0, x20
    ldr x1, [fp, #-304]
    ldr x2, [fp, #-240]
    movz x9, #8
    str x9, [fp, #-232]
    mov x0, x20
    ldr x1, [fp, #-232]
    ldr x2, [fp, #-152]
    movz x19, #0
    mov x0, x21
    bl _tlsf_insert_block
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_349_45
    b LBB_349_46
LBB_349_44:
    ldr x9, [fp, #-368]
    str x9, [fp, #-376]
    str x23, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_45:
    b LBB_349_42
LBB_349_46:
    str x20, [fp, #-376]
    str x23, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_47:
    b LBB_349_42
LBB_349_48:
    ldr x9, [fp, #-336]
    str x9, [fp, #-376]
    str x23, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_49:
    b LBB_349_37
LBB_349_50:
    str x27, [fp, #-384]
    str x23, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
LBB_349_51:
    add x20, x25, x24
    str x20, [fp, #-288]
    movz x20, #0
    ldr x0, [fp, #-288]
    mov x1, x20
    mov x22, x0
    movz x10, #1
    and x21, x22, x10
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_349_53
    b LBB_349_54
LBB_349_52:
    b LBB_349_51
LBB_349_53:
    movz x0, #15
    mov x20, x0
    and x20, x22, x20
    add x22, x24, x20
    cmp x22, x23
    cset x20, ge
    cmp x20, #0
    b.ne LBB_349_55
    b LBB_349_56
LBB_349_54:
    movz x19, #0
    mov x0, x26
    bl _heap_alloc
    str x0, [fp, #-504]
    str x19, [fp, #-496]
    ldr x9, [fp, #-496]
    cmp x9, #0
    b.eq LBB_349_65
    b LBB_349_66
LBB_349_55:
    movz x19, #0
    ldr x0, [fp, #-288]
    bl _tlsf_remove_block
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_349_57
    b LBB_349_58
LBB_349_56:
    b LBB_349_54
LBB_349_57:
    sub x20, x22, x23
    str x20, [fp, #-104]
    ldr x9, [fp, #-472]
    movz x10, #2
    and x20, x9, x10
    str x20, [fp, #-320]
    ldr x9, [fp, #-104]
    movz x10, #32
    cmp x9, x10
    cset x20, ge
    cmp x20, #0
    b.ne LBB_349_59
    b LBB_349_60
LBB_349_58:
    str x21, [fp, #-376]
    str x23, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_59:
    movz x21, #0
    ldr x10, [fp, #-320]
    orr x20, x23, x10
    mov x0, x25
    mov x1, x21
    mov x2, x20
    add x21, x25, x23
    movz x9, #0
    str x9, [fp, #-224]
    ldr x9, [fp, #-104]
    movz x10, #1
    orr x20, x9, x10
    mov x0, x21
    ldr x1, [fp, #-224]
    mov x2, x20
    movz x20, #8
    mov x0, x21
    mov x1, x20
    mov x2, x23
    ldr x10, [fp, #-104]
    add x20, x21, x10
    movz x9, #0
    str x9, [fp, #-216]
    mov x0, x20
    ldr x1, [fp, #-216]
    str x0, [fp, #-208]
    ldr x9, [fp, #-208]
    str x9, [fp, #-200]
    movz x9, #0
    str x9, [fp, #-296]
    ldr x9, [fp, #-200]
    movz x10, #2
    orr x9, x9, x10
    str x9, [fp, #-192]
    mov x0, x20
    ldr x1, [fp, #-296]
    ldr x2, [fp, #-192]
    movz x9, #8
    str x9, [fp, #-184]
    mov x0, x20
    ldr x1, [fp, #-184]
    ldr x2, [fp, #-104]
    movz x19, #0
    mov x0, x21
    bl _tlsf_insert_block
    mov x20, x0
    str x19, [fp, #-352]
    ldr x9, [fp, #-352]
    cmp x9, #0
    b.eq LBB_349_62
    b LBB_349_63
LBB_349_60:
    movz x21, #0
    ldr x10, [fp, #-320]
    orr x20, x22, x10
    mov x0, x25
    mov x1, x21
    mov x2, x20
    add x20, x25, x22
    movz x21, #0
    mov x0, x20
    mov x1, x21
    mov x21, x0
    mov x25, x21
    movz x9, #0
    str x9, [fp, #-176]
    movz x0, #2
    mov x21, x0
    and x21, x25, x21
    mov x0, x20
    ldr x1, [fp, #-176]
    mov x2, x21
    movz x21, #8
    mov x0, x20
    mov x1, x21
    mov x2, x22
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #24
    ldr x20, [x20]
    sub x21, x22, x24
    add x20, x20, x21
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x21, [x9]
    add x21, x21, #24
    str x20, [x21]
    b LBB_349_61
LBB_349_61:
    str x27, [fp, #-384]
    str x23, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
LBB_349_62:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #24
    ldr x20, [x20]
    sub x21, x23, x24
    add x20, x20, x21
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x21, [x9]
    add x21, x21, #24
    str x20, [x21]
    b LBB_349_61
LBB_349_63:
    ldr x9, [fp, #-352]
    str x9, [fp, #-376]
    str x23, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_64:
    b LBB_349_56
LBB_349_65:
    ldr x21, [fp, #-504]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_349_67
    b LBB_349_68
LBB_349_66:
    ldr x9, [fp, #-496]
    str x9, [fp, #-376]
    str x23, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    ldr x9, [fp, #-136]
    str x9, [fp, #-400]
    ldr x9, [fp, #-128]
    str x9, [fp, #-392]
    b LBB_349_2
LBB_349_67:
    movz x20, #0
    str x20, [fp, #-384]
    str x23, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
LBB_349_68:
    ldr x22, [fp, #-512]
    cmp x26, x22
    cset x20, lt
    cmp x20, #0
    b.ne LBB_349_70
    mov x20, x22
    b LBB_349_71
LBB_349_69:
    b LBB_349_68
LBB_349_70:
    mov x20, x26
    b LBB_349_71
LBB_349_71:
    movz x22, #0
    b LBB_349_72
LBB_349_72:
    movz x24, #8
    add x24, x22, x24
    cmp x24, x20
    cset x24, le
    cmp x24, #0
    b.eq LBB_349_74
    b LBB_349_73
LBB_349_73:
    mov x0, x27
    mov x1, x22
    mov x24, x0
    mov x0, x21
    mov x1, x22
    mov x2, x24
    movz x24, #8
    add x24, x22, x24
    mov x22, x24
    b LBB_349_72
LBB_349_74:
    b LBB_349_75
LBB_349_75:
    cmp x22, x20
    cset x24, lt
    cmp x24, #0
    b.eq LBB_349_77
    b LBB_349_76
LBB_349_76:
    mov x0, x27
    mov x1, x22
    mov x24, x0
    mov x0, x21
    mov x1, x22
    mov x2, x24
    movz x24, #1
    add x24, x22, x24
    mov x22, x24
    b LBB_349_75
LBB_349_77:
    movz x19, #0
    mov x0, x27
    bl _heap_free
    mov x24, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_349_78
    b LBB_349_79
LBB_349_78:
    str x21, [fp, #-384]
    str x23, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    str x20, [fp, #-440]
    str x22, [fp, #-432]
    b LBB_349_1
LBB_349_79:
    str x24, [fp, #-376]
    str x23, [fp, #-424]
    ldr x9, [fp, #-328]
    str x9, [fp, #-416]
    ldr x9, [fp, #-312]
    str x9, [fp, #-408]
    str x20, [fp, #-400]
    str x22, [fp, #-392]
    b LBB_349_2
LBB_349_80:
    str x20, [fp, #-384]
    ldr x9, [fp, #-488]
    str x9, [fp, #-464]
    ldr x9, [fp, #-328]
    str x9, [fp, #-456]
    ldr x9, [fp, #-312]
    str x9, [fp, #-448]
    ldr x9, [fp, #-136]
    str x9, [fp, #-440]
    ldr x9, [fp, #-128]
    str x9, [fp, #-432]
    b LBB_349_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _heap_verify
.p2align 2
_heap_verify:
    ldr x9, [x28, #32760]
    add x9, x9, #880
    cmp sp, x9
    b.hi LBB_350_9999
    bl ___vir_stack_overflow
LBB_350_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #800
LBB_350_0:
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_350_3
    b LBB_350_4
LBB_350_1:
    movz x19, #0
    ldr x0, [fp, #-256]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_350_2:
    ldr x19, [fp, #-472]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_350_3:
    movz x20, #1
    str x20, [fp, #-256]
    ldr x9, [fp, #-792]
    str x9, [fp, #-328]
    ldr x9, [fp, #-784]
    str x9, [fp, #-320]
    ldr x9, [fp, #-776]
    str x9, [fp, #-312]
    ldr x9, [fp, #-768]
    str x9, [fp, #-304]
    ldr x9, [fp, #-760]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_4:
    movz x19, #0
    bl _get_fl_bitmap
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_350_6
    b LBB_350_7
LBB_350_5:
    b LBB_350_4
LBB_350_6:
    str x21, [fp, #-752]
    movz x27, #0
    ldr x9, [fp, #-784]
    str x9, [fp, #-368]
    ldr x9, [fp, #-776]
    str x9, [fp, #-360]
    ldr x9, [fp, #-768]
    str x9, [fp, #-352]
    ldr x9, [fp, #-760]
    str x9, [fp, #-344]
    b LBB_350_8
LBB_350_7:
    str x20, [fp, #-472]
    ldr x9, [fp, #-792]
    str x9, [fp, #-592]
    ldr x9, [fp, #-784]
    str x9, [fp, #-584]
    ldr x9, [fp, #-776]
    str x9, [fp, #-576]
    ldr x9, [fp, #-768]
    str x9, [fp, #-568]
    ldr x9, [fp, #-760]
    str x9, [fp, #-560]
    ldr x9, [fp, #-336]
    str x9, [fp, #-552]
    ldr x9, [fp, #-288]
    str x9, [fp, #-544]
    ldr x9, [fp, #-280]
    str x9, [fp, #-536]
    ldr x9, [fp, #-272]
    str x9, [fp, #-528]
    ldr x9, [fp, #-264]
    str x9, [fp, #-520]
    b LBB_350_2
LBB_350_8:
    movz x10, #28
    cmp x27, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_350_10
    b LBB_350_9
LBB_350_9:
    movz x19, #0
    mov x0, x27
    bl _get_sl_bitmap
    mov x26, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_350_11
    b LBB_350_12
LBB_350_10:
    movz x19, #0
    bl _tlsf_seg_count
    str x0, [fp, #-744]
    str x19, [fp, #-704]
    ldr x9, [fp, #-704]
    cmp x9, #0
    b.eq LBB_350_50
    b LBB_350_51
LBB_350_11:
    movz x20, #1
    lsl x20, x20, x27
    ldr x9, [fp, #-752]
    and x21, x9, x20
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    movz x21, #0
    cmp x26, x21
    cset x23, ne
    movz x21, #0
    cmp x20, x21
    cset x21, eq
    and x21, x23, x21
    cmp x21, #0
    b.ne LBB_350_13
    b LBB_350_14
LBB_350_12:
    str x22, [fp, #-472]
    str x27, [fp, #-592]
    ldr x9, [fp, #-368]
    str x9, [fp, #-584]
    ldr x9, [fp, #-360]
    str x9, [fp, #-576]
    ldr x9, [fp, #-352]
    str x9, [fp, #-568]
    ldr x9, [fp, #-344]
    str x9, [fp, #-560]
    ldr x9, [fp, #-336]
    str x9, [fp, #-552]
    ldr x9, [fp, #-288]
    str x9, [fp, #-544]
    ldr x9, [fp, #-280]
    str x9, [fp, #-536]
    ldr x9, [fp, #-272]
    str x9, [fp, #-528]
    ldr x9, [fp, #-264]
    str x9, [fp, #-520]
    b LBB_350_2
LBB_350_13:
    movz x21, #0
    str x21, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_14:
    movz x21, #0
    cmp x26, x21
    cset x22, eq
    movz x21, #1
    cmp x20, x21
    cset x21, eq
    and x21, x22, x21
    cmp x21, #0
    b.ne LBB_350_16
    b LBB_350_17
LBB_350_15:
    b LBB_350_14
LBB_350_16:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_17:
    movz x25, #0
    ldr x9, [fp, #-360]
    str x9, [fp, #-456]
    ldr x9, [fp, #-352]
    str x9, [fp, #-448]
    ldr x9, [fp, #-344]
    str x9, [fp, #-440]
    b LBB_350_19
LBB_350_18:
    b LBB_350_17
LBB_350_19:
    movz x10, #16
    cmp x25, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_350_21
    b LBB_350_20
LBB_350_20:
    movz x10, #16
    mul x20, x27, x10
    add x20, x20, x25
    str x20, [fp, #-168]
    movz x19, #0
    ldr x0, [fp, #-168]
    bl _get_bin_head
    mov x21, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_350_22
    b LBB_350_23
LBB_350_21:
    movz x20, #1
    add x20, x27, x20
    mov x27, x20
    str x25, [fp, #-368]
    ldr x9, [fp, #-456]
    str x9, [fp, #-360]
    ldr x9, [fp, #-448]
    str x9, [fp, #-352]
    ldr x9, [fp, #-440]
    str x9, [fp, #-344]
    b LBB_350_8
LBB_350_22:
    mov x20, x21
    movz x21, #1
    lsl x21, x21, x25
    and x22, x26, x21
    movz x21, #0
    cmp x22, x21
    cset x21, ne
    movz x22, #0
    cmp x20, x22
    cset x24, ne
    movz x22, #0
    cmp x21, x22
    cset x22, eq
    and x22, x24, x22
    cmp x22, #0
    b.ne LBB_350_24
    b LBB_350_25
LBB_350_23:
    str x23, [fp, #-472]
    str x27, [fp, #-592]
    str x25, [fp, #-584]
    ldr x9, [fp, #-456]
    str x9, [fp, #-576]
    ldr x9, [fp, #-448]
    str x9, [fp, #-568]
    ldr x9, [fp, #-440]
    str x9, [fp, #-560]
    ldr x9, [fp, #-336]
    str x9, [fp, #-552]
    ldr x9, [fp, #-288]
    str x9, [fp, #-544]
    ldr x9, [fp, #-280]
    str x9, [fp, #-536]
    ldr x9, [fp, #-272]
    str x9, [fp, #-528]
    ldr x9, [fp, #-264]
    str x9, [fp, #-520]
    b LBB_350_2
LBB_350_24:
    movz x22, #0
    str x22, [fp, #-256]
    str x27, [fp, #-328]
    str x25, [fp, #-320]
    ldr x9, [fp, #-456]
    str x9, [fp, #-312]
    ldr x9, [fp, #-448]
    str x9, [fp, #-304]
    ldr x9, [fp, #-440]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_25:
    movz x22, #0
    cmp x20, x22
    cset x23, eq
    movz x22, #1
    cmp x21, x22
    cset x22, eq
    and x22, x23, x22
    cmp x22, #0
    b.ne LBB_350_27
    b LBB_350_28
LBB_350_26:
    b LBB_350_25
LBB_350_27:
    movz x21, #0
    str x21, [fp, #-256]
    str x27, [fp, #-328]
    str x25, [fp, #-320]
    ldr x9, [fp, #-456]
    str x9, [fp, #-312]
    ldr x9, [fp, #-448]
    str x9, [fp, #-304]
    ldr x9, [fp, #-440]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_28:
    mov x24, x20
    movz x23, #0
    movz x22, #0
    b LBB_350_30
LBB_350_29:
    b LBB_350_28
LBB_350_30:
    movz x20, #0
    cmp x24, x20
    cset x20, ne
    cmp x20, #0
    b.eq LBB_350_32
    b LBB_350_31
LBB_350_31:
    movz x20, #0
    mov x0, x24
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-640]
    ldr x9, [fp, #-640]
    movz x10, #1
    and x21, x9, x10
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_350_33
    b LBB_350_34
LBB_350_32:
    movz x20, #1
    add x20, x25, x20
    mov x25, x20
    str x24, [fp, #-456]
    str x23, [fp, #-448]
    str x22, [fp, #-440]
    b LBB_350_19
LBB_350_33:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    str x25, [fp, #-320]
    str x24, [fp, #-312]
    str x23, [fp, #-304]
    str x22, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_34:
    movz x20, #16
    mov x0, x24
    mov x1, x20
    mov x20, x0
    cmp x20, x23
    cset x20, ne
    cmp x20, #0
    b.ne LBB_350_36
    b LBB_350_37
LBB_350_35:
    b LBB_350_34
LBB_350_36:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    str x25, [fp, #-320]
    str x24, [fp, #-312]
    str x23, [fp, #-304]
    str x22, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_37:
    movz x0, #15
    mov x20, x0
    ldr x9, [fp, #-640]
    and x21, x9, x20
    movz x10, #32
    cmp x21, x10
    cset x9, lt
    str x9, [fp, #-696]
    movz x20, #15
    and x9, x21, x20
    str x9, [fp, #-120]
    movz x20, #0
    ldr x9, [fp, #-120]
    cmp x9, x20
    cset x20, ne
    ldr x9, [fp, #-696]
    orr x20, x9, x20
    cmp x20, #0
    b.ne LBB_350_39
    b LBB_350_40
LBB_350_38:
    b LBB_350_37
LBB_350_39:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    str x25, [fp, #-320]
    str x24, [fp, #-312]
    str x23, [fp, #-304]
    str x22, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_40:
    movz x19, #0
    mov x0, x21
    bl _tlsf_mapping_bin
    mov x20, x0
    str x19, [fp, #-616]
    ldr x9, [fp, #-616]
    cmp x9, #0
    b.eq LBB_350_42
    b LBB_350_43
LBB_350_41:
    b LBB_350_40
LBB_350_42:
    ldr x10, [fp, #-168]
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_350_44
    b LBB_350_45
LBB_350_43:
    ldr x9, [fp, #-616]
    str x9, [fp, #-472]
    str x27, [fp, #-592]
    str x25, [fp, #-584]
    str x24, [fp, #-576]
    str x23, [fp, #-568]
    str x22, [fp, #-560]
    ldr x9, [fp, #-336]
    str x9, [fp, #-552]
    ldr x9, [fp, #-288]
    str x9, [fp, #-544]
    ldr x9, [fp, #-280]
    str x9, [fp, #-536]
    ldr x9, [fp, #-272]
    str x9, [fp, #-528]
    ldr x9, [fp, #-264]
    str x9, [fp, #-520]
    b LBB_350_2
LBB_350_44:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    str x25, [fp, #-320]
    str x24, [fp, #-312]
    str x23, [fp, #-304]
    str x22, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_45:
    str x24, [fp, #-632]
    movz x20, #24
    mov x0, x24
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-624]
    movz x20, #1
    add x21, x22, x20
    movz x20, #41248
    movk x20, #7, lsl #16
    cmp x21, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_350_47
    b LBB_350_48
LBB_350_46:
    b LBB_350_45
LBB_350_47:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    str x25, [fp, #-320]
    ldr x9, [fp, #-624]
    str x9, [fp, #-312]
    ldr x9, [fp, #-632]
    str x9, [fp, #-304]
    str x21, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_48:
    ldr x24, [fp, #-624]
    ldr x23, [fp, #-632]
    mov x22, x21
    b LBB_350_30
LBB_350_49:
    b LBB_350_48
LBB_350_50:
    ldr x9, [fp, #-744]
    str x9, [fp, #-160]
    movz x20, #0
    ldr x9, [fp, #-160]
    cmp x9, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_350_52
    b LBB_350_53
LBB_350_51:
    ldr x9, [fp, #-704]
    str x9, [fp, #-472]
    str x27, [fp, #-592]
    ldr x9, [fp, #-368]
    str x9, [fp, #-584]
    ldr x9, [fp, #-360]
    str x9, [fp, #-576]
    ldr x9, [fp, #-352]
    str x9, [fp, #-568]
    ldr x9, [fp, #-344]
    str x9, [fp, #-560]
    ldr x9, [fp, #-336]
    str x9, [fp, #-552]
    ldr x9, [fp, #-288]
    str x9, [fp, #-544]
    ldr x9, [fp, #-280]
    str x9, [fp, #-536]
    ldr x9, [fp, #-272]
    str x9, [fp, #-528]
    ldr x9, [fp, #-264]
    str x9, [fp, #-520]
    b LBB_350_2
LBB_350_52:
    movz x26, #0
    ldr x9, [fp, #-288]
    str x9, [fp, #-432]
    ldr x9, [fp, #-280]
    str x9, [fp, #-424]
    ldr x9, [fp, #-272]
    str x9, [fp, #-416]
    ldr x9, [fp, #-264]
    str x9, [fp, #-408]
    b LBB_350_55
LBB_350_53:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #0
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_350_87
    ldr x9, [fp, #-400]
    str x9, [fp, #-736]
    ldr x9, [fp, #-392]
    str x9, [fp, #-728]
    ldr x9, [fp, #-384]
    str x9, [fp, #-720]
    ldr x9, [fp, #-376]
    str x9, [fp, #-712]
    b LBB_350_88
LBB_350_54:
    movz x20, #1
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    b LBB_350_1
LBB_350_55:
    ldr x10, [fp, #-160]
    cmp x26, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_350_57
    b LBB_350_56
LBB_350_56:
    movz x19, #0
    mov x0, x26
    bl _tlsf_seg_base
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_350_58
    b LBB_350_59
LBB_350_57:
    str x26, [fp, #-248]
    ldr x9, [fp, #-432]
    str x9, [fp, #-240]
    ldr x9, [fp, #-424]
    str x9, [fp, #-232]
    ldr x9, [fp, #-416]
    str x9, [fp, #-224]
    ldr x9, [fp, #-408]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_54
LBB_350_58:
    movz x19, #0
    mov x0, x26
    bl _tlsf_seg_size
    mov x22, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_350_60
    b LBB_350_61
LBB_350_59:
    str x20, [fp, #-472]
    str x27, [fp, #-592]
    ldr x9, [fp, #-368]
    str x9, [fp, #-584]
    ldr x9, [fp, #-360]
    str x9, [fp, #-576]
    ldr x9, [fp, #-352]
    str x9, [fp, #-568]
    ldr x9, [fp, #-344]
    str x9, [fp, #-560]
    str x26, [fp, #-552]
    ldr x9, [fp, #-432]
    str x9, [fp, #-544]
    ldr x9, [fp, #-424]
    str x9, [fp, #-536]
    ldr x9, [fp, #-416]
    str x9, [fp, #-528]
    ldr x9, [fp, #-408]
    str x9, [fp, #-520]
    b LBB_350_2
LBB_350_60:
    mov x20, x22
    movz x22, #0
    cmp x21, x22
    cset x24, ne
    movz x22, #0
    cmp x20, x22
    cset x22, gt
    and x22, x24, x22
    cmp x22, #0
    b.ne LBB_350_62
    ldr x9, [fp, #-432]
    str x9, [fp, #-688]
    ldr x9, [fp, #-424]
    str x9, [fp, #-680]
    ldr x9, [fp, #-416]
    str x9, [fp, #-672]
    ldr x9, [fp, #-408]
    str x9, [fp, #-664]
    b LBB_350_63
LBB_350_61:
    str x23, [fp, #-472]
    str x27, [fp, #-592]
    ldr x9, [fp, #-368]
    str x9, [fp, #-584]
    ldr x9, [fp, #-360]
    str x9, [fp, #-576]
    ldr x9, [fp, #-352]
    str x9, [fp, #-568]
    ldr x9, [fp, #-344]
    str x9, [fp, #-560]
    str x26, [fp, #-552]
    ldr x9, [fp, #-432]
    str x9, [fp, #-544]
    ldr x9, [fp, #-424]
    str x9, [fp, #-536]
    ldr x9, [fp, #-416]
    str x9, [fp, #-528]
    ldr x9, [fp, #-408]
    str x9, [fp, #-520]
    b LBB_350_2
LBB_350_62:
    mov x25, x21
    add x24, x21, x20
    movz x23, #0
    movz x20, #0
    str x20, [fp, #-176]
    movz x22, #0
    b LBB_350_64
LBB_350_63:
    movz x20, #1
    add x20, x26, x20
    mov x26, x20
    ldr x9, [fp, #-688]
    str x9, [fp, #-432]
    ldr x9, [fp, #-680]
    str x9, [fp, #-424]
    ldr x9, [fp, #-672]
    str x9, [fp, #-416]
    ldr x9, [fp, #-664]
    str x9, [fp, #-408]
    b LBB_350_55
LBB_350_64:
    cmp x25, x24
    cset x20, lt
    cmp x20, #0
    b.eq LBB_350_66
    b LBB_350_65
LBB_350_65:
    movz x20, #0
    mov x0, x25
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-608]
    movz x0, #15
    mov x20, x0
    ldr x9, [fp, #-608]
    and x21, x9, x20
    ldr x9, [fp, #-608]
    movz x10, #2
    and x9, x9, x10
    str x9, [fp, #-112]
    movz x20, #0
    ldr x9, [fp, #-112]
    cmp x9, x20
    cset x20, ne
    str x20, [fp, #-152]
    movz x20, #0
    cmp x23, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_350_67
    b LBB_350_68
LBB_350_66:
    str x25, [fp, #-688]
    str x23, [fp, #-680]
    ldr x9, [fp, #-176]
    str x9, [fp, #-672]
    str x22, [fp, #-664]
    b LBB_350_63
LBB_350_67:
    movz x20, #0
    ldr x9, [fp, #-176]
    cmp x9, x20
    cset x20, ne
    ldr x9, [fp, #-152]
    cmp x9, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_350_69
    b LBB_350_70
LBB_350_68:
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_350_75
    b LBB_350_76
LBB_350_69:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    str x26, [fp, #-248]
    str x25, [fp, #-240]
    str x23, [fp, #-232]
    ldr x9, [fp, #-176]
    str x9, [fp, #-224]
    str x22, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_70:
    movz x20, #8
    mov x0, x25
    mov x1, x20
    mov x20, x0
    cmp x20, x23
    cset x20, ne
    cmp x20, #0
    b.ne LBB_350_72
    b LBB_350_73
LBB_350_71:
    b LBB_350_70
LBB_350_72:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    str x26, [fp, #-248]
    str x25, [fp, #-240]
    str x23, [fp, #-232]
    ldr x9, [fp, #-176]
    str x9, [fp, #-224]
    str x22, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_73:
    b LBB_350_68
LBB_350_74:
    b LBB_350_73
LBB_350_75:
    str x24, [fp, #-512]
    str x23, [fp, #-504]
    ldr x9, [fp, #-176]
    str x9, [fp, #-496]
    b LBB_350_77
LBB_350_76:
    movz x10, #32
    cmp x21, x10
    cset x9, lt
    str x9, [fp, #-656]
    movz x20, #15
    and x9, x21, x20
    str x9, [fp, #-104]
    movz x20, #0
    ldr x9, [fp, #-104]
    cmp x9, x20
    cset x20, ne
    ldr x9, [fp, #-656]
    orr x20, x9, x20
    cmp x20, #0
    b.ne LBB_350_78
    b LBB_350_79
LBB_350_77:
    movz x20, #1
    add x20, x22, x20
    str x20, [fp, #-136]
    movz x20, #41248
    movk x20, #7, lsl #16
    ldr x9, [fp, #-136]
    cmp x9, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_350_84
    b LBB_350_85
LBB_350_78:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    str x26, [fp, #-248]
    str x25, [fp, #-240]
    str x23, [fp, #-232]
    ldr x9, [fp, #-176]
    str x9, [fp, #-224]
    str x22, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_79:
    add x20, x25, x21
    cmp x20, x24
    cset x20, gt
    cmp x20, #0
    b.ne LBB_350_81
    b LBB_350_82
LBB_350_80:
    b LBB_350_79
LBB_350_81:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    str x26, [fp, #-248]
    str x25, [fp, #-240]
    str x23, [fp, #-232]
    ldr x9, [fp, #-176]
    str x9, [fp, #-224]
    str x22, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_82:
    str x21, [fp, #-504]
    ldr x9, [fp, #-608]
    movz x10, #1
    and x20, x9, x10
    str x20, [fp, #-496]
    add x20, x25, x21
    str x20, [fp, #-512]
    b LBB_350_77
LBB_350_83:
    b LBB_350_82
LBB_350_84:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    str x26, [fp, #-248]
    ldr x9, [fp, #-512]
    str x9, [fp, #-240]
    ldr x9, [fp, #-504]
    str x9, [fp, #-232]
    ldr x9, [fp, #-496]
    str x9, [fp, #-224]
    ldr x9, [fp, #-136]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_85:
    ldr x25, [fp, #-512]
    ldr x23, [fp, #-504]
    ldr x9, [fp, #-496]
    str x9, [fp, #-176]
    ldr x22, [fp, #-136]
    b LBB_350_64
LBB_350_86:
    b LBB_350_85
LBB_350_87:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #0
    ldr x26, [x20]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x20, [x9]
    add x20, x20, #0
    ldr x20, [x20]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x21, [x9]
    add x21, x21, #8
    ldr x21, [x21]
    add x25, x20, x21
    movz x24, #0
    movz x23, #0
    movz x22, #0
    b LBB_350_89
LBB_350_88:
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-736]
    str x9, [fp, #-208]
    ldr x9, [fp, #-728]
    str x9, [fp, #-200]
    ldr x9, [fp, #-720]
    str x9, [fp, #-192]
    ldr x9, [fp, #-712]
    str x9, [fp, #-184]
    b LBB_350_54
LBB_350_89:
    cmp x26, x25
    cset x20, lt
    cmp x20, #0
    b.eq LBB_350_91
    b LBB_350_90
LBB_350_90:
    movz x20, #0
    mov x0, x26
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-600]
    movz x0, #15
    mov x20, x0
    ldr x9, [fp, #-600]
    and x21, x9, x20
    ldr x9, [fp, #-600]
    movz x10, #2
    and x9, x9, x10
    str x9, [fp, #-96]
    movz x20, #0
    ldr x9, [fp, #-96]
    cmp x9, x20
    cset x20, ne
    str x20, [fp, #-144]
    movz x20, #0
    cmp x24, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_350_92
    b LBB_350_93
LBB_350_91:
    str x26, [fp, #-736]
    str x24, [fp, #-728]
    str x23, [fp, #-720]
    str x22, [fp, #-712]
    b LBB_350_88
LBB_350_92:
    movz x20, #0
    cmp x23, x20
    cset x20, ne
    ldr x9, [fp, #-144]
    cmp x9, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_350_94
    b LBB_350_95
LBB_350_93:
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_350_100
    b LBB_350_101
LBB_350_94:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    str x26, [fp, #-208]
    str x24, [fp, #-200]
    str x23, [fp, #-192]
    str x22, [fp, #-184]
    b LBB_350_1
LBB_350_95:
    movz x20, #8
    mov x0, x26
    mov x1, x20
    mov x20, x0
    cmp x20, x24
    cset x20, ne
    cmp x20, #0
    b.ne LBB_350_97
    b LBB_350_98
LBB_350_96:
    b LBB_350_95
LBB_350_97:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    str x26, [fp, #-208]
    str x24, [fp, #-200]
    str x23, [fp, #-192]
    str x22, [fp, #-184]
    b LBB_350_1
LBB_350_98:
    b LBB_350_93
LBB_350_99:
    b LBB_350_98
LBB_350_100:
    str x25, [fp, #-488]
    str x24, [fp, #-480]
    str x23, [fp, #-464]
    b LBB_350_102
LBB_350_101:
    movz x10, #32
    cmp x21, x10
    cset x9, lt
    str x9, [fp, #-648]
    movz x20, #15
    and x9, x21, x20
    str x9, [fp, #-88]
    movz x20, #0
    ldr x9, [fp, #-88]
    cmp x9, x20
    cset x20, ne
    ldr x9, [fp, #-648]
    orr x20, x9, x20
    cmp x20, #0
    b.ne LBB_350_103
    b LBB_350_104
LBB_350_102:
    movz x20, #1
    add x20, x22, x20
    str x20, [fp, #-128]
    movz x20, #41248
    movk x20, #7, lsl #16
    ldr x9, [fp, #-128]
    cmp x9, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_350_109
    b LBB_350_110
LBB_350_103:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    str x26, [fp, #-208]
    str x24, [fp, #-200]
    str x23, [fp, #-192]
    str x22, [fp, #-184]
    b LBB_350_1
LBB_350_104:
    add x20, x26, x21
    cmp x20, x25
    cset x20, gt
    cmp x20, #0
    b.ne LBB_350_106
    b LBB_350_107
LBB_350_105:
    b LBB_350_104
LBB_350_106:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    str x26, [fp, #-208]
    str x24, [fp, #-200]
    str x23, [fp, #-192]
    str x22, [fp, #-184]
    b LBB_350_1
LBB_350_107:
    str x21, [fp, #-480]
    ldr x9, [fp, #-600]
    movz x10, #1
    and x20, x9, x10
    str x20, [fp, #-464]
    add x20, x26, x21
    str x20, [fp, #-488]
    b LBB_350_102
LBB_350_108:
    b LBB_350_107
LBB_350_109:
    movz x20, #0
    str x20, [fp, #-256]
    str x27, [fp, #-328]
    ldr x9, [fp, #-368]
    str x9, [fp, #-320]
    ldr x9, [fp, #-360]
    str x9, [fp, #-312]
    ldr x9, [fp, #-352]
    str x9, [fp, #-304]
    ldr x9, [fp, #-344]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-488]
    str x9, [fp, #-208]
    ldr x9, [fp, #-480]
    str x9, [fp, #-200]
    ldr x9, [fp, #-464]
    str x9, [fp, #-192]
    ldr x9, [fp, #-128]
    str x9, [fp, #-184]
    b LBB_350_1
LBB_350_110:
    ldr x26, [fp, #-488]
    ldr x24, [fp, #-480]
    ldr x23, [fp, #-464]
    ldr x22, [fp, #-128]
    b LBB_350_89
LBB_350_111:
    b LBB_350_110
LBB_350_112:
    str x20, [fp, #-256]
    ldr x9, [fp, #-792]
    str x9, [fp, #-328]
    ldr x9, [fp, #-784]
    str x9, [fp, #-320]
    ldr x9, [fp, #-776]
    str x9, [fp, #-312]
    ldr x9, [fp, #-768]
    str x9, [fp, #-304]
    ldr x9, [fp, #-760]
    str x9, [fp, #-296]
    ldr x9, [fp, #-336]
    str x9, [fp, #-248]
    ldr x9, [fp, #-288]
    str x9, [fp, #-240]
    ldr x9, [fp, #-280]
    str x9, [fp, #-232]
    ldr x9, [fp, #-272]
    str x9, [fp, #-224]
    ldr x9, [fp, #-264]
    str x9, [fp, #-216]
    ldr x9, [fp, #-400]
    str x9, [fp, #-208]
    ldr x9, [fp, #-392]
    str x9, [fp, #-200]
    ldr x9, [fp, #-384]
    str x9, [fp, #-192]
    ldr x9, [fp, #-376]
    str x9, [fp, #-184]
    b LBB_350_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _heap_destroy
.p2align 2
_heap_destroy:
    ldr x9, [x28, #32760]
    add x9, x9, #240
    cmp sp, x9
    b.hi LBB_351_9999
    bl ___vir_stack_overflow
LBB_351_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #160
LBB_351_0:
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_351_3
    b LBB_351_4
LBB_351_1:
    movz x19, #0
    ldr x0, [fp, #-128]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_351_2:
    mov x19, x27
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_351_3:
    movz x20, #0
    str x20, [fp, #-128]
    ldr x9, [fp, #-152]
    str x9, [fp, #-144]
    ldr x9, [fp, #-112]
    str x9, [fp, #-136]
    b LBB_351_1
LBB_351_4:
    movz x19, #0
    bl _tlsf_seg_count
    mov x22, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_351_6
    b LBB_351_7
LBB_351_5:
    b LBB_351_4
LBB_351_6:
    movz x26, #0
    b LBB_351_8
LBB_351_7:
    mov x27, x20
    ldr x9, [fp, #-152]
    str x9, [fp, #-96]
    ldr x9, [fp, #-112]
    str x9, [fp, #-88]
    b LBB_351_2
LBB_351_8:
    cmp x26, x22
    cset x20, lt
    cmp x20, #0
    b.eq LBB_351_10
    b LBB_351_9
LBB_351_9:
    movz x19, #0
    mov x0, x26
    bl _tlsf_seg_base
    mov x21, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_351_11
    b LBB_351_12
LBB_351_10:
    movz x19, #0
    bl _tlsf_direct_count
    str x0, [fp, #-120]
    str x19, [fp, #-104]
    ldr x9, [fp, #-104]
    cmp x9, #0
    b.eq LBB_351_19
    b LBB_351_20
LBB_351_11:
    movz x19, #0
    mov x0, x26
    bl _tlsf_seg_size
    mov x20, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_351_13
    b LBB_351_14
LBB_351_12:
    mov x27, x23
    str x26, [fp, #-96]
    ldr x9, [fp, #-112]
    str x9, [fp, #-88]
    b LBB_351_2
LBB_351_13:
    movz x23, #0
    cmp x21, x23
    cset x25, ne
    movz x23, #0
    cmp x20, x23
    cset x23, gt
    and x23, x25, x23
    cmp x23, #0
    b.ne LBB_351_15
    b LBB_351_16
LBB_351_14:
    mov x27, x24
    str x26, [fp, #-96]
    ldr x9, [fp, #-112]
    str x9, [fp, #-88]
    b LBB_351_2
LBB_351_15:
    movz x19, #0
    mov x0, x21
    mov x1, x20
    bl _page_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_351_17
    b LBB_351_18
LBB_351_16:
    movz x21, #1
    add x21, x26, x21
    mov x26, x21
    b LBB_351_8
LBB_351_17:
    b LBB_351_16
LBB_351_18:
    mov x27, x20
    str x26, [fp, #-96]
    ldr x9, [fp, #-112]
    str x9, [fp, #-88]
    b LBB_351_2
LBB_351_19:
    ldr x25, [fp, #-120]
    movz x24, #0
    b LBB_351_21
LBB_351_20:
    ldr x27, [fp, #-104]
    str x26, [fp, #-96]
    ldr x9, [fp, #-112]
    str x9, [fp, #-88]
    b LBB_351_2
LBB_351_21:
    cmp x24, x25
    cset x20, lt
    cmp x20, #0
    b.eq LBB_351_23
    b LBB_351_22
LBB_351_22:
    movz x20, #36624
    movz x21, #16
    mul x21, x24, x21
    add x20, x20, x21
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x21, [x9]
    mov x0, x21
    mov x1, x20
    mov x23, x0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x21, #8
    add x20, x20, x21
    mov x0, x22
    mov x1, x20
    mov x22, x0
    movz x20, #0
    cmp x23, x20
    cset x21, ne
    movz x20, #0
    cmp x22, x20
    cset x20, gt
    and x20, x21, x20
    cmp x20, #0
    b.ne LBB_351_24
    b LBB_351_25
LBB_351_23:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_351_28
    b LBB_351_29
LBB_351_24:
    movz x19, #0
    mov x0, x23
    mov x1, x22
    bl _vm_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_351_26
    b LBB_351_27
LBB_351_25:
    movz x21, #1
    add x21, x24, x21
    mov x24, x21
    b LBB_351_21
LBB_351_26:
    b LBB_351_25
LBB_351_27:
    mov x27, x20
    str x26, [fp, #-96]
    str x24, [fp, #-88]
    b LBB_351_2
LBB_351_28:
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    ldr x22, [x9]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #32
    ldr x21, [x9]
    movz x20, #16
    mul x20, x21, x20
    movz x19, #0
    mov x0, x22
    mov x1, x20
    bl _page_free
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_351_30
    b LBB_351_31
LBB_351_29:
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #24
    str x20, [x9]
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #32
    str x20, [x9]
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    ldr x22, [x9]
    movz x20, #0
    movk x20, #1, lsl #16
    movz x19, #0
    mov x0, x22
    mov x1, x20
    bl _page_free
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_351_32
    b LBB_351_33
LBB_351_30:
    b LBB_351_29
LBB_351_31:
    mov x27, x21
    str x26, [fp, #-96]
    str x24, [fp, #-88]
    b LBB_351_2
LBB_351_32:
    movz x21, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #16
    str x21, [x9]
    movz x21, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x22, [x9]
    add x22, x22, #0
    str x21, [x22]
    movz x21, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x22, [x9]
    add x22, x22, #8
    str x21, [x22]
    movz x21, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x22, [x9]
    add x22, x22, #24
    str x21, [x22]
    movz x21, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #8
    ldr x22, [x9]
    add x22, x22, #32
    str x21, [x22]
    movz x21, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #48
    str x21, [x9]
    movz x21, #1
    str x21, [fp, #-128]
    str x26, [fp, #-144]
    str x24, [fp, #-136]
    b LBB_351_1
LBB_351_33:
    mov x27, x20
    str x26, [fp, #-96]
    str x24, [fp, #-88]
    b LBB_351_2
LBB_351_34:
    str x20, [fp, #-128]
    ldr x9, [fp, #-152]
    str x9, [fp, #-144]
    ldr x9, [fp, #-112]
    str x9, [fp, #-136]
    b LBB_351_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _vir_alloc
.p2align 2
_vir_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_353_9999
    bl ___vir_stack_overflow
LBB_353_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_353_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #48
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_353_3
    b LBB_353_4
LBB_353_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_353_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_353_3:
    movz x23, #4
    movz x9, #0
    movk x9, #16, lsl #16
    mul x23, x9, x23
    movz x19, #0
    mov x0, x23
    bl _heap_init
    mov x23, x0
    mov x26, x19
    cmp x26, #0
    b.eq LBB_353_5
    b LBB_353_6
LBB_353_4:
    movz x19, #0
    mov x0, x22
    bl _heap_alloc
    mov x24, x0
    mov x23, x19
    cmp x23, #0
    b.eq LBB_353_7
    b LBB_353_8
LBB_353_5:
    movz x25, #1
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #48
    str x25, [x9]
    b LBB_353_4
LBB_353_6:
    mov x20, x26
    b LBB_353_2
LBB_353_7:
    mov x21, x24
    b LBB_353_1
LBB_353_8:
    mov x20, x23
    b LBB_353_2
LBB_353_9:
    b LBB_353_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _vir_free
.p2align 2
_vir_free:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_354_9999
    bl ___vir_stack_overflow
LBB_354_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_354_0:
    mov x21, x0
    movz x22, #0
    movz x20, #0
    movz x19, #0
    mov x0, x21
    bl _heap_free
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_354_3
    b LBB_354_4
LBB_354_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_354_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_354_3:
    b LBB_354_1
LBB_354_4:
    mov x20, x21
    b LBB_354_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _vir_realloc
.p2align 2
_vir_realloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_355_9999
    bl ___vir_stack_overflow
LBB_355_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_355_0:
    mov x23, x0
    mov x22, x1
    movz x20, #0
    movz x20, #0
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #48
    ldr x21, [x9]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_355_3
    b LBB_355_4
LBB_355_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_355_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_355_3:
    movz x24, #4
    movz x9, #0
    movk x9, #16, lsl #16
    mul x24, x9, x24
    movz x19, #0
    mov x0, x24
    bl _heap_init
    mov x24, x0
    mov x27, x19
    cmp x27, #0
    b.eq LBB_355_5
    b LBB_355_6
LBB_355_4:
    movz x19, #0
    mov x0, x23
    mov x1, x22
    bl _heap_realloc
    mov x25, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_355_7
    b LBB_355_8
LBB_355_5:
    movz x26, #1
    adrp x9, _vir_globals@PAGE
    add x9, x9, _vir_globals@PAGEOFF
    add x9, x9, #48
    str x26, [x9]
    b LBB_355_4
LBB_355_6:
    mov x20, x27
    b LBB_355_2
LBB_355_7:
    mov x21, x25
    b LBB_355_1
LBB_355_8:
    mov x20, x24
    b LBB_355_2
LBB_355_9:
    b LBB_355_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _alloc
.p2align 2
_alloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_356_9999
    bl ___vir_stack_overflow
LBB_356_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_356_0:
    mov x21, x0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    mov x0, x21
    bl _vir_alloc
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_356_3
    b LBB_356_4
LBB_356_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_356_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_356_3:
    mov x21, x23
    b LBB_356_1
LBB_356_4:
    mov x20, x22
    b LBB_356_2
LBB_356_5:
    b LBB_356_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _free
.p2align 2
_free:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_357_9999
    bl ___vir_stack_overflow
LBB_357_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_357_0:
    mov x21, x0
    movz x22, #0
    movz x20, #0
    movz x19, #0
    mov x0, x21
    bl _vir_free
    mov x20, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_357_3
    b LBB_357_4
LBB_357_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_357_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_357_3:
    b LBB_357_1
LBB_357_4:
    mov x20, x21
    b LBB_357_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _realloc
.p2align 2
_realloc:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_358_9999
    bl ___vir_stack_overflow
LBB_358_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_358_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x19, #0
    mov x0, x22
    mov x1, x21
    bl _vir_realloc
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_358_3
    b LBB_358_4
LBB_358_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_358_2:
    mov x19, x20
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_358_3:
    mov x21, x23
    b LBB_358_1
LBB_358_4:
    mov x20, x22
    b LBB_358_2
LBB_358_5:
    b LBB_358_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _alloc_zeroed
.p2align 2
_alloc_zeroed:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_359_9999
    bl ___vir_stack_overflow
LBB_359_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_359_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    movz x19, #0
    mov x0, x22
    bl _vir_alloc
    mov x20, x0
    mov x25, x19
    cmp x25, #0
    b.eq LBB_359_3
    b LBB_359_4
LBB_359_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_359_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_359_3:
    movz x26, #0
    cmp x20, x26
    cset x26, ne
    cmp x26, #0
    b.ne LBB_359_5
    b LBB_359_6
LBB_359_4:
    mov x24, x25
    b LBB_359_2
LBB_359_5:
    movz x24, #0
    b LBB_359_7
LBB_359_6:
    mov x21, x20
    b LBB_359_1
LBB_359_7:
    cmp x24, x22
    cset x25, lt
    cmp x25, #0
    b.eq LBB_359_9
    b LBB_359_8
LBB_359_8:
    movz x25, #0
    mov x0, x20
    mov x1, x24
    mov x2, x25
    movz x25, #1
    add x25, x24, x25
    mov x24, x25
    b LBB_359_7
LBB_359_9:
    mov x23, x24
    b LBB_359_6
LBB_359_10:
    b LBB_359_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _rt_promote_graph
.p2align 2
_rt_promote_graph:
    ldr x9, [x28, #32760]
    add x9, x9, #288
    cmp sp, x9
    b.hi LBB_360_9999
    bl ___vir_stack_overflow
LBB_360_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #208
LBB_360_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    movz x20, #0
    movz x20, #0
    movz x20, #0
    movk x20, #1, lsl #16
    cmp x27, x20
    cset x20, lt
    cmp x20, #0
    b.ne LBB_360_3
    b LBB_360_4
LBB_360_1:
    movz x19, #0
    ldr x0, [fp, #-112]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_360_2:
    ldr x19, [fp, #-192]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_360_3:
    str x27, [fp, #-112]
    ldr x9, [fp, #-184]
    str x9, [fp, #-152]
    ldr x9, [fp, #-176]
    str x9, [fp, #-144]
    ldr x9, [fp, #-160]
    str x9, [fp, #-136]
    ldr x9, [fp, #-168]
    str x9, [fp, #-128]
    b LBB_360_1
LBB_360_4:
    movz x20, #0
    cmp x26, x20
    cset x21, le
    cmp x25, x26
    cset x20, le
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_360_6
    b LBB_360_7
LBB_360_5:
    b LBB_360_4
LBB_360_6:
    str x27, [fp, #-112]
    ldr x9, [fp, #-184]
    str x9, [fp, #-152]
    ldr x9, [fp, #-176]
    str x9, [fp, #-144]
    ldr x9, [fp, #-160]
    str x9, [fp, #-136]
    ldr x9, [fp, #-168]
    str x9, [fp, #-128]
    b LBB_360_1
LBB_360_7:
    cmp x27, x26
    cset x21, lt
    cmp x27, x25
    cset x20, ge
    orr x20, x21, x20
    cmp x20, #0
    b.ne LBB_360_9
    b LBB_360_10
LBB_360_8:
    b LBB_360_7
LBB_360_9:
    str x27, [fp, #-112]
    ldr x9, [fp, #-184]
    str x9, [fp, #-152]
    ldr x9, [fp, #-176]
    str x9, [fp, #-144]
    ldr x9, [fp, #-160]
    str x9, [fp, #-136]
    ldr x9, [fp, #-168]
    str x9, [fp, #-128]
    b LBB_360_1
LBB_360_10:
    movz x20, #16
    sub x20, x27, x20
    str x20, [fp, #-96]
    movz x20, #8
    ldr x0, [fp, #-96]
    mov x1, x20
    mov x22, x0
    movz x21, #0
    movz x20, #1
    sub x20, x21, x20
    cmp x22, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_360_12
    b LBB_360_13
LBB_360_11:
    b LBB_360_10
LBB_360_12:
    movz x20, #0
    ldr x0, [fp, #-96]
    mov x1, x20
    mov x20, x0
    str x20, [fp, #-112]
    ldr x9, [fp, #-184]
    str x9, [fp, #-152]
    ldr x9, [fp, #-176]
    str x9, [fp, #-144]
    ldr x9, [fp, #-160]
    str x9, [fp, #-136]
    ldr x9, [fp, #-168]
    str x9, [fp, #-128]
    b LBB_360_1
LBB_360_13:
    movz x20, #0
    ldr x0, [fp, #-96]
    mov x1, x20
    mov x23, x0
    movz x20, #0
    movz x20, #16
    cmp x23, x20
    cset x20, ge
    movz x21, #0
    movk x21, #1024, lsl #16
    cmp x23, x21
    cset x21, le
    and x22, x20, x21
    movz x20, #15
    and x21, x23, x20
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    and x20, x22, x20
    cmp x20, #0
    b.ne LBB_360_15
    b LBB_360_16
LBB_360_14:
    b LBB_360_13
LBB_360_15:
    movz x20, #16
    sub x24, x23, x20
    b LBB_360_17
LBB_360_16:
    movz x20, #0
    mov x0, x27
    mov x1, x20
    mov x22, x0
    movz x20, #0
    cmp x22, x20
    cset x20, ge
    movz x21, #0
    movk x21, #128, lsl #16
    cmp x22, x21
    cset x21, lt
    and x20, x20, x21
    cmp x20, #0
    b.ne LBB_360_18
    b LBB_360_19
LBB_360_17:
    movz x20, #80
    mov x0, x26
    mov x1, x20
    mov x21, x0
    movz x20, #0
    cmp x21, x20
    cset x20, le
    cmp x20, #0
    b.ne LBB_360_21
    b LBB_360_22
LBB_360_18:
    movz x20, #16
    movz x23, #8
    mul x22, x22, x23
    add x22, x20, x22
    movz x20, #15
    add x22, x22, x20
    movz x20, #0
    movz x23, #16
    sub x20, x20, x23
    and x20, x22, x20
    mov x24, x20
    b LBB_360_20
LBB_360_19:
    movz x20, #32
    mov x24, x20
    b LBB_360_20
LBB_360_20:
    b LBB_360_17
LBB_360_21:
    movz x20, #24
    mov x0, x26
    mov x1, x20
    mov x20, x0
    mov x21, x20
    b LBB_360_22
LBB_360_22:
    movz x20, #16
    add x20, x24, x20
    sub x23, x21, x20
    movz x22, #0
    movz x21, #16
    sub x21, x22, x21
    and x23, x23, x21
    movz x21, #80
    mov x0, x26
    mov x1, x21
    mov x2, x23
    movz x21, #0
    mov x0, x23
    mov x1, x21
    mov x2, x20
    movz x21, #8
    movz x20, #1
    mov x0, x23
    mov x1, x21
    mov x2, x20
    movz x20, #16
    add x20, x23, x20
    str x20, [fp, #-88]
    movz x20, #32
    cmp x24, x20
    cset x20, ge
    cmp x20, #0
    b.ne LBB_360_23
    b LBB_360_24
LBB_360_23:
    ldr x0, [fp, #-88]
    mov x1, x27
    mov x2, x24
    mov x20, x0
    ldr x9, [fp, #-160]
    str x9, [fp, #-120]
    b LBB_360_25
LBB_360_24:
    movz x22, #0
    b LBB_360_26
LBB_360_25:
    movz x9, #8
    str x9, [fp, #-104]
    movz x20, #0
    movz x21, #1
    sub x20, x20, x21
    ldr x0, [fp, #-96]
    ldr x1, [fp, #-104]
    mov x2, x20
    movz x20, #0
    ldr x0, [fp, #-96]
    mov x1, x20
    ldr x2, [fp, #-88]
    movz x21, #0
    b LBB_360_29
LBB_360_26:
    cmp x22, x24
    cset x20, lt
    cmp x20, #0
    b.eq LBB_360_28
    b LBB_360_27
LBB_360_27:
    mov x0, x27
    mov x1, x22
    mov x20, x0
    ldr x0, [fp, #-88]
    mov x1, x22
    mov x2, x20
    movz x20, #8
    add x20, x22, x20
    mov x22, x20
    b LBB_360_26
LBB_360_28:
    str x22, [fp, #-120]
    b LBB_360_25
LBB_360_29:
    cmp x21, x24
    cset x20, lt
    cmp x20, #0
    b.eq LBB_360_31
    b LBB_360_30
LBB_360_30:
    ldr x0, [fp, #-88]
    mov x1, x21
    mov x22, x0
    movz x20, #0
    movk x20, #1, lsl #16
    cmp x22, x20
    cset x27, ge
    cmp x22, x26
    cset x20, ge
    and x27, x27, x20
    cmp x22, x25
    cset x20, lt
    and x20, x27, x20
    cmp x20, #0
    b.ne LBB_360_32
    b LBB_360_33
LBB_360_31:
    ldr x9, [fp, #-88]
    str x9, [fp, #-112]
    str x24, [fp, #-152]
    str x23, [fp, #-144]
    ldr x9, [fp, #-120]
    str x9, [fp, #-136]
    str x21, [fp, #-128]
    b LBB_360_1
LBB_360_32:
    movz x19, #0
    mov x0, x22
    mov x1, x26
    mov x2, x25
    bl _rt_promote_graph
    mov x27, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_360_34
    b LBB_360_35
LBB_360_33:
    movz x22, #8
    add x22, x21, x22
    mov x21, x22
    b LBB_360_29
LBB_360_34:
    ldr x0, [fp, #-88]
    mov x1, x21
    mov x2, x27
    b LBB_360_33
LBB_360_35:
    str x20, [fp, #-192]
    b LBB_360_2
LBB_360_36:
    str x20, [fp, #-112]
    ldr x9, [fp, #-184]
    str x9, [fp, #-152]
    ldr x9, [fp, #-176]
    str x9, [fp, #-144]
    ldr x9, [fp, #-160]
    str x9, [fp, #-136]
    ldr x9, [fp, #-168]
    str x9, [fp, #-128]
    b LBB_360_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80RequiredRowBytes
.p2align 2
_q80RequiredRowBytes:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_401_9999
    bl ___vir_stack_overflow
LBB_401_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_401_0:
    mov x22, x0
    movz x20, #0
    movz x20, #0
    movz x20, #0
    cmp x22, x20
    cset x20, le
    movz x21, #1
    cmp x20, #0
    b.ne LBB_401_12
    b LBB_401_3
LBB_401_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_401_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_401_3:
    movz x10, #32
    sdiv x16, x22, x10
    msub x24, x16, x10, x22
    movz x23, #0
    cmp x24, x23
    cset x25, ne
    b LBB_401_4
LBB_401_4:
    cmp x25, #0
    b.ne LBB_401_5
    b LBB_401_6
LBB_401_5:
    movz x23, #0
    mov x20, x23
    b LBB_401_1
LBB_401_6:
    movz x10, #32
    sdiv x24, x22, x10
    movz x23, #13107
    movk x23, #13107, lsl #16
    movk x23, #13107, lsl #32
    movk x23, #819, lsl #48
    cmp x24, x23
    cset x23, gt
    cmp x23, #0
    b.ne LBB_401_8
    b LBB_401_9
LBB_401_7:
    b LBB_401_6
LBB_401_8:
    movz x23, #0
    mov x20, x23
    b LBB_401_1
LBB_401_9:
    movz x10, #40
    mul x23, x24, x10
    mov x20, x23
    b LBB_401_1
LBB_401_10:
    b LBB_401_9
LBB_401_11:
    mov x20, x23
    b LBB_401_1
LBB_401_12:
    mov x25, x21
    b LBB_401_4
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80ValidateView
.p2align 2
_q80ValidateView:
    ldr x9, [x28, #32760]
    add x9, x9, #400
    cmp sp, x9
    b.hi LBB_402_9999
    bl ___vir_stack_overflow
LBB_402_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #320
LBB_402_0:
    mov x27, x0
    movz x20, #0
    movz x20, #0
    add x20, x27, #0
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_402_3
    b LBB_402_4
LBB_402_1:
    movz x19, #0
    mov x0, x26
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_402_2:
    ldr x19, [fp, #-288]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_402_3:
    movz x26, #1
    ldr x9, [fp, #-240]
    str x9, [fp, #-184]
    ldr x9, [fp, #-232]
    str x9, [fp, #-176]
    ldr x9, [fp, #-224]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_4:
    add x20, x27, #96
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_402_6
    b LBB_402_7
LBB_402_5:
    b LBB_402_4
LBB_402_6:
    movz x26, #2
    ldr x9, [fp, #-240]
    str x9, [fp, #-184]
    ldr x9, [fp, #-232]
    str x9, [fp, #-176]
    ldr x9, [fp, #-224]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_7:
    add x20, x27, #96
    ldr x21, [x20]
    movz x20, #0
    mov x0, x21
    mov x1, x20
    mov x20, x0
    add x21, x27, #104
    ldr x21, [x21]
    cmp x20, x21
    cset x20, ne
    cmp x20, #0
    b.ne LBB_402_9
    b LBB_402_10
LBB_402_8:
    b LBB_402_7
LBB_402_9:
    movz x26, #3
    ldr x9, [fp, #-240]
    str x9, [fp, #-184]
    ldr x9, [fp, #-232]
    str x9, [fp, #-176]
    ldr x9, [fp, #-224]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_10:
    add x20, x27, #32
    ldr x20, [x20]
    movz x10, #80
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_402_12
    b LBB_402_13
LBB_402_11:
    b LBB_402_10
LBB_402_12:
    movz x26, #4
    ldr x9, [fp, #-240]
    str x9, [fp, #-184]
    ldr x9, [fp, #-232]
    str x9, [fp, #-176]
    ldr x9, [fp, #-224]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_13:
    add x20, x27, #80
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_402_15
    b LBB_402_16
LBB_402_14:
    b LBB_402_13
LBB_402_15:
    movz x26, #5
    ldr x9, [fp, #-240]
    str x9, [fp, #-184]
    ldr x9, [fp, #-232]
    str x9, [fp, #-176]
    ldr x9, [fp, #-224]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_16:
    add x20, x27, #88
    ldr x20, [x20]
    movz x10, #0
    cmp x20, x10
    cset x20, ne
    cmp x20, #0
    b.ne LBB_402_18
    b LBB_402_19
LBB_402_17:
    b LBB_402_16
LBB_402_18:
    movz x26, #17
    ldr x9, [fp, #-240]
    str x9, [fp, #-184]
    ldr x9, [fp, #-232]
    str x9, [fp, #-176]
    ldr x9, [fp, #-224]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_19:
    add x20, x27, #40
    ldr x21, [x20]
    movz x20, #2
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_402_21
    b LBB_402_22
LBB_402_20:
    b LBB_402_19
LBB_402_21:
    movz x26, #6
    ldr x9, [fp, #-240]
    str x9, [fp, #-184]
    ldr x9, [fp, #-232]
    str x9, [fp, #-176]
    ldr x9, [fp, #-224]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_22:
    add x20, x27, #48
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, le
    movz x9, #1
    str x9, [fp, #-296]
    cmp x20, #0
    b.ne LBB_402_79
    b LBB_402_24
LBB_402_23:
    b LBB_402_22
LBB_402_24:
    add x20, x27, #56
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, le
    str x20, [fp, #-168]
    b LBB_402_25
LBB_402_25:
    movz x9, #1
    str x9, [fp, #-280]
    ldr x9, [fp, #-168]
    cmp x9, #0
    b.ne LBB_402_80
    b LBB_402_26
LBB_402_26:
    add x20, x27, #56
    ldr x20, [x20]
    movz x10, #32
    sdiv x16, x20, x10
    msub x21, x16, x10, x20
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    str x20, [fp, #-160]
    b LBB_402_27
LBB_402_27:
    ldr x9, [fp, #-160]
    cmp x9, #0
    b.ne LBB_402_28
    b LBB_402_29
LBB_402_28:
    movz x26, #7
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-224]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_29:
    add x20, x27, #8
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, le
    movz x9, #1
    str x9, [fp, #-272]
    cmp x20, #0
    b.ne LBB_402_81
    b LBB_402_31
LBB_402_30:
    b LBB_402_29
LBB_402_31:
    add x20, x27, #24
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, le
    str x20, [fp, #-152]
    b LBB_402_32
LBB_402_32:
    ldr x9, [fp, #-152]
    cmp x9, #0
    b.ne LBB_402_33
    b LBB_402_34
LBB_402_33:
    movz x26, #9
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_34:
    add x20, x27, #16
    ldr x21, [x20]
    movz x20, #0
    cmp x21, x20
    cset x20, lt
    movz x9, #1
    str x9, [fp, #-264]
    cmp x20, #0
    b.ne LBB_402_82
    b LBB_402_36
LBB_402_35:
    b LBB_402_34
LBB_402_36:
    add x20, x27, #16
    ldr x20, [x20]
    add x21, x27, #8
    ldr x21, [x21]
    cmp x20, x21
    cset x20, gt
    str x20, [fp, #-144]
    b LBB_402_37
LBB_402_37:
    ldr x9, [fp, #-144]
    cmp x9, #0
    b.ne LBB_402_38
    b LBB_402_39
LBB_402_38:
    movz x26, #8
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_39:
    add x20, x27, #24
    ldr x22, [x20]
    add x20, x27, #8
    ldr x21, [x20]
    add x20, x27, #16
    ldr x20, [x20]
    sub x20, x21, x20
    cmp x22, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_402_41
    b LBB_402_42
LBB_402_40:
    b LBB_402_39
LBB_402_41:
    movz x26, #9
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_42:
    add x20, x27, #72
    ldr x20, [x20]
    movz x10, #8
    cmp x20, x10
    cset x20, lt
    movz x9, #1
    str x9, [fp, #-256]
    cmp x20, #0
    b.ne LBB_402_83
    b LBB_402_44
LBB_402_43:
    b LBB_402_42
LBB_402_44:
    add x20, x27, #72
    ldr x22, [x20]
    add x20, x27, #72
    ldr x20, [x20]
    movz x21, #1
    sub x20, x20, x21
    and x21, x22, x20
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    str x20, [fp, #-128]
    b LBB_402_45
LBB_402_45:
    ldr x9, [fp, #-128]
    cmp x9, #0
    b.ne LBB_402_46
    b LBB_402_47
LBB_402_46:
    movz x26, #11
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-128]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_47:
    add x20, x27, #0
    ldr x20, [x20]
    mov x23, x20
    movz x20, #0
    cmp x23, x20
    cset x20, lt
    movz x9, #1
    str x9, [fp, #-304]
    cmp x20, #0
    b.ne LBB_402_84
    b LBB_402_49
LBB_402_48:
    b LBB_402_47
LBB_402_49:
    add x20, x27, #16
    ldr x20, [x20]
    movz x21, #65535
    movk x21, #65535, lsl #16
    movk x21, #65535, lsl #32
    movk x21, #32767, lsl #48
    sub x21, x21, x23
    cmp x20, x21
    cset x20, gt
    str x20, [fp, #-136]
    b LBB_402_50
LBB_402_50:
    ldr x9, [fp, #-136]
    cmp x9, #0
    b.ne LBB_402_51
    b LBB_402_52
LBB_402_51:
    movz x26, #12
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-128]
    str x9, [fp, #-88]
    ldr x25, [fp, #-136]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_52:
    add x20, x27, #16
    ldr x20, [x20]
    add x20, x23, x20
    mov x22, x20
    add x20, x27, #24
    ldr x20, [x20]
    movz x21, #65535
    movk x21, #65535, lsl #16
    movk x21, #65535, lsl #32
    movk x21, #32767, lsl #48
    sub x21, x21, x22
    cmp x20, x21
    cset x20, gt
    cmp x20, #0
    b.ne LBB_402_54
    b LBB_402_55
LBB_402_53:
    b LBB_402_52
LBB_402_54:
    movz x26, #12
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-128]
    str x9, [fp, #-88]
    ldr x25, [fp, #-136]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_55:
    add x20, x27, #72
    ldr x20, [x20]
    sdiv x16, x23, x20
    msub x20, x16, x20, x23
    add x21, x27, #16
    ldr x22, [x21]
    add x21, x27, #72
    ldr x21, [x21]
    sdiv x16, x22, x21
    msub x21, x16, x21, x22
    add x21, x20, x21
    add x20, x27, #72
    ldr x20, [x20]
    sdiv x16, x21, x20
    msub x21, x16, x20, x21
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    cmp x20, #0
    b.ne LBB_402_57
    b LBB_402_58
LBB_402_56:
    b LBB_402_55
LBB_402_57:
    movz x26, #11
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-128]
    str x9, [fp, #-88]
    ldr x25, [fp, #-136]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_58:
    add x20, x27, #56
    ldr x20, [x20]
    movz x19, #0
    mov x0, x20
    bl _q80RequiredRowBytes
    mov x22, x0
    mov x21, x19
    cmp x21, #0
    b.eq LBB_402_60
    b LBB_402_61
LBB_402_59:
    b LBB_402_58
LBB_402_60:
    movz x20, #0
    cmp x22, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_402_62
    b LBB_402_63
LBB_402_61:
    str x21, [fp, #-288]
    b LBB_402_2
LBB_402_62:
    movz x26, #12
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-128]
    str x9, [fp, #-88]
    ldr x25, [fp, #-136]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_63:
    add x20, x27, #64
    ldr x20, [x20]
    cmp x20, x22
    cset x20, lt
    movz x9, #1
    str x9, [fp, #-248]
    cmp x20, #0
    b.ne LBB_402_85
    b LBB_402_65
LBB_402_64:
    b LBB_402_63
LBB_402_65:
    add x20, x27, #64
    ldr x20, [x20]
    movz x10, #40
    sdiv x16, x20, x10
    msub x21, x16, x10, x20
    movz x20, #0
    cmp x21, x20
    cset x20, ne
    str x20, [fp, #-120]
    b LBB_402_66
LBB_402_66:
    ldr x9, [fp, #-120]
    cmp x9, #0
    b.ne LBB_402_67
    b LBB_402_68
LBB_402_67:
    movz x26, #10
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-128]
    str x9, [fp, #-88]
    ldr x25, [fp, #-136]
    ldr x24, [fp, #-120]
    b LBB_402_1
LBB_402_68:
    add x20, x27, #24
    ldr x20, [x20]
    cmp x22, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_402_70
    b LBB_402_71
LBB_402_69:
    b LBB_402_68
LBB_402_70:
    movz x26, #9
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-128]
    str x9, [fp, #-88]
    ldr x25, [fp, #-136]
    ldr x24, [fp, #-120]
    b LBB_402_1
LBB_402_71:
    add x20, x27, #48
    ldr x21, [x20]
    movz x20, #1
    cmp x21, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_402_73
    b LBB_402_74
LBB_402_72:
    b LBB_402_71
LBB_402_73:
    add x20, x27, #48
    ldr x20, [x20]
    movz x21, #1
    sub x20, x20, x21
    str x20, [fp, #-96]
    add x20, x27, #24
    ldr x20, [x20]
    sub x21, x20, x22
    add x20, x27, #64
    ldr x20, [x20]
    sdiv x20, x21, x20
    ldr x9, [fp, #-96]
    cmp x9, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_402_75
    b LBB_402_76
LBB_402_74:
    movz x26, #0
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-128]
    str x9, [fp, #-88]
    ldr x25, [fp, #-136]
    ldr x24, [fp, #-120]
    b LBB_402_1
LBB_402_75:
    movz x26, #9
    ldr x9, [fp, #-168]
    str x9, [fp, #-184]
    ldr x9, [fp, #-160]
    str x9, [fp, #-176]
    ldr x9, [fp, #-152]
    str x9, [fp, #-112]
    ldr x9, [fp, #-144]
    str x9, [fp, #-104]
    ldr x9, [fp, #-128]
    str x9, [fp, #-88]
    ldr x25, [fp, #-136]
    ldr x24, [fp, #-120]
    b LBB_402_1
LBB_402_76:
    b LBB_402_74
LBB_402_77:
    b LBB_402_76
LBB_402_78:
    mov x26, x20
    ldr x9, [fp, #-240]
    str x9, [fp, #-184]
    ldr x9, [fp, #-232]
    str x9, [fp, #-176]
    ldr x9, [fp, #-224]
    str x9, [fp, #-112]
    ldr x9, [fp, #-216]
    str x9, [fp, #-104]
    ldr x9, [fp, #-208]
    str x9, [fp, #-88]
    ldr x25, [fp, #-200]
    ldr x24, [fp, #-192]
    b LBB_402_1
LBB_402_79:
    ldr x9, [fp, #-296]
    str x9, [fp, #-168]
    b LBB_402_25
LBB_402_80:
    ldr x9, [fp, #-280]
    str x9, [fp, #-160]
    b LBB_402_27
LBB_402_81:
    ldr x9, [fp, #-272]
    str x9, [fp, #-152]
    b LBB_402_32
LBB_402_82:
    ldr x9, [fp, #-264]
    str x9, [fp, #-144]
    b LBB_402_37
LBB_402_83:
    ldr x9, [fp, #-256]
    str x9, [fp, #-128]
    b LBB_402_45
LBB_402_84:
    ldr x9, [fp, #-304]
    str x9, [fp, #-136]
    b LBB_402_50
LBB_402_85:
    ldr x9, [fp, #-248]
    str x9, [fp, #-120]
    b LBB_402_66
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80CreateView
.p2align 2
_q80CreateView:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi LBB_403_9999
    bl ___vir_stack_overflow
LBB_403_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
LBB_403_0:
    str x0, [fp, #-104]
    str x1, [fp, #-96]
    str x2, [fp, #-88]
    mov x27, x3
    str x4, [fp, #-120]
    str x5, [fp, #-112]
    mov x26, x6
    mov x25, x7
    ldr x24, [fp, #16]
    ldr x23, [fp, #24]
    ldr x22, [fp, #32]
    ldr x21, [fp, #40]
    movz x20, #0
    movz x20, #0
    movz x0, #112
    bl _rt_alloc
    mov x20, x0
    mov x0, x20
    movz x1, #0
    ldr x2, [fp, #-104]
    mov x0, x20
    movz x1, #8
    ldr x2, [fp, #-96]
    mov x0, x20
    movz x1, #16
    ldr x2, [fp, #-88]
    mov x0, x20
    movz x1, #24
    mov x2, x27
    mov x0, x20
    movz x1, #32
    movz x2, #80
    movz x27, #2
    mov x0, x20
    movz x1, #40
    mov x2, x27
    mov x0, x20
    movz x1, #48
    ldr x2, [fp, #-120]
    mov x0, x20
    movz x1, #56
    ldr x2, [fp, #-112]
    mov x0, x20
    movz x1, #64
    mov x2, x26
    mov x0, x20
    movz x1, #72
    mov x2, x25
    mov x0, x20
    movz x1, #80
    mov x2, x24
    mov x0, x20
    movz x1, #88
    mov x2, x23
    mov x0, x20
    movz x1, #96
    mov x2, x22
    mov x0, x20
    movz x1, #104
    mov x2, x21
    mov x25, x20
    movz x19, #0
    mov x0, x25
    bl _q80ValidateView
    mov x22, x0
    mov x24, x19
    cmp x24, #0
    b.eq LBB_403_3
    b LBB_403_4
LBB_403_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_403_2:
    mov x19, x23
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_403_3:
    movz x10, #0
    cmp x22, x10
    cset x21, ne
    cmp x21, #0
    b.ne LBB_403_5
    b LBB_403_6
LBB_403_4:
    mov x23, x24
    b LBB_403_2
LBB_403_5:
    mov x23, x22
    mov x0, x23
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    b LBB_403_2
LBB_403_6:
    mov x20, x25
    b LBB_403_1
LBB_403_7:
    b LBB_403_6
LBB_403_8:
    b LBB_403_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80BlockAddress
.p2align 2
_q80BlockAddress:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_404_9999
    bl ___vir_stack_overflow
LBB_404_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_404_0:
    mov x24, x0
    mov x21, x1
    mov x20, x2
    movz x22, #0
    movz x22, #0
    add x22, x24, #0
    ldr x22, [x22]
    mov x23, x22
    add x22, x24, #16
    ldr x22, [x22]
    add x23, x23, x22
    add x22, x24, #64
    ldr x22, [x22]
    mul x21, x21, x22
    add x21, x23, x21
    movz x10, #40
    mul x20, x20, x10
    add x20, x21, x20
    b LBB_404_1
LBB_404_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_404_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_404_3:
    b LBB_404_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80SignedByte
.p2align 2
_q80SignedByte:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_405_9999
    bl ___vir_stack_overflow
LBB_405_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_405_0:
    mov x22, x0
    mov x21, x1
    movz x20, #0
    movz x20, #0
    movz x9, #8
    add x20, x9, x21
    mov x0, x22
    mov x1, x20
    mov x23, x0
    movz x20, #127
    cmp x23, x20
    cset x20, gt
    cmp x20, #0
    b.ne LBB_405_3
    mov x21, x23
    b LBB_405_4
LBB_405_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_405_2:
    mov x19, x22
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_405_3:
    movz x22, #256
    sub x22, x23, x22
    mov x21, x22
    b LBB_405_4
LBB_405_4:
    mov x20, x21
    b LBB_405_1
LBB_405_5:
    b LBB_405_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80ValidateKernelBuffers
.p2align 2
_q80ValidateKernelBuffers:
    ldr x9, [x28, #32760]
    add x9, x9, #192
    cmp sp, x9
    b.hi LBB_406_9999
    bl ___vir_stack_overflow
LBB_406_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #112
LBB_406_0:
    mov x27, x0
    mov x26, x1
    mov x25, x2
    mov x24, x3
    mov x23, x4
    movz x20, #0
    movz x20, #0
    movz x19, #0
    mov x0, x27
    bl _q80ValidateView
    mov x20, x0
    str x19, [fp, #-96]
    ldr x9, [fp, #-96]
    cmp x9, #0
    b.eq LBB_406_3
    b LBB_406_4
LBB_406_1:
    movz x19, #0
    mov x0, x22
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_406_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_406_3:
    movz x10, #0
    cmp x20, x10
    cset x9, ne
    str x9, [fp, #-88]
    ldr x9, [fp, #-88]
    cmp x9, #0
    b.ne LBB_406_5
    b LBB_406_6
LBB_406_4:
    ldr x21, [fp, #-96]
    b LBB_406_2
LBB_406_5:
    mov x22, x20
    b LBB_406_1
LBB_406_6:
    movz x20, #0
    cmp x26, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_406_8
    b LBB_406_9
LBB_406_7:
    b LBB_406_6
LBB_406_8:
    movz x22, #13
    b LBB_406_1
LBB_406_9:
    movz x20, #0
    cmp x24, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_406_11
    b LBB_406_12
LBB_406_10:
    b LBB_406_9
LBB_406_11:
    movz x22, #14
    b LBB_406_1
LBB_406_12:
    add x20, x27, #56
    ldr x20, [x20]
    cmp x25, x20
    cset x20, lt
    cmp x20, #0
    b.ne LBB_406_14
    b LBB_406_15
LBB_406_13:
    b LBB_406_12
LBB_406_14:
    movz x22, #15
    b LBB_406_1
LBB_406_15:
    add x20, x27, #48
    ldr x20, [x20]
    cmp x23, x20
    cset x20, lt
    cmp x20, #0
    b.ne LBB_406_17
    b LBB_406_18
LBB_406_16:
    b LBB_406_15
LBB_406_17:
    movz x22, #16
    b LBB_406_1
LBB_406_18:
    movz x22, #0
    b LBB_406_1
LBB_406_19:
    b LBB_406_18
LBB_406_20:
    mov x22, x20
    b LBB_406_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80GemvScalar
.p2align 2
_q80GemvScalar:
    ldr x9, [x28, #32760]
    add x9, x9, #368
    cmp sp, x9
    b.hi LBB_407_9999
    bl ___vir_stack_overflow
LBB_407_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #288
LBB_407_0:
    mov x26, x0
    str x1, [fp, #-200]
    mov x27, x2
    mov x25, x3
    mov x24, x4
    movz x9, #0
    str x9, [fp, #-280]
    movz x9, #0
    str x9, [fp, #-272]
    movz x19, #0
    mov x0, x26
    ldr x1, [fp, #-200]
    mov x2, x27
    mov x3, x25
    mov x4, x24
    bl _q80ValidateKernelBuffers
    mov x27, x0
    str x19, [fp, #-168]
    ldr x9, [fp, #-168]
    cmp x9, #0
    b.eq LBB_407_3
    b LBB_407_4
LBB_407_1:
    movz x19, #0
    ldr x0, [fp, #-280]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_407_2:
    ldr x19, [fp, #-152]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_407_3:
    movz x10, #0
    cmp x27, x10
    cset x24, ne
    cmp x24, #0
    b.ne LBB_407_5
    b LBB_407_6
LBB_407_4:
    ldr x9, [fp, #-168]
    str x9, [fp, #-152]
    ldr x9, [fp, #-112]
    str x9, [fp, #-240]
    str x22, [fp, #-232]
    str x20, [fp, #-224]
    str x21, [fp, #-216]
    str x23, [fp, #-208]
    b LBB_407_2
LBB_407_5:
    str x27, [fp, #-152]
    ldr x0, [fp, #-152]
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    ldr x9, [fp, #-112]
    str x9, [fp, #-240]
    str x22, [fp, #-232]
    str x20, [fp, #-224]
    str x21, [fp, #-216]
    str x23, [fp, #-208]
    b LBB_407_2
LBB_407_6:
    add x24, x26, #56
    ldr x24, [x24]
    movz x10, #32
    sdiv x24, x24, x10
    str x24, [fp, #-88]
    movz x24, #0
    str x22, [fp, #-192]
    str x20, [fp, #-184]
    str x21, [fp, #-120]
    mov x27, x23
    b LBB_407_8
LBB_407_7:
    b LBB_407_6
LBB_407_8:
    add x20, x26, #48
    ldr x20, [x20]
    cmp x24, x20
    cset x20, lt
    cmp x20, #0
    b.eq LBB_407_10
    b LBB_407_9
LBB_407_9:
    movz x23, #0
    movz x22, #0
    ldr x9, [fp, #-120]
    str x9, [fp, #-136]
    str x27, [fp, #-128]
    b LBB_407_11
LBB_407_10:
    b LBB_407_1
LBB_407_11:
    ldr x10, [fp, #-88]
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_407_13
    b LBB_407_12
LBB_407_12:
    movz x19, #0
    mov x0, x26
    mov x1, x24
    mov x2, x22
    bl _q80BlockAddress
    mov x21, x0
    str x19, [fp, #-144]
    ldr x9, [fp, #-144]
    cmp x9, #0
    b.eq LBB_407_14
    b LBB_407_15
LBB_407_13:
    movz x10, #8
    mul x20, x24, x10
    add x20, x25, x20
    str x23, [x20]
    movz x20, #1
    add x20, x24, x20
    mov x24, x20
    str x23, [fp, #-192]
    str x22, [fp, #-184]
    ldr x9, [fp, #-136]
    str x9, [fp, #-120]
    ldr x27, [fp, #-128]
    b LBB_407_8
LBB_407_14:
    movz x20, #0
    movz x10, #8
    mul x20, x20, x10
    add x20, x21, x20
    ldr x20, [x20]
    str x20, [fp, #-176]
    movz x10, #32
    mul x20, x22, x10
    str x20, [fp, #-104]
    movz x20, #0
    movz x27, #0
    str x27, [fp, #-96]
    b LBB_407_16
LBB_407_15:
    ldr x9, [fp, #-144]
    str x9, [fp, #-152]
    str x24, [fp, #-240]
    str x23, [fp, #-232]
    str x22, [fp, #-224]
    ldr x9, [fp, #-136]
    str x9, [fp, #-216]
    ldr x9, [fp, #-128]
    str x9, [fp, #-208]
    b LBB_407_2
LBB_407_16:
    movz x10, #32
    cmp x20, x10
    cset x27, lt
    cmp x27, #0
    b.eq LBB_407_18
    b LBB_407_17
LBB_407_17:
    movz x19, #0
    mov x0, x21
    mov x1, x20
    bl _q80SignedByte
    str x0, [fp, #-248]
    str x19, [fp, #-160]
    ldr x9, [fp, #-160]
    cmp x9, #0
    b.eq LBB_407_19
    b LBB_407_20
LBB_407_18:
    ldr x9, [fp, #-96]
    ldr x10, [fp, #-176]
    mul x27, x9, x10
    add x27, x23, x27
    mov x23, x27
    movz x27, #1
    add x27, x22, x27
    mov x22, x27
    str x20, [fp, #-136]
    ldr x9, [fp, #-96]
    str x9, [fp, #-128]
    b LBB_407_11
LBB_407_19:
    ldr x9, [fp, #-248]
    str x9, [fp, #-264]
    ldr x9, [fp, #-104]
    add x27, x9, x20
    movz x10, #8
    mul x27, x27, x10
    ldr x9, [fp, #-200]
    add x27, x9, x27
    ldr x27, [x27]
    str x27, [fp, #-256]
    ldr x27, [fp, #-264]
    ldr x10, [fp, #-256]
    mul x27, x27, x10
    ldr x9, [fp, #-96]
    add x27, x9, x27
    str x27, [fp, #-96]
    movz x27, #1
    add x27, x20, x27
    mov x20, x27
    b LBB_407_16
LBB_407_20:
    ldr x9, [fp, #-160]
    str x9, [fp, #-152]
    str x24, [fp, #-240]
    str x23, [fp, #-232]
    str x22, [fp, #-224]
    str x20, [fp, #-216]
    ldr x9, [fp, #-96]
    str x9, [fp, #-208]
    b LBB_407_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80GemvSimd
.p2align 2
_q80GemvSimd:
    ldr x9, [x28, #32760]
    add x9, x9, #448
    cmp sp, x9
    b.hi LBB_408_9999
    bl ___vir_stack_overflow
LBB_408_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #368
LBB_408_0:
    mov x26, x0
    str x1, [fp, #-168]
    mov x27, x2
    mov x25, x3
    mov x24, x4
    movz x9, #0
    str x9, [fp, #-360]
    movz x9, #0
    str x9, [fp, #-352]
    movz x19, #0
    mov x0, x26
    ldr x1, [fp, #-168]
    mov x2, x27
    mov x3, x25
    mov x4, x24
    bl _q80ValidateKernelBuffers
    mov x27, x0
    str x19, [fp, #-224]
    ldr x9, [fp, #-224]
    cmp x9, #0
    b.eq LBB_408_3
    b LBB_408_4
LBB_408_1:
    movz x19, #0
    ldr x0, [fp, #-360]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_408_2:
    ldr x19, [fp, #-208]
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_408_3:
    movz x10, #0
    cmp x27, x10
    cset x24, ne
    cmp x24, #0
    b.ne LBB_408_5
    b LBB_408_6
LBB_408_4:
    ldr x9, [fp, #-224]
    str x9, [fp, #-208]
    ldr x9, [fp, #-112]
    str x9, [fp, #-280]
    str x23, [fp, #-272]
    str x22, [fp, #-264]
    str x21, [fp, #-256]
    str x20, [fp, #-248]
    b LBB_408_2
LBB_408_5:
    str x27, [fp, #-208]
    ldr x0, [fp, #-208]
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    ldr x9, [fp, #-112]
    str x9, [fp, #-280]
    str x23, [fp, #-272]
    str x22, [fp, #-264]
    str x21, [fp, #-256]
    str x20, [fp, #-248]
    b LBB_408_2
LBB_408_6:
    add x24, x26, #56
    ldr x24, [x24]
    movz x10, #32
    sdiv x24, x24, x10
    str x24, [fp, #-88]
    movz x24, #0
    str x23, [fp, #-240]
    str x22, [fp, #-232]
    str x21, [fp, #-136]
    mov x27, x20
    b LBB_408_8
LBB_408_7:
    b LBB_408_6
LBB_408_8:
    add x20, x26, #48
    ldr x20, [x20]
    cmp x24, x20
    cset x20, lt
    cmp x20, #0
    b.eq LBB_408_10
    b LBB_408_9
LBB_408_9:
    movz x23, #0
    movz x22, #0
    ldr x9, [fp, #-136]
    str x9, [fp, #-200]
    str x27, [fp, #-192]
    b LBB_408_11
LBB_408_10:
    b LBB_408_1
LBB_408_11:
    ldr x10, [fp, #-88]
    cmp x22, x10
    cset x20, lt
    cmp x20, #0
    b.eq LBB_408_13
    b LBB_408_12
LBB_408_12:
    movz x19, #0
    mov x0, x26
    mov x1, x24
    mov x2, x22
    bl _q80BlockAddress
    mov x21, x0
    str x19, [fp, #-176]
    ldr x9, [fp, #-176]
    cmp x9, #0
    b.eq LBB_408_14
    b LBB_408_15
LBB_408_13:
    movz x10, #8
    mul x20, x24, x10
    add x20, x25, x20
    str x23, [x20]
    movz x20, #1
    add x20, x24, x20
    mov x24, x20
    str x23, [fp, #-240]
    str x22, [fp, #-232]
    ldr x9, [fp, #-200]
    str x9, [fp, #-136]
    ldr x27, [fp, #-192]
    b LBB_408_8
LBB_408_14:
    movz x20, #0
    movz x10, #8
    mul x20, x20, x10
    add x20, x21, x20
    ldr x20, [x20]
    str x20, [fp, #-288]
    movz x10, #32
    mul x20, x22, x10
    str x20, [fp, #-96]
    movz x20, #0
    movz x0, #32
    bl _rt_alloc
    mov x27, x0
    mov x0, x27
    movz x1, #0
    movz x2, #2
    mov x0, x27
    movz x1, #8
    movz x2, #2
    movz x9, #0
    str x9, [fp, #-128]
    movz x0, #0
    ldr x1, [fp, #-128]
    movz x9, #0
    str x9, [fp, #-120]
    movz x0, #1
    ldr x1, [fp, #-120]
    str x27, [fp, #-104]
    b LBB_408_16
LBB_408_15:
    ldr x9, [fp, #-176]
    str x9, [fp, #-208]
    str x24, [fp, #-280]
    str x23, [fp, #-272]
    str x22, [fp, #-264]
    ldr x9, [fp, #-200]
    str x9, [fp, #-256]
    ldr x9, [fp, #-192]
    str x9, [fp, #-248]
    b LBB_408_2
LBB_408_16:
    movz x10, #32
    cmp x20, x10
    cset x27, lt
    cmp x27, #0
    b.eq LBB_408_18
    b LBB_408_17
LBB_408_17:
    movz x19, #0
    mov x0, x21
    mov x1, x20
    bl _q80SignedByte
    str x0, [fp, #-216]
    str x19, [fp, #-160]
    ldr x9, [fp, #-160]
    cmp x9, #0
    b.eq LBB_408_19
    b LBB_408_20
LBB_408_18:
    movz x27, #0
    mov x0, x27
    movz x9, #1
    str x9, [fp, #-152]
    ldr x0, [fp, #-152]
    ldr x10, [fp, #-144]
    add x27, x27, x10
    ldr x10, [fp, #-288]
    mul x27, x27, x10
    add x27, x23, x27
    mov x23, x27
    movz x27, #1
    add x27, x22, x27
    mov x22, x27
    str x20, [fp, #-200]
    ldr x9, [fp, #-104]
    str x9, [fp, #-192]
    b LBB_408_11
LBB_408_19:
    ldr x27, [fp, #-216]
    str x27, [fp, #-296]
    movz x27, #1
    add x27, x20, x27
    movz x19, #0
    mov x0, x21
    mov x1, x27
    bl _q80SignedByte
    mov x27, x0
    str x19, [fp, #-184]
    ldr x9, [fp, #-184]
    cmp x9, #0
    b.eq LBB_408_21
    b LBB_408_22
LBB_408_20:
    ldr x9, [fp, #-160]
    str x9, [fp, #-208]
    str x24, [fp, #-280]
    str x23, [fp, #-272]
    str x22, [fp, #-264]
    str x20, [fp, #-256]
    ldr x9, [fp, #-104]
    str x9, [fp, #-248]
    b LBB_408_2
LBB_408_21:
    str x27, [fp, #-344]
    ldr x9, [fp, #-96]
    add x27, x9, x20
    movz x10, #8
    mul x27, x27, x10
    ldr x9, [fp, #-168]
    add x27, x9, x27
    ldr x27, [x27]
    str x27, [fp, #-336]
    ldr x9, [fp, #-96]
    add x27, x9, x20
    movz x9, #1
    str x9, [fp, #-312]
    ldr x10, [fp, #-312]
    add x27, x27, x10
    movz x10, #8
    mul x27, x27, x10
    ldr x9, [fp, #-168]
    add x27, x9, x27
    ldr x27, [x27]
    str x27, [fp, #-328]
    movz x0, #32
    bl _rt_alloc
    mov x27, x0
    mov x0, x27
    movz x1, #0
    movz x2, #2
    mov x0, x27
    movz x1, #8
    movz x2, #2
    movz x0, #0
    ldr x1, [fp, #-296]
    movz x0, #1
    ldr x1, [fp, #-344]
    str x27, [fp, #-320]
    movz x0, #32
    bl _rt_alloc
    mov x27, x0
    mov x0, x27
    movz x1, #0
    movz x2, #2
    mov x0, x27
    movz x1, #8
    movz x2, #2
    movz x0, #0
    ldr x1, [fp, #-336]
    movz x0, #1
    ldr x1, [fp, #-328]
    movz x0, #32
    bl _rt_alloc
    str x0, [fp, #-304]
    ldr x0, [fp, #-304]
    movz x1, #0
    movz x2, #2
    ldr x0, [fp, #-304]
    movz x1, #8
    movz x2, #2
    movz x0, #32
    bl _rt_alloc
    mov x27, x0
    mov x0, x27
    movz x1, #0
    movz x2, #2
    mov x0, x27
    movz x1, #8
    movz x2, #2
    str x27, [fp, #-104]
    movz x27, #2
    add x27, x20, x27
    mov x20, x27
    b LBB_408_16
LBB_408_22:
    ldr x9, [fp, #-184]
    str x9, [fp, #-208]
    str x24, [fp, #-280]
    str x23, [fp, #-272]
    str x22, [fp, #-264]
    str x20, [fp, #-256]
    ldr x9, [fp, #-104]
    str x9, [fp, #-248]
    b LBB_408_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80GemvNeon
.p2align 2
_q80GemvNeon:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_409_9999
    bl ___vir_stack_overflow
LBB_409_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_409_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    mov x23, x3
    mov x22, x4
    movz x20, #0
    movz x21, #0
    movz x19, #0
    mov x0, x26
    mov x1, x25
    mov x2, x24
    mov x3, x23
    mov x4, x22
    bl _q80GemvSimd
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_409_3
    b LBB_409_4
LBB_409_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_409_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_409_3:
    b LBB_409_1
LBB_409_4:
    mov x21, x22
    b LBB_409_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80Gemv
.p2align 2
_q80Gemv:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_410_9999
    bl ___vir_stack_overflow
LBB_410_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_410_0:
    mov x26, x0
    mov x25, x1
    mov x24, x2
    mov x23, x3
    mov x22, x4
    movz x20, #0
    movz x21, #0
    movz x19, #0
    mov x0, x26
    mov x1, x25
    mov x2, x24
    mov x3, x23
    mov x4, x22
    bl _q80GemvSimd
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_410_3
    b LBB_410_4
LBB_410_1:
    movz x19, #0
    mov x0, x20
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_410_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_410_3:
    b LBB_410_1
LBB_410_4:
    mov x21, x22
    b LBB_410_2
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _q80Gemm
.p2align 2
_q80Gemm:
    ldr x9, [x28, #32760]
    add x9, x9, #304
    cmp sp, x9
    b.hi LBB_411_9999
    bl ___vir_stack_overflow
LBB_411_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #224
LBB_411_0:
    mov x26, x0
    str x1, [fp, #-88]
    mov x25, x2
    mov x24, x3
    mov x23, x4
    mov x22, x5
    movz x9, #0
    str x9, [fp, #-216]
    movz x20, #0
    movz x19, #0
    mov x0, x26
    bl _q80ValidateView
    mov x20, x0
    str x19, [fp, #-200]
    ldr x9, [fp, #-200]
    cmp x9, #0
    b.eq LBB_411_3
    b LBB_411_4
LBB_411_1:
    movz x19, #0
    ldr x0, [fp, #-216]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_411_2:
    mov x19, x21
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_411_3:
    movz x10, #0
    cmp x20, x10
    cset x9, ne
    str x9, [fp, #-128]
    ldr x9, [fp, #-128]
    cmp x9, #0
    b.ne LBB_411_5
    b LBB_411_6
LBB_411_4:
    ldr x21, [fp, #-200]
    str x27, [fp, #-168]
    ldr x9, [fp, #-176]
    str x9, [fp, #-160]
    b LBB_411_2
LBB_411_5:
    mov x21, x20
    mov x0, x21
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    str x27, [fp, #-168]
    ldr x9, [fp, #-176]
    str x9, [fp, #-160]
    b LBB_411_2
LBB_411_6:
    movz x20, #0
    ldr x9, [fp, #-88]
    cmp x9, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_411_8
    b LBB_411_9
LBB_411_7:
    b LBB_411_6
LBB_411_8:
    movz x21, #13
    mov x0, x21
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    str x27, [fp, #-168]
    ldr x9, [fp, #-176]
    str x9, [fp, #-160]
    b LBB_411_2
LBB_411_9:
    movz x20, #0
    cmp x23, x20
    cset x20, eq
    cmp x20, #0
    b.ne LBB_411_11
    b LBB_411_12
LBB_411_10:
    b LBB_411_9
LBB_411_11:
    movz x21, #14
    mov x0, x21
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    str x27, [fp, #-168]
    ldr x9, [fp, #-176]
    str x9, [fp, #-160]
    b LBB_411_2
LBB_411_12:
    movz x20, #0
    cmp x25, x20
    cset x20, le
    movz x9, #1
    str x9, [fp, #-208]
    cmp x20, #0
    b.ne LBB_411_27
    b LBB_411_14
LBB_411_13:
    b LBB_411_12
LBB_411_14:
    add x20, x26, #56
    ldr x20, [x20]
    cmp x24, x20
    cset x20, lt
    str x20, [fp, #-184]
    b LBB_411_15
LBB_411_15:
    ldr x9, [fp, #-184]
    cmp x9, #0
    b.ne LBB_411_16
    b LBB_411_17
LBB_411_16:
    movz x21, #15
    mov x0, x21
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    ldr x9, [fp, #-184]
    str x9, [fp, #-168]
    ldr x9, [fp, #-176]
    str x9, [fp, #-160]
    b LBB_411_2
LBB_411_17:
    add x20, x26, #48
    ldr x20, [x20]
    cmp x22, x20
    cset x20, lt
    cmp x20, #0
    b.ne LBB_411_19
    b LBB_411_20
LBB_411_18:
    b LBB_411_17
LBB_411_19:
    movz x21, #16
    mov x0, x21
    mov x1, x28
    ldr x2, [x28]
    bl _rt_promote_graph
    ldr x9, [fp, #-184]
    str x9, [fp, #-168]
    ldr x9, [fp, #-176]
    str x9, [fp, #-160]
    b LBB_411_2
LBB_411_20:
    movz x20, #0
    b LBB_411_22
LBB_411_21:
    b LBB_411_20
LBB_411_22:
    cmp x20, x25
    cset x27, lt
    cmp x27, #0
    b.eq LBB_411_24
    b LBB_411_23
LBB_411_23:
    ldr x27, [fp, #-88]
    mul x9, x20, x24
    str x9, [fp, #-152]
    movz x9, #8
    str x9, [fp, #-120]
    ldr x9, [fp, #-152]
    ldr x10, [fp, #-120]
    mul x9, x9, x10
    str x9, [fp, #-112]
    ldr x10, [fp, #-112]
    add x27, x27, x10
    str x27, [fp, #-192]
    mov x27, x23
    mul x9, x20, x22
    str x9, [fp, #-144]
    movz x9, #8
    str x9, [fp, #-104]
    ldr x9, [fp, #-144]
    ldr x10, [fp, #-104]
    mul x9, x9, x10
    str x9, [fp, #-96]
    ldr x10, [fp, #-96]
    add x27, x27, x10
    movz x19, #0
    mov x0, x26
    ldr x1, [fp, #-192]
    mov x2, x24
    mov x3, x27
    mov x4, x22
    bl _q80Gemv
    mov x27, x0
    str x19, [fp, #-136]
    ldr x9, [fp, #-136]
    cmp x9, #0
    b.eq LBB_411_25
    b LBB_411_26
LBB_411_24:
    b LBB_411_1
LBB_411_25:
    movz x27, #1
    add x27, x20, x27
    mov x20, x27
    b LBB_411_22
LBB_411_26:
    ldr x21, [fp, #-136]
    ldr x9, [fp, #-184]
    str x9, [fp, #-168]
    str x20, [fp, #-160]
    b LBB_411_2
LBB_411_27:
    ldr x9, [fp, #-208]
    str x9, [fp, #-184]
    b LBB_411_15
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _printOutput
.p2align 2
_printOutput:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi LBB_426_9999
    bl ___vir_stack_overflow
LBB_426_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
LBB_426_0:
    mov x23, x0
    mov x22, x1
    movz x21, #0
    movz x20, #0
    movz x20, #0
    b LBB_426_3
LBB_426_1:
    movz x19, #0
    mov x0, x21
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_426_2:
    mov x19, x24
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_426_3:
    cmp x20, x22
    cset x24, lt
    cmp x24, #0
    b.eq LBB_426_5
    b LBB_426_4
LBB_426_4:
    movz x10, #8
    mul x24, x20, x10
    add x24, x23, x24
    ldr x24, [x24]
    movz x24, #1
    add x24, x20, x24
    mov x20, x24
    b LBB_426_3
LBB_426_5:
    b LBB_426_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

.globl _main
.p2align 2
_main:
    ldr x9, [x28, #32760]
    add x9, x9, #336
    cmp sp, x9
    b.hi LBB_427_9999
    bl ___vir_stack_overflow
LBB_427_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #256
LBB_427_0:
    movz x20, #0
    movz x20, #0
    movz x20, #80
    mov x0, x20
    bl _rt_alloc
    mov x20, x0
    str x20, [fp, #-224]
    movz x20, #8
    mov x0, x20
    bl _rt_alloc
    mov x20, x0
    str x20, [fp, #-232]
    movz x21, #64
    movz x20, #8
    mul x20, x21, x20
    mov x0, x20
    bl _rt_alloc
    mov x27, x0
    movz x21, #4
    movz x20, #8
    mul x20, x21, x20
    mov x0, x20
    bl _rt_alloc
    mov x26, x0
    ldr x22, [fp, #-232]
    movz x21, #0
    movz x20, #1
    mov x0, x22
    mov x1, x21
    mov x2, x20
    movz x20, #0
    movz x21, #0
    movk x21, #16368, lsl #48
    movz x10, #8
    mul x20, x20, x10
    ldr x9, [fp, #-224]
    add x20, x9, x20
    str x21, [x20]
    movz x20, #5
    movz x21, #0
    movk x21, #16384, lsl #48
    movz x10, #8
    mul x20, x20, x10
    ldr x9, [fp, #-224]
    add x20, x9, x20
    str x21, [x20]
    movz x25, #0
    b LBB_427_3
LBB_427_1:
    movz x19, #0
    ldr x0, [fp, #-240]
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret
LBB_427_2:
    mov x19, x24
    brk #1
LBB_427_3:
    movz x20, #32
    cmp x25, x20
    cset x20, lt
    cmp x20, #0
    b.eq LBB_427_5
    b LBB_427_4
LBB_427_4:
    ldr x22, [fp, #-224]
    movz x20, #8
    add x21, x20, x25
    movz x20, #1
    mov x0, x22
    mov x1, x21
    mov x2, x20
    ldr x22, [fp, #-224]
    movz x20, #48
    add x21, x20, x25
    movz x20, #255
    mov x0, x22
    mov x1, x21
    mov x2, x20
    movz x20, #0
    movk x20, #16368, lsl #48
    movz x10, #8
    mul x21, x25, x10
    add x21, x27, x21
    str x20, [x21]
    movz x20, #32
    add x21, x20, x25
    movz x20, #0
    movk x20, #16384, lsl #48
    movz x10, #8
    mul x21, x21, x10
    add x21, x27, x21
    str x20, [x21]
    movz x20, #1
    add x20, x25, x20
    mov x25, x20
    b LBB_427_3
LBB_427_5:
    ldr x9, [fp, #-224]
    str x9, [fp, #-216]
    movz x9, #80
    str x9, [fp, #-208]
    movz x9, #0
    str x9, [fp, #-200]
    movz x9, #80
    str x9, [fp, #-192]
    movz x9, #2
    str x9, [fp, #-184]
    movz x9, #32
    str x9, [fp, #-168]
    movz x9, #40
    str x9, [fp, #-128]
    movz x23, #8
    movz x22, #1
    ldr x21, [fp, #-232]
    movz x20, #1
    movz x19, #0
    ldr x0, [fp, #-216]
    ldr x1, [fp, #-208]
    ldr x2, [fp, #-200]
    ldr x3, [fp, #-192]
    ldr x4, [fp, #-184]
    ldr x5, [fp, #-168]
    ldr x6, [fp, #-128]
    mov x7, x23
    sub sp, sp, #32
    str x22, [sp]
    movz x9, #0
    str x9, [sp, #8]
    str x21, [sp, #16]
    str x20, [sp, #24]
    bl _q80CreateView
    add sp, sp, #32
    mov x23, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_427_6
    b LBB_427_7
LBB_427_6:
    mov x9, x27
    str x9, [fp, #-160]
    movz x9, #32
    str x9, [fp, #-120]
    mov x21, x26
    movz x20, #2
    movz x19, #0
    mov x0, x23
    ldr x1, [fp, #-160]
    ldr x2, [fp, #-120]
    mov x3, x21
    mov x4, x20
    bl _q80GemvScalar
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_427_8
    b LBB_427_9
LBB_427_7:
    mov x24, x22
    b LBB_427_2
LBB_427_8:
    mov x22, x26
    movz x21, #2
    movz x19, #0
    mov x0, x22
    mov x1, x21
    bl _printOutput
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_427_10
    b LBB_427_11
LBB_427_9:
    mov x24, x20
    b LBB_427_2
LBB_427_10:
    mov x9, x27
    str x9, [fp, #-152]
    movz x9, #32
    str x9, [fp, #-112]
    mov x21, x26
    movz x20, #2
    movz x19, #0
    mov x0, x23
    ldr x1, [fp, #-152]
    ldr x2, [fp, #-112]
    mov x3, x21
    mov x4, x20
    bl _q80GemvSimd
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_427_12
    b LBB_427_13
LBB_427_11:
    mov x24, x22
    b LBB_427_2
LBB_427_12:
    mov x22, x26
    movz x21, #2
    movz x19, #0
    mov x0, x22
    mov x1, x21
    bl _printOutput
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_427_14
    b LBB_427_15
LBB_427_13:
    mov x24, x20
    b LBB_427_2
LBB_427_14:
    mov x9, x27
    str x9, [fp, #-144]
    movz x9, #32
    str x9, [fp, #-104]
    mov x21, x26
    movz x20, #2
    movz x19, #0
    mov x0, x23
    ldr x1, [fp, #-144]
    ldr x2, [fp, #-104]
    mov x3, x21
    mov x4, x20
    bl _q80Gemv
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_427_16
    b LBB_427_17
LBB_427_15:
    mov x24, x22
    b LBB_427_2
LBB_427_16:
    mov x22, x26
    movz x21, #2
    movz x19, #0
    mov x0, x22
    mov x1, x21
    bl _printOutput
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_427_18
    b LBB_427_19
LBB_427_17:
    mov x24, x20
    b LBB_427_2
LBB_427_18:
    mov x9, x27
    str x9, [fp, #-176]
    movz x9, #2
    str x9, [fp, #-136]
    movz x9, #32
    str x9, [fp, #-96]
    mov x21, x26
    movz x20, #2
    movz x19, #0
    mov x0, x23
    ldr x1, [fp, #-176]
    ldr x2, [fp, #-136]
    ldr x3, [fp, #-96]
    mov x4, x21
    mov x5, x20
    bl _q80Gemm
    mov x20, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_427_20
    b LBB_427_21
LBB_427_19:
    mov x24, x22
    b LBB_427_2
LBB_427_20:
    mov x22, x26
    movz x21, #4
    movz x19, #0
    mov x0, x22
    mov x1, x21
    bl _printOutput
    mov x21, x0
    mov x22, x19
    cmp x22, #0
    b.eq LBB_427_22
    b LBB_427_23
LBB_427_21:
    mov x24, x20
    b LBB_427_2
LBB_427_22:
    ldr x9, [fp, #-232]
    str x9, [fp, #-88]
    movz x21, #0
    movz x20, #2
    ldr x0, [fp, #-88]
    mov x1, x21
    mov x2, x20
    movz x19, #0
    mov x0, x23
    bl _q80ValidateView
    mov x21, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_427_24
    b LBB_427_25
LBB_427_23:
    mov x24, x22
    b LBB_427_2
LBB_427_24:
    mov x0, x21
    bl _rt_print_int
    movz x0, #32
    bl _rt_alloc
    mov x22, x0
    mov x0, x22
    movz x1, #0
    movz x2, #4
    mov x0, x22
    movz x1, #8
    movz x2, #4
    movz x21, #0
    movk x21, #16368, lsl #48
    movz x0, #0
    mov x1, x21
    movz x21, #0
    movk x21, #16384, lsl #48
    movz x0, #1
    mov x1, x21
    movz x21, #0
    movk x21, #16392, lsl #48
    movz x0, #2
    mov x1, x21
    movz x21, #0
    movk x21, #16400, lsl #48
    movz x0, #3
    mov x1, x21
    movz x0, #32
    bl _rt_alloc
    mov x21, x0
    mov x0, x21
    movz x1, #0
    movz x2, #2
    mov x0, x21
    movz x1, #8
    movz x2, #2
    movz x23, #0
    movk x23, #16368, lsl #48
    movz x0, #0
    mov x1, x23
    movz x23, #0
    movk x23, #16368, lsl #48
    movz x0, #1
    mov x1, x23
    movz x0, #8
    movz x23, #0
    movz x22, #0
    add x22, x23, x22
    mov x0, x22
    movz x23, #1
    movz x22, #0
    add x22, x23, x22
    mov x0, x22
    mov x0, x26
    bl _vir_free
    mov x21, x0
    mov x0, x27
    bl _vir_free
    mov x21, x0
    ldr x0, [fp, #-232]
    bl _vir_free
    mov x21, x0
    ldr x0, [fp, #-224]
    bl _vir_free
    mov x21, x0
    movz x21, #0
    str x21, [fp, #-240]
    b LBB_427_1
LBB_427_25:
    mov x24, x20
    b LBB_427_2
LBB_427_26:
    b LBB_427_1
    movz x0, #0
    mov sp, fp
    sub sp, sp, #64
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    ldp fp, lr, [sp], #16
    ret

// ── Runtime Stubs ──
.globl _rt_exit
.p2align 2
_rt_exit:
    mov x16, #1
    movk x16, #0x200, lsl #16
    svc #0x80
    ret

.globl _rt_print_int
.p2align 2
_rt_print_int:
    sub sp, sp, #128
    str x1, [sp, #0]
    str x2, [sp, #8]
    str x3, [sp, #16]
    str x4, [sp, #24]
    str x5, [sp, #32]
    str x6, [sp, #40]
    str x16, [sp, #48]
    mov x2, #10
    mov x3, #10
    strb w2, [sp, #127]
    cmp x0, #0
    b.ne 1f
    mov x2, #48
    strb w2, [sp, #126]
    mov x0, #1
    add x1, sp, #126
    mov x2, #2
    b 5f
1:
    add x1, sp, #127
    cmp x0, #0
    cset x4, lt
    cmp x4, #0
    b.eq 2f
    neg x0, x0
2:
    udiv x5, x0, x3
    msub x6, x5, x3, x0
    add x6, x6, #48
    sub x1, x1, #1
    strb w6, [x1]
    mov x0, x5
    cmp x0, #0
    b.ne 2b
    cmp x4, #0
    b.eq 3f
    mov x6, #45
    sub x1, x1, #1
    strb w6, [x1]
3:
    mov x2, x1
    add x5, sp, #128
    sub x3, x5, x1
    mov x0, #1
    mov x1, x2
    mov x2, x3
5:
    mov x16, #4
    movk x16, #0x200, lsl #16
    svc #0x80
    ldr x1, [sp, #0]
    ldr x2, [sp, #8]
    ldr x3, [sp, #16]
    ldr x4, [sp, #24]
    ldr x5, [sp, #32]
    ldr x6, [sp, #40]
    ldr x16, [sp, #48]
    add sp, sp, #128
    ret

.globl _rt_print_str
.p2align 2
_rt_print_str:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    sub sp, sp, #32
    str x19, [sp, #0]
    str x20, [sp, #8]
    mov x19, x0
    mov x20, #0
1:
    ldrb w1, [x19, x20]
    cbz w1, 2f
    add x20, x20, #1
    b 1b
2:
    mov x0, #1
    mov x1, x19
    mov x2, x20
    mov x16, #4
    movk x16, #0x200, lsl #16
    svc #0x80
    mov w3, #10
    strb w3, [sp, #16]
    mov x0, #1
    add x1, sp, #16
    mov x2, #1
    mov x16, #4
    movk x16, #0x200, lsl #16
    svc #0x80
    ldr x19, [sp, #0]
    ldr x20, [sp, #8]
    add sp, sp, #32
    ldp fp, lr, [sp], #16
    ret
.globl _rt_str_cat
.p2align 2
_rt_str_cat:
    mov x9, x0
1:  ldrb w13, [x9]
    cbz w13, 2f
    add x9, x9, #1
    b 1b
2:  sub x2, x9, x0
    mov x10, x1
3:  ldrb w13, [x10]
    cbz w13, 4f
    add x10, x10, #1
    b 3b
4:  sub x3, x10, x1
    add x4, x2, x3
    add x4, x4, #8
    and x4, x4, #-8
    adrp x14, _vir_heap_curr@PAGE
    add x14, x14, _vir_heap_curr@PAGEOFF
    ldr x11, [x14]
    cbnz x11, 5f
    adrp x11, _vir_heap_start@PAGE
    add x11, x11, _vir_heap_start@PAGEOFF
5:  add x12, x11, x4
    str x12, [x14]
    mov x12, x11
    mov x9, x0
6:  ldrb w13, [x9]
    cbz w13, 7f
    strb w13, [x12]
    add x9, x9, #1
    add x12, x12, #1
    b 6b
7:  mov x10, x1
8:  ldrb w13, [x10]
    cbz w13, 9f
    strb w13, [x12]
    add x10, x10, #1
    add x12, x12, #1
    b 8b
9:  strb wzr, [x12]
    mov x0, x11
    ret

.globl _rt_int_to_str
.p2align 2
_rt_int_to_str:
    adrp x14, _vir_heap_curr@PAGE
    add x14, x14, _vir_heap_curr@PAGEOFF
    ldr x11, [x14]
    cbnz x11, 1f
    adrp x11, _vir_heap_start@PAGE
    add x11, x11, _vir_heap_start@PAGEOFF
1:  add x12, x11, #32
    str x12, [x14]
    add x10, x11, #31
    strb wzr, [x10]
    mov x9, x0
    mov x12, #0
    cmp x9, #0
    b.ge 2f
    mov x12, #1
    neg x9, x9
2:  mov x15, #10
3:  udiv x13, x9, x15
    msub x14, x13, x15, x9
    add x14, x14, #48
    sub x10, x10, #1
    strb w14, [x10]
    mov x9, x13
    cbnz x9, 3b
    cbz x12, 4f
    mov x15, #45
    sub x10, x10, #1
    strb w15, [x10]
4:  mov x0, x10
    ret

.globl _rt_bool_to_str
.p2align 2
_rt_bool_to_str:
    mov x9, x0
    adrp x14, _vir_heap_curr@PAGE
    add x14, x14, _vir_heap_curr@PAGEOFF
    ldr x11, [x14]
    cbnz x11, 1f
    adrp x11, _vir_heap_start@PAGE
    add x11, x11, _vir_heap_start@PAGEOFF
1:  add x12, x11, #8
    str x12, [x14]
    cbz x9, 2f
    movz x13, #0x7274
    movk x13, #0x6575, lsl #16
    str x13, [x11]
    mov x0, x11
    ret
2:  movz x13, #0x6166
    movk x13, #0x736c, lsl #16
    movk x13, #0x0065, lsl #32
    str x13, [x11]
    mov x0, x11
    ret

.section __DATA,__bss
.p2align 3
_vir_heap_start:
    .space 1048576
_vir_heap_curr:
    .quad 0

.section __TEXT,__cstring,cstring_literals
vir_str_35_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_35_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 105, 56, 0
vir_str_36_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_36_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 105, 49, 54, 0
vir_str_37_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_37_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 105, 51, 50, 0
vir_str_38_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_38_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 117, 56, 0
vir_str_39_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_39_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 117, 49, 54, 0
vir_str_40_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_40_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 117, 51, 50, 0
vir_str_41_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_41_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 117, 54, 52, 32, 40, 110, 101, 103, 97, 116, 105, 118, 101, 41, 0
vir_str_84_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_84_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 105, 56, 0
vir_str_85_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_85_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 105, 49, 54, 0
vir_str_86_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_86_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 105, 51, 50, 0
vir_str_87_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_87_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 117, 56, 0
vir_str_88_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_88_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 117, 49, 54, 0
vir_str_89_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_89_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 117, 51, 50, 0
vir_str_90_0:
    .byte 112, 97, 110, 105, 99, 0
vir_str_90_1:
    .byte 111, 118, 101, 114, 102, 108, 111, 119, 58, 32, 105, 54, 52, 32, 45, 62, 32, 117, 54, 52, 32, 40, 110, 101, 103, 97, 116, 105, 118, 101, 41, 0
vir_str_216_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_217_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_218_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_219_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_220_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_221_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_222_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_223_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_224_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_224_1:
    .byte 108, 105, 110, 117, 120, 95, 111, 112, 101, 110, 95, 102, 108, 97, 103, 115, 0
vir_str_224_2:
    .byte 100, 97, 114, 119, 105, 110, 95, 111, 112, 101, 110, 95, 102, 108, 97, 103, 115, 0
vir_str_225_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_226_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_227_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_228_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_229_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_230_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_231_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_232_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_233_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_234_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_235_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_236_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_237_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_238_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_239_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_240_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_241_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_242_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_243_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_244_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_245_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_246_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_249_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_250_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_251_0:
    .byte 115, 121, 115, 95, 119, 114, 105, 116, 101, 0
vir_str_252_0:
    .byte 115, 121, 115, 95, 119, 114, 105, 116, 101, 0
vir_str_253_0:
    .byte 115, 121, 115, 95, 111, 112, 101, 110, 0
vir_str_253_1:
    .byte 115, 121, 115, 95, 108, 115, 101, 101, 107, 0
vir_str_253_2:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_253_3:
    .byte 115, 121, 115, 95, 109, 109, 97, 112, 0
vir_str_253_4:
    .byte 115, 121, 115, 95, 99, 108, 111, 115, 101, 0
vir_str_253_5:
    .byte 115, 121, 115, 95, 114, 101, 97, 100, 0
vir_str_254_0:
    .byte 115, 121, 115, 95, 111, 112, 101, 110, 0
vir_str_254_1:
    .byte 115, 121, 115, 95, 119, 114, 105, 116, 101, 0
vir_str_254_2:
    .byte 115, 121, 115, 95, 99, 108, 111, 115, 101, 0
vir_str_298_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_298_1:
    .byte 115, 121, 115, 95, 109, 109, 97, 112, 0
vir_str_299_0:
    .byte 115, 121, 115, 95, 109, 117, 110, 109, 97, 112, 0
vir_str_300_0:
    .byte 115, 121, 115, 95, 112, 108, 97, 116, 102, 111, 114, 109, 0
vir_str_301_0:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0
vir_str_301_1:
    .byte 118, 109, 95, 97, 108, 108, 111, 99, 0
vir_str_302_0:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0
vir_str_302_1:
    .byte 118, 109, 95, 102, 114, 101, 101, 0
vir_str_304_0:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0
vir_str_307_0:
    .byte 112, 97, 103, 101, 95, 102, 114, 101, 101, 0
vir_str_325_0:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 99, 111, 117, 110, 116, 0
vir_str_325_1:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0
vir_str_325_2:
    .byte 115, 121, 115, 95, 101, 120, 105, 116, 0
vir_str_325_3:
    .byte 112, 97, 103, 101, 95, 102, 114, 101, 101, 0
vir_str_326_0:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 99, 111, 117, 110, 116, 0
vir_str_326_1:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 98, 97, 115, 101, 0
vir_str_326_2:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 115, 105, 122, 101, 0
vir_str_333_0:
    .byte 116, 108, 115, 102, 95, 100, 109, 95, 104, 97, 115, 104, 95, 115, 108, 111, 116, 0
vir_str_334_0:
    .byte 116, 108, 115, 102, 95, 100, 109, 95, 104, 97, 115, 104, 95, 115, 108, 111, 116, 0
vir_str_335_0:
    .byte 116, 108, 115, 102, 95, 100, 109, 95, 104, 97, 115, 104, 95, 115, 108, 111, 116, 0
vir_str_335_1:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104, 95, 105, 110, 115, 101, 114, 116, 0
vir_str_336_0:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104, 95, 105, 110, 115, 101, 114, 116, 0
vir_str_336_1:
    .byte 115, 121, 115, 95, 101, 120, 105, 116, 0
vir_str_337_0:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104, 95, 102, 105, 110, 100, 0
vir_str_338_0:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 102, 105, 110, 100, 0
vir_str_338_1:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104, 95, 105, 110, 115, 101, 114, 116, 0
vir_str_338_2:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 104, 97, 115, 104, 95, 114, 101, 109, 111, 118, 101, 0
vir_str_340_0:
    .byte 116, 108, 115, 102, 95, 102, 108, 115, 0
vir_str_341_0:
    .byte 116, 108, 115, 102, 95, 102, 108, 115, 0
vir_str_342_0:
    .byte 116, 108, 115, 102, 95, 102, 108, 115, 0
vir_str_342_1:
    .byte 103, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_342_2:
    .byte 116, 108, 115, 102, 95, 102, 102, 115, 0
vir_str_342_3:
    .byte 103, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_342_4:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0
vir_str_343_0:
    .byte 116, 108, 115, 102, 95, 109, 97, 112, 112, 105, 110, 103, 95, 98, 105, 110, 0
vir_str_343_1:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0
vir_str_343_2:
    .byte 115, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0
vir_str_343_3:
    .byte 103, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_343_4:
    .byte 115, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_343_5:
    .byte 103, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_343_6:
    .byte 115, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_344_0:
    .byte 116, 108, 115, 102, 95, 109, 97, 112, 112, 105, 110, 103, 95, 98, 105, 110, 0
vir_str_344_1:
    .byte 115, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0
vir_str_344_2:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0
vir_str_344_3:
    .byte 103, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_344_4:
    .byte 115, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_344_5:
    .byte 103, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_344_6:
    .byte 115, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_345_0:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0
vir_str_345_1:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0
vir_str_345_2:
    .byte 116, 108, 115, 102, 95, 105, 110, 115, 101, 114, 116, 95, 98, 108, 111, 99, 107, 0
vir_str_345_3:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 97, 100, 100, 0
vir_str_346_0:
    .byte 104, 101, 97, 112, 95, 105, 110, 105, 116, 0
vir_str_346_1:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0
vir_str_346_2:
    .byte 118, 109, 95, 97, 108, 108, 111, 99, 0
vir_str_346_3:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 97, 100, 100, 0
vir_str_346_4:
    .byte 116, 108, 115, 102, 95, 115, 101, 97, 114, 99, 104, 95, 115, 117, 105, 116, 97, 98, 108, 101, 95, 98, 105, 110, 0
vir_str_346_5:
    .byte 112, 97, 103, 101, 95, 97, 108, 108, 111, 99, 0
vir_str_346_6:
    .byte 116, 108, 115, 102, 95, 105, 110, 115, 101, 114, 116, 95, 98, 108, 111, 99, 107, 0
vir_str_346_7:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 97, 100, 100, 0
vir_str_346_8:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0
vir_str_346_9:
    .byte 116, 108, 115, 102, 95, 114, 101, 109, 111, 118, 101, 95, 98, 108, 111, 99, 107, 0
vir_str_347_0:
    .byte 115, 121, 115, 95, 101, 120, 105, 116, 0
vir_str_347_1:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 102, 105, 110, 100, 0
vir_str_347_2:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 102, 105, 110, 100, 0
vir_str_347_3:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 114, 101, 109, 111, 118, 101, 0
vir_str_347_4:
    .byte 114, 116, 95, 112, 97, 103, 101, 95, 115, 105, 122, 101, 0
vir_str_347_5:
    .byte 118, 109, 95, 102, 114, 101, 101, 0
vir_str_347_6:
    .byte 116, 108, 115, 102, 95, 114, 101, 109, 111, 118, 101, 95, 98, 108, 111, 99, 107, 0
vir_str_347_7:
    .byte 116, 108, 115, 102, 95, 105, 110, 115, 101, 114, 116, 95, 98, 108, 111, 99, 107, 0
vir_str_348_0:
    .byte 104, 101, 97, 112, 95, 97, 108, 108, 111, 99, 0
vir_str_348_1:
    .byte 104, 101, 97, 112, 95, 102, 114, 101, 101, 0
vir_str_348_2:
    .byte 116, 108, 115, 102, 95, 114, 101, 109, 111, 118, 101, 95, 98, 108, 111, 99, 107, 0
vir_str_348_3:
    .byte 116, 108, 115, 102, 95, 105, 110, 115, 101, 114, 116, 95, 98, 108, 111, 99, 107, 0
vir_str_349_0:
    .byte 103, 101, 116, 95, 102, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_349_1:
    .byte 103, 101, 116, 95, 115, 108, 95, 98, 105, 116, 109, 97, 112, 0
vir_str_349_2:
    .byte 103, 101, 116, 95, 98, 105, 110, 95, 104, 101, 97, 100, 0
vir_str_349_3:
    .byte 116, 108, 115, 102, 95, 109, 97, 112, 112, 105, 110, 103, 95, 98, 105, 110, 0
vir_str_349_4:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 99, 111, 117, 110, 116, 0
vir_str_349_5:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 98, 97, 115, 101, 0
vir_str_349_6:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 115, 105, 122, 101, 0
vir_str_350_0:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 99, 111, 117, 110, 116, 0
vir_str_350_1:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 98, 97, 115, 101, 0
vir_str_350_2:
    .byte 116, 108, 115, 102, 95, 115, 101, 103, 95, 115, 105, 122, 101, 0
vir_str_350_3:
    .byte 112, 97, 103, 101, 95, 102, 114, 101, 101, 0
vir_str_350_4:
    .byte 116, 108, 115, 102, 95, 100, 105, 114, 101, 99, 116, 95, 99, 111, 117, 110, 116, 0
vir_str_350_5:
    .byte 118, 109, 95, 102, 114, 101, 101, 0
vir_str_352_0:
    .byte 104, 101, 97, 112, 95, 105, 110, 105, 116, 0
vir_str_352_1:
    .byte 104, 101, 97, 112, 95, 97, 108, 108, 111, 99, 0
vir_str_353_0:
    .byte 104, 101, 97, 112, 95, 102, 114, 101, 101, 0
vir_str_354_0:
    .byte 104, 101, 97, 112, 95, 105, 110, 105, 116, 0
vir_str_354_1:
    .byte 104, 101, 97, 112, 95, 114, 101, 97, 108, 108, 111, 99, 0
vir_str_355_0:
    .byte 118, 105, 114, 95, 97, 108, 108, 111, 99, 0
vir_str_356_0:
    .byte 118, 105, 114, 95, 102, 114, 101, 101, 0
vir_str_357_0:
    .byte 118, 105, 114, 95, 114, 101, 97, 108, 108, 111, 99, 0
vir_str_358_0:
    .byte 118, 105, 114, 95, 97, 108, 108, 111, 99, 0
vir_str_359_0:
    .byte 114, 116, 95, 112, 114, 111, 109, 111, 116, 101, 95, 103, 114, 97, 112, 104, 0
vir_str_401_0:
    .byte 113, 56, 48, 82, 101, 113, 117, 105, 114, 101, 100, 82, 111, 119, 66, 121, 116, 101, 115, 0
vir_str_402_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 86, 105, 101, 119, 0
vir_str_405_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 86, 105, 101, 119, 0
vir_str_406_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 75, 101, 114, 110, 101, 108, 66, 117, 102, 102, 101, 114, 115, 0
vir_str_406_1:
    .byte 113, 56, 48, 66, 108, 111, 99, 107, 65, 100, 100, 114, 101, 115, 115, 0
vir_str_406_2:
    .byte 113, 56, 48, 83, 105, 103, 110, 101, 100, 66, 121, 116, 101, 0
vir_str_407_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 75, 101, 114, 110, 101, 108, 66, 117, 102, 102, 101, 114, 115, 0
vir_str_407_1:
    .byte 113, 56, 48, 66, 108, 111, 99, 107, 65, 100, 100, 114, 101, 115, 115, 0
vir_str_407_2:
    .byte 113, 56, 48, 83, 105, 103, 110, 101, 100, 66, 121, 116, 101, 0
vir_str_408_0:
    .byte 113, 56, 48, 71, 101, 109, 118, 83, 105, 109, 100, 0
vir_str_409_0:
    .byte 113, 56, 48, 71, 101, 109, 118, 83, 105, 109, 100, 0
vir_str_410_0:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 86, 105, 101, 119, 0
vir_str_410_1:
    .byte 113, 56, 48, 71, 101, 109, 118, 0
vir_str_426_0:
    .byte 113, 56, 48, 67, 114, 101, 97, 116, 101, 86, 105, 101, 119, 0
vir_str_426_1:
    .byte 113, 56, 48, 71, 101, 109, 118, 83, 99, 97, 108, 97, 114, 0
vir_str_426_2:
    .byte 112, 114, 105, 110, 116, 79, 117, 116, 112, 117, 116, 0
vir_str_426_3:
    .byte 113, 56, 48, 71, 101, 109, 118, 83, 105, 109, 100, 0
vir_str_426_4:
    .byte 113, 56, 48, 71, 101, 109, 118, 0
vir_str_426_5:
    .byte 113, 56, 48, 71, 101, 109, 109, 0
vir_str_426_6:
    .byte 113, 56, 48, 86, 97, 108, 105, 100, 97, 116, 101, 86, 105, 101, 119, 0
