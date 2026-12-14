// virc-entry: _start
// Target: Linux x86_64 (Intel syntax / GNU ELF)
.intel_syntax noprefix
.text

.globl __vir_global_init
.type __vir_global_init, @function
.p2align 4
__vir_global_init:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 40
    add r11, rax
    cmp rsp, r11
    ja .LBB_0_2
    call __vir_stack_overflow
.LBB_0_2:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 8
.LBB_0_1:
    mov rsp, rbp
    sub rsp, 24
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.size __vir_global_init, .-__vir_global_init

.globl main
.type main, @function
.p2align 4
main:
    mov r11, qword ptr [r15 + 32760]
    mov rax, 280
    add r11, rax
    cmp rsp, r11
    ja .LBB_0_6
    call __vir_stack_overflow
.LBB_0_6:
    push rbp
    mov rbp, rsp
    push rbx
    push r13
    push r14
    sub rsp, 248
.LBB_0_3:
    mov rbx, 0
    mov qword ptr [rbp - 136], rbx
    mov rbx, 0
    mov rbx, 0
    mov rbx, 7
    mov r12, 0
    mov rdi, -7
    call abs
    movsxd rax, eax
    mov rbx, rax
    mov rdi, rbx
    call rt_print_int
    mov rbx, 0
    mov rbx, 11
    mov r12, 0
    mov rdi, -11
    call abs
    movsxd rax, eax
    mov rbx, rax
    mov rdi, rbx
    call rt_print_int
    mov r13, 0
    mov rbx, 4612811918334230528
    movq xmm0, r13
    movq xmm1, rbx
    subsd xmm0, xmm1
    movq rbx, xmm0
    mov r12, 0
    movq xmm0, rbx
    call fabs
    movq rax, xmm0
    mov rbx, rax
    mov rdi, rbx
    call rt_print_float
    mov r13, 4604930618986332160
    mov rbx, 3
    mov r12, 0
    movq xmm0, r13
    mov rdi, rbx
    call ldexp
    movq rax, xmm0
    mov rbx, rax
    mov rdi, rbx
    call rt_print_float
    mov rbx, 20
    mov qword ptr [rbp - 128], rbx
    mov rbx, 0
    mov qword ptr [rbp - 120], rbx
    mov rbx, 0
    mov qword ptr [rbp - 112], rbx
    mov rbx, 0
    mov qword ptr [rbp - 104], rbx
    mov rbx, 0
    mov qword ptr [rbp - 96], rbx
    mov rbx, 0
    mov qword ptr [rbp - 88], rbx
    mov rbx, 0
    mov qword ptr [rbp - 184], rbx
    mov rbx, 0
    mov qword ptr [rbp - 176], rbx
    mov rbx, 0
    mov qword ptr [rbp - 168], rbx
    mov r12, 0
    mov rbx, qword ptr [rbp - 128]
    mov qword ptr [rbp - 160], rbx
    mov r10, qword ptr [rbp - 160]
    mov qword ptr [rbp - 208], r10
    mov rdi, qword ptr [rbp - 208]
    mov rbx, qword ptr [rbp - 120]
    mov qword ptr [rbp - 152], rbx
    mov r10, qword ptr [rbp - 152]
    mov qword ptr [rbp - 200], r10
    mov rsi, qword ptr [rbp - 200]
    mov rbx, qword ptr [rbp - 112]
    mov qword ptr [rbp - 144], rbx
    mov r10, qword ptr [rbp - 144]
    mov qword ptr [rbp - 192], r10
    mov rdx, qword ptr [rbp - 192]
    mov r10, qword ptr [rbp - 104]
    mov qword ptr [rbp - 232], r10
    mov rcx, qword ptr [rbp - 232]
    mov r10, qword ptr [rbp - 96]
    mov qword ptr [rbp - 224], r10
    mov r8, qword ptr [rbp - 224]
    mov r10, qword ptr [rbp - 88]
    mov qword ptr [rbp - 216], r10
    mov r9, qword ptr [rbp - 216]
    mov r14, qword ptr [rbp - 184]
    mov r13, qword ptr [rbp - 176]
    mov rbx, qword ptr [rbp - 168]
    sub rsp, 32
    mov qword ptr [rsp], r14
    mov qword ptr [rsp + 8], r13
    mov qword ptr [rsp + 16], rbx
    call syscall
    add rsp, 32
    mov r13, rax
    mov rbx, 0
    cmp r13, rbx
    setg al
    movzx rbx, al
    movzx rbx, bl
    mov rdi, rbx
    call rt_print_bool
    mov rbx, 1
    lea r13, [rip + vir_str_1_5]
    mov r14, r13
    mov r13, 2
    mov r12, 0
    mov rdi, rbx
    mov rsi, r14
    mov rdx, r13
    call write
    mov rbx, rax
    jmp .LBB_0_4
