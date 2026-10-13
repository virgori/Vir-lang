# Target: Linux RISC-V 64 (GNU ELF)
.text

.globl __vir_global_init
.type __vir_global_init, %function
.p2align 2
__vir_global_init:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_0_0:
    li t1, -1
    la t0, _vir_globals
    li t2, 0
    add t0, t0, t2
    sd t1, 0(t0)
    li a0, 40
    call rt_alloc
    mv s3, a0
    li s2, 0
    mv a0, s3
    li a1, 0
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 0
    mv a0, s3
    li a1, 8
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 0
    mv a0, s3
    li a1, 16
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 0
    mv a0, s3
    li a1, 24
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 0
    mv a0, s3
    li a1, 32
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    mv t1, s3
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    sd t1, 0(t0)
    li t1, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    sd t1, 0(t0)
    li t1, 0
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    sd t1, 0(t0)
    li t1, 0
    la t0, _vir_globals
    li t2, 32
    add t0, t0, t2
    sd t1, 0(t0)
    li t1, 0
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    sd t1, 0(t0)
    li t1, 0
    la t0, _vir_globals
    li t2, 48
    add t0, t0, t2
    sd t1, 0(t0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size __vir_global_init, .-__vir_global_init

.globl to_i8
.type to_i8, %function
.p2align 2
to_i8:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_36_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li t1, -128
    slt s4, s2, t1
    li t1, 127
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_36_3
    j .LBB_36_4
.LBB_36_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_36_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_36_3:
    la s5, vir_str_35_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_36_5
    j .LBB_36_6
.LBB_36_4:
    mv s3, s2
    j .LBB_36_1
.LBB_36_5:
    j .LBB_36_4
.LBB_36_6:
    mv s4, s5
    j .LBB_36_2
.LBB_36_7:
    j .LBB_36_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_i8, .-to_i8

.globl to_i16
.type to_i16, %function
.p2align 2
to_i16:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_37_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li t1, -32768
    slt s4, s2, t1
    li t1, 32767
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_37_3
    j .LBB_37_4
.LBB_37_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_37_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_37_3:
    la s5, vir_str_36_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_37_5
    j .LBB_37_6
.LBB_37_4:
    mv s3, s2
    j .LBB_37_1
.LBB_37_5:
    j .LBB_37_4
.LBB_37_6:
    mv s4, s5
    j .LBB_37_2
.LBB_37_7:
    j .LBB_37_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_i16, .-to_i16

.globl to_i32
.type to_i32, %function
.p2align 2
to_i32:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_38_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li t1, -2147483648
    slt s4, s2, t1
    li t1, 2147483647
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_38_3
    j .LBB_38_4
.LBB_38_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_38_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_38_3:
    la s5, vir_str_37_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_38_5
    j .LBB_38_6
.LBB_38_4:
    mv s3, s2
    j .LBB_38_1
.LBB_38_5:
    j .LBB_38_4
.LBB_38_6:
    mv s4, s5
    j .LBB_38_2
.LBB_38_7:
    j .LBB_38_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_i32, .-to_i32

.globl to_u8
.type to_u8, %function
.p2align 2
to_u8:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_39_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li s3, 0
    slt s4, s2, s3
    li t1, 255
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_39_3
    j .LBB_39_4
.LBB_39_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_39_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_39_3:
    la s5, vir_str_38_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_39_5
    j .LBB_39_6
.LBB_39_4:
    mv s3, s2
    j .LBB_39_1
.LBB_39_5:
    j .LBB_39_4
.LBB_39_6:
    mv s4, s5
    j .LBB_39_2
.LBB_39_7:
    j .LBB_39_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_u8, .-to_u8

.globl to_u16
.type to_u16, %function
.p2align 2
to_u16:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_40_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li s3, 0
    slt s4, s2, s3
    li t1, 65535
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_40_3
    j .LBB_40_4
.LBB_40_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_40_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_40_3:
    la s5, vir_str_39_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_40_5
    j .LBB_40_6
.LBB_40_4:
    mv s3, s2
    j .LBB_40_1
.LBB_40_5:
    j .LBB_40_4
.LBB_40_6:
    mv s4, s5
    j .LBB_40_2
.LBB_40_7:
    j .LBB_40_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_u16, .-to_u16

.globl to_u32
.type to_u32, %function
.p2align 2
to_u32:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_41_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li s3, 0
    slt s4, s2, s3
    li t1, 4294967295
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_41_3
    j .LBB_41_4
.LBB_41_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_41_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_41_3:
    la s5, vir_str_40_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_41_5
    j .LBB_41_6
.LBB_41_4:
    mv s3, s2
    j .LBB_41_1
.LBB_41_5:
    j .LBB_41_4
.LBB_41_6:
    mv s4, s5
    j .LBB_41_2
.LBB_41_7:
    j .LBB_41_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_u32, .-to_u32

.globl to_u64
.type to_u64, %function
.p2align 2
to_u64:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_42_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li s3, 0
    slt s3, s2, s3
    bne s3, zero, .LBB_42_3
    j .LBB_42_4
.LBB_42_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_42_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_42_3:
    la s5, vir_str_41_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_42_5
    j .LBB_42_6
.LBB_42_4:
    mv s3, s2
    j .LBB_42_1
.LBB_42_5:
    j .LBB_42_4
.LBB_42_6:
    mv s4, s5
    j .LBB_42_2
.LBB_42_7:
    j .LBB_42_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_u64, .-to_u64

.globl to_f32
.type to_f32, %function
.p2align 2
to_f32:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_43_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    mv s2, s3
    j .LBB_43_1
.LBB_43_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_43_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_43_3:
    j .LBB_43_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_f32, .-to_f32

.globl to_f64
.type to_f64, %function
.p2align 2
to_f64:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_44_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    mv s2, s3
    j .LBB_44_1
.LBB_44_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_44_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_44_3:
    j .LBB_44_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_f64, .-to_f64

.globl to_bool
.type to_bool, %function
.p2align 2
to_bool:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_45_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    j .LBB_45_1
.LBB_45_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_45_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_45_3:
    j .LBB_45_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_bool, .-to_bool

.globl parse_int
.type parse_int, %function
.p2align 2
parse_int:
    addi sp, sp, -320
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 320
.LBB_46_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    mv s2, s3
    sd s2, -192(s0)
    li s2, 0
    ld t0, -192(s0)
    sub s2, t0, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_46_3
    j .LBB_46_4
.LBB_46_1:
    li s1, 0
    mv a0, t3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.LBB_46_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.LBB_46_3:
    li s2, 0
    mv t3, s2
    ld t0, -224(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -96(s0)
    ld t0, -200(s0)
    sd t0, -88(s0)
    ld s11, -184(s0)
    ld s10, -176(s0)
    ld s9, -168(s0)
    j .LBB_46_1
.LBB_46_4:
    li s8, 0
    j .LBB_46_6
.LBB_46_5:
    j .LBB_46_4
.LBB_46_6:
    ld a0, -192(s0)
    mv a1, s8
    add t0, a0, a1
    lbu a0, 0(t0)
    mv s3, a0
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    beq s2, zero, .LBB_46_8
    j .LBB_46_7
.LBB_46_7:
    li s2, 1
    add s2, s8, s2
    mv s8, s2
    j .LBB_46_6
.LBB_46_8:
    li s2, 0
    sub s2, s8, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_46_9
    j .LBB_46_10
.LBB_46_9:
    li s2, 0
    mv t3, s2
    sd s8, -104(s0)
    ld t0, -208(s0)
    sd t0, -96(s0)
    ld t0, -200(s0)
    sd t0, -88(s0)
    ld s11, -184(s0)
    ld s10, -176(s0)
    ld s9, -168(s0)
    j .LBB_46_1
.LBB_46_10:
    li s6, 0
    li s5, 0
    li s2, 0
    ld a0, -192(s0)
    mv a1, s2
    add t0, a0, a1
    lbu a0, 0(t0)
    mv s4, a0
    li s2, 45
    sub s2, s4, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_46_12
    j .LBB_46_13
.LBB_46_11:
    j .LBB_46_10
.LBB_46_12:
    li s7, 1
    li s2, 1
    j .LBB_46_14
.LBB_46_13:
    li s3, 43
    sub s3, s4, s3
    sltiu s3, s3, 1
    bne s3, zero, .LBB_46_15
    mv s2, s6
    j .LBB_46_16
.LBB_46_14:
    slt s3, s2, s8
    xori s3, s3, 1
    bne s3, zero, .LBB_46_17
    j .LBB_46_18
.LBB_46_15:
    li s3, 1
    mv s2, s3
    j .LBB_46_16
.LBB_46_16:
    mv s7, s5
    j .LBB_46_14
.LBB_46_17:
    li s3, 0
    mv t3, s3
    sd s8, -104(s0)
    sd s2, -96(s0)
    sd s7, -88(s0)
    ld s11, -184(s0)
    ld s10, -176(s0)
    ld s9, -168(s0)
    j .LBB_46_1
.LBB_46_18:
    li s6, 0
    li s5, 0
    mv s4, s2
    ld t0, -168(s0)
    sd t0, -160(s0)
    j .LBB_46_20
.LBB_46_19:
    j .LBB_46_18
.LBB_46_20:
    slt s2, s4, s8
    beq s2, zero, .LBB_46_22
    j .LBB_46_21
.LBB_46_21:
    ld a0, -192(s0)
    mv a1, s4
    add t0, a0, a1
    lbu a0, 0(t0)
    mv s3, a0
    li s2, 48
    slt s2, s3, s2
    li t0, 1
    sd t0, -216(s0)
    bne s2, zero, .LBB_46_52
    j .LBB_46_23
.LBB_46_22:
    li s2, 0
    sub s2, s5, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_46_45
    j .LBB_46_46
.LBB_46_23:
    li s2, 57
    slt s2, s2, s3
    sd s2, -112(s0)
    j .LBB_46_24
.LBB_46_24:
    ld t0, -112(s0)
    bne t0, zero, .LBB_46_25
    j .LBB_46_26
.LBB_46_25:
    li s2, 0
    mv t3, s2
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_46_1
.LBB_46_26:
    li s2, 48
    sub s2, s3, s2
    li t4, 922337203685477580
    slt t4, t4, s6
    bne t4, zero, .LBB_46_28
    j .LBB_46_29
.LBB_46_27:
    j .LBB_46_26
.LBB_46_28:
    li t4, 0
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_46_1
.LBB_46_29:
    li t4, 922337203685477580
    sub t4, s6, t4
    sltiu t4, t4, 1
    bne t4, zero, .LBB_46_31
    j .LBB_46_32
.LBB_46_30:
    j .LBB_46_29
.LBB_46_31:
    li t4, 1
    sub t0, s7, t4
    sltiu t0, t0, 1
    sd t0, -152(s0)
    li t4, 8
    sub t4, s2, t4
    sltiu t4, t4, 1
    ld t0, -152(s0)
    and t4, t0, t4
    bne t4, zero, .LBB_46_33
    j .LBB_46_34
.LBB_46_32:
    li t4, 10
    mul t4, s6, t4
    add t4, t4, s2
    mv s6, t4
    li t4, 1
    mv s5, t4
    li t4, 1
    add t4, s4, t4
    mv s4, t4
    ld t0, -112(s0)
    sd t0, -160(s0)
    j .LBB_46_20
.LBB_46_33:
    li t4, 1
    add t4, s4, t4
    sub t4, t4, s8
    sltu t4, zero, t4
    bne t4, zero, .LBB_46_35
    j .LBB_46_36
.LBB_46_34:
    li t4, 0
    sub t0, s7, t4
    sltiu t0, t0, 1
    sd t0, -144(s0)
    li t4, 7
    slt t4, t4, s2
    ld t0, -144(s0)
    and t4, t0, t4
    bne t4, zero, .LBB_46_39
    j .LBB_46_40
.LBB_46_35:
    li t4, 0
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_46_1
.LBB_46_36:
    li t4, 0
    li t0, 9223372036854775807
    sd t0, -128(s0)
    ld t1, -128(s0)
    sub t4, t4, t1
    li t0, 1
    sd t0, -120(s0)
    ld t1, -120(s0)
    sub t4, t4, t1
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_46_1
.LBB_46_37:
    j .LBB_46_36
.LBB_46_38:
    j .LBB_46_34
.LBB_46_39:
    li t4, 0
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_46_1
.LBB_46_40:
    li t4, 1
    sub t0, s7, t4
    sltiu t0, t0, 1
    sd t0, -136(s0)
    li t4, 8
    slt t4, t4, s2
    ld t0, -136(s0)
    and t4, t0, t4
    bne t4, zero, .LBB_46_42
    j .LBB_46_43
.LBB_46_41:
    j .LBB_46_40
.LBB_46_42:
    li t4, 0
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_46_1
.LBB_46_43:
    j .LBB_46_32
.LBB_46_44:
    j .LBB_46_43
.LBB_46_45:
    li s2, 0
    mv t3, s2
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -160(s0)
    j .LBB_46_1
.LBB_46_46:
    li s2, 1
    sub s2, s7, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_46_48
    j .LBB_46_49
.LBB_46_47:
    j .LBB_46_46
.LBB_46_48:
    li s2, 0
    sub s2, s2, s6
    mv t3, s2
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -160(s0)
    j .LBB_46_1
.LBB_46_49:
    mv t3, s6
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -160(s0)
    j .LBB_46_1
.LBB_46_50:
    j .LBB_46_49
.LBB_46_51:
    mv t3, s2
    ld t0, -224(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -96(s0)
    ld t0, -200(s0)
    sd t0, -88(s0)
    ld s11, -184(s0)
    ld s10, -176(s0)
    ld s9, -168(s0)
    j .LBB_46_1
.LBB_46_52:
    ld t0, -216(s0)
    sd t0, -112(s0)
    j .LBB_46_24
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.size parse_int, .-parse_int

.globl parse_float
.type parse_float, %function
.p2align 2
parse_float:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_47_0:
    mv s2, a0
    li s2, 0
    li s2, 0
    li s2, 0
    j .LBB_47_1
.LBB_47_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_47_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_47_3:
    j .LBB_47_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size parse_float, .-parse_float

.globl digit_value
.type digit_value, %function
.p2align 2
digit_value:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_48_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s2, 48
    slt s4, s3, s2
    xori s4, s4, 1
    li s2, 57
    slt s2, s2, s3
    xori s2, s2, 1
    and s2, s4, s2
    bne s2, zero, .LBB_48_3
    j .LBB_48_4
.LBB_48_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_48_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_48_3:
    li s4, 48
    sub s4, s3, s4
    mv s2, s4
    j .LBB_48_1
.LBB_48_4:
    li s4, 65
    slt s5, s3, s4
    xori s5, s5, 1
    li s4, 70
    slt s4, s4, s3
    xori s4, s4, 1
    and s4, s5, s4
    bne s4, zero, .LBB_48_6
    j .LBB_48_7
.LBB_48_5:
    j .LBB_48_4
.LBB_48_6:
    li s4, 65
    sub s5, s3, s4
    li s4, 10
    add s4, s5, s4
    mv s2, s4
    j .LBB_48_1
.LBB_48_7:
    li s4, 97
    slt s5, s3, s4
    xori s5, s5, 1
    li s4, 102
    slt s4, s4, s3
    xori s4, s4, 1
    and s4, s5, s4
    bne s4, zero, .LBB_48_9
    j .LBB_48_10
.LBB_48_8:
    j .LBB_48_7
.LBB_48_9:
    li s4, 97
    sub s4, s3, s4
    li s3, 10
    add s3, s4, s3
    mv s2, s3
    j .LBB_48_1
.LBB_48_10:
    li s3, -1
    mv s2, s3
    j .LBB_48_1
.LBB_48_11:
    j .LBB_48_10
.LBB_48_12:
    mv s2, s3
    j .LBB_48_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size digit_value, .-digit_value

.globl panic
.type panic, %function
.p2align 2
panic:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_49_0:
    mv s4, a0
    li s3, 0
    li s2, 0
    mv a0, s4
    mv s2, a0
    li s2, 1
    mv a0, s2
    j .LBB_49_1
.LBB_49_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_49_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size panic, .-panic

.globl to_i8
.type to_i8, %function
.p2align 2
to_i8:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_85_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li t1, -128
    slt s4, s2, t1
    li t1, 127
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_85_3
    j .LBB_85_4
.LBB_85_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_85_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_85_3:
    la s5, vir_str_84_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_85_5
    j .LBB_85_6
.LBB_85_4:
    mv s3, s2
    j .LBB_85_1
.LBB_85_5:
    j .LBB_85_4
.LBB_85_6:
    mv s4, s5
    j .LBB_85_2
.LBB_85_7:
    j .LBB_85_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_i8, .-to_i8

.globl to_i16
.type to_i16, %function
.p2align 2
to_i16:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_86_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li t1, -32768
    slt s4, s2, t1
    li t1, 32767
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_86_3
    j .LBB_86_4
.LBB_86_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_86_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_86_3:
    la s5, vir_str_85_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_86_5
    j .LBB_86_6
.LBB_86_4:
    mv s3, s2
    j .LBB_86_1
.LBB_86_5:
    j .LBB_86_4
.LBB_86_6:
    mv s4, s5
    j .LBB_86_2
.LBB_86_7:
    j .LBB_86_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_i16, .-to_i16

.globl to_i32
.type to_i32, %function
.p2align 2
to_i32:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_87_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li t1, -2147483648
    slt s4, s2, t1
    li t1, 2147483647
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_87_3
    j .LBB_87_4
.LBB_87_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_87_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_87_3:
    la s5, vir_str_86_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_87_5
    j .LBB_87_6
.LBB_87_4:
    mv s3, s2
    j .LBB_87_1
.LBB_87_5:
    j .LBB_87_4
.LBB_87_6:
    mv s4, s5
    j .LBB_87_2
.LBB_87_7:
    j .LBB_87_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_i32, .-to_i32

.globl to_u8
.type to_u8, %function
.p2align 2
to_u8:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_88_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li s3, 0
    slt s4, s2, s3
    li t1, 255
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_88_3
    j .LBB_88_4
.LBB_88_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_88_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_88_3:
    la s5, vir_str_87_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_88_5
    j .LBB_88_6
.LBB_88_4:
    mv s3, s2
    j .LBB_88_1
.LBB_88_5:
    j .LBB_88_4
.LBB_88_6:
    mv s4, s5
    j .LBB_88_2
.LBB_88_7:
    j .LBB_88_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_u8, .-to_u8

.globl to_u16
.type to_u16, %function
.p2align 2
to_u16:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_89_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li s3, 0
    slt s4, s2, s3
    li t1, 65535
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_89_3
    j .LBB_89_4
.LBB_89_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_89_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_89_3:
    la s5, vir_str_88_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_89_5
    j .LBB_89_6
.LBB_89_4:
    mv s3, s2
    j .LBB_89_1
.LBB_89_5:
    j .LBB_89_4
.LBB_89_6:
    mv s4, s5
    j .LBB_89_2
.LBB_89_7:
    j .LBB_89_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_u16, .-to_u16

.globl to_u32
.type to_u32, %function
.p2align 2
to_u32:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_90_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li s3, 0
    slt s4, s2, s3
    li t1, 4294967295
    slt s3, t1, s2
    or s3, s4, s3
    bne s3, zero, .LBB_90_3
    j .LBB_90_4
.LBB_90_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_90_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_90_3:
    la s5, vir_str_89_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_90_5
    j .LBB_90_6
.LBB_90_4:
    mv s3, s2
    j .LBB_90_1
.LBB_90_5:
    j .LBB_90_4
.LBB_90_6:
    mv s4, s5
    j .LBB_90_2
.LBB_90_7:
    j .LBB_90_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_u32, .-to_u32

.globl to_u64
.type to_u64, %function
.p2align 2
to_u64:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_91_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    li s3, 0
    slt s3, s2, s3
    bne s3, zero, .LBB_91_3
    j .LBB_91_4
.LBB_91_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_91_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_91_3:
    la s5, vir_str_90_1
    li s1, 0
    mv a0, s5
    call panic
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_91_5
    j .LBB_91_6
.LBB_91_4:
    mv s3, s2
    j .LBB_91_1
.LBB_91_5:
    j .LBB_91_4
.LBB_91_6:
    mv s4, s5
    j .LBB_91_2
.LBB_91_7:
    j .LBB_91_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_u64, .-to_u64

.globl to_f32
.type to_f32, %function
.p2align 2
to_f32:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_92_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    mv s2, s3
    j .LBB_92_1
.LBB_92_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_92_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_92_3:
    j .LBB_92_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_f32, .-to_f32

.globl to_f64
.type to_f64, %function
.p2align 2
to_f64:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_93_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    mv s2, s3
    j .LBB_93_1
.LBB_93_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_93_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_93_3:
    j .LBB_93_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_f64, .-to_f64

.globl to_bool
.type to_bool, %function
.p2align 2
to_bool:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_94_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    j .LBB_94_1
.LBB_94_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_94_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_94_3:
    j .LBB_94_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size to_bool, .-to_bool

.globl parse_int
.type parse_int, %function
.p2align 2
parse_int:
    addi sp, sp, -320
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 320
.LBB_95_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    mv s2, s3
    sd s2, -192(s0)
    li s2, 0
    ld t0, -192(s0)
    sub s2, t0, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_95_3
    j .LBB_95_4
.LBB_95_1:
    li s1, 0
    mv a0, t3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.LBB_95_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.LBB_95_3:
    li s2, 0
    mv t3, s2
    ld t0, -224(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -96(s0)
    ld t0, -200(s0)
    sd t0, -88(s0)
    ld s11, -184(s0)
    ld s10, -176(s0)
    ld s9, -168(s0)
    j .LBB_95_1
.LBB_95_4:
    li s8, 0
    j .LBB_95_6
.LBB_95_5:
    j .LBB_95_4
.LBB_95_6:
    ld a0, -192(s0)
    mv a1, s8
    add t0, a0, a1
    lbu a0, 0(t0)
    mv s3, a0
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    beq s2, zero, .LBB_95_8
    j .LBB_95_7
.LBB_95_7:
    li s2, 1
    add s2, s8, s2
    mv s8, s2
    j .LBB_95_6
.LBB_95_8:
    li s2, 0
    sub s2, s8, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_95_9
    j .LBB_95_10
.LBB_95_9:
    li s2, 0
    mv t3, s2
    sd s8, -104(s0)
    ld t0, -208(s0)
    sd t0, -96(s0)
    ld t0, -200(s0)
    sd t0, -88(s0)
    ld s11, -184(s0)
    ld s10, -176(s0)
    ld s9, -168(s0)
    j .LBB_95_1
.LBB_95_10:
    li s6, 0
    li s5, 0
    li s2, 0
    ld a0, -192(s0)
    mv a1, s2
    add t0, a0, a1
    lbu a0, 0(t0)
    mv s4, a0
    li s2, 45
    sub s2, s4, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_95_12
    j .LBB_95_13
.LBB_95_11:
    j .LBB_95_10
.LBB_95_12:
    li s7, 1
    li s2, 1
    j .LBB_95_14
.LBB_95_13:
    li s3, 43
    sub s3, s4, s3
    sltiu s3, s3, 1
    bne s3, zero, .LBB_95_15
    mv s2, s6
    j .LBB_95_16
.LBB_95_14:
    slt s3, s2, s8
    xori s3, s3, 1
    bne s3, zero, .LBB_95_17
    j .LBB_95_18
.LBB_95_15:
    li s3, 1
    mv s2, s3
    j .LBB_95_16
.LBB_95_16:
    mv s7, s5
    j .LBB_95_14
.LBB_95_17:
    li s3, 0
    mv t3, s3
    sd s8, -104(s0)
    sd s2, -96(s0)
    sd s7, -88(s0)
    ld s11, -184(s0)
    ld s10, -176(s0)
    ld s9, -168(s0)
    j .LBB_95_1
.LBB_95_18:
    li s6, 0
    li s5, 0
    mv s4, s2
    ld t0, -168(s0)
    sd t0, -160(s0)
    j .LBB_95_20
.LBB_95_19:
    j .LBB_95_18
.LBB_95_20:
    slt s2, s4, s8
    beq s2, zero, .LBB_95_22
    j .LBB_95_21
.LBB_95_21:
    ld a0, -192(s0)
    mv a1, s4
    add t0, a0, a1
    lbu a0, 0(t0)
    mv s3, a0
    li s2, 48
    slt s2, s3, s2
    li t0, 1
    sd t0, -216(s0)
    bne s2, zero, .LBB_95_52
    j .LBB_95_23
.LBB_95_22:
    li s2, 0
    sub s2, s5, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_95_45
    j .LBB_95_46
.LBB_95_23:
    li s2, 57
    slt s2, s2, s3
    sd s2, -112(s0)
    j .LBB_95_24
.LBB_95_24:
    ld t0, -112(s0)
    bne t0, zero, .LBB_95_25
    j .LBB_95_26
.LBB_95_25:
    li s2, 0
    mv t3, s2
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_95_1
.LBB_95_26:
    li s2, 48
    sub s2, s3, s2
    li t4, 922337203685477580
    slt t4, t4, s6
    bne t4, zero, .LBB_95_28
    j .LBB_95_29
.LBB_95_27:
    j .LBB_95_26
.LBB_95_28:
    li t4, 0
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_95_1
.LBB_95_29:
    li t4, 922337203685477580
    sub t4, s6, t4
    sltiu t4, t4, 1
    bne t4, zero, .LBB_95_31
    j .LBB_95_32
.LBB_95_30:
    j .LBB_95_29
.LBB_95_31:
    li t4, 1
    sub t0, s7, t4
    sltiu t0, t0, 1
    sd t0, -152(s0)
    li t4, 8
    sub t4, s2, t4
    sltiu t4, t4, 1
    ld t0, -152(s0)
    and t4, t0, t4
    bne t4, zero, .LBB_95_33
    j .LBB_95_34
.LBB_95_32:
    li t4, 10
    mul t4, s6, t4
    add t4, t4, s2
    mv s6, t4
    li t4, 1
    mv s5, t4
    li t4, 1
    add t4, s4, t4
    mv s4, t4
    ld t0, -112(s0)
    sd t0, -160(s0)
    j .LBB_95_20
.LBB_95_33:
    li t4, 1
    add t4, s4, t4
    sub t4, t4, s8
    sltu t4, zero, t4
    bne t4, zero, .LBB_95_35
    j .LBB_95_36
.LBB_95_34:
    li t4, 0
    sub t0, s7, t4
    sltiu t0, t0, 1
    sd t0, -144(s0)
    li t4, 7
    slt t4, t4, s2
    ld t0, -144(s0)
    and t4, t0, t4
    bne t4, zero, .LBB_95_39
    j .LBB_95_40
.LBB_95_35:
    li t4, 0
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_95_1
.LBB_95_36:
    li t4, 0
    li t0, 9223372036854775807
    sd t0, -128(s0)
    ld t1, -128(s0)
    sub t4, t4, t1
    li t0, 1
    sd t0, -120(s0)
    ld t1, -120(s0)
    sub t4, t4, t1
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_95_1
.LBB_95_37:
    j .LBB_95_36
.LBB_95_38:
    j .LBB_95_34
.LBB_95_39:
    li t4, 0
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_95_1
.LBB_95_40:
    li t4, 1
    sub t0, s7, t4
    sltiu t0, t0, 1
    sd t0, -136(s0)
    li t4, 8
    slt t4, t4, s2
    ld t0, -136(s0)
    and t4, t0, t4
    bne t4, zero, .LBB_95_42
    j .LBB_95_43
.LBB_95_41:
    j .LBB_95_40
.LBB_95_42:
    li t4, 0
    mv t3, t4
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -112(s0)
    j .LBB_95_1
.LBB_95_43:
    j .LBB_95_32
.LBB_95_44:
    j .LBB_95_43
.LBB_95_45:
    li s2, 0
    mv t3, s2
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -160(s0)
    j .LBB_95_1
.LBB_95_46:
    li s2, 1
    sub s2, s7, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_95_48
    j .LBB_95_49
.LBB_95_47:
    j .LBB_95_46
.LBB_95_48:
    li s2, 0
    sub s2, s2, s6
    mv t3, s2
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -160(s0)
    j .LBB_95_1
.LBB_95_49:
    mv t3, s6
    sd s8, -104(s0)
    sd s4, -96(s0)
    sd s7, -88(s0)
    mv s11, s6
    mv s10, s5
    ld s9, -160(s0)
    j .LBB_95_1
.LBB_95_50:
    j .LBB_95_49
.LBB_95_51:
    mv t3, s2
    ld t0, -224(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -96(s0)
    ld t0, -200(s0)
    sd t0, -88(s0)
    ld s11, -184(s0)
    ld s10, -176(s0)
    ld s9, -168(s0)
    j .LBB_95_1
.LBB_95_52:
    ld t0, -216(s0)
    sd t0, -112(s0)
    j .LBB_95_24
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.size parse_int, .-parse_int

.globl parse_float
.type parse_float, %function
.p2align 2
parse_float:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_96_0:
    mv s2, a0
    li s2, 0
    li s2, 0
    li s2, 0
    j .LBB_96_1
.LBB_96_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_96_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_96_3:
    j .LBB_96_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size parse_float, .-parse_float

.globl digit_value
.type digit_value, %function
.p2align 2
digit_value:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_97_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s2, 48
    slt s4, s3, s2
    xori s4, s4, 1
    li s2, 57
    slt s2, s2, s3
    xori s2, s2, 1
    and s2, s4, s2
    bne s2, zero, .LBB_97_3
    j .LBB_97_4
.LBB_97_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_97_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_97_3:
    li s4, 48
    sub s4, s3, s4
    mv s2, s4
    j .LBB_97_1
.LBB_97_4:
    li s4, 65
    slt s5, s3, s4
    xori s5, s5, 1
    li s4, 70
    slt s4, s4, s3
    xori s4, s4, 1
    and s4, s5, s4
    bne s4, zero, .LBB_97_6
    j .LBB_97_7
.LBB_97_5:
    j .LBB_97_4
.LBB_97_6:
    li s4, 65
    sub s5, s3, s4
    li s4, 10
    add s4, s5, s4
    mv s2, s4
    j .LBB_97_1
.LBB_97_7:
    li s4, 97
    slt s5, s3, s4
    xori s5, s5, 1
    li s4, 102
    slt s4, s4, s3
    xori s4, s4, 1
    and s4, s5, s4
    bne s4, zero, .LBB_97_9
    j .LBB_97_10
.LBB_97_8:
    j .LBB_97_7
.LBB_97_9:
    li s4, 97
    sub s4, s3, s4
    li s3, 10
    add s3, s4, s3
    mv s2, s3
    j .LBB_97_1
.LBB_97_10:
    li s3, -1
    mv s2, s3
    j .LBB_97_1
.LBB_97_11:
    j .LBB_97_10
.LBB_97_12:
    mv s2, s3
    j .LBB_97_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size digit_value, .-digit_value

.globl panic
.type panic, %function
.p2align 2
panic:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_98_0:
    mv s4, a0
    li s3, 0
    li s2, 0
    mv a0, s4
    mv s2, a0
    li s2, 1
    mv a0, s2
    j .LBB_98_1
.LBB_98_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_98_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size panic, .-panic

.globl set_platform_override
.type set_platform_override, %function
.p2align 2
set_platform_override:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_102_0:
    mv s4, a0
    li s3, 0
    li s2, 0
    mv t1, s4
    la t0, _vir_globals
    li t2, 0
    add t0, t0, t2
    sd t1, 0(t0)
    j .LBB_102_1
.LBB_102_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_102_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size set_platform_override, .-set_platform_override

.globl sys_platform
.type sys_platform, %function
.p2align 2
sys_platform:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_104_0:
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 0
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    slt s2, s3, s2
    xori s2, s2, 1
    bne s2, zero, .LBB_104_3
    j .LBB_104_4
.LBB_104_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_104_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_104_3:
    la t0, _vir_globals
    li t2, 0
    add t0, t0, t2
    ld s2, 0(t0)
    mv s3, s2
    j .LBB_104_1
.LBB_104_4:
    mv s2, a0
    mv s3, s2
    j .LBB_104_1
.LBB_104_5:
    j .LBB_104_4
.LBB_104_6:
    mv s3, s2
    j .LBB_104_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_platform, .-sys_platform

.globl darwin_open_flags
.type darwin_open_flags, %function
.p2align 2
darwin_open_flags:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_197_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    li s6, 0
    li s2, 3
    and s2, s4, s2
    li t1, 1
    sub s2, s2, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_197_3
    j .LBB_197_4
.LBB_197_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_197_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_197_3:
    li s3, 1
    or s5, s6, s3
    j .LBB_197_5
.LBB_197_4:
    li s3, 3
    and s3, s4, s3
    li t1, 2
    sub s3, s3, t1
    sltiu s3, s3, 1
    bne s3, zero, .LBB_197_6
    mv s5, s6
    j .LBB_197_7
.LBB_197_5:
    li t1, 8
    and s7, s4, t1
    li s3, 0
    sub s8, s7, s3
    sltu s8, zero, s8
    li s3, 512
    and s7, s4, s3
    li s3, 0
    sub s3, s7, s3
    sltu s3, zero, s3
    or s3, s8, s3
    bne s3, zero, .LBB_197_8
    mv s3, s5
    j .LBB_197_9
.LBB_197_6:
    li s7, 2
    or s6, s6, s7
    mv s5, s6
    j .LBB_197_7
.LBB_197_7:
    j .LBB_197_5
.LBB_197_8:
    li s6, 512
    or s5, s5, s6
    mv s3, s5
    j .LBB_197_9
.LBB_197_9:
    li t1, 16
    and s6, s4, t1
    li s5, 0
    sub s7, s6, s5
    sltu s7, zero, s7
    li s5, 1024
    and s6, s4, s5
    li s5, 0
    sub s5, s6, s5
    sltu s5, zero, s5
    or s5, s7, s5
    bne s5, zero, .LBB_197_10
    mv s5, s3
    j .LBB_197_11
.LBB_197_10:
    li s6, 1024
    or s3, s3, s6
    mv s5, s3
    j .LBB_197_11
.LBB_197_11:
    li t1, 32
    and s6, s4, t1
    li s3, 0
    sub s7, s6, s3
    sltu s7, zero, s7
    li s3, 8
    and s6, s4, s3
    li s3, 0
    sub s3, s6, s3
    sltu s3, zero, s3
    or s3, s7, s3
    bne s3, zero, .LBB_197_12
    mv s3, s5
    j .LBB_197_13
.LBB_197_12:
    li s6, 8
    or s5, s5, s6
    mv s3, s5
    j .LBB_197_13
.LBB_197_13:
    li t1, 64
    and s6, s4, t1
    li s5, 0
    sub s6, s6, s5
    sltu s6, zero, s6
    li s5, 2048
    and s5, s4, s5
    li s4, 0
    sub s4, s5, s4
    sltu s4, zero, s4
    or s4, s6, s4
    bne s4, zero, .LBB_197_14
    mv s4, s3
    j .LBB_197_15
.LBB_197_14:
    li s5, 2048
    or s3, s3, s5
    mv s4, s3
    j .LBB_197_15
.LBB_197_15:
    mv s2, s4
    j .LBB_197_1
.LBB_197_16:
    j .LBB_197_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size darwin_open_flags, .-darwin_open_flags

.globl linux_open_flags
.type linux_open_flags, %function
.p2align 2
linux_open_flags:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_198_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    li s6, 0
    li s2, 3
    and s2, s4, s2
    li t1, 1
    sub s2, s2, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_198_3
    j .LBB_198_4
.LBB_198_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_198_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_198_3:
    li s3, 1
    or s5, s6, s3
    j .LBB_198_5
.LBB_198_4:
    li s3, 3
    and s3, s4, s3
    li t1, 2
    sub s3, s3, t1
    sltiu s3, s3, 1
    bne s3, zero, .LBB_198_6
    mv s5, s6
    j .LBB_198_7
.LBB_198_5:
    li t1, 8
    and s7, s4, t1
    li s3, 0
    sub s8, s7, s3
    sltu s8, zero, s8
    li s3, 512
    and s7, s4, s3
    li s3, 0
    sub s3, s7, s3
    sltu s3, zero, s3
    or s3, s8, s3
    bne s3, zero, .LBB_198_8
    mv s3, s5
    j .LBB_198_9
.LBB_198_6:
    li s7, 2
    or s6, s6, s7
    mv s5, s6
    j .LBB_198_7
.LBB_198_7:
    j .LBB_198_5
.LBB_198_8:
    li s6, 64
    or s5, s5, s6
    mv s3, s5
    j .LBB_198_9
.LBB_198_9:
    li t1, 16
    and s6, s4, t1
    li s5, 0
    sub s7, s6, s5
    sltu s7, zero, s7
    li s5, 1024
    and s6, s4, s5
    li s5, 0
    sub s5, s6, s5
    sltu s5, zero, s5
    or s5, s7, s5
    bne s5, zero, .LBB_198_10
    mv s5, s3
    j .LBB_198_11
.LBB_198_10:
    li s6, 512
    or s3, s3, s6
    mv s5, s3
    j .LBB_198_11
.LBB_198_11:
    li t1, 32
    and s6, s4, t1
    li s3, 0
    sub s7, s6, s3
    sltu s7, zero, s7
    li s3, 8
    and s6, s4, s3
    li s3, 0
    sub s3, s6, s3
    sltu s3, zero, s3
    or s3, s7, s3
    bne s3, zero, .LBB_198_12
    mv s3, s5
    j .LBB_198_13
.LBB_198_12:
    li s6, 1024
    or s5, s5, s6
    mv s3, s5
    j .LBB_198_13
.LBB_198_13:
    li t1, 64
    and s6, s4, t1
    li s5, 0
    sub s6, s6, s5
    sltu s6, zero, s6
    li s5, 2048
    and s5, s4, s5
    li s4, 0
    sub s4, s5, s4
    sltu s4, zero, s4
    or s4, s6, s4
    bne s4, zero, .LBB_198_14
    mv s4, s3
    j .LBB_198_15
.LBB_198_14:
    li s5, 128
    or s3, s3, s5
    mv s4, s3
    j .LBB_198_15
.LBB_198_15:
    mv s2, s4
    j .LBB_198_1
.LBB_198_16:
    j .LBB_198_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size linux_open_flags, .-linux_open_flags

.globl sys_exit
.type sys_exit, %function
.p2align 2
sys_exit:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_217_0:
    mv s3, a0
    li s2, 0
    li s4, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    mv s6, s1
    beq s6, zero, .LBB_217_3
    j .LBB_217_4
.LBB_217_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_217_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_217_3:
    li t1, 2
    sub s8, s4, t1
    sltiu s8, s8, 1
    li t1, 4
    sub s7, s4, t1
    sltiu s7, s7, 1
    or s7, s8, s7
    bne s7, zero, .LBB_217_5
    j .LBB_217_6
.LBB_217_4:
    mv s5, s6
    j .LBB_217_2
.LBB_217_5:
    li s5, 93
    mv a0, s5
    mv a1, s3
    mv s5, a0
    j .LBB_217_7
.LBB_217_6:
    li t1, 3
    sub s4, s4, t1
    sltiu s4, s4, 1
    bne s4, zero, .LBB_217_8
    j .LBB_217_9
.LBB_217_7:
    j .LBB_217_1
.LBB_217_8:
    li s4, 60
    mv a0, s4
    mv a1, s3
    mv s4, a0
    j .LBB_217_10
.LBB_217_9:
    li a0, 33554433
    mv a1, s3
    mv s3, a0
    j .LBB_217_10
.LBB_217_10:
    j .LBB_217_7
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_exit, .-sys_exit

.globl sys_getpid
.type sys_getpid, %function
.p2align 2
sys_getpid:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_218_0:
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s3, a0
    mv s7, s1
    beq s7, zero, .LBB_218_3
    j .LBB_218_4
.LBB_218_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_218_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_218_3:
    li t1, 2
    sub s6, s3, t1
    sltiu s6, s6, 1
    li t1, 4
    sub s5, s3, t1
    sltiu s5, s5, 1
    or s5, s6, s5
    bne s5, zero, .LBB_218_5
    j .LBB_218_6
.LBB_218_4:
    mv s4, s7
    j .LBB_218_2
.LBB_218_5:
    li s4, 172
    mv a0, s4
    mv s4, a0
    mv s2, s4
    j .LBB_218_1
.LBB_218_6:
    li t1, 3
    sub s3, s3, t1
    sltiu s3, s3, 1
    bne s3, zero, .LBB_218_9
    j .LBB_218_10
.LBB_218_7:
    mv s2, s4
    j .LBB_218_1
.LBB_218_8:
    j .LBB_218_7
.LBB_218_9:
    li s3, 39
    mv a0, s3
    mv s3, a0
    mv s2, s3
    j .LBB_218_1
.LBB_218_10:
    li a0, 33554452
    mv s3, a0
    mv s2, s3
    j .LBB_218_1
.LBB_218_11:
    j .LBB_218_7
.LBB_218_12:
    j .LBB_218_11
.LBB_218_13:
    j .LBB_218_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_getpid, .-sys_getpid

.globl sys_fork
.type sys_fork, %function
.p2align 2
sys_fork:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_219_0:
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s3, a0
    mv s7, s1
    beq s7, zero, .LBB_219_3
    j .LBB_219_4
.LBB_219_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_219_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_219_3:
    li t1, 2
    sub s6, s3, t1
    sltiu s6, s6, 1
    li t1, 4
    sub s5, s3, t1
    sltiu s5, s5, 1
    or s5, s6, s5
    bne s5, zero, .LBB_219_5
    j .LBB_219_6
.LBB_219_4:
    mv s4, s7
    j .LBB_219_2
.LBB_219_5:
    li s9, 220
    li s8, 17
    li s7, 0
    li s6, 0
    li s5, 0
    li s4, 0
    mv a0, s9
    mv a1, s8
    mv a2, s7
    mv a3, s6
    mv a4, s5
    mv a5, s4
    mv s4, a0
    mv s2, s4
    j .LBB_219_1
.LBB_219_6:
    li t1, 3
    sub s3, s3, t1
    sltiu s3, s3, 1
    bne s3, zero, .LBB_219_9
    j .LBB_219_10
.LBB_219_7:
    mv s2, s4
    j .LBB_219_1
.LBB_219_8:
    j .LBB_219_7
.LBB_219_9:
    li s3, 57
    mv a0, s3
    mv s3, a0
    mv s2, s3
    j .LBB_219_1
.LBB_219_10:
    li a0, 33554434
    mv s3, a0
    mv s2, s3
    j .LBB_219_1
.LBB_219_11:
    j .LBB_219_7
.LBB_219_12:
    j .LBB_219_11
.LBB_219_13:
    j .LBB_219_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_fork, .-sys_fork

.globl sys_kill
.type sys_kill, %function
.p2align 2
sys_kill:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_220_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_220_3
    j .LBB_220_4
.LBB_220_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_220_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_220_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_220_5
    j .LBB_220_6
.LBB_220_4:
    mv s6, s7
    j .LBB_220_2
.LBB_220_5:
    li s6, 129
    mv a0, s6
    mv a1, s4
    mv a2, s3
    mv s6, a0
    mv s2, s6
    j .LBB_220_1
.LBB_220_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_220_9
    j .LBB_220_10
.LBB_220_7:
    mv s2, s6
    j .LBB_220_1
.LBB_220_8:
    j .LBB_220_7
.LBB_220_9:
    li s5, 62
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_220_1
.LBB_220_10:
    li a0, 33554469
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_220_1
.LBB_220_11:
    j .LBB_220_7
.LBB_220_12:
    j .LBB_220_11
.LBB_220_13:
    j .LBB_220_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_kill, .-sys_kill

.globl sys_wait4
.type sys_wait4, %function
.p2align 2
sys_wait4:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_221_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_221_3
    j .LBB_221_4
.LBB_221_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_221_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_221_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_221_5
    j .LBB_221_6
.LBB_221_4:
    ld s5, -88(s0)
    j .LBB_221_2
.LBB_221_5:
    li s3, 260
    li s2, 0
    mv a0, s3
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv a4, s2
    mv s2, a0
    mv s6, s2
    j .LBB_221_1
.LBB_221_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_221_9
    j .LBB_221_10
.LBB_221_7:
    mv s6, s2
    j .LBB_221_1
.LBB_221_8:
    j .LBB_221_7
.LBB_221_9:
    li s4, 61
    li s3, 0
    mv a0, s4
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv a4, s3
    mv s3, a0
    mv s6, s3
    j .LBB_221_1
.LBB_221_10:
    li s3, 0
    li a0, 33554439
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv a4, s3
    mv s3, a0
    mv s6, s3
    j .LBB_221_1
.LBB_221_11:
    j .LBB_221_7
.LBB_221_12:
    j .LBB_221_11
.LBB_221_13:
    j .LBB_221_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_wait4, .-sys_wait4

.globl sys_execve
.type sys_execve, %function
.p2align 2
sys_execve:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_222_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_222_3
    j .LBB_222_4
.LBB_222_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_222_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_222_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_222_5
    j .LBB_222_6
.LBB_222_4:
    ld s5, -88(s0)
    j .LBB_222_2
.LBB_222_5:
    li s2, 221
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_222_1
.LBB_222_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_222_9
    j .LBB_222_10
.LBB_222_7:
    mv s6, s3
    j .LBB_222_1
.LBB_222_8:
    j .LBB_222_7
.LBB_222_9:
    li s2, 59
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_222_1
.LBB_222_10:
    li a0, 33554491
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_222_1
.LBB_222_11:
    j .LBB_222_7
.LBB_222_12:
    j .LBB_222_11
.LBB_222_13:
    j .LBB_222_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_execve, .-sys_execve

.globl sys_read
.type sys_read, %function
.p2align 2
sys_read:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_223_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_223_3
    j .LBB_223_4
.LBB_223_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_223_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_223_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_223_5
    j .LBB_223_6
.LBB_223_4:
    ld s5, -88(s0)
    j .LBB_223_2
.LBB_223_5:
    li s2, 63
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_223_1
.LBB_223_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_223_9
    j .LBB_223_10
.LBB_223_7:
    mv s6, s3
    j .LBB_223_1
.LBB_223_8:
    j .LBB_223_7
.LBB_223_9:
    li s2, 0
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_223_1
.LBB_223_10:
    li a0, 33554435
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_223_1
.LBB_223_11:
    j .LBB_223_7
.LBB_223_12:
    j .LBB_223_11
.LBB_223_13:
    j .LBB_223_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_read, .-sys_read

.globl sys_write
.type sys_write, %function
.p2align 2
sys_write:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_224_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_224_3
    j .LBB_224_4
.LBB_224_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_224_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_224_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_224_5
    j .LBB_224_6
.LBB_224_4:
    ld s5, -88(s0)
    j .LBB_224_2
.LBB_224_5:
    li s2, 64
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_224_1
.LBB_224_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_224_9
    j .LBB_224_10
.LBB_224_7:
    mv s6, s3
    j .LBB_224_1
.LBB_224_8:
    j .LBB_224_7
.LBB_224_9:
    li s2, 1
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_224_1
.LBB_224_10:
    li a0, 33554436
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_224_1
.LBB_224_11:
    j .LBB_224_7
.LBB_224_12:
    j .LBB_224_11
.LBB_224_13:
    j .LBB_224_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_write, .-sys_write

.globl sys_open
.type sys_open, %function
.p2align 2
sys_open:
    addi sp, sp, -192
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 192
.LBB_225_0:
    mv s9, a0
    mv s3, a1
    mv s8, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    sd s1, -96(s0)
    ld t0, -96(s0)
    beq t0, zero, .LBB_225_3
    j .LBB_225_4
.LBB_225_1:
    li s1, 0
    mv a0, s7
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_225_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_225_3:
    li t1, 2
    sub s4, s5, t1
    sltiu s4, s4, 1
    li t1, 4
    sub s2, s5, t1
    sltiu s2, s2, 1
    or s2, s4, s2
    bne s2, zero, .LBB_225_5
    j .LBB_225_6
.LBB_225_4:
    ld s6, -96(s0)
    j .LBB_225_2
.LBB_225_5:
    li s1, 0
    mv a0, s3
    call linux_open_flags
    mv s4, a0
    mv s2, s1
    beq s2, zero, .LBB_225_8
    j .LBB_225_9
.LBB_225_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_225_11
    j .LBB_225_12
.LBB_225_7:
    ld s7, -104(s0)
    j .LBB_225_1
.LBB_225_8:
    mv s5, s4
    li s4, 56
    mv a0, s4
    li a1, -100
    mv a2, s9
    mv a3, s5
    mv a4, s8
    mv s4, a0
    mv s7, s4
    j .LBB_225_1
.LBB_225_9:
    mv s6, s2
    j .LBB_225_2
.LBB_225_10:
    j .LBB_225_7
.LBB_225_11:
    li s1, 0
    mv a0, s3
    call linux_open_flags
    mv s2, a0
    mv s5, s1
    beq s5, zero, .LBB_225_14
    j .LBB_225_15
.LBB_225_12:
    li s1, 0
    mv a0, s3
    call darwin_open_flags
    mv s4, a0
    mv s3, s1
    beq s3, zero, .LBB_225_17
    j .LBB_225_18
.LBB_225_13:
    j .LBB_225_7
.LBB_225_14:
    sd s2, -88(s0)
    li s2, 257
    mv a0, s2
    li a1, -100
    mv a2, s9
    ld a3, -88(s0)
    mv a4, s8
    mv s2, a0
    mv s7, s2
    j .LBB_225_1
.LBB_225_15:
    mv s6, s5
    j .LBB_225_2
.LBB_225_16:
    j .LBB_225_13
.LBB_225_17:
    li a0, 33554437
    mv a1, s9
    mv a2, s4
    mv a3, s8
    mv s2, a0
    mv s7, s2
    j .LBB_225_1
.LBB_225_18:
    mv s6, s3
    j .LBB_225_2
.LBB_225_19:
    j .LBB_225_13
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.size sys_open, .-sys_open

.globl sys_close
.type sys_close, %function
.p2align 2
sys_close:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_226_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    mv s6, s1
    beq s6, zero, .LBB_226_3
    j .LBB_226_4
.LBB_226_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_226_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_226_3:
    li t1, 2
    sub s8, s4, t1
    sltiu s8, s8, 1
    li t1, 4
    sub s7, s4, t1
    sltiu s7, s7, 1
    or s7, s8, s7
    bne s7, zero, .LBB_226_5
    j .LBB_226_6
.LBB_226_4:
    mv s5, s6
    j .LBB_226_2
.LBB_226_5:
    li s5, 57
    mv a0, s5
    mv a1, s3
    mv s5, a0
    mv s2, s5
    j .LBB_226_1
.LBB_226_6:
    li t1, 3
    sub s4, s4, t1
    sltiu s4, s4, 1
    bne s4, zero, .LBB_226_9
    j .LBB_226_10
.LBB_226_7:
    mv s2, s5
    j .LBB_226_1
.LBB_226_8:
    j .LBB_226_7
.LBB_226_9:
    li s4, 3
    mv a0, s4
    mv a1, s3
    mv s4, a0
    mv s2, s4
    j .LBB_226_1
.LBB_226_10:
    li a0, 33554438
    mv a1, s3
    mv s3, a0
    mv s2, s3
    j .LBB_226_1
.LBB_226_11:
    j .LBB_226_7
.LBB_226_12:
    j .LBB_226_11
.LBB_226_13:
    j .LBB_226_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_close, .-sys_close

.globl sys_lseek
.type sys_lseek, %function
.p2align 2
sys_lseek:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_227_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_227_3
    j .LBB_227_4
.LBB_227_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_227_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_227_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_227_5
    j .LBB_227_6
.LBB_227_4:
    ld s5, -88(s0)
    j .LBB_227_2
.LBB_227_5:
    li s2, 62
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_227_1
.LBB_227_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_227_9
    j .LBB_227_10
.LBB_227_7:
    mv s6, s3
    j .LBB_227_1
.LBB_227_8:
    j .LBB_227_7
.LBB_227_9:
    li s2, 8
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_227_1
.LBB_227_10:
    li a0, 33554631
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_227_1
.LBB_227_11:
    j .LBB_227_7
.LBB_227_12:
    j .LBB_227_11
.LBB_227_13:
    j .LBB_227_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_lseek, .-sys_lseek

.globl sys_fstat
.type sys_fstat, %function
.p2align 2
sys_fstat:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_228_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_228_3
    j .LBB_228_4
.LBB_228_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_228_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_228_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_228_5
    j .LBB_228_6
.LBB_228_4:
    mv s6, s7
    j .LBB_228_2
.LBB_228_5:
    li s6, 80
    mv a0, s6
    mv a1, s4
    mv a2, s3
    mv s6, a0
    mv s2, s6
    j .LBB_228_1
.LBB_228_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_228_9
    j .LBB_228_10
.LBB_228_7:
    mv s2, s6
    j .LBB_228_1
.LBB_228_8:
    j .LBB_228_7
.LBB_228_9:
    li s5, 5
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_228_1
.LBB_228_10:
    li a0, 33554771
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_228_1
.LBB_228_11:
    j .LBB_228_7
.LBB_228_12:
    j .LBB_228_11
.LBB_228_13:
    j .LBB_228_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_fstat, .-sys_fstat

.globl sys_ftruncate
.type sys_ftruncate, %function
.p2align 2
sys_ftruncate:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_229_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_229_3
    j .LBB_229_4
.LBB_229_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_229_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_229_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_229_5
    j .LBB_229_6
.LBB_229_4:
    mv s6, s7
    j .LBB_229_2
.LBB_229_5:
    li s6, 46
    mv a0, s6
    mv a1, s4
    mv a2, s3
    mv s6, a0
    mv s2, s6
    j .LBB_229_1
.LBB_229_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_229_9
    j .LBB_229_10
.LBB_229_7:
    mv s2, s6
    j .LBB_229_1
.LBB_229_8:
    j .LBB_229_7
.LBB_229_9:
    li s5, 77
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_229_1
.LBB_229_10:
    li a0, 33554633
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_229_1
.LBB_229_11:
    j .LBB_229_7
.LBB_229_12:
    j .LBB_229_11
.LBB_229_13:
    j .LBB_229_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_ftruncate, .-sys_ftruncate

.globl sys_unlink
.type sys_unlink, %function
.p2align 2
sys_unlink:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_230_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    mv s6, s1
    beq s6, zero, .LBB_230_3
    j .LBB_230_4
.LBB_230_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_230_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_230_3:
    li t1, 2
    sub s8, s4, t1
    sltiu s8, s8, 1
    li t1, 4
    sub s7, s4, t1
    sltiu s7, s7, 1
    or s7, s8, s7
    bne s7, zero, .LBB_230_5
    j .LBB_230_6
.LBB_230_4:
    mv s5, s6
    j .LBB_230_2
.LBB_230_5:
    li s6, 35
    li s5, 0
    mv a0, s6
    li a1, -100
    mv a2, s3
    mv a3, s5
    mv s5, a0
    mv s2, s5
    j .LBB_230_1
.LBB_230_6:
    li t1, 3
    sub s4, s4, t1
    sltiu s4, s4, 1
    bne s4, zero, .LBB_230_9
    j .LBB_230_10
.LBB_230_7:
    mv s2, s5
    j .LBB_230_1
.LBB_230_8:
    j .LBB_230_7
.LBB_230_9:
    li s4, 87
    mv a0, s4
    mv a1, s3
    mv s4, a0
    mv s2, s4
    j .LBB_230_1
.LBB_230_10:
    li a0, 33554442
    mv a1, s3
    mv s3, a0
    mv s2, s3
    j .LBB_230_1
.LBB_230_11:
    j .LBB_230_7
.LBB_230_12:
    j .LBB_230_11
.LBB_230_13:
    j .LBB_230_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_unlink, .-sys_unlink

.globl sys_rename
.type sys_rename, %function
.p2align 2
sys_rename:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_231_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_231_3
    j .LBB_231_4
.LBB_231_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_231_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_231_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_231_5
    j .LBB_231_6
.LBB_231_4:
    mv s6, s7
    j .LBB_231_2
.LBB_231_5:
    li s6, 38
    mv a0, s6
    li a1, -100
    mv a2, s4
    li a3, -100
    mv a4, s3
    mv s6, a0
    mv s2, s6
    j .LBB_231_1
.LBB_231_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_231_9
    j .LBB_231_10
.LBB_231_7:
    mv s2, s6
    j .LBB_231_1
.LBB_231_8:
    j .LBB_231_7
.LBB_231_9:
    li s5, 82
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_231_1
.LBB_231_10:
    li a0, 33554560
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_231_1
.LBB_231_11:
    j .LBB_231_7
.LBB_231_12:
    j .LBB_231_11
.LBB_231_13:
    j .LBB_231_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_rename, .-sys_rename

.globl sys_mkdir
.type sys_mkdir, %function
.p2align 2
sys_mkdir:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_232_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_232_3
    j .LBB_232_4
.LBB_232_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_232_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_232_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_232_5
    j .LBB_232_6
.LBB_232_4:
    mv s6, s7
    j .LBB_232_2
.LBB_232_5:
    li s6, 34
    mv a0, s6
    li a1, -100
    mv a2, s4
    mv a3, s3
    mv s6, a0
    mv s2, s6
    j .LBB_232_1
.LBB_232_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_232_9
    j .LBB_232_10
.LBB_232_7:
    mv s2, s6
    j .LBB_232_1
.LBB_232_8:
    j .LBB_232_7
.LBB_232_9:
    li s5, 83
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_232_1
.LBB_232_10:
    li a0, 33554568
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_232_1
.LBB_232_11:
    j .LBB_232_7
.LBB_232_12:
    j .LBB_232_11
.LBB_232_13:
    j .LBB_232_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_mkdir, .-sys_mkdir

.globl sys_rmdir
.type sys_rmdir, %function
.p2align 2
sys_rmdir:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_233_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    mv s6, s1
    beq s6, zero, .LBB_233_3
    j .LBB_233_4
.LBB_233_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_233_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_233_3:
    li t1, 2
    sub s8, s4, t1
    sltiu s8, s8, 1
    li t1, 4
    sub s7, s4, t1
    sltiu s7, s7, 1
    or s7, s8, s7
    bne s7, zero, .LBB_233_5
    j .LBB_233_6
.LBB_233_4:
    mv s5, s6
    j .LBB_233_2
.LBB_233_5:
    li s6, 35
    li s5, 512
    mv a0, s6
    li a1, -100
    mv a2, s3
    mv a3, s5
    mv s5, a0
    mv s2, s5
    j .LBB_233_1
.LBB_233_6:
    li t1, 3
    sub s4, s4, t1
    sltiu s4, s4, 1
    bne s4, zero, .LBB_233_9
    j .LBB_233_10
.LBB_233_7:
    mv s2, s5
    j .LBB_233_1
.LBB_233_8:
    j .LBB_233_7
.LBB_233_9:
    li s4, 84
    mv a0, s4
    mv a1, s3
    mv s4, a0
    mv s2, s4
    j .LBB_233_1
.LBB_233_10:
    li a0, 33554569
    mv a1, s3
    mv s3, a0
    mv s2, s3
    j .LBB_233_1
.LBB_233_11:
    j .LBB_233_7
.LBB_233_12:
    j .LBB_233_11
.LBB_233_13:
    j .LBB_233_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_rmdir, .-sys_rmdir

.globl sys_getcwd
.type sys_getcwd, %function
.p2align 2
sys_getcwd:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_234_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_234_3
    j .LBB_234_4
.LBB_234_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_234_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_234_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_234_5
    j .LBB_234_6
.LBB_234_4:
    mv s6, s7
    j .LBB_234_2
.LBB_234_5:
    li s6, 17
    mv a0, s6
    mv a1, s4
    mv a2, s3
    mv s6, a0
    mv s2, s6
    j .LBB_234_1
.LBB_234_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_234_9
    j .LBB_234_10
.LBB_234_7:
    mv s2, s6
    j .LBB_234_1
.LBB_234_8:
    j .LBB_234_7
.LBB_234_9:
    li s5, 79
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_234_1
.LBB_234_10:
    li a0, 33554728
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_234_1
.LBB_234_11:
    j .LBB_234_7
.LBB_234_12:
    j .LBB_234_11
.LBB_234_13:
    j .LBB_234_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_getcwd, .-sys_getcwd

.globl sys_chmod
.type sys_chmod, %function
.p2align 2
sys_chmod:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_235_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_235_3
    j .LBB_235_4
.LBB_235_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_235_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_235_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_235_5
    j .LBB_235_6
.LBB_235_4:
    mv s6, s7
    j .LBB_235_2
.LBB_235_5:
    li s6, 53
    mv a0, s6
    li a1, -100
    mv a2, s4
    mv a3, s3
    mv s6, a0
    mv s2, s6
    j .LBB_235_1
.LBB_235_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_235_9
    j .LBB_235_10
.LBB_235_7:
    mv s2, s6
    j .LBB_235_1
.LBB_235_8:
    j .LBB_235_7
.LBB_235_9:
    li s5, 90
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_235_1
.LBB_235_10:
    li a0, 33554447
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_235_1
.LBB_235_11:
    j .LBB_235_7
.LBB_235_12:
    j .LBB_235_11
.LBB_235_13:
    j .LBB_235_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_chmod, .-sys_chmod

.globl sys_mmap
.type sys_mmap, %function
.p2align 2
sys_mmap:
    addi sp, sp, -208
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 208
.LBB_236_0:
    sd a0, -104(s0)
    mv s9, a1
    mv s8, a2
    mv s7, a3
    mv s6, a4
    mv s5, a5
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s3, a0
    sd s1, -112(s0)
    ld t0, -112(s0)
    beq t0, zero, .LBB_236_3
    j .LBB_236_4
.LBB_236_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_236_2:
    ld s1, -96(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_236_3:
    li t1, 2
    sub t0, s3, t1
    sltiu t0, t0, 1
    sd t0, -88(s0)
    li t1, 4
    sub s2, s3, t1
    sltiu s2, s2, 1
    ld t0, -88(s0)
    or s2, t0, s2
    bne s2, zero, .LBB_236_5
    j .LBB_236_6
.LBB_236_4:
    ld t0, -112(s0)
    sd t0, -96(s0)
    j .LBB_236_2
.LBB_236_5:
    li s2, 222
    mv a0, s2
    ld a1, -104(s0)
    mv a2, s9
    mv a3, s8
    mv a4, s7
    mv a5, s6
    mv a6, s5
    mv s2, a0
    mv s4, s2
    j .LBB_236_1
.LBB_236_6:
    li t1, 3
    sub s2, s3, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_236_9
    j .LBB_236_10
.LBB_236_7:
    mv s4, s3
    j .LBB_236_1
.LBB_236_8:
    j .LBB_236_7
.LBB_236_9:
    li s2, 9
    mv a0, s2
    ld a1, -104(s0)
    mv a2, s9
    mv a3, s8
    mv a4, s7
    mv a5, s6
    mv a6, s5
    mv s2, a0
    mv s4, s2
    j .LBB_236_1
.LBB_236_10:
    li a0, 33554629
    ld a1, -104(s0)
    mv a2, s9
    mv a3, s8
    mv a4, s7
    mv a5, s6
    mv a6, s5
    mv s2, a0
    mv s4, s2
    j .LBB_236_1
.LBB_236_11:
    j .LBB_236_7
.LBB_236_12:
    j .LBB_236_11
.LBB_236_13:
    j .LBB_236_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.size sys_mmap, .-sys_mmap

.globl sys_munmap
.type sys_munmap, %function
.p2align 2
sys_munmap:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_237_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_237_3
    j .LBB_237_4
.LBB_237_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_237_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_237_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_237_5
    j .LBB_237_6
.LBB_237_4:
    mv s6, s7
    j .LBB_237_2
.LBB_237_5:
    li s6, 215
    mv a0, s6
    mv a1, s4
    mv a2, s3
    mv s6, a0
    mv s2, s6
    j .LBB_237_1
.LBB_237_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_237_9
    j .LBB_237_10
.LBB_237_7:
    mv s2, s6
    j .LBB_237_1
.LBB_237_8:
    j .LBB_237_7
.LBB_237_9:
    li s5, 11
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_237_1
.LBB_237_10:
    li a0, 33554505
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_237_1
.LBB_237_11:
    j .LBB_237_7
.LBB_237_12:
    j .LBB_237_11
.LBB_237_13:
    j .LBB_237_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_munmap, .-sys_munmap

.globl sys_mprotect
.type sys_mprotect, %function
.p2align 2
sys_mprotect:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_238_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_238_3
    j .LBB_238_4
.LBB_238_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_238_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_238_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_238_5
    j .LBB_238_6
.LBB_238_4:
    ld s5, -88(s0)
    j .LBB_238_2
.LBB_238_5:
    li s2, 226
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_238_1
.LBB_238_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_238_9
    j .LBB_238_10
.LBB_238_7:
    mv s6, s3
    j .LBB_238_1
.LBB_238_8:
    j .LBB_238_7
.LBB_238_9:
    li s2, 10
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_238_1
.LBB_238_10:
    li a0, 33554506
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_238_1
.LBB_238_11:
    j .LBB_238_7
.LBB_238_12:
    j .LBB_238_11
.LBB_238_13:
    j .LBB_238_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_mprotect, .-sys_mprotect

.globl sys_pipe
.type sys_pipe, %function
.p2align 2
sys_pipe:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_239_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    mv s6, s1
    beq s6, zero, .LBB_239_3
    j .LBB_239_4
.LBB_239_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_239_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_239_3:
    li t1, 2
    sub s8, s4, t1
    sltiu s8, s8, 1
    li t1, 4
    sub s7, s4, t1
    sltiu s7, s7, 1
    or s7, s8, s7
    bne s7, zero, .LBB_239_5
    j .LBB_239_6
.LBB_239_4:
    mv s5, s6
    j .LBB_239_2
.LBB_239_5:
    li s6, 59
    li s5, 0
    mv a0, s6
    mv a1, s3
    mv a2, s5
    mv s5, a0
    mv s2, s5
    j .LBB_239_1
.LBB_239_6:
    li t1, 3
    sub s4, s4, t1
    sltiu s4, s4, 1
    bne s4, zero, .LBB_239_9
    j .LBB_239_10
.LBB_239_7:
    mv s2, s6
    j .LBB_239_1
.LBB_239_8:
    j .LBB_239_7
.LBB_239_9:
    li s5, 293
    li s4, 0
    mv a0, s5
    mv a1, s3
    mv a2, s4
    mv s4, a0
    mv s2, s4
    j .LBB_239_1
.LBB_239_10:
    li a0, 33554474
    mv a1, s3
    mv s3, a0
    mv s2, s3
    j .LBB_239_1
.LBB_239_11:
    j .LBB_239_7
.LBB_239_12:
    j .LBB_239_11
.LBB_239_13:
    j .LBB_239_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_pipe, .-sys_pipe

.globl sys_dup
.type sys_dup, %function
.p2align 2
sys_dup:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_240_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    mv s6, s1
    beq s6, zero, .LBB_240_3
    j .LBB_240_4
.LBB_240_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_240_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_240_3:
    li t1, 2
    sub s8, s4, t1
    sltiu s8, s8, 1
    li t1, 4
    sub s7, s4, t1
    sltiu s7, s7, 1
    or s7, s8, s7
    bne s7, zero, .LBB_240_5
    j .LBB_240_6
.LBB_240_4:
    mv s5, s6
    j .LBB_240_2
.LBB_240_5:
    li s5, 23
    mv a0, s5
    mv a1, s3
    mv s5, a0
    mv s2, s5
    j .LBB_240_1
.LBB_240_6:
    li t1, 3
    sub s4, s4, t1
    sltiu s4, s4, 1
    bne s4, zero, .LBB_240_9
    j .LBB_240_10
.LBB_240_7:
    mv s2, s5
    j .LBB_240_1
.LBB_240_8:
    j .LBB_240_7
.LBB_240_9:
    li s4, 32
    mv a0, s4
    mv a1, s3
    mv s4, a0
    mv s2, s4
    j .LBB_240_1
.LBB_240_10:
    li a0, 33554473
    mv a1, s3
    mv s3, a0
    mv s2, s3
    j .LBB_240_1
.LBB_240_11:
    j .LBB_240_7
.LBB_240_12:
    j .LBB_240_11
.LBB_240_13:
    j .LBB_240_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_dup, .-sys_dup

.globl sys_socket
.type sys_socket, %function
.p2align 2
sys_socket:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_241_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_241_3
    j .LBB_241_4
.LBB_241_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_241_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_241_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_241_5
    j .LBB_241_6
.LBB_241_4:
    ld s5, -88(s0)
    j .LBB_241_2
.LBB_241_5:
    li a0, 198
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_241_1
.LBB_241_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_241_9
    j .LBB_241_10
.LBB_241_7:
    mv s6, s3
    j .LBB_241_1
.LBB_241_8:
    j .LBB_241_7
.LBB_241_9:
    li s2, 41
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_241_1
.LBB_241_10:
    li a0, 33554529
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_241_1
.LBB_241_11:
    j .LBB_241_7
.LBB_241_12:
    j .LBB_241_11
.LBB_241_13:
    j .LBB_241_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_socket, .-sys_socket

.globl sys_connect
.type sys_connect, %function
.p2align 2
sys_connect:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_242_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_242_3
    j .LBB_242_4
.LBB_242_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_242_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_242_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_242_5
    j .LBB_242_6
.LBB_242_4:
    ld s5, -88(s0)
    j .LBB_242_2
.LBB_242_5:
    li a0, 203
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_242_1
.LBB_242_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_242_9
    j .LBB_242_10
.LBB_242_7:
    mv s6, s3
    j .LBB_242_1
.LBB_242_8:
    j .LBB_242_7
.LBB_242_9:
    li s2, 42
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_242_1
.LBB_242_10:
    li a0, 33554530
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_242_1
.LBB_242_11:
    j .LBB_242_7
.LBB_242_12:
    j .LBB_242_11
.LBB_242_13:
    j .LBB_242_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_connect, .-sys_connect

.globl sys_bind
.type sys_bind, %function
.p2align 2
sys_bind:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_243_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_243_3
    j .LBB_243_4
.LBB_243_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_243_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_243_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_243_5
    j .LBB_243_6
.LBB_243_4:
    ld s5, -88(s0)
    j .LBB_243_2
.LBB_243_5:
    li a0, 200
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_243_1
.LBB_243_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_243_9
    j .LBB_243_10
.LBB_243_7:
    mv s6, s3
    j .LBB_243_1
.LBB_243_8:
    j .LBB_243_7
.LBB_243_9:
    li s2, 49
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_243_1
.LBB_243_10:
    li a0, 33554536
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_243_1
.LBB_243_11:
    j .LBB_243_7
.LBB_243_12:
    j .LBB_243_11
.LBB_243_13:
    j .LBB_243_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_bind, .-sys_bind

.globl sys_listen
.type sys_listen, %function
.p2align 2
sys_listen:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_244_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_244_3
    j .LBB_244_4
.LBB_244_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_244_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_244_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_244_5
    j .LBB_244_6
.LBB_244_4:
    mv s6, s7
    j .LBB_244_2
.LBB_244_5:
    li a0, 201
    mv a1, s4
    mv a2, s3
    mv s6, a0
    mv s2, s6
    j .LBB_244_1
.LBB_244_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_244_9
    j .LBB_244_10
.LBB_244_7:
    mv s2, s6
    j .LBB_244_1
.LBB_244_8:
    j .LBB_244_7
.LBB_244_9:
    li s5, 50
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_244_1
.LBB_244_10:
    li a0, 33554538
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_244_1
.LBB_244_11:
    j .LBB_244_7
.LBB_244_12:
    j .LBB_244_11
.LBB_244_13:
    j .LBB_244_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_listen, .-sys_listen

.globl sys_accept
.type sys_accept, %function
.p2align 2
sys_accept:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_245_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s4, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_245_3
    j .LBB_245_4
.LBB_245_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_245_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_245_3:
    li t1, 2
    sub s3, s4, t1
    sltiu s3, s3, 1
    li t1, 4
    sub s2, s4, t1
    sltiu s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_245_5
    j .LBB_245_6
.LBB_245_4:
    ld s5, -88(s0)
    j .LBB_245_2
.LBB_245_5:
    li a0, 202
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_245_1
.LBB_245_6:
    li t1, 3
    sub s2, s4, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_245_9
    j .LBB_245_10
.LBB_245_7:
    mv s6, s3
    j .LBB_245_1
.LBB_245_8:
    j .LBB_245_7
.LBB_245_9:
    li s2, 43
    mv a0, s2
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_245_1
.LBB_245_10:
    li a0, 33554462
    mv a1, s9
    mv a2, s8
    mv a3, s7
    mv s2, a0
    mv s6, s2
    j .LBB_245_1
.LBB_245_11:
    j .LBB_245_7
.LBB_245_12:
    j .LBB_245_11
.LBB_245_13:
    j .LBB_245_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size sys_accept, .-sys_accept

.globl sys_sendto
.type sys_sendto, %function
.p2align 2
sys_sendto:
    addi sp, sp, -208
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 208
.LBB_246_0:
    sd a0, -104(s0)
    mv s9, a1
    mv s8, a2
    mv s7, a3
    mv s6, a4
    mv s5, a5
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s3, a0
    sd s1, -112(s0)
    ld t0, -112(s0)
    beq t0, zero, .LBB_246_3
    j .LBB_246_4
.LBB_246_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_246_2:
    ld s1, -96(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_246_3:
    li t1, 2
    sub t0, s3, t1
    sltiu t0, t0, 1
    sd t0, -88(s0)
    li t1, 4
    sub s2, s3, t1
    sltiu s2, s2, 1
    ld t0, -88(s0)
    or s2, t0, s2
    bne s2, zero, .LBB_246_5
    j .LBB_246_6
.LBB_246_4:
    ld t0, -112(s0)
    sd t0, -96(s0)
    j .LBB_246_2
.LBB_246_5:
    li s2, 206
    mv a0, s2
    ld a1, -104(s0)
    mv a2, s9
    mv a3, s8
    mv a4, s7
    mv a5, s6
    mv a6, s5
    mv s2, a0
    mv s4, s2
    j .LBB_246_1
.LBB_246_6:
    li t1, 3
    sub s2, s3, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_246_9
    j .LBB_246_10
.LBB_246_7:
    mv s4, s3
    j .LBB_246_1
.LBB_246_8:
    j .LBB_246_7
.LBB_246_9:
    li s2, 44
    mv a0, s2
    ld a1, -104(s0)
    mv a2, s9
    mv a3, s8
    mv a4, s7
    mv a5, s6
    mv a6, s5
    mv s2, a0
    mv s4, s2
    j .LBB_246_1
.LBB_246_10:
    li a0, 33554565
    ld a1, -104(s0)
    mv a2, s9
    mv a3, s8
    mv a4, s7
    mv a5, s6
    mv a6, s5
    mv s2, a0
    mv s4, s2
    j .LBB_246_1
.LBB_246_11:
    j .LBB_246_7
.LBB_246_12:
    j .LBB_246_11
.LBB_246_13:
    j .LBB_246_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.size sys_sendto, .-sys_sendto

.globl sys_recvfrom
.type sys_recvfrom, %function
.p2align 2
sys_recvfrom:
    addi sp, sp, -208
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 208
.LBB_247_0:
    sd a0, -104(s0)
    mv s9, a1
    mv s8, a2
    mv s7, a3
    mv s6, a4
    mv s5, a5
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s3, a0
    sd s1, -112(s0)
    ld t0, -112(s0)
    beq t0, zero, .LBB_247_3
    j .LBB_247_4
.LBB_247_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_247_2:
    ld s1, -96(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_247_3:
    li t1, 2
    sub t0, s3, t1
    sltiu t0, t0, 1
    sd t0, -88(s0)
    li t1, 4
    sub s2, s3, t1
    sltiu s2, s2, 1
    ld t0, -88(s0)
    or s2, t0, s2
    bne s2, zero, .LBB_247_5
    j .LBB_247_6
.LBB_247_4:
    ld t0, -112(s0)
    sd t0, -96(s0)
    j .LBB_247_2
.LBB_247_5:
    li s2, 207
    mv a0, s2
    ld a1, -104(s0)
    mv a2, s9
    mv a3, s8
    mv a4, s7
    mv a5, s6
    mv a6, s5
    mv s2, a0
    mv s4, s2
    j .LBB_247_1
.LBB_247_6:
    li t1, 3
    sub s2, s3, t1
    sltiu s2, s2, 1
    bne s2, zero, .LBB_247_9
    j .LBB_247_10
.LBB_247_7:
    mv s4, s3
    j .LBB_247_1
.LBB_247_8:
    j .LBB_247_7
.LBB_247_9:
    li s2, 45
    mv a0, s2
    ld a1, -104(s0)
    mv a2, s9
    mv a3, s8
    mv a4, s7
    mv a5, s6
    mv a6, s5
    mv s2, a0
    mv s4, s2
    j .LBB_247_1
.LBB_247_10:
    li a0, 33554461
    ld a1, -104(s0)
    mv a2, s9
    mv a3, s8
    mv a4, s7
    mv a5, s6
    mv a6, s5
    mv s2, a0
    mv s4, s2
    j .LBB_247_1
.LBB_247_11:
    j .LBB_247_7
.LBB_247_12:
    j .LBB_247_11
.LBB_247_13:
    j .LBB_247_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.size sys_recvfrom, .-sys_recvfrom

.globl sys_kqueue
.type sys_kqueue, %function
.p2align 2
sys_kqueue:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_248_0:
    li s2, 0
    li s2, 0
    li a0, 33554794
    mv s2, a0
    j .LBB_248_1
.LBB_248_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_248_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_248_3:
    j .LBB_248_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_kqueue, .-sys_kqueue

.globl sys_kevent
.type sys_kevent, %function
.p2align 2
sys_kevent:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_249_0:
    mv s8, a0
    mv s7, a1
    mv s6, a2
    mv s5, a3
    mv s4, a4
    mv s3, a5
    li s2, 0
    li s2, 0
    li a0, 33554795
    mv a1, s8
    mv a2, s7
    mv a3, s6
    mv a4, s5
    mv a5, s4
    mv a6, s3
    mv s2, a0
    j .LBB_249_1
.LBB_249_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_249_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_249_3:
    j .LBB_249_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_kevent, .-sys_kevent

.globl sys_clock_gettime
.type sys_clock_gettime, %function
.p2align 2
sys_clock_gettime:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_250_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_250_3
    j .LBB_250_4
.LBB_250_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_250_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_250_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_250_5
    j .LBB_250_6
.LBB_250_4:
    mv s6, s7
    j .LBB_250_2
.LBB_250_5:
    li s6, 113
    mv a0, s6
    mv a1, s4
    mv a2, s3
    mv s6, a0
    mv s2, s6
    j .LBB_250_1
.LBB_250_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_250_9
    j .LBB_250_10
.LBB_250_7:
    mv s2, s6
    j .LBB_250_1
.LBB_250_8:
    j .LBB_250_7
.LBB_250_9:
    li s5, 228
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_250_1
.LBB_250_10:
    li a0, 33554848
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_250_1
.LBB_250_11:
    j .LBB_250_7
.LBB_250_12:
    j .LBB_250_11
.LBB_250_13:
    j .LBB_250_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_clock_gettime, .-sys_clock_gettime

.globl sys_getrusage
.type sys_getrusage, %function
.p2align 2
sys_getrusage:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_251_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s7, s1
    beq s7, zero, .LBB_251_3
    j .LBB_251_4
.LBB_251_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_251_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_251_3:
    li t1, 2
    sub s9, s5, t1
    sltiu s9, s9, 1
    li t1, 4
    sub s8, s5, t1
    sltiu s8, s8, 1
    or s8, s9, s8
    bne s8, zero, .LBB_251_5
    j .LBB_251_6
.LBB_251_4:
    mv s6, s7
    j .LBB_251_2
.LBB_251_5:
    li s6, 165
    mv a0, s6
    mv a1, s4
    mv a2, s3
    mv s6, a0
    mv s2, s6
    j .LBB_251_1
.LBB_251_6:
    li t1, 3
    sub s5, s5, t1
    sltiu s5, s5, 1
    bne s5, zero, .LBB_251_9
    j .LBB_251_10
.LBB_251_7:
    mv s2, s6
    j .LBB_251_1
.LBB_251_8:
    j .LBB_251_7
.LBB_251_9:
    li s5, 98
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s5, a0
    mv s2, s5
    j .LBB_251_1
.LBB_251_10:
    li s5, 33554549
    mv a0, s5
    mv a1, s4
    mv a2, s3
    mv s3, a0
    mv s2, s3
    j .LBB_251_1
.LBB_251_11:
    j .LBB_251_7
.LBB_251_12:
    j .LBB_251_11
.LBB_251_13:
    j .LBB_251_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size sys_getrusage, .-sys_getrusage

.globl write_stdout
.type write_stdout, %function
.p2align 2
write_stdout:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_252_0:
    mv s5, a0
    mv s3, a1
    li s4, 0
    li s2, 0
    li s1, 0
    li a0, 1
    mv a1, s5
    mv a2, s3
    call sys_write
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_252_3
    j .LBB_252_4
.LBB_252_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_252_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_252_3:
    j .LBB_252_1
.LBB_252_4:
    mv s2, s3
    j .LBB_252_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size write_stdout, .-write_stdout

.globl write_stderr
.type write_stderr, %function
.p2align 2
write_stderr:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_253_0:
    mv s5, a0
    mv s3, a1
    li s4, 0
    li s2, 0
    li s1, 0
    li a0, 2
    mv a1, s5
    mv a2, s3
    call sys_write
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_253_3
    j .LBB_253_4
.LBB_253_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_253_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_253_3:
    j .LBB_253_1
.LBB_253_4:
    mv s2, s3
    j .LBB_253_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size write_stderr, .-write_stderr

.globl read_file_raw
.type read_file_raw, %function
.p2align 2
read_file_raw:
    addi sp, sp, -256
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 256
.LBB_254_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s2, 0
    li s1, 0
    mv a0, s3
    li a1, 0
    mv a2, s2
    call sys_open
    mv s6, a0
    mv s2, s1
    beq s2, zero, .LBB_254_3
    j .LBB_254_4
.LBB_254_1:
    li s1, 0
    ld a0, -152(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 256
    ret
.LBB_254_2:
    mv s1, s7
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 256
    ret
.LBB_254_3:
    li s3, 0
    slt s3, s6, s3
    bne s3, zero, .LBB_254_5
    j .LBB_254_6
.LBB_254_4:
    mv s7, s2
    ld t0, -144(s0)
    sd t0, -120(s0)
    ld t0, -88(s0)
    sd t0, -96(s0)
    j .LBB_254_2
.LBB_254_5:
    li s2, 0
    sd s2, -152(s0)
    ld t0, -144(s0)
    sd t0, -168(s0)
    ld t0, -88(s0)
    sd t0, -160(s0)
    j .LBB_254_1
.LBB_254_6:
    li s3, 0
    li s2, 2
    li s1, 0
    mv a0, s6
    mv a1, s3
    mv a2, s2
    call sys_lseek
    mv s5, a0
    mv s2, s1
    beq s2, zero, .LBB_254_8
    j .LBB_254_9
.LBB_254_7:
    j .LBB_254_6
.LBB_254_8:
    li s4, 0
    li s3, 0
    li s1, 0
    mv a0, s6
    mv a1, s4
    mv a2, s3
    call sys_lseek
    mv s3, a0
    mv s3, s1
    beq s3, zero, .LBB_254_10
    j .LBB_254_11
.LBB_254_9:
    mv s7, s2
    ld t0, -144(s0)
    sd t0, -120(s0)
    ld t0, -88(s0)
    sd t0, -96(s0)
    j .LBB_254_2
.LBB_254_10:
    li s1, 0
    call sys_platform
    mv s4, a0
    mv s2, s1
    beq s2, zero, .LBB_254_12
    j .LBB_254_13
.LBB_254_11:
    mv s7, s3
    ld t0, -144(s0)
    sd t0, -120(s0)
    ld t0, -88(s0)
    sd t0, -96(s0)
    j .LBB_254_2
.LBB_254_12:
    li s3, 4096
    mv s9, s3
    li t1, 2
    sub s8, s4, t1
    sltiu s8, s8, 1
    li t1, 3
    sub s3, s4, t1
    sltiu s3, s3, 1
    or s3, s8, s3
    li t1, 4
    sub s4, s4, t1
    sltiu s4, s4, 1
    or s3, s3, s4
    bne s3, zero, .LBB_254_14
    mv s4, s9
    j .LBB_254_15
.LBB_254_13:
    mv s7, s2
    ld t0, -144(s0)
    sd t0, -120(s0)
    ld t0, -88(s0)
    sd t0, -96(s0)
    j .LBB_254_2
.LBB_254_14:
    li s2, 32
    mv s4, s2
    j .LBB_254_15
.LBB_254_15:
    li t0, 0
    sd t0, -128(s0)
    li s2, 1
    add s3, s5, s2
    li t0, 1
    li t1, 2
    or t0, t0, t1
    sd t0, -112(s0)
    li t0, 2
    or s9, t0, s4
    li s8, -1
    li s2, 0
    li s1, 0
    ld a0, -128(s0)
    mv a1, s3
    ld a2, -112(s0)
    mv a3, s9
    mv a4, s8
    mv a5, s2
    call sys_mmap
    mv s3, a0
    mv s8, s1
    beq s8, zero, .LBB_254_16
    j .LBB_254_17
.LBB_254_16:
    li s2, 0
    slt s2, s3, s2
    bne s2, zero, .LBB_254_18
    j .LBB_254_19
.LBB_254_17:
    mv s7, s8
    sd s4, -120(s0)
    ld t0, -88(s0)
    sd t0, -96(s0)
    j .LBB_254_2
.LBB_254_18:
    li s1, 0
    mv a0, s6
    call sys_close
    mv s2, a0
    mv s8, s1
    beq s8, zero, .LBB_254_20
    j .LBB_254_21
.LBB_254_19:
    li s2, 0
    j .LBB_254_23
.LBB_254_20:
    li s9, 0
    sd s9, -152(s0)
    sd s4, -168(s0)
    ld t0, -88(s0)
    sd t0, -160(s0)
    j .LBB_254_1
.LBB_254_21:
    mv s7, s8
    sd s4, -120(s0)
    ld t0, -88(s0)
    sd t0, -96(s0)
    j .LBB_254_2
.LBB_254_22:
    j .LBB_254_19
.LBB_254_23:
    slt s8, s2, s5
    beq s8, zero, .LBB_254_25
    j .LBB_254_24
.LBB_254_24:
    add s9, s3, s2
    sub s8, s5, s2
    li s1, 0
    mv a0, s6
    mv a1, s9
    mv a2, s8
    call sys_read
    mv s9, a0
    sd s1, -104(s0)
    ld t0, -104(s0)
    beq t0, zero, .LBB_254_26
    j .LBB_254_27
.LBB_254_25:
    li s8, 0
    mv a0, s3
    mv a1, s5
    mv a2, s8
    add t0, a0, a1
    sb a2, 0(t0)
    li s1, 0
    mv a0, s6
    call sys_close
    mv s8, a0
    sd s1, -136(s0)
    ld t0, -136(s0)
    beq t0, zero, .LBB_254_30
    j .LBB_254_31
.LBB_254_26:
    li s8, 0
    slt s8, s8, s9
    xori s8, s8, 1
    bne s8, zero, .LBB_254_28
    j .LBB_254_29
.LBB_254_27:
    ld s7, -104(s0)
    sd s4, -120(s0)
    sd s2, -96(s0)
    j .LBB_254_2
.LBB_254_28:
    j .LBB_254_25
.LBB_254_29:
    add s8, s2, s9
    mv s2, s8
    j .LBB_254_23
.LBB_254_30:
    sd s3, -152(s0)
    sd s4, -168(s0)
    sd s2, -160(s0)
    j .LBB_254_1
.LBB_254_31:
    ld s7, -136(s0)
    sd s4, -120(s0)
    sd s2, -96(s0)
    j .LBB_254_2
.LBB_254_32:
    sd s2, -152(s0)
    ld t0, -144(s0)
    sd t0, -168(s0)
    ld t0, -88(s0)
    sd t0, -160(s0)
    j .LBB_254_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 256
    ret
.size read_file_raw, .-read_file_raw

.globl write_file_raw
.type write_file_raw, %function
.p2align 2
write_file_raw:
    addi sp, sp, -208
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 208
.LBB_255_0:
    mv s3, a0
    mv s9, a1
    mv s8, a2
    mv s2, a3
    li s4, 0
    li s4, 0
    li t0, 1
    li t1, 8
    or s4, t0, t1
    li t1, 16
    or s4, s4, t1
    li s1, 0
    mv a0, s3
    mv a1, s4
    mv a2, s2
    call sys_open
    mv s5, a0
    mv s2, s1
    beq s2, zero, .LBB_255_3
    j .LBB_255_4
.LBB_255_1:
    li s1, 0
    mv a0, s7
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_255_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_255_3:
    li s3, 0
    slt s3, s5, s3
    bne s3, zero, .LBB_255_5
    j .LBB_255_6
.LBB_255_4:
    mv s6, s2
    ld t0, -120(s0)
    sd t0, -104(s0)
    j .LBB_255_2
.LBB_255_5:
    li s2, -1
    mv s7, s2
    ld t0, -120(s0)
    sd t0, -112(s0)
    j .LBB_255_1
.LBB_255_6:
    li s4, 0
    j .LBB_255_8
.LBB_255_7:
    j .LBB_255_6
.LBB_255_8:
    slt s2, s4, s8
    beq s2, zero, .LBB_255_10
    j .LBB_255_9
.LBB_255_9:
    add s3, s9, s4
    sub s2, s8, s4
    li s1, 0
    mv a0, s5
    mv a1, s3
    mv a2, s2
    call sys_write
    mv s3, a0
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_255_11
    j .LBB_255_12
.LBB_255_10:
    li s1, 0
    mv a0, s5
    call sys_close
    mv s2, a0
    sd s1, -96(s0)
    ld t0, -96(s0)
    beq t0, zero, .LBB_255_15
    j .LBB_255_16
.LBB_255_11:
    li s2, 0
    slt s2, s2, s3
    xori s2, s2, 1
    bne s2, zero, .LBB_255_13
    j .LBB_255_14
.LBB_255_12:
    ld s6, -88(s0)
    sd s4, -104(s0)
    j .LBB_255_2
.LBB_255_13:
    j .LBB_255_10
.LBB_255_14:
    add s2, s4, s3
    mv s4, s2
    j .LBB_255_8
.LBB_255_15:
    li s2, 0
    mv s7, s2
    sd s4, -112(s0)
    j .LBB_255_1
.LBB_255_16:
    ld s6, -96(s0)
    sd s4, -104(s0)
    j .LBB_255_2
.LBB_255_17:
    mv s7, s2
    ld t0, -120(s0)
    sd t0, -112(s0)
    j .LBB_255_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.size write_file_raw, .-write_file_raw

.globl vm_alloc
.type vm_alloc, %function
.p2align 2
vm_alloc:
    addi sp, sp, -192
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 192
.LBB_299_0:
    sd a0, -96(s0)
    sd a1, -88(s0)
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s9, a0
    mv s5, s1
    beq s5, zero, .LBB_299_3
    j .LBB_299_4
.LBB_299_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_299_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_299_3:
    li s8, 4096
    li t1, 2
    sub s7, s9, t1
    sltiu s7, s7, 1
    li t1, 3
    sub s2, s9, t1
    sltiu s2, s2, 1
    or s2, s7, s2
    li t1, 4
    sub s7, s9, t1
    sltiu s7, s7, 1
    or s2, s2, s7
    bne s2, zero, .LBB_299_5
    mv s2, s8
    j .LBB_299_6
.LBB_299_4:
    mv s3, s5
    mv s9, s6
    j .LBB_299_2
.LBB_299_5:
    li s5, 32
    mv s2, s5
    j .LBB_299_6
.LBB_299_6:
    li s8, 0
    li s5, 2
    or s7, s5, s2
    li s6, -1
    li s5, 0
    li s1, 0
    mv a0, s8
    ld a1, -96(s0)
    ld a2, -88(s0)
    mv a3, s7
    mv a4, s6
    mv a5, s5
    call sys_mmap
    mv s6, a0
    mv s5, s1
    beq s5, zero, .LBB_299_7
    j .LBB_299_8
.LBB_299_7:
    mv s4, s6
    j .LBB_299_1
.LBB_299_8:
    mv s3, s5
    mv s9, s2
    j .LBB_299_2
.LBB_299_9:
    j .LBB_299_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.size vm_alloc, .-vm_alloc

.globl vm_free
.type vm_free, %function
.p2align 2
vm_free:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_300_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    mv a0, s4
    mv a1, s3
    call sys_munmap
    mv s5, a0
    mv s4, s1
    beq s4, zero, .LBB_300_3
    j .LBB_300_4
.LBB_300_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_300_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_300_3:
    mv s3, s5
    j .LBB_300_1
.LBB_300_4:
    mv s2, s4
    j .LBB_300_2
.LBB_300_5:
    j .LBB_300_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size vm_free, .-vm_free

.globl rt_page_size
.type rt_page_size, %function
.p2align 2
rt_page_size:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_301_0:
    li s2, 0
    li s2, 0
    li s1, 0
    call sys_platform
    mv s5, a0
    mv s6, s1
    beq s6, zero, .LBB_301_3
    j .LBB_301_4
.LBB_301_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_301_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_301_3:
    li t1, 3
    sub s4, s5, t1
    sltiu s4, s4, 1
    bne s4, zero, .LBB_301_5
    j .LBB_301_6
.LBB_301_4:
    mv s3, s6
    j .LBB_301_2
.LBB_301_5:
    li s3, 4096
    mv s2, s3
    j .LBB_301_1
.LBB_301_6:
    li t1, 2
    sub s4, s5, t1
    sltiu s4, s4, 1
    li t1, 4
    sub s3, s5, t1
    sltiu s3, s3, 1
    or s3, s4, s3
    bne s3, zero, .LBB_301_9
    j .LBB_301_10
.LBB_301_7:
    mv s2, s4
    j .LBB_301_1
.LBB_301_8:
    j .LBB_301_7
.LBB_301_9:
    li s3, 65536
    mv s2, s3
    j .LBB_301_1
.LBB_301_10:
    li s3, 16384
    mv s2, s3
    j .LBB_301_1
.LBB_301_11:
    j .LBB_301_7
.LBB_301_12:
    j .LBB_301_11
.LBB_301_13:
    j .LBB_301_11
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size rt_page_size, .-rt_page_size

.globl page_alloc
.type page_alloc, %function
.p2align 2
page_alloc:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_302_0:
    mv s6, a0
    li s2, 0
    li s2, 0
    li s1, 0
    call rt_page_size
    mv s5, a0
    mv s4, s1
    beq s4, zero, .LBB_302_3
    j .LBB_302_4
.LBB_302_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_302_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_302_3:
    add s7, s6, s5
    li s6, 1
    sub s6, s7, s6
    div s6, s6, s5
    mul s6, s6, s5
    li t0, 1
    li t1, 2
    or s5, t0, t1
    li s1, 0
    mv a0, s6
    mv a1, s5
    call vm_alloc
    mv s5, a0
    mv s6, s1
    beq s6, zero, .LBB_302_5
    j .LBB_302_6
.LBB_302_4:
    mv s3, s4
    j .LBB_302_2
.LBB_302_5:
    li s4, 0
    slt s4, s5, s4
    bne s4, zero, .LBB_302_7
    j .LBB_302_8
.LBB_302_6:
    mv s3, s6
    j .LBB_302_2
.LBB_302_7:
    li s3, 0
    mv s2, s3
    j .LBB_302_1
.LBB_302_8:
    mv s2, s5
    j .LBB_302_1
.LBB_302_9:
    j .LBB_302_8
.LBB_302_10:
    mv s2, s3
    j .LBB_302_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size page_alloc, .-page_alloc

.globl page_free
.type page_free, %function
.p2align 2
page_free:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_303_0:
    mv s5, a0
    mv s7, a1
    li s4, 0
    li s2, 0
    li s1, 0
    call rt_page_size
    mv s6, a0
    mv s3, s1
    beq s3, zero, .LBB_303_3
    j .LBB_303_4
.LBB_303_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_303_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_303_3:
    add s8, s7, s6
    li s7, 1
    sub s7, s8, s7
    div s7, s7, s6
    mul s6, s7, s6
    li s1, 0
    mv a0, s5
    mv a1, s6
    call vm_free
    mv s5, a0
    mv s5, s1
    beq s5, zero, .LBB_303_5
    j .LBB_303_6
.LBB_303_4:
    mv s2, s3
    j .LBB_303_2
.LBB_303_5:
    j .LBB_303_1
.LBB_303_6:
    mv s2, s5
    j .LBB_303_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size page_free, .-page_free

.globl arena_new
.type arena_new, %function
.p2align 2
arena_new:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_305_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    li t1, 1048576
    slt s2, s4, t1
    bne s2, zero, .LBB_305_3
    j .LBB_305_4
.LBB_305_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_305_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_305_3:
    li s4, 1048576
    j .LBB_305_4
.LBB_305_4:
    li s1, 0
    mv a0, s4
    call page_alloc
    mv s2, a0
    mv s7, s1
    beq s7, zero, .LBB_305_5
    j .LBB_305_6
.LBB_305_5:
    li s6, 0
    sub s6, s2, s6
    sltiu s6, s6, 1
    bne s6, zero, .LBB_305_7
    j .LBB_305_8
.LBB_305_6:
    mv s5, s7
    j .LBB_305_2
.LBB_305_7:
    li a0, 24
    call rt_alloc
    mv s6, a0
    li s5, 0
    mv a0, s6
    li a1, 0
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    li s5, 0
    mv a0, s6
    li a1, 8
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    li s5, 0
    mv a0, s6
    li a1, 16
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    mv s3, s6
    j .LBB_305_1
.LBB_305_8:
    li a0, 24
    call rt_alloc
    mv s6, a0
    mv a0, s6
    li a1, 0
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s6
    li a1, 8
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    li s5, 0
    mv a0, s6
    li a1, 16
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    mv s3, s6
    j .LBB_305_1
.LBB_305_9:
    j .LBB_305_8
.LBB_305_10:
    mv s3, s2
    j .LBB_305_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size arena_new, .-arena_new

.globl arena_alloc
.type arena_alloc, %function
.p2align 2
arena_alloc:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_306_0:
    mv s4, a0
    mv s5, a1
    li s2, 0
    li s2, 0
    li s2, 0
    slt s6, s2, s5
    xori s6, s6, 1
    addi s2, s4, 16
    ld s3, 0(s2)
    li s2, 0
    slt s2, s3, s2
    or s3, s6, s2
    li t1, 1073741824
    slt s2, t1, s5
    or s2, s3, s2
    bne s2, zero, .LBB_306_3
    j .LBB_306_4
.LBB_306_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_306_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_306_3:
    li s2, 0
    mv s3, s2
    j .LBB_306_1
.LBB_306_4:
    addi s6, s5, 16
    li s2, 1
    sub s6, s6, s2
    li s2, 1
    li t0, 16
    sub s2, t0, s2
    mv a0, s2
    mv s2, a0
    and s2, s6, s2
    slt s6, s2, s5
    addi s7, s4, 16
    ld s8, 0(s7)
    li s7, 9223372036854775807
    sub s7, s7, s2
    slt s7, s7, s8
    or s6, s6, s7
    addi s7, s4, 16
    ld s7, 0(s7)
    add s8, s7, s2
    addi s7, s4, 8
    ld s7, 0(s7)
    slt s7, s7, s8
    or s6, s6, s7
    bne s6, zero, .LBB_306_6
    j .LBB_306_7
.LBB_306_5:
    j .LBB_306_4
.LBB_306_6:
    li s5, 0
    mv s3, s5
    j .LBB_306_1
.LBB_306_7:
    addi s5, s4, 0
    ld s6, 0(s5)
    addi s5, s4, 16
    ld s5, 0(s5)
    add s7, s6, s5
    addi s5, s4, 16
    ld s5, 0(s5)
    add s6, s5, s2
    addi s5, s4, 16
    sd s6, 0(s5)
    mv s3, s7
    j .LBB_306_1
.LBB_306_8:
    j .LBB_306_7
.LBB_306_9:
    mv s3, s2
    j .LBB_306_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size arena_alloc, .-arena_alloc

.globl arena_reset
.type arena_reset, %function
.p2align 2
arena_reset:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_307_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    li s3, 0
    addi s2, s4, 16
    sd s3, 0(s2)
    mv s2, s4
    j .LBB_307_1
.LBB_307_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_307_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_307_3:
    j .LBB_307_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size arena_reset, .-arena_reset

.globl arena_destroy
.type arena_destroy, %function
.p2align 2
arena_destroy:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_308_0:
    mv s4, a0
    li s3, 0
    li s2, 0
    addi s2, s4, 0
    ld s5, 0(s2)
    li s2, 0
    sub s2, s5, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_308_3
    j .LBB_308_4
.LBB_308_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_308_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_308_3:
    addi s5, s4, 0
    ld s5, 0(s5)
    addi s4, s4, 8
    ld s4, 0(s4)
    li s1, 0
    mv a0, s5
    mv a1, s4
    call page_free
    mv s4, a0
    mv s4, s1
    beq s4, zero, .LBB_308_5
    j .LBB_308_6
.LBB_308_4:
    j .LBB_308_1
.LBB_308_5:
    j .LBB_308_4
.LBB_308_6:
    mv s2, s4
    j .LBB_308_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size arena_destroy, .-arena_destroy

.globl heap_is_thread_safe
.type heap_is_thread_safe, %function
.p2align 2
heap_is_thread_safe:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_316_0:
    li s2, 0
    li s2, 0
    li s2, 0
    j .LBB_316_1
.LBB_316_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_316_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_316_3:
    j .LBB_316_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size heap_is_thread_safe, .-heap_is_thread_safe

.globl heap_get_inspect_count
.type heap_get_inspect_count, %function
.p2align 2
heap_get_inspect_count:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_317_0:
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    ld s2, 0(t0)
    j .LBB_317_1
.LBB_317_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_317_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_317_3:
    j .LBB_317_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size heap_get_inspect_count, .-heap_get_inspect_count

.globl heap_reset_inspect_count
.type heap_reset_inspect_count, %function
.p2align 2
heap_reset_inspect_count:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_318_0:
    li s3, 0
    li s2, 0
    li s2, 0
    mv t1, s2
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    sd t1, 0(t0)
    j .LBB_318_1
.LBB_318_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_318_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size heap_reset_inspect_count, .-heap_reset_inspect_count

.globl get_fl_bitmap
.type get_fl_bitmap, %function
.p2align 2
get_fl_bitmap:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_319_0:
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    mv a0, s3
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    j .LBB_319_1
.LBB_319_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_319_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_319_3:
    j .LBB_319_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size get_fl_bitmap, .-get_fl_bitmap

.globl set_fl_bitmap
.type set_fl_bitmap, %function
.p2align 2
set_fl_bitmap:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_320_0:
    mv s5, a0
    li s4, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    mv a0, s3
    mv a1, s2
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    j .LBB_320_1
.LBB_320_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_320_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size set_fl_bitmap, .-set_fl_bitmap

.globl get_sl_bitmap
.type get_sl_bitmap, %function
.p2align 2
get_sl_bitmap:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_321_0:
    mv s5, a0
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 8
    li s2, 8
    mul s2, s5, s2
    add s2, s3, s2
    mv a0, s4
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    j .LBB_321_1
.LBB_321_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_321_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_321_3:
    j .LBB_321_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size get_sl_bitmap, .-get_sl_bitmap

.globl set_sl_bitmap
.type set_sl_bitmap, %function
.p2align 2
set_sl_bitmap:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_322_0:
    mv s7, a0
    mv s6, a1
    li s5, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 8
    li s2, 8
    mul s2, s7, s2
    add s2, s3, s2
    mv a0, s4
    mv a1, s2
    mv a2, s6
    add t0, a0, a1
    sd a2, 0(t0)
    j .LBB_322_1
.LBB_322_1:
    li s1, 0
    mv a0, s5
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_322_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size set_sl_bitmap, .-set_sl_bitmap

.globl get_bin_head
.type get_bin_head, %function
.p2align 2
get_bin_head:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_323_0:
    mv s5, a0
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 256
    li s2, 8
    mul s2, s5, s2
    add s2, s3, s2
    mv a0, s4
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    j .LBB_323_1
.LBB_323_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_323_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_323_3:
    j .LBB_323_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size get_bin_head, .-get_bin_head

.globl set_bin_head
.type set_bin_head, %function
.p2align 2
set_bin_head:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_324_0:
    mv s7, a0
    mv s6, a1
    li s5, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 256
    li s2, 8
    mul s2, s7, s2
    add s2, s3, s2
    mv a0, s4
    mv a1, s2
    mv a2, s6
    add t0, a0, a1
    sd a2, 0(t0)
    j .LBB_324_1
.LBB_324_1:
    li s1, 0
    mv a0, s5
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_324_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size set_bin_head, .-set_bin_head

.globl tlsf_seg_count
.type tlsf_seg_count, %function
.p2align 2
tlsf_seg_count:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_325_0:
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_325_3
    j .LBB_325_4
.LBB_325_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_325_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_325_3:
    li s2, 0
    mv s4, s2
    j .LBB_325_1
.LBB_325_4:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 3840
    mv a0, s3
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    mv s4, s2
    j .LBB_325_1
.LBB_325_5:
    j .LBB_325_4
.LBB_325_6:
    mv s4, s2
    j .LBB_325_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size tlsf_seg_count, .-tlsf_seg_count

.globl tlsf_seg_add
.type tlsf_seg_add, %function
.p2align 2
tlsf_seg_add:
    addi sp, sp, -288
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 288
.LBB_326_0:
    sd a0, -184(s0)
    sd a1, -200(s0)
    li t0, 0
    sd t0, -192(s0)
    li s5, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s6, 0(t0)
    li s5, 0
    sub s5, s6, s5
    sltiu s5, s5, 1
    bne s5, zero, .LBB_326_3
    j .LBB_326_4
.LBB_326_1:
    li s1, 0
    ld a0, -152(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 288
    ret
.LBB_326_2:
    mv s1, s9
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 288
    ret
.LBB_326_3:
    li s5, 0
    sd s5, -152(s0)
    sd s4, -176(s0)
    sd s3, -168(s0)
    sd s2, -160(s0)
    j .LBB_326_1
.LBB_326_4:
    li s1, 0
    call tlsf_seg_count
    mv s8, a0
    mv s3, s1
    beq s3, zero, .LBB_326_6
    j .LBB_326_7
.LBB_326_5:
    j .LBB_326_4
.LBB_326_6:
    la t0, _vir_globals
    li t2, 32
    add t0, t0, t2
    ld s5, 0(t0)
    sub s5, s8, s5
    sltiu s5, s5, 1
    bne s5, zero, .LBB_326_8
    sd s4, -144(s0)
    sd s2, -136(s0)
    j .LBB_326_9
.LBB_326_7:
    mv s9, s3
    sd s4, -128(s0)
    sd s2, -120(s0)
    j .LBB_326_2
.LBB_326_8:
    la t0, _vir_globals
    li t2, 32
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 2
    mul s7, s4, s3
    li s3, 2048
    slt s3, s7, s3
    bne s3, zero, .LBB_326_10
    j .LBB_326_11
.LBB_326_9:
    mv s6, s8
    j .LBB_326_25
.LBB_326_10:
    li s3, 2048
    mv s7, s3
    j .LBB_326_11
.LBB_326_11:
    li s3, 16
    mul s3, s7, s3
    li s1, 0
    mv a0, s3
    call page_alloc
    mv s5, a0
    mv s3, s1
    beq s3, zero, .LBB_326_12
    j .LBB_326_13
.LBB_326_12:
    li s4, 0
    sub s4, s5, s4
    sltiu s4, s4, 1
    bne s4, zero, .LBB_326_14
    j .LBB_326_15
.LBB_326_13:
    mv s9, s3
    sd s7, -128(s0)
    sd s2, -120(s0)
    j .LBB_326_2
.LBB_326_14:
    li s3, 137
    li s1, 0
    mv a0, s3
    call sys_exit
    mv s3, a0
    mv s3, s1
    beq s3, zero, .LBB_326_16
    j .LBB_326_17
.LBB_326_15:
    li s4, 0
    j .LBB_326_18
.LBB_326_16:
    j .LBB_326_15
.LBB_326_17:
    mv s9, s3
    sd s7, -128(s0)
    sd s2, -120(s0)
    j .LBB_326_2
.LBB_326_18:
    slt s2, s4, s8
    beq s2, zero, .LBB_326_20
    j .LBB_326_19
.LBB_326_19:
    li s2, 16
    mul t0, s4, s2
    sd t0, -104(s0)
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s2, 0(t0)
    li s3, 16
    mul s3, s4, s3
    mv a0, s2
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    mv a0, s5
    ld a1, -104(s0)
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 16
    mul s3, s4, s2
    li s2, 8
    add s3, s3, s2
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld t1, 0(t0)
    sd t1, -112(s0)
    li s2, 16
    mul s2, s4, s2
    li t0, 8
    sd t0, -96(s0)
    ld t1, -96(s0)
    add s2, s2, t1
    ld a0, -112(s0)
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    mv a0, s5
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 1
    add s2, s4, s2
    mv s4, s2
    j .LBB_326_18
.LBB_326_20:
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_326_21
    j .LBB_326_22
.LBB_326_21:
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld t1, 0(t0)
    sd t1, -88(s0)
    la t0, _vir_globals
    li t2, 32
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 16
    mul s2, s3, s2
    li s1, 0
    ld a0, -88(s0)
    mv a1, s2
    call page_free
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_326_23
    j .LBB_326_24
.LBB_326_22:
    mv t1, s5
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    sd t1, 0(t0)
    mv t1, s7
    la t0, _vir_globals
    li t2, 32
    add t0, t0, t2
    sd t1, 0(t0)
    sd s7, -144(s0)
    sd s4, -136(s0)
    j .LBB_326_9
.LBB_326_23:
    j .LBB_326_22
.LBB_326_24:
    mv s9, s2
    sd s7, -128(s0)
    sd s4, -120(s0)
    j .LBB_326_2
.LBB_326_25:
    li s2, 0
    slt s2, s2, s6
    beq s2, zero, .LBB_326_27
    j .LBB_326_26
.LBB_326_26:
    li s2, 1
    sub s2, s6, s2
    li s3, 16
    mul s5, s2, s3
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s5
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    ld t1, -184(s0)
    slt s2, t1, s2
    xori s2, s2, 1
    bne s2, zero, .LBB_326_28
    j .LBB_326_29
.LBB_326_27:
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s2, 0(t0)
    li s3, 16
    mul s3, s6, s3
    mv a0, s2
    mv a1, s3
    ld a2, -184(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s4, 0(t0)
    li s2, 16
    mul s3, s6, s2
    li s2, 8
    add s2, s3, s2
    mv a0, s4
    mv a1, s2
    ld a2, -200(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 3840
    li s4, 1
    add s4, s8, s4
    mv a0, s3
    mv a1, s2
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    ld t0, -192(s0)
    sd t0, -152(s0)
    ld t0, -144(s0)
    sd t0, -176(s0)
    sd s6, -168(s0)
    ld t0, -136(s0)
    sd t0, -160(s0)
    j .LBB_326_1
.LBB_326_28:
    j .LBB_326_27
.LBB_326_29:
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s4, 0(t0)
    li s2, 16
    mul s3, s6, s2
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s5
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    mv a0, s4
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s7, 0(t0)
    li s2, 16
    mul s2, s6, s2
    li s3, 8
    add s2, s2, s3
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 8
    add s3, s5, s3
    mv a0, s4
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    mv a0, s7
    mv a1, s2
    mv a2, s3
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 1
    sub s2, s6, s2
    mv s6, s2
    j .LBB_326_25
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 288
    ret
.size tlsf_seg_add, .-tlsf_seg_add

.globl tlsf_seg_find
.type tlsf_seg_find, %function
.p2align 2
tlsf_seg_find:
    addi sp, sp, -272
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 272
.LBB_327_0:
    mv s9, a0
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_327_3
    j .LBB_327_4
.LBB_327_1:
    li s1, 0
    ld a0, -128(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 272
    ret
.LBB_327_2:
    mv s1, s8
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 272
    ret
.LBB_327_3:
    li s3, 0
    li s2, 1
    sub s2, s3, s2
    sd s2, -128(s0)
    ld t0, -176(s0)
    sd t0, -160(s0)
    ld t0, -168(s0)
    sd t0, -152(s0)
    j .LBB_327_1
.LBB_327_4:
    li s3, 0
    li s1, 0
    call tlsf_seg_count
    mv s7, a0
    mv s2, s1
    beq s2, zero, .LBB_327_6
    j .LBB_327_7
.LBB_327_5:
    j .LBB_327_4
.LBB_327_6:
    mv s6, s3
    j .LBB_327_8
.LBB_327_7:
    mv s8, s2
    sd s3, -144(s0)
    ld t0, -168(s0)
    sd t0, -136(s0)
    j .LBB_327_2
.LBB_327_8:
    slt s2, s6, s7
    beq s2, zero, .LBB_327_10
    j .LBB_327_9
.LBB_327_9:
    sub s3, s7, s6
    li s2, 2
    div s2, s3, s2
    add s4, s6, s2
    li s1, 0
    mv a0, s4
    call tlsf_seg_base
    sd a0, -120(s0)
    mv s2, s1
    beq s2, zero, .LBB_327_11
    j .LBB_327_12
.LBB_327_10:
    li s3, 1
    sub s5, s6, s3
    li s3, 0
    slt s3, s5, s3
    xori s3, s3, 1
    bne s3, zero, .LBB_327_16
    j .LBB_327_17
.LBB_327_11:
    ld s3, -120(s0)
    slt s3, s9, s3
    bne s3, zero, .LBB_327_13
    j .LBB_327_14
.LBB_327_12:
    mv s8, s2
    sd s6, -144(s0)
    sd s7, -136(s0)
    j .LBB_327_2
.LBB_327_13:
    mv s3, s4
    mv s2, s6
    j .LBB_327_15
.LBB_327_14:
    li t0, 1
    sd t0, -104(s0)
    ld t1, -104(s0)
    add s4, s4, t1
    mv s2, s4
    mv s3, s7
    j .LBB_327_15
.LBB_327_15:
    mv s6, s2
    mv s7, s3
    j .LBB_327_8
.LBB_327_16:
    li s1, 0
    mv a0, s5
    call tlsf_seg_base
    sd a0, -96(s0)
    mv s4, s1
    beq s4, zero, .LBB_327_18
    j .LBB_327_19
.LBB_327_17:
    li s3, 0
    li s2, 1
    sub s2, s3, s2
    sd s2, -128(s0)
    sd s6, -160(s0)
    sd s7, -152(s0)
    j .LBB_327_1
.LBB_327_18:
    ld s3, -96(s0)
    li s1, 0
    mv a0, s5
    call tlsf_seg_size
    sd a0, -88(s0)
    mv s2, s1
    beq s2, zero, .LBB_327_20
    j .LBB_327_21
.LBB_327_19:
    mv s8, s4
    sd s6, -144(s0)
    sd s7, -136(s0)
    j .LBB_327_2
.LBB_327_20:
    ld t0, -88(s0)
    sd t0, -112(s0)
    slt s4, s9, s3
    xori s4, s4, 1
    addi s9, s9, 32
    ld t1, -112(s0)
    add s3, s3, t1
    slt s3, s3, s9
    xori s3, s3, 1
    and s3, s4, s3
    bne s3, zero, .LBB_327_22
    j .LBB_327_23
.LBB_327_21:
    mv s8, s2
    sd s6, -144(s0)
    sd s7, -136(s0)
    j .LBB_327_2
.LBB_327_22:
    sd s5, -128(s0)
    sd s6, -160(s0)
    sd s7, -152(s0)
    j .LBB_327_1
.LBB_327_23:
    j .LBB_327_17
.LBB_327_24:
    j .LBB_327_23
.LBB_327_25:
    sd s2, -128(s0)
    ld t0, -176(s0)
    sd t0, -160(s0)
    ld t0, -168(s0)
    sd t0, -152(s0)
    j .LBB_327_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 272
    ret
.size tlsf_seg_find, .-tlsf_seg_find

.globl tlsf_seg_base
.type tlsf_seg_base, %function
.p2align 2
tlsf_seg_base:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_328_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 0
    sub s3, s4, s3
    sltiu s3, s3, 1
    bne s3, zero, .LBB_328_3
    j .LBB_328_4
.LBB_328_1:
    li s1, 0
    mv a0, s5
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_328_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_328_3:
    li s3, 0
    mv s5, s3
    j .LBB_328_1
.LBB_328_4:
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 16
    mul s3, s2, s3
    mv a0, s4
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    mv s5, s3
    j .LBB_328_1
.LBB_328_5:
    j .LBB_328_4
.LBB_328_6:
    mv s5, s2
    j .LBB_328_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size tlsf_seg_base, .-tlsf_seg_base

.globl tlsf_seg_size
.type tlsf_seg_size, %function
.p2align 2
tlsf_seg_size:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_329_0:
    mv s2, a0
    li s3, 0
    li s3, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 0
    sub s3, s4, s3
    sltiu s3, s3, 1
    bne s3, zero, .LBB_329_3
    j .LBB_329_4
.LBB_329_1:
    li s1, 0
    mv a0, s6
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_329_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_329_3:
    li s3, 0
    mv s6, s3
    j .LBB_329_1
.LBB_329_4:
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s5, 0(t0)
    li s3, 16
    mul s4, s2, s3
    li s3, 8
    add s3, s4, s3
    mv a0, s5
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    mv s6, s3
    j .LBB_329_1
.LBB_329_5:
    j .LBB_329_4
.LBB_329_6:
    mv s6, s2
    j .LBB_329_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size tlsf_seg_size, .-tlsf_seg_size

.globl tlsf_direct_count
.type tlsf_direct_count, %function
.p2align 2
tlsf_direct_count:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_330_0:
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_330_3
    j .LBB_330_4
.LBB_330_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_330_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_330_3:
    li s2, 0
    mv s4, s2
    j .LBB_330_1
.LBB_330_4:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 36616
    mv a0, s3
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    mv s4, s2
    j .LBB_330_1
.LBB_330_5:
    j .LBB_330_4
.LBB_330_6:
    mv s4, s2
    j .LBB_330_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size tlsf_direct_count, .-tlsf_direct_count

.globl tlsf_dm_hash_slot
.type tlsf_dm_hash_slot, %function
.p2align 2
tlsf_dm_hash_slot:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_333_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s2, 20
    srl s3, s3, s2
    li s2, 1
    li t0, 512
    sub s2, t0, s2
    and s2, s3, s2
    j .LBB_333_1
.LBB_333_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_333_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_333_3:
    j .LBB_333_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size tlsf_dm_hash_slot, .-tlsf_dm_hash_slot

.globl tlsf_direct_hash_find
.type tlsf_direct_hash_find, %function
.p2align 2
tlsf_direct_hash_find:
    addi sp, sp, -208
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 208
.LBB_334_0:
    mv s8, a0
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_334_3
    j .LBB_334_4
.LBB_334_1:
    li s1, 0
    mv a0, s7
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_334_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_334_3:
    li s4, 0
    li s2, 1
    sub s2, s4, s2
    mv s7, s2
    ld t0, -120(s0)
    sd t0, -88(s0)
    ld s6, -112(s0)
    j .LBB_334_1
.LBB_334_4:
    li s1, 0
    mv a0, s8
    call tlsf_dm_hash_slot
    mv s5, a0
    mv s2, s1
    beq s2, zero, .LBB_334_6
    j .LBB_334_7
.LBB_334_5:
    j .LBB_334_4
.LBB_334_6:
    li s4, 0
    j .LBB_334_8
.LBB_334_7:
    mv s3, s2
    j .LBB_334_2
.LBB_334_8:
    li t1, 512
    slt s2, s4, t1
    beq s2, zero, .LBB_334_10
    j .LBB_334_9
.LBB_334_9:
    li s2, 16
    mul s2, s5, s2
    li t0, 44816
    add s3, t0, s2
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    li s9, 0
    sub s9, s2, s9
    sltiu s9, s9, 1
    bne s9, zero, .LBB_334_11
    j .LBB_334_12
.LBB_334_10:
    li s9, 0
    li t0, 1
    sd t0, -96(s0)
    ld t1, -96(s0)
    sub s9, s9, t1
    mv s7, s9
    sd s5, -88(s0)
    mv s6, s4
    j .LBB_334_1
.LBB_334_11:
    li s9, 0
    li t0, 1
    sd t0, -104(s0)
    ld t1, -104(s0)
    sub s9, s9, t1
    mv s7, s9
    sd s5, -88(s0)
    mv s6, s4
    j .LBB_334_1
.LBB_334_12:
    sub s9, s2, s8
    sltiu s9, s9, 1
    bne s9, zero, .LBB_334_14
    j .LBB_334_15
.LBB_334_13:
    j .LBB_334_12
.LBB_334_14:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s9, 0(t0)
    li s2, 8
    add s2, s3, s2
    mv a0, s9
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    mv s7, s2
    sd s5, -88(s0)
    mv s6, s4
    j .LBB_334_1
.LBB_334_15:
    li s2, 1
    add s2, s5, s2
    li s3, 1
    li t0, 512
    sub s3, t0, s3
    and s2, s2, s3
    mv s5, s2
    li s2, 1
    add s2, s4, s2
    mv s4, s2
    j .LBB_334_8
.LBB_334_16:
    j .LBB_334_15
.LBB_334_17:
    mv s7, s2
    ld t0, -120(s0)
    sd t0, -88(s0)
    ld s6, -112(s0)
    j .LBB_334_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.size tlsf_direct_hash_find, .-tlsf_direct_hash_find

.globl tlsf_direct_hash_insert
.type tlsf_direct_hash_insert, %function
.p2align 2
tlsf_direct_hash_insert:
    addi sp, sp, -192
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 192
.LBB_335_0:
    mv s8, a0
    sd a1, -104(s0)
    li t0, 0
    sd t0, -96(s0)
    li s3, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 0
    sub s3, s4, s3
    sltiu s3, s3, 1
    bne s3, zero, .LBB_335_3
    j .LBB_335_4
.LBB_335_1:
    li s1, 0
    mv a0, s7
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_335_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_335_3:
    li s4, 0
    mv s7, s4
    sd s2, -88(s0)
    j .LBB_335_1
.LBB_335_4:
    li s1, 0
    mv a0, s8
    call tlsf_dm_hash_slot
    mv s5, a0
    mv s2, s1
    beq s2, zero, .LBB_335_6
    j .LBB_335_7
.LBB_335_5:
    j .LBB_335_4
.LBB_335_6:
    li s4, 0
    j .LBB_335_8
.LBB_335_7:
    mv s3, s2
    j .LBB_335_2
.LBB_335_8:
    li t1, 512
    slt s2, s4, t1
    beq s2, zero, .LBB_335_10
    j .LBB_335_9
.LBB_335_9:
    li s2, 16
    mul s2, s5, s2
    li t0, 44816
    add s3, t0, s2
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s9, a0
    li s2, 0
    sub s2, s9, s2
    sltiu s2, s2, 1
    sub s9, s9, s8
    sltiu s9, s9, 1
    or s2, s2, s9
    bne s2, zero, .LBB_335_11
    j .LBB_335_12
.LBB_335_10:
    ld s7, -96(s0)
    sd s5, -88(s0)
    mv s6, s4
    j .LBB_335_1
.LBB_335_11:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s3
    mv a2, s8
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s9, 0(t0)
    li s2, 8
    add s2, s3, s2
    mv a0, s9
    mv a1, s2
    ld a2, -104(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 0
    mv s7, s2
    sd s5, -88(s0)
    mv s6, s4
    j .LBB_335_1
.LBB_335_12:
    li s2, 1
    add s3, s5, s2
    li s2, 1
    li t0, 512
    sub s2, t0, s2
    and s2, s3, s2
    mv s5, s2
    li s2, 1
    add s2, s4, s2
    mv s4, s2
    j .LBB_335_8
.LBB_335_13:
    j .LBB_335_12
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.size tlsf_direct_hash_insert, .-tlsf_direct_hash_insert

.globl tlsf_direct_hash_remove
.type tlsf_direct_hash_remove, %function
.p2align 2
tlsf_direct_hash_remove:
    addi sp, sp, -320
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 320
.LBB_336_0:
    mv s9, a0
    li t0, 0
    sd t0, -224(s0)
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s5, 0(t0)
    li s2, 0
    sub s2, s5, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_336_3
    j .LBB_336_4
.LBB_336_1:
    li s1, 0
    ld a0, -88(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.LBB_336_2:
    ld s1, -184(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.LBB_336_3:
    li s2, 0
    sd s2, -88(s0)
    sd s3, -160(s0)
    sd s4, -152(s0)
    ld t0, -176(s0)
    sd t0, -144(s0)
    ld t0, -168(s0)
    sd t0, -96(s0)
    j .LBB_336_1
.LBB_336_4:
    li s1, 0
    mv a0, s9
    call tlsf_dm_hash_slot
    mv s8, a0
    mv s2, s1
    beq s2, zero, .LBB_336_6
    j .LBB_336_7
.LBB_336_5:
    j .LBB_336_4
.LBB_336_6:
    li s7, 0
    j .LBB_336_8
.LBB_336_7:
    sd s2, -184(s0)
    sd s3, -216(s0)
    sd s4, -208(s0)
    ld t0, -176(s0)
    sd t0, -200(s0)
    ld t0, -168(s0)
    sd t0, -192(s0)
    j .LBB_336_2
.LBB_336_8:
    li t1, 512
    slt s2, s7, t1
    beq s2, zero, .LBB_336_10
    j .LBB_336_9
.LBB_336_9:
    li s2, 16
    mul s2, s8, s2
    li t0, 44816
    add s3, t0, s2
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    li s4, 0
    sub s4, s2, s4
    sltiu s4, s4, 1
    bne s4, zero, .LBB_336_11
    j .LBB_336_12
.LBB_336_10:
    ld t0, -224(s0)
    sd t0, -88(s0)
    sd s8, -160(s0)
    sd s7, -152(s0)
    ld t0, -176(s0)
    sd t0, -144(s0)
    ld t0, -168(s0)
    sd t0, -96(s0)
    j .LBB_336_1
.LBB_336_11:
    li s4, 0
    sd s4, -88(s0)
    sd s8, -160(s0)
    sd s7, -152(s0)
    ld t0, -176(s0)
    sd t0, -144(s0)
    ld t0, -168(s0)
    sd t0, -96(s0)
    j .LBB_336_1
.LBB_336_12:
    sub s4, s2, s9
    sltiu s4, s4, 1
    bne s4, zero, .LBB_336_14
    j .LBB_336_15
.LBB_336_13:
    j .LBB_336_12
.LBB_336_14:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s2, 0
    mv a0, s4
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s2, 0(t0)
    li s4, 8
    add s4, s3, s4
    li s3, 0
    mv a0, s2
    mv a1, s4
    mv a2, s3
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 1
    add s2, s8, s2
    li s3, 1
    li t0, 512
    sub s3, t0, s3
    and s6, s2, s3
    li s5, 0
    j .LBB_336_16
.LBB_336_15:
    li s2, 1
    add s3, s8, s2
    li s2, 1
    li t0, 512
    sub s2, t0, s2
    and s2, s3, s2
    mv s8, s2
    li s2, 1
    add s2, s7, s2
    mv s7, s2
    j .LBB_336_8
.LBB_336_16:
    li s2, 1
    li t0, 512
    sub s2, t0, s2
    slt s2, s5, s2
    beq s2, zero, .LBB_336_18
    j .LBB_336_17
.LBB_336_17:
    li s2, 16
    mul s2, s6, s2
    li t0, 44816
    add s4, t0, s2
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s4
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_336_19
    j .LBB_336_20
.LBB_336_18:
    li s2, 0
    sd s2, -88(s0)
    sd s8, -160(s0)
    sd s7, -152(s0)
    sd s6, -144(s0)
    sd s5, -96(s0)
    j .LBB_336_1
.LBB_336_19:
    li s2, 0
    sd s2, -88(s0)
    sd s8, -160(s0)
    sd s7, -152(s0)
    sd s6, -144(s0)
    sd s5, -96(s0)
    j .LBB_336_1
.LBB_336_20:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld t1, 0(t0)
    sd t1, -120(s0)
    li s2, 8
    add s2, s4, s2
    ld a0, -120(s0)
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -136(s0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld t1, 0(t0)
    sd t1, -112(s0)
    li s2, 0
    ld a0, -112(s0)
    mv a1, s4
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld t1, 0(t0)
    sd t1, -128(s0)
    li s2, 8
    add s2, s4, s2
    li t0, 0
    sd t0, -104(s0)
    ld a0, -128(s0)
    mv a1, s2
    ld a2, -104(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s3
    ld a1, -136(s0)
    call tlsf_direct_hash_insert
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_336_22
    j .LBB_336_23
.LBB_336_21:
    j .LBB_336_20
.LBB_336_22:
    li s3, 1
    add s3, s6, s3
    li s4, 1
    li t0, 512
    sub s4, t0, s4
    and s3, s3, s4
    mv s6, s3
    li s3, 1
    add s3, s5, s3
    mv s5, s3
    j .LBB_336_16
.LBB_336_23:
    sd s2, -184(s0)
    sd s8, -216(s0)
    sd s7, -208(s0)
    sd s6, -200(s0)
    sd s5, -192(s0)
    j .LBB_336_2
.LBB_336_24:
    j .LBB_336_15
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.size tlsf_direct_hash_remove, .-tlsf_direct_hash_remove

.globl tlsf_direct_add
.type tlsf_direct_add, %function
.p2align 2
tlsf_direct_add:
    addi sp, sp, -176
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 176
.LBB_337_0:
    mv s9, a0
    sd a1, -88(s0)
    li s8, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_337_3
    j .LBB_337_4
.LBB_337_1:
    li s1, 0
    mv a0, s7
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_337_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.LBB_337_3:
    li s2, 0
    mv s7, s2
    j .LBB_337_1
.LBB_337_4:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 36616
    mv a0, s3
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s5, a0
    li s2, 512
    slt s2, s5, s2
    bne s2, zero, .LBB_337_6
    j .LBB_337_7
.LBB_337_5:
    j .LBB_337_4
.LBB_337_6:
    li s2, 36624
    li s3, 16
    mul s3, s5, s3
    add s4, s2, s3
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s4
    mv a2, s9
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 8
    add s2, s4, s2
    mv a0, s3
    mv a1, s2
    ld a2, -88(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 36616
    li s4, 1
    add s4, s5, s4
    mv a0, s3
    mv a1, s2
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s9
    mv a1, s5
    call tlsf_direct_hash_insert
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_337_9
    j .LBB_337_10
.LBB_337_7:
    li s2, 134
    li s1, 0
    mv a0, s2
    call sys_exit
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_337_11
    j .LBB_337_12
.LBB_337_8:
    mv s7, s8
    j .LBB_337_1
.LBB_337_9:
    j .LBB_337_8
.LBB_337_10:
    mv s6, s3
    j .LBB_337_2
.LBB_337_11:
    j .LBB_337_8
.LBB_337_12:
    mv s6, s2
    j .LBB_337_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 176
    ret
.size tlsf_direct_add, .-tlsf_direct_add

.globl tlsf_direct_find
.type tlsf_direct_find, %function
.p2align 2
tlsf_direct_find:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_338_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s1, 0
    mv a0, s3
    call tlsf_direct_hash_find
    mv s5, a0
    mv s4, s1
    beq s4, zero, .LBB_338_3
    j .LBB_338_4
.LBB_338_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_338_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_338_3:
    mv s3, s5
    j .LBB_338_1
.LBB_338_4:
    mv s2, s4
    j .LBB_338_2
.LBB_338_5:
    j .LBB_338_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size tlsf_direct_find, .-tlsf_direct_find

.globl tlsf_direct_remove
.type tlsf_direct_remove, %function
.p2align 2
tlsf_direct_remove:
    addi sp, sp, -208
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 208
.LBB_339_0:
    sd a0, -104(s0)
    li t0, 0
    sd t0, -120(s0)
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_339_3
    j .LBB_339_4
.LBB_339_1:
    li s1, 0
    ld a0, -112(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_339_2:
    mv s1, s9
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_339_3:
    li s2, 0
    sd s2, -112(s0)
    j .LBB_339_1
.LBB_339_4:
    li s1, 0
    ld a0, -104(s0)
    call tlsf_direct_find
    mv s8, a0
    mv s2, s1
    beq s2, zero, .LBB_339_6
    j .LBB_339_7
.LBB_339_5:
    j .LBB_339_4
.LBB_339_6:
    li s3, 0
    slt s3, s8, s3
    xori s3, s3, 1
    bne s3, zero, .LBB_339_8
    j .LBB_339_9
.LBB_339_7:
    mv s9, s2
    j .LBB_339_2
.LBB_339_8:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 36616
    mv a0, s3
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    li s2, 1
    sub s7, s3, s2
    sub s2, s8, s7
    sltu s2, zero, s2
    bne s2, zero, .LBB_339_10
    j .LBB_339_11
.LBB_339_9:
    li s1, 0
    ld a0, -104(s0)
    call tlsf_direct_hash_remove
    mv s2, a0
    mv s6, s1
    beq s6, zero, .LBB_339_14
    j .LBB_339_15
.LBB_339_10:
    li s2, 36624
    li s3, 16
    mul s3, s7, s3
    add s5, s2, s3
    li s2, 36624
    li s3, 16
    mul s3, s8, s3
    add s3, s2, s3
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s5
    add t0, a0, a1
    ld a0, 0(t0)
    mv s4, a0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s2, 0(t0)
    mv a0, s2
    mv a1, s3
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld t1, 0(t0)
    sd t1, -96(s0)
    li s2, 8
    add s3, s3, s2
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld t1, 0(t0)
    sd t1, -88(s0)
    li s2, 8
    add s2, s5, s2
    ld a0, -88(s0)
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    ld a0, -96(s0)
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s4
    mv a1, s8
    call tlsf_direct_hash_insert
    mv s2, a0
    mv s4, s1
    beq s4, zero, .LBB_339_12
    j .LBB_339_13
.LBB_339_11:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 36616
    mv a0, s3
    mv a1, s2
    mv a2, s7
    add t0, a0, a1
    sd a2, 0(t0)
    j .LBB_339_9
.LBB_339_12:
    j .LBB_339_11
.LBB_339_13:
    mv s9, s4
    j .LBB_339_2
.LBB_339_14:
    ld t0, -120(s0)
    sd t0, -112(s0)
    j .LBB_339_1
.LBB_339_15:
    mv s9, s6
    j .LBB_339_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.size tlsf_direct_remove, .-tlsf_direct_remove

.globl tlsf_fls
.type tlsf_fls, %function
.p2align 2
tlsf_fls:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_340_0:
    mv s11, a0
    li s2, 0
    li s2, 0
    li s2, 0
    slt s2, s2, s11
    xori s2, s2, 1
    bne s2, zero, .LBB_340_3
    j .LBB_340_4
.LBB_340_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_340_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_340_3:
    li s2, -1
    mv s4, s2
    mv s3, s6
    mv s2, s5
    j .LBB_340_1
.LBB_340_4:
    li s10, 0
    mv s9, s11
    li s7, 32
    srl s8, s9, s7
    li s7, 0
    sub s7, s8, s7
    sltu s7, zero, s7
    bne s7, zero, .LBB_340_6
    mv s8, s10
    mv s7, s9
    j .LBB_340_7
.LBB_340_5:
    j .LBB_340_4
.LBB_340_6:
    li s11, 32
    add s10, s10, s11
    mv s8, s10
    li s10, 32
    srl s9, s9, s10
    mv s7, s9
    j .LBB_340_7
.LBB_340_7:
    li s9, 16
    srl s10, s7, s9
    li s9, 0
    sub s9, s10, s9
    sltu s9, zero, s9
    bne s9, zero, .LBB_340_8
    mv s10, s8
    mv s9, s7
    j .LBB_340_9
.LBB_340_8:
    li s11, 16
    add s8, s8, s11
    mv s10, s8
    li s8, 16
    srl s7, s7, s8
    mv s9, s7
    j .LBB_340_9
.LBB_340_9:
    li s7, 8
    srl s8, s9, s7
    li s7, 0
    sub s7, s8, s7
    sltu s7, zero, s7
    bne s7, zero, .LBB_340_10
    mv s8, s10
    mv s7, s9
    j .LBB_340_11
.LBB_340_10:
    li s11, 8
    add s10, s10, s11
    mv s8, s10
    li s10, 8
    srl s9, s9, s10
    mv s7, s9
    j .LBB_340_11
.LBB_340_11:
    li s9, 4
    srl s10, s7, s9
    li s9, 0
    sub s9, s10, s9
    sltu s9, zero, s9
    bne s9, zero, .LBB_340_12
    mv s10, s8
    mv s9, s7
    j .LBB_340_13
.LBB_340_12:
    li s11, 4
    add s8, s8, s11
    mv s10, s8
    li s8, 4
    srl s7, s7, s8
    mv s9, s7
    j .LBB_340_13
.LBB_340_13:
    li s7, 2
    srl s8, s9, s7
    li s7, 0
    sub s7, s8, s7
    sltu s7, zero, s7
    bne s7, zero, .LBB_340_14
    mv s8, s10
    mv s7, s9
    j .LBB_340_15
.LBB_340_14:
    li s11, 2
    add s10, s10, s11
    mv s8, s10
    li s10, 2
    srl s9, s9, s10
    mv s7, s9
    j .LBB_340_15
.LBB_340_15:
    li s9, 1
    srl s10, s7, s9
    li s9, 0
    sub s9, s10, s9
    sltu s9, zero, s9
    bne s9, zero, .LBB_340_16
    mv s9, s8
    j .LBB_340_17
.LBB_340_16:
    li s10, 1
    add s8, s8, s10
    mv s9, s8
    j .LBB_340_17
.LBB_340_17:
    mv s4, s9
    mv s3, s9
    mv s2, s7
    j .LBB_340_1
.LBB_340_18:
    mv s4, s7
    mv s3, s6
    mv s2, s5
    j .LBB_340_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size tlsf_fls, .-tlsf_fls

.globl tlsf_ffs
.type tlsf_ffs, %function
.p2align 2
tlsf_ffs:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_341_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    li s2, 0
    slt s2, s2, s4
    xori s2, s2, 1
    bne s2, zero, .LBB_341_3
    j .LBB_341_4
.LBB_341_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_341_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_341_3:
    li s5, -1
    mv s3, s5
    j .LBB_341_1
.LBB_341_4:
    li s5, 0
    sub s5, s5, s4
    and s5, s4, s5
    li s1, 0
    mv a0, s5
    call tlsf_fls
    mv s6, a0
    mv s5, s1
    beq s5, zero, .LBB_341_6
    j .LBB_341_7
.LBB_341_5:
    j .LBB_341_4
.LBB_341_6:
    mv s3, s6
    j .LBB_341_1
.LBB_341_7:
    mv s2, s5
    j .LBB_341_2
.LBB_341_8:
    mv s3, s2
    j .LBB_341_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size tlsf_ffs, .-tlsf_ffs

.globl tlsf_mapping_bin
.type tlsf_mapping_bin, %function
.p2align 2
tlsf_mapping_bin:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_342_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    li t1, 32
    slt s2, s4, t1
    bne s2, zero, .LBB_342_3
    j .LBB_342_4
.LBB_342_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_342_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_342_3:
    li s4, 32
    j .LBB_342_4
.LBB_342_4:
    li s1, 0
    mv a0, s4
    call tlsf_fls
    mv s7, a0
    mv s3, s1
    beq s3, zero, .LBB_342_5
    j .LBB_342_6
.LBB_342_5:
    li s6, 5
    slt s6, s7, s6
    bne s6, zero, .LBB_342_7
    mv s6, s7
    j .LBB_342_8
.LBB_342_6:
    mv s5, s3
    j .LBB_342_2
.LBB_342_7:
    li s3, 5
    mv s6, s3
    j .LBB_342_8
.LBB_342_8:
    li s3, 32
    slt s3, s3, s6
    bne s3, zero, .LBB_342_9
    j .LBB_342_10
.LBB_342_9:
    li s3, 32
    mv s6, s3
    j .LBB_342_10
.LBB_342_10:
    li s3, 5
    sub s3, s6, s3
    li s5, 4
    sub s5, s6, s5
    srl s5, s4, s5
    li s4, 15
    and s5, s5, s4
    li s4, 16
    mul s3, s3, s4
    add s3, s3, s5
    mv s2, s3
    j .LBB_342_1
.LBB_342_11:
    j .LBB_342_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size tlsf_mapping_bin, .-tlsf_mapping_bin

.globl tlsf_search_suitable_bin
.type tlsf_search_suitable_bin, %function
.p2align 2
tlsf_search_suitable_bin:
    addi sp, sp, -320
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 320
.LBB_343_0:
    mv s9, a0
    li s2, 0
    li s2, 0
    li t1, 32
    slt s2, s9, t1
    bne s2, zero, .LBB_343_3
    j .LBB_343_4
.LBB_343_1:
    li s1, 0
    ld a0, -224(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.LBB_343_2:
    mv s1, s8
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.LBB_343_3:
    li s9, 32
    j .LBB_343_4
.LBB_343_4:
    li s1, 0
    mv a0, s9
    call tlsf_fls
    mv s7, a0
    mv s2, s1
    beq s2, zero, .LBB_343_5
    j .LBB_343_6
.LBB_343_5:
    li s4, 5
    slt s4, s7, s4
    bne s4, zero, .LBB_343_7
    j .LBB_343_8
.LBB_343_6:
    mv s8, s2
    sd s3, -152(s0)
    ld s6, -136(s0)
    j .LBB_343_2
.LBB_343_7:
    li s2, 5
    mv s7, s2
    j .LBB_343_8
.LBB_343_8:
    li s2, 1
    li s3, 4
    sub s3, s7, s3
    sll s3, s2, s3
    li s2, 1
    sub s2, s3, s2
    add s2, s9, s2
    li s1, 0
    mv a0, s2
    call tlsf_fls
    mv s3, a0
    mv s4, s1
    beq s4, zero, .LBB_343_9
    j .LBB_343_10
.LBB_343_9:
    li s5, 5
    slt s5, s3, s5
    bne s5, zero, .LBB_343_11
    j .LBB_343_12
.LBB_343_10:
    mv s8, s4
    sd s7, -152(s0)
    ld s6, -136(s0)
    j .LBB_343_2
.LBB_343_11:
    li s4, 5
    mv s3, s4
    j .LBB_343_12
.LBB_343_12:
    li s4, 32
    slt s4, s4, s3
    bne s4, zero, .LBB_343_13
    mv s5, s3
    j .LBB_343_14
.LBB_343_13:
    li s3, 32
    mv s5, s3
    j .LBB_343_14
.LBB_343_14:
    li s3, 5
    sub s4, s5, s3
    li s3, 4
    sub s3, s5, s3
    srl s3, s2, s3
    li s2, 15
    and s2, s3, s2
    sd s2, -176(s0)
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 1
    add s2, s3, s2
    mv t1, s2
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    sd t1, 0(t0)
    li s1, 0
    mv a0, s4
    call get_sl_bitmap
    sd a0, -144(s0)
    sd s1, -88(s0)
    ld t0, -88(s0)
    beq t0, zero, .LBB_343_15
    j .LBB_343_16
.LBB_343_15:
    li s2, 0
    li s3, 1
    sub s2, s2, s3
    ld t1, -176(s0)
    sll s2, s2, t1
    ld t0, -144(s0)
    and s3, t0, s2
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_343_17
    j .LBB_343_18
.LBB_343_16:
    ld s8, -88(s0)
    sd s7, -152(s0)
    mv s6, s5
    j .LBB_343_2
.LBB_343_17:
    li s1, 0
    mv a0, s3
    call tlsf_ffs
    sd a0, -168(s0)
    mv s3, s1
    beq s3, zero, .LBB_343_19
    j .LBB_343_20
.LBB_343_18:
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    ld s2, 0(t0)
    li t0, 1
    sd t0, -120(s0)
    ld t1, -120(s0)
    add s2, s2, t1
    mv t1, s2
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    sd t1, 0(t0)
    li s2, 1
    add s2, s4, s2
    li t1, 28
    slt s2, s2, t1
    bne s2, zero, .LBB_343_22
    j .LBB_343_23
.LBB_343_19:
    ld t0, -168(s0)
    sd t0, -128(s0)
    li s2, 16
    mul s2, s4, s2
    ld t1, -128(s0)
    add s2, s2, t1
    sd s2, -224(s0)
    j .LBB_343_1
.LBB_343_20:
    mv s8, s3
    sd s7, -152(s0)
    mv s6, s5
    j .LBB_343_2
.LBB_343_21:
    j .LBB_343_18
.LBB_343_22:
    li s1, 0
    call get_fl_bitmap
    sd a0, -208(s0)
    sd s1, -184(s0)
    ld t0, -184(s0)
    beq t0, zero, .LBB_343_24
    j .LBB_343_25
.LBB_343_23:
    li s2, 5
    sub s2, s7, s2
    sd s2, -160(s0)
    li s2, 4
    sub s2, s7, s2
    srl s3, s9, s2
    li s2, 15
    and s2, s3, s2
    li s3, 16
    ld t0, -160(s0)
    mul s3, t0, s3
    add s2, s3, s2
    sd s2, -200(s0)
    li s1, 0
    ld a0, -200(s0)
    call get_bin_head
    sd a0, -216(s0)
    sd s1, -192(s0)
    ld t0, -192(s0)
    beq t0, zero, .LBB_343_35
    j .LBB_343_36
.LBB_343_24:
    li s3, 0
    li s2, 1
    sub s3, s3, s2
    li s2, 1
    add s2, s4, s2
    sll s2, s3, s2
    ld t0, -208(s0)
    and s2, t0, s2
    li s3, 0
    sub s3, s2, s3
    sltu s3, zero, s3
    bne s3, zero, .LBB_343_26
    j .LBB_343_27
.LBB_343_25:
    ld s8, -184(s0)
    sd s7, -152(s0)
    mv s6, s5
    j .LBB_343_2
.LBB_343_26:
    li s1, 0
    mv a0, s2
    call tlsf_ffs
    mv s4, a0
    mv s3, s1
    beq s3, zero, .LBB_343_28
    j .LBB_343_29
.LBB_343_27:
    j .LBB_343_23
.LBB_343_28:
    li s1, 0
    mv a0, s4
    call get_sl_bitmap
    sd a0, -112(s0)
    mv s2, s1
    beq s2, zero, .LBB_343_30
    j .LBB_343_31
.LBB_343_29:
    mv s8, s3
    sd s7, -152(s0)
    mv s6, s5
    j .LBB_343_2
.LBB_343_30:
    li s1, 0
    ld a0, -112(s0)
    call tlsf_ffs
    sd a0, -104(s0)
    mv s3, s1
    beq s3, zero, .LBB_343_32
    j .LBB_343_33
.LBB_343_31:
    mv s8, s2
    sd s7, -152(s0)
    mv s6, s5
    j .LBB_343_2
.LBB_343_32:
    ld t0, -104(s0)
    sd t0, -96(s0)
    li s2, 16
    mul s2, s4, s2
    ld t1, -96(s0)
    add s2, s2, t1
    sd s2, -224(s0)
    j .LBB_343_1
.LBB_343_33:
    mv s8, s3
    sd s7, -152(s0)
    mv s6, s5
    j .LBB_343_2
.LBB_343_34:
    j .LBB_343_27
.LBB_343_35:
    ld s2, -216(s0)
    li s3, 0
    sub s3, s2, s3
    sltu s3, zero, s3
    bne s3, zero, .LBB_343_37
    j .LBB_343_38
.LBB_343_36:
    ld s8, -192(s0)
    sd s7, -152(s0)
    mv s6, s5
    j .LBB_343_2
.LBB_343_37:
    li s3, 0
    mv a0, s2
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    li a0, 15
    mv s2, a0
    and s2, s3, s2
    slt s2, s2, s9
    xori s2, s2, 1
    bne s2, zero, .LBB_343_39
    j .LBB_343_40
.LBB_343_38:
    li s2, -1
    sd s2, -224(s0)
    j .LBB_343_1
.LBB_343_39:
    ld t0, -200(s0)
    sd t0, -224(s0)
    j .LBB_343_1
.LBB_343_40:
    j .LBB_343_38
.LBB_343_41:
    j .LBB_343_40
.LBB_343_42:
    sd s2, -224(s0)
    j .LBB_343_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 320
    ret
.size tlsf_search_suitable_bin, .-tlsf_search_suitable_bin

.globl tlsf_insert_block
.type tlsf_insert_block, %function
.p2align 2
tlsf_insert_block:
    addi sp, sp, -192
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 192
.LBB_344_0:
    mv s9, a0
    li t0, 0
    sd t0, -96(s0)
    li s2, 0
    li s2, 0
    mv a0, s9
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    li a0, 15
    mv s2, a0
    and s2, s3, s2
    li s1, 0
    mv a0, s2
    call tlsf_mapping_bin
    mv s7, a0
    mv s2, s1
    beq s2, zero, .LBB_344_3
    j .LBB_344_4
.LBB_344_1:
    li s1, 0
    ld a0, -96(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_344_2:
    mv s1, s8
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_344_3:
    li s3, 16
    div s6, s7, s3
    li s3, 15
    and s3, s7, s3
    sd s3, -88(s0)
    li s1, 0
    mv a0, s7
    call get_bin_head
    mv s4, a0
    mv s5, s1
    beq s5, zero, .LBB_344_5
    j .LBB_344_6
.LBB_344_4:
    mv s8, s2
    j .LBB_344_2
.LBB_344_5:
    li s3, 16
    li s2, 0
    mv a0, s9
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 24
    mv a0, s9
    mv a1, s2
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 0
    sub s2, s4, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_344_7
    j .LBB_344_8
.LBB_344_6:
    mv s8, s5
    j .LBB_344_2
.LBB_344_7:
    li s2, 16
    mv a0, s4
    mv a1, s2
    mv a2, s9
    add t0, a0, a1
    sd a2, 0(t0)
    j .LBB_344_8
.LBB_344_8:
    li s1, 0
    mv a0, s7
    mv a1, s9
    call set_bin_head
    mv s2, a0
    mv s4, s1
    beq s4, zero, .LBB_344_9
    j .LBB_344_10
.LBB_344_9:
    li s1, 0
    mv a0, s6
    call get_sl_bitmap
    mv s3, a0
    mv s2, s1
    beq s2, zero, .LBB_344_11
    j .LBB_344_12
.LBB_344_10:
    mv s8, s4
    j .LBB_344_2
.LBB_344_11:
    li s4, 1
    ld t1, -88(s0)
    sll s4, s4, t1
    or s3, s3, s4
    li s1, 0
    mv a0, s6
    mv a1, s3
    call set_sl_bitmap
    mv s3, a0
    mv s3, s1
    beq s3, zero, .LBB_344_13
    j .LBB_344_14
.LBB_344_12:
    mv s8, s2
    j .LBB_344_2
.LBB_344_13:
    li s1, 0
    call get_fl_bitmap
    mv s4, a0
    mv s2, s1
    beq s2, zero, .LBB_344_15
    j .LBB_344_16
.LBB_344_14:
    mv s8, s3
    j .LBB_344_2
.LBB_344_15:
    li s3, 1
    sll s3, s3, s6
    or s3, s4, s3
    li s1, 0
    mv a0, s3
    call set_fl_bitmap
    mv s3, a0
    mv s3, s1
    beq s3, zero, .LBB_344_17
    j .LBB_344_18
.LBB_344_16:
    mv s8, s2
    j .LBB_344_2
.LBB_344_17:
    j .LBB_344_1
.LBB_344_18:
    mv s8, s3
    j .LBB_344_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.size tlsf_insert_block, .-tlsf_insert_block

.globl tlsf_remove_block
.type tlsf_remove_block, %function
.p2align 2
tlsf_remove_block:
    addi sp, sp, -192
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 192
.LBB_345_0:
    mv s8, a0
    li t0, 0
    sd t0, -96(s0)
    li s2, 0
    li s2, 0
    mv a0, s8
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    li a0, 15
    mv s2, a0
    and s2, s3, s2
    li s1, 0
    mv a0, s2
    call tlsf_mapping_bin
    mv s6, a0
    mv s9, s1
    beq s9, zero, .LBB_345_3
    j .LBB_345_4
.LBB_345_1:
    li s1, 0
    ld a0, -96(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_345_2:
    mv s1, s7
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_345_3:
    li s2, 16
    div s5, s6, s2
    li s2, 15
    and s2, s6, s2
    sd s2, -88(s0)
    li s2, 16
    mv a0, s8
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s4, a0
    li s2, 24
    mv a0, s8
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    li s2, 0
    sub s2, s4, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_345_5
    j .LBB_345_6
.LBB_345_4:
    mv s7, s9
    j .LBB_345_2
.LBB_345_5:
    li s2, 24
    mv a0, s4
    mv a1, s2
    mv a2, s3
    add t0, a0, a1
    sd a2, 0(t0)
    j .LBB_345_7
.LBB_345_6:
    li s1, 0
    mv a0, s6
    mv a1, s3
    call set_bin_head
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_345_8
    j .LBB_345_9
.LBB_345_7:
    li s9, 0
    sub s9, s3, s9
    sltu s9, zero, s9
    bne s9, zero, .LBB_345_10
    j .LBB_345_11
.LBB_345_8:
    j .LBB_345_7
.LBB_345_9:
    mv s7, s2
    j .LBB_345_2
.LBB_345_10:
    li s2, 16
    mv a0, s3
    mv a1, s2
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    j .LBB_345_11
.LBB_345_11:
    li s3, 16
    li s2, 0
    mv a0, s8
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s3, 24
    li s2, 0
    mv a0, s8
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s6
    call get_bin_head
    mv s4, a0
    mv s3, s1
    beq s3, zero, .LBB_345_12
    j .LBB_345_13
.LBB_345_12:
    li s2, 0
    sub s2, s4, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_345_14
    j .LBB_345_15
.LBB_345_13:
    mv s7, s3
    j .LBB_345_2
.LBB_345_14:
    li s1, 0
    mv a0, s5
    call get_sl_bitmap
    mv s3, a0
    mv s2, s1
    beq s2, zero, .LBB_345_16
    j .LBB_345_17
.LBB_345_15:
    j .LBB_345_1
.LBB_345_16:
    li s4, 1
    ld t1, -88(s0)
    sll s4, s4, t1
    mv a0, s4
    mv s4, a0
    and s4, s3, s4
    li s1, 0
    mv a0, s5
    mv a1, s4
    call set_sl_bitmap
    mv s3, a0
    mv s3, s1
    beq s3, zero, .LBB_345_18
    j .LBB_345_19
.LBB_345_17:
    mv s7, s2
    j .LBB_345_2
.LBB_345_18:
    li s2, 0
    sub s2, s4, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_345_20
    j .LBB_345_21
.LBB_345_19:
    mv s7, s3
    j .LBB_345_2
.LBB_345_20:
    li s1, 0
    call get_fl_bitmap
    mv s4, a0
    mv s2, s1
    beq s2, zero, .LBB_345_22
    j .LBB_345_23
.LBB_345_21:
    j .LBB_345_15
.LBB_345_22:
    li s3, 1
    sll s3, s3, s5
    mv a0, s3
    mv s3, a0
    and s3, s4, s3
    li s1, 0
    mv a0, s3
    call set_fl_bitmap
    mv s3, a0
    mv s3, s1
    beq s3, zero, .LBB_345_24
    j .LBB_345_25
.LBB_345_23:
    mv s7, s2
    j .LBB_345_2
.LBB_345_24:
    j .LBB_345_21
.LBB_345_25:
    mv s7, s3
    j .LBB_345_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.size tlsf_remove_block, .-tlsf_remove_block

.globl heap_init
.type heap_init, %function
.p2align 2
heap_init:
    addi sp, sp, -240
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 240
.LBB_346_0:
    mv s5, a0
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_346_3
    j .LBB_346_4
.LBB_346_1:
    li s1, 0
    ld a0, -112(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 240
    ret
.LBB_346_2:
    mv s1, s9
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 240
    ret
.LBB_346_3:
    li s2, 65536
    li s1, 0
    mv a0, s2
    call page_alloc
    mv s2, a0
    mv s4, s1
    beq s4, zero, .LBB_346_5
    j .LBB_346_6
.LBB_346_4:
    li s8, 0
    j .LBB_346_10
.LBB_346_5:
    mv t1, s2
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    sd t1, 0(t0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_346_7
    j .LBB_346_8
.LBB_346_6:
    mv s9, s4
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld s7, -136(s0)
    j .LBB_346_2
.LBB_346_7:
    li s2, 0
    sd s2, -112(s0)
    ld t0, -144(s0)
    sd t0, -128(s0)
    ld t0, -136(s0)
    sd t0, -120(s0)
    j .LBB_346_1
.LBB_346_8:
    j .LBB_346_4
.LBB_346_9:
    j .LBB_346_8
.LBB_346_10:
    li s2, 8456
    slt s2, s8, s2
    beq s2, zero, .LBB_346_12
    j .LBB_346_11
.LBB_346_11:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    mv a0, s3
    mv a1, s8
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 8
    add s2, s8, s2
    mv s8, s2
    j .LBB_346_10
.LBB_346_12:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 36616
    li s2, 0
    mv a0, s4
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li t1, 1048576
    slt s2, s5, t1
    bne s2, zero, .LBB_346_13
    mv s4, s5
    j .LBB_346_14
.LBB_346_13:
    li s4, 1048576
    j .LBB_346_14
.LBB_346_14:
    li s1, 0
    call rt_page_size
    mv s6, a0
    mv s3, s1
    beq s3, zero, .LBB_346_15
    j .LBB_346_16
.LBB_346_15:
    add s5, s4, s6
    li s2, 1
    sub s2, s5, s2
    div s2, s2, s6
    mul s6, s2, s6
    li s1, 0
    mv a0, s6
    call page_alloc
    mv s5, a0
    mv s2, s1
    beq s2, zero, .LBB_346_17
    j .LBB_346_18
.LBB_346_16:
    mv s9, s3
    sd s8, -104(s0)
    mv s7, s4
    j .LBB_346_2
.LBB_346_17:
    li s3, 0
    sub s3, s5, s3
    sltiu s3, s3, 1
    bne s3, zero, .LBB_346_19
    j .LBB_346_20
.LBB_346_18:
    mv s9, s2
    sd s8, -104(s0)
    mv s7, s6
    j .LBB_346_2
.LBB_346_19:
    li s2, 0
    sd s2, -112(s0)
    sd s8, -128(s0)
    sd s6, -120(s0)
    j .LBB_346_1
.LBB_346_20:
    addi s4, s6, -16
    add s3, s5, s4
    li t0, 0
    sd t0, -96(s0)
    li t1, 1
    or s2, s4, t1
    mv a0, s5
    ld a1, -96(s0)
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li t0, 8
    sd t0, -88(s0)
    li s2, 0
    mv a0, s5
    ld a1, -88(s0)
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 0
    mv a0, s3
    mv a1, s2
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 8
    mv a0, s3
    mv a1, s2
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s5
    call tlsf_insert_block
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_346_22
    j .LBB_346_23
.LBB_346_21:
    j .LBB_346_20
.LBB_346_22:
    li s1, 0
    mv a0, s5
    mv a1, s6
    call tlsf_seg_add
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_346_24
    j .LBB_346_25
.LBB_346_23:
    mv s9, s3
    sd s8, -104(s0)
    mv s7, s6
    j .LBB_346_2
.LBB_346_24:
    li a0, 40
    call rt_alloc
    mv s3, a0
    mv a0, s3
    li a1, 0
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s3
    li a1, 8
    mv a2, s6
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s3
    li a1, 16
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    li s4, 0
    mv a0, s3
    li a1, 24
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    li s4, 0
    mv a0, s3
    li a1, 32
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    mv t1, s3
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    sd t1, 0(t0)
    li s3, 1
    sd s3, -112(s0)
    sd s8, -128(s0)
    sd s6, -120(s0)
    j .LBB_346_1
.LBB_346_25:
    mv s9, s2
    sd s8, -104(s0)
    mv s7, s6
    j .LBB_346_2
.LBB_346_26:
    sd s2, -112(s0)
    ld t0, -144(s0)
    sd t0, -128(s0)
    ld t0, -136(s0)
    sd t0, -120(s0)
    j .LBB_346_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 240
    ret
.size heap_init, .-heap_init

.globl heap_alloc
.type heap_alloc, %function
.p2align 2
heap_alloc:
    addi sp, sp, -416
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 416
.LBB_347_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    li s2, 0
    slt s3, s2, s4
    xori s3, s3, 1
    li t1, 1073741824
    slt s2, t1, s4
    or s2, s3, s2
    bne s2, zero, .LBB_347_3
    j .LBB_347_4
.LBB_347_1:
    li s1, 0
    ld a0, -288(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 416
    ret
.LBB_347_2:
    mv s1, s9
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 416
    ret
.LBB_347_3:
    li s2, 0
    sd s2, -288(s0)
    ld t0, -296(s0)
    sd t0, -328(s0)
    ld t0, -272(s0)
    sd t0, -320(s0)
    ld t0, -248(s0)
    sd t0, -312(s0)
    j .LBB_347_1
.LBB_347_4:
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_347_6
    j .LBB_347_7
.LBB_347_5:
    j .LBB_347_4
.LBB_347_6:
    li s2, 4
    li t0, 1048576
    mul s2, t0, s2
    li s1, 0
    mv a0, s2
    call heap_init
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_347_8
    j .LBB_347_9
.LBB_347_7:
    li t1, 8388608
    slt s2, t1, s4
    bne s2, zero, .LBB_347_10
    j .LBB_347_11
.LBB_347_8:
    j .LBB_347_7
.LBB_347_9:
    mv s9, s3
    ld t0, -296(s0)
    sd t0, -240(s0)
    ld t0, -272(s0)
    sd t0, -216(s0)
    ld s8, -248(s0)
    j .LBB_347_2
.LBB_347_10:
    li s1, 0
    call rt_page_size
    mv s6, a0
    mv s3, s1
    beq s3, zero, .LBB_347_12
    j .LBB_347_13
.LBB_347_11:
    addi s2, s4, 16
    addi s5, s2, 16
    li s2, 1
    sub s2, s5, s2
    li s5, 1
    li t0, 16
    sub s5, t0, s5
    mv a0, s5
    mv s5, a0
    and s7, s2, s5
    li t1, 32
    slt s2, s7, t1
    bne s2, zero, .LBB_347_24
    j .LBB_347_25
.LBB_347_12:
    addi s2, s4, 16
    add s5, s2, s6
    li s2, 1
    sub s2, s5, s2
    div s2, s2, s6
    mul s5, s2, s6
    li t0, 1
    li t1, 2
    or s2, t0, t1
    li s1, 0
    mv a0, s5
    mv a1, s2
    call vm_alloc
    mv s6, a0
    mv s2, s1
    beq s2, zero, .LBB_347_14
    j .LBB_347_15
.LBB_347_13:
    mv s9, s3
    ld t0, -296(s0)
    sd t0, -240(s0)
    ld t0, -272(s0)
    sd t0, -216(s0)
    ld s8, -248(s0)
    j .LBB_347_2
.LBB_347_14:
    mv s3, s6
    li s6, 0
    slt s6, s6, s3
    xori s6, s6, 1
    bne s6, zero, .LBB_347_16
    j .LBB_347_17
.LBB_347_15:
    mv s9, s2
    ld t0, -296(s0)
    sd t0, -240(s0)
    ld t0, -272(s0)
    sd t0, -216(s0)
    ld s8, -248(s0)
    j .LBB_347_2
.LBB_347_16:
    li s2, 0
    sd s2, -288(s0)
    ld t0, -296(s0)
    sd t0, -328(s0)
    ld t0, -272(s0)
    sd t0, -320(s0)
    ld t0, -248(s0)
    sd t0, -312(s0)
    j .LBB_347_1
.LBB_347_17:
    li s6, 0
    li t1, 4
    or s2, s5, t1
    mv a0, s3
    mv a1, s6
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 8
    mv a0, s3
    mv a1, s2
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s3
    mv a1, s5
    call tlsf_direct_add
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_347_19
    j .LBB_347_20
.LBB_347_18:
    j .LBB_347_17
.LBB_347_19:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s6, 0(t0)
    addi s6, s6, 24
    ld s6, 0(s6)
    add s5, s6, s5
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s6, 0(t0)
    addi s6, s6, 24
    sd s5, 0(s6)
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s5, 0(t0)
    addi s5, s5, 24
    ld s5, 0(s5)
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s6, 0(t0)
    addi s6, s6, 32
    ld s6, 0(s6)
    slt s5, s6, s5
    bne s5, zero, .LBB_347_21
    j .LBB_347_22
.LBB_347_20:
    mv s9, s2
    ld t0, -296(s0)
    sd t0, -240(s0)
    ld t0, -272(s0)
    sd t0, -216(s0)
    ld s8, -248(s0)
    j .LBB_347_2
.LBB_347_21:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 24
    ld s2, 0(s2)
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s5, 0(t0)
    addi s5, s5, 32
    sd s2, 0(s5)
    j .LBB_347_22
.LBB_347_22:
    addi s2, s3, 16
    sd s2, -288(s0)
    ld t0, -296(s0)
    sd t0, -328(s0)
    ld t0, -272(s0)
    sd t0, -320(s0)
    ld t0, -248(s0)
    sd t0, -312(s0)
    j .LBB_347_1
.LBB_347_23:
    j .LBB_347_11
.LBB_347_24:
    li s7, 32
    j .LBB_347_25
.LBB_347_25:
    li s2, 0
    slt s3, s2, s7
    xori s3, s3, 1
    li t1, 1073741824
    slt s2, t1, s7
    or s2, s3, s2
    bne s2, zero, .LBB_347_26
    j .LBB_347_27
.LBB_347_26:
    li s2, 0
    sd s2, -288(s0)
    sd s7, -328(s0)
    ld t0, -272(s0)
    sd t0, -320(s0)
    ld t0, -248(s0)
    sd t0, -312(s0)
    j .LBB_347_1
.LBB_347_27:
    li s1, 0
    mv a0, s7
    call tlsf_search_suitable_bin
    mv s6, a0
    mv s2, s1
    beq s2, zero, .LBB_347_29
    j .LBB_347_30
.LBB_347_28:
    j .LBB_347_27
.LBB_347_29:
    li s3, 0
    slt s3, s6, s3
    bne s3, zero, .LBB_347_31
    sd s6, -256(s0)
    ld t0, -248(s0)
    sd t0, -280(s0)
    j .LBB_347_32
.LBB_347_30:
    mv s9, s2
    sd s7, -240(s0)
    ld t0, -272(s0)
    sd t0, -216(s0)
    ld s8, -248(s0)
    j .LBB_347_2
.LBB_347_31:
    li t1, 1048576
    add s4, s7, t1
    li s1, 0
    call rt_page_size
    mv s5, a0
    mv s3, s1
    beq s3, zero, .LBB_347_33
    j .LBB_347_34
.LBB_347_32:
    li s1, 0
    ld a0, -256(s0)
    call get_bin_head
    sd a0, -304(s0)
    sd s1, -264(s0)
    ld t0, -264(s0)
    beq t0, zero, .LBB_347_49
    j .LBB_347_50
.LBB_347_33:
    add s2, s4, s5
    li t0, 1
    sd t0, -184(s0)
    ld t1, -184(s0)
    sub s2, s2, t1
    div s2, s2, s5
    mul s5, s2, s5
    li s1, 0
    mv a0, s5
    call page_alloc
    sd a0, -176(s0)
    mv s2, s1
    beq s2, zero, .LBB_347_35
    j .LBB_347_36
.LBB_347_34:
    mv s9, s3
    sd s7, -240(s0)
    sd s6, -216(s0)
    mv s8, s4
    j .LBB_347_2
.LBB_347_35:
    ld s4, -176(s0)
    li s3, 0
    sub s3, s4, s3
    sltiu s3, s3, 1
    bne s3, zero, .LBB_347_37
    j .LBB_347_38
.LBB_347_36:
    mv s9, s2
    sd s7, -240(s0)
    sd s6, -216(s0)
    mv s8, s5
    j .LBB_347_2
.LBB_347_37:
    li s2, 0
    sd s2, -288(s0)
    sd s7, -328(s0)
    sd s6, -320(s0)
    sd s5, -312(s0)
    j .LBB_347_1
.LBB_347_38:
    addi s3, s5, -16
    add s2, s4, s3
    li t0, 0
    sd t0, -200(s0)
    li t1, 1
    or t0, s3, t1
    sd t0, -168(s0)
    mv a0, s4
    ld a1, -200(s0)
    ld a2, -168(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li t0, 8
    sd t0, -192(s0)
    li t0, 0
    sd t0, -160(s0)
    mv a0, s4
    ld a1, -192(s0)
    ld a2, -160(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li t0, 0
    sd t0, -152(s0)
    mv a0, s2
    ld a1, -152(s0)
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    li t0, 8
    sd t0, -144(s0)
    mv a0, s2
    ld a1, -144(s0)
    mv a2, s3
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s4
    call tlsf_insert_block
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_347_40
    j .LBB_347_41
.LBB_347_39:
    j .LBB_347_38
.LBB_347_40:
    li s1, 0
    mv a0, s4
    mv a1, s5
    call tlsf_seg_add
    mv s3, a0
    mv s3, s1
    beq s3, zero, .LBB_347_42
    j .LBB_347_43
.LBB_347_41:
    mv s9, s2
    sd s7, -240(s0)
    sd s6, -216(s0)
    mv s8, s5
    j .LBB_347_2
.LBB_347_42:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 8
    ld s2, 0(s2)
    add s2, s2, s5
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s4, 0(t0)
    addi s4, s4, 8
    sd s2, 0(s4)
    li s1, 0
    mv a0, s7
    call tlsf_search_suitable_bin
    mv s4, a0
    mv s2, s1
    beq s2, zero, .LBB_347_44
    j .LBB_347_45
.LBB_347_43:
    mv s9, s3
    sd s7, -240(s0)
    sd s6, -216(s0)
    mv s8, s5
    j .LBB_347_2
.LBB_347_44:
    mv s3, s4
    li s4, 0
    slt s4, s3, s4
    bne s4, zero, .LBB_347_46
    j .LBB_347_47
.LBB_347_45:
    mv s9, s2
    sd s7, -240(s0)
    sd s6, -216(s0)
    mv s8, s5
    j .LBB_347_2
.LBB_347_46:
    li s2, 0
    sd s2, -288(s0)
    sd s7, -328(s0)
    sd s3, -320(s0)
    sd s5, -312(s0)
    j .LBB_347_1
.LBB_347_47:
    sd s3, -256(s0)
    sd s5, -280(s0)
    j .LBB_347_32
.LBB_347_48:
    j .LBB_347_47
.LBB_347_49:
    ld s6, -304(s0)
    li s1, 0
    mv a0, s6
    call tlsf_remove_block
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_347_51
    j .LBB_347_52
.LBB_347_50:
    ld s9, -264(s0)
    sd s7, -240(s0)
    ld t0, -256(s0)
    sd t0, -216(s0)
    ld s8, -280(s0)
    j .LBB_347_2
.LBB_347_51:
    li s2, 0
    mv a0, s6
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    li a0, 15
    mv s4, a0
    and s5, s2, s4
    li t1, 2
    and s2, s2, t1
    sd s2, -232(s0)
    sub s4, s5, s7
    li t1, 32
    slt s2, s4, t1
    xori s2, s2, 1
    bne s2, zero, .LBB_347_53
    j .LBB_347_54
.LBB_347_52:
    mv s9, s3
    sd s7, -240(s0)
    ld t0, -256(s0)
    sd t0, -216(s0)
    ld s8, -280(s0)
    j .LBB_347_2
.LBB_347_53:
    li s3, 0
    ld t1, -232(s0)
    or s2, s7, t1
    mv a0, s6
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    add s3, s6, s7
    li t0, 0
    sd t0, -136(s0)
    li t1, 1
    or s2, s4, t1
    mv a0, s3
    ld a1, -136(s0)
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 8
    mv a0, s3
    mv a1, s2
    mv a2, s7
    add t0, a0, a1
    sd a2, 0(t0)
    add s2, s3, s4
    li t0, 0
    sd t0, -128(s0)
    mv a0, s2
    ld a1, -128(s0)
    add t0, a0, a1
    ld a0, 0(t0)
    sd a0, -120(s0)
    ld t0, -120(s0)
    sd t0, -112(s0)
    li t0, 0
    sd t0, -208(s0)
    ld t0, -112(s0)
    li t1, 2
    or t0, t0, t1
    sd t0, -104(s0)
    mv a0, s2
    ld a1, -208(s0)
    ld a2, -104(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li t0, 8
    sd t0, -96(s0)
    mv a0, s2
    ld a1, -96(s0)
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s3
    call tlsf_insert_block
    mv s2, a0
    sd s1, -224(s0)
    ld t0, -224(s0)
    beq t0, zero, .LBB_347_56
    j .LBB_347_57
.LBB_347_54:
    li s3, 0
    ld t1, -232(s0)
    or s2, s5, t1
    mv a0, s6
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    add s4, s6, s5
    li s2, 0
    mv a0, s4
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -88(s0)
    li s3, 0
    li a0, 2
    mv s2, a0
    ld t0, -88(s0)
    and s2, t0, s2
    mv a0, s4
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 8
    mv a0, s4
    mv a1, s2
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    j .LBB_347_55
.LBB_347_55:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 24
    ld s2, 0(s2)
    add s2, s2, s5
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s3, 0(t0)
    addi s3, s3, 24
    sd s2, 0(s3)
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 24
    ld s2, 0(s2)
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s3, 0(t0)
    addi s3, s3, 32
    ld s3, 0(s3)
    slt s2, s3, s2
    bne s2, zero, .LBB_347_58
    j .LBB_347_59
.LBB_347_56:
    mv s5, s7
    j .LBB_347_55
.LBB_347_57:
    ld s9, -224(s0)
    sd s7, -240(s0)
    ld t0, -256(s0)
    sd t0, -216(s0)
    ld s8, -280(s0)
    j .LBB_347_2
.LBB_347_58:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 24
    ld s2, 0(s2)
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s3, 0(t0)
    addi s3, s3, 32
    sd s2, 0(s3)
    j .LBB_347_59
.LBB_347_59:
    addi s2, s6, 16
    sd s2, -288(s0)
    sd s5, -328(s0)
    ld t0, -256(s0)
    sd t0, -320(s0)
    ld t0, -280(s0)
    sd t0, -312(s0)
    j .LBB_347_1
.LBB_347_60:
    sd s2, -288(s0)
    ld t0, -296(s0)
    sd t0, -328(s0)
    ld t0, -272(s0)
    sd t0, -320(s0)
    ld t0, -248(s0)
    sd t0, -312(s0)
    j .LBB_347_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 416
    ret
.size heap_alloc, .-heap_alloc

.globl heap_free
.type heap_free, %function
.p2align 2
heap_free:
    addi sp, sp, -400
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 400
.LBB_348_0:
    mv s6, a0
    li s2, 0
    li s2, 0
    li s2, 0
    sub s2, s6, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_348_3
    j .LBB_348_4
.LBB_348_1:
    li s1, 0
    ld a0, -248(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 400
    ret
.LBB_348_2:
    ld s1, -192(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 400
    ret
.LBB_348_3:
    li s2, 0
    sd s2, -248(s0)
    ld t0, -304(s0)
    sd t0, -288(s0)
    ld t0, -296(s0)
    sd t0, -280(s0)
    ld t0, -96(s0)
    sd t0, -272(s0)
    ld t0, -88(s0)
    sd t0, -264(s0)
    j .LBB_348_1
.LBB_348_4:
    li s2, 1
    li t0, 16
    sub s2, t0, s2
    and s3, s6, s2
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_348_6
    j .LBB_348_7
.LBB_348_5:
    j .LBB_348_4
.LBB_348_6:
    li s2, 134
    li s1, 0
    mv a0, s2
    call sys_exit
    mv s2, a0
    mv s5, s1
    beq s5, zero, .LBB_348_8
    j .LBB_348_9
.LBB_348_7:
    addi s8, s6, -16
    li s9, 0
    li s3, 0
    li s1, 0
    mv a0, s8
    call tlsf_seg_find
    mv s4, a0
    mv s2, s1
    beq s2, zero, .LBB_348_11
    j .LBB_348_12
.LBB_348_8:
    li s7, 0
    sd s7, -248(s0)
    ld t0, -304(s0)
    sd t0, -288(s0)
    ld t0, -296(s0)
    sd t0, -280(s0)
    ld t0, -96(s0)
    sd t0, -272(s0)
    ld t0, -88(s0)
    sd t0, -264(s0)
    j .LBB_348_1
.LBB_348_9:
    sd s5, -192(s0)
    ld t0, -304(s0)
    sd t0, -224(s0)
    ld t0, -296(s0)
    sd t0, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_10:
    j .LBB_348_7
.LBB_348_11:
    li s5, 0
    slt s4, s4, s5
    xori s4, s4, 1
    bne s4, zero, .LBB_348_13
    j .LBB_348_14
.LBB_348_12:
    sd s2, -192(s0)
    sd s9, -224(s0)
    sd s3, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_13:
    li s7, 1
    mv s6, s3
    j .LBB_348_15
.LBB_348_14:
    li s1, 0
    mv a0, s8
    call tlsf_direct_find
    mv s2, a0
    mv s5, s1
    beq s5, zero, .LBB_348_16
    j .LBB_348_17
.LBB_348_15:
    li s4, 0
    sub s4, s7, s4
    sltiu s4, s4, 1
    bne s4, zero, .LBB_348_20
    j .LBB_348_21
.LBB_348_16:
    li s4, 0
    slt s2, s2, s4
    xori s2, s2, 1
    bne s2, zero, .LBB_348_18
    mv s7, s9
    mv s6, s3
    j .LBB_348_19
.LBB_348_17:
    sd s5, -192(s0)
    sd s9, -224(s0)
    sd s3, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_18:
    li s2, 1
    mv s7, s2
    li s2, 1
    mv s6, s2
    j .LBB_348_19
.LBB_348_19:
    j .LBB_348_15
.LBB_348_20:
    li s2, 134
    li s1, 0
    mv a0, s2
    call sys_exit
    mv s2, a0
    mv s4, s1
    beq s4, zero, .LBB_348_22
    j .LBB_348_23
.LBB_348_21:
    li s2, 0
    mv a0, s8
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -240(s0)
    li s2, 1
    sub s5, s6, s2
    sltiu s5, s5, 1
    ld t0, -240(s0)
    li t1, 4
    and s3, t0, t1
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    or s2, s5, s2
    bne s2, zero, .LBB_348_25
    j .LBB_348_26
.LBB_348_22:
    li s2, 0
    sd s2, -248(s0)
    sd s7, -288(s0)
    sd s6, -280(s0)
    ld t0, -96(s0)
    sd t0, -272(s0)
    ld t0, -88(s0)
    sd t0, -264(s0)
    j .LBB_348_1
.LBB_348_23:
    sd s4, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_24:
    j .LBB_348_21
.LBB_348_25:
    li a0, 15
    mv s2, a0
    ld t0, -240(s0)
    and s4, t0, s2
    li s2, 0
    slt s5, s2, s4
    xori s5, s5, 1
    ld t0, -240(s0)
    li t1, 1
    and s3, t0, t1
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    or s2, s5, s2
    bne s2, zero, .LBB_348_27
    j .LBB_348_28
.LBB_348_26:
    ld t0, -240(s0)
    li t1, 1
    and s3, t0, t1
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_348_39
    j .LBB_348_40
.LBB_348_27:
    li s2, 134
    li s1, 0
    mv a0, s2
    call sys_exit
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_348_29
    j .LBB_348_30
.LBB_348_28:
    li s5, 0
    li t1, 1
    or s2, s4, t1
    mv a0, s8
    mv a1, s5
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s8
    call tlsf_direct_remove
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_348_32
    j .LBB_348_33
.LBB_348_29:
    li s5, 0
    sd s5, -248(s0)
    sd s7, -288(s0)
    sd s6, -280(s0)
    ld t0, -96(s0)
    sd t0, -272(s0)
    ld t0, -88(s0)
    sd t0, -264(s0)
    j .LBB_348_1
.LBB_348_30:
    sd s3, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_31:
    j .LBB_348_28
.LBB_348_32:
    li s1, 0
    call rt_page_size
    mv s3, a0
    mv s9, s1
    beq s9, zero, .LBB_348_34
    j .LBB_348_35
.LBB_348_33:
    sd s2, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_34:
    add s2, s4, s3
    li s5, 1
    sub s2, s2, s5
    div s2, s2, s3
    mul s2, s2, s3
    li s1, 0
    mv a0, s8
    mv a1, s2
    call vm_free
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_348_36
    j .LBB_348_37
.LBB_348_35:
    sd s9, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_36:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s3, 0(t0)
    addi s3, s3, 24
    ld s3, 0(s3)
    sub s3, s3, s4
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s4, 0(t0)
    addi s4, s4, 24
    sd s3, 0(s4)
    li s3, 0
    sd s3, -248(s0)
    sd s7, -288(s0)
    sd s6, -280(s0)
    ld t0, -96(s0)
    sd t0, -272(s0)
    ld t0, -88(s0)
    sd t0, -264(s0)
    j .LBB_348_1
.LBB_348_37:
    sd s2, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_38:
    j .LBB_348_26
.LBB_348_39:
    li s2, 134
    li s1, 0
    mv a0, s2
    call sys_exit
    mv s2, a0
    mv s4, s1
    beq s4, zero, .LBB_348_41
    j .LBB_348_42
.LBB_348_40:
    li a0, 15
    mv s2, a0
    ld t0, -240(s0)
    and s5, t0, s2
    li t1, 32
    slt s3, s5, t1
    li t1, 1073741824
    slt s2, t1, s5
    or s9, s3, s2
    li s2, 1
    li t0, 16
    sub s2, t0, s2
    and s3, s5, s2
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    or s2, s9, s2
    bne s2, zero, .LBB_348_44
    j .LBB_348_45
.LBB_348_41:
    li s2, 0
    sd s2, -248(s0)
    sd s7, -288(s0)
    sd s6, -280(s0)
    ld t0, -96(s0)
    sd t0, -272(s0)
    ld t0, -88(s0)
    sd t0, -264(s0)
    j .LBB_348_1
.LBB_348_42:
    sd s4, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_43:
    j .LBB_348_40
.LBB_348_44:
    li s2, 134
    li s1, 0
    mv a0, s2
    call sys_exit
    mv s2, a0
    mv s4, s1
    beq s4, zero, .LBB_348_46
    j .LBB_348_47
.LBB_348_45:
    add s2, s8, s5
    li s3, 0
    mv a0, s2
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    sd s3, -144(s0)
    li s3, 8
    mv a0, s2
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sub s9, s2, s5
    sltu s9, zero, s9
    ld t0, -144(s0)
    li t1, 2
    and s3, t0, t1
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    or s2, s9, s2
    bne s2, zero, .LBB_348_49
    j .LBB_348_50
.LBB_348_46:
    li s2, 0
    sd s2, -248(s0)
    sd s7, -288(s0)
    sd s6, -280(s0)
    ld t0, -96(s0)
    sd t0, -272(s0)
    ld t0, -88(s0)
    sd t0, -264(s0)
    j .LBB_348_1
.LBB_348_47:
    sd s4, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_48:
    j .LBB_348_45
.LBB_348_49:
    li s2, 134
    li s1, 0
    mv a0, s2
    call sys_exit
    mv s2, a0
    sd s1, -136(s0)
    ld t0, -136(s0)
    beq t0, zero, .LBB_348_51
    j .LBB_348_52
.LBB_348_50:
    mv s4, s5
    ld t0, -240(s0)
    li t1, 2
    and s3, t0, t1
    li s2, 0
    sub s9, s3, s2
    sltu s9, zero, s9
    sd s8, -232(s0)
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    ld s2, 0(t0)
    li s3, 1
    add s2, s2, s3
    mv t1, s2
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    sd t1, 0(t0)
    bne s9, zero, .LBB_348_54
    mv s3, s4
    ld s2, -232(s0)
    j .LBB_348_55
.LBB_348_51:
    li s9, 0
    sd s9, -248(s0)
    sd s7, -288(s0)
    sd s6, -280(s0)
    ld t0, -96(s0)
    sd t0, -272(s0)
    ld t0, -88(s0)
    sd t0, -264(s0)
    j .LBB_348_1
.LBB_348_52:
    ld t0, -136(s0)
    sd t0, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    ld t0, -88(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_53:
    j .LBB_348_50
.LBB_348_54:
    li s9, 8
    mv a0, s8
    mv a1, s9
    add t0, a0, a1
    ld a0, 0(t0)
    mv s9, a0
    sd s9, -176(s0)
    ld t1, -176(s0)
    sub s9, s8, t1
    sd s9, -168(s0)
    li s1, 0
    ld a0, -168(s0)
    call tlsf_remove_block
    mv s9, a0
    sd s1, -160(s0)
    ld t0, -160(s0)
    beq t0, zero, .LBB_348_56
    j .LBB_348_57
.LBB_348_55:
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    ld s9, 0(t0)
    li t0, 1
    sd t0, -128(s0)
    ld t1, -128(s0)
    add s9, s9, t1
    mv t1, s9
    la t0, _vir_globals
    li t2, 40
    add t0, t0, t2
    sd t1, 0(t0)
    add s9, s8, s5
    sd s9, -152(s0)
    li s9, 0
    ld a0, -152(s0)
    mv a1, s9
    add t0, a0, a1
    ld a0, 0(t0)
    mv s9, a0
    sd s9, -120(s0)
    ld t0, -120(s0)
    li t1, 1
    and t0, t0, t1
    sd t0, -104(s0)
    li s9, 0
    ld t0, -104(s0)
    sub s9, t0, s9
    sltu s9, zero, s9
    bne s9, zero, .LBB_348_58
    sd s3, -112(s0)
    j .LBB_348_59
.LBB_348_56:
    ld t1, -176(s0)
    add s9, s4, t1
    mv s3, s9
    ld s2, -168(s0)
    j .LBB_348_55
.LBB_348_57:
    ld t0, -160(s0)
    sd t0, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    sd s4, -208(s0)
    ld t0, -232(s0)
    sd t0, -200(s0)
    j .LBB_348_2
.LBB_348_58:
    li a0, 15
    mv s4, a0
    ld t0, -120(s0)
    and s4, t0, s4
    sd s4, -256(s0)
    li s1, 0
    ld a0, -152(s0)
    call tlsf_remove_block
    mv s4, a0
    sd s1, -184(s0)
    ld t0, -184(s0)
    beq t0, zero, .LBB_348_60
    j .LBB_348_61
.LBB_348_59:
    li s4, 0
    mv a0, s2
    mv a1, s4
    add t0, a0, a1
    ld a0, 0(t0)
    mv s4, a0
    li t1, 2
    and s4, s4, t1
    mv s8, s4
    li s9, 0
    ld t0, -112(s0)
    li t1, 1
    or s4, t0, t1
    or s4, s4, s8
    mv a0, s2
    mv a1, s9
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    ld t1, -112(s0)
    add s4, s2, t1
    li s8, 0
    mv a0, s4
    mv a1, s8
    add t0, a0, a1
    ld a0, 0(t0)
    mv s8, a0
    li s9, 0
    li t1, 2
    or s8, s8, t1
    mv a0, s4
    mv a1, s9
    mv a2, s8
    add t0, a0, a1
    sd a2, 0(t0)
    li s8, 8
    mv a0, s4
    mv a1, s8
    ld a2, -112(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s2
    call tlsf_insert_block
    mv s4, a0
    mv s8, s1
    beq s8, zero, .LBB_348_62
    j .LBB_348_63
.LBB_348_60:
    ld t1, -256(s0)
    add s4, s3, t1
    sd s4, -112(s0)
    j .LBB_348_59
.LBB_348_61:
    ld t0, -184(s0)
    sd t0, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    sd s3, -208(s0)
    sd s2, -200(s0)
    j .LBB_348_2
.LBB_348_62:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s3, 0(t0)
    addi s3, s3, 24
    ld s3, 0(s3)
    sub s3, s3, s5
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s4, 0(t0)
    addi s4, s4, 24
    sd s3, 0(s4)
    li s3, 0
    sd s3, -248(s0)
    sd s7, -288(s0)
    sd s6, -280(s0)
    ld t0, -112(s0)
    sd t0, -272(s0)
    sd s2, -264(s0)
    j .LBB_348_1
.LBB_348_63:
    sd s8, -192(s0)
    sd s7, -224(s0)
    sd s6, -216(s0)
    ld t0, -112(s0)
    sd t0, -208(s0)
    sd s2, -200(s0)
    j .LBB_348_2
.LBB_348_64:
    sd s2, -248(s0)
    ld t0, -304(s0)
    sd t0, -288(s0)
    ld t0, -296(s0)
    sd t0, -280(s0)
    ld t0, -96(s0)
    sd t0, -272(s0)
    ld t0, -88(s0)
    sd t0, -264(s0)
    j .LBB_348_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 400
    ret
.size heap_free, .-heap_free

.globl heap_realloc
.type heap_realloc, %function
.p2align 2
heap_realloc:
    addi sp, sp, -608
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 608
.LBB_349_0:
    mv s9, a0
    mv s8, a1
    li s2, 0
    li s2, 0
    li s2, 0
    sub s2, s9, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_349_3
    j .LBB_349_4
.LBB_349_1:
    li s1, 0
    ld a0, -384(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 608
    ret
.LBB_349_2:
    ld s1, -376(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 608
    ret
.LBB_349_3:
    li s1, 0
    mv a0, s8
    call heap_alloc
    mv s3, a0
    mv s2, s1
    beq s2, zero, .LBB_349_5
    j .LBB_349_6
.LBB_349_4:
    li s4, 0
    slt s4, s4, s8
    xori s4, s4, 1
    bne s4, zero, .LBB_349_8
    j .LBB_349_9
.LBB_349_5:
    sd s3, -384(s0)
    ld t0, -488(s0)
    sd t0, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
.LBB_349_6:
    sd s2, -376(s0)
    ld t0, -488(s0)
    sd t0, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_7:
    j .LBB_349_4
.LBB_349_8:
    li s1, 0
    mv a0, s9
    call heap_free
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_349_10
    j .LBB_349_11
.LBB_349_9:
    li t1, 1073741824
    slt s3, t1, s8
    bne s3, zero, .LBB_349_13
    j .LBB_349_14
.LBB_349_10:
    li s3, 0
    sd s3, -384(s0)
    ld t0, -488(s0)
    sd t0, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
.LBB_349_11:
    sd s2, -376(s0)
    ld t0, -488(s0)
    sd t0, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_12:
    j .LBB_349_9
.LBB_349_13:
    li s2, 0
    sd s2, -384(s0)
    ld t0, -488(s0)
    sd t0, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
.LBB_349_14:
    addi s7, s9, -16
    li s2, 0
    mv a0, s7
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -472(s0)
    ld t0, -472(s0)
    li t1, 4
    and s3, t0, t1
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_349_16
    j .LBB_349_17
.LBB_349_15:
    j .LBB_349_14
.LBB_349_16:
    li a0, 15
    mv s2, a0
    ld t0, -472(s0)
    and s2, t0, s2
    addi s2, s2, -16
    sd s2, -480(s0)
    li s1, 0
    mv a0, s8
    call heap_alloc
    sd a0, -360(s0)
    mv s4, s1
    beq s4, zero, .LBB_349_18
    j .LBB_349_19
.LBB_349_17:
    li a0, 15
    mv s2, a0
    ld t0, -472(s0)
    and s6, t0, s2
    addi s2, s6, -16
    sd s2, -512(s0)
    addi s2, s8, 16
    addi s3, s2, 16
    li s2, 1
    sub s2, s3, s2
    li s3, 1
    li t0, 16
    sub s3, t0, s3
    mv a0, s3
    mv s3, a0
    and s5, s2, s3
    li t1, 32
    slt s2, s5, t1
    bne s2, zero, .LBB_349_34
    j .LBB_349_35
.LBB_349_18:
    ld t0, -360(s0)
    sd t0, -120(s0)
    li s2, 0
    ld t0, -120(s0)
    sub s2, t0, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_349_20
    j .LBB_349_21
.LBB_349_19:
    sd s4, -376(s0)
    ld t0, -488(s0)
    sd t0, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_20:
    li s2, 0
    sd s2, -384(s0)
    ld t0, -488(s0)
    sd t0, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
.LBB_349_21:
    ld s2, -480(s0)
    slt s3, s8, s2
    bne s3, zero, .LBB_349_23
    j .LBB_349_24
.LBB_349_22:
    j .LBB_349_21
.LBB_349_23:
    mv s2, s8
    j .LBB_349_24
.LBB_349_24:
    li s3, 0
    j .LBB_349_25
.LBB_349_25:
    li s4, 8
    add s4, s3, s4
    slt s4, s2, s4
    xori s4, s4, 1
    beq s4, zero, .LBB_349_27
    j .LBB_349_26
.LBB_349_26:
    mv a0, s9
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s4, a0
    ld a0, -120(s0)
    mv a1, s3
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    li s4, 8
    add s4, s3, s4
    mv s3, s4
    j .LBB_349_25
.LBB_349_27:
    mv s4, s3
    j .LBB_349_28
.LBB_349_28:
    slt s3, s4, s2
    beq s3, zero, .LBB_349_30
    j .LBB_349_29
.LBB_349_29:
    mv a0, s9
    mv a1, s4
    add t0, a0, a1
    lbu a0, 0(t0)
    mv s3, a0
    ld a0, -120(s0)
    mv a1, s4
    mv a2, s3
    add t0, a0, a1
    sb a2, 0(t0)
    li s3, 1
    add s3, s4, s3
    mv s4, s3
    j .LBB_349_28
.LBB_349_30:
    li s1, 0
    mv a0, s9
    call heap_free
    mv s3, a0
    mv s3, s1
    beq s3, zero, .LBB_349_31
    j .LBB_349_32
.LBB_349_31:
    ld t0, -120(s0)
    sd t0, -384(s0)
    ld t0, -488(s0)
    sd t0, -464(s0)
    sd s2, -456(s0)
    sd s4, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
.LBB_349_32:
    sd s3, -376(s0)
    ld t0, -488(s0)
    sd t0, -424(s0)
    sd s2, -416(s0)
    sd s4, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_33:
    j .LBB_349_17
.LBB_349_34:
    li s5, 32
    j .LBB_349_35
.LBB_349_35:
    slt s2, s5, s6
    bne s2, zero, .LBB_349_36
    j .LBB_349_37
.LBB_349_36:
    sub s4, s6, s5
    li t1, 32
    slt s2, s4, t1
    xori s2, s2, 1
    bne s2, zero, .LBB_349_38
    j .LBB_349_39
.LBB_349_37:
    sub s2, s5, s6
    sltiu s2, s2, 1
    bne s2, zero, .LBB_349_50
    j .LBB_349_51
.LBB_349_38:
    ld t0, -472(s0)
    li t1, 2
    and s2, t0, t1
    li s3, 0
    or s2, s5, s2
    mv a0, s7
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    add s3, s7, s5
    li t0, 0
    sd t0, -168(s0)
    li t1, 1
    or s2, s4, t1
    mv a0, s3
    ld a1, -168(s0)
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 8
    mv a0, s3
    mv a1, s2
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    add s2, s3, s4
    sd s2, -144(s0)
    li s2, 0
    ld a0, -144(s0)
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -160(s0)
    ld t0, -160(s0)
    li t1, 1
    and t0, t0, t1
    sd t0, -112(s0)
    li s2, 0
    ld t0, -112(s0)
    sub s2, t0, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_349_40
    j .LBB_349_41
.LBB_349_39:
    sd s9, -384(s0)
    sd s5, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
.LBB_349_40:
    li a0, 15
    mv s2, a0
    ld t0, -160(s0)
    and s2, t0, s2
    sd s2, -344(s0)
    li s1, 0
    ld a0, -144(s0)
    call tlsf_remove_block
    mv s2, a0
    sd s1, -368(s0)
    ld t0, -368(s0)
    beq t0, zero, .LBB_349_43
    j .LBB_349_44
.LBB_349_41:
    li t0, 0
    sd t0, -280(s0)
    ld t0, -160(s0)
    li t1, 2
    or s2, t0, t1
    ld a0, -144(s0)
    ld a1, -280(s0)
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 8
    ld a0, -144(s0)
    mv a1, s2
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s3
    call tlsf_insert_block
    mv s2, a0
    sd s1, -336(s0)
    ld t0, -336(s0)
    beq t0, zero, .LBB_349_47
    j .LBB_349_48
.LBB_349_42:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 24
    ld s2, 0(s2)
    sub s2, s2, s4
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld t1, 0(t0)
    sd t1, -96(s0)
    ld t0, -96(s0)
    addi t0, t0, 24
    sd t0, -88(s0)
    ld t1, -88(s0)
    sd s2, 0(t1)
    j .LBB_349_39
.LBB_349_43:
    ld t1, -344(s0)
    add s2, s4, t1
    sd s2, -152(s0)
    li t0, 0
    sd t0, -272(s0)
    ld t0, -152(s0)
    li t1, 1
    or s2, t0, t1
    mv a0, s3
    ld a1, -272(s0)
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    ld t1, -152(s0)
    add s2, s3, t1
    li t0, 0
    sd t0, -264(s0)
    mv a0, s2
    ld a1, -264(s0)
    add t0, a0, a1
    ld a0, 0(t0)
    sd a0, -256(s0)
    ld t0, -256(s0)
    sd t0, -248(s0)
    li t0, 0
    sd t0, -304(s0)
    ld t0, -248(s0)
    li t1, 2
    or t0, t0, t1
    sd t0, -240(s0)
    mv a0, s2
    ld a1, -304(s0)
    ld a2, -240(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li t0, 8
    sd t0, -232(s0)
    mv a0, s2
    ld a1, -232(s0)
    ld a2, -152(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s3
    call tlsf_insert_block
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_349_45
    j .LBB_349_46
.LBB_349_44:
    ld t0, -368(s0)
    sd t0, -376(s0)
    sd s5, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_45:
    j .LBB_349_42
.LBB_349_46:
    sd s2, -376(s0)
    sd s5, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_47:
    j .LBB_349_42
.LBB_349_48:
    ld t0, -336(s0)
    sd t0, -376(s0)
    sd s5, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_49:
    j .LBB_349_37
.LBB_349_50:
    sd s9, -384(s0)
    sd s5, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
.LBB_349_51:
    add s2, s7, s6
    sd s2, -288(s0)
    li s2, 0
    ld a0, -288(s0)
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s4, a0
    li t1, 1
    and s3, s4, t1
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_349_53
    j .LBB_349_54
.LBB_349_52:
    j .LBB_349_51
.LBB_349_53:
    li a0, 15
    mv s2, a0
    and s2, s4, s2
    add s4, s6, s2
    slt s2, s4, s5
    xori s2, s2, 1
    bne s2, zero, .LBB_349_55
    j .LBB_349_56
.LBB_349_54:
    li s1, 0
    mv a0, s8
    call heap_alloc
    sd a0, -504(s0)
    sd s1, -496(s0)
    ld t0, -496(s0)
    beq t0, zero, .LBB_349_65
    j .LBB_349_66
.LBB_349_55:
    li s1, 0
    ld a0, -288(s0)
    call tlsf_remove_block
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_349_57
    j .LBB_349_58
.LBB_349_56:
    j .LBB_349_54
.LBB_349_57:
    sub s2, s4, s5
    sd s2, -104(s0)
    ld t0, -472(s0)
    li t1, 2
    and s2, t0, t1
    sd s2, -320(s0)
    ld t0, -104(s0)
    li t1, 32
    slt s2, t0, t1
    xori s2, s2, 1
    bne s2, zero, .LBB_349_59
    j .LBB_349_60
.LBB_349_58:
    sd s3, -376(s0)
    sd s5, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_59:
    li s3, 0
    ld t1, -320(s0)
    or s2, s5, t1
    mv a0, s7
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    add s3, s7, s5
    li t0, 0
    sd t0, -224(s0)
    ld t0, -104(s0)
    li t1, 1
    or s2, t0, t1
    mv a0, s3
    ld a1, -224(s0)
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 8
    mv a0, s3
    mv a1, s2
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    ld t1, -104(s0)
    add s2, s3, t1
    li t0, 0
    sd t0, -216(s0)
    mv a0, s2
    ld a1, -216(s0)
    add t0, a0, a1
    ld a0, 0(t0)
    sd a0, -208(s0)
    ld t0, -208(s0)
    sd t0, -200(s0)
    li t0, 0
    sd t0, -296(s0)
    ld t0, -200(s0)
    li t1, 2
    or t0, t0, t1
    sd t0, -192(s0)
    mv a0, s2
    ld a1, -296(s0)
    ld a2, -192(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li t0, 8
    sd t0, -184(s0)
    mv a0, s2
    ld a1, -184(s0)
    ld a2, -104(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s3
    call tlsf_insert_block
    mv s2, a0
    sd s1, -352(s0)
    ld t0, -352(s0)
    beq t0, zero, .LBB_349_62
    j .LBB_349_63
.LBB_349_60:
    li s3, 0
    ld t1, -320(s0)
    or s2, s4, t1
    mv a0, s7
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    add s2, s7, s4
    li s3, 0
    mv a0, s2
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    mv s7, s3
    li t0, 0
    sd t0, -176(s0)
    li a0, 2
    mv s3, a0
    and s3, s7, s3
    mv a0, s2
    ld a1, -176(s0)
    mv a2, s3
    add t0, a0, a1
    sd a2, 0(t0)
    li s3, 8
    mv a0, s2
    mv a1, s3
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 24
    ld s2, 0(s2)
    sub s3, s4, s6
    add s2, s2, s3
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s3, 0(t0)
    addi s3, s3, 24
    sd s2, 0(s3)
    j .LBB_349_61
.LBB_349_61:
    sd s9, -384(s0)
    sd s5, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
.LBB_349_62:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 24
    ld s2, 0(s2)
    sub s3, s5, s6
    add s2, s2, s3
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s3, 0(t0)
    addi s3, s3, 24
    sd s2, 0(s3)
    j .LBB_349_61
.LBB_349_63:
    ld t0, -352(s0)
    sd t0, -376(s0)
    sd s5, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_64:
    j .LBB_349_56
.LBB_349_65:
    ld s3, -504(s0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_349_67
    j .LBB_349_68
.LBB_349_66:
    ld t0, -496(s0)
    sd t0, -376(s0)
    sd s5, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    ld t0, -136(s0)
    sd t0, -400(s0)
    ld t0, -128(s0)
    sd t0, -392(s0)
    j .LBB_349_2
.LBB_349_67:
    li s2, 0
    sd s2, -384(s0)
    sd s5, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
.LBB_349_68:
    ld s4, -512(s0)
    slt s2, s8, s4
    bne s2, zero, .LBB_349_70
    mv s2, s4
    j .LBB_349_71
.LBB_349_69:
    j .LBB_349_68
.LBB_349_70:
    mv s2, s8
    j .LBB_349_71
.LBB_349_71:
    li s4, 0
    j .LBB_349_72
.LBB_349_72:
    li s6, 8
    add s6, s4, s6
    slt s6, s2, s6
    xori s6, s6, 1
    beq s6, zero, .LBB_349_74
    j .LBB_349_73
.LBB_349_73:
    mv a0, s9
    mv a1, s4
    add t0, a0, a1
    ld a0, 0(t0)
    mv s6, a0
    mv a0, s3
    mv a1, s4
    mv a2, s6
    add t0, a0, a1
    sd a2, 0(t0)
    li s6, 8
    add s6, s4, s6
    mv s4, s6
    j .LBB_349_72
.LBB_349_74:
    j .LBB_349_75
.LBB_349_75:
    slt s6, s4, s2
    beq s6, zero, .LBB_349_77
    j .LBB_349_76
.LBB_349_76:
    mv a0, s9
    mv a1, s4
    add t0, a0, a1
    lbu a0, 0(t0)
    mv s6, a0
    mv a0, s3
    mv a1, s4
    mv a2, s6
    add t0, a0, a1
    sb a2, 0(t0)
    li s6, 1
    add s6, s4, s6
    mv s4, s6
    j .LBB_349_75
.LBB_349_77:
    li s1, 0
    mv a0, s9
    call heap_free
    mv s6, a0
    mv s6, s1
    beq s6, zero, .LBB_349_78
    j .LBB_349_79
.LBB_349_78:
    sd s3, -384(s0)
    sd s5, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    sd s2, -440(s0)
    sd s4, -432(s0)
    j .LBB_349_1
.LBB_349_79:
    sd s6, -376(s0)
    sd s5, -424(s0)
    ld t0, -328(s0)
    sd t0, -416(s0)
    ld t0, -312(s0)
    sd t0, -408(s0)
    sd s2, -400(s0)
    sd s4, -392(s0)
    j .LBB_349_2
.LBB_349_80:
    sd s2, -384(s0)
    ld t0, -488(s0)
    sd t0, -464(s0)
    ld t0, -328(s0)
    sd t0, -456(s0)
    ld t0, -312(s0)
    sd t0, -448(s0)
    ld t0, -136(s0)
    sd t0, -440(s0)
    ld t0, -128(s0)
    sd t0, -432(s0)
    j .LBB_349_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 608
    ret
.size heap_realloc, .-heap_realloc

.globl heap_verify
.type heap_verify, %function
.p2align 2
heap_verify:
    addi sp, sp, -880
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 880
.LBB_350_0:
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_350_3
    j .LBB_350_4
.LBB_350_1:
    li s1, 0
    ld a0, -256(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 880
    ret
.LBB_350_2:
    ld s1, -472(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 880
    ret
.LBB_350_3:
    li s2, 1
    sd s2, -256(s0)
    ld t0, -792(s0)
    sd t0, -328(s0)
    ld t0, -784(s0)
    sd t0, -320(s0)
    ld t0, -776(s0)
    sd t0, -312(s0)
    ld t0, -768(s0)
    sd t0, -304(s0)
    ld t0, -760(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_4:
    li s1, 0
    call get_fl_bitmap
    mv s3, a0
    mv s2, s1
    beq s2, zero, .LBB_350_6
    j .LBB_350_7
.LBB_350_5:
    j .LBB_350_4
.LBB_350_6:
    sd s3, -752(s0)
    li s9, 0
    ld t0, -784(s0)
    sd t0, -368(s0)
    ld t0, -776(s0)
    sd t0, -360(s0)
    ld t0, -768(s0)
    sd t0, -352(s0)
    ld t0, -760(s0)
    sd t0, -344(s0)
    j .LBB_350_8
.LBB_350_7:
    sd s2, -472(s0)
    ld t0, -792(s0)
    sd t0, -592(s0)
    ld t0, -784(s0)
    sd t0, -584(s0)
    ld t0, -776(s0)
    sd t0, -576(s0)
    ld t0, -768(s0)
    sd t0, -568(s0)
    ld t0, -760(s0)
    sd t0, -560(s0)
    ld t0, -336(s0)
    sd t0, -552(s0)
    ld t0, -288(s0)
    sd t0, -544(s0)
    ld t0, -280(s0)
    sd t0, -536(s0)
    ld t0, -272(s0)
    sd t0, -528(s0)
    ld t0, -264(s0)
    sd t0, -520(s0)
    j .LBB_350_2
.LBB_350_8:
    li t1, 28
    slt s2, s9, t1
    beq s2, zero, .LBB_350_10
    j .LBB_350_9
.LBB_350_9:
    li s1, 0
    mv a0, s9
    call get_sl_bitmap
    mv s8, a0
    mv s4, s1
    beq s4, zero, .LBB_350_11
    j .LBB_350_12
.LBB_350_10:
    li s1, 0
    call tlsf_seg_count
    sd a0, -744(s0)
    sd s1, -704(s0)
    ld t0, -704(s0)
    beq t0, zero, .LBB_350_50
    j .LBB_350_51
.LBB_350_11:
    li s2, 1
    sll s2, s2, s9
    ld t0, -752(s0)
    and s3, t0, s2
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    li s3, 0
    sub s5, s8, s3
    sltu s5, zero, s5
    li s3, 0
    sub s3, s2, s3
    sltiu s3, s3, 1
    and s3, s5, s3
    bne s3, zero, .LBB_350_13
    j .LBB_350_14
.LBB_350_12:
    sd s4, -472(s0)
    sd s9, -592(s0)
    ld t0, -368(s0)
    sd t0, -584(s0)
    ld t0, -360(s0)
    sd t0, -576(s0)
    ld t0, -352(s0)
    sd t0, -568(s0)
    ld t0, -344(s0)
    sd t0, -560(s0)
    ld t0, -336(s0)
    sd t0, -552(s0)
    ld t0, -288(s0)
    sd t0, -544(s0)
    ld t0, -280(s0)
    sd t0, -536(s0)
    ld t0, -272(s0)
    sd t0, -528(s0)
    ld t0, -264(s0)
    sd t0, -520(s0)
    j .LBB_350_2
.LBB_350_13:
    li s3, 0
    sd s3, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_14:
    li s3, 0
    sub s4, s8, s3
    sltiu s4, s4, 1
    li s3, 1
    sub s3, s2, s3
    sltiu s3, s3, 1
    and s3, s4, s3
    bne s3, zero, .LBB_350_16
    j .LBB_350_17
.LBB_350_15:
    j .LBB_350_14
.LBB_350_16:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_17:
    li s7, 0
    ld t0, -360(s0)
    sd t0, -456(s0)
    ld t0, -352(s0)
    sd t0, -448(s0)
    ld t0, -344(s0)
    sd t0, -440(s0)
    j .LBB_350_19
.LBB_350_18:
    j .LBB_350_17
.LBB_350_19:
    li t1, 16
    slt s2, s7, t1
    beq s2, zero, .LBB_350_21
    j .LBB_350_20
.LBB_350_20:
    li t1, 16
    mul s2, s9, t1
    add s2, s2, s7
    sd s2, -168(s0)
    li s1, 0
    ld a0, -168(s0)
    call get_bin_head
    mv s3, a0
    mv s5, s1
    beq s5, zero, .LBB_350_22
    j .LBB_350_23
.LBB_350_21:
    li s2, 1
    add s2, s9, s2
    mv s9, s2
    sd s7, -368(s0)
    ld t0, -456(s0)
    sd t0, -360(s0)
    ld t0, -448(s0)
    sd t0, -352(s0)
    ld t0, -440(s0)
    sd t0, -344(s0)
    j .LBB_350_8
.LBB_350_22:
    mv s2, s3
    li s3, 1
    sll s3, s3, s7
    and s4, s8, s3
    li s3, 0
    sub s3, s4, s3
    sltu s3, zero, s3
    li s4, 0
    sub s6, s2, s4
    sltu s6, zero, s6
    li s4, 0
    sub s4, s3, s4
    sltiu s4, s4, 1
    and s4, s6, s4
    bne s4, zero, .LBB_350_24
    j .LBB_350_25
.LBB_350_23:
    sd s5, -472(s0)
    sd s9, -592(s0)
    sd s7, -584(s0)
    ld t0, -456(s0)
    sd t0, -576(s0)
    ld t0, -448(s0)
    sd t0, -568(s0)
    ld t0, -440(s0)
    sd t0, -560(s0)
    ld t0, -336(s0)
    sd t0, -552(s0)
    ld t0, -288(s0)
    sd t0, -544(s0)
    ld t0, -280(s0)
    sd t0, -536(s0)
    ld t0, -272(s0)
    sd t0, -528(s0)
    ld t0, -264(s0)
    sd t0, -520(s0)
    j .LBB_350_2
.LBB_350_24:
    li s4, 0
    sd s4, -256(s0)
    sd s9, -328(s0)
    sd s7, -320(s0)
    ld t0, -456(s0)
    sd t0, -312(s0)
    ld t0, -448(s0)
    sd t0, -304(s0)
    ld t0, -440(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_25:
    li s4, 0
    sub s5, s2, s4
    sltiu s5, s5, 1
    li s4, 1
    sub s4, s3, s4
    sltiu s4, s4, 1
    and s4, s5, s4
    bne s4, zero, .LBB_350_27
    j .LBB_350_28
.LBB_350_26:
    j .LBB_350_25
.LBB_350_27:
    li s3, 0
    sd s3, -256(s0)
    sd s9, -328(s0)
    sd s7, -320(s0)
    ld t0, -456(s0)
    sd t0, -312(s0)
    ld t0, -448(s0)
    sd t0, -304(s0)
    ld t0, -440(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_28:
    mv s6, s2
    li s5, 0
    li s4, 0
    j .LBB_350_30
.LBB_350_29:
    j .LBB_350_28
.LBB_350_30:
    li s2, 0
    sub s2, s6, s2
    sltu s2, zero, s2
    beq s2, zero, .LBB_350_32
    j .LBB_350_31
.LBB_350_31:
    li s2, 0
    mv a0, s6
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -640(s0)
    ld t0, -640(s0)
    li t1, 1
    and s3, t0, t1
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_350_33
    j .LBB_350_34
.LBB_350_32:
    li s2, 1
    add s2, s7, s2
    mv s7, s2
    sd s6, -456(s0)
    sd s5, -448(s0)
    sd s4, -440(s0)
    j .LBB_350_19
.LBB_350_33:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    sd s7, -320(s0)
    sd s6, -312(s0)
    sd s5, -304(s0)
    sd s4, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_34:
    li s2, 16
    mv a0, s6
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sub s2, s2, s5
    sltu s2, zero, s2
    bne s2, zero, .LBB_350_36
    j .LBB_350_37
.LBB_350_35:
    j .LBB_350_34
.LBB_350_36:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    sd s7, -320(s0)
    sd s6, -312(s0)
    sd s5, -304(s0)
    sd s4, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_37:
    li a0, 15
    mv s2, a0
    ld t0, -640(s0)
    and s3, t0, s2
    li t1, 32
    slt t0, s3, t1
    sd t0, -696(s0)
    li s2, 15
    and t0, s3, s2
    sd t0, -120(s0)
    li s2, 0
    ld t0, -120(s0)
    sub s2, t0, s2
    sltu s2, zero, s2
    ld t0, -696(s0)
    or s2, t0, s2
    bne s2, zero, .LBB_350_39
    j .LBB_350_40
.LBB_350_38:
    j .LBB_350_37
.LBB_350_39:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    sd s7, -320(s0)
    sd s6, -312(s0)
    sd s5, -304(s0)
    sd s4, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_40:
    li s1, 0
    mv a0, s3
    call tlsf_mapping_bin
    mv s2, a0
    sd s1, -616(s0)
    ld t0, -616(s0)
    beq t0, zero, .LBB_350_42
    j .LBB_350_43
.LBB_350_41:
    j .LBB_350_40
.LBB_350_42:
    ld t1, -168(s0)
    sub s2, s2, t1
    sltu s2, zero, s2
    bne s2, zero, .LBB_350_44
    j .LBB_350_45
.LBB_350_43:
    ld t0, -616(s0)
    sd t0, -472(s0)
    sd s9, -592(s0)
    sd s7, -584(s0)
    sd s6, -576(s0)
    sd s5, -568(s0)
    sd s4, -560(s0)
    ld t0, -336(s0)
    sd t0, -552(s0)
    ld t0, -288(s0)
    sd t0, -544(s0)
    ld t0, -280(s0)
    sd t0, -536(s0)
    ld t0, -272(s0)
    sd t0, -528(s0)
    ld t0, -264(s0)
    sd t0, -520(s0)
    j .LBB_350_2
.LBB_350_44:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    sd s7, -320(s0)
    sd s6, -312(s0)
    sd s5, -304(s0)
    sd s4, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_45:
    sd s6, -632(s0)
    li s2, 24
    mv a0, s6
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -624(s0)
    li s2, 1
    add s3, s4, s2
    li s2, 500000
    slt s2, s2, s3
    bne s2, zero, .LBB_350_47
    j .LBB_350_48
.LBB_350_46:
    j .LBB_350_45
.LBB_350_47:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    sd s7, -320(s0)
    ld t0, -624(s0)
    sd t0, -312(s0)
    ld t0, -632(s0)
    sd t0, -304(s0)
    sd s3, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_48:
    ld s6, -624(s0)
    ld s5, -632(s0)
    mv s4, s3
    j .LBB_350_30
.LBB_350_49:
    j .LBB_350_48
.LBB_350_50:
    ld t0, -744(s0)
    sd t0, -160(s0)
    li s2, 0
    ld t0, -160(s0)
    slt s2, s2, t0
    bne s2, zero, .LBB_350_52
    j .LBB_350_53
.LBB_350_51:
    ld t0, -704(s0)
    sd t0, -472(s0)
    sd s9, -592(s0)
    ld t0, -368(s0)
    sd t0, -584(s0)
    ld t0, -360(s0)
    sd t0, -576(s0)
    ld t0, -352(s0)
    sd t0, -568(s0)
    ld t0, -344(s0)
    sd t0, -560(s0)
    ld t0, -336(s0)
    sd t0, -552(s0)
    ld t0, -288(s0)
    sd t0, -544(s0)
    ld t0, -280(s0)
    sd t0, -536(s0)
    ld t0, -272(s0)
    sd t0, -528(s0)
    ld t0, -264(s0)
    sd t0, -520(s0)
    j .LBB_350_2
.LBB_350_52:
    li s8, 0
    ld t0, -288(s0)
    sd t0, -432(s0)
    ld t0, -280(s0)
    sd t0, -424(s0)
    ld t0, -272(s0)
    sd t0, -416(s0)
    ld t0, -264(s0)
    sd t0, -408(s0)
    j .LBB_350_55
.LBB_350_53:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 0
    ld s3, 0(s2)
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_350_87
    ld t0, -400(s0)
    sd t0, -736(s0)
    ld t0, -392(s0)
    sd t0, -728(s0)
    ld t0, -384(s0)
    sd t0, -720(s0)
    ld t0, -376(s0)
    sd t0, -712(s0)
    j .LBB_350_88
.LBB_350_54:
    li s2, 1
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    j .LBB_350_1
.LBB_350_55:
    ld t1, -160(s0)
    slt s2, s8, t1
    beq s2, zero, .LBB_350_57
    j .LBB_350_56
.LBB_350_56:
    li s1, 0
    mv a0, s8
    call tlsf_seg_base
    mv s3, a0
    mv s2, s1
    beq s2, zero, .LBB_350_58
    j .LBB_350_59
.LBB_350_57:
    sd s8, -248(s0)
    ld t0, -432(s0)
    sd t0, -240(s0)
    ld t0, -424(s0)
    sd t0, -232(s0)
    ld t0, -416(s0)
    sd t0, -224(s0)
    ld t0, -408(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_54
.LBB_350_58:
    li s1, 0
    mv a0, s8
    call tlsf_seg_size
    mv s4, a0
    mv s5, s1
    beq s5, zero, .LBB_350_60
    j .LBB_350_61
.LBB_350_59:
    sd s2, -472(s0)
    sd s9, -592(s0)
    ld t0, -368(s0)
    sd t0, -584(s0)
    ld t0, -360(s0)
    sd t0, -576(s0)
    ld t0, -352(s0)
    sd t0, -568(s0)
    ld t0, -344(s0)
    sd t0, -560(s0)
    sd s8, -552(s0)
    ld t0, -432(s0)
    sd t0, -544(s0)
    ld t0, -424(s0)
    sd t0, -536(s0)
    ld t0, -416(s0)
    sd t0, -528(s0)
    ld t0, -408(s0)
    sd t0, -520(s0)
    j .LBB_350_2
.LBB_350_60:
    mv s2, s4
    li s4, 0
    sub s6, s3, s4
    sltu s6, zero, s6
    li s4, 0
    slt s4, s4, s2
    and s4, s6, s4
    bne s4, zero, .LBB_350_62
    ld t0, -432(s0)
    sd t0, -688(s0)
    ld t0, -424(s0)
    sd t0, -680(s0)
    ld t0, -416(s0)
    sd t0, -672(s0)
    ld t0, -408(s0)
    sd t0, -664(s0)
    j .LBB_350_63
.LBB_350_61:
    sd s5, -472(s0)
    sd s9, -592(s0)
    ld t0, -368(s0)
    sd t0, -584(s0)
    ld t0, -360(s0)
    sd t0, -576(s0)
    ld t0, -352(s0)
    sd t0, -568(s0)
    ld t0, -344(s0)
    sd t0, -560(s0)
    sd s8, -552(s0)
    ld t0, -432(s0)
    sd t0, -544(s0)
    ld t0, -424(s0)
    sd t0, -536(s0)
    ld t0, -416(s0)
    sd t0, -528(s0)
    ld t0, -408(s0)
    sd t0, -520(s0)
    j .LBB_350_2
.LBB_350_62:
    mv s7, s3
    add s6, s3, s2
    li s5, 0
    li s2, 0
    sd s2, -176(s0)
    li s4, 0
    j .LBB_350_64
.LBB_350_63:
    li s2, 1
    add s2, s8, s2
    mv s8, s2
    ld t0, -688(s0)
    sd t0, -432(s0)
    ld t0, -680(s0)
    sd t0, -424(s0)
    ld t0, -672(s0)
    sd t0, -416(s0)
    ld t0, -664(s0)
    sd t0, -408(s0)
    j .LBB_350_55
.LBB_350_64:
    slt s2, s7, s6
    beq s2, zero, .LBB_350_66
    j .LBB_350_65
.LBB_350_65:
    li s2, 0
    mv a0, s7
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -608(s0)
    li a0, 15
    mv s2, a0
    ld t0, -608(s0)
    and s3, t0, s2
    ld t0, -608(s0)
    li t1, 2
    and t0, t0, t1
    sd t0, -112(s0)
    li s2, 0
    ld t0, -112(s0)
    sub s2, t0, s2
    sltu s2, zero, s2
    sd s2, -152(s0)
    li s2, 0
    slt s2, s2, s5
    bne s2, zero, .LBB_350_67
    j .LBB_350_68
.LBB_350_66:
    sd s7, -688(s0)
    sd s5, -680(s0)
    ld t0, -176(s0)
    sd t0, -672(s0)
    sd s4, -664(s0)
    j .LBB_350_63
.LBB_350_67:
    li s2, 0
    ld t0, -176(s0)
    sub s2, t0, s2
    sltu s2, zero, s2
    ld t0, -152(s0)
    sub s2, t0, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_350_69
    j .LBB_350_70
.LBB_350_68:
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_350_75
    j .LBB_350_76
.LBB_350_69:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    sd s8, -248(s0)
    sd s7, -240(s0)
    sd s5, -232(s0)
    ld t0, -176(s0)
    sd t0, -224(s0)
    sd s4, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_70:
    li s2, 8
    mv a0, s7
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sub s2, s2, s5
    sltu s2, zero, s2
    bne s2, zero, .LBB_350_72
    j .LBB_350_73
.LBB_350_71:
    j .LBB_350_70
.LBB_350_72:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    sd s8, -248(s0)
    sd s7, -240(s0)
    sd s5, -232(s0)
    ld t0, -176(s0)
    sd t0, -224(s0)
    sd s4, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_73:
    j .LBB_350_68
.LBB_350_74:
    j .LBB_350_73
.LBB_350_75:
    sd s6, -512(s0)
    sd s5, -504(s0)
    ld t0, -176(s0)
    sd t0, -496(s0)
    j .LBB_350_77
.LBB_350_76:
    li t1, 32
    slt t0, s3, t1
    sd t0, -656(s0)
    li s2, 15
    and t0, s3, s2
    sd t0, -104(s0)
    li s2, 0
    ld t0, -104(s0)
    sub s2, t0, s2
    sltu s2, zero, s2
    ld t0, -656(s0)
    or s2, t0, s2
    bne s2, zero, .LBB_350_78
    j .LBB_350_79
.LBB_350_77:
    li s2, 1
    add s2, s4, s2
    sd s2, -136(s0)
    li s2, 500000
    ld t0, -136(s0)
    slt s2, s2, t0
    bne s2, zero, .LBB_350_84
    j .LBB_350_85
.LBB_350_78:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    sd s8, -248(s0)
    sd s7, -240(s0)
    sd s5, -232(s0)
    ld t0, -176(s0)
    sd t0, -224(s0)
    sd s4, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_79:
    add s2, s7, s3
    slt s2, s6, s2
    bne s2, zero, .LBB_350_81
    j .LBB_350_82
.LBB_350_80:
    j .LBB_350_79
.LBB_350_81:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    sd s8, -248(s0)
    sd s7, -240(s0)
    sd s5, -232(s0)
    ld t0, -176(s0)
    sd t0, -224(s0)
    sd s4, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_82:
    sd s3, -504(s0)
    ld t0, -608(s0)
    li t1, 1
    and s2, t0, t1
    sd s2, -496(s0)
    add s2, s7, s3
    sd s2, -512(s0)
    j .LBB_350_77
.LBB_350_83:
    j .LBB_350_82
.LBB_350_84:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    sd s8, -248(s0)
    ld t0, -512(s0)
    sd t0, -240(s0)
    ld t0, -504(s0)
    sd t0, -232(s0)
    ld t0, -496(s0)
    sd t0, -224(s0)
    ld t0, -136(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_85:
    ld s7, -512(s0)
    ld s5, -504(s0)
    ld t0, -496(s0)
    sd t0, -176(s0)
    ld s4, -136(s0)
    j .LBB_350_64
.LBB_350_86:
    j .LBB_350_85
.LBB_350_87:
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 0
    ld s8, 0(s2)
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s2, 0(t0)
    addi s2, s2, 0
    ld s2, 0(s2)
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s3, 0(t0)
    addi s3, s3, 8
    ld s3, 0(s3)
    add s7, s2, s3
    li s6, 0
    li s5, 0
    li s4, 0
    j .LBB_350_89
.LBB_350_88:
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -736(s0)
    sd t0, -208(s0)
    ld t0, -728(s0)
    sd t0, -200(s0)
    ld t0, -720(s0)
    sd t0, -192(s0)
    ld t0, -712(s0)
    sd t0, -184(s0)
    j .LBB_350_54
.LBB_350_89:
    slt s2, s8, s7
    beq s2, zero, .LBB_350_91
    j .LBB_350_90
.LBB_350_90:
    li s2, 0
    mv a0, s8
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -600(s0)
    li a0, 15
    mv s2, a0
    ld t0, -600(s0)
    and s3, t0, s2
    ld t0, -600(s0)
    li t1, 2
    and t0, t0, t1
    sd t0, -96(s0)
    li s2, 0
    ld t0, -96(s0)
    sub s2, t0, s2
    sltu s2, zero, s2
    sd s2, -144(s0)
    li s2, 0
    slt s2, s2, s6
    bne s2, zero, .LBB_350_92
    j .LBB_350_93
.LBB_350_91:
    sd s8, -736(s0)
    sd s6, -728(s0)
    sd s5, -720(s0)
    sd s4, -712(s0)
    j .LBB_350_88
.LBB_350_92:
    li s2, 0
    sub s2, s5, s2
    sltu s2, zero, s2
    ld t0, -144(s0)
    sub s2, t0, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_350_94
    j .LBB_350_95
.LBB_350_93:
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_350_100
    j .LBB_350_101
.LBB_350_94:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    sd s8, -208(s0)
    sd s6, -200(s0)
    sd s5, -192(s0)
    sd s4, -184(s0)
    j .LBB_350_1
.LBB_350_95:
    li s2, 8
    mv a0, s8
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sub s2, s2, s6
    sltu s2, zero, s2
    bne s2, zero, .LBB_350_97
    j .LBB_350_98
.LBB_350_96:
    j .LBB_350_95
.LBB_350_97:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    sd s8, -208(s0)
    sd s6, -200(s0)
    sd s5, -192(s0)
    sd s4, -184(s0)
    j .LBB_350_1
.LBB_350_98:
    j .LBB_350_93
.LBB_350_99:
    j .LBB_350_98
.LBB_350_100:
    sd s7, -488(s0)
    sd s6, -480(s0)
    sd s5, -464(s0)
    j .LBB_350_102
.LBB_350_101:
    li t1, 32
    slt t0, s3, t1
    sd t0, -648(s0)
    li s2, 15
    and t0, s3, s2
    sd t0, -88(s0)
    li s2, 0
    ld t0, -88(s0)
    sub s2, t0, s2
    sltu s2, zero, s2
    ld t0, -648(s0)
    or s2, t0, s2
    bne s2, zero, .LBB_350_103
    j .LBB_350_104
.LBB_350_102:
    li s2, 1
    add s2, s4, s2
    sd s2, -128(s0)
    li s2, 500000
    ld t0, -128(s0)
    slt s2, s2, t0
    bne s2, zero, .LBB_350_109
    j .LBB_350_110
.LBB_350_103:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    sd s8, -208(s0)
    sd s6, -200(s0)
    sd s5, -192(s0)
    sd s4, -184(s0)
    j .LBB_350_1
.LBB_350_104:
    add s2, s8, s3
    slt s2, s7, s2
    bne s2, zero, .LBB_350_106
    j .LBB_350_107
.LBB_350_105:
    j .LBB_350_104
.LBB_350_106:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    sd s8, -208(s0)
    sd s6, -200(s0)
    sd s5, -192(s0)
    sd s4, -184(s0)
    j .LBB_350_1
.LBB_350_107:
    sd s3, -480(s0)
    ld t0, -600(s0)
    li t1, 1
    and s2, t0, t1
    sd s2, -464(s0)
    add s2, s8, s3
    sd s2, -488(s0)
    j .LBB_350_102
.LBB_350_108:
    j .LBB_350_107
.LBB_350_109:
    li s2, 0
    sd s2, -256(s0)
    sd s9, -328(s0)
    ld t0, -368(s0)
    sd t0, -320(s0)
    ld t0, -360(s0)
    sd t0, -312(s0)
    ld t0, -352(s0)
    sd t0, -304(s0)
    ld t0, -344(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -488(s0)
    sd t0, -208(s0)
    ld t0, -480(s0)
    sd t0, -200(s0)
    ld t0, -464(s0)
    sd t0, -192(s0)
    ld t0, -128(s0)
    sd t0, -184(s0)
    j .LBB_350_1
.LBB_350_110:
    ld s8, -488(s0)
    ld s6, -480(s0)
    ld s5, -464(s0)
    ld s4, -128(s0)
    j .LBB_350_89
.LBB_350_111:
    j .LBB_350_110
.LBB_350_112:
    sd s2, -256(s0)
    ld t0, -792(s0)
    sd t0, -328(s0)
    ld t0, -784(s0)
    sd t0, -320(s0)
    ld t0, -776(s0)
    sd t0, -312(s0)
    ld t0, -768(s0)
    sd t0, -304(s0)
    ld t0, -760(s0)
    sd t0, -296(s0)
    ld t0, -336(s0)
    sd t0, -248(s0)
    ld t0, -288(s0)
    sd t0, -240(s0)
    ld t0, -280(s0)
    sd t0, -232(s0)
    ld t0, -272(s0)
    sd t0, -224(s0)
    ld t0, -264(s0)
    sd t0, -216(s0)
    ld t0, -400(s0)
    sd t0, -208(s0)
    ld t0, -392(s0)
    sd t0, -200(s0)
    ld t0, -384(s0)
    sd t0, -192(s0)
    ld t0, -376(s0)
    sd t0, -184(s0)
    j .LBB_350_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 880
    ret
.size heap_verify, .-heap_verify

.globl heap_destroy
.type heap_destroy, %function
.p2align 2
heap_destroy:
    addi sp, sp, -240
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 240
.LBB_351_0:
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_351_3
    j .LBB_351_4
.LBB_351_1:
    li s1, 0
    ld a0, -128(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 240
    ret
.LBB_351_2:
    mv s1, s9
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 240
    ret
.LBB_351_3:
    li s2, 0
    sd s2, -128(s0)
    ld t0, -152(s0)
    sd t0, -144(s0)
    ld t0, -112(s0)
    sd t0, -136(s0)
    j .LBB_351_1
.LBB_351_4:
    li s1, 0
    call tlsf_seg_count
    mv s4, a0
    mv s2, s1
    beq s2, zero, .LBB_351_6
    j .LBB_351_7
.LBB_351_5:
    j .LBB_351_4
.LBB_351_6:
    li s8, 0
    j .LBB_351_8
.LBB_351_7:
    mv s9, s2
    ld t0, -152(s0)
    sd t0, -96(s0)
    ld t0, -112(s0)
    sd t0, -88(s0)
    j .LBB_351_2
.LBB_351_8:
    slt s2, s8, s4
    beq s2, zero, .LBB_351_10
    j .LBB_351_9
.LBB_351_9:
    li s1, 0
    mv a0, s8
    call tlsf_seg_base
    mv s3, a0
    mv s5, s1
    beq s5, zero, .LBB_351_11
    j .LBB_351_12
.LBB_351_10:
    li s1, 0
    call tlsf_direct_count
    sd a0, -120(s0)
    sd s1, -104(s0)
    ld t0, -104(s0)
    beq t0, zero, .LBB_351_19
    j .LBB_351_20
.LBB_351_11:
    li s1, 0
    mv a0, s8
    call tlsf_seg_size
    mv s2, a0
    mv s6, s1
    beq s6, zero, .LBB_351_13
    j .LBB_351_14
.LBB_351_12:
    mv s9, s5
    sd s8, -96(s0)
    ld t0, -112(s0)
    sd t0, -88(s0)
    j .LBB_351_2
.LBB_351_13:
    li s5, 0
    sub s7, s3, s5
    sltu s7, zero, s7
    li s5, 0
    slt s5, s5, s2
    and s5, s7, s5
    bne s5, zero, .LBB_351_15
    j .LBB_351_16
.LBB_351_14:
    mv s9, s6
    sd s8, -96(s0)
    ld t0, -112(s0)
    sd t0, -88(s0)
    j .LBB_351_2
.LBB_351_15:
    li s1, 0
    mv a0, s3
    mv a1, s2
    call page_free
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_351_17
    j .LBB_351_18
.LBB_351_16:
    li s3, 1
    add s3, s8, s3
    mv s8, s3
    j .LBB_351_8
.LBB_351_17:
    j .LBB_351_16
.LBB_351_18:
    mv s9, s2
    sd s8, -96(s0)
    ld t0, -112(s0)
    sd t0, -88(s0)
    j .LBB_351_2
.LBB_351_19:
    ld s7, -120(s0)
    li s6, 0
    j .LBB_351_21
.LBB_351_20:
    ld s9, -104(s0)
    sd s8, -96(s0)
    ld t0, -112(s0)
    sd t0, -88(s0)
    j .LBB_351_2
.LBB_351_21:
    slt s2, s6, s7
    beq s2, zero, .LBB_351_23
    j .LBB_351_22
.LBB_351_22:
    li s2, 36624
    li s3, 16
    mul s3, s6, s3
    add s2, s2, s3
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s3, 0(t0)
    mv a0, s3
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s5, a0
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s3, 8
    add s2, s2, s3
    mv a0, s4
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s4, a0
    li s2, 0
    sub s3, s5, s2
    sltu s3, zero, s3
    li s2, 0
    slt s2, s2, s4
    and s2, s3, s2
    bne s2, zero, .LBB_351_24
    j .LBB_351_25
.LBB_351_23:
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_351_28
    j .LBB_351_29
.LBB_351_24:
    li s1, 0
    mv a0, s5
    mv a1, s4
    call vm_free
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_351_26
    j .LBB_351_27
.LBB_351_25:
    li s3, 1
    add s3, s6, s3
    mv s6, s3
    j .LBB_351_21
.LBB_351_26:
    j .LBB_351_25
.LBB_351_27:
    mv s9, s2
    sd s8, -96(s0)
    sd s6, -88(s0)
    j .LBB_351_2
.LBB_351_28:
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    ld s4, 0(t0)
    la t0, _vir_globals
    li t2, 32
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 16
    mul s2, s3, s2
    li s1, 0
    mv a0, s4
    mv a1, s2
    call page_free
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_351_30
    j .LBB_351_31
.LBB_351_29:
    li s2, 0
    mv t1, s2
    la t0, _vir_globals
    li t2, 24
    add t0, t0, t2
    sd t1, 0(t0)
    li s2, 0
    mv t1, s2
    la t0, _vir_globals
    li t2, 32
    add t0, t0, t2
    sd t1, 0(t0)
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    ld s4, 0(t0)
    li s2, 65536
    li s1, 0
    mv a0, s4
    mv a1, s2
    call page_free
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_351_32
    j .LBB_351_33
.LBB_351_30:
    j .LBB_351_29
.LBB_351_31:
    mv s9, s3
    sd s8, -96(s0)
    sd s6, -88(s0)
    j .LBB_351_2
.LBB_351_32:
    li s3, 0
    mv t1, s3
    la t0, _vir_globals
    li t2, 16
    add t0, t0, t2
    sd t1, 0(t0)
    li s3, 0
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s4, 0(t0)
    addi s4, s4, 0
    sd s3, 0(s4)
    li s3, 0
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s4, 0(t0)
    addi s4, s4, 8
    sd s3, 0(s4)
    li s3, 0
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s4, 0(t0)
    addi s4, s4, 24
    sd s3, 0(s4)
    li s3, 0
    la t0, _vir_globals
    li t2, 8
    add t0, t0, t2
    ld s4, 0(t0)
    addi s4, s4, 32
    sd s3, 0(s4)
    li s3, 0
    mv t1, s3
    la t0, _vir_globals
    li t2, 48
    add t0, t0, t2
    sd t1, 0(t0)
    li s3, 1
    sd s3, -128(s0)
    sd s8, -144(s0)
    sd s6, -136(s0)
    j .LBB_351_1
.LBB_351_33:
    mv s9, s2
    sd s8, -96(s0)
    sd s6, -88(s0)
    j .LBB_351_2
.LBB_351_34:
    sd s2, -128(s0)
    ld t0, -152(s0)
    sd t0, -144(s0)
    ld t0, -112(s0)
    sd t0, -136(s0)
    j .LBB_351_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 240
    ret
.size heap_destroy, .-heap_destroy

.globl vir_alloc
.type vir_alloc, %function
.p2align 2
vir_alloc:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_353_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 48
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_353_3
    j .LBB_353_4
.LBB_353_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_353_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_353_3:
    li s5, 4
    li t0, 1048576
    mul s5, t0, s5
    li s1, 0
    mv a0, s5
    call heap_init
    mv s5, a0
    mv s8, s1
    beq s8, zero, .LBB_353_5
    j .LBB_353_6
.LBB_353_4:
    li s1, 0
    mv a0, s4
    call heap_alloc
    mv s6, a0
    mv s5, s1
    beq s5, zero, .LBB_353_7
    j .LBB_353_8
.LBB_353_5:
    li s7, 1
    mv t1, s7
    la t0, _vir_globals
    li t2, 48
    add t0, t0, t2
    sd t1, 0(t0)
    j .LBB_353_4
.LBB_353_6:
    mv s2, s8
    j .LBB_353_2
.LBB_353_7:
    mv s3, s6
    j .LBB_353_1
.LBB_353_8:
    mv s2, s5
    j .LBB_353_2
.LBB_353_9:
    j .LBB_353_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size vir_alloc, .-vir_alloc

.globl vir_free
.type vir_free, %function
.p2align 2
vir_free:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_354_0:
    mv s3, a0
    li s4, 0
    li s2, 0
    li s1, 0
    mv a0, s3
    call heap_free
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_354_3
    j .LBB_354_4
.LBB_354_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_354_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_354_3:
    j .LBB_354_1
.LBB_354_4:
    mv s2, s3
    j .LBB_354_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size vir_free, .-vir_free

.globl vir_realloc
.type vir_realloc, %function
.p2align 2
vir_realloc:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_355_0:
    mv s5, a0
    mv s4, a1
    li s2, 0
    li s2, 0
    la t0, _vir_globals
    li t2, 48
    add t0, t0, t2
    ld s3, 0(t0)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_355_3
    j .LBB_355_4
.LBB_355_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_355_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_355_3:
    li s6, 4
    li t0, 1048576
    mul s6, t0, s6
    li s1, 0
    mv a0, s6
    call heap_init
    mv s6, a0
    mv s9, s1
    beq s9, zero, .LBB_355_5
    j .LBB_355_6
.LBB_355_4:
    li s1, 0
    mv a0, s5
    mv a1, s4
    call heap_realloc
    mv s7, a0
    mv s6, s1
    beq s6, zero, .LBB_355_7
    j .LBB_355_8
.LBB_355_5:
    li s8, 1
    mv t1, s8
    la t0, _vir_globals
    li t2, 48
    add t0, t0, t2
    sd t1, 0(t0)
    j .LBB_355_4
.LBB_355_6:
    mv s2, s9
    j .LBB_355_2
.LBB_355_7:
    mv s3, s7
    j .LBB_355_1
.LBB_355_8:
    mv s2, s6
    j .LBB_355_2
.LBB_355_9:
    j .LBB_355_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size vir_realloc, .-vir_realloc

.globl alloc
.type alloc, %function
.p2align 2
alloc:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_356_0:
    mv s3, a0
    li s2, 0
    li s2, 0
    li s1, 0
    mv a0, s3
    call vir_alloc
    mv s5, a0
    mv s4, s1
    beq s4, zero, .LBB_356_3
    j .LBB_356_4
.LBB_356_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_356_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_356_3:
    mv s3, s5
    j .LBB_356_1
.LBB_356_4:
    mv s2, s4
    j .LBB_356_2
.LBB_356_5:
    j .LBB_356_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size alloc, .-alloc

.globl free
.type free, %function
.p2align 2
free:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_357_0:
    mv s3, a0
    li s4, 0
    li s2, 0
    li s1, 0
    mv a0, s3
    call vir_free
    mv s2, a0
    mv s3, s1
    beq s3, zero, .LBB_357_3
    j .LBB_357_4
.LBB_357_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_357_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_357_3:
    j .LBB_357_1
.LBB_357_4:
    mv s2, s3
    j .LBB_357_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size free, .-free

.globl realloc
.type realloc, %function
.p2align 2
realloc:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_358_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li s1, 0
    mv a0, s4
    mv a1, s3
    call vir_realloc
    mv s5, a0
    mv s4, s1
    beq s4, zero, .LBB_358_3
    j .LBB_358_4
.LBB_358_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_358_2:
    mv s1, s2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_358_3:
    mv s3, s5
    j .LBB_358_1
.LBB_358_4:
    mv s2, s4
    j .LBB_358_2
.LBB_358_5:
    j .LBB_358_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size realloc, .-realloc

.globl alloc_zeroed
.type alloc_zeroed, %function
.p2align 2
alloc_zeroed:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_359_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    li s1, 0
    mv a0, s4
    call vir_alloc
    mv s2, a0
    mv s7, s1
    beq s7, zero, .LBB_359_3
    j .LBB_359_4
.LBB_359_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_359_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_359_3:
    li s8, 0
    sub s8, s2, s8
    sltu s8, zero, s8
    bne s8, zero, .LBB_359_5
    j .LBB_359_6
.LBB_359_4:
    mv s6, s7
    j .LBB_359_2
.LBB_359_5:
    li s6, 0
    j .LBB_359_7
.LBB_359_6:
    mv s3, s2
    j .LBB_359_1
.LBB_359_7:
    slt s7, s6, s4
    beq s7, zero, .LBB_359_9
    j .LBB_359_8
.LBB_359_8:
    li s7, 0
    mv a0, s2
    mv a1, s6
    mv a2, s7
    add t0, a0, a1
    sb a2, 0(t0)
    li s7, 1
    add s7, s6, s7
    mv s6, s7
    j .LBB_359_7
.LBB_359_9:
    mv s5, s6
    j .LBB_359_6
.LBB_359_10:
    j .LBB_359_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size alloc_zeroed, .-alloc_zeroed

.globl rt_promote_graph
.type rt_promote_graph, %function
.p2align 2
rt_promote_graph:
    addi sp, sp, -288
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 288
.LBB_360_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    li s2, 0
    li s2, 0
    li s2, 65536
    slt s2, s9, s2
    bne s2, zero, .LBB_360_3
    j .LBB_360_4
.LBB_360_1:
    li s1, 0
    ld a0, -112(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 288
    ret
.LBB_360_2:
    ld s1, -192(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 288
    ret
.LBB_360_3:
    sd s9, -112(s0)
    ld t0, -184(s0)
    sd t0, -152(s0)
    ld t0, -176(s0)
    sd t0, -144(s0)
    ld t0, -160(s0)
    sd t0, -136(s0)
    ld t0, -168(s0)
    sd t0, -128(s0)
    j .LBB_360_1
.LBB_360_4:
    li s2, 0
    slt s3, s2, s8
    xori s3, s3, 1
    slt s2, s8, s7
    xori s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_360_6
    j .LBB_360_7
.LBB_360_5:
    j .LBB_360_4
.LBB_360_6:
    sd s9, -112(s0)
    ld t0, -184(s0)
    sd t0, -152(s0)
    ld t0, -176(s0)
    sd t0, -144(s0)
    ld t0, -160(s0)
    sd t0, -136(s0)
    ld t0, -168(s0)
    sd t0, -128(s0)
    j .LBB_360_1
.LBB_360_7:
    slt s3, s9, s8
    slt s2, s9, s7
    xori s2, s2, 1
    or s2, s3, s2
    bne s2, zero, .LBB_360_9
    j .LBB_360_10
.LBB_360_8:
    j .LBB_360_7
.LBB_360_9:
    sd s9, -112(s0)
    ld t0, -184(s0)
    sd t0, -152(s0)
    ld t0, -176(s0)
    sd t0, -144(s0)
    ld t0, -160(s0)
    sd t0, -136(s0)
    ld t0, -168(s0)
    sd t0, -128(s0)
    j .LBB_360_1
.LBB_360_10:
    li s2, 16
    sub s2, s9, s2
    sd s2, -96(s0)
    li s2, 8
    ld a0, -96(s0)
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s4, a0
    li s3, 0
    li s2, 1
    sub s2, s3, s2
    sub s2, s4, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_360_12
    j .LBB_360_13
.LBB_360_11:
    j .LBB_360_10
.LBB_360_12:
    li s2, 0
    ld a0, -96(s0)
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    sd s2, -112(s0)
    ld t0, -184(s0)
    sd t0, -152(s0)
    ld t0, -176(s0)
    sd t0, -144(s0)
    ld t0, -160(s0)
    sd t0, -136(s0)
    ld t0, -168(s0)
    sd t0, -128(s0)
    j .LBB_360_1
.LBB_360_13:
    li s2, 0
    ld a0, -96(s0)
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s5, a0
    li s2, 0
    li s2, 16
    slt s2, s5, s2
    xori s2, s2, 1
    li s3, 67108864
    slt s3, s3, s5
    xori s3, s3, 1
    and s4, s2, s3
    li s2, 15
    and s3, s5, s2
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    and s2, s4, s2
    bne s2, zero, .LBB_360_15
    j .LBB_360_16
.LBB_360_14:
    j .LBB_360_13
.LBB_360_15:
    li s2, 16
    sub s6, s5, s2
    j .LBB_360_17
.LBB_360_16:
    li s2, 0
    mv a0, s9
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s4, a0
    li s2, 0
    slt s2, s4, s2
    xori s2, s2, 1
    li s3, 8388608
    slt s3, s4, s3
    and s2, s2, s3
    bne s2, zero, .LBB_360_18
    j .LBB_360_19
.LBB_360_17:
    li s2, 80
    mv a0, s8
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s3, a0
    li s2, 0
    slt s2, s2, s3
    xori s2, s2, 1
    bne s2, zero, .LBB_360_21
    j .LBB_360_22
.LBB_360_18:
    li s2, 16
    li s5, 8
    mul s4, s4, s5
    add s4, s2, s4
    li s2, 15
    add s4, s4, s2
    li s2, 0
    li s5, 16
    sub s2, s2, s5
    and s2, s4, s2
    mv s6, s2
    j .LBB_360_20
.LBB_360_19:
    li s2, 32
    mv s6, s2
    j .LBB_360_20
.LBB_360_20:
    j .LBB_360_17
.LBB_360_21:
    li s2, 24
    mv a0, s8
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    mv s3, s2
    j .LBB_360_22
.LBB_360_22:
    li s2, 16
    add s2, s6, s2
    sub s5, s3, s2
    li s4, 0
    li s3, 16
    sub s3, s4, s3
    and s5, s5, s3
    li s3, 80
    mv a0, s8
    mv a1, s3
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    li s3, 0
    mv a0, s5
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s3, 8
    li s2, 1
    mv a0, s5
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 16
    add s2, s5, s2
    sd s2, -88(s0)
    li s2, 32
    slt s2, s6, s2
    xori s2, s2, 1
    bne s2, zero, .LBB_360_23
    j .LBB_360_24
.LBB_360_23:
    ld a0, -88(s0)
    mv a1, s9
    mv a2, s6
    mv s2, a0
    ld t0, -160(s0)
    sd t0, -120(s0)
    j .LBB_360_25
.LBB_360_24:
    li s4, 0
    j .LBB_360_26
.LBB_360_25:
    li t0, 8
    sd t0, -104(s0)
    li s2, 0
    li s3, 1
    sub s2, s2, s3
    ld a0, -96(s0)
    ld a1, -104(s0)
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 0
    ld a0, -96(s0)
    mv a1, s2
    ld a2, -88(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    li s3, 0
    j .LBB_360_29
.LBB_360_26:
    slt s2, s4, s6
    beq s2, zero, .LBB_360_28
    j .LBB_360_27
.LBB_360_27:
    mv a0, s9
    mv a1, s4
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    ld a0, -88(s0)
    mv a1, s4
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 8
    add s2, s4, s2
    mv s4, s2
    j .LBB_360_26
.LBB_360_28:
    sd s4, -120(s0)
    j .LBB_360_25
.LBB_360_29:
    slt s2, s3, s6
    beq s2, zero, .LBB_360_31
    j .LBB_360_30
.LBB_360_30:
    ld a0, -88(s0)
    mv a1, s3
    add t0, a0, a1
    ld a0, 0(t0)
    mv s4, a0
    li s2, 65536
    slt s9, s4, s2
    xori s9, s9, 1
    slt s2, s4, s8
    xori s2, s2, 1
    and s9, s9, s2
    slt s2, s4, s7
    and s2, s9, s2
    bne s2, zero, .LBB_360_32
    j .LBB_360_33
.LBB_360_31:
    ld t0, -88(s0)
    sd t0, -112(s0)
    sd s6, -152(s0)
    sd s5, -144(s0)
    ld t0, -120(s0)
    sd t0, -136(s0)
    sd s3, -128(s0)
    j .LBB_360_1
.LBB_360_32:
    li s1, 0
    mv a0, s4
    mv a1, s8
    mv a2, s7
    call rt_promote_graph
    mv s9, a0
    mv s2, s1
    beq s2, zero, .LBB_360_34
    j .LBB_360_35
.LBB_360_33:
    li s4, 8
    add s4, s3, s4
    mv s3, s4
    j .LBB_360_29
.LBB_360_34:
    ld a0, -88(s0)
    mv a1, s3
    mv a2, s9
    add t0, a0, a1
    sd a2, 0(t0)
    j .LBB_360_33
.LBB_360_35:
    sd s2, -192(s0)
    j .LBB_360_2
.LBB_360_36:
    sd s2, -112(s0)
    ld t0, -184(s0)
    sd t0, -152(s0)
    ld t0, -176(s0)
    sd t0, -144(s0)
    ld t0, -160(s0)
    sd t0, -136(s0)
    ld t0, -168(s0)
    sd t0, -128(s0)
    j .LBB_360_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 288
    ret
.size rt_promote_graph, .-rt_promote_graph

.globl q80RequiredRowBytes
.type q80RequiredRowBytes, %function
.p2align 2
q80RequiredRowBytes:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_401_0:
    mv s4, a0
    li s2, 0
    li s2, 0
    li s2, 0
    slt s2, s2, s4
    xori s2, s2, 1
    li s3, 1
    bne s2, zero, .LBB_401_12
    j .LBB_401_3
.LBB_401_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_401_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_401_3:
    li t1, 32
    rem s6, s4, t1
    li s5, 0
    sub s7, s6, s5
    sltu s7, zero, s7
    j .LBB_401_4
.LBB_401_4:
    bne s7, zero, .LBB_401_5
    j .LBB_401_6
.LBB_401_5:
    li s5, 0
    mv s2, s5
    j .LBB_401_1
.LBB_401_6:
    li t1, 32
    div s6, s4, t1
    li s5, 230584300921369395
    slt s5, s5, s6
    bne s5, zero, .LBB_401_8
    j .LBB_401_9
.LBB_401_7:
    j .LBB_401_6
.LBB_401_8:
    li s5, 0
    mv s2, s5
    j .LBB_401_1
.LBB_401_9:
    li t1, 40
    mul s5, s6, t1
    mv s2, s5
    j .LBB_401_1
.LBB_401_10:
    j .LBB_401_9
.LBB_401_11:
    mv s2, s5
    j .LBB_401_1
.LBB_401_12:
    mv s7, s3
    j .LBB_401_4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size q80RequiredRowBytes, .-q80RequiredRowBytes

.globl q80ValidateView
.type q80ValidateView, %function
.p2align 2
q80ValidateView:
    addi sp, sp, -400
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 400
.LBB_402_0:
    mv s9, a0
    li s2, 0
    li s2, 0
    addi s2, s9, 0
    ld s3, 0(s2)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_402_3
    j .LBB_402_4
.LBB_402_1:
    li s1, 0
    mv a0, s8
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 400
    ret
.LBB_402_2:
    ld s1, -288(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 400
    ret
.LBB_402_3:
    li s8, 1
    ld t0, -240(s0)
    sd t0, -184(s0)
    ld t0, -232(s0)
    sd t0, -176(s0)
    ld t0, -224(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_4:
    addi s2, s9, 96
    ld s3, 0(s2)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_402_6
    j .LBB_402_7
.LBB_402_5:
    j .LBB_402_4
.LBB_402_6:
    li s8, 2
    ld t0, -240(s0)
    sd t0, -184(s0)
    ld t0, -232(s0)
    sd t0, -176(s0)
    ld t0, -224(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_7:
    addi s2, s9, 96
    ld s3, 0(s2)
    li s2, 0
    mv a0, s3
    mv a1, s2
    add t0, a0, a1
    ld a0, 0(t0)
    mv s2, a0
    addi s3, s9, 104
    ld s3, 0(s3)
    sub s2, s2, s3
    sltu s2, zero, s2
    bne s2, zero, .LBB_402_9
    j .LBB_402_10
.LBB_402_8:
    j .LBB_402_7
.LBB_402_9:
    li s8, 3
    ld t0, -240(s0)
    sd t0, -184(s0)
    ld t0, -232(s0)
    sd t0, -176(s0)
    ld t0, -224(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_10:
    addi s2, s9, 32
    ld s2, 0(s2)
    li t1, 80
    sub s2, s2, t1
    sltu s2, zero, s2
    bne s2, zero, .LBB_402_12
    j .LBB_402_13
.LBB_402_11:
    j .LBB_402_10
.LBB_402_12:
    li s8, 4
    ld t0, -240(s0)
    sd t0, -184(s0)
    ld t0, -232(s0)
    sd t0, -176(s0)
    ld t0, -224(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_13:
    addi s2, s9, 80
    ld s3, 0(s2)
    li s2, 0
    sub s2, s3, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_402_15
    j .LBB_402_16
.LBB_402_14:
    j .LBB_402_13
.LBB_402_15:
    li s8, 5
    ld t0, -240(s0)
    sd t0, -184(s0)
    ld t0, -232(s0)
    sd t0, -176(s0)
    ld t0, -224(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_16:
    addi s2, s9, 88
    ld s2, 0(s2)
    li t1, 0
    sub s2, s2, t1
    sltu s2, zero, s2
    bne s2, zero, .LBB_402_18
    j .LBB_402_19
.LBB_402_17:
    j .LBB_402_16
.LBB_402_18:
    li s8, 17
    ld t0, -240(s0)
    sd t0, -184(s0)
    ld t0, -232(s0)
    sd t0, -176(s0)
    ld t0, -224(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_19:
    addi s2, s9, 40
    ld s3, 0(s2)
    li s2, 2
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_402_21
    j .LBB_402_22
.LBB_402_20:
    j .LBB_402_19
.LBB_402_21:
    li s8, 6
    ld t0, -240(s0)
    sd t0, -184(s0)
    ld t0, -232(s0)
    sd t0, -176(s0)
    ld t0, -224(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_22:
    addi s2, s9, 48
    ld s3, 0(s2)
    li s2, 0
    slt s2, s2, s3
    xori s2, s2, 1
    li t0, 1
    sd t0, -296(s0)
    bne s2, zero, .LBB_402_79
    j .LBB_402_24
.LBB_402_23:
    j .LBB_402_22
.LBB_402_24:
    addi s2, s9, 56
    ld s3, 0(s2)
    li s2, 0
    slt s2, s2, s3
    xori s2, s2, 1
    sd s2, -168(s0)
    j .LBB_402_25
.LBB_402_25:
    li t0, 1
    sd t0, -280(s0)
    ld t0, -168(s0)
    bne t0, zero, .LBB_402_80
    j .LBB_402_26
.LBB_402_26:
    addi s2, s9, 56
    ld s2, 0(s2)
    li t1, 32
    rem s3, s2, t1
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    sd s2, -160(s0)
    j .LBB_402_27
.LBB_402_27:
    ld t0, -160(s0)
    bne t0, zero, .LBB_402_28
    j .LBB_402_29
.LBB_402_28:
    li s8, 7
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -224(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_29:
    addi s2, s9, 8
    ld s3, 0(s2)
    li s2, 0
    slt s2, s2, s3
    xori s2, s2, 1
    li t0, 1
    sd t0, -272(s0)
    bne s2, zero, .LBB_402_81
    j .LBB_402_31
.LBB_402_30:
    j .LBB_402_29
.LBB_402_31:
    addi s2, s9, 24
    ld s3, 0(s2)
    li s2, 0
    slt s2, s2, s3
    xori s2, s2, 1
    sd s2, -152(s0)
    j .LBB_402_32
.LBB_402_32:
    ld t0, -152(s0)
    bne t0, zero, .LBB_402_33
    j .LBB_402_34
.LBB_402_33:
    li s8, 9
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_34:
    addi s2, s9, 16
    ld s3, 0(s2)
    li s2, 0
    slt s2, s3, s2
    li t0, 1
    sd t0, -264(s0)
    bne s2, zero, .LBB_402_82
    j .LBB_402_36
.LBB_402_35:
    j .LBB_402_34
.LBB_402_36:
    addi s2, s9, 16
    ld s2, 0(s2)
    addi s3, s9, 8
    ld s3, 0(s3)
    slt s2, s3, s2
    sd s2, -144(s0)
    j .LBB_402_37
.LBB_402_37:
    ld t0, -144(s0)
    bne t0, zero, .LBB_402_38
    j .LBB_402_39
.LBB_402_38:
    li s8, 8
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_39:
    addi s2, s9, 24
    ld s4, 0(s2)
    addi s2, s9, 8
    ld s3, 0(s2)
    addi s2, s9, 16
    ld s2, 0(s2)
    sub s2, s3, s2
    slt s2, s2, s4
    bne s2, zero, .LBB_402_41
    j .LBB_402_42
.LBB_402_40:
    j .LBB_402_39
.LBB_402_41:
    li s8, 9
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_42:
    addi s2, s9, 72
    ld s2, 0(s2)
    li t1, 8
    slt s2, s2, t1
    li t0, 1
    sd t0, -256(s0)
    bne s2, zero, .LBB_402_83
    j .LBB_402_44
.LBB_402_43:
    j .LBB_402_42
.LBB_402_44:
    addi s2, s9, 72
    ld s4, 0(s2)
    addi s2, s9, 72
    ld s2, 0(s2)
    li s3, 1
    sub s2, s2, s3
    and s3, s4, s2
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    sd s2, -128(s0)
    j .LBB_402_45
.LBB_402_45:
    ld t0, -128(s0)
    bne t0, zero, .LBB_402_46
    j .LBB_402_47
.LBB_402_46:
    li s8, 11
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -128(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_47:
    addi s2, s9, 0
    ld s2, 0(s2)
    mv s5, s2
    li s2, 0
    slt s2, s5, s2
    li t0, 1
    sd t0, -304(s0)
    bne s2, zero, .LBB_402_84
    j .LBB_402_49
.LBB_402_48:
    j .LBB_402_47
.LBB_402_49:
    addi s2, s9, 16
    ld s2, 0(s2)
    li s3, 9223372036854775807
    sub s3, s3, s5
    slt s2, s3, s2
    sd s2, -136(s0)
    j .LBB_402_50
.LBB_402_50:
    ld t0, -136(s0)
    bne t0, zero, .LBB_402_51
    j .LBB_402_52
.LBB_402_51:
    li s8, 12
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -128(s0)
    sd t0, -88(s0)
    ld s7, -136(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_52:
    addi s2, s9, 16
    ld s2, 0(s2)
    add s2, s5, s2
    mv s4, s2
    addi s2, s9, 24
    ld s2, 0(s2)
    li s3, 9223372036854775807
    sub s3, s3, s4
    slt s2, s3, s2
    bne s2, zero, .LBB_402_54
    j .LBB_402_55
.LBB_402_53:
    j .LBB_402_52
.LBB_402_54:
    li s8, 12
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -128(s0)
    sd t0, -88(s0)
    ld s7, -136(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_55:
    addi s2, s9, 72
    ld s2, 0(s2)
    rem s2, s5, s2
    addi s3, s9, 16
    ld s4, 0(s3)
    addi s3, s9, 72
    ld s3, 0(s3)
    rem s3, s4, s3
    add s3, s2, s3
    addi s2, s9, 72
    ld s2, 0(s2)
    rem s3, s3, s2
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    bne s2, zero, .LBB_402_57
    j .LBB_402_58
.LBB_402_56:
    j .LBB_402_55
.LBB_402_57:
    li s8, 11
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -128(s0)
    sd t0, -88(s0)
    ld s7, -136(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_58:
    addi s2, s9, 56
    ld s2, 0(s2)
    li s1, 0
    mv a0, s2
    call q80RequiredRowBytes
    mv s4, a0
    mv s3, s1
    beq s3, zero, .LBB_402_60
    j .LBB_402_61
.LBB_402_59:
    j .LBB_402_58
.LBB_402_60:
    li s2, 0
    sub s2, s4, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_402_62
    j .LBB_402_63
.LBB_402_61:
    sd s3, -288(s0)
    j .LBB_402_2
.LBB_402_62:
    li s8, 12
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -128(s0)
    sd t0, -88(s0)
    ld s7, -136(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_63:
    addi s2, s9, 64
    ld s2, 0(s2)
    slt s2, s2, s4
    li t0, 1
    sd t0, -248(s0)
    bne s2, zero, .LBB_402_85
    j .LBB_402_65
.LBB_402_64:
    j .LBB_402_63
.LBB_402_65:
    addi s2, s9, 64
    ld s2, 0(s2)
    li t1, 40
    rem s3, s2, t1
    li s2, 0
    sub s2, s3, s2
    sltu s2, zero, s2
    sd s2, -120(s0)
    j .LBB_402_66
.LBB_402_66:
    ld t0, -120(s0)
    bne t0, zero, .LBB_402_67
    j .LBB_402_68
.LBB_402_67:
    li s8, 10
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -128(s0)
    sd t0, -88(s0)
    ld s7, -136(s0)
    ld s6, -120(s0)
    j .LBB_402_1
.LBB_402_68:
    addi s2, s9, 24
    ld s2, 0(s2)
    slt s2, s2, s4
    bne s2, zero, .LBB_402_70
    j .LBB_402_71
.LBB_402_69:
    j .LBB_402_68
.LBB_402_70:
    li s8, 9
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -128(s0)
    sd t0, -88(s0)
    ld s7, -136(s0)
    ld s6, -120(s0)
    j .LBB_402_1
.LBB_402_71:
    addi s2, s9, 48
    ld s3, 0(s2)
    li s2, 1
    slt s2, s2, s3
    bne s2, zero, .LBB_402_73
    j .LBB_402_74
.LBB_402_72:
    j .LBB_402_71
.LBB_402_73:
    addi s2, s9, 48
    ld s2, 0(s2)
    li s3, 1
    sub s2, s2, s3
    sd s2, -96(s0)
    addi s2, s9, 24
    ld s2, 0(s2)
    sub s3, s2, s4
    addi s2, s9, 64
    ld s2, 0(s2)
    div s2, s3, s2
    ld t0, -96(s0)
    slt s2, s2, t0
    bne s2, zero, .LBB_402_75
    j .LBB_402_76
.LBB_402_74:
    li s8, 0
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -128(s0)
    sd t0, -88(s0)
    ld s7, -136(s0)
    ld s6, -120(s0)
    j .LBB_402_1
.LBB_402_75:
    li s8, 9
    ld t0, -168(s0)
    sd t0, -184(s0)
    ld t0, -160(s0)
    sd t0, -176(s0)
    ld t0, -152(s0)
    sd t0, -112(s0)
    ld t0, -144(s0)
    sd t0, -104(s0)
    ld t0, -128(s0)
    sd t0, -88(s0)
    ld s7, -136(s0)
    ld s6, -120(s0)
    j .LBB_402_1
.LBB_402_76:
    j .LBB_402_74
.LBB_402_77:
    j .LBB_402_76
.LBB_402_78:
    mv s8, s2
    ld t0, -240(s0)
    sd t0, -184(s0)
    ld t0, -232(s0)
    sd t0, -176(s0)
    ld t0, -224(s0)
    sd t0, -112(s0)
    ld t0, -216(s0)
    sd t0, -104(s0)
    ld t0, -208(s0)
    sd t0, -88(s0)
    ld s7, -200(s0)
    ld s6, -192(s0)
    j .LBB_402_1
.LBB_402_79:
    ld t0, -296(s0)
    sd t0, -168(s0)
    j .LBB_402_25
.LBB_402_80:
    ld t0, -280(s0)
    sd t0, -160(s0)
    j .LBB_402_27
.LBB_402_81:
    ld t0, -272(s0)
    sd t0, -152(s0)
    j .LBB_402_32
.LBB_402_82:
    ld t0, -264(s0)
    sd t0, -144(s0)
    j .LBB_402_37
.LBB_402_83:
    ld t0, -256(s0)
    sd t0, -128(s0)
    j .LBB_402_45
.LBB_402_84:
    ld t0, -304(s0)
    sd t0, -136(s0)
    j .LBB_402_50
.LBB_402_85:
    ld t0, -248(s0)
    sd t0, -120(s0)
    j .LBB_402_66
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 400
    ret
.size q80ValidateView, .-q80ValidateView

.globl q80CreateView
.type q80CreateView, %function
.p2align 2
q80CreateView:
    addi sp, sp, -208
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 208
.LBB_403_0:
    sd a0, -104(s0)
    sd a1, -96(s0)
    sd a2, -88(s0)
    mv s9, a3
    sd a4, -120(s0)
    sd a5, -112(s0)
    mv s8, a6
    mv s7, a7
    ld s6, 0(s0)
    ld s5, 8(s0)
    ld s4, 16(s0)
    ld s3, 24(s0)
    li s2, 0
    li s2, 0
    li a0, 112
    call rt_alloc
    mv s2, a0
    mv a0, s2
    li a1, 0
    ld a2, -104(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 8
    ld a2, -96(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 16
    ld a2, -88(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 24
    mv a2, s9
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 32
    li a2, 80
    add t0, a0, a1
    sd a2, 0(t0)
    li s9, 2
    mv a0, s2
    li a1, 40
    mv a2, s9
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 48
    ld a2, -120(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 56
    ld a2, -112(s0)
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 64
    mv a2, s8
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 72
    mv a2, s7
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 80
    mv a2, s6
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 88
    mv a2, s5
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 96
    mv a2, s4
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s2
    li a1, 104
    mv a2, s3
    add t0, a0, a1
    sd a2, 0(t0)
    mv s7, s2
    li s1, 0
    mv a0, s7
    call q80ValidateView
    mv s4, a0
    mv s6, s1
    beq s6, zero, .LBB_403_3
    j .LBB_403_4
.LBB_403_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_403_2:
    mv s1, s5
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.LBB_403_3:
    li t1, 0
    sub s3, s4, t1
    sltu s3, zero, s3
    bne s3, zero, .LBB_403_5
    j .LBB_403_6
.LBB_403_4:
    mv s5, s6
    j .LBB_403_2
.LBB_403_5:
    mv s5, s4
    j .LBB_403_2
.LBB_403_6:
    mv s2, s7
    j .LBB_403_1
.LBB_403_7:
    j .LBB_403_6
.LBB_403_8:
    j .LBB_403_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 208
    ret
.size q80CreateView, .-q80CreateView

.globl q80BlockAddress
.type q80BlockAddress, %function
.p2align 2
q80BlockAddress:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_404_0:
    mv s6, a0
    mv s3, a1
    mv s2, a2
    li s4, 0
    li s4, 0
    addi s4, s6, 0
    ld s4, 0(s4)
    mv s5, s4
    addi s4, s6, 16
    ld s4, 0(s4)
    add s5, s5, s4
    addi s4, s6, 64
    ld s4, 0(s4)
    mul s3, s3, s4
    add s3, s5, s3
    li t1, 40
    mul s2, s2, t1
    add s2, s3, s2
    j .LBB_404_1
.LBB_404_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_404_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_404_3:
    j .LBB_404_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size q80BlockAddress, .-q80BlockAddress

.globl q80SignedByte
.type q80SignedByte, %function
.p2align 2
q80SignedByte:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_405_0:
    mv s4, a0
    mv s3, a1
    li s2, 0
    li s2, 0
    li t0, 8
    add s2, t0, s3
    mv a0, s4
    mv a1, s2
    add t0, a0, a1
    lbu a0, 0(t0)
    mv s5, a0
    li s2, 127
    slt s2, s2, s5
    bne s2, zero, .LBB_405_3
    mv s3, s5
    j .LBB_405_4
.LBB_405_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_405_2:
    mv s1, s4
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_405_3:
    li s4, 256
    sub s4, s5, s4
    mv s3, s4
    j .LBB_405_4
.LBB_405_4:
    mv s2, s3
    j .LBB_405_1
.LBB_405_5:
    j .LBB_405_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size q80SignedByte, .-q80SignedByte

.globl q80ValidateKernelBuffers
.type q80ValidateKernelBuffers, %function
.p2align 2
q80ValidateKernelBuffers:
    addi sp, sp, -192
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 192
.LBB_406_0:
    mv s9, a0
    mv s8, a1
    mv s7, a2
    mv s6, a3
    mv s5, a4
    li s2, 0
    li s2, 0
    li s1, 0
    mv a0, s9
    call q80ValidateView
    mv s2, a0
    sd s1, -96(s0)
    ld t0, -96(s0)
    beq t0, zero, .LBB_406_3
    j .LBB_406_4
.LBB_406_1:
    li s1, 0
    mv a0, s4
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_406_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.LBB_406_3:
    li t1, 0
    sub t0, s2, t1
    sltu t0, zero, t0
    sd t0, -88(s0)
    ld t0, -88(s0)
    bne t0, zero, .LBB_406_5
    j .LBB_406_6
.LBB_406_4:
    ld s3, -96(s0)
    j .LBB_406_2
.LBB_406_5:
    mv s4, s2
    j .LBB_406_1
.LBB_406_6:
    li s2, 0
    sub s2, s8, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_406_8
    j .LBB_406_9
.LBB_406_7:
    j .LBB_406_6
.LBB_406_8:
    li s4, 13
    j .LBB_406_1
.LBB_406_9:
    li s2, 0
    sub s2, s6, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_406_11
    j .LBB_406_12
.LBB_406_10:
    j .LBB_406_9
.LBB_406_11:
    li s4, 14
    j .LBB_406_1
.LBB_406_12:
    addi s2, s9, 56
    ld s2, 0(s2)
    slt s2, s7, s2
    bne s2, zero, .LBB_406_14
    j .LBB_406_15
.LBB_406_13:
    j .LBB_406_12
.LBB_406_14:
    li s4, 15
    j .LBB_406_1
.LBB_406_15:
    addi s2, s9, 48
    ld s2, 0(s2)
    slt s2, s5, s2
    bne s2, zero, .LBB_406_17
    j .LBB_406_18
.LBB_406_16:
    j .LBB_406_15
.LBB_406_17:
    li s4, 16
    j .LBB_406_1
.LBB_406_18:
    li s4, 0
    j .LBB_406_1
.LBB_406_19:
    j .LBB_406_18
.LBB_406_20:
    mv s4, s2
    j .LBB_406_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 192
    ret
.size q80ValidateKernelBuffers, .-q80ValidateKernelBuffers

.globl q80GemvScalar
.type q80GemvScalar, %function
.p2align 2
q80GemvScalar:
    addi sp, sp, -368
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 368
.LBB_407_0:
    mv s8, a0
    sd a1, -200(s0)
    mv s9, a2
    mv s7, a3
    mv s6, a4
    li t0, 0
    sd t0, -280(s0)
    li t0, 0
    sd t0, -272(s0)
    li s1, 0
    mv a0, s8
    ld a1, -200(s0)
    mv a2, s9
    mv a3, s7
    mv a4, s6
    call q80ValidateKernelBuffers
    mv s9, a0
    sd s1, -168(s0)
    ld t0, -168(s0)
    beq t0, zero, .LBB_407_3
    j .LBB_407_4
.LBB_407_1:
    li s1, 0
    ld a0, -280(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 368
    ret
.LBB_407_2:
    ld s1, -152(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 368
    ret
.LBB_407_3:
    li t1, 0
    sub s6, s9, t1
    sltu s6, zero, s6
    bne s6, zero, .LBB_407_5
    j .LBB_407_6
.LBB_407_4:
    ld t0, -168(s0)
    sd t0, -152(s0)
    ld t0, -112(s0)
    sd t0, -240(s0)
    sd s4, -232(s0)
    sd s2, -224(s0)
    sd s3, -216(s0)
    sd s5, -208(s0)
    j .LBB_407_2
.LBB_407_5:
    sd s9, -152(s0)
    ld t0, -112(s0)
    sd t0, -240(s0)
    sd s4, -232(s0)
    sd s2, -224(s0)
    sd s3, -216(s0)
    sd s5, -208(s0)
    j .LBB_407_2
.LBB_407_6:
    addi s6, s8, 56
    ld s6, 0(s6)
    li t1, 32
    div s6, s6, t1
    sd s6, -88(s0)
    li s6, 0
    sd s4, -192(s0)
    sd s2, -184(s0)
    sd s3, -120(s0)
    mv s9, s5
    j .LBB_407_8
.LBB_407_7:
    j .LBB_407_6
.LBB_407_8:
    addi s2, s8, 48
    ld s2, 0(s2)
    slt s2, s6, s2
    beq s2, zero, .LBB_407_10
    j .LBB_407_9
.LBB_407_9:
    li s5, 0
    li s4, 0
    ld t0, -120(s0)
    sd t0, -136(s0)
    sd s9, -128(s0)
    j .LBB_407_11
.LBB_407_10:
    j .LBB_407_1
.LBB_407_11:
    ld t1, -88(s0)
    slt s2, s4, t1
    beq s2, zero, .LBB_407_13
    j .LBB_407_12
.LBB_407_12:
    li s1, 0
    mv a0, s8
    mv a1, s6
    mv a2, s4
    call q80BlockAddress
    mv s3, a0
    sd s1, -144(s0)
    ld t0, -144(s0)
    beq t0, zero, .LBB_407_14
    j .LBB_407_15
.LBB_407_13:
    li t1, 8
    mul s2, s6, t1
    add s2, s7, s2
    sd s5, 0(s2)
    li s2, 1
    add s2, s6, s2
    mv s6, s2
    sd s5, -192(s0)
    sd s4, -184(s0)
    ld t0, -136(s0)
    sd t0, -120(s0)
    ld s9, -128(s0)
    j .LBB_407_8
.LBB_407_14:
    li s2, 0
    li t1, 8
    mul s2, s2, t1
    add s2, s3, s2
    ld s2, 0(s2)
    sd s2, -176(s0)
    li t1, 32
    mul s2, s4, t1
    sd s2, -104(s0)
    li s2, 0
    li s9, 0
    sd s9, -96(s0)
    j .LBB_407_16
.LBB_407_15:
    ld t0, -144(s0)
    sd t0, -152(s0)
    sd s6, -240(s0)
    sd s5, -232(s0)
    sd s4, -224(s0)
    ld t0, -136(s0)
    sd t0, -216(s0)
    ld t0, -128(s0)
    sd t0, -208(s0)
    j .LBB_407_2
.LBB_407_16:
    li t1, 32
    slt s9, s2, t1
    beq s9, zero, .LBB_407_18
    j .LBB_407_17
.LBB_407_17:
    li s1, 0
    mv a0, s3
    mv a1, s2
    call q80SignedByte
    sd a0, -248(s0)
    sd s1, -160(s0)
    ld t0, -160(s0)
    beq t0, zero, .LBB_407_19
    j .LBB_407_20
.LBB_407_18:
    ld t0, -96(s0)
    ld t1, -176(s0)
    mul s9, t0, t1
    add s9, s5, s9
    mv s5, s9
    li s9, 1
    add s9, s4, s9
    mv s4, s9
    sd s2, -136(s0)
    ld t0, -96(s0)
    sd t0, -128(s0)
    j .LBB_407_11
.LBB_407_19:
    ld t0, -248(s0)
    sd t0, -264(s0)
    ld t0, -104(s0)
    add s9, t0, s2
    li t1, 8
    mul s9, s9, t1
    ld t0, -200(s0)
    add s9, t0, s9
    ld s9, 0(s9)
    sd s9, -256(s0)
    ld s9, -264(s0)
    ld t1, -256(s0)
    mul s9, s9, t1
    ld t0, -96(s0)
    add s9, t0, s9
    sd s9, -96(s0)
    li s9, 1
    add s9, s2, s9
    mv s2, s9
    j .LBB_407_16
.LBB_407_20:
    ld t0, -160(s0)
    sd t0, -152(s0)
    sd s6, -240(s0)
    sd s5, -232(s0)
    sd s4, -224(s0)
    sd s2, -216(s0)
    ld t0, -96(s0)
    sd t0, -208(s0)
    j .LBB_407_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 368
    ret
.size q80GemvScalar, .-q80GemvScalar

.globl q80GemvSimd
.type q80GemvSimd, %function
.p2align 2
q80GemvSimd:
    addi sp, sp, -448
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 448
.LBB_408_0:
    mv s8, a0
    sd a1, -168(s0)
    mv s9, a2
    mv s7, a3
    mv s6, a4
    li t0, 0
    sd t0, -360(s0)
    li t0, 0
    sd t0, -352(s0)
    li s1, 0
    mv a0, s8
    ld a1, -168(s0)
    mv a2, s9
    mv a3, s7
    mv a4, s6
    call q80ValidateKernelBuffers
    mv s9, a0
    sd s1, -224(s0)
    ld t0, -224(s0)
    beq t0, zero, .LBB_408_3
    j .LBB_408_4
.LBB_408_1:
    li s1, 0
    ld a0, -360(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 448
    ret
.LBB_408_2:
    ld s1, -208(s0)
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 448
    ret
.LBB_408_3:
    li t1, 0
    sub s6, s9, t1
    sltu s6, zero, s6
    bne s6, zero, .LBB_408_5
    j .LBB_408_6
.LBB_408_4:
    ld t0, -224(s0)
    sd t0, -208(s0)
    ld t0, -112(s0)
    sd t0, -280(s0)
    sd s5, -272(s0)
    sd s4, -264(s0)
    sd s3, -256(s0)
    sd s2, -248(s0)
    j .LBB_408_2
.LBB_408_5:
    sd s9, -208(s0)
    ld t0, -112(s0)
    sd t0, -280(s0)
    sd s5, -272(s0)
    sd s4, -264(s0)
    sd s3, -256(s0)
    sd s2, -248(s0)
    j .LBB_408_2
.LBB_408_6:
    addi s6, s8, 56
    ld s6, 0(s6)
    li t1, 32
    div s6, s6, t1
    sd s6, -88(s0)
    li s6, 0
    sd s5, -240(s0)
    sd s4, -232(s0)
    sd s3, -136(s0)
    mv s9, s2
    j .LBB_408_8
.LBB_408_7:
    j .LBB_408_6
.LBB_408_8:
    addi s2, s8, 48
    ld s2, 0(s2)
    slt s2, s6, s2
    beq s2, zero, .LBB_408_10
    j .LBB_408_9
.LBB_408_9:
    li s5, 0
    li s4, 0
    ld t0, -136(s0)
    sd t0, -200(s0)
    sd s9, -192(s0)
    j .LBB_408_11
.LBB_408_10:
    j .LBB_408_1
.LBB_408_11:
    ld t1, -88(s0)
    slt s2, s4, t1
    beq s2, zero, .LBB_408_13
    j .LBB_408_12
.LBB_408_12:
    li s1, 0
    mv a0, s8
    mv a1, s6
    mv a2, s4
    call q80BlockAddress
    mv s3, a0
    sd s1, -176(s0)
    ld t0, -176(s0)
    beq t0, zero, .LBB_408_14
    j .LBB_408_15
.LBB_408_13:
    li t1, 8
    mul s2, s6, t1
    add s2, s7, s2
    sd s5, 0(s2)
    li s2, 1
    add s2, s6, s2
    mv s6, s2
    sd s5, -240(s0)
    sd s4, -232(s0)
    ld t0, -200(s0)
    sd t0, -136(s0)
    ld s9, -192(s0)
    j .LBB_408_8
.LBB_408_14:
    li s2, 0
    li t1, 8
    mul s2, s2, t1
    add s2, s3, s2
    ld s2, 0(s2)
    sd s2, -288(s0)
    li t1, 32
    mul s2, s4, t1
    sd s2, -96(s0)
    li s2, 0
    li a0, 32
    call rt_alloc
    mv s9, a0
    mv a0, s9
    li a1, 0
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s9
    li a1, 8
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    li t0, 0
    sd t0, -128(s0)
    li a0, 0
    ld a1, -128(s0)
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s9
    sd a1, 16(t1)
    li t0, 0
    sd t0, -120(s0)
    li a0, 1
    ld a1, -120(s0)
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s9
    sd a1, 16(t1)
    sd s9, -104(s0)
    j .LBB_408_16
.LBB_408_15:
    ld t0, -176(s0)
    sd t0, -208(s0)
    sd s6, -280(s0)
    sd s5, -272(s0)
    sd s4, -264(s0)
    ld t0, -200(s0)
    sd t0, -256(s0)
    ld t0, -192(s0)
    sd t0, -248(s0)
    j .LBB_408_2
.LBB_408_16:
    li t1, 32
    slt s9, s2, t1
    beq s9, zero, .LBB_408_18
    j .LBB_408_17
.LBB_408_17:
    li s1, 0
    mv a0, s3
    mv a1, s2
    call q80SignedByte
    sd a0, -216(s0)
    sd s1, -160(s0)
    ld t0, -160(s0)
    beq t0, zero, .LBB_408_19
    j .LBB_408_20
.LBB_408_18:
    li s9, 0
    mv a0, s9
    ld t0, -104(s0)
    li t1, 3
    sll t1, a0, t1
    add t1, t1, t0
    ld s9, 16(t1)
    li t0, 1
    sd t0, -152(s0)
    ld a0, -152(s0)
    ld t0, -104(s0)
    li t1, 3
    sll t1, a0, t1
    add t1, t1, t0
    ld t0, 16(t1)
    sd t0, -144(s0)
    ld t1, -144(s0)
    add s9, s9, t1
    ld t1, -288(s0)
    mul s9, s9, t1
    add s9, s5, s9
    mv s5, s9
    li s9, 1
    add s9, s4, s9
    mv s4, s9
    sd s2, -200(s0)
    ld t0, -104(s0)
    sd t0, -192(s0)
    j .LBB_408_11
.LBB_408_19:
    ld s9, -216(s0)
    sd s9, -296(s0)
    li s9, 1
    add s9, s2, s9
    li s1, 0
    mv a0, s3
    mv a1, s9
    call q80SignedByte
    mv s9, a0
    sd s1, -184(s0)
    ld t0, -184(s0)
    beq t0, zero, .LBB_408_21
    j .LBB_408_22
.LBB_408_20:
    ld t0, -160(s0)
    sd t0, -208(s0)
    sd s6, -280(s0)
    sd s5, -272(s0)
    sd s4, -264(s0)
    sd s2, -256(s0)
    ld t0, -104(s0)
    sd t0, -248(s0)
    j .LBB_408_2
.LBB_408_21:
    sd s9, -344(s0)
    ld t0, -96(s0)
    add s9, t0, s2
    li t1, 8
    mul s9, s9, t1
    ld t0, -168(s0)
    add s9, t0, s9
    ld s9, 0(s9)
    sd s9, -336(s0)
    ld t0, -96(s0)
    add s9, t0, s2
    li t0, 1
    sd t0, -312(s0)
    ld t1, -312(s0)
    add s9, s9, t1
    li t1, 8
    mul s9, s9, t1
    ld t0, -168(s0)
    add s9, t0, s9
    ld s9, 0(s9)
    sd s9, -328(s0)
    li a0, 32
    call rt_alloc
    mv s9, a0
    mv a0, s9
    li a1, 0
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s9
    li a1, 8
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    li a0, 0
    ld a1, -296(s0)
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s9
    sd a1, 16(t1)
    li a0, 1
    ld a1, -344(s0)
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s9
    sd a1, 16(t1)
    sd s9, -320(s0)
    li a0, 32
    call rt_alloc
    mv s9, a0
    mv a0, s9
    li a1, 0
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s9
    li a1, 8
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    li a0, 0
    ld a1, -336(s0)
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s9
    sd a1, 16(t1)
    li a0, 1
    ld a1, -328(s0)
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s9
    sd a1, 16(t1)
    li a0, 32
    call rt_alloc
    sd a0, -304(s0)
    ld a0, -304(s0)
    li a1, 0
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    ld a0, -304(s0)
    li a1, 8
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    li a0, 32
    call rt_alloc
    mv s9, a0
    mv a0, s9
    li a1, 0
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s9
    li a1, 8
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    sd s9, -104(s0)
    li s9, 2
    add s9, s2, s9
    mv s2, s9
    j .LBB_408_16
.LBB_408_22:
    ld t0, -184(s0)
    sd t0, -208(s0)
    sd s6, -280(s0)
    sd s5, -272(s0)
    sd s4, -264(s0)
    sd s2, -256(s0)
    ld t0, -104(s0)
    sd t0, -248(s0)
    j .LBB_408_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 448
    ret
.size q80GemvSimd, .-q80GemvSimd

.globl q80GemvNeon
.type q80GemvNeon, %function
.p2align 2
q80GemvNeon:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_409_0:
    mv s8, a0
    mv s7, a1
    mv s6, a2
    mv s5, a3
    mv s4, a4
    li s2, 0
    li s3, 0
    li s1, 0
    mv a0, s8
    mv a1, s7
    mv a2, s6
    mv a3, s5
    mv a4, s4
    call q80GemvSimd
    mv s3, a0
    mv s4, s1
    beq s4, zero, .LBB_409_3
    j .LBB_409_4
.LBB_409_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_409_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_409_3:
    j .LBB_409_1
.LBB_409_4:
    mv s3, s4
    j .LBB_409_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size q80GemvNeon, .-q80GemvNeon

.globl q80Gemv
.type q80Gemv, %function
.p2align 2
q80Gemv:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_410_0:
    mv s8, a0
    mv s7, a1
    mv s6, a2
    mv s5, a3
    mv s4, a4
    li s2, 0
    li s3, 0
    li s1, 0
    mv a0, s8
    mv a1, s7
    mv a2, s6
    mv a3, s5
    mv a4, s4
    call q80GemvSimd
    mv s3, a0
    mv s4, s1
    beq s4, zero, .LBB_410_3
    j .LBB_410_4
.LBB_410_1:
    li s1, 0
    mv a0, s2
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_410_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_410_3:
    j .LBB_410_1
.LBB_410_4:
    mv s3, s4
    j .LBB_410_2
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size q80Gemv, .-q80Gemv

.globl q80Gemm
.type q80Gemm, %function
.p2align 2
q80Gemm:
    addi sp, sp, -304
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 304
.LBB_411_0:
    mv s8, a0
    sd a1, -88(s0)
    mv s7, a2
    mv s6, a3
    mv s5, a4
    mv s4, a5
    li t0, 0
    sd t0, -216(s0)
    li s2, 0
    li s1, 0
    mv a0, s8
    call q80ValidateView
    mv s2, a0
    sd s1, -200(s0)
    ld t0, -200(s0)
    beq t0, zero, .LBB_411_3
    j .LBB_411_4
.LBB_411_1:
    li s1, 0
    ld a0, -216(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 304
    ret
.LBB_411_2:
    mv s1, s3
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 304
    ret
.LBB_411_3:
    li t1, 0
    sub t0, s2, t1
    sltu t0, zero, t0
    sd t0, -128(s0)
    ld t0, -128(s0)
    bne t0, zero, .LBB_411_5
    j .LBB_411_6
.LBB_411_4:
    ld s3, -200(s0)
    sd s9, -168(s0)
    ld t0, -176(s0)
    sd t0, -160(s0)
    j .LBB_411_2
.LBB_411_5:
    mv s3, s2
    sd s9, -168(s0)
    ld t0, -176(s0)
    sd t0, -160(s0)
    j .LBB_411_2
.LBB_411_6:
    li s2, 0
    ld t0, -88(s0)
    sub s2, t0, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_411_8
    j .LBB_411_9
.LBB_411_7:
    j .LBB_411_6
.LBB_411_8:
    li s3, 13
    sd s9, -168(s0)
    ld t0, -176(s0)
    sd t0, -160(s0)
    j .LBB_411_2
.LBB_411_9:
    li s2, 0
    sub s2, s5, s2
    sltiu s2, s2, 1
    bne s2, zero, .LBB_411_11
    j .LBB_411_12
.LBB_411_10:
    j .LBB_411_9
.LBB_411_11:
    li s3, 14
    sd s9, -168(s0)
    ld t0, -176(s0)
    sd t0, -160(s0)
    j .LBB_411_2
.LBB_411_12:
    li s2, 0
    slt s2, s2, s7
    xori s2, s2, 1
    li t0, 1
    sd t0, -208(s0)
    bne s2, zero, .LBB_411_27
    j .LBB_411_14
.LBB_411_13:
    j .LBB_411_12
.LBB_411_14:
    addi s2, s8, 56
    ld s2, 0(s2)
    slt s2, s6, s2
    sd s2, -184(s0)
    j .LBB_411_15
.LBB_411_15:
    ld t0, -184(s0)
    bne t0, zero, .LBB_411_16
    j .LBB_411_17
.LBB_411_16:
    li s3, 15
    ld t0, -184(s0)
    sd t0, -168(s0)
    ld t0, -176(s0)
    sd t0, -160(s0)
    j .LBB_411_2
.LBB_411_17:
    addi s2, s8, 48
    ld s2, 0(s2)
    slt s2, s4, s2
    bne s2, zero, .LBB_411_19
    j .LBB_411_20
.LBB_411_18:
    j .LBB_411_17
.LBB_411_19:
    li s3, 16
    ld t0, -184(s0)
    sd t0, -168(s0)
    ld t0, -176(s0)
    sd t0, -160(s0)
    j .LBB_411_2
.LBB_411_20:
    li s2, 0
    j .LBB_411_22
.LBB_411_21:
    j .LBB_411_20
.LBB_411_22:
    slt s9, s2, s7
    beq s9, zero, .LBB_411_24
    j .LBB_411_23
.LBB_411_23:
    ld s9, -88(s0)
    mul t0, s2, s6
    sd t0, -152(s0)
    li t0, 8
    sd t0, -120(s0)
    ld t0, -152(s0)
    ld t1, -120(s0)
    mul t0, t0, t1
    sd t0, -112(s0)
    ld t1, -112(s0)
    add s9, s9, t1
    sd s9, -192(s0)
    mv s9, s5
    mul t0, s2, s4
    sd t0, -144(s0)
    li t0, 8
    sd t0, -104(s0)
    ld t0, -144(s0)
    ld t1, -104(s0)
    mul t0, t0, t1
    sd t0, -96(s0)
    ld t1, -96(s0)
    add s9, s9, t1
    li s1, 0
    mv a0, s8
    ld a1, -192(s0)
    mv a2, s6
    mv a3, s9
    mv a4, s4
    call q80Gemv
    mv s9, a0
    sd s1, -136(s0)
    ld t0, -136(s0)
    beq t0, zero, .LBB_411_25
    j .LBB_411_26
.LBB_411_24:
    j .LBB_411_1
.LBB_411_25:
    li s9, 1
    add s9, s2, s9
    mv s2, s9
    j .LBB_411_22
.LBB_411_26:
    ld s3, -136(s0)
    ld t0, -184(s0)
    sd t0, -168(s0)
    sd s2, -160(s0)
    j .LBB_411_2
.LBB_411_27:
    ld t0, -208(s0)
    sd t0, -184(s0)
    j .LBB_411_15
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 304
    ret
.size q80Gemm, .-q80Gemm

.globl printOutput
.type printOutput, %function
.p2align 2
printOutput:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 80
.LBB_426_0:
    mv s5, a0
    mv s4, a1
    li s3, 0
    li s2, 0
    li s2, 0
    j .LBB_426_3
.LBB_426_1:
    li s1, 0
    mv a0, s3
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_426_2:
    mv s1, s6
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.LBB_426_3:
    slt s6, s2, s4
    beq s6, zero, .LBB_426_5
    j .LBB_426_4
.LBB_426_4:
    li t1, 8
    mul s6, s2, t1
    add s6, s5, s6
    ld s6, 0(s6)
    li s6, 1
    add s6, s2, s6
    mv s2, s6
    j .LBB_426_3
.LBB_426_5:
    j .LBB_426_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 80
    ret
.size printOutput, .-printOutput

.globl main
.type main, %function
.p2align 2
main:
    addi sp, sp, -336
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s2, 16(sp)
    sd s3, 24(sp)
    sd s4, 32(sp)
    sd s5, 40(sp)
    sd s6, 48(sp)
    sd s7, 56(sp)
    sd s8, 64(sp)
    sd s9, 72(sp)
    addi s0, sp, 336
.LBB_427_0:
    li s2, 0
    li s2, 0
    li s2, 80
    mv a0, s2
    call rt_alloc
    mv s2, a0
    sd s2, -224(s0)
    li s2, 8
    mv a0, s2
    call rt_alloc
    mv s2, a0
    sd s2, -232(s0)
    li s3, 64
    li s2, 8
    mul s2, s3, s2
    mv a0, s2
    call rt_alloc
    mv s9, a0
    li s3, 4
    li s2, 8
    mul s2, s3, s2
    mv a0, s2
    call rt_alloc
    mv s8, a0
    ld s4, -232(s0)
    li s3, 0
    li s2, 1
    mv a0, s4
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s2, 0
    li s3, 4607182418800017408
    li t1, 8
    mul s2, s2, t1
    ld t0, -224(s0)
    add s2, t0, s2
    sd s3, 0(s2)
    li s2, 5
    li s3, 4611686018427387904
    li t1, 8
    mul s2, s2, t1
    ld t0, -224(s0)
    add s2, t0, s2
    sd s3, 0(s2)
    li s7, 0
    j .LBB_427_3
.LBB_427_1:
    li s1, 0
    ld a0, -240(s0)
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 336
    ret
.LBB_427_2:
    mv s1, s6
    ebreak
.LBB_427_3:
    li s2, 32
    slt s2, s7, s2
    beq s2, zero, .LBB_427_5
    j .LBB_427_4
.LBB_427_4:
    ld s4, -224(s0)
    li s2, 8
    add s3, s2, s7
    li s2, 1
    mv a0, s4
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sb a2, 0(t0)
    ld s4, -224(s0)
    li s2, 48
    add s3, s2, s7
    li s2, 255
    mv a0, s4
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sb a2, 0(t0)
    li s2, 4607182418800017408
    li t1, 8
    mul s3, s7, t1
    add s3, s9, s3
    sd s2, 0(s3)
    li s2, 32
    add s3, s2, s7
    li s2, 4611686018427387904
    li t1, 8
    mul s3, s3, t1
    add s3, s9, s3
    sd s2, 0(s3)
    li s2, 1
    add s2, s7, s2
    mv s7, s2
    j .LBB_427_3
.LBB_427_5:
    ld t0, -224(s0)
    sd t0, -216(s0)
    li t0, 80
    sd t0, -208(s0)
    li t0, 0
    sd t0, -200(s0)
    li t0, 80
    sd t0, -192(s0)
    li t0, 2
    sd t0, -184(s0)
    li t0, 32
    sd t0, -168(s0)
    li t0, 40
    sd t0, -128(s0)
    li s5, 8
    li s4, 1
    ld s3, -232(s0)
    li s2, 1
    li s1, 0
    ld a0, -216(s0)
    ld a1, -208(s0)
    ld a2, -200(s0)
    ld a3, -192(s0)
    ld a4, -184(s0)
    ld a5, -168(s0)
    ld a6, -128(s0)
    mv a7, s5
    addi sp, sp, -32
    sd s4, 0(sp)
    li t0, 0
    sd t0, 8(sp)
    sd s3, 16(sp)
    sd s2, 24(sp)
    call q80CreateView
    addi sp, sp, 32
    mv s5, a0
    mv s4, s1
    beq s4, zero, .LBB_427_6
    j .LBB_427_7
.LBB_427_6:
    mv t0, s9
    sd t0, -160(s0)
    li t0, 32
    sd t0, -120(s0)
    mv s3, s8
    li s2, 2
    li s1, 0
    mv a0, s5
    ld a1, -160(s0)
    ld a2, -120(s0)
    mv a3, s3
    mv a4, s2
    call q80GemvScalar
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_427_8
    j .LBB_427_9
.LBB_427_7:
    mv s6, s4
    j .LBB_427_2
.LBB_427_8:
    mv s4, s8
    li s3, 2
    li s1, 0
    mv a0, s4
    mv a1, s3
    call printOutput
    mv s3, a0
    mv s4, s1
    beq s4, zero, .LBB_427_10
    j .LBB_427_11
.LBB_427_9:
    mv s6, s2
    j .LBB_427_2
.LBB_427_10:
    mv t0, s9
    sd t0, -152(s0)
    li t0, 32
    sd t0, -112(s0)
    mv s3, s8
    li s2, 2
    li s1, 0
    mv a0, s5
    ld a1, -152(s0)
    ld a2, -112(s0)
    mv a3, s3
    mv a4, s2
    call q80GemvSimd
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_427_12
    j .LBB_427_13
.LBB_427_11:
    mv s6, s4
    j .LBB_427_2
.LBB_427_12:
    mv s4, s8
    li s3, 2
    li s1, 0
    mv a0, s4
    mv a1, s3
    call printOutput
    mv s3, a0
    mv s4, s1
    beq s4, zero, .LBB_427_14
    j .LBB_427_15
.LBB_427_13:
    mv s6, s2
    j .LBB_427_2
.LBB_427_14:
    la t0, _vir_train_active
    sd zero, 0(t0)
    mv t0, s9
    sd t0, -144(s0)
    li t0, 32
    sd t0, -104(s0)
    mv s3, s8
    li s2, 2
    li s1, 0
    mv a0, s5
    ld a1, -144(s0)
    ld a2, -104(s0)
    mv a3, s3
    mv a4, s2
    call q80Gemv
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_427_16
    j .LBB_427_17
.LBB_427_15:
    mv s6, s4
    j .LBB_427_2
.LBB_427_16:
    la t0, _vir_train_active
    sd zero, 0(t0)
    mv s4, s8
    li s3, 2
    li s1, 0
    mv a0, s4
    mv a1, s3
    call printOutput
    mv s3, a0
    mv s4, s1
    beq s4, zero, .LBB_427_18
    j .LBB_427_19
.LBB_427_17:
    mv s6, s2
    j .LBB_427_2
.LBB_427_18:
    mv t0, s9
    sd t0, -176(s0)
    li t0, 2
    sd t0, -136(s0)
    li t0, 32
    sd t0, -96(s0)
    mv s3, s8
    li s2, 2
    li s1, 0
    mv a0, s5
    ld a1, -176(s0)
    ld a2, -136(s0)
    ld a3, -96(s0)
    mv a4, s3
    mv a5, s2
    call q80Gemm
    mv s2, a0
    mv s2, s1
    beq s2, zero, .LBB_427_20
    j .LBB_427_21
.LBB_427_19:
    mv s6, s4
    j .LBB_427_2
.LBB_427_20:
    mv s4, s8
    li s3, 4
    li s1, 0
    mv a0, s4
    mv a1, s3
    call printOutput
    mv s3, a0
    mv s4, s1
    beq s4, zero, .LBB_427_22
    j .LBB_427_23
.LBB_427_21:
    mv s6, s2
    j .LBB_427_2
.LBB_427_22:
    ld t0, -232(s0)
    sd t0, -88(s0)
    li s3, 0
    li s2, 2
    ld a0, -88(s0)
    mv a1, s3
    mv a2, s2
    add t0, a0, a1
    sd a2, 0(t0)
    li s1, 0
    mv a0, s5
    call q80ValidateView
    mv s3, a0
    mv s2, s1
    beq s2, zero, .LBB_427_24
    j .LBB_427_25
.LBB_427_23:
    mv s6, s4
    j .LBB_427_2
.LBB_427_24:
    mv a0, s3
    call rt_print_int
    li a0, 32
    call rt_alloc
    mv s4, a0
    mv a0, s4
    li a1, 0
    li a2, 4
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s4
    li a1, 8
    li a2, 4
    add t0, a0, a1
    sd a2, 0(t0)
    li s3, 4607182418800017408
    li a0, 0
    mv a1, s3
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s4
    sd a1, 16(t1)
    li s3, 4611686018427387904
    li a0, 1
    mv a1, s3
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s4
    sd a1, 16(t1)
    li s3, 4613937818241073152
    li a0, 2
    mv a1, s3
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s4
    sd a1, 16(t1)
    li s3, 4616189618054758400
    li a0, 3
    mv a1, s3
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s4
    sd a1, 16(t1)
    li a0, 32
    call rt_alloc
    mv s3, a0
    mv a0, s3
    li a1, 0
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    mv a0, s3
    li a1, 8
    li a2, 2
    add t0, a0, a1
    sd a2, 0(t0)
    li s5, 4607182418800017408
    li a0, 0
    mv a1, s5
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s3
    sd a1, 16(t1)
    li s5, 4607182418800017408
    li a0, 1
    mv a1, s5
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s3
    sd a1, 16(t1)
    li a0, 8
    mv a1, a0
    mv a0, s4
    call rt_quantize
    mv s4, a0
    la t0, _vir_train_active
    sd zero, 0(t0)
    mv a0, s4
    mv a1, s3
    li a2, 2
    li a3, 2
    li a4, 1
    call rt_matmul
    mv s3, a0
    li s5, 0
    li s4, 0
    add s4, s5, s4
    mv a0, s4
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s3
    ld s4, 16(t1)
    li s5, 1
    li s4, 0
    add s4, s5, s4
    mv a0, s4
    li t1, 3
    sll t1, a0, t1
    add t1, t1, s3
    ld s3, 16(t1)
    la t0, _vir_train_active
    sd zero, 0(t0)
    mv a0, s8
    call vir_free
    mv s3, a0
    mv a0, s9
    call vir_free
    mv s3, a0
    ld a0, -232(s0)
    call vir_free
    mv s3, a0
    ld a0, -224(s0)
    call vir_free
    mv s3, a0
    li s3, 0
    sd s3, -240(s0)
    j .LBB_427_1
.LBB_427_25:
    mv s6, s2
    j .LBB_427_2
.LBB_427_26:
    j .LBB_427_1
    li a0, 0
    ld s2, 16(sp)
    ld s3, 24(sp)
    ld s4, 32(sp)
    ld s5, 40(sp)
    ld s6, 48(sp)
    ld s7, 56(sp)
    ld s8, 64(sp)
    ld s9, 72(sp)
    ld ra, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 336
    ret
.size main, .-main

# ── Runtime Stubs ──
.globl rt_exit
.type rt_exit, %function
.p2align 2
rt_exit:
    li a7, 93
    ecall
    ret
.size rt_exit, .-rt_exit

.globl rt_print_int
.type rt_print_int, %function
.p2align 2
rt_print_int:
    addi sp, sp, -128
    sd a1, 0(sp)
    sd a2, 8(sp)
    sd a3, 16(sp)
    sd a7, 24(sp)
    sd s0, 32(sp)
    sd s1, 40(sp)
    li a1, 10
    addi a2, sp, 127
    sb a1, 0(a2)
    bnez a0, .L_rv_nz
    li a1, 48
    addi a2, sp, 126
    sb a1, 0(a2)
    li a7, 64
    li a0, 1
    mv a1, a2
    li a2, 2
    ecall
    j .L_rv_done
.L_rv_nz:
    li s1, 0
    bge a0, zero, .L_rv_pos
    li s1, 1
    neg a0, a0
.L_rv_pos:
    li a3, 10
    addi a1, sp, 127
.L_rv_loop:
    rem a2, a0, a3
    div a0, a0, a3
    addi a2, a2, 48
    addi a1, a1, -1
    sb a2, 0(a1)
    bnez a0, .L_rv_loop
    beqz s1, .L_rv_write
    li a2, 45
    addi a1, a1, -1
    sb a2, 0(a1)
.L_rv_write:
    addi a2, sp, 128
    sub a2, a2, a1
    li a7, 64
    li a0, 1
    ecall
.L_rv_done:
    ld a1, 0(sp)
    ld a2, 8(sp)
    ld a3, 16(sp)
    ld a7, 24(sp)
    ld s0, 32(sp)
    ld s1, 40(sp)
    addi sp, sp, 128
    ret
.size rt_print_int, .-rt_print_int

.globl rt_print_str
.type rt_print_str, %function
.p2align 2
rt_print_str:
    addi sp, sp, -32
    sd a1, 0(sp)
    sd a2, 8(sp)
    sd a7, 16(sp)
    mv a1, a0
    li a2, 0
.L_rv_ps1:
    add a3, a1, a2
    lbu a4, 0(a3)
    beqz a4, .L_rv_ps2
    addi a2, a2, 1
    j .L_rv_ps1
.L_rv_ps2:
    li a7, 64
    li a0, 1
    ecall
    li t0, 10
    sb t0, 24(sp)
    li a0, 1
    addi a1, sp, 24
    li a2, 1
    li a7, 64
    ecall
    ld a1, 0(sp)
    ld a2, 8(sp)
    ld a7, 16(sp)
    addi sp, sp, 32
    ret
.size rt_print_str, .-rt_print_str
.globl rt_str_eq
.type rt_str_eq, %function
.p2align 2
rt_str_eq:
.L_rv_seq_loop:
    lbu t0, 0(a0)
    lbu t1, 0(a1)
    bne t0, t1, .L_rv_seq_false
    beqz t0, .L_rv_seq_true
    addi a0, a0, 1
    addi a1, a1, 1
    j .L_rv_seq_loop
.L_rv_seq_false:
    li a0, 0
    ret
.L_rv_seq_true:
    li a0, 1
    ret
.size rt_str_eq, .-rt_str_eq
.globl rt_str_cat
.type rt_str_cat, %function
.p2align 2
rt_str_cat:
    la t0, _vir_heap_curr
    ld t1, 0(t0)
    bnez t1, 1f
    la t1, _vir_heap_start
    sd t1, 0(t0)
1:
    mv t2, zero
2:
    add t3, a0, t2
    lbu t4, 0(t3)
    beqz t4, 3f
    addi t2, t2, 1
    j 2b
3:
    mv t3, zero
4:
    add t4, a1, t3
    lbu t5, 0(t4)
    beqz t5, 5f
    addi t3, t3, 1
    j 4b
5:
    add t4, t2, t3
    addi t4, t4, 8
    andi t4, t4, -8
    mv a2, t1
    add t5, t1, t4
    sd t5, 0(t0)
    mv t4, zero
6:
    bge t4, t2, 7f
    add t5, a0, t4
    lbu t6, 0(t5)
    add t5, a2, t4
    sb t6, 0(t5)
    addi t4, t4, 1
    j 6b
7:
    mv t5, zero
8:
    bge t5, t3, 9f
    add t6, a1, t5
    lbu a3, 0(t6)
    add a4, a2, t2
    add a4, a4, t5
    sb a3, 0(a4)
    addi t5, t5, 1
    j 8b
9:
    add a4, a2, t2
    add a4, a4, t3
    sb zero, 0(a4)
    mv a0, a2
    ret
.size rt_str_cat, .-rt_str_cat

.globl rt_int_to_str
.type rt_int_to_str, %function
.p2align 2
rt_int_to_str:
    la t0, _vir_heap_curr
    ld t1, 0(t0)
    bnez t1, 1f
    la t1, _vir_heap_start
    sd t1, 0(t0)
1:
    mv a2, t1
    addi t2, t1, 32
    sd t2, 0(t0)
    addi t3, a2, 31
    sb zero, 0(t3)
    mv t4, a0
    li t5, 0
    bge t4, zero, 2f
    li t5, 1
    neg t4, t4
2:
    li t6, 10
3:
    remu a3, t4, t6
    divu t4, t4, t6
    addi a3, a3, 48
    addi t3, t3, -1
    sb a3, 0(t3)
    bnez t4, 3b
    beqz t5, 4f
    li a3, 45
    addi t3, t3, -1
    sb a3, 0(t3)
4:
    mv a0, t3
    ret
.size rt_int_to_str, .-rt_int_to_str

.globl rt_bool_to_str
.type rt_bool_to_str, %function
.p2align 2
rt_bool_to_str:
    beqz a0, .L_rv_interp_false
    la a0, .L_rv_interp_true
    ret
.L_rv_interp_false:
    la a0, .L_rv_interp_false_text
    ret
.L_rv_interp_true:
    .asciz "true"
.L_rv_interp_false_text:
    .asciz "false"
.size rt_bool_to_str, .-rt_bool_to_str

.globl native_read_u8
.type native_read_u8, %function
.p2align 2
native_read_u8:
    add a0, a0, a1
    lbu a0, 0(a0)
    ret
.size native_read_u8, .-native_read_u8

.globl native_read_i64
.type native_read_i64, %function
.p2align 2
native_read_i64:
    add a0, a0, a1
    ld a0, 0(a0)
    ret
.size native_read_i64, .-native_read_i64

.globl native_write_u8
.type native_write_u8, %function
.p2align 2
native_write_u8:
    add a0, a0, a1
    sb a2, 0(a0)
    ret
.size native_write_u8, .-native_write_u8

.globl native_write_i64
.type native_write_i64, %function
.p2align 2
native_write_i64:
    add a0, a0, a1
    sd a2, 0(a0)
    ret
.size native_write_i64, .-native_write_i64

.globl rt_alloc
.type rt_alloc, %function
.p2align 2
rt_alloc:
    addi a0, a0, 15
    andi a0, a0, -16
    la t0, _vir_heap_curr
    ld t1, 0(t0)
    bnez t1, 1f
    la t1, _vir_heap_start
1:
    mv a1, t1
    add t2, t1, a0
    sd t2, 0(t0)
    mv a0, a1
    ret
.size rt_alloc, .-rt_alloc

.globl rt_matmul
.type rt_matmul, %function
.p2align 2
rt_matmul:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s1, 16(sp)
    sd s2, 24(sp)
    sd s3, 32(sp)
    sd s4, 40(sp)
    sd s5, 48(sp)
    sd s6, 56(sp)
    sd s7, 64(sp)
    sd s8, 72(sp)

    la t0, _vir_train_active
    ld t1, 0(t0)
    li t2, 1
    bne t1, t2, 1f
    la t0, _vir_train_w
    sd a0, 0(t0)
    la t0, _vir_train_x
    sd a1, 0(t0)
1:
    mv s0, a0
    mv s1, a1
    mv s2, a2
    mv s3, a3
    mv s4, a4

    mul s5, s2, s4
    slli a0, s5, 3
    addi a0, a0, 16
    call rt_alloc
    mv s6, a0

    sd s5, 0(s6)
    sd zero, 8(s6)

    li s7, 0
.Lmm_i:
    bge s7, s2, .Lmm_end_i
    li s8, 0
.Lmm_j:
    bge s8, s4, .Lmm_end_j
    li t0, 0
    li t1, 0
.Lmm_k:
    bge t1, s3, .Lmm_end_k
    mul t2, s7, s3
    add t2, t2, t1
    slli t2, t2, 3
    addi t2, t2, 16
    add t2, s0, t2
    ld t3, 0(t2)

    mul t4, t1, s4
    add t4, t4, s8
    slli t4, t4, 3
    addi t4, t4, 16
    add t4, s1, t4
    ld t5, 0(t4)

    mul t6, t3, t5
    add t0, t0, t6

    addi t1, t1, 1
    j .Lmm_k
.Lmm_end_k:
    mul t2, s7, s4
    add t2, t2, s8
    slli t2, t2, 3
    addi t2, t2, 16
    add t2, s6, t2
    sd t0, 0(t2)

    addi s8, s8, 1
    j .Lmm_j
.Lmm_end_j:
    addi s7, s7, 1
    j .Lmm_i
.Lmm_end_i:
    mv a0, s6
    ld ra, 0(sp)
    ld s0, 8(sp)
    ld s1, 16(sp)
    ld s2, 24(sp)
    ld s3, 32(sp)
    ld s4, 40(sp)
    ld s5, 48(sp)
    ld s6, 56(sp)
    ld s7, 64(sp)
    ld s8, 72(sp)
    addi sp, sp, 80
    ret
.size rt_matmul, .-rt_matmul

.globl rt_fma
.type rt_fma, %function
.p2align 2
rt_fma:
    j rt_matmul
.size rt_fma, .-rt_fma

.globl rt_quantize
.type rt_quantize, %function
.p2align 2
rt_quantize:
    addi sp, sp, -80
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s1, 16(sp)
    sd s2, 24(sp)
    sd s3, 32(sp)
    sd s4, 40(sp)
    sd s5, 48(sp)
    sd s6, 56(sp)
    sd s7, 64(sp)

    mv s0, a0
    mv s1, a1
    ld s2, 0(s0)
    blez s2, .Lq_zero

    li s3, 127
    li t0, 4
    bne s1, t0, 1f
    li s3, 7
1:
    li s4, 0
    li t1, 0
.Lq_scan:
    bge t1, s2, .Lq_scan_done
    slli t2, t1, 3
    addi t2, t2, 16
    add t2, s0, t2
    ld t3, 0(t2)
    srli t4, t3, 52
    andi t4, t4, 0x7FF
    beqz t4, .Lq_use_raw
    li t5, 2047
    beq t4, t5, .Lq_use_raw
    fld fa0, 0(t2)
    fcvt.l.d t3, fa0, rtz
.Lq_use_raw:
    bgez t3, 2f
    neg t3, t3
2:
    ble t3, s4, 3f
    mv s4, t3
3:
    addi t1, t1, 1
    j .Lq_scan

.Lq_scan_done:
    li s5, 1
    ble s4, s3, .Lq_scale_done
    add t3, s4, s3
    addi t3, t3, -1
    div s5, t3, s3

.Lq_scale_done:
    li a0, 32
    li t0, 4
    beq s1, t0, 4f
    add a0, a0, s2
    j 5f
4:
    addi t1, s2, 1
    srli t1, t1, 1
    add a0, a0, t1
5:
    call rt_alloc
    mv s6, a0

    sd s2, 0(s6)
    sd s1, 8(s6)
    sd s5, 16(s6)
    sd zero, 24(s6)

    li t0, 4
    beq s1, t0, .Lq_pack4

    li t1, 0
.Lq_loop8:
    bge t1, s2, .Lq_done
    slli t2, t1, 3
    addi t2, t2, 16
    add t2, s0, t2
    ld t3, 0(t2)
    srli t4, t3, 52
    andi t4, t4, 0x7FF
    beqz t4, 6f
    li t5, 2047
    beq t4, t5, 6f
    fld fa0, 0(t2)
    fcvt.l.d t3, fa0, rtz
6:
    div t3, t3, s5
    addi t6, s6, 32
    add t6, t6, t1
    sb t3, 0(t6)
    addi t1, t1, 1
    j .Lq_loop8

.Lq_pack4:
    li t1, 0
.Lq_loop4:
    slli t2, t1, 1
    bge t2, s2, .Lq_done

    slli t3, t2, 3
    addi t3, t3, 16
    add t3, s0, t3
    ld t4, 0(t3)
    srli t5, t4, 52
    andi t5, t5, 0x7FF
    beqz t5, 7f
    li a2, 2047
    beq t5, a2, 7f
    fld fa0, 0(t3)
    fcvt.l.d t4, fa0, rtz
7:
    div t4, t4, s5
    andi t4, t4, 0x0F

    addi a3, t2, 1
    bge a3, s2, 8f
    slli t3, a3, 3
    addi t3, t3, 16
    add t3, s0, t3
    ld a4, 0(t3)
    srli t5, a4, 52
    andi t5, t5, 0x7FF
    beqz t5, 9f
    li a2, 2047
    beq t5, a2, 9f
    fld fa0, 0(t3)
    fcvt.l.d a4, fa0, rtz
9:
    div a4, a4, s5
    slli a4, a4, 4
    andi a4, a4, 0xF0
    or t4, t4, a4
8:
    addi t6, s6, 32
    add t6, t6, t1
    sb t4, 0(t6)
    addi t1, t1, 1
    j .Lq_loop4

.Lq_done:
    mv a0, s6
    j .Lq_exit

.Lq_zero:
    li a0, 0

.Lq_exit:
    ld ra, 0(sp)
    ld s0, 8(sp)
    ld s1, 16(sp)
    ld s2, 24(sp)
    ld s3, 32(sp)
    ld s4, 40(sp)
    ld s5, 48(sp)
    ld s6, 56(sp)
    ld s7, 64(sp)
    addi sp, sp, 80
    ret
.size rt_quantize, .-rt_quantize

.globl rt_backward
.type rt_backward, %function
.p2align 2
rt_backward:
    addi sp, sp, -48
    sd ra, 0(sp)
    sd s0, 8(sp)
    sd s1, 16(sp)
    sd s2, 24(sp)
    sd s3, 32(sp)

    la t0, _vir_train_w
    ld s0, 0(t0)
    la t0, _vir_train_x
    ld s1, 0(t0)
    beqz s0, .Lback_exit
    beqz s1, .Lback_exit

    li a0, 48
    call rt_alloc
    mv s2, a0
    li t0, 4
    sd t0, 0(s2)
    sd t0, 8(s2)

    li a0, 48
    call rt_alloc
    mv s3, a0
    li t0, 4
    sd t0, 0(s3)
    sd t0, 8(s3)

    fld fa0, 16(s1)
    fld fa1, 24(s1)
    fld fa2, 32(s1)
    fld fa3, 40(s1)

    fadd.d ft0, fa0, fa1
    fadd.d ft1, fa2, fa3
    fsd ft0, 16(s2)
    fsd ft1, 24(s2)
    fsd ft0, 32(s2)
    fsd ft1, 40(s2)

    fld fa0, 16(s0)
    fld fa1, 24(s0)
    fld fa2, 32(s0)
    fld fa3, 40(s0)

    fadd.d ft0, fa0, fa2
    fadd.d ft1, fa1, fa3
    fsd ft0, 16(s3)
    fsd ft0, 24(s3)
    fsd ft1, 32(s3)
    fsd ft1, 40(s3)

    sd s2, 8(s0)
    sd s3, 8(s1)

.Lback_exit:
    ld ra, 0(sp)
    ld s0, 8(sp)
    ld s1, 16(sp)
    ld s2, 24(sp)
    ld s3, 32(sp)
    addi sp, sp, 48
    ret
.size rt_backward, .-rt_backward

.globl _start
.type _start, %function
.p2align 2
_start:
    jal ra, __vir_global_init
    jal ra, main
    li a7, 93
    ecall
.size _start, .-_start

.section .bss
.p2align 3
_vir_heap_start:
    .space 1048576
_vir_heap_curr:
    .quad 0
_vir_globals:
    .space 32768
_vir_train_active:
    .quad 0
_vir_train_w:
    .quad 0
_vir_train_x:
    .quad 0

.section .rodata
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
