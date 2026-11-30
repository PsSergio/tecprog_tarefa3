# Ferramentas
NASM      = nasm
LD        = ld
NASMFLAGS = -f elf64
LDFLAGS   =

# Arquivos
BIN       = tarefa3-Grupo10
SRC       = tarefa3-Grupo10.asm
OBJ       = $(SRC:.asm=.o)

# Configuração Docker
IMAGE     = asm-linux

.PHONY: all run run-docker build-image clean

# Alvo padrão: apenas compila e liga o binário
all: $(BIN)

# 1. Montagem do arquivo objeto (.o) a partir do assembly (.asm)
$(OBJ): $(SRC)
	$(NASM) $(NASMFLAGS) $< -o $@

# 2. Ligação do executável final via ld
$(BIN): $(OBJ)
	$(LD) $(LDFLAGS) $< -o $@

# 3. Execução direta na máquina host (SEM DOCKER)
run: $(BIN)
	./$(BIN)

# 4. Execução alternativa usando o contêiner Docker
run-docker: build-image
	docker run --rm -it -v "$(shell pwd)":/app $(IMAGE) bash -c \
		"nasm -f elf64 $(SRC) -o $(OBJ) && \
		 ld $(OBJ) -o $(BIN) && \
		 ./$(BIN)"

build-image:
	docker build -t $(IMAGE) .

# Limpeza de binários e artefatos gerados
clean:
	rm -f $(BIN) $(OBJ) minha_saida.txt saida_teste.txt