.LBB_0_4:
    mov r12, 0
    mov rbx, qword ptr [rbp - 136]
    mov rax, rbx
    mov rsp, rbp
    sub rsp, 24
    pop r14
    pop r13
    pop rbx
    pop rbp
    ret
.LBB_0_5:
    mov r12, rbx
    ud2
    mov rax, 0
    mov rsp, rbp
    sub rsp, 24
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

.weak rt_free
.type rt_free, @function
.p2align 4
rt_free:
    ret
.size rt_free, .-rt_free

.weak __vir_stack_overflow
.type __vir_stack_overflow, @function
.p2align 4
__vir_stack_overflow:
    lea rsi, [rip + .L_stk_msg]
    mov eax, 1
    mov edi, 2
    mov edx, 60
    syscall
    mov eax, 231
    mov edi, 1
    syscall
.size __vir_stack_overflow, .-__vir_stack_overflow

.weak native_thread_trampoline
.type native_thread_trampoline, @function
.p2align 4
native_thread_trampoline:
    ret
.size native_thread_trampoline, .-native_thread_trampoline

.L_stk_msg:
    .ascii "virc: runtime error: call-stack exhaustion (stack overflow)\n"


.globl rt_syscall
.type rt_syscall, @function
.p2align 4
rt_syscall:
    mov r10, r8
    mov r8, r9
    mov r9, [rsp+8]
    mov rax, rdi
    mov rdi, rsi
    mov rsi, rdx
    mov rdx, rcx
    syscall
    ret
.size rt_syscall, .-rt_syscall

.globl rt_print_bool
.type rt_print_bool, @function
.p2align 4
rt_print_bool:
    cmp rdi, 0
    jne .L_pb_true
    movabs rax, 11430844457318
    mov edx, 6
    jmp .L_pb_write
.L_pb_true:
    movabs rax, 44651868788
    mov edx, 5
.L_pb_write:
    push rax
    mov rsi, rsp
    mov edi, 1
    mov eax, 1
    syscall
    pop r11
    ret
.size rt_print_bool, .-rt_print_bool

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
    cmp rdi, rsi
    je .L_xseq_true
    test rdi, rdi
    jz .L_xseq_false
    test rsi, rsi
    jz .L_xseq_false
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

.weak rt_arr_len
.type rt_arr_len, @function
.p2align 4
rt_arr_len:
    test rdi, rdi
    jz .L_arl_zero
    mov rax, qword ptr [rdi]
    ret
.L_arl_zero:
    xor eax, eax
    ret
.size rt_arr_len, .-rt_arr_len

.weak rt_arr_new
.type rt_arr_new, @function
.p2align 4
rt_arr_new:
    cmp rdi, 0
    jl .L_arr_new_fail
    mov r10, 1152921504606846972
    cmp rdi, r10
    ja .L_arr_new_fail
    mov rax, rdi
    shl rax, 3
    add rax, 31
    and rax, -16
    mov rcx, [r15]
    mov r8, rcx
    add r8, rax
    cmp rcx, r8
    ja .L_arr_new_fail
    mov r9, [r15 + 32752]
    cmp r9, 0
    jne 1f
    mov r9, [r15 + 24]
