# Arquitetura

## Visão geral

```mermaid
flowchart LR
    subgraph Windows
        N[Navegador]
        subgraph Docker
            C["Control Node<br>Ansible + Testinfra"]
        end
        subgraph VirtualBox
            V["Managed Node<br>Ubuntu 22.04 + Apache"]
        end
    end
    C -- "SSH: host.docker.internal:2222 → 22" --> V
    N -- "HTTP: localhost:8080 → 80" --> V
```

O container não acessa a VM diretamente. Ele se conecta ao Windows pelo nome `host.docker.internal`, e o VirtualBox encaminha a porta `2222` para a porta `22` da VM.

## Fluxo de execução

1. O Vagrant cria a VM Ubuntu no VirtualBox e gera a chave SSH.
2. O Docker executa o container com o projeto montado em `/app`.
3. O Ansible lê o `inventory.ini` e acessa a VM por SSH.
4. O `playbook.yaml` configura o Apache.
5. O Testinfra consulta a VM por SSH e valida o resultado.

## Componentes

### Dockerfile (Control Node)

Parte da imagem `python:3.12-slim` e instala o cliente SSH, o Git, utilitários de rede (`ping`, `dnsutils`), `ansible-core`, `pytest` e `pytest-testinfra`.

### Vagrantfile (Managed Node)

| Item | Valor |
|---|---|
| Box | `ubuntu/jammy64` |
| Hostname | `web-server` |
| Nome no VirtualBox | `test-infra-web` |
| Recursos | 2 CPUs, 2048 MB de RAM |
| SSH | Windows `2222` → VM `22` (`0.0.0.0`) |
| HTTP | Windows `8080` → VM `80` (`127.0.0.1`) |

### inventory.ini

Define o grupo `web` com o host `web-server`.

| Parâmetro | Valor | Função |
|---|---|---|
| `ansible_host` | `host.docker.internal` | Endereço do Windows visto pelo container |
| `ansible_port` | `2222` | Porta SSH encaminhada |
| `ansible_user` | `vagrant` | Usuário da VM |
| `ansible_ssh_private_key_file` | `/tmp/vagrant_key` | Chave privada |
| `ansible_python_interpreter` | `/usr/bin/python3` | Python da VM |

A opção `-4` força o uso de IPv4.

### playbook.yaml

Executa com privilégios de administrador (`become: true`):

1. atualiza o cache de pacotes;
2. atualiza os pacotes instalados (`upgrade: safe`);
3. instala o Apache (`apache2`);
4. inicia o serviço e o habilita no boot;
5. publica a página em `/var/www/html/index.html`, com o nome do servidor, o sistema e o IP.

### tests/test_web.py

| Teste | O que verifica |
|---|---|
| `test_apache_instalado` | Pacote `apache2` instalado |
| `test_configuracao_apache` | Arquivo `apache2.conf` existe |
| `test_apache_ativo` | Serviço em execução |
| `test_apache_habilitado` | Serviço habilitado no boot |
| `test_porta_http` | Porta 80 escutando em `0.0.0.0` |
| `test_porta_loopback` | Porta 80 escutando em `127.0.0.1` |
| `test_pagina_inicial` | Página existe e não está vazia |
| `test_pagina_publica` | Dono, grupo `www-data` e permissão `0644` |
| `test_conteudo_html` | Título e cabeçalho esperados |

### scripts/

Automatizam os comandos executados dentro do container. Ainda serão adicionados ao repositório.

| Script | Função |
|---|---|
| `preparar.sh` | Copia a chave, ajusta a permissão, testa a conexão e executa o playbook |
| `validar.sh` | Executa os testes com Testinfra |

O `vagrant up` e o `docker run` continuam sendo executados no PowerShell, fora dos scripts.

## Segurança

- A chave privada não é versionada, pois `.vagrant/` está no `.gitignore`.
- A chave não é copiada para dentro da imagem Docker.
- A cópia usada no container tem permissão `600` e é descartada com ele.
- O HTTP fica disponível apenas no próprio computador (`127.0.0.1`).

### Limitações (aceitas apenas em laboratório)

- O SSH escuta em `0.0.0.0:2222`, portanto pode ser alcançado pela rede local, conforme as regras do firewall.
- A verificação da chave do servidor está desativada (`StrictHostKeyChecking=no`), o que evita perguntas ao recriar a VM, mas não protege contra um servidor falso.
- As versões dos pacotes Python não estão fixadas no `Dockerfile`, então um novo build pode instalar versões diferentes.
