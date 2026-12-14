// virc-entry: _start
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
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret

.globl _exponential
.p2align 2
_exponential:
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
    movz x21, #0
    movz x20, #0
    b LBB_2_1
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
    mov x19, x20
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
    movz x24, #0
    movz x20, #0
    movz x20, #0
    movk x20, #0, lsl #16
    movk x20, #0, lsl #32
    movk x20, #16368, lsl #48
    movz x19, #0
    mov x0, x20
    bl _exponential
    mov x23, x0
    mov x20, x19
    cmp x20, #0
    b.eq LBB_3_3
    b LBB_3_4
LBB_3_1:
    movz x19, #0
    mov x0, x24
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
    ldp fp, lr, [sp], #16
    ret
LBB_3_2:
    mov x19, x21
    brk #1
LBB_3_3:
    fmov d0, x23
    movz x11, #0
    movk x11, #0, lsl #16
    movk x11, #0, lsl #32
    movk x11, #50144, lsl #48
    fmov d1, x11
    fcmp d0, d1
    b.lt LBB_3_5
    b.vs LBB_3_5
    movz x11, #0
    movk x11, #0, lsl #16
    movk x11, #0, lsl #32
    movk x11, #17376, lsl #48
    fmov d1, x11
    fcmp d0, d1
    b.ge LBB_3_5
    b.vs LBB_3_5
    fcvtzs x22, d0
    b LBB_3_6
LBB_3_5:
    brk #2
LBB_3_6:
    mov x0, x22
    bl _rt_print_int
    b LBB_3_1
LBB_3_4:
    mov x21, x20
    b LBB_3_2
    movz x0, #0
    ldp x26, x27, [sp], #16
    ldp x24, x25, [sp], #16
    ldp x22, x23, [sp], #16
    ldp x20, x21, [sp], #16
    add sp, fp, #0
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

.globl _rt_syscall
.p2align 2
_rt_syscall:
    mov x16, x0
    movk x16, #0x200, lsl #16
    mov x0, x1
    mov x1, x2
    mov x2, x3
    mov x3, x4
    mov x4, x5
    mov x5, x6
    svc #0x80
    b.cc 1f
    neg x0, x0
1:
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
    cbz x20, 3f
    mov x0, #1
    mov x1, x19
    mov x2, x20
    mov x16, #4
    movk x16, #0x200, lsl #16
    svc #0x80