1:
    cmp r9, 0
    je .L_arr_new_fail
    cmp r8, r9
    ja .L_arr_new_fail
    mov [r15], r8
    mov qword ptr [rcx], 0
    mov [rcx + 8], rdi
    mov rax, rcx
    ret
.L_arr_new_fail:
    mov eax, 231
    mov edi, 133
    syscall
    ud2
.size rt_arr_new, .-rt_arr_new

.weak rt_arr_push
.type rt_arr_push, @function
.p2align 4
rt_arr_push:
    test rdi, rdi
    jz .L_arr_push_fail
    push rbx
    push r12
    push r13
    push r14
    mov rbx, rdi
    mov r12, rsi
    mov r13, qword ptr [rbx]
    mov r14, qword ptr [rbx + 8]
    cmp r13, 0
    jl .L_ap_fail_pop
    cmp r14, 0
    jl .L_ap_fail_pop
    cmp r13, r14
    jg .L_ap_fail_pop
    jl .L_arr_push_has_cap

    mov r10, 576460752303423486
    cmp r14, r10
    ja .L_ap_fail_pop
    shl r14, 1
    cmp r14, 0
    jne .L_ap_cap_ok
    mov r14, 1
.L_ap_cap_ok:
    mov rdi, r14
    call rt_arr_new
    mov qword ptr [rax], r13
    mov rcx, r13
    lea rsi, [rbx + 16]
    lea rdi, [rax + 16]
    rep movsq
    mov rbx, rax

.L_arr_push_has_cap:
    mov rax, r13
    shl rax, 3
    mov qword ptr [rbx + 16 + rax], r12
    inc r13
    mov qword ptr [rbx], r13
    mov rax, rbx
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

.L_ap_fail_pop:
    pop r14
    pop r13
    pop r12
    pop rbx
.L_arr_push_fail:
    mov eax, 231
    mov edi, 133
    syscall
    ud2
.size rt_arr_push, .-rt_arr_push

.weak __vir_pow
.type __vir_pow, @function
.p2align 4
__vir_pow:
    cmp rsi, 0
    jge .L_pow_pos_start
    neg rsi
    cvtsi2sd xmm2, rdi
    mov rax, 0x3FF0000000000000
    movq xmm0, rax
    divsd xmm0, xmm2
    movq xmm1, rax
.L_pow_neg_loop:
    test rsi, rsi
    jz .L_pow_neg_done
    test sil, 1
    jz .L_pow_neg_sq
    mulsd xmm1, xmm0
.L_pow_neg_sq:
    mulsd xmm0, xmm0
    shr rsi, 1
    jmp .L_pow_neg_loop
.L_pow_neg_done:
    movq rax, xmm1
    ret
.L_pow_pos_start:
    mov rax, 1
    test rsi, rsi
    jz .L_pow_pos_done
.L_pow_pos_loop:
    test sil, 1
    jz .L_pow_pos_sq
    imul rax, rdi
.L_pow_pos_sq:
    imul rdi, rdi
    shr rsi, 1
    jnz .L_pow_pos_loop
.L_pow_pos_done:
    ret
.size __vir_pow, .-__vir_pow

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

.weak rt_quantize
.type rt_quantize, @function
.p2align 4
rt_quantize:
    push rbx
    push rbp
    push r12
    push r13
    push r14

    test rdi, rdi
    jz .L_q_alloc_fail

    mov r12, rdi
    mov r13, rsi
    mov rbp, rdx

    cmp rbp, 4
    je .L_q_esz_done
    cmp rbp, 2
    je .L_q_esz_done
    mov rbp, 8
