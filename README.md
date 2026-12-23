# Laboratório Test-Infra: Docker, Vagrant, Ansible e Testinfra

Este projeto provisiona um servidor web Apache de forma automatizada. Um container Docker com Ansible (*Control Node*) configura, por SSH, uma VM Ubuntu criada pelo Vagrant (*Managed Node*). Depois, o Testinfra verifica se o servidor ficou como esperado.

Detalhes do funcionamento em [docs/arquitetura.md](docs/arquitetura.md).

## Requisitos

No computador Windows:

| Ferramenta | Para que serve |
|---|---|
| [VirtualBox](https://www.virtualbox.org/wiki/Downloads) | Executar a máquina virtual |
| [Vagrant](https://developer.hashicorp.com/vagrant/install) | Criar e configurar a VM |
| [Docker Desktop](https://www.docker.com/products/docker-desktop/) | Executar o container com Ansible |
| [Git](https://git-scm.com/download/win) | Clonar o repositório |

Também é necessário:

- virtualização habilitada na BIOS/UEFI;
- internet, para baixar a box, a imagem Docker e os pacotes;
- portas `2222` e `8080` livres;
- recursos para a VM, que usa 2 CPUs e 2 GB de RAM.

Ansible, Pytest e Testinfra **não** precisam ser instalados no Windows, pois ficam no container.

## Instalação

1. Instale as ferramentas acima e reinicie o computador se o instalador pedir.
2. Abra o Docker Desktop e aguarde ele iniciar.
3. No PowerShell, confira as instalações:

```powershell
git --version
vagrant --version
docker --version
```

4. Clone o repositório:

```powershell
git clone https://github.com/ded3v/docker-vagrant-testinfra.git
cd docker-vagrant-testinfra
```

## Execução

### 1. Subir a VM (PowerShell)

```powershell
vagrant up
vagrant status
```

A primeira execução demora mais, porque a box `ubuntu/jammy64` é baixada.

### 2. Construir e abrir o container (PowerShell)

```powershell
docker build -t ansible-lab .
docker run --rm -it -v "${PWD}:/app" ansible-lab
```

O parâmetro `-v` compartilha a pasta do projeto com o container, em `/app`.

> Os próximos comandos são executados **dentro do container**.

### Atalho com scripts

Dentro do container, os scripts substituem os passos 3 a 7:

```bash
bash scripts/preparar.sh   # confere as ferramentas, copia a chave e verifica o host.docker.internal
bash scripts/validar.sh    # testa a conexão (ping), executa o playbook e roda os testes
```

### 3. Validar as ferramentas

```bash
python --version
pytest --version
ansible --version
```

### 4. Preparar a chave SSH

```bash
cp .vagrant/machines/default/virtualbox/private_key /tmp/vagrant_key
chmod 600 /tmp/vagrant_key
getent hosts host.docker.internal
```

A chave é copiada para `/tmp` porque o SSH recusa chaves com permissões abertas, comuns em pastas montadas do Windows. Como o container usa `--rm`, repita este passo sempre que abrir um novo.

### 5. Testar a conexão

```bash
ansible web -i inventory.ini -m ping
```

O retorno deve conter `"ping": "pong"`.

### 6. Executar o playbook

```bash
ansible-playbook -i inventory.ini playbook.yaml
```

No resumo final (`PLAY RECAP`), confira se `failed=0` e `unreachable=0`.

### 7. Executar os testes

```bash
pytest -v --hosts='ansible://web' --ansible-inventory=inventory.ini tests/test_web.py
```

Os 9 testes devem aparecer como `PASSED`.

### 8. Acessar a página

No navegador do Windows, abra <http://localhost:8080>.

## Encerrar o laboratório

Digite `exit` para sair do container. Depois, no PowerShell:

```powershell
vagrant halt        # desliga a VM
vagrant destroy -f  # apaga a VM
```

Para recriar do zero, execute `vagrant up` e repita a partir do passo 2. Não é preciso reconstruir a imagem.

## Solução de problemas

| Problema | O que verificar |
|---|---|
| `private_key` não encontrada | Execute `vagrant up` antes e abra o container na pasta do projeto |
| `UNREACHABLE` no Ansible | Confira `vagrant status` e refaça o passo 4 |
| `UNPROTECTED PRIVATE KEY FILE` | Use a chave de `/tmp` e execute o `chmod 600` |
| Porta `2222` ou `8080` ocupada | Feche o programa ou a VM que usa a porta |
| Docker não responde | Abra o Docker Desktop |
| Erro com `\r` ao rodar um script | Salve o arquivo `.sh` com final de linha LF, não CRLF |
| VM não inicia | Confira a virtualização na BIOS e conflitos com o Hyper-V |

## Estrutura do projeto

```text
.
├── Dockerfile          # Imagem do Control Node
├── Vagrantfile         # VM Ubuntu e portas encaminhadas
├── inventory.ini       # Dados de conexão com a VM
├── playbook.yaml       # Instalação do Apache e página HTML
├── scripts/
│   ├── preparar.sh     # Confere as ferramentas, copia a chave e verifica o host
│   └── validar.sh      # Testa a conexão, executa o playbook e roda os testes
├── tests/
│   └── test_web.py     # Testes de infraestrutura
├── evidencias/         # Capturas de tela da execução
└── docs/
    └── arquitetura.md  # Arquitetura e decisões técnicas
    └── validacao.md    # Validação e evidências da execução
```

## Equipe

| Integrante | Responsabilidade |
|---|---|
| André Chagas | Docker e Vagrant |
| Sérgio Ricardo | Ansible e SSH |
| Pedro Delmiro | Testes automatizados |
| Jhonny Emanoel | Automatização da execução |
| Felipe Gomes | Documentação técnica |
| Pedro Luiz | Validação e evidências |
