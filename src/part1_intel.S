.intel_syntax noprefix
.section .data
.balign 2
values:
    .word 2, 7, 0, 65535, 18, 35, 42, 100, 13, 9
result:
    .byte 0
output:
    .ascii "0\n"

.section .text
.globl _start
_start:
    lea rsi, [rip + values]
    mov ecx, 10
    xor edx, edx

count_loop:
    movzx eax, word ptr [rsi]
    and eax, 1
    add edx, eax
    add rsi, 2
    dec ecx
    jnz count_loop

count_done:
    cmp edx, 5
    sete byte ptr [rip + result]

result_ready:
    mov al, byte ptr [rip + result]
    add al, '0'
    mov byte ptr [rip + output], al
    mov eax, 1
    mov edi, 1
    lea rsi, [rip + output]
    mov edx, 2
    syscall

    mov eax, 60
    xor edi, edi
    syscall

.section .note.GNU-stack,"",@progbits