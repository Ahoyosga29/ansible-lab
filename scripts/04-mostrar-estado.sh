#!/usr/bin/env bash
#
# 04-mostrar-estado.sh
# ---------------------------------------------------------------------------
# Muestra el estado actual del laboratorio: contenedores, conectividad SSH
# y respuesta de Ansible. No modifica nada (de solo lectura).
# ---------------------------------------------------------------------------
set -uo pipefail

RAIZ_PROYECTO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$RAIZ_PROYECTO"

echo "=== Contenedores del laboratorio (ansible-lab-*) ==="
docker ps -a --filter "name=ansible-lab" --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'

echo
echo "=== Red del laboratorio ==="
docker network inspect ansible-lab-net --format '{{.Name}}: {{range .IPAM.Config}}{{.Subnet}}{{end}}' 2>/dev/null \
  || echo "(la red ansible-lab-net no existe todavía — ejecuta 'docker compose up -d')"

echo
echo "=== Inventario ==="
ansible-inventory --graph 2>&1

echo
echo "=== Conectividad Ansible (ping) ==="
ansible lab -m ansible.builtin.ping 2>&1
