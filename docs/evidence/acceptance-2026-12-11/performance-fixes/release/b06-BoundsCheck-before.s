_kernelBoundsCheck:
    ldr x9, [x28, #32760]
    add x9, x9, #192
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
    sub sp, sp, #112
LBB_10_0:
    mov x20, x0
    stur x20, [fp, #-88]
    mov x25, x1
    mov x24, x2
    movz x21, #0
    movz x23, #0
    b LBB_10_3
LBB_10_1:
    movz x19, #0
    ldur x0, [fp, #-96]
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_10_2:
LBB_10_3:
    cmp x23, x24
    cset x20, lt
    cmp x20, #0
    b.eq LBB_10_5
LBB_10_4:
    mov x20, x21
    movz x26, #0
    b LBB_10_6
LBB_10_5:
    mov x22, x21
    stur x22, [fp, #-96]
    b LBB_10_1
LBB_10_6:
    cmp x26, x25
    cset x22, lt
    cmp x22, #0
    b.eq LBB_10_8
LBB_10_7:
    movz x10, #3
    lsl x27, x26, x10
    ldur x22, [fp, #-88]
    mov x0, x22
    mov x1, x27
    add x9, x0, x1
    ldr x0, [x9]
    mov x22, x0
    add x20, x20, x22
    add x26, x26, #1
    b LBB_10_6
LBB_10_8:
    add x23, x23, #1
    mov x21, x20
    b LBB_10_3
LBB_10_9:
    movz x0, #0
    add sp, sp, #112
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

