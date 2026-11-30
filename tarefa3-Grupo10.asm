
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

    ; 1. Solicita e lê o nome do arquivo de entrada
    ; escreve_string(msg_entrada)
    push qword msg_entrada
    call escreve_string
    add rsp, 8

    ; le_string(nome_entrada, 256)
    push qword 256                 ; 2º parâmetro: tam_max (8 bytes)
    push qword nome_entrada        ; 1º parâmetro: buffer (8 bytes)
    call le_string
    add rsp, 16

    ; 2. Solicita e lê o nome do arquivo de saída
    ; escreve_string(msg_saida)
    push qword msg_saida
    call escreve_string
    add rsp, 8

    ; le_string(nome_saida, 256)
    push qword 256                 ; 2º parâmetro: tam_max (8 bytes)
    push qword nome_saida          ; 1º parâmetro: buffer (8 bytes)
    call le_string
    add rsp, 16

    ; 3. Abertura dos arquivos
    ; abre_arquivo(nome_entrada, 0) -> 0 = O_RDONLY
    push qword 0                   ; 2º parâmetro: modo_abertura (8 bytes)
    push qword nome_entrada        ; 1º parâmetro: nome_arquivo (8 bytes)
    call abre_arquivo
    add rsp, 16
    cmp rax, 0
    jl fim_programa
    mov [descr_entrada], rax

    ; abre_arquivo(nome_saida, 577) -> 577 = O_WRONLY | O_CREAT | O_TRUNC
    push qword 577                 ; 2º parâmetro: modo_abertura (8 bytes)
    push qword nome_saida          ; 1º parâmetro: nome_arquivo (8 bytes)
    call abre_arquivo
    add rsp, 16
    cmp rax, 0
    jl .fecha_entrada_sai
    mov [descr_saida], rax


    ; 4. Laço de leitura e decodificação UTF-8
.loop_leitura:
    ; Lê o 1º byte: le_byte_arquivo(descr_entrada, byte_arq)
    push qword byte_arq            ; 2º parâmetro: char* byte_arq
    push qword [descr_entrada]     ; 1º parâmetro: int descritor_arquivo
    call le_byte_arquivo
    add rsp, 16

    ; RAX <= 0 indica fim do arquivo (EOF) ou erro de leitura
    cmp rax, 0
    jle .fim_leitura

    ; Carrega o 1º byte com extensão de zeros
    movzx r12, byte [byte_arq]

    ; --- Identificação da quantidade de bytes da sequência ---
    ; 1 Byte:  0xxxxxxx (bit 7 é 0, ou seja, byte < 0x80)
    test r12b, 0x80
    jz .utf8_1byte

    ; 2 Bytes: 110xxxxx (máscara 0xE0 == 0xC0)
    mov al, r12b
    and al, 0xE0
    cmp al, 0xC0
    je .utf8_2bytes

    ; 3 Bytes: 1110xxxx (máscara 0xF0 == 0xE0)
    mov al, r12b
    and al, 0xF0
    cmp al, 0xE0
    je .utf8_3bytes

    ; 4 Bytes: 11110xxx (máscara 0xF8 == 0xF0)
    jmp .utf8_4bytes


; Sequência de 1 Byte (ASCII / LF 0x0A): Code Point = b1
.utf8_1byte:
    mov [code_point], r12
    jmp .grava_codepoint

; Sequência de 2 Bytes: 110xxxxx 10xxxxxx
; Code Point = ((b1 & 0x1F) << 6) | (b2 & 0x3F)
.utf8_2bytes:
    and r12, 0x1F
    shl r12, 6

    ; Lê o 2º byte
    push qword byte_arq
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]
    and rax, 0x3F
    or r12, rax

    mov [code_point], r12
    jmp .grava_codepoint

; Sequência de 3 Bytes: 1110xxxx 10xxxxxx 10xxxxxx
; Code Point = ((b1 & 0x0F) << 12) | ((b2 & 0x3F) << 6) | (b3 & 0x3F)
.utf8_3bytes:
    and r12, 0x0F
    shl r12, 12

    ; Lê o 2º byte
    push qword byte_arq
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]
    and rax, 0x3F
    shl rax, 6
    or r12, rax

    ; Lê o 3º byte
    push qword byte_arq
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]
    and rax, 0x3F
    or r12, rax

    mov [code_point], r12
    jmp .grava_codepoint

; Sequência de 4 Bytes: 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx
; Code Point = ((b1 & 0x07) << 18) | ((b2 & 0x3F) << 12) | ((b3 & 0x3F) << 6) | (b4 & 0x3F)
.utf8_4bytes:
    and r12, 0x07
    shl r12, 18

    ; Lê o 2º byte
    push qword byte_arq
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]
    and rax, 0x3F
    shl rax, 12
    or r12, rax

    ; Lê o 3º byte
    push qword byte_arq
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]
    and rax, 0x3F
    shl rax, 6
    or r12, rax

    ; Lê o 4º byte
    push qword byte_arq
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    movzx rax, byte [byte_arq]
    and rax, 0x3F
    or r12, rax

    mov [code_point], r12

