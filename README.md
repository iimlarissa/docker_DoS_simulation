# **Simulação de Ataques de Negação de Serviço (DoS) com Docker**

Este é um projeto acadêmico para a disciplina de **Gestão de Segurança da Informação.** O objetivo é demonstrar, em um ambiente controlado e isolado, a execução e o impacto de dois tipos distintos de ataques de Negação de Serviço (DoS): 
- **SYN Flood (Camada 4)** 
- **HTTP Flood (Camada 7).**

  #### **⚠️ AVISO IMPORTANTE**

   Todas as ferramentas e scripts contidos neste repositório são estritamente para **fins educacionais**. Os ataques são executados dentro de uma rede virtual privada no Docker e não afetam nenhuma máquina ou rede externa. A utilização destas técnicas fora de ambientes de teste autorizados é ilegal.

### **AUTORES**
- @iimlarissa (https://github.com/iimlarissa)
- @abiel-sanch (https://github.com/abiel-sanch)
- @Marlonmorais650 (https://github.com/Marlonmorais650)
- @Junim07 (https://github.com/Junim07)

### **Objetivos do Projeto**
- **Orquestração:** Utilizar o `docker-compose.yml` para criar e gerenciar todo o ambiente.

- **Ambiente:** Configurar três componentes principais:
    1. Um servidor vítima (`servidor-web`) executando Nginx.

    2. Um container atacante (`container-ataque`) com as ferramentas de ataque.

    3. Uma rede virtual privada (`rede_dos`) para isolar a simulação.

- **Simulação:** Executar e analisar os efeitos de um ataque SYN Flood (com `hping3`) e um HTTP Flood (com `ab`).

- **Análise:** Coletar métricas (`docker stats`) e logs (`docker logs`) para provar o impacto de cada ataque.

### **🏛️ Arquitetura do Ambiente**

O arquivo `docker-compose.yml` define a seguinte arquitetura:

1. `servidor-Web` **(Vítima)**
    * Baseado na imagem `nginx:alpine`.

    * Tem seus recursos intencionalmente limitados a **128MB de RAM** para simular um ambiente com recursos finitos.

    * Utiliza um `Dockerfile` que cria um arquivo “pesado” (`heavy_file.dat`) de 50MB com dados aleatórios (`dd`) e configura o (`nginx.conf`) para servi-lo com compressão **gzip** ativado. Isso torna o servidor vulnerável a ataques de exaustão de CPU e memória.

2. `container-Ataque` **(Atacante):**
    * Baseado na imagem `debian:bullseye-slim`. 

    * Instala as ferramentas `hping3` (SYN Flood) e `apache2-utils` (para `ab`, HTTP Flood).

    * Possui privilégios `NET_ADMIN` e `NET_RAW` para criar pacotes de rede brutos.

3. `rede_dos` **(Rede Privada):**
    - Uma rede `bridge` do Docker que permite aos containers se comunicarem usando seus nomes de host (`servidor` e `atacante`), mas os isola do resto da rede.

 ### **Estrutura de Arquivos**

 ```
 trabalhoGSI/
├── ataque/
|   ├── Dockerfile          # Constrói o container atacante (Debian + ferramentas)
|   ├── http_flood.sh       # Script para o ataque de Camada 7 (ab)
|   └── syn_flood.sh        # Script para o ataque de Camada 4 (hping3)
├── docs/
│   ├── Documentacao.docx   # Documentação completa do projeto
│   └── Apresentacao.pptx   # Slides da apresentação
├── servidor-http/
|   ├── Dockerfile          # Constrói o servidor vítima (Nginx + dd + gzip)
|   └── nginx.conf          # Configuração do Nginx para ser "pesado"
└── docker-compose.yml      # Orquestrador mestre do ambiente
```

### **Como Executar a Simulação**

**1. Pré-requisitos**

- Docker instalado e em execução

**2. Construir e Iniciar o Ambiente**

No terminal, na raiz do projeto (`trabalhoGSI/`), execute:

```
docker-compose up --build -d
```
- `--build`: Força o Dockerfile a construir as imagens do zero (necessário na primeira vez ou se você alterar um `Dockerfile`).

- `-d`: Roda os containers em modo "detached" (em segundo plano).

**3. Verificar o Estado Normal (Baseline)**

Antes de atacar, vamos verificar os "sinais vitais" do servidor.

``` 
docker stats
```

Você verá o `servidor_web`em estado ocioso. Os números exatos variam, mas serão parecidos com:

- `CPU %`: `00`

- `MEM USAGE / LIMIT: ~12.7MiB / 128MiB` (Este é o uso de memória base do Nginx para "ficar em pé").

- `MEM %: ~9.9%`

- `NET I/O: ~1.8KB / 126B` (Este é o tráfego de inicialização do container. O valor estará estático).


**4. Simulação 1: Ataque SYN Flood (Camada 4)**

1. Abra um terminal dentro do container de ataque:

    ```
    docker exec -it container_ataque /bin/bash
    ```

2. Dentro do container, execute o script de ataque:

    ```
    ./syn_flood.sh
    ```

3. **Abra outro terminal no seu PC** e observe o `docker stats` enquanto o ataque ocorre.

**O que observar (Resultado do SYN Flood)**

- `docker stats`:

    - `CPU %` do `container_ataque`: Dispara para **100%**. Este é o custo de processamento para o `hping3` gerar a inundação de pacotes.

    - `NET I/O` (Ambos): Dispara para Gigabytes (`GB`). Esta é a prova visual da "inundação" (flood) na rede.

    - `CPU %` do `servidor_web`: Não sofre alteração significativa.

    - `MEM USAGE` do `servidor_web`: Permanece estável.

- `docker logs -f servidor_web`:

    - Os logs do Nginx ficam **estáticos**, mostrando apenas as linhas `start worker processes` da inicialização.

- **Conclusão:** O ataque permaneceu restrito à camada TCP (Camada 4), já que o SYN Flood é um ataque dessa camada. Observou-se um grande volume de tráfego de rede, pois o ataque envia múltiplos pacotes SYN direcionados à porta 80, iniciando o processo de conexão, mas sem finalizá-lo. Como o handshake TCP não é completado, nenhuma requisição HTTP é efetivamente estabelecida, e por isso os logs do Nginx permanecem sem registros de novas conexões.

**Pare o ataque** pressionando `Ctrl + C` no terminal do atacante.

**5. Simulação 2: Ataque HTTP Flood (Camada 7)**

1. No mesmo terminal do atacante, execute o segundo script:

    ```
    ./http_flood.sh
    ```
2. Observe o `docker stats` e os `logs`.

**O que observar (Resultado do HTTP Flood)**

- `docker logs -f servidor_web`:

    - Os logs agora são **inundados** com requisições `GET`, provando que o ataque está na Camada 7 e forçando a aplicação (Nginx) a trabalhar.

- `docker stats`:

    - `CPU %` do `servidor_web`: **Aumenta significativamente** (ex: 36.2%), pois o Nginx está gastando CPU para ler o arquivo e comprimi-lo (Gzip).
    
    - `MEM USAGE` do `servidor_web`: **Dispara** e se aproxima do limite (ex: `118.8MiB / 128MiB`).

    - `MEM %` do `servidor_web`: **Oscila em níveis de saturação** (ex: `93%`).

- **Conclusão:** 
A simulação provou a negação de Serviço por Exaustão de recursos. O servidor não "morre" (com `Exited 137`) porque o `container_ataque` (um único atacante) não é forte o suficiente para vencer a alta eficiência do `Nginx`. No entanto a **oscilação de memória em 93%** demonstra que o servidor está no seu limite absoluto, incapaz de liberar recursos na mesma velocidade em que o ataque os consome. Para um usuário real, o serviço apresentaria lentidão extrema ou indisponibilidade, caracterizando uma **Negação de Serviço por Degradação**.

**6. Parar e Limpar o Ambiente**

Quando terminar, para parar o ataque pressione `Ctrl + C` no terminal do atacante e execute o seguinte comando para remover todos os containers e a rede.
   
```
docker compose down
```