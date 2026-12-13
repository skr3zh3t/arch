.intel_syntax noprefix
.section .text
.globl fill_symmetric
.type fill_symmetric, @function
fill_symmetric:
    mov r10, rdi
    mov r11, rsi
    lea r11, [r10 + r11 * 4 - 4]
    mov eax, 1

fill_pair:
    mov dword ptr [r10], eax
    cmp r10, r11
    je fill_done
    mov dword ptr [r11], eax
    add r10, 4
    sub r11, 4
    inc rax
    cmp r10, r11
    jbe fill_pair

fill_done:
    ret

.size fill_symmetric, . - fill_symmetric
.section .note.GNU-stack,"",@progbits