; Escrita do Code Point no arquivo de saída
.grava_codepoint:
    ; gera_string_hexadecimal(code_point, buffer_hex)
    push qword buffer_hex          ; 2º parâmetro: buffer (8 bytes)
    push qword [code_point]        ; 1º parâmetro: valor (8 bytes)
    call gera_string_hexadecimal
    add rsp, 16

    ; grava_string_arquivo(descr_saida, buffer_hex)
    push qword buffer_hex          ; 2º parâmetro: buffer (8 bytes)
    push qword [descr_saida]       ; 1º parâmetro: descritor (8 bytes)
    call grava_string_arquivo
    add rsp, 16

    ; Retorna para decodificar o próximo caractere
    jmp .loop_leitura

.fecha_entrada_sai:
    push qword [descr_entrada]
    call fecha_arquivo
    add rsp, 8
    jmp fim_programa

.fim_leitura:
    ; fecha_arquivo(descr_entrada)
    push qword [descr_entrada]
    call fecha_arquivo
    add rsp, 8

    ; fecha_arquivo(descr_saida)
    push qword [descr_saida]
    call fecha_arquivo
    add rsp, 8

fim_programa:
    mov rax, 60
    mov rdi, 0
	syscall
  
; abre_arquivo(char* nome_arquivo, int modo_abertura) ; Abre um arquivo com sys_open.
abre_arquivo:
    push rbp
    mov rbp, rsp

    ; Configura os parâmetros para a syscall sys_open (rax = 2)
    mov rax, 2              ; syscall sys_open
    mov rdi, [rbp + 16]     ; rdi = char* nome_arquivo
    mov rsi, [rbp + 24]     ; rsi = int modo_abertura (0 ou 577)
    mov rdx, 438            ; rdx = permissões exigidas (438 decimal = 0666 octal)
    syscall                     ; Retorno fica automaticamente em RAX

    pop rbp
    ret

fecha_arquivo:
    push rbp
    mov rbp, rsp

    ; Configura os parâmetros para a syscall sys_close (rax = 3)
    mov rax, 3              ; syscall sys_close
    mov rdi, [rbp + 16]     ; rdi = int descritor_arquivo
    syscall                     ; Retorno fica automaticamente em RAX

    pop rbp
    ret

escreve_string:
    push rbp
    mov rbp, rsp

    ; Preserva registradores callee-saved utilizados
    push rbx
    push r12

    ; Recupera o endereço da string passado pela pilha
    mov r12, [rbp + 16]     ; r12 = ponteiro buffer

    ; Conta a quantidade de caracteres até encontrar o byte NUL (0x00)
    xor rdx, rdx            ; rdx acumula a quantidade de bytes a escrever

.loop_tamanho:
    mov al, [r12 + rdx]
    cmp al, 0               ; Encontrou o final da string ('\0')?
    je .imprimir
    inc rdx
    jmp .loop_tamanho

.imprimir:
    ; Se a string estiver vazia (tamanho 0), não faz syscall
    cmp rdx, 0
    je .fim

    ; Executa a syscall sys_write (rax = 1)
    mov rax, 1              ; syscall write
    mov rdi, 1              ; stdout (saída padrão)
    mov rsi, r12            ; endereço do buffer
    ; rdx já contém o total de bytes calculados
    syscall

.fim:
    pop r12
    pop rbx

    mov rsp, rbp
    pop rbp
    ret

le_string:
    push rbp
    mov rbp, rsp

    push rbx
    push r12
    push r13

    mov r12, [rbp + 16]     ; r12 = endereço do buffer
    mov r13, [rbp + 24]     ; r13 = tam_max
    xor rbx, rbx            ; rbx = contador de caracteres lidos (0)

    ; Se tam_max <= 0, retorna 0
    cmp r13, 0
    jle .retorna_zero

    ; Se tam_max == 1, grava apenas o terminador '\0'
    cmp r13, 1
    je .sem_espaco

    dec r13                 ; Reserva 1 byte para o terminador NUL

.loop_leitura:
    cmp rbx, r13            
    jge .finaliza_string

    mov rax, 0              ; syscall: sys_read
    mov rdi, 0              
    lea rsi, [r12 + rbx]
    mov rdx, 1              ; lê 1 byte por vez
    syscall

    cmp rax, 0              ; rax <= 0 indica EOF (0) ou erro (< 0)
    jle .finaliza_string

    mov al, byte [r12 + rbx]
    cmp al, 10              
    je .finaliza_string

    inc rbx                 ; incrementa quantidade de caracteres lidos
    jmp .loop_leitura

