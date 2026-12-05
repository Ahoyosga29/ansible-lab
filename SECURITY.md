# Seguridad

Este repositorio es un laboratorio educativo local. No uses sus claves ni
sus credenciales en sistemas reales.

- La carpeta `.ssh/` está excluida por `.gitignore`; no publiques claves
  privadas ni archivos `known_hosts` locales.
- Los puertos de `compose.yaml` se publican únicamente en `127.0.0.1`.
- `ansible.cfg` conserva activa la validación de claves de host SSH y usa un
  `known_hosts` exclusivo del proyecto.
- Las tareas con privilegios usan `become` de forma explícita. Revisa cada
  playbook antes de ejecutarlo.
- Los scripts de detener y limpiar operan sobre el proyecto Compose
  `ansible-lab`; no uses `docker system prune`.

Para reportar una exposición accidental de credenciales, abre un issue sin
incluir el valor del secreto. Si una clave o contraseña real llegó a un
commit, eliminar el archivo en un commit posterior no invalida el secreto:
debe revocarse o rotarse. No se debe reescribir el historial sin autorización
de quienes colaboran en el repositorio.

Antes de publicar, audita el contenido de todos los commits, ramas y etiquetas,
además de los archivos actuales y el contexto de Docker. Si un hallazgo
corresponde a un servicio real, revócalo o rótalo antes de limpiar el historial.
