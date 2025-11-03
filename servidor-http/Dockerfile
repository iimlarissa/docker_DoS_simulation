# Usa a imagem oficial do Nginx como base
FROM nginx:alpine

# Instala o 'coreutils' que contém o comando 'dd' para criar nosso arquivo
RUN apk add --no-cache coreutils

# CRIA UM ARQUIVO DE 50MB COM DADOS ALEATÓRIOS 
# O 'dd' copia 50 blocos de 1MB de dados aleatórios (/dev/urandom) para o arquivo 'heavy_file.dat'
# Esse arquivo tem dados reais. Isso força o Nginx a usar CPU e Memória de verdade.
RUN dd if=/dev/urandom of=/usr/share/nginx/html/heavy_file.dat bs=1M count=50

# Remove a configuração padrão
RUN rm /etc/nginx/conf.d/default.conf

# Copia os arquivos para o diretório do servidor web
COPY nginx.conf /etc/nginx/conf.d/