.L_q_esz_done:

    mov r14, [r12]
    cmp r14, 0
    jle .L_q_ret_zero

    call .L_q_check_alloc
    test rax, rax
    jz .L_q_alloc_fail

    mov rbx, 127
    cmp r13, 4
    jne .L_q_not_4
    mov rbx, 7
.L_q_not_4:
    cmp r13, 16
    jne .L_q_not_16
    mov rbx, 32767
.L_q_not_16:
    cmp r13, 32
    jne .L_q_not_32
    mov rbx, 2147483647
.L_q_not_32:

    xor r8, r8
    xor rcx, rcx

    cmp r13, 16
    je .L_q_scale_done
    cmp r13, 32
    je .L_q_scale_done

.L_q_scale_loop:
    cmp rcx, r14
    jge .L_q_scale_done

    mov rdi, rcx
    cmp rbp, 4
    jne .L_q_s_not4
    shl rdi, 2
    jmp .L_q_s_addr_done
.L_q_s_not4:
    cmp rbp, 2
    jne .L_q_s_not2
    shl rdi, 1
    jmp .L_q_s_addr_done
.L_q_s_not2:
    shl rdi, 3
.L_q_s_addr_done:
    add rdi, r12
    add rdi, 16

    call .L_q_elem_int

    cmp rax, 0
    jge .L_q_s_nonneg
    neg rax
.L_q_s_nonneg:
    cmp rax, r8
    jle .L_q_s_notmax
    mov r8, rax
.L_q_s_notmax:
    inc rcx
    jmp .L_q_scale_loop

.L_q_scale_done:
    cmp r13, 16
    je .L_q_scale_1
    cmp r13, 32
    je .L_q_scale_1
    cmp r8, rbx
    jle .L_q_scale_1

    mov rax, r8
    add rax, rbx
    dec rax
    cqo
    idiv rbx
    mov r8, rax
    jmp .L_q_alloc_prep

.L_q_scale_1:
    mov r8, 1

.L_q_alloc_prep:
    call .L_q_check_alloc
    test rax, rax
    jz .L_q_alloc_fail

    mov [r15], rdx

    mov [rdi], r14
    mov [rdi + 8], r13
    mov [rdi + 16], r8
    mov qword ptr [rdi + 24], 0

    push rdi

    mov rsi, rdi
    add rsi, 32
    xor rcx, rcx

    cmp r13, 4
    je .L_q_pack_int4
    cmp r13, 16
    je .L_q_pack_f16
    cmp r13, 32
    je .L_q_pack_f32

    # --- PACK INT8 LOOP ---
.L_q_pack_int8:
    cmp rcx, r14
    jge .L_q_done

    mov rdi, rcx
    cmp rbp, 4
    jne .L_q_p8_not4
    shl rdi, 2
    jmp .L_q_p8_addr_done
.L_q_p8_not4:
    cmp rbp, 2
    jne .L_q_p8_not2
    shl rdi, 1
    jmp .L_q_p8_addr_done
.L_q_p8_not2:
    shl rdi, 3
.L_q_p8_addr_done:
    add rdi, r12
    add rdi, 16

    call .L_q_elem_int

    cqo
    idiv r8

    cmp rax, 127
    jle .L_q_p8_up
    mov rax, 127
.L_q_p8_up:
    cmp rax, -127
    jge .L_q_p8_lo
    mov rax, -127
.L_q_p8_lo:
    mov [rsi + rcx], al
    inc rcx
    jmp .L_q_pack_int8

    # --- PACK INT4 LOOP ---
.L_q_pack_int4:
    cmp rcx, r14
    jge .L_q_done

    mov rdi, rcx
    cmp rbp, 4
    jne .L_q_p4_not4
    shl rdi, 2
    jmp .L_q_p4_addr_done
.L_q_p4_not4:
    cmp rbp, 2
    jne .L_q_p4_not2
    shl rdi, 1
    jmp .L_q_p4_addr_done
