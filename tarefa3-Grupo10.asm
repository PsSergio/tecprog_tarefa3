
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

    ; TODO: chamar gera_string_hexadecimal ---- FEITO E TESTADO ---- e grava_string_arquivo --- NAO FEITO

le_byte_arquivo:
    push    rbp
    mov     rbp, rsp

    ; Configura os registradores para a chamada de sistema sys_read (rax = 0)
    mov     rax, 0              ; syscall sys_read
    mov     rdi, [rbp + 16]     ; RDI = descritor_arquivo (1º parâmetro)
    mov     rsi, [rbp + 24]     ; RSI = ponteiro byte_arq (2º parâmetro)
    mov     rdx, 1              ; RDX = 1 byte a ser lido
    syscall                     ; O resultado (quantidade de bytes lidos) fica em RAX

    mov     rsp, rbp
    pop     rbp
    ret

grava_string_arquivo:
    push    rbp
    mov     rbp, rsp

    ; Preserva registradores que serão utilizados/alterados
    push    rbx
    push    r12
    push    r13

    ; Recupera os parâmetros da pilha
    mov     r12, [rbp + 16]       ; r12 = descritor_arquivo
    mov     r13, [rbp + 24]       ; r13 = ponteiro para buffer

    ; Calcula a quantidade de caracteres até encontrar o byte NUL (0x00)
    ;    Como a string gerada por gera_string_hexadecimal possui LF seguido de NUL,
    ;    o tamanho até o NUL inclui exatamente o LF e descarta o NUL.
    mov     rdx, 0                ; RDX acumula o tamanho em bytes

.loop_tamanho:
    mov     al, [r13 + rdx]
    cmp     al, 0                 ; Encontrou o byte NUL?
    je      .gravar
    inc     rdx
    jmp     .loop_tamanho

.gravar:
    ; Se a string for vazia (tamanho 0), não executa a gravação
    cmp     rdx, 0
    je      .fim

    ; Executa a syscall sys_write (1)
    mov     rax, 1                ; syscall write
    mov     rdi, r12              ; descritor do arquivo
    mov     rsi, r13              ; endereço do buffer
    
    ; RDX já contém o número exato de bytes a escrever (inclui LF, exclui NUL)
    syscall

.fim:
    ; Restaura os registradores na ordem inversa
    pop     r13
    pop     r12
    pop     rbx

    mov     rsp, rbp
    pop     rbp
    ret

gera_string_hexadecimal:
    ; Configura o stack
    push    rbp
    mov     rbp, rsp

    ; Recupera o valor a converter
    mov     rax, [rbp + 16]       ; RAX = valor inteiro (8 bytes)
    mov     r8, 16                ; R8 = base 16 (divisor)
    mov     rcx, 0                ; RCX = contador de dígitos empilhados

.loop_divisao:
    xor     rdx, rdx              ; Zera RDX antes do DIV
    div     r8                    ; RAX = quociente, RDX = resto (0 a 15)

    ; Converte o resto (0..15) para caractere ASCII maiúsculo ('0'..'9', 'A'..'F')
    cmp     dl, 10
    jl      .eh_digito
    add     dl, 7                 ; Ajuste: 10 + 7 + '0' = 65 ('A')

.eh_digito:
    add     dl, '0'               ; Converte para código ASCII

    ; Empilha o caractere. Como o resto sai das unidades para os mais significativos,
    ; a pilha inverte a ordem naturalmente na recuperação
    push    rdx
    inc     rcx                   ; Incrementa o contador de dígitos

    cmp     rax, 0                ; Continua dividindo enquanto houver quociente
    jne     .loop_divisao

    ; Escreve o prefixo "0x" no buffer de destino
    mov     rdi, [rbp + 24]       ; RDI = endereço base do buffer
    mov     byte [rdi], '0'
    mov     byte [rdi + 1], 'x'
    add     rdi, 2                ; Avança o ponteiro após o prefixo

    ; Desempilha os dígitos gravando-os em ordem correta no buffer

.loop_escrita:
    pop     rdx                   ; Recupera o dígito em ordem (mais significativo primeiro)
    mov     byte [rdi], dl
    inc     rdi
    loop    .loop_escrita         ; Decrementa RCX e repete enquanto RCX != 0

    ; Acrescenta (LF = 0x0A / 10) e o terminador NUL (0)
    mov     byte [rdi], 10        ; LF ('\n')
    mov     byte [rdi + 1], 0     ; NUL ('\0')

    mov     rsp, rbp              ; Garante restauração do ponteiro da pilha
    pop     rbp
    ret

    ; TODO: fechar os arquivos e encerrar com sys_exit ---- FEITO

    jmp fim_programa

fim_programa:
    mov rax, 60
    mov rdi, 0
	syscall
