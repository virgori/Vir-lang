// virc-entry: _start
// Target: Linux ARM64 (GNU ELF)
.text

.globl __vir_global_init
.type __vir_global_init, %function
.p2align 2
__vir_global_init:
    ldr x9, [x28, #32760]
    add x9, x9, #80
    cmp sp, x9
    b.hi .LBB_0_9999
    bl __vir_stack_overflow
.LBB_0_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
.LBB_0_0:
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
.size __vir_global_init, .-__vir_global_init

.globl main
.type main, %function
.p2align 2
main:
    ldr x9, [x28, #32760]
    add x9, x9, #208
    cmp sp, x9
    b.hi .LBB_2_9999
    bl __vir_stack_overflow
.LBB_2_9999:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    stp x20, x21, [sp, #-16]!
    stp x22, x23, [sp, #-16]!
    stp x24, x25, [sp, #-16]!
    stp x26, x27, [sp, #-16]!
    sub sp, sp, #128
.LBB_2_0:
    movz x20, #0
    stur x20, [fp, #-96]
    movz x20, #0
    movz x20, #0
    movz x20, #7
    movz x19, #0
    movz x0, #65529
    movk x0, #65535, lsl #16
    movk x0, #65535, lsl #32
    movk x0, #65535, lsl #48
    bl abs
    sxtw x0, w0
    mov x20, x0
    mov x0, x20
    bl rt_print_int
    movz x20, #0
    movz x20, #11
    movz x19, #0
    movz x0, #65525
    movk x0, #65535, lsl #16
    movk x0, #65535, lsl #32
    movk x0, #65535, lsl #48
    bl abs
    sxtw x0, w0
    mov x20, x0
    mov x0, x20
    bl rt_print_int
    movz x21, #0
    movz x20, #0
    movk x20, #0, lsl #16
    movk x20, #0, lsl #32
    movk x20, #16388, lsl #48
    fmov d0, x21
    fmov d1, x20
    fsub d0, d0, d1
    fmov x20, d0
    movz x19, #0
    fmov d0, x20
    bl fabs
    fmov x0, d0
    mov x20, x0
    mov x0, x20
    bl rt_print_float
    movz x21, #0
    movk x21, #0, lsl #16
    movk x21, #0, lsl #32
    movk x21, #16360, lsl #48
    movz x20, #3
    movz x19, #0
    fmov d0, x21
    mov x0, x20
    bl ldexp
    fmov x0, d0
    mov x20, x0
    mov x0, x20
    bl rt_print_float
    movz x20, #20
    stur x20, [fp, #-88]
    movz x20, #0
    stur x20, [fp, #-104]
    movz x9, #0
    stur x9, [fp, #-112]
    movz x27, #0
    movz x26, #0
    movz x25, #0
    movz x24, #0
    movz x23, #0
    movz x22, #0
    movz x19, #0
    ldur x21, [fp, #-88]
    mov x0, x21
    ldur x20, [fp, #-104]
    mov x1, x20
    ldur x2, [fp, #-112]
    mov x3, x27
    mov x4, x26
    mov x5, x25
    mov x6, x24
    mov x7, x23
    sub sp, sp, #16
    str x22, [sp]
    bl syscall
    add sp, sp, #16
    mov x21, x0
    movz x20, #0
    cmp x21, x20
    cset x20, gt
    mov x0, x20
    bl rt_print_bool
    movz x22, #1
    adrp x20, vir_str_1_5
    add x20, x20, :lo12:vir_str_1_5
    mov x21, x20
    movz x20, #2
    movz x19, #0
    mov x0, x22
    mov x1, x21
    mov x2, x20
    bl write
    mov x20, x0
    b .LBB_2_1
.LBB_2_1:
    movz x19, #0
    ldur x20, [fp, #-96]
    mov x0, x20
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
.LBB_2_2:
    mov x19, x20
    brk #1
    movz x0, #0
    add sp, sp, #128
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
.size main, .-main

// ── Runtime Stubs ──
.globl rt_exit
.type rt_exit, %function
.p2align 2
rt_exit:
    mov x8, #93
    svc #0
    ret
.size rt_exit, .-rt_exit

.globl rt_syscall
.type rt_syscall, %function
.p2align 2
rt_syscall:
    mov x8, x0
    mov x0, x1
    mov x1, x2
    mov x2, x3
    mov x3, x4
    mov x4, x5
    mov x5, x6
    svc #0
    ret
.size rt_syscall, .-rt_syscall

.globl rt_print_int
.type rt_print_int, %function
.p2align 2
rt_print_int:
    sub sp, sp, #128
    str x1, [sp, #0]
    str x2, [sp, #8]
    str x3, [sp, #16]
    str x4, [sp, #24]
    str x5, [sp, #32]
    str x6, [sp, #40]
    mov x2, #10
    mov x3, #10
    strb w2, [sp, #127]
    cmp x0, #0
    b.ne .L_print_nz
    mov x2, #48
    strb w2, [sp, #126]
    mov x0, #1
    add x1, sp, #126
    mov x2, #2
    b .L_print_sc
.L_print_nz:
    add x1, sp, #127
    cmp x0, #0
    cset x4, lt
    cmp x4, #0
    b.eq .L_print_lp
    neg x0, x0
.L_print_lp:
    sdiv x5, x0, x3
    msub x6, x5, x3, x0
    add x6, x6, #48
    sub x1, x1, #1
    strb w6, [x1]
    mov x0, x5
    cmp x0, #0
    b.ne .L_print_lp
    cmp x4, #0
    b.eq .L_print_fn
    mov x6, #45
    sub x1, x1, #1
    strb w6, [x1]
.L_print_fn:
    mov x2, x1
    add x5, sp, #128
    sub x3, x5, x1
    mov x0, #1
    mov x1, x2
    mov x2, x3
.L_print_sc:
    mov x8, #64
    svc #0
    ldr x1, [sp, #0]
    ldr x2, [sp, #8]
    ldr x3, [sp, #16]
    ldr x4, [sp, #24]
    ldr x5, [sp, #32]
    ldr x6, [sp, #40]
    add sp, sp, #128
    ret
.size rt_print_int, .-rt_print_int

.globl rt_print_str
.type rt_print_str, %function
.p2align 2
rt_print_str:
    stp fp, lr, [sp, #-16]!
    mov fp, sp
    sub sp, sp, #32
    str x19, [sp, #0]
    str x20, [sp, #8]
    mov x19, x0
    mov x20, #0
.L_pstr_1:
    ldrb w1, [x19, x20]
    cbz w1, .L_pstr_2
    add x20, x20, #1
    b .L_pstr_1
.L_pstr_2:
    cbz x20, .L_pstr_nl
    mov x0, #1
    mov x1, x19
    mov x2, x20
    mov x8, #64
    svc #0
.L_pstr_nl:
    mov w3, #10
    strb w3, [sp, #16]
    mov x0, #1
    add x1, sp, #16
    mov x2, #1
    mov x8, #64
    svc #0
    ldr x19, [sp, #0]
    ldr x20, [sp, #8]
    add sp, sp, #32
    ldp fp, lr, [sp], #16
    ret
.size rt_print_str, .-rt_print_str
.globl rt_str_eq
.type rt_str_eq, %function
.p2align 2
rt_str_eq:
    cmp x0, x1
    b.eq .L_gelf_seq_true
    cbz x0, .L_gelf_seq_false
    cbz x1, .L_gelf_seq_false
    ldr x2, [x0, #-8]
    ldr x3, [x1, #-8]
    cmp x2, x3
    b.ne .L_gelf_seq_false
    cbz x2, .L_gelf_seq_true
.L_gelf_seq_loop:
    ldrb w9, [x0]
    ldrb w10, [x1]
    cmp w9, w10
    b.ne .L_gelf_seq_false
    add x0, x0, #1
    add x1, x1, #1
    subs x2, x2, #1
    b.ne .L_gelf_seq_loop
    b .L_gelf_seq_true
.L_gelf_seq_false:
    mov x0, #0
    ret
.L_gelf_seq_true:
    mov x0, #1
    ret
.size rt_str_eq, .-rt_str_eq

.globl rt_alloc
.type rt_alloc, %function
.p2align 2
rt_alloc:
    add x9, x0, #15
    and x9, x9, #-16
    adrp x10, _vir_heap_curr
    add x10, x10, :lo12:_vir_heap_curr
    ldr x0, [x10]
    cbnz x0, .L_gelf_alloc_ready
    adrp x0, _vir_heap_start
    add x0, x0, :lo12:_vir_heap_start
.L_gelf_alloc_ready:
    add x11, x0, x9
    str x11, [x10]
    ret
.size rt_alloc, .-rt_alloc

.globl rt_str_cat
.type rt_str_cat, %function
.p2align 2
rt_str_cat:
    mov x9, x0
.L_gelf_ca1:
    ldrb w13, [x9]
    cbz w13, .L_gelf_ca2
    add x9, x9, #1
    b .L_gelf_ca1
.L_gelf_ca2:
    sub x2, x9, x0
    mov x10, x1
.L_gelf_cb1:
    ldrb w13, [x10]
    cbz w13, .L_gelf_cb2
    add x10, x10, #1
    b .L_gelf_cb1
.L_gelf_cb2:
    sub x3, x10, x1
    add x4, x2, x3
    add x4, x4, #8
    and x4, x4, #-8
    adrp x14, _vir_heap_curr
    add x14, x14, :lo12:_vir_heap_curr
    ldr x11, [x14]
    cbnz x11, .L_gelf_ch1
    adrp x11, _vir_heap_start
    add x11, x11, :lo12:_vir_heap_start
.L_gelf_ch1:
    add x12, x11, x4
    str x12, [x14]
    mov x12, x11
    mov x9, x0
.L_gelf_cca:
    ldrb w13, [x9]
    cbz w13, .L_gelf_ccb
    strb w13, [x12]
    add x9, x9, #1
    add x12, x12, #1
    b .L_gelf_cca
.L_gelf_ccb:
    mov x10, x1
.L_gelf_ccb1:
    ldrb w13, [x10]
    cbz w13, .L_gelf_cce
    strb w13, [x12]
    add x10, x10, #1
    add x12, x12, #1
    b .L_gelf_ccb1
.L_gelf_cce:
    strb wzr, [x12]
    mov x0, x11
    ret
.size rt_str_cat, .-rt_str_cat

.globl rt_int_to_str
.type rt_int_to_str, %function
.p2align 2
rt_int_to_str:
    adrp x14, _vir_heap_curr
    add x14, x14, :lo12:_vir_heap_curr
    ldr x11, [x14]
    cbnz x11, .L_gelf_ih1
    adrp x11, _vir_heap_start
    add x11, x11, :lo12:_vir_heap_start
.L_gelf_ih1:
    add x12, x11, #40
    str x12, [x14]
    add x10, x11, #39
    strb wzr, [x10]
    mov x9, x0
    mov x12, #0
    cmp x9, #0
    b.ge .L_gelf_ipos
    mov x12, #1
    neg x9, x9
.L_gelf_ipos:
    mov x15, #10
.L_gelf_iloop:
    udiv x13, x9, x15
    msub x14, x13, x15, x9
    add x14, x14, #48
    sub x10, x10, #1
    strb w14, [x10]
    mov x9, x13
    cbnz x9, .L_gelf_iloop
    cbz x12, .L_gelf_idone
    mov x15, #45
    sub x10, x10, #1
    strb w15, [x10]
.L_gelf_idone:
    add x2, x11, #39
    sub x2, x2, x10
    str x2, [x11]
    add x13, x11, #8
    add x14, x2, #1
.L_gelf_icopy:
    ldrb w15, [x10]
    strb w15, [x13]
    add x10, x10, #1
    add x13, x13, #1
    subs x14, x14, #1
    b.ne .L_gelf_icopy
    add x0, x11, #8
    ret
.size rt_int_to_str, .-rt_int_to_str

.globl rt_bool_to_str
.type rt_bool_to_str, %function
.p2align 2
rt_bool_to_str:
    cbz x0, .L_gelf_bool_false
    adr x0, .L_gelf_bool_true_text
    ret
.L_gelf_bool_false:
    adr x0, .L_gelf_bool_false_text
    ret
.p2align 3
    .quad 4
.L_gelf_bool_true_text:
    .asciz "true"
.p2align 3
    .quad 5
.L_gelf_bool_false_text:
    .asciz "false"

.globl _start
.type _start, %function
.p2align 2
_start:
    bl __vir_global_init
    bl main
    mov x8, #93
    svc #0
.size _start, .-_start

.section .bss
.p2align 3
_vir_heap_start:
    .space 1048576
_vir_heap_curr:
    .quad 0
_vir_globals:
    .space 32768

.section .rodata
.p2align 3
.p2align 3
    .byte 3, 0, 0, 0, 0, 0, 0, 0
vir_str_1_0:
    .byte 97, 98, 115, 0
.p2align 3
    .byte 4, 0, 0, 0, 0, 0, 0, 0
vir_str_1_1:
    .byte 102, 97, 98, 115, 0
.p2align 3
    .byte 5, 0, 0, 0, 0, 0, 0, 0
vir_str_1_2:
    .byte 108, 100, 101, 120, 112, 0
.p2align 3
    .byte 7, 0, 0, 0, 0, 0, 0, 0
vir_str_1_3:
    .byte 115, 121, 115, 99, 97, 108, 108, 0
.p2align 3
    .byte 5, 0, 0, 0, 0, 0, 0, 0
vir_str_1_4:
    .byte 119, 114, 105, 116, 101, 0
.p2align 3
    .byte 2, 0, 0, 0, 0, 0, 0, 0
vir_str_1_5:
    .byte 33, 10, 0
