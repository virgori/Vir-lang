_kernelBranchLoop:
    ldr x9, [x28, #32760]
    add x9, x9, #80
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
LBB_12_0:
    mov x25, x0
    movz x20, #0
    movz x22, #1
    b LBB_12_3
LBB_12_1:
    movz x19, #0
    mov x0, x21
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_12_2:
LBB_12_3:
    cmp x22, x25
    cset x23, le
    cmp x23, #0
    b.eq LBB_12_5
LBB_12_4:
    mov x23, x22
    movz x24, #0
    b LBB_12_6
LBB_12_5:
    mov x21, x20
    b LBB_12_1
LBB_12_6:
    movz x10, #1
    cmp x23, x10
    cset x27, gt
    movz x10, #100
    cmp x24, x10
    cset x26, lt
    and x26, x27, x26
    cmp x26, #0
    b.eq LBB_12_8
LBB_12_7:
    movz x10, #1
    and x26, x23, x10
    movz x10, #0
    cmp x26, x10
    cset x26, eq
    cmp x26, #0
    b.ne LBB_12_9
    b LBB_12_10
LBB_12_8:
    add x20, x20, x24
    add x22, x22, #1
    b LBB_12_3
LBB_12_9:
    movz x10, #2
    sdiv x23, x23, x10
    b LBB_12_11
LBB_12_10:
    movz x9, #3
    mul x26, x9, x23
    add x23, x26, #1
LBB_12_11:
    add x24, x24, #1
    b LBB_12_6
LBB_12_12:
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