.L_q_p4_not2:
    shl rdi, 3
.L_q_p4_addr_done:
    add rdi, r12
    add rdi, 16

    call .L_q_elem_int

    cqo
    idiv r8

    cmp rax, 7
    jle .L_q_p4_up
    mov rax, 7
.L_q_p4_up:
    cmp rax, -7
    jge .L_q_p4_lo
    mov rax, -7
.L_q_p4_lo:
    and rax, 15

    mov rdi, rcx
    shr rdi, 1
    add rdi, rsi

    mov rdx, rcx
    and rdx, 1
    test rdx, rdx
    jnz .L_q_p4_odd

    # even: store low nibble
    mov byte ptr [rdi], al
    jmp .L_q_p4_next

.L_q_p4_odd:
    movzx edx, byte ptr [rdi]
    shl al, 4
    or dl, al
    mov byte ptr [rdi], dl

.L_q_p4_next:
    inc rcx
    jmp .L_q_pack_int4

    # --- PACK F16 LOOP ---
.L_q_pack_f16:
    cmp rcx, r14
    jge .L_q_done

    mov rdi, rcx
    cmp rbp, 4
    jne .L_q_p16_not4
    shl rdi, 2
    jmp .L_q_p16_addr_done
.L_q_p16_not4:
    cmp rbp, 2
    jne .L_q_p16_not2
    shl rdi, 1
    jmp .L_q_p16_addr_done
.L_q_p16_not2:
    shl rdi, 3
.L_q_p16_addr_done:
    add rdi, r12
    add rdi, 16

    cmp rbp, 2
    jne .L_q_p16_not_f16
    xor rax, rax
    mov ax, word ptr [rdi]
    jmp .L_q_p16_store

.L_q_p16_not_f16:
    cmp rbp, 4
    jne .L_q_p16_from_f64
    mov eax, dword ptr [rdi]
    movd xmm0, eax
    call .L_q_f32_to_f16
    jmp .L_q_p16_store

.L_q_p16_from_f64:
    mov rax, qword ptr [rdi]
    movq xmm0, rax
    call .L_q_f64_to_f16

.L_q_p16_store:
    mov rdx, rcx
    shl rdx, 1
    add rdx, rsi
    mov word ptr [rdx], ax
    inc rcx
    jmp .L_q_pack_f16

    # --- PACK F32 LOOP ---
.L_q_pack_f32:
    cmp rcx, r14
    jge .L_q_done

    mov rdi, rcx
    cmp rbp, 4
    jne .L_q_p32_not4
    shl rdi, 2
    jmp .L_q_p32_addr_done
.L_q_p32_not4:
    cmp rbp, 2
    jne .L_q_p32_not2
    shl rdi, 1
    jmp .L_q_p32_addr_done
.L_q_p32_not2:
    shl rdi, 3
.L_q_p32_addr_done:
    add rdi, r12
    add rdi, 16

    cmp rbp, 4
    jne .L_q_p32_not_f32
    mov eax, dword ptr [rdi]
    jmp .L_q_p32_store

.L_q_p32_not_f32:
    cmp rbp, 2
    jne .L_q_p32_from_f64
    xor rax, rax
    mov ax, word ptr [rdi]
    call .L_q_f16_to_f32
    movd eax, xmm0
    jmp .L_q_p32_store

.L_q_p32_from_f64:
    mov rax, qword ptr [rdi]
    movq xmm0, rax
    cvtsd2ss xmm0, xmm0
    movd eax, xmm0

.L_q_p32_store:
    mov rdx, rcx
    shl rdx, 2
    add rdx, rsi
    mov dword ptr [rdx], eax
    inc rcx
    jmp .L_q_pack_f32

.L_q_done:
    pop rax
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret

.L_q_ret_zero:
    xor rax, rax
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    ret

