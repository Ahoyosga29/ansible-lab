#!/usr/bin/env bash
#
# 05-detener.sh
# ---------------------------------------------------------------------------
# Detiene ÚNICAMENTE los contenedores de ansible-lab (web01/app01/db01),
# sin eliminarlos ni tocar ningún otro contenedor del sistema. Es seguro
# de ejecutar varias veces.
#
# No afecta a 'ansible-lab-node01' (se gestiona manualmente en el tutorial)
# ni a ningún contenedor de otro proyecto.
# ---------------------------------------------------------------------------
set -euo pipefail

RAIZ_PROYECTO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$RAIZ_PROYECTO"

echo "[INFO] Deteniendo web01, app01, db01 (docker compose stop)..."
docker compose -p ansible-lab -f "$RAIZ_PROYECTO/compose.yaml" stop

echo "[OK] Contenedores detenidos. Para volver a levantarlos: docker compose up -d"
echo "     (No se eliminó ningún contenedor, imagen, volumen ni red.)"
echo "     Nota: al reiniciar, cada contenedor regenera su clave de host SSH,"
echo "     así que vuelve a correr: bash scripts/03-validar-ssh.sh"
