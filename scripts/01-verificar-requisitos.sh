#!/usr/bin/env bash
#
# 01-verificar-requisitos.sh
# ---------------------------------------------------------------------------
# Propósito educativo:
#   Antes de construir cualquier laboratorio, verificamos que el anfitrión
#   (la máquina donde corre este script) cumple los requisitos mínimos:
#   Python, Ansible, Docker, Docker Compose y el cliente SSH.
#
#   Este script NO instala nada. Solo diagnostica y reporta. La instalación
#   es responsabilidad del estudiante, siguiendo docs/instalacion.md.
#
# Uso:
#   bash scripts/01-verificar-requisitos.sh
#
# Salida:
#   Imprime PASS/FAIL para cada requisito y termina con código de salida
#   0 si todo está disponible, o 1 si falta algo.
# ---------------------------------------------------------------------------

set -uo pipefail  # 'set -e' se omite a propósito: queremos seguir revisando
                  # el resto de requisitos aunque uno falle.

# Nota técnica: usamos un nombre de variable 100% ASCII (FALLO_ALGO, sin tilde).
# Los identificadores con acentos pueden comportarse de forma inconsistente
# según la configuración regional (locale) del shell; evitarlos es una
# práctica de portabilidad recomendada en scripts Bash.
FALLO_ALGO=0

# Función auxiliar: imprime un resultado con formato uniforme.
# Argumentos: $1 = nombre del requisito, $2 = comando a verificar.
verificar() {
  local nombre="$1"
  local comando="$2"
  if eval "$comando" >/dev/null 2>&1; then
    echo "[PASS] $nombre"
  else
    echo "[FAIL] $nombre"
    FALLO_ALGO=1
  fi
}

echo "=== Diagnóstico de requisitos — ansible-lab ==="
echo

verificar "Python 3 disponible"      "command -v python3"
verificar "Ansible (ansible-playbook) disponible" "command -v ansible-playbook"
verificar "Docker disponible"        "command -v docker"
verificar "Docker Compose (plugin v2) disponible" "docker compose version"
verificar "Cliente SSH disponible"   "command -v ssh"
verificar "ssh-keygen disponible"    "command -v ssh-keygen"
verificar "ssh-keyscan disponible"   "command -v ssh-keyscan"

echo
echo "=== Versiones detectadas (informativo) ==="
python3 --version 2>&1 || true
ansible --version 2>&1 | head -1 || true
docker --version 2>&1 || true
docker compose version 2>&1 || true
ssh -V 2>&1 || true

echo
if [ "$FALLO_ALGO" -eq 0 ]; then
  echo "Resultado general: PASS — el entorno cumple los requisitos mínimos."
else
  echo "Resultado general: FAIL — revisa docs/instalacion.md antes de continuar."
fi

exit "$FALLO_ALGO"