.L_q_alloc_fail:
    pop r14
    pop r13
    pop r12
    pop rbp
    pop rbx
    mov eax, 231
    mov edi, 133
    syscall
    ud2

.L_q_check_alloc:
    movabs r10, 1152921504606846972
    cmp r14, r10
    ja .L_q_chk_fail
    mov rax, r14
    cmp r13, 4
    jne .L_q_chk_not4
    inc rax
    shr rax, 1
    jmp .L_q_chk_align
.L_q_chk_not4:
    cmp r13, 16
    jne .L_q_chk_not16
    shl rax, 1
    jmp .L_q_chk_align
.L_q_chk_not16:
    cmp r13, 32
    jne .L_q_chk_align
    shl rax, 2
.L_q_chk_align:
    add rax, 47
    jc .L_q_chk_fail
    and rax, -16
    test r15, r15
    jz .L_q_chk_fail
    mov rdi, [r15]
    test rdi, rdi
    jz .L_q_chk_fail
    mov rdx, rdi
    add rdx, rax
    jc .L_q_chk_fail
    cmp rdi, rdx
    ja .L_q_chk_fail
    mov r9, [r15 + 32752]
    cmp r9, 0
    jne .L_q_chk_lim
    mov r9, [r15 + 24]
.L_q_chk_lim:
    cmp r9, 0
    je .L_q_chk_fail
    cmp rdx, r9
    ja .L_q_chk_fail
    ret
.L_q_chk_fail:
    xor rax, rax
    ret

.L_q_elem_int:
    cmp rbp, 4
    jne .L_qei_not4
    mov eax, dword ptr [rdi]
    mov r11, rax
    mov r10d, 0x7FFFFFFF
    and r11, r10
    cmp r11, 0x5F000000
    jge .L_qei_trap
    cvttss2si rax, dword ptr [rdi]
    ret

.L_qei_not4:
    cmp rbp, 2
    jne .L_qei_not2
    xor rax, rax
    mov ax, word ptr [rdi]
    mov r11, rax
    mov r10d, 0x7FFF
    and r11, r10
    cmp r11, 0x7C00
    jge .L_qei_trap
    call .L_q_f16_to_f32
    cvttss2si rax, xmm0
    ret

.L_qei_not2:
    mov rax, qword ptr [rdi]
    mov r11, rax
    movabs r10, 0x7FFFFFFFFFFFFFFF
    and r11, r10
    movabs r10, 0x43E0000000000000
    cmp r11, r10
    jge .L_qei_trap
    cvttsd2si rax, qword ptr [rdi]
    ret

.L_qei_trap:
    mov rdi, 133
    mov rax, 60
    syscall

.L_q_f16_to_f32:
    mov r9, rax
    shr r9, 10
    and r9, 31
    cmp r9, 0
    je .L_q_f16_sub
    cmp r9, 31
    jne .L_q_f16_norm
    mov r9, 0x7F800000
    jmp .L_q_f16_mant
.L_q_f16_norm:
    mov r10, 112
    add r9, r10
    shl r9, 23
.L_q_f16_mant:
    mov r10, rax
    shl r10, 54
    shr r10, 54
    shl r10, 13
    or r9, r10
    jmp .L_q_f16_sign
.L_q_f16_sub:
    mov r9, rax
    shl r9, 54
    shr r9, 54
    cvtsi2ss xmm0, r9
    mov r10, 0x33800000
    movd xmm1, r10d
    mulss xmm0, xmm1
    movd r9d, xmm0
.L_q_f16_sign:
    mov r10, rax
    shr r10, 15
    shl r10, 31
    or r9, r10
    movd xmm0, r9d
    ret

