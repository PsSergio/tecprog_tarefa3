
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
    ; TODO: loop de leitura byte a byte - FEITO
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo ---- FEITO E TESTADO
    ; TODO: fechar os arquivos e encerrar com sys_exit ---- FEITO

fim_programa:
    mov rax, 60
    mov rdi, 0
	syscall

; abre_arquivo(char* nome_arquivo, int modo_abertura) ; Abre um arquivo com sys_open.
abre_arquivo:
    push    rbp
    mov     rbp, rsp

    ; Configura os parâmetros para a syscall sys_open (rax = 2)
    mov     rax, 2              ; syscall sys_open
    mov     rdi, [rbp + 16]     ; rdi = char* nome_arquivo
    mov     rsi, [rbp + 24]     ; rsi = int modo_abertura (0 ou 577)
    mov     rdx, 438            ; rdx = permissões exigidas (438 decimal = 0666 octal)
    syscall                     ; Retorno fica automaticamente em RAX

    pop     rbp
    ret

fecha_arquivo:
    push    rbp
    mov     rbp, rsp

    ; Configura os parâmetros para a syscall sys_close (rax = 3)
    mov     rax, 3              ; syscall sys_close
    mov     rdi, [rbp + 16]     ; rdi = int descritor_arquivo
    syscall                     ; Retorno fica automaticamente em RAX

    pop     rbp
    ret