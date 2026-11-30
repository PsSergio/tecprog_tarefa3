FROM --platform=linux/amd64 alpine:latest

# Instala NASM, linker (binutils), compilador C (gcc), headers (musl-dev), make, bash e xxd
RUN apk add --no-cache nasm binutils gcc musl-dev make bash xxd

WORKDIR /app

CMD ["/bin/bash"]