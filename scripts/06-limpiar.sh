#!/usr/bin/env bash
#
# 06-limpiar.sh
# ---------------------------------------------------------------------------
# DESTRUCTIVO (solo para los recursos de ansible-lab): elimina los
# contenedores web01/app01/db01, la red del laboratorio y, si se pide
# explícitamente, también las imágenes construidas localmente.
#
# NUNCA ejecuta `docker system prune` ni toca contenedores/imágenes/redes
# de otros proyectos. Pide confirmación explícita antes de borrar nada.
#
# Uso:
#   bash scripts/06-limpiar.sh                  # Borra contenedores + red
#   bash scripts/06-limpiar.sh --con-imagenes   # También borra las imágenes
# ---------------------------------------------------------------------------
set -euo pipefail

RAIZ_PROYECTO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$RAIZ_PROYECTO"

echo "Esto eliminará PERMANENTEMENTE:"
echo "  - Los contenedores ansible-lab-web01, ansible-lab-app01, ansible-lab-db01"
echo "  - La red ansible-lab-net"
echo "  - Todo lo escrito DENTRO de esos contenedores (no hay volúmenes persistentes)"
if [[ "${1:-}" == "--con-imagenes" ]]; then
  echo "  - Las imágenes Docker construidas localmente (ansible-lab-web01, etc.)"
fi
echo
echo "NO afecta a ansible-lab-node01, ni a ningún contenedor/imagen/red de otro proyecto."
echo
read -r -p "¿Confirmas? Escribe 'si' para continuar: " CONFIRMACION

if [[ "$CONFIRMACION" != "si" ]]; then
  echo "[CANCELADO] No se eliminó nada."
  exit 0
fi

if [[ "${1:-}" == "--con-imagenes" ]]; then
  docker compose -p ansible-lab -f "$RAIZ_PROYECTO/compose.yaml" down --rmi local
else
  docker compose -p ansible-lab -f "$RAIZ_PROYECTO/compose.yaml" down
fi

echo "[OK] Limpieza completada."
