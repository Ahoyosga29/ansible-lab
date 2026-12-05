#!/usr/bin/env bash
#
# 03-validar-ssh.sh
# ---------------------------------------------------------------------------
# Propósito educativo:
#   Demuestra la verificación de claves de host SSH SIN desactivarla
#   globalmente (está prohibido por las reglas del laboratorio y es una
#   mala práctica real).
#
#   Qué es una "clave de host" (host key): cada servidor SSH tiene su
#   propio par de claves que lo identifican. La PRIMERA vez que te
#   conectas, el cliente SSH te pregunta "¿confías en esta huella?". Si
#   aceptas, la guarda en un archivo known_hosts. Conexiones futuras
#   comparan la huella recibida contra la guardada: si cambia sin
#   explicación, SSH se niega a conectar (puede ser un ataque, o un
#   servidor reinstalado).
#
#   En vez de usar ~/.ssh/known_hosts (el del sistema, compartido con
#   TODO lo demás que el usuario hace por SSH), usamos un known_hosts
#   EXCLUSIVO del laboratorio: .ssh/known_hosts. La verificación de
#   claves de host sigue activa; solo cambiamos EN QUÉ ARCHIVO se
#   registran, para no mezclar este laboratorio con el resto del sistema.
#
# Uso:
#   bash scripts/03-validar-ssh.sh
# ---------------------------------------------------------------------------

set -euo pipefail

RAIZ_PROYECTO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KNOWN_HOSTS="$RAIZ_PROYECTO/.ssh/known_hosts"
TMP_KNOWN_HOSTS="$(mktemp "$RAIZ_PROYECTO/.ssh/known_hosts.XXXXXX")"
trap 'rm -f "$TMP_KNOWN_HOSTS"' EXIT

NODOS=(web01 app01 db01)
PUERTOS=(2201 2202 2203)

FALLO=0
echo "[INFO] Comparando claves de host publicadas con las claves reales..."
for indice in "${!NODOS[@]}"; do
  nodo="${NODOS[$indice]}"
  puerto="${PUERTOS[$indice]}"
  echo "--- $nodo (127.0.0.1:$puerto) ---"
  if ! linea=$(ssh-keyscan -t ed25519 -p "$puerto" 127.0.0.1 2>/dev/null \
    | sed "s/^127.0.0.1/[127.0.0.1]:$puerto/"); then
    echo "[FAIL] $nodo: no se pudo obtener la clave de host"
    FALLO=1
    continue
  fi
  if [ -z "$linea" ]; then
    echo "[FAIL] $nodo: no se recibió una clave de host"
    FALLO=1
    continue
  fi
  if ! interna=$(docker exec "ansible-lab-$nodo" \
    ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub | awk '{print $2}'); then
    echo "[FAIL] $nodo: no se pudo leer la clave real del contenedor"
    FALLO=1
    continue
  fi
  if ! escaneada=$(printf '%s\n' "$linea" | ssh-keygen -lf /dev/stdin | awk '{print $2}'); then
    echo "[FAIL] $nodo: no se pudo calcular la huella recibida"
    FALLO=1
    continue
  fi
  if [ "$interna" = "$escaneada" ]; then
    echo "$linea" >> "$TMP_KNOWN_HOSTS"
    echo "[PASS] $nodo: la huella coincide con la clave real del contenedor"
  else
    echo "[FAIL] $nodo: la clave recibida no coincide con la clave real del contenedor"
    FALLO=1
  fi
done

if [ "$FALLO" -ne 0 ]; then
  echo "[ERROR] No se actualizó known_hosts; resuelve las discrepancias antes de conectar."
  exit 1
fi

chmod 600 "$TMP_KNOWN_HOSTS"
mv "$TMP_KNOWN_HOSTS" "$KNOWN_HOSTS"
echo
echo "[INFO] Huellas verificadas y guardadas en $KNOWN_HOSTS:"
ssh-keygen -lf "$KNOWN_HOSTS"
echo
echo "[OK] known_hosts del laboratorio listo en: $KNOWN_HOSTS"
echo "     ansible.cfg y la configuración SSH del laboratorio usan ESTE archivo,"
echo "     nunca el known_hosts global del sistema."