.sem_espaco:
    xor rbx, rbx

.finaliza_string:
    mov byte [r12 + rbx], 0 ; Grava terminador NUL ('\0')
    mov rax, rbx            ; Devolve a quantidade de caracteres lidos em RAX
    jmp .fim

.retorna_zero:
    xor rax, rax            ; retorna 0 em RAX

.fim:
    pop r13
    pop r12
    pop rbx

    mov rsp, rbp
    pop rbp
    ret

le_byte_arquivo:
    push rbp
    mov rbp, rsp

    ; Configura os registradores para a chamada de sistema sys_read (rax = 0)
    mov rax, 0              ; syscall sys_read
    mov rdi, [rbp + 16]     ; RDI = descritor_arquivo (1º parâmetro)
    mov rsi, [rbp + 24]     ; RSI = ponteiro byte_arq (2º parâmetro)
    mov rdx, 1              ; RDX = 1 byte a ser lido
    syscall                     ; O resultado (quantidade de bytes lidos) fica em RAX

    mov rsp, rbp
    pop rbp
    ret

grava_string_arquivo:
    push rbp
    mov rbp, rsp

    ; Preserva registradores que serão utilizados/alterados
    push rbx
    push r12
    push r13

    ; Recupera os parâmetros da pilha
    mov r12, [rbp + 16]       ; r12 = descritor_arquivo
    mov r13, [rbp + 24]       ; r13 = ponteiro para buffer

    ; Calcula a quantidade de caracteres até encontrar o byte NUL (0x00)
    ;    Como a string gerada por gera_string_hexadecimal possui LF seguido de NUL,
    ;    o tamanho até o NUL inclui exatamente o LF e descarta o NUL.
    mov rdx, 0                ; RDX acumula o tamanho em bytes

.loop_tamanho:
    mov al, [r13 + rdx]
    cmp al, 0                 ; Encontrou o byte NUL?
    je .gravar
    inc rdx
    jmp .loop_tamanho

.gravar:
    ; Se a string for vazia (tamanho 0), não executa a gravação
    cmp rdx, 0
    je .fim

    ; Executa a syscall sys_write (1)
    mov rax, 1                ; syscall write
    mov rdi, r12              ; descritor do arquivo
    mov rsi, r13              ; endereço do buffer
    
    ; RDX já contém o número exato de bytes a escrever (inclui LF, exclui NUL)
    syscall

.fim:
    ; Restaura os registradores na ordem inversa
    pop r13
    pop r12
    pop rbx

    mov rsp, rbp
    pop rbp
    ret

gera_string_hexadecimal:
    ; Configura o stack
    push rbp
    mov rbp, rsp

    ; Recupera o valor a converter
    mov rax, [rbp + 16]       ; RAX = valor inteiro (8 bytes)
    mov r8, 16                ; R8 = base 16 (divisor)
    mov rcx, 0                ; RCX = contador de dígitos empilhados

.loop_divisao:
    xor rdx, rdx              ; Zera RDX antes do DIV
    div r8                    ; RAX = quociente, RDX = resto (0 a 15)

    ; Converte o resto (0..15) para caractere ASCII maiúsculo ('0'..'9', 'A'..'F')
    cmp dl, 10
    jl .eh_digito
    add dl, 7                 ; Ajuste: 10 + 7 + '0' = 65 ('A')

.eh_digito:
    add dl, '0'               ; Converte para código ASCII

    ; Empilha o caractere. Como o resto sai das unidades para os mais significativos,
    ; a pilha inverte a ordem naturalmente na recuperação
    push rdx
    inc rcx                   ; Incrementa o contador de dígitos

    cmp rax, 0                ; Continua dividindo enquanto houver quociente
    jne .loop_divisao

    ; Escreve o prefixo "0x" no buffer de destino
    mov rdi, [rbp + 24]       ; RDI = endereço base do buffer
    mov byte [rdi], '0'
    mov byte [rdi + 1], 'x'
    add rdi, 2                ; Avança o ponteiro após o prefixo

    ; Desempilha os dígitos gravando-os em ordem correta no buffer

.loop_escrita:
    pop rdx                   ; Recupera o dígito em ordem (mais significativo primeiro)
    mov byte [rdi], dl
    inc rdi
    loop .loop_escrita         ; Decrementa RCX e repete enquanto RCX != 0

    ; Acrescenta (LF = 0x0A / 10) e o terminador NUL (0)
    mov byte [rdi], 10        ; LF ('\n')
    mov byte [rdi + 1], 0     ; NUL ('\0')

    mov rsp, rbp              ; Garante restauração do ponteiro da pilha
    pop rbp
    ret