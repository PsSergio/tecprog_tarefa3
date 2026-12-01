%define SYS_READ 0
%define SYS_WRITE 1
%define SYS_EXIT 60

%define STDIN 0
%define STDOUT 1
%define LN 10
%define NUL 0

section .bss
buf_entrada resb 128

section .data 
    msg_prompt db "Digite algo: ", NUL
    msg_eco db "Você digitou: ", NUL
    quebra_ln db LN, NUL

section .text
global _start
; -------------------------------------------------
; escreve_string(char* buffer)
; entrada na pilha:
;   [rbp + 16] -> char* buffer (terminada em NUL)
; Saída:
;   RAX -> bytes escritos (ou negativo em caso de erro do sys_write)
; -------------------------------------------------
escreve_string:
    push rbp
    mov rbp, rsp
    push rbx    ; conserva o RBX
    
    mov rbx, [rbx + 16]         ; rbx = início da string

    xor r8, r8                  ; contador de caracteres lidos

.loop_escrita:
    mov rax, SYS_WRITE
    mov rdi, STD_OUT
    mov rsi, [rbx + r8]               ; endereço do próximo byte no buffer
    mov rdx, 1                        ; lê um byte por vez até chegar no ENTER
    syscall
    
    cmp rax, 0                  ; é o NUL final? é erro?
    jle .fim_escrita

    mov al, [rbx + r8]          ; byte recem escrito
    
    inc r8                      ; contabiliza caractere válido
    jmp .loop_escrita

.fim_escrita:
    xor rax, rax                ; limpa rax

    pop rbx
    pop rbp
    ret

    mov rax, SYS_EXIT
    xor rdi, rdi
    syscall
