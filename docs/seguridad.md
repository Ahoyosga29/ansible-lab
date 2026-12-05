# Seguridad del laboratorio

Estas prácticas se aplican al laboratorio local y también enseñan hábitos
útiles para administrar sistemas. No uses las credenciales de este curso
en servidores reales.

## Claves SSH y huellas

- `scripts/02-generar-claves.sh` crea una clave SSH exclusiva en `.ssh/`.
  La clave privada no se comparte; la pública se copia a la imagen Docker.
- `.gitignore` excluye `.ssh/`, archivos `.env` y contraseñas de Ansible
  Vault. Comprueba siempre `git status` antes de publicar.
- SSH valida las claves de host usando `.ssh/known_hosts`, un archivo
  independiente del `known_hosts` personal. `host_key_checking` permanece
  activado; no se usa `StrictHostKeyChecking=no`.
- `scripts/03-validar-ssh.sh` compara las huellas recibidas en los puertos
  locales con las claves leídas directamente dentro de los contenedores.
  Si no coinciden, no continúes hasta investigar el motivo.
- `ansible.cfg` usa `IdentitiesOnly=yes` para que SSH pruebe la clave
  indicada por el inventario, en vez de ofrecer otras identidades de un
  `ssh-agent` y agotar los intentos permitidos por el servidor.
- Al reiniciar un contenedor, el entrypoint genera una clave de host nueva.
  Vuelve a validar las huellas antes de la próxima conexión.

La imagen base se comparte entre los tres contenedores. Si las claves de
host se generaran durante la construcción de esa imagen, los tres nodos
heredarían la misma identidad. El entrypoint las genera al arrancar cada
contenedor para que cada nodo tenga una huella propia.

La clave de acceso (cliente) y la clave de host (servidor) tienen
propósitos distintos: la primera autentica al usuario; la segunda permite
comprobar la identidad del servidor.

## Puertos y límites del entorno

Todos los puertos publicados por `compose.yaml` están ligados a
`127.0.0.1`: SSH en `2201–2203` y HTTP en `8091–8092`. No los cambies a
`0.0.0.0`; eso haría que otros equipos pudieran intentar conectarse.

Los tres nodos son contenedores locales con Ubuntu, `sshd` y Python. La
cuenta `ansible` y `sudo` sin contraseña existen solo dentro de estas
imágenes descartables. No son servidores de producción.

## Privilegios y playbooks

Lee un playbook antes de ejecutarlo, en especial si usa `become: true`.
`become` eleva privilegios mediante `sudo`; úsalo solo en tareas que lo
necesiten. No guardes contraseñas o tokens en texto claro en inventarios.
Este curso no necesita secretos reales ni Ansible Vault.

## Detener no es eliminar

- `bash scripts/05-detener.sh` detiene los tres contenedores administrados;
  no los elimina. Pueden arrancarse otra vez.
- `bash scripts/06-limpiar.sh` elimina esos contenedores y su red, previa
  confirmación. Se pierden los datos guardados dentro de ellos.
- `docker compose -p ansible-lab down --rmi local` también elimina las imágenes locales
  construidas por Compose. No uses `docker system prune`: puede afectar
  otros proyectos.
- El contenedor didáctico `ansible-lab-node01` se crea manualmente y no lo
  gestionan esos dos scripts. Elimínalo solo con una orden dirigida a ese
  nombre, después de confirmar que no necesitas su contenido.

Las operaciones de limpieza del proyecto se limitan al proyecto Compose
`ansible-lab`; no actúan sobre otros contenedores.
