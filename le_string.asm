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
; ----------------------------------------------
; le_string(char *buf, int tam_max)
; entrada na pilha:
;   [rbp + 16] -> buf
;   [rbp + 24] -> int tam_max (capacidade total do buffer, incluindo NUL)
;   Saída:
;   RAX -> qtd de caracteres armazenados (sem contar o NUL)
; ----------------------------------------------

le_string:
    push rbp
    mov rbp, rsp
    push rbx

    mov rbx, [rbp + 16] ; endereço do buffer
    mov rcx, [rbp + 24] ; tamanho máximo

    cmp rcx, 1
    jle .sem_espaco
    dec rcx             ; máximo de caracteres úteis antes do NUL
    
    xor r8, r8          ; contador de caracteres lidos

.loop_leitura:
    cmp r8, rcx         ; atingiu o limite do buffer?
    jge .fim_leitura

    ; sysread(STDIN, &buffer[r8], 1)
    mov rax, SYS_READ
    mov rdi, STDIN
    lea rsi, [rbx + r8] ; endereço do próximo byte no buffer
    mov rdx, 1          ; lê um byte por vez para parar no enter
    syscall

    cmp rax, 0          ; EOF? ou erro?
    jle .fim_leitura

    mov al, [rbx + r8] ; byte recem-lido
    cmp al, LN         ; ver se é enter
    je .fim_leitura    ; para sem armazenar o enter

    inc r8             ; contabiliza caractere válido
    jmp .loop_leitura

.fim_leitura:
    mov byte [rbx + r8], NUL ; finaliza string com NUL
    mov rax, r8         ; retorna quantidade de caracteres lidos
    jmp .retorno

.sem_espaco:
    cmp rcx, 0
    jle .zero_ret
    mov byte [rbx], NUL ; se houver espaço, coloca NUL no início

.zero_ret:
    xor rax, rax        ; retorna 0 caracteres lidos

.retorno:
    pop rbx
    pop rbp
    ret

