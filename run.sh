#!/usr/bin/env bash
set -euo pipefail

# Wrapper de conveniencia para aplicar a stack de monitoramento completa.
# Uso: ./run.sh <caminho-do-inventario> [argumentos extras do ansible-playbook]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INVENTORY="${1:-}"

if [[ -z "$INVENTORY" ]]; then
  echo "Uso: $0 <caminho-do-inventario> [argumentos extras do ansible-playbook]" >&2
  echo "Exemplo: $0 inventory.ini --ask-vault-pass" >&2
  exit 1
fi

shift

ansible-playbook -i "$INVENTORY" "$SCRIPT_DIR/site.yml" "$@"