.L_q_f32_to_f16:
    movd r9d, xmm0
    mov rax, r9
    shr rax, 16
    and eax, 0x8000
    shl r9, 33
    shr r9, 33
    mov r10, 0x7F800000
    cmp r9, r10
    jg .L_q_f32_nan
    je .L_q_f32_inf
    mov r10, 0x477FF000
    cmp r9, r10
    jge .L_q_f32_inf
    mov r10, 0x38800000
    cmp r9, r10
    jl .L_q_f32_subn
    mov r10, r9
    shr r10, 13
    and r10, 1
    add r9, r10
    mov r10, 0xFFF - 0x38000000
    add r9, r10
    shr r9, 13
    or rax, r9
    ret
.L_q_f32_inf:
    or eax, 0x7C00
    ret
.L_q_f32_nan:
    shr r9, 13
    shl r9, 54
    shr r9, 54
    or rax, r9
    or eax, 0x7E00
    ret
.L_q_f32_subn:
    mov r10, 0x4B800000
    movd xmm0, r9d
    movd xmm1, r10d
    mulss xmm0, xmm1
    cvtss2si r9, xmm0
    or rax, r9
    ret

.L_q_f64_to_f16:
    movq r9, xmm0
    mov rax, r9
    shr rax, 48
    and eax, 0x8000
    shl r9, 1
    shr r9, 1
    movabs r10, 0x7FF0000000000000
    cmp r9, r10
    jg .L_q_f64_nan
    je .L_q_f64_inf
    movabs r10, 0x40EFFE0000000000
    cmp r9, r10
    jge .L_q_f64_inf
    movabs r10, 0x3F10000000000000
    cmp r9, r10
    jl .L_q_f64_subn
    mov r10, r9
    shr r10, 42
    and r10, 1
    add r9, r10
    movabs r10, 0x1FFFFFFFFFF - 0x3F00000000000000
    add r9, r10
    shr r9, 42
    or rax, r9
    ret
.L_q_f64_inf:
    or eax, 0x7C00
    ret
.L_q_f64_nan:
    shr r9, 42
    shl r9, 54
    shr r9, 54
    or rax, r9
    or eax, 0x7E00
    ret
.L_q_f64_subn:
    movabs r10, 0x4170000000000000
    movq xmm0, r9
    movq xmm1, r10
    mulsd xmm0, xmm1
    cvtsd2si r9, xmm0
    or rax, r9
    ret
.size rt_quantize, .-rt_quantize

.globl _start
.type _start, @function
.p2align 4
_start:
    push rbp
    mov rbp, rsp
    mov rdi, 0
    mov rsi, 268435456
    mov edx, 3
    mov r10d, 34
    mov r8, -1
    mov r9, 0
    mov rax, 9
    syscall
    mov r15, rax
    mov rsi, r15
    mov r10d, 32768
    add rsi, r10
    mov [r15], rsi
    mov rax, [rbp + 8]
    mov [r15 + 8], rax
    mov rax, rbp
    mov r10d, 16
    add rax, r10
    mov [r15 + 16], rax
    mov rax, r15
    mov r10d, 268435456
    add rax, r10
    mov [r15 + 24], rax
    mov [r15 + 80], rax
    sub rsp, 16
    mov rsi, rsp
    mov rdi, 3
    mov rax, 97
    syscall
    mov r9, [rsp]
    add rsp, 16
    mov r10, 8388608
    cmp rax, 0
    jne .L_x86_stk_fb
    cmp r9, 0
    jle .L_x86_stk_fb
    mov r11, 268435456
    cmp r9, r11
    ja .L_x86_stk_fb
    jmp .L_x86_stk_val
.L_x86_stk_fb:
    mov r9, r10
.L_x86_stk_val:
    mov r11, 524288
    cmp r9, r11
    ja .L_x86_stk_hd_lg
    mov r10, r9
    shr r10, 2
    jmp .L_x86_stk_hd_dn
.L_x86_stk_hd_lg:
    mov r10, 262144
.L_x86_stk_hd_dn:
    sub r9, r10
    mov rax, rbp
    add rax, 8
    sub rax, r9
    mov [r15 + 32760], rax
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
