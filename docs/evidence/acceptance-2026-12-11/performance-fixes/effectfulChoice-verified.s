_effectfulChoice:
    ldr x9, [x28, #32760]
    add x9, x9, #64
    cmp sp, x9
    b.hi LBB_5_9999
    bl ___vir_stack_overflow
LBB_5_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
LBB_5_0:
    mov x22, x0
    cmp x22, #1
    b.gt LBB_5_3
    movz x23, #0
    b LBB_5_4
LBB_5_1:
    movz x19, #0
    mov x0, x24
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_5_2:
    mov x19, x21
    movz x0, #0
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_5_3:
    tst x22, #1
    b.eq LBB_5_5
    b LBB_5_6
LBB_5_4:
    mov x24, x23
    b LBB_5_1
LBB_5_5:
    lsr x23, x22, #1
    b LBB_5_7
LBB_5_6:
    movz x19, #0
    mov x0, x22
    bl _recordSelectedArm
    mov x22, x0
    mov x20, x19
    cbz x20, LBB_5_8
    b LBB_5_9
LBB_5_7:
    b LBB_5_4
LBB_5_8:
    mov x23, x22
    b LBB_5_7
LBB_5_9:
    mov x21, x20
    b LBB_5_2
LBB_5_10:
    movz x0, #0
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

