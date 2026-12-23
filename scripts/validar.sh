#!/usr/bin/env bash
set -euo pipefail

INVENTORY="inventory.ini"
PLAYBOOK="playbook.yaml"
TEST_FILE="tests/test_web.py"

echo "=== [1/4] Verificando arquivos do projeto ==="
for file in "$INVENTORY" "$PLAYBOOK" "$TEST_FILE"; do
  if [ ! -f "$file" ]; then
    echo "ERRO: Arquivo obrigatorio nao encontrado: $file"
    exit 1
  fi
done

echo "=== [2/4] Testando conexao SSH com Ansible (ping) ==="
ansible web -i "$INVENTORY" -m ping

echo ""
echo "=== [3/4] Executando Playbook de configuracao ==="
ansible-playbook -i "$INVENTORY" "$PLAYBOOK"

echo ""
echo "=== [4/4] Executando testes de infraestrutura (Testinfra) ==="
pytest -v --connection=ansible --ansible-inventory="$INVENTORY" "$TEST_FILE"

echo ""
echo "Validacao concluida! Acesse http://localhost:8080 no Windows."