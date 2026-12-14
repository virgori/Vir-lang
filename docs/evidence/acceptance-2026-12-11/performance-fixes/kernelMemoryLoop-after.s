_kernelMemoryLoop:
    ldr x9, [x28, #32760]
    add x9, x9, #176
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
    sub sp, sp, #96
LBB_8_0:
    mov x25, x0
    mov x24, x1
    mov x23, x2
    movz x22, #0
    b LBB_8_3
LBB_8_1:
    movz x19, #0
    ldur x0, [fp, #-88]
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_8_2:
LBB_8_3:
    cmp x22, x23
    cset x20, lt
    cbz x20, LBB_8_5
LBB_8_4:
    movz x21, #1
    b LBB_8_6
LBB_8_5:
    sub x20, x24, #1
    lsl x20, x20, #3
    add x20, x25, x20
    ldr x20, [x20]
    stur x20, [fp, #-88]
    b LBB_8_1
LBB_8_6:
    cmp x21, x24
    cset x20, lt
    cbz x20, LBB_8_8
LBB_8_7:
    sub x20, x21, #1
    lsl x20, x20, #3
    add x20, x25, x20
    ldr x27, [x20]
    lsl x20, x21, #3
    add x26, x25, x20
    ldr x26, [x26]
    movz x10, #3
    mul x27, x27, x10
    add x26, x27, x26
    add x26, x26, #7
    mov x0, x25
    mov x1, x20
    mov x2, x26
    add x9, x0, x1
    str x2, [x9]
    add x21, x21, #1
    b LBB_8_6
LBB_8_8:
    add x22, x22, #1
    b LBB_8_3
LBB_8_9:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

