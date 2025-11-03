# Usa uma imagem base leve do Debian
FROM debian:bullseye-slim

# Atualiza os pacotes e instala as ferramentas de ataque e dependências
RUN apt-get update && \
    apt-get install -y \
        # Ferramenta para o ataque de Camada 4 (SYN Flood)
        hping3 \ 
        # Pacote que inclui a ferramenta ab para o ataque de Camada 7 (HTTP Flood)
        apache2-utils \
        # Ferramenta adicional para testes de conectividade
        iputils-ping && \
    # Limpa o cache do apt para reduzir o tamanho da imagem
    rm -rf /var/lib/apt/lists/*

# Copia os scripts de ataque para o container
COPY syn_flood.sh /
COPY http_flood.sh /

# Torna os scripts executáveis
RUN chmod +x /syn_flood.sh
RUN chmod +x /http_flood.sh