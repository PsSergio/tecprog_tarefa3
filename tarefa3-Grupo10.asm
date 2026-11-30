
; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

_start:
    ; TODO: solicitar e ler nome do arquivo de entrada
    ; TODO: solicitar e ler nome do arquivo de saída
    ; TODO: abrir arquivos usando abre_arquivo
    ; TODO: loop de leitura byte a byte
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; TODO: fechar os arquivos e encerrar com sys_exit
    jmp fim_programa

fim_programa:
	mov rax, 60
	mov rdi, 0
	syscall

; abre_arquivo(char* nome_arquivo, int modo_abertura) ; Abre um arquivo com sys_open.
abre_arquivo:
    ; rdi já contém nome_arquivo (pathname)
    ; rsi/esi já contém modo_abertura (flags)
    mov rdx, 0o664          ; permissões em octal (rw-rw-r--)
    mov rax, 2              ; sys_open no Linux x86-64
    syscall

fecha_arquivo:
    mov rax, 3 ; sys_close
    syscall


le_string:
    push    rbx
    push    r12
    push    r13

    mov     r12, rdi
    movsxd  r13, esi            
    xor     rbx, rbx            ; rbx = contador de caracteres lidos (0)

    ; Verifica se há espaço para ao menos 1 caractere + '\0'
    cmp     r13, 1
    jle     .sem_espaco

    dec     r13                 ; reserva 1 byte final para o terminador NUL ('\0')

.loop_leitura:
    cmp     rbx, r13            
    jge     .finaliza_string

    mov     rax, 0              ; syscall: sys_read
    mov     rdi, 0              
    lea     rsi, [r12 + rbx]
    mov     rdx, 1              ; lê 1 byte por vez
    syscall

    cmp     rax, 0              ; rax <= 0 indica EOF (0) ou erro (< 0)
    jle     .finaliza_string

    mov     al, byte [r12 + rbx]
    cmp     al, 10              
    je      .finaliza_string

    inc     rbx                 ; incrementa quantidade de caracteres lidos
    jmp     .loop_leitura

.finaliza_string:
    mov     byte [r12 + rbx], 0 ; adiciona terminador NUL ('\0')
    mov     rax, rbx            ; devolve em RAX a quantidade de caracteres lidos
    jmp     .fim

.sem_espaco:
    cmp     r13, 0              ; se tam_max == 1, grava '\0' na posição 0
    jne     .retorna_zero
    mov     byte [r12], 0

.retorna_zero:
    xor     rax, rax            ; retorna 0 em RAX

.fim:
    pop     r13
    pop     r12
    pop     rbx
    ret