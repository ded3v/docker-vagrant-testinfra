# Validação e evidências

## Ambiente
- Control Node: container Docker (python:3.12-slim) com ansible-core, pytest 9.2.0 e pytest-testinfra 10.2.2
- Managed Node: VM Ubuntu 22.04.5 LTS (ubuntu/jammy64) via Vagrant + VirtualBox 7.2
- Acesso: SSH do container para a VM por `host.docker.internal:2222`

## Resultados
| Etapa | Comando | Resultado esperado | Resultado obtido | Evidência |
|---|---|---|---|---|
| Conexão SSH | `ssh -i /tmp/vagrant_key -p 2222 vagrant@host.docker.internal` | Login na VM | OK | evidencias/01-conexao-ssh-docker-vagrant.png |
| Ansible ping | `ansible web -i inventory.ini -m ping` | `pong` | `SUCCESS`, `pong` | evidencias/02-ansible-ping.png |
| Playbook | `ansible-playbook -i inventory.ini playbook.yaml` | `failed=0` | `ok=6 changed=1 failed=0` | evidencias/03-playbook-recap.png |
| Página Apache | `http://localhost:8080` | Página HTML publicada | OK | evidencias/04-pagina-apache.png |
| Testinfra | `pytest tests/test_web.py -v --hosts='ansible://web-server' --ansible-inventory=inventory.ini --sudo` | 9 testes aprovados | `9 passed in 6.13s` | evidencias/05-testinfra-pytest.png |
| Script de preparação | `bash scripts/preparar.sh` | Ferramentas validadas, chave copiada e host resolvido | Ambiente preparado com sucesso | evidencias/06-script-preparar.png |
| Script de validação | `bash scripts/validar.sh` | Ping, playbook sem falhas e 9 testes aprovados | `pong`, `ok=6 changed=1 failed=0`, `9 passed in 5.15s` | evidencias/07-script-validar.png |

## Testes cobertos (tests/test_web.py)
- Apache instalado; apache2.conf existe; 
- serviço ativo e habilitado; 
- porta 80 em 0.0.0.0 e 127.0.0.1; 
- index.html existe e não está vazio; 
- dono/grupo/permissão (www-data, 0644); 
- conteúdo HTML esperado.

## Observações
- Aviso de falha temporária ao atualizar o cache do apt: o Ansible repetiu a tentativa e concluiu com sucesso.
- Aviso de depreciação do Ansible (`INJECT_FACTS_AS_VARS`) no template: não afeta o resultado.
- Aviso de Guest Additions diferente da VirtualBox: sem impacto, pois o projeto não usa pastas compartilhadas.
- O comando de testes descrito no README (`--hosts='ansible://web'`, sem `--sudo`) foi executado após reiniciar a VM (`vagrant halt` e `vagrant up`): 9 testes aprovados.
- Os scripts `.sh` deram erro no container (`bash\r: No such file or directory`). Isso acontece caso o Git no Windows baixe os arquivos com final de linha diferente (CRLF). Pode ser resolvido com `sed -i 's/\r$//' scripts/*.sh`. Para evitar o problema em qualquer computador, foi adicionado o arquivo `.gitattributes` com `*.sh text eol=lf`.

## Conferência dos entregáveis
- [x] Dockerfile, Vagrantfile
- [x] inventory.ini, playbook.yaml
- [x] tests/test_web.py
- [x] scripts/preparar.sh, scripts/validar.sh
- [x] README.md, docs/arquitetura.md
- [x] evidencias/ (01 a 07)
- [x] docs/validacao.md

## Conclusão
O ambiente foi provisionado, configurado e validado: 9 de 9 testes aprovados, e os scripts `preparar.sh` e `validar.sh` foram executados com sucesso.