#!/usr/bin/env bash
#
# entrypoint-lab-node.sh
# -----------------------------------------------------------------------------
# ERROR REAL ENCONTRADO Y DOCUMENTADO en el tutorial y
# docs/seguridad.md:
#
#   Cuando `apt-get install openssh-server` corre DURANTE `docker build`,
#   el paquete genera las claves de host del servidor SSH
#   (/etc/ssh/ssh_host_*_key) en ese momento, como parte de su script de
#   post-instalación. Esas claves quedan congeladas dentro de la capa de
#   la IMAGEN.
#
#   Consecuencia: como web01, app01 y db01 se construyen desde la MISMA
#   imagen, los tres contenedores arrancaban con la IDENTIDAD
#   criptográfica SSH idéntica (misma huella/fingerprint). Esto se
#   verificó con:
#       docker exec ansible-lab-web01 ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
#       docker exec ansible-lab-app01 ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
#   -> misma huella SHA256 en los tres nodos.
#
#   Esto es exactamente el problema que la verificación de claves de host
#   SSH existe para detectar: si dos servidores distintos presentan la
#   misma identidad, algo está mal (en producción real, podría ser un
#   ataque de "machine-in-the-middle"; aquí, es una imagen mal diseñada).
#
# SOLUCIÓN:
#   Este script es el ENTRYPOINT del contenedor. Antes de arrancar sshd,
#   borra cualquier clave de host heredada de la imagen y genera un
#   conjunto NUEVO y ÚNICO por contenedor con `ssh-keygen -A`, que es el
#   comando estándar de OpenSSH para "generar todas las claves de host
#   faltantes con los parámetros por defecto".
# -----------------------------------------------------------------------------

set -euo pipefail

echo "[entrypoint] Regenerando claves de host SSH únicas para este contenedor..."
rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub
ssh-keygen -A >/dev/null

echo "[entrypoint] Huella de host generada para $(hostname):"
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub

echo "[entrypoint] Arrancando sshd en primer plano..."
exec /usr/sbin/sshd -D -e
