#!/usr/bin/env bash
#
# validar-playbooks.sh
# ---------------------------------------------------------------------------
# Prueba mínima de regresión: valida la SINTAXIS de todos los playbooks del
# proyecto. No los ejecuta contra ningún nodo (no requiere que el
# laboratorio esté levantado).
#
# Nota de alcance: este script solo verifica sintaxis, no estilo.
# ---------------------------------------------------------------------------
set -uo pipefail

RAIZ_PROYECTO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$RAIZ_PROYECTO"

FALLO=0
for pb in playbooks/*.yml; do
  echo "=== $pb ==="
  if ansible-playbook "$pb" --syntax-check; then
    echo "[PASS] $pb"
  else
    echo "[FAIL] $pb"
    FALLO=1
  fi
  echo
done

exit "$FALLO"
