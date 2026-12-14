_kernelBranchLoop:
    ldr x9, [x28, #32760]
    add x9, x9, #176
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
    sub sp, sp, #96
LBB_12_0:
    mov x25, x0
    movz x22, #0
    movz x23, #1
    b LBB_12_3
LBB_12_1:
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
LBB_12_2:
LBB_12_3:
    cmp x23, x25
    b.gt LBB_12_5
LBB_12_4:
    mov x21, x23
    movz x24, #0
    b LBB_12_6
LBB_12_5:
    mov x20, x22
    stur x20, [fp, #-88]
    b LBB_12_1
LBB_12_6:
    cmp x21, #1
    b.le LBB_12_8
    cmp x24, #100
    b.ge LBB_12_8
LBB_12_7:
    movz x10, #1
    and x26, x21, x10
    lsr x20, x21, #1
    add x27, x21, x21, lsl #1
    add x27, x27, #1
    cmp x26, #0
    csel x20, x20, x27, eq
    b LBB_12_11
LBB_12_8:
    add x22, x22, x24
    add x23, x23, #1
    b LBB_12_3
LBB_12_9:
LBB_12_10:
LBB_12_11:
    add x24, x24, #1
    mov x21, x20
    b LBB_12_6
LBB_12_12:
    movz x0, #0
    add sp, sp, #96
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

