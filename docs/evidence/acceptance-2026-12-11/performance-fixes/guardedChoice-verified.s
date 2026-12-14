_guardedChoice:
    ldr x9, [x28, #32760]
    add x9, x9, #64
    cmp sp, x9
    b.hi LBB_4_9999
    bl ___vir_stack_overflow
LBB_4_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
LBB_4_0:
    mov x25, x0
    cmp x25, #1
    b.gt LBB_4_3
    movz x21, #0
    b LBB_4_4
LBB_4_1:
    movz x19, #0
    mov x0, x22
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_4_2:
LBB_4_3:
    movz x10, #1
    and x24, x25, x10
    lsr x23, x25, #1
    add x20, x25, x25, lsl #1
    add x20, x20, #1
    cmp x24, #0
    csel x20, x23, x20, eq
    b LBB_4_7
LBB_4_4:
    mov x22, x21
    b LBB_4_1
LBB_4_5:
LBB_4_6:
LBB_4_7:
    mov x21, x20
    b LBB_4_4
LBB_4_8:
    movz x0, #0
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

