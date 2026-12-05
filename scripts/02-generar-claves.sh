#!/usr/bin/env bash
#
# 02-generar-claves.sh
# ---------------------------------------------------------------------------
# Propósito educativo:
#   Genera un par de claves SSH EXCLUSIVO para ansible-lab. Nunca reutiliza
#   claves personales ni claves de proyectos empresariales reales.
#
#   Qué es una clave SSH: un par matemáticamente relacionado de archivos.
#     - La clave PRIVADA (ansible_lab_ed25519) nunca se comparte. Permite
#       demostrar "soy quien dice tener esta identidad" sin enviar una
#       contraseña por la red.
#     - La clave PÚBLICA (ansible_lab_ed25519.pub) sí se puede compartir.
#       Se coloca en el servidor (en authorized_keys) para que reconozca
#       a quien tiene la clave privada correspondiente.
#
#   ed25519 es el algoritmo recomendado actualmente por OpenSSH: claves
#   más cortas que RSA con seguridad equivalente o mejor.
#
# Uso:
#   bash scripts/02-generar-claves.sh
#
# Resultado:
#   .ssh/ansible_lab_ed25519       (privada, permisos 600, NUNCA se publica)
#   .ssh/ansible_lab_ed25519.pub   (pública)
#   Ambas rutas están excluidas en .gitignore.
# ---------------------------------------------------------------------------

set -euo pipefail

RAIZ_PROYECTO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIR_SSH="$RAIZ_PROYECTO/.ssh"
CLAVE_PRIVADA="$DIR_SSH/ansible_lab_ed25519"
CLAVE_PUBLICA="$CLAVE_PRIVADA.pub"

mkdir -p "$DIR_SSH"
chmod 700 "$DIR_SSH"

if [ -e "$CLAVE_PRIVADA" ] || [ -e "$CLAVE_PUBLICA" ]; then
  if [ -f "$CLAVE_PRIVADA" ] && [ -f "$CLAVE_PUBLICA" ]; then
    echo "[INFO] El par de claves del laboratorio ya existe — no se genera uno nuevo."
    exit 0
  fi
  echo "[ERROR] El par de claves está incompleto en $DIR_SSH."
  echo "        No se reemplazó ningún archivo. Revisa su estado antes de continuar."
  exit 1
fi

echo "[INFO] Generando par de claves ed25519 exclusivo para ansible-lab..."
ssh-keygen -t ed25519 \
  -f "$CLAVE_PRIVADA" \
  -C "ansible-lab (uso exclusivo del laboratorio, no personal)" \
  -N ""   # Sin passphrase: es un laboratorio local y efímero, no una clave
          # de producción. En un entorno real SIEMPRE se recomienda
          # proteger la clave privada con una passphrase.

chmod 600 "$CLAVE_PRIVADA"
chmod 644 "$CLAVE_PUBLICA"

echo "[OK] Clave privada: $CLAVE_PRIVADA (permisos 600)"
echo "[OK] Clave pública : $CLAVE_PRIVADA.pub"
echo
echo "Huella (fingerprint) de la clave pública generada:"
ssh-keygen -lf "$CLAVE_PUBLICA"
