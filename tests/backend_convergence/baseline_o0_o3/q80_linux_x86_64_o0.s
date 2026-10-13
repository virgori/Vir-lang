// Target: Linux x86_64 (Intel syntax / GNU ELF)
.intel_syntax noprefix
.text

.globl __vir_global_init
.type __vir_global_init, @function
.p2align 4
__vir_global_init:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_0_9999
    call __vir_stack_overflow
.LBB_0_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_0_0:
    lea r10, [rip + _vir_globals]
    mov r11, -1
    mov qword ptr [r10], r11
    mov rdi, 40
    call rt_alloc
    mov rbx, rax
    mov r13, 0
    mov rdi, rbx
    mov rsi, 0
    mov rdx, r13
    mov r13, 0
    mov rdi, rbx
    mov rsi, 8
    mov rdx, r13
    mov r13, 0
    mov rdi, rbx
    mov rsi, 16
    mov rdx, r13
    mov r13, 0
    mov rdi, rbx
    mov rsi, 24
    mov rdx, r13
    mov r13, 0
    mov rdi, rbx
    mov rsi, 32
    mov rdx, r13
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov qword ptr [r10], rbx
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, 0
    mov qword ptr [r10], r11
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, 0
    mov qword ptr [r10], r11
    lea r10, [rip + _vir_globals]
    add r10, 32
    mov r11, 0
    mov qword ptr [r10], r11
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov r11, 0
    mov qword ptr [r10], r11
    lea r10, [rip + _vir_globals]
    add r10, 48
    mov r11, 0
    mov qword ptr [r10], r11
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size __vir_global_init, .-__vir_global_init

.globl to_i8
.type to_i8, @function
.p2align 4
to_i8:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_36_9999
    call __vir_stack_overflow
.LBB_36_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_36_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, -128
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 127
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_36_3
    jmp .LBB_36_4
.LBB_36_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_36_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_36_3:
    lea r14, [rip + vir_str_35_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_36_5
    jmp .LBB_36_6
.LBB_36_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_36_1
.LBB_36_5:
    jmp .LBB_36_4
.LBB_36_6:
    mov rbx, r14
    jmp .LBB_36_2
.LBB_36_7:
    jmp .LBB_36_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_i8, .-to_i8

.globl to_i16
.type to_i16, @function
.p2align 4
to_i16:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_37_9999
    call __vir_stack_overflow
.LBB_37_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_37_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, -32768
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 32767
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_37_3
    jmp .LBB_37_4
.LBB_37_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_37_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_37_3:
    lea r14, [rip + vir_str_36_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_37_5
    jmp .LBB_37_6
.LBB_37_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_37_1
.LBB_37_5:
    jmp .LBB_37_4
.LBB_37_6:
    mov rbx, r14
    jmp .LBB_37_2
.LBB_37_7:
    jmp .LBB_37_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_i16, .-to_i16

.globl to_i32
.type to_i32, @function
.p2align 4
to_i32:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_38_9999
    call __vir_stack_overflow
.LBB_38_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_38_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, -2147483648
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 2147483647
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_38_3
    jmp .LBB_38_4
.LBB_38_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_38_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_38_3:
    lea r14, [rip + vir_str_37_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_38_5
    jmp .LBB_38_6
.LBB_38_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_38_1
.LBB_38_5:
    jmp .LBB_38_4
.LBB_38_6:
    mov rbx, r14
    jmp .LBB_38_2
.LBB_38_7:
    jmp .LBB_38_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_i32, .-to_i32

.globl to_u8
.type to_u8, @function
.p2align 4
to_u8:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_39_9999
    call __vir_stack_overflow
.LBB_39_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_39_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 255
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_39_3
    jmp .LBB_39_4
.LBB_39_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_39_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_39_3:
    lea r14, [rip + vir_str_38_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_39_5
    jmp .LBB_39_6
.LBB_39_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_39_1
.LBB_39_5:
    jmp .LBB_39_4
.LBB_39_6:
    mov rbx, r14
    jmp .LBB_39_2
.LBB_39_7:
    jmp .LBB_39_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_u8, .-to_u8

.globl to_u16
.type to_u16, @function
.p2align 4
to_u16:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_40_9999
    call __vir_stack_overflow
.LBB_40_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_40_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 65535
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_40_3
    jmp .LBB_40_4
.LBB_40_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_40_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_40_3:
    lea r14, [rip + vir_str_39_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_40_5
    jmp .LBB_40_6
.LBB_40_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_40_1
.LBB_40_5:
    jmp .LBB_40_4
.LBB_40_6:
    mov rbx, r14
    jmp .LBB_40_2
.LBB_40_7:
    jmp .LBB_40_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_u16, .-to_u16

.globl to_u32
.type to_u32, @function
.p2align 4
to_u32:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_41_9999
    call __vir_stack_overflow
.LBB_41_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_41_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    mov r11, 4294967295
    cmp r10, r11
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_41_3
    jmp .LBB_41_4
.LBB_41_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_41_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_41_3:
    lea r14, [rip + vir_str_40_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_41_5
    jmp .LBB_41_6
.LBB_41_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_41_1
.LBB_41_5:
    jmp .LBB_41_4
.LBB_41_6:
    mov rbx, r14
    jmp .LBB_41_2
.LBB_41_7:
    jmp .LBB_41_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_u32, .-to_u32

.globl to_u64
.type to_u64, @function
.p2align 4
to_u64:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_42_9999
    call __vir_stack_overflow
.LBB_42_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_42_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_42_3
    jmp .LBB_42_4
.LBB_42_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_42_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_42_3:
    lea r14, [rip + vir_str_41_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_42_5
    jmp .LBB_42_6
.LBB_42_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_42_1
.LBB_42_5:
    jmp .LBB_42_4
.LBB_42_6:
    mov rbx, r14
    jmp .LBB_42_2
.LBB_42_7:
    jmp .LBB_42_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_u64, .-to_u64

.globl to_f32
.type to_f32, @function
.p2align 4
to_f32:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_43_9999
    call __vir_stack_overflow
.LBB_43_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_43_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, r13
    jmp .LBB_43_1
.LBB_43_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_43_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_43_3:
    jmp .LBB_43_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_f32, .-to_f32

.globl to_f64
.type to_f64, @function
.p2align 4
to_f64:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_44_9999
    call __vir_stack_overflow
.LBB_44_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_44_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, r13
    jmp .LBB_44_1
.LBB_44_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_44_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_44_3:
    jmp .LBB_44_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_f64, .-to_f64

.globl to_bool
.type to_bool, @function
.p2align 4
to_bool:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_45_9999
    call __vir_stack_overflow
.LBB_45_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_45_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    jmp .LBB_45_1
.LBB_45_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_45_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_45_3:
    jmp .LBB_45_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_bool, .-to_bool

.globl parse_int
.type parse_int, @function
.p2align 4
parse_int:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 320
    add r11, rax
    cmp rsp, r11
    ja .LBB_46_9999
    call __vir_stack_overflow
.LBB_46_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 288
.LBB_46_0:
    mov rbx, rdi
    mov r13, 0
    mov r13, 0
    mov qword ptr [rbp - 248], rbx
    mov rbx, 0
    mov r10, qword ptr [rbp - 248]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_46_3
    jmp .LBB_46_4
.LBB_46_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 104]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_46_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_46_3:
    mov rbx, 0
    mov qword ptr [rbp - 104], rbx
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 152], r10
    mov r10, qword ptr [rbp - 264]
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 136], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_4:
    mov rsi, 0
    jmp .LBB_46_6
.LBB_46_5:
    jmp .LBB_46_4
.LBB_46_6:
    mov rdi, qword ptr [rbp - 248]
    mov r13, rax
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_46_8
    jmp .LBB_46_7
.LBB_46_7:
    mov rbx, 1
    mov rbx, rsi
    add rbx, rbx
    mov rsi, rbx
    jmp .LBB_46_6
.LBB_46_8:
    mov rbx, 0
    cmp rsi, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_46_9
    jmp .LBB_46_10
.LBB_46_9:
    mov rbx, 0
    mov qword ptr [rbp - 104], rbx
    mov qword ptr [rbp - 152], rsi
    mov r10, qword ptr [rbp - 264]
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 136], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_10:
    mov rbx, 0
    mov rdx, rbx
    mov rbx, 0
    mov qword ptr [rbp - 208], rbx
    mov rbx, 0
    mov rdi, qword ptr [rbp - 248]
    mov rsi, rbx
    mov r14, rax
    mov rbx, 45
    cmp r14, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_46_12
    jmp .LBB_46_13
.LBB_46_11:
    jmp .LBB_46_10
.LBB_46_12:
    mov rdi, 1
    mov rbx, 1
    jmp .LBB_46_14
.LBB_46_13:
    mov r13, 43
    cmp r14, r13
    sete al
    movzx r13, al
    cmp r13, 0
    jne .LBB_46_15
    mov rbx, rdx
    jmp .LBB_46_16
.LBB_46_14:
    cmp rbx, rsi
    setge al
    movzx r13, al
    cmp r13, 0
    jne .LBB_46_17
    jmp .LBB_46_18
.LBB_46_15:
    mov r13, 1
    mov rbx, r13
    jmp .LBB_46_16
.LBB_46_16:
    mov rdi, qword ptr [rbp - 208]
    jmp .LBB_46_14
.LBB_46_17:
    mov r13, 0
    mov qword ptr [rbp - 104], r13
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], rbx
    mov qword ptr [rbp - 136], rdi
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_18:
    mov r14, 0
    mov r13, 0
    mov qword ptr [rbp - 96], r13
    mov r13, rbx
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 216], r10
    jmp .LBB_46_20
.LBB_46_19:
    jmp .LBB_46_18
.LBB_46_20:
    cmp r13, rsi
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_46_22
    jmp .LBB_46_21
.LBB_46_21:
    mov rdi, qword ptr [rbp - 248]
    mov rsi, r13
    mov rbx, rax
    mov rdx, 48
    cmp rbx, rdx
    setl al
    movzx rdx, al
    mov r10, 1
    mov qword ptr [rbp - 272], r10
    cmp rdx, 0
    jne .LBB_46_52
    jmp .LBB_46_23
.LBB_46_22:
    mov rdx, 0
    mov r10, qword ptr [rbp - 96]
    cmp r10, rdx
    sete al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_46_45
    jmp .LBB_46_46
.LBB_46_23:
    mov rdx, 57
    cmp rbx, rdx
    setg al
    movzx rdx, al
    mov qword ptr [rbp - 160], rdx
    jmp .LBB_46_24
.LBB_46_24:
    mov r10, qword ptr [rbp - 160]
    cmp r10, 0
    jne .LBB_46_25
    jmp .LBB_46_26
.LBB_46_25:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_26:
    mov rdx, 48
    mov rdx, rbx
    sub rdx, rdx
    mov qword ptr [rbp - 88], rdx
    mov rdx, 922337203685477580
    cmp r14, rdx
    setg al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_46_28
    jmp .LBB_46_29
.LBB_46_27:
    jmp .LBB_46_26
.LBB_46_28:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_29:
    mov rdx, 922337203685477580
    cmp r14, rdx
    sete al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_46_31
    jmp .LBB_46_32
.LBB_46_30:
    jmp .LBB_46_29
.LBB_46_31:
    mov rdx, 1
    cmp rdi, rdx
    sete al
    movzx r10, al
    mov qword ptr [rbp - 200], r10
    mov rdx, 8
    mov r10, qword ptr [rbp - 88]
    cmp r10, rdx
    sete al
    movzx rdx, al
    mov rdx, qword ptr [rbp - 200]
    and rdx, rdx
    cmp rdx, 0
    jne .LBB_46_33
    jmp .LBB_46_34
.LBB_46_32:
    mov rdx, 10
    mov rdx, r14
    imul rdx, rdx
    mov r11, qword ptr [rbp - 88]
    add rdx, r11
    mov r14, rdx
    mov rdx, 1
    mov qword ptr [rbp - 96], rdx
    mov rdx, 1
    mov rdx, r13
    add rdx, rdx
    mov r13, rdx
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    jmp .LBB_46_20
.LBB_46_33:
    mov rdx, 1
    mov rdx, r13
    add rdx, rdx
    cmp rdx, rsi
    setne al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_46_35
    jmp .LBB_46_36
.LBB_46_34:
    mov rdx, 0
    cmp rdi, rdx
    sete al
    movzx r10, al
    mov qword ptr [rbp - 192], r10
    mov rdx, 7
    mov r10, qword ptr [rbp - 88]
    cmp r10, rdx
    setg al
    movzx rdx, al
    mov rdx, qword ptr [rbp - 192]
    and rdx, rdx
    cmp rdx, 0
    jne .LBB_46_39
    jmp .LBB_46_40
.LBB_46_35:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_36:
    mov rdx, 0
    mov r10, 9223372036854775807
    mov qword ptr [rbp - 176], r10
    mov r11, qword ptr [rbp - 176]
    sub rdx, r11
    mov r10, 1
    mov qword ptr [rbp - 168], r10
    mov r11, qword ptr [rbp - 168]
    sub rdx, r11
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_37:
    jmp .LBB_46_36
.LBB_46_38:
    jmp .LBB_46_34
.LBB_46_39:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_40:
    mov rdx, 1
    cmp rdi, rdx
    sete al
    movzx r10, al
    mov qword ptr [rbp - 184], r10
    mov rdx, 8
    mov r10, qword ptr [rbp - 88]
    cmp r10, rdx
    setg al
    movzx rdx, al
    mov rdx, qword ptr [rbp - 184]
    and rdx, rdx
    cmp rdx, 0
    jne .LBB_46_42
    jmp .LBB_46_43
.LBB_46_41:
    jmp .LBB_46_40
.LBB_46_42:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_43:
    jmp .LBB_46_32
.LBB_46_44:
    jmp .LBB_46_43
.LBB_46_45:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_46:
    mov rdx, 1
    cmp rdi, rdx
    sete al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_46_48
    jmp .LBB_46_49
.LBB_46_47:
    jmp .LBB_46_46
.LBB_46_48:
    mov rdx, 0
    sub rdx, r14
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_49:
    mov qword ptr [rbp - 104], r14
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_50:
    jmp .LBB_46_49
.LBB_46_51:
    mov qword ptr [rbp - 104], rdx
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 152], r10
    mov r10, qword ptr [rbp - 264]
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 136], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_46_1
.LBB_46_52:
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 160], r10
    jmp .LBB_46_24
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size parse_int, .-parse_int

.globl parse_float
.type parse_float, @function
.p2align 4
parse_float:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_47_9999
    call __vir_stack_overflow
.LBB_47_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_47_0:
    mov rbx, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    jmp .LBB_47_1
.LBB_47_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_47_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_47_3:
    jmp .LBB_47_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size parse_float, .-parse_float

.globl digit_value
.type digit_value, @function
.p2align 4
digit_value:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_48_9999
    call __vir_stack_overflow
.LBB_48_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_48_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 48
    cmp r13, rbx
    setge al
    movzx r14, al
    mov rbx, 57
    cmp r13, rbx
    setle al
    movzx rbx, al
    mov rbx, r14
    and rbx, rbx
    cmp rbx, 0
    jne .LBB_48_3
    jmp .LBB_48_4
.LBB_48_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_48_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_48_3:
    mov r14, 48
    mov r14, r13
    sub r14, r14
    mov rbx, r14
    jmp .LBB_48_1
.LBB_48_4:
    mov r14, 65
    cmp r13, r14
    setge al
    movzx rdi, al
    mov r14, 70
    cmp r13, r14
    setle al
    movzx r14, al
    mov r14, rdi
    and r14, r14
    cmp r14, 0
    jne .LBB_48_6
    jmp .LBB_48_7
.LBB_48_5:
    jmp .LBB_48_4
.LBB_48_6:
    mov r14, 65
    mov rdi, r13
    sub rdi, r14
    mov r14, 10
    mov r14, rdi
    add r14, r14
    mov rbx, r14
    jmp .LBB_48_1
.LBB_48_7:
    mov r14, 97
    cmp r13, r14
    setge al
    movzx rdi, al
    mov r14, 102
    cmp r13, r14
    setle al
    movzx r14, al
    mov r14, rdi
    and r14, r14
    cmp r14, 0
    jne .LBB_48_9
    jmp .LBB_48_10
.LBB_48_8:
    jmp .LBB_48_7
.LBB_48_9:
    mov r14, 97
    mov r14, r13
    sub r14, r14
    mov r13, 10
    mov r13, r14
    add r13, r13
    mov rbx, r13
    jmp .LBB_48_1
.LBB_48_10:
    mov r13, -1
    mov rbx, r13
    jmp .LBB_48_1
.LBB_48_11:
    jmp .LBB_48_10
.LBB_48_12:
    mov rbx, r13
    jmp .LBB_48_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size digit_value, .-digit_value

.globl panic
.type panic, @function
.p2align 4
panic:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_49_9999
    call __vir_stack_overflow
.LBB_49_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_49_0:
    mov r14, rdi
    mov rbx, 0
    mov r13, 0
    mov rdi, r14
    mov r13, rax
    mov r13, 1
    mov rdi, r13
    jmp .LBB_49_1
.LBB_49_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_49_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size panic, .-panic

.globl to_i8
.type to_i8, @function
.p2align 4
to_i8:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_85_9999
    call __vir_stack_overflow
.LBB_85_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_85_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, -128
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 127
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_85_3
    jmp .LBB_85_4
.LBB_85_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_85_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_85_3:
    lea r14, [rip + vir_str_84_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_85_5
    jmp .LBB_85_6
.LBB_85_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_85_1
.LBB_85_5:
    jmp .LBB_85_4
.LBB_85_6:
    mov rbx, r14
    jmp .LBB_85_2
.LBB_85_7:
    jmp .LBB_85_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_i8, .-to_i8

.globl to_i16
.type to_i16, @function
.p2align 4
to_i16:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_86_9999
    call __vir_stack_overflow
.LBB_86_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_86_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, -32768
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 32767
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_86_3
    jmp .LBB_86_4
.LBB_86_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_86_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_86_3:
    lea r14, [rip + vir_str_85_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_86_5
    jmp .LBB_86_6
.LBB_86_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_86_1
.LBB_86_5:
    jmp .LBB_86_4
.LBB_86_6:
    mov rbx, r14
    jmp .LBB_86_2
.LBB_86_7:
    jmp .LBB_86_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_i16, .-to_i16

.globl to_i32
.type to_i32, @function
.p2align 4
to_i32:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_87_9999
    call __vir_stack_overflow
.LBB_87_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_87_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, -2147483648
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 2147483647
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_87_3
    jmp .LBB_87_4
.LBB_87_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_87_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_87_3:
    lea r14, [rip + vir_str_86_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_87_5
    jmp .LBB_87_6
.LBB_87_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_87_1
.LBB_87_5:
    jmp .LBB_87_4
.LBB_87_6:
    mov rbx, r14
    jmp .LBB_87_2
.LBB_87_7:
    jmp .LBB_87_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_i32, .-to_i32

.globl to_u8
.type to_u8, @function
.p2align 4
to_u8:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_88_9999
    call __vir_stack_overflow
.LBB_88_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_88_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 255
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_88_3
    jmp .LBB_88_4
.LBB_88_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_88_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_88_3:
    lea r14, [rip + vir_str_87_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_88_5
    jmp .LBB_88_6
.LBB_88_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_88_1
.LBB_88_5:
    jmp .LBB_88_4
.LBB_88_6:
    mov rbx, r14
    jmp .LBB_88_2
.LBB_88_7:
    jmp .LBB_88_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_u8, .-to_u8

.globl to_u16
.type to_u16, @function
.p2align 4
to_u16:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_89_9999
    call __vir_stack_overflow
.LBB_89_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_89_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    cmp r10, 65535
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_89_3
    jmp .LBB_89_4
.LBB_89_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_89_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_89_3:
    lea r14, [rip + vir_str_88_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_89_5
    jmp .LBB_89_6
.LBB_89_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_89_1
.LBB_89_5:
    jmp .LBB_89_4
.LBB_89_6:
    mov rbx, r14
    jmp .LBB_89_2
.LBB_89_7:
    jmp .LBB_89_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_u16, .-to_u16

.globl to_u32
.type to_u32, @function
.p2align 4
to_u32:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_90_9999
    call __vir_stack_overflow
.LBB_90_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_90_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 88]
    mov r11, 4294967295
    cmp r10, r11
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_90_3
    jmp .LBB_90_4
.LBB_90_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_90_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_90_3:
    lea r14, [rip + vir_str_89_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_90_5
    jmp .LBB_90_6
.LBB_90_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_90_1
.LBB_90_5:
    jmp .LBB_90_4
.LBB_90_6:
    mov rbx, r14
    jmp .LBB_90_2
.LBB_90_7:
    jmp .LBB_90_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_u32, .-to_u32

.globl to_u64
.type to_u64, @function
.p2align 4
to_u64:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_91_9999
    call __vir_stack_overflow
.LBB_91_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_91_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_91_3
    jmp .LBB_91_4
.LBB_91_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_91_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_91_3:
    lea r14, [rip + vir_str_90_1]
    mov r12, 0
    mov rdi, r14
    call panic
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_91_5
    jmp .LBB_91_6
.LBB_91_4:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_91_1
.LBB_91_5:
    jmp .LBB_91_4
.LBB_91_6:
    mov rbx, r14
    jmp .LBB_91_2
.LBB_91_7:
    jmp .LBB_91_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_u64, .-to_u64

.globl to_f32
.type to_f32, @function
.p2align 4
to_f32:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_92_9999
    call __vir_stack_overflow
.LBB_92_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_92_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, r13
    jmp .LBB_92_1
.LBB_92_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_92_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_92_3:
    jmp .LBB_92_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_f32, .-to_f32

.globl to_f64
.type to_f64, @function
.p2align 4
to_f64:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_93_9999
    call __vir_stack_overflow
.LBB_93_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_93_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, r13
    jmp .LBB_93_1
.LBB_93_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_93_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_93_3:
    jmp .LBB_93_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_f64, .-to_f64

.globl to_bool
.type to_bool, @function
.p2align 4
to_bool:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_94_9999
    call __vir_stack_overflow
.LBB_94_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_94_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    jmp .LBB_94_1
.LBB_94_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_94_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_94_3:
    jmp .LBB_94_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size to_bool, .-to_bool

.globl parse_int
.type parse_int, @function
.p2align 4
parse_int:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 320
    add r11, rax
    cmp rsp, r11
    ja .LBB_95_9999
    call __vir_stack_overflow
.LBB_95_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 288
.LBB_95_0:
    mov rbx, rdi
    mov r13, 0
    mov r13, 0
    mov qword ptr [rbp - 248], rbx
    mov rbx, 0
    mov r10, qword ptr [rbp - 248]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_95_3
    jmp .LBB_95_4
.LBB_95_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 104]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_95_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_95_3:
    mov rbx, 0
    mov qword ptr [rbp - 104], rbx
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 152], r10
    mov r10, qword ptr [rbp - 264]
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 136], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_4:
    mov rsi, 0
    jmp .LBB_95_6
.LBB_95_5:
    jmp .LBB_95_4
.LBB_95_6:
    mov rdi, qword ptr [rbp - 248]
    mov r13, rax
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_95_8
    jmp .LBB_95_7
.LBB_95_7:
    mov rbx, 1
    mov rbx, rsi
    add rbx, rbx
    mov rsi, rbx
    jmp .LBB_95_6
.LBB_95_8:
    mov rbx, 0
    cmp rsi, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_95_9
    jmp .LBB_95_10
.LBB_95_9:
    mov rbx, 0
    mov qword ptr [rbp - 104], rbx
    mov qword ptr [rbp - 152], rsi
    mov r10, qword ptr [rbp - 264]
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 136], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_10:
    mov rbx, 0
    mov rdx, rbx
    mov rbx, 0
    mov qword ptr [rbp - 208], rbx
    mov rbx, 0
    mov rdi, qword ptr [rbp - 248]
    mov rsi, rbx
    mov r14, rax
    mov rbx, 45
    cmp r14, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_95_12
    jmp .LBB_95_13
.LBB_95_11:
    jmp .LBB_95_10
.LBB_95_12:
    mov rdi, 1
    mov rbx, 1
    jmp .LBB_95_14
.LBB_95_13:
    mov r13, 43
    cmp r14, r13
    sete al
    movzx r13, al
    cmp r13, 0
    jne .LBB_95_15
    mov rbx, rdx
    jmp .LBB_95_16
.LBB_95_14:
    cmp rbx, rsi
    setge al
    movzx r13, al
    cmp r13, 0
    jne .LBB_95_17
    jmp .LBB_95_18
.LBB_95_15:
    mov r13, 1
    mov rbx, r13
    jmp .LBB_95_16
.LBB_95_16:
    mov rdi, qword ptr [rbp - 208]
    jmp .LBB_95_14
.LBB_95_17:
    mov r13, 0
    mov qword ptr [rbp - 104], r13
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], rbx
    mov qword ptr [rbp - 136], rdi
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_18:
    mov r14, 0
    mov r13, 0
    mov qword ptr [rbp - 96], r13
    mov r13, rbx
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 216], r10
    jmp .LBB_95_20
.LBB_95_19:
    jmp .LBB_95_18
.LBB_95_20:
    cmp r13, rsi
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_95_22
    jmp .LBB_95_21
.LBB_95_21:
    mov rdi, qword ptr [rbp - 248]
    mov rsi, r13
    mov rbx, rax
    mov rdx, 48
    cmp rbx, rdx
    setl al
    movzx rdx, al
    mov r10, 1
    mov qword ptr [rbp - 272], r10
    cmp rdx, 0
    jne .LBB_95_52
    jmp .LBB_95_23
.LBB_95_22:
    mov rdx, 0
    mov r10, qword ptr [rbp - 96]
    cmp r10, rdx
    sete al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_95_45
    jmp .LBB_95_46
.LBB_95_23:
    mov rdx, 57
    cmp rbx, rdx
    setg al
    movzx rdx, al
    mov qword ptr [rbp - 160], rdx
    jmp .LBB_95_24
.LBB_95_24:
    mov r10, qword ptr [rbp - 160]
    cmp r10, 0
    jne .LBB_95_25
    jmp .LBB_95_26
.LBB_95_25:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_26:
    mov rdx, 48
    mov rdx, rbx
    sub rdx, rdx
    mov qword ptr [rbp - 88], rdx
    mov rdx, 922337203685477580
    cmp r14, rdx
    setg al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_95_28
    jmp .LBB_95_29
.LBB_95_27:
    jmp .LBB_95_26
.LBB_95_28:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_29:
    mov rdx, 922337203685477580
    cmp r14, rdx
    sete al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_95_31
    jmp .LBB_95_32
.LBB_95_30:
    jmp .LBB_95_29
.LBB_95_31:
    mov rdx, 1
    cmp rdi, rdx
    sete al
    movzx r10, al
    mov qword ptr [rbp - 200], r10
    mov rdx, 8
    mov r10, qword ptr [rbp - 88]
    cmp r10, rdx
    sete al
    movzx rdx, al
    mov rdx, qword ptr [rbp - 200]
    and rdx, rdx
    cmp rdx, 0
    jne .LBB_95_33
    jmp .LBB_95_34
.LBB_95_32:
    mov rdx, 10
    mov rdx, r14
    imul rdx, rdx
    mov r11, qword ptr [rbp - 88]
    add rdx, r11
    mov r14, rdx
    mov rdx, 1
    mov qword ptr [rbp - 96], rdx
    mov rdx, 1
    mov rdx, r13
    add rdx, rdx
    mov r13, rdx
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    jmp .LBB_95_20
.LBB_95_33:
    mov rdx, 1
    mov rdx, r13
    add rdx, rdx
    cmp rdx, rsi
    setne al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_95_35
    jmp .LBB_95_36
.LBB_95_34:
    mov rdx, 0
    cmp rdi, rdx
    sete al
    movzx r10, al
    mov qword ptr [rbp - 192], r10
    mov rdx, 7
    mov r10, qword ptr [rbp - 88]
    cmp r10, rdx
    setg al
    movzx rdx, al
    mov rdx, qword ptr [rbp - 192]
    and rdx, rdx
    cmp rdx, 0
    jne .LBB_95_39
    jmp .LBB_95_40
.LBB_95_35:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_36:
    mov rdx, 0
    mov r10, 9223372036854775807
    mov qword ptr [rbp - 176], r10
    mov r11, qword ptr [rbp - 176]
    sub rdx, r11
    mov r10, 1
    mov qword ptr [rbp - 168], r10
    mov r11, qword ptr [rbp - 168]
    sub rdx, r11
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_37:
    jmp .LBB_95_36
.LBB_95_38:
    jmp .LBB_95_34
.LBB_95_39:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_40:
    mov rdx, 1
    cmp rdi, rdx
    sete al
    movzx r10, al
    mov qword ptr [rbp - 184], r10
    mov rdx, 8
    mov r10, qword ptr [rbp - 88]
    cmp r10, rdx
    setg al
    movzx rdx, al
    mov rdx, qword ptr [rbp - 184]
    and rdx, rdx
    cmp rdx, 0
    jne .LBB_95_42
    jmp .LBB_95_43
.LBB_95_41:
    jmp .LBB_95_40
.LBB_95_42:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_43:
    jmp .LBB_95_32
.LBB_95_44:
    jmp .LBB_95_43
.LBB_95_45:
    mov rdx, 0
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_46:
    mov rdx, 1
    cmp rdi, rdx
    sete al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_95_48
    jmp .LBB_95_49
.LBB_95_47:
    jmp .LBB_95_46
.LBB_95_48:
    mov rdx, 0
    sub rdx, r14
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_49:
    mov qword ptr [rbp - 104], r14
    mov qword ptr [rbp - 152], rsi
    mov qword ptr [rbp - 144], r13
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], r14
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_50:
    jmp .LBB_95_49
.LBB_95_51:
    mov qword ptr [rbp - 104], rdx
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 152], r10
    mov r10, qword ptr [rbp - 264]
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 136], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_95_1
.LBB_95_52:
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 160], r10
    jmp .LBB_95_24
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size parse_int, .-parse_int

.globl parse_float
.type parse_float, @function
.p2align 4
parse_float:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_96_9999
    call __vir_stack_overflow
.LBB_96_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_96_0:
    mov rbx, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    jmp .LBB_96_1
.LBB_96_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_96_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_96_3:
    jmp .LBB_96_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size parse_float, .-parse_float

.globl digit_value
.type digit_value, @function
.p2align 4
digit_value:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_97_9999
    call __vir_stack_overflow
.LBB_97_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_97_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 48
    cmp r13, rbx
    setge al
    movzx r14, al
    mov rbx, 57
    cmp r13, rbx
    setle al
    movzx rbx, al
    mov rbx, r14
    and rbx, rbx
    cmp rbx, 0
    jne .LBB_97_3
    jmp .LBB_97_4
.LBB_97_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_97_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_97_3:
    mov r14, 48
    mov r14, r13
    sub r14, r14
    mov rbx, r14
    jmp .LBB_97_1
.LBB_97_4:
    mov r14, 65
    cmp r13, r14
    setge al
    movzx rdi, al
    mov r14, 70
    cmp r13, r14
    setle al
    movzx r14, al
    mov r14, rdi
    and r14, r14
    cmp r14, 0
    jne .LBB_97_6
    jmp .LBB_97_7
.LBB_97_5:
    jmp .LBB_97_4
.LBB_97_6:
    mov r14, 65
    mov rdi, r13
    sub rdi, r14
    mov r14, 10
    mov r14, rdi
    add r14, r14
    mov rbx, r14
    jmp .LBB_97_1
.LBB_97_7:
    mov r14, 97
    cmp r13, r14
    setge al
    movzx rdi, al
    mov r14, 102
    cmp r13, r14
    setle al
    movzx r14, al
    mov r14, rdi
    and r14, r14
    cmp r14, 0
    jne .LBB_97_9
    jmp .LBB_97_10
.LBB_97_8:
    jmp .LBB_97_7
.LBB_97_9:
    mov r14, 97
    mov r14, r13
    sub r14, r14
    mov r13, 10
    mov r13, r14
    add r13, r13
    mov rbx, r13
    jmp .LBB_97_1
.LBB_97_10:
    mov r13, -1
    mov rbx, r13
    jmp .LBB_97_1
.LBB_97_11:
    jmp .LBB_97_10
.LBB_97_12:
    mov rbx, r13
    jmp .LBB_97_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size digit_value, .-digit_value

.globl panic
.type panic, @function
.p2align 4
panic:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_98_9999
    call __vir_stack_overflow
.LBB_98_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_98_0:
    mov r14, rdi
    mov rbx, 0
    mov r13, 0
    mov rdi, r14
    mov r13, rax
    mov r13, 1
    mov rdi, r13
    jmp .LBB_98_1
.LBB_98_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_98_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size panic, .-panic

.globl set_platform_override
.type set_platform_override, @function
.p2align 4
set_platform_override:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_102_9999
    call __vir_stack_overflow
.LBB_102_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_102_0:
    mov r14, rdi
    mov r13, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    mov qword ptr [r10], r14
    jmp .LBB_102_1
.LBB_102_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_102_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size set_platform_override, .-set_platform_override

.globl sys_platform
.type sys_platform, @function
.p2align 4
sys_platform:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_104_9999
    call __vir_stack_overflow
.LBB_104_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_104_0:
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    setge al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_104_3
    jmp .LBB_104_4
.LBB_104_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_104_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_104_3:
    lea r10, [rip + _vir_globals]
    mov rbx, qword ptr [r10]
    mov r13, rbx
    jmp .LBB_104_1
.LBB_104_4:
    mov rbx, rax
    mov r13, rbx
    jmp .LBB_104_1
.LBB_104_5:
    jmp .LBB_104_4
.LBB_104_6:
    mov r13, rbx
    jmp .LBB_104_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_platform, .-sys_platform

.globl darwin_open_flags
.type darwin_open_flags, @function
.p2align 4
darwin_open_flags:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_197_9999
    call __vir_stack_overflow
.LBB_197_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_197_0:
    mov rdx, rdi
    mov rbx, 0
    mov rbx, 0
    mov rsi, 0
    mov rbx, 3
    mov rbx, rdx
    and rbx, rbx
    cmp rbx, 1
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_197_3
    jmp .LBB_197_4
.LBB_197_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 88]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_197_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_197_3:
    mov rbx, 1
    mov rdi, rsi
    or rdi, rbx
    jmp .LBB_197_5
.LBB_197_4:
    mov rbx, 3
    mov rbx, rdx
    and rbx, rbx
    cmp rbx, 2
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_197_6
    mov rdi, rsi
    jmp .LBB_197_7
.LBB_197_5:
    mov r13, rdx
    mov r11, 8
    and r13, r11
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx r14, al
    mov rbx, 512
    mov r13, rdx
    and r13, rbx
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    mov rbx, r14
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_197_8
    mov rbx, rdi
    jmp .LBB_197_9
.LBB_197_6:
    mov r13, 2
    mov r13, rsi
    or r13, r13
    mov rdi, r13
    jmp .LBB_197_7
.LBB_197_7:
    jmp .LBB_197_5
.LBB_197_8:
    mov r13, 512
    mov r13, rdi
    or r13, r13
    mov rbx, r13
    jmp .LBB_197_9
.LBB_197_9:
    mov r14, rdx
    mov r11, 16
    and r14, r11
    mov r13, 0
    cmp r14, r13
    setne al
    movzx r13, al
    mov r14, 1024
    mov rdi, rdx
    and rdi, r14
    mov r14, 0
    cmp rdi, r14
    setne al
    movzx r14, al
    or r13, r14
    cmp r13, 0
    jne .LBB_197_10
    mov r13, rbx
    jmp .LBB_197_11
.LBB_197_10:
    mov r14, 1024
    or rbx, r14
    mov r13, rbx
    jmp .LBB_197_11
.LBB_197_11:
    mov r14, rdx
    mov r11, 32
    and r14, r11
    mov rbx, 0
    cmp r14, rbx
    setne al
    movzx rbx, al
    mov r14, 8
    mov rdi, rdx
    and rdi, r14
    mov r14, 0
    cmp rdi, r14
    setne al
    movzx r14, al
    or rbx, r14
    cmp rbx, 0
    jne .LBB_197_12
    mov rbx, r13
    jmp .LBB_197_13
.LBB_197_12:
    mov r14, 8
    or r13, r14
    mov rbx, r13
    jmp .LBB_197_13
.LBB_197_13:
    mov r14, rdx
    mov r11, 64
    and r14, r11
    mov r13, 0
    cmp r14, r13
    setne al
    movzx r13, al
    mov r14, 2048
    mov rdi, rdx
    and rdi, r14
    mov r14, 0
    cmp rdi, r14
    setne al
    movzx r14, al
    or r13, r14
    cmp r13, 0
    jne .LBB_197_14
    mov r13, rbx
    jmp .LBB_197_15
.LBB_197_14:
    mov r14, 2048
    or rbx, r14
    mov r13, rbx
    jmp .LBB_197_15
.LBB_197_15:
    mov qword ptr [rbp - 88], r13
    jmp .LBB_197_1
.LBB_197_16:
    jmp .LBB_197_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size darwin_open_flags, .-darwin_open_flags

.globl linux_open_flags
.type linux_open_flags, @function
.p2align 4
linux_open_flags:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_198_9999
    call __vir_stack_overflow
.LBB_198_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_198_0:
    mov rdx, rdi
    mov rbx, 0
    mov rbx, 0
    mov rsi, 0
    mov rbx, 3
    mov rbx, rdx
    and rbx, rbx
    cmp rbx, 1
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_198_3
    jmp .LBB_198_4
.LBB_198_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 88]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_198_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_198_3:
    mov rbx, 1
    mov rdi, rsi
    or rdi, rbx
    jmp .LBB_198_5
.LBB_198_4:
    mov rbx, 3
    mov rbx, rdx
    and rbx, rbx
    cmp rbx, 2
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_198_6
    mov rdi, rsi
    jmp .LBB_198_7
.LBB_198_5:
    mov r13, rdx
    mov r11, 8
    and r13, r11
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx r14, al
    mov rbx, 512
    mov r13, rdx
    and r13, rbx
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    mov rbx, r14
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_198_8
    mov rbx, rdi
    jmp .LBB_198_9
.LBB_198_6:
    mov r13, 2
    mov r13, rsi
    or r13, r13
    mov rdi, r13
    jmp .LBB_198_7
.LBB_198_7:
    jmp .LBB_198_5
.LBB_198_8:
    mov r13, 64
    mov r13, rdi
    or r13, r13
    mov rbx, r13
    jmp .LBB_198_9
.LBB_198_9:
    mov r14, rdx
    mov r11, 16
    and r14, r11
    mov r13, 0
    cmp r14, r13
    setne al
    movzx r13, al
    mov r14, 1024
    mov rdi, rdx
    and rdi, r14
    mov r14, 0
    cmp rdi, r14
    setne al
    movzx r14, al
    or r13, r14
    cmp r13, 0
    jne .LBB_198_10
    mov r13, rbx
    jmp .LBB_198_11
.LBB_198_10:
    mov r14, 512
    or rbx, r14
    mov r13, rbx
    jmp .LBB_198_11
.LBB_198_11:
    mov r14, rdx
    mov r11, 32
    and r14, r11
    mov rbx, 0
    cmp r14, rbx
    setne al
    movzx rbx, al
    mov r14, 8
    mov rdi, rdx
    and rdi, r14
    mov r14, 0
    cmp rdi, r14
    setne al
    movzx r14, al
    or rbx, r14
    cmp rbx, 0
    jne .LBB_198_12
    mov rbx, r13
    jmp .LBB_198_13
.LBB_198_12:
    mov r14, 1024
    or r13, r14
    mov rbx, r13
    jmp .LBB_198_13
.LBB_198_13:
    mov r14, rdx
    mov r11, 64
    and r14, r11
    mov r13, 0
    cmp r14, r13
    setne al
    movzx r13, al
    mov r14, 2048
    mov rdi, rdx
    and rdi, r14
    mov r14, 0
    cmp rdi, r14
    setne al
    movzx r14, al
    or r13, r14
    cmp r13, 0
    jne .LBB_198_14
    mov r13, rbx
    jmp .LBB_198_15
.LBB_198_14:
    mov r14, 128
    or rbx, r14
    mov r13, rbx
    jmp .LBB_198_15
.LBB_198_15:
    mov qword ptr [rbp - 88], r13
    jmp .LBB_198_1
.LBB_198_16:
    jmp .LBB_198_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size linux_open_flags, .-linux_open_flags

.globl sys_exit
.type sys_exit, @function
.p2align 4
sys_exit:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_217_9999
    call __vir_stack_overflow
.LBB_217_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_217_0:
    mov qword ptr [rbp - 104], rdi
    mov r10, 0
    mov qword ptr [rbp - 112], r10
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 96], r12
    mov r10, qword ptr [rbp - 96]
    cmp r10, 0
    je .LBB_217_3
    jmp .LBB_217_4
.LBB_217_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 112]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_217_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_217_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_217_5
    jmp .LBB_217_6
.LBB_217_4:
    mov r14, qword ptr [rbp - 96]
    jmp .LBB_217_2
.LBB_217_5:
    mov rbx, 93
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 104]
    mov rbx, rax
    jmp .LBB_217_7
.LBB_217_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_217_8
    jmp .LBB_217_9
.LBB_217_7:
    jmp .LBB_217_1
.LBB_217_8:
    mov rbx, 60
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 104]
    mov rbx, rax
    jmp .LBB_217_10
.LBB_217_9:
    mov rdi, 33554433
    mov rsi, qword ptr [rbp - 104]
    mov rbx, rax
    jmp .LBB_217_10
.LBB_217_10:
    jmp .LBB_217_7
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_exit, .-sys_exit

.globl sys_getpid
.type sys_getpid, @function
.p2align 4
sys_getpid:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 144
    add r11, rax
    cmp rsp, r11
    ja .LBB_218_9999
    call __vir_stack_overflow
.LBB_218_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 112
.LBB_218_0:
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 104], r12
    mov r10, qword ptr [rbp - 104]
    cmp r10, 0
    je .LBB_218_3
    jmp .LBB_218_4
.LBB_218_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_218_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_218_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_218_5
    jmp .LBB_218_6
.LBB_218_4:
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_218_2
.LBB_218_5:
    mov rbx, 172
    mov rdi, rbx
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_218_1
.LBB_218_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_218_9
    jmp .LBB_218_10
.LBB_218_7:
    mov r14, rbx
    jmp .LBB_218_1
.LBB_218_8:
    jmp .LBB_218_7
.LBB_218_9:
    mov r13, 39
    mov rdi, r13
    mov r13, rax
    mov r14, r13
    jmp .LBB_218_1
.LBB_218_10:
    mov rdi, 33554452
    mov r13, rax
    mov r14, r13
    jmp .LBB_218_1
.LBB_218_11:
    jmp .LBB_218_7
.LBB_218_12:
    jmp .LBB_218_11
.LBB_218_13:
    jmp .LBB_218_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_getpid, .-sys_getpid

.globl sys_fork
.type sys_fork, @function
.p2align 4
sys_fork:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 192
    add r11, rax
    cmp rsp, r11
    ja .LBB_219_9999
    call __vir_stack_overflow
.LBB_219_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 160
.LBB_219_0:
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 144], r12
    mov r10, qword ptr [rbp - 144]
    cmp r10, 0
    je .LBB_219_3
    jmp .LBB_219_4
.LBB_219_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_219_2:
    mov r12, qword ptr [rbp - 112]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_219_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 96], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 96]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_219_5
    jmp .LBB_219_6
.LBB_219_4:
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_219_2
.LBB_219_5:
    mov r10, 220
    mov qword ptr [rbp - 136], r10
    mov r10, 17
    mov qword ptr [rbp - 128], r10
    mov r10, 0
    mov qword ptr [rbp - 120], r10
    mov r10, 0
    mov qword ptr [rbp - 104], r10
    mov r10, 0
    mov qword ptr [rbp - 88], r10
    mov rbx, 0
    mov rdi, qword ptr [rbp - 136]
    mov rsi, qword ptr [rbp - 128]
    mov rdx, qword ptr [rbp - 120]
    mov rcx, qword ptr [rbp - 104]
    mov r8, qword ptr [rbp - 88]
    mov r9, rbx
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_219_1
.LBB_219_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_219_9
    jmp .LBB_219_10
.LBB_219_7:
    mov r14, rbx
    jmp .LBB_219_1
.LBB_219_8:
    jmp .LBB_219_7
.LBB_219_9:
    mov r13, 57
    mov rdi, r13
    mov r13, rax
    mov r14, r13
    jmp .LBB_219_1
.LBB_219_10:
    mov rdi, 33554434
    mov r13, rax
    mov r14, r13
    jmp .LBB_219_1
.LBB_219_11:
    jmp .LBB_219_7
.LBB_219_12:
    jmp .LBB_219_11
.LBB_219_13:
    jmp .LBB_219_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_fork, .-sys_fork

.globl sys_kill
.type sys_kill, @function
.p2align 4
sys_kill:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_220_9999
    call __vir_stack_overflow
.LBB_220_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_220_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_220_3
    jmp .LBB_220_4
.LBB_220_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_220_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_220_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_220_5
    jmp .LBB_220_6
.LBB_220_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_220_2
.LBB_220_5:
    mov rbx, 129
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_220_1
.LBB_220_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_220_9
    jmp .LBB_220_10
.LBB_220_7:
    mov r14, rbx
    jmp .LBB_220_1
.LBB_220_8:
    jmp .LBB_220_7
.LBB_220_9:
    mov r13, 62
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_220_1
.LBB_220_10:
    mov rdi, 33554469
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_220_1
.LBB_220_11:
    jmp .LBB_220_7
.LBB_220_12:
    jmp .LBB_220_11
.LBB_220_13:
    jmp .LBB_220_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_kill, .-sys_kill

.globl sys_wait4
.type sys_wait4, @function
.p2align 4
sys_wait4:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 192
    add r11, rax
    cmp rsp, r11
    ja .LBB_221_9999
    call __vir_stack_overflow
.LBB_221_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 160
.LBB_221_0:
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 128], rsi
    mov qword ptr [rbp - 120], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 144], r12
    mov r10, qword ptr [rbp - 144]
    cmp r10, 0
    je .LBB_221_3
    jmp .LBB_221_4
.LBB_221_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_221_2:
    mov r12, qword ptr [rbp - 104]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_221_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 96], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 96]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_221_5
    jmp .LBB_221_6
.LBB_221_4:
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 104], r10
    jmp .LBB_221_2
.LBB_221_5:
    mov r10, 260
    mov qword ptr [rbp - 88], r10
    mov rbx, 0
    mov rdi, qword ptr [rbp - 88]
    mov rsi, qword ptr [rbp - 136]
    mov rdx, qword ptr [rbp - 128]
    mov rcx, qword ptr [rbp - 120]
    mov r8, rbx
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_221_1
.LBB_221_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_221_9
    jmp .LBB_221_10
.LBB_221_7:
    mov r14, qword ptr [rbp - 112]
    jmp .LBB_221_1
.LBB_221_8:
    jmp .LBB_221_7
.LBB_221_9:
    mov r13, 61
    mov rbx, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 136]
    mov rdx, qword ptr [rbp - 128]
    mov rcx, qword ptr [rbp - 120]
    mov r8, rbx
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_221_1
.LBB_221_10:
    mov rbx, 0
    mov rdi, 33554439
    mov rsi, qword ptr [rbp - 136]
    mov rdx, qword ptr [rbp - 128]
    mov rcx, qword ptr [rbp - 120]
    mov r8, rbx
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_221_1
.LBB_221_11:
    jmp .LBB_221_7
.LBB_221_12:
    jmp .LBB_221_11
.LBB_221_13:
    jmp .LBB_221_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_wait4, .-sys_wait4

.globl sys_execve
.type sys_execve, @function
.p2align 4
sys_execve:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_222_9999
    call __vir_stack_overflow
.LBB_222_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_222_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 104], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_222_3
    jmp .LBB_222_4
.LBB_222_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_222_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_222_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_222_5
    jmp .LBB_222_6
.LBB_222_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_222_2
.LBB_222_5:
    mov rbx, 221
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_222_1
.LBB_222_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_222_9
    jmp .LBB_222_10
.LBB_222_7:
    mov r14, rbx
    jmp .LBB_222_1
.LBB_222_8:
    jmp .LBB_222_7
.LBB_222_9:
    mov r13, 59
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_222_1
.LBB_222_10:
    mov rdi, 33554491
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_222_1
.LBB_222_11:
    jmp .LBB_222_7
.LBB_222_12:
    jmp .LBB_222_11
.LBB_222_13:
    jmp .LBB_222_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_execve, .-sys_execve

.globl sys_read
.type sys_read, @function
.p2align 4
sys_read:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_223_9999
    call __vir_stack_overflow
.LBB_223_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_223_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 104], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_223_3
    jmp .LBB_223_4
.LBB_223_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_223_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_223_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_223_5
    jmp .LBB_223_6
.LBB_223_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_223_2
.LBB_223_5:
    mov rbx, 63
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_223_1
.LBB_223_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_223_9
    jmp .LBB_223_10
.LBB_223_7:
    mov r14, rbx
    jmp .LBB_223_1
.LBB_223_8:
    jmp .LBB_223_7
.LBB_223_9:
    mov r13, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_223_1
.LBB_223_10:
    mov rdi, 33554435
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_223_1
.LBB_223_11:
    jmp .LBB_223_7
.LBB_223_12:
    jmp .LBB_223_11
.LBB_223_13:
    jmp .LBB_223_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_read, .-sys_read

.globl sys_write
.type sys_write, @function
.p2align 4
sys_write:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_224_9999
    call __vir_stack_overflow
.LBB_224_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_224_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 104], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_224_3
    jmp .LBB_224_4
.LBB_224_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_224_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_224_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_224_5
    jmp .LBB_224_6
.LBB_224_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_224_2
.LBB_224_5:
    mov rbx, 64
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_224_1
.LBB_224_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_224_9
    jmp .LBB_224_10
.LBB_224_7:
    mov r14, rbx
    jmp .LBB_224_1
.LBB_224_8:
    jmp .LBB_224_7
.LBB_224_9:
    mov r13, 1
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_224_1
.LBB_224_10:
    mov rdi, 33554436
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_224_1
.LBB_224_11:
    jmp .LBB_224_7
.LBB_224_12:
    jmp .LBB_224_11
.LBB_224_13:
    jmp .LBB_224_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_write, .-sys_write

.globl sys_open
.type sys_open, @function
.p2align 4
sys_open:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 192
    add r11, rax
    cmp rsp, r11
    ja .LBB_225_9999
    call __vir_stack_overflow
.LBB_225_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 160
.LBB_225_0:
    mov qword ptr [rbp - 136], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 128], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 144], r12
    mov r10, qword ptr [rbp - 144]
    cmp r10, 0
    je .LBB_225_3
    jmp .LBB_225_4
.LBB_225_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 88]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_225_2:
    mov r12, qword ptr [rbp - 120]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_225_3:
    cmp r13, 2
    sete al
    movzx r14, al
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, r14
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_225_5
    jmp .LBB_225_6
.LBB_225_4:
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 120], r10
    jmp .LBB_225_2
.LBB_225_5:
    mov r12, 0
    mov rdi, qword ptr [rbp - 112]
    call linux_open_flags
    mov r14, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_225_8
    jmp .LBB_225_9
.LBB_225_6:
    cmp r13, 3
    sete al
    movzx r13, al
    cmp r13, 0
    jne .LBB_225_11
    jmp .LBB_225_12
.LBB_225_7:
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 88], r10
    jmp .LBB_225_1
.LBB_225_8:
    mov r13, 56
    mov rdi, r13
    mov rsi, -100
    mov rdx, qword ptr [rbp - 136]
    mov rcx, r14
    mov r8, qword ptr [rbp - 128]
    mov r13, rax
    mov qword ptr [rbp - 88], r13
    jmp .LBB_225_1
.LBB_225_9:
    mov qword ptr [rbp - 120], rbx
    jmp .LBB_225_2
.LBB_225_10:
    jmp .LBB_225_7
.LBB_225_11:
    mov r12, 0
    mov rdi, qword ptr [rbp - 112]
    call linux_open_flags
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_225_14
    jmp .LBB_225_15
.LBB_225_12:
    mov r12, 0
    mov rdi, qword ptr [rbp - 112]
    call darwin_open_flags
    mov qword ptr [rbp - 104], rax
    mov qword ptr [rbp - 96], r12
    mov r10, qword ptr [rbp - 96]
    cmp r10, 0
    je .LBB_225_17
    jmp .LBB_225_18
.LBB_225_13:
    jmp .LBB_225_7
.LBB_225_14:
    mov rbx, 257
    mov rdi, rbx
    mov rsi, -100
    mov rdx, qword ptr [rbp - 136]
    mov rcx, r13
    mov r8, qword ptr [rbp - 128]
    mov rbx, rax
    mov qword ptr [rbp - 88], rbx
    jmp .LBB_225_1
.LBB_225_15:
    mov qword ptr [rbp - 120], r14
    jmp .LBB_225_2
.LBB_225_16:
    jmp .LBB_225_13
.LBB_225_17:
    mov rbx, qword ptr [rbp - 104]
    mov rdi, 33554437
    mov rsi, qword ptr [rbp - 136]
    mov rdx, rbx
    mov rcx, qword ptr [rbp - 128]
    mov rbx, rax
    mov qword ptr [rbp - 88], rbx
    jmp .LBB_225_1
.LBB_225_18:
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 120], r10
    jmp .LBB_225_2
.LBB_225_19:
    jmp .LBB_225_13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_open, .-sys_open

.globl sys_close
.type sys_close, @function
.p2align 4
sys_close:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_226_9999
    call __vir_stack_overflow
.LBB_226_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_226_0:
    mov qword ptr [rbp - 104], rdi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 112], r12
    mov r10, qword ptr [rbp - 112]
    cmp r10, 0
    je .LBB_226_3
    jmp .LBB_226_4
.LBB_226_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_226_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_226_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_226_5
    jmp .LBB_226_6
.LBB_226_4:
    mov r10, qword ptr [rbp - 112]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_226_2
.LBB_226_5:
    mov rbx, 57
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_226_1
.LBB_226_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_226_9
    jmp .LBB_226_10
.LBB_226_7:
    mov r14, rbx
    jmp .LBB_226_1
.LBB_226_8:
    jmp .LBB_226_7
.LBB_226_9:
    mov r13, 3
    mov rdi, r13
    mov rsi, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_226_1
.LBB_226_10:
    mov rdi, 33554438
    mov rsi, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_226_1
.LBB_226_11:
    jmp .LBB_226_7
.LBB_226_12:
    jmp .LBB_226_11
.LBB_226_13:
    jmp .LBB_226_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_close, .-sys_close

.globl sys_lseek
.type sys_lseek, @function
.p2align 4
sys_lseek:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_227_9999
    call __vir_stack_overflow
.LBB_227_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_227_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 104], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_227_3
    jmp .LBB_227_4
.LBB_227_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_227_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_227_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_227_5
    jmp .LBB_227_6
.LBB_227_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_227_2
.LBB_227_5:
    mov rbx, 62
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_227_1
.LBB_227_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_227_9
    jmp .LBB_227_10
.LBB_227_7:
    mov r14, rbx
    jmp .LBB_227_1
.LBB_227_8:
    jmp .LBB_227_7
.LBB_227_9:
    mov r13, 8
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_227_1
.LBB_227_10:
    mov rdi, 33554631
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_227_1
.LBB_227_11:
    jmp .LBB_227_7
.LBB_227_12:
    jmp .LBB_227_11
.LBB_227_13:
    jmp .LBB_227_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_lseek, .-sys_lseek

.globl sys_fstat
.type sys_fstat, @function
.p2align 4
sys_fstat:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_228_9999
    call __vir_stack_overflow
.LBB_228_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_228_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_228_3
    jmp .LBB_228_4
.LBB_228_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_228_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_228_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_228_5
    jmp .LBB_228_6
.LBB_228_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_228_2
.LBB_228_5:
    mov rbx, 80
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_228_1
.LBB_228_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_228_9
    jmp .LBB_228_10
.LBB_228_7:
    mov r14, rbx
    jmp .LBB_228_1
.LBB_228_8:
    jmp .LBB_228_7
.LBB_228_9:
    mov r13, 5
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_228_1
.LBB_228_10:
    mov rdi, 33554771
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_228_1
.LBB_228_11:
    jmp .LBB_228_7
.LBB_228_12:
    jmp .LBB_228_11
.LBB_228_13:
    jmp .LBB_228_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_fstat, .-sys_fstat

.globl sys_ftruncate
.type sys_ftruncate, @function
.p2align 4
sys_ftruncate:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_229_9999
    call __vir_stack_overflow
.LBB_229_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_229_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_229_3
    jmp .LBB_229_4
.LBB_229_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_229_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_229_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_229_5
    jmp .LBB_229_6
.LBB_229_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_229_2
.LBB_229_5:
    mov rbx, 46
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_229_1
.LBB_229_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_229_9
    jmp .LBB_229_10
.LBB_229_7:
    mov r14, rbx
    jmp .LBB_229_1
.LBB_229_8:
    jmp .LBB_229_7
.LBB_229_9:
    mov r13, 77
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_229_1
.LBB_229_10:
    mov rdi, 33554633
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_229_1
.LBB_229_11:
    jmp .LBB_229_7
.LBB_229_12:
    jmp .LBB_229_11
.LBB_229_13:
    jmp .LBB_229_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_ftruncate, .-sys_ftruncate

.globl sys_unlink
.type sys_unlink, @function
.p2align 4
sys_unlink:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_230_9999
    call __vir_stack_overflow
.LBB_230_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_230_0:
    mov qword ptr [rbp - 112], rdi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_230_3
    jmp .LBB_230_4
.LBB_230_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_230_2:
    mov r12, qword ptr [rbp - 104]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_230_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 96], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 96]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_230_5
    jmp .LBB_230_6
.LBB_230_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 104], r10
    jmp .LBB_230_2
.LBB_230_5:
    mov r10, 35
    mov qword ptr [rbp - 88], r10
    mov rbx, 0
    mov rdi, qword ptr [rbp - 88]
    mov rsi, -100
    mov rdx, qword ptr [rbp - 112]
    mov rcx, rbx
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_230_1
.LBB_230_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_230_9
    jmp .LBB_230_10
.LBB_230_7:
    mov r14, rbx
    jmp .LBB_230_1
.LBB_230_8:
    jmp .LBB_230_7
.LBB_230_9:
    mov r13, 87
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov r13, rax
    mov r14, r13
    jmp .LBB_230_1
.LBB_230_10:
    mov rdi, 33554442
    mov rsi, qword ptr [rbp - 112]
    mov r13, rax
    mov r14, r13
    jmp .LBB_230_1
.LBB_230_11:
    jmp .LBB_230_7
.LBB_230_12:
    jmp .LBB_230_11
.LBB_230_13:
    jmp .LBB_230_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_unlink, .-sys_unlink

.globl sys_rename
.type sys_rename, @function
.p2align 4
sys_rename:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_231_9999
    call __vir_stack_overflow
.LBB_231_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_231_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_231_3
    jmp .LBB_231_4
.LBB_231_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_231_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_231_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_231_5
    jmp .LBB_231_6
.LBB_231_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_231_2
.LBB_231_5:
    mov rbx, 38
    mov rdi, rbx
    mov rsi, -100
    mov rdx, qword ptr [rbp - 112]
    mov rcx, -100
    mov r8, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_231_1
.LBB_231_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_231_9
    jmp .LBB_231_10
.LBB_231_7:
    mov r14, rbx
    jmp .LBB_231_1
.LBB_231_8:
    jmp .LBB_231_7
.LBB_231_9:
    mov r13, 82
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_231_1
.LBB_231_10:
    mov rdi, 33554560
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_231_1
.LBB_231_11:
    jmp .LBB_231_7
.LBB_231_12:
    jmp .LBB_231_11
.LBB_231_13:
    jmp .LBB_231_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_rename, .-sys_rename

.globl sys_mkdir
.type sys_mkdir, @function
.p2align 4
sys_mkdir:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_232_9999
    call __vir_stack_overflow
.LBB_232_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_232_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_232_3
    jmp .LBB_232_4
.LBB_232_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_232_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_232_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_232_5
    jmp .LBB_232_6
.LBB_232_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_232_2
.LBB_232_5:
    mov rbx, 34
    mov rdi, rbx
    mov rsi, -100
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_232_1
.LBB_232_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_232_9
    jmp .LBB_232_10
.LBB_232_7:
    mov r14, rbx
    jmp .LBB_232_1
.LBB_232_8:
    jmp .LBB_232_7
.LBB_232_9:
    mov r13, 83
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_232_1
.LBB_232_10:
    mov rdi, 33554568
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_232_1
.LBB_232_11:
    jmp .LBB_232_7
.LBB_232_12:
    jmp .LBB_232_11
.LBB_232_13:
    jmp .LBB_232_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_mkdir, .-sys_mkdir

.globl sys_rmdir
.type sys_rmdir, @function
.p2align 4
sys_rmdir:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_233_9999
    call __vir_stack_overflow
.LBB_233_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_233_0:
    mov qword ptr [rbp - 112], rdi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_233_3
    jmp .LBB_233_4
.LBB_233_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_233_2:
    mov r12, qword ptr [rbp - 104]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_233_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 96], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 96]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_233_5
    jmp .LBB_233_6
.LBB_233_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 104], r10
    jmp .LBB_233_2
.LBB_233_5:
    mov r10, 35
    mov qword ptr [rbp - 88], r10
    mov rbx, 512
    mov rdi, qword ptr [rbp - 88]
    mov rsi, -100
    mov rdx, qword ptr [rbp - 112]
    mov rcx, rbx
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_233_1
.LBB_233_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_233_9
    jmp .LBB_233_10
.LBB_233_7:
    mov r14, rbx
    jmp .LBB_233_1
.LBB_233_8:
    jmp .LBB_233_7
.LBB_233_9:
    mov r13, 84
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov r13, rax
    mov r14, r13
    jmp .LBB_233_1
.LBB_233_10:
    mov rdi, 33554569
    mov rsi, qword ptr [rbp - 112]
    mov r13, rax
    mov r14, r13
    jmp .LBB_233_1
.LBB_233_11:
    jmp .LBB_233_7
.LBB_233_12:
    jmp .LBB_233_11
.LBB_233_13:
    jmp .LBB_233_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_rmdir, .-sys_rmdir

.globl sys_getcwd
.type sys_getcwd, @function
.p2align 4
sys_getcwd:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_234_9999
    call __vir_stack_overflow
.LBB_234_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_234_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_234_3
    jmp .LBB_234_4
.LBB_234_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_234_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_234_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_234_5
    jmp .LBB_234_6
.LBB_234_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_234_2
.LBB_234_5:
    mov rbx, 17
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_234_1
.LBB_234_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_234_9
    jmp .LBB_234_10
.LBB_234_7:
    mov r14, rbx
    jmp .LBB_234_1
.LBB_234_8:
    jmp .LBB_234_7
.LBB_234_9:
    mov r13, 79
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_234_1
.LBB_234_10:
    mov rdi, 33554728
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_234_1
.LBB_234_11:
    jmp .LBB_234_7
.LBB_234_12:
    jmp .LBB_234_11
.LBB_234_13:
    jmp .LBB_234_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_getcwd, .-sys_getcwd

.globl sys_chmod
.type sys_chmod, @function
.p2align 4
sys_chmod:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_235_9999
    call __vir_stack_overflow
.LBB_235_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_235_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_235_3
    jmp .LBB_235_4
.LBB_235_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_235_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_235_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_235_5
    jmp .LBB_235_6
.LBB_235_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_235_2
.LBB_235_5:
    mov rbx, 53
    mov rdi, rbx
    mov rsi, -100
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_235_1
.LBB_235_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_235_9
    jmp .LBB_235_10
.LBB_235_7:
    mov r14, rbx
    jmp .LBB_235_1
.LBB_235_8:
    jmp .LBB_235_7
.LBB_235_9:
    mov r13, 90
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_235_1
.LBB_235_10:
    mov rdi, 33554447
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_235_1
.LBB_235_11:
    jmp .LBB_235_7
.LBB_235_12:
    jmp .LBB_235_11
.LBB_235_13:
    jmp .LBB_235_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_chmod, .-sys_chmod

.globl sys_mmap
.type sys_mmap, @function
.p2align 4
sys_mmap:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 192
    add r11, rax
    cmp rsp, r11
    ja .LBB_236_9999
    call __vir_stack_overflow
.LBB_236_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 160
.LBB_236_0:
    mov qword ptr [rbp - 144], rdi
    mov qword ptr [rbp - 136], rsi
    mov qword ptr [rbp - 128], rdx
    mov qword ptr [rbp - 120], rcx
    mov qword ptr [rbp - 112], r8
    mov qword ptr [rbp - 104], r9
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 152], r12
    mov r10, qword ptr [rbp - 152]
    cmp r10, 0
    je .LBB_236_3
    jmp .LBB_236_4
.LBB_236_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_236_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_236_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_236_5
    jmp .LBB_236_6
.LBB_236_4:
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_236_2
.LBB_236_5:
    mov rbx, 222
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 136]
    mov rcx, qword ptr [rbp - 128]
    mov r8, qword ptr [rbp - 120]
    mov r9, qword ptr [rbp - 112]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_236_1
.LBB_236_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_236_9
    jmp .LBB_236_10
.LBB_236_7:
    mov r14, r13
    jmp .LBB_236_1
.LBB_236_8:
    jmp .LBB_236_7
.LBB_236_9:
    mov rbx, 9
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 136]
    mov rcx, qword ptr [rbp - 128]
    mov r8, qword ptr [rbp - 120]
    mov r9, qword ptr [rbp - 112]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_236_1
.LBB_236_10:
    mov rdi, 33554629
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 136]
    mov rcx, qword ptr [rbp - 128]
    mov r8, qword ptr [rbp - 120]
    mov r9, qword ptr [rbp - 112]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_236_1
.LBB_236_11:
    jmp .LBB_236_7
.LBB_236_12:
    jmp .LBB_236_11
.LBB_236_13:
    jmp .LBB_236_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_mmap, .-sys_mmap

.globl sys_munmap
.type sys_munmap, @function
.p2align 4
sys_munmap:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_237_9999
    call __vir_stack_overflow
.LBB_237_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_237_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_237_3
    jmp .LBB_237_4
.LBB_237_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_237_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_237_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_237_5
    jmp .LBB_237_6
.LBB_237_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_237_2
.LBB_237_5:
    mov rbx, 215
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_237_1
.LBB_237_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_237_9
    jmp .LBB_237_10
.LBB_237_7:
    mov r14, rbx
    jmp .LBB_237_1
.LBB_237_8:
    jmp .LBB_237_7
.LBB_237_9:
    mov r13, 11
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_237_1
.LBB_237_10:
    mov rdi, 33554505
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_237_1
.LBB_237_11:
    jmp .LBB_237_7
.LBB_237_12:
    jmp .LBB_237_11
.LBB_237_13:
    jmp .LBB_237_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_munmap, .-sys_munmap

.globl sys_mprotect
.type sys_mprotect, @function
.p2align 4
sys_mprotect:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_238_9999
    call __vir_stack_overflow
.LBB_238_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_238_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 104], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_238_3
    jmp .LBB_238_4
.LBB_238_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_238_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_238_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_238_5
    jmp .LBB_238_6
.LBB_238_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_238_2
.LBB_238_5:
    mov rbx, 226
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_238_1
.LBB_238_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_238_9
    jmp .LBB_238_10
.LBB_238_7:
    mov r14, rbx
    jmp .LBB_238_1
.LBB_238_8:
    jmp .LBB_238_7
.LBB_238_9:
    mov r13, 10
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_238_1
.LBB_238_10:
    mov rdi, 33554506
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_238_1
.LBB_238_11:
    jmp .LBB_238_7
.LBB_238_12:
    jmp .LBB_238_11
.LBB_238_13:
    jmp .LBB_238_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_mprotect, .-sys_mprotect

.globl sys_pipe
.type sys_pipe, @function
.p2align 4
sys_pipe:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_239_9999
    call __vir_stack_overflow
.LBB_239_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_239_0:
    mov qword ptr [rbp - 120], rdi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_239_3
    jmp .LBB_239_4
.LBB_239_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_239_2:
    mov r12, qword ptr [rbp - 104]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_239_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 96], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 96]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_239_5
    jmp .LBB_239_6
.LBB_239_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 104], r10
    jmp .LBB_239_2
.LBB_239_5:
    mov r10, 59
    mov qword ptr [rbp - 88], r10
    mov rbx, 0
    mov rdi, qword ptr [rbp - 88]
    mov rsi, qword ptr [rbp - 120]
    mov rdx, rbx
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_239_1
.LBB_239_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_239_9
    jmp .LBB_239_10
.LBB_239_7:
    mov r14, qword ptr [rbp - 112]
    jmp .LBB_239_1
.LBB_239_8:
    jmp .LBB_239_7
.LBB_239_9:
    mov r13, 293
    mov rbx, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, rbx
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_239_1
.LBB_239_10:
    mov rdi, 33554474
    mov rsi, qword ptr [rbp - 120]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_239_1
.LBB_239_11:
    jmp .LBB_239_7
.LBB_239_12:
    jmp .LBB_239_11
.LBB_239_13:
    jmp .LBB_239_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_pipe, .-sys_pipe

.globl sys_dup
.type sys_dup, @function
.p2align 4
sys_dup:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_240_9999
    call __vir_stack_overflow
.LBB_240_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_240_0:
    mov qword ptr [rbp - 104], rdi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 112], r12
    mov r10, qword ptr [rbp - 112]
    cmp r10, 0
    je .LBB_240_3
    jmp .LBB_240_4
.LBB_240_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_240_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_240_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_240_5
    jmp .LBB_240_6
.LBB_240_4:
    mov r10, qword ptr [rbp - 112]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_240_2
.LBB_240_5:
    mov rbx, 23
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_240_1
.LBB_240_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_240_9
    jmp .LBB_240_10
.LBB_240_7:
    mov r14, rbx
    jmp .LBB_240_1
.LBB_240_8:
    jmp .LBB_240_7
.LBB_240_9:
    mov r13, 32
    mov rdi, r13
    mov rsi, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_240_1
.LBB_240_10:
    mov rdi, 33554473
    mov rsi, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_240_1
.LBB_240_11:
    jmp .LBB_240_7
.LBB_240_12:
    jmp .LBB_240_11
.LBB_240_13:
    jmp .LBB_240_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_dup, .-sys_dup

.globl sys_socket
.type sys_socket, @function
.p2align 4
sys_socket:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_241_9999
    call __vir_stack_overflow
.LBB_241_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_241_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 104], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_241_3
    jmp .LBB_241_4
.LBB_241_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_241_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_241_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_241_5
    jmp .LBB_241_6
.LBB_241_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_241_2
.LBB_241_5:
    mov rdi, 198
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_241_1
.LBB_241_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_241_9
    jmp .LBB_241_10
.LBB_241_7:
    mov r14, rbx
    jmp .LBB_241_1
.LBB_241_8:
    jmp .LBB_241_7
.LBB_241_9:
    mov r13, 41
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_241_1
.LBB_241_10:
    mov rdi, 33554529
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_241_1
.LBB_241_11:
    jmp .LBB_241_7
.LBB_241_12:
    jmp .LBB_241_11
.LBB_241_13:
    jmp .LBB_241_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_socket, .-sys_socket

.globl sys_connect
.type sys_connect, @function
.p2align 4
sys_connect:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_242_9999
    call __vir_stack_overflow
.LBB_242_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_242_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 104], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_242_3
    jmp .LBB_242_4
.LBB_242_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_242_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_242_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_242_5
    jmp .LBB_242_6
.LBB_242_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_242_2
.LBB_242_5:
    mov rdi, 203
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_242_1
.LBB_242_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_242_9
    jmp .LBB_242_10
.LBB_242_7:
    mov r14, rbx
    jmp .LBB_242_1
.LBB_242_8:
    jmp .LBB_242_7
.LBB_242_9:
    mov r13, 42
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_242_1
.LBB_242_10:
    mov rdi, 33554530
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_242_1
.LBB_242_11:
    jmp .LBB_242_7
.LBB_242_12:
    jmp .LBB_242_11
.LBB_242_13:
    jmp .LBB_242_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_connect, .-sys_connect

.globl sys_bind
.type sys_bind, @function
.p2align 4
sys_bind:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_243_9999
    call __vir_stack_overflow
.LBB_243_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_243_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 104], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_243_3
    jmp .LBB_243_4
.LBB_243_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_243_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_243_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_243_5
    jmp .LBB_243_6
.LBB_243_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_243_2
.LBB_243_5:
    mov rdi, 200
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_243_1
.LBB_243_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_243_9
    jmp .LBB_243_10
.LBB_243_7:
    mov r14, rbx
    jmp .LBB_243_1
.LBB_243_8:
    jmp .LBB_243_7
.LBB_243_9:
    mov r13, 49
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_243_1
.LBB_243_10:
    mov rdi, 33554536
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_243_1
.LBB_243_11:
    jmp .LBB_243_7
.LBB_243_12:
    jmp .LBB_243_11
.LBB_243_13:
    jmp .LBB_243_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_bind, .-sys_bind

.globl sys_listen
.type sys_listen, @function
.p2align 4
sys_listen:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_244_9999
    call __vir_stack_overflow
.LBB_244_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_244_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_244_3
    jmp .LBB_244_4
.LBB_244_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_244_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_244_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_244_5
    jmp .LBB_244_6
.LBB_244_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_244_2
.LBB_244_5:
    mov rdi, 201
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_244_1
.LBB_244_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_244_9
    jmp .LBB_244_10
.LBB_244_7:
    mov r14, rbx
    jmp .LBB_244_1
.LBB_244_8:
    jmp .LBB_244_7
.LBB_244_9:
    mov r13, 50
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_244_1
.LBB_244_10:
    mov rdi, 33554538
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_244_1
.LBB_244_11:
    jmp .LBB_244_7
.LBB_244_12:
    jmp .LBB_244_11
.LBB_244_13:
    jmp .LBB_244_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_listen, .-sys_listen

.globl sys_accept
.type sys_accept, @function
.p2align 4
sys_accept:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_245_9999
    call __vir_stack_overflow
.LBB_245_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_245_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov qword ptr [rbp - 104], rdx
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_245_3
    jmp .LBB_245_4
.LBB_245_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_245_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_245_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_245_5
    jmp .LBB_245_6
.LBB_245_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_245_2
.LBB_245_5:
    mov rdi, 202
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_245_1
.LBB_245_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_245_9
    jmp .LBB_245_10
.LBB_245_7:
    mov r14, rbx
    jmp .LBB_245_1
.LBB_245_8:
    jmp .LBB_245_7
.LBB_245_9:
    mov r13, 43
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_245_1
.LBB_245_10:
    mov rdi, 33554462
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_245_1
.LBB_245_11:
    jmp .LBB_245_7
.LBB_245_12:
    jmp .LBB_245_11
.LBB_245_13:
    jmp .LBB_245_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_accept, .-sys_accept

.globl sys_sendto
.type sys_sendto, @function
.p2align 4
sys_sendto:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 192
    add r11, rax
    cmp rsp, r11
    ja .LBB_246_9999
    call __vir_stack_overflow
.LBB_246_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 160
.LBB_246_0:
    mov qword ptr [rbp - 144], rdi
    mov qword ptr [rbp - 136], rsi
    mov qword ptr [rbp - 128], rdx
    mov qword ptr [rbp - 120], rcx
    mov qword ptr [rbp - 112], r8
    mov qword ptr [rbp - 104], r9
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 152], r12
    mov r10, qword ptr [rbp - 152]
    cmp r10, 0
    je .LBB_246_3
    jmp .LBB_246_4
.LBB_246_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_246_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_246_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_246_5
    jmp .LBB_246_6
.LBB_246_4:
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_246_2
.LBB_246_5:
    mov rbx, 206
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 136]
    mov rcx, qword ptr [rbp - 128]
    mov r8, qword ptr [rbp - 120]
    mov r9, qword ptr [rbp - 112]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_246_1
.LBB_246_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_246_9
    jmp .LBB_246_10
.LBB_246_7:
    mov r14, r13
    jmp .LBB_246_1
.LBB_246_8:
    jmp .LBB_246_7
.LBB_246_9:
    mov rbx, 44
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 136]
    mov rcx, qword ptr [rbp - 128]
    mov r8, qword ptr [rbp - 120]
    mov r9, qword ptr [rbp - 112]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_246_1
.LBB_246_10:
    mov rdi, 33554565
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 136]
    mov rcx, qword ptr [rbp - 128]
    mov r8, qword ptr [rbp - 120]
    mov r9, qword ptr [rbp - 112]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_246_1
.LBB_246_11:
    jmp .LBB_246_7
.LBB_246_12:
    jmp .LBB_246_11
.LBB_246_13:
    jmp .LBB_246_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_sendto, .-sys_sendto

.globl sys_recvfrom
.type sys_recvfrom, @function
.p2align 4
sys_recvfrom:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 192
    add r11, rax
    cmp rsp, r11
    ja .LBB_247_9999
    call __vir_stack_overflow
.LBB_247_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 160
.LBB_247_0:
    mov qword ptr [rbp - 144], rdi
    mov qword ptr [rbp - 136], rsi
    mov qword ptr [rbp - 128], rdx
    mov qword ptr [rbp - 120], rcx
    mov qword ptr [rbp - 112], r8
    mov qword ptr [rbp - 104], r9
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 152], r12
    mov r10, qword ptr [rbp - 152]
    cmp r10, 0
    je .LBB_247_3
    jmp .LBB_247_4
.LBB_247_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_247_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_247_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_247_5
    jmp .LBB_247_6
.LBB_247_4:
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_247_2
.LBB_247_5:
    mov rbx, 207
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 136]
    mov rcx, qword ptr [rbp - 128]
    mov r8, qword ptr [rbp - 120]
    mov r9, qword ptr [rbp - 112]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_247_1
.LBB_247_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_247_9
    jmp .LBB_247_10
.LBB_247_7:
    mov r14, r13
    jmp .LBB_247_1
.LBB_247_8:
    jmp .LBB_247_7
.LBB_247_9:
    mov rbx, 45
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 136]
    mov rcx, qword ptr [rbp - 128]
    mov r8, qword ptr [rbp - 120]
    mov r9, qword ptr [rbp - 112]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_247_1
.LBB_247_10:
    mov rdi, 33554461
    mov rsi, qword ptr [rbp - 144]
    mov rdx, qword ptr [rbp - 136]
    mov rcx, qword ptr [rbp - 128]
    mov r8, qword ptr [rbp - 120]
    mov r9, qword ptr [rbp - 112]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_247_1
.LBB_247_11:
    jmp .LBB_247_7
.LBB_247_12:
    jmp .LBB_247_11
.LBB_247_13:
    jmp .LBB_247_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_recvfrom, .-sys_recvfrom

.globl sys_kqueue
.type sys_kqueue, @function
.p2align 4
sys_kqueue:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_248_9999
    call __vir_stack_overflow
.LBB_248_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_248_0:
    mov rbx, 0
    mov rbx, 0
    mov rdi, 33554794
    mov rbx, rax
    jmp .LBB_248_1
.LBB_248_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_248_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_248_3:
    jmp .LBB_248_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_kqueue, .-sys_kqueue

.globl sys_kevent
.type sys_kevent, @function
.p2align 4
sys_kevent:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_249_9999
    call __vir_stack_overflow
.LBB_249_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_249_0:
    mov qword ptr [rbp - 104], rdi
    mov qword ptr [rbp - 96], rsi
    mov qword ptr [rbp - 88], rdx
    mov r14, rcx
    mov r13, r8
    mov rbx, r9
    mov r10, 0
    mov qword ptr [rbp - 120], r10
    mov r10, 0
    mov qword ptr [rbp - 112], r10
    mov rdi, 33554795
    mov rsi, qword ptr [rbp - 104]
    mov rdx, qword ptr [rbp - 96]
    mov rcx, qword ptr [rbp - 88]
    mov r8, r14
    mov r9, r13
    mov rbx, rax
    jmp .LBB_249_1
.LBB_249_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_249_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_249_3:
    jmp .LBB_249_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_kevent, .-sys_kevent

.globl sys_clock_gettime
.type sys_clock_gettime, @function
.p2align 4
sys_clock_gettime:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_250_9999
    call __vir_stack_overflow
.LBB_250_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_250_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_250_3
    jmp .LBB_250_4
.LBB_250_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_250_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_250_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_250_5
    jmp .LBB_250_6
.LBB_250_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_250_2
.LBB_250_5:
    mov rbx, 113
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_250_1
.LBB_250_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_250_9
    jmp .LBB_250_10
.LBB_250_7:
    mov r14, rbx
    jmp .LBB_250_1
.LBB_250_8:
    jmp .LBB_250_7
.LBB_250_9:
    mov r13, 228
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_250_1
.LBB_250_10:
    mov rdi, 33554848
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_250_1
.LBB_250_11:
    jmp .LBB_250_7
.LBB_250_12:
    jmp .LBB_250_11
.LBB_250_13:
    jmp .LBB_250_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_clock_gettime, .-sys_clock_gettime

.globl sys_getrusage
.type sys_getrusage, @function
.p2align 4
sys_getrusage:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_251_9999
    call __vir_stack_overflow
.LBB_251_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_251_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 104], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_251_3
    jmp .LBB_251_4
.LBB_251_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_251_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_251_3:
    cmp r13, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    cmp r13, 4
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 88]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_251_5
    jmp .LBB_251_6
.LBB_251_4:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_251_2
.LBB_251_5:
    mov rbx, 165
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov rbx, rax
    mov r14, rbx
    jmp .LBB_251_1
.LBB_251_6:
    cmp r13, 3
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_251_9
    jmp .LBB_251_10
.LBB_251_7:
    mov r14, rbx
    jmp .LBB_251_1
.LBB_251_8:
    jmp .LBB_251_7
.LBB_251_9:
    mov r13, 98
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_251_1
.LBB_251_10:
    mov r13, 33554549
    mov rdi, r13
    mov rsi, qword ptr [rbp - 112]
    mov rdx, qword ptr [rbp - 104]
    mov r13, rax
    mov r14, r13
    jmp .LBB_251_1
.LBB_251_11:
    jmp .LBB_251_7
.LBB_251_12:
    jmp .LBB_251_11
.LBB_251_13:
    jmp .LBB_251_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size sys_getrusage, .-sys_getrusage

.globl write_stdout
.type write_stdout, @function
.p2align 4
write_stdout:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_252_9999
    call __vir_stack_overflow
.LBB_252_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_252_0:
    mov r14, rdi
    mov r13, rsi
    mov rbx, 0
    mov r10, 0
    mov qword ptr [rbp - 88], r10
    mov r12, 0
    mov rdi, 1
    mov rsi, r14
    mov rdx, r13
    call sys_write
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_252_3
    jmp .LBB_252_4
.LBB_252_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_252_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_252_3:
    jmp .LBB_252_1
.LBB_252_4:
    mov r13, r14
    jmp .LBB_252_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size write_stdout, .-write_stdout

.globl write_stderr
.type write_stderr, @function
.p2align 4
write_stderr:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_253_9999
    call __vir_stack_overflow
.LBB_253_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_253_0:
    mov r14, rdi
    mov r13, rsi
    mov rbx, 0
    mov r10, 0
    mov qword ptr [rbp - 88], r10
    mov r12, 0
    mov rdi, 2
    mov rsi, r14
    mov rdx, r13
    call sys_write
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_253_3
    jmp .LBB_253_4
.LBB_253_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_253_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_253_3:
    jmp .LBB_253_1
.LBB_253_4:
    mov r13, r14
    jmp .LBB_253_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size write_stderr, .-write_stderr

.globl read_file_raw
.type read_file_raw, @function
.p2align 4
read_file_raw:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 384
    add r11, rax
    cmp rsp, r11
    ja .LBB_254_9999
    call __vir_stack_overflow
.LBB_254_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 352
.LBB_254_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    mov rdi, r13
    mov rsi, 0
    mov rdx, rbx
    call sys_open
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_254_3
    jmp .LBB_254_4
.LBB_254_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 328]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_254_2:
    mov r12, qword ptr [rbp - 272]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_254_3:
    mov qword ptr [rbp - 128], rbx
    mov rbx, 0
    mov r10, qword ptr [rbp - 128]
    cmp r10, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_254_5
    jmp .LBB_254_6
.LBB_254_4:
    mov qword ptr [rbp - 272], r13
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 288], r10
    jmp .LBB_254_2
.LBB_254_5:
    mov rbx, 0
    mov qword ptr [rbp - 328], rbx
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 336], r10
    jmp .LBB_254_1
.LBB_254_6:
    mov r13, 0
    mov rbx, 2
    mov r12, 0
    mov rdi, qword ptr [rbp - 128]
    mov rsi, r13
    mov rdx, rbx
    call sys_lseek
    mov r14, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_254_8
    jmp .LBB_254_9
.LBB_254_7:
    jmp .LBB_254_6
.LBB_254_8:
    mov r10, 0
    mov qword ptr [rbp - 168], r10
    mov rbx, 0
    mov r12, 0
    mov rdi, qword ptr [rbp - 128]
    mov rsi, qword ptr [rbp - 168]
    mov rdx, rbx
    call sys_lseek
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_254_10
    jmp .LBB_254_11
.LBB_254_9:
    mov qword ptr [rbp - 272], r13
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 288], r10
    jmp .LBB_254_2
.LBB_254_10:
    mov r12, 0
    call sys_platform
    mov r13, rax
    mov qword ptr [rbp - 248], r12
    mov r10, qword ptr [rbp - 248]
    cmp r10, 0
    je .LBB_254_12
    jmp .LBB_254_13
.LBB_254_11:
    mov qword ptr [rbp - 272], rbx
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 288], r10
    jmp .LBB_254_2
.LBB_254_12:
    mov rbx, r13
    mov r13, 4096
    mov qword ptr [rbp - 264], r13
    cmp rbx, 2
    sete al
    movzx r10, al
    mov qword ptr [rbp - 160], r10
    cmp rbx, 3
    sete al
    movzx r13, al
    mov r13, qword ptr [rbp - 160]
    or r13, r13
    cmp rbx, 4
    sete al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_254_14
    mov r10, qword ptr [rbp - 264]
    mov qword ptr [rbp - 136], r10
    jmp .LBB_254_15
.LBB_254_13:
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 272], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 288], r10
    jmp .LBB_254_2
.LBB_254_14:
    mov rbx, 32
    mov qword ptr [rbp - 136], rbx
    jmp .LBB_254_15
.LBB_254_15:
    mov r10, 0
    mov qword ptr [rbp - 256], r10
    mov rbx, 1
    mov rbx, r14
    add rbx, rbx
    mov r10, 1
    mov r11, 2
    or r10, r11
    mov qword ptr [rbp - 240], r10
    mov r10, 2
    mov r11, qword ptr [rbp - 136]
    or r10, r11
    mov qword ptr [rbp - 216], r10
    mov r10, -1
    mov qword ptr [rbp - 192], r10
    mov r13, 0
    mov r12, 0
    mov rdi, qword ptr [rbp - 256]
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 240]
    mov rcx, qword ptr [rbp - 216]
    mov r8, qword ptr [rbp - 192]
    mov r9, r13
    call sys_mmap
    mov r13, rax
    mov qword ptr [rbp - 152], r12
    mov r10, qword ptr [rbp - 152]
    cmp r10, 0
    je .LBB_254_16
    jmp .LBB_254_17
.LBB_254_16:
    mov rbx, 0
    cmp r13, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_254_18
    jmp .LBB_254_19
.LBB_254_17:
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 272], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 288], r10
    jmp .LBB_254_2
.LBB_254_18:
    mov r12, 0
    mov rdi, qword ptr [rbp - 128]
    call sys_close
    mov rbx, rax
    mov qword ptr [rbp - 144], r12
    mov r10, qword ptr [rbp - 144]
    cmp r10, 0
    je .LBB_254_20
    jmp .LBB_254_21
.LBB_254_19:
    mov rbx, 0
    jmp .LBB_254_23
.LBB_254_20:
    mov r10, 0
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 336], r10
    jmp .LBB_254_1
.LBB_254_21:
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 272], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 288], r10
    jmp .LBB_254_2
.LBB_254_22:
    jmp .LBB_254_19
.LBB_254_23:
    cmp rbx, r14
    setl al
    movzx r10, al
    mov qword ptr [rbp - 184], r10
    mov r10, qword ptr [rbp - 184]
    cmp r10, 0
    je .LBB_254_25
    jmp .LBB_254_24
.LBB_254_24:
    mov r10, r13
    add r10, rbx
    mov qword ptr [rbp - 104], r10
    mov r10, r14
    sub r10, rbx
    mov qword ptr [rbp - 96], r10
    mov r12, 0
    mov rdi, qword ptr [rbp - 128]
    mov rsi, qword ptr [rbp - 104]
    mov rdx, qword ptr [rbp - 96]
    call sys_read
    mov qword ptr [rbp - 232], rax
    mov qword ptr [rbp - 176], r12
    mov r10, qword ptr [rbp - 176]
    cmp r10, 0
    je .LBB_254_26
    jmp .LBB_254_27
.LBB_254_25:
    mov r10, 0
    mov qword ptr [rbp - 200], r10
    mov rdi, r13
    mov rsi, r14
    mov rdx, qword ptr [rbp - 200]
    mov r12, 0
    mov rdi, qword ptr [rbp - 128]
    call sys_close
    mov qword ptr [rbp - 320], rax
    mov qword ptr [rbp - 304], r12
    mov r10, qword ptr [rbp - 304]
    cmp r10, 0
    je .LBB_254_30
    jmp .LBB_254_31
.LBB_254_26:
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 112], r10
    mov r10, 0
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 112]
    mov r11, qword ptr [rbp - 120]
    cmp r10, r11
    setle al
    movzx r10, al
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 224]
    cmp r10, 0
    jne .LBB_254_28
    jmp .LBB_254_29
.LBB_254_27:
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 272], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 296], r10
    mov qword ptr [rbp - 288], rbx
    jmp .LBB_254_2
.LBB_254_28:
    jmp .LBB_254_25
.LBB_254_29:
    mov r10, rbx
    mov r11, qword ptr [rbp - 112]
    add r10, r11
    mov qword ptr [rbp - 88], r10
    mov rbx, qword ptr [rbp - 88]
    jmp .LBB_254_23
.LBB_254_30:
    mov qword ptr [rbp - 328], r13
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 344], r10
    mov qword ptr [rbp - 336], rbx
    jmp .LBB_254_1
.LBB_254_31:
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 272], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 296], r10
    mov qword ptr [rbp - 288], rbx
    jmp .LBB_254_2
.LBB_254_32:
    mov qword ptr [rbp - 328], rbx
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 336], r10
    jmp .LBB_254_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size read_file_raw, .-read_file_raw

.globl write_file_raw
.type write_file_raw, @function
.p2align 4
write_file_raw:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 240
    add r11, rax
    cmp rsp, r11
    ja .LBB_255_9999
    call __vir_stack_overflow
.LBB_255_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 208
.LBB_255_0:
    mov qword ptr [rbp - 192], rdi
    mov qword ptr [rbp - 96], rsi
    mov r14, rdx
    mov r13, rcx
    mov rbx, 0
    mov rbx, 0
    mov rbx, 1
    mov r11, 8
    or rbx, r11
    mov r11, 16
    or rbx, r11
    mov r12, 0
    mov rdi, qword ptr [rbp - 192]
    mov rsi, rbx
    mov rdx, r13
    call sys_open
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_255_3
    jmp .LBB_255_4
.LBB_255_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 152]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_255_2:
    mov r12, qword ptr [rbp - 144]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_255_3:
    mov qword ptr [rbp - 112], rbx
    mov rbx, 0
    mov r10, qword ptr [rbp - 112]
    cmp r10, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_255_5
    jmp .LBB_255_6
.LBB_255_4:
    mov qword ptr [rbp - 144], r13
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 168], r10
    jmp .LBB_255_2
.LBB_255_5:
    mov rbx, -1
    mov qword ptr [rbp - 152], rbx
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 160], r10
    jmp .LBB_255_1
.LBB_255_6:
    mov r13, 0
    jmp .LBB_255_8
.LBB_255_7:
    jmp .LBB_255_6
.LBB_255_8:
    cmp r13, r14
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_255_10
    jmp .LBB_255_9
.LBB_255_9:
    mov r10, qword ptr [rbp - 96]
    add r10, r13
    mov qword ptr [rbp - 88], r10
    mov rbx, r14
    sub rbx, r13
    mov r12, 0
    mov rdi, qword ptr [rbp - 112]
    mov rsi, qword ptr [rbp - 88]
    mov rdx, rbx
    call sys_write
    mov rbx, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_255_11
    jmp .LBB_255_12
.LBB_255_10:
    mov r12, 0
    mov rdi, qword ptr [rbp - 112]
    call sys_close
    mov qword ptr [rbp - 176], rax
    mov qword ptr [rbp - 136], r12
    mov r10, qword ptr [rbp - 136]
    cmp r10, 0
    je .LBB_255_15
    jmp .LBB_255_16
.LBB_255_11:
    mov r10, 0
    mov qword ptr [rbp - 104], r10
    mov r11, qword ptr [rbp - 104]
    cmp rbx, r11
    setle al
    movzx r10, al
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    jne .LBB_255_13
    jmp .LBB_255_14
.LBB_255_12:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 144], r10
    mov qword ptr [rbp - 168], r13
    jmp .LBB_255_2
.LBB_255_13:
    jmp .LBB_255_10
.LBB_255_14:
    mov rbx, r13
    add rbx, rbx
    mov r13, rbx
    jmp .LBB_255_8
.LBB_255_15:
    mov rbx, 0
    mov qword ptr [rbp - 152], rbx
    mov qword ptr [rbp - 160], r13
    jmp .LBB_255_1
.LBB_255_16:
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 144], r10
    mov qword ptr [rbp - 168], r13
    jmp .LBB_255_2
.LBB_255_17:
    mov qword ptr [rbp - 152], rbx
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 160], r10
    jmp .LBB_255_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size write_file_raw, .-write_file_raw

.globl vm_alloc
.type vm_alloc, @function
.p2align 4
vm_alloc:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 208
    add r11, rax
    cmp rsp, r11
    ja .LBB_299_9999
    call __vir_stack_overflow
.LBB_299_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 176
.LBB_299_0:
    mov qword ptr [rbp - 160], rdi
    mov qword ptr [rbp - 152], rsi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov r14, rax
    mov qword ptr [rbp - 128], r12
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    je .LBB_299_3
    jmp .LBB_299_4
.LBB_299_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 144]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_299_2:
    mov r12, qword ptr [rbp - 112]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_299_3:
    mov rbx, 4096
    mov qword ptr [rbp - 96], rbx
    cmp r14, 2
    sete al
    movzx r13, al
    cmp r14, 3
    sete al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp r14, 4
    sete al
    movzx r13, al
    or rbx, r13
    cmp rbx, 0
    jne .LBB_299_5
    mov r14, qword ptr [rbp - 96]
    jmp .LBB_299_6
.LBB_299_4:
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 112], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 120], r10
    jmp .LBB_299_2
.LBB_299_5:
    mov rbx, 32
    mov r14, rbx
    jmp .LBB_299_6
.LBB_299_6:
    mov r10, 0
    mov qword ptr [rbp - 104], r10
    mov rbx, 2
    mov r10, rbx
    or r10, r14
    mov qword ptr [rbp - 88], r10
    mov r13, -1
    mov rbx, 0
    mov r12, 0
    mov rdi, qword ptr [rbp - 104]
    mov rsi, qword ptr [rbp - 160]
    mov rdx, qword ptr [rbp - 152]
    mov rcx, qword ptr [rbp - 88]
    mov r8, r13
    mov r9, rbx
    call sys_mmap
    mov r13, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_299_7
    jmp .LBB_299_8
.LBB_299_7:
    mov qword ptr [rbp - 144], r13
    jmp .LBB_299_1
.LBB_299_8:
    mov qword ptr [rbp - 112], rbx
    mov qword ptr [rbp - 120], r14
    jmp .LBB_299_2
.LBB_299_9:
    jmp .LBB_299_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size vm_alloc, .-vm_alloc

.globl vm_free
.type vm_free, @function
.p2align 4
vm_free:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_300_9999
    call __vir_stack_overflow
.LBB_300_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_300_0:
    mov r13, rdi
    mov rbx, rsi
    mov r14, 0
    mov r14, 0
    mov r12, 0
    mov rdi, r13
    mov rsi, rbx
    call sys_munmap
    mov r14, rax
    mov qword ptr [rbp - 88], r12
    mov r10, qword ptr [rbp - 88]
    cmp r10, 0
    je .LBB_300_3
    jmp .LBB_300_4
.LBB_300_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_300_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_300_3:
    mov r13, r14
    jmp .LBB_300_1
.LBB_300_4:
    mov rbx, qword ptr [rbp - 88]
    jmp .LBB_300_2
.LBB_300_5:
    jmp .LBB_300_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size vm_free, .-vm_free

.globl rt_page_size
.type rt_page_size, @function
.p2align 4
rt_page_size:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 144
    add r11, rax
    cmp rsp, r11
    ja .LBB_301_9999
    call __vir_stack_overflow
.LBB_301_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 112
.LBB_301_0:
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    call sys_platform
    mov rbx, rax
    mov qword ptr [rbp - 96], r12
    mov r10, qword ptr [rbp - 96]
    cmp r10, 0
    je .LBB_301_3
    jmp .LBB_301_4
.LBB_301_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_301_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_301_3:
    cmp rbx, 3
    sete al
    movzx r10, al
    mov qword ptr [rbp - 88], r10
    mov r10, qword ptr [rbp - 88]
    cmp r10, 0
    jne .LBB_301_5
    jmp .LBB_301_6
.LBB_301_4:
    mov r13, qword ptr [rbp - 96]
    jmp .LBB_301_2
.LBB_301_5:
    mov r13, 4096
    mov r14, r13
    jmp .LBB_301_1
.LBB_301_6:
    cmp rbx, 2
    sete al
    movzx r13, al
    cmp rbx, 4
    sete al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_301_9
    jmp .LBB_301_10
.LBB_301_7:
    mov r14, rbx
    jmp .LBB_301_1
.LBB_301_8:
    jmp .LBB_301_7
.LBB_301_9:
    mov r13, 65536
    mov r14, r13
    jmp .LBB_301_1
.LBB_301_10:
    mov r13, 16384
    mov r14, r13
    jmp .LBB_301_1
.LBB_301_11:
    jmp .LBB_301_7
.LBB_301_12:
    jmp .LBB_301_11
.LBB_301_13:
    jmp .LBB_301_11
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size rt_page_size, .-rt_page_size

.globl page_alloc
.type page_alloc, @function
.p2align 4
page_alloc:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 144
    add r11, rax
    cmp rsp, r11
    ja .LBB_302_9999
    call __vir_stack_overflow
.LBB_302_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 112
.LBB_302_0:
    mov rbx, rdi
    mov r13, 0
    mov r13, 0
    mov r12, 0
    call rt_page_size
    mov r14, rax
    mov qword ptr [rbp - 104], r12
    mov r10, qword ptr [rbp - 104]
    cmp r10, 0
    je .LBB_302_3
    jmp .LBB_302_4
.LBB_302_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 88]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_302_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_302_3:
    mov r13, rbx
    add r13, r14
    mov rbx, 1
    mov rbx, r13
    sub rbx, rbx
    mov rax, rbx
    cqo
    mov rcx, r14
    idiv rcx
    mov rbx, rax
    mov r13, rbx
    imul r13, r14
    mov rbx, 1
    mov r11, 2
    or rbx, r11
    mov r12, 0
    mov rdi, r13
    mov rsi, rbx
    call vm_alloc
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_302_5
    jmp .LBB_302_6
.LBB_302_4:
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_302_2
.LBB_302_5:
    mov r14, 0
    cmp rbx, r14
    setl al
    movzx r14, al
    cmp r14, 0
    jne .LBB_302_7
    jmp .LBB_302_8
.LBB_302_6:
    mov qword ptr [rbp - 96], r13
    jmp .LBB_302_2
.LBB_302_7:
    mov r13, 0
    mov qword ptr [rbp - 88], r13
    jmp .LBB_302_1
.LBB_302_8:
    mov qword ptr [rbp - 88], rbx
    jmp .LBB_302_1
.LBB_302_9:
    jmp .LBB_302_8
.LBB_302_10:
    mov qword ptr [rbp - 88], rbx
    jmp .LBB_302_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size page_alloc, .-page_alloc

.globl page_free
.type page_free, @function
.p2align 4
page_free:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_303_9999
    call __vir_stack_overflow
.LBB_303_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_303_0:
    mov qword ptr [rbp - 104], rdi
    mov rbx, rsi
    mov r10, 0
    mov qword ptr [rbp - 112], r10
    mov r13, 0
    mov r12, 0
    call rt_page_size
    mov r13, rax
    mov qword ptr [rbp - 96], r12
    mov r10, qword ptr [rbp - 96]
    cmp r10, 0
    je .LBB_303_3
    jmp .LBB_303_4
.LBB_303_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 112]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_303_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_303_3:
    add rbx, r13
    mov r10, 1
    mov qword ptr [rbp - 88], r10
    mov r11, qword ptr [rbp - 88]
    sub rbx, r11
    mov rax, rbx
    cqo
    mov rcx, r13
    idiv rcx
    mov rbx, rax
    imul rbx, r13
    mov r12, 0
    mov rdi, qword ptr [rbp - 104]
    mov rsi, rbx
    call vm_free
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_303_5
    jmp .LBB_303_6
.LBB_303_4:
    mov r14, qword ptr [rbp - 96]
    jmp .LBB_303_2
.LBB_303_5:
    jmp .LBB_303_1
.LBB_303_6:
    mov r14, rbx
    jmp .LBB_303_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size page_free, .-page_free

.globl arena_new
.type arena_new, @function
.p2align 4
arena_new:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 144
    add r11, rax
    cmp rsp, r11
    ja .LBB_305_9999
    call __vir_stack_overflow
.LBB_305_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 112
.LBB_305_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    cmp r13, 1048576
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_305_3
    mov qword ptr [rbp - 104], r13
    jmp .LBB_305_4
.LBB_305_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 96]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_305_2:
    mov r12, qword ptr [rbp - 88]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_305_3:
    mov r10, 1048576
    mov qword ptr [rbp - 104], r10
    jmp .LBB_305_4
.LBB_305_4:
    mov r12, 0
    mov rdi, qword ptr [rbp - 104]
    call page_alloc
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_305_5
    jmp .LBB_305_6
.LBB_305_5:
    mov r14, 0
    cmp rbx, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_305_7
    jmp .LBB_305_8
.LBB_305_6:
    mov qword ptr [rbp - 88], r13
    jmp .LBB_305_2
.LBB_305_7:
    mov rdi, 24
    call rt_alloc
    mov r13, rax
    mov r14, 0
    mov rdi, r13
    mov rsi, 0
    mov rdx, r14
    mov r14, 0
    mov rdi, r13
    mov rsi, 8
    mov rdx, r14
    mov r14, 0
    mov rdi, r13
    mov rsi, 16
    mov rdx, r14
    mov qword ptr [rbp - 96], r13
    jmp .LBB_305_1
.LBB_305_8:
    mov rdi, 24
    call rt_alloc
    mov r14, rax
    mov rdi, r14
    mov rsi, 0
    mov rdx, rbx
    mov rdi, r14
    mov rsi, 8
    mov rdx, qword ptr [rbp - 104]
    mov r13, 0
    mov rdi, r14
    mov rsi, 16
    mov rdx, r13
    mov qword ptr [rbp - 96], r14
    jmp .LBB_305_1
.LBB_305_9:
    jmp .LBB_305_8
.LBB_305_10:
    mov qword ptr [rbp - 96], rbx
    jmp .LBB_305_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size arena_new, .-arena_new

.globl arena_alloc
.type arena_alloc, @function
.p2align 4
arena_alloc:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_306_9999
    call __vir_stack_overflow
.LBB_306_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_306_0:
    mov rbx, rdi
    mov qword ptr [rbp - 88], rsi
    mov r13, 0
    mov r13, 0
    mov r13, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, r13
    setle al
    movzx r10, al
    mov qword ptr [rbp - 136], r10
    mov r13, rbx
    add r13, 16
    mov r14, qword ptr [r13]
    mov r13, 0
    cmp r14, r13
    setl al
    movzx r13, al
    mov r14, qword ptr [rbp - 136]
    or r14, r13
    mov r10, qword ptr [rbp - 88]
    cmp r10, 1073741824
    setg al
    movzx r13, al
    mov r13, r14
    or r13, r13
    cmp r13, 0
    jne .LBB_306_3
    jmp .LBB_306_4
.LBB_306_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 128]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_306_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_306_3:
    mov r13, 0
    mov qword ptr [rbp - 128], r13
    jmp .LBB_306_1
.LBB_306_4:
    mov r13, qword ptr [rbp - 88]
    add r13, 16
    mov r14, 1
    mov r14, r13
    sub r14, r14
    mov r13, 1
    mov r13, 16
    sub r13, r13
    mov rdi, r13
    mov r13, rax
    mov r13, r14
    and r13, r13
    mov qword ptr [rbp - 96], r13
    mov r10, qword ptr [rbp - 96]
    mov r11, qword ptr [rbp - 88]
    cmp r10, r11
    setl al
    movzx r10, al
    mov qword ptr [rbp - 112], r10
    mov r13, rbx
    add r13, 16
    mov r14, qword ptr [r13]
    mov r13, 9223372036854775807
    mov r11, qword ptr [rbp - 96]
    sub r13, r11
    cmp r14, r13
    setg al
    movzx r13, al
    mov r10, qword ptr [rbp - 112]
    or r10, r13
    mov qword ptr [rbp - 120], r10
    mov r13, rbx
    add r13, 16
    mov r13, qword ptr [r13]
    mov r14, r13
    mov r11, qword ptr [rbp - 96]
    add r14, r11
    mov r13, rbx
    add r13, 8
    mov r13, qword ptr [r13]
    cmp r14, r13
    setg al
    movzx r13, al
    mov r13, qword ptr [rbp - 120]
    or r13, r13
    cmp r13, 0
    jne .LBB_306_6
    jmp .LBB_306_7
.LBB_306_5:
    jmp .LBB_306_4
.LBB_306_6:
    mov r13, 0
    mov qword ptr [rbp - 128], r13
    jmp .LBB_306_1
.LBB_306_7:
    mov r13, rbx
    add r13, 0
    mov r14, qword ptr [r13]
    mov r13, rbx
    add r13, 16
    mov r13, qword ptr [r13]
    mov r13, r14
    add r13, r13
    mov qword ptr [rbp - 104], r13
    mov r13, rbx
    add r13, 16
    mov r13, qword ptr [r13]
    mov r14, r13
    mov r11, qword ptr [rbp - 96]
    add r14, r11
    mov r13, rbx
    add r13, 16
    mov qword ptr [r13], r14
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 128], r10
    jmp .LBB_306_1
.LBB_306_8:
    jmp .LBB_306_7
.LBB_306_9:
    mov qword ptr [rbp - 128], rbx
    jmp .LBB_306_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size arena_alloc, .-arena_alloc

.globl arena_reset
.type arena_reset, @function
.p2align 4
arena_reset:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_307_9999
    call __vir_stack_overflow
.LBB_307_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_307_0:
    mov rbx, rdi
    mov r13, 0
    mov r13, 0
    mov r14, 0
    mov r13, rbx
    add r13, 16
    mov qword ptr [r13], r14
    jmp .LBB_307_1
.LBB_307_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_307_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_307_3:
    jmp .LBB_307_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size arena_reset, .-arena_reset

.globl arena_destroy
.type arena_destroy, @function
.p2align 4
arena_destroy:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_308_9999
    call __vir_stack_overflow
.LBB_308_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_308_0:
    mov r14, rdi
    mov r10, 0
    mov qword ptr [rbp - 88], r10
    mov rbx, 0
    mov rbx, r14
    add rbx, 0
    mov r13, qword ptr [rbx]
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_308_3
    jmp .LBB_308_4
.LBB_308_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 88]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_308_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_308_3:
    mov rbx, r14
    add rbx, 0
    mov rbx, qword ptr [rbx]
    add r14, 8
    mov r14, qword ptr [r14]
    mov r12, 0
    mov rdi, rbx
    mov rsi, r14
    call page_free
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_308_5
    jmp .LBB_308_6
.LBB_308_4:
    jmp .LBB_308_1
.LBB_308_5:
    jmp .LBB_308_4
.LBB_308_6:
    mov r13, rbx
    jmp .LBB_308_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size arena_destroy, .-arena_destroy

.globl heap_is_thread_safe
.type heap_is_thread_safe, @function
.p2align 4
heap_is_thread_safe:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_316_9999
    call __vir_stack_overflow
.LBB_316_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_316_0:
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    jmp .LBB_316_1
.LBB_316_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_316_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_316_3:
    jmp .LBB_316_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size heap_is_thread_safe, .-heap_is_thread_safe

.globl heap_get_inspect_count
.type heap_get_inspect_count, @function
.p2align 4
heap_get_inspect_count:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_317_9999
    call __vir_stack_overflow
.LBB_317_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_317_0:
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov rbx, qword ptr [r10]
    jmp .LBB_317_1
.LBB_317_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_317_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_317_3:
    jmp .LBB_317_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size heap_get_inspect_count, .-heap_get_inspect_count

.globl heap_reset_inspect_count
.type heap_reset_inspect_count, @function
.p2align 4
heap_reset_inspect_count:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_318_9999
    call __vir_stack_overflow
.LBB_318_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_318_0:
    mov r13, 0
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov qword ptr [r10], rbx
    jmp .LBB_318_1
.LBB_318_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_318_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size heap_reset_inspect_count, .-heap_reset_inspect_count

.globl get_fl_bitmap
.type get_fl_bitmap, @function
.p2align 4
get_fl_bitmap:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_319_9999
    call __vir_stack_overflow
.LBB_319_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_319_0:
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    mov rdi, r13
    mov rsi, rbx
    mov rbx, rax
    jmp .LBB_319_1
.LBB_319_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_319_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_319_3:
    jmp .LBB_319_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size get_fl_bitmap, .-get_fl_bitmap

.globl set_fl_bitmap
.type set_fl_bitmap, @function
.p2align 4
set_fl_bitmap:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_320_9999
    call __vir_stack_overflow
.LBB_320_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_320_0:
    mov r14, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    mov rdi, r13
    mov rsi, rbx
    mov rdx, rdi
    jmp .LBB_320_1
.LBB_320_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_320_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size set_fl_bitmap, .-set_fl_bitmap

.globl get_sl_bitmap
.type get_sl_bitmap, @function
.p2align 4
get_sl_bitmap:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_321_9999
    call __vir_stack_overflow
.LBB_321_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_321_0:
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov r13, 8
    mov rbx, 8
    mov rbx, rdi
    imul rbx, rbx
    mov rbx, r13
    add rbx, rbx
    mov rdi, r14
    mov rsi, rbx
    mov rbx, rax
    jmp .LBB_321_1
.LBB_321_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_321_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_321_3:
    jmp .LBB_321_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size get_sl_bitmap, .-get_sl_bitmap

.globl set_sl_bitmap
.type set_sl_bitmap, @function
.p2align 4
set_sl_bitmap:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_322_9999
    call __vir_stack_overflow
.LBB_322_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_322_0:
    mov rsi, rdi
    mov r14, rsi
    mov r13, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov rbx, qword ptr [r10]
    mov rdi, 8
    mov rdx, 8
    imul rsi, rdx
    add rdi, rsi
    mov rdi, rbx
    mov rsi, rdi
    mov rdx, r14
    jmp .LBB_322_1
.LBB_322_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_322_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size set_sl_bitmap, .-set_sl_bitmap

.globl get_bin_head
.type get_bin_head, @function
.p2align 4
get_bin_head:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_323_9999
    call __vir_stack_overflow
.LBB_323_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_323_0:
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov r13, 256
    mov rbx, 8
    mov rbx, rdi
    imul rbx, rbx
    mov rbx, r13
    add rbx, rbx
    mov rdi, r14
    mov rsi, rbx
    mov rbx, rax
    jmp .LBB_323_1
.LBB_323_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_323_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_323_3:
    jmp .LBB_323_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size get_bin_head, .-get_bin_head

.globl set_bin_head
.type set_bin_head, @function
.p2align 4
set_bin_head:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_324_9999
    call __vir_stack_overflow
.LBB_324_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_324_0:
    mov rsi, rdi
    mov r14, rsi
    mov r13, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov rbx, qword ptr [r10]
    mov rdi, 256
    mov rdx, 8
    imul rsi, rdx
    add rdi, rsi
    mov rdi, rbx
    mov rsi, rdi
    mov rdx, r14
    jmp .LBB_324_1
.LBB_324_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_324_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size set_bin_head, .-set_bin_head

.globl tlsf_seg_count
.type tlsf_seg_count, @function
.p2align 4
tlsf_seg_count:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_325_9999
    call __vir_stack_overflow
.LBB_325_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_325_0:
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_325_3
    jmp .LBB_325_4
.LBB_325_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_325_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_325_3:
    mov r13, 0
    mov rbx, r13
    jmp .LBB_325_1
.LBB_325_4:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov r13, 3840
    mov rdi, r14
    mov rsi, r13
    mov r13, rax
    mov rbx, r13
    jmp .LBB_325_1
.LBB_325_5:
    jmp .LBB_325_4
.LBB_325_6:
    mov rbx, r13
    jmp .LBB_325_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_seg_count, .-tlsf_seg_count

.globl tlsf_seg_add
.type tlsf_seg_add, @function
.p2align 4
tlsf_seg_add:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 384
    add r11, rax
    cmp rsp, r11
    ja .LBB_326_9999
    call __vir_stack_overflow
.LBB_326_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 352
.LBB_326_0:
    mov qword ptr [rbp - 296], rdi
    mov qword ptr [rbp - 312], rsi
    mov r10, 0
    mov qword ptr [rbp - 304], r10
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rbx, 0
    cmp r14, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_326_3
    jmp .LBB_326_4
.LBB_326_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 256]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_326_2:
    mov r12, qword ptr [rbp - 216]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_326_3:
    mov rbx, 0
    mov qword ptr [rbp - 256], rbx
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 280], r10
    mov qword ptr [rbp - 272], r13
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 264], r10
    jmp .LBB_326_1
.LBB_326_4:
    mov r12, 0
    call tlsf_seg_count
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_326_6
    jmp .LBB_326_7
.LBB_326_5:
    jmp .LBB_326_4
.LBB_326_6:
    lea r10, [rip + _vir_globals]
    add r10, 32
    mov rbx, qword ptr [r10]
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_326_8
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 248], r10
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 240], r10
    jmp .LBB_326_9
.LBB_326_7:
    mov qword ptr [rbp - 216], r14
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 224], r10
    jmp .LBB_326_2
.LBB_326_8:
    lea r10, [rip + _vir_globals]
    add r10, 32
    mov r14, qword ptr [r10]
    mov rbx, 2
    mov rbx, r14
    imul rbx, rbx
    mov r14, 2048
    cmp rbx, r14
    setl al
    movzx r14, al
    cmp r14, 0
    jne .LBB_326_10
    mov qword ptr [rbp - 200], rbx
    jmp .LBB_326_11
.LBB_326_9:
    mov qword ptr [rbp - 208], r13
    jmp .LBB_326_25
.LBB_326_10:
    mov rbx, 2048
    mov qword ptr [rbp - 200], rbx
    jmp .LBB_326_11
.LBB_326_11:
    mov rbx, 16
    mov rbx, qword ptr [rbp - 200]
    imul rbx, rbx
    mov r12, 0
    mov rdi, rbx
    call page_alloc
    mov r14, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_326_12
    jmp .LBB_326_13
.LBB_326_12:
    mov qword ptr [rbp - 144], r14
    mov r14, 0
    mov r10, qword ptr [rbp - 144]
    cmp r10, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_326_14
    jmp .LBB_326_15
.LBB_326_13:
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 200]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 224], r10
    jmp .LBB_326_2
.LBB_326_14:
    mov rbx, 137
    mov r12, 0
    mov rdi, rbx
    call sys_exit
    mov rbx, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_326_16
    jmp .LBB_326_17
.LBB_326_15:
    mov rbx, 0
    jmp .LBB_326_18
.LBB_326_16:
    jmp .LBB_326_15
.LBB_326_17:
    mov qword ptr [rbp - 216], r14
    mov r10, qword ptr [rbp - 200]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 224], r10
    jmp .LBB_326_2
.LBB_326_18:
    cmp rbx, r13
    setl al
    movzx r14, al
    cmp r14, 0
    je .LBB_326_20
    jmp .LBB_326_19
.LBB_326_19:
    mov r14, 16
    mov r10, rbx
    imul r10, r14
    mov qword ptr [rbp - 176], r10
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 160], r11
    mov r14, 16
    mov r14, rbx
    imul r14, r14
    mov rdi, qword ptr [rbp - 160]
    mov rsi, r14
    mov r14, rax
    mov rdi, qword ptr [rbp - 144]
    mov rsi, qword ptr [rbp - 176]
    mov rdx, r14
    mov r14, 16
    mov r14, rbx
    imul r14, r14
    mov r10, 8
    mov qword ptr [rbp - 128], r10
    mov r10, r14
    mov r11, qword ptr [rbp - 128]
    add r10, r11
    mov qword ptr [rbp - 88], r10
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 184], r11
    mov r14, 16
    mov r14, rbx
    imul r14, r14
    mov r10, 8
    mov qword ptr [rbp - 152], r10
    mov r11, qword ptr [rbp - 152]
    add r14, r11
    mov rdi, qword ptr [rbp - 184]
    mov rsi, r14
    mov r14, rax
    mov rdi, qword ptr [rbp - 144]
    mov rsi, qword ptr [rbp - 88]
    mov rdx, r14
    mov r14, 1
    mov r14, rbx
    add r14, r14
    mov rbx, r14
    jmp .LBB_326_18
.LBB_326_20:
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 96], r11
    mov r14, 0
    mov r10, qword ptr [rbp - 96]
    cmp r10, r14
    setne al
    movzx r14, al
    cmp r14, 0
    jne .LBB_326_21
    jmp .LBB_326_22
.LBB_326_21:
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 168], r11
    lea r10, [rip + _vir_globals]
    add r10, 32
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 120], r11
    mov r14, 16
    mov r14, qword ptr [rbp - 120]
    imul r14, r14
    mov r12, 0
    mov rdi, qword ptr [rbp - 168]
    mov rsi, r14
    call page_free
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_326_23
    jmp .LBB_326_24
.LBB_326_22:
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [rbp - 144]
    mov qword ptr [r10], r11
    lea r10, [rip + _vir_globals]
    add r10, 32
    mov r11, qword ptr [rbp - 200]
    mov qword ptr [r10], r11
    mov r10, qword ptr [rbp - 200]
    mov qword ptr [rbp - 248], r10
    mov qword ptr [rbp - 240], rbx
    jmp .LBB_326_9
.LBB_326_23:
    jmp .LBB_326_22
.LBB_326_24:
    mov qword ptr [rbp - 216], r14
    mov r10, qword ptr [rbp - 200]
    mov qword ptr [rbp - 232], r10
    mov qword ptr [rbp - 224], rbx
    jmp .LBB_326_2
.LBB_326_25:
    mov rbx, 0
    mov r10, qword ptr [rbp - 208]
    cmp r10, rbx
    setg al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_326_27
    jmp .LBB_326_26
.LBB_326_26:
    mov rbx, 1
    mov rbx, qword ptr [rbp - 208]
    sub rbx, rbx
    mov r14, 16
    imul rbx, r14
    mov qword ptr [rbp - 288], rbx
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov rbx, qword ptr [r10]
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 288]
    mov rbx, rax
    mov r11, qword ptr [rbp - 296]
    cmp rbx, r11
    setle al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_326_28
    jmp .LBB_326_29
.LBB_326_27:
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov rbx, qword ptr [r10]
    mov r14, 16
    mov r14, qword ptr [rbp - 208]
    imul r14, r14
    mov rdi, rbx
    mov rsi, r14
    mov rdx, qword ptr [rbp - 296]
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 112], r11
    mov rbx, 16
    mov r14, qword ptr [rbp - 208]
    imul r14, rbx
    mov rbx, 8
    mov rbx, r14
    add rbx, rbx
    mov rdi, qword ptr [rbp - 112]
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 312]
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 136], r11
    mov rbx, 3840
    mov r14, 1
    mov r14, r13
    add r14, r14
    mov rdi, qword ptr [rbp - 136]
    mov rsi, rbx
    mov rdx, r14
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 256], r10
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 280], r10
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 272], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 264], r10
    jmp .LBB_326_1
.LBB_326_28:
    jmp .LBB_326_27
.LBB_326_29:
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 328], r11
    mov rbx, 16
    mov r14, qword ptr [rbp - 208]
    imul r14, rbx
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov rbx, qword ptr [r10]
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 288]
    mov rbx, rax
    mov rdi, qword ptr [rbp - 328]
    mov rsi, r14
    mov rdx, rbx
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 336], r11
    mov rbx, 16
    mov rbx, qword ptr [rbp - 208]
    imul rbx, rbx
    mov r14, 8
    mov r14, rbx
    add r14, r14
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 320], r11
    mov rbx, 8
    mov rbx, qword ptr [rbp - 288]
    add rbx, rbx
    mov rdi, qword ptr [rbp - 320]
    mov rsi, rbx
    mov rbx, rax
    mov rdi, qword ptr [rbp - 336]
    mov rsi, r14
    mov rdx, rbx
    mov rbx, 1
    mov rbx, qword ptr [rbp - 208]
    sub rbx, rbx
    mov qword ptr [rbp - 208], rbx
    jmp .LBB_326_25
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_seg_add, .-tlsf_seg_add

.globl tlsf_seg_find
.type tlsf_seg_find, @function
.p2align 4
tlsf_seg_find:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 368
    add r11, rax
    cmp rsp, r11
    ja .LBB_327_9999
    call __vir_stack_overflow
.LBB_327_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 336
.LBB_327_0:
    mov r14, rdi
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_327_3
    jmp .LBB_327_4
.LBB_327_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 288]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_327_2:
    mov r12, qword ptr [rbp - 264]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_327_3:
    mov r13, 0
    mov rbx, 1
    mov rbx, r13
    sub rbx, rbx
    mov qword ptr [rbp - 288], rbx
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_327_1
.LBB_327_4:
    mov rbx, 0
    mov qword ptr [rbp - 128], rbx
    mov r12, 0
    call tlsf_seg_count
    mov r13, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_327_6
    jmp .LBB_327_7
.LBB_327_5:
    jmp .LBB_327_4
.LBB_327_6:
    mov qword ptr [rbp - 96], r13
    mov r13, qword ptr [rbp - 128]
    jmp .LBB_327_8
.LBB_327_7:
    mov qword ptr [rbp - 264], rbx
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 280], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 272], r10
    jmp .LBB_327_2
.LBB_327_8:
    mov r11, qword ptr [rbp - 96]
    cmp r13, r11
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_327_10
    jmp .LBB_327_9
.LBB_327_9:
    mov rbx, qword ptr [rbp - 96]
    sub rbx, r13
    mov r10, 2
    mov qword ptr [rbp - 152], r10
    mov rax, rbx
    cqo
    mov rcx, qword ptr [rbp - 152]
    idiv rcx
    mov rbx, rax
    mov rbx, r13
    add rbx, rbx
    mov r12, 0
    mov rdi, rbx
    call tlsf_seg_base
    mov qword ptr [rbp - 256], rax
    mov qword ptr [rbp - 224], r12
    mov r10, qword ptr [rbp - 224]
    cmp r10, 0
    je .LBB_327_11
    jmp .LBB_327_12
.LBB_327_10:
    mov r10, 1
    mov qword ptr [rbp - 144], r10
    mov r10, r13
    mov r11, qword ptr [rbp - 144]
    sub r10, r11
    mov qword ptr [rbp - 88], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 120], r10
    mov r10, 0
    mov qword ptr [rbp - 104], r10
    mov r10, qword ptr [rbp - 120]
    mov r11, qword ptr [rbp - 104]
    cmp r10, r11
    setge al
    movzx r10, al
    mov qword ptr [rbp - 176], r10
    mov r10, qword ptr [rbp - 176]
    cmp r10, 0
    jne .LBB_327_16
    jmp .LBB_327_17
.LBB_327_11:
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 112], r10
    mov r11, qword ptr [rbp - 112]
    cmp r14, r11
    setl al
    movzx r10, al
    mov qword ptr [rbp - 184], r10
    mov r10, qword ptr [rbp - 184]
    cmp r10, 0
    jne .LBB_327_13
    jmp .LBB_327_14
.LBB_327_12:
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 264], r10
    mov qword ptr [rbp - 280], r13
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 272], r10
    jmp .LBB_327_2
.LBB_327_13:
    mov qword ptr [rbp - 136], rbx
    mov qword ptr [rbp - 168], r13
    jmp .LBB_327_15
.LBB_327_14:
    mov r10, 1
    mov qword ptr [rbp - 216], r10
    mov r11, qword ptr [rbp - 216]
    add rbx, r11
    mov qword ptr [rbp - 168], rbx
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 136], r10
    jmp .LBB_327_15
.LBB_327_15:
    mov r13, qword ptr [rbp - 168]
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 96], r10
    jmp .LBB_327_8
.LBB_327_16:
    mov r12, 0
    mov rdi, qword ptr [rbp - 120]
    call tlsf_seg_base
    mov qword ptr [rbp - 240], rax
    mov qword ptr [rbp - 160], r12
    mov r10, qword ptr [rbp - 160]
    cmp r10, 0
    je .LBB_327_18
    jmp .LBB_327_19
.LBB_327_17:
    mov rbx, 0
    mov r10, 1
    mov qword ptr [rbp - 192], r10
    mov r11, qword ptr [rbp - 192]
    sub rbx, r11
    mov qword ptr [rbp - 288], rbx
    mov qword ptr [rbp - 304], r13
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_327_1
.LBB_327_18:
    mov rbx, qword ptr [rbp - 240]
    mov r12, 0
    mov rdi, qword ptr [rbp - 120]
    call tlsf_seg_size
    mov qword ptr [rbp - 208], rax
    mov qword ptr [rbp - 232], r12
    mov r10, qword ptr [rbp - 232]
    cmp r10, 0
    je .LBB_327_20
    jmp .LBB_327_21
.LBB_327_19:
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 264], r10
    mov qword ptr [rbp - 280], r13
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 272], r10
    jmp .LBB_327_2
.LBB_327_20:
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 200], r10
    cmp r14, rbx
    setge al
    movzx r10, al
    mov qword ptr [rbp - 248], r10
    add r14, 32
    mov r11, qword ptr [rbp - 200]
    add rbx, r11
    cmp r14, rbx
    setle al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 248]
    and rbx, rbx
    cmp rbx, 0
    jne .LBB_327_22
    jmp .LBB_327_23
.LBB_327_21:
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 264], r10
    mov qword ptr [rbp - 280], r13
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 272], r10
    jmp .LBB_327_2
.LBB_327_22:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 288], r10
    mov qword ptr [rbp - 304], r13
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_327_1
.LBB_327_23:
    jmp .LBB_327_17
.LBB_327_24:
    jmp .LBB_327_23
.LBB_327_25:
    mov qword ptr [rbp - 288], rbx
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_327_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_seg_find, .-tlsf_seg_find

.globl tlsf_seg_base
.type tlsf_seg_base, @function
.p2align 4
tlsf_seg_base:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_328_9999
    call __vir_stack_overflow
.LBB_328_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_328_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rbx, 0
    cmp r14, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_328_3
    jmp .LBB_328_4
.LBB_328_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_328_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_328_3:
    mov r14, 0
    mov rbx, r14
    jmp .LBB_328_1
.LBB_328_4:
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov rdi, qword ptr [r10]
    mov r14, 16
    mov r14, r13
    imul r14, r14
    mov rsi, r14
    mov r14, rax
    mov rbx, r14
    jmp .LBB_328_1
.LBB_328_5:
    jmp .LBB_328_4
.LBB_328_6:
    mov rbx, r13
    jmp .LBB_328_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_seg_base, .-tlsf_seg_base

.globl tlsf_seg_size
.type tlsf_seg_size, @function
.p2align 4
tlsf_seg_size:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_329_9999
    call __vir_stack_overflow
.LBB_329_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_329_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rbx, 0
    cmp r14, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_329_3
    jmp .LBB_329_4
.LBB_329_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_329_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_329_3:
    mov r14, 0
    mov rbx, r14
    jmp .LBB_329_1
.LBB_329_4:
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r14, qword ptr [r10]
    mov rdi, 16
    mov rsi, r13
    imul rsi, rdi
    mov rdi, 8
    mov rdi, rsi
    add rdi, rdi
    mov rdi, r14
    mov rsi, rdi
    mov r14, rax
    mov rbx, r14
    jmp .LBB_329_1
.LBB_329_5:
    jmp .LBB_329_4
.LBB_329_6:
    mov rbx, r13
    jmp .LBB_329_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_seg_size, .-tlsf_seg_size

.globl tlsf_direct_count
.type tlsf_direct_count, @function
.p2align 4
tlsf_direct_count:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_330_9999
    call __vir_stack_overflow
.LBB_330_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_330_0:
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_330_3
    jmp .LBB_330_4
.LBB_330_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_330_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_330_3:
    mov r13, 0
    mov rbx, r13
    jmp .LBB_330_1
.LBB_330_4:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov r13, 36616
    mov rdi, r14
    mov rsi, r13
    mov r13, rax
    mov rbx, r13
    jmp .LBB_330_1
.LBB_330_5:
    jmp .LBB_330_4
.LBB_330_6:
    mov rbx, r13
    jmp .LBB_330_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_direct_count, .-tlsf_direct_count

.globl tlsf_dm_hash_slot
.type tlsf_dm_hash_slot, @function
.p2align 4
tlsf_dm_hash_slot:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_333_9999
    call __vir_stack_overflow
.LBB_333_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_333_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 20
    mov rcx, rbx
    shr r13, cl
    mov rbx, 1
    mov rbx, 512
    sub rbx, rbx
    mov rbx, r13
    and rbx, rbx
    jmp .LBB_333_1
.LBB_333_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_333_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_333_3:
    jmp .LBB_333_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_dm_hash_slot, .-tlsf_dm_hash_slot

.globl tlsf_direct_hash_find
.type tlsf_direct_hash_find, @function
.p2align 4
tlsf_direct_hash_find:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 208
    add r11, rax
    cmp rsp, r11
    ja .LBB_334_9999
    call __vir_stack_overflow
.LBB_334_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 176
.LBB_334_0:
    mov qword ptr [rbp - 128], rdi
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_334_3
    jmp .LBB_334_4
.LBB_334_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 136]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_334_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_334_3:
    mov r13, 0
    mov rbx, 1
    mov rbx, r13
    sub rbx, rbx
    mov qword ptr [rbp - 136], rbx
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 152], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 144], r10
    jmp .LBB_334_1
.LBB_334_4:
    mov r12, 0
    mov rdi, qword ptr [rbp - 128]
    call tlsf_dm_hash_slot
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_334_6
    jmp .LBB_334_7
.LBB_334_5:
    jmp .LBB_334_4
.LBB_334_6:
    mov qword ptr [rbp - 88], rbx
    mov rbx, 0
    jmp .LBB_334_8
.LBB_334_7:
    mov r14, r13
    jmp .LBB_334_2
.LBB_334_8:
    cmp rbx, 512
    setl al
    movzx r13, al
    cmp r13, 0
    je .LBB_334_10
    jmp .LBB_334_9
.LBB_334_9:
    mov r13, 16
    mov r13, qword ptr [rbp - 88]
    imul r13, r13
    mov r13, 44816
    add r13, r13
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rdi, r14
    mov rsi, r13
    mov r14, rax
    mov qword ptr [rbp - 96], r14
    mov r14, 0
    mov r10, qword ptr [rbp - 96]
    cmp r10, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_334_11
    jmp .LBB_334_12
.LBB_334_10:
    mov r14, 0
    mov r10, 1
    mov qword ptr [rbp - 104], r10
    mov r11, qword ptr [rbp - 104]
    sub r14, r11
    mov qword ptr [rbp - 136], r14
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 152], r10
    mov qword ptr [rbp - 144], rbx
    jmp .LBB_334_1
.LBB_334_11:
    mov r14, 0
    mov r10, 1
    mov qword ptr [rbp - 120], r10
    mov r11, qword ptr [rbp - 120]
    sub r14, r11
    mov qword ptr [rbp - 136], r14
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 152], r10
    mov qword ptr [rbp - 144], rbx
    jmp .LBB_334_1
.LBB_334_12:
    mov r10, qword ptr [rbp - 96]
    mov r11, qword ptr [rbp - 128]
    cmp r10, r11
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_334_14
    jmp .LBB_334_15
.LBB_334_13:
    jmp .LBB_334_12
.LBB_334_14:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 112], r11
    mov r14, 8
    add r13, r14
    mov rdi, qword ptr [rbp - 112]
    mov rsi, r13
    mov r13, rax
    mov qword ptr [rbp - 136], r13
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 152], r10
    mov qword ptr [rbp - 144], rbx
    jmp .LBB_334_1
.LBB_334_15:
    mov r13, 1
    mov r14, qword ptr [rbp - 88]
    add r14, r13
    mov r13, 1
    mov r13, 512
    sub r13, r13
    mov r13, r14
    and r13, r13
    mov qword ptr [rbp - 88], r13
    mov r13, 1
    mov r13, rbx
    add r13, r13
    mov rbx, r13
    jmp .LBB_334_8
.LBB_334_16:
    jmp .LBB_334_15
.LBB_334_17:
    mov qword ptr [rbp - 136], rbx
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 152], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 144], r10
    jmp .LBB_334_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_direct_hash_find, .-tlsf_direct_hash_find

.globl tlsf_direct_hash_insert
.type tlsf_direct_hash_insert, @function
.p2align 4
tlsf_direct_hash_insert:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 240
    add r11, rax
    cmp rsp, r11
    ja .LBB_335_9999
    call __vir_stack_overflow
.LBB_335_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 208
.LBB_335_0:
    mov r14, rdi
    mov qword ptr [rbp - 184], rsi
    mov r10, 0
    mov qword ptr [rbp - 168], r10
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 192], r11
    mov rbx, 0
    mov r10, qword ptr [rbp - 192]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_335_3
    jmp .LBB_335_4
.LBB_335_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 144]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_335_2:
    mov r12, qword ptr [rbp - 136]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_335_3:
    mov rbx, 0
    mov qword ptr [rbp - 144], rbx
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 160], r10
    mov qword ptr [rbp - 152], r13
    jmp .LBB_335_1
.LBB_335_4:
    mov r12, 0
    mov rdi, r14
    call tlsf_dm_hash_slot
    mov r13, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_335_6
    jmp .LBB_335_7
.LBB_335_5:
    jmp .LBB_335_4
.LBB_335_6:
    mov qword ptr [rbp - 112], r13
    mov r13, 0
    jmp .LBB_335_8
.LBB_335_7:
    mov qword ptr [rbp - 136], rbx
    jmp .LBB_335_2
.LBB_335_8:
    cmp r13, 512
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_335_10
    jmp .LBB_335_9
.LBB_335_9:
    mov rbx, 16
    mov rbx, qword ptr [rbp - 112]
    imul rbx, rbx
    mov rbx, 44816
    add rbx, rbx
    mov qword ptr [rbp - 96], rbx
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov rbx, qword ptr [r10]
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 96]
    mov rbx, rax
    mov r10, 0
    mov qword ptr [rbp - 88], r10
    mov r11, qword ptr [rbp - 88]
    cmp rbx, r11
    sete al
    movzx r10, al
    mov qword ptr [rbp - 120], r10
    cmp rbx, r14
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 120]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_335_11
    jmp .LBB_335_12
.LBB_335_10:
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 112]
    mov qword ptr [rbp - 160], r10
    mov qword ptr [rbp - 152], r13
    jmp .LBB_335_1
.LBB_335_11:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov rbx, qword ptr [r10]
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 96]
    mov rdx, r14
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 176], r11
    mov rbx, 8
    mov rbx, qword ptr [rbp - 96]
    add rbx, rbx
    mov rdi, qword ptr [rbp - 176]
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 184]
    mov rbx, 0
    mov qword ptr [rbp - 144], rbx
    mov r10, qword ptr [rbp - 112]
    mov qword ptr [rbp - 160], r10
    mov qword ptr [rbp - 152], r13
    jmp .LBB_335_1
.LBB_335_12:
    mov rbx, 1
    mov r10, qword ptr [rbp - 112]
    add r10, rbx
    mov qword ptr [rbp - 104], r10
    mov rbx, 1
    mov rbx, 512
    sub rbx, rbx
    mov rbx, qword ptr [rbp - 104]
    and rbx, rbx
    mov qword ptr [rbp - 112], rbx
    mov rbx, 1
    mov rbx, r13
    add rbx, rbx
    mov r13, rbx
    jmp .LBB_335_8
.LBB_335_13:
    jmp .LBB_335_12
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_direct_hash_insert, .-tlsf_direct_hash_insert

.globl tlsf_direct_hash_remove
.type tlsf_direct_hash_remove, @function
.p2align 4
tlsf_direct_hash_remove:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 384
    add r11, rax
    cmp rsp, r11
    ja .LBB_336_9999
    call __vir_stack_overflow
.LBB_336_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 352
.LBB_336_0:
    mov qword ptr [rbp - 232], rdi
    mov r10, 0
    mov qword ptr [rbp - 336], r10
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_336_3
    jmp .LBB_336_4
.LBB_336_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 240]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_336_2:
    mov r12, qword ptr [rbp - 296]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_336_3:
    mov rbx, 0
    mov qword ptr [rbp - 240], rbx
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 272], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 264], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 256], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 248], r10
    jmp .LBB_336_1
.LBB_336_4:
    mov r12, 0
    mov rdi, qword ptr [rbp - 232]
    call tlsf_dm_hash_slot
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_336_6
    jmp .LBB_336_7
.LBB_336_5:
    jmp .LBB_336_4
.LBB_336_6:
    mov r14, 0
    mov qword ptr [rbp - 104], r14
    jmp .LBB_336_8
.LBB_336_7:
    mov qword ptr [rbp - 296], r13
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 304], r10
    jmp .LBB_336_2
.LBB_336_8:
    mov r10, qword ptr [rbp - 104]
    cmp r10, 512
    setl al
    movzx r13, al
    cmp r13, 0
    je .LBB_336_10
    jmp .LBB_336_9
.LBB_336_9:
    mov r13, 16
    mov r13, rbx
    imul r13, r13
    mov r14, 44816
    add r14, r13
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rdi, r13
    mov rsi, r14
    mov r13, rax
    mov r10, 0
    mov qword ptr [rbp - 112], r10
    mov r11, qword ptr [rbp - 112]
    cmp r13, r11
    sete al
    movzx r10, al
    mov qword ptr [rbp - 152], r10
    mov r10, qword ptr [rbp - 152]
    cmp r10, 0
    jne .LBB_336_11
    jmp .LBB_336_12
.LBB_336_10:
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 240], r10
    mov qword ptr [rbp - 272], rbx
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 264], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 256], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 248], r10
    jmp .LBB_336_1
.LBB_336_11:
    mov r10, 0
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 240], r10
    mov qword ptr [rbp - 272], rbx
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 264], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 256], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 248], r10
    jmp .LBB_336_1
.LBB_336_12:
    mov r11, qword ptr [rbp - 232]
    cmp r13, r11
    sete al
    movzx r10, al
    mov qword ptr [rbp - 136], r10
    mov r10, qword ptr [rbp - 136]
    cmp r10, 0
    jne .LBB_336_14
    jmp .LBB_336_15
.LBB_336_13:
    jmp .LBB_336_12
.LBB_336_14:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 128], r11
    mov r13, 0
    mov rdi, qword ptr [rbp - 128]
    mov rsi, r14
    mov rdx, r13
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 168], r11
    mov r13, 8
    mov r13, r14
    add r13, r13
    mov r14, 0
    mov rdi, qword ptr [rbp - 168]
    mov rsi, r13
    mov rdx, r14
    mov r13, 1
    mov r14, rbx
    add r14, r13
    mov r13, 1
    mov r13, 512
    sub r13, r13
    mov r13, r14
    and r13, r13
    mov qword ptr [rbp - 96], r13
    mov r13, 0
    mov qword ptr [rbp - 88], r13
    jmp .LBB_336_16
.LBB_336_15:
    mov r13, 1
    mov r14, rbx
    add r14, r13
    mov r13, 1
    mov r13, 512
    sub r13, r13
    mov r13, r14
    and r13, r13
    mov rbx, r13
    mov r13, 1
    mov r13, qword ptr [rbp - 104]
    add r13, r13
    mov qword ptr [rbp - 104], r13
    jmp .LBB_336_8
.LBB_336_16:
    mov r13, 1
    mov r13, 512
    sub r13, r13
    mov r10, qword ptr [rbp - 88]
    cmp r10, r13
    setl al
    movzx r13, al
    cmp r13, 0
    je .LBB_336_18
    jmp .LBB_336_17
.LBB_336_17:
    mov r13, 16
    mov r13, qword ptr [rbp - 96]
    imul r13, r13
    mov r13, 44816
    add r13, r13
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rdi, r14
    mov rsi, r13
    mov r14, rax
    mov qword ptr [rbp - 120], r14
    mov r14, 0
    mov r10, qword ptr [rbp - 120]
    cmp r10, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_336_19
    jmp .LBB_336_20
.LBB_336_18:
    mov r14, 0
    mov qword ptr [rbp - 240], r14
    mov qword ptr [rbp - 272], rbx
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 264], r10
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 256], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 248], r10
    jmp .LBB_336_1
.LBB_336_19:
    mov r14, 0
    mov qword ptr [rbp - 240], r14
    mov qword ptr [rbp - 272], rbx
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 264], r10
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 256], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 248], r10
    jmp .LBB_336_1
.LBB_336_20:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 200], r11
    mov r14, 8
    mov r14, r13
    add r14, r14
    mov rdi, qword ptr [rbp - 200]
    mov rsi, r14
    mov r14, rax
    mov qword ptr [rbp - 216], r14
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 192], r11
    mov r14, 0
    mov rdi, qword ptr [rbp - 192]
    mov rsi, r13
    mov rdx, r14
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 208], r11
    mov r14, 8
    mov r14, r13
    add r14, r14
    mov r10, 0
    mov qword ptr [rbp - 184], r10
    mov rdi, qword ptr [rbp - 208]
    mov rsi, r14
    mov rdx, qword ptr [rbp - 184]
    mov r12, 0
    mov rdi, qword ptr [rbp - 120]
    mov rsi, qword ptr [rbp - 216]
    call tlsf_direct_hash_insert
    mov r14, rax
    mov qword ptr [rbp - 224], r12
    mov r10, qword ptr [rbp - 224]
    cmp r10, 0
    je .LBB_336_22
    jmp .LBB_336_23
.LBB_336_21:
    jmp .LBB_336_20
.LBB_336_22:
    mov r13, 1
    mov r14, qword ptr [rbp - 96]
    add r14, r13
    mov r13, 1
    mov r13, 512
    sub r13, r13
    mov r13, r14
    and r13, r13
    mov qword ptr [rbp - 96], r13
    mov r13, 1
    mov r13, qword ptr [rbp - 88]
    add r13, r13
    mov qword ptr [rbp - 88], r13
    jmp .LBB_336_16
.LBB_336_23:
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 296], r10
    mov qword ptr [rbp - 328], rbx
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 304], r10
    jmp .LBB_336_2
.LBB_336_24:
    jmp .LBB_336_15
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_direct_hash_remove, .-tlsf_direct_hash_remove

.globl tlsf_direct_add
.type tlsf_direct_add, @function
.p2align 4
tlsf_direct_add:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_337_9999
    call __vir_stack_overflow
.LBB_337_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_337_0:
    mov qword ptr [rbp - 112], rdi
    mov qword ptr [rbp - 128], rsi
    mov r10, 0
    mov qword ptr [rbp - 136], r10
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_337_3
    jmp .LBB_337_4
.LBB_337_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 104]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_337_2:
    mov r12, qword ptr [rbp - 120]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_337_3:
    mov rbx, 0
    mov qword ptr [rbp - 104], rbx
    jmp .LBB_337_1
.LBB_337_4:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 36616
    mov rdi, r13
    mov rsi, rbx
    mov r14, rax
    mov rbx, 512
    cmp r14, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_337_6
    jmp .LBB_337_7
.LBB_337_5:
    jmp .LBB_337_4
.LBB_337_6:
    mov rbx, 36624
    mov r13, 16
    mov r13, r14
    imul r13, r13
    mov r13, rbx
    add r13, r13
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov rbx, qword ptr [r10]
    mov rdi, rbx
    mov rsi, r13
    mov rdx, qword ptr [rbp - 112]
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 88], r11
    mov rbx, 8
    mov rbx, r13
    add rbx, rbx
    mov rdi, qword ptr [rbp - 88]
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 128]
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 96], r11
    mov rbx, 36616
    mov r13, 1
    mov r13, r14
    add r13, r13
    mov rdi, qword ptr [rbp - 96]
    mov rsi, rbx
    mov rdx, r13
    mov r12, 0
    mov rdi, qword ptr [rbp - 112]
    mov rsi, r14
    call tlsf_direct_hash_insert
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_337_9
    jmp .LBB_337_10
.LBB_337_7:
    mov r13, 134
    mov r12, 0
    mov rdi, r13
    call sys_exit
    mov r13, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_337_11
    jmp .LBB_337_12
.LBB_337_8:
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 104], r10
    jmp .LBB_337_1
.LBB_337_9:
    jmp .LBB_337_8
.LBB_337_10:
    mov qword ptr [rbp - 120], rbx
    jmp .LBB_337_2
.LBB_337_11:
    jmp .LBB_337_8
.LBB_337_12:
    mov qword ptr [rbp - 120], r13
    jmp .LBB_337_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_direct_add, .-tlsf_direct_add

.globl tlsf_direct_find
.type tlsf_direct_find, @function
.p2align 4
tlsf_direct_find:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_338_9999
    call __vir_stack_overflow
.LBB_338_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_338_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    mov rdi, r13
    call tlsf_direct_hash_find
    mov r14, rax
    mov qword ptr [rbp - 88], r12
    mov r10, qword ptr [rbp - 88]
    cmp r10, 0
    je .LBB_338_3
    jmp .LBB_338_4
.LBB_338_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_338_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_338_3:
    mov r13, r14
    jmp .LBB_338_1
.LBB_338_4:
    mov rbx, qword ptr [rbp - 88]
    jmp .LBB_338_2
.LBB_338_5:
    jmp .LBB_338_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_direct_find, .-tlsf_direct_find

.globl tlsf_direct_remove
.type tlsf_direct_remove, @function
.p2align 4
tlsf_direct_remove:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 256
    add r11, rax
    cmp rsp, r11
    ja .LBB_339_9999
    call __vir_stack_overflow
.LBB_339_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 224
.LBB_339_0:
    mov qword ptr [rbp - 192], rdi
    mov r10, 0
    mov qword ptr [rbp - 208], r10
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_339_3
    jmp .LBB_339_4
.LBB_339_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 200]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_339_2:
    mov r12, qword ptr [rbp - 176]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_339_3:
    mov rbx, 0
    mov qword ptr [rbp - 200], rbx
    jmp .LBB_339_1
.LBB_339_4:
    mov r12, 0
    mov rdi, qword ptr [rbp - 192]
    call tlsf_direct_find
    mov r13, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_339_6
    jmp .LBB_339_7
.LBB_339_5:
    jmp .LBB_339_4
.LBB_339_6:
    mov r14, 0
    cmp r13, r14
    setge al
    movzx r14, al
    cmp r14, 0
    jne .LBB_339_8
    jmp .LBB_339_9
.LBB_339_7:
    mov qword ptr [rbp - 176], rbx
    jmp .LBB_339_2
.LBB_339_8:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rbx, 36616
    mov rdi, r14
    mov rsi, rbx
    mov r14, rax
    mov rbx, 1
    mov rbx, r14
    sub rbx, rbx
    mov qword ptr [rbp - 88], rbx
    mov r11, qword ptr [rbp - 88]
    cmp r13, r11
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_339_10
    jmp .LBB_339_11
.LBB_339_9:
    mov r12, 0
    mov rdi, qword ptr [rbp - 192]
    call tlsf_direct_hash_remove
    mov rbx, rax
    mov qword ptr [rbp - 184], r12
    mov r10, qword ptr [rbp - 184]
    cmp r10, 0
    je .LBB_339_14
    jmp .LBB_339_15
.LBB_339_10:
    mov rbx, 36624
    mov r14, 16
    mov r14, qword ptr [rbp - 88]
    imul r14, r14
    mov r14, rbx
    add r14, r14
    mov rbx, 36624
    mov r10, 16
    mov qword ptr [rbp - 144], r10
    mov r10, r13
    mov r11, qword ptr [rbp - 144]
    imul r10, r11
    mov qword ptr [rbp - 136], r10
    mov r11, qword ptr [rbp - 136]
    add rbx, r11
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 128], r11
    mov rdi, qword ptr [rbp - 128]
    mov rsi, r14
    mov qword ptr [rbp - 120], rax
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 160], r10
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 112], r11
    mov rdi, qword ptr [rbp - 112]
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 160]
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 168], r11
    mov r10, 8
    mov qword ptr [rbp - 104], r10
    mov r11, qword ptr [rbp - 104]
    add rbx, r11
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 152], r11
    mov r10, 8
    mov qword ptr [rbp - 96], r10
    mov r11, qword ptr [rbp - 96]
    add r14, r11
    mov rdi, qword ptr [rbp - 152]
    mov rsi, r14
    mov r14, rax
    mov rdi, qword ptr [rbp - 168]
    mov rsi, rbx
    mov rdx, r14
    mov r12, 0
    mov rdi, qword ptr [rbp - 160]
    mov rsi, r13
    call tlsf_direct_hash_insert
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_339_12
    jmp .LBB_339_13
.LBB_339_11:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rbx, 36616
    mov rdi, r14
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 88]
    jmp .LBB_339_9
.LBB_339_12:
    jmp .LBB_339_11
.LBB_339_13:
    mov qword ptr [rbp - 176], r13
    jmp .LBB_339_2
.LBB_339_14:
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_339_1
.LBB_339_15:
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 176], r10
    jmp .LBB_339_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_direct_remove, .-tlsf_direct_remove

.globl tlsf_fls
.type tlsf_fls, @function
.p2align 4
tlsf_fls:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 192
    add r11, rax
    cmp rsp, r11
    ja .LBB_340_9999
    call __vir_stack_overflow
.LBB_340_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 160
.LBB_340_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setle al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_340_3
    jmp .LBB_340_4
.LBB_340_1:
    mov r12, 0
    mov rax, rdi
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_340_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_340_3:
    mov rbx, -1
    mov rdi, rbx
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 136], r10
    mov r14, qword ptr [rbp - 144]
    jmp .LBB_340_1
.LBB_340_4:
    mov r13, 0
    mov rbx, qword ptr [rbp - 88]
    mov rsi, 32
    mov rcx, rsi
    mov rdx, rbx
    shr rdx, cl
    mov rsi, 0
    cmp rdx, rsi
    setne al
    movzx rsi, al
    cmp rsi, 0
    jne .LBB_340_6
    mov rdx, r13
    mov rsi, rbx
    jmp .LBB_340_7
.LBB_340_5:
    jmp .LBB_340_4
.LBB_340_6:
    mov r10, 32
    mov qword ptr [rbp - 128], r10
    mov r11, qword ptr [rbp - 128]
    add r13, r11
    mov rdx, r13
    mov r13, 32
    mov rcx, r13
    shr rbx, cl
    mov rsi, rbx
    jmp .LBB_340_7
.LBB_340_7:
    mov rbx, 16
    mov rcx, rbx
    mov r13, rsi
    shr r13, cl
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_340_8
    mov r13, rdx
    mov rbx, rsi
    jmp .LBB_340_9
.LBB_340_8:
    mov r10, 16
    mov qword ptr [rbp - 120], r10
    mov r11, qword ptr [rbp - 120]
    add rdx, r11
    mov r13, rdx
    mov rdx, 16
    mov rcx, rdx
    shr rsi, cl
    mov rbx, rsi
    jmp .LBB_340_9
.LBB_340_9:
    mov rsi, 8
    mov rcx, rsi
    mov rdx, rbx
    shr rdx, cl
    mov rsi, 0
    cmp rdx, rsi
    setne al
    movzx rsi, al
    cmp rsi, 0
    jne .LBB_340_10
    mov rdx, r13
    mov rsi, rbx
    jmp .LBB_340_11
.LBB_340_10:
    mov r10, 8
    mov qword ptr [rbp - 112], r10
    mov r11, qword ptr [rbp - 112]
    add r13, r11
    mov rdx, r13
    mov r13, 8
    mov rcx, r13
    shr rbx, cl
    mov rsi, rbx
    jmp .LBB_340_11
.LBB_340_11:
    mov rbx, 4
    mov rcx, rbx
    mov r13, rsi
    shr r13, cl
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_340_12
    mov r13, rdx
    mov rbx, rsi
    jmp .LBB_340_13
.LBB_340_12:
    mov r10, 4
    mov qword ptr [rbp - 104], r10
    mov r11, qword ptr [rbp - 104]
    add rdx, r11
    mov r13, rdx
    mov rdx, 4
    mov rcx, rdx
    shr rsi, cl
    mov rbx, rsi
    jmp .LBB_340_13
.LBB_340_13:
    mov rsi, 2
    mov rcx, rsi
    mov rdx, rbx
    shr rdx, cl
    mov rsi, 0
    cmp rdx, rsi
    setne al
    movzx rsi, al
    cmp rsi, 0
    jne .LBB_340_14
    mov rdx, r13
    mov rsi, rbx
    jmp .LBB_340_15
.LBB_340_14:
    mov r10, 2
    mov qword ptr [rbp - 96], r10
    mov r11, qword ptr [rbp - 96]
    add r13, r11
    mov rdx, r13
    mov r13, 2
    mov rcx, r13
    shr rbx, cl
    mov rsi, rbx
    jmp .LBB_340_15
.LBB_340_15:
    mov rbx, 1
    mov rcx, rbx
    mov r13, rsi
    shr r13, cl
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_340_16
    mov r13, rdx
    jmp .LBB_340_17
.LBB_340_16:
    mov rbx, 1
    mov rbx, rdx
    add rbx, rbx
    mov r13, rbx
    jmp .LBB_340_17
.LBB_340_17:
    mov rdi, r13
    mov qword ptr [rbp - 136], r13
    mov r14, rsi
    jmp .LBB_340_1
.LBB_340_18:
    mov rdi, rbx
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 136], r10
    mov r14, qword ptr [rbp - 144]
    jmp .LBB_340_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_fls, .-tlsf_fls

.globl tlsf_ffs
.type tlsf_ffs, @function
.p2align 4
tlsf_ffs:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 144
    add r11, rax
    cmp rsp, r11
    ja .LBB_341_9999
    call __vir_stack_overflow
.LBB_341_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 112
.LBB_341_0:
    mov r14, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    cmp r14, rbx
    setle al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_341_3
    jmp .LBB_341_4
.LBB_341_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_341_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_341_3:
    mov rbx, -1
    mov r13, rbx
    jmp .LBB_341_1
.LBB_341_4:
    mov rbx, 0
    sub rbx, r14
    mov rbx, r14
    and rbx, rbx
    mov r12, 0
    mov rdi, rbx
    call tlsf_fls
    mov qword ptr [rbp - 88], rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_341_6
    jmp .LBB_341_7
.LBB_341_5:
    jmp .LBB_341_4
.LBB_341_6:
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_341_1
.LBB_341_7:
    mov qword ptr [rbp - 96], rbx
    jmp .LBB_341_2
.LBB_341_8:
    mov r13, rbx
    jmp .LBB_341_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_ffs, .-tlsf_ffs

.globl tlsf_mapping_bin
.type tlsf_mapping_bin, @function
.p2align 4
tlsf_mapping_bin:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 144
    add r11, rax
    cmp rsp, r11
    ja .LBB_342_9999
    call __vir_stack_overflow
.LBB_342_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 112
.LBB_342_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    cmp r13, 32
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_342_3
    mov qword ptr [rbp - 88], r13
    jmp .LBB_342_4
.LBB_342_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 104]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_342_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_342_3:
    mov r10, 32
    mov qword ptr [rbp - 88], r10
    jmp .LBB_342_4
.LBB_342_4:
    mov r12, 0
    mov rdi, qword ptr [rbp - 88]
    call tlsf_fls
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_342_5
    jmp .LBB_342_6
.LBB_342_5:
    mov r14, 5
    cmp rbx, r14
    setl al
    movzx r14, al
    cmp r14, 0
    jne .LBB_342_7
    jmp .LBB_342_8
.LBB_342_6:
    mov qword ptr [rbp - 96], r13
    jmp .LBB_342_2
.LBB_342_7:
    mov r13, 5
    mov rbx, r13
    jmp .LBB_342_8
.LBB_342_8:
    mov r13, 32
    cmp rbx, r13
    setg al
    movzx r13, al
    cmp r13, 0
    jne .LBB_342_9
    mov r13, rbx
    jmp .LBB_342_10
.LBB_342_9:
    mov rbx, 32
    mov r13, rbx
    jmp .LBB_342_10
.LBB_342_10:
    mov rbx, 5
    mov r14, r13
    sub r14, rbx
    mov rbx, 4
    mov rbx, r13
    sub rbx, rbx
    mov rcx, rbx
    mov r13, qword ptr [rbp - 88]
    shr r13, cl
    mov rbx, 15
    and r13, rbx
    mov rbx, 16
    mov rbx, r14
    imul rbx, rbx
    add rbx, r13
    mov qword ptr [rbp - 104], rbx
    jmp .LBB_342_1
.LBB_342_11:
    jmp .LBB_342_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_mapping_bin, .-tlsf_mapping_bin

.globl tlsf_search_suitable_bin
.type tlsf_search_suitable_bin, @function
.p2align 4
tlsf_search_suitable_bin:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 464
    add r11, rax
    cmp rsp, r11
    ja .LBB_343_9999
    call __vir_stack_overflow
.LBB_343_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 432
.LBB_343_0:
    mov rbx, rdi
    mov r13, 0
    mov r13, 0
    cmp rbx, 32
    setl al
    movzx r13, al
    cmp r13, 0
    jne .LBB_343_3
    mov qword ptr [rbp - 128], rbx
    jmp .LBB_343_4
.LBB_343_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 416]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_343_2:
    mov r12, qword ptr [rbp - 352]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_343_3:
    mov r10, 32
    mov qword ptr [rbp - 128], r10
    jmp .LBB_343_4
.LBB_343_4:
    mov r12, 0
    mov rdi, qword ptr [rbp - 128]
    call tlsf_fls
    mov r14, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_343_5
    jmp .LBB_343_6
.LBB_343_5:
    mov rbx, 5
    cmp r14, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_343_7
    jmp .LBB_343_8
.LBB_343_6:
    mov qword ptr [rbp - 352], r13
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 392]
    mov qword ptr [rbp - 360], r10
    jmp .LBB_343_2
.LBB_343_7:
    mov rbx, 5
    mov r14, rbx
    jmp .LBB_343_8
.LBB_343_8:
    mov r13, 1
    mov rbx, 4
    mov rbx, r14
    sub rbx, rbx
    mov rcx, rbx
    mov rbx, r13
    shl rbx, cl
    mov r13, 1
    sub rbx, r13
    mov rbx, qword ptr [rbp - 128]
    add rbx, rbx
    mov qword ptr [rbp - 320], rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 320]
    call tlsf_fls
    mov r13, rax
    mov qword ptr [rbp - 168], r12
    mov r10, qword ptr [rbp - 168]
    cmp r10, 0
    je .LBB_343_9
    jmp .LBB_343_10
.LBB_343_9:
    mov rbx, 5
    cmp r13, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_343_11
    jmp .LBB_343_12
.LBB_343_10:
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 368], r14
    mov r10, qword ptr [rbp - 392]
    mov qword ptr [rbp - 360], r10
    jmp .LBB_343_2
.LBB_343_11:
    mov rbx, 5
    mov r13, rbx
    jmp .LBB_343_12
.LBB_343_12:
    mov rbx, 32
    cmp r13, rbx
    setg al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_343_13
    jmp .LBB_343_14
.LBB_343_13:
    mov rbx, 32
    mov r13, rbx
    jmp .LBB_343_14
.LBB_343_14:
    mov rbx, 5
    mov rbx, r13
    sub rbx, rbx
    mov qword ptr [rbp - 96], rbx
    mov rbx, 4
    mov rbx, r13
    sub rbx, rbx
    mov rcx, rbx
    mov r10, qword ptr [rbp - 320]
    shr r10, cl
    mov qword ptr [rbp - 224], r10
    mov rbx, 15
    mov rbx, qword ptr [rbp - 224]
    and rbx, rbx
    mov qword ptr [rbp - 328], rbx
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov rbx, qword ptr [r10]
    mov r10, 1
    mov qword ptr [rbp - 216], r10
    mov r11, qword ptr [rbp - 216]
    add rbx, r11
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov qword ptr [r10], rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 96]
    call get_sl_bitmap
    mov qword ptr [rbp - 288], rax
    mov qword ptr [rbp - 280], r12
    mov r10, qword ptr [rbp - 280]
    cmp r10, 0
    je .LBB_343_15
    jmp .LBB_343_16
.LBB_343_15:
    mov rbx, 0
    mov r10, 1
    mov qword ptr [rbp - 208], r10
    mov r11, qword ptr [rbp - 208]
    sub rbx, r11
    mov rcx, qword ptr [rbp - 328]
    shl rbx, cl
    mov rbx, qword ptr [rbp - 288]
    and rbx, rbx
    mov r10, 0
    mov qword ptr [rbp - 120], r10
    mov r11, qword ptr [rbp - 120]
    cmp rbx, r11
    setne al
    movzx r10, al
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 200]
    cmp r10, 0
    jne .LBB_343_17
    jmp .LBB_343_18
.LBB_343_16:
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 368], r14
    mov qword ptr [rbp - 360], r13
    jmp .LBB_343_2
.LBB_343_17:
    mov r12, 0
    mov rdi, rbx
    call tlsf_ffs
    mov qword ptr [rbp - 312], rax
    mov qword ptr [rbp - 296], r12
    mov r10, qword ptr [rbp - 296]
    cmp r10, 0
    je .LBB_343_19
    jmp .LBB_343_20
.LBB_343_18:
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov rbx, qword ptr [r10]
    mov r10, 1
    mov qword ptr [rbp - 192], r10
    mov r11, qword ptr [rbp - 192]
    add rbx, r11
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov qword ptr [r10], rbx
    mov rbx, 1
    mov rbx, qword ptr [rbp - 96]
    add rbx, rbx
    cmp rbx, 28
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_343_22
    jmp .LBB_343_23
.LBB_343_19:
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 264], r10
    mov rbx, 16
    mov rbx, qword ptr [rbp - 96]
    imul rbx, rbx
    mov r11, qword ptr [rbp - 264]
    add rbx, r11
    mov qword ptr [rbp - 416], rbx
    jmp .LBB_343_1
.LBB_343_20:
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 368], r14
    mov qword ptr [rbp - 360], r13
    jmp .LBB_343_2
.LBB_343_21:
    jmp .LBB_343_18
.LBB_343_22:
    mov r12, 0
    call get_fl_bitmap
    mov qword ptr [rbp - 400], rax
    mov qword ptr [rbp - 344], r12
    mov r10, qword ptr [rbp - 344]
    cmp r10, 0
    je .LBB_343_24
    jmp .LBB_343_25
.LBB_343_23:
    mov rbx, 5
    mov rbx, r14
    sub rbx, rbx
    mov qword ptr [rbp - 304], rbx
    mov rbx, 4
    mov rbx, r14
    sub rbx, rbx
    mov rcx, rbx
    mov r10, qword ptr [rbp - 128]
    shr r10, cl
    mov qword ptr [rbp - 176], r10
    mov rbx, 15
    mov rbx, qword ptr [rbp - 176]
    and rbx, rbx
    mov qword ptr [rbp - 240], rbx
    mov rbx, 16
    mov rbx, qword ptr [rbp - 304]
    imul rbx, rbx
    mov r11, qword ptr [rbp - 240]
    add rbx, r11
    mov qword ptr [rbp - 384], rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 384]
    call get_bin_head
    mov qword ptr [rbp - 408], rax
    mov qword ptr [rbp - 376], r12
    mov r10, qword ptr [rbp - 376]
    cmp r10, 0
    je .LBB_343_35
    jmp .LBB_343_36
.LBB_343_24:
    mov rbx, 0
    mov r10, 1
    mov qword ptr [rbp - 184], r10
    mov r10, rbx
    mov r11, qword ptr [rbp - 184]
    sub r10, r11
    mov qword ptr [rbp - 88], r10
    mov rbx, 1
    mov rbx, qword ptr [rbp - 96]
    add rbx, rbx
    mov rcx, rbx
    mov rbx, qword ptr [rbp - 88]
    shl rbx, cl
    mov rbx, qword ptr [rbp - 400]
    and rbx, rbx
    mov r10, 0
    mov qword ptr [rbp - 112], r10
    mov r11, qword ptr [rbp - 112]
    cmp rbx, r11
    setne al
    movzx r10, al
    mov qword ptr [rbp - 160], r10
    mov r10, qword ptr [rbp - 160]
    cmp r10, 0
    jne .LBB_343_26
    jmp .LBB_343_27
.LBB_343_25:
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 368], r14
    mov qword ptr [rbp - 360], r13
    jmp .LBB_343_2
.LBB_343_26:
    mov r12, 0
    mov rdi, rbx
    call tlsf_ffs
    mov rbx, rax
    mov qword ptr [rbp - 144], r12
    mov r10, qword ptr [rbp - 144]
    cmp r10, 0
    je .LBB_343_28
    jmp .LBB_343_29
.LBB_343_27:
    jmp .LBB_343_23
.LBB_343_28:
    mov qword ptr [rbp - 136], rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 136]
    call get_sl_bitmap
    mov qword ptr [rbp - 256], rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_343_30
    jmp .LBB_343_31
.LBB_343_29:
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 368], r14
    mov qword ptr [rbp - 360], r13
    jmp .LBB_343_2
.LBB_343_30:
    mov r12, 0
    mov rdi, qword ptr [rbp - 256]
    call tlsf_ffs
    mov qword ptr [rbp - 248], rax
    mov qword ptr [rbp - 232], r12
    mov r10, qword ptr [rbp - 232]
    cmp r10, 0
    je .LBB_343_32
    jmp .LBB_343_33
.LBB_343_31:
    mov qword ptr [rbp - 352], rbx
    mov qword ptr [rbp - 368], r14
    mov qword ptr [rbp - 360], r13
    jmp .LBB_343_2
.LBB_343_32:
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 272], r10
    mov rbx, 16
    mov rbx, qword ptr [rbp - 136]
    imul rbx, rbx
    mov r11, qword ptr [rbp - 272]
    add rbx, r11
    mov qword ptr [rbp - 416], rbx
    jmp .LBB_343_1
.LBB_343_33:
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 368], r14
    mov qword ptr [rbp - 360], r13
    jmp .LBB_343_2
.LBB_343_34:
    jmp .LBB_343_27
.LBB_343_35:
    mov rbx, qword ptr [rbp - 408]
    mov r10, 0
    mov qword ptr [rbp - 104], r10
    mov r11, qword ptr [rbp - 104]
    cmp rbx, r11
    setne al
    movzx r10, al
    mov qword ptr [rbp - 152], r10
    mov r10, qword ptr [rbp - 152]
    cmp r10, 0
    jne .LBB_343_37
    jmp .LBB_343_38
.LBB_343_36:
    mov r10, qword ptr [rbp - 376]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 368], r14
    mov qword ptr [rbp - 360], r13
    jmp .LBB_343_2
.LBB_343_37:
    mov r13, 0
    mov rdi, rbx
    mov rsi, r13
    mov r13, rax
    mov rdi, 15
    mov rbx, rax
    mov rbx, r13
    and rbx, rbx
    mov r11, qword ptr [rbp - 128]
    cmp rbx, r11
    setge al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_343_39
    jmp .LBB_343_40
.LBB_343_38:
    mov rbx, -1
    mov qword ptr [rbp - 416], rbx
    jmp .LBB_343_1
.LBB_343_39:
    mov r10, qword ptr [rbp - 384]
    mov qword ptr [rbp - 416], r10
    jmp .LBB_343_1
.LBB_343_40:
    jmp .LBB_343_38
.LBB_343_41:
    jmp .LBB_343_40
.LBB_343_42:
    mov qword ptr [rbp - 416], rbx
    jmp .LBB_343_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_search_suitable_bin, .-tlsf_search_suitable_bin

.globl tlsf_insert_block
.type tlsf_insert_block, @function
.p2align 4
tlsf_insert_block:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 208
    add r11, rax
    cmp rsp, r11
    ja .LBB_344_9999
    call __vir_stack_overflow
.LBB_344_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 176
.LBB_344_0:
    mov qword ptr [rbp - 128], rdi
    mov r10, 0
    mov qword ptr [rbp - 160], r10
    mov rbx, 0
    mov rbx, 0
    mov rdi, qword ptr [rbp - 128]
    mov rsi, rbx
    mov r13, rax
    mov rdi, 15
    mov rbx, rax
    mov rbx, r13
    and rbx, rbx
    mov r12, 0
    mov rdi, rbx
    call tlsf_mapping_bin
    mov rbx, rax
    mov qword ptr [rbp - 152], r12
    mov r10, qword ptr [rbp - 152]
    cmp r10, 0
    je .LBB_344_3
    jmp .LBB_344_4
.LBB_344_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 160]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_344_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_344_3:
    mov qword ptr [rbp - 88], rbx
    mov rbx, 16
    mov rax, qword ptr [rbp - 88]
    cqo
    mov rcx, rbx
    idiv rcx
    mov rbx, rax
    mov qword ptr [rbp - 136], rbx
    mov rbx, 15
    mov rbx, qword ptr [rbp - 88]
    and rbx, rbx
    mov qword ptr [rbp - 144], rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 88]
    call get_bin_head
    mov r13, rax
    mov qword ptr [rbp - 120], r12
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    je .LBB_344_5
    jmp .LBB_344_6
.LBB_344_4:
    mov r14, qword ptr [rbp - 152]
    jmp .LBB_344_2
.LBB_344_5:
    mov r10, 16
    mov qword ptr [rbp - 96], r10
    mov rbx, 0
    mov rdi, qword ptr [rbp - 128]
    mov rsi, qword ptr [rbp - 96]
    mov rdx, rbx
    mov rbx, 24
    mov rdi, qword ptr [rbp - 128]
    mov rsi, rbx
    mov rdx, r13
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_344_7
    jmp .LBB_344_8
.LBB_344_6:
    mov r14, qword ptr [rbp - 120]
    jmp .LBB_344_2
.LBB_344_7:
    mov rbx, 16
    mov rdi, r13
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 128]
    jmp .LBB_344_8
.LBB_344_8:
    mov r12, 0
    mov rdi, qword ptr [rbp - 88]
    mov rsi, qword ptr [rbp - 128]
    call set_bin_head
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_344_9
    jmp .LBB_344_10
.LBB_344_9:
    mov r12, 0
    mov rdi, qword ptr [rbp - 136]
    call get_sl_bitmap
    mov qword ptr [rbp - 112], rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_344_11
    jmp .LBB_344_12
.LBB_344_10:
    mov r14, r13
    jmp .LBB_344_2
.LBB_344_11:
    mov r13, 1
    mov rcx, qword ptr [rbp - 144]
    shl r13, cl
    mov r13, qword ptr [rbp - 112]
    or r13, r13
    mov r12, 0
    mov rdi, qword ptr [rbp - 136]
    mov rsi, r13
    call set_sl_bitmap
    mov r13, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_344_13
    jmp .LBB_344_14
.LBB_344_12:
    mov r14, rbx
    jmp .LBB_344_2
.LBB_344_13:
    mov r12, 0
    call get_fl_bitmap
    mov qword ptr [rbp - 104], rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_344_15
    jmp .LBB_344_16
.LBB_344_14:
    mov r14, r13
    jmp .LBB_344_2
.LBB_344_15:
    mov r13, 1
    mov rcx, qword ptr [rbp - 136]
    shl r13, cl
    mov r13, qword ptr [rbp - 104]
    or r13, r13
    mov r12, 0
    mov rdi, r13
    call set_fl_bitmap
    mov r13, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_344_17
    jmp .LBB_344_18
.LBB_344_16:
    mov r14, rbx
    jmp .LBB_344_2
.LBB_344_17:
    jmp .LBB_344_1
.LBB_344_18:
    mov r14, r13
    jmp .LBB_344_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_insert_block, .-tlsf_insert_block

.globl tlsf_remove_block
.type tlsf_remove_block, @function
.p2align 4
tlsf_remove_block:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 192
    add r11, rax
    cmp rsp, r11
    ja .LBB_345_9999
    call __vir_stack_overflow
.LBB_345_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 160
.LBB_345_0:
    mov qword ptr [rbp - 112], rdi
    mov r10, 0
    mov qword ptr [rbp - 144], r10
    mov rbx, 0
    mov rbx, 0
    mov rdi, qword ptr [rbp - 112]
    mov rsi, rbx
    mov r13, rax
    mov rdi, 15
    mov rbx, rax
    mov rbx, r13
    and rbx, rbx
    mov r12, 0
    mov rdi, rbx
    call tlsf_mapping_bin
    mov rbx, rax
    mov qword ptr [rbp - 136], r12
    mov r10, qword ptr [rbp - 136]
    cmp r10, 0
    je .LBB_345_3
    jmp .LBB_345_4
.LBB_345_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 144]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_345_2:
    mov r12, qword ptr [rbp - 104]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_345_3:
    mov qword ptr [rbp - 88], rbx
    mov rbx, 16
    mov rax, qword ptr [rbp - 88]
    cqo
    mov rcx, rbx
    idiv rcx
    mov rbx, rax
    mov qword ptr [rbp - 120], rbx
    mov rbx, 15
    mov rbx, qword ptr [rbp - 88]
    and rbx, rbx
    mov qword ptr [rbp - 128], rbx
    mov rbx, 16
    mov rdi, qword ptr [rbp - 112]
    mov rsi, rbx
    mov r13, rax
    mov rbx, 24
    mov rdi, qword ptr [rbp - 112]
    mov rsi, rbx
    mov rbx, rax
    mov r14, 0
    cmp r13, r14
    setne al
    movzx r14, al
    cmp r14, 0
    jne .LBB_345_5
    jmp .LBB_345_6
.LBB_345_4:
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 104], r10
    jmp .LBB_345_2
.LBB_345_5:
    mov r14, 24
    mov rdi, r13
    mov rsi, r14
    mov rdx, rbx
    jmp .LBB_345_7
.LBB_345_6:
    mov r12, 0
    mov rdi, qword ptr [rbp - 88]
    mov rsi, rbx
    call set_bin_head
    mov r14, rax
    mov qword ptr [rbp - 96], r12
    mov r10, qword ptr [rbp - 96]
    cmp r10, 0
    je .LBB_345_8
    jmp .LBB_345_9
.LBB_345_7:
    mov r14, 0
    cmp rbx, r14
    setne al
    movzx r14, al
    cmp r14, 0
    jne .LBB_345_10
    jmp .LBB_345_11
.LBB_345_8:
    jmp .LBB_345_7
.LBB_345_9:
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 104], r10
    jmp .LBB_345_2
.LBB_345_10:
    mov r14, 16
    mov rdi, rbx
    mov rsi, r14
    mov rdx, r13
    jmp .LBB_345_11
.LBB_345_11:
    mov r13, 16
    mov rbx, 0
    mov rdi, qword ptr [rbp - 112]
    mov rsi, r13
    mov rdx, rbx
    mov r13, 24
    mov rbx, 0
    mov rdi, qword ptr [rbp - 112]
    mov rsi, r13
    mov rdx, rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 88]
    call get_bin_head
    mov r14, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_345_12
    jmp .LBB_345_13
.LBB_345_12:
    mov rbx, 0
    cmp r14, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_345_14
    jmp .LBB_345_15
.LBB_345_13:
    mov qword ptr [rbp - 104], r13
    jmp .LBB_345_2
.LBB_345_14:
    mov r12, 0
    mov rdi, qword ptr [rbp - 120]
    call get_sl_bitmap
    mov r13, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_345_16
    jmp .LBB_345_17
.LBB_345_15:
    jmp .LBB_345_1
.LBB_345_16:
    mov r14, 1
    mov rcx, qword ptr [rbp - 128]
    shl r14, cl
    mov rdi, r14
    mov r14, rax
    mov r14, r13
    and r14, r14
    mov r12, 0
    mov rdi, qword ptr [rbp - 120]
    mov rsi, r14
    call set_sl_bitmap
    mov r13, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_345_18
    jmp .LBB_345_19
.LBB_345_17:
    mov qword ptr [rbp - 104], rbx
    jmp .LBB_345_2
.LBB_345_18:
    mov rbx, 0
    cmp r14, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_345_20
    jmp .LBB_345_21
.LBB_345_19:
    mov qword ptr [rbp - 104], r13
    jmp .LBB_345_2
.LBB_345_20:
    mov r12, 0
    call get_fl_bitmap
    mov r13, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_345_22
    jmp .LBB_345_23
.LBB_345_21:
    jmp .LBB_345_15
.LBB_345_22:
    mov r14, 1
    mov rcx, qword ptr [rbp - 120]
    shl r14, cl
    mov rdi, r14
    mov r14, rax
    and r13, r14
    mov r12, 0
    mov rdi, r13
    call set_fl_bitmap
    mov r13, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_345_24
    jmp .LBB_345_25
.LBB_345_23:
    mov qword ptr [rbp - 104], rbx
    jmp .LBB_345_2
.LBB_345_24:
    jmp .LBB_345_21
.LBB_345_25:
    mov qword ptr [rbp - 104], r13
    jmp .LBB_345_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size tlsf_remove_block, .-tlsf_remove_block

.globl heap_init
.type heap_init, @function
.p2align 4
heap_init:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 304
    add r11, rax
    cmp rsp, r11
    ja .LBB_346_9999
    call __vir_stack_overflow
.LBB_346_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 272
.LBB_346_0:
    mov qword ptr [rbp - 240], rdi
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_346_3
    jmp .LBB_346_4
.LBB_346_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 216]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_346_2:
    mov r12, qword ptr [rbp - 192]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_346_3:
    mov rbx, 65536
    mov r12, 0
    mov rdi, rbx
    call page_alloc
    mov rbx, rax
    mov qword ptr [rbp - 112], r12
    mov r10, qword ptr [rbp - 112]
    cmp r10, 0
    je .LBB_346_5
    jmp .LBB_346_6
.LBB_346_4:
    mov r13, 0
    jmp .LBB_346_10
.LBB_346_5:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov qword ptr [r10], rbx
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rbx, 0
    cmp r14, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_346_7
    jmp .LBB_346_8
.LBB_346_6:
    mov r10, qword ptr [rbp - 112]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_346_2
.LBB_346_7:
    mov rbx, 0
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 224], r10
    jmp .LBB_346_1
.LBB_346_8:
    jmp .LBB_346_4
.LBB_346_9:
    jmp .LBB_346_8
.LBB_346_10:
    mov rbx, 8456
    cmp r13, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_346_12
    jmp .LBB_346_11
.LBB_346_11:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rbx, 0
    mov rdi, r14
    mov rsi, r13
    mov rdx, rbx
    mov rbx, 8
    mov rbx, r13
    add rbx, rbx
    mov r13, rbx
    jmp .LBB_346_10
.LBB_346_12:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 120], r11
    mov r14, 36616
    mov rbx, 0
    mov rdi, qword ptr [rbp - 120]
    mov rsi, r14
    mov rdx, rbx
    mov r14, qword ptr [rbp - 240]
    cmp r14, 1048576
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_346_13
    mov rbx, r14
    jmp .LBB_346_14
.LBB_346_13:
    mov rbx, 1048576
    jmp .LBB_346_14
.LBB_346_14:
    mov r12, 0
    call rt_page_size
    mov r14, rax
    mov qword ptr [rbp - 176], r12
    mov r10, qword ptr [rbp - 176]
    cmp r10, 0
    je .LBB_346_15
    jmp .LBB_346_16
.LBB_346_15:
    mov qword ptr [rbp - 104], r14
    mov r14, rbx
    mov r11, qword ptr [rbp - 104]
    add r14, r11
    mov r10, 1
    mov qword ptr [rbp - 128], r10
    mov r11, qword ptr [rbp - 128]
    sub r14, r11
    mov rax, r14
    cqo
    mov rcx, qword ptr [rbp - 104]
    idiv rcx
    mov r14, rax
    mov r11, qword ptr [rbp - 104]
    imul r14, r11
    mov qword ptr [rbp - 88], r14
    mov r12, 0
    mov rdi, qword ptr [rbp - 88]
    call page_alloc
    mov r14, rax
    mov qword ptr [rbp - 136], r12
    mov r10, qword ptr [rbp - 136]
    cmp r10, 0
    je .LBB_346_17
    jmp .LBB_346_18
.LBB_346_16:
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 192], r10
    mov qword ptr [rbp - 208], r13
    mov qword ptr [rbp - 200], rbx
    jmp .LBB_346_2
.LBB_346_17:
    mov rbx, r14
    mov r14, 0
    cmp rbx, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_346_19
    jmp .LBB_346_20
.LBB_346_18:
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 192], r10
    mov qword ptr [rbp - 208], r13
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_346_2
.LBB_346_19:
    mov r14, 0
    mov qword ptr [rbp - 216], r14
    mov qword ptr [rbp - 232], r13
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 224], r10
    jmp .LBB_346_1
.LBB_346_20:
    mov r14, qword ptr [rbp - 88]
    sub r14, 16
    mov qword ptr [rbp - 96], r14
    mov r14, rbx
    mov r11, qword ptr [rbp - 96]
    add r14, r11
    mov qword ptr [rbp - 160], r14
    mov r10, 0
    mov qword ptr [rbp - 152], r10
    mov r14, qword ptr [rbp - 96]
    mov r11, 1
    or r14, r11
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 152]
    mov rdx, r14
    mov r10, 8
    mov qword ptr [rbp - 144], r10
    mov r14, 0
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 144]
    mov rdx, r14
    mov r14, 0
    mov rdi, qword ptr [rbp - 160]
    mov rsi, r14
    mov rdx, 2
    mov r14, 8
    mov rdi, qword ptr [rbp - 160]
    mov rsi, r14
    mov rdx, qword ptr [rbp - 96]
    mov r12, 0
    mov rdi, rbx
    call tlsf_insert_block
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_346_22
    jmp .LBB_346_23
.LBB_346_21:
    jmp .LBB_346_20
.LBB_346_22:
    mov r12, 0
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 88]
    call tlsf_seg_add
    mov qword ptr [rbp - 184], rax
    mov qword ptr [rbp - 168], r12
    mov r10, qword ptr [rbp - 168]
    cmp r10, 0
    je .LBB_346_24
    jmp .LBB_346_25
.LBB_346_23:
    mov qword ptr [rbp - 192], r14
    mov qword ptr [rbp - 208], r13
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_346_2
.LBB_346_24:
    mov rdi, 40
    call rt_alloc
    mov r14, rax
    mov rdi, r14
    mov rsi, 0
    mov rdx, rbx
    mov rdi, r14
    mov rsi, 8
    mov rdx, qword ptr [rbp - 88]
    mov rdi, r14
    mov rsi, 16
    mov rdx, rbx
    mov rbx, 0
    mov rdi, r14
    mov rsi, 24
    mov rdx, rbx
    mov rbx, 0
    mov rdi, r14
    mov rsi, 32
    mov rdx, rbx
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov qword ptr [r10], r14
    mov rbx, 1
    mov qword ptr [rbp - 216], rbx
    mov qword ptr [rbp - 232], r13
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 224], r10
    jmp .LBB_346_1
.LBB_346_25:
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 192], r10
    mov qword ptr [rbp - 208], r13
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_346_2
.LBB_346_26:
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 224], r10
    jmp .LBB_346_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size heap_init, .-heap_init

.globl heap_alloc
.type heap_alloc, @function
.p2align 4
heap_alloc:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 576
    add r11, rax
    cmp rsp, r11
    ja .LBB_347_9999
    call __vir_stack_overflow
.LBB_347_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 544
.LBB_347_0:
    mov r14, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    cmp r14, rbx
    setle al
    movzx r13, al
    cmp r14, 1073741824
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_347_3
    jmp .LBB_347_4
.LBB_347_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 496]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_347_2:
    mov r12, qword ptr [rbp - 424]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_347_3:
    mov rbx, 0
    mov qword ptr [rbp - 496], rbx
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_347_1
.LBB_347_4:
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_347_6
    jmp .LBB_347_7
.LBB_347_5:
    jmp .LBB_347_4
.LBB_347_6:
    mov rbx, 4
    mov rbx, 1048576
    imul rbx, rbx
    mov r12, 0
    mov rdi, rbx
    call heap_init
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_347_8
    jmp .LBB_347_9
.LBB_347_7:
    cmp r14, 8388608
    setg al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_347_10
    jmp .LBB_347_11
.LBB_347_8:
    jmp .LBB_347_7
.LBB_347_9:
    mov qword ptr [rbp - 424], r13
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 432], r10
    jmp .LBB_347_2
.LBB_347_10:
    mov r12, 0
    call rt_page_size
    mov qword ptr [rbp - 384], rax
    mov qword ptr [rbp - 408], r12
    mov r10, qword ptr [rbp - 408]
    cmp r10, 0
    je .LBB_347_12
    jmp .LBB_347_13
.LBB_347_11:
    mov rbx, r14
    add rbx, 16
    mov r13, rbx
    add r13, 16
    mov rbx, 1
    mov rbx, r13
    sub rbx, rbx
    mov r13, 1
    mov r13, 16
    sub r13, r13
    mov rdi, r13
    mov r13, rax
    mov r13, rbx
    and r13, r13
    cmp r13, 32
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_347_24
    mov qword ptr [rbp - 120], r13
    jmp .LBB_347_25
.LBB_347_12:
    mov r10, qword ptr [rbp - 384]
    mov qword ptr [rbp - 208], r10
    mov rbx, r14
    add rbx, 16
    mov r11, qword ptr [rbp - 208]
    add rbx, r11
    mov r13, 1
    sub rbx, r13
    mov rax, rbx
    cqo
    mov rcx, qword ptr [rbp - 208]
    idiv rcx
    mov rbx, rax
    mov r11, qword ptr [rbp - 208]
    imul rbx, r11
    mov qword ptr [rbp - 152], rbx
    mov rbx, 1
    mov r11, 2
    or rbx, r11
    mov r12, 0
    mov rdi, qword ptr [rbp - 152]
    mov rsi, rbx
    call vm_alloc
    mov r13, rax
    mov qword ptr [rbp - 192], r12
    mov r10, qword ptr [rbp - 192]
    cmp r10, 0
    je .LBB_347_14
    jmp .LBB_347_15
.LBB_347_13:
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 432], r10
    jmp .LBB_347_2
.LBB_347_14:
    mov rbx, 0
    cmp r13, rbx
    setle al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_347_16
    jmp .LBB_347_17
.LBB_347_15:
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 432], r10
    jmp .LBB_347_2
.LBB_347_16:
    mov rbx, 0
    mov qword ptr [rbp - 496], rbx
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_347_1
.LBB_347_17:
    mov r10, 0
    mov qword ptr [rbp - 248], r10
    mov rbx, qword ptr [rbp - 152]
    mov r11, 4
    or rbx, r11
    mov rdi, r13
    mov rsi, qword ptr [rbp - 248]
    mov rdx, rbx
    mov rbx, 8
    mov rdi, r13
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 152]
    mov r12, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 152]
    call tlsf_direct_add
    mov rbx, rax
    mov qword ptr [rbp - 392], r12
    mov r10, qword ptr [rbp - 392]
    cmp r10, 0
    je .LBB_347_19
    jmp .LBB_347_20
.LBB_347_18:
    jmp .LBB_347_17
.LBB_347_19:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov rbx, qword ptr [rbx]
    mov r11, qword ptr [rbp - 152]
    add rbx, r11
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 104], r11
    mov r10, qword ptr [rbp - 104]
    add r10, 24
    mov qword ptr [rbp - 96], r10
    mov r11, qword ptr [rbp - 96]
    mov qword ptr [r11], rbx
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov r10, qword ptr [rbx]
    mov qword ptr [rbp - 136], r10
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 32
    mov rbx, qword ptr [rbx]
    mov r10, qword ptr [rbp - 136]
    cmp r10, rbx
    setg al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_347_21
    jmp .LBB_347_22
.LBB_347_20:
    mov r10, qword ptr [rbp - 392]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 432], r10
    jmp .LBB_347_2
.LBB_347_21:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov r10, qword ptr [rbx]
    mov qword ptr [rbp - 112], r10
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 32
    mov r10, qword ptr [rbp - 112]
    mov qword ptr [rbx], r10
    jmp .LBB_347_22
.LBB_347_22:
    mov rbx, r13
    add rbx, 16
    mov qword ptr [rbp - 496], rbx
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_347_1
.LBB_347_23:
    jmp .LBB_347_11
.LBB_347_24:
    mov r10, 32
    mov qword ptr [rbp - 120], r10
    jmp .LBB_347_25
.LBB_347_25:
    mov rbx, 0
    mov r10, qword ptr [rbp - 120]
    cmp r10, rbx
    setle al
    movzx r13, al
    mov r10, qword ptr [rbp - 120]
    cmp r10, 1073741824
    setg al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_347_26
    jmp .LBB_347_27
.LBB_347_26:
    mov rbx, 0
    mov qword ptr [rbp - 496], rbx
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_347_1
.LBB_347_27:
    mov r12, 0
    mov rdi, qword ptr [rbp - 120]
    call tlsf_search_suitable_bin
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_347_29
    jmp .LBB_347_30
.LBB_347_28:
    jmp .LBB_347_27
.LBB_347_29:
    mov qword ptr [rbp - 144], rbx
    mov rbx, 0
    mov r10, qword ptr [rbp - 144]
    cmp r10, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_347_31
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 488], r10
    jmp .LBB_347_32
.LBB_347_30:
    mov qword ptr [rbp - 424], r13
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 432], r10
    jmp .LBB_347_2
.LBB_347_31:
    mov r13, qword ptr [rbp - 120]
    add r13, 1048576
    mov r12, 0
    call rt_page_size
    mov r14, rax
    mov qword ptr [rbp - 368], r12
    mov r10, qword ptr [rbp - 368]
    cmp r10, 0
    je .LBB_347_33
    jmp .LBB_347_34
.LBB_347_32:
    mov r12, 0
    mov rdi, qword ptr [rbp - 472]
    call get_bin_head
    mov qword ptr [rbp - 512], rax
    mov qword ptr [rbp - 456], r12
    mov r10, qword ptr [rbp - 456]
    cmp r10, 0
    je .LBB_347_49
    jmp .LBB_347_50
.LBB_347_33:
    mov rbx, r13
    add rbx, r14
    mov r10, 1
    mov qword ptr [rbp - 240], r10
    mov r11, qword ptr [rbp - 240]
    sub rbx, r11
    mov rax, rbx
    cqo
    mov rcx, r14
    idiv rcx
    mov rbx, rax
    imul rbx, r14
    mov r12, 0
    mov rdi, rbx
    call page_alloc
    mov r14, rax
    mov qword ptr [rbp - 256], r12
    mov r10, qword ptr [rbp - 256]
    cmp r10, 0
    je .LBB_347_35
    jmp .LBB_347_36
.LBB_347_34:
    mov r10, qword ptr [rbp - 368]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], r13
    jmp .LBB_347_2
.LBB_347_35:
    mov r13, r14
    mov r14, 0
    cmp r13, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_347_37
    jmp .LBB_347_38
.LBB_347_36:
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], rbx
    jmp .LBB_347_2
.LBB_347_37:
    mov r14, 0
    mov qword ptr [rbp - 496], r14
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 528], r10
    mov qword ptr [rbp - 520], rbx
    jmp .LBB_347_1
.LBB_347_38:
    mov r14, rbx
    sub r14, 16
    mov qword ptr [rbp - 168], r14
    mov r14, r13
    mov r11, qword ptr [rbp - 168]
    add r14, r11
    mov qword ptr [rbp - 336], r14
    mov r10, 0
    mov qword ptr [rbp - 328], r10
    mov r14, qword ptr [rbp - 168]
    mov r11, 1
    or r14, r11
    mov rdi, r13
    mov rsi, qword ptr [rbp - 328]
    mov rdx, r14
    mov r10, 8
    mov qword ptr [rbp - 320], r10
    mov r14, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 320]
    mov rdx, r14
    mov r14, 0
    mov rdi, qword ptr [rbp - 336]
    mov rsi, r14
    mov rdx, 2
    mov r14, 8
    mov rdi, qword ptr [rbp - 336]
    mov rsi, r14
    mov rdx, qword ptr [rbp - 168]
    mov r12, 0
    mov rdi, r13
    call tlsf_insert_block
    mov r14, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_347_40
    jmp .LBB_347_41
.LBB_347_39:
    jmp .LBB_347_38
.LBB_347_40:
    mov r12, 0
    mov rdi, r13
    mov rsi, rbx
    call tlsf_seg_add
    mov r13, rax
    mov qword ptr [rbp - 352], r12
    mov r10, qword ptr [rbp - 352]
    cmp r10, 0
    je .LBB_347_42
    jmp .LBB_347_43
.LBB_347_41:
    mov qword ptr [rbp - 424], r14
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], rbx
    jmp .LBB_347_2
.LBB_347_42:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r13, qword ptr [r10]
    add r13, 8
    mov r13, qword ptr [r13]
    add r13, rbx
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r14, qword ptr [r10]
    add r14, 8
    mov qword ptr [r14], r13
    mov r12, 0
    mov rdi, qword ptr [rbp - 120]
    call tlsf_search_suitable_bin
    mov r14, rax
    mov qword ptr [rbp - 184], r12
    mov r10, qword ptr [rbp - 184]
    cmp r10, 0
    je .LBB_347_44
    jmp .LBB_347_45
.LBB_347_43:
    mov r10, qword ptr [rbp - 352]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], rbx
    jmp .LBB_347_2
.LBB_347_44:
    mov r13, 0
    cmp r14, r13
    setl al
    movzx r13, al
    cmp r13, 0
    jne .LBB_347_46
    jmp .LBB_347_47
.LBB_347_45:
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], rbx
    jmp .LBB_347_2
.LBB_347_46:
    mov r13, 0
    mov qword ptr [rbp - 496], r13
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 536], r10
    mov qword ptr [rbp - 528], r14
    mov qword ptr [rbp - 520], rbx
    jmp .LBB_347_1
.LBB_347_47:
    mov qword ptr [rbp - 472], r14
    mov qword ptr [rbp - 488], rbx
    jmp .LBB_347_32
.LBB_347_48:
    jmp .LBB_347_47
.LBB_347_49:
    mov r14, qword ptr [rbp - 512]
    mov r12, 0
    mov rdi, r14
    call tlsf_remove_block
    mov rbx, rax
    mov qword ptr [rbp - 344], r12
    mov r10, qword ptr [rbp - 344]
    cmp r10, 0
    je .LBB_347_51
    jmp .LBB_347_52
.LBB_347_50:
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 432], r10
    jmp .LBB_347_2
.LBB_347_51:
    mov rbx, 0
    mov rdi, r14
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 176], rbx
    mov rdi, 15
    mov rbx, rax
    mov r13, qword ptr [rbp - 176]
    and r13, rbx
    mov rbx, qword ptr [rbp - 176]
    mov r11, 2
    and rbx, r11
    mov qword ptr [rbp - 400], rbx
    mov rbx, r13
    mov r11, qword ptr [rbp - 120]
    sub rbx, r11
    mov qword ptr [rbp - 128], rbx
    mov r10, qword ptr [rbp - 128]
    cmp r10, 32
    setge al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_347_53
    jmp .LBB_347_54
.LBB_347_52:
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 432], r10
    jmp .LBB_347_2
.LBB_347_53:
    mov r10, 0
    mov qword ptr [rbp - 232], r10
    mov rbx, qword ptr [rbp - 120]
    mov r11, qword ptr [rbp - 400]
    or rbx, r11
    mov rdi, r14
    mov rsi, qword ptr [rbp - 232]
    mov rdx, rbx
    mov rbx, r14
    mov r11, qword ptr [rbp - 120]
    add rbx, r11
    mov r10, 0
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 128]
    mov r11, 1
    or r10, r11
    mov qword ptr [rbp - 224], r10
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 312]
    mov rdx, qword ptr [rbp - 224]
    mov r10, 8
    mov qword ptr [rbp - 216], r10
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 216]
    mov rdx, qword ptr [rbp - 120]
    mov r10, rbx
    mov r11, qword ptr [rbp - 128]
    add r10, r11
    mov qword ptr [rbp - 88], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 160], r10
    mov r10, 0
    mov qword ptr [rbp - 304], r10
    mov rdi, qword ptr [rbp - 160]
    mov rsi, qword ptr [rbp - 304]
    mov qword ptr [rbp - 296], rax
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 288], r10
    mov r10, 0
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 288]
    mov r11, 2
    or r10, r11
    mov qword ptr [rbp - 280], r10
    mov rdi, qword ptr [rbp - 160]
    mov rsi, qword ptr [rbp - 360]
    mov rdx, qword ptr [rbp - 280]
    mov r10, 8
    mov qword ptr [rbp - 272], r10
    mov rdi, qword ptr [rbp - 160]
    mov rsi, qword ptr [rbp - 272]
    mov rdx, qword ptr [rbp - 128]
    mov r12, 0
    mov rdi, rbx
    call tlsf_insert_block
    mov rbx, rax
    mov qword ptr [rbp - 416], r12
    mov r10, qword ptr [rbp - 416]
    cmp r10, 0
    je .LBB_347_56
    jmp .LBB_347_57
.LBB_347_54:
    mov qword ptr [rbp - 376], r13
    mov r13, 0
    mov rbx, qword ptr [rbp - 376]
    mov r11, qword ptr [rbp - 400]
    or rbx, r11
    mov rdi, r14
    mov rsi, r13
    mov rdx, rbx
    mov r13, r14
    mov r11, qword ptr [rbp - 376]
    add r13, r11
    mov rbx, 0
    mov rdi, r13
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 200], rbx
    mov r10, 0
    mov qword ptr [rbp - 264], r10
    mov rdi, 2
    mov rbx, rax
    mov rbx, qword ptr [rbp - 200]
    and rbx, rbx
    mov rdi, r13
    mov rsi, qword ptr [rbp - 264]
    mov rdx, rbx
    mov rbx, 8
    mov rdi, r13
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 376]
    jmp .LBB_347_55
.LBB_347_55:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov rbx, qword ptr [rbx]
    mov r11, qword ptr [rbp - 376]
    add rbx, r11
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r13, qword ptr [r10]
    add r13, 24
    mov qword ptr [r13], rbx
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov r13, qword ptr [rbx]
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 32
    mov rbx, qword ptr [rbx]
    cmp r13, rbx
    setg al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_347_58
    jmp .LBB_347_59
.LBB_347_56:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 376], r10
    jmp .LBB_347_55
.LBB_347_57:
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 424], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 432], r10
    jmp .LBB_347_2
.LBB_347_58:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov rbx, qword ptr [rbx]
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r13, qword ptr [r10]
    add r13, 32
    mov qword ptr [r13], rbx
    jmp .LBB_347_59
.LBB_347_59:
    mov rbx, r14
    add rbx, 16
    mov qword ptr [rbp - 496], rbx
    mov r10, qword ptr [rbp - 376]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_347_1
.LBB_347_60:
    mov qword ptr [rbp - 496], rbx
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_347_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size heap_alloc, .-heap_alloc

.globl heap_free
.type heap_free, @function
.p2align 4
heap_free:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 608
    add r11, rax
    cmp rsp, r11
    ja .LBB_348_9999
    call __vir_stack_overflow
.LBB_348_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 576
.LBB_348_0:
    mov r14, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    cmp r14, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_348_3
    jmp .LBB_348_4
.LBB_348_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 512]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_348_2:
    mov r12, qword ptr [rbp - 472]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_348_3:
    mov rbx, 0
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 560]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 552]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_348_1
.LBB_348_4:
    mov rbx, 1
    mov rbx, 16
    sub rbx, rbx
    mov r13, r14
    and r13, rbx
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_348_6
    jmp .LBB_348_7
.LBB_348_5:
    jmp .LBB_348_4
.LBB_348_6:
    mov rbx, 134
    mov r12, 0
    mov rdi, rbx
    call sys_exit
    mov rbx, rax
    mov qword ptr [rbp - 184], r12
    mov r10, qword ptr [rbp - 184]
    cmp r10, 0
    je .LBB_348_8
    jmp .LBB_348_9
.LBB_348_7:
    mov r13, r14
    sub r13, 16
    mov rbx, 0
    mov qword ptr [rbp - 328], rbx
    mov rbx, 0
    mov qword ptr [rbp - 216], rbx
    mov r12, 0
    mov rdi, r13
    call tlsf_seg_find
    mov rbx, rax
    mov qword ptr [rbp - 160], r12
    mov r10, qword ptr [rbp - 160]
    cmp r10, 0
    je .LBB_348_11
    jmp .LBB_348_12
.LBB_348_8:
    mov r10, 0
    mov qword ptr [rbp - 288], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 512], r10
    mov r10, qword ptr [rbp - 560]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 552]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_348_1
.LBB_348_9:
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 560]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 552]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_10:
    jmp .LBB_348_7
.LBB_348_11:
    mov r14, 0
    cmp rbx, r14
    setge al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_348_13
    jmp .LBB_348_14
.LBB_348_12:
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_13:
    mov rbx, 1
    mov qword ptr [rbp - 336], rbx
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_348_15
.LBB_348_14:
    mov r12, 0
    mov rdi, r13
    call tlsf_direct_find
    mov rbx, rax
    mov qword ptr [rbp - 176], r12
    mov r10, qword ptr [rbp - 176]
    cmp r10, 0
    je .LBB_348_16
    jmp .LBB_348_17
.LBB_348_15:
    mov r14, 0
    mov r10, qword ptr [rbp - 336]
    cmp r10, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_348_20
    jmp .LBB_348_21
.LBB_348_16:
    mov r14, 0
    cmp rbx, r14
    setge al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_348_18
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_348_19
.LBB_348_17:
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_18:
    mov rbx, 1
    mov qword ptr [rbp - 336], rbx
    mov rbx, 1
    mov qword ptr [rbp - 320], rbx
    jmp .LBB_348_19
.LBB_348_19:
    jmp .LBB_348_15
.LBB_348_20:
    mov rbx, 134
    mov r12, 0
    mov rdi, rbx
    call sys_exit
    mov rbx, rax
    mov qword ptr [rbp - 152], r12
    mov r10, qword ptr [rbp - 152]
    cmp r10, 0
    je .LBB_348_22
    jmp .LBB_348_23
.LBB_348_21:
    mov rbx, 0
    mov rdi, r13
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 496], rbx
    mov rbx, 1
    mov r10, qword ptr [rbp - 320]
    cmp r10, rbx
    sete al
    movzx r10, al
    mov qword ptr [rbp - 240], r10
    mov r14, qword ptr [rbp - 496]
    mov r11, 4
    and r14, r11
    mov rbx, 0
    cmp r14, rbx
    setne al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 240]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_348_25
    jmp .LBB_348_26
.LBB_348_22:
    mov rbx, 0
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_348_1
.LBB_348_23:
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_24:
    jmp .LBB_348_21
.LBB_348_25:
    mov rdi, 15
    mov rbx, rax
    mov r14, qword ptr [rbp - 496]
    and r14, rbx
    mov rbx, 0
    cmp r14, rbx
    setle al
    movzx r10, al
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 496]
    mov r11, 1
    and r10, r11
    mov qword ptr [rbp - 112], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 112]
    cmp r10, rbx
    setne al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 232]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_348_27
    jmp .LBB_348_28
.LBB_348_26:
    mov r10, qword ptr [rbp - 496]
    mov r11, 1
    and r10, r11
    mov qword ptr [rbp - 104], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 104]
    cmp r10, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_348_39
    jmp .LBB_348_40
.LBB_348_27:
    mov rbx, 134
    mov r12, 0
    mov rdi, rbx
    call sys_exit
    mov rbx, rax
    mov qword ptr [rbp - 144], r12
    mov r10, qword ptr [rbp - 144]
    cmp r10, 0
    je .LBB_348_29
    jmp .LBB_348_30
.LBB_348_28:
    mov r10, 0
    mov qword ptr [rbp - 200], r10
    mov rbx, r14
    mov r11, 1
    or rbx, r11
    mov rdi, r13
    mov rsi, qword ptr [rbp - 200]
    mov rdx, rbx
    mov r12, 0
    mov rdi, r13
    call tlsf_direct_remove
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_348_32
    jmp .LBB_348_33
.LBB_348_29:
    mov r10, 0
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 512], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_348_1
.LBB_348_30:
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_31:
    jmp .LBB_348_28
.LBB_348_32:
    mov r12, 0
    call rt_page_size
    mov qword ptr [rbp - 168], rax
    mov qword ptr [rbp - 352], r12
    mov r10, qword ptr [rbp - 352]
    cmp r10, 0
    je .LBB_348_34
    jmp .LBB_348_35
.LBB_348_33:
    mov qword ptr [rbp - 472], rbx
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_34:
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 136], r10
    mov rbx, r14
    mov r11, qword ptr [rbp - 136]
    add rbx, r11
    mov r10, 1
    mov qword ptr [rbp - 192], r10
    mov r11, qword ptr [rbp - 192]
    sub rbx, r11
    mov rax, rbx
    cqo
    mov rcx, qword ptr [rbp - 136]
    idiv rcx
    mov rbx, rax
    mov r11, qword ptr [rbp - 136]
    imul rbx, r11
    mov r12, 0
    mov rdi, r13
    mov rsi, rbx
    call vm_free
    mov rbx, rax
    mov qword ptr [rbp - 248], r12
    mov r10, qword ptr [rbp - 248]
    cmp r10, 0
    je .LBB_348_36
    jmp .LBB_348_37
.LBB_348_35:
    mov r10, qword ptr [rbp - 352]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_36:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov rbx, qword ptr [rbx]
    sub rbx, r14
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r14, qword ptr [r10]
    add r14, 24
    mov qword ptr [r14], rbx
    mov rbx, 0
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_348_1
.LBB_348_37:
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_38:
    jmp .LBB_348_26
.LBB_348_39:
    mov rbx, 134
    mov r12, 0
    mov rdi, rbx
    call sys_exit
    mov rbx, rax
    mov qword ptr [rbp - 368], r12
    mov r10, qword ptr [rbp - 368]
    cmp r10, 0
    je .LBB_348_41
    jmp .LBB_348_42
.LBB_348_40:
    mov rdi, 15
    mov rbx, rax
    mov rbx, qword ptr [rbp - 496]
    and rbx, rbx
    mov qword ptr [rbp - 120], rbx
    mov r10, qword ptr [rbp - 120]
    cmp r10, 32
    setl al
    movzx r14, al
    mov r10, qword ptr [rbp - 120]
    cmp r10, 1073741824
    setg al
    movzx rbx, al
    mov r10, r14
    or r10, rbx
    mov qword ptr [rbp - 312], r10
    mov rbx, 1
    mov rbx, 16
    sub rbx, rbx
    mov r14, qword ptr [rbp - 120]
    and r14, rbx
    mov rbx, 0
    cmp r14, rbx
    setne al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 312]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_348_44
    jmp .LBB_348_45
.LBB_348_41:
    mov rbx, 0
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_348_1
.LBB_348_42:
    mov r10, qword ptr [rbp - 368]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_43:
    jmp .LBB_348_40
.LBB_348_44:
    mov rbx, 134
    mov r12, 0
    mov rdi, rbx
    call sys_exit
    mov rbx, rax
    mov qword ptr [rbp - 384], r12
    mov r10, qword ptr [rbp - 384]
    cmp r10, 0
    je .LBB_348_46
    jmp .LBB_348_47
.LBB_348_45:
    mov r14, r13
    mov r11, qword ptr [rbp - 120]
    add r14, r11
    mov rbx, 0
    mov rdi, r14
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 304], rbx
    mov rbx, 8
    mov rdi, r14
    mov rsi, rbx
    mov rbx, rax
    mov r11, qword ptr [rbp - 120]
    cmp rbx, r11
    setne al
    movzx r10, al
    mov qword ptr [rbp - 224], r10
    mov r14, qword ptr [rbp - 304]
    mov r11, 2
    and r14, r11
    mov rbx, 0
    cmp r14, rbx
    setne al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 224]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_348_49
    jmp .LBB_348_50
.LBB_348_46:
    mov rbx, 0
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_348_1
.LBB_348_47:
    mov r10, qword ptr [rbp - 384]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_48:
    jmp .LBB_348_45
.LBB_348_49:
    mov rbx, 134
    mov r12, 0
    mov rdi, rbx
    call sys_exit
    mov rbx, rax
    mov qword ptr [rbp - 344], r12
    mov r10, qword ptr [rbp - 344]
    cmp r10, 0
    je .LBB_348_51
    jmp .LBB_348_52
.LBB_348_50:
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 96], r10
    mov r14, qword ptr [rbp - 496]
    mov r11, 2
    and r14, r11
    mov rbx, 0
    cmp r14, rbx
    setne al
    movzx rbx, al
    mov qword ptr [rbp - 280], rbx
    mov qword ptr [rbp - 488], r13
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov rbx, qword ptr [r10]
    mov r14, 1
    add rbx, r14
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov qword ptr [r10], rbx
    mov r10, qword ptr [rbp - 280]
    cmp r10, 0
    jne .LBB_348_54
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 88], r10
    mov rbx, qword ptr [rbp - 488]
    jmp .LBB_348_55
.LBB_348_51:
    mov r14, 0
    mov qword ptr [rbp - 512], r14
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_348_1
.LBB_348_52:
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_53:
    jmp .LBB_348_50
.LBB_348_54:
    mov r14, 8
    mov rdi, r13
    mov rsi, r14
    mov r14, rax
    mov qword ptr [rbp - 416], r14
    mov r14, r13
    mov r11, qword ptr [rbp - 416]
    sub r14, r11
    mov qword ptr [rbp - 408], r14
    mov r12, 0
    mov rdi, qword ptr [rbp - 408]
    call tlsf_remove_block
    mov r14, rax
    mov qword ptr [rbp - 392], r12
    mov r10, qword ptr [rbp - 392]
    cmp r10, 0
    je .LBB_348_56
    jmp .LBB_348_57
.LBB_348_55:
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov r14, qword ptr [r10]
    mov r10, 1
    mov qword ptr [rbp - 272], r10
    mov r11, qword ptr [rbp - 272]
    add r14, r11
    lea r10, [rip + _vir_globals]
    add r10, 40
    mov qword ptr [r10], r14
    mov r14, r13
    mov r11, qword ptr [rbp - 120]
    add r14, r11
    mov qword ptr [rbp - 360], r14
    mov r14, 0
    mov rdi, qword ptr [rbp - 360]
    mov rsi, r14
    mov r14, rax
    mov qword ptr [rbp - 296], r14
    mov r10, qword ptr [rbp - 296]
    mov r11, 1
    and r10, r11
    mov qword ptr [rbp - 128], r10
    mov r14, 0
    mov r10, qword ptr [rbp - 128]
    cmp r10, r14
    setne al
    movzx r14, al
    cmp r14, 0
    jne .LBB_348_58
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 376], r10
    jmp .LBB_348_59
.LBB_348_56:
    mov r14, qword ptr [rbp - 96]
    mov r11, qword ptr [rbp - 416]
    add r14, r11
    mov qword ptr [rbp - 88], r14
    mov rbx, qword ptr [rbp - 408]
    jmp .LBB_348_55
.LBB_348_57:
    mov r10, qword ptr [rbp - 392]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 448], r10
    jmp .LBB_348_2
.LBB_348_58:
    mov rdi, 15
    mov r13, rax
    mov r13, qword ptr [rbp - 296]
    and r13, r13
    mov qword ptr [rbp - 504], r13
    mov r12, 0
    mov rdi, qword ptr [rbp - 360]
    call tlsf_remove_block
    mov r13, rax
    mov qword ptr [rbp - 424], r12
    mov r10, qword ptr [rbp - 424]
    cmp r10, 0
    je .LBB_348_60
    jmp .LBB_348_61
.LBB_348_59:
    mov r13, 0
    mov rdi, rbx
    mov rsi, r13
    mov r13, rax
    mov r11, 2
    and r13, r11
    mov r14, r13
    mov r10, 0
    mov qword ptr [rbp - 264], r10
    mov r13, qword ptr [rbp - 376]
    mov r11, 1
    or r13, r11
    or r13, r14
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 264]
    mov rdx, r13
    mov r13, rbx
    mov r11, qword ptr [rbp - 376]
    add r13, r11
    mov r14, 0
    mov rdi, r13
    mov rsi, r14
    mov r14, rax
    mov r10, 0
    mov qword ptr [rbp - 256], r10
    mov r11, 2
    or r14, r11
    mov rdi, r13
    mov rsi, qword ptr [rbp - 256]
    mov rdx, r14
    mov r14, 8
    mov rdi, r13
    mov rsi, r14
    mov rdx, qword ptr [rbp - 376]
    mov r12, 0
    mov rdi, rbx
    call tlsf_insert_block
    mov r13, rax
    mov qword ptr [rbp - 400], r12
    mov r10, qword ptr [rbp - 400]
    cmp r10, 0
    je .LBB_348_62
    jmp .LBB_348_63
.LBB_348_60:
    mov r13, qword ptr [rbp - 88]
    mov r11, qword ptr [rbp - 504]
    add r13, r11
    mov qword ptr [rbp - 376], r13
    jmp .LBB_348_59
.LBB_348_61:
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 456], r10
    mov qword ptr [rbp - 448], rbx
    jmp .LBB_348_2
.LBB_348_62:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r13, qword ptr [r10]
    add r13, 24
    mov r13, qword ptr [r13]
    mov r11, qword ptr [rbp - 120]
    sub r13, r11
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r14, qword ptr [r10]
    add r14, 24
    mov qword ptr [r14], r13
    mov r13, 0
    mov qword ptr [rbp - 512], r13
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 376]
    mov qword ptr [rbp - 528], r10
    mov qword ptr [rbp - 520], rbx
    jmp .LBB_348_1
.LBB_348_63:
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 472], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 480], r10
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 376]
    mov qword ptr [rbp - 456], r10
    mov qword ptr [rbp - 448], rbx
    jmp .LBB_348_2
.LBB_348_64:
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 560]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 552]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 528], r10
    mov r10, qword ptr [rbp - 432]
    mov qword ptr [rbp - 520], r10
    jmp .LBB_348_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size heap_free, .-heap_free

.globl heap_realloc
.type heap_realloc, @function
.p2align 4
heap_realloc:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 688
    add r11, rax
    cmp rsp, r11
    ja .LBB_349_9999
    call __vir_stack_overflow
.LBB_349_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 656
.LBB_349_0:
    mov qword ptr [rbp - 192], rdi
    mov qword ptr [rbp - 168], rsi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    mov r10, qword ptr [rbp - 192]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_3
    jmp .LBB_349_4
.LBB_349_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 520]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_349_2:
    mov r12, qword ptr [rbp - 512]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_349_3:
    mov r12, 0
    mov rdi, qword ptr [rbp - 168]
    call heap_alloc
    mov r14, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_349_5
    jmp .LBB_349_6
.LBB_349_4:
    mov r13, 0
    mov r10, qword ptr [rbp - 168]
    cmp r10, r13
    setle al
    movzx r13, al
    cmp r13, 0
    jne .LBB_349_8
    jmp .LBB_349_9
.LBB_349_5:
    mov qword ptr [rbp - 520], r14
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
.LBB_349_6:
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_7:
    jmp .LBB_349_4
.LBB_349_8:
    mov r12, 0
    mov rdi, qword ptr [rbp - 192]
    call heap_free
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_349_10
    jmp .LBB_349_11
.LBB_349_9:
    mov r10, qword ptr [rbp - 168]
    cmp r10, 1073741824
    setg al
    movzx r13, al
    cmp r13, 0
    jne .LBB_349_13
    jmp .LBB_349_14
.LBB_349_10:
    mov r13, 0
    mov qword ptr [rbp - 520], r13
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
.LBB_349_11:
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_12:
    jmp .LBB_349_9
.LBB_349_13:
    mov rbx, 0
    mov qword ptr [rbp - 520], rbx
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
.LBB_349_14:
    mov r14, qword ptr [rbp - 192]
    sub r14, 16
    mov rbx, 0
    mov rdi, r14
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 608], rbx
    mov r13, qword ptr [rbp - 608]
    mov r11, 4
    and r13, r11
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_16
    jmp .LBB_349_17
.LBB_349_15:
    jmp .LBB_349_14
.LBB_349_16:
    mov rdi, 15
    mov rbx, rax
    mov rbx, qword ptr [rbp - 608]
    and rbx, rbx
    sub rbx, 16
    mov qword ptr [rbp - 616], rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 168]
    call heap_alloc
    mov qword ptr [rbp - 496], rax
    mov qword ptr [rbp - 424], r12
    mov r10, qword ptr [rbp - 424]
    cmp r10, 0
    je .LBB_349_18
    jmp .LBB_349_19
.LBB_349_17:
    mov rdi, 15
    mov rbx, rax
    mov rbx, qword ptr [rbp - 608]
    and rbx, rbx
    mov qword ptr [rbp - 112], rbx
    mov rbx, qword ptr [rbp - 112]
    sub rbx, 16
    mov qword ptr [rbp - 648], rbx
    mov rbx, qword ptr [rbp - 168]
    add rbx, 16
    add rbx, 16
    mov r13, 1
    mov r13, rbx
    sub r13, r13
    mov rbx, 1
    mov rbx, 16
    sub rbx, rbx
    mov rdi, rbx
    mov rbx, rax
    mov rbx, r13
    and rbx, rbx
    cmp rbx, 32
    setl al
    movzx r13, al
    cmp r13, 0
    jne .LBB_349_34
    mov qword ptr [rbp - 136], rbx
    jmp .LBB_349_35
.LBB_349_18:
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 176], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 176]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_20
    jmp .LBB_349_21
.LBB_349_19:
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 512], r10
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_20:
    mov rbx, 0
    mov qword ptr [rbp - 520], rbx
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
.LBB_349_21:
    mov rbx, qword ptr [rbp - 616]
    mov r10, qword ptr [rbp - 168]
    cmp r10, rbx
    setl al
    movzx r13, al
    cmp r13, 0
    jne .LBB_349_23
    mov qword ptr [rbp - 128], rbx
    jmp .LBB_349_24
.LBB_349_22:
    jmp .LBB_349_21
.LBB_349_23:
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 128], r10
    jmp .LBB_349_24
.LBB_349_24:
    mov rbx, 0
    jmp .LBB_349_25
.LBB_349_25:
    mov r13, 8
    mov r13, rbx
    add r13, r13
    mov r11, qword ptr [rbp - 128]
    cmp r13, r11
    setle al
    movzx r13, al
    cmp r13, 0
    je .LBB_349_27
    jmp .LBB_349_26
.LBB_349_26:
    mov rdi, qword ptr [rbp - 192]
    mov rsi, rbx
    mov r13, rax
    mov rdi, qword ptr [rbp - 176]
    mov rsi, rbx
    mov rdx, r13
    mov r13, 8
    mov r13, rbx
    add r13, r13
    mov rbx, r13
    jmp .LBB_349_25
.LBB_349_27:
    mov r13, rbx
    jmp .LBB_349_28
.LBB_349_28:
    mov r11, qword ptr [rbp - 128]
    cmp r13, r11
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_349_30
    jmp .LBB_349_29
.LBB_349_29:
    mov rdi, qword ptr [rbp - 192]
    mov rsi, r13
    mov rbx, rax
    mov rdi, qword ptr [rbp - 176]
    mov rsi, r13
    mov rdx, rbx
    mov rbx, 1
    mov rbx, r13
    add rbx, rbx
    mov r13, rbx
    jmp .LBB_349_28
.LBB_349_30:
    mov r12, 0
    mov rdi, qword ptr [rbp - 192]
    call heap_free
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_349_31
    jmp .LBB_349_32
.LBB_349_31:
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 520], r10
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 592], r10
    mov qword ptr [rbp - 584], r13
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
.LBB_349_32:
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 552], r10
    mov qword ptr [rbp - 544], r13
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_33:
    jmp .LBB_349_17
.LBB_349_34:
    mov r10, 32
    mov qword ptr [rbp - 136], r10
    jmp .LBB_349_35
.LBB_349_35:
    mov r10, qword ptr [rbp - 136]
    mov r11, qword ptr [rbp - 112]
    cmp r10, r11
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_36
    jmp .LBB_349_37
.LBB_349_36:
    mov rbx, qword ptr [rbp - 112]
    mov r11, qword ptr [rbp - 136]
    sub rbx, r11
    mov qword ptr [rbp - 120], rbx
    mov r10, qword ptr [rbp - 120]
    cmp r10, 32
    setge al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_38
    jmp .LBB_349_39
.LBB_349_37:
    mov r10, qword ptr [rbp - 136]
    mov r11, qword ptr [rbp - 112]
    cmp r10, r11
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_50
    jmp .LBB_349_51
.LBB_349_38:
    mov rbx, qword ptr [rbp - 608]
    mov r11, 2
    and rbx, r11
    mov r13, 0
    mov rbx, qword ptr [rbp - 136]
    or rbx, rbx
    mov rdi, r14
    mov rsi, r13
    mov rdx, rbx
    mov r13, r14
    mov r11, qword ptr [rbp - 136]
    add r13, r11
    mov r10, 0
    mov qword ptr [rbp - 280], r10
    mov rbx, qword ptr [rbp - 120]
    mov r11, 1
    or rbx, r11
    mov rdi, r13
    mov rsi, qword ptr [rbp - 280]
    mov rdx, rbx
    mov rbx, 8
    mov rdi, r13
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 136]
    mov rbx, r13
    mov r11, qword ptr [rbp - 120]
    add rbx, r11
    mov qword ptr [rbp - 184], rbx
    mov rbx, 0
    mov rdi, qword ptr [rbp - 184]
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 224], rbx
    mov r10, qword ptr [rbp - 224]
    mov r11, 1
    and r10, r11
    mov qword ptr [rbp - 160], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 160]
    cmp r10, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_40
    jmp .LBB_349_41
.LBB_349_39:
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 520], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
.LBB_349_40:
    mov rdi, 15
    mov rbx, rax
    mov rbx, qword ptr [rbp - 224]
    and rbx, rbx
    mov qword ptr [rbp - 480], rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 184]
    call tlsf_remove_block
    mov rbx, rax
    mov qword ptr [rbp - 504], r12
    mov r10, qword ptr [rbp - 504]
    cmp r10, 0
    je .LBB_349_43
    jmp .LBB_349_44
.LBB_349_41:
    mov r10, 0
    mov qword ptr [rbp - 392], r10
    mov rbx, qword ptr [rbp - 224]
    mov r11, 2
    or rbx, r11
    mov rdi, qword ptr [rbp - 184]
    mov rsi, qword ptr [rbp - 392]
    mov rdx, rbx
    mov rbx, 8
    mov rdi, qword ptr [rbp - 184]
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 120]
    mov r12, 0
    mov rdi, r13
    call tlsf_insert_block
    mov rbx, rax
    mov qword ptr [rbp - 440], r12
    mov r10, qword ptr [rbp - 440]
    cmp r10, 0
    je .LBB_349_47
    jmp .LBB_349_48
.LBB_349_42:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov rbx, qword ptr [rbx]
    mov r11, qword ptr [rbp - 120]
    sub rbx, r11
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 104], r11
    mov r10, qword ptr [rbp - 104]
    add r10, 24
    mov qword ptr [rbp - 96], r10
    mov r11, qword ptr [rbp - 96]
    mov qword ptr [r11], rbx
    jmp .LBB_349_39
.LBB_349_43:
    mov rbx, qword ptr [rbp - 120]
    mov r11, qword ptr [rbp - 480]
    add rbx, r11
    mov qword ptr [rbp - 208], rbx
    mov r10, 0
    mov qword ptr [rbp - 384], r10
    mov rbx, qword ptr [rbp - 208]
    mov r11, 1
    or rbx, r11
    mov rdi, r13
    mov rsi, qword ptr [rbp - 384]
    mov rdx, rbx
    mov rbx, r13
    mov r11, qword ptr [rbp - 208]
    add rbx, r11
    mov r10, 0
    mov qword ptr [rbp - 376], r10
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 376]
    mov qword ptr [rbp - 368], rax
    mov r10, qword ptr [rbp - 368]
    mov qword ptr [rbp - 360], r10
    mov r10, 0
    mov qword ptr [rbp - 408], r10
    mov r10, qword ptr [rbp - 360]
    mov r11, 2
    or r10, r11
    mov qword ptr [rbp - 352], r10
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 408]
    mov rdx, qword ptr [rbp - 352]
    mov r10, 8
    mov qword ptr [rbp - 344], r10
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 344]
    mov rdx, qword ptr [rbp - 208]
    mov r12, 0
    mov rdi, r13
    call tlsf_insert_block
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_349_45
    jmp .LBB_349_46
.LBB_349_44:
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 512], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_45:
    jmp .LBB_349_42
.LBB_349_46:
    mov qword ptr [rbp - 512], rbx
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_47:
    jmp .LBB_349_42
.LBB_349_48:
    mov r10, qword ptr [rbp - 440]
    mov qword ptr [rbp - 512], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_49:
    jmp .LBB_349_37
.LBB_349_50:
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 520], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
.LBB_349_51:
    mov rbx, r14
    mov r11, qword ptr [rbp - 112]
    add rbx, r11
    mov qword ptr [rbp - 416], rbx
    mov rbx, 0
    mov rdi, qword ptr [rbp - 416]
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 216], rbx
    mov r13, qword ptr [rbp - 216]
    mov r11, 1
    and r13, r11
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_53
    jmp .LBB_349_54
.LBB_349_52:
    jmp .LBB_349_51
.LBB_349_53:
    mov rdi, 15
    mov rbx, rax
    mov rbx, qword ptr [rbp - 216]
    and rbx, rbx
    mov r13, qword ptr [rbp - 112]
    add r13, rbx
    mov r11, qword ptr [rbp - 136]
    cmp r13, r11
    setge al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_55
    jmp .LBB_349_56
.LBB_349_54:
    mov r12, 0
    mov rdi, qword ptr [rbp - 168]
    call heap_alloc
    mov qword ptr [rbp - 640], rax
    mov qword ptr [rbp - 632], r12
    mov r10, qword ptr [rbp - 632]
    cmp r10, 0
    je .LBB_349_65
    jmp .LBB_349_66
.LBB_349_55:
    mov r12, 0
    mov rdi, qword ptr [rbp - 416]
    call tlsf_remove_block
    mov rbx, rax
    mov qword ptr [rbp - 232], r12
    mov r10, qword ptr [rbp - 232]
    cmp r10, 0
    je .LBB_349_57
    jmp .LBB_349_58
.LBB_349_56:
    jmp .LBB_349_54
.LBB_349_57:
    mov rbx, r13
    mov r11, qword ptr [rbp - 136]
    sub rbx, r11
    mov qword ptr [rbp - 152], rbx
    mov rbx, qword ptr [rbp - 608]
    mov r11, 2
    and rbx, r11
    mov qword ptr [rbp - 432], rbx
    mov r10, qword ptr [rbp - 152]
    cmp r10, 32
    setge al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_59
    jmp .LBB_349_60
.LBB_349_58:
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 512], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_59:
    mov r10, 0
    mov qword ptr [rbp - 272], r10
    mov rbx, qword ptr [rbp - 136]
    mov r11, qword ptr [rbp - 432]
    or rbx, r11
    mov rdi, r14
    mov rsi, qword ptr [rbp - 272]
    mov rdx, rbx
    mov rbx, r14
    mov r11, qword ptr [rbp - 136]
    add rbx, r11
    mov r10, 0
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 152]
    mov r11, 1
    or r10, r11
    mov qword ptr [rbp - 264], r10
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 336]
    mov rdx, qword ptr [rbp - 264]
    mov r10, 8
    mov qword ptr [rbp - 256], r10
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 256]
    mov rdx, qword ptr [rbp - 136]
    mov r10, rbx
    mov r11, qword ptr [rbp - 152]
    add r10, r11
    mov qword ptr [rbp - 88], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 200], r10
    mov r10, 0
    mov qword ptr [rbp - 328], r10
    mov rdi, qword ptr [rbp - 200]
    mov rsi, qword ptr [rbp - 328]
    mov qword ptr [rbp - 320], rax
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 312], r10
    mov r10, 0
    mov qword ptr [rbp - 400], r10
    mov r10, qword ptr [rbp - 312]
    mov r11, 2
    or r10, r11
    mov qword ptr [rbp - 304], r10
    mov rdi, qword ptr [rbp - 200]
    mov rsi, qword ptr [rbp - 400]
    mov rdx, qword ptr [rbp - 304]
    mov r10, 8
    mov qword ptr [rbp - 296], r10
    mov rdi, qword ptr [rbp - 200]
    mov rsi, qword ptr [rbp - 296]
    mov rdx, qword ptr [rbp - 152]
    mov r12, 0
    mov rdi, rbx
    call tlsf_insert_block
    mov rbx, rax
    mov qword ptr [rbp - 488], r12
    mov r10, qword ptr [rbp - 488]
    cmp r10, 0
    je .LBB_349_62
    jmp .LBB_349_63
.LBB_349_60:
    mov r10, 0
    mov qword ptr [rbp - 248], r10
    mov rbx, r13
    mov r11, qword ptr [rbp - 432]
    or rbx, r11
    mov rdi, r14
    mov rsi, qword ptr [rbp - 248]
    mov rdx, rbx
    mov rbx, r14
    add rbx, r13
    mov r14, 0
    mov rdi, rbx
    mov rsi, r14
    mov r14, rax
    mov qword ptr [rbp - 240], r14
    mov r10, 0
    mov qword ptr [rbp - 288], r10
    mov rdi, 2
    mov r14, rax
    mov r14, qword ptr [rbp - 240]
    and r14, r14
    mov rdi, rbx
    mov rsi, qword ptr [rbp - 288]
    mov rdx, r14
    mov r14, 8
    mov rdi, rbx
    mov rsi, r14
    mov rdx, r13
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov rbx, qword ptr [rbx]
    mov r11, qword ptr [rbp - 112]
    sub r13, r11
    add rbx, r13
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r13, qword ptr [r10]
    add r13, 24
    mov qword ptr [r13], rbx
    jmp .LBB_349_61
.LBB_349_61:
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 520], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
.LBB_349_62:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 24
    mov rbx, qword ptr [rbx]
    mov r13, qword ptr [rbp - 136]
    mov r11, qword ptr [rbp - 112]
    sub r13, r11
    add rbx, r13
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r13, qword ptr [r10]
    add r13, 24
    mov qword ptr [r13], rbx
    jmp .LBB_349_61
.LBB_349_63:
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 512], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_64:
    jmp .LBB_349_56
.LBB_349_65:
    mov r10, qword ptr [rbp - 640]
    mov qword ptr [rbp - 144], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 144]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_349_67
    jmp .LBB_349_68
.LBB_349_66:
    mov r10, qword ptr [rbp - 632]
    mov qword ptr [rbp - 512], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 536], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 528], r10
    jmp .LBB_349_2
.LBB_349_67:
    mov rbx, 0
    mov qword ptr [rbp - 520], rbx
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
.LBB_349_68:
    mov rbx, qword ptr [rbp - 648]
    mov r10, qword ptr [rbp - 168]
    cmp r10, rbx
    setl al
    movzx r13, al
    cmp r13, 0
    jne .LBB_349_70
    jmp .LBB_349_71
.LBB_349_69:
    jmp .LBB_349_68
.LBB_349_70:
    mov rbx, qword ptr [rbp - 168]
    jmp .LBB_349_71
.LBB_349_71:
    mov r13, 0
    jmp .LBB_349_72
.LBB_349_72:
    mov r14, 8
    mov r14, r13
    add r14, r14
    cmp r14, rbx
    setle al
    movzx r14, al
    cmp r14, 0
    je .LBB_349_74
    jmp .LBB_349_73
.LBB_349_73:
    mov rdi, qword ptr [rbp - 192]
    mov rsi, r13
    mov r14, rax
    mov rdi, qword ptr [rbp - 144]
    mov rsi, r13
    mov rdx, r14
    mov r14, 8
    mov r14, r13
    add r14, r14
    mov r13, r14
    jmp .LBB_349_72
.LBB_349_74:
    mov r14, r13
    jmp .LBB_349_75
.LBB_349_75:
    cmp r14, rbx
    setl al
    movzx r13, al
    cmp r13, 0
    je .LBB_349_77
    jmp .LBB_349_76
.LBB_349_76:
    mov rdi, qword ptr [rbp - 192]
    mov rsi, r14
    mov r13, rax
    mov rdi, qword ptr [rbp - 144]
    mov rsi, r14
    mov rdx, r13
    mov r13, 1
    mov r13, r14
    add r13, r13
    mov r14, r13
    jmp .LBB_349_75
.LBB_349_77:
    mov r12, 0
    mov rdi, qword ptr [rbp - 192]
    call heap_free
    mov r13, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_349_78
    jmp .LBB_349_79
.LBB_349_78:
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 520], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov qword ptr [rbp - 576], rbx
    mov qword ptr [rbp - 568], r14
    jmp .LBB_349_1
.LBB_349_79:
    mov qword ptr [rbp - 512], r13
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 544], r10
    mov qword ptr [rbp - 536], rbx
    mov qword ptr [rbp - 528], r14
    jmp .LBB_349_2
.LBB_349_80:
    mov qword ptr [rbp - 520], rbx
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 600], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 456]
    mov qword ptr [rbp - 576], r10
    mov r10, qword ptr [rbp - 448]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_349_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size heap_realloc, .-heap_realloc

.globl heap_verify
.type heap_verify, @function
.p2align 4
heap_verify:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 1088
    add r11, rax
    cmp rsp, r11
    ja .LBB_350_9999
    call __vir_stack_overflow
.LBB_350_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 1056
.LBB_350_0:
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_3
    jmp .LBB_350_4
.LBB_350_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 392]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_350_2:
    mov r12, qword ptr [rbp - 608]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_350_3:
    mov rbx, 1
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 1040]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 1032]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 1024]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 1016]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 1008]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_4:
    mov r12, 0
    call get_fl_bitmap
    mov r13, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_350_6
    jmp .LBB_350_7
.LBB_350_5:
    jmp .LBB_350_4
.LBB_350_6:
    mov qword ptr [rbp - 1000], r13
    mov r13, 0
    mov qword ptr [rbp - 240], r13
    mov r10, qword ptr [rbp - 1032]
    mov qword ptr [rbp - 504], r10
    mov r10, qword ptr [rbp - 1024]
    mov qword ptr [rbp - 496], r10
    mov r10, qword ptr [rbp - 1016]
    mov qword ptr [rbp - 488], r10
    mov r10, qword ptr [rbp - 1008]
    mov qword ptr [rbp - 480], r10
    jmp .LBB_350_8
.LBB_350_7:
    mov qword ptr [rbp - 608], rbx
    mov r10, qword ptr [rbp - 1040]
    mov qword ptr [rbp - 728], r10
    mov r10, qword ptr [rbp - 1032]
    mov qword ptr [rbp - 720], r10
    mov r10, qword ptr [rbp - 1024]
    mov qword ptr [rbp - 712], r10
    mov r10, qword ptr [rbp - 1016]
    mov qword ptr [rbp - 704], r10
    mov r10, qword ptr [rbp - 1008]
    mov qword ptr [rbp - 696], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 688], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 680], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 672], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 664], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 656], r10
    jmp .LBB_350_2
.LBB_350_8:
    mov r10, qword ptr [rbp - 240]
    cmp r10, 28
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_350_10
    jmp .LBB_350_9
.LBB_350_9:
    mov r12, 0
    mov rdi, qword ptr [rbp - 240]
    call get_sl_bitmap
    mov rbx, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_350_11
    jmp .LBB_350_12
.LBB_350_10:
    mov r12, 0
    call tlsf_seg_count
    mov qword ptr [rbp - 992], rax
    mov qword ptr [rbp - 952], r12
    mov r10, qword ptr [rbp - 952]
    cmp r10, 0
    je .LBB_350_50
    jmp .LBB_350_51
.LBB_350_11:
    mov qword ptr [rbp - 304], rbx
    mov rbx, 1
    mov rcx, qword ptr [rbp - 240]
    shl rbx, cl
    mov r13, qword ptr [rbp - 1000]
    and r13, rbx
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    mov r13, 0
    mov r10, qword ptr [rbp - 304]
    cmp r10, r13
    setne al
    movzx r10, al
    mov qword ptr [rbp - 816], r10
    mov r13, 0
    cmp rbx, r13
    sete al
    movzx r13, al
    mov r13, qword ptr [rbp - 816]
    and r13, r13
    cmp r13, 0
    jne .LBB_350_13
    jmp .LBB_350_14
.LBB_350_12:
    mov qword ptr [rbp - 608], r14
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 728], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 720], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 712], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 704], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 696], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 688], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 680], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 672], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 664], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 656], r10
    jmp .LBB_350_2
.LBB_350_13:
    mov r13, 0
    mov qword ptr [rbp - 392], r13
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_14:
    mov r13, 0
    mov r10, qword ptr [rbp - 304]
    cmp r10, r13
    sete al
    movzx r14, al
    mov r13, 1
    cmp rbx, r13
    sete al
    movzx r13, al
    mov r13, r14
    and r13, r13
    cmp r13, 0
    jne .LBB_350_16
    jmp .LBB_350_17
.LBB_350_15:
    jmp .LBB_350_14
.LBB_350_16:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_17:
    mov r14, 0
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 584], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 576], r10
    jmp .LBB_350_19
.LBB_350_18:
    jmp .LBB_350_17
.LBB_350_19:
    cmp r14, 16
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_350_21
    jmp .LBB_350_20
.LBB_350_20:
    mov rbx, qword ptr [rbp - 240]
    mov r11, 16
    imul rbx, r11
    add rbx, r14
    mov qword ptr [rbp - 312], rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 312]
    call get_bin_head
    mov r13, rax
    mov qword ptr [rbp - 784], r12
    mov r10, qword ptr [rbp - 784]
    cmp r10, 0
    je .LBB_350_22
    jmp .LBB_350_23
.LBB_350_21:
    mov rbx, 1
    mov rbx, qword ptr [rbp - 240]
    add rbx, rbx
    mov qword ptr [rbp - 240], rbx
    mov qword ptr [rbp - 504], r14
    mov r10, qword ptr [rbp - 592]
    mov qword ptr [rbp - 496], r10
    mov r10, qword ptr [rbp - 584]
    mov qword ptr [rbp - 488], r10
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 480], r10
    jmp .LBB_350_8
.LBB_350_22:
    mov qword ptr [rbp - 168], r13
    mov rbx, 1
    mov rcx, r14
    shl rbx, cl
    mov r13, qword ptr [rbp - 304]
    and r13, rbx
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx rbx, al
    mov r13, 0
    mov r10, qword ptr [rbp - 168]
    cmp r10, r13
    setne al
    movzx r10, al
    mov qword ptr [rbp - 936], r10
    mov r13, 0
    cmp rbx, r13
    sete al
    movzx r13, al
    mov r13, qword ptr [rbp - 936]
    and r13, r13
    cmp r13, 0
    jne .LBB_350_24
    jmp .LBB_350_25
.LBB_350_23:
    mov r10, qword ptr [rbp - 784]
    mov qword ptr [rbp - 608], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 728], r10
    mov qword ptr [rbp - 720], r14
    mov r10, qword ptr [rbp - 592]
    mov qword ptr [rbp - 712], r10
    mov r10, qword ptr [rbp - 584]
    mov qword ptr [rbp - 704], r10
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 696], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 688], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 680], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 672], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 664], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 656], r10
    jmp .LBB_350_2
.LBB_350_24:
    mov r13, 0
    mov qword ptr [rbp - 392], r13
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov qword ptr [rbp - 456], r14
    mov r10, qword ptr [rbp - 592]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 584]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_25:
    mov r13, 0
    mov r10, qword ptr [rbp - 168]
    cmp r10, r13
    sete al
    movzx r10, al
    mov qword ptr [rbp - 912], r10
    mov r13, 1
    cmp rbx, r13
    sete al
    movzx r13, al
    mov r13, qword ptr [rbp - 912]
    and r13, r13
    cmp r13, 0
    jne .LBB_350_27
    jmp .LBB_350_28
.LBB_350_26:
    jmp .LBB_350_25
.LBB_350_27:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov qword ptr [rbp - 456], r14
    mov r10, qword ptr [rbp - 592]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 584]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_28:
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 216], r10
    mov rbx, 0
    mov qword ptr [rbp - 256], rbx
    mov r13, 0
    jmp .LBB_350_30
.LBB_350_29:
    jmp .LBB_350_28
.LBB_350_30:
    mov rbx, 0
    mov r10, qword ptr [rbp - 216]
    cmp r10, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_350_32
    jmp .LBB_350_31
.LBB_350_31:
    mov rbx, 0
    mov rdi, qword ptr [rbp - 216]
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 792], rbx
    mov r10, qword ptr [rbp - 792]
    mov r11, 1
    and r10, r11
    mov qword ptr [rbp - 128], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 128]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_33
    jmp .LBB_350_34
.LBB_350_32:
    mov rbx, 1
    mov rbx, r14
    add rbx, rbx
    mov r14, rbx
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 592], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 584], r10
    mov qword ptr [rbp - 576], r13
    jmp .LBB_350_19
.LBB_350_33:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov qword ptr [rbp - 456], r14
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], r13
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_34:
    mov rbx, 16
    mov rdi, qword ptr [rbp - 216]
    mov rsi, rbx
    mov rbx, rax
    mov r11, qword ptr [rbp - 256]
    cmp rbx, r11
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_36
    jmp .LBB_350_37
.LBB_350_35:
    jmp .LBB_350_34
.LBB_350_36:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov qword ptr [rbp - 456], r14
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], r13
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_37:
    mov rdi, 15
    mov rbx, rax
    mov rbx, qword ptr [rbp - 792]
    and rbx, rbx
    cmp rbx, 32
    setl al
    movzx r10, al
    mov qword ptr [rbp - 944], r10
    mov r10, 15
    mov qword ptr [rbp - 856], r10
    mov r10, rbx
    mov r11, qword ptr [rbp - 856]
    and r10, r11
    mov qword ptr [rbp - 160], r10
    mov r10, 0
    mov qword ptr [rbp - 120], r10
    mov r10, qword ptr [rbp - 160]
    mov r11, qword ptr [rbp - 120]
    cmp r10, r11
    setne al
    movzx r10, al
    mov qword ptr [rbp - 848], r10
    mov r10, qword ptr [rbp - 944]
    mov r11, qword ptr [rbp - 848]
    or r10, r11
    mov qword ptr [rbp - 840], r10
    mov r10, qword ptr [rbp - 840]
    cmp r10, 0
    jne .LBB_350_39
    jmp .LBB_350_40
.LBB_350_38:
    jmp .LBB_350_37
.LBB_350_39:
    mov r10, 0
    mov qword ptr [rbp - 824], r10
    mov r10, qword ptr [rbp - 824]
    mov qword ptr [rbp - 392], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov qword ptr [rbp - 456], r14
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], r13
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_40:
    mov r12, 0
    mov rdi, rbx
    call tlsf_mapping_bin
    mov qword ptr [rbp - 832], rax
    mov qword ptr [rbp - 752], r12
    mov r10, qword ptr [rbp - 752]
    cmp r10, 0
    je .LBB_350_42
    jmp .LBB_350_43
.LBB_350_41:
    jmp .LBB_350_40
.LBB_350_42:
    mov rbx, qword ptr [rbp - 832]
    mov r11, qword ptr [rbp - 312]
    cmp rbx, r11
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_44
    jmp .LBB_350_45
.LBB_350_43:
    mov r10, qword ptr [rbp - 752]
    mov qword ptr [rbp - 608], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 728], r10
    mov qword ptr [rbp - 720], r14
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 712], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 704], r10
    mov qword ptr [rbp - 696], r13
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 688], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 680], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 672], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 664], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 656], r10
    jmp .LBB_350_2
.LBB_350_44:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov qword ptr [rbp - 456], r14
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], r13
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_45:
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 768], r10
    mov rbx, 24
    mov rdi, qword ptr [rbp - 216]
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 760], rbx
    mov rbx, 1
    mov rbx, r13
    add rbx, rbx
    mov r10, 500000
    mov qword ptr [rbp - 112], r10
    mov r11, qword ptr [rbp - 112]
    cmp rbx, r11
    setg al
    movzx r10, al
    mov qword ptr [rbp - 888], r10
    mov r10, qword ptr [rbp - 888]
    cmp r10, 0
    jne .LBB_350_47
    jmp .LBB_350_48
.LBB_350_46:
    jmp .LBB_350_45
.LBB_350_47:
    mov r10, 0
    mov qword ptr [rbp - 880], r10
    mov r10, qword ptr [rbp - 880]
    mov qword ptr [rbp - 392], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov qword ptr [rbp - 456], r14
    mov r10, qword ptr [rbp - 760]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 768]
    mov qword ptr [rbp - 440], r10
    mov qword ptr [rbp - 432], rbx
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_48:
    mov r10, qword ptr [rbp - 760]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 768]
    mov qword ptr [rbp - 256], r10
    mov r13, rbx
    jmp .LBB_350_30
.LBB_350_49:
    jmp .LBB_350_48
.LBB_350_50:
    mov r10, qword ptr [rbp - 992]
    mov qword ptr [rbp - 296], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 296]
    cmp r10, rbx
    setg al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_52
    jmp .LBB_350_53
.LBB_350_51:
    mov r10, qword ptr [rbp - 952]
    mov qword ptr [rbp - 608], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 728], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 720], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 712], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 704], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 696], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 688], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 680], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 672], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 664], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 656], r10
    jmp .LBB_350_2
.LBB_350_52:
    mov r13, 0
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 568], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 544], r10
    jmp .LBB_350_55
.LBB_350_53:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 0
    mov r14, qword ptr [rbx]
    mov rbx, 0
    cmp r14, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_87
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 984], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 976], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 968], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 960], r10
    jmp .LBB_350_88
.LBB_350_54:
    mov rbx, 1
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    jmp .LBB_350_1
.LBB_350_55:
    mov r11, qword ptr [rbp - 296]
    cmp r13, r11
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_350_57
    jmp .LBB_350_56
.LBB_350_56:
    mov r12, 0
    mov rdi, r13
    call tlsf_seg_base
    mov r14, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_350_58
    jmp .LBB_350_59
.LBB_350_57:
    mov qword ptr [rbp - 384], r13
    mov r10, qword ptr [rbp - 568]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 560]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 552]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 544]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_54
.LBB_350_58:
    mov r12, 0
    mov rdi, r13
    call tlsf_seg_size
    mov qword ptr [rbp - 872], rax
    mov qword ptr [rbp - 776], r12
    mov r10, qword ptr [rbp - 776]
    cmp r10, 0
    je .LBB_350_60
    jmp .LBB_350_61
.LBB_350_59:
    mov qword ptr [rbp - 608], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 728], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 720], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 712], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 704], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 696], r10
    mov qword ptr [rbp - 688], r13
    mov r10, qword ptr [rbp - 568]
    mov qword ptr [rbp - 680], r10
    mov r10, qword ptr [rbp - 560]
    mov qword ptr [rbp - 672], r10
    mov r10, qword ptr [rbp - 552]
    mov qword ptr [rbp - 664], r10
    mov r10, qword ptr [rbp - 544]
    mov qword ptr [rbp - 656], r10
    jmp .LBB_350_2
.LBB_350_60:
    mov r10, qword ptr [rbp - 872]
    mov qword ptr [rbp - 176], r10
    mov rbx, 0
    cmp r14, rbx
    setne al
    movzx r10, al
    mov qword ptr [rbp - 928], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 176]
    cmp r10, rbx
    setg al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 928]
    and rbx, rbx
    cmp rbx, 0
    jne .LBB_350_62
    mov r10, qword ptr [rbp - 568]
    mov qword ptr [rbp - 920], r10
    mov r10, qword ptr [rbp - 560]
    mov qword ptr [rbp - 904], r10
    mov r10, qword ptr [rbp - 552]
    mov qword ptr [rbp - 896], r10
    mov r10, qword ptr [rbp - 544]
    mov qword ptr [rbp - 864], r10
    jmp .LBB_350_63
.LBB_350_61:
    mov r10, qword ptr [rbp - 776]
    mov qword ptr [rbp - 608], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 728], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 720], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 712], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 704], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 696], r10
    mov qword ptr [rbp - 688], r13
    mov r10, qword ptr [rbp - 568]
    mov qword ptr [rbp - 680], r10
    mov r10, qword ptr [rbp - 560]
    mov qword ptr [rbp - 672], r10
    mov r10, qword ptr [rbp - 552]
    mov qword ptr [rbp - 664], r10
    mov r10, qword ptr [rbp - 544]
    mov qword ptr [rbp - 656], r10
    jmp .LBB_350_2
.LBB_350_62:
    mov rbx, r14
    mov r11, qword ptr [rbp - 176]
    add r14, r11
    mov qword ptr [rbp - 272], r14
    mov r14, 0
    mov qword ptr [rbp - 208], r14
    mov r14, 0
    mov qword ptr [rbp - 288], r14
    mov r14, 0
    mov qword ptr [rbp - 88], r14
    jmp .LBB_350_64
.LBB_350_63:
    mov r14, 1
    mov r14, r13
    add r14, r14
    mov r13, r14
    mov r10, qword ptr [rbp - 920]
    mov qword ptr [rbp - 568], r10
    mov r10, qword ptr [rbp - 904]
    mov qword ptr [rbp - 560], r10
    mov r10, qword ptr [rbp - 896]
    mov qword ptr [rbp - 552], r10
    mov r10, qword ptr [rbp - 864]
    mov qword ptr [rbp - 544], r10
    jmp .LBB_350_55
.LBB_350_64:
    mov r11, qword ptr [rbp - 272]
    cmp rbx, r11
    setl al
    movzx r14, al
    cmp r14, 0
    je .LBB_350_66
    jmp .LBB_350_65
.LBB_350_65:
    mov r14, 0
    mov rdi, rbx
    mov rsi, r14
    mov r14, rax
    mov qword ptr [rbp - 744], r14
    mov rdi, 15
    mov r14, rax
    mov r14, qword ptr [rbp - 744]
    and r14, r14
    mov qword ptr [rbp - 232], r14
    mov r10, qword ptr [rbp - 744]
    mov r11, 2
    and r10, r11
    mov qword ptr [rbp - 152], r10
    mov r14, 0
    mov r10, qword ptr [rbp - 152]
    cmp r10, r14
    setne al
    movzx r14, al
    mov qword ptr [rbp - 248], r14
    mov r14, 0
    mov r10, qword ptr [rbp - 208]
    cmp r10, r14
    setg al
    movzx r14, al
    cmp r14, 0
    jne .LBB_350_67
    jmp .LBB_350_68
.LBB_350_66:
    mov qword ptr [rbp - 920], rbx
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 904], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 896], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 864], r10
    jmp .LBB_350_63
.LBB_350_67:
    mov r14, 0
    mov r10, qword ptr [rbp - 288]
    cmp r10, r14
    setne al
    movzx r14, al
    mov r10, qword ptr [rbp - 248]
    cmp r10, r14
    setne al
    movzx r14, al
    cmp r14, 0
    jne .LBB_350_69
    jmp .LBB_350_70
.LBB_350_68:
    mov r14, 0
    mov r10, qword ptr [rbp - 232]
    cmp r10, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_350_75
    jmp .LBB_350_76
.LBB_350_69:
    mov r14, 0
    mov qword ptr [rbp - 392], r14
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov qword ptr [rbp - 384], r13
    mov qword ptr [rbp - 376], rbx
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_70:
    mov r14, 8
    mov rdi, rbx
    mov rsi, r14
    mov r14, rax
    mov r11, qword ptr [rbp - 208]
    cmp r14, r11
    setne al
    movzx r14, al
    cmp r14, 0
    jne .LBB_350_72
    jmp .LBB_350_73
.LBB_350_71:
    jmp .LBB_350_70
.LBB_350_72:
    mov r14, 0
    mov qword ptr [rbp - 392], r14
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov qword ptr [rbp - 384], r13
    mov qword ptr [rbp - 376], rbx
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_73:
    jmp .LBB_350_68
.LBB_350_74:
    jmp .LBB_350_73
.LBB_350_75:
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 648], r10
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 640], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 632], r10
    jmp .LBB_350_77
.LBB_350_76:
    mov r10, qword ptr [rbp - 232]
    cmp r10, 32
    setl al
    movzx r10, al
    mov qword ptr [rbp - 808], r10
    mov r14, 15
    mov r10, qword ptr [rbp - 232]
    and r10, r14
    mov qword ptr [rbp - 144], r10
    mov r14, 0
    mov r10, qword ptr [rbp - 144]
    cmp r10, r14
    setne al
    movzx r14, al
    mov r14, qword ptr [rbp - 808]
    or r14, r14
    cmp r14, 0
    jne .LBB_350_78
    jmp .LBB_350_79
.LBB_350_77:
    mov r14, 1
    mov r14, qword ptr [rbp - 88]
    add r14, r14
    mov qword ptr [rbp - 184], r14
    mov r14, 500000
    mov r10, qword ptr [rbp - 184]
    cmp r10, r14
    setg al
    movzx r14, al
    cmp r14, 0
    jne .LBB_350_84
    jmp .LBB_350_85
.LBB_350_78:
    mov r14, 0
    mov qword ptr [rbp - 392], r14
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov qword ptr [rbp - 384], r13
    mov qword ptr [rbp - 376], rbx
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_79:
    mov r14, rbx
    mov r11, qword ptr [rbp - 232]
    add r14, r11
    mov r11, qword ptr [rbp - 272]
    cmp r14, r11
    setg al
    movzx r14, al
    cmp r14, 0
    jne .LBB_350_81
    jmp .LBB_350_82
.LBB_350_80:
    jmp .LBB_350_79
.LBB_350_81:
    mov r14, 0
    mov qword ptr [rbp - 392], r14
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov qword ptr [rbp - 384], r13
    mov qword ptr [rbp - 376], rbx
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_82:
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 640], r10
    mov r14, qword ptr [rbp - 744]
    mov r11, 1
    and r14, r11
    mov qword ptr [rbp - 632], r14
    mov r14, rbx
    mov r11, qword ptr [rbp - 232]
    add r14, r11
    mov qword ptr [rbp - 648], r14
    jmp .LBB_350_77
.LBB_350_83:
    jmp .LBB_350_82
.LBB_350_84:
    mov r14, 0
    mov qword ptr [rbp - 392], r14
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov qword ptr [rbp - 384], r13
    mov r10, qword ptr [rbp - 648]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 640]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 632]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_85:
    mov rbx, qword ptr [rbp - 648]
    mov r10, qword ptr [rbp - 640]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 632]
    mov qword ptr [rbp - 288], r10
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 88], r10
    jmp .LBB_350_64
.LBB_350_86:
    jmp .LBB_350_85
.LBB_350_87:
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 0
    mov r14, qword ptr [rbx]
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov rbx, qword ptr [r10]
    add rbx, 0
    mov rbx, qword ptr [rbx]
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r13, qword ptr [r10]
    add r13, 8
    mov r13, qword ptr [r13]
    add rbx, r13
    mov qword ptr [rbp - 264], rbx
    mov rbx, 0
    mov qword ptr [rbp - 192], rbx
    mov rbx, 0
    mov qword ptr [rbp - 280], rbx
    mov r13, 0
    jmp .LBB_350_89
.LBB_350_88:
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 984]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 976]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 968]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 960]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_54
.LBB_350_89:
    mov r11, qword ptr [rbp - 264]
    cmp r14, r11
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_350_91
    jmp .LBB_350_90
.LBB_350_90:
    mov rbx, 0
    mov rdi, r14
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 736], rbx
    mov rdi, 15
    mov rbx, rax
    mov rbx, qword ptr [rbp - 736]
    and rbx, rbx
    mov qword ptr [rbp - 224], rbx
    mov r10, qword ptr [rbp - 736]
    mov r11, 2
    and r10, r11
    mov qword ptr [rbp - 104], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 104]
    cmp r10, rbx
    setne al
    movzx rbx, al
    mov qword ptr [rbp - 200], rbx
    mov rbx, 0
    mov r10, qword ptr [rbp - 192]
    cmp r10, rbx
    setg al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_92
    jmp .LBB_350_93
.LBB_350_91:
    mov qword ptr [rbp - 984], r14
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 976], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 968], r10
    mov qword ptr [rbp - 960], r13
    jmp .LBB_350_88
.LBB_350_92:
    mov rbx, 0
    mov r10, qword ptr [rbp - 280]
    cmp r10, rbx
    setne al
    movzx rbx, al
    mov r10, qword ptr [rbp - 200]
    cmp r10, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_94
    jmp .LBB_350_95
.LBB_350_93:
    mov rbx, 0
    mov r10, qword ptr [rbp - 224]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_100
    jmp .LBB_350_101
.LBB_350_94:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 344], r14
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 328], r10
    mov qword ptr [rbp - 320], r13
    jmp .LBB_350_1
.LBB_350_95:
    mov rbx, 8
    mov rdi, r14
    mov rsi, rbx
    mov rbx, rax
    mov r11, qword ptr [rbp - 192]
    cmp rbx, r11
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_97
    jmp .LBB_350_98
.LBB_350_96:
    jmp .LBB_350_95
.LBB_350_97:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 344], r14
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 328], r10
    mov qword ptr [rbp - 320], r13
    jmp .LBB_350_1
.LBB_350_98:
    jmp .LBB_350_93
.LBB_350_99:
    jmp .LBB_350_98
.LBB_350_100:
    mov r10, qword ptr [rbp - 264]
    mov qword ptr [rbp - 624], r10
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 616], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 600], r10
    jmp .LBB_350_102
.LBB_350_101:
    mov r10, qword ptr [rbp - 224]
    cmp r10, 32
    setl al
    movzx r10, al
    mov qword ptr [rbp - 800], r10
    mov rbx, 15
    mov r10, qword ptr [rbp - 224]
    and r10, rbx
    mov qword ptr [rbp - 96], r10
    mov rbx, 0
    mov r10, qword ptr [rbp - 96]
    cmp r10, rbx
    setne al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 800]
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_350_103
    jmp .LBB_350_104
.LBB_350_102:
    mov rbx, 1
    mov rbx, r13
    add rbx, rbx
    mov qword ptr [rbp - 136], rbx
    mov rbx, 500000
    mov r10, qword ptr [rbp - 136]
    cmp r10, rbx
    setg al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_109
    jmp .LBB_350_110
.LBB_350_103:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 344], r14
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 328], r10
    mov qword ptr [rbp - 320], r13
    jmp .LBB_350_1
.LBB_350_104:
    mov rbx, r14
    mov r11, qword ptr [rbp - 224]
    add rbx, r11
    mov r11, qword ptr [rbp - 264]
    cmp rbx, r11
    setg al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_350_106
    jmp .LBB_350_107
.LBB_350_105:
    jmp .LBB_350_104
.LBB_350_106:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov qword ptr [rbp - 344], r14
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 328], r10
    mov qword ptr [rbp - 320], r13
    jmp .LBB_350_1
.LBB_350_107:
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 616], r10
    mov rbx, qword ptr [rbp - 736]
    mov r11, 1
    and rbx, r11
    mov qword ptr [rbp - 600], rbx
    mov rbx, r14
    mov r11, qword ptr [rbp - 224]
    add rbx, r11
    mov qword ptr [rbp - 624], rbx
    jmp .LBB_350_102
.LBB_350_108:
    jmp .LBB_350_107
.LBB_350_109:
    mov rbx, 0
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 504]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 496]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 488]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 480]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 624]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 616]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 600]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
.LBB_350_110:
    mov r14, qword ptr [rbp - 624]
    mov r10, qword ptr [rbp - 616]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 600]
    mov qword ptr [rbp - 280], r10
    mov r13, qword ptr [rbp - 136]
    jmp .LBB_350_89
.LBB_350_111:
    jmp .LBB_350_110
.LBB_350_112:
    mov qword ptr [rbp - 392], rbx
    mov r10, qword ptr [rbp - 1040]
    mov qword ptr [rbp - 464], r10
    mov r10, qword ptr [rbp - 1032]
    mov qword ptr [rbp - 456], r10
    mov r10, qword ptr [rbp - 1024]
    mov qword ptr [rbp - 448], r10
    mov r10, qword ptr [rbp - 1016]
    mov qword ptr [rbp - 440], r10
    mov r10, qword ptr [rbp - 1008]
    mov qword ptr [rbp - 432], r10
    mov r10, qword ptr [rbp - 472]
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 424]
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 416]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 408]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 400]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 536]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 528]
    mov qword ptr [rbp - 336], r10
    mov r10, qword ptr [rbp - 520]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 512]
    mov qword ptr [rbp - 320], r10
    jmp .LBB_350_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size heap_verify, .-heap_verify

.globl heap_destroy
.type heap_destroy, @function
.p2align 4
heap_destroy:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 304
    add r11, rax
    cmp rsp, r11
    ja .LBB_351_9999
    call __vir_stack_overflow
.LBB_351_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 272
.LBB_351_0:
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_351_3
    jmp .LBB_351_4
.LBB_351_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 232]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_351_2:
    mov r12, qword ptr [rbp - 192]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_351_3:
    mov rbx, 0
    mov qword ptr [rbp - 232], rbx
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 248], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 240], r10
    jmp .LBB_351_1
.LBB_351_4:
    mov r12, 0
    call tlsf_seg_count
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_351_6
    jmp .LBB_351_7
.LBB_351_5:
    jmp .LBB_351_4
.LBB_351_6:
    mov qword ptr [rbp - 104], rbx
    mov rbx, 0
    jmp .LBB_351_8
.LBB_351_7:
    mov qword ptr [rbp - 192], r13
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 208], r10
    jmp .LBB_351_2
.LBB_351_8:
    mov r11, qword ptr [rbp - 104]
    cmp rbx, r11
    setl al
    movzx r13, al
    cmp r13, 0
    je .LBB_351_10
    jmp .LBB_351_9
.LBB_351_9:
    mov r12, 0
    mov rdi, rbx
    call tlsf_seg_base
    mov r14, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_351_11
    jmp .LBB_351_12
.LBB_351_10:
    mov r12, 0
    call tlsf_direct_count
    mov qword ptr [rbp - 200], rax
    mov qword ptr [rbp - 176], r12
    mov r10, qword ptr [rbp - 176]
    cmp r10, 0
    je .LBB_351_19
    jmp .LBB_351_20
.LBB_351_11:
    mov qword ptr [rbp - 96], r14
    mov r12, 0
    mov rdi, rbx
    call tlsf_seg_size
    mov r14, rax
    mov qword ptr [rbp - 168], r12
    mov r10, qword ptr [rbp - 168]
    cmp r10, 0
    je .LBB_351_13
    jmp .LBB_351_14
.LBB_351_12:
    mov qword ptr [rbp - 192], r13
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 208], r10
    jmp .LBB_351_2
.LBB_351_13:
    mov r13, r14
    mov r14, 0
    mov r10, qword ptr [rbp - 96]
    cmp r10, r14
    setne al
    movzx r10, al
    mov qword ptr [rbp - 152], r10
    mov r14, 0
    cmp r13, r14
    setg al
    movzx r14, al
    mov r14, qword ptr [rbp - 152]
    and r14, r14
    cmp r14, 0
    jne .LBB_351_15
    jmp .LBB_351_16
.LBB_351_14:
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 192], r10
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 208], r10
    jmp .LBB_351_2
.LBB_351_15:
    mov r12, 0
    mov rdi, qword ptr [rbp - 96]
    mov rsi, r13
    call page_free
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_351_17
    jmp .LBB_351_18
.LBB_351_16:
    mov r13, 1
    mov r13, rbx
    add r13, r13
    mov rbx, r13
    jmp .LBB_351_8
.LBB_351_17:
    jmp .LBB_351_16
.LBB_351_18:
    mov qword ptr [rbp - 192], r14
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 208], r10
    jmp .LBB_351_2
.LBB_351_19:
    mov r10, qword ptr [rbp - 200]
    mov qword ptr [rbp - 128], r10
    mov r13, 0
    mov qword ptr [rbp - 88], r13
    jmp .LBB_351_21
.LBB_351_20:
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 192], r10
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 208], r10
    jmp .LBB_351_2
.LBB_351_21:
    mov r10, qword ptr [rbp - 88]
    mov r11, qword ptr [rbp - 128]
    cmp r10, r11
    setl al
    movzx r13, al
    cmp r13, 0
    je .LBB_351_23
    jmp .LBB_351_22
.LBB_351_22:
    mov r13, 36624
    mov r14, 16
    mov r14, qword ptr [rbp - 88]
    imul r14, r14
    add r13, r14
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r14, qword ptr [r10]
    mov rdi, r14
    mov rsi, r13
    mov r14, rax
    mov qword ptr [rbp - 120], r14
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 160], r11
    mov r14, 8
    add r13, r14
    mov rdi, qword ptr [rbp - 160]
    mov rsi, r13
    mov r13, rax
    mov qword ptr [rbp - 112], r13
    mov r13, 0
    mov r10, qword ptr [rbp - 120]
    cmp r10, r13
    setne al
    movzx r14, al
    mov r13, 0
    mov r10, qword ptr [rbp - 112]
    cmp r10, r13
    setg al
    movzx r13, al
    mov r13, r14
    and r13, r13
    cmp r13, 0
    jne .LBB_351_24
    jmp .LBB_351_25
.LBB_351_23:
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r14, qword ptr [r10]
    mov r13, 0
    cmp r14, r13
    setne al
    movzx r13, al
    cmp r13, 0
    jne .LBB_351_28
    jmp .LBB_351_29
.LBB_351_24:
    mov r12, 0
    mov rdi, qword ptr [rbp - 120]
    mov rsi, qword ptr [rbp - 112]
    call vm_free
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_351_26
    jmp .LBB_351_27
.LBB_351_25:
    mov r13, 1
    mov r13, qword ptr [rbp - 88]
    add r13, r13
    mov qword ptr [rbp - 88], r13
    jmp .LBB_351_21
.LBB_351_26:
    jmp .LBB_351_25
.LBB_351_27:
    mov qword ptr [rbp - 192], r14
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 208], r10
    jmp .LBB_351_2
.LBB_351_28:
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 144], r11
    lea r10, [rip + _vir_globals]
    add r10, 32
    mov r14, qword ptr [r10]
    mov r13, 16
    mov r13, r14
    imul r13, r13
    mov r12, 0
    mov rdi, qword ptr [rbp - 144]
    mov rsi, r13
    call page_free
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_351_30
    jmp .LBB_351_31
.LBB_351_29:
    mov r13, 0
    lea r10, [rip + _vir_globals]
    add r10, 24
    mov qword ptr [r10], r13
    mov r13, 0
    lea r10, [rip + _vir_globals]
    add r10, 32
    mov qword ptr [r10], r13
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov r11, qword ptr [r10]
    mov qword ptr [rbp - 136], r11
    mov r13, 65536
    mov r12, 0
    mov rdi, qword ptr [rbp - 136]
    mov rsi, r13
    call page_free
    mov r13, rax
    mov qword ptr [rbp - 184], r12
    mov r10, qword ptr [rbp - 184]
    cmp r10, 0
    je .LBB_351_32
    jmp .LBB_351_33
.LBB_351_30:
    jmp .LBB_351_29
.LBB_351_31:
    mov qword ptr [rbp - 192], r14
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 208], r10
    jmp .LBB_351_2
.LBB_351_32:
    mov r13, 0
    lea r10, [rip + _vir_globals]
    add r10, 16
    mov qword ptr [r10], r13
    mov r13, 0
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r14, qword ptr [r10]
    add r14, 0
    mov qword ptr [r14], r13
    mov r13, 0
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r14, qword ptr [r10]
    add r14, 8
    mov qword ptr [r14], r13
    mov r13, 0
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r14, qword ptr [r10]
    add r14, 24
    mov qword ptr [r14], r13
    mov r13, 0
    lea r10, [rip + _vir_globals]
    add r10, 8
    mov r14, qword ptr [r10]
    add r14, 32
    mov qword ptr [r14], r13
    mov r13, 0
    lea r10, [rip + _vir_globals]
    add r10, 48
    mov qword ptr [r10], r13
    mov r13, 1
    mov qword ptr [rbp - 232], r13
    mov qword ptr [rbp - 248], rbx
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 240], r10
    jmp .LBB_351_1
.LBB_351_33:
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 192], r10
    mov qword ptr [rbp - 216], rbx
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 208], r10
    jmp .LBB_351_2
.LBB_351_34:
    mov qword ptr [rbp - 232], rbx
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 248], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 240], r10
    jmp .LBB_351_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size heap_destroy, .-heap_destroy

.globl vir_alloc
.type vir_alloc, @function
.p2align 4
vir_alloc:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_353_9999
    call __vir_stack_overflow
.LBB_353_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_353_0:
    mov qword ptr [rbp - 112], rdi
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 48
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_353_3
    jmp .LBB_353_4
.LBB_353_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 104]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_353_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_353_3:
    mov rbx, 4
    mov rbx, 1048576
    imul rbx, rbx
    mov r12, 0
    mov rdi, rbx
    call heap_init
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_353_5
    jmp .LBB_353_6
.LBB_353_4:
    mov r12, 0
    mov rdi, qword ptr [rbp - 112]
    call heap_alloc
    mov qword ptr [rbp - 88], rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_353_7
    jmp .LBB_353_8
.LBB_353_5:
    mov r10, 1
    mov qword ptr [rbp - 96], r10
    lea r10, [rip + _vir_globals]
    add r10, 48
    mov r11, qword ptr [rbp - 96]
    mov qword ptr [r10], r11
    jmp .LBB_353_4
.LBB_353_6:
    mov r14, r13
    jmp .LBB_353_2
.LBB_353_7:
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 104], r10
    jmp .LBB_353_1
.LBB_353_8:
    mov r14, rbx
    jmp .LBB_353_2
.LBB_353_9:
    jmp .LBB_353_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size vir_alloc, .-vir_alloc

.globl vir_free
.type vir_free, @function
.p2align 4
vir_free:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_354_9999
    call __vir_stack_overflow
.LBB_354_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_354_0:
    mov r14, rdi
    mov rbx, 0
    mov r13, 0
    mov r12, 0
    mov rdi, r14
    call heap_free
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_354_3
    jmp .LBB_354_4
.LBB_354_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_354_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_354_3:
    jmp .LBB_354_1
.LBB_354_4:
    mov r13, r14
    jmp .LBB_354_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size vir_free, .-vir_free

.globl vir_realloc
.type vir_realloc, @function
.p2align 4
vir_realloc:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_355_9999
    call __vir_stack_overflow
.LBB_355_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_355_0:
    mov qword ptr [rbp - 120], rdi
    mov qword ptr [rbp - 112], rsi
    mov rbx, 0
    mov rbx, 0
    lea r10, [rip + _vir_globals]
    add r10, 48
    mov r13, qword ptr [r10]
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_355_3
    jmp .LBB_355_4
.LBB_355_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 104]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_355_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_355_3:
    mov rbx, 4
    mov rbx, 1048576
    imul rbx, rbx
    mov r12, 0
    mov rdi, rbx
    call heap_init
    mov rbx, rax
    mov r13, r12
    cmp r13, 0
    je .LBB_355_5
    jmp .LBB_355_6
.LBB_355_4:
    mov r12, 0
    mov rdi, qword ptr [rbp - 120]
    mov rsi, qword ptr [rbp - 112]
    call heap_realloc
    mov qword ptr [rbp - 88], rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_355_7
    jmp .LBB_355_8
.LBB_355_5:
    mov r10, 1
    mov qword ptr [rbp - 96], r10
    lea r10, [rip + _vir_globals]
    add r10, 48
    mov r11, qword ptr [rbp - 96]
    mov qword ptr [r10], r11
    jmp .LBB_355_4
.LBB_355_6:
    mov r14, r13
    jmp .LBB_355_2
.LBB_355_7:
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 104], r10
    jmp .LBB_355_1
.LBB_355_8:
    mov r14, rbx
    jmp .LBB_355_2
.LBB_355_9:
    jmp .LBB_355_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size vir_realloc, .-vir_realloc

.globl alloc
.type alloc, @function
.p2align 4
alloc:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_356_9999
    call __vir_stack_overflow
.LBB_356_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_356_0:
    mov r13, rdi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    mov rdi, r13
    call vir_alloc
    mov r14, rax
    mov qword ptr [rbp - 88], r12
    mov r10, qword ptr [rbp - 88]
    cmp r10, 0
    je .LBB_356_3
    jmp .LBB_356_4
.LBB_356_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_356_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_356_3:
    mov r13, r14
    jmp .LBB_356_1
.LBB_356_4:
    mov rbx, qword ptr [rbp - 88]
    jmp .LBB_356_2
.LBB_356_5:
    jmp .LBB_356_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size alloc, .-alloc

.globl free
.type free, @function
.p2align 4
free:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_357_9999
    call __vir_stack_overflow
.LBB_357_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_357_0:
    mov r14, rdi
    mov rbx, 0
    mov r13, 0
    mov r12, 0
    mov rdi, r14
    call vir_free
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_357_3
    jmp .LBB_357_4
.LBB_357_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_357_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_357_3:
    jmp .LBB_357_1
.LBB_357_4:
    mov r13, r14
    jmp .LBB_357_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size free, .-free

.globl realloc
.type realloc, @function
.p2align 4
realloc:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 128
    add r11, rax
    cmp rsp, r11
    ja .LBB_358_9999
    call __vir_stack_overflow
.LBB_358_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 96
.LBB_358_0:
    mov r13, rdi
    mov rbx, rsi
    mov r14, 0
    mov r14, 0
    mov r12, 0
    mov rdi, r13
    mov rsi, rbx
    call vir_realloc
    mov r14, rax
    mov qword ptr [rbp - 88], r12
    mov r10, qword ptr [rbp - 88]
    cmp r10, 0
    je .LBB_358_3
    jmp .LBB_358_4
.LBB_358_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_358_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_358_3:
    mov r13, r14
    jmp .LBB_358_1
.LBB_358_4:
    mov rbx, qword ptr [rbp - 88]
    jmp .LBB_358_2
.LBB_358_5:
    jmp .LBB_358_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size realloc, .-realloc

.globl alloc_zeroed
.type alloc_zeroed, @function
.p2align 4
alloc_zeroed:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_359_9999
    call __vir_stack_overflow
.LBB_359_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_359_0:
    mov qword ptr [rbp - 88], rdi
    mov rbx, 0
    mov rbx, 0
    mov r12, 0
    mov rdi, qword ptr [rbp - 88]
    call vir_alloc
    mov r14, rax
    mov qword ptr [rbp - 96], r12
    mov r10, qword ptr [rbp - 96]
    cmp r10, 0
    je .LBB_359_3
    jmp .LBB_359_4
.LBB_359_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 120]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_359_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_359_3:
    mov rbx, 0
    cmp r14, rbx
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_359_5
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 112], r10
    jmp .LBB_359_6
.LBB_359_4:
    mov r13, qword ptr [rbp - 96]
    jmp .LBB_359_2
.LBB_359_5:
    mov r13, 0
    jmp .LBB_359_7
.LBB_359_6:
    mov qword ptr [rbp - 120], r14
    jmp .LBB_359_1
.LBB_359_7:
    mov r11, qword ptr [rbp - 88]
    cmp r13, r11
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_359_9
    jmp .LBB_359_8
.LBB_359_8:
    mov rbx, 0
    mov rdi, r14
    mov rsi, r13
    mov rdx, rbx
    mov rbx, 1
    mov rbx, r13
    add rbx, rbx
    mov r13, rbx
    jmp .LBB_359_7
.LBB_359_9:
    mov qword ptr [rbp - 112], r13
    jmp .LBB_359_6
.LBB_359_10:
    jmp .LBB_359_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size alloc_zeroed, .-alloc_zeroed

.globl rt_promote_graph
.type rt_promote_graph, @function
.p2align 4
rt_promote_graph:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 400
    add r11, rax
    cmp rsp, r11
    ja .LBB_360_9999
    call __vir_stack_overflow
.LBB_360_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 368
.LBB_360_0:
    mov qword ptr [rbp - 104], rdi
    mov qword ptr [rbp - 120], rsi
    mov qword ptr [rbp - 224], rdx
    mov rbx, 0
    mov rbx, 0
    mov rbx, 65536
    mov r10, qword ptr [rbp - 104]
    cmp r10, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_360_3
    jmp .LBB_360_4
.LBB_360_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 288]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_360_2:
    mov r12, qword ptr [rbp - 360]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_360_3:
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 288], r10
    mov r10, qword ptr [rbp - 352]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_360_1
.LBB_360_4:
    mov rbx, 0
    mov r10, qword ptr [rbp - 120]
    cmp r10, rbx
    setle al
    movzx r13, al
    mov r10, qword ptr [rbp - 224]
    mov r11, qword ptr [rbp - 120]
    cmp r10, r11
    setle al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_360_6
    jmp .LBB_360_7
.LBB_360_5:
    jmp .LBB_360_4
.LBB_360_6:
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 288], r10
    mov r10, qword ptr [rbp - 352]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_360_1
.LBB_360_7:
    mov r10, qword ptr [rbp - 104]
    mov r11, qword ptr [rbp - 120]
    cmp r10, r11
    setl al
    movzx r13, al
    mov r10, qword ptr [rbp - 104]
    mov r11, qword ptr [rbp - 224]
    cmp r10, r11
    setge al
    movzx rbx, al
    mov rbx, r13
    or rbx, rbx
    cmp rbx, 0
    jne .LBB_360_9
    jmp .LBB_360_10
.LBB_360_8:
    jmp .LBB_360_7
.LBB_360_9:
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 288], r10
    mov r10, qword ptr [rbp - 352]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_360_1
.LBB_360_10:
    mov rbx, 16
    mov rbx, qword ptr [rbp - 104]
    sub rbx, rbx
    mov qword ptr [rbp - 280], rbx
    mov rbx, 8
    mov rdi, qword ptr [rbp - 280]
    mov rsi, rbx
    mov rbx, rax
    mov r13, 0
    mov r14, 1
    sub r13, r14
    cmp rbx, r13
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_360_12
    jmp .LBB_360_13
.LBB_360_11:
    jmp .LBB_360_10
.LBB_360_12:
    mov rbx, 0
    mov rdi, qword ptr [rbp - 280]
    mov rsi, rbx
    mov rbx, rax
    mov qword ptr [rbp - 288], rbx
    mov r10, qword ptr [rbp - 352]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_360_1
.LBB_360_13:
    mov rbx, 0
    mov rdi, qword ptr [rbp - 280]
    mov rsi, rbx
    mov r14, rax
    mov rbx, 0
    mov rbx, 16
    cmp r14, rbx
    setge al
    movzx r13, al
    mov rbx, 67108864
    cmp r14, rbx
    setle al
    movzx rbx, al
    mov r10, r13
    and r10, rbx
    mov qword ptr [rbp - 232], r10
    mov rbx, 15
    mov r13, r14
    and r13, rbx
    mov rbx, 0
    cmp r13, rbx
    sete al
    movzx rbx, al
    mov rbx, qword ptr [rbp - 232]
    and rbx, rbx
    cmp rbx, 0
    jne .LBB_360_15
    jmp .LBB_360_16
.LBB_360_14:
    jmp .LBB_360_13
.LBB_360_15:
    mov rbx, 16
    mov rbx, r14
    sub rbx, rbx
    mov qword ptr [rbp - 96], rbx
    jmp .LBB_360_17
.LBB_360_16:
    mov rbx, 0
    mov rdi, qword ptr [rbp - 104]
    mov rsi, rbx
    mov r14, rax
    mov rbx, 0
    cmp r14, rbx
    setge al
    movzx r13, al
    mov rbx, 8388608
    cmp r14, rbx
    setl al
    movzx rbx, al
    mov rbx, r13
    and rbx, rbx
    cmp rbx, 0
    jne .LBB_360_18
    jmp .LBB_360_19
.LBB_360_17:
    mov rbx, 80
    mov rdi, qword ptr [rbp - 120]
    mov rsi, rbx
    mov r13, rax
    mov rbx, 0
    cmp r13, rbx
    setle al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_360_21
    jmp .LBB_360_22
.LBB_360_18:
    mov rbx, 16
    mov r10, 8
    mov qword ptr [rbp - 216], r10
    mov r11, qword ptr [rbp - 216]
    imul r14, r11
    add rbx, r14
    mov r14, 15
    add rbx, r14
    mov r14, 0
    mov r10, 16
    mov qword ptr [rbp - 208], r10
    mov r11, qword ptr [rbp - 208]
    sub r14, r11
    and rbx, r14
    mov qword ptr [rbp - 96], rbx
    jmp .LBB_360_20
.LBB_360_19:
    mov rbx, 32
    mov qword ptr [rbp - 96], rbx
    jmp .LBB_360_20
.LBB_360_20:
    jmp .LBB_360_17
.LBB_360_21:
    mov rbx, 24
    mov rdi, qword ptr [rbp - 120]
    mov rsi, rbx
    mov rbx, rax
    mov r13, rbx
    jmp .LBB_360_22
.LBB_360_22:
    mov rbx, 16
    mov rbx, qword ptr [rbp - 96]
    add rbx, rbx
    mov qword ptr [rbp - 248], rbx
    mov rbx, r13
    mov r11, qword ptr [rbp - 248]
    sub rbx, r11
    mov r14, rbx
    mov rbx, 0
    mov r13, 16
    sub rbx, r13
    and r14, rbx
    mov rbx, 80
    mov rdi, qword ptr [rbp - 120]
    mov rsi, rbx
    mov rdx, r14
    mov rbx, 0
    mov rdi, r14
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 248]
    mov r13, 8
    mov rbx, 1
    mov rdi, r14
    mov rsi, r13
    mov rdx, rbx
    mov rbx, 16
    mov rbx, r14
    add rbx, rbx
    mov qword ptr [rbp - 240], rbx
    mov rbx, 32
    mov r10, qword ptr [rbp - 96]
    cmp r10, rbx
    setge al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_360_23
    jmp .LBB_360_24
.LBB_360_23:
    mov rdi, qword ptr [rbp - 240]
    mov rsi, qword ptr [rbp - 104]
    mov rdx, qword ptr [rbp - 96]
    mov rbx, rax
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 272], r10
    jmp .LBB_360_25
.LBB_360_24:
    mov r13, 0
    jmp .LBB_360_26
.LBB_360_25:
    mov r10, 8
    mov qword ptr [rbp - 264], r10
    mov rbx, 0
    mov r10, 1
    mov qword ptr [rbp - 176], r10
    mov r11, qword ptr [rbp - 176]
    sub rbx, r11
    mov rdi, qword ptr [rbp - 280]
    mov rsi, qword ptr [rbp - 264]
    mov rdx, rbx
    mov rbx, 0
    mov rdi, qword ptr [rbp - 280]
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 240]
    mov rbx, 0
    jmp .LBB_360_29
.LBB_360_26:
    mov r11, qword ptr [rbp - 96]
    cmp r13, r11
    setl al
    movzx r10, al
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 200]
    cmp r10, 0
    je .LBB_360_28
    jmp .LBB_360_27
.LBB_360_27:
    mov rdi, qword ptr [rbp - 104]
    mov rsi, r13
    mov qword ptr [rbp - 192], rax
    mov rdi, qword ptr [rbp - 240]
    mov rsi, r13
    mov rdx, qword ptr [rbp - 192]
    mov r10, 8
    mov qword ptr [rbp - 184], r10
    mov r10, r13
    mov r11, qword ptr [rbp - 184]
    add r10, r11
    mov qword ptr [rbp - 88], r10
    mov r13, qword ptr [rbp - 88]
    jmp .LBB_360_26
.LBB_360_28:
    mov qword ptr [rbp - 272], r13
    jmp .LBB_360_25
.LBB_360_29:
    mov r11, qword ptr [rbp - 96]
    cmp rbx, r11
    setl al
    movzx r13, al
    cmp r13, 0
    je .LBB_360_31
    jmp .LBB_360_30
.LBB_360_30:
    mov rdi, qword ptr [rbp - 240]
    mov rsi, rbx
    mov r13, rax
    mov r10, 65536
    mov qword ptr [rbp - 112], r10
    mov r11, qword ptr [rbp - 112]
    cmp r13, r11
    setge al
    movzx r10, al
    mov qword ptr [rbp - 168], r10
    mov r11, qword ptr [rbp - 120]
    cmp r13, r11
    setge al
    movzx r10, al
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 168]
    mov r11, qword ptr [rbp - 144]
    and r10, r11
    mov qword ptr [rbp - 160], r10
    mov r11, qword ptr [rbp - 224]
    cmp r13, r11
    setl al
    movzx r10, al
    mov qword ptr [rbp - 136], r10
    mov r10, qword ptr [rbp - 160]
    mov r11, qword ptr [rbp - 136]
    and r10, r11
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    jne .LBB_360_32
    jmp .LBB_360_33
.LBB_360_31:
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 288], r10
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 320], r10
    mov qword ptr [rbp - 312], r14
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 304], r10
    mov qword ptr [rbp - 296], rbx
    jmp .LBB_360_1
.LBB_360_32:
    mov r12, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 120]
    mov rdx, qword ptr [rbp - 224]
    call rt_promote_graph
    mov qword ptr [rbp - 152], rax
    mov qword ptr [rbp - 256], r12
    mov r10, qword ptr [rbp - 256]
    cmp r10, 0
    je .LBB_360_34
    jmp .LBB_360_35
.LBB_360_33:
    mov r13, 8
    mov r13, rbx
    add r13, r13
    mov rbx, r13
    jmp .LBB_360_29
.LBB_360_34:
    mov r13, qword ptr [rbp - 152]
    mov rdi, qword ptr [rbp - 240]
    mov rsi, rbx
    mov rdx, r13
    jmp .LBB_360_33
.LBB_360_35:
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 360], r10
    jmp .LBB_360_2
.LBB_360_36:
    mov qword ptr [rbp - 288], rbx
    mov r10, qword ptr [rbp - 352]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_360_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size rt_promote_graph, .-rt_promote_graph

.globl q80RequiredRowBytes
.type q80RequiredRowBytes, @function
.p2align 4
q80RequiredRowBytes:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_401_9999
    call __vir_stack_overflow
.LBB_401_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_401_0:
    mov rsi, rdi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 0
    cmp rsi, rbx
    setle al
    movzx rbx, al
    mov rdi, 1
    cmp rbx, 0
    jne .LBB_401_12
    jmp .LBB_401_3
.LBB_401_1:
    mov r12, 0
    mov rax, r14
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_401_2:
    mov r12, rbx
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_401_3:
    mov rax, rsi
    cqo
    mov rcx, 32
    idiv rcx
    mov r13, rdx
    mov rbx, 0
    cmp r13, rbx
    setne al
    movzx r13, al
    jmp .LBB_401_4
.LBB_401_4:
    cmp r13, 0
    jne .LBB_401_5
    jmp .LBB_401_6
.LBB_401_5:
    mov rbx, 0
    mov r14, rbx
    jmp .LBB_401_1
.LBB_401_6:
    mov rax, rsi
    cqo
    mov rcx, 32
    idiv rcx
    mov rbx, rax
    mov rdx, 230584300921369395
    cmp rbx, rdx
    setg al
    movzx rdx, al
    cmp rdx, 0
    jne .LBB_401_8
    jmp .LBB_401_9
.LBB_401_7:
    jmp .LBB_401_6
.LBB_401_8:
    mov rdx, 0
    mov r14, rdx
    jmp .LBB_401_1
.LBB_401_9:
    mov rdx, rbx
    mov r11, 40
    imul rdx, r11
    mov r14, rdx
    jmp .LBB_401_1
.LBB_401_10:
    jmp .LBB_401_9
.LBB_401_11:
    mov r14, rbx
    jmp .LBB_401_1
.LBB_401_12:
    mov r13, rdi
    jmp .LBB_401_4
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80RequiredRowBytes, .-q80RequiredRowBytes

.globl q80ValidateView
.type q80ValidateView, @function
.p2align 4
q80ValidateView:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 416
    add r11, rax
    cmp rsp, r11
    ja .LBB_402_9999
    call __vir_stack_overflow
.LBB_402_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 384
.LBB_402_0:
    mov rbx, rdi
    mov r13, 0
    mov r13, 0
    mov r13, rbx
    add r13, 0
    mov r14, qword ptr [r13]
    mov r13, 0
    cmp r14, r13
    sete al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_3
    jmp .LBB_402_4
.LBB_402_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 128]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_402_2:
    mov r12, qword ptr [rbp - 360]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_402_3:
    mov r10, 1
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_4:
    mov r13, rbx
    add r13, 96
    mov r14, qword ptr [r13]
    mov r13, 0
    cmp r14, r13
    sete al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_6
    jmp .LBB_402_7
.LBB_402_5:
    jmp .LBB_402_4
.LBB_402_6:
    mov r10, 2
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_7:
    mov r13, rbx
    add r13, 96
    mov r14, qword ptr [r13]
    mov r13, 0
    mov rdi, r14
    mov rsi, r13
    mov r13, rax
    mov r14, rbx
    add r14, 104
    mov r14, qword ptr [r14]
    cmp r13, r14
    setne al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_9
    jmp .LBB_402_10
.LBB_402_8:
    jmp .LBB_402_7
.LBB_402_9:
    mov r10, 3
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_10:
    mov r13, rbx
    add r13, 32
    mov r13, qword ptr [r13]
    cmp r13, 80
    setne al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_12
    jmp .LBB_402_13
.LBB_402_11:
    jmp .LBB_402_10
.LBB_402_12:
    mov r10, 4
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_13:
    mov r13, rbx
    add r13, 80
    mov r14, qword ptr [r13]
    mov r13, 0
    cmp r14, r13
    sete al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_15
    jmp .LBB_402_16
.LBB_402_14:
    jmp .LBB_402_13
.LBB_402_15:
    mov r10, 5
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_16:
    mov r13, rbx
    add r13, 88
    mov r13, qword ptr [r13]
    cmp r13, 0
    setne al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_18
    jmp .LBB_402_19
.LBB_402_17:
    jmp .LBB_402_16
.LBB_402_18:
    mov r10, 17
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_19:
    mov r13, rbx
    add r13, 40
    mov r14, qword ptr [r13]
    mov r13, 2
    cmp r14, r13
    setne al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_21
    jmp .LBB_402_22
.LBB_402_20:
    jmp .LBB_402_19
.LBB_402_21:
    mov r10, 6
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_22:
    mov r13, rbx
    add r13, 48
    mov r14, qword ptr [r13]
    mov r13, 0
    cmp r14, r13
    setle al
    movzx r13, al
    mov r10, 1
    mov qword ptr [rbp - 368], r10
    cmp r13, 0
    jne .LBB_402_79
    jmp .LBB_402_24
.LBB_402_23:
    jmp .LBB_402_22
.LBB_402_24:
    mov r13, rbx
    add r13, 56
    mov r14, qword ptr [r13]
    mov r13, 0
    cmp r14, r13
    setle al
    movzx r13, al
    mov qword ptr [rbp - 176], r13
    jmp .LBB_402_25
.LBB_402_25:
    mov r10, 1
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 176]
    cmp r10, 0
    jne .LBB_402_80
    jmp .LBB_402_26
.LBB_402_26:
    mov r13, rbx
    add r13, 56
    mov r13, qword ptr [r13]
    mov rax, r13
    cqo
    mov rcx, 32
    idiv rcx
    mov r14, rdx
    mov r13, 0
    cmp r14, r13
    setne al
    movzx r13, al
    mov qword ptr [rbp - 168], r13
    jmp .LBB_402_27
.LBB_402_27:
    mov r10, qword ptr [rbp - 168]
    cmp r10, 0
    jne .LBB_402_28
    jmp .LBB_402_29
.LBB_402_28:
    mov r10, 7
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_29:
    mov r13, rbx
    add r13, 8
    mov r14, qword ptr [r13]
    mov r13, 0
    cmp r14, r13
    setle al
    movzx r13, al
    mov r10, 1
    mov qword ptr [rbp - 344], r10
    cmp r13, 0
    jne .LBB_402_81
    jmp .LBB_402_31
.LBB_402_30:
    jmp .LBB_402_29
.LBB_402_31:
    mov r13, rbx
    add r13, 24
    mov r14, qword ptr [r13]
    mov r13, 0
    cmp r14, r13
    setle al
    movzx r13, al
    mov qword ptr [rbp - 160], r13
    jmp .LBB_402_32
.LBB_402_32:
    mov r10, qword ptr [rbp - 160]
    cmp r10, 0
    jne .LBB_402_33
    jmp .LBB_402_34
.LBB_402_33:
    mov r10, 9
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_34:
    mov r13, rbx
    add r13, 16
    mov r14, qword ptr [r13]
    mov r13, 0
    cmp r14, r13
    setl al
    movzx r13, al
    mov r10, 1
    mov qword ptr [rbp - 336], r10
    cmp r13, 0
    jne .LBB_402_82
    jmp .LBB_402_36
.LBB_402_35:
    jmp .LBB_402_34
.LBB_402_36:
    mov r13, rbx
    add r13, 16
    mov r13, qword ptr [r13]
    mov r14, rbx
    add r14, 8
    mov r14, qword ptr [r14]
    cmp r13, r14
    setg al
    movzx r13, al
    mov qword ptr [rbp - 152], r13
    jmp .LBB_402_37
.LBB_402_37:
    mov r10, qword ptr [rbp - 152]
    cmp r10, 0
    jne .LBB_402_38
    jmp .LBB_402_39
.LBB_402_38:
    mov r10, 8
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_39:
    mov r13, rbx
    add r13, 24
    mov r10, qword ptr [r13]
    mov qword ptr [rbp - 96], r10
    mov r13, rbx
    add r13, 8
    mov r14, qword ptr [r13]
    mov r13, rbx
    add r13, 16
    mov r13, qword ptr [r13]
    mov r13, r14
    sub r13, r13
    mov r10, qword ptr [rbp - 96]
    cmp r10, r13
    setg al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_41
    jmp .LBB_402_42
.LBB_402_40:
    jmp .LBB_402_39
.LBB_402_41:
    mov r10, 9
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_42:
    mov r13, rbx
    add r13, 72
    mov r13, qword ptr [r13]
    cmp r13, 8
    setl al
    movzx r13, al
    mov r10, 1
    mov qword ptr [rbp - 328], r10
    cmp r13, 0
    jne .LBB_402_83
    jmp .LBB_402_44
.LBB_402_43:
    jmp .LBB_402_42
.LBB_402_44:
    mov r13, rbx
    add r13, 72
    mov r10, qword ptr [r13]
    mov qword ptr [rbp - 248], r10
    mov r13, rbx
    add r13, 72
    mov r13, qword ptr [r13]
    mov r14, 1
    sub r13, r14
    mov r14, qword ptr [rbp - 248]
    and r14, r13
    mov r13, 0
    cmp r14, r13
    setne al
    movzx r13, al
    mov qword ptr [rbp - 136], r13
    jmp .LBB_402_45
.LBB_402_45:
    mov r10, qword ptr [rbp - 136]
    cmp r10, 0
    jne .LBB_402_46
    jmp .LBB_402_47
.LBB_402_46:
    mov r10, 11
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_47:
    mov r13, rbx
    add r13, 0
    mov r13, qword ptr [r13]
    mov qword ptr [rbp - 88], r13
    mov r13, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, r13
    setl al
    movzx r13, al
    mov r10, 1
    mov qword ptr [rbp - 376], r10
    cmp r13, 0
    jne .LBB_402_84
    jmp .LBB_402_49
.LBB_402_48:
    jmp .LBB_402_47
.LBB_402_49:
    mov r13, rbx
    add r13, 16
    mov r14, qword ptr [r13]
    mov r13, 9223372036854775807
    mov r11, qword ptr [rbp - 88]
    sub r13, r11
    cmp r14, r13
    setg al
    movzx r13, al
    mov qword ptr [rbp - 144], r13
    jmp .LBB_402_50
.LBB_402_50:
    mov r10, qword ptr [rbp - 144]
    cmp r10, 0
    jne .LBB_402_51
    jmp .LBB_402_52
.LBB_402_51:
    mov r10, 12
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_52:
    mov r13, rbx
    add r13, 16
    mov r13, qword ptr [r13]
    mov r13, qword ptr [rbp - 88]
    add r13, r13
    mov qword ptr [rbp - 264], r13
    mov r13, rbx
    add r13, 24
    mov r14, qword ptr [r13]
    mov r13, 9223372036854775807
    mov r11, qword ptr [rbp - 264]
    sub r13, r11
    cmp r14, r13
    setg al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_54
    jmp .LBB_402_55
.LBB_402_53:
    jmp .LBB_402_52
.LBB_402_54:
    mov r10, 12
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_55:
    mov r13, rbx
    add r13, 72
    mov r13, qword ptr [r13]
    mov rax, qword ptr [rbp - 88]
    cqo
    mov rcx, r13
    idiv rcx
    mov r13, rdx
    mov r14, rbx
    add r14, 16
    mov r10, qword ptr [r14]
    mov qword ptr [rbp - 256], r10
    mov r14, rbx
    add r14, 72
    mov r14, qword ptr [r14]
    mov rax, qword ptr [rbp - 256]
    cqo
    mov rcx, r14
    idiv rcx
    mov r14, rdx
    mov r14, r13
    add r14, r14
    mov r13, rbx
    add r13, 72
    mov r13, qword ptr [r13]
    mov rax, r14
    cqo
    mov rcx, r13
    idiv rcx
    mov r14, rdx
    mov r13, 0
    cmp r14, r13
    setne al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_57
    jmp .LBB_402_58
.LBB_402_56:
    jmp .LBB_402_55
.LBB_402_57:
    mov r10, 11
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_58:
    mov r13, rbx
    add r13, 56
    mov r13, qword ptr [r13]
    mov r12, 0
    mov rdi, r13
    call q80RequiredRowBytes
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_402_60
    jmp .LBB_402_61
.LBB_402_59:
    jmp .LBB_402_58
.LBB_402_60:
    mov qword ptr [rbp - 104], r13
    mov r13, 0
    mov r10, qword ptr [rbp - 104]
    cmp r10, r13
    sete al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_62
    jmp .LBB_402_63
.LBB_402_61:
    mov qword ptr [rbp - 360], r14
    jmp .LBB_402_2
.LBB_402_62:
    mov r10, 12
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_63:
    mov r13, rbx
    add r13, 64
    mov r13, qword ptr [r13]
    mov r11, qword ptr [rbp - 104]
    cmp r13, r11
    setl al
    movzx r13, al
    mov r10, 1
    mov qword ptr [rbp - 320], r10
    cmp r13, 0
    jne .LBB_402_85
    jmp .LBB_402_65
.LBB_402_64:
    jmp .LBB_402_63
.LBB_402_65:
    mov r13, rbx
    add r13, 64
    mov r13, qword ptr [r13]
    mov rax, r13
    cqo
    mov rcx, 40
    idiv rcx
    mov r14, rdx
    mov r13, 0
    cmp r14, r13
    setne al
    movzx r13, al
    mov qword ptr [rbp - 120], r13
    jmp .LBB_402_66
.LBB_402_66:
    mov r10, qword ptr [rbp - 120]
    cmp r10, 0
    jne .LBB_402_67
    jmp .LBB_402_68
.LBB_402_67:
    mov r10, 10
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_68:
    mov r13, rbx
    add r13, 24
    mov r13, qword ptr [r13]
    mov r10, qword ptr [rbp - 104]
    cmp r10, r13
    setg al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_70
    jmp .LBB_402_71
.LBB_402_69:
    jmp .LBB_402_68
.LBB_402_70:
    mov r10, 9
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_71:
    mov r13, rbx
    add r13, 48
    mov r14, qword ptr [r13]
    mov r13, 1
    cmp r14, r13
    setg al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_73
    jmp .LBB_402_74
.LBB_402_72:
    jmp .LBB_402_71
.LBB_402_73:
    mov r13, rbx
    add r13, 48
    mov r13, qword ptr [r13]
    mov r14, 1
    sub r13, r14
    mov qword ptr [rbp - 112], r13
    mov r13, rbx
    add r13, 24
    mov r13, qword ptr [r13]
    mov r14, r13
    mov r11, qword ptr [rbp - 104]
    sub r14, r11
    mov r13, rbx
    add r13, 64
    mov r13, qword ptr [r13]
    mov rax, r14
    cqo
    mov rcx, r13
    idiv rcx
    mov r13, rax
    mov r10, qword ptr [rbp - 112]
    cmp r10, r13
    setg al
    movzx r13, al
    cmp r13, 0
    jne .LBB_402_75
    jmp .LBB_402_76
.LBB_402_74:
    mov r10, 0
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_75:
    mov r10, 9
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_76:
    jmp .LBB_402_74
.LBB_402_77:
    jmp .LBB_402_76
.LBB_402_78:
    mov qword ptr [rbp - 128], r13
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 232], r10
    mov r10, qword ptr [rbp - 304]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 296]
    mov qword ptr [rbp - 216], r10
    mov r10, qword ptr [rbp - 288]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 200], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 192], r10
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 184], r10
    jmp .LBB_402_1
.LBB_402_79:
    mov r10, qword ptr [rbp - 368]
    mov qword ptr [rbp - 176], r10
    jmp .LBB_402_25
.LBB_402_80:
    mov r10, qword ptr [rbp - 352]
    mov qword ptr [rbp - 168], r10
    jmp .LBB_402_27
.LBB_402_81:
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rbp - 160], r10
    jmp .LBB_402_32
.LBB_402_82:
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 152], r10
    jmp .LBB_402_37
.LBB_402_83:
    mov r10, qword ptr [rbp - 328]
    mov qword ptr [rbp - 136], r10
    jmp .LBB_402_45
.LBB_402_84:
    mov r10, qword ptr [rbp - 376]
    mov qword ptr [rbp - 144], r10
    jmp .LBB_402_50
.LBB_402_85:
    mov r10, qword ptr [rbp - 320]
    mov qword ptr [rbp - 120], r10
    jmp .LBB_402_66
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80ValidateView, .-q80ValidateView

.globl q80CreateView
.type q80CreateView, @function
.p2align 4
q80CreateView:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 224
    add r11, rax
    cmp rsp, r11
    ja .LBB_403_9999
    call __vir_stack_overflow
.LBB_403_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 192
.LBB_403_0:
    mov qword ptr [rbp - 128], rdi
    mov qword ptr [rbp - 120], rsi
    mov qword ptr [rbp - 112], rdx
    mov r14, rcx
    mov qword ptr [rbp - 184], r8
    mov qword ptr [rbp - 176], r9
    mov r10, qword ptr [rbp + 16]
    mov qword ptr [rbp - 168], r10
    mov r10, qword ptr [rbp + 24]
    mov qword ptr [rbp - 160], r10
    mov r10, qword ptr [rbp + 32]
    mov qword ptr [rbp - 152], r10
    mov r10, qword ptr [rbp + 40]
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp + 48]
    mov qword ptr [rbp - 136], r10
    mov r13, qword ptr [rbp + 56]
    mov rbx, 0
    mov rbx, 0
    mov rdi, 112
    call rt_alloc
    mov rbx, rax
    mov rdi, rbx
    mov rsi, 0
    mov rdx, qword ptr [rbp - 128]
    mov rdi, rbx
    mov rsi, 8
    mov rdx, qword ptr [rbp - 120]
    mov rdi, rbx
    mov rsi, 16
    mov rdx, qword ptr [rbp - 112]
    mov rdi, rbx
    mov rsi, 24
    mov rdx, r14
    mov rdi, rbx
    mov rsi, 32
    mov rdx, 80
    mov r14, 2
    mov rdi, rbx
    mov rsi, 40
    mov rdx, r14
    mov rdi, rbx
    mov rsi, 48
    mov rdx, qword ptr [rbp - 184]
    mov rdi, rbx
    mov rsi, 56
    mov rdx, qword ptr [rbp - 176]
    mov rdi, rbx
    mov rsi, 64
    mov rdx, qword ptr [rbp - 168]
    mov rdi, rbx
    mov rsi, 72
    mov rdx, qword ptr [rbp - 160]
    mov rdi, rbx
    mov rsi, 80
    mov rdx, qword ptr [rbp - 152]
    mov rdi, rbx
    mov rsi, 88
    mov rdx, qword ptr [rbp - 144]
    mov rdi, rbx
    mov rsi, 96
    mov rdx, qword ptr [rbp - 136]
    mov rdi, rbx
    mov rsi, 104
    mov rdx, r13
    mov qword ptr [rbp - 104], rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 104]
    call q80ValidateView
    mov r13, rax
    mov qword ptr [rbp - 96], r12
    mov r10, qword ptr [rbp - 96]
    cmp r10, 0
    je .LBB_403_3
    jmp .LBB_403_4
.LBB_403_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 88]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_403_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_403_3:
    cmp r13, 0
    setne al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_403_5
    jmp .LBB_403_6
.LBB_403_4:
    mov r14, qword ptr [rbp - 96]
    jmp .LBB_403_2
.LBB_403_5:
    mov r14, r13
    mov rdi, r14
    mov rsi, r15
    mov rdx, qword ptr [r15]
    call rt_promote_graph
    jmp .LBB_403_2
.LBB_403_6:
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 88], r10
    jmp .LBB_403_1
.LBB_403_7:
    jmp .LBB_403_6
.LBB_403_8:
    jmp .LBB_403_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80CreateView, .-q80CreateView

.globl q80BlockAddress
.type q80BlockAddress, @function
.p2align 4
q80BlockAddress:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_404_9999
    call __vir_stack_overflow
.LBB_404_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_404_0:
    mov r14, rsi
    mov rbx, rdx
    mov r13, 0
    mov r13, 0
    mov r13, rdi
    add r13, 0
    mov r13, qword ptr [r13]
    mov rsi, r13
    mov r13, rdi
    add r13, 16
    mov r13, qword ptr [r13]
    mov r13, rsi
    add r13, r13
    add rdi, 64
    mov rdi, qword ptr [rdi]
    imul r14, rdi
    add r13, r14
    mov r11, 40
    imul rbx, r11
    mov rbx, r13
    add rbx, rbx
    jmp .LBB_404_1
.LBB_404_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_404_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_404_3:
    jmp .LBB_404_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80BlockAddress, .-q80BlockAddress

.globl q80SignedByte
.type q80SignedByte, @function
.p2align 4
q80SignedByte:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 32
    add r11, rax
    cmp rsp, r11
    ja .LBB_405_9999
    call __vir_stack_overflow
.LBB_405_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
.LBB_405_0:
    mov r14, rdi
    mov r13, rsi
    mov rbx, 0
    mov rbx, 0
    mov rbx, 8
    add rbx, r13
    mov rdi, r14
    mov rsi, rbx
    mov rbx, rax
    mov r13, 127
    cmp rbx, r13
    setg al
    movzx r13, al
    cmp r13, 0
    jne .LBB_405_3
    mov r14, rbx
    jmp .LBB_405_4
.LBB_405_1:
    mov r12, 0
    mov rax, r13
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_405_2:
    mov r12, rdi
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_405_3:
    mov rdi, 256
    sub rbx, rdi
    mov r14, rbx
    jmp .LBB_405_4
.LBB_405_4:
    mov r13, r14
    jmp .LBB_405_1
.LBB_405_5:
    jmp .LBB_405_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80SignedByte, .-q80SignedByte

.globl q80ValidateKernelBuffers
.type q80ValidateKernelBuffers, @function
.p2align 4
q80ValidateKernelBuffers:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 176
    add r11, rax
    cmp rsp, r11
    ja .LBB_406_9999
    call __vir_stack_overflow
.LBB_406_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 144
.LBB_406_0:
    mov r13, rdi
    mov qword ptr [rbp - 88], rsi
    mov qword ptr [rbp - 104], rdx
    mov qword ptr [rbp - 96], rcx
    mov rbx, r8
    mov r14, 0
    mov r14, 0
    mov r12, 0
    mov rdi, r13
    call q80ValidateView
    mov r14, rax
    mov qword ptr [rbp - 136], r12
    mov r10, qword ptr [rbp - 136]
    cmp r10, 0
    je .LBB_406_3
    jmp .LBB_406_4
.LBB_406_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 112]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_406_2:
    mov r12, qword ptr [rbp - 120]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_406_3:
    cmp r14, 0
    setne al
    movzx r10, al
    mov qword ptr [rbp - 128], r10
    mov r10, qword ptr [rbp - 128]
    cmp r10, 0
    jne .LBB_406_5
    jmp .LBB_406_6
.LBB_406_4:
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 120], r10
    jmp .LBB_406_2
.LBB_406_5:
    mov qword ptr [rbp - 112], r14
    jmp .LBB_406_1
.LBB_406_6:
    mov r14, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_406_8
    jmp .LBB_406_9
.LBB_406_7:
    jmp .LBB_406_6
.LBB_406_8:
    mov r10, 13
    mov qword ptr [rbp - 112], r10
    jmp .LBB_406_1
.LBB_406_9:
    mov r14, 0
    mov r10, qword ptr [rbp - 96]
    cmp r10, r14
    sete al
    movzx r14, al
    cmp r14, 0
    jne .LBB_406_11
    jmp .LBB_406_12
.LBB_406_10:
    jmp .LBB_406_9
.LBB_406_11:
    mov r10, 14
    mov qword ptr [rbp - 112], r10
    jmp .LBB_406_1
.LBB_406_12:
    mov r14, r13
    add r14, 56
    mov r14, qword ptr [r14]
    mov r10, qword ptr [rbp - 104]
    cmp r10, r14
    setl al
    movzx r14, al
    cmp r14, 0
    jne .LBB_406_14
    jmp .LBB_406_15
.LBB_406_13:
    jmp .LBB_406_12
.LBB_406_14:
    mov r10, 15
    mov qword ptr [rbp - 112], r10
    jmp .LBB_406_1
.LBB_406_15:
    mov r14, r13
    add r14, 48
    mov r14, qword ptr [r14]
    cmp rbx, r14
    setl al
    movzx r14, al
    cmp r14, 0
    jne .LBB_406_17
    jmp .LBB_406_18
.LBB_406_16:
    jmp .LBB_406_15
.LBB_406_17:
    mov r10, 16
    mov qword ptr [rbp - 112], r10
    jmp .LBB_406_1
.LBB_406_18:
    mov r10, 0
    mov qword ptr [rbp - 112], r10
    jmp .LBB_406_1
.LBB_406_19:
    jmp .LBB_406_18
.LBB_406_20:
    mov qword ptr [rbp - 112], rbx
    jmp .LBB_406_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80ValidateKernelBuffers, .-q80ValidateKernelBuffers

.globl q80GemvScalar
.type q80GemvScalar, @function
.p2align 4
q80GemvScalar:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 416
    add r11, rax
    cmp rsp, r11
    ja .LBB_407_9999
    call __vir_stack_overflow
.LBB_407_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 384
.LBB_407_0:
    mov r13, rdi
    mov qword ptr [rbp - 288], rsi
    mov r14, rdx
    mov qword ptr [rbp - 112], rcx
    mov rbx, r8
    mov r10, 0
    mov qword ptr [rbp - 368], r10
    mov r10, 0
    mov qword ptr [rbp - 360], r10
    mov r12, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 288]
    mov rdx, r14
    mov rcx, qword ptr [rbp - 112]
    mov r8, rbx
    call q80ValidateKernelBuffers
    mov rbx, rax
    mov qword ptr [rbp - 256], r12
    mov r10, qword ptr [rbp - 256]
    cmp r10, 0
    je .LBB_407_3
    jmp .LBB_407_4
.LBB_407_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 368]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_407_2:
    mov r12, qword ptr [rbp - 248]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_407_3:
    cmp rbx, 0
    setne al
    movzx r14, al
    cmp r14, 0
    jne .LBB_407_5
    jmp .LBB_407_6
.LBB_407_4:
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 248], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_407_2
.LBB_407_5:
    mov qword ptr [rbp - 248], rbx
    mov rdi, qword ptr [rbp - 248]
    mov rsi, r15
    mov rdx, qword ptr [r15]
    call rt_promote_graph
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_407_2
.LBB_407_6:
    mov rbx, r13
    add rbx, 56
    mov rbx, qword ptr [rbx]
    mov rax, rbx
    cqo
    mov rcx, 32
    idiv rcx
    mov rbx, rax
    mov qword ptr [rbp - 136], rbx
    mov rbx, 0
    mov qword ptr [rbp - 96], rbx
    mov r10, qword ptr [rbp - 184]
    mov qword ptr [rbp - 280], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 272], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 216], r10
    jmp .LBB_407_8
.LBB_407_7:
    jmp .LBB_407_6
.LBB_407_8:
    mov rbx, r13
    add rbx, 48
    mov rbx, qword ptr [rbx]
    mov r10, qword ptr [rbp - 96]
    cmp r10, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_407_10
    jmp .LBB_407_9
.LBB_407_9:
    mov rbx, 0
    mov r14, 0
    mov qword ptr [rbp - 88], r14
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_407_11
.LBB_407_10:
    jmp .LBB_407_1
.LBB_407_11:
    mov r10, qword ptr [rbp - 88]
    mov r11, qword ptr [rbp - 136]
    cmp r10, r11
    setl al
    movzx r14, al
    cmp r14, 0
    je .LBB_407_13
    jmp .LBB_407_12
.LBB_407_12:
    mov r12, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 96]
    mov rdx, qword ptr [rbp - 88]
    call q80BlockAddress
    mov qword ptr [rbp - 192], rax
    mov qword ptr [rbp - 232], r12
    mov r10, qword ptr [rbp - 232]
    cmp r10, 0
    je .LBB_407_14
    jmp .LBB_407_15
.LBB_407_13:
    mov r14, qword ptr [rbp - 96]
    mov r11, 8
    imul r14, r11
    mov r14, qword ptr [rbp - 112]
    add r14, r14
    mov qword ptr [r14], rbx
    mov r14, 1
    mov r14, qword ptr [rbp - 96]
    add r14, r14
    mov qword ptr [rbp - 96], r14
    mov qword ptr [rbp - 280], rbx
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 272], r10
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 224], r10
    mov r10, qword ptr [rbp - 200]
    mov qword ptr [rbp - 216], r10
    jmp .LBB_407_8
.LBB_407_14:
    mov r10, qword ptr [rbp - 192]
    mov qword ptr [rbp - 104], r10
    mov r14, 0
    mov r11, 8
    imul r14, r11
    mov r14, qword ptr [rbp - 104]
    add r14, r14
    mov r14, qword ptr [r14]
    mov qword ptr [rbp - 264], r14
    mov r14, qword ptr [rbp - 88]
    mov r11, 32
    imul r14, r11
    mov qword ptr [rbp - 152], r14
    mov r14, 0
    mov qword ptr [rbp - 120], r14
    mov r14, 0
    mov qword ptr [rbp - 128], r14
    jmp .LBB_407_16
.LBB_407_15:
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 248], r10
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 328], r10
    mov qword ptr [rbp - 320], rbx
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 208]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 200]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_407_2
.LBB_407_16:
    mov r10, qword ptr [rbp - 120]
    cmp r10, 32
    setl al
    movzx r14, al
    cmp r14, 0
    je .LBB_407_18
    jmp .LBB_407_17
.LBB_407_17:
    mov r12, 0
    mov rdi, qword ptr [rbp - 104]
    mov rsi, qword ptr [rbp - 120]
    call q80SignedByte
    mov qword ptr [rbp - 336], rax
    mov qword ptr [rbp - 240], r12
    mov r10, qword ptr [rbp - 240]
    cmp r10, 0
    je .LBB_407_19
    jmp .LBB_407_20
.LBB_407_18:
    mov r14, qword ptr [rbp - 128]
    mov r11, qword ptr [rbp - 264]
    imul r14, r11
    mov r14, rbx
    add r14, r14
    mov rbx, r14
    mov r14, 1
    mov r14, qword ptr [rbp - 88]
    add r14, r14
    mov qword ptr [rbp - 88], r14
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_407_11
.LBB_407_19:
    mov r10, qword ptr [rbp - 336]
    mov qword ptr [rbp - 352], r10
    mov r14, qword ptr [rbp - 152]
    mov r11, qword ptr [rbp - 120]
    add r14, r11
    mov r11, 8
    imul r14, r11
    mov r14, qword ptr [rbp - 288]
    add r14, r14
    mov r14, qword ptr [r14]
    mov qword ptr [rbp - 344], r14
    mov r14, qword ptr [rbp - 352]
    mov r11, qword ptr [rbp - 344]
    imul r14, r11
    mov r14, qword ptr [rbp - 128]
    add r14, r14
    mov qword ptr [rbp - 128], r14
    mov r14, 1
    mov r14, qword ptr [rbp - 120]
    add r14, r14
    mov qword ptr [rbp - 120], r14
    jmp .LBB_407_16
.LBB_407_20:
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 248], r10
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 328], r10
    mov qword ptr [rbp - 320], rbx
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 312], r10
    mov r10, qword ptr [rbp - 120]
    mov qword ptr [rbp - 304], r10
    mov r10, qword ptr [rbp - 128]
    mov qword ptr [rbp - 296], r10
    jmp .LBB_407_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80GemvScalar, .-q80GemvScalar

.globl q80GemvSimd
.type q80GemvSimd, @function
.p2align 4
q80GemvSimd:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 496
    add r11, rax
    cmp rsp, r11
    ja .LBB_408_9999
    call __vir_stack_overflow
.LBB_408_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 464
.LBB_408_0:
    mov r13, rdi
    mov qword ptr [rbp - 288], rsi
    mov r14, rdx
    mov qword ptr [rbp - 120], rcx
    mov rbx, r8
    mov r10, 0
    mov qword ptr [rbp - 448], r10
    mov r10, 0
    mov qword ptr [rbp - 440], r10
    mov r12, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 288]
    mov rdx, r14
    mov rcx, qword ptr [rbp - 120]
    mov r8, rbx
    call q80ValidateKernelBuffers
    mov rbx, rax
    mov qword ptr [rbp - 312], r12
    mov r10, qword ptr [rbp - 312]
    cmp r10, 0
    je .LBB_408_3
    jmp .LBB_408_4
.LBB_408_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 448]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_408_2:
    mov r12, qword ptr [rbp - 296]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_408_3:
    cmp rbx, 0
    setne al
    movzx r14, al
    cmp r14, 0
    jne .LBB_408_5
    jmp .LBB_408_6
.LBB_408_4:
    mov r10, qword ptr [rbp - 312]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 336], r10
    jmp .LBB_408_2
.LBB_408_5:
    mov qword ptr [rbp - 296], rbx
    mov rdi, qword ptr [rbp - 296]
    mov rsi, r15
    mov rdx, qword ptr [r15]
    call rt_promote_graph
    mov r10, qword ptr [rbp - 136]
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 336], r10
    jmp .LBB_408_2
.LBB_408_6:
    mov rbx, r13
    add rbx, 56
    mov rbx, qword ptr [rbx]
    mov rax, rbx
    cqo
    mov rcx, 32
    idiv rcx
    mov rbx, rax
    mov qword ptr [rbp - 224], rbx
    mov rbx, 0
    mov qword ptr [rbp - 104], rbx
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 328], r10
    mov r10, qword ptr [rbp - 168]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 248], r10
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 232], r10
    jmp .LBB_408_8
.LBB_408_7:
    jmp .LBB_408_6
.LBB_408_8:
    mov rbx, r13
    add rbx, 48
    mov rbx, qword ptr [rbx]
    mov r10, qword ptr [rbp - 104]
    cmp r10, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_408_10
    jmp .LBB_408_9
.LBB_408_9:
    mov rbx, 0
    mov r14, 0
    mov qword ptr [rbp - 96], r14
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 280], r10
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 272], r10
    jmp .LBB_408_11
.LBB_408_10:
    jmp .LBB_408_1
.LBB_408_11:
    mov r10, qword ptr [rbp - 96]
    mov r11, qword ptr [rbp - 224]
    cmp r10, r11
    setl al
    movzx r14, al
    cmp r14, 0
    je .LBB_408_13
    jmp .LBB_408_12
.LBB_408_12:
    mov r12, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 104]
    mov rdx, qword ptr [rbp - 96]
    call q80BlockAddress
    mov qword ptr [rbp - 200], rax
    mov qword ptr [rbp - 264], r12
    mov r10, qword ptr [rbp - 264]
    cmp r10, 0
    je .LBB_408_14
    jmp .LBB_408_15
.LBB_408_13:
    mov r14, qword ptr [rbp - 104]
    mov r11, 8
    imul r14, r11
    mov r14, qword ptr [rbp - 120]
    add r14, r14
    mov qword ptr [r14], rbx
    mov r14, 1
    mov r14, qword ptr [rbp - 104]
    add r14, r14
    mov qword ptr [rbp - 104], r14
    mov qword ptr [rbp - 328], rbx
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 320], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 248], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 232], r10
    jmp .LBB_408_8
.LBB_408_14:
    mov r10, qword ptr [rbp - 200]
    mov qword ptr [rbp - 112], r10
    mov r14, 0
    mov r11, 8
    imul r14, r11
    mov r14, qword ptr [rbp - 112]
    add r14, r14
    mov r14, qword ptr [r14]
    mov qword ptr [rbp - 376], r14
    mov r14, qword ptr [rbp - 96]
    mov r11, 32
    imul r14, r11
    mov qword ptr [rbp - 128], r14
    mov r14, 0
    mov qword ptr [rbp - 88], r14
    mov rdi, 32
    call rt_alloc
    mov r14, rax
    mov rdi, r14
    mov rsi, 0
    mov rdx, 2
    mov rdi, r14
    mov rsi, 8
    mov rdx, 2
    mov r10, 0
    mov qword ptr [rbp - 192], r10
    mov rdi, 0
    mov rsi, qword ptr [rbp - 192]
    mov r10, 0
    mov qword ptr [rbp - 184], r10
    mov rdi, 1
    mov rsi, qword ptr [rbp - 184]
    mov qword ptr [rbp - 152], r14
    jmp .LBB_408_16
.LBB_408_15:
    mov r10, qword ptr [rbp - 264]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 368], r10
    mov qword ptr [rbp - 360], rbx
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 280]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 272]
    mov qword ptr [rbp - 336], r10
    jmp .LBB_408_2
.LBB_408_16:
    mov r10, qword ptr [rbp - 88]
    cmp r10, 32
    setl al
    movzx r14, al
    cmp r14, 0
    je .LBB_408_18
    jmp .LBB_408_17
.LBB_408_17:
    mov r12, 0
    mov rdi, qword ptr [rbp - 112]
    mov rsi, qword ptr [rbp - 88]
    call q80SignedByte
    mov qword ptr [rbp - 304], rax
    mov qword ptr [rbp - 240], r12
    mov r10, qword ptr [rbp - 240]
    cmp r10, 0
    je .LBB_408_19
    jmp .LBB_408_20
.LBB_408_18:
    mov r14, 0
    mov rdi, r14
    mov r10, 1
    mov qword ptr [rbp - 216], r10
    mov rdi, qword ptr [rbp - 216]
    mov r11, qword ptr [rbp - 208]
    add r14, r11
    mov r11, qword ptr [rbp - 376]
    imul r14, r11
    mov r14, rbx
    add r14, r14
    mov rbx, r14
    mov r14, 1
    mov r14, qword ptr [rbp - 96]
    add r14, r14
    mov qword ptr [rbp - 96], r14
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 280], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 272], r10
    jmp .LBB_408_11
.LBB_408_19:
    mov r14, qword ptr [rbp - 304]
    mov qword ptr [rbp - 384], r14
    mov r14, 1
    mov r14, qword ptr [rbp - 88]
    add r14, r14
    mov r12, 0
    mov rdi, qword ptr [rbp - 112]
    mov rsi, r14
    call q80SignedByte
    mov r14, rax
    mov qword ptr [rbp - 256], r12
    mov r10, qword ptr [rbp - 256]
    cmp r10, 0
    je .LBB_408_21
    jmp .LBB_408_22
.LBB_408_20:
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 368], r10
    mov qword ptr [rbp - 360], rbx
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 336], r10
    jmp .LBB_408_2
.LBB_408_21:
    mov qword ptr [rbp - 432], r14
    mov r14, qword ptr [rbp - 128]
    mov r11, qword ptr [rbp - 88]
    add r14, r11
    mov r11, 8
    imul r14, r11
    mov r14, qword ptr [rbp - 288]
    add r14, r14
    mov r14, qword ptr [r14]
    mov qword ptr [rbp - 424], r14
    mov r14, qword ptr [rbp - 128]
    mov r11, qword ptr [rbp - 88]
    add r14, r11
    mov r10, 1
    mov qword ptr [rbp - 400], r10
    mov r11, qword ptr [rbp - 400]
    add r14, r11
    mov r11, 8
    imul r14, r11
    mov r14, qword ptr [rbp - 288]
    add r14, r14
    mov r14, qword ptr [r14]
    mov qword ptr [rbp - 416], r14
    mov rdi, 32
    call rt_alloc
    mov r14, rax
    mov rdi, r14
    mov rsi, 0
    mov rdx, 2
    mov rdi, r14
    mov rsi, 8
    mov rdx, 2
    mov rdi, 0
    mov rsi, qword ptr [rbp - 384]
    mov rdi, 1
    mov rsi, qword ptr [rbp - 432]
    mov qword ptr [rbp - 408], r14
    mov rdi, 32
    call rt_alloc
    mov r14, rax
    mov rdi, r14
    mov rsi, 0
    mov rdx, 2
    mov rdi, r14
    mov rsi, 8
    mov rdx, 2
    mov rdi, 0
    mov rsi, qword ptr [rbp - 424]
    mov rdi, 1
    mov rsi, qword ptr [rbp - 416]
    mov rdi, 32
    call rt_alloc
    mov qword ptr [rbp - 392], rax
    mov rdi, qword ptr [rbp - 392]
    mov rsi, 0
    mov rdx, 2
    mov rdi, qword ptr [rbp - 392]
    mov rsi, 8
    mov rdx, 2
    mov rdi, 32
    call rt_alloc
    mov r14, rax
    mov rdi, r14
    mov rsi, 0
    mov rdx, 2
    mov rdi, r14
    mov rsi, 8
    mov rdx, 2
    mov qword ptr [rbp - 152], r14
    mov r14, 2
    mov r14, qword ptr [rbp - 88]
    add r14, r14
    mov qword ptr [rbp - 88], r14
    jmp .LBB_408_16
.LBB_408_22:
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 296], r10
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 368], r10
    mov qword ptr [rbp - 360], rbx
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 352], r10
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 336], r10
    jmp .LBB_408_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80GemvSimd, .-q80GemvSimd

.globl q80GemvNeon
.type q80GemvNeon, @function
.p2align 4
q80GemvNeon:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_409_9999
    call __vir_stack_overflow
.LBB_409_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_409_0:
    mov qword ptr [rbp - 104], rdi
    mov qword ptr [rbp - 96], rsi
    mov qword ptr [rbp - 88], rdx
    mov r14, rcx
    mov r13, r8
    mov rbx, 0
    mov r10, 0
    mov qword ptr [rbp - 112], r10
    mov r12, 0
    mov rdi, qword ptr [rbp - 104]
    mov rsi, qword ptr [rbp - 96]
    mov rdx, qword ptr [rbp - 88]
    mov rcx, r14
    mov r8, r13
    call q80GemvSimd
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_409_3
    jmp .LBB_409_4
.LBB_409_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_409_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_409_3:
    jmp .LBB_409_1
.LBB_409_4:
    mov r13, r14
    jmp .LBB_409_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80GemvNeon, .-q80GemvNeon

.globl q80Gemv
.type q80Gemv, @function
.p2align 4
q80Gemv:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 160
    add r11, rax
    cmp rsp, r11
    ja .LBB_410_9999
    call __vir_stack_overflow
.LBB_410_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 128
.LBB_410_0:
    mov qword ptr [rbp - 104], rdi
    mov qword ptr [rbp - 96], rsi
    mov qword ptr [rbp - 88], rdx
    mov r14, rcx
    mov r13, r8
    mov rbx, 0
    mov r10, 0
    mov qword ptr [rbp - 112], r10
    mov r12, 0
    mov rdi, qword ptr [rbp - 104]
    mov rsi, qword ptr [rbp - 96]
    mov rdx, qword ptr [rbp - 88]
    mov rcx, r14
    mov r8, r13
    call q80GemvSimd
    mov r13, rax
    mov r14, r12
    cmp r14, 0
    je .LBB_410_3
    jmp .LBB_410_4
.LBB_410_1:
    mov r12, 0
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_410_2:
    mov r12, r13
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_410_3:
    jmp .LBB_410_1
.LBB_410_4:
    mov r13, r14
    jmp .LBB_410_2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80Gemv, .-q80Gemv

.globl q80Gemm
.type q80Gemm, @function
.p2align 4
q80Gemm:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 304
    add r11, rax
    cmp rsp, r11
    ja .LBB_411_9999
    call __vir_stack_overflow
.LBB_411_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 272
.LBB_411_0:
    mov r13, rdi
    mov qword ptr [rbp - 128], rsi
    mov qword ptr [rbp - 88], rdx
    mov qword ptr [rbp - 112], rcx
    mov qword ptr [rbp - 120], r8
    mov qword ptr [rbp - 104], r9
    mov r10, 0
    mov qword ptr [rbp - 256], r10
    mov rbx, 0
    mov r12, 0
    mov rdi, r13
    call q80ValidateView
    mov rbx, rax
    mov qword ptr [rbp - 240], r12
    mov r10, qword ptr [rbp - 240]
    cmp r10, 0
    je .LBB_411_3
    jmp .LBB_411_4
.LBB_411_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 256]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_411_2:
    mov r12, qword ptr [rbp - 96]
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_411_3:
    cmp rbx, 0
    setne al
    movzx r10, al
    mov qword ptr [rbp - 168], r10
    mov r10, qword ptr [rbp - 168]
    cmp r10, 0
    jne .LBB_411_5
    jmp .LBB_411_6
.LBB_411_4:
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 96], r10
    mov qword ptr [rbp - 208], r14
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_411_2
.LBB_411_5:
    mov qword ptr [rbp - 96], rbx
    mov rdi, qword ptr [rbp - 96]
    mov rsi, r15
    mov rdx, qword ptr [r15]
    call rt_promote_graph
    mov qword ptr [rbp - 208], r14
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_411_2
.LBB_411_6:
    mov rbx, 0
    mov r10, qword ptr [rbp - 128]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_411_8
    jmp .LBB_411_9
.LBB_411_7:
    jmp .LBB_411_6
.LBB_411_8:
    mov r10, 13
    mov qword ptr [rbp - 96], r10
    mov rdi, qword ptr [rbp - 96]
    mov rsi, r15
    mov rdx, qword ptr [r15]
    call rt_promote_graph
    mov qword ptr [rbp - 208], r14
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_411_2
.LBB_411_9:
    mov rbx, 0
    mov r10, qword ptr [rbp - 120]
    cmp r10, rbx
    sete al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_411_11
    jmp .LBB_411_12
.LBB_411_10:
    jmp .LBB_411_9
.LBB_411_11:
    mov r10, 14
    mov qword ptr [rbp - 96], r10
    mov rdi, qword ptr [rbp - 96]
    mov rsi, r15
    mov rdx, qword ptr [r15]
    call rt_promote_graph
    mov qword ptr [rbp - 208], r14
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_411_2
.LBB_411_12:
    mov rbx, 0
    mov r10, qword ptr [rbp - 88]
    cmp r10, rbx
    setle al
    movzx rbx, al
    mov r10, 1
    mov qword ptr [rbp - 248], r10
    cmp rbx, 0
    jne .LBB_411_27
    jmp .LBB_411_14
.LBB_411_13:
    jmp .LBB_411_12
.LBB_411_14:
    mov rbx, r13
    add rbx, 56
    mov rbx, qword ptr [rbx]
    mov r10, qword ptr [rbp - 112]
    cmp r10, rbx
    setl al
    movzx rbx, al
    mov qword ptr [rbp - 224], rbx
    jmp .LBB_411_15
.LBB_411_15:
    mov r10, qword ptr [rbp - 224]
    cmp r10, 0
    jne .LBB_411_16
    jmp .LBB_411_17
.LBB_411_16:
    mov r10, 15
    mov qword ptr [rbp - 96], r10
    mov rdi, qword ptr [rbp - 96]
    mov rsi, r15
    mov rdx, qword ptr [r15]
    call rt_promote_graph
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_411_2
.LBB_411_17:
    mov rbx, r13
    add rbx, 48
    mov rbx, qword ptr [rbx]
    mov r10, qword ptr [rbp - 104]
    cmp r10, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    jne .LBB_411_19
    jmp .LBB_411_20
.LBB_411_18:
    jmp .LBB_411_17
.LBB_411_19:
    mov r10, 16
    mov qword ptr [rbp - 96], r10
    mov rdi, qword ptr [rbp - 96]
    mov rsi, r15
    mov rdx, qword ptr [r15]
    call rt_promote_graph
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 208], r10
    mov r10, qword ptr [rbp - 216]
    mov qword ptr [rbp - 200], r10
    jmp .LBB_411_2
.LBB_411_20:
    mov rbx, 0
    jmp .LBB_411_22
.LBB_411_21:
    jmp .LBB_411_20
.LBB_411_22:
    mov r11, qword ptr [rbp - 88]
    cmp rbx, r11
    setl al
    movzx r14, al
    cmp r14, 0
    je .LBB_411_24
    jmp .LBB_411_23
.LBB_411_23:
    mov r14, qword ptr [rbp - 128]
    mov r10, rbx
    mov r11, qword ptr [rbp - 112]
    imul r10, r11
    mov qword ptr [rbp - 192], r10
    mov r10, 8
    mov qword ptr [rbp - 160], r10
    mov r10, qword ptr [rbp - 192]
    mov r11, qword ptr [rbp - 160]
    imul r10, r11
    mov qword ptr [rbp - 152], r10
    mov r11, qword ptr [rbp - 152]
    add r14, r11
    mov qword ptr [rbp - 232], r14
    mov r14, qword ptr [rbp - 120]
    mov r10, rbx
    mov r11, qword ptr [rbp - 104]
    imul r10, r11
    mov qword ptr [rbp - 184], r10
    mov r10, 8
    mov qword ptr [rbp - 144], r10
    mov r10, qword ptr [rbp - 184]
    mov r11, qword ptr [rbp - 144]
    imul r10, r11
    mov qword ptr [rbp - 136], r10
    mov r11, qword ptr [rbp - 136]
    add r14, r11
    mov r12, 0
    mov rdi, r13
    mov rsi, qword ptr [rbp - 232]
    mov rdx, qword ptr [rbp - 112]
    mov rcx, r14
    mov r8, qword ptr [rbp - 104]
    call q80Gemv
    mov r14, rax
    mov qword ptr [rbp - 176], r12
    mov r10, qword ptr [rbp - 176]
    cmp r10, 0
    je .LBB_411_25
    jmp .LBB_411_26
.LBB_411_24:
    jmp .LBB_411_1
.LBB_411_25:
    mov r14, 1
    mov r14, rbx
    add r14, r14
    mov rbx, r14
    jmp .LBB_411_22
.LBB_411_26:
    mov r10, qword ptr [rbp - 176]
    mov qword ptr [rbp - 96], r10
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 208], r10
    mov qword ptr [rbp - 200], rbx
    jmp .LBB_411_2
.LBB_411_27:
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 224], r10
    jmp .LBB_411_15
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size q80Gemm, .-q80Gemm

.globl printOutput
.type printOutput, @function
.p2align 4
printOutput:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 144
    add r11, rax
    cmp rsp, r11
    ja .LBB_426_9999
    call __vir_stack_overflow
.LBB_426_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 112
.LBB_426_0:
    mov r13, rdi
    mov qword ptr [rbp - 88], rsi
    mov r10, 0
    mov qword ptr [rbp - 96], r10
    mov rbx, 0
    mov rbx, 0
    jmp .LBB_426_3
.LBB_426_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 96]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_426_2:
    mov r12, r14
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_426_3:
    mov r11, qword ptr [rbp - 88]
    cmp rbx, r11
    setl al
    movzx r14, al
    cmp r14, 0
    je .LBB_426_5
    jmp .LBB_426_4
.LBB_426_4:
    mov r14, rbx
    mov r11, 8
    imul r14, r11
    mov r14, r13
    add r14, r14
    mov r14, qword ptr [r14]
    mov r14, 1
    mov r14, rbx
    add r14, r14
    mov rbx, r14
    jmp .LBB_426_3
.LBB_426_5:
    jmp .LBB_426_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size printOutput, .-printOutput

.globl main
.type main, @function
.p2align 4
main:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 656
    add r11, rax
    cmp rsp, r11
    ja .LBB_427_9999
    call __vir_stack_overflow
.LBB_427_9999:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 624
.LBB_427_0:
    mov rbx, 0
    mov rbx, 0
    mov rbx, 80
    mov rdi, rbx
    call rt_alloc
    mov rbx, rax
    mov qword ptr [rbp - 592], rbx
    mov rbx, 8
    mov rdi, rbx
    call rt_alloc
    mov rbx, rax
    mov qword ptr [rbp - 600], rbx
    mov r13, 64
    mov rbx, 8
    mov rbx, r13
    imul rbx, rbx
    mov rdi, rbx
    call rt_alloc
    mov r14, rax
    mov r13, 4
    mov rbx, 8
    mov rbx, r13
    imul rbx, rbx
    mov rdi, rbx
    call rt_alloc
    mov rbx, rax
    mov qword ptr [rbp - 576], rbx
    mov r10, qword ptr [rbp - 600]
    mov qword ptr [rbp - 616], r10
    mov r13, 0
    mov rbx, 1
    mov rdi, qword ptr [rbp - 616]
    mov rsi, r13
    mov rdx, rbx
    mov rbx, 0
    mov r13, 4607182418800017408
    mov r11, 8
    imul rbx, r11
    mov rbx, qword ptr [rbp - 592]
    add rbx, rbx
    mov qword ptr [rbx], r13
    mov rbx, 5
    mov r13, 4611686018427387904
    mov r11, 8
    imul rbx, r11
    mov rbx, qword ptr [rbp - 592]
    add rbx, rbx
    mov qword ptr [rbx], r13
    mov r13, 0
    jmp .LBB_427_3
.LBB_427_1:
    mov r12, 0
    mov rax, qword ptr [rbp - 608]
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_427_2:
    mov r12, qword ptr [rbp - 568]
    ud2
.LBB_427_3:
    mov rbx, 32
    cmp r13, rbx
    setl al
    movzx rbx, al
    cmp rbx, 0
    je .LBB_427_5
    jmp .LBB_427_4
.LBB_427_4:
    mov r10, qword ptr [rbp - 592]
    mov qword ptr [rbp - 408], r10
    mov rbx, 8
    add rbx, r13
    mov r10, 1
    mov qword ptr [rbp - 216], r10
    mov rdi, qword ptr [rbp - 408]
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 216]
    mov r10, qword ptr [rbp - 592]
    mov qword ptr [rbp - 400], r10
    mov rbx, 48
    add rbx, r13
    mov r10, 255
    mov qword ptr [rbp - 208], r10
    mov rdi, qword ptr [rbp - 400]
    mov rsi, rbx
    mov rdx, qword ptr [rbp - 208]
    mov r10, 4607182418800017408
    mov qword ptr [rbp - 88], r10
    mov rbx, r13
    mov r11, 8
    imul rbx, r11
    mov rbx, r14
    add rbx, rbx
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbx], r10
    mov rbx, 32
    add rbx, r13
    mov r10, 4611686018427387904
    mov qword ptr [rbp - 96], r10
    mov r11, 8
    imul rbx, r11
    mov rbx, r14
    add rbx, rbx
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbx], r10
    mov rbx, 1
    mov rbx, r13
    add rbx, rbx
    mov r13, rbx
    jmp .LBB_427_3
.LBB_427_5:
    mov r10, qword ptr [rbp - 592]
    mov qword ptr [rbp - 552], r10
    mov r10, 80
    mov qword ptr [rbp - 544], r10
    mov r10, 0
    mov qword ptr [rbp - 536], r10
    mov r10, 80
    mov qword ptr [rbp - 528], r10
    mov r10, 2
    mov qword ptr [rbp - 520], r10
    mov r10, 32
    mov qword ptr [rbp - 512], r10
    mov r10, 40
    mov qword ptr [rbp - 464], r10
    mov r10, 8
    mov qword ptr [rbp - 392], r10
    mov r10, 1
    mov qword ptr [rbp - 344], r10
    mov r10, qword ptr [rbp - 600]
    mov qword ptr [rbp - 200], r10
    mov rbx, 1
    mov r12, 0
    mov rdi, qword ptr [rbp - 552]
    mov rsi, qword ptr [rbp - 544]
    mov rdx, qword ptr [rbp - 536]
    mov rcx, qword ptr [rbp - 528]
    mov r8, qword ptr [rbp - 520]
    mov r9, qword ptr [rbp - 512]
    sub rsp, 48
    mov r10, qword ptr [rbp - 464]
    mov qword ptr [rsp], r10
    mov r10, qword ptr [rbp - 392]
    mov qword ptr [rsp + 8], r10
    mov r10, qword ptr [rbp - 344]
    mov qword ptr [rsp + 16], r10
    mov r10, 0
    mov qword ptr [rsp + 24], r10
    mov r10, qword ptr [rbp - 200]
    mov qword ptr [rsp + 32], r10
    mov qword ptr [rsp + 40], rbx
    call q80CreateView
    add rsp, 48
    mov rbx, rax
    mov qword ptr [rbp - 256], r12
    mov r10, qword ptr [rbp - 256]
    cmp r10, 0
    je .LBB_427_6
    jmp .LBB_427_7
.LBB_427_6:
    mov qword ptr [rbp - 560], rbx
    mov r10, r14
    mov qword ptr [rbp - 456], r10
    mov r10, 32
    mov qword ptr [rbp - 384], r10
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 336], r10
    mov rbx, 2
    mov r12, 0
    mov rdi, qword ptr [rbp - 560]
    mov rsi, qword ptr [rbp - 456]
    mov rdx, qword ptr [rbp - 384]
    mov rcx, qword ptr [rbp - 336]
    mov r8, rbx
    call q80GemvScalar
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_427_8
    jmp .LBB_427_9
.LBB_427_7:
    mov r10, qword ptr [rbp - 256]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_427_2
.LBB_427_8:
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 328], r10
    mov r10, 2
    mov qword ptr [rbp - 192], r10
    mov r12, 0
    mov rdi, qword ptr [rbp - 328]
    mov rsi, qword ptr [rbp - 192]
    call printOutput
    mov qword ptr [rbp - 496], rax
    mov qword ptr [rbp - 248], r12
    mov r10, qword ptr [rbp - 248]
    cmp r10, 0
    je .LBB_427_10
    jmp .LBB_427_11
.LBB_427_9:
    mov qword ptr [rbp - 568], rbx
    jmp .LBB_427_2
.LBB_427_10:
    mov r10, r14
    mov qword ptr [rbp - 448], r10
    mov r10, 32
    mov qword ptr [rbp - 376], r10
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 320], r10
    mov rbx, 2
    mov r12, 0
    mov rdi, qword ptr [rbp - 560]
    mov rsi, qword ptr [rbp - 448]
    mov rdx, qword ptr [rbp - 376]
    mov rcx, qword ptr [rbp - 320]
    mov r8, rbx
    call q80GemvSimd
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_427_12
    jmp .LBB_427_13
.LBB_427_11:
    mov r10, qword ptr [rbp - 248]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_427_2
.LBB_427_12:
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 312], r10
    mov r10, 2
    mov qword ptr [rbp - 184], r10
    mov r12, 0
    mov rdi, qword ptr [rbp - 312]
    mov rsi, qword ptr [rbp - 184]
    call printOutput
    mov qword ptr [rbp - 488], rax
    mov qword ptr [rbp - 240], r12
    mov r10, qword ptr [rbp - 240]
    cmp r10, 0
    je .LBB_427_14
    jmp .LBB_427_15
.LBB_427_13:
    mov qword ptr [rbp - 568], rbx
    jmp .LBB_427_2
.LBB_427_14:
    mov r10, r14
    mov qword ptr [rbp - 440], r10
    mov r10, 32
    mov qword ptr [rbp - 368], r10
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 304], r10
    mov rbx, 2
    mov r12, 0
    mov rdi, qword ptr [rbp - 560]
    mov rsi, qword ptr [rbp - 440]
    mov rdx, qword ptr [rbp - 368]
    mov rcx, qword ptr [rbp - 304]
    mov r8, rbx
    call q80Gemv
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_427_16
    jmp .LBB_427_17
.LBB_427_15:
    mov r10, qword ptr [rbp - 240]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_427_2
.LBB_427_16:
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 296], r10
    mov r10, 2
    mov qword ptr [rbp - 176], r10
    mov r12, 0
    mov rdi, qword ptr [rbp - 296]
    mov rsi, qword ptr [rbp - 176]
    call printOutput
    mov qword ptr [rbp - 480], rax
    mov qword ptr [rbp - 232], r12
    mov r10, qword ptr [rbp - 232]
    cmp r10, 0
    je .LBB_427_18
    jmp .LBB_427_19
.LBB_427_17:
    mov qword ptr [rbp - 568], rbx
    jmp .LBB_427_2
.LBB_427_18:
    mov r10, r14
    mov qword ptr [rbp - 504], r10
    mov r10, 2
    mov qword ptr [rbp - 432], r10
    mov r10, 32
    mov qword ptr [rbp - 360], r10
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 288], r10
    mov rbx, 2
    mov r12, 0
    mov rdi, qword ptr [rbp - 560]
    mov rsi, qword ptr [rbp - 504]
    mov rdx, qword ptr [rbp - 432]
    mov rcx, qword ptr [rbp - 360]
    mov r8, qword ptr [rbp - 288]
    mov r9, rbx
    call q80Gemm
    mov rbx, rax
    mov rbx, r12
    cmp rbx, 0
    je .LBB_427_20
    jmp .LBB_427_21
.LBB_427_19:
    mov r10, qword ptr [rbp - 232]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_427_2
.LBB_427_20:
    mov r10, qword ptr [rbp - 576]
    mov qword ptr [rbp - 280], r10
    mov r10, 4
    mov qword ptr [rbp - 168], r10
    mov r12, 0
    mov rdi, qword ptr [rbp - 280]
    mov rsi, qword ptr [rbp - 168]
    call printOutput
    mov qword ptr [rbp - 472], rax
    mov qword ptr [rbp - 224], r12
    mov r10, qword ptr [rbp - 224]
    cmp r10, 0
    je .LBB_427_22
    jmp .LBB_427_23
.LBB_427_21:
    mov qword ptr [rbp - 568], rbx
    jmp .LBB_427_2
.LBB_427_22:
    mov r10, qword ptr [rbp - 600]
    mov qword ptr [rbp - 352], r10
    mov r10, 0
    mov qword ptr [rbp - 272], r10
    mov rbx, 2
    mov rdi, qword ptr [rbp - 352]
    mov rsi, qword ptr [rbp - 272]
    mov rdx, rbx
    mov r12, 0
    mov rdi, qword ptr [rbp - 560]
    call q80ValidateView
    mov rbx, rax
    mov qword ptr [rbp - 584], r12
    mov r10, qword ptr [rbp - 584]
    cmp r10, 0
    je .LBB_427_24
    jmp .LBB_427_25
.LBB_427_23:
    mov r10, qword ptr [rbp - 224]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_427_2
.LBB_427_24:
    mov rdi, rbx
    call rt_print_int
    mov rdi, 32
    call rt_alloc
    mov rbx, rax
    mov rdi, rbx
    mov rsi, 0
    mov rdx, 4
    mov rdi, rbx
    mov rsi, 8
    mov rdx, 4
    mov r10, 4607182418800017408
    mov qword ptr [rbp - 160], r10
    mov rdi, 0
    mov rsi, qword ptr [rbp - 160]
    mov r10, 4611686018427387904
    mov qword ptr [rbp - 152], r10
    mov rdi, 1
    mov rsi, qword ptr [rbp - 152]
    mov r10, 4613937818241073152
    mov qword ptr [rbp - 144], r10
    mov rdi, 2
    mov rsi, qword ptr [rbp - 144]
    mov r10, 4616189618054758400
    mov qword ptr [rbp - 136], r10
    mov rdi, 3
    mov rsi, qword ptr [rbp - 136]
    mov qword ptr [rbp - 424], rbx
    mov rdi, 32
    call rt_alloc
    mov rbx, rax
    mov rdi, rbx
    mov rsi, 0
    mov rdx, 2
    mov rdi, rbx
    mov rsi, 8
    mov rdx, 2
    mov r10, 4607182418800017408
    mov qword ptr [rbp - 128], r10
    mov rdi, 0
    mov rsi, qword ptr [rbp - 128]
    mov r10, 4607182418800017408
    mov qword ptr [rbp - 120], r10
    mov rdi, 1
    mov rsi, qword ptr [rbp - 120]
    mov qword ptr [rbp - 264], rbx
    mov rdi, 8
    mov qword ptr [rbp - 416], rbx
    mov rbx, 0
    mov r10, 0
    mov qword ptr [rbp - 112], r10
    mov r11, qword ptr [rbp - 112]
    add rbx, r11
    mov rdi, rbx
    mov rbx, 1
    mov r10, 0
    mov qword ptr [rbp - 104], r10
    mov r11, qword ptr [rbp - 104]
    add rbx, r11
    mov rdi, rbx
    mov rdi, qword ptr [rbp - 576]
    call vir_free
    mov rbx, rax
    mov rdi, r14
    call vir_free
    mov rbx, rax
    mov rdi, qword ptr [rbp - 600]
    call vir_free
    mov rbx, rax
    mov rdi, qword ptr [rbp - 592]
    call vir_free
    mov rbx, rax
    mov rbx, 0
    mov qword ptr [rbp - 608], rbx
    jmp .LBB_427_1
.LBB_427_25:
    mov r10, qword ptr [rbp - 584]
    mov qword ptr [rbp - 568], r10
    jmp .LBB_427_2
.LBB_427_26:
    jmp .LBB_427_1
    mov rax, 0
    mov rsp, rbp
    sub rsp, 32
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size main, .-main

// ── Runtime Stubs ──
.globl rt_exit
.type rt_exit, @function
.p2align 4
rt_exit:
    mov eax, 60
    syscall
    ret
.size rt_exit, .-rt_exit

.globl rt_print_int
.type rt_print_int, @function
.p2align 4
rt_print_int:
    push rbp
    mov rbp, rsp
    sub rsp, 128
    mov [rsp+0], rsi
    mov [rsp+8], rdx
    mov [rsp+16], rcx
    mov [rsp+24], r8
    mov [rsp+32], r9
    mov [rsp+40], r10
    mov byte ptr [rsp+127], 10
    cmp rdi, 0
    jne .L_p_nz
    mov byte ptr [rsp+126], 48
    mov eax, 1
    mov edi, 1
    lea rsi, [rsp+126]
    mov edx, 2
    syscall
    jmp .L_p_done
.L_p_nz:
    mov rax, rdi
    xor r8d, r8d
    test rax, rax
    jns .L_p_loop
    inc r8d
    neg rax
.L_p_loop:
    lea rsi, [rsp+127]
    mov rcx, 10
.L_p_div:
    dec rsi
    xor edx, edx
    div rcx
    add dl, 48
    mov [rsi], dl
    test rax, rax
    jnz .L_p_div
    test r8d, r8d
    jz .L_p_wr
    dec rsi
    mov byte ptr [rsi], 45
.L_p_wr:
    lea rdx, [rsp+128]
    sub rdx, rsi
    mov eax, 1
    mov edi, 1
    syscall
.L_p_done:
    mov rsi, [rsp+0]
    mov rdx, [rsp+8]
    mov rcx, [rsp+16]
    mov r8, [rsp+24]
    mov r9, [rsp+32]
    mov r10, [rsp+40]
    mov rsp, rbp
    pop rbp
    ret
.size rt_print_int, .-rt_print_int

.globl rt_print_str
.type rt_print_str, @function
.p2align 4
rt_print_str:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    mov [rsp+0], rsi
    mov [rsp+8], rdx
    mov rsi, rdi
    xor edx, edx
.L_ps_1:
    cmp byte ptr [rsi+rdx], 0
    je .L_ps_2
    inc rdx
    jmp .L_ps_1
.L_ps_2:
    mov eax, 1
    mov edi, 1
    syscall
    mov byte ptr [rsp+16], 10
    mov eax, 1
    mov edi, 1
    lea rsi, [rsp+16]
    mov edx, 1
    syscall
    mov rsi, [rsp+0]
    mov rdx, [rsp+8]
    mov rsp, rbp
    pop rbp
    ret
.size rt_print_str, .-rt_print_str
.globl rt_str_eq
.type rt_str_eq, @function
.p2align 4
rt_str_eq:
.L_xseq_loop:
    mov al, byte ptr [rdi]
    mov dl, byte ptr [rsi]
    cmp al, dl
    jne .L_xseq_false
    test al, al
    je .L_xseq_true
    inc rdi
    inc rsi
    jmp .L_xseq_loop
.L_xseq_false:
    xor eax, eax
    ret
.L_xseq_true:
    mov eax, 1
    ret
.size rt_str_eq, .-rt_str_eq

.globl rt_alloc
.type rt_alloc, @function
.p2align 4
rt_alloc:
    lea r10, [rip + _vir_heap_curr]
    mov rax, qword ptr [r10]
    test rax, rax
    jne .L_xalloc_ready
    lea rax, [rip + _vir_heap_start]
.L_xalloc_ready:
    lea r11, [rax + rdi + 7]
    and r11, -8
    mov qword ptr [r10], r11
    ret
.size rt_alloc, .-rt_alloc

.globl rt_str_cat
.type rt_str_cat, @function
.p2align 4
rt_str_cat:
    mov r8, rdi
.L_xca_len:
    cmp byte ptr [r8], 0
    je .L_xca_done
    inc r8
    jmp .L_xca_len
.L_xca_done:
    mov r10, r8
    sub r10, rdi
    mov r9, rsi
.L_xcb_len:
    cmp byte ptr [r9], 0
    je .L_xcb_done
    inc r9
    jmp .L_xcb_len
.L_xcb_done:
    mov r11, r9
    sub r11, rsi
    lea rcx, [r10 + r11 + 8]
    and rcx, -8
    lea r15, [rip + _vir_heap_curr]
    mov rax, [r15]
    test rax, rax
    jnz .L_xcat_h1
    lea rax, [rip + _vir_heap_start]
.L_xcat_h1:
    mov rdx, rax
    add rdx, rcx
    mov [r15], rdx
    mov rdx, rax
    mov r8, rdi
.L_xca_cp:
    cmp byte ptr [r8], 0
    je .L_xca_cp_done
    mov cl, [r8]
    mov [rdx], cl
    inc r8
    inc rdx
    jmp .L_xca_cp
.L_xca_cp_done:
    mov r9, rsi
.L_xcb_cp:
    cmp byte ptr [r9], 0
    je .L_xcb_cp_done
    mov cl, [r9]
    mov [rdx], cl
    inc r9
    inc rdx
    jmp .L_xcb_cp
.L_xcb_cp_done:
    mov byte ptr [rdx], 0
    ret
.size rt_str_cat, .-rt_str_cat

.globl rt_int_to_str
.type rt_int_to_str, @function
.p2align 4
rt_int_to_str:
    lea r15, [rip + _vir_heap_curr]
    mov rax, [r15]
    test rax, rax
    jnz .L_xits_h1
    lea rax, [rip + _vir_heap_start]
.L_xits_h1:
    lea rcx, [rax + 32]
    mov [r15], rcx
    lea r8, [rax + 31]
    mov byte ptr [r8], 0
    mov rcx, rdi
    xor r9d, r9d
    test rcx, rcx
    jns .L_xits_pos
    mov r9d, 1
    neg rcx
.L_xits_pos:
    mov rax, rcx
    mov r10, 10
.L_xits_loop:
    xor edx, edx
    div r10
    add dl, 48
    dec r8
    mov [r8], dl
    test rax, rax
    jnz .L_xits_loop
    test r9d, r9d
    jz .L_xits_done
    dec r8
    mov byte ptr [r8], 45
.L_xits_done:
    mov rax, r8
    ret
.size rt_int_to_str, .-rt_int_to_str

.globl rt_bool_to_str
.type rt_bool_to_str, @function
.p2align 4
rt_bool_to_str:
    lea rax, [rip + .L_interp_false]
    test rdi, rdi
    jz .L_interp_bool_done
    lea rax, [rip + .L_interp_true]
.L_interp_bool_done:
    ret
.L_interp_true:
    .asciz "true"
.L_interp_false:
    .asciz "false"
.size rt_bool_to_str, .-rt_bool_to_str

.globl _start
.type _start, @function
.p2align 4
_start:
    call __vir_global_init
    call main
    mov rdi, rax
    mov rax, 60
    syscall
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
