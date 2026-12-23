#!/usr/bin/env bash
set -euo pipefail

KEY_SRC=".vagrant/machines/default/virtualbox/private_key"
KEY_DST="/tmp/vagrant_key"

echo "=== [1/4] Validando ferramentas no container ==="
python3 --version || python --version
pytest --version
ansible --version | head -n 1

echo ""
echo "=== [2/4] Verificando chave privada do Vagrant ==="
if [ ! -f "$KEY_SRC" ]; then
  echo "ERRO: Chave nao encontrada em $KEY_SRC."
  echo "Certifique-se de que 'vagrant up' foi executado no Windows e o volume (-v) esta montado."
  exit 1
fi

echo "=== [3/4] Copiando chave e ajustando permissoes ==="
cp "$KEY_SRC" "$KEY_DST"
chmod 600 "$KEY_DST"
ls -l "$KEY_DST"

echo ""
echo "=== [4/4] Testando resolucao do host Windows ==="
getent hosts host.docker.internal || {
  echo "AVISO: Nao foi possivel resolver 'host.docker.internal'."
  exit 1
}

echo ""
echo "Ambiente preparado com sucesso!"