3:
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
    cbz x0, 10f
    ldr x2, [x0, #-8]
    b 11f
10: mov x2, #0
11: cbz x1, 12f
    ldr x3, [x1, #-8]
    b 13f
12: mov x3, #0
13: add x4, x2, x3
    add x4, x4, #9
    add x4, x4, #7
    and x4, x4, #-8
    adrp x14, _vir_heap_curr@PAGE
    add x14, x14, _vir_heap_curr@PAGEOFF
    ldr x11, [x14]
    cbnz x11, 5f
    adrp x11, _vir_heap_start@PAGE
    add x11, x11, _vir_heap_start@PAGEOFF
5:  add x12, x11, x4
    str x12, [x14]
    add x5, x2, x3
    str x5, [x11]
    add x12, x11, #8
    mov x9, x0
    cbz x2, 7f
6:  ldrb w13, [x9]
    strb w13, [x12]
    add x9, x9, #1
    add x12, x12, #1
    subs x2, x2, #1
    b.ne 6b
7:  mov x10, x1
    cbz x3, 9f
8:  ldrb w13, [x10]
    strb w13, [x12]
    add x10, x10, #1
    add x12, x12, #1
    subs x3, x3, #1
    b.ne 8b
9:  strb wzr, [x12]
    add x0, x11, #8
    ret

.globl _rt_str_eq
.p2align 2
_rt_str_eq:
    cmp x0, x1
    b.eq 2f
    cbz x0, 3f
    cbz x1, 3f
    ldr x2, [x0, #-8]
    ldr x3, [x1, #-8]
    cmp x2, x3
    b.ne 3f
    cbz x2, 2f
1:  ldrb w9, [x0]
    ldrb w10, [x1]
    cmp w9, w10
    b.ne 3f
    add x0, x0, #1
    add x1, x1, #1
    subs x2, x2, #1
    b.ne 1b
2:  mov x0, #1
    ret
3:  mov x0, #0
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
1:  add x12, x11, #40
    str x12, [x14]
    add x10, x11, #39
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
4:  add x2, x11, #39
    sub x2, x2, x10
    str x2, [x11]
    add x13, x11, #8
    add x14, x2, #1
5:  ldrb w15, [x10]
    strb w15, [x13]
    add x10, x10, #1
    add x13, x13, #1
    subs x14, x14, #1
    b.ne 5b
    add x0, x11, #8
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
1:  add x12, x11, #16
    str x12, [x14]
    cbz x9, 2f
    mov x13, #4
    str x13, [x11]
    movz x13, #0x7274
    movk x13, #0x6575, lsl #16
    str x13, [x11, #8]
    add x0, x11, #8
    ret
2:  mov x13, #5
    str x13, [x11]
    movz x13, #0x6166
    movk x13, #0x736c, lsl #16
    movk x13, #0x0065, lsl #32
    str x13, [x11, #8]
    add x0, x11, #8
    ret

.globl _rt_alloc
.p2align 2
_rt_alloc:
    ldr x1, [x28, #0]
    mov x2, x1
    cbz x0, 2f
    add x7, x0, #31
    lsr x7, x7, #4
    lsl x7, x7, #4
    add x3, x1, x7
    ldr x4, [x28, #24]
    cmp x3, x4
    b.le 1f
    movz x6, #0x80, lsl #16
    cmp x7, x6
    b.le 3f
    mov x6, x7
3:
    mov x0, #0
    mov x1, x6
    mov x2, #3
    mov x3, #4098
    mvn x4, xzr
    mov x5, #0
    mov x16, #197
    movk x16, #0x200, lsl #16
    svc #0x80
    mov x2, x0
    add x3, x2, x7
    add x4, x2, x6
    str x4, [x28, #24]
1:
    mov x5, #1
    stp x7, x5, [x2]
    str x3, [x28, #0]
    add x0, x2, #16
    ret
2:
    mov x0, x1
    ret

.globl _rt_free
.p2align 2
_rt_free:
    ret

.globl _rt_arg_count
.p2align 2
_rt_arg_count:
    ldr x0, [x28, #8]
    ret

.globl _rt_get_arg
.p2align 2
_rt_get_arg:
    ldr x1, [x28, #8]
    cmp x0, x1
    b.ge 1f
    ldr x2, [x28, #16]
    lsl x3, x0, #3
    ldr x0, [x2, x3]
    ret
1:
    mov x0, #0
    ret

.globl _rt_print_bool
.p2align 2
_rt_print_bool:
    cbz x0, 1f
    adrp x1, .L_darwin_bool_true@PAGE
    add x1, x1, .L_darwin_bool_true@PAGEOFF
    mov x2, #5
    b 2f
1:  adrp x1, .L_darwin_bool_false@PAGE
    add x1, x1, .L_darwin_bool_false@PAGEOFF
    mov x2, #6
2:  mov x0, #1
    mov x16, #4
    movk x16, #0x200, lsl #16
    svc #0x80
    ret

.globl _rt_print_float
.p2align 2
_rt_print_float:
    sub sp, sp, #128
    str x30, [sp, #0]
    add x10, sp, #48

    cmp x0, #0
    b.ge 1f
    mov x6, #45
    strb w6, [x10]
    add x10, x10, #1
    lsl x0, x0, #1
    lsr x0, x0, #1

1:
    fmov d0, x0
    fcvtzs x1, d0
    scvtf d1, x1
    fsub d0, d0, d1

    cmp x1, #0
    b.ne 2f
    mov x6, #48
    strb w6, [x10]
    add x10, x10, #1
    b 5f

2:
    mov x3, #10
    add x4, sp, #48
3:
    udiv x5, x1, x3
    msub x6, x5, x3, x1
    add x6, x6, #48
    sub x4, x4, #1
    strb w6, [x4]
    mov x1, x5
    cbnz x1, 3b

    add x5, sp, #48
4:
    ldrb w6, [x4]
    strb w6, [x10]
    add x4, x4, #1
    add x10, x10, #1
    cmp x4, x5
    b.ne 4b

5:
    mov x6, #46
    strb w6, [x10]
    add x10, x10, #1

    mov x6, #10
    scvtf d2, x6
    mov x6, #0
    scvtf d3, x6
    mov x7, #0

6:
    fmul d0, d0, d2
    fcvtzs x6, d0
    scvtf d1, x6
    fsub d0, d0, d1
    add x6, x6, #48
    strb w6, [x10]
    add x10, x10, #1
    add x7, x7, #1
    fcmp d0, d3
    b.eq 7f
    cmp x7, #9
    b.lt 6b

7:
    mov x6, #10
    strb w6, [x10]
    add x10, x10, #1

    add x1, sp, #48
    sub x2, x10, x1
    mov x0, #1
    mov x16, #4
    movk x16, #0x200, lsl #16
    svc #0x80

    ldr x30, [sp, #0]
    add sp, sp, #128
    ret

.globl ___vir_stack_overflow
.p2align 2
___vir_stack_overflow:
    mov x0, #2
    adrp x1, .L_vir_stk_msg@PAGE
    add x1, x1, .L_vir_stk_msg@PAGEOFF
    mov x2, #20
    mov x16, #4
    movk x16, #0x200, lsl #16
    svc #0x80
    mov x0, #1
    mov x16, #1
    movk x16, #0x200, lsl #16
    svc #0x80

.globl ___vir_thread_trampoline
.p2align 2
___vir_thread_trampoline:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    stp x19, x20, [sp, #-16]!
    stp x21, x28, [sp, #-16]!
    ldr x19, [x0, #0]
    ldr x20, [x0, #8]
    ldr x28, [x0, #16]
    ldr x21, [x0, #24]
    cbz x21, 1f
    movz x10, #1, lsl #16
    sub x21, x21, x10
    sub x9, x29, x21
    b 2f
1:
    movz x10, #7, lsl #16
    sub x9, x29, x10
2:
    mov x12, #32760
    str x9, [x28, x12]
    mov x0, x20
    blr x19
    ldp x21, x28, [sp], #16
    ldp x19, x20, [sp], #16
    ldp x29, x30, [sp], #16
    mov x0, #0
    ret

.globl _native_thread_trampoline
.p2align 2
_native_thread_trampoline:
    adrp x0, ___vir_thread_trampoline@PAGE
    add x0, x0, ___vir_thread_trampoline@PAGEOFF
    ret
.globl _rt_quantize
.p2align 2
_rt_quantize:
    .long 0xaa0203f1
    .long 0xd2800089
    .long 0xeb09023f
    .long 0x540000a0
    .long 0xd2800049
    .long 0xeb09023f
    .long 0x54000040
    .long 0xd2800111
    .long 0xf9400002
    .long 0xf100005f
    .long 0x5400256d
    .long 0xd2800fe3
    .long 0xd2800089
    .long 0xeb09003f
    .long 0x54000041
    .long 0xd28000e3
    .long 0xd2800209
    .long 0xeb09003f
    .long 0x54000041
    .long 0xd28fffe3
    .long 0xd2800409
    .long 0xeb09003f
    .long 0x54000061
    .long 0xd29fffe3
    .long 0xf2afffe3
    .long 0xd2800004
    .long 0xd2800005
    .long 0xd2800209
    .long 0xeb09003f
    .long 0x54000760
    .long 0xd2800409
    .long 0xeb09003f
    .long 0x54000700
    .long 0xeb0200bf
    .long 0x540006ca
    .long 0x91004006
    .long 0xd2800089
    .long 0xeb09023f
    .long 0x540001a1
    .long 0xb86578ca
    .long 0xd29fffeb
    .long 0xf2afffeb
    .long 0x8a0b014a
    .long 0xd280000b
    .long 0xf2abe00b
    .long 0xeb0b015f
    .long 0x5400042a
    .long 0xbc6578c0
    .long 0x1e22c000
    .long 0x9e780008
    .long 0x1400001e
    .long 0xd2800049
    .long 0xeb09023f
    .long 0x54000161
    .long 0x786578ca
    .long 0xd28fffeb
    .long 0x8a0b014a
    .long 0xd28f800b
    .long 0xeb0b015f
    .long 0x5400028a
    .long 0x7c6578c0
    .long 0x1ee2c000
    .long 0x9e780008
    .long 0x14000011
    .long 0xf86578ca
    .long 0xd29fffeb
    .long 0xf2bfffeb
    .long 0xf2dfffeb
    .long 0xf2efffeb
    .long 0x8a0b014a
    .long 0xd280000b
    .long 0xf2a0000b
    .long 0xf2c0000b
    .long 0xf2e87c0b
    .long 0xeb0b015f
    .long 0x5400008a
    .long 0xfc6578c0
    .long 0x9e780008
    .long 0x14000002
    .long 0xd4200040
    .long 0xf100011f
    .long 0x5400004a
    .long 0xcb0803e8
    .long 0xeb04011f
    .long 0x5400004d
    .long 0xaa0803e4
    .long 0x910004a5
    .long 0x17ffffca
    .long 0xd2800025
    .long 0xd2800209
    .long 0xeb09003f
    .long 0x54000120
    .long 0xd2800409
    .long 0xeb09003f
    .long 0x540000c0
    .long 0xeb03009f
    .long 0x5400008d
    .long 0x8b030086
    .long 0xd10004c6
    .long 0x9ac308c5
    .long 0xaa0203e6
    .long 0xd2800089
    .long 0xeb09003f
    .long 0x54000061
    .long 0x91000446
    .long 0xd341fcc6
    .long 0xd2800209
    .long 0xeb09003f
    .long 0x54000041
    .long 0xd37ff846
    .long 0xd2800409
    .long 0xeb09003f
    .long 0x54000041
    .long 0xd37ef446
    .long 0x9100bcc7
    .long 0xd344fce7
    .long 0xd37cece7
    .long 0xf940038e
    .long 0x8b0701d0
    .long 0xf9000390
    .long 0xf90001c2
    .long 0xf90005c1
    .long 0xf90009c5
    .long 0xd2800009
    .long 0xf9000dc9
    .long 0x910081cf
    .long 0xd2800008
    .long 0xd2800089
    .long 0xeb09003f
    .long 0x54000860
    .long 0xd2800209
    .long 0xeb09003f
    .long 0x54001100
    .long 0xd2800409
    .long 0xeb09003f
    .long 0x54001320
    .long 0xeb02011f
    .long 0x5400074a
    .long 0x91004006
    .long 0xd2800089
    .long 0xeb09023f
    .long 0x540001a1
    .long 0xb86878ca
    .long 0xd29fffeb
    .long 0xf2afffeb
    .long 0x8a0b014a
    .long 0xd280000b
    .long 0xf2abe00b
    .long 0xeb0b015f
    .long 0x5400042a
    .long 0xbc6878c0
    .long 0x1e22c000
    .long 0x9e780009
    .long 0x1400001e
    .long 0xd2800049
    .long 0xeb09023f
    .long 0x54000161
    .long 0x786878ca
    .long 0xd28fffeb
    .long 0x8a0b014a
    .long 0xd28f800b
    .long 0xeb0b015f
    .long 0x5400028a
    .long 0x7c6878c0
    .long 0x1ee2c000
    .long 0x9e780009
    .long 0x14000011
    .long 0xf86878ca
    .long 0xd29fffeb
    .long 0xf2bfffeb
    .long 0xf2dfffeb
    .long 0xf2efffeb
    .long 0x8a0b014a
    .long 0xd280000b
    .long 0xf2a0000b
    .long 0xf2c0000b
    .long 0xf2e87c0b
    .long 0xeb0b015f
    .long 0x5400008a
    .long 0xfc6878c0
    .long 0x9e780009
    .long 0x14000002
    .long 0xd4200040
    .long 0x9ac50d29
    .long 0xd2800fea
    .long 0xcb0a03ec
    .long 0xeb0a013f
    .long 0x5400004d
    .long 0xaa0a03e9
    .long 0xeb0c013f
    .long 0x5400004a
    .long 0xaa0c03e9
    .long 0x382869e9
    .long 0x91000508
    .long 0x17ffffc6
    .long 0x14000070
    .long 0xeb02011f
    .long 0x540008ca
    .long 0x91004006
    .long 0xd2800089
    .long 0xeb09023f
    .long 0x540001a1
    .long 0xb86878ca
    .long 0xd29fffeb
    .long 0xf2afffeb
    .long 0x8a0b014a
    .long 0xd280000b
    .long 0xf2abe00b
    .long 0xeb0b015f
    .long 0x5400042a
    .long 0xbc6878c0
    .long 0x1e22c000
    .long 0x9e780009
    .long 0x1400001e
    .long 0xd2800049
    .long 0xeb09023f
    .long 0x54000161
    .long 0x786878ca
    .long 0xd28fffeb
    .long 0x8a0b014a
    .long 0xd28f800b
    .long 0xeb0b015f
    .long 0x5400028a
    .long 0x7c6878c0
    .long 0x1ee2c000
    .long 0x9e780009
    .long 0x14000011
    .long 0xf86878ca
    .long 0xd29fffeb
    .long 0xf2bfffeb
    .long 0xf2dfffeb
    .long 0xf2efffeb
    .long 0x8a0b014a
    .long 0xd280000b
    .long 0xf2a0000b
    .long 0xf2c0000b
    .long 0xf2e87c0b
    .long 0xeb0b015f
    .long 0x5400008a
    .long 0xfc6878c0
    .long 0x9e780009
    .long 0x14000002
    .long 0xd4200040
    .long 0x9ac50d29
    .long 0xd28000ea
    .long 0xcb0a03ed
    .long 0xeb0a013f
    .long 0x5400004d
    .long 0xaa0a03e9
    .long 0xeb0d013f
    .long 0x5400004a
    .long 0xaa0d03e9
    .long 0xd28001ea
    .long 0x8a0a0129
    .long 0xd341fd0c
    .long 0xd280002a
    .long 0x8a0a010a
    .long 0xf100015f
    .long 0x54000061
    .long 0x382c69e9
    .long 0x14000005
    .long 0x386c69ed
    .long 0xd37ced29
    .long 0xaa0901ad
    .long 0x382c69ed
    .long 0x91000508
    .long 0x17ffffba
    .long 0x14000028
    .long 0xeb02011f
    .long 0x5400024a
    .long 0x91004006
    .long 0xd2800089
    .long 0xeb09023f
    .long 0x54000081
    .long 0xbc6878c0
    .long 0x1e23c000
    .long 0x14000008
    .long 0xd2800049
    .long 0xeb09023f
    .long 0x54000061
    .long 0x7c6878c0
    .long 0x14000003
    .long 0xfc6878c0
    .long 0x1e63c000
    .long 0x7c2879e0
    .long 0x91000508
    .long 0x17ffffee
    .long 0x14000014
    .long 0xeb02011f
    .long 0x5400024a
    .long 0x91004006
    .long 0xd2800089
    .long 0xeb09023f
    .long 0x54000061
    .long 0xbc6878c0
    .long 0x14000009
    .long 0xd2800049
    .long 0xeb09023f
    .long 0x54000081
    .long 0x7c6878c0
    .long 0x1ee24000
    .long 0x14000003
    .long 0xfc6878c0
    .long 0x1e624000
    .long 0xbc2879e0
    .long 0x91000508
    .long 0x17ffffee
    .long 0xaa0e03e0
    .long 0xd65f03c0
    .long 0xd2800000
.globl _rt_matmul_quantized
.p2align 2
_rt_matmul_quantized:
    .long 0xf9400411
    .long 0xf9400810
    .long 0xd10043ff
    .long 0xf90003e5
    .long 0x9b047c45
    .long 0xd37df0af
    .long 0x91007def
    .long 0xd344fdef
    .long 0xd37cedef
    .long 0xf940038e
    .long 0x91013dce
    .long 0xd346fdce
    .long 0xd37ae5ce
    .long 0xd10041ce
    .long 0x8b0f01cd
    .long 0xf900038d
    .long 0xf90001c5
    .long 0xf90005c5
    .long 0x91008000
    .long 0x91004021
    .long 0x910041c5
    .long 0xd2800006
    .long 0xeb0200df
    .long 0x5400096a
    .long 0xd2800007
    .long 0xeb0400ff
    .long 0x540008ca
    .long 0xd2800009
    .long 0x9e620129
    .long 0xd2800008
    .long 0xeb03011f
    .long 0x5400074a
    .long 0x9b037cca
    .long 0x8b08014a
    .long 0xd280008f
    .long 0xeb0f023f
    .long 0x54000201
    .long 0xd341fd4b
    .long 0x386b680c
    .long 0xd280002f
    .long 0x8a0f014f
    .long 0xf10001ff
    .long 0x54000040
    .long 0xd344fd8c
    .long 0xd28001ef
    .long 0x8a0f018b
    .long 0xd280010f
    .long 0xeb0f017f
    .long 0x5400004b
    .long 0xd100416b
    .long 0x9e62016b
    .long 0x14000013
    .long 0xd280020f
    .long 0xeb0f023f
    .long 0x54000081
    .long 0x7c6a780b
    .long 0x1ee2c16b
    .long 0x1400000d
    .long 0xd280040f
    .long 0xeb0f023f
    .long 0x54000081
    .long 0xbc6a780b
    .long 0x1e22c16b
    .long 0x14000007
    .long 0x386a680b
    .long 0xd280100f
    .long 0xeb0f017f
    .long 0x5400004b
    .long 0xd104016b
    .long 0x9e62016b
    .long 0x9b047d0c
    .long 0x8b07018c
    .long 0xf94003ed
    .long 0xd280002f
    .long 0xeb0f01bf
    .long 0x54000081
    .long 0xbc6c782a
    .long 0x1e22c14a
    .long 0x14000008
    .long 0xd280004f
    .long 0xeb0f01bf
    .long 0x54000081
    .long 0x7c6c782a
    .long 0x1ee2c14a
    .long 0x14000002
    .long 0xfc6c782a
    .long 0x1f4a2569
    .long 0x91000508
    .long 0x17ffffc6
    .long 0x9e620210
    .long 0x1e700929
    .long 0x9b047cca
    .long 0x8b07014a
    .long 0xfc2a78a9
    .long 0x910004e7
    .long 0x17ffffba
    .long 0x910004c6
    .long 0x17ffffb5
    .long 0x910043ff
    .long 0xaa0e03e0
    .long 0xd65f03c0

.globl _rt_arr_len
.p2align 2
_rt_arr_len:
    cmp x0, #0
    b.ne 1f
    mov x0, #0
    ret
1:
    ldr x0, [x0, #0]
    ret

.globl _rt_arr_new
.p2align 2
_rt_arr_new:
    cmp x0, #0
    b.lt .L_arr_new_fail
    lsr x5, x0, #60
    cbnz x5, .L_arr_new_fail
    lsl x2, x0, #3
    add x2, x2, #31
    lsr x2, x2, #4
    lsl x2, x2, #4
    ldr x1, [x28, #0]
    add x3, x1, x2
    cmp x1, x3
    b.hi .L_arr_new_fail
    ldr x6, [x28, #32]
    cbnz x6, 1f
    ldr x6, [x28, #24]
1:
    cbz x6, .L_arr_new_fail
    cmp x3, x6
    b.hi .L_arr_new_fail
    str x3, [x28, #0]
    str xzr, [x1, #0]
    str x0, [x1, #8]
    mov x0, x1
    ret
.L_arr_new_fail:
    mov x0, #133
    mov x16, #1
    movk x16, #0x200, lsl #16
    svc #0x80
    brk #1

.globl _rt_arr_push
.p2align 2
_rt_arr_push:
    cbz x0, .L_arr_push_fail
    mov x5, x0
    mov x6, x1
    ldr x2, [x5, #0]
    ldr x3, [x5, #8]
    cmp x2, #0
    b.lt .L_arr_push_fail
    cmp x3, #0
    b.lt .L_arr_push_fail
    cmp x2, x3
    b.gt .L_arr_push_fail
    b.lt .L_arr_push_append
    lsr x7, x3, #59
    cbnz x7, .L_arr_push_fail
    lsl x3, x3, #1
    cbnz x3, 1f
    mov x3, #1
1:
    lsl x4, x3, #3
    add x4, x4, #31
    lsr x4, x4, #4
    lsl x4, x4, #4
    ldr x7, [x28, #0]
    add x8, x7, x4
    cmp x7, x8
    b.hi .L_arr_push_fail
    ldr x9, [x28, #32]
    cbnz x9, 2f
    ldr x9, [x28, #24]
2:
    cbz x9, .L_arr_push_fail
    cmp x8, x9
    b.hi .L_arr_push_fail
    str x8, [x28, #0]
    mov x0, x7
    str x2, [x0, #0]
    str x3, [x0, #8]
    add x10, x5, #16
    add x11, x0, #16
    mov x12, #0
3:
    cmp x12, x2
    b.ge 4f
    ldr x13, [x10, x12, lsl #3]
    str x13, [x11, x12, lsl #3]
    add x12, x12, #1
    b 3b
4:
.L_arr_push_append:
    add x10, x0, #16
    str x6, [x10, x2, lsl #3]
    add x2, x2, #1
    str x2, [x0, #0]
    ret
.L_arr_push_fail:
    mov x0, #133
    mov x16, #1
    movk x16, #0x200, lsl #16
    svc #0x80
    brk #1

.globl _start
.p2align 2
_start:
    mov x19, x0
    mov x20, x1
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    mov x0, #0
    movz x1, #0x400, lsl #16
    mov x2, #3
    mov x3, #4098
    mvn x4, xzr
    mov x5, #0
    mov x16, #197
    movk x16, #0x200, lsl #16
    svc #0x80
    b.cc 1f
    mov x0, #1
    mov x16, #1
    movk x16, #0x200, lsl #16
    svc #0x80
1:
    mov x28, x0
    mov x10, #32768
    add x1, x28, x10
    str x1, [x28, #0]
    movz x11, #0x400, lsl #16
    add x11, x28, x11
    str x11, [x28, #24]
    str x11, [x28, #32]
    str x19, [x28, #8]
    str x20, [x28, #16]
    sub x10, sp, #8388608
    mov x12, #32760
    str x10, [x28, x12]
    bl ___vir_global_init
    bl _main
    mov x16, #1
    movk x16, #0x200, lsl #16
    svc #0x80

.section __TEXT,__const
.p2align 3
.L_darwin_bool_true:
    .asciz "true\n"
.L_darwin_bool_false:
    .asciz "false\n"
.L_vir_stk_msg:
    .ascii "vir: stack overflow\n"

.section __DATA,__bss
.globl _vir_heap_start
.globl _vir_heap_curr
.globl _vir_globals
.p2align 3
_vir_heap_start:
    .space 1048576
_vir_heap_curr:
    .quad 0
_vir_globals:
    .space 32768

.section __TEXT,__const
.p2align 3
.p2align 3
    .byte 11, 0, 0, 0, 0, 0, 0, 0
vir_str_2_0:
    .byte 101, 120, 112, 111, 110, 101, 110, 116, 105, 97, 108, 0
